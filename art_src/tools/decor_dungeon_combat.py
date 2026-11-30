"""Le plan du decor de combat du donjon, sur le gabarit de perspective (B111, B112) : un interieur vu par la camera.

Le plan n'est pas le decor : c'est l'image de depart de sa generation, qui tient sa composition (workflow des decors,
etape 2). Il garde le sujet du decor du 24/11 : une cave sous terre, tres sombre, de pierre et de bois, eclairee de
quelques torches. Mais la piece est vue par la camera du gabarit (decor_gabarit.py) : l'horizon a y = 120 sur le plan,
le point de fuite au centre, et la camera haute, a 0.67 rayon de l'arc du sol (pres de trois hauteurs de heros). Chaque
pixel du sol, des murs, du plafond et du fond est trouve en lancant son rayon depuis la camera : la piece a donc la
perspective exacte de l'arc. Le sol est dalle, nu et plat, sous toute la zone des pieds ; les cadres de bois, les
piliers, les tonneaux et les torches restent sur les murs, derriere l'arc ou sur les cotes, hors de la bande des
ennemis. Le noir vient des aplats du plan, pas du prompt (lecon du 24/11).

    python decor_dungeon_combat.py <plan.png> [<controle.png>] [--variante salle|crypte|galeries|scene]

Quatre variantes, faites le 28/11 ; galeries est le plan du decor installe, scene celui du decor d'arene :
  salle     la cave voutee : une salle de pierre tenue par des cadres de bois ; au fond, une arche ouverte sur un
            couloir noir, encadree de deux torches
  crypte    la crypte : une arcade de piliers ferme le fond, avec un bas-cote plus sombre derriere elle ; deux
            sarcophages de pierre sur les cotes
  galeries  le carrefour des galeries : une caverne de roche, au sol de terre ; trois galeries s'ouvrent au fond, et
            trois traces y menent depuis le heros
  scene     la grande salle (28/11), pour un decor d'arene : une salle dallee plus large et plus haute, tenue par des
            piliers contre ses murs ; au fond, une grande arche et deux portes basses ; des tonneaux, des caisses et
            des eboulis sur les cotes et dans les coins ; le milieu du sol reste libre pour les ennemis

L'image fait 1280 x 720, deux fois la grille du decor. <controle.png> recoit le plan sous le gabarit et ce que
l'interface recouvre, a la taille de l'ecran (decor_gabarit.py --interface --legende).
"""
import argparse
import math
import random

from PIL import Image, ImageDraw, ImageFilter

import decor_gabarit as dg
from decor_forest_combat import mix, path_dist

W, H = 1280, 720
cam = dg.Camera(W)
F = cam.px(1, 1)                       # la focale, en pixels du plan
CAM_H = (cam.y(1) - cam.horizon) / F   # la hauteur de la camera, en rayons de l'arc
DEEP, STONE, STONE_LIT, MORTAR = (6, 7, 11), (34, 37, 48), (48, 52, 64), (16, 17, 24)
FLAG, FLAG_JOINT, EARTH, ROCK = (36, 36, 42), (18, 18, 24), (38, 33, 32), (32, 33, 40)
CEIL, WOOD, WOOD_LIT, IRON = (14, 15, 21), (44, 30, 24), (70, 46, 32), (56, 54, 56)
FLAME, WARM = (250, 176, 84), (150, 84, 42)

VARIANTES = {
    "salle": dict(largeur=2.0, plafond=1.15, sol="dalles", fonds=[(5.6, "arche")],
                  torches=[(-0.95, 5.55, 0.62), (0.95, 5.55, 0.62), (-1.95, 4.2, 0.7), (1.95, 4.2, 0.7)]),
    "crypte": dict(largeur=2.6, plafond=1.25, sol="dalles", fonds=[(4.9, "arcade"), (6.6, "porte")],
                   torches=[(-1.2, 4.85, 0.6), (1.2, 4.85, 0.6), (0.0, 6.55, 0.55)]),
    "galeries": dict(largeur=2.3, plafond=1.05, sol="terre", fonds=[(5.3, "galeries")],
                     torches=[(-2.25, 4.2, 0.55), (2.25, 4.0, 0.55), (0.25, 5.25, 0.75)],
                     traces=[[(0.0, 1.0), (0.0, 1.5), (-0.2, 2.4), (-0.6, 3.6), (-1.0, 4.6), (-1.45, 5.3)],
                             [(0.0, 1.0), (0.0, 1.5), (0.08, 2.4), (0.25, 3.8), (0.25, 5.3)],
                             [(0.0, 1.0), (0.0, 1.5), (0.3, 2.4), (0.95, 3.6), (1.5, 4.6), (1.85, 5.3)]]),
    "scene": dict(largeur=1.95, plafond=1.3, sol="dalles", fonds=[(6.4, "grande_arche")],
                  torches=[(-1.5, 3.7, 0.7), (1.5, 3.7, 0.7), (-1.5, 5.1, 0.7), (1.5, 5.1, 0.7),
                           (-0.98, 6.35, 0.75), (0.98, 6.35, 0.75)]),
}
PILIERS = (3.7, 5.1)  # la profondeur des piliers de la grande salle, contre ses murs
ARCADE_PILIERS = (-2.4, -1.2, 0.0, 1.2, 2.4)
GALERIES = ((-1.55, 0.5, 0.62), (0.25, 0.55, 0.72), (1.85, 0.48, 0.6))  # (lateral, demi-largeur, hauteur)


def noise(a, b, seed=0):
    """Un bruit doux et deterministe, entre -1 et 1."""
    return (math.sin(a * 3.1 + b * 1.7 + seed) * 0.5 + math.sin(a * 7.3 - b * 4.1 + seed * 2) * 0.3
            + math.sin(a * 13.7 + b * 9.9 + seed * 3) * 0.2)


def opening(kind, lat, ht):
    """Ce point du plan du fond (lateral, hauteur) est-il ouvert, et sur quoi ? None s'il est plein."""
    if kind == "arche":  # une arche plus large que le heros
        w, spring = 0.72, 0.5
        if abs(lat) < w and (ht < spring or math.hypot(lat, ht - spring) < w):
            return "couloir"
    elif kind == "arcade":  # cinq piliers ; entre eux, des arcs en plein cintre jusqu'au plafond
        for a, b in zip(ARCADE_PILIERS[:-1], ARCADE_PILIERS[1:]):
            c, w = (a + b) / 2, (b - a) / 2 - 0.13
            if abs(lat - c) < w and (ht < 0.62 or math.hypot(lat - c, ht - 0.62) < w):
                return "bas-cote"
        if abs(lat) > ARCADE_PILIERS[-1] + 0.13 and ht < 1.0:
            return "bas-cote"
    elif kind == "grande_arche":  # une grande arche au milieu du fond, et une porte basse de chaque cote
        w, spring = 0.85, 0.62
        if abs(lat) < w and (ht < spring or math.hypot(lat, ht - spring) < w):
            return "couloir"
        for c in (-1.42, 1.42):
            if abs(lat - c) < 0.3 and (ht < 0.36 or math.hypot(lat - c, ht - 0.36) < 0.3):
                return "couloir"
    elif kind == "porte":
        if abs(lat) < 0.34 and (ht < 0.42 or math.hypot(lat, ht - 0.42) < 0.34):
            return "couloir"
    elif kind == "galeries":
        for c, w, h in GALERIES:
            r = w * (1 + 0.12 * noise(ht * 4, c))
            if abs(lat - c) < r and ht < h * math.sqrt(max(0.0, 1 - ((lat - c) / r) ** 2)) + 0.05:
                return "couloir"
    return None


def light(v, lat, z, ht):
    """La lumiere des torches en ce point, et sa part chaude."""
    s = 0.0
    for tl, tz, th in v["torches"]:
        d2 = (lat - tl) ** 2 + (z - tz) ** 2 + (ht - th) ** 2
        s += 1.0 / (1 + d2 / 0.35)
    return min(1.6, 0.6 + 0.8 * s), min(0.4, 0.3 * s)


def shade(col, v, lat, z, ht):
    k, warm = light(v, lat, z, ht)
    c = tuple(min(255, round(x * k)) for x in col)
    return mix(c, WARM, warm * 0.5)


def floor_col(v, lat, z):
    if v["sol"] == "dalles":
        s = 0.3
        cz = math.floor(z / s)
        fx, fz = (lat / s + 0.5 * (cz % 2)) % 1, (z / s) % 1
        if fx < 0.05 or fz < 0.07:
            col = FLAG_JOINT
        else:
            t = noise(math.floor(lat / s + 0.5 * (cz % 2)), cz, 1)
            col = tuple(round(c + 5 * t) for c in FLAG)
    else:
        col = tuple(round(c + 4 * noise(lat * 2, z * 2, 5)) for c in EARTH)
        for tr in v.get("traces", ()):
            d, _ = path_dist(tr, lat, z, 0.1)
            if d < 1:
                col = mix(col, (60, 54, 50), 0.7 * (1 - d))
    return col


def wall_col(v, u, ht, rough):
    """La pierre d'un mur : u court le long du mur, ht monte. Des assises de blocs, ou de la roche."""
    if rough:
        return tuple(round(c + 7 * noise(u * 3, ht * 3, 2)) for c in ROCK)
    row = math.floor(ht / 0.13)
    fu, fh = (u / 0.26 + 0.5 * (row % 2)) % 1, (ht / 0.13) % 1
    if fu < 0.05 or fh < 0.1:
        return MORTAR
    t = noise(math.floor(u / 0.26 + 0.5 * (row % 2)), row, 3)
    return STONE_LIT if t > 0.55 else tuple(round(c + 4 * t) for c in STONE)


def render(variante):
    """La piece a la grille du decor (640 x 360) : un rayon par pixel, depuis la camera du gabarit."""
    v = VARIANTES[variante]
    g = dg.Camera(640)
    fg = g.px(1, 1)
    img = Image.new("RGB", (640, 360), DEEP)
    px = img.load()
    L, HC = v["largeur"], v["plafond"]
    rough = variante == "galeries"
    for y in range(360):
        dy = (g.horizon - (y + 0.5)) / fg
        for x in range(640):
            dx = (x + 0.5 - 320) / fg
            t_env, what = 99.0, None
            if dy < 0:
                t_env, what = CAM_H / -dy, "sol"
            elif dy > 0:
                t_env, what = (HC - CAM_H) / dy, "plafond"
            if dx:
                lw = L
                if rough:  # une paroi de roche, qui ondule
                    t0 = L / abs(dx)
                    lw = L + 0.25 * noise(t0, CAM_H + dy * t0, 7 if dx < 0 else 9)
                t_side = lw / abs(dx)
                if t_side < t_env:
                    t_env, what = t_side, "mur"
            col, beyond = None, False
            for z, kind in v["fonds"]:
                if z >= t_env:
                    break
                lat, ht = dx * z, CAM_H + dy * z
                o = opening(kind, lat, ht)
                if o is None:
                    col = shade(wall_col(v, lat, ht, rough), v, lat, z, ht)
                    break
                if o == "couloir":
                    beyond = True
                    break
            if col is None and beyond:  # au-dela de l'ouverture : le noir, et un peu de sol qui file
                zb = v["fonds"][-1][0]
                if dy < 0 and CAM_H / -dy < zb + 3:
                    t = CAM_H / -dy
                    col = mix(shade(floor_col(v, dx * t, t), v, dx * t, t, 0), DEEP, min(1.0, (t - zb) / 3))
                else:
                    col = DEEP
            if col is None:
                lat, ht = dx * t_env, CAM_H + dy * t_env
                if what == "sol":
                    col = shade(floor_col(v, lat, t_env), v, lat, t_env, 0)
                elif what == "plafond":
                    col = shade(CEIL if not rough else ROCK, v, lat, t_env, HC)
                    if not rough and (t_env % 1.1) < 0.12:  # les poutres du plafond
                        col = shade(WOOD, v, lat, t_env, HC)
                else:
                    col = shade(wall_col(v, t_env, ht, rough), v, lat, t_env, ht)
                if t_env > 7:
                    col = mix(col, DEEP, min(1.0, (t_env - 7) / 5))
            px[x, y] = col
    return img


def plan(variante="salle"):
    v = VARIANTES[variante]
    rnd = random.Random(7)
    img = render(variante).resize((W, H), Image.NEAREST)
    d = ImageDraw.Draw(img)
    L, HC = v["largeur"], v["plafond"]

    def ceil_y(z):
        return cam.horizon - F * (HC - CAM_H) / z

    if variante == "salle":  # les cadres de bois : deux poteaux contre les murs, un linteau sous le plafond
        for z in (3.0, 4.0, 5.0):
            w = cam.px(0.13, z)
            for side in (-1, 1):
                x = cam.x(side * (L - 0.07), z)
                if cam.libre(x - w, x + w, cam.y(z)):
                    d.rectangle([x - w, ceil_y(z), x + w, cam.y(z)], fill=WOOD)
                    d.rectangle([x - w, ceil_y(z), x - w + w * 0.4, cam.y(z)], fill=WOOD_LIT)
            d.rectangle([cam.x(-L, z), ceil_y(z), cam.x(L, z), ceil_y(z) + cam.px(0.12, z)], fill=WOOD)
    if variante == "crypte":  # deux sarcophages de pierre, sur les cotes
        for side in (-1, 1):
            z = 2.0
            lat = side * (L - 0.45)
            x, y = cam.sol(lat, z)
            w, h = cam.px(0.5, z), cam.px(0.2, z)
            if cam.libre(x - w / 2, x + w / 2, y):
                d.rectangle([x - w / 2, y - h, x + w / 2, y], fill=STONE)
                d.polygon([(x - w / 2, y - h), (x + w / 2, y - h), (x + w * 0.42, y - h * 1.35), (x - w * 0.42, y - h * 1.35)], fill=STONE_LIT)
    if variante == "scene":  # la grande salle : des piliers contre les murs, et ce qu'on y a laisse
        for z in PILIERS:
            for side in (-1, 1):
                lat = side * (L - 0.28)
                x, y = cam.sol(lat, z)
                w = cam.px(0.17, z)
                d.rectangle([x - w, ceil_y(z), x + w, y], fill=STONE)
                d.rectangle([x - w, ceil_y(z), x - w + w * 0.35, y], fill=STONE_LIT)
                d.rectangle([x - w * 1.3, y - cam.px(0.1, z), x + w * 1.3, y], fill=MORTAR)  # la base
        clutter = [("tonneau", -1.6, 4.3), ("tonneau", -1.45, 4.45), ("caisse", 1.6, 4.4), ("caisse", 1.55, 5.7),
                   ("tonneau", -1.6, 5.75), ("eboulis", 1.55, 3.2), ("eboulis", -1.55, 3.0),
                   ("caisse", -1.12, 1.85), ("tonneau", -1.05, 2.15), ("eboulis", 1.1, 1.8), ("tonneau", 1.12, 2.15),
                   ("eboulis", 0.55, 6.2), ("eboulis", -1.2, 6.15)]
        for kind, lat, z in sorted(clutter, key=lambda c: -c[2]):
            x, y = cam.sol(lat, z)
            if kind == "tonneau":
                w, h = cam.px(0.2, z), cam.px(0.26, z)
                d.rounded_rectangle([x - w / 2, y - h, x + w / 2, y], round(w / 4), fill=WOOD)
                for k in (0.2, 0.55, 0.85):
                    d.line([(x - w / 2, y - h * k), (x + w / 2, y - h * k)], fill=IRON, width=max(1, round(w / 12)))
            elif kind == "caisse":
                w = cam.px(0.24, z)
                d.rectangle([x - w / 2, y - w, x + w / 2, y], fill=WOOD)
                d.rectangle([x - w / 2, y - w, x + w / 2, y - w * 0.85], fill=WOOD_LIT)
                d.line([(x - w / 2, y - w), (x + w / 2, y)], fill=mix(WOOD, IRON, 0.4), width=max(1, round(w / 14)))
            else:  # un eboulis : quelques blocs tombes
                for _ in range(6):
                    bw = cam.px(rnd.uniform(0.05, 0.12), z)
                    bx = x + cam.px(rnd.uniform(-0.18, 0.18), z)
                    d.rectangle([bx - bw, y - bw * 0.9, bx + bw, y], fill=rnd.choice((STONE, STONE_LIT, ROCK)))
    elif variante != "galeries":  # des tonneaux et une caisse, dans les coins du fond, contre les murs
        for lat, z in ((-(L - 0.25), 4.9), (-(L - 0.3), 5.25), (L - 0.25, 5.05)):
            if z >= v["fonds"][0][0]:
                continue
            x, y = cam.sol(lat, z)
            w, h = cam.px(0.2, z), cam.px(0.26, z)
            if cam.libre(x - w / 2, x + w / 2, y):
                d.rounded_rectangle([x - w / 2, y - h, x + w / 2, y], round(w / 4), fill=WOOD)
                for k in (0.2, 0.55, 0.85):
                    d.line([(x - w / 2, y - h * k), (x + w / 2, y - h * k)], fill=IRON, width=max(1, round(w / 12)))
    else:  # des rochers et des stalagmites, sur les cotes
        for _ in range(40):
            z = rnd.uniform(cam.z_bas + 0.1, 5.2)
            lat = rnd.choice((-1, 1)) * rnd.uniform(1.6, L)
            x, y = cam.sol(lat, z)
            w = cam.px(rnd.uniform(0.08, 0.2), z)
            if not cam.libre(x - w, x + w, y):
                continue
            if rnd.random() < 0.5:
                d.ellipse([x - w, y - w * 0.7, x + w, y + w * 0.2], fill=mix(ROCK, (60, 60, 70), 0.3))
            else:
                d.polygon([(x - w * 0.6, y), (x + w * 0.6, y), (x + w * 0.1, y - w * 2.6)], fill=mix(ROCK, (60, 60, 70), 0.2))

    # les torches : un support de fer et une flamme, avec leur halo chaud
    glow = Image.new("L", (W, H), 0)
    gd = ImageDraw.Draw(glow)
    for lat, z, ht in v["torches"]:
        x, y = cam.x(lat, z), cam.horizon + F * (CAM_H - ht) / z
        s = cam.px(0.05, z)
        r = min(s * 6, 70)  # un halo borne : pres de la camera, une torche ne baigne pas tout l'ecran
        gd.ellipse([x - r, y - r, x + r, y + r], fill=110)
    warm = Image.blend(img, Image.new("RGB", img.size, WARM), 0.55)
    img = Image.composite(warm, img, glow.filter(ImageFilter.GaussianBlur(18)))
    d = ImageDraw.Draw(img)
    for lat, z, ht in v["torches"]:
        x, y = cam.x(lat, z), cam.horizon + F * (CAM_H - ht) / z
        s = cam.px(0.05, z)
        d.rectangle([x - s * 0.4, y, x + s * 0.4, y + s * 3], fill=IRON)
        d.polygon([(x - s, y), (x + s, y), (x, y - s * 2.6)], fill=FLAME)
    return img


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("plan")
    ap.add_argument("controle", nargs="?")
    ap.add_argument("--variante", default="salle", choices=sorted(VARIANTES))
    a = ap.parse_args()
    image = plan(a.variante)
    image.save(a.plan)
    if a.controle:
        canvas = dg.draw(image.convert("RGBA").resize(dg.SCREEN, Image.NEAREST), interface=True)
        dg.legend(canvas, interface=True).convert("RGB").save(a.controle)
