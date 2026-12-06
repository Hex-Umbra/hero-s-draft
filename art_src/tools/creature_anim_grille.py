"""Les poses d'une animation sur la grille fine x1, toutes a la meme echelle et sur la palette du sprite livre.

    python creature_anim_grille.py <masque de la figure.png> <sprite livre.png> <poses/> <sortie/>
                                   [--marge-cases 14] [--cases-haut 160]

creature_grille.py ajuste chaque figure a sa boite : une pose etiree y serait reduite plus qu'une autre.
Ici l'echelle et l'ancrage sont ceux du repos, fixes pour toutes les poses : la case vaut la hauteur du
masque de la figure divisee par celle de la creature dans le sprite livre ; la ligne de sol et le bord
gauche du repos tombent sur des bords de case. Chaque case prend la moyenne des pixels de creature qu'elle
couvre (le fond ne compte pas), puis la couleur la plus proche, en Lab, parmi celles du sprite livre :
aucune couleur nouvelle, et la pose de repos redonne le sprite livre (99 % des pixels pour le Slime).

<poses/> tient poses.json et, pour chaque pose, <nom>.png et <nom>_masque.png (creature_slime_attaque_poses.py
ou creature_anim_hybride.py). Une pose plus large que la figure (canevas elargi) est recentree sur elle.
Chaque image sort sur un canevas commun : --marge-cases cases de chaque cote de la creature au repos, pour
l'ecrasement, --cases-haut cases au-dessus du sol, pour l'etirement, et MARGE pixels sous le sol, comme
creature_grille.py. poses.json est recopie a cote, pour creature_anim_apercu.py.
"""
import argparse
import json
import math
import os
import shutil

from PIL import Image, ImageChops

from creature_grille import MARGE
from creature_layers import _lab

PAD = 100  # la boite de la grille peut deborder de la figure : on l'entoure de fond


def palette_of(sprite):
    im = Image.open(sprite).convert("RGBA")
    return sorted({p[:3] for p in im.get_flattened_data() if p[3] >= 128})


def snap(figure, mask, rest_box, sprite_h, palette, extra, rows):
    cell = (rest_box[3] - rest_box[1]) / sprite_h
    cols = round((rest_box[2] - rest_box[0]) / cell) + 2 * extra
    src = Image.open(figure).convert("RGB")
    side = (src.width - rest_box[4]) // 2  # le canevas elargi de la pose, de chaque cote
    x0 = rest_box[0] + side - extra * cell
    y1 = rest_box[3]
    box = (x0 + PAD, y1 - rows * cell + PAD, x0 + cols * cell + PAD, y1 + PAD)
    im = Image.new("RGB", (src.width + 2 * PAD, src.height + 2 * PAD))
    im.paste(src, (PAD, PAD))
    m = Image.new("L", im.size, 0)
    m.paste(Image.open(mask).convert("L").resize(src.size).point(lambda a: 255 if a > 128 else 0), (PAD, PAD))
    size = (cols, rows)
    cover = m.resize(size, Image.BOX, box=box)
    sums = [ImageChops.multiply(ch, m).resize(size, Image.BOX, box=box) for ch in im.split()]
    labs = [_lab(c) for c in palette]
    out = Image.new("RGBA", (cols, rows + MARGE), (0, 0, 0, 0))
    po, cv, sp = out.load(), cover.load(), [s.load() for s in sums]
    memo = {}
    for y in range(rows):
        for x in range(cols):
            k = cv[x, y]
            if k >= 128:
                v = tuple(min(255, round(s[x, y] * 255 / k)) for s in sp)
                if v not in memo:
                    lv = _lab(v)
                    memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
                po[x, y] = memo[v] + (255,)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("masque")
    ap.add_argument("sprite")
    ap.add_argument("poses")
    ap.add_argument("sortie")
    ap.add_argument("--marge-cases", type=int, default=14)
    ap.add_argument("--cases-haut", type=int, default=160)
    a = ap.parse_args()
    os.makedirs(a.sortie, exist_ok=True)
    rest = Image.open(a.masque).convert("L").point(lambda v: 255 if v > 128 else 0)
    box = rest.getbbox()
    rest_box = (box[0], box[1], box[2], box[3], rest.width)
    sprite = Image.open(a.sprite).convert("RGBA")
    sprite_h = sprite.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    sprite_h = sprite_h[3] - sprite_h[1]
    palette = palette_of(a.sprite)
    print(f"case {(box[3] - box[1]) / sprite_h:.3f} px, {len(palette)} couleurs dans le sprite livre")
    poses = json.load(open(os.path.join(a.poses, "poses.json"), encoding="utf-8"))
    for pose in poses:
        name = pose["nom"]
        frame = snap(os.path.join(a.poses, f"{name}.png"), os.path.join(a.poses, f"{name}_masque.png"),
                     rest_box, sprite_h, palette, a.marge_cases, a.cases_haut)
        frame.save(os.path.join(a.sortie, name + ".png"))
        print(name, frame.size, frame.getbbox())
    shutil.copy(os.path.join(a.poses, "poses.json"), os.path.join(a.sortie, "poses.json"))


if __name__ == "__main__":
    main()
