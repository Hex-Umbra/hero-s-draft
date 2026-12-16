"""L'esquisse peinte du Roi des slimes, l'image de depart de son premier tour (le brief, roi_slimes_brief.md).

Une montagne de gelee affaissee, vue de face, aux paupieres lourdes : l'orage a gauche, le givre a droite, la braise au
pied, le vert au visage et au ventre, fondus l'un dans l'autre ; la couronne avalee, basculee sous la gelee.

    python creature_roi_slimes_pose.py <prefixe>

ecrit <prefixe>_base.png, 1536 x 1024, a donner a comfy_gen.py --guide base sans autre guide.
"""
import math
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

L, H = 1536, 1024
FOND = (128, 128, 128)
SOL = 930
R = 2  # le corps se calcule a demi-taille, puis s'agrandit

VERT = ((20, 40, 38), (46, 82, 72), (84, 124, 106), (134, 166, 138), (198, 214, 178))
ORAGE = ((12, 8, 26), (32, 24, 56), (58, 46, 90), (92, 76, 130), (150, 134, 182))
GIVRE = ((38, 58, 80), (84, 116, 140), (130, 164, 180), (178, 204, 212), (228, 240, 244))
BRAISE = ((22, 11, 13), (62, 22, 19), (112, 39, 23), (160, 68, 30), (216, 128, 56))

# Le pourtour : la hauteur, puis la demi-largeur a gauche et a droite de l'axe.
AXE = 768
PROFIL = ((122, 0, 0), (126, 70, 78), (140, 130, 138), (170, 186, 190), (220, 232, 236), (300, 262, 262), (400, 282, 278),
          (500, 312, 304), (590, 362, 350), (670, 436, 420), (740, 520, 500), (800, 580, 566), (850, 606, 604), (890, 596, 600), (SOL, 540, 548))


def lisse(t):
    return t * t * (3 - 2 * t)


def demi(y, cote):
    for (y0, *a), (y1, *b) in zip(PROFIL, PROFIL[1:]):
        if y0 <= y <= y1:
            t = (y - y0) / (y1 - y0)
            return a[cote] + (b[cote] - a[cote]) * t
    return 0


def rampe(r, t):
    t = max(0.0, min(0.999, t)) * (len(r) - 1)
    i = int(t)
    u = t - i
    return [a + (b - a) * u for a, b in zip(r[i], r[i + 1])]


def poids(x, y):
    """La part de chaque matiere en un point de la toile."""
    u, v = (x - AXE) / 600, (y - 122) / (SOL - 122)
    n = 0.07 * math.sin(x / 83 + y / 121) + 0.05 * math.sin(y / 47 - x / 139 + 1) + 0.03 * math.sin(x / 29 + y / 37)
    bord = 0.30 + 0.26 * v  # les flancs reculent quand le corps s'elargit
    return (max(0.0, 1.1 - max(0, abs(u) - bord * 0.45) * 2.6 - max(0, v - 0.70) * 5 + n),
            max(0.0, (-u - bord) * 4.2 + 0.75 + n * 3 - max(0, v - 0.80) * 5),
            max(0.0, (u - bord) * 4.2 + 1.05 - n * 3 - max(0, v - 0.86) * 5),
            max(0.0, (v - 0.74) * 6 + n * 5))


# Les festons du pied, de l'arriere vers l'avant : centre, demi-largeur, demi-hauteur.
LOBES = ((262, 862, 160, 64), (1286, 860, 160, 66), (1060, 884, 270, 70), (500, 886, 290, 74), (790, 900, 230, 58))


def bord_gelee(x):
    """Le bas de la gelee, qui retombe en gouttes inegales sur la braise du pied."""
    g = 0.55 * math.sin(x / 47 + 0.8) + 0.45 * math.sin(x / 79 + 2.1) + 0.25 * math.sin(x / 23)
    return 806 + (46 * g if g > 0 else 20 * g) - 34 * ((x - AXE) / 600) ** 2


def corps():
    w, h = L // R, H // R
    im = Image.new("RGB", (w, h), FOND)
    masque = Image.new("L", (w, h), 0)
    q, m = im.load(), masque.load()
    for j in range(h):
        y = j * R
        g, d = demi(y, 0), demi(y, 1)
        if g > 60:
            g, d = g + 5 * math.sin(y / 31), d + 5 * math.sin(y / 27 + 2)
        for i in range(w):
            x = i * R
            lum = None
            e = bord_gelee(x) - y  # au-dessus du bord, la gelee ; dessous, son ombre sur le pied
            for cx, cy, rx, ry in reversed(LOBES if e < 0 or abs(x - AXE) >= (g if x < AXE else d) else ()):
                a, b = (x - cx) / rx, (y - cy) / ry
                if a * a + b * b < 1:
                    z = math.sqrt(1 - a * a - b * b)
                    lum = 0.12 + 0.62 * max(0, -0.42 * a - 0.62 * b + 0.66 * z)
                    break
            if lum is None:
                dx = x - AXE
                larg = g if dx < 0 else d
                if larg <= 0 or abs(dx) >= larg or y > SOL:
                    continue
                u = dx / larg
                v = (y - 122) / (SOL - 122)
                z = math.sqrt(1 - u * u)
                haut = max(0, 1 - v * 2.6)
                # de longs plis lourds, qui se creusent vers le bas
                pli = math.sin(u * 8.5 + 1.1 * math.sin(v * 4 + u * 2)) * min(1, max(0, v - 0.28) * 2.2) * (0.35 + abs(u))
                lum = 0.16 + 0.52 * max(0, -0.46 * u + 0.5 * haut + 0.62 * z) + 0.13 * pli - 0.10 * max(0, v - 0.55)
                lum -= 0.22 * max(0, abs(u) - 0.90) / 0.10
                lum += 0.20 * max(0, 1 - abs(u - 0.66) / 0.22) * min(1, v * 3)  # la lumiere ressort du cote oppose
            dedans = abs(x - AXE) < (g if x < AXE else d) - 6
            if dedans and 0 <= e < 46:
                lum += 0.15 * math.sin(math.pi * (1 - e / 46) ** 0.7) - 0.12 * max(0, 1 - e / 9)
            elif dedans and -34 < e < 0:
                lum -= 0.16 * (1 + e / 34)
            fondu = max(0, min(1, (e + 14) / 60)) if dedans else 0
            p = [k ** 2 for k in poids(x, y - 120 * lisse(fondu) * min(1, max(0, (y - 560) / 200)))]
            s = sum(p) or 1
            c = [0, 0, 0]
            for k, r in zip(p, (VERT, ORAGE, GIVRE, BRAISE)):
                t = rampe(r, lum + (0.30 if r is GIVRE else 0))
                for n in range(3):
                    c[n] += t[n] * k / s
            q[i, j] = tuple(round(n) for n in c)
            m[i, j] = 255
    return im.resize((L, H), Image.BICUBIC), masque.resize((L, H), Image.BICUBIC).point(lambda v: 255 * (v > 127))


def trait(d, pts, large, fin, couleur):
    """Un trait en segments qui s'affine d'un bout a l'autre."""
    n = len(pts) - 1
    for k in range(n):
        e = large + (fin - large) * k / max(1, n - 1)
        d.line([pts[k], pts[k + 1]], fill=couleur, width=round(e))
        x, y = pts[k + 1]
        d.ellipse([x - e / 2, y - e / 2, x + e / 2, y + e / 2], fill=couleur)


def pic(d, x, y, angle, long):
    """Un pic de glace plante dans le flanc : une face claire, une face sombre."""
    a = math.radians(angle)
    c, s, b = math.cos(a), math.sin(a), long * 0.17
    p0, p1, pointe = (x - s * b, y + c * b), (x + s * b, y - c * b), (x + c * long, y + s * long)
    d.polygon([p0, p1, pointe], fill=(112, 152, 178))
    d.polygon([(x, y), p1, pointe], fill=(220, 238, 244))
    d.line([p0, pointe, p1], fill=(34, 50, 70), width=4)


def couronne(large):
    """Une couronne d'or terni vue un peu de dessus, une pointe tordue, sur sa propre toile transparente."""
    S = 3
    c = Image.new("RGBA", (large * 2 * S, large * 2 * S))
    d = ImageDraw.Draw(c)
    cx, cy, w, e = large * S, round(large * 1.2) * S, large / 2 * S, large * 0.13 * S
    haut, trait_ = large * 0.22 * S, (34, 24, 16, 255)

    def bord(t, y):
        return cx + w * math.cos(t), y + e * math.sin(t)

    def rang(debut, pas, teinte, n, torsion=None):
        for k in range(n):
            a, b = debut + pas * k, debut + pas * (k + 1)
            p, r = bord(a, cy - haut), bord(b, cy - haut)
            mx, my = (p[0] + r[0]) / 2, (p[1] + r[1]) / 2 - large * (0.36 if k % 2 == 0 else 0.28) * S
            if k == torsion:
                mx, my = mx + large * 0.09 * S, my + large * 0.10 * S
            d.polygon([p, (mx, my), r], fill=teinte)
            d.line([p, (mx, my), r], fill=trait_, width=3 * S)
            d.ellipse([mx - 4 * S, my - 4 * S, mx + 4 * S, my + 4 * S], fill=teinte, outline=trait_, width=S)

    rang(math.pi, math.pi / 4, (84, 62, 30, 255), 4)  # le fond de la couronne, plus sombre
    d.ellipse([cx - w, cy - haut - e, cx + w, cy - haut + e], fill=(58, 42, 22, 255), outline=trait_, width=2 * S)
    bande = [bord(math.pi * k / 40, cy) for k in range(41)] + [bord(math.pi - math.pi * k / 40, cy - haut) for k in range(41)]
    rang(0, math.pi / 5, (166, 130, 62, 255), 5, torsion=3)
    d.polygon(bande, fill=(150, 116, 54, 255))
    d.line(bande + bande[:1], fill=trait_, width=3 * S)
    d.line([bord(math.pi * k / 40, cy - haut * 0.82) for k in range(3, 38)], fill=(206, 172, 98, 255), width=3 * S)
    for k in range(5):
        x, y = bord(math.pi * (k + 0.5) / 5, cy - haut * 0.42)
        r = large * 0.035 * S
        d.ellipse([x - r, y - r, x + r, y + r], fill=(96, 34, 40, 255) if k % 2 == 0 else (36, 44, 58, 255), outline=trait_, width=2 * S)
    return c.resize((large * 2, large * 2), Image.LANCZOS)


def bulles(im, masque, liste, force=1.0):
    """Des bulles prises dans la gelee : un cerne fonce, un croissant clair, un point de lumiere."""
    c = Image.new("RGBA", (L, H))
    d = ImageDraw.Draw(c)
    for x, y, e in liste:
        d.ellipse([x - e, y - e, x + e, y + e], fill=(190, 216, 190, 46), outline=(16, 38, 38, 200), width=max(3, e // 6))
        d.arc([x - e * 0.66, y - e * 0.66, x + e * 0.66, y + e * 0.66], 20, 110, fill=(196, 220, 190, 220), width=max(3, e // 6))
        d.ellipse([x - e * 0.5, y - e * 0.55, x - e * 0.12, y - e * 0.17], fill=(232, 242, 220, 240))
    im.paste(c.convert("RGB"), (0, 0), ImageChops.multiply(c.getchannel("A").point(lambda v: round(v * force)), masque))


def avale(im, masque, cx, cy, large, angle):
    """La couronne noyee sous la gelee : assombrie autour, teintee par elle, jamais le decor derriere."""
    t = couronne(large).rotate(angle, Image.BICUBIC, center=(large, large))
    c = Image.new("RGBA", (L, H))
    c.paste(t, (cx - large, cy - large))
    a = c.getchannel("A")
    creux = ImageChops.multiply(a.filter(ImageFilter.GaussianBlur(26)).point(lambda v: round(v * 0.6)), masque)
    im.paste((18, 42, 40), (0, 0), creux)
    gelee = im.filter(ImageFilter.GaussianBlur(14))
    im.paste(Image.blend(c.convert("RGB"), gelee, 0.46), (0, 0), ImageChops.multiply(a, masque))
    bulles(im, masque, ((cx - 108, cy - 92, 17), (cx - 66, cy - 132, 10), (cx + 112, cy - 60, 13), (cx - 122, cy + 30, 11), (cx + 20, cy + 6, 9), (cx + 84, cy + 78, 12)))
    # la surface de la gelee passe devant elle : deux longs reflets
    reflet = Image.new("L", (L, H), 0)
    d = ImageDraw.Draw(reflet)
    d.arc([cx - 150, cy - 160, cx + 150, cy + 170], 186, 262, fill=170, width=15)
    d.arc([cx - 60, cy - 70, cx + 130, cy + 130], 196, 250, fill=120, width=9)
    im.paste((204, 224, 190), (0, 0), reflet.filter(ImageFilter.GaussianBlur(2)))


def yeux(im):
    """Deux ovales sombres, coupes net par une paupiere droite : ni cerne, ni pli, ni orbite."""
    S = 4
    for cx in (AXE - 118, AXE + 106):
        y, w, h = 350, 30, 50
        m = Image.new("L", (w * 2 * S, h * 2 * S), 0)
        d = ImageDraw.Draw(m)
        d.ellipse([0, 0, w * 2 * S, h * 2 * S], fill=255)
        d.rectangle([0, 0, w * 2 * S, round(h * 0.92) * S], fill=0)
        m = m.resize((w * 2, h * 2), Image.LANCZOS)
        im.paste((8, 20, 22), (cx - w, y - h), m)
        d = ImageDraw.Draw(im)
        d.rounded_rectangle([cx - w - 7, y - 11, cx + w + 7, y - 1], radius=5, fill=(26, 52, 48))
        d.ellipse([cx - 17, y + 8, cx - 7, y + 20], fill=(116, 152, 138))


VEINES = (((578, 232), (548, 300), (572, 352), (534, 430), (556, 486), (500, 580), (516, 630), (430, 716), (418, 766)),
          ((520, 350), (506, 420), (520, 470), (474, 548), (482, 596), (388, 690), (352, 770)),
          ((534, 430), (510, 470)), ((500, 580), (452, 616), (440, 650)), ((430, 716), (376, 730), (300, 790)))
CRAQUELURES = (((330, 846), (376, 872), (364, 900), (420, 926)), ((376, 872), (440, 862), (470, 838)),
               ((520, 850), (560, 880), (548, 908), (610, 930)), ((560, 880), (624, 868), (668, 884), (690, 920)), ((700, 846), (744, 872), (730, 902), (780, 932)),
               ((744, 872), (810, 866), (850, 890), (842, 926)), ((900, 852), (944, 880), (930, 912), (986, 930)), ((944, 880), (1010, 872), (1050, 892)),
               ((1080, 862), (1122, 884), (1112, 912), (1160, 928)), ((1122, 884), (1190, 880), (1230, 900)))
PICS = ((948, 196, -52, 92), (998, 262, -34, 112), (1026, 356, -18, 84), (1052, 470, -30, 104), (1118, 588, -40, 92), (1206, 690, -48, 108), (1292, 776, -42, 80))


def main(prefixe):
    im, masque = corps()
    toile = Image.new("RGB", (L, H), FOND)
    d = ImageDraw.Draw(toile)
    for p in PICS:
        pic(d, *p)
    contour = ImageChops.subtract(masque.filter(ImageFilter.MaxFilter(7)), masque)
    toile.paste((18, 22, 28), (0, 0), contour)
    avale(im, masque, 896, 690, 216, -54)
    yeux(im)
    d = ImageDraw.Draw(im)
    for p in VEINES:
        trait(d, p, 13, 6, (44, 30, 40))
        trait(d, p, 7, 3, (232, 200, 72))
    for p in CRAQUELURES:
        trait(d, p, 15, 8, (40, 14, 14))
        trait(d, p, 8, 4, (244, 150, 48))
    # les reflets nets et les bulles d'une gelee epaisse
    reflets = Image.new("L", (L, H), 0)
    r = ImageDraw.Draw(reflets)
    r.ellipse([584, 166, 724, 232], fill=235)
    r.ellipse([552, 250, 592, 318], fill=215)
    r.ellipse([846, 168, 930, 196], fill=170)
    r.rounded_rectangle([1012, 420, 1030, 560], radius=9, fill=150)
    for x, y, a, b in ((232, 836, 40, 11), (1314, 826, 52, 12)):
        r.ellipse([x - a, y - b, x + a, y + b], fill=170)
    im.paste((226, 238, 214), (0, 0), reflets.filter(ImageFilter.GaussianBlur(2.5)))
    bulles(im, masque, ((700, 470, 13), (640, 540, 20), (716, 590, 10), (800, 244, 12), (842, 280, 8), (612, 636, 12), (1130, 520, 14), (1096, 560, 8), (470, 560, 12)), 0.8)
    toile.paste(im, (0, 0), masque)
    toile.save(f"{prefixe}_base.png")
    print(f"{prefixe}_base.png")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
