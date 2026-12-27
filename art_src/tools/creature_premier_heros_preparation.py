"""Le Premier Heros transforme, la preparation du coup : l'epee redressee, en esquisse, a repeindre en img2img.

    python creature_premier_heros_preparation.py <image generee, epee a l'horizontale> <guide.png>

L'image generee garde son corps ; l'epee couchee s'efface, l'avant-bras s'incline au-dessus de la tete, et un poing dresse
serre une poignee verticale. La figure est reduite et posee au bas de la toile : sans place au-dessus d'elle, le modele
couche l'epee.
"""
import argparse

from PIL import Image, ImageDraw

ECHELLE, ANGLE = .78, -32                            # la figure dans la toile ; l'inclinaison de l'avant-bras
COUDE, HAUT = (365, 318), 420                        # le coude, et la place ajoutee au-dessus
AVANT = [(346, 132), (400, 140), (402, 200), (400, 275), (394, 322), (372, 342), (338, 322), (330, 270), (338, 205)]
FONCE, MOYEN, CLAIR, TRAIT = (30, 33, 38), (48, 53, 59), (92, 100, 108), (6, 7, 9)


def poing(d, x, y):
    """Un poing droit vu de face : quatre doigts empiles autour de la poignee, le pouce par-dessus, le poignet dessous."""
    d.polygon([(x - 40, y + 52), (x + 6, y + 66), (x + 30, y + 30), (x + 24, y - 30), (x - 30, y - 34), (x - 42, y)], fill=FONCE, outline=TRAIT)
    for i in range(4):
        y0 = y - 34 + 19 * i
        d.rounded_rectangle([x - 30, y0, x + 31 - 2 * i, y0 + 18], 8, fill=MOYEN, outline=TRAIT, width=3)
        d.line([(x - 16, y0 + 5), (x + 10, y0 + 5)], fill=CLAIR, width=3)
    d.rounded_rectangle([x - 42, y - 30, x - 22, y + 34], 9, fill=MOYEN, outline=TRAIT, width=3)


def epee(d, x, y):
    d.rectangle([x - 8, y - 62, x + 8, y + 74], fill=(38, 32, 40), outline=TRAIT, width=3)
    d.polygon([(x, y + 70), (x + 17, y + 88), (x, y + 108), (x - 17, y + 88)], fill=CLAIR, outline=TRAIT)
    haut = y - 520
    d.polygon([(x - 17, y - 70), (x - 15, haut + 50), (x, haut), (x + 15, haut + 50), (x + 17, y - 70)], fill=(226, 230, 234), outline=TRAIT)
    d.line([(x, y - 70), (x, haut + 20)], fill=(150, 156, 164), width=5)
    for k in range(1, 5):                            # la lame cassee en cinq morceaux
        yy = y - 70 - 88 * k
        d.line([(x - 18, yy + 10), (x - 4, yy - 6), (x + 5, yy + 6), (x + 18, yy - 10)], fill=TRAIT, width=7)
    d.rounded_rectangle([x - 72, y - 76, x + 72, y - 60], 6, fill=CLAIR, outline=TRAIT, width=3)


def esquisse(chemin):
    im = Image.open(chemin).convert("RGB")
    fond = im.getpixel((40, im.height // 2))
    masque = Image.new("L", im.size, 0)
    ImageDraw.Draw(masque).polygon(AVANT, fill=255)
    d = ImageDraw.Draw(im)
    bras = Image.new("RGBA", (im.width, im.height + HAUT), (0, 0, 0, 0))
    bras.paste(im, (0, HAUT), masque)
    d.rectangle([225, 20, 1000, 160], fill=fond)
    d.polygon([(320, 120), (420, 120), (412, 300), (345, 325), (322, 300)], fill=fond)
    for x in range(im.width):                        # les cheveux creme redeviennent blancs
        for y in range(280, 860):
            r, v, b = im.getpixel((x, y))
            if r > b + 6:
                g = (r + v + b) // 3
                im.putpixel((x, y), (g, g, min(255, g + 3)))
    t = Image.new("RGB", bras.size, fond)
    t.paste(im, (0, HAUT))
    cx, cy = COUDE[0], COUDE[1] + HAUT
    d = ImageDraw.Draw(t)
    d.ellipse([cx - 31, cy - 26, cx + 31, cy + 36], fill=FONCE)
    bras = bras.rotate(ANGLE, Image.BICUBIC, center=(cx, cy))
    t.paste(bras, (0, 0), bras)
    epee(d, 470, HAUT + 118)
    poing(d, 470, HAUT + 118)
    l, h = round(t.width * ECHELLE), round(t.height * ECHELLE)
    p = t.resize((l, h), Image.LANCZOS)
    g = Image.new("RGB", im.size, fond)
    g.paste(p, ((g.width - l) // 2, g.height - h))
    return g


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("image")
    ap.add_argument("sortie")
    a = ap.parse_args()
    esquisse(a.image).save(a.sortie)
