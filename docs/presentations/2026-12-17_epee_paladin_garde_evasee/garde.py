"""L'epique et la legendaire avec une garde evasee et un bas de lame ouvrage ; le bois, le fer et l'acier sont inchanges.

    python garde.py

D'apres la reference du proprietaire (17/12/2026), une epee longue de paladin : des bras de garde evases en pointe, un
talon resserre qui s'ouvre sur deux epaulements, une tige de metal qui monte de la garde dans la lame et s'ouvre en
triangle serti, une pointe a facettes au-dessus. Le rubis central, les croix gravees et les proportions validees restent.
Les matieres viennent de ../2026-12-17_epee_paladin_matieres/matieres.py ; s court le long de l'epee, t en travers.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_matieres"))

import matieres as M

E = M.E
FORMES = {
    64: dict(centre=36, bras=(5, 25, 2.2, 6.2), rosace=0, fenetre=(17, 22, 0.55), talon=(38, 6.4, 5.4), epaule=(61, 12.4, 66, 8.4), pointe=123,
             tige=(58, 1.2, 5.2), chaton=(51, 56), facette=67, gouttiere=(70, 107, 1)),
    96: dict(centre=54, bras=(8, 38, 3.0, 9.2), rosace=14, fenetre=(25, 34, 0.55), talon=(57, 9.2, 8.0), epaule=(97, 18.4, 105, 12.6), pointe=187,
             tige=(93, 3.0, 10.4), chaton=(80, 89), facette=110, gouttiere=(112, 162, 3)),
}


def largeur(s, f):
    """La demi-largeur de la lame a la hauteur s : talon fin, deux piques, puis une lame qui s'affine jusqu'au bout."""
    s0, base, taille = f["talon"]
    s1, large, s2, w = f["epaule"]
    p1 = f["pointe"]
    if s <= s1:
        k = (s - s0) / (s1 - s0)
        creux = 0.35
        return taille + (base - taille) * max(0, 1 - k / creux) ** 2 if k < creux else taille + (large - taille) * ((k - creux) / (1 - creux)) ** 2.6
    if s <= s2:
        return large + (w - large) * ((s - s1) / (s2 - s1)) ** 0.6
    k, bout = (s - s2) / (p1 - s2), 0.86  # la reference garde du corps jusqu'au bout, puis se ferme en pointe
    return w * (1 - 0.66 * k) if k <= bout else w * (1 - 0.66 * bout) * (1 - k) / (1 - bout)


def tige(s, f):
    """La demi-largeur de la tige : fine au depart de la garde, evasee en haut."""
    haut, bas, large = f["tige"]
    k = (s - f["centre"]) / (haut - f["centre"])
    return bas + (large - bas) * max(0, k) ** 2.6


def lame(n, acier):
    f = FORMES[n]
    g0, g1, gw = f["gouttiere"]
    s0, s2, p1 = f["talon"][0], f["epaule"][2], f["pointe"]

    def ton(s, t, x, y):
        if not s0 <= s <= p1:
            return None
        lim = largeur(s, f)
        if abs(t) > lim + 0.01:
            return None
        if g0 + abs(t) <= s <= g1 - abs(t) and abs(t) <= gw:  # la gouttiere d'or
            if n == 64:
                return M.OR[2 if t < 0 else 5 if t == 0 else 3]
            croix = range(g0 + 8, g1 - 4, 12)
            if any(abs(s - c) == abs(t) <= 2 for c in croix):
                return M.OR[6]
            if t == gw - 1 and s in croix:  # le pixel isole entre deux branches
                return M.OR[5]
            return M.OR[0 if t == -gw else 5 if t == gw else 2]
        h = f["tige"][0]
        if h < s <= f["facette"] and abs(t) <= (f["facette"] - s) * f["tige"][2] / (f["facette"] - h):  # la pointe a facettes
            return acier[6 if t < 0 else 2 if t > 0 else 4]
        biseau = 1.2 if n == 64 else 2.2
        if s >= p1 - 2:
            return acier[6]
        if t < 0:  # le plat gauche prend la lumiere, son fil est blanc
            c = 6 if t <= -(lim - biseau) else 5 if s > s2 or n == 64 else 4
        else:
            c = 2 if t >= lim - biseau else 3
        if s <= f["epaule"][0]:  # le talon, en creux, est un ton plus sombre
            c = max(1, c - 1)
        b = s + t * 0.9
        if any(abs(b - (s2 + a * (p1 - s2))) <= e * (p1 - s2) for a, e in ((0.22, 0.06), (0.32, 0.014), (0.66, 0.04))):
            c = min(6, c + 1)
        return acier[c]

    return E.Piece(n).peindre(ton).contour()


def tige_et_chaton(n):
    """La tige d'or, dans la lame, et son triangle serti."""
    f, OR, R = FORMES[n], M.OR, M.RUBIS
    c0, c1 = f["chaton"]

    def ton(s, t, x, y):
        if not f["centre"] <= s <= f["tige"][0]:
            return None
        l = tige(s, f)
        if abs(t) > l:
            return None
        if c0 <= s <= c1 and abs(t) <= (s - c0) * 0.62:
            return R[3] if n == 64 else R[4] if s >= c1 - 1 and t < 0 else R[3] if t <= 0 else R[2]
        if s >= f["tige"][0] - 1:
            return OR[6 if t < 0 else 5]
        if t <= -(l - 1.1):
            return OR[6]
        if t >= l - 1.1:
            return OR[4 if n == 96 else 3]
        return OR[2] if n == 64 else OR[1 if abs(t) >= l - 2.6 else 2]

    encre, E.ENCRE = E.ENCRE, OR[0]  # posee dans la lame, la tige se cerne de brun plutot que d'encre
    try:
        return E.Piece(n).peindre(ton).contour()
    finally:
        E.ENCRE = encre


def garde(n):
    f, OR, R = FORMES[n], M.OR, M.RUBIS
    cs = f["centre"]
    a, b, h0, h1 = f["bras"]
    v0, v1, vk = f["fenetre"]
    corps = M.ARGENT if n == 64 else OR

    def ton(s, t, x, y):
        ds, at = s - cs, abs(t)
        r = f["rosace"]
        if r and -9 <= ds <= 10 and (abs(ds) / r) ** 0.72 + (at / r) ** 0.72 <= 1:  # la rosace a quatre pointes, sous le rubis
            return OR[6 if ds > 1 and t <= 0 else 5 if ds > 0 else 3 if t < 0 else 2]
        if at > b:
            return None
        h = h0 + (h1 - h0) * max(0, (at - a) / (b - a)) ** 1.9
        if abs(ds) > h:
            return None
        if v0 <= at <= v1 and abs(ds) <= (at - v0) * vk:  # la fenetre en triangle
            if n == 64:
                return R[3 if t < 0 else 2]
            return R[4] if ds > 0 and at >= v1 - 1 and t < 0 else R[3] if ds >= 0 else R[1 if t > 0 else 2]
        m = OR if n == 96 or at >= v0 - 3 else corps
        if at >= b - 1:  # le bout, plat
            c = 6 if t < 0 else 2
        elif ds > h - 1.3:  # l'arete du cote de la lame
            c = 6 if t < 0 else 5
        elif ds < -(h - 1.3):
            c = 2 if t < 0 else 1
        elif h > 4.4 and abs(ds) > h - 2.8:  # une gorge sombre sous l'arete
            c = 1
        else:
            c = 4 if ds > 0 else 3
            c -= t > 0
        return m[c]

    return E.Piece(n).peindre(ton).contour()


def gemme(n):
    """Le rubis : la rosace de la legendaire lui sert de monture, celui de l'epique est inchange."""
    if n == 64:
        return M.gemme(n)
    c, R = FORMES[n]["centre"] // 2, M.RUBIS
    m, somme = 3, 4

    def ton(s, t, x, y):
        dx, dy = x - c, y - c
        a, b = abs(dx), abs(dy)
        if max(a, b) > m or a + b > somme:
            return None
        if max(a, b) < m - 1:
            return R[4] if dx <= 0 and dy >= 1 else R[3]
        return R[3] if dy > 0 and dy >= a else R[2] if dx < 0 and a >= b else R[0] if dy < 0 and b >= a else R[1]

    return E.Piece(n).peindre(ton).contour()


def calques(n):
    if n <= 32:
        return CALQUES_AVANT(n)
    avant = dict(CALQUES_AVANT(n))
    return [("Poignée", avant["Poignée"]), ("Pommeau", avant["Pommeau"]), ("Lame", lame(n, M.MATIERES[n]["lame"])),
            ("Tige", tige_et_chaton(n)), ("Garde", garde(n)), ("Gemme", gemme(n))]


CALQUES_AVANT = M.calques

if __name__ == "__main__":
    E.calques, E.HERE = calques, HERE
    for n in E.TAILLES:
        im = E.epee(n)
        im.save(os.path.join(HERE, f"epee_{n}.png"))
        print(n, M.TITRES[n], im.getchannel("A").getbbox(), len([c for c in im.getcolors(99999) if c[1][3]]), "couleurs")
    E.planche("L'épée du Paladin : garde évasée et bas de lame ouvragé", [f"{M.NOMS[n]} · {M.TITRES[n]}" for n in E.TAILLES]).save(os.path.join(HERE, "planche.png"))
    E.aseprites()
