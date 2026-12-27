"""La grille fine x1 : une figure generee, detouree par son masque, ramenee a sa taille de sprite.

    python creature_grille.py <figure.png> <masque.png> <sprite.aseprite> (--gabarit CODE | [--taille-h N | --hauteur H] [--taille-l N | --largeur L])
                              [--couleurs 24 | --palette SPRITE] [--pieds R] [--sans-ombre | --ombre-corps | --ombre-pied | --ombre-flaque]

Un pixel d'art vaut un pixel d'ecran en 1080p (decision du proprietaire du 27/11/2026). La figure est
rognee sur son masque (comfy_masque.py, BiRefNet), puis reduite jusqu'a tenir dans sa boite : une hauteur et une
largeur maximales, ensemble ou seules, sans deformer la figure ; la plus contraignante decide. La boite vient des
index des tailles (art_src/docs/tailles/) : --taille-h N et --taille-l N, de 1 a 10, ou --gabarit CODE, une hauteur
et une largeur nommees ; --hauteur et --largeur, en pixels, servent un cas hors de l'echelle. Chaque pixel du
sprite prend la moyenne des pixels de la creature qu'il couvre (le fond ne compte pas), et l'alpha est tranche a 128. La palette est
la palette propre de la creature (creature_layers.own_palette), 24 couleurs par defaut, chaque pixel prenant
la plus proche en Lab. Aucun nettoyage, aucune passe de nettete : la grille fine garde le detail.

Le sprite a deux calques : Ombre, une ellipse aplatie de la couleur la plus sombre sous les pieds, et
Creature. Le canevas tient la creature et son ombre, avec MARGE pixels sous la ligne de sol : le jeu lit
le sol a MARGE pixels du bas du canevas, le centre au milieu de sa largeur.

Les pieds sont la rangee la plus basse de la silhouette ; --pieds R les donne, en rangee du sprite, quand
une arme ou une queue descend plus bas qu'eux. --palette reprend les couleurs d'un sprite deja
livre, pour les poses d'une meme creature. Ecrit aussi .work/<nom>_grille.png, le sprite a plat, et
affiche sa taille, ses couleurs et ses traits d'un pixel de large.

--ombre-corps pose l'ombre sous tout le corps, large et transparente, plus dense au milieu (decision du proprietaire
du 15/12/2026, la Mere des araignees) : pour une grande bete dont les pattes se posent a des hauteurs differentes, que
l'ombre ordinaire, calculee sur les seules pattes les plus basses, fait flotter.

--ombre-pied pose une ombre qui suit le bord du pied, dense puis transparente (decision du proprietaire du 16/12/2026,
le Roi des slimes) : pour un corps pose a plat, dont le pied large recouvre les deux autres ombres.

--ombre-flaque pose une flaque d'ombre opaque et dechiree, dont montent des filaments, ou, avec --appui au-dessus de 4, un ovale a plat sous un bas large (decision du proprietaire du
26/12/2026, les creatures du Vide) : pour une ombre vivante, encore collee au sol.
"""
import argparse
import math
import os
import random
import re

from PIL import Image, ImageChops

from aseprite_io import read_layers, work
from creature_layers import _lab, own_palette, write

MARGE = 12  # les pixels du canevas sous la ligne de sol : la place de l'ombre
BORD = 4  # les pixels laisses de chaque cote de la creature et au-dessus d'elle
SHADOW = "Ombre"
CREATURE = "Créature"
TAILLES = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "tailles"))


def index(name, pattern):
    """Les lignes d'un tableau d'index des tailles qui suivent le motif."""
    path = os.path.join(TAILLES, name)
    with open(path, encoding="utf-8") as f:
        return path, re.findall(pattern, f.read(), re.M)


def scale_size(name, n):
    """La mesure en pixels de la taille n, dans hauteurs.md ou largeurs.md : une ligne par taille, puis sa mesure."""
    path, rows = index(name, r"^\| (\d+) \| (\d+) \|\s*$")
    scale = {int(k): int(v) for k, v in rows}
    if n not in scale:
        raise SystemExit(f"la taille {n} n'est pas dans {path} (tailles {min(scale)} a {max(scale)})")
    return scale[n]


def template(code):
    """La hauteur et la largeur, en tailles, d'un gabarit de gabarits.md."""
    path, rows = index("gabarits.md", r"^\| `([a-z0-9_]+)` \| [^|]+ \| H(\d+) \| L(\d+) \|")
    found = {c: (int(h), int(w)) for c, h, w in rows}
    if code not in found:
        raise SystemExit(f"le gabarit {code} n'est pas dans {path} ({', '.join(sorted(found))})")
    return found[code]


def fit_height(mask, size, max_h, max_w):
    """La hauteur de la creature dans sa boite : la plus grande qui tient sous max_h et max_w, sans deformer.
    Rend aussi la mesure qui a decide."""
    m = Image.open(mask).convert("L").resize(size).point(lambda a: 255 if a > 128 else 0)
    box = m.getbbox()
    assert box, f"{mask} : le masque est vide"
    w, h = box[2] - box[0], box[3] - box[1]
    if max_w is None:
        return max_h, "hauteur"
    by_width = math.floor(max_w * h / w)
    while by_width > 1 and max(1, round(w * by_width / h)) > max_w:
        by_width -= 1
    if max_h is not None and max_h <= by_width:
        return max_h, "hauteur"
    return by_width, "largeur"


def sprite_palette(sprite):
    """Les couleurs du calque de la creature d'un sprite deja livre."""
    layers = dict(read_layers(sprite, "palette_" + os.path.splitext(os.path.basename(sprite))[0]))
    return sorted({c[:3] for c in layers[CREATURE].convert("RGBA").get_flattened_data() if c[3]})


def snap(figure, mask, height, colours, palette=None):
    """La figure sur la grille fine : (image RGB, alpha, palette)."""
    im = Image.open(figure).convert("RGB")
    m = Image.open(mask).convert("L").resize(im.size).point(lambda a: 255 if a > 128 else 0)
    box = m.getbbox()
    assert box, f"{mask} : le masque est vide"
    rgb, m = im.crop(box), m.crop(box)
    w = max(1, round(rgb.width * height / rgb.height))
    # La moyenne ne compte que les pixels de la creature : le fond ne deteint pas sur son bord.
    cover = m.resize((w, height), Image.BOX)
    sums = [ImageChops.multiply(ch, m).resize((w, height), Image.BOX) for ch in rgb.split()]
    small = Image.new("RGB", (w, height))
    px, cv, sp = small.load(), cover.load(), [s.load() for s in sums]
    for y in range(height):
        for x in range(w):
            k = cv[x, y]
            if k:
                px[x, y] = tuple(min(255, round(s[x, y] * 255 / k)) for s in sp)
    alpha = cover.point(lambda a: 255 if a >= 128 else 0)
    al = alpha.load()
    cells = [(x, y) for y in range(height) for x in range(w) if al[x, y]]
    palette = palette or own_palette([px[c] for c in cells], final=colours)
    labs = [_lab(v) for v in palette]
    memo = {}
    for c in cells:
        v = px[c]
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        px[c] = memo[v]
    return small, alpha, palette


def shadow_cells(alpha, feet_row, appui=4):
    """L'ombre posee par le code : une ellipse aplatie sous ce qui repose au sol, un peu plus large que l'appui."""
    al = alpha.load()
    feet = [x for y in range(max(0, feet_row - appui), feet_row + 1) for x in range(alpha.width) if al[x, y]]
    cx, cy = (min(feet) + max(feet)) / 2 + 0.5, feet_row + 0.5
    rx, ry = 0.674 * ((max(feet) - min(feet)) / 2 + 12), 0.674 * 6.4
    return cx, cy, rx, ry



def body_shadow(alpha, feet_row, appui=4):
    """L'ombre sous tout le corps : deux ellipses, (cx, cy, rx, ry, alpha), a la mesure de la largeur ; la plus dense d'abord."""
    cx, _, _, _ = shadow_cells(alpha, feet_row, appui)
    rx, ry = 0.42 * alpha.width, 0.064 * alpha.width
    cy = feet_row + 5 - ry  # elle finit 5 pixels sous la ligne de sol, dans la marge
    return [(cx, cy + 0.1 * ry, 0.74 * rx, 0.66 * ry, 155), (cx, cy, rx, ry, 80)]


def foot_shadow(alpha):
    """L'ombre qui suit le bord du pied, colonne par colonne : des (x, y, alpha), dense puis transparente."""
    al = alpha.load()
    low = {}
    for x in range(alpha.width):
        rows = [y for y in range(alpha.height) if al[x, y]]
        if rows:
            low[x] = rows[-1]
    cells = []
    for x, y in low.items():
        near = min(x - min(low), max(low) - x) / 24  # elle s'amincit aux deux bouts
        for k in range(1, 2 + round(9 * min(1, near))):
            cells.append((x, y + k, 155 if k <= 5 else 80))
    return cells


def puddle_shadow(alpha, feet_row, appui=4):
    """La flaque dechiree d'une creature du Vide : des (x, y), en lambeaux plats sur les bords, et des filaments qui montent."""
    cx, _, rx, _ = shadow_cells(alpha, feet_row, appui)
    half, cy, ry = rx * 1.25 + 8, feet_row + 2, 7.5
    if appui > 4:  # un bas large, pose plus haut sur les cotes : un ovale a plat sous tout l'appui
        half, ry = rx / 0.674 - 12, appui / 2 + 0.5
        cy = feet_row + 9 - appui // 2
    rnd = random.Random(7)  # toujours la meme flaque pour la meme figure
    cells = set()
    for k in range(-int(ry), int(ry) + 1):
        w = half * math.sqrt(1 - (k / (ry + 0.5)) ** 2)
        for side in (-1, 1):
            end = w * (rnd.uniform(0.72, 1.12) if appui <= 4 else rnd.uniform(0.93, 1.04))
            cells.update((math.floor(cx) + side * d, cy + k) for d in range(round(end)))
            start = end + rnd.randint(2, 6)  # un lambeau detache, au ras du sol
            if abs(k) < 5 and rnd.random() < 0.6:
                cells.update((math.floor(math.floor(cx) + side * (start + d)), cy + k) for d in range(rnd.randint(3, 11)))
    for i in range(0 if appui > 4 else 6):
        x, high = cx + (i - 2.5 + rnd.uniform(-0.25, 0.25)) / 3 * half, rnd.randint(7, 17)  # un par tranche, jamais en bouquet
        lean = rnd.uniform(-0.25, 0.25)
        for h in range(high):
            thick = 3 if h < high * 0.35 else 2 if h < high * 0.75 else 1
            cells.update((round(x + lean * h) + t, cy - h) for t in range(thick))
    return cells


def thin_pixels(alpha):
    """Les pixels opaques sans voisin opaque a gauche et a droite, ou en haut et en bas : un trait d'un pixel."""
    al = alpha.load()
    w, h = alpha.size

    def on(x, y):
        return 0 <= x < w and 0 <= y < h and al[x, y]
    return sum(1 for y in range(h) for x in range(w) if al[x, y] and
               ((not on(x - 1, y) and not on(x + 1, y)) or (not on(x, y - 1) and not on(x, y + 1))))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("figure")
    ap.add_argument("masque")
    ap.add_argument("sprite", help="le sprite a ecrire, en .aseprite")
    ap.add_argument("--appui", type=int, default=4, help="les rangées au-dessus du sol où chercher les pieds, pour centrer l'ombre : plus haut quand un pied est en retrait")
    ap.add_argument("--gabarit", help="un gabarit de l'index des gabarits : une hauteur et une largeur nommees")
    high = ap.add_mutually_exclusive_group()
    high.add_argument("--taille-h", type=int, help="la hauteur maximale, en taille de 1 a 10 (index des hauteurs)")
    high.add_argument("--hauteur", type=int, help="une hauteur maximale hors de l'echelle, en pixels d'art (= pixels d'ecran en 1080p)")
    wide = ap.add_mutually_exclusive_group()
    wide.add_argument("--taille-l", type=int, help="la largeur maximale, en taille de 1 a 10 (index des largeurs)")
    wide.add_argument("--largeur", type=int, help="une largeur maximale hors de l'echelle, en pixels d'art")
    ap.add_argument("--couleurs", type=int, default=24, help="la palette propre, apres la fusion des plus proches (24 par defaut)")
    ap.add_argument("--palette", help="un sprite .aseprite dont reprendre les couleurs : les poses d'une meme creature les partagent")
    ap.add_argument("--pieds", type=int, help="la rangee des pieds dans la creature, si une arme ou une queue descend plus bas")
    under = ap.add_mutually_exclusive_group()
    under.add_argument("--sans-ombre", action="store_true", help="un calque Ombre vide : pour une creature qui ne touche pas le sol")
    under.add_argument("--ombre-corps", action="store_true", help="une ombre large et transparente sous tout le corps : pour une grande bete")
    under.add_argument("--ombre-pied", action="store_true", help="une ombre qui suit le bord du pied : pour un corps pose a plat")
    under.add_argument("--ombre-flaque", action="store_true", help="une flaque opaque et dechiree, a filaments : pour une creature du Vide")
    a = ap.parse_args()
    given = [v is not None for v in (a.taille_h, a.hauteur, a.taille_l, a.largeur)]
    if a.gabarit:
        if any(given):
            ap.error("--gabarit donne deja la hauteur et la largeur")
        a.taille_h, a.taille_l = template(a.gabarit)
    elif not any(given):
        ap.error("il faut une boite : --gabarit, ou une hauteur, une largeur, ou les deux")
    max_h = scale_size("hauteurs.md", a.taille_h) if a.taille_h is not None else a.hauteur
    max_w = scale_size("largeurs.md", a.taille_l) if a.taille_l is not None else a.largeur
    a.hauteur, decided = fit_height(a.masque, Image.open(a.figure).size, max_h, max_w)

    small, alpha, palette = snap(a.figure, a.masque, a.hauteur, a.couleurs, sprite_palette(a.palette) if a.palette else None)
    feet_row = a.hauteur - 1 if a.pieds is None else a.pieds
    cx, cy, rx, ry = shadow_cells(alpha, feet_row, a.appui)
    puddle = puddle_shadow(alpha, feet_row, a.appui) if a.ombre_flaque else ()
    left = min([0, math.floor(cx - rx) - 1] + [x for x, _ in puddle])
    right = max([small.width, math.ceil(cx + rx) + 1] + [x + 1 for x, _ in puddle])
    below = a.hauteur - 1 - feet_row
    if below >= MARGE:
        raise SystemExit(f"la creature descend de {below} pixels sous ses pieds : le canevas n'en garde que {MARGE - 1}")
    W = right - left + 2 * BORD
    H = BORD + feet_row + 1 + MARGE
    ox, oy = BORD - left, BORD  # le sol tombe a MARGE pixels du bas

    dark = min(palette, key=lambda v: _lab(v)[0])
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sp = shadow.load()
    ellipses = body_shadow(alpha, feet_row, a.appui) if a.ombre_corps else [] if a.sans_ombre or a.ombre_pied or a.ombre_flaque else [(cx, cy, rx, ry, 255)]
    if ellipses:
        for gy in range(H):
            for gx in range(W):
                x, y = gx - ox, gy - oy
                for ex, ey, erx, ery, opacity in ellipses:
                    if math.hypot((x + 0.5 - ex) / erx, (y + 0.5 - ey) / ery) < 1:
                        sp[gx, gy] = dark + (opacity,)
                        break
    for x, y, opacity in foot_shadow(alpha) if a.ombre_pied else ():
        sp[x + ox, y + oy] = dark + (opacity,)
    for x, y in puddle:
        sp[x + ox, y + oy] = dark + (255,)
    body = small.convert("RGBA")
    body.putalpha(alpha)
    creature = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    creature.alpha_composite(body, (ox, oy))

    name = os.path.splitext(os.path.basename(a.sprite))[0]
    write(name + "_grille", [(SHADOW, shadow), (CREATURE, creature)], a.sprite, (SHADOW, CREATURE), palette)
    flat = Image.alpha_composite(shadow, creature)
    flat.save(work(f"{name}_grille.png"))
    print(f"{a.sprite} : {W} x {H}, la creature {small.width} x {a.hauteur}, {len(palette)} couleurs, "
          f"sol a {MARGE} pixels du bas ; {thin_pixels(alpha)} pixels en trait d'un pixel de large ; la {decided} a decide")


if __name__ == "__main__":
    main()
