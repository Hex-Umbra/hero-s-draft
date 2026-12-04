"""La hache a une main du berserker de la maquette de la Frappe (2026-12-04), en pixel art, a la grille des sprites.

    python hache_berserker.py

Ecrit sprites/hache_berserker.png (le manche en haut, le fer en haut, le tranchant a droite) et hache_berserker_x4.png,
un apercu agrandi. Elle reprend la hache que le berserker tient a la main droite dans classes/berserker/combat.png : un
manche de bois a la poignee bandee de cuir, un fer d'acier sombre a barbe, un tranchant clair, un talon au bout clair.
Les teintes sont prelevees sur ce sprite. La lumiere vient d'en haut a gauche. La hache de gauche est ce sprite, celle
de droite son miroir. C'est une maquette, pas un asset du jeu.
"""
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))

OUT = (21, 15, 17)
STEEL = [(32, 27, 30), (43, 38, 42), (56, 51, 54), (70, 66, 68), (87, 83, 85), (109, 105, 104),
         (134, 131, 128), (167, 166, 160), (217, 208, 191)]
WOOD = [(49, 26, 23), (68, 40, 37), (95, 59, 50), (120, 81, 68), (141, 100, 80)]
WRAP = [(33, 16, 18), (80, 36, 30), (162, 144, 124)]

W, H = 64, 152
HX = 20                     # l'axe du manche
TOP, GRIP0, BOTTOM = 8, 102, 142
PIVOT = (HX, 124)           # la main : la page fait tourner la hache autour de ce point
EDGE = [(HX + 37, 4), (HX + 39, 10), (HX + 41, 22), (HX + 40, 34), (HX + 37, 46), (HX + 32, 56), (HX + 27, 62)]
BLADE = [(HX + 6, 16), (HX + 18, 12), (HX + 30, 7)] + EDGE + [(HX + 22, 54), (HX + 16, 45), (HX + 10, 39),
                                                              (HX + 6, 36)]


def mask(poly):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    return m


def dist_to_edge(x, y):
    best = 99.0
    for (x0, y0), (x1, y1) in zip(EDGE, EDGE[1:]):
        dx, dy = x1 - x0, y1 - y0
        u = max(0.0, min(1.0, ((x - x0) * dx + (y - y0) * dy) / (dx * dx + dy * dy)))
        best = min(best, ((x - x0 - u * dx) ** 2 + (y - y0 - u * dy) ** 2) ** 0.5)
    return best


def noise(x, y):
    return ((x * 73856093) ^ (y * 19349663)) % 97 / 97


def handle(px):
    for y in range(TOP, BOTTOM):
        for dx in range(-3, 4):
            c = WOOD[4] if dx == -2 else WOOD[3] if dx == -1 else WOOD[2] if dx <= 1 else WOOD[1]
            if abs(dx) == 3:
                c = WOOD[0]
            if (y * 3 + dx) % 11 == 0 and abs(dx) < 3:  # le fil du bois
                c = WOOD[1]
            if GRIP0 <= y < BOTTOM - 4:  # la poignee bandee de cuir, des lanieres en biais
                band = (y - GRIP0 - dx) % 6
                c = WRAP[0] if band == 0 else WRAP[1] if band < 4 else WOOD[1]
                if abs(dx) == 3:
                    c = WRAP[0]
            px[HX + dx, y] = c + (255,)
    for y in range(BOTTOM - 4, BOTTOM + 4):  # le pommeau, un bouton de fer
        for dx in range(-4, 5):
            if abs(dx) == 4 and y in (BOTTOM - 4, BOTTOM + 3):
                continue
            c = STEEL[5] if dx <= -2 and y < BOTTOM else STEEL[3] if dx <= 1 else STEEL[1]
            px[HX + dx, y] = c + (255,)
    for dx in range(-3, 4):  # le bout du manche, coiffe au-dessus du fer
        for y in range(TOP - 3, TOP):
            px[HX + dx, y] = (STEEL[6] if dx < 0 else STEEL[4]) + (255,)


def blade(px):
    m = mask(BLADE).load()
    for y in range(H):
        for x in range(W):
            if not m[x, y]:
                continue
            d = dist_to_edge(x, y)
            if d < 1.6:
                c = STEEL[8]
            elif d < 3.2:
                c = STEEL[7]
            elif d < 4.6:
                c = STEEL[6]
            elif d < 6:
                c = STEEL[1]  # le biseau, sombre derriere le fil
            else:
                light = 1 - (x - HX) / 40 * 0.3 - y / 62 * 0.5 + 0.4 * noise(x // 2, y // 2)
                c = STEEL[4] if light > 0.95 else STEEL[3] if light > 0.7 else STEEL[2] if light > 0.45 else STEEL[1]
                if x - HX < 9:
                    c = STEEL[0]  # le creux du fer contre la douille
                elif noise(x // 3 + 5, y // 3) > 0.93:
                    c = STEEL[6]  # les eclats de l'acier use
            px[x, y] = c + (255,)


def poll_and_collar(px):
    for y in range(17, 32):  # le talon, a gauche, au bout clair
        for x in range(HX - 14, HX - 4):
            c = STEEL[2] if y > 26 else STEEL[3] if y > 20 else STEEL[4]
            if x <= HX - 12:
                c = STEEL[8] if y < 24 else STEEL[7]
            px[x, y] = c + (255,)
    for y in range(13, 36):  # la douille, deux bagues et des rivets
        for x in range(HX - 5, HX + 7):
            ring = y in (13, 14, 34, 35)
            c = STEEL[1] if ring else STEEL[4] if x < HX - 2 else STEEL[3] if x < HX + 3 else STEEL[2]
            if ring and x < HX - 2:
                c = STEEL[3]
            px[x, y] = c + (255,)
    for rx, ry in ((HX - 2, 19), (HX + 3, 19), (HX - 2, 29), (HX + 3, 29)):
        px[rx, ry] = STEEL[7] + (255,)
        px[rx + 1, ry + 1] = STEEL[0] + (255,)


def outline(img):
    src = img.copy().load()
    px = img.load()
    for y in range(H):
        for x in range(W):
            if src[x, y][3]:
                continue
            near = any(0 <= x + dx < W and 0 <= y + dy < H and src[x + dx, y + dy][3]
                       for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if near:
                px[x, y] = OUT + (255,)


def main():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    handle(px)
    blade(px)
    poll_and_collar(px)
    outline(img)
    os.makedirs(os.path.join(HERE, "sprites"), exist_ok=True)
    img.save(os.path.join(HERE, "sprites", "hache_berserker.png"))
    big = img.resize((W * 4, H * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (52, 60, 52, 255))
    bg.alpha_composite(big)
    bg.save(os.path.join(HERE, "hache_berserker_x4.png"))


main()
