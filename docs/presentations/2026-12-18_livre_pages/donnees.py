"""Écrit dans la page la carte de l'acte, les cartes du deck, les reliques et les pictogrammes des statistiques.

    python donnees.py

- Les lieux, en HTML, entre <!--LIEUX--> et <!--FIN_LIEUX--> : une balise <img> par lieu, son chemin
  en toutes lettres (le panneau de prévisualisation ne charge que ceux-là).
- Les balises des images de cartes, en toutes lettres elles aussi, entre /*IMAGES*/ et /*FIN_IMAGES*/.
- Les nœuds, les sentiers, les cartes (nom, coût, texte, lus dans `assets/data/cards/`) et les reliques
  (nom, rareté, déclencheur, effet, lus dans `assets/data/relics/`), entre
  /*DONNEES*/ et /*FIN*/.
"""
import json
import re
from pathlib import Path

ICI = Path(__file__).resolve().parent
CARDS = ICI.parents[2] / "assets" / "data" / "cards"
RELICS = ICI.parents[2] / "assets" / "data" / "relics"
# les reliques du Paladin, dans l'ordre où il les trouve ; chacune a son dessin dans img/ (reliques.py)
# les pictogrammes de la page des statistiques (statistiques.py)
STATS = [{"img": f"img/stat_{k}.png"} for k in ("pv", "mana", "puissance", "maitrise", "chance", "critique", "passif")]
RELIQUES = ["iron_talisman", "regen_ring", "vampiric_fang", "phoenix_feather", "crown_kings"]
NOMS = {"combat": "Combat", "elite": "Combat d'élite", "shop": "La boutique", "rest": "Un repos", "event": "Un événement"}
BOSS = {"mere_araignees": "La Mère des araignées", "roi_slimes": "Le Roi des slimes", "seigneur_cornu": "Le Seigneur cornu"}
# le deck du Paladin au quatrième étage : son deck de départ (Régénération d'Armure), puis trois cartes gagnées
DECK = ["strike_basic", "defend_basic", "concentration", "fortify", "bulwark", "heavy_strike", "sweep", "shield_burst"]
# ce que les combats de la maquette font gagner, dans l'ordre
GAINS = ["quick_attack", "bastion", "iron_wall"]
ART = {"strike_basic", "defend_basic", "concentration"}  # les cartes qui ont un art, montrées en commune


def bouton(n, l, h):
    style = f'left:{n["px"] / l * 100:.3f}%;top:{n["py"] / h * 100:.3f}%'
    if n["type"] == "boss":
        return (f'<button type="button" class="lieu boss" data-id="{n["id"]}" style="{style}" aria-label="{BOSS[n["boss"]]}">'
                f'<span class="halo"></span><span class="tete"><img src="img/tete_{n["boss"]}.png" alt=""></span>'
                f'<span class="rec"><img src="img/rec_{n["recompense"]}.png" alt=""></span></button>')
    return (f'<button type="button" class="lieu" data-id="{n["id"]}" style="{style}" aria-label="{NOMS[n["type"]]}">'
            f'<span class="halo"></span><img class="pic" src="img/picto_{n["type"]}.png" alt=""><span class="sceau"></span></button>')


def carte(cid):
    d = json.loads(next(CARDS.rglob(f"{cid}.json")).read_text(encoding="utf-8"))
    img = f"img/cartes/{cid}_commune.png" if cid in ART else f"img/cartes/{cid}.png"
    assert (ICI / img).exists(), img
    return {"id": cid, "nom": d["name_fr"], "texte": d["description_fr"], "img": img, "art": cid in ART}


def relique(rid):
    d = json.loads((RELICS / f"{rid}.json").read_text(encoding="utf-8"))
    img = f"img/relique_{rid}.png"
    assert (ICI / img).exists(), img
    return {"id": rid, "nom": d["name_fr"], "texte": d["description_fr"], "rarete": d["rarity"], "declencheur": d["trigger"], "img": img}


def remplacer(s, debut, fin, contenu):
    s, n = re.subn(re.escape(debut) + r".*?" + re.escape(fin), lambda _: debut + contenu + fin, s, flags=re.S)
    if n != 1:
        raise SystemExit(f"marqueurs {debut} {fin} introuvables dans index.html")
    return s


def main():
    c = json.loads((ICI / "carte.json").read_text(encoding="utf-8"))
    cartes = {cid: carte(cid) for cid in DECK + GAINS}
    reliques = [relique(r) for r in RELIQUES]
    page = ICI / "index.html"
    s = page.read_text(encoding="utf-8")
    s = remplacer(s, "<!--LIEUX-->", "<!--FIN_LIEUX-->",
                  "\n" + "\n".join("            " + bouton(n, c["largeur"], c["hauteur"]) for n in c["noeuds"]) + "\n")
    imgs = "{\n" + ",\n".join(f"    '{k["img"]}': '<img src=\"{k["img"]}\" alt=\"\">'" for k in list(cartes.values()) + reliques + STATS) + "\n  }"
    s = remplacer(s, "/*IMAGES*/", "/*FIN_IMAGES*/", imgs)
    donnees = dict(entree=c["entree"], noeuds=c["noeuds"], sentiers=c["sentiers"], cartes=cartes, deck=DECK, gains=GAINS, reliques=reliques)
    s = remplacer(s, "/*DONNEES*/", "/*FIN*/", json.dumps(donnees, ensure_ascii=False, separators=(",", ":")))
    page.write_text(s, encoding="utf-8")
    print(len(c["noeuds"]), "lieux,", len(cartes), "cartes,", len(reliques), "reliques")


if __name__ == "__main__":
    main()
