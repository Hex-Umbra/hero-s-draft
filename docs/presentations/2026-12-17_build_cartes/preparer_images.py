"""Les images de la page « Le build du Paladin, avec le nouvel art des cartes » (17/12/2026).

Le décor, le feu, les flammes et les héros sont repris tels quels de la page
« L'écran du build, en F3 » (2026-12-17_ecran_build_f3).

Les cartes du build du Paladin (les lots de ses trois passifs et les cartes neutres)
sont dessinées avec le cadre validé de la planche des sept cartes
(2026-12-17_sept_cartes, la fonction carte() de 2026-12-16_echelle_pixel_cartes) :
- la Frappe, la Défense et Concentration ont leur art, celui du Paladin, aux cinq
  raretés (img/cartes/<id>_<rareté>.png) ; au départ, elles sont communes ;
- les autres cartes n'ont pas encore d'art (§17.6 de la direction artistique) : même
  cadre, en commune, et la fenêtre reste vide ; la page y écrit le texte de la carte.

    python docs/presentations/2026-12-17_build_cartes/preparer_images.py
"""
import json
import os
import shutil
import sys
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
PRES = ICI.parent
DATA = ICI.parents[2] / "assets" / "data"
IMG = ICI / "img"
CARTES = IMG / "cartes"
REPRIS = ["decor_foret.png", "feu_bas.png", "berserker_assis.png", "mage_assise.png", "paladin_adosse.png",
          "paladin_face.png", "mage_face.png", "berserker_face.png"] + [f"flamme_{i}.png" for i in range(1, 6)]

sys.path.insert(0, str(PRES / "2026-12-16_echelle_pixel_cartes"))
sys.path.insert(0, str(PRES / "2026-12-17_concentration_serie"))
import serie  # noqa: E402

M = serie.S.M
ladder = M.ladder
PALIERS = ("commune", "peu_commune", "rare", "epique", "legendaire")
# Les cartes qui ont un art : l'id du jeu, la clé de la planche, le dossier de la série (le Paladin).
ART = {"strike_basic": ("strike_paladin", "frappe_paladin"), "defend_basic": ("defend_paladin", "defense_paladin"),
       "concentration": ("concentration", "concentration")}
ECHELLE = 1.2  # la carte du jeu à 1,2 : 187 x 254, nette sur un écran de 1920


def lire(p: Path) -> dict:
    return json.loads(p.read_text(encoding="utf-8"))


def cartes_du_paladin() -> list[Path]:
    """Les cartes neutres et celles des lots des passifs du Paladin."""
    neutres = [p for p in (DATA / "cards").glob("*.json") if lire(p)["type"] != "status"]
    lots = [q for p in (DATA / "passives").glob("*.json") if "paladin" in lire(p).get("classes", [])
            for q in (DATA / "cards" / p.stem).glob("*.json")]
    return sorted(neutres + lots)


def main() -> None:
    IMG.mkdir(exist_ok=True)
    CARTES.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copy2(PRES / "2026-12-17_ecran_build_f3" / "img" / nom, IMG / nom)
    n = 0
    for p in cartes_du_paladin():
        d = lire(p)
        if p.stem in ART:
            cle, serie_ = ART[p.stem]
            for r, palier in enumerate(PALIERS):
                art = Image.open(PRES / f"2026-12-17_{serie_}_serie" / f"{serie_}_{palier}.png").convert("RGB")
                M.a_l_echelle(M.carte(cle, r, image=art), ECHELLE).save(CARTES / f"{p.stem}_{palier}.png", optimize=True)
                n += 1
            continue
        # Sans art : le cadre de la commune, la fenêtre d'un ton clair du fond, sans les pastilles d'effet.
        M.DATA[p.stem] = dict(title=d["name_fr"].upper(), type=d["type"], cost=d.get("cost", 0), exhaust=d.get("isExhaust", False), effects=[])
        voile = ladder.mix(M.SUPPORT[0]["veil"], M.pilot_cards.TYPES[d["type"]][1], 0.26)
        fenetre = Image.new("RGB", (120, 96), ladder.mix(voile, (255, 255, 255), 0.55))
        M.a_l_echelle(M.carte(p.stem, 0, neutre=True, image=fenetre), ECHELLE).save(CARTES / f"{p.stem}.png", optimize=True)
        n += 1
    print(len(REPRIS), "images et", n, "cartes dans", IMG)


if __name__ == "__main__":
    main()
