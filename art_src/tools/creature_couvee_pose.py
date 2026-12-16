"""Les esquisses de la Couvee (les oeufs de la Mere des araignees), pour une generation sous ComfyUI.

Trois versions, a 3, 4 et 5 oeufs, chacune son arrangement ; les oeufs sont a la meme echelle d'une version a
l'autre. Ni guide de pose ni contours : l'esquisse peinte sert d'image de depart a un img2img, comme pour la Mere
(comfy_gen.py --creature --guide base --pose 0 --edges 0 --depth 0 --denoise D --size 1536x1024).

Elles n'ont servi qu'au tour 1 (15/12/2026) : la toile en est restee, mais les ovales ont donne des oeufs de poule. Les
sprites livres viennent du tour 2, des sacs de soie ronds (le brief, couvee_brief.md).

    python creature_couvee_pose.py <prefixe>

Ecrit <prefixe>3_base.png, <prefixe>4_base.png et <prefixe>5_base.png.
"""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

W, H = 1536, 1024
S = 2  # l'esquisse se peint deux fois plus grande, puis se reduit
SOL = 905  # le bas de la nappe de soie
FOND = (128, 128, 128)  # le gris moyen du brief
NOIR = (24, 20, 22)
OEUF = ((84, 68, 50), (136, 118, 88), (172, 156, 120), (198, 186, 152))  # de l'ombre a la lumiere, l'ivoire sale
TACHE = (108, 84, 58)
SOIE = ((104, 104, 110), (172, 172, 177), (202, 202, 205))  # le creux, le plat, l'arete : toujours loin du gris du fond

# un oeuf : le centre (ecart au milieu, y), les rayons, l'inclinaison en degres ; du plus loin au plus proche
OEUFS = {
    3: [(195, 520, 135, 172, 16), (-150, 455, 190, 246, -9), (75, 690, 142, 160, 34)],
    4: [(25, 350, 150, 195, 11), (-265, 500, 165, 212, -18), (290, 545, 145, 182, 22), (10, 625, 188, 222, 5)],
    5: [(165, 350, 145, 188, 15), (-165, 385, 180, 232, -11), (-430, 610, 138, 168, -30), (425, 590, 150, 186, 25),
        (40, 660, 190, 218, 7)],
}
DEMI = {3: 470, 4: 560, 5: 650}  # la demi-largeur de la toile au sol
# la toile, devant les oeufs : ses points d'accroche (ecart au milieu, y), de gauche a droite ; elle se creuse entre eux
ACCROCHES = {
    3: [(-285, 590), (-110, 670), (30, 790), (170, 735), (290, 630)],
    4: [(-395, 630), (-235, 700), (-110, 665), (60, 810), (190, 715), (400, 655)],
    5: [(-540, 715), (-345, 700), (-200, 620), (-80, 780), (110, 830), (235, 715), (360, 775), (535, 690)],
}


def courbe(points, pas=40):
    """Les points d'une courbe de Catmull-Rom qui passe par tous les points donnes."""
    p = [points[0], *points, points[-1]]
    out = []
    for i in range(1, len(p) - 2):
        for k in range(pas):
            t = k / pas
            out.append(tuple(0.5 * (2 * p[i][a] + (p[i + 1][a] - p[i - 1][a]) * t
                                    + (2 * p[i - 1][a] - 5 * p[i][a] + 4 * p[i + 1][a] - p[i + 2][a]) * t * t
                                    + (3 * p[i][a] - p[i - 1][a] - 3 * p[i + 1][a] + p[i + 2][a]) * t ** 3)
                             for a in (0, 1)))
    return out + [points[-1]]


def oeuf(im, x, y, rx, ry, angle, alea):
    """Un oeuf bossele et tache, la lumiere en haut a gauche."""
    n = int(ry * 2.6 * S)
    bosses = [(alea.uniform(0, math.tau), alea.randint(3, 6), alea.uniform(0.008, 0.018)) for _ in range(3)]

    def forme(part, dx=0.0, dy=0.0):
        pts = []
        for k in range(96):
            a = k / 96 * math.tau
            r = part + sum(f * math.sin(m * a + p) for p, m, f in bosses)
            pince = 1 - 0.10 * -math.sin(a)  # la pointe en haut, le gros bout en bas
            pts.append((n / 2 + (dx * rx + math.cos(a) * rx * r * pince) * S, n / 2 + (dy * ry + math.sin(a) * ry * r) * S))
        return pts

    t = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(t)
    d.polygon(forme(1 + 10 / rx), fill=NOIR)
    for part, dx, dy, c in ((1, 0, 0, OEUF[0]), (0.88, -0.07, -0.07, OEUF[1]), (0.68, -0.15, -0.17, OEUF[2]),
                            (0.36, -0.27, -0.36, OEUF[3])):
        d.polygon(forme(part, dx, dy), fill=c)
    for _ in range(16):
        a, r, m = alea.uniform(0, math.tau), alea.uniform(0.1, 0.8), alea.uniform(4, 13)
        cx, cy = n / 2 + math.cos(a) * rx * r * S, n / 2 + math.sin(a) * ry * r * S
        d.ellipse([cx - m * S, cy - m * 0.7 * S, cx + m * S, cy + m * 0.7 * S], fill=TACHE)
    t = t.rotate(-angle, Image.BICUBIC)
    im.paste(t, (int((W / 2 + x) * S - n / 2), int(y * S - n / 2)), t)


def creux(a, b, part, pas=24):
    """Le bord d'une toile tendue de a vers b : une chainette, qui pend de <part> de l'ecart."""
    fleche = math.dist(a, b) * part
    return [(a[0] + (b[0] - a[0]) * k / pas, a[1] + (b[1] - a[1]) * k / pas + fleche * math.sin(math.pi * k / pas))
            for k in range(pas + 1)]


def toile(im, demi, accroches, alea):
    """La soie : une seule nappe souple, accrochee aux oeufs par des pointes, qui s'etale au sol."""
    points = [(-demi, SOL - 12), *accroches, (demi, SOL - 12)]
    haut = []
    for i, (a, b) in enumerate(zip(points, points[1:])):
        haut += creux(a, b, 0.20 if 0 < i < len(points) - 2 else 0.16)
    bas = [(demi * math.cos(k / 30 * math.pi), SOL - 12 + 46 * math.sin(k / 30 * math.pi) ** 0.7 + alea.uniform(-4, 4))
           for k in range(31)]
    d = ImageDraw.Draw(im)
    contour = [((W / 2 + x) * S, y * S) for x, y in haut + bas]
    d.polygon(contour, fill=SOIE[1])
    d.line(contour + contour[:2], fill=NOIR, width=9 * S, joint="curve")
    for i, (x, y) in enumerate(accroches):  # les plis : ils partent des accroches et s'ouvrent vers le sol
        for k, ecart in enumerate((-0.30 - alea.uniform(0, 0.15), alea.uniform(-0.08, 0.08), 0.30 + alea.uniform(0, 0.15))):
            pied = (max(70 - demi, min(demi - 70, x * 1.06 + ecart * 230)), SOL - 8 - abs(ecart) * 60)
            pli = courbe([(x, y + 24), (x + ecart * 60, (y + pied[1]) / 2 + 14), pied], 60)
            for j, (px, py) in enumerate(pli[:-1]):
                r = 2.5 + 3.5 * j / len(pli)
                d.ellipse([(W / 2 + px - r) * S, (py - r) * S, (W / 2 + px + r) * S, (py + r) * S], fill=SOIE[(0, 2, 0)[k]])


def fond_du_tas(im, oeufs):
    """Le creux presque noir entre les oeufs : sans lui, le gris du fond y paraitrait, et le masque le percerait."""
    pts = [((W / 2 + x) * S, (y + ry * 0.25) * S) for x, y, _, ry, _ in sorted(oeufs)]
    d = ImageDraw.Draw(im)
    d.polygon([(pts[0][0], (SOL - 60) * S), *pts, (pts[-1][0], (SOL - 60) * S)], fill=NOIR)


def esquisse(nombre):
    alea = random.Random(nombre)
    im = Image.new("RGB", (W * S, H * S), FOND)
    fond_du_tas(im, OEUFS[nombre])
    for o in OEUFS[nombre]:
        oeuf(im, *o, alea)
    toile(im, DEMI[nombre], ACCROCHES[nombre], alea)
    return im.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.2))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    for nombre in OEUFS:
        esquisse(nombre).save(f"{sys.argv[1]}{nombre}_base.png")
        print(f"{sys.argv[1]}{nombre}_base.png")
