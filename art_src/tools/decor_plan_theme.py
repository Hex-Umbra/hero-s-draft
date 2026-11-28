"""Le plan d'un decor d'arene, repeint pour un theme : la palette du theme, et un sol texture (workflow des decors).

Le plan d'arene (decor_forest_combat.py --variante arene) est peint dans les couleurs des pins. Donne tel quel a
Z-Image, il impose ses couleurs au prompt : un automne ou une foret de champignons sortent verts, aux troncs bruns
(essai du 28/11). Ce script garde les formes du plan et en change les couleurs, en deux temps :

1. chaque famille de couleur du plan (le sol de mousse, les troncs, le fond bleu-vert) prend la teinte et la
   saturation du theme, et garde sa valeur, mise a l'echelle ;
2. des taches aux couleurs du theme (mousse, feuilles, spores) sont semees sur la clairiere, couchees en perspective,
   plus petites vers l'horizon, et fondues a moitie dans le sol : sans elles, Z-Image recopie l'aplat du plan en un
   sol presque uni.

    python decor_plan_theme.py <plan.png> <theme> <sortie.png> [--graine N]

<theme> : pins (les couleurs du plan gardees, la texture seule), automne, champignons, champignons_vifs, pour le
plan d'arene de la foret ; cimetiere et donjon, pour les plans de scene du cimetiere et du donjon (decor_graveyard_combat.py et
decor_dungeon_combat.py --variante scene), dont la texture seule s'ajoute. Le plan fait 1280 x 720, son horizon a y = 120 (decor_gabarit.py).
"""
import argparse
import colorsys
import random

from PIL import Image, ImageDraw, ImageFilter

HORIZON = 120  # sur le plan de 1280 x 720
# recolor : famille -> (teinte en degres, saturation, facteur de valeur) ; None garde les couleurs du plan
THEMES = {
    "pins": dict(recolor=None,
                 taches=[(52, 80, 58), (82, 112, 80), (96, 126, 88), (120, 72, 46), (40, 60, 50)], lueurs=[]),
    "automne": dict(recolor=dict(sol=(10, 0.85, 1.25), tronc=(10, 0.5, 0.5), fond=(20, 0.7, 1.1)),
                    taches=[(168, 44, 30), (205, 92, 34), (226, 150, 52), (120, 30, 26), (84, 40, 34)],
                    lueurs=[(250, 200, 90)]),
    "champignons": dict(recolor=dict(sol=(250, 0.6, 0.8), tronc=(285, 0.35, 1.2), fond=(275, 0.65, 1.0)),
                        taches=[(34, 30, 70), (58, 44, 104), (46, 96, 120), (90, 56, 130), (24, 22, 50)],
                        lueurs=[(90, 240, 230), (240, 140, 230)]),
    # les champignons, plus vifs (29/11) : des chapeaux et des pieds magenta, un fond violet profond, un sol indigo
    # et sarcelle, et deux fois plus de lueurs ; la palette de champignons sortait d'un lilas delave
    "champignons_vifs": dict(recolor=dict(sol=(238, 0.75, 0.75), tronc=(312, 0.62, 1.15), fond=(270, 0.85, 1.0)),
                             taches=[(28, 22, 78), (64, 30, 120), (20, 110, 130), (110, 40, 140), (16, 14, 52),
                                     (30, 150, 140)],
                             lueurs=[(80, 250, 235), (250, 110, 230), (170, 255, 120)], nb_lueurs=170),
    # le sol du cimetiere est une terre grise, hors des familles de couleur : il se reconnait a sa couleur
    "cimetiere": dict(recolor=None, terre=(58, 66, 70),
                      taches=[(40, 50, 54), (50, 62, 58), (70, 78, 82), (34, 42, 50), (78, 74, 70)], lueurs=[]),
    # le sol du donjon : des dalles grises ; de la poussiere, des flaques sombres et un peu de mousse
    "donjon": dict(recolor=None, terre=(36, 36, 42),
                   taches=[(24, 24, 30), (48, 46, 48), (30, 36, 34), (56, 50, 46), (18, 20, 26)], lueurs=[]),
}
TACHES, LUEURS, FONDU = 520, 90, 0.55  # le nombre de taches, de lueurs par couleur, et leur part dans le sol


def family(rgb):
    """La famille d'une couleur du plan : le sol (vert), les troncs (rouille) ou le fond (bleu-vert et gris)."""
    h, s, v = colorsys.rgb_to_hsv(*(c / 255 for c in rgb))
    deg = h * 360
    if s < 0.08:
        return "fond", s, v
    return ("tronc" if deg < 60 or deg > 330 else ("sol" if deg < 165 else "fond")), s, v


def recolor(im, rec):
    table = {}
    for _, c in im.getcolors(1 << 22):
        fam, s, v = family(c)
        th, ts, tv = rec[fam]
        r, g, b = colorsys.hsv_to_rgb(th / 360, min(1.0, ts * (0.6 + s)), min(1.0, v * tv))
        table[c] = (round(r * 255), round(g * 255), round(b * 255))
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            px[x, y] = table[px[x, y]]
    return out


def ground_mask(src, earth=None):
    """La clairiere, sous le bord du fond, loin des buissons : les pixels de la famille du sol, ou, si le theme donne
    la couleur de sa terre, ceux qui en sont proches."""
    m = Image.new("L", src.size, 0)
    sp, mp = src.load(), m.load()
    if earth:
        ground = {c: sum((a - b) ** 2 for a, b in zip(c, earth)) < 24 ** 2 for _, c in src.getcolors(1 << 22)}
    else:
        ground = {c: family(c)[0] == "sol" for _, c in src.getcolors(1 << 22)}
    for y in range(int(src.height * 0.36), src.height):
        for x in range(src.width):
            if ground[sp[x, y]]:
                mp[x, y] = 255
    return m.filter(ImageFilter.MinFilter(9))


def texture(base, mask, theme, seed):
    rnd = random.Random(seed)
    layer = base.copy()
    d = ImageDraw.Draw(layer)
    W, H = base.size
    for _ in range(TACHES):
        y = HORIZON + (H - HORIZON) * rnd.random() ** 0.7
        depth = (y - HORIZON) / (H - HORIZON)  # 0 a l'horizon, 1 en bas
        x = rnd.uniform(0, W)
        rx = rnd.uniform(10, 46) * (0.25 + depth)
        ry = rx * rnd.uniform(0.22, 0.38)
        d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=rnd.choice(theme["taches"]))
    for col in theme["lueurs"]:
        for _ in range(theme.get("nb_lueurs", LUEURS)):
            y = HORIZON + (H - HORIZON) * rnd.random() ** 0.8
            x = rnd.uniform(0, W)
            r = 1.2 + 2.2 * (y - HORIZON) / (H - HORIZON)
            d.ellipse([x - r, y - r, x + r, y + r], fill=col)
    layer = layer.filter(ImageFilter.GaussianBlur(0.6))
    return Image.composite(Image.blend(base, layer, FONDU), base, mask)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("plan")
    ap.add_argument("theme", choices=sorted(THEMES))
    ap.add_argument("sortie")
    ap.add_argument("--graine", type=int, default=7, help="la graine des taches (7 par defaut)")
    a = ap.parse_args()
    src = Image.open(a.plan).convert("RGB")
    theme = THEMES[a.theme]
    base = recolor(src, theme["recolor"]) if theme["recolor"] else src.copy()
    texture(base, ground_mask(src, theme.get("terre")), theme, a.graine).save(a.sortie)
    print(a.sortie)


if __name__ == "__main__":
    main()
