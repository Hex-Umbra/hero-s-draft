"""Le sac du Hobgobelin pillard : ses esquisses dessinées par le code, au cadrage de la figure.

Le Pillard se génère seul, le poing fermé en anneau ; le sac va sur ses propres calques. Le code donne la forme de
chaque état (vide, moitié, plein, crevé), à l'échelle de la figure ; ComfyUI repeint la toile :

    python creature_pillard_sac.py esquisse <état> <préfixe>_base.png [--sur <aperçu.png>]
    python comfy_gen.py <préfixe> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors \\
        --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --size 1024x1024 --denoise 0.6

Une esquisse est un carré de 1024, posé dans la figure (1024 x 1536) à l'ORIGINE : un pixel y vaut un pixel de la
figure, donc le sac et le corps passent à la grille fine à la même réduction. `--sur` pose l'esquisse derrière la figure.

    python creature_pillard_sac.py sprites [--hauteur 420] [--creve <image repeinte>]

Met les images repeintes et retenues, `hobgobelin_pillard_sac_<état>_brute.png`, sur la grille du Pillard, et écrit
`hobgobelin_pillard_sac_<état>.aseprite` (calques Ombre et Sac). Les trois sacs tenus ont tous le même canevas, à
superposer derrière `hobgobelin_pillard.aseprite` : milieux alignés, bas alignés. Le sac crevé a le sien.
"""
import argparse
import math
import os
import random
from collections import deque
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageDraw, ImageFilter

from creature_grille import MARGE, SHADOW
from creature_layers import _lab, own_palette, write

ART = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
FIGURE = os.path.join(ART, "sprites", "gobelin", "boss", "hobgobelin_pillard")
TAILLE = 1024
ORIGINE = (500, 560)      # le coin de l'esquisse, dans la figure
POING = (848, 960)        # le centre de l'anneau du poing, dans la figure
K = 4                     # une case de l'esquisse, en pixels de la figure
FOND = (146, 146, 142)

TOILE = [(38, 33, 31), (66, 58, 51), (98, 88, 76), (130, 119, 102), (160, 148, 127), (188, 176, 152)]
PIECE = [(92, 58, 22), (156, 108, 34), (214, 166, 62), (246, 216, 122)]
CORDE = [(62, 44, 28), (112, 82, 50), (156, 122, 78)]

# par état : (hauteur dans la figure, centre x, demi-largeur gauche, demi-largeur droite), du col au sol ; puis les plis
ETATS = {
    "plein": dict(profil=[(892, 838, 30, 26), (930, 842, 20, 20), (1006, 852, 20, 20), (1040, 872, 40, 52),
                          (1090, 910, 100, 118), (1160, 950, 165, 180), (1250, 975, 208, 222), (1340, 985, 222, 236),
                          (1410, 985, 212, 226), (1452, 985, 180, 196), (1470, 985, 140, 158)], plis=.55, bosses=26),
    "moitie": dict(profil=[(892, 838, 30, 26), (930, 842, 20, 20), (1006, 852, 20, 20), (1060, 866, 30, 34),
                           (1140, 890, 52, 60), (1215, 918, 96, 104), (1290, 945, 148, 156), (1370, 958, 174, 186),
                           (1430, 960, 168, 184), (1458, 960, 150, 164), (1470, 960, 120, 132)], plis=.8, bosses=14),
    "vide": dict(profil=[(892, 838, 30, 26), (930, 842, 20, 20), (1006, 852, 20, 20), (1080, 862, 30, 34),
                         (1180, 880, 40, 50), (1290, 884, 62, 54), (1380, 902, 70, 88), (1430, 915, 98, 108),
                         (1456, 925, 118, 132), (1470, 925, 108, 122)], plis=1.15, bosses=4),
}


def entre(profil, y):
    if y < profil[0][0] or y > profil[-1][0]:
        return None
    for a, b in zip(profil, profil[1:]):
        if a[0] <= y <= b[0]:
            t = (y - a[0]) / (b[0] - a[0])
            t = t * t * (3 - 2 * t)
            return [a[i] + (b[i] - a[i]) * t for i in (1, 2, 3)]


def piece(d, x, y, r, plat=.55):
    """Une pièce posée à plat, en cases : la tranche, la face, un éclat en haut à gauche."""
    h = max(1, round(r * plat))
    d.ellipse([x - r, y - h + 1, x + r, y + h + 1], fill=PIECE[0])
    d.ellipse([x - r, y - h, x + r, y + h], fill=PIECE[2])
    if r > 2:
        d.ellipse([x - r + 1, y - h + 1, x + r - 1, y + h - 1], fill=PIECE[1])
        d.ellipse([x - r + 2, y - h + 1, x + r - 2, y + h - 1], fill=PIECE[2])
    d.point([(x - r // 2, y - h + 1), (x - r // 2 + 1, y - h + 1)], fill=PIECE[3])


def esquisse(etat, graine=7):
    e, n, rnd = ETATS[etat], TAILLE // K, random.Random(graine)
    im = Image.new("RGB", (n, n), FOND)
    p = im.load()
    prof = e["profil"]
    haut, bas = prof[3][0], prof[-1][0]
    bosses = [(rnd.uniform(-.8, .8), rnd.uniform(.35, .97), rnd.uniform(.12, .22)) for _ in range(e["bosses"])]
    phases = [rnd.uniform(0, 6.28) for _ in range(3)]
    for j in range(n):
        y = ORIGINE[1] + j * K + K / 2
        m = entre(prof, y)
        if not m:
            continue
        for i in range(n):
            x = ORIGINE[0] + i * K + K / 2
            u = (x - m[0]) / (m[1] if x < m[0] else m[2])
            if abs(u) > 1 or y > bas - 46 * abs(u) ** 3:   # le bas s'arrondit au sol
                continue
            v = (y - haut) / (bas - haut)
            nz = math.sqrt(max(0, 1 - u * u))
            lum = .42 * nz - .34 * u - .30 * (v - .45) + .10
            # les plis partent du col et s'ouvrent vers le bas
            f = max(0, 1 - max(0, v) * 1.05) * e["plis"] + .10 * e["plis"]
            a = u * 7.5 + .7 * math.sin(v * 5 + phases[0]) + phases[1]
            lum += f * (.30 * math.sin(a) + .16 * math.sin(a * 2.3 + phases[2]))
            for bu, bv, br in bosses:
                q = ((u - bu) / br) ** 2 + ((v - bv) / (br * .8)) ** 2
                if q < 1:
                    lum += .10 * (1 - q) * (1 if (u - bu) + (v - bv) < 0 else -1.3)
            lum += rnd.uniform(-.03, .03)
            if abs(u) > .93 or y > bas - 8 - 46 * abs(u) ** 3:
                lum -= .30
            p[i, j] = TOILE[max(0, min(5, int(lum * 6 + 1.1)))]
    d = ImageDraw.Draw(im)

    def c(x, y):
        return round((x - ORIGINE[0]) / K), round((y - ORIGINE[1]) / K)
    # la corde, sous le poing
    for k in range(3):
        x0, y0 = c(826, 1022 + k * 8)
        x1, _ = c(880 + k * 3, 0)
        d.line([(x0 - k, y0), (x1, y0 + 1)], fill=CORDE[2 if k == 0 else 1])
        d.line([(x0 - k, y0 + 1), (x1, y0 + 2)], fill=CORDE[0])
    for x, y, l in ((884, 1034, 9), (892, 1032, 6)):
        a, b = c(x, y)
        d.line([(a, b), (a + 2, b + l)], fill=CORDE[1])
    if etat in ("plein", "moitie"):
        # une piece rapiecee, ses points de couture ; un accroc d'ou l'or se voit
        x, y = (1040, 1290) if etat == "plein" else (1000, 1350)
        a, b = c(x, y)
        w, h = (17, 15) if etat == "plein" else (13, 11)
        q = [(a, b + 1), (a + w, b - 2), (a + w + 2, b + h - 1), (a + 1, b + h + 1)]
        d.polygon(q, fill=TOILE[2], outline=TOILE[0])
        for (xa, ya), (xb, yb) in zip(q, q[1:] + q[:1]):
            for t in (.2, .5, .8):
                xx, yy = round(xa + (xb - xa) * t), round(ya + (yb - ya) * t)
                d.line([(xx - 1, yy - 1), (xx + 1, yy + 1)], fill=TOILE[5])
    if etat == "plein":
        a, b = c(905, 1210)
        d.polygon([(a - 12, b + 3), (a - 2, b - 5), (a + 10, b - 3), (a + 13, b + 3), (a + 4, b + 8), (a - 6, b + 8)], fill=TOILE[0])
        for dx, dy, r in ((-6, 2, 4), (6, 1, 4), (0, -1, 4), (2, 4, 4), (-3, 5, 3)):
            piece(d, a + dx, b + dy, r, .8)
        for x, y, r in ((790, 1474, 5), (1170, 1478, 5), (1206, 1468, 5), (840, 1486, 5)):
            piece(d, *c(x, y), r)
    return im.resize((TAILLE, TAILLE), Image.NEAREST)


def crevee(graine=11):
    """Le sac crevé : la toile affaissée au sol, éventrée à gauche, l'or qui en coule. Seul, sans le poing."""
    n, rnd = TAILLE // K, random.Random(graine)
    im = Image.new("RGB", (n, n), FOND)
    p, d = im.load(), ImageDraw.Draw(im)
    cx, sol = 134, 190
    crete = [(-62, 0), (-54, 11), (-40, 19), (-26, 31), (-12, 35), (0, 30), (12, 38), (26, 34), (38, 24), (50, 22), (60, 12), (70, 6), (76, 0)]
    for (xa, ha), (xb, hb) in zip(crete, crete[1:]):
        for x in range(xa, xb):
            t = (x - xa) / (xb - xa)
            h = ha + (hb - ha) * t
            u = x / 76
            bas = sol + round(7 * math.sqrt(max(0, 1 - u * u)))
            for y in range(round(sol - h), bas):
                v = (y - (sol - h)) / (bas - sol + h)
                lum = .62 - .50 * v - .22 * u + .20 * math.sin(x * .32 + v * 3.4) + .12 * math.sin(x * .71 - v * 5) + rnd.uniform(-.03, .03)
                if v < .06 or y >= bas - 2:
                    lum -= .28
                p[cx + x, y] = TOILE[max(0, min(5, int(lum * 6 + .6)))]
    # la dechirure, ses bords effiloches, puis l'or qui coule vers nous
    dech = [(-52, 6), (-44, -8), (-36, -4), (-30, -18), (-22, -9), (-14, -20), (-8, -7), (0, -10), (2, 2), (-6, 7), (-30, 10)]
    d.polygon([(cx + x, sol + y) for x, y in dech], fill=TOILE[0])
    for (xa, ya), (xb, yb) in zip(dech[:9], dech[1:9]):
        d.line([(cx + xa, sol + ya), (cx + xb, sol + yb)], fill=TOILE[5])
    tas = [(rnd.gauss(-26, 20), rnd.uniform(-6, 20)) for _ in range(74)]
    for x, y in sorted(tas, key=lambda q: q[1]):
        if y < 2 and abs(x + 26) > 20:
            continue
        piece(d, round(cx + x * (1 + max(0, y) / 26)), round(sol + y), 5 if y > 4 else 4)
    for x, y in ((-84, 12), (-70, 24), (34, 22), (52, 16)):
        piece(d, cx + x, sol + y, 5)
    # le col denoue et sa corde, a droite
    d.line([(cx + 62, sol - 8), (cx + 74, sol - 2), (cx + 84, sol + 6), (cx + 96, sol + 5)], fill=CORDE[1], width=2)
    d.line([(cx + 62, sol - 9), (cx + 74, sol - 3), (cx + 84, sol + 5)], fill=CORDE[2])
    return im.resize((TAILLE, TAILLE), Image.NEAREST)


def fond_hors(im):
    """La couche alpha d'une esquisse : tout ce qui n'est pas le fond."""
    m = Image.new("L", im.size, 255)
    m.putdata([0 if c == FOND else 255 for c in im.getdata()])
    return m


def detoure(im, noirs=False):
    """Le sac seul : le fond gris et les ombres peintes, atteints depuis les bords, s'en vont. `noirs` retire aussi une
    ombre noire collée au sac, en lui laissant un contour de 5 pixels."""
    w, h = im.size
    px = im.load()

    def dehors(c):
        gris = max(c) - min(c) < 13
        return (gris and 58 < sum(c) / 3 < 162) or (noirs and max(c) < 48)
    vu = Image.new("L", im.size, 0)
    v, file = vu.load(), deque()
    for x in range(w):
        file.extend(((x, 0), (x, h - 1)))
    for y in range(h):
        file.extend(((0, y), (w - 1, y)))
    while file:
        x, y = file.popleft()
        if 0 <= x < w and 0 <= y < h and not v[x, y] and dehors(px[x, y]):
            v[x, y] = 255
            file.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))
    corps = vu.point(lambda a: 255 - a).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
    m = corps.copy()
    if noirs:
        pres, a = corps.filter(ImageFilter.MaxFilter(11)).load(), m.load()
        for y in range(h):
            for x in range(w):
                if pres[x, y] and v[x, y] and max(px[x, y]) < 48:
                    a[x, y] = 255
    # les miettes : tout morceau de moins de 300 pixels
    a, vus = m.load(), set()
    for y in range(h):
        for x in range(w):
            if a[x, y] and (x, y) not in vus:
                bout, file = [], [(x, y)]
                vus.add((x, y))
                while file:
                    i, j = file.pop()
                    bout.append((i, j))
                    for q in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                        if 0 <= q[0] < w and 0 <= q[1] < h and a[q] and q not in vus:
                            vus.add(q)
                            file.append(q)
                if len(bout) < 300:
                    for q in bout:
                        a[q] = 0
    return m


def piece_calmee(im):
    """La pièce recousue du sac plein : son damier serré scintillerait une fois réduit ; un losange uni, à gros points."""
    cx, cy, r = 573, 745, 76
    o = im.copy()
    d = ImageDraw.Draw(o)
    q = [(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)]
    d.polygon(q, fill=(88, 78, 68))
    d.polygon([(cx, cy - r + 12), (cx + r - 12, cy), (cx, cy + r - 12), (cx - r + 12, cy)], fill=(104, 94, 81))
    for (xa, ya), (xb, yb) in zip(q, q[1:] + q[:1]):
        d.line([(xa, ya), (xb, yb)], fill=(52, 44, 38), width=5)
        for t in (.18, .5, .82):
            x, y = xa + (xb - xa) * t, ya + (yb - ya) * t
            nx, ny = (x - cx) / r, (y - cy) / r
            d.line([(x - nx * 16, y - ny * 16), (x + nx * 16, y + ny * 16)], fill=(188, 176, 152), width=6)
    return o


def reduit(im, m, x0, y0, l, h, cote):
    """Le sac sur la grille : `cote` pixels de la figure par case, depuis (x0, y0), dans le repère de l'image."""
    grand = Image.new("RGB", (round(l * cote) + 8, round(h * cote) + 8))
    masque = Image.new("L", grand.size, 0)
    grand.paste(im, (-math.floor(x0), -math.floor(y0)))
    masque.paste(m, (-math.floor(x0), -math.floor(y0)))
    fx, fy = x0 - math.floor(x0), y0 - math.floor(y0)
    boite = (fx, fy, fx + l * cote, fy + h * cote)
    noir = Image.composite(grand, Image.new("RGB", grand.size), masque).resize((l, h), Image.BOX, box=boite)
    couvre = masque.resize((l, h), Image.BOX, box=boite)
    out = Image.new("RGBA", (l, h), (0, 0, 0, 0))
    p, n, c = out.load(), noir.load(), couvre.load()
    for y in range(h):
        for x in range(l):
            if c[x, y] >= 128:
                p[x, y] = tuple(min(255, round(k * 255 / c[x, y])) for k in n[x, y]) + (255,)
    return out


def ombre(sac):
    """L'ombre d'un sac : deux ellipses au pied de la toile, comme sous un boss, et un trait sous chaque pièce au sol."""
    l, h = sac.size
    p = sac.load()
    or_ = {(x, y) for y in range(h) for x in range(l) if p[x, y][3] and p[x, y][0] - p[x, y][2] > 62}
    toile = Image.new("L", sac.size, 0)
    t = toile.load()
    for y in range(h):
        for x in range(l):
            if p[x, y][3] and (x, y) not in or_:
                t[x, y] = 255
    toile = toile.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
    pied = toile.getbbox()[3] - 1
    x0, _, x1, _ = toile.crop((0, pied - 14, l, pied + 1)).getbbox()
    cx, rx, ry = (x0 + x1) / 2 + 4, (x1 - x0) / 2 + 9, min(9, max(5, (x1 - x0) * .08))
    o = Image.new("RGBA", sac.size, (0, 0, 0, 0))
    q = o.load()
    for y in range(h):
        for x in range(l):
            r = math.hypot((x + .5 - cx) / rx, (y + .5 - pied) / ry)
            if r < 1:
                q[x, y] = (18, 14, 16, 155 if r < .8 else 80)
    for x, y in or_:
        for dx, dy in ((1, 1), (2, 2)):
            if y > pied - 20 and x + dx < l and y + dy < h:
                q[x + dx, y + dy] = (18, 14, 16, 155)
    return o


def prepare(tache):
    """Un état : son image repeinte, détourée, sur la grille du Pillard."""
    etat, chemin, hauteur = tache
    masque = Image.open(FIGURE + "_masque.png").convert("L").point(lambda a: 255 if a > 128 else 0)
    bx0, by0, bx1, by1 = masque.getbbox()
    cote = (by1 - by0) / hauteur
    demi = 230                                          # la demi-largeur du canevas commun, en cases
    im = Image.open(chemin).convert("RGB")
    if etat == "plein":
        im = piece_calmee(im)
    if etat == "vide":                                  # un reste clair dans l'ombre peinte
        ImageDraw.Draw(im).rectangle([488, 858, 502, 894], fill=(37, 27, 27))
    m = detoure(im, noirs=etat in ("vide", "moitie"))
    if etat == "creve":
        a, b, c, d = m.getbbox()
        l, h = math.ceil((c - a) / cote) + 24, math.ceil((d - b) / cote) + 4 + MARGE
        return etat, reduit(im, m, a - 12 * cote, d - (h - MARGE) * cote, l, h, cote)
    x0, y0 = (bx0 + bx1) / 2 - demi * cote, by1 - (hauteur + 4) * cote
    return etat, reduit(im, m, x0 - ORIGINE[0], y0 - ORIGINE[1], 2 * demi, hauteur + 4 + MARGE, cote)


def sprites(hauteur, creve):
    taches = [(e, creve if e == "creve" and creve else f"{FIGURE}_sac_{e}_brute.png", hauteur) for e in ("vide", "moitie", "plein", "creve")]
    with ProcessPoolExecutor(4) as pool:
        sacs = dict(pool.map(prepare, taches))
    # une seule palette pour les quatre états : la toile ne change pas de couleur quand le sac se remplit
    tous = [c[:3] for s in sacs.values() for c in s.get_flattened_data() if c[3]]
    palette = own_palette(tous, final=20)
    labs, memo = [_lab(v) for v in palette], {}
    for etat, s in sacs.items():
        p = s.load()
        for y in range(s.height):
            for x in range(s.width):
                if p[x, y][3]:
                    v = p[x, y][:3]
                    if v not in memo:
                        memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(_lab(v), labs[i]))]
                    p[x, y] = memo[v] + (255,)
        write(f"pillard_sac_{etat}", [(SHADOW, ombre(s)), ("Sac", s)], f"{FIGURE}_sac_{etat}.aseprite", (SHADOW, "Sac"), palette)
        print(etat, s.size, s.getchannel("A").getbbox(), len(palette), "couleurs")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = ap.add_subparsers(dest="action", required=True)
    e = s.add_parser("esquisse")
    e.add_argument("etat", choices=sorted(ETATS) + ["creve"])
    e.add_argument("sortie")
    e.add_argument("--sur", help="un aperçu : l'esquisse derrière la figure")
    g = s.add_parser("sprites")
    g.add_argument("--hauteur", type=int, default=420, help="la hauteur du Pillard, en cases")
    g.add_argument("--creve", help="une autre image pour le sac crevé, à l'essai")
    a = ap.parse_args()
    if a.action == "sprites":
        sprites(a.hauteur, a.creve)
        return
    im = crevee() if a.etat == "creve" else esquisse(a.etat)
    im.save(a.sortie)
    if a.sur:
        o = Image.new("RGB", (1500, 1536), FOND)
        o.paste(im, ORIGINE, fond_hors(im))
        o.paste(Image.open(FIGURE + "_figure.png").convert("RGB"), (0, 0), Image.open(FIGURE + "_masque.png").convert("L"))
        o.save(a.sur)


if __name__ == "__main__":
    main()
