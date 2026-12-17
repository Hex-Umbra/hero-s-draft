"""Les sept cartes qui ne changeront plus, aux cinq raretes, a leur taille levee en 1080p : python planche.py"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-16_echelle_pixel_cartes"))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_concentration_serie"))

import serie  # noqa: E402

M = serie.S.M
CARTES = [(f"{cle}_{classe}", f"{fr}_{classe}", f"{titre}, {nom}") for classe, nom in (("paladin", "Paladin"), ("berserker", "Berserker"), ("mage", "Mage"))
          for cle, fr, titre in (("strike", "frappe", "Frappe"), ("defend", "defense", "Défense"))] + [("concentration", "concentration", "Concentration")]

im, d = M.planche(2080, 2010, "Les sept cartes de base, de la commune à la légendaire", "Une ligne par rareté, une colonne par carte.")
for c, (cle, fichier, titre) in enumerate(CARTES):
    M.leg(d, 305 + c * 270, 140, titre, True, taille=20)
    for r, palier in enumerate(("commune", "peu_commune", "rare", "epique", "legendaire")):
        art = Image.open(os.path.join(HERE, "..", f"2026-12-17_{fichier}_serie", f"{fichier}_{palier}.png")).convert("RGB")
        s = M.a_l_echelle(M.carte(cle, r, image=art), 1.7)
        im.paste(s, (305 + c * 270 - s.width // 2, 175 + r * 362), s)
        if not c:
            M.leg(d, 85, 325 + r * 362, M.NOMS[r], True, taille=20)
im.save(os.path.join(HERE, "planche.png"))
