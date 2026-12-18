"""Une premiere proposition de direction artistique pour les icones et les cadres de rarete des cartes.

    python planches.py

Les icones sont dessinees sur une grille de 12 x 12, contour compris, et affichees a 2 unites par pixel : le meme pixel
que le cadre. Chaque icone est une silhouette ecrite en lettres (une lettre par matiere) ; l'ombre et le contour en
sont tires par une seule regle, la lumiere venant du haut a gauche, pour que toutes se ressemblent. Les cadres montent
dans la meme echelle de matieres que les dessins de cartes (bois, fer rouille, acier, argent et or, or et lumiere) ;
la gemme porte la couleur de la rarete, le corps garde la couleur du type.
"""
import importlib.util
import os
import random

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location("cadrage", os.path.join(HERE, "..", "2026-12-18_cadrage_illustrations_cartes", "maquettes.py"))
C = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(C)
M = C.M
U = C.U
FP = 2  # unites logiques par pixel de cadre et d'icone

# --- Les icones --------------------------------------------------------------------------------------------------------

R = dict(  # rampes : sombre, moyen, clair, eclat
    acier=[(58, 64, 84), (122, 132, 150), (186, 196, 210), (240, 246, 250)],
    rouge=[(110, 20, 34), (196, 44, 52), (238, 92, 80), (255, 170, 140)],
    cuir=[(60, 34, 24), (110, 66, 40), (160, 104, 60), (206, 150, 94)],
    bleu=[(24, 40, 110), (44, 92, 200), (84, 150, 240), (170, 210, 255)],
    rose=[(120, 20, 64), (214, 52, 110), (250, 108, 150), (255, 190, 210)],
    ambre=[(120, 62, 10), (214, 140, 30), (250, 196, 70), (255, 236, 160)],
    ambre_dos=[(80, 40, 10), (150, 92, 22), (190, 130, 36), (226, 176, 80)],
    creme=[(150, 120, 80), (230, 210, 170), (250, 240, 210), (255, 255, 240)],
    cyan=[(10, 70, 100), (20, 160, 190), (90, 224, 240), (210, 255, 255)],
    orange=[(120, 40, 10), (220, 100, 20), (255, 160, 50), (255, 220, 130)],
    peau=[(120, 62, 44), (196, 120, 84), (232, 166, 120), (252, 210, 170)],
    vert=[(16, 70, 40), (40, 150, 60), (110, 210, 80), (200, 250, 150)],
    verre=[(70, 90, 110), (140, 170, 190), (200, 224, 236), (250, 255, 255)],
    violet=[(50, 20, 90), (120, 50, 180), (180, 100, 240), (230, 190, 255)],
    violet_sombre=[(36, 16, 70), (84, 40, 140), (126, 76, 200), (180, 140, 240)],
    braise=[(120, 30, 10), (230, 80, 30), (255, 130, 70), (255, 200, 150)],
    blanc=[(130, 130, 140), (200, 200, 210), (240, 240, 245), (255, 255, 255)],
    jaune=[(140, 90, 0), (240, 190, 20), (255, 230, 80), (255, 255, 200)],
    glace=[(40, 90, 150), (100, 170, 230), (170, 220, 250), (240, 252, 255)],
    sable=[(140, 90, 30), (210, 160, 70), (240, 200, 110), (255, 236, 170)],
    vide=[(26, 30, 46), (34, 40, 60), (44, 52, 76), (60, 70, 100)],
    pierre=[(40, 42, 56), (62, 66, 84), (88, 92, 112), (118, 124, 146)],
    sarcelle=[(8, 80, 80), (20, 170, 160), (90, 230, 210), (200, 255, 245)],
    indigo=[(30, 30, 110), (70, 80, 220), (130, 140, 255), (200, 206, 255)],
    citron=[(70, 110, 10), (150, 210, 30), (205, 250, 80), (240, 255, 190)],
)

def epee(brisee=False):
    """Une epee en diagonale, la pointe en haut a droite : lame de 3, garde de 2, poignee et pommeau."""
    g = [["."] * 10 for _ in range(10)]
    for r in range(10):
        for c in range(10):
            if 8 <= r + c <= 10 and r <= 5 and not (brisee and r in (2, 3)):
                g[r][c] = "b"
            if c - r in (-3, -2) and 6 <= r + c <= 12:
                g[r][c] = "g"
            if r + c in (8, 9) and r >= 7:
                g[r][c] = "h"
    g[9][0] = g[8][0] = "p"
    if brisee:
        for r in range(2):
            g[r] = g[r][1:] + ["."]  # la pointe, decalee : la lame est cassee
    g[0][9 if not brisee else 8] = "B"
    return ["".join(rang) for rang in g]


def griffes():
    """Trois entailles paralleles : le coup qui touche tout le monde."""
    return ["".join("s" if (r + c) in (3, 4, 8, 9, 13, 14) and 1 <= r <= 8 else "." for c in range(10)) for r in range(10)]


# cle : nom, glyphe et couleur d'aujourd'hui (effect_icons.json), contour, matieres, silhouette
ICONES = {
    "damage": ("Dégâts", 0xF7CD, (0xFF, 0x52, 0x52), (90, 14, 26), dict(b="acier", g="rouge", h="cuir", p="rouge"), epee()),
    "armor": ("Armure", 0xF016B, (0x44, 0x8A, 0xFF), (10, 16, 50), dict(r="acier", s="bleu"), [
        ".rrrrrrrr.",
        ".rSsssssr.",
        ".rssssssr.",
        ".rssssssr.",
        ".rssssssr.",
        ".rssssssr.",
        "..rssssr..",
        "..rssssr..",
        "...rssr...",
        "....rr....",
    ]),
    "heal": ("Soin", 0xF738, (0xFF, 0x40, 0x81), (60, 8, 30), dict(h="rose"), [
        ".hh....hh.",
        "hHhh..hhhh",
        "hhhhhhhhhh",
        "hhhhhhhhhh",
        "hhhhhhhhhh",
        ".hhhhhhhh.",
        "..hhhhhh..",
        "...hhhh...",
        "....hh....",
    ]),
    "draw": ("Pioche", 0xF01E8, (0xFF, 0xC1, 0x07), (60, 30, 4), dict(k="ambre_dos", c="ambre", o="creme"), [
        "...kkkkkkk",
        "...kkkkkkk",
        "ccccccckkk",
        "ccccccckkk",
        "cccoccckkk",
        "ccoOocckkk",
        "cccoccckkk",
        "ccccccckkk",
        "ccccccc...",
        "ccccccc...",
    ]),
    "gain_mana": ("Mana", 0xF0306, (0x18, 0xFF, 0xFF), (4, 36, 56), dict(m="cyan"), [
        "..mmmmmm..",
        ".mMmmmmmm.",
        "mmmmmmmmmm",
        ".mmmmmmmm.",
        "..mmmmmm..",
        "...mmmm...",
        "....mm....",
    ]),
    "status:might": ("Puissance", 0xF5CA, (0xFF, 0xAB, 0x40), (90, 34, 8), dict(f="peau", w="orange"), [
        "..........",
        ".fff......",
        "ffff......",
        "ffff......",
        ".ww...ff..",
        ".ff.fffff.",
        ".fffffffff",
        ".fffffffff",
        "..ffffffff",
        "....ffffff",
    ]),
    "status:armor_regen": ("Armure par tour", 0xF59E, (0x44, 0x8A, 0xFF), (10, 16, 50), dict(a="bleu"), [
        "...aaaa.a.",
        ".aaaaaaaa.",
        ".aa...aaa.",
        "aa........",
        "aa......aa",
        "aa......aa",
        "........aa",
        ".aaa...aa.",
        ".aaaaaaaa.",
        ".a.aaaa...",
    ]),
    "status:poison": ("Poison", 0xF012F, (0x69, 0xF0, 0xAE), (8, 40, 20), dict(k="cuir", g="verre", p="vert"), [
        "...kkkk...",
        "...kkkk...",
        "....gg....",
        "....gg....",
        "..gggggg..",
        ".gPpppppg.",
        "gppppPpppg",
        "gppppppppg",
        ".gppppppg.",
        "..gggggg..",
    ]),
    "status:weakness": ("Faiblesse", 0xF0252, (0xE0, 0x40, 0xFB), (60, 16, 96), dict(b="acier", g="violet", h="cuir", p="violet"), epee(brisee=True)),
    "status:vulnerable": ("Vulnérable", 0xF7B6, (0xFF, 0x6E, 0x40), (70, 16, 4), dict(t="braise", w="blanc"), [
        "...tttt...",
        ".tt....tt.",
        ".t..ww..t.",
        "t..w..w..t",
        "t.w.tt.w.t",
        "t.w.tt.w.t",
        "t..w..w..t",
        ".t..ww..t.",
        ".tt....tt.",
        "...tttt...",
    ]),
    "status:burn": ("Brûlure", 0xF86B, (0xFF, 0xAB, 0x40), (80, 20, 4), dict(f="orange", y="jaune"), [
        "....f.....",
        "....ff....",
        "...fff..f.",
        "..ffff.ff.",
        ".ffffffff.",
        ".fffyyfff.",
        "ffffyyyfff",
        "fffyyyyfff",
        ".ffyyyyff.",
        "..ffffff..",
    ]),
    "status:freeze": ("Gel", 0xF516, (0x40, 0xC4, 0xFF), (10, 40, 80), dict(i="glace"), [
        "....ii....",
        ".i..ii..i.",
        "..i.ii.i..",
        "...iiii...",
        "iiiiIIiiii",
        "iiiiiiiiii",
        "...iiii...",
        "..i.ii.i..",
        ".i..ii..i.",
        "....ii....",
    ]),
    "status:shock": ("Choc", 0xF76D, (0xFF, 0xD7, 0x40), (70, 44, 0), dict(y="jaune"), [
        "....yyyyy.",
        "...yyyyy..",
        "..yyyyy...",
        ".yyyyyyyy.",
        "....yyyy..",
        "...yyyy...",
        "..yyyy....",
        ".yyy......",
        ".yy.......",
        ".y........",
    ]),
    "crit": ("Critique", 0xF76A, (0xFF, 0xC1, 0x07), (70, 36, 0), dict(s="ambre"), [
        "....ss....",
        "....ss....",
        "...ssss...",
        "..ssssss..",
        "ssssSSssss",
        "ssssssssss",
        "..ssssss..",
        "...ssss...",
        "....ss....",
        "....ss....",
    ]),
    "target:allEnemies": ("Tous les ennemis", 0xF55D, (0x7C, 0x4D, 0xFF), (40, 16, 80), dict(s="violet"), griffes()),
    "timer": ("Durée", 0xF44A, (0xB0, 0xB0, 0xB0), (40, 24, 10), dict(w="cuir", g="verre", s="sable", e="vide"), [
        ".wwwwwwww.",
        "..gssssg..",
        "..gssssg..",
        "...gssg...",
        "....ss....",
        "....ss....",
        "...geeg...",
        "..geeeeg..",
        "..gssssg..",
        ".wwwwwwww.",
    ]),
    "cost:hp": ("Coût en PV", 0xF03B4, (0xFF, 0x52, 0x52), (50, 6, 14), dict(r="rouge"), [
        "....rr....",
        "....rr....",
        "...rrrr...",
        "...rrrr...",
        "..rrrrrr..",
        ".rrRrrrrr.",
        ".rRrrrrrr.",
        ".rrrrrrrr.",
        "..rrrrrr..",
        "...rrrr...",
    ]),
}


def icone(cle, taille=None):
    """L'icone sur sa grille : l'ombre et le contour sont tires de la silhouette, la lumiere vient du haut a gauche."""
    nom, _, _, contour, mats, rangs = ICONES[cle] if cle in ICONES else RUNES[cle]
    taille = taille or (12 if cle in ICONES else RUNE)
    h, w = len(rangs), max(len(r) for r in rangs)
    ox, oy = (taille - w) // 2, (taille - h) // 2
    grille = {(x + ox, y + oy): ch for y, rang in enumerate(rangs) for x, ch in enumerate(rang) if ch != "."}
    xs, ys = [p[0] for p in grille], [p[1] for p in grille]
    x0, y0, x1, y1 = min(xs), min(ys), max(xs), max(ys)
    im = Image.new("RGBA", (taille, taille), (0, 0, 0, 0))

    def meme(p, ch):
        q = grille.get(p)
        return q is not None and q != "#" and q.lower() == ch.lower()

    for (x, y), ch in grille.items():
        if ch == "#":
            im.putpixel((x, y), contour + (255,))
            continue
        rampe = R[mats[ch.lower()]]
        if ch.isupper():
            t = 3
        else:
            haut, gauche = not meme((x, y - 1), ch), not meme((x - 1, y), ch)
            bas, droite = not meme((x, y + 1), ch), not meme((x + 1, y), ch)
            if (haut or gauche) and not (bas and droite):
                t = 2
            elif bas or droite:
                t = 0
            else:
                t = 2 if (x - x0) + (y - y0) < 0.35 * ((x1 - x0) + (y1 - y0)) else 1
        im.putpixel((x, y), rampe[t] + (255,))
    for y in range(taille):
        for x in range(taille):
            if (x, y) not in grille and any((x + dx, y + dy) in grille for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                im.putpixel((x, y), contour + (255,))
    return im


def icone_carte(cle, unites=FP):
    """L'icone a l'echelle de la carte : `unites` unites logiques par pixel."""
    im = icone(cle)
    return im.resize((im.width * unites * U, im.height * unites * U), Image.NEAREST)


# --- Les cadres --------------------------------------------------------------------------------------------------------

W, H, MG = 70, 98, 5  # la carte en pixels de cadre (140 x 196 unites), et la marge ou depassent les medaillons
FEN = (5, 17, 65, 65)  # la fenetre de 120 x 96 unites
GEMME = [None, (50, 200, 110), (60, 130, 255), (190, 80, 240), (255, 150, 40)]  # la couleur de la rarete

CADRES = [
    dict(nom="Bois", t=3, contour=(30, 16, 10), rampe=[(76, 44, 24), (120, 74, 40), (156, 102, 58), (196, 142, 88)]),
    dict(nom="Fer rouillé", t=3, contour=(16, 16, 20), rampe=[(52, 52, 60), (92, 94, 104), (128, 130, 140), (170, 172, 180)]),
    dict(nom="Acier", t=3, contour=(14, 16, 26), rampe=[(66, 74, 96), (130, 140, 160), (190, 200, 216), (240, 246, 252)]),
    dict(nom="Argent et or", t=4, contour=(20, 14, 26), rampe=[(90, 96, 116), (160, 168, 186), (214, 220, 232), (252, 252, 255)]),
    dict(nom="Or et lumière", t=4, contour=(60, 28, 6), rampe=[(150, 84, 20), (214, 150, 40), (250, 206, 84), (255, 246, 190)]),
]
OR = [(120, 70, 14), (200, 146, 40), (246, 204, 90), (255, 244, 180)]
ROUILLE = [(120, 56, 30), (160, 84, 40)]


def gemme(px, cx, cy, couleur, n=2, sertie=None):
    """Une gemme de n x n pixels, son eclat en haut a gauche, sertie d'un pixel de metal."""
    clair = tuple(min(255, c + 90) for c in couleur)
    sombre = tuple(c // 2 for c in couleur)
    if sertie:
        for x in range(cx - 1, cx + n + 1):
            for y in range(cy - 1, cy + n + 1):
                px(x, y, sertie)
    for x in range(cx, cx + n):
        for y in range(cy, cy + n):
            px(x, y, sombre if (x - cx) + (y - cy) >= n else couleur)
    px(cx, cy, clair)


def cadre(r, typ, vide=False, couts=(), medaillons=True, gemme_haut=True):
    """Le fond de carte d'une rarete, en pixels de cadre : la bande de matiere, les gemmes, la fenetre et son liseré."""
    c = CADRES[r]
    t, ra = c["t"], c["rampe"]
    im = Image.new("RGBA", (W + 2 * MG, H + 2 * MG), (0, 0, 0, 0))
    pix = im.load()

    def px(x, y, col):
        if -MG <= x < W + MG and -MG <= y < H + MG:
            pix[x + MG, y + MG] = col + (255,)

    corps = C.FOND[typ]
    sombre = tuple(round(v * 0.62) for v in corps)
    alea = random.Random(r * 31 + 7)
    for y in range(H):
        for x in range(W):
            if min(x + y, (W - 1 - x) + y, x + (H - 1 - y), (W - 1 - x) + (H - 1 - y)) < 2:
                continue  # les coins coupes
            d = min(x, y, W - 1 - x, H - 1 - y)
            if d >= t:
                ombre = d == t and (x == t or y == t)
                lumiere = r == 4 and d == t
                px(x, y, (255, 228, 150) if lumiere and not ombre else sombre if ombre else corps)
                continue
            if d == 0:
                px(x, y, c["contour"])
                continue
            haut_gauche = d in (x, y)
            if r == 3 and d == t - 1:
                col = OR[2] if haut_gauche else OR[1]
            elif r == 4:
                col = [ra[3], ra[2], ra[1]][d - 1] if haut_gauche else [ra[2], ra[1], ra[0]][d - 1]
            else:
                col = ra[2 if d == 1 else 1] if haut_gauche else ra[1 if d == 1 else 0]
            long = x if d in (y, H - 1 - y) else y
            if r == 0 and ((long * 5 + d * 3) % 9 == 0 or long % 23 == 0):
                col = ra[0]  # le fil et les joints du bois
            if r == 1 and alea.random() < 0.22:
                col = alea.choice(ROUILLE)
            px(x, y, col)
    # les rivets, les clous et les plaques d'angle
    if r in (0, 1):
        for x in range(8, W - 8, 9 if r == 1 else 30):
            for y in (1, H - 2):
                px(x, y, ra[3] if r == 1 else (60, 60, 66))
                px(x + 1, y + (1 if y == 1 else 0), c["contour"]) if r == 1 else None
        for y in range(10, H - 10, 9 if r == 1 else 30):
            for x in (1, W - 2):
                px(x, y, ra[3] if r == 1 else (60, 60, 66))
    if r >= 2:
        k = 6 if r == 2 else 8
        for cx, cy in ((0, 0), (W - k, 0), (0, H - k), (W - k, H - k)):
            for x in range(cx, cx + k):
                for y in range(cy, cy + k):
                    bord = x in (cx, cx + k - 1) or y in (cy, cy + k - 1)
                    if min(x + y, (W - 1 - x) + y, x + (H - 1 - y), (W - 1 - x) + (H - 1 - y)) < 2:
                        continue
                    met = OR if r >= 3 else ra
                    px(x, y, c["contour"] if bord else met[2] if (x - cx) + (y - cy) < k else met[1])
            gemme(px, cx + k // 2 - 1, cy + k // 2 - 1, GEMME[r], 2)
    if r >= 1 and gemme_haut:
        gemme(px, W // 2 - 1, 1, GEMME[r], 3, sertie=OR[1] if r >= 3 else ra[3])
    if r >= 3:
        gemme(px, W // 2 - 1, H - 1 - 3, GEMME[r], 3, sertie=OR[1])
    if r == 4:
        for x, y in ((14, 1), (W - 15, 1), (14, H - 2), (W - 15, H - 2), (1, 30), (W - 2, 30), (1, H - 31), (W - 2, H - 31)):
            px(x, y, (255, 255, 255))
    # la fenetre et son liseré
    x0, y0, x1, y1 = FEN
    lis = OR[1] if r >= 3 else ra[0] if r < 2 else ra[1]
    for x in range(x0 - 1, x1 + 1):
        px(x, y0 - 1, lis)
        px(x, y1, OR[2] if r >= 3 else ra[2])
    for y in range(y0 - 1, y1 + 1):
        px(x0 - 1, y, lis)
        px(x1, y, OR[2] if r >= 3 else ra[2])
    if vide:
        for x in range(x0, x1):
            for y in range(y0, y1):
                px(x, y, tuple(round(v * 0.45) for v in corps))
    # les medaillons de cout, dans le coin : le mana rond, les PV en goutte, l'Armure en bouclier
    met = OR if r >= 3 else ra
    for k, ressource in enumerate(["mana"] + list(couts) if medaillons else []):
        cy = 3.5 + 13 * k
        for y in range(int(cy) - 8, int(cy) + 9):
            for x in range(-MG, 11):
                n = niveau_medaillon(ressource, x + 0.5 - 3.5, y + 0.5 - cy)
                if n is not None:
                    px(x, y, c["contour"] if n == 0 else (met[2] if x + y - 2 * 13 * k < 6 else met[1]) if n == 1 else INTERIEUR[ressource])
    return im


INTERIEUR = {"mana": (12, 26, 44), "pv": (54, 10, 18), "armure": (26, 32, 44)}
CHIFFRE = {"mana": (0x18, 0xFF, 0xFF), "pv": (0xFF, 0x6A, 0x6A), "armure": (0xC8, 0xD4, 0xE0)}


def niveau_medaillon(ressource, dx, dy):
    """0 le contour, 1 le cerclage, 2 l'interieur ; None hors du medaillon. dx, dy depuis son centre, en pixels."""
    if ressource == "mana":
        d = (dx * dx + dy * dy) ** 0.5
        return None if d > 6.6 else 0 if d > 5.8 else 1 if d > 4.6 else 2
    if ressource == "pv":  # une goutte : un disque en bas, une pointe en haut
        def dedans(m):
            rond = (dx * dx + (dy - 1.4) ** 2) ** 0.5 <= 5.3 - m
            pointe = -6.9 + m * 1.6 <= dy <= -0.5 and abs(dx) <= (dy + 6.9 - m * 1.6) * 0.62
            return rond or pointe
        if not dedans(0):
            return None
        return 2 if dedans(1.8) else 1 if dedans(0.8) else 0
    # un bouclier : le haut droit, le bas en pointe
    def dedans(m):
        larg = 5.9 - m
        if dy < -5.6 + m:
            return False
        if dy <= 0.5:
            return abs(dx) <= larg
        return abs(dx) <= larg * (1 - (dy - 0.5) / (6.8 - m * 1.3)) and dy <= 7.3 - m * 1.3
    if not dedans(0):
        return None
    return 2 if dedans(1.9) else 1 if dedans(0.9) else 0


def carte(cle, r, dessin, vide=False):
    """Une carte de la proposition : cadre, fenetre (Q3 B), icones en pixels."""
    spec = DONNEES[cle]
    couts = spec.get("couts", [])
    fond = cadre(r, spec["type"], vide, [res for res, _ in couts])
    im = fond.resize((fond.width * FP * U, fond.height * FP * U), Image.NEAREST)
    d = ImageDraw.Draw(im)
    o = MG * FP  # l'origine de la carte, en unites
    cx = o + 70
    C.texte_espace(d, cx * U, (o + 10) * U, spec["titre"], C.f("seguibl.ttf", 10.5), (255, 255, 255), 0.5)
    x0, y0, x1, y1 = (v * FP + o for v in FEN)
    if vide:
        ic = icone(spec["effets"](r)[0][0])
        ic = ic.resize((ic.width * 8 * U, ic.height * 8 * U), Image.NEAREST)
        voile = Image.new("RGBA", ic.size, (0, 0, 0, 0))
        ic = Image.blend(voile, ic, 0.16)
        im.alpha_composite(ic, (round((x0 + x1) / 2 * U - ic.width / 2), round((y0 + y1) / 2 * U - ic.height / 2)))
    else:
        im.paste(dessin.resize(((x1 - x0) * U, (y1 - y0) * U), Image.NEAREST), (x0 * U, y0 * U))
    rs = spec.get("runes", [])
    if spec.get("usage"):
        C.badge_usage(d, cx, y1 - 15 - (8 if rs else 0))
    if rs:  # une rangee de runes a cheval sur le bas de la fenetre, un pixel de rune par unite
        pas = 13
        xr = cx - (len(rs) * pas - 1) / 2
        for i, cle_rune in enumerate(rs):
            ic = icone(cle_rune).resize((12 * U, 12 * U), Image.NEAREST)
            im.alpha_composite(ic, (round((xr + i * pas) * U), round((y1 - 6) * U)))
    liste = spec["effets"](r)
    effets(im, d, cx, (y1 + (7 if rs else 1) + o + 173) / 2 - (5 if any(e[2] for e in liste) else 0), liste)
    for k, (ressource, n) in enumerate([("mana", spec["cout"])] + couts):
        d.text(((o + 7) * U, (o + 7 + 26 * k) * U), str(n), font=C.f("segoeuib.ttf", 11), fill=CHIFFRE[ressource], anchor="mm")
    C.type_(d, spec, cx, o + 177, C.FOND[spec["type"]])
    return im


def effets(im, d, cx, ymil, liste):
    """La rangee des effets avec les icones en pixels : icone, valeur, separateur."""
    fv, fs = C.f("segoeuib.ttf", 12), C.f("segoeui.ttf", 15)
    morceaux = []
    for cle, v, duree in liste:
        ic = icone_carte(cle)
        morceaux.append((ic, f" {v}", d.textlength(f" {v}", font=fv)))
    sep = "  |  "
    ls = d.textlength(sep, font=fs)
    total = sum(ic.width + lv for ic, _, lv in morceaux) + ls * (len(morceaux) - 1)
    x = cx * U - total / 2
    for k, ((ic, v, lv), (_, _, duree)) in enumerate(zip(morceaux, liste)):
        im.alpha_composite(ic, (round(x), round(ymil * U - ic.height / 2)))
        if duree:  # le sablier et la duree, sous l'effet, un pixel par unite
            sab = icone("timer")
            sab = sab.resize((sab.width * U, sab.height * U), Image.NEAREST)
            xm = x + (ic.width + lv) / 2
            im.alpha_composite(sab, (round(xm - sab.width), round((ymil + 13) * U)))
            d.text((xm + 2 * U, (ymil + 19) * U), str(duree), font=C.f("segoeuib.ttf", 9), fill=(200, 200, 210), anchor="lm")
        d.text((x + ic.width, ymil * U), v, font=fv, fill=(255, 255, 255), anchor="lm")
        x += ic.width + lv
        if k < len(morceaux) - 1:
            d.text((x, ymil * U), sep, font=fs, fill=(90, 90, 100), anchor="lm")
            x += ls


DONNEES = {
    "frappe": dict(titre="FRAPPE", type="attack", cout=1, effets=lambda r: [("damage", [6, 7, 8, 10, 12][r], None)]),
    "defense": dict(titre="DÉFENSE", type="skill", cout=1, effets=lambda r: [("armor", [5, 6, 7, 8, 10][r], None)]),
    "concentration": dict(titre="CONCENTRATION", type="skill", cout=0, usage=True, effets=lambda r: [("draw", 2, None)]),
    "frappe_lourde": dict(titre="FRAPPE LOURDE", type="attack", cout=2, effets=lambda r: [("damage", 12, None)]),
    "attaque_rapide": dict(titre="ATTAQUE RAPIDE", type="attack", cout=1, effets=lambda r: [("damage", 3, None), ("draw", 1, None)]),
    "pire": dict(titre="FRAPPE", type="attack", cout=1, usage=True, couts=[("pv", 2), ("armure", 1)],
                 runes=["burning", "freezing", "shocking", "sharp", "piercing", "spectral", "lifesteal", "echo", "splash"],
                 effets=lambda r: [("damage", 15, None), ("status:burn", 3, 2)]),
}
PIRE_AUJ = None  # pose apres le chargement : le pire cas d'aujourd'hui, du cadrage

# --- Les runes ---------------------------------------------------------------------------------------------------------
# Une rune est une pierre gravee : la meme pierre pour toutes, le signe dans la couleur de la rune (forge_upgrades/).

PIERRE = [
    "....zzzzzz....",
    "..zzzzzzzzzz..",
    ".zzzzzzzzzzzz.",
    ".zzzzzzzzzzzz.",
    "zzzzzzzzzzzzzz",
    "zzzzzzzzzzzzzz",
    "zzzzzzzzzzzzzz",
    "zzzzzzzzzzzzzz",
    "zzzzzzzzzzzzzz",
    "zzzzzzzzzzzzzz",
    ".zzzzzzzzzzzz.",
    ".zzzzzzzzzzzz.",
    "..zzzzzzzzzz..",
    "....zzzzzz....",
]
RUNE = 16  # la grille d'une rune, contour compris : le moteur la reduit a la taille de sa prise


def gravee(signe, ox=None):
    """Pose le signe (10 x 10 au plus, 12 de large avec ox=1) au centre de la pierre, et creuse son ombre en bas a droite : il est grave."""
    g = [list(rang) for rang in PIERRE]
    h, w = len(signe), max(len(x) for x in signe)
    oy, ox = 2 + (10 - h) // 2, 2 + (10 - w) // 2 if ox is None else ox
    for y, rang in enumerate(signe):
        for x, ch in enumerate(rang):
            if ch != ".":
                g[oy + y][ox + x] = ch
    for y in range(len(g) - 1, 0, -1):
        for x in range(len(g[y]) - 1, 0, -1):
            if g[y][x] == "z" and g[y - 1][x - 1] not in ".z#":
                g[y][x] = "#"
    return ["".join(rang) for rang in g]


def rune(nom, emoji, couleur, mats, signe, ox=None):
    return (nom, emoji, couleur, (14, 14, 22), dict(mats, z="pierre"), gravee(signe, ox))


def signe(cle, **mats):
    """Le dessin d'une icone d'effet, repris comme signe de rune, ses matieres changees au besoin."""
    return ICONES[cle][5], dict(ICONES[cle][4], **mats)


RUNES = {
    "burning": rune("Brûlant", "🔥", (0xFF, 0xAB, 0x40), *reversed(signe("status:burn"))),
    "cheap": rune("Allégé", "🪙", (0x64, 0xFF, 0xDA), dict(c="sarcelle"), [
        "...cccc...", ".cccccccc.", ".cCcccccc.", "cccccccccc", "cc######cc",
        "cccccccccc", "cccccccccc", ".cccccccc.", ".cccccccc.", "...cccc..."]),
    "echo": rune("Résonant", "🔁", (0x7C, 0x4D, 0xFF), dict(e="violet"), [
        "e....e....", "ee...ee...", ".ee...ee..", "..ee...ee.", "...ee...ee",
        "...ee...ee", "..ee...ee.", ".ee...ee..", "ee...ee...", "e....e...."]),
    "eco": rune("Économe", "💎", (0x18, 0xFF, 0xFF), *reversed(signe("gain_mana"))),
    "enduring": rune("Persistant", "⏳", (0x69, 0xF0, 0xAE), *reversed(signe("timer", w="vert"))),
    "freezing": rune("Congelant", "❄️", (0x40, 0xC4, 0xFF), *reversed(signe("status:freeze"))),
    "hardened": rune("Endurci", "🛡️", (0x44, 0x8A, 0xFF), *reversed(signe("armor"))),
    "lifesteal": rune("Vampirique", "🩸", (0xFF, 0x6E, 0x40), dict(g="rouge", w="blanc", d="rouge"), [
        "..gggggg..", ".gggggggg.", "gwwggggwwg", ".ww....ww.", ".ww....ww.",
        "..w....w..", "..w....w..", "..d....d..", "..d....d..", ".........."]),
    "piercing": rune("Perforant", "🗡️", (0x53, 0x6D, 0xFE), dict(n="indigo"), [
        "....nn....", "...nnnn...", "..nnnnnn..", ".nnnnnnnn.", "....nn....",
        "....nn....", "....nn....", "...nnnn...", "..nn..nn..", "..n....n.."]),
    "precise": rune("Précis", "🎯", (0xFF, 0x40, 0x81), *reversed(signe("status:vulnerable", t="rose"))),
    "quick": rune("Véloce", "🪶", (0xFF, 0xC1, 0x07), *reversed(signe("draw"))),
    "sharp": rune("Tranchant", "⚔️", (0xFF, 0x52, 0x52), *reversed(signe("damage", b="blanc"))),
    "shocking": rune("Surchargé", "⚡", (0xFF, 0xD7, 0x40), *reversed(signe("status:shock"))),
    "spectral": rune("Spectral", "👻", (0xE0, 0x40, 0xFB), dict(g="violet"), [
        "...gggg...", ".gggggggg.", ".gggggggg.", "gg##gg##gg", "gg##gg##gg",
        "gggggggggg", "gggg##gggg", "gggggggggg", "gggggggggg", "g.gg..gg.g"]),
    "splash": rune("Ricochant", "💥", (0xEE, 0xFF, 0x41), dict(l="citron"), [
        "ll......ll", "ll......ll", "....ll....", "...llll...", "..llLlll..",
        "..llllll..", "...llll...", "....ll....", "ll......ll", "ll......ll"]),
    "transfusion": rune("Transfusion", "💉", (0xFF, 0x52, 0x52), dict(r="rouge", w="blanc"), [
        "....rr....", "....rr....", "...rrrr...", "...rrrr...", "..rrwwrr..",
        ".rrwwwwrr.", ".rrwwwwrr.", ".rrrwwrrr.", "..rrrrrr..", "...rrrr..."]),
}

PIRE_AUJ = C.PIRE

# --- Les planches ------------------------------------------------------------------------------------------------------

GRIS = (176, 176, 190)


def planche_icones():
    pl, d = M.planche(2500, 1240, "Les icônes · une proposition",
                      "Aujourd'hui (icônes Material, teintées) à gauche de chaque case, la proposition à droite : 12 × 12 pixels, contour compris, la lumière en haut à gauche.")
    cles = list(ICONES)
    for i, cle in enumerate(cles):
        nom, glyphe, couleur, *_ = ICONES[cle]
        col, rang = i % 6, i // 6
        x, y = 50 + col * 405, 150 + rang * 345
        d.rounded_rectangle([x, y, x + 385, y + 325], 14, fill=(30, 30, 38))
        d.text((x + 192, y + 22), nom, font=M.font("segoeuib.ttf", 22), fill=(255, 255, 255), anchor="mm")
        # en grand : 6 pixels d'ecran par unite pour aujourd'hui, 8 par pixel d'icone pour la proposition
        d.text((x + 95, y + 125), chr(glyphe), font=ImageFont.truetype(C.ICONES, 19 * 6), fill=couleur, anchor="mm")
        ic = icone(cle)
        pl.paste(ic.resize((96, 96), Image.NEAREST), (x + 240, y + 77), ic.resize((96, 96), Image.NEAREST))
        # a la taille de la main levee en 1080p
        d.text((x + 95, y + 245), chr(glyphe), font=ImageFont.truetype(C.ICONES, round(19 * 1.188)), fill=couleur, anchor="mm")
        petit = ic.resize((round(24 * 1.188), round(24 * 1.188)), Image.LANCZOS)
        pl.paste(petit, (x + 288 - petit.width // 2, y + 245 - petit.height // 2), petit)
        d.text((x + 192, y + 295), "en main, 1080p", font=M.font("segoeui.ttf", 16), fill=(120, 120, 135), anchor="mm")
    M.leg(d, 1250, 1195, "Aujourd'hui, la Puissance et le Choc sont deux éclairs presque pareils, orange et jaune. La proposition donne un bras à la Puissance.", False, (255, 200, 70), 21)
    return pl


def reduire(im, e):
    return im.resize((round(im.width * e / U), round(im.height * e / U)), Image.LANCZOS)


def coller(pl, im, x, y):
    pl.paste(im, (round(x), round(y)), im)


def planche_cadres():
    pl, d = M.planche(2500, 1880, "Les cadres de rareté · une proposition",
                      "Le cadre monte dans les matières des dessins : bois, fer rouillé, acier, argent et or, or et lumière. La gemme porte la couleur de la rareté, le corps garde celle du type.")
    lignes = [("Frappe, Paladin", lambda r: carte("frappe", r, C.art("frappe", "paladin", r))),
              ("Défense, Mage", lambda r: carte("defense", r, C.art("defense", "mage", r))),
              ("Pour comparer : les cadres des maquettes du 17/12", lambda r: M.carte("strike_basic", r, image=C.art("frappe", "paladin", r)))]
    for r in range(5):
        M.leg(d, 70 + r * 490 + 200, 140, f"{M.NOMS[r]} · {CADRES[r]['nom']}", True, (255, 255, 255), 21)
    for k, (nom, rendu) in enumerate(lignes):
        y = 175 + k * 430
        d.text((50, y), nom, font=M.font("segoeuib.ttf", 22), fill=(255, 200, 70))
        for r in range(5):
            im = rendu(r)
            e = 1.5 if k < 2 else 1.5 * (C.CW + 2 * C.MARGE) / (im.width / U)
            coller(pl, reduire(im, e), 70 + r * 490, y + 35)
            coller(pl, reduire(im, 0.95 * e / 1.5), 70 + r * 490 + 268, y + 150)
    y = 175 + 3 * 430
    d.text((50, y), "Une main au repos en 1080p (× 0,95), rare : trois cartes dessinées, deux sans dessin (Q4 B)", font=M.font("segoeuib.ttf", 22), fill=(255, 200, 70))
    main = [carte("frappe", 2, C.art("frappe", "paladin", 2)), carte("frappe_lourde", 0, None, vide=True),
            carte("defense", 2, C.art("defense", "paladin", 2)), carte("attaque_rapide", 0, None, vide=True),
            carte("concentration", 2, C.art("concentration", None, 2))]
    for i, im in enumerate(main):
        coller(pl, reduire(im, 0.95), 60 + i * 165, y + 45)
    main_auj = [C.actuelle(C.CARTES[c], 2) for c in ("frappe", "frappe_lourde", "defense", "attaque_rapide", "concentration")]
    d.text((1300, y + 45), "Aujourd'hui", font=M.font("segoeuib.ttf", 20), fill=GRIS)
    for i, im in enumerate(main_auj):
        coller(pl, reduire(im, 0.95), 1300 + i * 165, y + 80)
    M.leg(d, 1250, 1840, "Chaque carte : en grand (× 1,5), puis au repos en 1080p (× 0,95). Les textes sont en Segoe UI, comme les autres maquettes : une approximation.", False, GRIS, 20)
    return pl


def planche_runes():
    pl, d = M.planche(2500, 1900, "Les runes et les coûts · une proposition",
                      "Une pierre gravée de 16 × 16 : la même pierre pour les seize, le signe dans la couleur de la rune, souvent repris de l'icône d'effet. Aujourd'hui l'emoji à gauche, la proposition à droite.")
    emo = ImageFont.truetype("C:/Windows/Fonts/seguiemj.ttf", 109)
    for i, cle in enumerate(RUNES):
        nom, emoji, couleur, *_ = RUNES[cle]
        col, rang = i % 8, i // 8
        x, y = 50 + col * 303, 140 + rang * 300
        d.rounded_rectangle([x, y, x + 288, y + 285], 14, fill=(30, 30, 38))
        d.text((x + 144, y + 22), nom, font=M.font("segoeuib.ttf", 21), fill=(255, 255, 255), anchor="mm")
        lettre = Image.new("RGBA", (130, 130), (0, 0, 0, 0))
        ImageDraw.Draw(lettre).text((65, 65), emoji.replace("\ufe0f", ""), font=emo, embedded_color=True, anchor="mm")
        lettre = lettre.resize((72, 72), Image.LANCZOS)
        pl.paste(lettre, (x + 30, y + 70), lettre)
        ic = icone(cle)
        grand = ic.resize((96, 96), Image.NEAREST)
        pl.paste(grand, (x + 160, y + 58), grand)
        # a la taille d'une prise sur la carte, main levee en 1080p (12 unites, x 1,188), puis a x 2, pour la forge
        petit = ic.resize((14, 14), Image.LANCZOS)
        pl.paste(petit, (x + 168, y + 205), petit)
        double = ic.resize((32, 32), Image.NEAREST)
        pl.paste(double, (x + 200, y + 196), double)
        lettre_p = lettre.resize((10, 10), Image.LANCZOS)
        pl.paste(lettre_p, (x + 61, y + 207), lettre_p)
        d.text((x + 144, y + 256), "sur la carte, puis × 2", font=M.font("segoeui.ttf", 15), fill=(120, 120, 135), anchor="mm")
    y = 760
    d.text((50, y), "Les coûts : le mana rond, les PV en goutte, l'Armure en bouclier, cerclés de la matière du cadre", font=M.font("segoeuib.ttf", 22), fill=(255, 200, 70))
    for r in range(5):
        im = cadre(r, "attack", couts=["pv", "armure"]).crop((0, 0, 26, 48))
        im = im.resize((im.width * 8, im.height * 8), Image.NEAREST)
        dd = ImageDraw.Draw(im)
        for k, (res, n) in enumerate((("mana", 1), ("pv", 2), ("armure", 1))):
            dd.text((8 * 8.5, 8 * (8.5 + 13 * k)), str(n), font=M.font("segoeuib.ttf", 44), fill=CHIFFRE[res], anchor="mm")
        pl.paste(im, (90 + r * 250, y + 50), im)
        M.leg(d, 90 + r * 250 + 88, y + 450, M.NOMS[r], False, GRIS, 19)
    d.text((1380, y + 50), "Aujourd'hui", font=M.font("segoeuib.ttf", 20), fill=GRIS)
    auj = C.actuelle(PIRE_AUJ, 4).crop((0, 0, 52 * U, 96 * U))
    pl.paste(auj, (1380, y + 90), auj)
    y = 1270
    d.text((50, y), "Le pire cas : neuf runes, Usage unique, trois coûts, deux effets dont un qui dure", font=M.font("segoeuib.ttf", 22), fill=(255, 200, 70))
    for k, r in enumerate((2, 4)):
        im = carte("pire", r, C.art("frappe", "paladin", r))
        coller(pl, reduire(im, 1.5), 60 + k * 620, y + 40)
        coller(pl, reduire(im, 1.188), 60 + k * 620 + 290, y + 110)
    auj = C.actuelle(PIRE_AUJ, 4)
    d.text((1330, y + 40), "Aujourd'hui", font=M.font("segoeuib.ttf", 20), fill=GRIS)
    coller(pl, reduire(auj, 1.5), 1330, y + 70)
    coller(pl, reduire(auj, 1.188), 1330 + 290, y + 140)
    M.leg(d, 1250, 1865, "Les runes sont dessinées en 16 × 16 ; sur la carte, le moteur les réduit à 12 unités pour que neuf tiennent sur une rangée.", False, GRIS, 20)
    return pl


def exporter():
    """Les images une a une, pour la page HTML : icones et runes a leur taille de dessin, cartes et couts en rendu."""
    for dossier, cles in (("icones", ICONES), ("runes", RUNES)):
        os.makedirs(os.path.join(HERE, "sprites", dossier), exist_ok=True)
        for cle in cles:
            icone(cle).save(os.path.join(HERE, "sprites", dossier, cle.replace(":", "_") + ".png"))
    os.makedirs(os.path.join(HERE, "sprites", "cartes"), exist_ok=True)
    for cle, classe, nom in (("frappe", "paladin", "frappe_paladin"), ("defense", "mage", "defense_mage")):
        for r in range(5):
            carte(cle, r, C.art(cle, classe, r)).save(os.path.join(HERE, "sprites", "cartes", f"{nom}_{r}.png"))
    for r in (2, 4):
        carte("pire", r, C.art("frappe", "paladin", r)).save(os.path.join(HERE, "sprites", "cartes", f"pire_cas_{r}.png"))
    for r in range(5):
        im = carte("pire", r, C.art("frappe", "paladin", r)).crop((0, 0, 26 * FP * U, 48 * FP * U))
        im.save(os.path.join(HERE, "sprites", "cartes", f"couts_{r}.png"))


if __name__ == "__main__":
    planche_icones().save(os.path.join(HERE, "icones.png"))
    planche_cadres().save(os.path.join(HERE, "cadres.png"))
    planche_runes().save(os.path.join(HERE, "runes.png"))
    exporter()
