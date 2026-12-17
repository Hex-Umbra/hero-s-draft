"""Le baton legendaire sur toute la diagonale : python proportions.py

Les tetes de variantes.py sont redessinees sur une grille plus petite (TETE au lieu de 96), donc sans pixel deforme,
puis posees au bout d'un manche plus long.
"""
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import variantes as V  # noqa: E402

B, N = V.B, 96
TETE, DX = 68, 34  # la cote de la tete ; son decalage vers la droite garde le manche sur la meme diagonale


def tete(f):
    avant, V.N = V.N, TETE
    try:
        pieces = [(nom, im) for nom, im in f() if nom not in ("Manche", "Pointe")]
    finally:
        V.N = avant
    out = []
    for nom, im in pieces:
        c = Image.new("RGBA", (N * 5 // 4, N), (0, 0, 0, 0))
        c.paste(im, (DX, 0))
        out.append((nom, c))
    return out


def legendaire(f):
    haut = -0.10 if f in (V.crosse, V.astrolabe) else 0.04
    m = B.manche(N, dict(B.TEINTES[96], haut=haut))
    return [("Manche", m), ("Pointe", B.facettes(N, 0.277, 0.933, 0.066, 0.038, V.VIOLET, V.TRAIT, 0.7854))] + tete(f)


def planche(images):
    from styles import font

    im = Image.new("RGB", (2500, 1230), (24, 24, 30))
    d = ImageDraw.Draw(im)
    gras, fin = (lambda t: font("segoeuib.ttf", t)), (lambda t: font("segoeui.ttf", t))
    lire = lambda n: Image.open(os.path.join(HERE, "avant", f"baton_{n}.png"))
    d.text((40, 28), "Le bâton légendaire du Mage, sur toute la diagonale", font=gras(36), fill=(255, 255, 255))
    d.text((40, 78), "Sous chaque image, la taille réelle sur la carte en 1080p : levée, puis au repos.", font=fin(22), fill=(170, 170, 184))
    d.text((40, 122), "Les cinq formes, avec un manche plus long et une tête plus petite", font=gras(26), fill=(255, 255, 255))
    for i, (img, (nom, leg, _)) in enumerate(zip(images, V.LEGENDAIRES)):
        V.case(im, 40 + i * 410, 160, img, 3, nom, leg)
    V.case(im, 40 + 5 * 410, 160, V.a_plat(V.ailes), 3, "Avant", "les ailes de la planche précédente", True)
    d.text((40, 682), "L'échelle complète, avec la crosse en peu commune et les ailes en légendaire (proposition)", font=gras(26), fill=(255, 255, 255))
    for i, (n, k, nom, leg) in enumerate(((8, 40, "Commune", "validée"), (16, 20, "Peu commune", "la crosse, choisie"), (32, 10, "Rare", "validée"), (64, 5, "Épique", "validée"))):
        V.case(im, 40 + i * 410, 720, lire(n), k, nom, leg)
    V.case(im, 40 + 4 * 410, 720, images[2], 3, "Légendaire", "les ailes, proposées")
    return im


def avant_apres():
    from styles import font

    im = Image.new("RGB", (2090, 1230), (24, 24, 30))
    d = ImageDraw.Draw(im)
    gras, fin = (lambda t: font("segoeuib.ttf", t)), (lambda t: font("segoeui.ttf", t))
    d.text((40, 28), "Le bâton du Mage, sur toute la diagonale aux cinq raretés", font=gras(36), fill=(255, 255, 255))
    d.text((40, 78), "Sous chaque image, la taille réelle sur la carte en 1080p : levée, puis au repos.", font=fin(22), fill=(170, 170, 184))
    noms = ((8, 40, "Commune", "branche"), (16, 20, "Peu commune", "bois noueux, fer rouillé"), (32, 10, "Rare", "bois sombre et acier"), (64, 5, "Épique", "ébène, or et améthyste"), (96, 3, "Légendaire", "arcane"))
    for y, titre in ((160, "Maintenant"), (720, "Avant")):
        d.text((40, y - 38), titre, font=gras(26), fill=(255, 255, 255))
        for i, (n, k, nom, leg) in enumerate(noms):
            avant = y == 720
            img = V.a_plat(V.astrolabe) if avant and n == 96 else Image.open(os.path.join(HERE, "avant" if avant else "", f"baton_{n}.png"))
            V.case(im, 40 + i * 410, y, img, k, nom, leg, avant)
    return im


if __name__ == "__main__":
    avant_apres().save(os.path.join(HERE, "planche_avant_apres.png"))
    images = []
    for nom, _, f in V.LEGENDAIRES:
        images.append(B.superposer([im for _, im in legendaire(f)]))
        images[-1].save(os.path.join(HERE, f"diagonale_{nom[0]}_{f.__name__}.png"))
    planche(images).save(os.path.join(HERE, "planche_diagonale.png"))
