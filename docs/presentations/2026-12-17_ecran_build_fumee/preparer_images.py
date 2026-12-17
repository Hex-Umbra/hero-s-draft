"""Les images de la page « L'écran du build en fumée » (17/12/2026).

Rien n'est généré : toutes viennent de la page « F3, le jour avec les sprites de face »
(2026-12-17_menu_accueil_f3_jour_face), copiées telles quelles. Le décor, le feu, les flammes
et les héros assis de la nuit sont des images d'exploration ; les héros de face sont les
sprites du jeu (assets/data/classes/<id>/portrait.png), recadrés sur leur figure.

    python docs/presentations/2026-12-17_ecran_build_fumee/preparer_images.py
"""
import shutil
from pathlib import Path

ICI = Path(__file__).resolve().parent
AVANT = ICI.parent / "2026-12-17_menu_accueil_f3_jour_face" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "feu_bas.png", "berserker_assis.png", "mage_assise.png", "paladin_adosse.png",
          "paladin_face.png", "mage_face.png", "berserker_face.png"] + [f"flamme_{i}.png" for i in range(1, 6)]


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copy2(AVANT / nom, IMG / nom)
    print(len(REPRIS), "images copiées dans", IMG)


if __name__ == "__main__":
    main()
