"""Les retouches de la figure du Damne, avant la grille fine (etape 4 du workflow des creatures).

python creature_damne_figure.py <figure brute.png> <masque brut.png> <figure.png> <masque.png> [--force F] [--tas T]

Sur une copie de la generation et de son masque : la peau ocre passe a l'ivoire cireux, plus ou moins selon la
force (0 la laisse telle quelle) ; le tas verdatre devient une cendre grise, les os gardent leur ivoire ; puis le
tas est abaisse a la part --tas de sa hauteur (1 le laisse tel quel). Propre au Damne : le haut du tas est en
pixels de sa figure.
"""
import argparse

from PIL import Image

HAUT_DU_TAS = 958
CIRE = (1.09, 1.0, .8)
CENDRE = (1.05, .985, .97)


def teinte(im, masque, force):
    px, mk = im.load(), masque.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b = px[x, y]
            if not mk[x, y]:
                continue
            lum = .3 * r + .59 * g + .11 * b
            if y >= HAUT_DU_TAS and r - g < 12:  # la cendre ; la peau et les os sont plus chauds
                if r > 215:
                    continue
                clair = min(190, lum * .94)
                px[x, y] = tuple(min(255, round(clair * k)) for k in CENDRE)
            elif y < 1010 and r - b > 18:  # la peau
                clair = min(228, lum * (1 + .16 * force))
                px[x, y] = tuple(min(255, round(c * clair / lum * (1 - .7 * force) + clair * k * .7 * force))
                                 for c, k in zip((r, g, b), CIRE))


def abaisse(im, part):
    bas = im.crop((0, HAUT_DU_TAS, im.width, im.height))
    fond = im.getpixel((2, 2))
    sortie = Image.new(im.mode, im.size, fond)
    sortie.paste(im.crop((0, 0, im.width, HAUT_DU_TAS)), (0, 0))
    sortie.paste(bas.resize((im.width, round(bas.height * part)), Image.LANCZOS), (0, HAUT_DU_TAS))
    return sortie


def main():
    p = argparse.ArgumentParser()
    p.add_argument('brute')
    p.add_argument('masque_brut')
    p.add_argument('figure')
    p.add_argument('masque')
    p.add_argument('--force', type=float, default=1)
    p.add_argument('--tas', type=float, default=.7)
    a = p.parse_args()
    im = Image.open(a.brute).convert('RGB')
    masque = Image.open(a.masque_brut).convert('L').point(lambda v: 255 if v > 127 else 0)
    teinte(im, masque, a.force)
    abaisse(im, a.tas).save(a.figure)
    abaisse(masque, a.tas).save(a.masque)


if __name__ == '__main__':
    main()
