"""Q11 et Q13, deuxieme passe (27/11/2026) : la barre sans ronce, et quatre places pour les statuts.

    python maquette_statuts.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Q11 : le proprietaire retire la ronce, qui cache le haut du sprite ; la barre garde ses gemmes et leur ecusson, et se
pose toujours au-dessus du pixel opaque le plus haut. Q9 : la reduction en jeu, a l'affichage, est acceptee ; le
sprite garde sa taille ×1. Q13 : trois statuts, les malus d'abord, puis « +N » ; au survol, les autres apparaissent.
Quatre places sont comparees :
  pieds    : en ligne sous les pieds (la place des maquettes precedentes)
  barre    : en ligne entre la barre et la tete, la barre remontee d'une ligne d'icones
  bout     : en ligne au bout droit de la barre
  flanc    : en colonne contre le flanc droit de la creature, comme les languettes du heros

Ecrit <sortie>_gros_plans.png (le Squelette a cinq statuts, au repos et au survol, a chaque place) et
<sortie>_six_<place>.png (six ennemis, plusieurs charges de statuts, a chaque place). C'est une maquette, pas le jeu.
"""
import sys

import maquette_placement as mp  # noqa: E402  (lit sys.argv[1] comme dossier des outils)
from PIL import Image, ImageDraw

mi, mb, dc = mp.mi, mp.mb, mp.dc
ft = mb.ft
U = mb.U
KEEP = ("Écusson", "Gemmes")
STEP = 46           # d'une icone a la suivante
PLACES = ("pieds", "barre", "bout", "flanc")
NAMES = dict(pieds="Sous les pieds", barre="Entre la barre et la tête", bout="Au bout de la barre", flanc="Contre le flanc")


def _gems_only(self, layer):
    """La ronce retiree : seuls l'ecusson et les gemmes du tier restent peints."""
    img = ft.Frame.render(self, layer)
    return img if layer in KEEP else Image.new("RGBA", img.size, (0, 0, 0, 0))


mb.BarFrame.render = _gems_only


def item(d, x, y, entry):
    icon, value, col = entry
    d.text((x, y), icon, font=dc.font(22, "seguiemj.ttf"), embedded_color=True, anchor="mm")
    mi.outlined(d, (x + 13, y + 13), value, mi.f(16), col + (255,), stroke=2)


def badge(d, x, y, n):
    d.rounded_rectangle([x, y - 11, x + 38, y + 11], 11, fill=(20, 20, 30, 240), outline=mi.GOLD + (255,), width=2)
    mi.outlined(d, (x + 19, y), f"+{n}", mi.f(14), mi.AMBER + (255,), stroke=2)


def panel(d, box):
    d.rounded_rectangle(box, 8, fill=(20, 20, 30, 235), outline=mi.GOLD + (255,), width=2)


def statuses(canvas, place, g, state, opened):
    """Les statuts d'une creature a la place donnee. g : sa geometrie (pieds, barre, corps)."""
    items = state.get("right", []) + state.get("left", [])
    if not items:
        return
    shown, rest = items[:3], items[3:]
    d = ImageDraw.Draw(canvas)
    if place == "flanc":
        x, y0 = g["body_right"] + 22, g["head"] + 30
        pts = [(x, y0 + k * STEP) for k in range(len(shown))]
        more = (x - 19, pts[-1][1] + 34)
        drawer = [(x, more[1] + 24 + 10 + k * STEP) for k in range(len(rest))]
        box = (x - 24, more[1] + 18, x + 34, more[1] + 18 + STEP * len(rest) + 8)
    else:
        if place == "pieds":
            cx, y = g["fx"], g["fy"] + 22
        elif place == "barre":
            cx, y = g["fx"], g["bar_bottom"] + 22
        else:  # bout
            cx, y = g["bar_right"] + 14 + STEP * len(shown) / 2, g["bar_mid"]
        x0 = cx - STEP * (len(shown) - 1) / 2
        pts = [(x0 + k * STEP, y) for k in range(len(shown))]
        more = (pts[-1][0] + 26, y + (0 if place == "bout" else 22))
        if place == "bout":
            more = (pts[-1][0] + 28, y)
        w = STEP * len(rest)
        top = y + 36
        drawer = [(cx - STEP * (len(rest) - 1) / 2 + k * STEP, top + 22) for k in range(len(rest))]
        box = (cx - w / 2 - 6, top, cx + w / 2 + 10, top + 46)
    for p, e in zip(pts, shown):
        item(d, *p, e)
    if rest:
        badge(d, *more, len(rest))
        if opened:
            panel(d, box)
            for p, e in zip(drawer, rest):
                item(d, *p, e)


def board(canvas, specs, place, report=None):
    spots, how = mp.place(specs, "reduire")
    order = sorted(range(len(specs)), key=lambda i: spots[i][1])
    for i in order:
        s, (fx, fy, k, _) = specs[i], spots[i]
        im = s["im"]
        if k != 1.0:
            im = im.resize((round(im.width * k), round(im.height * k)), Image.NEAREST)
        ground = round((s["im"].height - mi.MARGE - 1) * k)
        left, top = round(fx - im.width / 2), round(fy - ground)
        canvas.alpha_composite(im, (left, top))
        bx0, by0, bx1, _ = im.getchannel("A").getbbox()
        head = top + by0
        lift = STEP if place == "barre" else 0       # la barre remonte d'une ligne d'icones
        bar_top = head - 26 - 14 - lift
        mb.enemy_bar(canvas, round(fx), bar_top, s["tier"], s["state"])
        mi.intent_pip(canvas, round(fx), bar_top - 44, s["intent"], True)
        s["geo"] = dict(fx=round(fx), fy=round(fy), head=head, bar_top=bar_top, bar_mid=bar_top + 13, bar_bottom=bar_top + 26,
                        bar_right=round(fx) + 88, body_right=left + bx1, box=(left, bar_top - 60, left + im.width, round(fy) + 60))
        statuses(canvas, place, s["geo"], s["state"], False)
    if report is not None:
        report.append(how)


def main():
    decor, sortie, paladin, squelette, faucheuse = sys.argv[2:7]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"statuts_{i}") for i, p in enumerate(paths)]

    def spec(kind, **state):
        i = mp.KINDS[kind]
        tier, _, st, intent = mi.ROW[i]
        return dict(im=sprites[i], tier=tier, state=dict(st, **state), intent=intent)

    five = dict(right=[dc.FIRE, dc.SHOCK, dc.FROST, mp.POISON], left=[dc.MIGHT])
    four = dict(right=[dc.FIRE, mp.POISON], left=[dc.MIGHT, dc.WARD])
    # les gros plans : le Squelette seul au centre, a chaque place (en colonnes), au repos puis au survol (en lignes)
    CW, CH, PAD, LAB, HEAD = 560, 470, 12, 150, 44
    sheet = Image.new("RGB", (LAB + len(PLACES) * (CW + PAD), HEAD + 2 * (CH + PAD)), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    for c, place in enumerate(PLACES):
        x = LAB + c * (CW + PAD)
        d.text((x + CW // 2, HEAD // 2), f"{c + 1}. {NAMES[place]}", font=mi.f(22), fill=mi.INK, anchor="mm")
        for r, opened in enumerate((False, True)):
            specs = [spec("squelette", **five)]
            canvas = dc.backdrop(decor)
            mi.mixte(canvas, None, paladin, board=lambda cv: board(cv, specs, place))
            g = specs[0]["geo"]
            if opened:  # le survol se peint par-dessus tout
                statuses(canvas, place, g, specs[0]["state"], True)
            top = g["bar_top"] - 70
            sheet.paste(canvas.crop((g["fx"] - 250, top, g["fx"] + 310, top + CH)).convert("RGB"), (x, HEAD + r * (CH + PAD)))
    for r, label in enumerate(("Au repos", "Au survol")):
        d.text((LAB // 2, HEAD + r * (CH + PAD) + CH // 2), label, font=mi.f(22), fill=mi.INK, anchor="mm")
    sheet.save(f"{sortie}_gros_plans.png")
    print(f"{sortie}_gros_plans.png")
    # six ennemis, plusieurs charges de statuts, a chaque place
    for place in PLACES:
        specs = [spec("slime"), spec("gobelin", **four), spec("kobold"), spec("squelette", **five), spec("gobelin"), spec("slime", **four)]
        canvas, report = dc.backdrop(decor), []
        mi.mixte(canvas, None, paladin, board=lambda c: board(c, specs, place, report))
        canvas.convert("RGB").save(f"{sortie}_six_{place}.png")
        print(f"{sortie}_six_{place}.png : {report[0]}")


if __name__ == "__main__":
    main()
