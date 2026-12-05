"""Maquettes des questions P de la vague 6 (le tier 3, prerequis 3 de sa fiche), en 1080p.

    python maquettes_tier3.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient <nom>.png (calque Creature) et <nom>_ombre.png (calque Ombre) : les seize ennemis des
tiers 1 et 2 copies de assets/data/enemies/<id>/sprite.png et sprite_shadow.png (noms courts de
maquettes_tier1.py et maquettes_tier2.py), et les sept du tier 3 exportes de art_src/sprites/<famille>/tier_3/ par
art_src/tools/export_jeu.py (--calques Créature, puis --calques Ombre ; noms : orc, faucheuse, necromancien,
chevalier, sorciere, ogre, gargouille_pierre, gargouille_eveillee).

Tout le dessin vient de maquettes_questions_p.py (vague 5), qui reprend maquettes_tier2.py et maquettes_tier1.py.
Deux mesures relues dans le code de main le 05/12/2026 et portees ici :
  - l'arc de B184 (lib/game/systems/arc_layout.dart) : quand deux voisins se touchent, les places extremes restent,
    les ecarts s'ajustent, les pieds sur l'ellipse ;
  - le facteur de hauteur k de l'arc (meme fichier, _heightFactor) : le haut des pastilles reste sous la garde de
    56 ; la pile mesure 147 au-dessus de la couronne. Les sprites du tier 3, hauts de 300 a 360, le declenchent :
    toute la scene est alors reduite d'un meme k.
Ce qui n'existe pas encore dans le jeu est une proposition : l'encoche du seuil sur la barre, l'icone d'une phase
(💢 la rage, 👁️ l'eveil) dans la ligne des statuts, le texte flottant du passage, la ligne de la fiche. Les valeurs
sont celles que la question des valeurs recommande, a l'acte 11, niveau 8. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SPRITES_ARG, OUT_ARG = sys.argv[1:3]
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-04_vague_5_questions_p"))
sys.argv = [sys.argv[0], SPRITES_ARG, OUT_ARG]

import maquettes_questions_p as qp  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

t, m2 = qp.t, qp.m2
W, H = t.W, t.H
ACT, LVL = 11, 8
LABEL = f"Acte {ACT} - Niveau : {LVL}"
STACK = 147
HERO = dict(hp=118, max=140)   # un heros de niveau 8, valeur d'exemple
RED, DMG, GREEN, AMBER = t.RED, t.DMG, t.GREEN, t.AMBER
QUICK, ATTACK, HEAVY, DEVAST, BUFF, DEFEND = qp.QUICK, qp.ATTACK, qp.HEAVY, qp.DEVAST, qp.BUFF, m2.DEFEND
GEL_C, POISON_C, WEAK_C = t.LBLUE, m2.POISON_C, qp.WEAK_C
RAGE_C = (255, 110, 64)
m2.MARKS[3] = Image.open(os.path.join(t.REPO, "assets", "data", "tier_marks", "tier_3.png")).convert("RGBA").resize((24, 24), Image.NEAREST)


# --- les valeurs recommandees (Q7), a l'acte 1, niveau 1 ----------------------------------------------------------

VALUES = {
    # cle : (nom, PV, degats de base, critique %, porte un effet, intentions en clair)
    "orc": ("Orc Furieux", 50, 8, 15, True, "Attaque 8, puis Puissance +2 (cumulable), puis Attaque 12"),
    "faucheuse": ("Squelette faucheuse", 34, 10, 15, True, "Fauche 10 + Faiblesse 1 (2 tours), puis Fauche 14"),
    "necromancien": ("Nécromancien novice", 26, 7, 10, True, "Invoque un Squelette s'il n'en a pas ; sinon, Trait d'ombre 7"),
    "chevalier": ("Chevalier déchu", 40, 9, 15, True, "Taille 9, puis Armure +12, puis Frappe perçante 11 (ignore l'armure)"),
    "sorciere": ("Sorcière des marais", 28, 6, 10, True, "Maléfice 6 + Poison 3 (3 tours), puis Maléfice 6 + Gel 2"),
    "ogre": ("Ogre bourrin", 60, 10, 15, True, "Massue 10, Massue 10, Frappe énorme 16 ; sous 50 % de ses PV, la rage : Massue 13, puis Frappe énorme 20"),
    "gargouille": ("Gargouille animée", 44, 9, 10, True, "En pierre : Armure +12, puis Coup de pierre 9 ; sous 50 % de ses PV, l'éveil : Griffes 6×2, puis Griffes 6×2"),
}
SQUELETTE = ("Squelette", 22, 8, 10, True)


def price(hp, dmg, crit, effect, tier=3):
    """EncounterSystem.calculateCombatRating a l'acte 1, niveau 1 (B58, B130)."""
    return tier * 15 + hp / 4 + dmg * 2 * (1 + crit / 100) + (6 if effect else 0)


def xp_gold(p):
    xp = int(p // 5) * 5
    return xp, 5 + xp // 5


def value_rows():
    sq = price(*SQUELETTE[1:], tier=2)
    rows = []
    for key, (name, hp, dmg, crit, effect, intents) in VALUES.items():
        p = price(hp, dmg, crit, effect)
        extra = ""
        if key == "necromancien":
            extra = f" + {sq:.1f} (son Squelette, B175)"
            p += sq
        xp, gold = (100, 25) if key == "orc" else xp_gold(p)
        rows.append(dict(key=key, name=name, hp=hp, dmg=dmg, crit=crit, intents=intents, price=p, extra=extra, xp=xp, gold=gold))
    return rows


# --- les ennemis, a l'acte 11 -----------------------------------------------------------------------------------

def mt(base):
    return qp.might_of(base, ACT, LVL)


def atk(v, base, hits=1, bonus=0):
    return qp.attack_pip(qp.eff(v, base, mt(base) + bonus, hits=hits), hits)


def hp(base):
    return qp.hp_of(base, ACT, LVL)


t.ENEMIES.update({
    "orc": dict(sprite="orc", name="Orc Furieux", hp=50, tier=3, pips=[atk(8, 8)]),
    "faucheuse": dict(sprite="faucheuse", name="Squelette faucheuse", hp=34, tier=3,
                      pips=[atk(10, 10), ("trending_down_r", WEAK_C, "1")]),
    "necromancien": dict(sprite="necromancien", name="Nécromancien novice", hp=26, tier=3,
                         pips=[("group_add", BUFF, "+1")]),
    "chevalier": dict(sprite="chevalier", name="Chevalier déchu", hp=40, tier=3, pips=[atk(9, 9)]),
    "sorciere": dict(sprite="sorciere", name="Sorcière des marais", hp=28, tier=3,
                     pips=[atk(6, 6), ("science_r", POISON_C, "3")]),
    "ogre": dict(sprite="ogre", name="Ogre bourrin", hp=60, tier=3, pips=[atk(10, 10)]),
    "garg_pierre": dict(sprite="gargouille_pierre", name="Gargouille animée", hp=44, tier=3,
                        pips=[("shield", DEFEND, "+12")]),
    "garg_eveil": dict(sprite="gargouille_eveillee", name="Gargouille animée", hp=44, tier=3, pips=[atk(6, 9, hits=2)]),
})
t.ENEMIES["squelette"]["pips"] = [atk(8, 8), ("trending_down_r", WEAK_C, "1")]
t.ENEMIES["squelette"]["tier"] = 2


def place_b184(ents):
    """arc_layout.dart:placeOnArc avec B184, sans la bande d'un petit ecran (770)."""
    n, low, high = len(ents), 960 - 770, 960 + 770
    step = 32.0 if n <= 5 else 128 / (n - 1)
    while step >= 12:
        angles = [(i - (n - 1) / 2) * step * math.pi / 180 for i in range(n)]
        xs = [960 + 760 * math.sin(a) for a in angles]
        needs = [ents[i]["right"] + ents[i + 1]["left"] + 24 for i in range(n - 1)]
        touching = any(xs[i + 1] - xs[i] < needs[i] for i in range(n - 1))
        places = xs
        if touching:
            slack = (xs[-1] - xs[0] - sum(needs)) / (n - 1) if n > 1 else 0
            if slack < 0:
                break
            places = [xs[0]]
            for i in range(n - 1):
                places.append(places[-1] + needs[i] + slack)
        if places[0] - ents[0]["left"] >= low and places[-1] + ents[-1]["right"] <= high:
            if touching:
                return [(x, 830 - 300 * math.sqrt(1 - max(-1, min(1, (x - 960) / 760)) ** 2)) for x in places]
            return [(xs[i], 830 - 300 * math.cos(angles[i])) for i in range(n)]
        step -= 1
    total = sum(e["left"] + e["right"] for e in ents) + 24 * (n - 1)
    cur, feet = 960 - total / 2, []
    for e in ents:
        x = cur + e["left"]
        u = max(-1, min(1, (x - 960) / 760))
        feet.append((x, 830 - 300 * math.sqrt(1 - u * u)))
        cur += e["left"] + e["right"] + 24
    return feet


t.place_on_arc = place_b184
Base = qp.Scene


class Scene(Base):
    """La scene de la vague 5 a l'acte 11 : l'arc de B184, le facteur de hauteur, l'encoche du seuil."""

    def __init__(self, board, hero=None, label=LABEL):
        hero = dict(HERO, **(hero or {}))
        for e in board:
            spec = t.ENEMIES[e["kind"]]
            e.setdefault("hpmax", hp(spec["hp"]))
            if "pct" in e:
                e["hp"] = round(e["hpmax"] * e["pct"])
        super().__init__(board, hero, label)
        k = min(1.0, min((e["fy"] - t.GUARD - STACK) / e["m"]["height"] for e in self.board))
        self.k = k
        if k < 1:
            for e in self.board:
                size = (round(e["body"].width * k), round(e["body"].height * k))
                e["body"] = e["body"].resize(size, Image.NEAREST)
                e["shadow"] = e["shadow"].resize(size, Image.NEAREST)
                m = e["m"]
                e["m"] = {key: round(v * k) for key, v in m.items()}
                e["crown"] = (e["fx"], e["fy"] - e["m"]["height"])

    def enemy(self, e):
        super().enemy(e)
        if e.get("notch") and not e.get("inspect"):
            notch(self.canvas, e["crown"][0] - 88, e["bar_top"], 176, 26, e["notch"])


def notch(canvas, left, top, width, height, frac):
    """Proposition : l'encoche du seuil, deux traits courts sur les bords de la barre, qui laissent passer le texte
    des PV au milieu, et une pointe sous la barre."""
    x = round(left + width * frac)
    d = ImageDraw.Draw(canvas)
    seg = max(4, round(height * 0.22))
    for y0, y1 in ((top - 1, top + seg), (top + height - 1 - seg, top + height)):
        d.rectangle([x - 2, y0, x + 2, y1], fill=(10, 8, 14, 255))
        d.rectangle([x - 1, y0 + 1, x + 1, y1 - 1], fill=(255, 236, 179, 255))
    tip = top + height + 2
    d.polygon([(x, tip), (x - 7, tip + 9), (x + 7, tip + 9)], fill=(10, 8, 14, 255))
    d.polygon([(x, tip + 2), (x - 5, tip + 8), (x + 5, tip + 8)], fill=(255, 236, 179, 255))


qp.Scene = Scene
e_ = qp.e_
save = qp.save


def sheet_notch(box, frac, s=1):
    """L'encoche sur la barre de la fiche (enemy_sheet_panel.dart : la barre a 44 du haut, 280 de large, 20 de haut)."""
    def draw(canvas):
        notch(canvas, box[0] + 15 * s, box[1] + 44 * s, 280 * s, 20 * s, frac)
    return draw


def panel(infos, heads, s=2, gap=40, notches=None):
    """qp.sheet_panel, avec l'encoche du seuil sur la barre des fiches dont [notches] donne la fraction."""
    probe = Image.new("RGBA", (3000, 3000), (0, 0, 0, 0))
    boxes = [qp.sheet(probe, 0, 0, i, s) for i in infos]
    head = 54
    width = sum(b[2] - b[0] for b in boxes) + gap * (len(infos) + 1)
    height = max(b[3] - b[1] for b in boxes) + gap * 2 + head
    out = Image.new("RGBA", (width, height), qp.BG)
    d = ImageDraw.Draw(out)
    x = gap
    for k, (info, b) in enumerate(zip(infos, boxes)):
        d.text((x, gap + 16), heads[k], font=t.f(26), fill=AMBER + (255,), anchor="lm")
        qp.sheet(out, x, gap + head, info, s)
        if notches and notches[k]:
            sheet_notch((x, gap + head), notches[k], s)(out)
        x += (b[2] - b[0]) + gap
    return out


# --- les fiches -----------------------------------------------------------------------------------------------

def ogre_sheet(opt, pct=1.0, rage=False, draw=False):
    base, m = 10, mt(10)
    mass, frap = qp.eff(10, base, m), qp.eff(16, base, m)
    r_mass, r_frap = qp.eff(13, base, m), qp.eff(20, base, m)
    mx = hp(60)
    if rage:
        pip, name, v = qp.attack_pip(r_mass), "Massue", r_mass
    else:
        pip, name, v = qp.attack_pip(mass), "Massue", mass
    rule = None
    if not rage:
        if opt == "a":
            rule = f"Sous 50 % de ses PV, la rage : Massue {r_mass}, puis Frappe énorme {r_frap}."
        elif opt == "b":
            rule = "Enrage quand ses PV tombent sous la moitié."
    else:
        rule = (f"💢 En rage : Massue {r_mass}, puis Frappe énorme {r_frap}." if opt == "a" else "💢 En rage.")
        if draw:
            rule = (f"💢 En rage, choisit au hasard : Massue {r_mass} (2 chances sur 3) ou Frappe énorme {r_frap} (1 sur 3).")
    sentence = f"Attaquera le héros avec {name}, pour {v} dégâts."
    return dict(title="OGRE BOURRIN", level=f"Niv. {LVL}", hp=round(mx * pct), max=mx, armor=0, might=m,
                pips=[pip], intent_name=name, sentence=sentence, rule=rule, lang="fr")


def garg_sheet(opt, pct=1.0, awake=False):
    base, m = 9, mt(9)
    mx = hp(44)
    claw = qp.eff(6, base, m, hits=2)
    stone = qp.eff(9, base, m)
    if awake:
        pip, name = qp.attack_pip(claw, 2), "Griffes"
        sentence = f"Attaquera le héros avec Griffes, 2 fois, pour {claw} dégâts par coup."
        rule = f"👁️ Éveillée : Griffes {claw}×2, à chaque tour." if opt == "a" else "👁️ Éveillée."
    else:
        pip, name = ("shield", DEFEND, "+12"), "Armure"
        sentence = "Gagnera 12 d'Armure."
        rule = {"a": f"Sous 50 % de ses PV, l'éveil : Griffes {claw}×2, à chaque tour.",
                "b": "S'éveille quand ses PV tombent sous la moitié.", "c": None}[opt]
    return dict(title="GARGOUILLE ANIMÉE", level=f"Niv. {LVL}", hp=round(mx * pct), max=mx, armor=0, might=m,
                pips=[pip], intent_name=name, sentence=sentence, rule=rule, lang="fr")


def necro_sheet(n_sq, cap=1):
    base, m = 7, mt(7)
    mx = hp(26)
    shadow = qp.eff(7, base, m)
    if n_sq < cap:
        pips, name = [("group_add", BUFF, "+1")], "Invocation"
        sentence = f"Invoquera un Squelette à ses côtés (il en a {n_sq} sur {cap})."
    else:
        pips, name = [qp.attack_pip(shadow)], "Trait d'ombre"
        sentence = f"Attaquera le héros avec Trait d'ombre, pour {shadow} dégâts."
    rule = ("Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre " if cap == 1
            else "Invoque tant qu'il a moins de deux Squelettes ; sinon, Trait d'ombre ") + f"{shadow}."
    return dict(title="NÉCROMANCIEN NOVICE", level=f"Niv. {LVL}", hp=mx, max=mx, armor=0, might=m, pips=pips,
                intent_name=name, sentence=sentence, rule=rule, lang="fr")


def orc_sheet(opt, turn):
    base, m = 8, mt(8)
    mx = hp(50)
    if opt == "a":
        bonus = [0, 0, 2][turn - 1]
        if turn == 2:
            pips, name, sentence = [("trending_up", BUFF, "+2")], "Puissance", "Gagnera 2 de Puissance, pour le reste du combat."
        else:
            v = qp.eff([8, 0, 12][turn - 1], base, m + bonus)
            pips, name, sentence = [qp.attack_pip(v)], "Attaque", f"Attaquera le héros pour {v} dégâts."
        traits = None
    else:
        bonus = turn
        v = qp.eff([8, 12, 8][turn - 1], base, m + bonus)
        pips, name, sentence = [qp.attack_pip(v)], "Attaque", f"Attaquera le héros pour {v} dégâts."
        traits = [(f"😡 Fureur +{bonus}", "+1 Puissance au début de chacun de ses tours, pour tout le combat.")]
    return dict(title="ORC FURIEUX", level=f"Niv. {LVL}", hp=mx, max=mx, armor=0, might=m + bonus, pips=pips,
                intent_name=name, sentence=sentence, traits=traits, lang="fr")


# --- Q1 : la lignee de la Faucheuse ------------------------------------------------------------------------------

def q1():
    sc = Scene([e_("squelette"), e_("faucheuse"), e_("orc")])
    sc.render()
    save(sc.canvas, "q1_a_ensemble", (0, 40, W, 820))
    sc = Scene([e_("chevalier"), e_("faucheuse"), e_("orc")])
    sc.render()
    save(sc.canvas, "q1_b_seule", (0, 40, W, 820))
    return sc.k


# --- Q2 : comment une phase se lit -------------------------------------------------------------------------------

RAGE = ("💢", "", RAGE_C)
EVEIL = ("👁️", "", RAGE_C)


def q2():
    out = {}
    board_kw = dict(chevalier=e_("chevalier"), sorciere=e_("sorciere"))
    for opt in "abc":
        ogre = e_("ogre", inspect=True, pct=0.62)
        sc = Scene([board_kw["chevalier"].copy(), ogre, board_kw["sorciere"].copy()])
        sc.render(inspect_sheet=ogre_sheet(opt, 0.62))
        if opt == "a":
            sheet_notch(sc.sheet_box, 0.5)(sc.canvas)
        save(sc.canvas, f"q2_{opt}_ecran")
        out[opt] = sc.k
    # le passage : avant, puis le coup qui fait passer sous le seuil
    for variant, has_notch in (("a", True), ("bc", False)):
        nt = 0.5 if has_notch else None
        o1 = dict(pct=0.56, notch=nt)
        o2 = dict(pct=0.44, notch=nt, statuses=[RAGE])
        avant = qp.frame([e_("chevalier"), e_("ogre", **o1), e_("sorciere")], None, label=LABEL, focus=1)
        apres = qp.frame([e_("chevalier"), e_("ogre", **o2), e_("sorciere")], None,
                         [(1, 0, -60, "💢 Rage !", RAGE_C, 30), (1, 30, 0, "-41", DMG, 26)], label=LABEL, focus=1)
        qp.seq(f"q2_ogre_{variant}", [avant, apres], ["Avant : 56 % de ses PV", "Votre coup : 44 %, il enrage"], (0, 1))
        g1 = dict(pct=0.56, notch=nt, veil=0.0)
        g2 = dict(pct=0.44, notch=nt, statuses=[EVEIL])
        avant = qp.frame([e_("chevalier"), e_("garg_pierre", **g1), e_("sorciere")], None, label=LABEL, focus=1)
        apres = qp.frame([e_("chevalier"), e_("garg_eveil", **g2), e_("sorciere")], None,
                         [(1, 0, -150, "👁️ Éveil !", RAGE_C, 30), (1, 30, 10, "-26", DMG, 26)], label=LABEL, focus=1)
        qp.seq(f"q2_gargouille_{variant}", [avant, apres], ["Avant : en pierre", "Votre coup : elle s'éveille"], (0, 1))
    # les fiches, avant et apres le passage, pour chaque option
    for opt in "abc":
        nt = [0.5, None] if opt == "a" else None
        save(panel([ogre_sheet(opt, 0.62), ogre_sheet(opt, 0.44, rage=True)], ["Avant", "En rage"], notches=nt),
             f"q2_fiches_ogre_{opt}")
        save(panel([garg_sheet(opt, 0.62), garg_sheet(opt, 0.44, awake=True)], ["En pierre", "Éveillée"], notches=nt),
             f"q2_fiches_gargouille_{opt}")
    return out


# --- Q3 : l'intention deja annoncee quand le seuil tombe ----------------------------------------------------------

def q3():
    base, m = 10, mt(10)
    mass, r_mass, r_frap = qp.eff(10, base, m), qp.eff(13, base, m), qp.eff(20, base, m)
    p_mass, p_rmass, p_rfrap = qp.attack_pip(mass), qp.attack_pip(r_mass), qp.attack_pip(r_frap)
    board = lambda **kw: [e_("chevalier"), e_("ogre", notch=0.5, **kw), e_("sorciere")]  # noqa: E731
    f1 = qp.frame(board(pct=0.56, pips=[p_mass]), None, label=LABEL, focus=1)
    for opt in "ab":
        shown = p_mass if opt == "a" else p_rmass
        hit = mass if opt == "a" else r_mass
        nxt = p_rmass if opt == "a" else p_rfrap
        f2 = qp.frame(board(pct=0.44, pips=[shown], statuses=[RAGE]), None,
                      [(1, 0, -60, "💢 Rage !", RAGE_C, 30)], label=LABEL, focus=1)
        f3 = qp.frame(board(pct=0.44, pips=[nxt], statuses=[RAGE], dy=50), dict(hp=118 - hit),
                      [("hero", 0, -20, f"-{hit}", DMG, 26)], label=LABEL, focus=1)
        heads = ["Il annonce Massue", "Votre coup : la rage" + (" ; l'annonce reste" if opt == "a" else " ; l'annonce change"),
                 f"Son tour : {hit}, puis l'annonce suivante"]
        qp.seq(f"q3_{opt}", [f1, f2, f3], heads, (1,))
    return mass, r_mass, r_frap


# --- Q4 et Q5 : le choix d'intention, les Squelettes du Necromancien ----------------------------------------------

def q4():
    save(panel([necro_sheet(0), necro_sheet(1)],
                        ["Sans Squelette", "Son Squelette debout"]), "q4_a_necromancien")
    save(panel([ogre_sheet("a", 0.44, rage=True), ogre_sheet("a", 0.44, rage=True, draw=True)],
                        ["(a) la rage en cycle", "(b) la rage tirée"]), "q4_b_ogre")


def q5():
    sq = dict(pips=[atk(8, 8), ("trending_down_r", WEAK_C, "1")])
    necro_atk = dict(pips=[atk(7, 7)])
    sc = Scene([e_("chevalier"), e_("necromancien", **necro_atk), e_("squelette", **sq), e_("ogre"), e_("sorciere")])
    sc.render()
    save(sc.canvas, "q5_a_un", (0, 40, W, 820))
    ka = sc.k
    sc = Scene([e_("squelette", **sq), e_("necromancien", **necro_atk), e_("squelette", **sq), e_("chevalier"), e_("ogre")])
    sc.render()
    save(sc.canvas, "q5_b_deux", (0, 40, W, 820))
    save(panel([necro_sheet(1, cap=1), necro_sheet(2, cap=2)],
                        ["(a) un Squelette", "(b) deux Squelettes"]), "q5_fiches")
    return ka, sc.k


# --- Q6 : la signature de l'Orc ----------------------------------------------------------------------------------

def q6():
    for opt in "ab":
        save(panel([orc_sheet(opt, n) for n in (1, 2, 3)],
                            ["Son 1er tour", "Son 2e tour", "Son 3e tour"]), f"q6_{opt}")


if __name__ == "__main__":
    os.makedirs(OUT_ARG, exist_ok=True)
    print("k q1", q1())
    print("k q2", q2())
    print("q3", q3())
    q4()
    print("k q5", q5())
    q6()
    for r in value_rows():
        print(r)
