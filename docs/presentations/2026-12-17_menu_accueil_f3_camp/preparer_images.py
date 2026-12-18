"""Les images de la page « F3, le camp replacé » (17/12/2026).

Le décor, la Mage, le Berserker, le cercle du feu et les flammes sont ceux de la
page « F3, finalisée » (2026-12-17_menu_accueil_f3), copiés tels quels.
Le Paladin est neuf : généré par ComfyUI de profil, tourné vers la gauche
(Z-Image, LoRA elusarca, graine 333127, voir generation.md), retourné en miroir
pour faire face au feu, puis mis sur la grille fine x1 par creature_grille.py ;
ce script le lit dans art_src/tools/.work/, qui n'est pas versionné, avec les
planches des deux tours. img/avant.png est la capture de l'écran F3 précédent,
faite dans Edge headless : elle n'est pas refaite ici.

    python docs/presentations/2026-12-17_menu_accueil_f3_camp/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
WORK = RACINE / "art_src" / "tools" / ".work"
AVANT = ICI.parent / "2026-12-17_menu_accueil_f3" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "mage_assise.png", "berserker_assis.png", "feu_bas.png"] + [f"flamme_{i}.png" for i in range(1, 6)]
PLANCHES = {
    "planche_paladin_droite.png": "comfy/assis3_paladin_zimage_planche_s474065.png",
    "planche_paladin_gauche.png": "comfy/assis4_paladin_zimage_planche_s876594.png",
}


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(AVANT / nom, IMG / nom)
    grille = Image.open(WORK / "paladin_profil_grille.png")
    grille.crop(grille.getbbox()).save(IMG / "paladin_profil.png")
    for nom, planche in PLANCHES.items():
        im = Image.open(WORK / planche).convert("RGB")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(IMG / nom)
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
