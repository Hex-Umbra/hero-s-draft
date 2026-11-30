"""Maquette : sans fond ni cadre, le tier autour de la barre de PV, les alterations sous la creature,
et le heros detoure lui aussi.

    python maquette_barre.py <tools_dir> <decor.aseprite> <sortie.png> <paladin_detoure.png> [cibles] [--tiers]

cibles : "cyan:0,1;ambre:3". --tiers ecrit a la place une planche des cinq barres, agrandie.
"""
import math
import os
import sys

TOOLS = sys.argv[1]
sys.path.insert(0, TOOLS)
os.chdir(TOOLS)

from PIL import Image, ImageChops, ImageDraw, ImageFilter  # noqa: E402

import decor_controle as dc  # noqa: E402
import frame_tier as ft  # noqa: E402
from aseprite_io import read_layers  # noqa: E402

ROW = ["1:sprites/slimes/tier_1/slime.aseprite", "1:sprites/gobelin/tier_1/gobelin.aseprite",
       "1:sprites/kobold/tier_1/kobold.aseprite", "2:sprites/squelette/tier_2/squelette.aseprite",
       "3:sprites/squelette/tier_3/squelette_faucheuse.aseprite"]
U = dc.U
BAR = (88, 14)                      # la barre, en pixels de cadre
BORDER = {1: 12, 2: 14, 3: 16, 4: 19, 5: 24}
CYAN, AMBER = (0, 229, 255), (255, 191, 64)


class BarFrame(ft.Frame):
    """Le cadre de tier, avec la barre de PV pour fenetre."""

    def __init__(self, tier):
        self.t, self.b = tier, BORDER[tier]
        self.W, self.H = BAR[0] + 2 * self.b, BAR[1] + 2 * self.b
        self.x0 = self.y0 = self.b
        self.x1, self.y1 = self.b + BAR[0] - 1, self.b + BAR[1] - 1
        self.cx, self.cy = self.b + BAR[0] / 2 - 0.5, self.b + BAR[1] / 2 - 0.5
        self.layers = {n: [] for n in ft.ORDER}


def bar_frame(tier):
    """frame_tier.frame, recentre sur la barre : la ronce, ses pousses, ses baies, l'ecusson et les gemmes."""
    f, t = BarFrame(tier), tier
    x0 = f.x0
    if t == 1:
        lx, ly, top, left = ft.corner(f, "Ronce", ft.MAIN, 0.45, 3.5, 9, 2, leaves=True)
    elif t == 2:
        lx, ly, top, left = ft.corner(f, "Ronce", ft.MAIN, 0.75, 4.5, 8, 3, interlace=True, leaves=True, reach_top=0.55)
        ft.corner(f, "Pousses", ft.OTHER, 0.25, 2.8, 9, 2, reach_top=0.55)
    elif t == 3:
        lx, ly, top, left = ft.corner(f, "Ronce", ft.MAIN, 0.9, 5.5, 7, 4, interlace=True)
        ft.corner(f, "Pousses", ft.OTHER, 0.55, 4.0, 8, 3, interlace=True)
    else:
        ring = dict(reach=1.0, r=ft.by(t, 0, 0, 0, 6.0, 6.5), every=ft.by(t, 0, 0, 0, 7, 8), length=ft.by(t, 0, 0, 0, 5, 8),
                    interlace=True, braid=True, hook=(t == 5))
        lx, ly, top, left = ft.corner(f, "Ronce", ft.MAIN, **ring)
        ft.corner(f, "Pousses", ft.OTHER, **ring)
    if t >= 4:  # les fleurons, au bout de la barre
        d, m = f.mat("Fleurons")
        cy, dm = f.cy, ft.by(t, 0, 0, 0, 9, 12)
        ft.leaf(d, x0 - 2, cy, math.pi, dm)
        ft.mirror(m, vy=False)
    if t >= 3:
        pts = {(lx, f.H - 2 - ly), (f.W - 2 - lx, ly)}
        if t >= 4:
            pts |= {(lx, ly), (f.W - 2 - lx, f.H - 2 - ly)}
        d, _ = f.mat("Baies", ft.BERRY)
        for x, y in sorted(pts):
            d.rectangle([x, y, x + 1, y + 1], fill=255)
    d, m = f.mat("Écusson")
    y, w = f.b - 6, ft.by(t, 5, 9, 11, 14, 17)
    ft.stroke(d, [(f.cx - 0.5, y - 5), (f.cx - w, y), (f.cx - 0.5, y + 5)], 1)
    if t >= 2:
        ft.stroke(d, ft.spiral(f.cx - w - 2.5, y - 1, 2, 0.7, 0, -1), 1)
    if t >= 3:
        ft.thorn(d, f.cx - 0.5, y - 5, 0, -1, ft.by(t, 0, 0, 4, 5, 6))
    if t >= 4:
        ft.thorn(d, f.cx - 6, y - 2, -0.5, -1, ft.by(t, 0, 0, 0, 4, 5))
    if t == 5:
        ft.thorn(d, f.cx - 11, y - 1, -0.8, -1, 5)
        ft.thorn(d, f.cx - 16, y, -1, -0.6, 4)
    ft.mirror(m, vy=False)
    d, _ = f.mat("Gemmes", ft.GEMS[t])
    left_x = round(f.cx - 1.5) - 3 * (t - 1)
    for k in range(t):
        d.rectangle([left_x + 6 * k, f.b - 8, left_x + 6 * k + 3, f.b - 6], fill=255)
    out = Image.new("RGBA", (f.W, f.H), (0, 0, 0, 0))
    for n in ft.ORDER:
        if f.layers[n]:
            out.alpha_composite(f.render(n))
    return out.resize((f.W * U, f.H * U), Image.NEAREST), f.b


def creature(sprite, index):
    layers = read_layers(os.path.join(dc.ART, sprite), f"maq_b_{index}")
    out = Image.new("RGBA", layers[0][1].size, (0, 0, 0, 0))
    body = Image.new("L", out.size, 0)
    for name, im in layers:
        out = Image.alpha_composite(out, im)
        if "mbre" not in name:
            body = ImageChops.lighter(body, im.getchannel("A"))
    return out, body.point(lambda a: 255 if a > 0 else 0)


def outline(body, color, glow):
    ring = ImageChops.subtract(body.filter(ImageFilter.MaxFilter(5)), body)
    out = Image.new("RGBA", body.size, (0, 0, 0, 0))
    if glow:
        halo = body.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(5))
        out.paste(Image.new("RGBA", body.size, color + (150,)), (0, 0), ImageChops.subtract(halo, body))
    out.paste(Image.new("RGBA", body.size, color + (255,)), (0, 0), ring)
    return out


def statuses(canvas, cx, top, bonus, malus):
    """Les alterations sous la creature, sans languette : les bonus a gauche, les malus a droite."""
    d = ImageDraw.Draw(canvas)
    icons, values = dc.font(13 * U, "seguiemj.ttf"), dc.font(9 * U)
    items = [(e, True) for e in bonus] + [(e, False) for e in malus]
    if not items:
        return
    step, gap = 26 * U, 8 * U if bonus and malus else 0
    width = step * len(items) + gap
    x = cx - width / 2
    for k, ((icon, value, color), is_bonus) in enumerate(items):
        if not is_bonus and k == len(bonus):
            x += gap
        ix = x + step / 2
        d.text((ix, top + 8 * U), icon, font=icons, embedded_color=True, anchor="mm")
        vx, vy = ix + 7 * U, top + 15 * U
        for ox, oy in ((-2, 0), (2, 0), (0, -2), (0, 2), (-2, -2), (2, 2), (-2, 2), (2, -2)):
            d.text((vx + ox, vy + oy), value, font=values, fill=(10, 8, 14, 255), anchor="mm")
        d.text((vx, vy), value, font=values, fill=color + (255,), anchor="mm")
        x += step


def hero(canvas, path):
    im = Image.open(path).convert("RGBA")
    h = 268
    im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    shadow = Image.new("RGBA", (im.width + 40, 30), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse([0, 4, shadow.width - 1, 26], fill=(0, 0, 0, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))
    feet = 688
    canvas.alpha_composite(shadow, (dc.SCREEN[0] // 2 - shadow.width // 2, feet - 16))
    canvas.alpha_composite(im, (dc.SCREEN[0] // 2 - im.width // 2, feet - h))


def enemy_bar(canvas, cx, bar_top, tier, state):
    frame, b = bar_frame(tier)
    left = cx - 44 * U
    dc.bar(canvas, left, bar_top, 88 * U, state["hp"], state["pct"], state.get("armor"), state.get("veil", 0))
    canvas.alpha_composite(frame, (left - b * U, bar_top - b * U))


def tiers_board(decor, sortie):
    """Les cinq barres, du tier 1 au tier 5, sur un morceau du decor, agrandies deux fois."""
    canvas = dc.backdrop(decor).crop((0, 0, 1920, 200))
    for i, t in enumerate(range(1, 6)):
        enemy_bar(canvas, 210 + i * 375, 80, t, dc.STATES[i % 4])
    canvas.convert("RGB").save(sortie)
    canvas.resize((3840, 400), Image.NEAREST).convert("RGB").save(sortie.replace(".png", "_x2.png"))


def main():
    decor, sortie, paladin = sys.argv[2], sys.argv[3], sys.argv[4]
    if "--tiers" in sys.argv:
        tiers_board(decor, sortie)
        return
    targets = {}
    for part in (sys.argv[5].split(";") if len(sys.argv) > 5 and sys.argv[5] else []):
        col, idx = part.split(":")
        for i in idx.split(","):
            targets[int(i)] = col
    canvas = dc.backdrop(decor)
    hero(canvas, paladin)
    dc.hand(canvas)
    x0 = dc.SCREEN[0] / 2 - dc.PITCH * (len(ROW) - 1) / 2
    for i, spec in enumerate(ROW):
        tier, sprite = spec.split(":", 1)
        tier = int(tier)
        cx = round(x0 + i * dc.PITCH)
        wx, wy = cx - 32 * U, dc.ROW_Y - 48 * U
        im, body = creature(sprite, i)
        if i in targets:
            canvas.alpha_composite(outline(body, CYAN if targets[i] == "cyan" else AMBER, targets[i] == "ambre"), (wx, wy))
        canvas.alpha_composite(im, (wx, wy))
        state = dc.STATES[i % len(dc.STATES)]
        enemy_bar(canvas, cx, wy - 22 * U, tier, state)
        statuses(canvas, cx, wy + 96 * U + 2 * U, state.get("left", []), state.get("right", []))
    canvas.convert("RGB").save(sortie)
    print(sortie)


if __name__ == "__main__":
    main()
