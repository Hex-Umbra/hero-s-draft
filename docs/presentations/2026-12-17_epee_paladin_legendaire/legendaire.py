"""La legendaire du Paladin retravaillee : trois directions, puis la C retenue et retouchee par le proprietaire.

    python legendaire.py

La ligne de lame et la garde evasee viennent de ../2026-12-17_epee_paladin_garde_evasee/garde.py. En plus, d'apres la
meme reference : le pommeau evase en triangle, un filet d'email dans les bras de la garde, une lame a biseaux nets.
s court le long de l'epee, t en travers ; la lumiere vient d'en haut a gauche.
"""
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_garde_evasee"))

import garde as G

E, M = G.E, G.M
N = 96
OR, R = [(62, 26, 18), (116, 58, 20), (176, 102, 26), (224, 154, 40), (250, 202, 76), (255, 234, 142), (255, 252, 222)], M.RUBIS

BLANC = [(58, 52, 92), (104, 100, 148), (152, 152, 194), (196, 200, 228), (226, 231, 246), (244, 247, 254), (255, 255, 255)]
LUMIERE = [(150, 52, 16), (222, 104, 18), (252, 160, 34), (255, 206, 76), (255, 236, 142), (255, 250, 212), (255, 255, 255)]

FORME = dict(G.FORMES[96], centre=55, bras=(8, 40, 3.4, 10.4), rosace=15, croix=range(114, 165, 12), fenetre=(26, 36, 0.56), talon=(58, 9.2, 8.4), epaule=(98, 19.4, 106, 13),
         pointe=187, tige=(94, 3.0, 10.6), chaton=(80, 90), facette=112, gouttiere=(115, 168, 3))
# la C retenue : la garde un peu resserree, les piques plus pres de la garde, la lame plus mince la ou elles naissent
RETENUE = dict(FORME, bras=(8, 36, 3.4, 9.6), fenetre=(24, 32, 0.6), talon=(58, 8.2, 7.2), epaule=(86, 17.8, 93, 10.4), tige=(82, 2.8, 9.2), chaton=(71, 79), facette=102, croix=range(104, 153, 12))
POMMEAU = dict(debut=11, fin=29, mince=5.2, large=9.6, fenetre=(13, 20, 0.62))

DIRECTIONS = {
    "A": dict(titre="Acier blanc, or et rubis", lame=BLANC, filet=OR, cuir=M.CUIR_ROUGE, coeur=False),
    "B": dict(titre="Toute en or", lame=OR, filet=R, cuir=M.CUIR_ROUGE, coeur=False),
    "C": dict(titre="Lame de lumière", lame=LUMIERE, filet=None, cuir=M.CUIR_BLANC, coeur=True),
}
DIRECTIONS["retenue"] = dict(DIRECTIONS["C"], forme=RETENUE)


def lame(d):
    a, filet, F = d["lame"], d["filet"], d.get("forme", FORME)
    s0, s1, s2, p1 = F["talon"][0], F["epaule"][0], F["epaule"][2], F["pointe"]
    g0, g1, gw = F["gouttiere"]
    h, pic = F["tige"][0], F["facette"]

    def ton(s, t, x, y):
        if not s0 <= s <= p1:
            return None
        lim, at = G.largeur(s, F), abs(t)
        if at > lim + 0.01:
            return None
        if s >= p1 - 2:
            return a[6]
        u = at / max(lim, 1)
        if d["coeur"]:  # la lumiere vient du dedans : un coeur blanc, des bords de braise
            if any(abs(s - m) == at <= 2 for m in F["croix"]):  # les croix gravees, en braise
                return a[2 if s <= 150 else 3]
            if h < s <= pic - 6 and at <= (pic - 6 - s) * F["tige"][2] / (pic - 6 - h):  # la pointe a facettes
                return a[5 if t <= 0 else 3]
            c = 6 if u < 0.34 else 5 if u < 0.52 else 4 if u < 0.7 else 3 if u < 0.86 else 2
            return a[max(1, c - (t > 0 and u > 0.6))]
        if g0 + at <= s <= g1 - at * 2:  # le filet incruste, qui s'affine avec la lame
            w = gw if s < g0 + 26 else 2
            if at <= w:
                return filet[1 if t <= -w else 5 if filet is OR and t >= w else 3 if t <= 0 else 2]
        if h < s <= pic and at <= (pic - s) * F["tige"][2] / (pic - h):  # la pointe a facettes
            return a[6 if t < 0 else 2 if t > 0 else 4]
        biseau = max(2.2, lim * 0.3)
        if at > lim - biseau:  # les biseaux, separes du plat par une arete
            return a[6 if t < 0 else 1 if at > lim - 1.2 else 2]
        if at > lim - biseau - 1.3 and lim > 5:
            return a[3 if t < 0 else 4]
        c = 5 if t < 0 else 3
        if s <= s1:
            c -= 1
        b = s + t * 0.9
        if any(abs(b - m) <= e for m, e in ((122, 4), (131, 1), (160, 3))):
            c = min(6, c + 1)
        return a[c]

    return E.Piece(N).peindre(ton).contour()


def pommeau():
    p = POMMEAU
    v0, v1, vk = p["fenetre"]

    def ton(s, t, x, y):
        if not p["debut"] <= s <= p["fin"]:
            return None
        k = (p["fin"] - s) / (p["fin"] - p["debut"])
        l, at = p["mince"] + (p["large"] - p["mince"]) * k ** 1.9, abs(t)
        if at > l:
            return None
        if s >= p["fin"] - 2:  # la bague, contre la poignee
            return OR[6 if t < -1 else 4 if t < 2 else 2]
        if v0 <= s <= v1 and at <= (v1 - s) * vk:
            return R[4] if t < 0 and s <= v0 + 1 else R[3] if t <= 0 else R[2]
        if s <= p["debut"] + 1:
            return OR[4 if t < 0 else 2]
        if at > l - 1.3:
            return OR[6 if t < 0 else 2]
        return OR[1] if at > l - 2.6 else OR[3 if t <= 0 else 2]

    return E.Piece(N).peindre(ton).contour()


def garde(F):
    cs, (a, b, h0, h1), (v0, v1, vk), r = (F[k] for k in ("centre", "bras", "fenetre", "rosace"))

    def ton(s, t, x, y):
        ds, at = s - cs, abs(t)
        if -10 <= ds <= 11 and (abs(ds) / r) ** 0.72 + (at / r) ** 0.72 <= 1:
            return OR[6 if ds > 1 and t <= 0 else 5 if ds > 0 else 3 if t < 0 else 2]
        if at > b:
            return None
        h = h0 + (h1 - h0) * max(0, (at - a) / (b - a)) ** 1.9
        if abs(ds) > h:
            return None
        if v0 <= at <= v1 and abs(ds) <= (at - v0) * vk:
            return R[4] if ds > 0 and at >= v1 - 2 and t < 0 else R[3] if ds >= 0 else R[2 if t < 0 else 1]
        if at < v0 and abs(ds) <= 0.5:  # le filet d'email, du rubis central au triangle
            return R[2 if t < 0 else 1]
        if at >= b - 1:
            c = 6 if t < 0 else 3
        elif ds > h - 1.4:
            c = 6 if t < 0 else 5
        elif ds < -(h - 1.4):
            c = 2 if t < 0 else 1
        elif h > 5 and abs(ds) > h - 2.8:
            c = 1
        else:
            c = (4 if ds > 0 else 3) - (t > 0)
        return OR[c]

    return E.Piece(N).peindre(ton).contour()


def poignee(cuir):
    m = dict(poignee=(29, 52, 5), virole=0, pommeau=(0, 0, 0))
    avant = E.ACIER, E.CUIR
    E.ACIER, E.CUIR = OR, cuir
    try:
        return E.poignee(N, m)
    finally:
        E.ACIER, E.CUIR = avant


def rubis():
    c = (FORME["centre"] + 1) // 2

    def ton(s, t, x, y):
        dx, dy = x - c + 0.5, y - c + 0.5  # le centre tombe entre quatre pixels
        a, b = abs(dx), abs(dy)
        if max(a, b) > 4 or a + b > 5.5:
            return None
        if max(a, b) < 2:
            return R[4] if dx < 0 < dy else R[3]
        return R[3] if dy > 0 and dy >= a else R[2] if dx < 0 and a >= b else R[0] if dy < 0 and b >= a else R[1]

    return E.Piece(N).peindre(ton).contour()


def calques(lettre):
    d = DIRECTIONS[lettre]
    avant = G.FORMES[96], M.OR
    G.FORMES[96], M.OR = d.get("forme", FORME), OR
    try:
        tige = G.tige_et_chaton(N)
    finally:
        G.FORMES[96], M.OR = avant
    return [("Poignée", poignee(d["cuir"])), ("Pommeau", pommeau()), ("Lame", lame(d)), ("Tige", tige), ("Garde", garde(d.get("forme", FORME))), ("Gemme", rubis())]


def epee(lettre):
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    for _, c in calques(lettre):
        im.alpha_composite(c)
    return im


def planche():
    from styles import font

    epique = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    for _, c in G.calques(64):
        epique.alpha_composite(c)
    cases = [("Épique validée", epique)] + [(f"{k} · {d['titre']}", epee(k)) for k, d in DIRECTIONS.items() if k != "retenue"]
    im = Image.new("RGB", (2480, 960), (24, 24, 30))
    d = ImageDraw.Draw(im)
    d.text((40, 30), "La légendaire du Paladin : trois directions", font=font("segoeuib.ttf", 36), fill=(255, 255, 255))
    for i, (titre, g) in enumerate(cases):
        x = 40 + i * 606
        d.rectangle((x, 100, x + 585, 685), fill=(58, 62, 78))
        b = g.resize((576, 576), Image.NEAREST)
        im.paste(b, (x + 5, 105), b)
        d.text((x + 292, 715), titre, font=font("segoeuib.ttf", 26), fill=(255, 204, 80), anchor="mm")
        for dx, h in ((150, 114), (320, 91)):
            d.rectangle((x + dx - 10, 780, x + dx + h + 10, 780 + h + 20), fill=(58, 62, 78))
            p = g.resize((g.width * 12, g.width * 12), Image.NEAREST).resize((h, h), Image.LANCZOS)
            im.paste(p, (x + dx, 790), p)
    d.text((40, 742), "À la taille de la carte en jeu, en 1080p (levée, puis au repos)", font=font("segoeui.ttf", 22), fill=(200, 200, 212))
    return im


if __name__ == "__main__":
    for k in "ABC":
        epee(k).save(os.path.join(HERE, f"legendaire_{k}.png"))
    planche().save(os.path.join(HERE, "trois_directions.png"))
    # la serie complete : les quatre paliers valides et la legendaire retenue
    E.HERE, E.calques = HERE, lambda n: calques("retenue") if n == N else G.calques(n)
    for n in E.TAILLES:
        E.epee(n).save(os.path.join(HERE, f"epee_{n}.png"))
    titres = {**M.TITRES, N: "Lame de lumière"}
    E.planche("L'épée du Paladin, du bois à la lumière", [f"{M.NOMS[n]} · {titres[n]}" for n in E.TAILLES]).save(os.path.join(HERE, "planche.png"))
    E.aseprites()
