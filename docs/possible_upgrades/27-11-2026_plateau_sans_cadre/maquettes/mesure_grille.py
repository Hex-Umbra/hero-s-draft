"""Mesures en lecture seule : sprites livres (via Aseprite) et figures Z-Image mises sur la grille fine x1."""
import math
import os
import sys
from collections import deque

TOOLS = sys.argv[1]
OUT = sys.argv[2]
os.environ["ART_WORK"] = os.path.join(OUT, "work")
sys.path.insert(0, TOOLS)
from PIL import Image  # noqa: E402

import aseprite_io  # noqa: E402
from creature_layers import _lab, own_palette  # noqa: E402

SP = os.path.join(TOOLS, "..", "sprites")
COMFY = os.path.join(TOOLS, ".work", "comfy")
CREATURES = [
    ("slime", f"{SP}/slimes/tier_1/slime.aseprite", f"{SP}/slimes/tier_1/slime_figure.png"),
    ("gobelin", f"{SP}/gobelin/tier_1/gobelin.aseprite", f"{SP}/gobelin/tier_1/gobelin_figure.png"),
    ("kobold", f"{SP}/kobold/tier_1/kobold.aseprite", f"{SP}/kobold/tier_1/kobold_figure.png"),
    ("squelette", f"{SP}/squelette/tier_2/squelette.aseprite", f"{COMFY}/test_squelette_z_libre_s415857.png"),
    ("faucheuse", f"{SP}/squelette/tier_3/squelette_faucheuse.aseprite", f"{COMFY}/test_faucheuse_z_libre_s164670.png"),
]


def flatten(layers, skip=()):
    flat = Image.new("RGBA", layers[0][1].size, (0, 0, 0, 0))
    for n, im in layers:
        if n not in skip:
            flat = Image.alpha_composite(flat, im)
    return flat


def stats(im):
    a = im.getchannel("A")
    px = [p[:3] for p in im.get_flattened_data() if p[3]]
    return dict(size=im.size, bbox=a.getbbox(), opaque=len(px), colours=len(set(px)))


def mask_by_border(im, thr=18):
    """Masque approche (pas BiRefNet) : le fond est ce qui touche le bord a moins de thr en Lab de la mediane du bord."""
    w, h = im.size
    px = im.load()
    border = [px[x, 0] for x in range(w)] + [px[x, h - 1] for x in range(w)] + [px[0, y] for y in range(h)] + [px[w - 1, y] for y in range(h)]
    border.sort(key=lambda c: sum(c))
    bg = _lab(border[len(border) // 2])
    small = im.resize((w // 2, h // 2), Image.BOX)
    sp = small.load()
    sw, sh = small.size
    lab = {}
    seen = set()
    q = deque()
    for x in range(sw):
        q.extend([(x, 0), (x, sh - 1)])
    for y in range(sh):
        q.extend([(0, y), (sw - 1, y)])
    while q:
        c = q.popleft()
        if c in seen or not (0 <= c[0] < sw and 0 <= c[1] < sh):
            continue
        v = sp[c]
        if v not in lab:
            lab[v] = _lab(v)
        if math.dist(lab[v], bg) > thr:
            continue
        seen.add(c)
        q.extend([(c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)])
    m = Image.new("L", (sw, sh), 255)
    mp = m.load()
    for c in seen:
        mp[c] = 0
    return m.resize((w, h), Image.NEAREST)


def snap_x1(path, art_h, colours):
    im = Image.open(path).convert("RGB")
    m = mask_by_border(im)
    box = m.getbbox()
    rgb, m = im.crop(box), m.crop(box)
    art_w = round(rgb.width * art_h / rgb.height)
    small = rgb.resize((art_w, art_h), Image.BOX)
    alpha = m.resize((art_w, art_h), Image.BOX).point(lambda a: 255 if a >= 128 else 0)
    px, al = small.load(), alpha.load()
    cells = [(x, y) for y in range(art_h) for x in range(art_w) if al[x, y]]
    before = len({px[c] for c in cells})
    palette = own_palette([px[c] for c in cells], final=colours)
    labs = [_lab(v) for v in palette]
    memo = {}
    for c in cells:
        v = px[c]
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        px[c] = memo[v]
    out = small.convert("RGBA")
    out.putalpha(alpha)
    return out, dict(src=im.size, crop=rgb.size, art=(art_w, art_h), factor=rgb.height / art_h, opaque=len(cells),
                     colours_before_palette=before, palette=len(palette), used=len({px[c] for c in cells}))


def isolated_share(im):
    p = im.load()
    w, h = im.size
    cells = [(x, y) for y in range(h) for x in range(w) if p[x, y][3]]
    iso = 0
    for x, y in cells:
        same = any(0 <= x + dx < w and 0 <= y + dy < h and p[x + dx, y + dy][3] and p[x + dx, y + dy][:3] == p[x, y][:3]
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        iso += not same
    return iso / max(1, len(cells))


for name, ase, fig in CREATURES:
    layers = aseprite_io.read_layers(ase, f"lu_{name}")
    flat = flatten(layers)
    body = flatten(layers, skip=("Ombre",))
    s, b = stats(flat), stats(body)
    bb = b["bbox"]
    print(f"\n== {name}: calques {[n for n, _ in layers]}")
    print(f"  livre : canevas {s['size']}, bbox tout {s['bbox']}, corps bbox {bb} -> {bb[2]-bb[0]} x {bb[3]-bb[1]} px d'art, "
          f"{b['opaque']} pixels opaques (corps), {s['colours']} couleurs, isoles {isolated_share(flat):.1%}")
    art_h = 2 * (bb[3] - bb[1])
    for col in (24, 12):
        out, st = snap_x1(fig, art_h, col)
        out.save(os.path.join(OUT, f"{name}_x1_c{col}.png"))
        print(f"  x1 c{col} depuis {os.path.basename(fig)} : {st} ; isoles {isolated_share(out):.1%}")
    flat.save(os.path.join(OUT, f"{name}_livre.png"))
