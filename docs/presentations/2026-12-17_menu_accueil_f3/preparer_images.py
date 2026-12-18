"""Les images de la page « F3, finalisée » (17/12/2026).

Les héros assis, les flammes et le décor sont ceux de la page
« le feu au milieu » (2026-12-17_menu_accueil_feu_central), copiés tels quels.
Le cercle du feu est neuf : généré par ComfyUI vu de la caméra des héros
(Z-Image, LoRA elusarca, graine 332932, voir generation.md), puis mis sur la
grille fine x1 par creature_grille.py ; ce script le lit dans
art_src/tools/.work/, qui n'est pas versionné, avec les planches du tour.

    python docs/presentations/2026-12-17_menu_accueil_f3/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
WORK = RACINE / "art_src" / "tools" / ".work"
AVANT = ICI.parent / "2026-12-17_menu_accueil_feu_central" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "paladin_assis.png", "mage_assise.png", "berserker_assis.png",
          "feu_cercle.png"]
# Les flammes sont montrées en mode « screen » : leur fond presque noir, mais pas tout à fait,
# dessinait un rectangle clair autour d'elles. Tout pixel plus sombre que SEUIL devient noir.
FLAMMES = [f"flamme_{i}.png" for i in range(1, 6)]
SEUIL = 48
PLANCHES = {
    "planche_feu_libre.png": "comfy/feu_bas_libre_zimage_planche_s760864.png",
    "planche_feu_guide.png": "comfy/feu_bas_guide_planche_s330961.png",
}


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(AVANT / nom, IMG / nom)
    for nom in FLAMMES:
        im = Image.open(AVANT / nom).convert("RGB")
        noir = im.convert("L").point(lambda v: 255 if v >= SEUIL else 0)
        Image.composite(im, Image.new("RGB", im.size), noir).save(IMG / nom)
    grille = Image.open(WORK / "feu_bas_grille.png")
    grille.crop(grille.getbbox()).save(IMG / "feu_bas.png")
    esquisse = Image.open(WORK / "feu_bas_base.png").convert("RGB")
    esquisse.resize((esquisse.width // 4, esquisse.height // 4), Image.LANCZOS).save(IMG / "feu_esquisse.png")
    for nom, planche in PLANCHES.items():
        im = Image.open(WORK / planche).convert("RGB")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(IMG / nom)
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
