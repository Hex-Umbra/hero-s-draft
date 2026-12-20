"""Le decor de combat de la Foret, les pins au matin, dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_foret_pins.py <decor.png> [--aseprite <decor.aseprite>]

La camera est celle du gabarit (decor_gabarit.py), la matiere vient de decor_matiere.py. Le soleil est au fond a gauche :
il passe par des trouees des branches, et chaque objet y fait son ombre. Le sol est peint deux fois, au soleil et sans
lui ; l'ombre d'un objet, dans son propre calque, est le sol sans soleil. Masquer l'objet retire donc aussi son ombre.

Les mesures du sol sont en rayons de l'arc : position laterale, profondeur, rayon.
"""
import argparse
import math
import os
import random

from PIL import Image

from aseprite_io import build, check_independent, work, write_manifest
from decor_matiere import (H, W, Soleil, au_clair, bruit, buisson, calque, cam, case, etage, fougere, herbe, ombre_du_feuillage, put, ramp, ramure,
                           rocher, sol, ton, touffe, tronc)

Z_FOND = 4.9                      # l'oree, au fond de la clairiere
PIED = cam.y(Z_FOND)
SX, SY = 218, 22                  # le soleil, derriere les arbres

CIEL = ramp("3d665f 568671 82a97b b6c888 e6e2a2 fdf5cc")
VERT = ramp("0c2024 12302f 1a413a 265446 376a50 5d8a54 9cb564 cfd888")
PIN = ramp("1c1a22 2f262a 46332f 634636 835c3e a67a4b cda064 f2d494")
PIERRE = ramp("1a2730 2a3b42 3f5354 5a6e66 7d8e78 a9b48c d5d6a4")
MOUSSE_O, MOUSSE_S = ramp("12282c 183436 204240 2a5048 365f4f"), ramp("4f7c48 6b9350 8dac58 afc163 d2d57a efe9a4")
TERRE_O, TERRE_S = ramp("1a2a2c 243636 2f4340 3c5048"), ramp("7c7844 9c8d4e bda55c d8c278 eedb9c")
HERBE_O, HERBE_S = ramp("143034 1e423c 2b5546 3c6a50"), ramp("5a8548 80a353 adc163 dfe08a")
AIGUILLE_O, AIGUILLE_S = ramp("2a2f30 3a3833 4c443a"), ramp("8f6a3e b58a4c d6b06a")
CHAMPIGNON = ramp("6b4a3a a8764e dcae74 f6dda8")

PINS_FOND = ((-2.62, 4.75, .15), (-1.72, 4.95, .13), (-.80, 5.25, .10), (.66, 5.2, .12), (1.60, 4.85, .16), (2.52, 4.7, .14))
PINS_COTE = ((-2.05, 3.2, .17), (2.12, 3.05, .18))
PINS_CADRE = ((-1.285, 2.0, .20), (1.30, 1.92, .21))
COUCHE = (-1.46, 3.6, .32, .062)  # le tronc couche : sa demi-longueur, son rayon
PIERRES = ((1.60, 3.36, .135, .080, 3), (-1.10, 2.10, .115, .085, 5), (1.14, 2.14, .115, .085, 6))  # demi-largeur, hauteur, graine
FOUGERES = ((18, 354, 46, 1), (78, 363, 38, 2), (626, 355, 46, 3), (562, 364, 38, 4), (122, 188, 18, 5), (14, 244, 26, 7), (630, 236, 26, 8))
ARBRE = 3.0                       # la hauteur d'un pin : son ombre sort toujours de l'ecran
SOLEIL = Soleil(-.62, 1.0, .62, .04)


def ombre_du_tronc():
    lat, z, demi, rayon = COUCHE
    return [(lat - demi + k * demi / 6, z, demi / 11, rayon * 1.8) for k in range(13)]


# ce qui arrete un rayon : (lat, z, rayon, hauteur)
OBSTACLES = [p + (ARBRE,) for p in PINS_FOND + PINS_COTE + PINS_CADRE] + ombre_du_tronc() + [(a, b, l * .8, h * .9) for a, b, l, h, _ in PIERRES]


def trouee(lat, z):
    """Le soleil qui passe entre les branches : une flaque sous l'arc, une autour du heros, l'ombre au premier plan."""
    u, w = lat * SOLEIL.dx + z * SOLEIL.dz, lat * SOLEIL.dz - z * SOLEIL.dx     # le long des rayons, et en travers
    arc = max(0.0, 1 - math.hypot((lat + .02) / 1.75, (z - 3.15) / 1.45))
    deux = max(0.0, 1 - math.hypot((lat + .62) / .42, (z - 3.4) / .75))         # derriere la deuxieme place
    heros = max(0.0, 1 - math.hypot((w - .92) / .48, (z - 1.66) / .46))
    avant = max(0.0, min(1.0, (1.75 - z) / .3)) + 3 * max(0.0, 1.43 - z)
    n = bruit(w * 2.1 + 3, u * .75 + 6, 3) + .62 * min(arc, .55) + .30 * deux + .62 * min(heros, .6) - .20 * avant
    return max(0.0, min(1.0, (n - .56) / .10 + .5))


def carte_du_soleil():
    """Les points du sol que le soleil touche entre les branches. Un eclat isole, trop petit pour se lire une fois les ombres
    des objets posees, en est retire."""
    ciel_ouvert, au_sol = set(), set()
    for y in range(math.floor(PIED), H):
        z = cam.z(max(PIED, y + .5))
        for x in range(W):
            lat = cam.lateral(x + .5, z)
            if au_clair(trouee(lat, z), lat, z):
                ciel_ouvert.add((x, y))
                if au_clair(SOLEIL(lat, z, OBSTACLES), lat, z):
                    au_sol.add((x, y))
    reste = set(au_sol)
    while reste:
        tache, bord = set(), [reste.pop()]
        while bord:
            x, y = bord.pop()
            tache.add((x, y))
            for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if p in reste:
                    reste.remove(p)
                    bord.append(p)
        if len(tache) < 260:
            ciel_ouvert -= tache
    return ciel_ouvert


SOUS_LE_SOLEIL = carte_du_soleil()


def soleil(lat, z):
    x, y = cam.sol(lat, z)
    return (math.floor(x), math.floor(y)) in SOUS_LE_SOLEIL


# ---------------------------------------------------------------- le fond
def ciel():
    im = calque()
    px = im.load()
    for y in range(round(PIED) + 2):
        for x in range(W):
            q = math.hypot((x - SX) / 330, (y - SY) / 118)
            put(px, x, y, ton(CIEL, 1.06 - q * .95 + .16 * (bruit(x / 30, y / 22, 3) - .5), x, y, .8))
    return im


def lointains(n, demi, couleurs, pied, graine):
    """Un rang de pins lointains : un tronc, des etages de branches, une pointe qui se lit parfois contre le ciel."""
    im = calque()
    px = im.load()
    r = random.Random(graine)
    rampe = ramp(couleurs)
    for k in range(n):
        x = (k + r.uniform(.1, .9)) * W / n
        e = demi * r.uniform(.75, 1.2)
        t = max(1, e * .13)
        for y in range(pied + 1):
            for xx in range(round(x - t), round(x + t) + 1):
                put(px, xx, y, ton(rampe, .12 + .4 * (bruit(xx / 2.2, y / 14, 2) - .5)))
        pointe = r.uniform(-70, 20) if abs(x - SX) > 70 else r.uniform(5, 45)
        ramure(im, r, x, pointe, pied - r.uniform(14, 34), e, rampe, .34, .22 if x > SX else 0)
    return im


# ---------------------------------------------------------------- le sol, au soleil et sans lui
def litiere(im, lumiere):
    """Les aiguilles mortes, plus serrees au pied des pins, et quelques pommes de pin."""
    px = im.load()
    r = random.Random(41)
    pins = PINS_FOND + PINS_COTE + PINS_CADRE
    for _ in range(5200):
        z = 1 / r.uniform(1 / (Z_FOND - .03), 1 / (cam.z_bas + .02))
        lat = cam.lateral(r.uniform(0, W), z)
        pres = max(math.exp(-((lat - a) ** 2 + (z - b) ** 2) / .22) for a, b, _ in pins)
        garde, sens, v = r.random(), r.choice((-1, 0, 0, 1)), r.random()
        if garde > .07 + .75 * pres:
            continue
        x, y = cam.sol(lat, z)
        rampe = AIGUILLE_S if lumiere(lat, z) > .5 else AIGUILLE_O
        n = 2 if z > 3 else 3 if z > 1.9 else 4
        for i in range(n):
            put(px, round(x) + i, round(y + sens * i / 2), ton(rampe, v))
        if garde < .003 and z < 3.6 and abs(lat) > .5:                           # une pomme de pin
            for i, j, t in ((0, 0, .2), (1, 0, .6), (2, 0, .3), (0, -1, .7), (1, -1, 1), (2, -1, .5), (1, -2, .8)):
                put(px, round(x) + i, round(y) + j, ton(rampe, t))


def terrain(lumiere):
    s, h = calque(), calque()
    sol(s, Z_FOND, MOUSSE_O, MOUSSE_S, TERRE_O, TERRE_S, lumiere, .615)
    litiere(s, lumiere)
    herbe(h, 77, 1500, 4.75, HERBE_O, HERBE_S, lumiere)
    return s, h


SOL, HERBES = terrain(soleil)
NUIT = Image.alpha_composite(*terrain(lambda lat, z: 0.0)).load()
JOUR = Image.alpha_composite(SOL, HERBES).load()


def ombre(im, obstacles):
    """L'ombre d'un objet : le sol sans soleil, la ou l'objet arrete un rayon qui passait entre les branches. Un brin
    d'herbe se lit a son pied, quelques pixels plus bas."""
    px, brins = im.load(), HERBES.load()
    for y in range(math.ceil(PIED) - 4, H):
        for x in range(W):
            if JOUR[x, y] == NUIT[x, y]:
                continue
            z = cam.z(max(PIED, y + .5))
            if brins[x, y][3]:
                z = cam.z(max(PIED, y + .5) + cam.px(.018, z))
            lat = cam.lateral(x + .5, z)
            if not au_clair(SOLEIL(lat, z, obstacles), lat, z):
                px[x, y] = NUIT[x, y]


def contact(im, x, y, demi, haut):
    """Le noir juste sous un objet pose."""
    px = im.load()
    for yy in range(round(y - haut), round(y + haut) + 1):
        for xx in range(round(x - demi), round(x + demi) + 1):
            q = math.hypot((xx + .5 - x) / demi, (yy + .5 - y) / haut)
            if q < .72 + .28 * (1 - seuil_doux(xx, yy)):
                put(px, xx, yy, MOUSSE_O[0] if q > .6 else VERT[0])


def seuil_doux(x, y):
    return case(x, y * 3) * .6 + ((x + y) & 1) * .4


def herbe_au_pied(im, graine, x0, x1, y, h, pas=5):
    r = random.Random(graine)
    x = x0
    while x < x1:
        yy = y + r.uniform(-1, 2)
        z = cam.z(yy)
        lat = cam.lateral(x, z)
        clair = soleil(lat, z) and SOLEIL(lat, z, OBSTACLES) > .5
        touffe(im, r, x, yy, h * r.uniform(.6, 1.1), r.randrange(3, 6), HERBE_S if clair else HERBE_O)
        x += pas * r.uniform(.6, 1.7)


# ---------------------------------------------------------------- les objets
def lisiere():
    im = calque()
    r = random.Random(3)
    for k in range(27):
        x = k * 25 - 5 + r.uniform(-8, 8)
        buisson(im, r, x, PIED + r.uniform(-2, 4), 22, r.uniform(16, 30) * (.5 if abs(x - 250) < 95 else 1), VERT, -.6, base=.30, force=.5)
    return im


def pin(lat, z, rayon, graine, buissonne=False):
    im = calque()
    ombre(im, [(lat, z, rayon, ARBRE)])
    loin = z > 4
    tronc(im, lat, z, rayon, PIN, .52 if loin or z > 2.5 else .42, .04, .24, graine + 2, penche=.008 * (graine % 3 - 1), lisere=PIN[7] if loin else PIN[6])
    x, y = cam.sol(lat, z)
    R = cam.px(rayon, z)
    if buissonne:                                                                # un pin du fond : sa ramure, puis le buisson a son pied
        s = random.Random(graine + 80)
        bas = s.uniform(60, 84)
        ombre_du_feuillage(im, PIN, VERT, round(bas) + 8, 14)
        ramure(im, s, x + .008 * (graine % 3 - 1) * 60, -190, bas, R * 3.9, VERT, .27, .20)
        for k in range(3):                                                       # des rameaux bas, devant le tronc
            cote = -1 if (k + graine) % 2 else 1
            etage(im, s, x + cote * R * s.uniform(.5, 1.1), bas - s.uniform(5, 15), R * s.uniform(1.0, 1.7), 17, 8, VERT, .22, .16)
        buisson(im, random.Random(graine + 50), x + (21 if graine % 2 else -21), y + 4, 19, 14, VERT, -.6)
    else:
        ombre_du_feuillage(im, PIN, VERT, 90 if x < W / 2 else 82, 18)                   # sous les branches du cadre
        herbe_au_pied(im, graine, x - R * 1.5, x + R * 1.5, y + R * .28, cam.px(.05, z), 7)
    return im


def branches_du_cadre():
    """Les grandes branches des pins du premier plan, qui pendent dans les coins du haut."""
    im = calque()
    r = random.Random(17)
    for x, y, demi in ((-14, 46, 92), (652, 40, 96), (20, 58, 34), (622, 52, 30), (8, 18, 104), (630, 12, 110), (40, -8, 100), (598, -12, 104)):
        etage(im, r, x, y, demi, 30, 30, VERT, .17, .10)
    return im


def tronc_couche():
    """Un pin tombe, la mousse dessus, la coupe tournee vers la clairiere, des champignons sur le flanc."""
    lat, z, demi, rayon = COUCHE
    im = calque()
    px = im.load()
    x0, y0 = cam.sol(lat, z)
    L, R = cam.px(demi, z), cam.px(rayon, z)
    ombre(im, ombre_du_tronc())
    contact(im, x0, y0 + .5, L + 3, 3.2)

    def axe(x):
        return y0 - R + 3 * (x0 - x) / L + 3 * (bruit(x / 17, 3, 2) - .5)
    for x in range(round(x0 - L), round(x0 + L) + 1):
        bout = (x - x0 + L) / (R * .9)                                           # l'autre bout, casse et arrondi
        rr = R * (1 - .12 * (x0 - x) / L) * (1 if bout > 1 else math.sqrt(max(0, 1 - (1 - bout) ** 2)) * (.82 + .3 * case(x, 5)))
        cy = axe(x)
        for y in range(math.floor(cy - rr), math.ceil(cy + rr) + 1):
            v = (y + .5 - cy) / max(.1, rr)
            if abs(v) > 1:
                continue
            if v < -.15 + 1.1 * (bruit(x / 9, y / 7, 3) - .5):
                put(px, x, y, ton(VERT, .62 - .35 * (v + .6) + .5 * (bruit(x / 3, y / 3, 2) - .5) + (.2 if v < -.8 else 0), x, y, .3))
            else:
                fente = abs(bruit(x / 22, y / 2.6 + 4, 3) - .5) < .035
                put(px, x, y, ton(PIN, .44 - .34 * v + .5 * (bruit(x / 14, y / 2.2, 3) - .5) - (.18 if fente else 0), x, y, .25))
    cx, cy = x0 + L, axe(x0 + L)
    for y in range(math.floor(cy - R), math.ceil(cy + R) + 1):                   # la coupe et ses cernes
        for x in range(math.floor(cx - R * .5), math.ceil(cx + R * .5) + 1):
            q = math.hypot((x + .5 - cx) / (R * .5), (y + .5 - cy) / R)
            if q <= 1:
                put(px, x, y, ton(PIN, .30 if q > .84 else .80 - .22 * (math.sin(q * 15) > .3) + .15 * (bruit(x / 2, y / 2, 2) - .5)))
    for dx, dy, e in ((-.30, .30, 3), (-.17, .52, 3), (-.10, .12, 2), (.42, .40, 3), (.58, .12, 2)):
        x, y = round(x0 + dx * L), round(axe(x0 + dx * L) + dy * R)
        for j, demi_l, t in ((-2, e - 2, 1.0), (-1, e - 1, .8), (0, e, .5), (1, e - 1, 0)):
            for i in range(-demi_l, demi_l + 1):
                put(px, x + i, y + j, ton(CHAMPIGNON, t - .2 * (i > 0)) if j < 1 else PIN[0])
    herbe_au_pied(im, 12, x0 - L, x0 + L, y0 + 3, 7)
    return im


def pierre(lat, z, demi, haut, graine):
    im = calque()
    x, y = cam.sol(lat, z)
    l, h = cam.px(demi, z), cam.px(haut, z)
    ombre(im, [(lat, z, demi * .8, haut * .9)])
    contact(im, x, y + h * .06, l + 2, max(2.5, h * .16))
    rocher(im, x, y, l, h, PIERRE, VERT[2:], graine, gauche=.35)
    herbe_au_pied(im, graine, x - l * .9, x + l * .9, y + h * .14, cam.px(.035, z), 6)
    return im


def fronde(x, y, h, graine):
    im = calque()
    fougere(im, random.Random(graine), x, y, h, VERT, clair=.04)
    return im


def controler_les_places():
    for lat, z, demi in PINS_FOND + PINS_COTE + PINS_CADRE + (COUCHE[:3],) + tuple(p[:3] for p in PIERRES):
        x, y = cam.sol(lat, z)
        l = cam.px(demi, z)
        if not cam.libre(x - l, x + l, y):
            raise SystemExit(f"l'objet pose en {lat}, {z} empiete sur la place des ennemis ou du heros")


def scene():
    """Les calques, du fond vers l'avant."""
    controler_les_places()
    calques = [("Ciel", ciel()), ("Pins lointains 1", lointains(23, 15, "6f9a80 7ba386 8aae8b 9dbc92", 121, 1)),
               ("Pins lointains 2", lointains(15, 25, "4b7a66 568570 65927a 7ca583", 124, 2)),
               ("Pins lointains 3", lointains(8, 36, "2b5149 356054 447060 5f8c70", 128, 3)), ("Sol", SOL), ("Herbes", HERBES), ("Lisière", lisiere())]
    debout = [(z, f"Pin du fond {i + 1}", lambda i=i, p=(lat, z, r): pin(*p, i, True)) for i, (lat, z, r) in enumerate(PINS_FOND)]
    debout += [(z, f"Pin de côté {i + 1}", lambda i=i, p=(lat, z, r): pin(*p, i + 10)) for i, (lat, z, r) in enumerate(PINS_COTE)]
    debout += [(z, f"Pin du cadre {i + 1}", lambda i=i, p=(lat, z, r): pin(*p, i + 20)) for i, (lat, z, r) in enumerate(PINS_CADRE)]
    debout += [(p[1], f"Pierre {i + 1}", lambda p=p: pierre(*p)) for i, p in enumerate(PIERRES)]
    debout += [(COUCHE[1], "Tronc couché", tronc_couche), (1.0, "Branches du cadre", branches_du_cadre)]
    calques += [(nom, dessin()) for _, nom, dessin in sorted(debout, key=lambda o: -o[0])]
    return calques + [(f"Fougère {i + 1}", fronde(*f)) for i, f in enumerate(FOUGERES)]


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Ciel", "Sol"})
    nom = "decor_foret_pins"
    layers = []
    for i, (n, im) in enumerate(calques):
        png = work(nom, f"{i:02d}.png")
        im.save(png)
        layers.append(dict(name=n, png=png))
    ref = work(nom, "detail_ref.png")
    image.save(ref)
    nuancier = sorted({c for _, c in image.getcolors(W * H)}, key=sum)
    build(write_manifest(nom, [dict(out=os.path.abspath(sortie), ref=ref, w=W, h=H, palette=[list(c) for c in nuancier], rgb=True, layers=layers)]))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--aseprite", help="ecrit aussi le .aseprite, un calque par objet")
    a = ap.parse_args()
    C = scene()
    image = plat(C)
    image.save(a.sortie)
    print(f"{a.sortie} : {len(C)} calques, {len(image.getcolors(W * H))} couleurs")
    if a.aseprite:
        ecrire(C, image, a.aseprite)
