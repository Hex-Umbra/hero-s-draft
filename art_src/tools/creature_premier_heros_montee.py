"""Le Premier Heros transforme leve son epee : les images entre le repos et la preparation.

    python creature_premier_heros_montee.py <dossier>

Ecrit <dossier>/montee_<i>.png (le sprite) et montee_<i>_masque.png. Aucune main n'est redessinee : le bras tourne d'un
bloc autour de l'epaule, celui du repos jusqu'a mi-course, puis celui de la preparation. Le corps se tasse avant de lever
le bras, et l'epee depasse un peu sa place avant d'y revenir.
"""
import multiprocessing
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_grille as cg
import creature_premier_heros_frappe as fr
import creature_premier_heros_preparation_figure as pf
from aseprite_io import read_layers

BASE = os.path.join(fr.DOSSIER, "premier_heros_")
MARGE = 900                                          # la place, autour de la figure, pour l'epee qui tourne
# par pose : le coeur, la rangee des pieds, l'echelle, l'epaule, le contour du bras et de l'epee, la rangee ou l'epee commence
POSES = {
    "transforme": ((511, 407), 1497, 1.0, (362, 345), [
        (372, 284), (398, 300), (404, 360), (396, 440), (386, 500), (366, 570), (343, 640), (336, 720), (345, 790), (366, 865),
        (366, 908), (353, 912), (353, 1350), (368, 1350), (368, 1536), (200, 1536), (200, 880), (238, 780), (268, 640), (290, 500), (312, 400), (320, 320)], 770),
    "preparation": (pf.COEUR, pf.PIED, pf.K, (424, 678), [
        (405, 700), (456, 648), (446, 625), (430, 590), (445, 545), (600, 545), (600, 0), (300, 0), (300, 655), (380, 662)], 0),
}
# la pose, l'angle du bras (positif : vers l'exterieur et le bas pour la preparation), l'etirement du corps, l'ouverture des ailes, la duree
IMAGES = [("transforme", 7, .965, -.12, 50), ("transforme", -22, .985, .05, 25), ("transforme", -58, 1, .25, 25),
          ("preparation", 74, 1.01, .5, 25), ("preparation", 38, 1.015, .8, 25), ("preparation", 12, 1.015, 1, 25),
          ("preparation", -6, 1.01, 1.12, 40), ("preparation", -2, 1, 1.05, 30)]


def decoupe(pose):
    """Le corps sans son bras, et le bras seul, avec leurs masques."""
    figure = Image.open(BASE + pose + "_figure.png").convert("RGB")
    masque = Image.open(BASE + pose + "_masque.png").convert("L").point(lambda a: 255 if a > 127 else 0)
    contour, epee = POSES[pose][4:]
    zone = Image.new("L", figure.size, 0)
    ImageDraw.Draw(zone).polygon(contour, fill=255)
    sombre = figure.convert("L").point(lambda a: 255 if a < 105 else 0)
    sombre = ImageChops.darker(sombre, zone).filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.MinFilter(15))
    sombre.paste(255, (0, epee, *figure.size))        # l'epee est claire : elle se prend entiere
    bras = ImageChops.darker(ImageChops.darker(zone, masque), sombre)
    reste = ImageChops.subtract(masque, bras)
    corps = figure.copy()
    if pose == "transforme":                          # les cheveux passaient derriere le bras : ils se prolongent
        b, r, p = bras.load(), reste.load(), corps.load()
        for y in range(285, 660):
            trou = [x for x in range(200, 410) if b[x, y]]
            if not trou:
                continue
            g, n = trou[0] - 1, 0
            while r[g - n, y] and sum(p[g - n, y]) > 330:
                n += 1
            for x in trou if n > 12 else ():
                k = (x - trou[0]) % (2 * n - 2)
                p[x, y] = p[g - (k if k < n else 2 * n - 2 - k), y]
                r[x, y] = 255
    return corps, reste, figure, bras


def image(plan):
    i, (pose, angle, etire, _, _), dossier, palette = plan
    coeur, pied, k, epaule, _, _ = POSES[pose]
    corps, reste, figure, bras = decoupe(pose)
    w, h = corps.size
    grand = (w + 2 * MARGE, h + 2 * MARGE)
    toile, masque = Image.new("RGB", grand), Image.new("L", grand, 0)
    toile.paste(corps, (MARGE, MARGE))
    masque.paste(reste, (MARGE, MARGE))
    f, m = Image.new("RGB", grand), Image.new("L", grand, 0)
    f.paste(figure, (MARGE, MARGE))
    m.paste(bras, (MARGE, MARGE))
    centre = (epaule[0] + MARGE, epaule[1] + MARGE)
    f, m = (q.rotate(angle, Image.NEAREST, center=centre) for q in (f, m))
    toile.paste(f, (0, 0), m)
    masque = ImageChops.lighter(masque, m)
    # le corps se tasse ou s'etire sur ses pieds
    sol = pied + MARGE
    toile, masque = (q.transform(grand, Image.AFFINE, (1, 0, 0, 0, 1 / etire, sol - sol / etire), Image.NEAREST) for q in (toile, masque))
    nom = os.path.join(dossier, f"montee_{i}")
    toile.save(nom + "_figure.png")
    masque.save(nom + "_masque.png")
    ech = 330 / 1449 / k
    x0, y0, _, y1 = masque.getbbox()
    petit, alpha, _ = cg.snap(nom + "_figure.png", nom + "_masque.png", round((y1 - y0) * ech), 32, palette)
    # l'ombre du sprite de la pose, a la meme place sous le coeur
    ombre, creature = (q for _, q in read_layers(BASE + pose + ".aseprite", f"montee_{i}"))
    d = round(creature.getbbox()[0] + (coeur[0] - Image.open(BASE + pose + "_masque.png").getbbox()[0]) * ech)
    g = 200
    sprite = Image.new("RGBA", (petit.width + 2 * g, round((sol - y0) * ech) + 13), (0, 0, 0, 0))
    sprite.alpha_composite(ombre, (g + round((coeur[0] + MARGE - x0) * ech) - d, sprite.height - ombre.height))
    petit = petit.convert("RGBA")
    petit.putalpha(alpha)
    sprite.alpha_composite(petit, (g, 0))
    sprite.save(nom + ".png")


def tout(dossier):
    palette = cg.sprite_palette(BASE + "transforme.aseprite")      # lue une fois : la lecture passe par un fichier commun
    with multiprocessing.Pool(6) as salle:
        salle.map(image, [(i, p, dossier, palette) for i, p in enumerate(IMAGES)], chunksize=1)


if __name__ == "__main__":
    tout(sys.argv[1])
