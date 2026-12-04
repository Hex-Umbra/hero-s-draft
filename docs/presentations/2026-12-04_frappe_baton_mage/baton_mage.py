"""Le baton du mage de la maquette de la Frappe (2026-12-04), en pixel art, a la grille des sprites.

    python baton_mage.py

Ecrit sprites/baton_mage.png (la flamme en haut) et baton_mage_x4.png, un apercu agrandi. Il reprend le baton que le
mage tient a la main gauche dans classes/mage/combat.png : un bois noueux et sombre, une branche qui s'en ecarte, une
fourche qui tient une flamme violette au coeur pale, des volutes au-dessus. Les teintes sont prelevees sur ce sprite.
La lumiere vient d'en haut a gauche. C'est une maquette, pas un asset du jeu.
"""
import math
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))

OUT = (20, 12, 13)
WOOD = [(27, 21, 25), (42, 22, 19), (56, 36, 33), (70, 52, 50), (139, 112, 117), (197, 141, 120)]
FLAME = [(58, 29, 88), (122, 31, 207), (150, 73, 219), (162, 104, 211), (203, 163, 233), (225, 196, 209)]

W, H = 48, 232
CX = 24
FORK, BOTTOM = 52, 226
FLAME_C = (CX, 30)      # le coeur de la flamme
PIVOT = (CX, 196)       # la main : la page fait tourner le baton autour de ce point


def put(px, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        px[x, y] = c + (255,)


def shaft_x(y):
    """Le bois ondule un peu : un baton noueux, pas une hampe."""
    return CX + round(1.6 * math.sin(y * 0.09) + 0.8 * math.sin(y * 0.23 + 1))


def shaft(px):
    for y in range(FORK, BOTTOM):
        hw = 3 if y < BOTTOM - 6 else 2
        if (y - 90) % 47 < 5:  # les noeuds
            hw += 1
        x0 = shaft_x(y)
        for dx in range(-hw, hw + 1):
            c = WOOD[3] if dx == -hw + 1 else WOOD[2] if dx < 0 else WOOD[1] if dx < hw - 1 else WOOD[0]
            if dx == -hw + 1 and (y // 7) % 4 == 0:
                c = WOOD[4]  # le reflet sur l'ecorce, par endroits
            if dx == 0 and (y // 5) % 7 == 3:
                c = WOOD[0]  # une fente
            put(px, x0 + dx, y, c)
    for k in range(18):  # une branche coupee qui s'ecarte a droite
        y = 92 - k
        x = shaft_x(92) + 3 + k // 2
        for dx in range(0, 3 if k < 12 else 2):
            put(px, x + dx, y, WOOD[2] if dx == 0 else WOOD[1])
    put(px, shaft_x(140) - 1, 140, WOOD[5])
    put(px, shaft_x(64) - 1, 64, WOOD[5])


def fork(px):
    """Trois griffes de bois montent de la fourche et tiennent la flamme."""
    for side, reach in ((-1, 12), (1, 11)):
        for k in range(26):
            y = FORK - k
            x = CX + side * round(reach * math.sin(k / 25 * math.pi * 0.85))
            w = 2 if k < 18 else 1
            for dx in range(w):
                put(px, x + dx * (1 if side >= 0 else -1), y, WOOD[3] if dx == 0 else WOOD[1])
    for y in range(FORK - 3, FORK + 3):  # la ligature sous la fourche
        for dx in range(-4, 5):
            put(px, CX + dx, y, WOOD[4] if dx < -1 and y < FORK else WOOD[2])


def flame(px):
    fx, fy = FLAME_C
    for y in range(0, FORK):
        for x in range(W):
            dx, dy = x - fx, y - fy
            d = abs(dx) / 12 + (abs(dy) / 23 if dy < 0 else dy / 15)  # un losange etire vers le haut
            d += 0.08 * math.sin(y * 0.9 + x * 0.5)
            if d > 1:
                continue
            c = FLAME[5] if d < 0.28 else FLAME[4] if d < 0.48 else FLAME[3] if d < 0.66 else FLAME[2] if d < 0.84 else FLAME[1]
            if dx > 2 and c in (FLAME[3], FLAME[2]):
                c = FLAME[1]
            put(px, x, y, c)
    for path in (((fx - 3, 12), (fx - 6, 6), (fx - 4, 2), (fx - 6, 0)), ((fx + 2, 13), (fx + 4, 8), (fx + 2, 4), (fx + 5, 1)),
                 ((fx + 8, 28), (fx + 13, 24), (fx + 14, 19)), ((fx - 8, 34), (fx - 14, 31), (fx - 16, 27))):
        for (x0, y0), (x1, y1) in zip(path, path[1:]):  # les volutes, un pixel de large
            n = max(abs(x1 - x0), abs(y1 - y0))
            for i in range(n + 1):
                put(px, round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), FLAME[2])


def outline(img):
    src = img.copy().load()
    px = img.load()
    for y in range(H):
        for x in range(W):
            if src[x, y][3]:
                continue
            near = [src[x + dx, y + dy] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                    if 0 <= x + dx < W and 0 <= y + dy < H and src[x + dx, y + dy][3]]
            if near:  # la flamme se borde de violet sombre, le bois de noir
                px[x, y] = (FLAME[0] if any(p[:3] in FLAME for p in near) else OUT) + (255,)


def main():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    shaft(px)
    flame(px)
    fork(px)
    outline(img)
    os.makedirs(os.path.join(HERE, "sprites"), exist_ok=True)
    img.save(os.path.join(HERE, "sprites", "baton_mage.png"))
    big = img.resize((W * 4, H * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (52, 60, 52, 255))
    bg.alpha_composite(big)
    bg.save(os.path.join(HERE, "baton_mage_x4.png"))


main()
