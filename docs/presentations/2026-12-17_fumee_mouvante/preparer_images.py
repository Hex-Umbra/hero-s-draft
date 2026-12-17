"""Les images de la page « La fumée qui dérive, au-dessus du héros ou à ses pieds » (17/12/2026).

Le décor, le feu, les flammes et les héros sont repris tels quels de la page
« L'écran du build, en F3 » (2026-12-17_ecran_build_f3). La fumée du bouton n'est pas
une image : elle est faite en CSS dans la page.

    python docs/presentations/2026-12-17_fumee_mouvante/preparer_images.py
"""
import shutil
from pathlib import Path

ICI = Path(__file__).resolve().parent
AVANT = ICI.parent / "2026-12-17_ecran_build_f3" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "feu_bas.png", "berserker_assis.png", "mage_assise.png", "paladin_adosse.png",
          "paladin_face.png", "mage_face.png", "berserker_face.png"] + [f"flamme_{i}.png" for i in range(1, 6)]


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copy2(AVANT / nom, IMG / nom)
    print(len(REPRIS), "images dans", IMG)


if __name__ == "__main__":
    main()
