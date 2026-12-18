"""Les images de la page « le feu au milieu » (17/12/2026).

Le décor et le portrait viennent du jeu. Les héros assis, le cercle de pierres
et les flammes ont été générés par ComfyUI (Z-Image Turbo, LoRA elusarca à 0.8,
voir generation.md), puis mis sur la grille fine x1 par creature_grille.py :
ce script les lit dans art_src/tools/.work/, qui n'est pas versionné, les rogne
à leur contenu et copie ici le résultat, avec les planches des tours réduites.

    python docs/presentations/2026-12-17_menu_accueil_feu_central/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image, ImageChops

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
WORK = RACINE / "art_src" / "tools" / ".work"
IMG = ICI / "img"

COPIES = {
    "decor_foret.png": "assets/data/locations/forest/combat.png",
    "paladin_portrait.png": "assets/data/classes/paladin/portrait.png",
}
for ennemi in ("gobelin", "loup_ombres", "corbeau_charognard"):
    COPIES[f"{ennemi}.png"] = f"assets/data/enemies/{ennemi}/sprite.png"
# Les figures sur la grille fine x1, rognées à leur contenu.
GRILLES = {
    "paladin_assis.png": "paladin_assis_grille.png",
    "mage_assise.png": "mage_assise_grille.png",
    "berserker_assis.png": "berserker_assis_grille.png",
    "feu_cercle.png": "feu_cercle_grille.png",
}
# Les flammes : générées sur fond noir, montrées en mode « screen » ; leurs bûches sont coupées.
FLAMMES = [650359, 242447, 330294, 199894, 248115]
HAUTEUR_FLAMME = 150
# Les planches des tours, réduites de moitié.
PLANCHES = {
    "planche_paladin.png": "assis2_paladin_zimage_planche_s605832.png",
    "planche_mage.png": "assis2_mage_zimage_planche_s138879.png",
    "planche_berserker.png": "assis2_berserker_zimage_planche_s531631.png",
    "planche_feu.png": "assis_feu_zimage_planche_s806356.png",
    "planche_flammes.png": "assis_flammes_zimage_planche_s650359.png",
    "planche_tour1_paladin.png": "assis_paladin_zimage_planche_s568512.png",
}


def flamme(source: Path) -> Image.Image:
    im = Image.open(source).convert("RGB")
    r, g, b = im.split()
    clair = ImageChops.lighter(ImageChops.lighter(r, g), b).point(lambda v: 255 if v > 90 else 0)
    x0, haut, x1, bas = clair.getbbox()
    h = bas - haut
    coupe = int(bas - 0.17 * h)
    cx, demi = (x0 + x1) // 2, int(0.42 * h)
    c = im.crop((cx - demi, haut, cx + demi, coupe))
    n, k = c.height, int(c.height * 0.22)
    masque = Image.new("L", c.size, 255)
    for y in range(n - k, n):
        masque.paste(int(255 * (n - y) / k), (0, y, c.width, y + 1))
    c = Image.composite(c, Image.new("RGB", c.size), masque)
    return c.resize((round(c.width * HAUTEUR_FLAMME / c.height), HAUTEUR_FLAMME), Image.BOX)


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom, chemin in COPIES.items():
        shutil.copyfile(RACINE / chemin, IMG / nom)
    for nom, grille in GRILLES.items():
        im = Image.open(WORK / grille)
        im.crop(im.getbbox()).save(IMG / nom)
    for i, graine in enumerate(FLAMMES, 1):
        flamme(WORK / "comfy" / f"assis_flammes_zimage_libre_s{graine}.png").save(IMG / f"flamme_{i}.png")
    for nom, planche in PLANCHES.items():
        im = Image.open(WORK / "comfy" / planche).convert("RGB")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(IMG / nom)
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
