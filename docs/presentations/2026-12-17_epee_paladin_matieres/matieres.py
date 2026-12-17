"""L'epee du Paladin dont la matiere monte avec la rarete : bois, fer brut, acier, argent et or, lame sacree.

    python matieres.py

Les pieces sont celles de la maquette validee, ../2026-12-17_epee_paladin_resolutions/epee.py. L'epique et la legendaire
ont leurs propres mesures : une garde plus courte et une lame plus grande. Une matiere donne les teintes de chaque piece (de l'ombre a la lumiere) et, au besoin, une usure ou un ornement.
"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_resolutions"))

import epee as E

NOMS = {8: "Commune", 16: "Peu commune", 32: "Rare", 64: "Épique", 96: "Légendaire"}
TITRES = {8: "Bois", 16: "Fer brut, rouillé", 32: "Acier", 64: "Argent et or", 96: "Lame sacrée"}

# --- les metaux, de l'ombre a la lumiere --------------------------------------------------

ACIER = [(40, 44, 60), (68, 76, 98), (100, 110, 134), (136, 147, 170), (172, 182, 202), (206, 214, 228), (242, 246, 252)]
ARGENT = [(40, 54, 98), (74, 100, 152), (116, 148, 198), (160, 192, 228), (198, 222, 244), (228, 242, 252), (255, 255, 255)]
OR = [(74, 36, 18), (126, 70, 22), (180, 112, 30), (222, 158, 46), (246, 200, 80), (255, 230, 140), (255, 251, 216)]
SACRE = [(132, 78, 44), (196, 138, 70), (236, 192, 108), (253, 226, 150), (255, 241, 190), (255, 250, 226), (255, 255, 255)]
RUBIS = [(92, 8, 34), (148, 16, 46), (206, 30, 56), (246, 72, 74), (255, 204, 190)]
CUIR_ROUGE = [(48, 14, 24), (88, 24, 34), (126, 36, 42), (164, 58, 56)]
CUIR_BLANC = [(96, 70, 66), (168, 140, 124), (214, 194, 172), (244, 232, 212)]

# --- 8 et 16 : poses a la main ------------------------------------------------------------

BOIS = {
    "pal": {"w": (206, 152, 88), "v": (178, 122, 66), "g": (132, 84, 46), "f": (112, 68, 38), "s": (170, 114, 62), "d": (104, 64, 38),
            "r": (178, 62, 48), "b": (74, 46, 32), "p": (146, 94, 52)},
    "Lame": [".......w", "......wg", ".....vg.", "....wf..", "...wg...", "........", "........", "........"],
    "Garde": ["........", "........", "........", "s.......", ".s......", "........", "...d....", "....d..."],
    "Gemme": ["........", "........", "........", "........", "........", "..r.....", "........", "........"],
    "Poignée": ["........", "........", "........", "........", "........", "........", ".b......", "........"],
    "Pommeau": ["........", "........", "........", "........", "........", "........", "........", "p......."],
}
FER = [  # la forme du 16 x 16 valide ; o et O : la rouille, deux breches sur les tranchants
    ".............kkk",
    "............kwgk",
    "...........kwghk",
    "..........kwgok.",
    ".........kwgOk..",
    "........kogk....",
    "..kk...kwghk....",
    ".kwsk.kwghk.....",
    ".kssOkwgok......",
    "..kksrrhk.......",
    "....krRdk.......",
    "...kbkdOdk......",
    "..kbBk.kddk.....",
    ".kdBk...kkk.....",
    ".kshk...........",
    "..kk............",
]
PAL_FER = {"k": (24, 20, 28), "w": (168, 168, 170), "g": (122, 122, 128), "h": (84, 84, 94), "s": (134, 132, 136), "d": (88, 86, 94),
           "o": (176, 98, 52), "O": (124, 62, 38), "r": (158, 46, 44), "R": (112, 28, 36), "b": (116, 82, 58), "B": (80, 54, 40)}


# --- 32, 64 et 96 : les pieces de epee.py, teintes par la matiere -------------------------

MATIERES = {
    32: dict(lame=ACIER, garde=ACIER, pommeau=ACIER, virole=ACIER, gemme=E.ROUGE, cuir=E.CUIR),
    64: dict(lame=ARGENT, garde=ARGENT, boules=OR, pommeau=OR, virole=OR, gemme=RUBIS, cuir=CUIR_ROUGE),
    96: dict(lame=SACRE, garde=OR, pommeau=OR, virole=OR, gemme=RUBIS, cuir=CUIR_BLANC),
}
MESURES = {
    32: E.MESURES[32],
    64: dict(pommeau=(10, 4.3, 1.5), poignee=(15, 34, 3), virole=20, garde=(33, 38, 18), boule=(21, 2.6), gemme=(36, 7.0, 5.4), lame=(36, 103, 123, 7), gouttiere=(47, 99, 1)),
    96: dict(pommeau=(14, 6.4, 2.3), poignee=(22, 52, 5), virole=29, garde=(50, 57, 28), boule=(33, 3.9), gemme=(54, 10.0, 8.0), lame=(55, 154, 187, 11), gouttiere=(74, 152, 3)),
}
PIECES = {"Poignée": (E.poignee, "virole"), "Pommeau": (E.pommeau, "pommeau"), "Lame": (E.lame, "lame"), "Garde": (E.garde, "garde"), "Gemme": (E.gemme, "garde")}


def piece(nom, n, metal=None):
    """La piece de epee.py, avec les teintes de la matiere de cette taille."""
    m = MATIERES[n]
    f, cle = PIECES[nom]
    avant = E.ACIER, E.ROUGE, E.CUIR
    E.ACIER, E.ROUGE, E.CUIR = metal or m[cle], m["gemme"], m["cuir"]
    try:
        return f(n, MESURES[n])
    finally:
        E.ACIER, E.ROUGE, E.CUIR = avant


def repere(im):
    """(x, y, s, t) de chaque pixel plein, hors du contour."""
    n = im.width
    for y in range(n):
        for x in range(n):
            p = im.getpixel((x, y))
            if p[3] and p[:3] != E.ENCRE:
                yy = n - 1 - y
                yield x, y, x + yy, x - yy


def orner(nom, n, im):
    """Les ornements de l'epique et de la legendaire, poses dans la forme de la piece."""
    m = MESURES[n]
    cs = (m["garde"][0] + m["garde"][1]) / 2
    if n == 64 and nom == "Garde":  # les boules en or
        dore = piece("Garde", n, OR)
        for x, y, s, t in repere(im):
            if abs(t) > m["garde"][2] - 4:
                im.putpixel((x, y), dore.getpixel((x, y)))
    if n == 64 and nom == "Lame":  # un filet d'or incruste dans la gouttiere
        for x, y, s, t in repere(im):
            if m["gouttiere"][0] <= s <= m["gouttiere"][1] and abs(t) <= 1:
                im.putpixel((x, y), OR[2 if t < 0 else 5 if t == 0 else 3] + (255,))
    if n == 96 and nom == "Lame":  # la gouttiere en or, ses croix de lumiere, un talon d'or
        g0, g1, gw = m["gouttiere"]
        for x, y, s, t in repere(im):
            if g0 + abs(t) <= s <= g1 - abs(t) and abs(t) <= gw:
                c = 0 if t == -gw else 5 if t == gw else 2
                if any(abs(s - centre) == abs(t) <= 2 for centre in range(g0 + 10, g1 - 4, 12)):
                    c = 6
                im.putpixel((x, y), OR[c] + (255,))
            elif s <= m["lame"][0] + 14:
                im.putpixel((x, y), OR[4 if t < -4 else 3 if t < 3 else 2] + (255,))
                if s >= m["lame"][0] + 13:
                    im.putpixel((x, y), OR[6 if s % 2 == 0 else 1] + (255,))
    if n == 96 and nom == "Garde":  # deux rubis sertis sur chaque quillon
        for x, y, s, t in repere(im):
            for k in (14, 20):
                d = abs(s - round(cs)) + abs(abs(t) - k)
                if d <= 2:
                    im.putpixel((x, y), (RUBIS[4] if y < n - 1 - (round(cs) + (k if t < 0 else -k)) // 2 else RUBIS[2]) + (255,))
    return im


def gemme(n):
    """La gemme taillee de l'epique et de la legendaire ; la legendaire la porte dans une monture d'or."""
    c, bord = MESURES[n]["gemme"][0] // 2, (6, 8) if n == 96 else (3, 5)

    def ton(s, t, x, y):
        dx, dy = x - c, y - c
        a, b = abs(dx), abs(dy)
        if max(a, b) > bord[0] or a + b > bord[1]:
            return None
        if max(a, b) <= 3 and a + b <= 5:
            if max(a, b) <= 1:
                return RUBIS[4] if dx <= 0 and dy == 1 else RUBIS[3]
            return RUBIS[3] if dy > 0 and dy >= a else RUBIS[2] if dx < 0 and a >= b else RUBIS[0] if dy < 0 and b >= a else RUBIS[1]
        if max(a, b) <= 4 and a + b <= 6:
            return OR[0]
        return OR[6] if dy - dx > 7 else OR[5] if dy - dx > 2 else OR[3] if dy - dx > -4 else OR[2]

    return E.Piece(n).peindre(ton).contour()


def calques(n):
    if n == 8:
        return [(nom, E.grille(BOIS[nom], BOIS["pal"])) for nom in E.CALQUES]
    if n == 16:
        return [("Épée", E.grille(FER, PAL_FER))]
    return [(nom, gemme(n) if n > 32 and nom == "Gemme" else orner(nom, n, piece(nom, n))) for nom in E.CALQUES]


if __name__ == "__main__":
    E.calques = calques  # epee(), planche() et aseprites() assemblent ces calques-ci
    E.HERE = HERE
    for n in E.TAILLES:
        im = E.epee(n)
        im.save(os.path.join(HERE, f"epee_{n}.png"))
        print(n, TITRES[n], im.getchannel("A").getbbox(), len([c for c in im.getcolors(99999) if c[1][3]]), "couleurs")
    E.planche("L'épée du Paladin : la matière monte avec la rareté", [f"{NOMS[n]} · {TITRES[n]}" for n in E.TAILLES]).save(os.path.join(HERE, "planche.png"))
    E.aseprites()
