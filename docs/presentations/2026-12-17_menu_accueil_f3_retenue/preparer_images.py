"""Les images de la page « F3, l'écran d'accueil retenu » (17/12/2026).

Toutes viennent de la page « F3, la pose du Paladin » (2026-12-17_menu_accueil_f3_pose),
copiées telles quelles : le décor, la Mage, le Berserker, le cercle du feu, les flammes
et le Paladin adossé (pose P4, graine 624176, choisie par le propriétaire le 17/12).
Les prompts et les graines de chaque image sont dans les generation.md des pages
précédentes.

    python docs/presentations/2026-12-17_menu_accueil_f3_retenue/preparer_images.py
"""
import shutil
from pathlib import Path

ICI = Path(__file__).resolve().parent
AVANT = ICI.parent / "2026-12-17_menu_accueil_f3_pose" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "mage_assise.png", "berserker_assis.png", "feu_bas.png", "paladin_adosse.png"] + [
    f"flamme_{i}.png" for i in range(1, 6)
]


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copyfile(AVANT / nom, IMG / nom)
    print(f"{len(list(IMG.iterdir()))} images dans {IMG}")


if __name__ == "__main__":
    main()
