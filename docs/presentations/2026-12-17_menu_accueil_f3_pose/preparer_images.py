"""Les images de la page « F3, la pose du Paladin » (17/12/2026).

Le décor, la Mage, le Berserker, le cercle du feu et les flammes sont ceux de la
page « F3, le camp replacé » (2026-12-17_menu_accueil_f3_camp), copiés tels quels.
Les quatre poses du Paladin sont neuves : générées par ComfyUI de profil, tournées
vers la gauche (Z-Image, LoRA elusarca, voir generation.md), retournées en miroir
pour faire face au feu, puis mises sur la grille fine x1 par creature_grille.py ;
ce script les lit dans art_src/tools/.work/, qui n'est pas versionné, avec les
planches de génération.

    python docs/presentations/2026-12-17_menu_accueil_f3_pose/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
RACINE = ICI.parents[2]
WORK = RACINE / "art_src" / "tools" / ".work"
AVANT = ICI.parent / "2026-12-17_menu_accueil_f3_camp" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "mage_assise.png", "berserker_assis.png", "feu_bas.png"] + [f"flamme_{i}.png" for i in range(1, 6)]
POSES = {
    "genou": "pose_genou_zimage_planche_s347530.png",
    "tailleur": "pose_tailleur_zimage_planche_s130894.png",
    "leve": "pose_genou_leve_zimage_planche_s551790.png",
    "adosse": "pose_allonge_zimage_planche_s844515.png",
}


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(AVANT / nom, IMG / nom)
    for pose, planche in POSES.items():
        grille = Image.open(WORK / f"paladin_{pose}_grille.png")
        grille.crop(grille.getbbox()).save(IMG / f"paladin_{pose}.png")
        im = Image.open(WORK / "comfy" / planche).convert("RGB")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(IMG / f"planche_{pose}.png")
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
