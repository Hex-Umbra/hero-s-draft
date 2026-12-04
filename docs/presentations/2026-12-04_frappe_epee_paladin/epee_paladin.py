"""L'epee du paladin de la maquette de la Frappe (2026-12-04), en pixel art, a la grille des sprites (1 px en 1080p).

    python epee_paladin.py

Ecrit sprites/epee_paladin.png (pointe en haut, garde au tiers bas) et epee_paladin_x4.png, un apercu agrandi.
Les teintes reprennent celles du paladin : l'acier de son armure et de son epee, le rouge sombre de sa croix.
La lumiere vient d'en haut a gauche. C'est une maquette, pas un asset du jeu.
"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))

OUT = (24, 22, 30)
STEEL = [(58, 58, 68), (104, 104, 116), (156, 156, 168), (204, 204, 214), (244, 244, 248)]
RED = [(74, 26, 28), (112, 42, 42), (158, 66, 62)]
LEATHER = [(44, 30, 24), (70, 50, 38), (102, 76, 58)]

W, H = 60, 206
CX = 30
TIP, BLADE_END, GUARD_END, GRIP_END = 20, 150, 160, 190


def put(img, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        img.putpixel((x, y), c + (255,))


def blade(img):
    for y in range(0, BLADE_END):
        hw = round(6 * y / TIP) if y < TIP else 6
        if y >= BLADE_END - 6:
            hw = 5
        for dx in range(-hw, hw + 1):
            x = CX + dx
            if abs(dx) == hw:
                c = OUT
            elif dx == -hw + 1:
                c = STEEL[4]
            elif dx < -1:
                c = STEEL[3]
            elif dx in (-1, 0) and TIP + 6 <= y < BLADE_END - 14:
                c = STEEL[1] if dx == 0 else STEEL[2]
            elif dx == hw - 1:
                c = STEEL[1]
            else:
                c = STEEL[2]
            put(img, x, y, c)
        if y < TIP:  # la pointe : l'arete de droite assombrie, un reflet sur la gauche
            put(img, CX, y, STEEL[3] if y > 2 else STEEL[4])


def guard(img):
    y0, y1 = BLADE_END, GUARD_END
    for y in range(y0, y1):
        dy = y - y0
        span = 22 if dy in (0, y1 - y0 - 1) else 23
        for dx in range(-span, span + 1):
            edge = abs(dx) == span or dy in (0, y1 - y0 - 1)
            c = OUT if edge else (STEEL[4] if dy == 1 else STEEL[3] if dy < 4 else STEEL[2] if dy < 7 else STEEL[1])
            put(img, CX + dx, y, c)
    for side in (-1, 1):  # les quillons finissent en boules
        cx, cy = CX + side * 25, (y0 + y1) // 2
        for y in range(cy - 4, cy + 5):
            for x in range(cx - 4, cx + 5):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if d <= 17:
                    c = OUT if d > 10 else STEEL[4] if (x - cx) + (y - cy) <= -3 else STEEL[2] if d > 4 else STEEL[3]
                    put(img, x, y, c)
    for y in range(y0 - 3, y1 + 3):  # la gemme : un losange rouge, la croix du paladin
        for x in range(CX - 6, CX + 7):
            d = abs(x - CX) + abs(y - (y0 + y1) // 2)
            if d <= 7:
                c = OUT if d == 7 else RED[2] if (x - CX) + (y - (y0 + y1) // 2) <= -3 else RED[1] if d < 5 else RED[0]
                put(img, x, y, c)
    put(img, CX - 2, (y0 + y1) // 2 - 2, (236, 170, 160))


def grip(img):
    for y in range(GUARD_END, GRIP_END):
        for dx in range(-4, 5):
            if abs(dx) == 4:
                c = OUT
            else:
                wrap = (y - GUARD_END + dx + 8) % 5 == 0
                c = LEATHER[0] if wrap else (LEATHER[2] if dx <= -2 else LEATHER[1])
            put(img, CX + dx, y, c)


def pommel(img):
    cx, cy = CX, GRIP_END + 7
    for y in range(cy - 8, cy + 9):
        for x in range(cx - 8, cx + 9):
            d = (x - cx) ** 2 + (y - cy) ** 2
            if d <= 50:
                if d > 36:
                    c = OUT
                elif d <= 6:
                    c = RED[2] if (x - cx) + (y - cy) < 0 else RED[1]
                elif d <= 10:
                    c = RED[0]
                else:
                    c = STEEL[4] if (x - cx) + (y - cy) <= -6 else STEEL[3] if (x - cx) + (y - cy) <= 0 else STEEL[1]
                put(img, x, y, c)


def main():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    blade(img)
    grip(img)
    guard(img)
    pommel(img)
    os.makedirs(os.path.join(HERE, "sprites"), exist_ok=True)
    img.save(os.path.join(HERE, "sprites", "epee_paladin.png"))
    big = img.resize((W * 4, H * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (52, 60, 52, 255))
    bg.alpha_composite(big)
    bg.save(os.path.join(HERE, "epee_paladin_x4.png"))


main()
