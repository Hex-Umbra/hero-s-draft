"""Lit les journaux de run et en fait une page HTML : un tableau par acte des
combats rencontrés, avec les stats des ennemis et du héros, les critères de
difficulté de chaque fin d'acte, et deux graphiques par run (stats moyennes
des ennemis par acte, nombre d'ennemis par combat par acte).

Python 3.10+, bibliothèque standard seulement.

    python tool/run_journal/analyse_journal.py [chemins...] [-o page.html] [--ouvrir]

Un chemin peut être un journal `.jsonl`, un export de la console (`.log`), un
zip exporté par les Réglages du jeu ou un dossier (lu sans descendre dans ses
sous-dossiers). Sans chemin : le dossier `run_journal/` du dépôt et celui du
build release Windows. Les événements sont fusionnés par run et dédoublonnés
par numéro d'ordre. Voir le README du dossier.
"""

from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import os
import sys
import webbrowser
import zipfile
from dataclasses import dataclass, field
from typing import NamedTuple

RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
DOSSIER_RELEASE = os.path.join(os.environ.get("APPDATA", ""), "com.example",
                               "roguelike_card_game", "run_journal")
EXTENSIONS = (".jsonl", ".log", ".zip")
MARQUE_CONSOLE = "[journal] "

TYPES_NOEUD = ("combat", "elite", "boss")
NOM_TYPE = {"combat": "Combat", "elite": "Élite", "boss": "Boss"}
FIN_RUN = {"death": "mort", "abandoned": "abandon", "reloaded": "rechargée",
           "won": "gagnée"}


# --------------------------------------------------------------------------
# Lecture


def lire_lignes(texte: str) -> list[dict]:
    """Les événements d'un journal ou d'un export de la console. Une ligne
    illisible (la dernière, tronquée, ou une ligne étrangère) est ignorée."""
    evenements = []
    for brut in texte.splitlines():
        i = brut.find(MARQUE_CONSOLE)
        if i >= 0:
            brut = brut[i + len(MARQUE_CONSOLE):]
        brut = brut.strip()
        if not brut.startswith("{"):
            continue
        try:
            e = json.loads(brut)
        except json.JSONDecodeError:
            continue
        if isinstance(e, dict) and "seq" in e and "type" in e and "run" in e:
            evenements.append(e)
    return evenements


def _textes(chemin: str):
    if os.path.isdir(chemin):
        for nom in sorted(os.listdir(chemin)):
            plein = os.path.join(chemin, nom)
            if os.path.isfile(plein) and nom.lower().endswith(EXTENSIONS):
                yield from _textes(plein)
    elif chemin.lower().endswith(".zip"):
        with zipfile.ZipFile(chemin) as z:
            for nom in z.namelist():
                if nom.lower().endswith((".jsonl", ".log")):
                    yield z.read(nom).decode("utf-8", errors="replace")
    else:
        with open(chemin, encoding="utf-8", errors="replace") as f:
            yield f.read()


def collecter(chemins: list[str]) -> dict[str, list[dict]]:
    """Les événements de toutes les sources, par run, triés et dédoublonnés
    par numéro d'ordre (la première version lue d'un numéro est gardée)."""
    runs: dict[str, dict[int, dict]] = {}
    for chemin in chemins:
        for texte in _textes(chemin):
            for e in lire_lignes(texte):
                runs.setdefault(e["run"], {}).setdefault(e["seq"], e)
    return {run: [par_seq[s] for s in sorted(par_seq)] for run, par_seq in sorted(runs.items())}


def lire_cibles(chemin: str) -> dict | None:
    if not os.path.isfile(chemin):
        return None
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


def lire_noms(racine: str) -> dict[str, str]:
    """Le nom français des ennemis, des classes et des passifs, par id."""
    noms = {}
    sources = [("enemies", "enemy.json"), ("classes", "class.json")]
    for dossier, fichier in sources:
        base = os.path.join(racine, "assets", "data", dossier)
        if not os.path.isdir(base):
            continue
        for ident in os.listdir(base):
            _nom_depuis(os.path.join(base, ident, fichier), ident, noms)
    base = os.path.join(racine, "assets", "data", "passives")
    if os.path.isdir(base):
        for nom in os.listdir(base):
            if nom.endswith(".json"):
                _nom_depuis(os.path.join(base, nom), nom[:-5], noms)
    return noms


def _nom_depuis(chemin: str, ident: str, noms: dict[str, str]) -> None:
    if not os.path.isfile(chemin):
        return
    try:
        with open(chemin, encoding="utf-8") as f:
            nom = json.load(f).get("name_fr")
    except (OSError, json.JSONDecodeError):
        return
    if nom:
        noms[ident] = nom


# --------------------------------------------------------------------------
# Calculs


FORMAT_AVANT, FORMAT_VAGUE_7, FORMAT_BIOMES = "avant", "vague 7", "biomes"


def format_de(rencontre: dict) -> str:
    """Le format d'un `encounter`, à la présence de ses clés, même nulles :
    celui des biomes n'a plus de m d'acte."""
    if "loop" in rencontre:
        return FORMAT_BIOMES
    return FORMAT_VAGUE_7 if "m" in rencontre else FORMAT_AVANT


class Acte(NamedTuple):
    """Un acte d'une run. La finale a le numéro du premier acte de la boucle
    suivante : `finale` les sépare."""
    numero: int
    finale: bool = False

    def __str__(self) -> str:
        return f"{self.numero} (finale)" if self.finale else str(self.numero)


def est_finale(rencontre: dict) -> bool:
    """La finale a une boucle, et pas de place dedans."""
    return rencontre.get("loop") is not None and rencontre.get("loopPlace") is None


def actes_de(evenements: list[dict]) -> list[Acte]:
    """L'acte de chaque événement. Seul un `encounter` dit la finale : il vaut
    pour tout son acte, jusqu'à l'`act_end` compris."""
    actes: list[Acte] = []
    debut = 0
    for i, ev in enumerate(evenements):
        suivant = evenements[i + 1] if i + 1 < len(evenements) else None
        if ev["type"] != "act_end" and suivant and suivant.get("act") == ev.get("act"):
            continue
        passage = evenements[debut:i + 1]
        finale = any(x["type"] == "encounter" and est_finale(x) for x in passage)
        actes += [Acte(ev.get("act"), finale)] * len(passage)
        debut = i + 1
    return actes


@dataclass
class Combat:
    """Une rencontre et son issue. Trois formats d'`encounter`, que `format`
    distingue : celui d'avant la vague 7 du bestiaire (niveau d'ennemi,
    multiplicateurs, budget et prix) ; celui de la vague 7, `0.6.7` (m de
    l'acte, récompense, et par ennemi son m, son k, champion, XP et or) ; celui
    des biomes, `0.7.1` (le niveau, la boucle et la place de l'acte au lieu de
    son m, et le tier sous lequel chaque ennemi est tiré). `level` est toujours
    le niveau du héros."""
    act: Acte
    node: str | None
    node_type: str
    level: int | None
    places: int | None
    ennemis: list[dict]
    format: str
    enemy_level: int | None = None
    hp_mult: float | None = None
    dmg_mult: float | None = None
    budget: float | None = None
    price: float | None = None
    power_ratio: float | None = None
    m_acte: float | None = None
    niveau_acte: int | None = None
    boucle: int | None = None
    place: int | None = None
    recompense: float | None = None
    outcome: str | None = None
    turns: int | None = None
    hp_start: int | None = None
    hp_end: int | None = None
    max_hp: int | None = None
    hp_lost: int | None = None
    hp_paid: int | None = None
    healed: int | None = None
    enemy_acted: bool | None = None
    pic_brut: int | None = None
    _pics_tours: list[int] = field(default_factory=list, repr=False)


def _brut_de_phase(tour: dict) -> int:
    """Les dégâts bruts subis pendant une phase ennemie : coups des ennemis et
    dégâts sans auteur, moins le Feu, le Poison et la dette du héros (`ownStatusRaw`,
    depuis la 0.7.3) : la même somme que le pic du jeu."""
    total = sum(a.get("raw") or 0 for a in tour.get("actors", []) if a.get("actor") != "hero")
    autre = (tour.get("other") or {}).get("raw") or 0
    return total + autre - (tour.get("ownStatusRaw") or 0)


def combats_de(evenements: list[dict]) -> list[Combat]:
    """Un combat par `encounter` ; les `turn_end` et le `combat_end` qui le
    suivent lui reviennent jusqu'à la rencontre suivante."""
    combats: list[Combat] = []
    courant: Combat | None = None
    for e in evenements:
        t = e["type"]
        if t == "encounter":
            budget = e.get("budget") or {}
            courant = Combat(
                act=Acte(e.get("act"), est_finale(e)), node=e.get("node"), node_type=e.get("nodeType", "?"),
                level=e.get("level"), places=e.get("places", e.get("maxEnemies")),
                ennemis=list(e.get("enemies") or []), format=format_de(e),
                enemy_level=e.get("enemyLevel"),
                hp_mult=e.get("hpMultiplier"), dmg_mult=e.get("damageMultiplier"),
                budget=budget.get("finalBudget"), price=e.get("price"),
                power_ratio=budget.get("powerRatio"),
                m_acte=e.get("m"), niveau_acte=e.get("actLevel"), boucle=e.get("loop"),
                place=e.get("loopPlace"), recompense=e.get("reward"),
            )
            combats.append(courant)
        elif courant is None:
            continue
        elif t == "turn_end" and e.get("side") == "enemies":
            courant._pics_tours.append(_brut_de_phase(e))
        elif t == "combat_end":
            courant.outcome = e.get("outcome")
            courant.turns = e.get("turns")
            courant.hp_start, courant.hp_end = e.get("hpStart"), e.get("hpEnd")
            courant.max_hp = e.get("maxHp")
            courant.hp_lost, courant.healed = e.get("hpLost"), e.get("healed")
            courant.hp_paid = e.get("hpPaid")
            courant.enemy_acted = e.get("enemyActed")
            courant.pic_brut = e.get("peakRaw")
            courant = None
    for c in combats:
        if c.pic_brut is None and c._pics_tours:
            c.pic_brut = max(c._pics_tours)
    return combats


def _moyenne(valeurs):
    valeurs = [v for v in valeurs if v is not None]
    return sum(valeurs) / len(valeurs) if valeurs else None


def stats_par_acte(combats: list[Combat]) -> dict[Acte, dict[str, dict]]:
    """Par acte, la finale à part, puis type de nœud : PV et dégâts moyens par ennemi, nombre
    moyen, minimal et maximal d'ennemis par combat, nombre de combats."""
    groupes: dict[Acte, dict[str, list[Combat]]] = {}
    for c in combats:
        groupes.setdefault(c.act, {}).setdefault(c.node_type, []).append(c)
    stats = {}
    for act, par_type in sorted(groupes.items()):
        stats[act] = {}
        for node_type, liste in par_type.items():
            ennemis = [en for c in liste for en in c.ennemis]
            nombres = [len(c.ennemis) for c in liste]
            stats[act][node_type] = {
                "pv": _moyenne(en.get("hp") for en in ennemis),
                "degats": _moyenne(en.get("damage") for en in ennemis),
                "ennemis": sum(nombres) / len(nombres),
                "min": min(nombres), "max": max(nombres),
                "combats": len(liste),
            }
    return stats


def pv_hors_combat(evenements: list[dict]) -> dict[Acte, dict[str, dict]]:
    """Par acte puis par source, les PV rendus et perdus et l'écart de PV max hors combat
    (lignes `economy` de ressource `hp`, écrites par le journal depuis la 0.6.8)."""
    bilan: dict[Acte, dict[str, dict]] = {}
    for acte, ev in zip(actes_de(evenements), evenements):
        if ev["type"] != "economy" or ev.get("resource") != "hp":
            continue
        cumul = bilan.setdefault(acte, {}).setdefault(
            ev.get("source"), {"rendus": 0, "perdus": 0, "max": 0})
        delta = ev.get("delta") or 0
        cumul["rendus" if delta > 0 else "perdus"] += abs(delta)
        cumul["max"] += ev.get("maxDelta") or 0
    return bilan


def verdict(cibles: dict | None, critere: str, cellule: str, valeur, acte: int,
            classe: str | None) -> str | None:
    """La règle de `DifficultyTargets.verdict` : cible de la classe et de
    l'acte, puis de la classe, puis de l'acte, puis de la base ; une surcharge
    remplace l'entrée entière du critère."""
    if not cibles or valeur is None:
        return None

    def entree(niveau: dict):
        surcharge = (niveau.get("acts") or {}).get(str(acte)) or {}
        if critere in surcharge:
            return surcharge[critere], True
        base = niveau.get("criteria") or {}
        return base.get(critere), critere in base

    propre = (cibles.get("classes") or {}).get(classe) if classe else None
    trouve, tenu = entree(propre) if propre else (None, False)
    if not tenu:
        trouve, _ = entree(cibles)
    plage = (trouve or {}).get(cellule)
    if not isinstance(plage, dict):
        return None
    mini, maxi = plage.get("min"), plage.get("max")
    dessous = mini - valeur if mini is not None and valeur < mini else 0.0
    dessus = valeur - maxi if maxi is not None and valeur > maxi else 0.0
    ecart = max(dessous, dessus)
    if ecart == 0:
        return "in"
    if plage.get("alert"):
        return "alert"
    return "edge" if ecart <= trouve.get("margin", 0) + 1e-9 else "out"


# --------------------------------------------------------------------------
# Mise en forme


def nombre(x, decimales=1) -> str:
    """Un nombre à la française ; un entier s'écrit sans décimales."""
    if x is None:
        return "—"
    if isinstance(x, int):
        decimales = 0
    return f"{x:,.{decimales}f}".replace(",", "\u202f").replace(".", ",")


def graduation(g: float) -> str:
    for decimales in (0, 1, 2):
        if abs(g * 10 ** decimales - round(g * 10 ** decimales)) < 1e-9:
            return nombre(g, decimales)
    return nombre(g, 2)


def pourcent(x, decimales=0) -> str:
    return "—" if x is None else nombre(100 * x, decimales) + " %"


def e(x) -> str:
    return html.escape(str(x))


def nom(noms: dict, ident) -> str:
    return noms.get(ident, ident) if ident else "?"


PASTILLE = {"in": ("🟢", "dans la cible"), "edge": ("🟠", "à la limite"),
            "out": ("🔴", "hors cible"), "alert": ("⚠️", "alerte")}
CRITERES = {
    "kill_death_ratio": ("Ratio tours pour mourir / tours pour tuer", False),
    "combat_turns": ("Tours par combat", False),
    "never_acted": ("L'ennemi n'a pas agi", True),
    "wear": ("Usure", True),
    "peak": ("Pic", True),
    "armor_absorbed": ("Armure absorbée", True),
    "power_ratio": ("Rapport de puissance", False),
}
CELLULES = {"all": "tous", "combat": "combat", "elite": "élite", "boss": "boss",
            "last": "dernier combat", "priceToBudget": "prix / budget",
            "net": "nette (soins déduits)", "paid": "PV payés"}
ECONOMIE = {"goldGained": "or gagné", "goldSpent": "or dépensé", "cardsAdded": "cartes ajoutées",
            "cardsRemoved": "cartes retirées", "deckSize": "taille du deck"}
RARETES = {"common": "commune", "uncommon": "peu commune", "rare": "rare", "epic": "épique",
           "legendary": "légendaire", "mythic": "mythique"}
SOURCES_PV = {"rest": "repos", "shop": "boutique", "event": "événement", "reward": "après combat",
              "map": "carte", "relicExchange": "autel", "forgeFusion": "forge"}

SERIE = {"combat": "var(--serie-1)", "elite": "var(--serie-2)", "boss": "var(--serie-3)"}


def _graduations(maxi: float, n: int = 4, entier: bool = False) -> list[float]:
    """Des graduations rondes de 0 à au moins [maxi] ; [entier] : un pas d'au
    moins 1."""
    if maxi <= 0:
        return [0, 1]
    brut = max(maxi / n, 1) if entier else maxi / n
    puissance = 10 ** len(str(int(brut))) / 10 if brut >= 1 else 0.1
    pas = next(p * puissance for p in (1, 2, 2.5, 5, 10) if p * puissance >= brut)
    graduations, v = [], 0.0
    while v < maxi + 1e-9:
        graduations.append(v)
        v += pas
    graduations.append(v)
    return graduations


def _legende() -> str:
    puces = "".join(
        f'<span class="cle"><i style="background:{SERIE[t]}"></i>{NOM_TYPE[t]}</span>'
        for t in TYPES_NOEUD)
    return f'<div class="legende">{puces}</div>'


def graphique_stats(stats: dict[Acte, dict[str, dict]]) -> str:
    """Deux panneaux, PV puis dégâts moyens par ennemi ; x = acte, une ligne
    par type de nœud, coupée là où un acte n'a pas ce type de nœud."""
    actes = sorted(stats)
    largeur, hauteur, gauche, droite, haut, bas = 340, 230, 46, 16, 22, 30
    panneaux = []
    for cle, titre in (("pv", "PV moyens par ennemi"), ("degats", "Dégâts moyens par ennemi")):
        valeurs = [s[cle] for a in actes for s in stats[a].values() if s[cle] is not None]
        grads = _graduations(max(valeurs) if valeurs else 1)
        ymax = grads[-1]

        def x(a):
            if len(actes) == 1:
                return gauche + (largeur - gauche - droite) / 2
            return gauche + (largeur - gauche - droite) * actes.index(a) / (len(actes) - 1)

        def y(v):
            return haut + (hauteur - haut - bas) * (1 - v / ymax)

        parts = [f'<text class="titre-panneau" x="{gauche}" y="12">{titre}</text>']
        for g in grads:
            parts.append(f'<line class="grille" x1="{gauche}" x2="{largeur - droite}" y1="{y(g):.1f}" y2="{y(g):.1f}"/>')
            parts.append(f'<text class="axe" x="{gauche - 6}" y="{y(g) + 4:.1f}" text-anchor="end">{graduation(g)}</text>')
        for a in actes:
            parts.append(f'<text class="axe" x="{x(a):.1f}" y="{hauteur - 10}" text-anchor="middle">{a}</text>')
        for t in TYPES_NOEUD:
            points = [(a, stats[a][t]) for a in actes if t in stats[a] and stats[a][t][cle] is not None]
            segment: list[str] = []
            precedent = None
            for a, s in points:
                if precedent is not None and actes.index(a) - actes.index(precedent) > 1:
                    if len(segment) > 1:
                        parts.append(f'<polyline class="ligne" stroke="{SERIE[t]}" points="{" ".join(segment)}"/>')
                    segment = []
                segment.append(f"{x(a):.1f},{y(s[cle]):.1f}")
                precedent = a
            if len(segment) > 1:
                parts.append(f'<polyline class="ligne" stroke="{SERIE[t]}" points="{" ".join(segment)}"/>')
            for a, s in points:
                bulle = (f"Acte {a}, {NOM_TYPE[t].lower()} : {nombre(s[cle])} {'PV' if cle == 'pv' else 'dégâts'}"
                         f" par ennemi en moyenne ({s['combats']} combat{'s' if s['combats'] > 1 else ''})")
                parts.append(f'<g class="point"><circle cx="{x(a):.1f}" cy="{y(s[cle]):.1f}" r="4.5" fill="{SERIE[t]}"/>'
                             f'<circle class="cible" cx="{x(a):.1f}" cy="{y(s[cle]):.1f}" r="10"/><title>{e(bulle)}</title></g>')
        panneaux.append((titre, "".join(parts)))
    largeur_totale = 2 * largeur + 20
    contenu = "".join(f'<g transform="translate({i * (largeur + 20)},0)">{p}</g>' for i, (_, p) in enumerate(panneaux))
    return (f'<figure><figcaption>Stats moyennes des ennemis, par acte et type de combat</figcaption>{_legende()}'
            f'<svg viewBox="0 0 {largeur_totale} {hauteur}" role="img" aria-label="PV et dégâts moyens par ennemi, par acte">'
            f'{contenu}</svg><p class="note">Acte en abscisse. Valeurs au moment de la rencontre, multiplicateurs compris. '
            f'Survoler un point pour le détail.</p></figure>')


def graphique_nombre(stats: dict[Acte, dict[str, dict]]) -> str:
    """Colonnes groupées : par acte, le nombre moyen d'ennemis par combat de
    chaque type ; la valeur sur la colonne, le détail dans la bulle."""
    actes = sorted(stats)
    hauteur, gauche, droite, haut, bas = 240, 40, 12, 16, 30
    colonne, ecart, bande = 20, 2, 3 * 20 + 2 * 2 + 22
    largeur = max(700, gauche + droite + bande * len(actes))
    valeurs = [s["max"] for a in actes for s in stats[a].values()]
    grads = _graduations(max(valeurs) if valeurs else 1, entier=True)
    ymax = grads[-1]

    def y(v):
        return haut + (hauteur - haut - bas) * (1 - v / ymax)

    base = y(0)
    parts = []
    for g in grads:
        parts.append(f'<line class="grille" x1="{gauche}" x2="{largeur - droite}" y1="{y(g):.1f}" y2="{y(g):.1f}"/>')
        parts.append(f'<text class="axe" x="{gauche - 6}" y="{y(g) + 4:.1f}" text-anchor="end">{graduation(g)}</text>')
    pas = (largeur - gauche - droite) / len(actes)
    for i, a in enumerate(actes):
        centre = gauche + pas * (i + 0.5)
        parts.append(f'<text class="axe" x="{centre:.1f}" y="{hauteur - 10}" text-anchor="middle">Acte {a}</text>')
        presents = [t for t in TYPES_NOEUD if t in stats[a]]
        debut = centre - (len(presents) * colonne + (len(presents) - 1) * ecart) / 2
        for j, t in enumerate(presents):
            s = stats[a][t]
            x0 = debut + j * (colonne + ecart)
            sommet = y(s["ennemis"])
            h = base - sommet
            r = min(4, h)
            chemin = (f"M{x0:.1f},{base:.1f} V{sommet + r:.1f} Q{x0:.1f},{sommet:.1f} {x0 + r:.1f},{sommet:.1f} "
                      f"H{x0 + colonne - r:.1f} Q{x0 + colonne:.1f},{sommet:.1f} {x0 + colonne:.1f},{sommet + r:.1f} V{base:.1f} Z")
            etendue = f"{s['min']}" if s["min"] == s["max"] else f"de {s['min']} à {s['max']}"
            bulle = (f"Acte {a}, {NOM_TYPE[t].lower()} : {nombre(s['ennemis'])} ennemi(s) par combat en moyenne, "
                     f"{etendue}, sur {s['combats']} combat{'s' if s['combats'] > 1 else ''}")
            parts.append(f'<g class="point"><path d="{chemin}" fill="{SERIE[t]}"/>'
                         f'<rect class="cible" x="{x0:.1f}" y="{haut}" width="{colonne}" height="{base - haut:.1f}"/>'
                         f'<title>{e(bulle)}</title></g>')
            parts.append(f'<text class="valeur" x="{x0 + colonne / 2:.1f}" y="{sommet - 4:.1f}" text-anchor="middle">'
                         f'{nombre(s["ennemis"])}</text>')
    return (f'<figure><figcaption>Ennemis par combat, par acte et type de combat</figcaption>{_legende()}'
            f'<svg viewBox="0 0 {largeur:.0f} {hauteur}" role="img" aria-label="Nombre moyen d\'ennemis par combat, par acte">'
            f'{"".join(parts)}</svg><p class="note">Moyenne sur les combats de l\'acte ; '
            f'survoler une colonne pour le minimum, le maximum et le nombre de combats.</p></figure>')


def _cellule_ennemis(c: Combat, noms: dict) -> list[str]:
    """Les colonnes par ennemi, une ligne par groupe d'ennemis identiques :
    nom (★ = champion), tier (« 1 → 3 » pour un promu), PV, dégâts, puis,
    depuis la vague 7, m, k, XP et or."""
    detaille = c.format != FORMAT_AVANT
    champs = (("id", "tier", "drawnTier", "hp", "damage")
              + (("m", "k", "xp", "gold", "champion") if detaille else ()))
    groupes: list[list] = []
    for en in c.ennemis:
        cle = tuple(en.get(ch) for ch in champs)
        for g in groupes:
            if g[0] == cle:
                g[1] += 1
                break
        else:
            groupes.append([cle, 1])
    colonnes: list[list[str]] = [[] for _ in range(8 if detaille else 4)]
    for cle, n in groupes:
        valeurs = dict(zip(champs, cle))
        etoile = " ★" if valeurs.get("champion") else ""
        colonnes[0].append(e(nom(noms, valeurs["id"])) + etoile + (f" ×{n}" if n > 1 else ""))
        colonnes[1].append(_tier_de(valeurs["tier"], valeurs["drawnTier"]))
        colonnes[2].append(nombre(valeurs["hp"], 0))
        colonnes[3].append(nombre(valeurs["damage"], 0))
        if detaille:
            colonnes[4].append(nombre(valeurs["m"], 2))
            colonnes[5].append(nombre(valeurs["k"], 0))
            colonnes[6].append(nombre(valeurs["xp"], 0))
            colonnes[7].append(nombre(valeurs["gold"], 0))
    return ["<br>".join(col) for col in colonnes]


def _tier_de(naturel: int | None, tire: int | None) -> str:
    """Le tier d'un ennemi, et celui sous lequel un promu est tiré ; un boss
    n'en a pas, et les formats d'avant les biomes ne disent que le premier."""
    if naturel is None:
        return "—"
    return e(naturel if tire in (None, naturel) else f"{naturel} → {tire}")


def _acte_de(c: Combat) -> str:
    """Le niveau de l'acte, sa boucle et sa place, au format des biomes ; la finale n'a pas de place."""
    if c.niveau_acte is None:
        return "—"
    ou = "finale" if c.place is None else f"place {c.place}"
    return f"{c.niveau_acte} (boucle {c.boucle}, {ou})"


def _issue(c: Combat) -> str:
    if c.outcome == "victory":
        return "victoire"
    if c.outcome == "defeat":
        return "<b>défaite</b>"
    return "<i>en cours</i>"


ENTETES_AVANT = ("Niv. ennemi", "×PV", "×Dégâts", "Places", "Prix / budget", "Puissance")
ENTETES_VAGUE_7 = ("m", "k", "XP", "Or", "Places", "m de l'acte", "Récompense")
ENTETES_BIOMES = ("m", "k", "XP", "Or", "Places", "Niveau de l'acte", "Récompense")
ENTETES = {FORMAT_AVANT: ENTETES_AVANT, FORMAT_VAGUE_7: ENTETES_VAGUE_7, FORMAT_BIOMES: ENTETES_BIOMES}


def tableau_combats(combats: list[Combat], noms: dict) -> str:
    """Le tableau des combats d'un acte. Ses colonnes suivent le format du
    journal : un acte n'en mélange pas deux, une run non plus."""
    format_acte = combats[0].format
    entetes = (("#", "Nœud", "Type", "Ennemis", "Tier", "PV", "Dégâts")
               + ENTETES[format_acte]
               + ("Issue", "Tours", "PV du héros", "Perdus", "Soins", "Pic"))
    lignes = []
    for i, c in enumerate(combats, 1):
        par_ennemi = _cellule_ennemis(c, noms)
        heros = (f"{nombre(c.hp_start, 0)} → {nombre(c.hp_end, 0)} / {nombre(c.max_hp, 0)}"
                 if c.hp_start is not None else "—")
        pic = c.pic_brut / c.max_hp if c.pic_brut is not None and c.max_hp else None
        pic_texte = f"{nombre(c.pic_brut, 0)} ({pourcent(pic)})" if pic is not None else "—"
        pertes = nombre(c.hp_lost, 0)
        if c.hp_paid:
            pertes += f" <span class=\"discret\">(dont {c.hp_paid} payés)</span>"
        if format_acte != FORMAT_AVANT:
            acte = _acte_de(c) if format_acte == FORMAT_BIOMES else nombre(c.m_acte, 2)
            propres = [*par_ennemi[4:], nombre(c.places, 0), acte, nombre(c.recompense, 0)]
        else:
            prix = f"{nombre(c.price, 0)} / {nombre(c.budget, 0)}" if c.price is not None else "—"
            propres = [nombre(c.enemy_level, 0), nombre(c.hp_mult, 2), nombre(c.dmg_mult, 2),
                       nombre(c.places, 0), prix, nombre(c.power_ratio, 2)]
        cellules = [i, e(c.node or "—"), NOM_TYPE.get(c.node_type, e(c.node_type)), *par_ennemi[:4], *propres,
                    _issue(c), nombre(c.turns, 0), heros, pertes, nombre(c.healed, 0), pic_texte]
        lignes.append(f'<tr class="type-{e(c.node_type)}">' + "".join(f"<td>{x}</td>" for x in cellules) + "</tr>")
    tete = "".join(f"<th>{h}</th>" for h in entetes)
    promu = ("1 → 3 : un promu, son tier puis celui sous lequel il est tiré ; m est sans sa hausse · "
             if format_acte == FORMAT_BIOMES else "")
    note = (f'<p class="note">★ champion d\'élite · {promu}m : le coefficient de l\'ennemi · '
            'k : les crans ajoutés aux effets doux · XP et or : sa part de la récompense du nœud.</p>'
            if format_acte != FORMAT_AVANT else "")
    return (f'<div class="defile"><table class="combats"><thead><tr>{tete}</tr></thead>'
            f'<tbody>{"".join(lignes)}</tbody></table></div>{note}')


def tableau_criteres(fin_acte: dict, cibles: dict | None, classe: str | None) -> str:
    acte = fin_acte.get("act")
    lignes, economie = [], []
    for critere in fin_acte.get("criteria", []):
        ident = critere.get("id")
        cellules = critere.get("cells") or {}
        if ident == "economy":
            for cle, libelle in ECONOMIE.items():
                if cle in cellules:
                    economie.append(f"{libelle} : <b>{nombre(cellules[cle].get('value'), 0)}</b>")
            offertes = [f"{RARETES.get(cle[len('offered_'):], cle[len('offered_'):])} {nombre(v.get('value'), 0)}"
                        for cle, v in cellules.items() if cle.startswith("offered_") and v.get("value")]
            if offertes:
                economie.append("raretés proposées : " + ", ".join(offertes))
            continue
        libelle, en_pourcent = CRITERES.get(ident, (ident, False))
        morceaux = []
        for cellule, mesure in cellules.items():
            valeur = mesure.get("value")
            texte = pourcent(valeur, 1) if en_pourcent else nombre(valeur, 2)
            v = mesure.get("verdict") or verdict(cibles, ident, cellule, valeur, acte, classe)
            pastille = f' <span title="{PASTILLE[v][1]}">{PASTILLE[v][0]}</span>' if v in PASTILLE else ""
            n = mesure.get("samples")
            echantillons = f' <span class="discret">(n={n})</span>' if n else ""
            morceaux.append(f"{e(CELLULES.get(cellule, cellule))} : <b>{texte}</b>{pastille}{echantillons}")
        lignes.append(f"<tr><th>{e(libelle)}</th><td>{' · '.join(morceaux)}</td></tr>")
    eco = f'<p class="economie">Économie de l\'acte : {" · ".join(economie)}</p>' if economie else ""
    return f'<table class="criteres"><tbody>{"".join(lignes)}</tbody></table>{eco}'


def _signe(n: int) -> str:
    return f"+{nombre(n, 0)}" if n > 0 else f"−{nombre(-n, 0)}"


def ligne_pv_hors_combat(sources: dict[str, dict]) -> str:
    morceaux = []
    for source, cumul in sources.items():
        details = [f"{_signe(cumul['rendus'])} PV"] if cumul["rendus"] else []
        if cumul["perdus"]:
            details.append(f"{_signe(-cumul['perdus'])} PV")
        if cumul["max"]:
            details.append(f"{_signe(cumul['max'])} PV max")
        if details:
            morceaux.append(f"{e(SOURCES_PV.get(source, source))} : <b>{', '.join(details)}</b>")
    if not morceaux:
        return ""
    return f'<p class="economie">PV hors combat : {" · ".join(morceaux)}</p>'


def _trous(evenements: list[dict]) -> str:
    seqs = [ev["seq"] for ev in evenements]
    manquants = sorted(set(range(1, max(seqs) + 1)) - set(seqs)) if seqs else []
    if not manquants:
        return "aucun"
    plages, debut = [], manquants[0]
    for a, b in zip(manquants, manquants[1:] + [None]):
        if b != a + 1:
            plages.append(f"{debut}" if debut == a else f"{debut} à {a}")
            debut = b
    return ", ".join(plages)


def _fin_de(fin: dict) -> str:
    """Comment la run finit ; gagnée, avec son score."""
    texte = f"{FIN_RUN.get(fin.get('cause'), fin.get('cause'))} à l'acte {fin.get('act')}"
    score = fin.get("score")
    return f"{texte}, {nombre(score.get('total'), 0)} points" if score else texte


def _resume_run(evenements: list[dict], noms: dict) -> dict:
    debut = next((ev for ev in evenements if ev["type"] == "run_start"), {})
    fin = next((ev for ev in reversed(evenements) if ev["type"] == "run_end"), None)
    return {
        "heros": nom(noms, debut.get("hero")), "classe": debut.get("hero"),
        "passif": nom(noms, debut.get("passive")), "version": debut.get("version") or "—",
        "pv": debut.get("maxHp"),
        "actes": max((ev.get("act") or 0 for ev in evenements), default=0),
        "fin": _fin_de(fin) if fin else "en cours ou interrompue",
        "evenements": len(evenements), "trous": _trous(evenements),
        "date": (debut.get("t") or evenements[0].get("t", ""))[:16].replace("T", " "),
    }


def section_run(run: str, evenements: list[dict], cibles: dict | None, noms: dict) -> str:
    r = _resume_run(evenements, noms)
    combats = combats_de(evenements)
    stats = stats_par_acte(combats)
    fins = {acte: ev for acte, ev in zip(actes_de(evenements), evenements) if ev["type"] == "act_end"}
    pv = pv_hors_combat(evenements)
    actes = sorted({c.act for c in combats} | set(fins))
    morceaux = [
        f'<section class="run" id="{e(run)}"><h2>{e(r["heros"])} — {e(r["date"])}</h2>',
        f'<p class="resume">Passif <b>{e(r["passif"])}</b> · version <b>{e(r["version"])}</b> · '
        f'{nombre(r["pv"], 0)} PV max au départ · {len(combats)} combats · fin : <b>{e(r["fin"])}</b> · '
        f'{r["evenements"]} événements, numéros manquants : {e(r["trous"])} · <code>{e(run)}</code></p>',
    ]
    if stats:
        morceaux.append('<div class="graphiques">' + graphique_stats(stats) + graphique_nombre(stats) + "</div>")
    for acte in actes:
        du_acte = [c for c in combats if c.act == acte]
        fin_acte = fins.get(acte)
        partiel = " <span class=\"discret\">(partiel)</span>" if fin_acte and fin_acte.get("partial") else ""
        if fin_acte is None:
            partiel = " <span class=\"discret\">(sans fin d'acte)</span>"
        morceaux.append(f"<h3>Acte {acte}{partiel}</h3>")
        if du_acte:
            morceaux.append(tableau_combats(du_acte, noms))
        if fin_acte:
            morceaux.append(tableau_criteres(fin_acte, cibles, r["classe"]))
        morceaux.append(ligne_pv_hors_combat(pv.get(acte, {})))
    morceaux.append("</section>")
    return "".join(morceaux)


STYLE = """
:root { color-scheme: light; --surface: #ffffff; --surface-2: #f6f6f4; --texte: #191919;
  --texte-2: #666666; --grille: #e4e4e0; --serie-1: #257de0; --serie-2: #f47230; --serie-3: #00b894; }
@media (prefers-color-scheme: dark) { :root { color-scheme: dark; --surface: #191919; --surface-2: #232323;
  --texte: #efefef; --texte-2: #9c9c9c; --grille: #333333; --serie-1: #338ced; --serie-2: #e76624; --serie-3: #00a888; } }
body { margin: 0 auto; max-width: 1500px; padding: 24px; background: var(--surface); color: var(--texte);
  font: 14px/1.45 system-ui, "Segoe UI", sans-serif; }
h1 { font-size: 22px; margin: 0 0 4px; } h2 { font-size: 18px; margin: 40px 0 4px; border-top: 1px solid var(--grille); padding-top: 20px; }
h3 { font-size: 15px; margin: 24px 0 8px; }
.discret, .note, .resume, figcaption + .legende { color: var(--texte-2); }
.note { font-size: 12px; margin: 4px 0 0; }
table { border-collapse: collapse; font-variant-numeric: tabular-nums; }
th, td { padding: 4px 8px; border-bottom: 1px solid var(--grille); text-align: left; vertical-align: top; }
thead th { position: sticky; top: 0; background: var(--surface-2); font-weight: 600; white-space: nowrap; }
.defile { overflow-x: auto; }
table.combats td { white-space: nowrap; }
tr.type-elite td:nth-child(3) { font-weight: 600; } tr.type-boss td:nth-child(3) { font-weight: 700; }
table.criteres { margin-top: 10px; } table.criteres th { font-weight: 600; white-space: nowrap; color: var(--texte-2); }
.economie { margin: 6px 0 0; color: var(--texte-2); }
.graphiques { display: flex; flex-wrap: wrap; gap: 24px; margin: 12px 0 4px; }
figure { margin: 0; flex: 1 1 520px; max-width: 760px; } figcaption { font-weight: 600; margin-bottom: 4px; }
svg { width: 100%; height: auto; overflow: visible; }
svg text { fill: var(--texte-2); font: 11px system-ui, "Segoe UI", sans-serif; }
svg .titre-panneau { fill: var(--texte); font-weight: 600; font-size: 12px; }
svg .valeur { fill: var(--texte); font-size: 11px; }
svg .grille { stroke: var(--grille); stroke-width: 1; }
svg .ligne { fill: none; stroke-width: 2; stroke-linejoin: round; stroke-linecap: round; }
svg .point circle:first-child { stroke: var(--surface); stroke-width: 2; }
svg .cible { fill: transparent; } svg .point:hover circle:first-child, svg .point:hover path { opacity: .8; }
.legende { display: flex; gap: 16px; font-size: 12px; margin-bottom: 4px; }
.cle i { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 6px; vertical-align: -1px; }
.sommaire td, .sommaire th { white-space: nowrap; }
code { font-size: 12px; color: var(--texte-2); }
"""


def rendre_page(runs: dict[str, list[dict]], cibles: dict | None, noms: dict) -> str:
    sections, sommaire = [], []
    for run, evenements in runs.items():
        r = _resume_run(evenements, noms)
        sommaire.append(
            f'<tr><td><a href="#{e(run)}">{e(r["heros"])}</a></td><td>{e(r["passif"])}</td><td>{e(r["version"])}</td>'
            f'<td>{e(r["date"])}</td><td>{r["actes"]}</td><td>{e(r["fin"])}</td><td>{r["evenements"]}</td></tr>')
        sections.append(section_run(run, evenements, cibles, noms))
    tous = [c for evs in runs.values() for c in combats_de(evs)]
    ensemble = ""
    if len(runs) > 1 and tous:
        stats = stats_par_acte(tous)
        ensemble = ('<section><h2>Toutes les runs ensemble</h2><p class="resume">Les combats de toutes les runs '
                    'mis en commun, quels que soient le héros et la version.</p><div class="graphiques">'
                    + graphique_stats(stats) + graphique_nombre(stats) + "</div></section>")
    verdicts = ("Les pastilles viennent du journal, ou sinon de <code>tool/run_journal/difficulty_targets.json</code>, "
                "avec la même règle que le jeu." if cibles else "Pas de fichier de cibles : pas de pastilles.")
    maintenant = dt.datetime.now().strftime("%d/%m/%Y %H:%M")
    return (
        '<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width, initial-scale=1">'
        f"<title>Journal de run — {len(runs)} run(s)</title><style>{STYLE}</style></head><body>"
        f"<h1>Journal de run — {len(runs)} run{'s' if len(runs) > 1 else ''}</h1>"
        f'<p class="discret">Page produite le {maintenant} par <code>tool/run_journal/analyse_journal.py</code>. '
        f"{verdicts} 🟢 dans la cible · 🟠 à la limite · 🔴 hors cible · ⚠️ alerte.</p>"
        '<table class="sommaire"><thead><tr><th>Héros</th><th>Passif</th><th>Version</th><th>Début</th>'
        f'<th>Actes</th><th>Fin</th><th>Événements</th></tr></thead><tbody>{"".join(sommaire)}</tbody></table>'
        f'{ensemble}{"".join(sections)}</body></html>'
    )


# --------------------------------------------------------------------------
# Ligne de commande


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Tableaux et graphiques des journaux de run.")
    parser.add_argument("chemins", nargs="*",
                        help="journaux .jsonl, exports .log, zips ou dossiers ; par défaut run_journal/ "
                             "du dépôt et le dossier du build release")
    parser.add_argument("-o", "--sortie", help="la page HTML à écrire ; par défaut run_journal/rapports/")
    parser.add_argument("--ouvrir", action="store_true", help="ouvrir la page dans le navigateur")
    args = parser.parse_args(argv)

    chemins = args.chemins or [p for p in (os.path.join(RACINE, "run_journal"), DOSSIER_RELEASE)
                               if os.path.isdir(p)]
    absents = [p for p in chemins if not os.path.exists(p)]
    if absents:
        print("Introuvable : " + ", ".join(absents), file=sys.stderr)
        return 2
    runs = collecter(chemins)
    if not runs:
        print("Aucun événement de journal dans : " + ", ".join(chemins), file=sys.stderr)
        return 1

    cibles = lire_cibles(os.path.join(RACINE, "tool", "run_journal", "difficulty_targets.json"))
    page = rendre_page(runs, cibles, lire_noms(RACINE))
    sortie = args.sortie or os.path.join(
        RACINE, "run_journal", "rapports", f"rapport_{dt.datetime.now():%Y-%m-%d_%H-%M-%S}.html")
    os.makedirs(os.path.dirname(os.path.abspath(sortie)), exist_ok=True)
    with open(sortie, "w", encoding="utf-8") as f:
        f.write(page)
    print(f"{len(runs)} run(s) lue(s) -> {sortie}")
    if args.ouvrir:
        webbrowser.open("file:///" + os.path.abspath(sortie).replace(os.sep, "/"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
