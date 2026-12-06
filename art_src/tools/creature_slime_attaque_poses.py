"""L'essai d'animation d'attaque du Slime (07/12/2026) : les poses cles, deformees par le code depuis
la figure retenue. Le slime se tasse les yeux fermes, pousse une bosse au sommet, l'etire en boule sur
un col, la lache (le moteur prend le relais par une particule), puis rebondit.
Recit et resultats : art_src/docs/exemples/essai_animation_slime.md.

    python creature_slime_attaque_poses.py <sortie/> [--figure <figure.png>] [--masque <masque.png>]

La figure et le masque sont ceux du Slime livre par defaut ; ils sont lus, jamais modifies. Le canevas
s'elargit de SIDE pixels de fond de chaque cote, la pose tassee depassant les 1024 px de la figure.
Chaque pose ecrit <nom>.png (la figure deformee, sur le fond de la figure), <nom>_masque.png, et, quand
elle ajoute de la matiere (la boule), <nom>_zone.png : la boule et son col, elargis de GROW pixels pour
prendre leur trait, la zone qu'on peut faire repeindre a Z-Image (creature_anim_hybride.py).
poses.json donne l'ordre et la duree de chaque pose.

Chaque pose est d'abord une deformation inverse (pour chaque pixel de sortie, ou le lire dans la figure) :
  1. l'ecrasement global (sx, sy), la base posee au sol, le centre fixe ;
  2. le creux : le haut du dome, dans chaque colonne, se deplace de A * gauss(x) (A negatif le creuse,
     positif le monte), etire jusqu'a la profondeur yk, au-dessus des yeux.
Puis, selon la pose, les yeux fermes (close_eyes) et la boule au sommet (ball).
"""
import argparse
import json
import math
import os

from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SLIME = os.path.join(HERE, "..", "sprites", "slimes", "tier_1")
GROW = 16  # la zone de la boule deborde de son trait, sans descendre plus bas sous le haut du corps

POSES = [
    # nom, sx, sy, creux A (px, negatif), sigma, boule (rayon, hauteur du centre au-dessus du haut, demi-col),
    # yeux fermes, duree (ms)
    ("f0_repos", 1.00, 1.00, 0, 120, None, False, 220),
    ("f1_tasse", 1.20, 0.72, 0, 120, None, True, 240),
    ("f2_bosse", 0.92, 1.10, 0, 120, (66, 10, 0), False, 90),
    ("f3_etire", 0.82, 1.24, 0, 120, (76, 105, 32), False, 110),
    ("f4_lache", 1.07, 0.90, -40, 150, None, False, 90),
    ("f5_rebond", 0.98, 1.04, 0, 120, None, False, 130),
]
OUTLINE = 8  # l'epaisseur du trait de la figure : une case de la grille de generation
SIDE = 104   # pixels de fond ajoutes a gauche et a droite : 1232 de large, un multiple de 16


def geometry(mask, w, h):
    tops = [h] * w
    top, ground = h, 0
    for x in range(w):
        for y in range(h):
            if mask[x, y]:
                tops[x] = y
                break
    for x in range(w):
        for y in range(h - 1, -1, -1):
            if mask[x, y]:
                ground = max(ground, y)
                break
    top = min(tops)
    near = [x for x in range(w) if tops[x] <= top + 12]
    return tops, top, ground, sum(near) / len(near)


def outline_colour(fig, mask, w, h):
    """La couleur du trait : la plus frequente des pixels de bord du masque."""
    count = {}
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            if mask[x, y] and not all(0 <= x + dx < w and 0 <= y + dy < h and mask[x + dx, y + dy]
                                      for dx, dy in ((4, 0), (-4, 0), (0, 4), (0, -4))):
                count[fig[x, y]] = count.get(fig[x, y], 0) + 1
    return max(count, key=count.get)


def ball(rgb, m, cx, radius, lift, half_neck, ink):
    """La boule au sommet : le haut du dome recopie en sphere, agrandi, au-dessus de lui ; un col la relie.
    Puis le trait refait autour de la boule et du col, et nulle part ailleurs."""
    w, h = rgb.size
    src, srm = rgb.copy().load(), m.copy().load()
    po, pm = rgb.load(), m.load()
    top = min(y for y in range(h) for x in range(int(cx) - 4, int(cx) + 5) if srm[x, y])
    cy = top - lift
    depth = 230  # la calotte du dome, au-dessus des yeux, qui se reduit dans la boule

    def chord(row):
        xs = [x for x in range(w) if srm[x, row]]
        return xs[0], xs[-1]

    def from_cap(u, v):
        """u dans [-1, 1] sur la largeur, v dans [0, 1] du haut vers le bas de la calotte."""
        row = round(top + v * depth)
        left, right = chord(row)
        return src[round(left + (u + 1) / 2 * (right - left)), row]

    flare = 2.4  # le col s'evase en touchant le dome : une goutte, pas une tige
    region = (int(cx - radius - half_neck * flare - OUTLINE * 2), int(cy - radius - OUTLINE * 2),
              int(cx + radius + half_neck * flare + OUTLINE * 2), int(top + OUTLINE * 3))
    for y in range(max(0, region[1]), min(h, region[3])):
        for x in range(max(0, region[0]), min(w, region[2])):
            dx, dy = x - cx, y - cy
            if dx * dx + dy * dy <= radius * radius:
                half = math.sqrt(radius * radius - dy * dy)
                po[x, y], pm[x, y] = from_cap(dx / max(half, 1), (dy + radius) / (2 * radius)), 255
            elif half_neck and cy <= y <= top + OUTLINE * 2:
                t = (y - cy) / max(top + OUTLINE * 2 - cy, 1)
                half = half_neck * (1 + (flare - 1) * t ** 2)
                if abs(dx) <= half:
                    po[x, y], pm[x, y] = from_cap(dx / half * 0.5, 1.0), 255
    snapshot = m.copy().load()
    for y in range(max(0, region[1]), min(h, region[3])):
        for x in range(max(0, region[0]), min(w, region[2])):
            if snapshot[x, y] and any(not (0 <= x + ox < w and 0 <= y + oy < h) or not snapshot[x + ox, y + oy]
                                      for ox, oy in ((OUTLINE, 0), (-OUTLINE, 0), (0, OUTLINE), (0, -OUTLINE),
                                                     (6, 6), (-6, 6), (6, -6), (-6, -6))):
                po[x, y] = ink


def close_eyes(rgb, m, ink, dark=60, inset=40):
    """Ferme les yeux : chaque oeil (une tache sombre loin du bord) est recouvert par la gelee qui
    l'entoure, interpolee entre sa gauche et sa droite, puis barre d'un trait de l'epaisseur du contour
    (une case), un peu plus large que l'oeil, au bas de l'oeil."""
    w, h = rgb.size
    px, pm = rgb.load(), m.load()

    def deep(x, y):
        return all(0 <= x + dx < w and 0 <= y + dy < h and pm[x + dx, y + dy]
                   for dx, dy in ((inset, 0), (-inset, 0), (0, inset), (0, -inset)))

    seen, eyes = set(), []
    for y in range(h):
        for x in range(w):
            if (x, y) in seen or not pm[x, y] or sum(px[x, y]) / 3 >= dark or not deep(x, y):
                continue
            stack, blob = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                blob.append((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if (nx, ny) not in seen and 0 <= nx < w and 0 <= ny < h and pm[nx, ny] \
                            and sum(px[nx, ny]) / 3 < dark:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            bw = max(p[0] for p in blob) - min(p[0] for p in blob)
            bh = max(p[1] for p in blob) - min(p[1] for p in blob)
            if len(blob) > 400 and bw < 120 and bh < 160 and bh >= bw * 0.8:  # un ovale debout, pas une ombre
                eyes.append(blob)
    eyes = sorted(eyes, key=len)[-2:]
    assert len(eyes) == 2, f"{len(eyes)} yeux trouves"
    for blob in eyes:
        x0, x1 = min(p[0] for p in blob) - 4, max(p[0] for p in blob) + 4
        y0, y1 = min(p[1] for p in blob) - 4, max(p[1] for p in blob) + 4
        for y in range(y0, y1 + 1):
            a, b = px[x0 - 8, y], px[x1 + 8, y]
            for x in range(x0, x1 + 1):
                t = (x - x0) / (x1 - x0)
                px[x, y] = tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))
        line_y = round(y0 + 0.62 * (y1 - y0))
        for y in range(line_y - OUTLINE // 2, line_y + OUTLINE // 2):
            for x in range(x0 - 8, x1 + 9):
                px[x, y] = ink
        print("  oeil ferme", (x0, y0, x1, y1))


def warp(fig, mask, size, geo, sx, sy, A, sigma):
    w, h = size
    tops, top, ground, cx = geo
    bg = fig[5, 5]
    rgb = Image.new("RGB", size, bg)
    m = Image.new("L", size, 0)
    po, pm = rgb.load(), m.load()
    yk = top + 0.30 * (ground - top)  # au-dessus des yeux
    for y in range(h):
        y1 = ground - (ground - y) / sy
        for x in range(w):
            x1 = cx + (x - cx) / sx
            y2 = y1
            if A:
                xi = min(w - 1, max(0, round(x1)))
                t0 = tops[xi]
                if t0 < yk:
                    T = t0 - A * math.exp(-((x1 - cx) / sigma) ** 2)
                    if T <= y1 <= yk:
                        y2 = t0 + (y1 - T) * (yk - t0) / max(yk - T, 1e-3)
                    elif y1 < T:
                        y2 = t0 - (T - y1)
            xs, ys = round(x1), round(y2)
            if 0 <= xs < w and 0 <= ys < h and mask[xs, ys]:
                po[x, y] = fig[xs, ys]
                pm[x, y] = 255
    return rgb, m


def zone(body, with_ball):
    """La matiere neuve : le masque avec la boule moins celui du corps, elargi de GROW, coupe GROW
    pixels sous le haut du corps."""
    added = Image.composite(Image.new("L", body.size, 0), with_ball, body)
    added = added.filter(ImageFilter.MaxFilter(2 * GROW + 1))
    cut = Image.new("L", body.size, 0)
    cut.paste(255, (0, 0, body.width, body.getbbox()[1] + GROW))
    return Image.composite(added, Image.new("L", body.size, 0), cut)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--figure", default=os.path.join(SLIME, "slime_figure.png"))
    ap.add_argument("--masque", default=os.path.join(SLIME, "slime_masque.png"))
    a = ap.parse_args()
    out = a.sortie
    os.makedirs(out, exist_ok=True)
    src = Image.open(a.figure).convert("RGB")
    im = Image.new("RGB", (src.width + 2 * SIDE, src.height), src.getpixel((5, 5)))
    im.paste(src, (SIDE, 0))
    mk = Image.new("L", im.size, 0)
    mk.paste(Image.open(a.masque).convert("L").resize(src.size).point(lambda v: 255 if v > 128 else 0), (SIDE, 0))
    fig, mask = im.load(), mk.load()
    geo = geometry(mask, *im.size)
    ink = outline_colour(fig, mask, *im.size)
    print("haut", geo[1], "sol", geo[2], "centre", round(geo[3]), "trait", ink)
    meta = []
    for name, sx, sy, A, sigma, knob, shut, ms in POSES:
        rgb, m = warp(fig, mask, im.size, geo, sx, sy, A, sigma)
        if shut:
            close_eyes(rgb, m, ink)
        if knob:
            body = m.copy()
            ball(rgb, m, geo[3], *knob, ink)
            zone(body, m).save(os.path.join(out, f"{name}_zone.png"))
        rgb.save(os.path.join(out, f"{name}.png"))
        m.save(os.path.join(out, f"{name}_masque.png"))
        meta.append(dict(nom=name, duree=ms))
        print(name, m.getbbox())
    with open(os.path.join(out, "poses.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=1)


if __name__ == "__main__":
    main()
