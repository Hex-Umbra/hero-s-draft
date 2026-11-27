"""Maquette : les ennemis sans fond et sans cadre, poses sur le decor de combat.

    python maquette_sans_cadre.py <tools_dir> <decor.aseprite> <sortie.png> <marque> [<cible>]

marque : barre (l'ecusson pose sur la barre de PV), pastilles (les gemmes seules, dans la barre,
a gauche), sol (l'ecusson sous les pieds), aucune.
cible : rien, ou "cyan:<i>,<i>" et/ou "ambre:<i>" — le contour de ciblage sur la silhouette.
"""
import os
import sys

TOOLS = sys.argv[1]
sys.path.insert(0, TOOLS)
os.chdir(TOOLS)

from PIL import Image, ImageChops, ImageFilter  # noqa: E402

import decor_controle as dc  # noqa: E402
import frame_tier  # noqa: E402
from aseprite_io import read_layers  # noqa: E402

ROW = ["1:sprites/slimes/tier_1/slime.aseprite", "1:sprites/gobelin/tier_1/gobelin.aseprite",
       "1:sprites/kobold/tier_1/kobold.aseprite", "2:sprites/squelette/tier_2/squelette.aseprite",
       "3:sprites/squelette/tier_3/squelette_faucheuse.aseprite"]
U = dc.U
CYAN, AMBER = (0, 229, 255), (255, 191, 64)


def mark(tier, gems_only=False):
    """La marque du tier, prise aux calques de son cadre : l'ecusson et ses gemmes, ou les gemmes seules."""
    S, _ = frame_tier.frame(tier)
    names = [n for n in S.order if n == "Gemmes" or (not gems_only and n.endswith("cusson"))]
    out = Image.new("RGBA", (S.w, S.h), (0, 0, 0, 0))
    for n in names:
        out.alpha_composite(S.img[n])
    out = out.crop(out.getbbox())
    return out.resize((out.width * U, out.height * U), Image.NEAREST)


def creature(sprite, index):
    """Le sprite, et sa silhouette sans le calque d'ombre."""
    layers = read_layers(os.path.join(dc.ART, sprite), f"maq_sc_{index}")
    out = Image.new("RGBA", layers[0][1].size, (0, 0, 0, 0))
    body = Image.new("L", out.size, 0)
    for name, im in layers:
        out = Image.alpha_composite(out, im)
        if "mbre" not in name:
            body = ImageChops.lighter(body, im.getchannel("A"))
    return out, body.point(lambda a: 255 if a > 0 else 0)


def outline(body, color, glow):
    """Le contour de ciblage : la silhouette elargie de 2 pixels, et un halo pour la carte choisie."""
    ring = ImageChops.subtract(body.filter(ImageFilter.MaxFilter(5)), body)
    out = Image.new("RGBA", body.size, (0, 0, 0, 0))
    if glow:
        halo = body.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(5))
        out.paste(Image.new("RGBA", body.size, color + (150,)), (0, 0), ImageChops.subtract(halo, body))
    out.paste(Image.new("RGBA", body.size, color + (255,)), (0, 0), ring)
    return out


def main():
    decor, sortie, how = sys.argv[2], sys.argv[3], sys.argv[4]
    targets = {}
    for part in (sys.argv[5].split(";") if len(sys.argv) > 5 else []):
        col, idx = part.split(":")
        for i in idx.split(","):
            targets[int(i)] = col
    canvas = dc.backdrop(decor)
    dc.hero(canvas)
    dc.hand(canvas)
    x0 = dc.SCREEN[0] / 2 - dc.PITCH * (len(ROW) - 1) / 2
    for i, spec in enumerate(ROW):
        tier, sprite = spec.split(":", 1)
        tier = int(tier)
        cx = round(x0 + i * dc.PITCH)
        wx, wy = cx - 32 * U, dc.ROW_Y - 48 * U
        im, body = creature(sprite, i)
        if i in targets:
            col = CYAN if targets[i] == "cyan" else AMBER
            canvas.alpha_composite(outline(body, col, targets[i] == "ambre"), (wx, wy))
        canvas.alpha_composite(im, (wx, wy))
        state = dc.STATES[i % len(dc.STATES)]
        bar_top = wy - 29 * U
        dc.bar(canvas, wx - 12 * U, bar_top, 88 * U, state["hp"], state["pct"], state.get("armor"), state.get("veil", 0))
        dc.tab(canvas, "left", wx - 12 * U, wy - U, state.get("left", []))
        dc.tab(canvas, "right", wx + 76 * U, wy - U, state.get("right", []))
        if how == "barre":
            m = mark(tier)
            canvas.alpha_composite(m, (cx - m.width // 2, bar_top + 13 * U - 2))
        elif how == "pastilles":
            m = mark(tier, gems_only=True)
            canvas.alpha_composite(m, (wx - 12 * U - m.width - 3 * U, bar_top + (13 * U - m.height) // 2))
        elif how == "sol":
            m = mark(tier)
            canvas.alpha_composite(m, (cx - m.width // 2, wy + 96 * U + 3 * U))
    canvas.convert("RGB").save(sortie)
    print(sortie)


if __name__ == "__main__":
    main()
