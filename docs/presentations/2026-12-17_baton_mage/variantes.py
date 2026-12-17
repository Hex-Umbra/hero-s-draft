"""D'autres formes pour le baton peu commun (16) et le legendaire (96) : python variantes.py

Le manche, la flamme et les teintes sont ceux de baton.py ; seule la tete change.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import baton as B  # noqa: E402

K, H, E, M = B.K, B.H, B.E, B.M
CU, CV, VIOLET, NUIT, TRAIT = B.CU, B.CV, B.VIOLET, B.NUIT, B.TRAIT


# --- les peu communes ecartees ; la crosse, choisie, est dans baton.py ------------------------------------------------------------------------------------------------
GRIFFES16 = [
    ".............t......",
    "............tat.....",
    "............tadt....",
    "........k..tadat....",
    ".......kik.tddgdt...",
    "......kWok.tdghdt...",
    "......kiOktdghhgdt..",
    "......kiikkdhwwhat..",
    ".......kiWikghwgatk.",
    ".......kkiOikkttkWik",
    ".......kckiiOiWiiOk.",
    "......kcejkkiiOikk..",
    ".....kcejk.kkkkk....",
    "....kceejk..........",
    "...kcejkk...........",
    "...kejk.............",
]


def griffes_rouillees():
    return [("Bâton", E.grille(GRIFFES16, B.PAL16))]


FLAMME16 = ["...t...", "..tat..", "..tadt.", ".tadgat", ".tdghdt", ".tdhwgt", "..tgwt.", "...tt.."]


def crosse_noueuse():
    """La crosse telle qu'elle a ete choisie, avant l'allongement du manche."""
    return [("Bâton", Image.open(os.path.join(HERE, "avant", "baton_16.png")))]


def anneau():
    """Un anneau de fer rouille, plante au bout de la branche."""
    n, cu, cv, r = 16, 0.80, 0.40, 0.315
    cercle = [(cu + r * math.cos(a), cv + r * math.sin(a), 0.055) for a in (i * math.pi / 40 for i in range(81))]

    def fer(k, t, u, v):
        a = math.atan2(v - cv, u - cu)
        if math.sin(a * 5 + 1) > 0.55:
            return H.OXYDE[1 if k > 0 else 0]
        return H.FER[5 if u + v < cu + cv - 0.1 else 3 if u + v < cu + cv + 0.2 else 2]

    return [("Branche", B.trace(n, [(0.20 + (cu - 0.45) * i / 20, 0.97 + (cv - 0.72) * i / 20, 0.075) for i in range(21)], B.bois)), ("Anneau", B.trace(n, cercle, fer)), ("Flamme", B.coller(n, FLAMME16, 9, 2, B.PAL16))]


# --- la legendaire -------------------------------------------------------------------------------------------------
N = 96
FLAMME = {"flamme": (1.24, 1.3)}


def pied(haut=-0.22):
    return [("Manche", B.manche(N, dict(largeur=5, bois=NUIT, bagues=B.helice, bas=-0.61, haut=haut))), ("Pointe", B.facettes(N, 0.277, 0.933, 0.066, 0.042, VIOLET, TRAIT, math.pi / 4))]


def collier(r=0.075, dec=0.0):
    return [("Collier", B.rond(N, B.COL[0] - dec, B.COL[1] + dec, r, M.OR, 0.5))]


def or_et_cristal(k, t):
    """De l'or, puis une pointe de cristal."""
    if t > 0.66:
        return VIOLET[5 if k > 0.35 else 4 if k > -0.1 else 2]
    if 0.60 < t <= 0.66:
        return M.OR[1]
    return M.OR[5 if k > 0.45 else 4 if k > 0 else 3 if k > -0.5 else 2]


def griffes():
    """L'epique poussee plus loin : quatre griffes d'or aux pointes de cristal, une flamme plus haute."""
    grande = [(0.67, 0.55), (0.46, 0.53), (0.43, 0.28), (0.60, 0.10)]
    petite = [(0.68, 0.50), (0.60, 0.47), (0.575, 0.38), (0.64, 0.285)]
    g = [(nom, B.griffe(N, axe, l, or_et_cristal)) for nom, axe, l in (
        ("Grande griffe gauche", grande, 0.062), ("Grande griffe droite", B.reflet(grande), 0.062))]
    p = [(nom, B.griffe(N, axe, l, or_et_cristal)) for nom, axe, l in (("Petite griffe gauche", petite, 0.034), ("Petite griffe droite", B.reflet(petite), 0.034))]
    return pied() + g + [("Flamme", B.flamme(N, FLAMME)), ("Étoile", B.etoile(N, CU, CV + 0.02, 0.115))] + p + collier(0.085, 0.015)


def crosse():
    """Le manche de nuit s'enroule en crosse autour de la flamme, un semis d'etoiles dans le cristal."""
    pts = []
    for i in range(121):
        t = i / 120
        a, r = 3 * math.pi / 4 + t * 1.78 * math.pi, 0.315 - 0.125 * t ** 1.6
        pts.append((CU + 0.01 + r * math.cos(a), CV + r * math.sin(a), 0.054 - 0.04 * t ** 1.3))

    def ton(k, t, u, v):
        if any(abs(t - c) < 0.012 for c in (0.03, 0.22, 0.42)):
            return M.OR[5 if k > 0.3 else 4 if k > -0.3 else 2]
        x, y = int(u * N), int(v * N)
        if (x * 7 + y * 13) % 41 == 0:
            return VIOLET[5]
        return NUIT[6 if k > 0.7 else 5 if k > 0.35 else 4 if k > -0.1 else 3 if k > -0.55 else 2]

    c = B.trace(N, pts, ton)
    return pied(-0.42) + [("Crosse", c), ("Flamme", B.flamme(N, {"flamme": (1.28, 0.92)})), ("Étoile", B.etoile(N, CU, CV + 0.02, 0.10))] + collier(0.06, 0.09)


def ailes():
    """Deux ailes de cristal s'ouvrent de part et d'autre de la flamme."""
    plumes = [((0.67, 0.55), (0.55, 0.60), (0.47, 0.56), (0.40, 0.50), 0.040), ((0.67, 0.54), (0.53, 0.55), (0.43, 0.46), (0.39, 0.36), 0.046),
              ((0.67, 0.53), (0.52, 0.49), (0.45, 0.36), (0.42, 0.22), 0.050), ((0.67, 0.52), (0.55, 0.44), (0.50, 0.27), (0.50, 0.09), 0.052)]

    def ton(i):
        def f(k, t):
            if t < 0.20:
                return M.OR[5 if k > 0.3 else 4 if k > -0.3 else 2]
            return VIOLET[5 if k > 0.45 else 4 if k > -0.1 else 3 if k > -0.6 else 2] if i % 2 else VIOLET[5 if k > 0.6 else 3 if k > -0.1 else 2]
        return f

    g = [("Aile gauche", B.superposer([B.griffe(N, p[:4], p[4] * 1.2, ton(i)) for i, p in enumerate(plumes)])),
         ("Aile droite", B.superposer([B.griffe(N, B.reflet(p[:4]), p[4] * 1.2, ton(i)) for i, p in enumerate(plumes)]))]
    return pied() + g + [("Flamme", B.flamme(N, FLAMME)), ("Étoile", B.etoile(N, CU, CV + 0.02, 0.115))] + collier(0.08, 0.015)


def astrolabe():
    return pied(-0.42) + B.astrolabe(N)


def geode():
    """Une grappe d'amethystes jaillit du manche ; la flamme brule en son milieu."""
    CLAIR = [VIOLET[1], VIOLET[2], VIOLET[3], VIOLET[4], VIOLET[4], VIOLET[5]]
    cristaux = [(0.585, 0.40, 0.13, 0.044, -0.80), (1.00, 0.505, 0.12, 0.042, 1.05), (0.625, 0.255, 0.20, 0.058, -0.36), (0.985, 0.335, 0.19, 0.056, 0.60)]
    base = [(0.67, 0.56), (0.54, 0.54), (0.50, 0.44), (0.55, 0.36)]
    return pied() + [(f"Cristal {i + 1}", B.facettes(N, u, v, h, l, CLAIR, TRAIT, a)) for i, (u, v, h, l, a) in enumerate(cristaux)] + [
        ("Flamme", B.flamme(N, {"flamme": (1.28, 1.05)})), ("Étoile", B.etoile(N, CU, CV + 0.02, 0.105)),
        ("Griffe gauche", B.griffe(N, base, 0.052, B.eclaire(M.OR))), ("Griffe droite", B.griffe(N, B.reflet(base), 0.052, B.eclaire(M.OR)))] + collier(0.085, 0.015)


PEU_COMMUNES = [("A · Les griffes rouillées", "du fer rouillé, la silhouette de la rare", griffes_rouillees), ("B · La crosse", "une branche qui s'enroule autour de la flamme", crosse_noueuse),
                ("C · L'anneau", "un cercle de fer rouillé autour de la flamme", anneau)]
LEGENDAIRES = [("1 · Les griffes", "quatre griffes d'or aux pointes de cristal", griffes), ("2 · La crosse de nuit", "le cristal s'enroule autour de la flamme", crosse),
               ("3 · Les ailes", "deux ailes de cristal et d'or", ailes), ("4 · L'astrolabe", "des anneaux d'or en orbite", astrolabe), ("5 · La géode", "la flamme brûle entre des améthystes", geode)]


def a_plat(f):
    return B.superposer([im for _, im in f()])


def case(im, x, y, img, k, nom, leg, repere=False):
    from styles import font

    d, w, h = ImageDraw.Draw(im), 400, 320
    gras, fin = (lambda t: font("segoeuib.ttf", t)), (lambda t: font("segoeui.ttf", t))
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=(46, 48, 58) if repere else (58, 62, 78))
    g = img.resize((img.width * k, img.height * k), Image.NEAREST)
    im.paste(g, (x + (w - g.width) // 2, y + (h - g.height) // 2), g)
    for dx, t in ((70, 114), (228, 91)):
        s = img.resize((img.width * 12, img.height * 12), Image.NEAREST).resize((t * 5 // 4, t), Image.LANCZOS)
        im.paste(s, (x + dx, y + h + 72), s)
    d.text((x + w // 2, y + h + 24), nom, font=gras(22), fill=(190, 190, 200) if repere else (255, 204, 80), anchor="mm")
    d.text((x + w // 2, y + h + 52), leg, font=fin(18), fill=(200, 200, 212), anchor="mm")


def planche():
    from styles import font

    im = Image.new("RGB", (2500, 1230), (24, 24, 30))
    d = ImageDraw.Draw(im)
    gras, fin = (lambda t: font("segoeuib.ttf", t)), (lambda t: font("segoeui.ttf", t))
    d.text((40, 28), "Le bâton du Mage : d'autres formes", font=gras(36), fill=(255, 255, 255))
    d.text((40, 78), "Sous chaque image, la taille réelle sur la carte en 1080p : levée, puis au repos. Les bâtons validés servent de repère.", font=fin(22), fill=(170, 170, 184))

    lire = lambda n: Image.open(os.path.join(HERE, "avant", f"baton_{n}.png"))
    d.text((40, 122), "Peu commune", font=gras(26), fill=(255, 255, 255))
    for i, (nom, leg, f) in enumerate(PEU_COMMUNES):
        case(im, 40 + i * 410, 160, a_plat(f), 20, nom, leg)
    case(im, 40 + 4 * 410, 160, lire(32), 10, "La rare, validée", "pour comparer", True)
    d.text((40, 682), "Légendaire", font=gras(26), fill=(255, 255, 255))
    for i, (nom, leg, f) in enumerate(LEGENDAIRES):
        case(im, 40 + i * 410, 720, a_plat(f), 3, nom, leg)
    case(im, 40 + 5 * 410, 720, lire(64), 5, "L'épique, validée", "pour comparer", True)
    return im


if __name__ == "__main__":
    for cle, liste in (("peu_commune", PEU_COMMUNES), ("legendaire", LEGENDAIRES)):
        for nom, _, f in liste:
            a_plat(f).save(os.path.join(HERE, f"{cle}_{nom[0]}_{f.__name__}.png"))
    planche().save(os.path.join(HERE, "planche_variantes.png"))
