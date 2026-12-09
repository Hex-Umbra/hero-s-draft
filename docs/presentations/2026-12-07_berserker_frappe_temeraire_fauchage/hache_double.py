"""La grande hache du berserker, celle qu'il porte sur l'epaule, en pixel art, pour la maquette du lancer (2026-12-07).

    python hache_double.py

Ecrit sprites/hache_double.png (216 x 76 : le manche a l'horizontale, le pommeau a gauche, le fer a droite, ses deux
tranchants vers le haut et vers le bas) et hache_double_x4.png, un apercu agrandi. Elle reprend la hache a deux
tranchants que le berserker porte sur l'epaule droite dans classes/berserker/combat.png, a la meme taille : un long
manche de bois cercle de bagues, un pommeau rond, une douille de fer, deux fers evases aux tranchants clairs. Les
teintes sont prelevees sur ce sprite ; la lumiere vient d'en haut a gauche. Le moteur de la maquette en tire la copie
rouge qu'il lance. C'est une nouvelle image dessinee par le code, pas une retouche du sprite livre ; une maquette, pas
un asset du jeu.
"""
import math
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))

OUT = (21, 15, 17)
STEEL = [(32, 27, 30), (43, 38, 42), (56, 51, 54), (70, 66, 68), (87, 83, 85), (109, 105, 104),
         (134, 131, 128), (167, 166, 160), (217, 208, 191)]
WOOD = [(49, 26, 23), (68, 40, 37), (95, 59, 50), (120, 81, 68), (141, 100, 80)]

W, H = 216, 76
HY = 38                     # l'axe du manche
X0, X1 = 12, 206            # le manche, du pommeau au bout coiffe
HX = 190                    # le milieu de la douille et des deux fers
NECK, FLARE, TOP = 6, 19, 5  # la demi-largeur du fer au collet et au tranchant, la hauteur du tranchant


def bit_side(t, sign):
    """Un flanc du fer du haut : du collet (t = 0) au coin du tranchant (t = 1), creuse vers l'interieur."""
    return HX + sign * (NECK + (FLARE - NECK) * t ** 1.7), HY - 7 - (HY - 7 - TOP) * t


def bit_polygon(flip):
    pts = [bit_side(i / 12, -1) for i in range(13)]
    pts += [(HX - FLARE + 2 * FLARE * i / 12, TOP - 2 * math.sin(math.pi * i / 12)) for i in range(1, 12)]
    pts += [bit_side(1 - i / 12, 1) for i in range(13)]
    if flip:
        pts = [(x, 2 * HY - y) for x, y in pts]
    return pts


def edge_distance(x, y):
    """La distance au tranchant le plus proche, haut ou bas."""
    yy = y if y < HY else 2 * HY - y
    u = (x - (HX - FLARE)) / (2 * FLARE)
    if not 0 <= u <= 1:
        return 99.0
    return abs(yy - (TOP - 2 * math.sin(math.pi * u)))


def noise(x, y):
    return ((x * 73856093) ^ (y * 19349663)) % 97 / 97


def handle(px):
    for x in range(X0, X1):
        for dy in range(-3, 4):
            c = WOOD[4] if dy == -2 else WOOD[3] if dy == -1 else WOOD[2] if dy <= 1 else WOOD[1]
            if abs(dy) == 3:
                c = WOOD[0]
            if (x * 3 + dy) % 13 == 0 and abs(dy) < 3:  # le fil du bois
                c = WOOD[1]
            px[x, HY + dy] = c + (255,)
    for rx in (40, 70, 100, 130, 160):  # les bagues qui cerclent le manche, un peu plus larges que lui
        for x in range(rx, rx + 4):
            for dy in range(-4, 5):
                c = WOOD[3] if dy < -1 else WOOD[2] if dy < 2 else WOOD[0]
                if x == rx + 3:
                    c = WOOD[0]
                px[x, HY + dy] = c + (255,)
    for x in range(2, X0 + 2):  # le pommeau, un bouton rond
        for dy in range(-6, 7):
            if (x - 8) ** 2 + dy * dy > 38:
                continue
            c = WOOD[4] if dy < -2 and x < 8 else WOOD[3] if dy < 1 else WOOD[1]
            px[x, HY + dy] = c + (255,)
    for x in range(X1 - 2, X1 + 4):  # le bout du manche, coiffe de fer au-dela du fer
        for dy in range(-3, 4):
            px[x, HY + dy] = (STEEL[6] if dy < 0 else STEEL[3]) + (255,)


def bits(px):
    for flip in (False, True):
        m = Image.new("L", (W, H), 0)
        ImageDraw.Draw(m).polygon(bit_polygon(flip), fill=255)
        ml = m.load()
        for y in range(H):
            for x in range(W):
                if not ml[x, y]:
                    continue
                d = edge_distance(x, y)
                if d < 1.6:
                    c = STEEL[8]
                elif d < 3.0:
                    c = STEEL[7]
                elif d < 4.4:
                    c = STEEL[6]
                elif d < 5.6:
                    c = STEEL[1]  # le biseau, sombre derriere le fil
                else:
                    light = 1 - (x - HX + FLARE) / (2 * FLARE) * 0.45 - (0.25 if flip else 0) + 0.35 * noise(x // 2, y // 2)
                    c = STEEL[5] if light > 1.0 else STEEL[4] if light > 0.78 else STEEL[3] if light > 0.55 else STEEL[2]
                    if abs(y - HY) < 12:
                        c = STEEL[1]  # le creux du fer contre la douille
                    elif noise(x // 3 + 5, y // 3) > 0.93:
                        c = STEEL[6]  # les eclats de l'acier use
                px[x, y] = c + (255,)


def collar(px):
    for x in range(HX - 9, HX + 10):  # la douille, deux bagues et des rivets
        for y in range(HY - 8, HY + 9):
            ring = x in (HX - 9, HX - 8, HX + 8, HX + 9)
            c = STEEL[1] if ring else STEEL[5] if y < HY - 3 else STEEL[3] if y < HY + 3 else STEEL[2]
            if ring and y < HY - 3:
                c = STEEL[3]
            px[x, y] = c + (255,)
    for rx, ry in ((HX - 4, HY - 5), (HX + 4, HY - 5), (HX - 4, HY + 4), (HX + 4, HY + 4)):
        px[rx, ry] = STEEL[7] + (255,)
        px[rx + 1, ry + 1] = STEEL[0] + (255,)


def outline(img):
    src = img.copy().load()
    px = img.load()
    for y in range(H):
        for x in range(W):
            if src[x, y][3]:
                continue
            if any(0 <= x + dx < W and 0 <= y + dy < H and src[x + dx, y + dy][3]
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = OUT + (255,)


def main():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = img.load()
    handle(px)
    bits(px)
    collar(px)
    outline(img)
    os.makedirs(os.path.join(HERE, "sprites"), exist_ok=True)
    img.save(os.path.join(HERE, "sprites", "hache_double.png"))
    big = img.resize((W * 4, H * 4), Image.NEAREST)
    bg = Image.new("RGBA", big.size, (52, 60, 52, 255))
    bg.alpha_composite(big)
    bg.save(os.path.join(HERE, "hache_double_x4.png"))


main()
