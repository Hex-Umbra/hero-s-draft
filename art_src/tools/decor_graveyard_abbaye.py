"""Le plan du decor de combat du cimetiere, l'abbaye en ruine : la facade d'une abbaye sans toit, la nuit.

    python decor_graveyard_abbaye.py <plan.png> [<plan sous le gabarit.png>]

La camera est celle du gabarit (decor_gabarit.py). La facade se tient au fond, a Z_MUR rayons de l'arc ; la lune est
derriere sa rosace, et le sol se calcule point par point : un point est eclaire si le rayon qui vient de la lune
passe par une ouverture du mur, ou par-dessus. La rosace se dessine ainsi sur les dalles, sous l'ennemi du centre.
Les mesures de la facade sont en unites de 60 pixels de la grille de 640 x 360. Le plan est dessine sur cette grille,
en aplats, puis agrandi en 1280 x 720 : la matiere est le travail du generateur. Voir ../docs/workflow_decor_comfyui.md,
« Les decors d'arene de combat ».
"""
import argparse
import math
import random

from PIL import Image, ImageDraw

import decor_gabarit as dg

W, H = 640, 360
SORTIE = (1280, 720)
cam = dg.Camera(W)
Z_MUR = 5.0          # la profondeur de la facade, en rayons de l'arc
PIED = cam.y(Z_MUR)  # son pied, a l'ecran
U = 60               # une unite de la facade, en pixels
Q = cam.px(1, Z_MUR) / U  # un rayon de l'arc au pied du mur, en unites de la facade
LUNE = 0.9           # la pente des rayons : plus elle est forte, plus l'ombre du mur est courte
ROSACE = (1.56, 0.38)     # la hauteur de son centre et son rayon : juste sous la barre du haut du jeu
BAIES = (-4.9, -4.05, -3.2, -1.95, 1.95, 2.8, 4.05, 4.9)  # les baies des murs bas, de part et d'autre


def ramp(s):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in s.split()]


CIEL = ramp("14263c 1d364d 2c5167 4b7a88 7fb0ad")
NUAGE = ramp("28495e 3f6c7c")
PIERRE = ramp("1c2836 2a3a4a 3a4e5c 4c626d 617a80 8faba5")
SOL = ramp("2a3b46 354a52 43595f 526a6c 658079 7f9a8c 9fb7a0 bccdae")
HERBE = ramp("24403f 33564c 47705a")
OMBRE = (24, 36, 46)
LUEUR, DISQUE = (191, 224, 204), (242, 243, 212)

_alea = random.Random(5)
_V = [_alea.random() for _ in range(4096)]


def case(i, j):
    """Une valeur de 0 a 1 propre a une case : une pierre du mur, une dalle du sol."""
    return _V[(i * 374761 + j * 668265 + i * j * 31) & 4095]


def bruit(x, y, octaves=3):
    s = t = 0.0
    a = 1.0
    for k in range(octaves):
        xx, yy = x * 2 ** k + 17 * k, y * 2 ** k + 5 * k
        i, j = math.floor(xx), math.floor(yy)
        u, v = xx - i, yy - j
        u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        haut = case(i, j) + (case(i + 1, j) - case(i, j)) * u
        bas = case(i, j + 1) + (case(i + 1, j + 1) - case(i, j + 1)) * u
        s += a * (haut + (bas - haut) * v)
        t += a
        a *= 0.55
    return s / t


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def ton(rampe, v):
    return rampe[max(0, min(len(rampe) - 1, round(v * (len(rampe) - 1))))]


# ------------------------------------------------------------ la facade
def faite(x):
    """Le haut du mur, rompu : le pignon au centre, les murs bas qui s'ecroulent vers les bords."""
    a = abs(x)
    if a < 1.35:
        return 2.06 - 0.5 * a + 0.12 * (bruit(x * 9, 3, 1) - 0.5) - (0.5 if 0.62 < x else 0)
    base = 1.5 - 0.1 * a if x < 0 else 1.28 - 0.08 * a
    return base + 0.8 * (bruit(x * 1.7, 8) - 0.5) + (0.35 if -2.62 < x < -2.3 or 3.3 < x < 3.6 else 0)


def ogive(x, h, centre, demi, bas, pointe):
    dx = abs(x - centre)
    if dx > demi or not bas <= h <= pointe:
        return False
    depart = pointe - 1.45 * demi
    return h <= depart or math.hypot(dx + demi * 0.55, h - depart) <= demi * 1.55


def ouvert(x, h):
    """La lumiere passe-t-elle en ce point de la facade ?"""
    if h > faite(x) or ogive(x, h, 0, 0.36, 0, 1.08):
        return True
    centre, rayon = ROSACE
    r = math.hypot(x, h - centre)
    if r < rayon:  # la rosace : un moyeu, un anneau et huit rayons de pierre, assez gros pour survivre au generateur
        a = math.atan2(h - centre, x)
        return not (r < 0.08 or abs(r - 0.21) < 0.026 or (r > 0.08 and abs(math.sin(a * 4)) * r < 0.055))
    for c in BAIES:
        if ogive(x, h, c, 0.25, 0.22, 1.02):
            return abs(x - c) > 0.03 or h > 0.7
    return ogive(x, h, -0.95, 0.14, 0.1, 0.82) or ogive(x, h, 0.95, 0.14, 0.1, 0.82)


def facade(px):
    for y in range(round(PIED)):
        for x in range(W):
            fx, h = (x - W / 2) / U, (PIED - y) / U
            if ouvert(fx, h):
                if h < faite(fx) and not ouvert(fx - 0.045, h):
                    px[x, y] = PIERRE[4]  # l'epaisseur du mur, eclairee
                continue
            rang = math.floor(h / 0.12)
            brique = math.floor(fx / 0.26 + 0.5 * (rang & 1))
            v = 0.34 + 0.26 * (case(brique, rang) - 0.5) + 0.3 * (bruit(fx * 3, h * 3) - 0.5)
            if faite(fx) - h < 0.035 or ouvert(fx + 0.02, h) or ouvert(fx, h - 0.025):
                v += 0.45  # le lisere de lune
            px[x, y] = ton(PIERRE, v)


def sol(px):
    for y in range(round(PIED), H):
        z = cam.z(y + 0.5)
        for x in range(W):
            lat = cam.lateral(x + 0.5, z)
            v = 0.27 + 0.3 * (bruit(lat * 3.2, z * 2.4) - 0.5)
            rang = math.floor(z / 0.3)
            dalle = lat / 0.42 + 0.5 * (rang & 1)
            herbe = bruit(lat * 1.3 + 9, z * 1.3)
            # l'herbe gagne sur les dalles, davantage vers les cotes
            pousse = herbe > 0.60 - 0.1 * min(1, max(0, abs(lat) - 0.7))
            if not pousse:
                v += 0.16 * (case(math.floor(dalle), rang) - 0.5) + 0.04
                if min(dalle % 1, 1 - dalle % 1) * 0.42 * cam.px(1, z) < 0.8 or (z / 0.3) % 1 * 0.3 * cam.px(1, z) < 1.8:
                    v -= 0.16
            clair = ouvert(lat * Q, (Z_MUR - z) * LUNE)
            if clair:
                v += 0.34
            c = ton(SOL, v)
            px[x, y] = mix(c, HERBE[2 if clair else 0], 0.5) if pousse else c


# ------------------------------------------------------------ les objets
def ombre(img, boite):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).ellipse(boite, fill=130)
    img.paste(Image.new("RGB", (W, H), OMBRE), (0, 0), m)


def stele(img, x, y, h, l, penche):
    ombre(img, [x - l * 0.8, y - h * 0.06, x + l * 0.8, y + h * 0.12])
    d = ImageDraw.Draw(img)
    for dx, col in ((-l * 0.2, PIERRE[1]), (0, PIERRE[3])):
        pts = [(x - l / 2 + dx, y)]
        pts += [(x + dx - math.cos(a * math.pi / 10) * l / 2 + penche * h * 0.8, y - h * 0.68 - math.sin(a * math.pi / 10) * h * 0.32) for a in range(11)]
        d.polygon(pts + [(x + l / 2 + dx, y)], fill=col)
    d.line([(x + l / 2, y), (x + l / 2 + penche * h * 0.8, y - h * 0.68)], fill=PIERRE[5], width=max(1, round(l / 14)))


def croix(img, x, y, h, penche):
    """Une croix celte : le montant, les bras, l'anneau, le socle."""
    ombre(img, [x - h * 0.26, y - h * 0.04, x + h * 0.26, y + h * 0.08])
    d = ImageDraw.Draw(img)
    t, bras = h * 0.15, h * 0.28
    cx, cy = x + penche * h * 0.66, y - h * 0.66
    for dx, col in ((-t * 0.4, PIERRE[1]), (0, PIERRE[3])):
        d.polygon([(x - t / 2 + dx, y), (x + t / 2 + dx, y), (x + t / 2 + dx + penche * h, y - h), (x - t / 2 + dx + penche * h, y - h)], fill=col)
        d.rectangle([cx - bras + dx, cy - t / 2, cx + bras + dx, cy + t / 2], fill=col)
        d.rectangle([x - t * 1.3 + dx, y - h * 0.1, x + t * 1.3 + dx, y], fill=col)
    r = bras * 0.74
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=PIERRE[3], width=max(1, round(t * 0.45)))
    d.line([(x + t / 2, y - h * 0.1), (x + t / 2 + penche * h, y - h)], fill=PIERRE[5], width=max(1, round(h / 50)))


def pile(img, x, y, r, h):
    """Un pilier rompu de la nef, eclaire par la droite."""
    ombre(img, [x - r * 1.8, y - r * 0.4, x + r * 1.8, y + r * 0.7])
    d = ImageDraw.Draw(img)
    for i in range(-round(r), round(r) + 1):
        f = (i / r + 1) / 2
        d.line([(x + i, y), (x + i, y - h - 0.35 * r * bruit(i / r * 2, r, 1))], fill=ton(PIERRE, 0.12 + 0.6 * f * f))
    for k, yy in enumerate(range(round(y), round(y - h), -max(6, round(r * 1.5)))):
        if k:
            d.line([(x - r, yy), (x + r, yy)], fill=PIERRE[1])
    d.rectangle([x - r * 1.35, y - r * 0.8, x + r * 1.35, y], fill=PIERRE[2])
    d.line([(x - r * 1.35, y - r * 0.8), (x + r * 1.35, y - r * 0.8)], fill=PIERRE[5])


def blocs(img, x, y, s, alea):
    """Des pierres tombees du mur."""
    ombre(img, [x - 34 * s, y - 4 * s, x + 42 * s, y + 12 * s])
    d = ImageDraw.Draw(img)
    for _ in range(3):
        a, b, l, h = alea.uniform(-26, 10) * s, alea.uniform(-4, 8) * s, alea.uniform(20, 32) * s, alea.uniform(11, 18) * s
        d.polygon([(x + a, y + b), (x + a + l, y + b), (x + a + l, y + b - h), (x + a, y + b - h)], fill=PIERRE[2])
        d.polygon([(x + a, y + b - h), (x + a + l, y + b - h), (x + a + l - 4 * s, y + b - h - 6 * s), (x + a + 5 * s, y + b - h - 6 * s)], fill=PIERRE[5])


# nature, position laterale, profondeur, taille (rayons de l'arc), penche
OBJETS = [("stele", -1.75, 4.5, .26, .05), ("croix", -1.32, 4.7, .34, 0), ("stele", 1.36, 4.65, .24, -.06),
          ("croix", 1.86, 4.5, .36, .04), ("stele", 2.35, 4.4, .26, .08), ("stele", -2.3, 4.3, .28, -.06),
          ("croix", -2.85, 4.1, .38, 0), ("stele", 2.75, 4.0, .3, 0),
          ("stele", 1.95, 3.2, .34, .07), ("croix", -2.0, 2.95, .46, -.04),
          ("pile", -1.5, 3.3, .95, 0), ("pile", 1.5, 3.4, .55, 0), ("pile", 1.3, 2.3, 1.6, 0), ("pile", -1.3, 2.35, .6, 0)]


def plan():
    alea = random.Random(4)
    img = Image.new("RGB", (W, H))
    px = img.load()
    for y in range(round(PIED) + 1):
        for x in range(W):
            c = ton(CIEL, (y / PIED) ** 1.1)
            n = bruit(x / 110, y / 20, 4)
            px[x, y] = NUAGE[n > 0.6] if n > 0.53 else c
    m = Image.new("L", (W, H), 0)  # la lune, derriere la rosace, et son halo
    cy = PIED - ROSACE[0] * U
    for r in range(74, 22, -2):
        ImageDraw.Draw(m).ellipse([W / 2 - r, cy - r, W / 2 + r, cy + r], fill=round(170 * (1 - (r - 22) / 52) ** 1.5))
    img.paste(Image.new("RGB", (W, H), LUEUR), (0, 0), m)
    ImageDraw.Draw(img).ellipse([W / 2 - 24, cy - 24, W / 2 + 24, cy + 24], fill=DISQUE)
    px = img.load()
    sol(px)
    facade(px)
    for _ in range(1500):  # le lierre, par masses, sur les murs
        x = alea.choice((-4.5, -2.45, -1.5, 1.42, 2.38, 3.4, 4.5)) + alea.gauss(0, 0.16)
        h = alea.random() ** 1.5 * 1.3
        X, Y = round(W / 2 + x * U), round(PIED - h * U)
        if not ouvert(x, h) and 0 <= X < W - 1 and 0 <= Y < PIED:
            ImageDraw.Draw(img).rectangle([X, Y, X + 1, Y + 1], fill=alea.choice(HERBE))
    d = ImageDraw.Draw(img)
    for _ in range(260):  # des herbes au pied des murs et sur les cotes
        x, y = alea.uniform(0, W), PIED + (H - PIED) * alea.random()
        if abs(x - W / 2) > 250 or y < PIED + 8:
            for k in range(4):
                d.line([(x + k * 1.6, y), (x + k * 1.6 + alea.uniform(-1.5, 1.5), y - 10 * (y - cam.horizon) / 300)], fill=alea.choice(HERBE))
    for nature, lat, z, taille, penche in sorted(OBJETS, key=lambda o: -o[2]):
        x, y = cam.sol(lat, z)
        h = cam.px(taille, z)
        demi = cam.px(0.105, z) * 1.35 if nature == "pile" else h * 0.32
        if not cam.libre(x - demi, x + demi, y):
            raise SystemExit(f"{nature} en ({lat}, {z}) empiete sur la place des ennemis ou du heros")
        if nature == "pile":
            pile(img, x, y, cam.px(0.105, z), h)
        elif nature == "croix":
            croix(img, x, y, h, penche)
        else:
            stele(img, x, y, h, h * 0.62, penche)
    # le premier plan, dans les coins
    stele(img, 34, 350, 92, 58, -.05)
    blocs(img, 92, 352, .7, alea)
    croix(img, 606, 352, 128, .04)
    blocs(img, 552, 354, .6, alea)
    return img.resize(SORTIE, Image.BICUBIC)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("plan")
    ap.add_argument("controle", nargs="?")
    a = ap.parse_args()
    image = plan()
    image.save(a.plan)
    if a.controle:
        canvas = dg.draw(image.convert("RGBA").resize(dg.SCREEN, Image.BICUBIC), interface=True)
        dg.legend(canvas, interface=True).convert("RGB").save(a.controle)
