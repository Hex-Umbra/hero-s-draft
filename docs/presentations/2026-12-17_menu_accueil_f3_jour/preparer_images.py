"""Les images de la page « F3, la scène de jour » (17/12/2026).

La scène de nuit (le décor, le cercle du feu, les flammes et les trois héros assis) vient
de la page « F3, l'écran d'accueil retenu » (2026-12-17_menu_accueil_f3_retenue), copiée
telle quelle. Les trois héros debout sont neufs : générés par ComfyUI (Z-Image, LoRA
elusarca, voir generation.md), le Paladin retourné en miroir pour faire face au feu, puis
mis sur la grille fine x1 par creature_grille.py ; ce script les lit dans
art_src/tools/.work/, qui n'est pas versionné, avec les planches des deux tours.

    python docs/presentations/2026-12-17_menu_accueil_f3_jour/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
WORK = RACINE / "art_src" / "tools" / ".work"
NUIT = ICI.parent / "2026-12-17_menu_accueil_f3_retenue" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "mage_assise.png", "berserker_assis.png", "feu_bas.png", "paladin_adosse.png"] + [
    f"flamme_{i}.png" for i in range(1, 6)
]
DEBOUT = ["paladin", "mage", "berserker"]
PLANCHES = {
    "planche_paladin_1.png": "jour_paladin_zimage_planche_s415546.png",
    "planche_mage_1.png": "jour_mage_zimage_planche_s123866.png",
    "planche_berserker_1.png": "jour_berserker_zimage_planche_s916657.png",
    "planche_paladin_2.png": "jour2_paladin_zimage_planche_s964239.png",
    "planche_mage_2.png": "jour2_mage_zimage_planche_s256267.png",
    "planche_berserker_2.png": "jour2_berserker_zimage_planche_s665536.png",
}


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(NUIT / nom, IMG / nom)
    for heros in DEBOUT:
        grille = Image.open(WORK / f"{heros}_debout_grille.png")
        grille.crop(grille.getbbox()).save(IMG / f"{heros}_debout.png")
    for nom, planche in PLANCHES.items():
        im = Image.open(WORK / "comfy" / planche).convert("RGB")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(IMG / nom)
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
