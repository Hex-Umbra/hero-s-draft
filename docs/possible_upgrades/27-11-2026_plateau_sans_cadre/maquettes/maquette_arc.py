"""Maquette : les ennemis agrandis, en arc de cercle autour du heros, la main abaissee au bas de l'ecran.

    python maquette_arc.py <tools_dir> <decor.aseprite> <sortie.png> <paladin_detoure.png> <echelle> [cibles]

echelle : 2 (pixels entiers) ou 1.5. cibles : "cyan:0,1;ambre:3".
"""
import math
import sys

from PIL import Image, ImageDraw, ImageFilter

import maquette_barre as mb  # lit sys.argv[1] comme dossier des outils

dc = mb.dc
U = mb.U
HERO_FEET = 800                       # le heros garde sa taille, un peu plus bas
LIFT = 110                            # les ennemis remontes au-dessus du heros
ARC = dict(cx=960, cy=HERO_FEET - LIFT,rx=760, ry=300, angles=(-64, -32, 0, 32, 64))
HAND_CY = 952                         # le centre de la carte du milieu : le bas de la main touche le bas de l'ecran


def hand(canvas):
    fnt = dc.font(13)
    for i, (name, col) in enumerate(dc.HAND):
        tile = Image.new("RGBA", (171, 232), (0, 0, 0, 0))
        d = ImageDraw.Draw(tile)
        d.rounded_rectangle([0, 0, 170, 231], 12, fill=col + (255,), outline=(255, 255, 255, 90), width=2)
        d.text(((171 - d.textlength(name, font=fnt)) / 2, 22), name, font=fnt, fill=(255, 255, 255, 255))
        a = (i - 2) * 4.8
        tile = tile.rotate(-a, resample=Image.BICUBIC, expand=True)
        cx = dc.SCREEN[0] / 2 + 1620 * math.sin(math.radians(a))
        cy = HAND_CY + 1620 * (1 - math.cos(math.radians(a)))
        canvas.alpha_composite(tile, (round(cx - tile.width / 2), round(cy - tile.height / 2)))


def hero(canvas, path):
    im = Image.open(path).convert("RGBA")
    h = 268
    im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    shadow = Image.new("RGBA", (im.width + 40, 30), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse([0, 4, shadow.width - 1, 26], fill=(0, 0, 0, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))
    canvas.alpha_composite(shadow, (dc.SCREEN[0] // 2 - shadow.width // 2, HERO_FEET - 16))
    canvas.alpha_composite(im, (dc.SCREEN[0] // 2 - im.width // 2, HERO_FEET - h))


def main():
    decor, sortie, paladin, k = sys.argv[2], sys.argv[3], sys.argv[4], float(sys.argv[5])
    targets = {}
    for part in (sys.argv[6].split(";") if len(sys.argv) > 6 and sys.argv[6] else []):
        col, idx = part.split(":")
        for i in idx.split(","):
            targets[int(i)] = col
    canvas = dc.backdrop(decor)
    hero(canvas, paladin)
    places = []
    for i, a in enumerate(ARC["angles"]):
        r = math.radians(a)
        places.append((i, round(ARC["cx"] + ARC["rx"] * math.sin(r)), round(ARC["cy"] - ARC["ry"] * math.cos(r))))
    for i, fx, fy in sorted(places, key=lambda p: p[2]):  # du plus lointain (haut) au plus proche
        tier, sprite = mb.ROW[i].split(":", 1)
        tier = int(tier)
        im, body = mb.creature(sprite, i)
        w, h = round(im.width * k), round(im.height * k)
        im, body = im.resize((w, h), Image.NEAREST), body.resize((w, h), Image.NEAREST)
        sol = round(183 * k)               # la ligne de sol des sprites (183 sur 192)
        left, top = fx - w // 2, fy - sol
        if i in targets:
            canvas.alpha_composite(mb.outline(body, mb.CYAN if targets[i] == "cyan" else mb.AMBER, targets[i] == "ambre"), (left, top))
        canvas.alpha_composite(im, (left, top))
        state = dc.STATES[i % len(dc.STATES)]
        content = body.getbbox()           # la barre se pose au-dessus de la creature, pas de son canevas
        mb.enemy_bar(canvas, fx, top + content[1] - 13 * U - 10, tier, state)
        mb.statuses(canvas, fx, fy + 6, state.get("left", []), state.get("right", []))
    hand(canvas)
    canvas.convert("RGB").save(sortie)
    print(sortie)


if __name__ == "__main__":
    main()
