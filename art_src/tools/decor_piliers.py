"""Le decor de combat du Donjon, la salle des piliers, dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_piliers.py <decor.png> [--aseprite <decor.aseprite>]

Une salle sans fin, creusee sous la montagne : ni mur ni voute, des rangees de piliers jusqu'au noir. Une faille en feu
la traverse derriere l'arc, une autre plus loin. La camera est celle du gabarit (decor_gabarit.py), les volumes et les
feux viennent de decor_interieur.py, les couleurs et le bruit de decor_matiere.py.

Les ombres : pour chaque point du sol, on note quels feux chaque objet lui cache. Un objet peint son ombre dans son
propre calque, en tenant compte des objets deja poses sous lui : l'ecran est exact, et masquer l'objet retire son ombre.

Les mesures sont en rayons de l'arc : X lateral, Y la hauteur, Z la profondeur.
"""
import argparse
import math
import os

from PIL import Image, ImageDraw

from aseprite_io import build, check_independent, work, write_manifest
from decor_interieur import F, OEIL, Boite, Feu, appareil, dalles, ecran, rayon, recu
from decor_matiere import H, W, bruit, calque, cam, case, put, ramp, rocher, ton

ROC = ramp("090b13 10131d 191c28 252634 383240 553c40 7d4a3e ab613c d6894a f2bd72 fde6a8")
BRAISE = ramp("3a1a22 6e2622 b03a20 e0662a f79c3c fdd070 fff2b8")
BOIS = ramp("120d12 21161a 352220 4e3227 6d4830 906440 b98a54 e0b878")
FER = ramp("0c0d14 171a22 262a33 3a3e46 585a5e 85807a c0ac90 f0d8a8")
FEU = ramp("8c2f1c c8501e ec8428 f8b844 fde48a fff8d8")

TRAVEE = 1.42                     # l'ecart entre deux files de piliers
R = 0.20                          # le demi-cote d'un pilier
PRES = (3.55, 5.10)               # les rangees de ce cote de la faille : un calque par pilier
LOIN = (10.0, 11.6, 13.3, 15.1, 18.9, 20.6, 22.4, 24.3, 26.3, 32.0, 34.5, 37.0, 40.0, 43.0, 46.0, 53.0, 57.0, 61.0, 66.0)
FAILLES = ((7.35, 8.95), (16.4, 17.8), (28.4, 30.4), (48.5, 51.0))
FIN = 72.0                        # au-dela, le noir

# les feux : la faille, en trois points, et les deux lanternes des piliers de devant
BRASIERS = [Feu(0, .30, 8.1, 1.20, 3.1), Feu(-3.6, .30, 7.9, .92, 2.8), Feu(3.6, .30, 8.1, .92, 2.8)]
LANTERNES = [Feu(s * (TRAVEE - .06), .60, 2.70, .86, .58) for s in (-1, 1)]
FEUX = BRASIERS + LANTERNES


def levre(X, n=0):
    """Les deux bords d'une faille, ebreches dalle par dalle."""
    a, b = FAILLES[n]
    k = 1 + n
    cran = .22 * k * (case(math.floor(X / (.30 * k)), 3 + n) - .5)
    return a + .75 * k * (bruit(X * .8 / k, 1 + n * 5, 3) - .5) + cran, b + .8 * k * (bruit(X * .7 / k, 8 + n * 5, 3) - .5) - cran


# ---------------------------------------------------------------- les piliers
def pilier(X, Z):
    return [Boite(X, Z, R * 1.42, R * 1.42, 0, .09), Boite(X, Z, R * 1.24, R * 1.24, .09, .17), Boite(X, Z, R, R, .17, 9)]


def pierre(g):
    """La matiere d'un pilier : de grands blocs, un panneau en creux, une frise d'angles, des aretes abattues."""
    def m(face, u, v, z):
        p = F / z
        if face == "dessus":
            return ROC, .12
        a = abs(u) / R
        w = appareil(u, v, .34, 1.3, g, p, p) * .75
        if v < .17:
            return ROC, w + (.10 if v > .17 - 1.2 / p or .09 - 1.2 / p < v < .09 else 0)
        if a > .92:
            return ROC, w + .10
        if a > .84:
            return ROC, w - .08
        for hb in (.60, 1.24):
            y = v - hb
            if abs(y) < .105:
                if abs(y) > .088:
                    return ROC, w - .15
                c = abs((u / R * 1.5 + .5) % 1 - .5) * .22
                return ROC, w + .06 - (.17 if abs(y + .055 - c) < .013 or abs(y - .055 + c) < .013 else 0)
        if .30 < a < .30 + 1.4 / p / R and not .47 < v < .73 and v > .22:
            return ROC, w - .11
        return ROC, w
    return m


# ---------------------------------------------------------------- le fond et le sol
def noir():
    """Le bout de la salle, qu'on ne voit pas : du noir, et la lueur d'autres failles."""
    im = calque()
    px = im.load()
    for y in range(math.ceil(cam.y(FIN)) + 2):
        for x in range(W):
            q = math.hypot((x - W / 2) / 60, (y - 64) / 24)
            put(px, x, y, ton(ROC, .01 + .46 * max(0, 1 - q) ** 1.5, x, y, .2))
    return im


def braise_en(X, dy, b):
    """La paroi du fond d'une faille, vue par-dessus son bord : elle s'embrase en descendant."""
    Y = OEIL + dy * b
    return ton(BRAISE, .22 - Y / OEIL * 3.6 + .55 * (bruit(X * 3, Y * 14, 3) - .5))


def filet(X):
    """La bande gravee qui borde l'allee du milieu."""
    a = abs(abs(X) - .98)
    return a < .055


def ECLAT(i, P):
    return FEUX[i].eclat(P, (0, 1, 0), (), .55 if i < 3 else .30)


TOUS = tuple(range(len(FEUX)))
Y0 = math.ceil(cam.y(FIN))


def terrain():
    """Le sol, mesure une fois : pour chaque pixel, son point, ce que chaque feu y envoie, sa matiere, et sa couleur
    quand aucun feu n'y change rien (le dedans d'une faille)."""
    for y in range(Y0, H):
        dy = rayon(0, y)[1]
        z = -OEIL / dy
        pas = cam.px(1, z)
        for x in range(W):
            X = rayon(x, y)[0] * z
            bords = [levre(X, n) for n, (a, b) in enumerate(FAILLES) if a - 2 - 2 * n < z < b + 2 + 2 * n]
            dedans = next((b for a, b in bords if a < z < b), None)
            if dedans:
                yield (x, y), (None, None, braise_en(X, dy, dedans), 0, 0)
                continue
            P = (X, 0, z)
            w = dalles(X, z, .56, .46)
            if filet(X):
                t = (z / .30) % 1
                w = -.10 + (.11 if abs((abs(X) - .98) / .055) < abs(t - .5) * 2 else 0) + .3 * w
            fond = max(.02, .18 - .011 * max(0, z - 5))
            if z > 9:
                fond += .34 / (1 + (min(abs(z - (a + b) / 2) / (1 + .5 * n) for n, (a, b) in enumerate(FAILLES) if n) / 1.4) ** 2)
                w *= max(.2, 1 - (z - 9) / 25)
            e = min([(a - z) * pas * OEIL / z for a, _ in bords if a > z] + [99])
            yield (x, y), (P, [ECLAT(i, P) for i in TOUS], w, fond, .90 if e < 1.3 else .50 if e < 2.6 else 0)


SOL = dict(terrain())


def sol_en(x, y, caches=()):
    """La couleur du sol au pixel (x, y), sans les feux caches."""
    P, eclats, w, fond, bord = SOL[x, y]
    if P is None:
        return w
    L = sum(e for i, e in enumerate(eclats) if i not in caches)
    return ton(ROC, max(bord, fond + w * (.6 + min(1, L)) + L), x, y, .2)


def sol():
    im = calque()
    px = im.load()
    for y in range(Y0, H):
        for x in range(W):
            put(px, x, y, sol_en(x, y))
    return im


CACHE = {}                        # pour chaque point du sol, les feux deja caches par les objets poses


def ombre(im, volumes):
    """L'ombre d'un objet, dans son calque."""
    px = im.load()
    X0, Z0, r0 = volumes[0].X, volumes[0].Z, max(math.hypot(v.X - volumes[0].X, v.Z - volumes[0].Z) + math.hypot(v.a, v.b) for v in volumes)
    for y in range(math.floor(cam.y(FAILLES[0][0])) - 3, H):
        for x in range(W):
            P, eclats = SOL[x, y][:2]
            if P is None:
                continue
            avant = CACHE.get((x, y), ())
            pris = ()
            for i, e in enumerate(eclats):
                if e < .004 or i in avant:
                    continue
                L = FEUX[i].P
                vx, vz = L[0] - P[0], L[2] - P[2]
                t = max(0, min(1, ((X0 - P[0]) * vx + (Z0 - P[2]) * vz) / (vx * vx + vz * vz)))
                if (P[0] + vx * t - X0) ** 2 + (P[2] + vz * t - Z0) ** 2 < r0 * r0 and any(v.coupe(P, L) for v in volumes):
                    pris += (i,)
            if pris:
                CACHE[x, y] = avant + pris
                put(px, x, y, sol_en(x, y, CACHE[x, y]))


def peindre(im, objet, matiere, feux, obstacles=(), ambiance=.12, doux=.05):
    """Un volume, eclaire par ses feux ; les obstacles lui font de l'ombre."""
    px = im.load()
    x0, y0, x1, y1 = objet.cadre()
    for y in range(max(0, math.floor(y0)), min(H, math.ceil(y1) + 1)):
        for x in range(max(0, math.floor(x0)), min(W, math.ceil(x1) + 1)):
            dx, dy = rayon(x, y)
            t = objet.touche(dx, dy)
            if not t:
                continue
            z, N, u, v, face = t
            m = matiere(face, u, v, z)
            if m:
                L = recu((dx * z, OEIL + dy * z, z), N, feux, obstacles, doux)
                put(px, x, y, ton(m[0], ambiance + m[1] * (.55 + min(1, L)) + L, x, y, .2))


# les files : la premiere est a une travee du milieu, pour laisser une allee large
def positions(z):
    n = math.ceil((W / 2 / F * z + R * 1.5) / TRAVEE)
    return [s * k * TRAVEE for k in range(1, n + 1) for s in (-1, 1)]


def lointains():
    """Les rangees d'au-dela de la faille. Chacune est eclairee au pied par la faille qu'elle regarde ; son haut se perd."""
    im = calque()
    for Z in reversed(LOIN):
        n = max(k for k, (a, _) in enumerate(FAILLES) if a < Z)
        b = FAILLES[n][1]
        for X in positions(Z)[:16 if Z < 27 else 10]:
            feu = [Feu(X * .85, -.10, b - .6, .78 - .10 * n, 1.7 + .9 * n)]
            for v in pilier(X, Z):
                peindre(im, v, pierre(round(X * 7 + Z)), feu, (), max(.04, .10 - .012 * n), .0)
    return im


# ---------------------------------------------------------------- les objets
BLOCS = [Boite(-1.56, 2.86, .30, .17, 0, .27, -.35), Boite(-1.34, 2.62, .085, .075, 0, .10, .5), Boite(-1.40, 2.40, .055, .05, 0, .06, .1)]
WAGONNET = Boite(1.62, 2.86, .25, .17, .095, .32, .30)


def un_pilier(X, Z, autres):
    im = calque()
    v = pilier(X, Z)
    ombre(im, v)
    froid = Feu(X * .5, .9, .4, .12, 4)
    for b in v:
        peindre(im, b, pierre(round(X * 7 + Z * 3)), FEUX + [froid], autres, .12, -.02)
    return im


def lanterne(s):
    """Une lanterne de mineur, pendue a un clou du pilier."""
    im = calque()
    d = ImageDraw.Draw(im)
    x, y = (round(c) for c in ecran(s * (TRAVEE - .06), .78, 3.30))
    d.line([(x - 5 * s, y - 13), (x + 3 * s, y - 13)], fill=FER[4])
    d.line([(x, y - 13), (x, y - 7)], fill=FER[3])
    d.rectangle([x - 4, y - 7, x + 4, y + 7], fill=FER[1])
    d.rectangle([x - 3, y - 5, x + 3, y + 5], fill=FEU[3])
    d.rectangle([x - 2, y - 2, x + 2, y + 5], fill=FEU[4])
    d.rectangle([x - 1, y + 1, x + 1, y + 4], fill=FEU[5])
    d.line([(x - 5, y - 7), (x + 5, y - 7)], fill=FER[5])
    d.line([(x - 5, y + 7), (x + 5, y + 7)], fill=FER[5])
    return im


def bois(g=0):
    def m(face, u, v, z):
        return BOIS, .16 * (bruit(u * 26 + g, v * 5, 2) - .5) + (.10 if face == "dessus" else 0)
    return m


def echafaudage():
    """L'echafaudage laisse autour d'un pilier du deuxieme rang."""
    im = calque()
    X, Z, e = -TRAVEE, PRES[1], .36
    perches = [Boite(X + a * e, Z + b * e, .020, .020, 0, 2.2) for b in (1, -1) for a in (-1, 1)]
    plateaux = [Boite(X, Z - e, e + .09, .10, h, h + .03) for h in (.48, .96)]
    barres = [Boite(X, Z - e - .02, e + .05, .012, h, h + .024) for h in (.26, .74, 1.22)]
    ombre(im, perches + plateaux)
    feux = FEUX + [Feu(X, .7, 3.6, .22, 1.5)]
    for v in perches + barres + plateaux:
        peindre(im, v, bois(3), feux, (), .17, .3)
    d = ImageDraw.Draw(im)                              # l'echelle
    (xa, ya), (xb, yb) = ecran(X + .06, 0, Z - e - .20), ecran(X + .16, .52, Z - e - .11)
    for k in (0, 7):
        d.line([(xa + k, ya), (xb + k, yb)], fill=BOIS[5 if k else 4])
    for k in range(1, 9):
        t = k / 9
        d.line([(xa + (xb - xa) * t, ya + (yb - ya) * t), (xa + (xb - xa) * t + 7, ya + (yb - ya) * t)], fill=BOIS[5])
    return im


def benne():
    """Une benne de minerai, pendue a sa chaine au-dessus de la faille : le feu la prend par-dessous."""
    im = calque()
    px = im.load()
    x0, y0 = (round(c) for c in ecran(.72, .36, 7.6))
    for y in range(0, y0 - 16):
        if y % 5 < 3:
            put(px, x0, y, FER[3 if y < 30 else 4])
        else:
            put(px, x0 - 1, y, FER[2])
            put(px, x0 + 1, y, FER[4])
    d = ImageDraw.Draw(im)
    d.line([(x0, y0 - 16), (x0 - 10, y0 - 7)], fill=FER[3])
    d.line([(x0, y0 - 16), (x0 + 10, y0 - 7)], fill=FER[4])
    for k in range(17):
        demi = 11 - k * .22
        for x in range(round(x0 - demi), round(x0 + demi) + 1):
            v = .20 + .62 * (k / 16) ** 2.2 + .12 * (bruit(x / 3, k / 3, 2) - .5) - (.12 if k in (4, 12) else 0)
            put(px, x, y0 - 7 + k, ton(ROC, .40 if k == 0 else v))
    for k in range(-8, 9):
        for j in range(round(3 + 2.5 * bruit(k / 3, 4, 2)) - abs(k) // 4):
            put(px, x0 + k, y0 - 8 - j, ROC[2 + (k * 7 + j * 3) % 3])
    return im


def wagonnet():
    im = calque()
    c = WAGONNET
    ombre(im, [c])
    d = ImageDraw.Draw(im)
    for X, Z in ((1.47, 2.64), (1.76, 2.73)):
        x, y = ecran(X, .075, Z)
        d.ellipse([x - 11, y - 13, x + 11, y + 13], fill=FER[1], outline=FER[3])
        d.ellipse([x - 7, y - 9, x + 7, y + 9], outline=FER[2])
        for a in range(0, 180, 45):
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            d.line([(x - 6 * ca, y - 8 * sa), (x + 6 * ca, y + 8 * sa)], fill=FER[2])
        d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=FER[4])
        d.arc([x - 11, y - 13, x + 11, y + 13], 190, 290, fill=FER[5])

    def m(face, u, v, z):
        if face == "dessus":
            return BOIS, -.12
        if v > .297 or v < .113 or abs(abs(u) - (.21 if face == "devant" else .14)) < .012:
            return FER, .10
        return BOIS, .14 * (bruit(u * 6, v * 30, 2) - .5) - (.15 if (v / .052) % 1 < .12 else 0)
    x, y = ecran(1.62, .32, 2.86)
    peindre(im, c, m, [Feu(1.2, .72, 2.3, .55, .9)] + BRASIERS, (), .15, .3)
    for k, (a, b, l) in enumerate(((-26, 0, 15), (20, 1, 17), (-5, -3, 20), (8, 3, 15))):
        rocher(im, x + a, y + b, l, 16, ROC[1:8], ROC, k + 3, gauche=.25, base=.40, couvert=0)
    return im


def bloc_tombe():
    """Un troncon de pilier, tombe et brise, a gauche."""
    im = calque()
    v = BLOCS
    ombre(im, v)
    for k, b in enumerate(v):
        peindre(im, b, pierre(11 + k), [Feu(-1.2, .72, 2.2, .55, .9)] + BRASIERS, (), .15, .25)
    return im


def scene():
    """Les calques, du fond vers l'avant."""
    calques = [("Noir du fond", noir()), ("Sol", sol()), ("Piliers lointains", lointains()), ("Benne", benne())]
    pres = sorted(((X, Z) for Z in PRES for X in positions(Z)), key=lambda p: (-p[1], -abs(p[0])))
    objets = [(f"Pilier {k + 1}", X, Z) for k, (X, Z) in enumerate(pres)]
    for nom, X, Z in objets:
        x0, x1 = (ecran(X + a * R * 1.42, 0, Z - R * 1.42)[0] for a in (-1, 1))
        if not cam.libre(x0, x1, cam.y(Z - R * 1.42)):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
        autres = [pilier(a, b)[2] for a, b in pres if (a, b) != (X, Z)]
        calques.append((nom, un_pilier(X, Z, autres)))
        if (X, Z) == (-TRAVEE, PRES[1]):
            calques.append(("Échafaudage", echafaudage()))
    for nom, v in (("Le bloc tombe", BLOCS), ("Le wagonnet", [WAGONNET])):
        for b in v:
            x0, _, x1, y = b.cadre()
            if not cam.libre(x0, x1, y):
                raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    calques += [("Lanterne 1", lanterne(-1)), ("Lanterne 2", lanterne(1)), ("Bloc tombé", bloc_tombe()), ("Wagonnet", wagonnet())]
    return calques


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Noir du fond", "Sol"})
    nom = "decor_piliers"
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
