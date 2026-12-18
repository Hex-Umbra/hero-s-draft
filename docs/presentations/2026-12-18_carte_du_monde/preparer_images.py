"""Les images de la maquette de la carte du monde.

    python preparer_images.py <image peinte par ComfyUI>

- La forêt peinte (1280 x 1904, Z-Image Turbo et le LoRA elusarca à 0.8, sur `img/carte_plan.png`,
  débruitage 0.6, graine 434366) est réduite de moitié par moyenne, comme les décors
  (`window_import.py --moyenne`) : `img/carte_foret.png`, 640 x 952, affichée au double.
- Les pictogrammes des lieux et des récompenses, dessinés par `pictos.py`.
- Les têtes des trois boss de la forêt et le Paladin de face, repris tels quels.
"""
import shutil
import sys
from pathlib import Path

from PIL import Image

import pictos

ICI = Path(__file__).resolve().parent
IMG = ICI / "img"
DEPOT = ICI.parents[2]
BOSS = ["mere_araignees", "roi_slimes", "seigneur_cornu"]


def main():
    source = Path(sys.argv[1])
    peint = Image.open(source).convert("RGB")
    assert peint.size == (1280, 1904), peint.size
    peint.resize((640, 952), Image.BOX).save(IMG / "carte_foret.png", optimize=True)
    lieux, recompenses = pictos.tous(1)
    for nom, im in lieux.items():
        im.save(IMG / f"picto_{nom}.png", optimize=True)
    for nom, im in recompenses.items():
        im.save(IMG / f"rec_{nom}.png", optimize=True)
    for b in BOSS:
        shutil.copyfile(DEPOT / "assets" / "data" / "enemies" / b / "head.png", IMG / f"tete_{b}.png")
    shutil.copyfile(ICI.parent / "2026-12-17_build_cartes" / "img" / "paladin_face.png", IMG / "paladin_face.png")
    print(len(list(IMG.glob("*.png"))), "images dans", IMG)


if __name__ == "__main__":
    main()
