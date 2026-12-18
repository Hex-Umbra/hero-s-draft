"""Les images et la carte de la maquette des pages du livre, reprises des pages précédentes sans rien redessiner. Les reliques se dessinent avec reliques.py, les pictogrammes des statistiques avec statistiques.py.

    python preparer_images.py

- De `2026-12-18_carte_du_monde` : la forêt vue d'en haut, les pictogrammes des lieux et des
  récompenses, les têtes des boss, le Paladin de face, et `carte.json`, la carte de l'acte tirée
  avec les règles du jeu (graine 879).
- De `2026-12-17_build_cartes` : le décor de la forêt, derrière le livre, et les cartes du deck,
  dessinées avec le cadre et l'art validés (la Frappe, la Défense et Concentration en commune).
"""
import shutil
from pathlib import Path

ICI = Path(__file__).resolve().parent
PRES = ICI.parent
IMG = ICI / "img"
CARTE = PRES / "2026-12-18_carte_du_monde"
BUILD = PRES / "2026-12-17_build_cartes" / "img"
# le deck du Paladin en chemin, puis les cartes que les combats de la maquette lui font gagner
CARTES = ["strike_basic_commune", "defend_basic_commune", "concentration_commune", "fortify", "bulwark", "heavy_strike",
          "sweep", "shield_burst", "quick_attack", "bastion", "iron_wall"]


def main():
    (IMG / "cartes").mkdir(parents=True, exist_ok=True)
    for f in (CARTE / "img").glob("*.png"):
        if f.name != "carte_plan.png":
            shutil.copyfile(f, IMG / f.name)
    shutil.copyfile(CARTE / "carte.json", ICI / "carte.json")
    shutil.copyfile(BUILD / "decor_foret.png", IMG / "decor_foret.png")
    for c in CARTES:
        shutil.copyfile(BUILD / "cartes" / f"{c}.png", IMG / "cartes" / f"{c}.png")
    print(len(list(IMG.rglob("*.png"))), "images dans", IMG)


if __name__ == "__main__":
    main()
