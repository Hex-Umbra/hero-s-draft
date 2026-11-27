"""Toute la rangee sur la grille fine : chaque ennemi remplace par sa figure, detouree et mise sur la grille x1.

    set GRILLE_COULEURS=24
    python maquette_toutes.py <tools_dir> <decor.aseprite> <sortie.png> <paladin_detoure.png> <place>=<figure.png>,<masque.png>,<hauteur> ...

<place> : 0 le Slime, 1 le Gobelin, 2 le Kobold, 3 le Squelette, 4 la Faucheuse. Une place non donnee garde son sprite livre.
La hauteur est celle du sprite livre a x2, en pixels d'ecran.
"""
import math
import os
import sys

os.environ.setdefault("GRILLE_ECHELLE", "1")

import maquette_grille as mg  # noqa: E402  (lit sys.argv[1] comme dossier des outils)

mt = mg.mt
ma, mb, dc = mt.ma, mt.mb, mt.dc


def main():
    decor, sortie, paladin = sys.argv[2:5]
    custom = {}
    for spec in sys.argv[5:]:
        place, rest = spec.split("=", 1)
        fig, mask, height = rest.rsplit(",", 2)
        custom[int(place)] = mg.snapped(fig, mask, int(height))
    canvas = dc.backdrop(decor)
    ma.hero(canvas, paladin)
    places = []
    for i, a in enumerate(ma.ARC["angles"]):
        r = math.radians(a)
        places.append((i, round(ma.ARC["cx"] + ma.ARC["rx"] * math.sin(r)), round(ma.ARC["cy"] - ma.ARC["ry"] * math.cos(r))))
    for i, fx, fy in sorted(places, key=lambda p: p[2]):
        tier, sprite = mb.ROW[i].split(":", 1)
        if i in custom:
            im, body = custom[i]
        else:
            im, body = mb.creature(sprite, i)
            im, body = im.resize((im.width * 2, im.height * 2), mg.Image.NEAREST), body.resize((body.width * 2, body.height * 2), mg.Image.NEAREST)
        left, top = fx - im.width // 2, fy - 366
        canvas.alpha_composite(im, (left, top))
        state = dc.STATES[i % len(dc.STATES)]
        mb.enemy_bar(canvas, fx, top + body.getbbox()[1] - 13 * mb.U - 10, int(tier), state)
        mb.statuses(canvas, fx, fy + 6, state.get("left", []), state.get("right", []))
    ma.hand(canvas)
    canvas.convert("RGB").save(sortie)
    print(sortie)


if __name__ == "__main__":
    main()
