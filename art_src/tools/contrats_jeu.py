"""Les neuf images des Contrats du Marchand d'ames que le jeu charge, sans aucun texte (M82, M83, M88).

    python contrats_jeu.py <dossier>

Ecrit dans <dossier>, pour chaque sorte (force, mana, sang) :
- contrat_<sorte>.png : la carte, le parchemin que le joueur signe ;
- feuille_<sorte>_heros.png et feuille_<sorte>_porteur.png : la feuille suspendue, claire s'il est signe par le
  heros, grise s'il l'est par le Marchand.
Les dessins sont ceux des maquettes validees par le proprietaire le 23/12/2026, dont ce script importe les
generateurs : docs/presentations/2026-12-23_carte_contrat et 2026-12-23_parchemins_du_marchand. Le jeu ecrit
lui-meme les mots par-dessus. La carte sort a un pixel d'image par pixel d'art ; une grille qui ne tombe pas juste
est refusee.
"""
import argparse
import os
import sys

OUTILS = os.path.dirname(os.path.abspath(__file__))
MAQUETTES = os.path.join(OUTILS, "..", "..", "docs", "presentations")
for dossier in ("2026-12-23_carte_contrat", "2026-12-23_parchemins_du_marchand"):
    sys.path.insert(0, os.path.join(MAQUETTES, dossier))
sys.path.insert(0, OUTILS)
import contrat  # noqa: E402

SORTES = ("force", "mana", "sang")
SIGNATAIRES = (("moi", "heros"), ("lui", "porteur"))


def carte(sorte):
    """Le parchemin de la maquette, ses textes en moins, ramene a un pixel par pixel d'art."""
    ecrire, contrat.C.texte_espace = contrat.C.texte_espace, lambda *a, **k: None
    try:
        grande = contrat.carte_parchemin(sorte)
    finally:
        contrat.C.texte_espace = ecrire
    pas = contrat.FP * contrat.U
    petite = grande.resize((grande.width // pas, grande.height // pas), 0)
    if petite.resize(grande.size, 0).tobytes() != grande.tobytes():
        raise SystemExit(f"{sorte} : la grille de {pas} pixels ne tombe pas juste")
    return petite


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("dossier")
    dossier = parser.parse_args().dossier
    os.makedirs(dossier, exist_ok=True)
    for sorte in SORTES:
        images = {f"contrat_{sorte}.png": carte(sorte)}
        for qui, nom in SIGNATAIRES:
            images[f"feuille_{sorte}_{nom}.png"] = contrat.Pa.carte(sorte, qui, 1)
        for nom, image in images.items():
            image.save(os.path.join(dossier, nom))
            print(f"{nom} : {image.width}x{image.height}")


if __name__ == "__main__":
    main()
