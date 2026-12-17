"""Les images de la page « F3, le jour avec les sprites de face » (17/12/2026).

La scène de nuit et le décor viennent de la page « F3, la scène de jour »
(2026-12-17_menu_accueil_f3_jour), copiés tels quels. Les trois héros debout sont
les sprites de face déjà livrés, ceux que lisent les menus :
assets/data/classes/<id>/portrait.png, sur la grille fine x1, 330 pixels de haut.
Ils sont seulement recadrés sur leur figure ; rien n'est généré.

    python docs/presentations/2026-12-17_menu_accueil_f3_jour_face/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
CLASSES = RACINE / "assets" / "data" / "classes"
AVANT = ICI.parent / "2026-12-17_menu_accueil_f3_jour" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "mage_assise.png", "berserker_assis.png", "feu_bas.png", "paladin_adosse.png"] + [
    f"flamme_{i}.png" for i in range(1, 6)
]
HEROS = ["paladin", "mage", "berserker"]


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(AVANT / nom, IMG / nom)
    for heros in HEROS:
        sprite = Image.open(CLASSES / heros / "portrait.png").convert("RGBA")
        sprite.crop(sprite.getbbox()).save(IMG / f"{heros}_face.png")
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
