"""Les sept dessins des cartes qui ne changeront plus : Frappe et Defense par classe, Concentration.

Les armes sont celles des sprites de combat et des animations de la Frappe (maquettes du 04/12/2026).
Chaque carte : un motif (32 x 32, et guide des paliers peints), un 8 x 8 et un 16 x 16 poses a la main.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-16_echelle_pixel_cartes"))

import paliers  # pose aussi art_src/tools dans le chemin

from motifs import CONC, K, Motif, arrow_arc, band, bez, circle, ellipse, flame, mirror, rot

VIOLET = {"v": (112, 48, 214), "p": (176, 116, 255), "q": (238, 220, 255)}


def pose(pts, ang, cx, cy, s=1.0):
    """Une forme dessinee debout autour de (0, 0), tournee, agrandie et placee."""
    return [(cx + x * s, cy + y * s) for x, y in rot(pts, ang, 0, 0)]


def rect(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def miroir(demi, echange=None):
    """Un 16 x 16 symetrique ecrit par sa moitie gauche ; echange : les lettres de la moitie dans l'ombre."""
    t = str.maketrans(echange or {})
    return [r + r[::-1].translate(t) for r in demi]


def arc_protection():
    """L'arc de lumiere commun aux trois Defenses."""
    return ellipse(0.5, 0.62, 0.6, 0.58, 205, 335, 40) + ellipse(0.5, 0.67, 0.53, 0.53, 335, 205, 40)


# --- Frappe -----------------------------------------------------------------------


def croissant(cx, cy, r, a0, a1, ep):
    o, i = [], []
    for k in range(41):
        t = k / 40
        th = math.radians(a0 + (a1 - a0) * t)
        e = ep * math.sin(math.pi * min(1, 0.12 + 0.88 * t)) ** 1.2
        o.append((cx + r * math.cos(th), cy + r * math.sin(th)))
        i.append((cx + (r - e) * math.cos(th), cy + (r - e) * math.sin(th)))
    return o + i[::-1]


_e = lambda pts: pose(pts, 45, 0.36, 0.64, 1.0)
EPEE = Motif(
    "strike_paladin",
    [
        ("fx", croissant(0.2, 0.82, 0.8, -40, 16, 0.12)),
        ("light", _e([(-0.056, 0), (-0.056, -0.57), (0, -0.67), (0, 0)])),
        ("dark", _e([(0, 0), (0, -0.67), (0.056, -0.57), (0.056, 0)])),
        ("second", _e(rect(-0.028, 0.05, 0.028, 0.21))),
        ("accent", _e(rect(-0.17, 0, 0.17, 0.052))),
        ("accent", _e(circle(-0.18, 0.026, 0.037, 20))),
        ("accent", _e(circle(0.18, 0.026, 0.037, 20))),
        ("accent", _e(circle(0, 0.245, 0.05, 24))),
        ("point", _e([(0, -0.03), (0.05, 0.026), (0, 0.082), (-0.05, 0.026)])),
        ("point", _e(circle(0, 0.245, 0.024, 16))),
    ],
    {"fx": (255, 220, 120), "light": (232, 237, 248), "dark": (140, 152, 184), "accent": (198, 205, 222), "second": (112, 70, 44), "point": (196, 44, 48)},
    [
        "................kkk.",
        "...............kwwk.",
        "..............kwwgk.",
        ".............kwwgk..",
        "............kwwgk...",
        "...........kwwgk..c.",
        "......k...kwwgk....c",
        ".....ksk.kwwgk.....c",
        ".....ksskwwgk......c",
        "......kssrgk.......c",
        ".......krrk.......c.",
        "......kbkssk.....c..",
        ".....kbk.kssk..cc...",
        "....krk...kk........",
        "....kk..............",
        "....................",
    ],
    {"k": K, "w": (240, 244, 250), "g": (130, 150, 180), "s": (198, 206, 224), "r": (206, 48, 52), "b": (130, 76, 40), "c": (255, 220, 120)},
    flare=(0.83, 0.17),
)


def hache(ang, cx, cy, s, retournee=False):
    m = (lambda pts: [(-x, y) for x, y in pts]) if retournee else (lambda pts: pts)
    pl = lambda pts: pose(m(pts), ang, cx, cy, s)
    tranchant = bez((0.23, -0.5), (0.33, -0.28), (0.2, -0.07), 14)
    dedans = bez((0.19, -0.46), (0.27, -0.28), (0.165, -0.12), 14)
    return [
        ("second", pl(rect(-0.03, -0.47, 0.03, 0.5))),
        ("accent", pl(rect(-0.036, 0.48, 0.036, 0.54))),
        ("dark", pl([(0.04, -0.42)] + tranchant + [(0.11, -0.2), (0.04, -0.25)])),
        ("light", pl(tranchant + dedans[::-1])),
        ("dark", pl(rect(-0.1, -0.4, 0.055, -0.27))),
        ("point", pl(circle(-0.005, -0.335, 0.018, 10))),
    ]


HACHES = Motif(
    "strike_berserker",
    [("fx", croissant(0.62, 0.46, 0.6, -18, 62, 0.1)), ("fx", mirror(croissant(0.62, 0.46, 0.6, -18, 62, 0.1)))]
    + hache(-45, 0.5, 0.55, 1.12, True) + hache(45, 0.5, 0.55, 1.12),
    {"fx": (226, 48, 44), "second": (128, 78, 46), "accent": (90, 94, 108), "dark": (94, 100, 116), "light": (226, 230, 238), "point": (186, 190, 202)},
    miroir([
        "...kkk....",
        "..kgbk....",
        "kkwggbk...",
        "kwwgggbk..",
        "kwwgggkbk.",
        ".kwwwgkkbk",
        "..kwwwk.kb",
        "...kkk..kb",
        "c......kbk",
        ".c....kbk.",
        ".c...kbk..",
        "..c.kbk...",
        "...kbk....",
        "..kbk.....",
        ".kgk......",
        "..k.......",
    ]),
    {"k": K, "w": (232, 236, 244), "g": (104, 110, 128), "b": (142, 84, 46), "c": (226, 48, 44)},
    flare=(0.82, 0.2),
)

_b = lambda pts: pose(pts, 42, 0.3, 0.72, 1.0)
BATON = Motif(
    "strike_mage",
    [
        ("fx", band((0.72, 0.34), (1.02, 0.28), (1.0, 0.66), 0.02, 0.09)),
        ("fx", flame(0.61, 0.35, 0.13, 90, 1.5, 7.0, 0.0)),
        ("light", flame(0.61, 0.36, 0.09, 90, 1.3, 5.0, 0.0)),
        ("point", circle(0.61, 0.365, 0.05, 24)),
        ("second", _b([(-0.026, 0.4), (-0.034, 0.2), (-0.018, 0.02), (-0.034, -0.16), (-0.026, -0.34), (0.03, -0.34), (0.022, -0.16), (0.036, 0.02), (0.02, 0.2), (0.028, 0.4)])),
        ("second", _b([(0.02, -0.06), (0.1, -0.15), (0.115, -0.13), (0.03, -0.01)])),
        ("second", _b([(-0.02, -0.3), (-0.12, -0.4), (-0.11, -0.52), (-0.075, -0.42), (0, -0.35)])),
        ("second", _b([(0.02, -0.3), (0.12, -0.4), (0.11, -0.52), (0.075, -0.42), (0, -0.35)])),
        ("light", circle(1.0, 0.7, 0.085, 28)),
        ("point", circle(1.0, 0.7, 0.045, 20)),
    ],
    {"fx": (124, 58, 226), "light": (178, 118, 255), "point": (246, 234, 255), "second": (92, 62, 52)},
    [
        ".............v......",
        "...........v.vv.....",
        "...........vvpv.....",
        "..........vvppvv....",
        "..........vppqpv....",
        "........k.vpqqpv.k..",
        ".......kbkvpqqvvkbk.",
        ".......kbbkvvvkkbbk.",
        "........kbbbbbbbbk..",
        ".........kbbbkkkk.v.",
        "........kbbk.......v",
        ".......kbbk.....vvv.",
        "......kbbk.....vpqpv",
        ".....kbbk......vqqpv",
        "....kbbk.......vpppv",
        "....kkk.........vvv.",
    ],
    dict(VIOLET, k=K, b=(122, 84, 66)),
    flare=(0.61, 0.36),
    hatch=("second",),
)

# --- Defense ----------------------------------------------------------------------


def _ecu(s):
    """L'ecu en amande : le haut arrondi, une longue pointe."""
    d = bez((0.5, 0.1), (0.7, 0.09), (0.755, 0.23), 12) + bez((0.755, 0.23), (0.79, 0.58), (0.5, 0.96), 18)[1:]
    return [(0.5 + (x - 0.5) * s, 0.48 + (y - 0.48) * s) for x, y in d]


ECU = Motif(
    "defend_paladin",
    [
        ("fx", arc_protection()),
        ("accent", _ecu(1.0) + mirror(_ecu(1.0))[::-1][1:-1]),
        ("light", mirror(_ecu(0.86))),
        ("dark", _ecu(0.86)),
        ("point", [(0.455, 0.165), (0.545, 0.165), (0.545, 0.82), (0.5, 0.88), (0.455, 0.82)]),
        ("point", rect(0.31, 0.33, 0.69, 0.42)),
    ],
    {"fx": (255, 224, 130), "accent": (150, 160, 184), "light": (244, 242, 232), "dark": (204, 202, 198), "point": (178, 36, 44)},
    miroir([
        "......kkkk",
        "....kkssss",
        "...ksswwwr",
        "...kswwwwr",
        "...ksrrrrr",
        "...ksrrrrr",
        "...kswwwwr",
        "...kswwwwr",
        "...kswwwwr",
        "...ksswwwr",
        "....kswwwr",
        "....ksswwr",
        ".....kswwr",
        ".....ksswr",
        "......kssr",
        ".......kkk",
    ], {"w": "d", "s": "g"}),
    {"k": K, "s": (196, 204, 222), "g": (136, 146, 172), "w": (244, 242, 232), "d": (206, 204, 200), "r": (190, 40, 46)},
    flare=(0.3, 0.2),
)

_corne = bez((0.68, 0.44), (0.9, 0.46), (0.97, 0.06), 16) + bez((0.97, 0.06), (0.84, 0.28), (0.66, 0.29), 14)[1:]
_dome = [(0.5, 0.17)] + bez((0.5, 0.17), (0.7, 0.18), (0.72, 0.47), 14)[1:] + [(0.5, 0.47)]
_joue = [(0.72, 0.5), (0.73, 0.72), (0.66, 0.9), (0.59, 0.86), (0.6, 0.66), (0.55, 0.585), (0.55, 0.5)]
CASQUE = Motif(
    "defend_berserker",
    [
        ("fx", arc_protection()),
        ("accent", _corne),
        ("accent", mirror(_corne)),
        ("sym", [(0.3, 0.5), (0.7, 0.5), (0.68, 0.84), (0.32, 0.84)]),
        ("light", mirror(_dome)),
        ("dark", _dome),
        ("light", mirror(_joue)),
        ("dark", _joue),
        ("second", rect(0.265, 0.44, 0.735, 0.525)),
        ("second", rect(0.47, 0.17, 0.53, 0.47)),
        ("light", [(0.462, 0.5), (0.538, 0.5), (0.53, 0.75), (0.5, 0.79), (0.47, 0.75)]),
        ("point", [(0.37, 0.6), (0.44, 0.63), (0.43, 0.665), (0.375, 0.645)]),
        ("point", mirror([(0.37, 0.6), (0.44, 0.63), (0.43, 0.665), (0.375, 0.645)])),
    ],
    {"fx": (226, 48, 44), "accent": (230, 212, 172), "sym": (24, 16, 26), "light": (176, 184, 202), "dark": (104, 112, 136), "second": (150, 88, 48), "point": (255, 74, 48)},
    miroir([
        "kk........",
        "khk.......",
        "khhk..kkkk",
        "khhhkkwsss",
        ".khhhkwsss",
        "..khhkssss",
        "...kkkssss",
        "....kbbbbb",
        "....kbbbbb",
        "....kskkks",
        "....kskrks",
        "....kskkks",
        "....ksskks",
        "....ksskkk",
        ".....kssk.",
        "......kk..",
    ], {"s": "g", "w": "s"}),
    {"k": K, "h": (236, 220, 180), "w": (230, 236, 246), "s": (168, 178, 200), "g": (112, 122, 148), "b": (158, 92, 48), "r": (255, 74, 48)},
    flare=(0.38, 0.28),
)


def anneau(r0, r1, n=64):
    return ellipse(0.5, 0.53, r0, r0, 0, 360, n) + ellipse(0.5, 0.53, r1, r1, 360, 0, n)


def _losange(r, e=0.06):
    p = [(0.5, 0.53 - r), (0.5 + r, 0.53), (0.5, 0.53 + r), (0.5 - r, 0.53), (0.5, 0.53 - r)]
    q = [(0.5, 0.53 - r + e), (0.5 - r + e, 0.53), (0.5, 0.53 + r - e), (0.5 + r - e, 0.53), (0.5, 0.53 - r + e)]
    return p + q


SCEAU = Motif(
    "defend_mage",
    [
        ("fx", ellipse(0.5, 0.53, 0.47, 0.47, 0, 360, 64)[:-1]),
        ("dark", circle(0.5, 0.53, 0.43, 64)),
        ("light", anneau(0.43, 0.365)),
        ("light", _losange(0.34)),
        ("second", circle(0.5, 0.27, 0.03, 12)),
        ("second", circle(0.5, 0.79, 0.03, 12)),
        ("second", circle(0.24, 0.53, 0.03, 12)),
        ("second", circle(0.76, 0.53, 0.03, 12)),
        ("point", [(0.5, 0.42), (0.58, 0.53), (0.5, 0.64), (0.42, 0.53)]),
    ],
    {"fx": (124, 58, 226), "dark": (44, 22, 92), "light": (178, 128, 255), "second": (246, 234, 255), "point": (246, 234, 255)},
    miroir([
        "......vvvv",
        "....vvpppp",
        "...vppdddd",
        "..vppddddq",
        "..vpddddqd",
        ".vpddddqdd",
        ".vpdddqddp",
        ".vpddqddpq",
        ".vpddqddpq",
        ".vpdddqddp",
        ".vpddddqdd",
        "..vpddddqd",
        "..vppddddq",
        "...vppdddd",
        "....vvpppp",
        "......vvvv",
    ]),
    dict(VIOLET, d=(40, 20, 84)),
    flare=(0.5, 0.53),
    hatch=(),
)

CONCENTRATION = Motif("concentration", CONC.parts, CONC.colors, [r[1:] for r in CONC.sprite], CONC.spal, CONC.flare)

MOTIFS = {m.key: m for m in (EPEE, HACHES, BATON, ECU, CASQUE, SCEAU, CONCENTRATION)}

GRIFFONNAGE = {
    "strike_paladin": ["........bb", ".......blb", "......blb.", ".r...blb.l", "..r.blb..l", "...rlb..l.", "..b.r.....", ".r...r...."],
    "strike_berserker": [".bb....bb.", "blr....rlb", "bllr..rllb", "bb..rr..bb", "....rr....", "...r..r...", "..r....r..", ".r......r."],
    "strike_mage": ["......r...", ".....rr...", "....rrlr..", "....rllr..", "....brr..r", "...b....r.", "..b.......", ".b........"],
    "defend_paladin": ["..bbbbbb..", ".b..rr..b.", ".brrrrrrb.", ".b..rr..b.", ".b..rr..b.", "..b.rr.b..", "...brrb...", "....bb...."],
    "defend_berserker": ["b........b", "bb.bbbb.bb", ".bbllllbb.", "..bllllb..", "..bbbbbb..", "..br..rb..", "..b.bb.b..", "..bb..bb.."],
    "defend_mage": ["...bbbb...", "..b.rr.b..", ".b.r..r.b.", ".br.ll.rb.", ".br.ll.rb.", ".b.r..r.b.", "..b.rr.b..", "...bbbb..."],
    "concentration": ["..bbbbb...", "..b...bbbb", "..b.r.b..b", "..b...br.b", "..b...b..b", "..bbbbb..b", ".l...bbbbb", "l.l.l....."],
}

paliers.MOTIFS = MOTIFS
paliers.GRIFFONNAGE = GRIFFONNAGE
