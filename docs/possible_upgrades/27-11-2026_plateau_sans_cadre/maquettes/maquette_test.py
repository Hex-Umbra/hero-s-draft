"""Le test des sprites bruts : une image generee, detouree seulement, a la place d'un ennemi dans la maquette retenue.

    set MAQUETTE_PLACE=1 (le Gobelin, par defaut) ou 2 (le Kobold)
    python maquette_test.py <tools_dir> <decor.aseprite> <sortie.png> <paladin_detoure.png> <figure.png> <masque.png> [hauteur]

La figure est reduite (Lanczos, sans grille ni palette) a la hauteur donnee : celle du sprite livre a x2
(262 pour le Gobelin, par defaut ; 306 pour le Kobold), ses pieds sur la ligne de sol.
"""
import math
import os
import sys

from PIL import Image

import maquette_arc as ma

mb, dc = ma.mb, ma.dc
SLOT = int(os.environ.get("MAQUETTE_PLACE", "1"))  # la place remplacee : 1 le Gobelin, 2 le Kobold


def figure(path, mask_path, height):
    im = Image.open(path).convert("RGBA")
    m = Image.open(mask_path).convert("L").resize(im.size).point(lambda a: 255 if a > 128 else 0)
    im.putalpha(m)
    im = im.crop(m.getbbox())
    w = round(im.width * height / im.height)
    im = im.resize((w, height), Image.LANCZOS)
    canvas = Image.new("RGBA", (max(256, w), 384), (0, 0, 0, 0))
    canvas.alpha_composite(im, ((canvas.width - w) // 2, 366 - height))
    body = canvas.getchannel("A").point(lambda a: 255 if a > 40 else 0)
    return canvas, body


def main():
    decor, sortie, paladin, fig, mask = sys.argv[2:7]
    height = int(sys.argv[7]) if len(sys.argv) > 7 else 262  # le corps du Gobelin livre : 131 pixels, x2
    custom = figure(fig, mask, height)
    canvas = dc.backdrop(decor)
    ma.hero(canvas, paladin)
    places = []
    for i, a in enumerate(ma.ARC["angles"]):
        r = math.radians(a)
        places.append((i, round(ma.ARC["cx"] + ma.ARC["rx"] * math.sin(r)), round(ma.ARC["cy"] - ma.ARC["ry"] * math.cos(r))))
    for i, fx, fy in sorted(places, key=lambda p: p[2]):
        tier, sprite = mb.ROW[i].split(":", 1)
        if i == SLOT:
            im, body = custom
            sol = 366
        else:
            im, body = mb.creature(sprite, i)
            im, body = im.resize((im.width * 2, im.height * 2), Image.NEAREST), body.resize((body.width * 2, body.height * 2), Image.NEAREST)
            sol = 366
        left, top = fx - im.width // 2, fy - sol
        canvas.alpha_composite(im, (left, top))
        state = dc.STATES[i % len(dc.STATES)]
        content = body.getbbox()
        mb.enemy_bar(canvas, fx, top + content[1] - 13 * mb.U - 10, int(tier), state)
        mb.statuses(canvas, fx, fy + 6, state.get("left", []), state.get("right", []))
    ma.hand(canvas)
    canvas.convert("RGB").save(sortie)
    print(sortie)


if __name__ == "__main__":
    main()
