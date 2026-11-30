"""Maquette : les ennemis avec et sans fond de fenetre, sur le decor de combat.

    python maquette_sans_fond.py <tools_dir> <decor.aseprite> <sortie_prefixe> <variante>

variante : fenetre (aujourd'hui), nu (le sprite sur le decor, dans le cadre),
voile (le sprite sur le decor, un voile sombre degrade dans la fenetre).
"""
import glob
import os
import sys

TOOLS = sys.argv[1]
sys.path.insert(0, TOOLS)
os.chdir(TOOLS)

from PIL import Image, ImageDraw, ImageFilter  # noqa: E402

import decor_controle as dc  # noqa: E402

ROW = ["1:sprites/slimes/tier_1/slime.aseprite", "1:sprites/gobelin/tier_1/gobelin.aseprite",
       "1:sprites/kobold/tier_1/kobold.aseprite", "2:sprites/squelette/tier_2/squelette.aseprite",
       "3:sprites/squelette/tier_3/squelette_faucheuse.aseprite"]


def veil(size):
    """Un voile sombre, plus dense en bas : un sol suggere, sans dessin."""
    w, h = size
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    px = out.load()
    for y in range(h):
        t = y / (h - 1)
        a = round(40 + 110 * t * t)
        for x in range(w):
            px[x, y] = (12, 10, 18, a)
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w - 1, h - 1], 10, fill=255)
    m = m.filter(ImageFilter.GaussianBlur(6))
    out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", size, 0), m))
    return out


def card(tier, sprite, window, index, mode):
    (W, H), b = dc.TIERS[tier]
    creature = dc.flat(os.path.join(dc.ART, sprite), f"maq_ennemi_{index}")
    if mode == "fenetre":
        inner = Image.alpha_composite(dc.flat(window, f"maq_fond_{index}"), creature)
    elif mode == "voile":
        inner = Image.alpha_composite(veil(creature.size), creature)
    else:
        inner = creature
    out = Image.new("RGBA", (W * dc.U, H * dc.U), (0, 0, 0, 0))
    out.paste(inner, (b * dc.U, b * dc.U))
    out.alpha_composite(dc.tier_frame(tier).resize(out.size, Image.NEAREST))
    return out


def main():
    decor, prefix, mode = sys.argv[2], sys.argv[3], sys.argv[4]
    windows = sorted(glob.glob(os.path.join(dc.ART, "fonds", "forest", "*.aseprite")))
    canvas = dc.backdrop(decor)
    dc.hero(canvas)
    dc.hand(canvas)
    x0 = dc.SCREEN[0] / 2 - dc.PITCH * (len(ROW) - 1) / 2
    for i, spec in enumerate(ROW):
        tier, sprite = spec.split(":", 1)
        image = card(int(tier), sprite, windows[i % len(windows)], i, mode)
        dc.enemy(canvas, image, int(tier), round(x0 + i * dc.PITCH), dc.STATES[i % len(dc.STATES)])
    canvas = canvas.convert("RGB")
    canvas.save(prefix + ".png")
    canvas.crop((0, 0, 1920, 560)).save(prefix + "_rangee.png")
    print(prefix, mode)


if __name__ == "__main__":
    main()
