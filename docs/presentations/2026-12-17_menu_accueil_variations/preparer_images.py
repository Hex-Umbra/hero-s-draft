"""Copie dans img/ les images du jeu dont les variations de l'accueil se servent.

Lancer depuis la racine du dépôt :
    python docs/presentations/2026-12-17_menu_accueil_variations/preparer_images.py

Les décors, portraits et sprites sont copiés tels quels.
"""

import shutil
from pathlib import Path


RACINE = Path(__file__).resolve().parents[3]
SORTIE = Path(__file__).resolve().parent / "img"

COPIES = {
    "decor_foret.png": "assets/data/locations/forest/combat.png",
    "decor_foret_automne.png": "art_src/apercus/decor_forest_arene_automne.png",
    "decor_cimetiere.png": "art_src/apercus/decor_graveyard_combat.png",
}
for classe in ("paladin", "mage", "berserker"):
    COPIES[f"{classe}_portrait.png"] = f"assets/data/classes/{classe}/portrait.png"
    COPIES[f"{classe}_dos.png"] = f"assets/data/classes/{classe}/combat.png"
for ennemi in ("liche_mineure", "loup_ombres", "slime", "gobelin", "corbeau_charognard"):
    COPIES[f"{ennemi}.png"] = f"assets/data/enemies/{ennemi}/sprite.png"


def main() -> None:
    SORTIE.mkdir(exist_ok=True)
    for nom, source in COPIES.items():
        shutil.copyfile(RACINE / source, SORTIE / nom)
    print(f"{len(COPIES)} images dans {SORTIE}")


if __name__ == "__main__":
    main()
