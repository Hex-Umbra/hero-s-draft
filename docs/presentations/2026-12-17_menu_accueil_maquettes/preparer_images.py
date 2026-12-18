"""Copie dans img/ les images du jeu dont les maquettes de l'accueil se servent.

Lancer depuis la racine du dépôt :
    python docs/presentations/2026-12-17_menu_accueil_maquettes/preparer_images.py

Les décors, portraits, sprites et marques de tier sont copiés tels quels. Les
cadres de tier n'existent qu'en aperçu, sur un fond gris opaque : le script rend
ce gris transparent pour que le cadre se pose sur la maquette.
"""

import shutil
from pathlib import Path

from PIL import Image

RACINE = Path(__file__).resolve().parents[3]
SORTIE = Path(__file__).resolve().parent / "img"

COPIES = {
    "decor_foret.png": "assets/data/locations/forest/combat.png",
    "decor_foret_automne.png": "art_src/apercus/decor_forest_arene_automne.png",
    "decor_cimetiere.png": "art_src/apercus/decor_graveyard_combat.png",
    "decor_donjon.png": "art_src/apercus/decor_dungeon_combat.png",
}
for classe in ("paladin", "mage", "berserker"):
    COPIES[f"{classe}_portrait.png"] = f"assets/data/classes/{classe}/portrait.png"
    COPIES[f"{classe}_dos.png"] = f"assets/data/classes/{classe}/combat.png"
for ennemi in ("liche_mineure", "loup_ombres", "slime", "gobelin", "corbeau_charognard"):
    COPIES[f"{ennemi}.png"] = f"assets/data/enemies/{ennemi}/sprite.png"
for tier in range(1, 6):
    COPIES[f"tier_{tier}.png"] = f"assets/data/tier_marks/tier_{tier}.png"

FOND_DES_APERCUS = (58, 62, 72, 255)


def cadre_transparent(tier: int) -> None:
    image = Image.open(RACINE / f"art_src/apercus/cadre_tier_{tier}.png").convert("RGBA")
    pixels = [(0, 0, 0, 0) if p == FOND_DES_APERCUS else p for p in image.get_flattened_data()]
    image.putdata(pixels)
    image.save(SORTIE / f"cadre_tier_{tier}.png")


def main() -> None:
    SORTIE.mkdir(exist_ok=True)
    for nom, source in COPIES.items():
        shutil.copyfile(RACINE / source, SORTIE / nom)
    for tier in (1, 3):
        cadre_transparent(tier)
    print(f"{len(COPIES) + 2} images dans {SORTIE}")


if __name__ == "__main__":
    main()
