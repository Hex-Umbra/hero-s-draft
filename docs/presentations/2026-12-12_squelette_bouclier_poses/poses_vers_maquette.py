"""Les calques de la maquette, tires des images de l'essai (art_src/tools/creature_anim_grille.py).

    python poses_vers_maquette.py <masque de la figure.png> <sprite livre.png> <poses du code/> <grille/>
                                  <marge en cases> <cases au-dessus du sol> <action>

La maquette garde le corps du Squelette vivant pendant l'action (le crane, la machoire, les haillons) : il lui
faut donc le bras a part. Ecrit, dans sprites/ :
  squelette_<action>_bras.png   le bras qui bouge et ce qu'il tient, au repos, en pixels du sprite livre, et les
                                quelques pixels du corps que la repeinte retire a leur bord : ce que le moteur retire
                                du corps ;
  squelette_<action>_<pose>.png pour chaque pose qui a une zone, ce que l'image de la grille porte dans cette zone,
                                sur le canevas commun de la grille : le bras de la pose et ce qu'il tient ;
  squelette_<action>_<pose>_piece.png pour chaque pose qui a une piece (<pose>_piece.png, dans les poses du code),
                                cette piece seule, retiree du calque de la pose : le moteur la grossit a part.
Affiche ou le sprite livre tombe dans le canevas commun, et combien de pixels separent chaque image de la grille
du corps sans bras recouvert de son calque : zero, la maquette montre l'image de la grille telle quelle.
"""
import json
import os
import sys

from PIL import Image, ImageFilter

PAD = 600
HERE = os.path.dirname(os.path.abspath(__file__))


def down(mask, rest, width, sprite_h, extra, rows):
    """Le masque, sur la grille du sprite : la meme boite que creature_anim_grille.py. Un masque plus large que
    la figure (le canevas elargi d'une pose) est recentre sur elle."""
    cell = (rest[3] - rest[1]) / sprite_h
    cols = round((rest[2] - rest[0]) / cell) + 2 * extra
    x0, y1 = rest[0] + (mask.width - width) // 2 - extra * cell, rest[3]
    big = Image.new("L", (mask.width + 2 * PAD, mask.height + 2 * PAD), 0)
    big.paste(mask, (PAD, PAD))
    return big.resize((cols, rows), Image.BOX, box=(x0 + PAD, y1 - rows * cell + PAD, x0 + cols * cell + PAD, y1 + PAD))


def main():
    figure_mask, sprite_path, code, grid = sys.argv[1:5]
    extra, rows, action = int(sys.argv[5]), int(sys.argv[6]), sys.argv[7]
    rest = Image.open(figure_mask).convert("L").point(lambda v: 255 if v > 128 else 0)
    width, rest = rest.width, rest.getbbox()
    sprite = Image.open(sprite_path).convert("RGBA")
    sb = sprite.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    ox, oy = extra - sb[0], rows - sb[3]
    print(f"le sprite livre est a ({ox}, {oy}) du canevas commun")

    arm = down(Image.open(os.path.join(code, "bras_masque.png")).convert("L"), rest, width, sb[3] - sb[1], extra, rows)
    bras = Image.new("RGBA", sprite.size, (0, 0, 0, 0))
    ps, pa, pb = sprite.load(), arm.load(), bras.load()
    for y in range(sprite.height):
        for x in range(sprite.width):
            fx, fy = x + ox, y + oy
            if 0 <= fx < arm.width and 0 <= fy < arm.height and pa[fx, fy] >= 128 and ps[x, y][3] >= 128:
                pb[x, y] = ps[x, y]
    poses = [q["nom"] for q in json.load(open(os.path.join(code, "poses.json"), encoding="utf-8"))
             if os.path.exists(os.path.join(code, f"{q['nom']}_zone.png"))]
    frames = {n: Image.open(os.path.join(grid, f"{n}.png")).convert("RGBA") for n in poses}
    zones = {n: down(Image.open(os.path.join(code, f"{n}_zone.png")).convert("L"), rest, width, sb[3] - sb[1], extra,
                     rows) for n in poses}
    # Un pixel du corps que la repeinte a retire dans une zone : le moteur le retire aussi, chaque calque le rend.
    for n in poses:
        pf, pz = frames[n].load(), zones[n].load()
        for y in range(sprite.height):
            for x in range(sprite.width):
                fx, fy = x + ox, y + oy
                if ps[x, y][3] >= 128 and fy < rows and pz[fx, fy] > 0 and pf[fx, fy][3] < 128:
                    pb[x, y] = ps[x, y]
    bras.save(os.path.join(HERE, "sprites", f"squelette_{action}_bras.png"))

    for name in poses:
        frame, zone = frames[name], zones[name].load()
        layer = Image.new("RGBA", frame.size, (0, 0, 0, 0))
        pf, pl = frame.load(), layer.load()
        apart = 0
        for y in range(frame.height):
            for x in range(frame.width):
                sx, sy = x - ox, y - oy
                on_sprite = 0 <= sx < sprite.width and 0 <= sy < sprite.height
                inside = (y < rows and zone[x, y] > 0) or (on_sprite and pb[sx, sy][3] > 0)
                if inside:
                    pl[x, y] = pf[x, y]
                body = ps[sx, sy] if on_sprite and ps[sx, sy][3] >= 128 and pb[sx, sy][3] == 0 else (0, 0, 0, 0)
                shown = pf[x, y] if inside and pf[x, y][3] >= 128 else body
                want = pf[x, y] if pf[x, y][3] >= 128 else (0, 0, 0, 0)
                apart += shown != want
        short = name.split("_", 1)[1]
        part = os.path.join(code, f"{name}_piece.png")
        if os.path.exists(part):
            # la piece repeinte deborde de celle du code : son bord, ses rivets ; on la prend deux cases plus large
            mask = down(Image.open(part).convert("L"), rest, width, sb[3] - sb[1], extra, rows)
            mask = mask.point(lambda v: 255 if v >= 128 else 0).filter(ImageFilter.MaxFilter(5)).load()
            piece = Image.new("RGBA", frame.size, (0, 0, 0, 0))
            pp = piece.load()
            for y in range(rows):
                for x in range(frame.width):
                    if mask[x, y] >= 128 and pl[x, y][3] >= 128:
                        pp[x, y], pl[x, y] = pl[x, y], (0, 0, 0, 0)
            piece.save(os.path.join(HERE, "sprites", f"squelette_{action}_{short}_piece.png"))
            box = piece.getbbox()
            print(f"{name} -> sprites/squelette_{action}_{short}_piece.png, la piece tient dans {box}, son centre "
                  f"en ({(box[0] + box[2]) / 2}, {(box[1] + box[3]) / 2})")
        layer.save(os.path.join(HERE, "sprites", f"squelette_{action}_{short}.png"))
        print(f"{name} -> sprites/squelette_{action}_{short}.png, {layer.size}, {apart} pixel(s) d'ecart avec l'image de la grille")


if __name__ == "__main__":
    main()
