"""Le plan du decor de combat de la foret, sur le gabarit de perspective (B111, B112) : des aplats poses par la camera.

Le plan n'est pas le decor : c'est l'image de depart de sa passe d'ensemble, qui tient sa composition (workflow des
decors, etape 2). Tout s'y pose au sol, par la camera du gabarit (decor_gabarit.py) : l'horizon a y = 120 sur le
plan, le point de fuite au centre ; chaque objet debout a la largeur de sa profondeur. Les ennemis se tiennent dans
une clairiere, un sol a part, nu et plat, qui couvre la zone des pieds et la place du heros. Un sentier y entre par
le bas, sous le heros, et en ressort en tournant entre les arbres : il ne file pas droit vers le point de fuite.
Autour : une lumiere pale au fond, des troncs lointains, des troncs et des sapins derriere la clairiere et sur les
cotes, les deux gros troncs qui cadrent les bords de l'ecran. Rien ne se dresse devant l'arc, dans la bande des
ennemis ; les rochers et la mousse restent hors de la clairiere.

    python decor_forest_combat.py ../decors/forest/combat/forest_combat_plan.png [<controle.png>] [--variante <nom>]

Six variantes, faites le 28/11 ; sentier_s est le plan du decor installe, arene celui des decors d'arene :
  clairiere  la clairiere de terre battue ; le sentier en ressort au fond, vers la droite
  serpente   le sentier part de sous le heros, s'arrete au bord d'une grande clairiere ronde, et repart de son fond
             en serpentant vers la gauche, puis vers le fond (retenue le 28/11)
  fermee     la clairiere moussue, fermee au fond par un mur d'arbres ; le sentier n'entre que par le bas
  dalles     le sol dalle d'une ancienne ruine, envahi de mousse ; le sentier repart au fond, vers la gauche
  sentier_s  la clairiere ronde de serpente, traversee par un sentier etroit en S, dessine en entier : il passe
             entre le Kobold et la Faucheuse (places 1 et 2), puis derriere l'arc, et sort au fond vers la droite.
             Fait le 28/11 pour Z-Image, qui suit le sentier du plan au lieu de l'effacer
  arene      une grande clairiere moussue, sans sentier, qui couvre tout le milieu et le bas de l'ecran : les
             ennemis y sont poses a des emplacements choisis a la main, decor par decor. Son plan se repeint
             pour chaque theme (decor_plan_theme.py)

L'image fait 1280 x 720, deux fois la grille du decor. <controle.png> recoit le plan sous le gabarit et ce que
l'interface recouvre, a la taille de l'ecran (decor_gabarit.py --interface --legende).
"""
import argparse
import math
import random

from PIL import Image, ImageDraw, ImageFilter

import decor_gabarit as dg

W, H = 1280, 720
cam = dg.Camera(W)
HZ = cam.horizon
NAVY, LIGHT = (40, 56, 64), (128, 150, 150)
GROUND, GROUND_FAR = (34, 44, 46), (70, 86, 84)
PATH, PATH_FAR = (112, 70, 54), (128, 104, 92)
BARK, BARK_LIT = (104, 54, 38), (140, 78, 48)
FIR, BUSH = (30, 46, 50), (36, 56, 46)
STONE, MOSS = (84, 94, 98), (58, 76, 50)
SOLS = dict(terre=((86, 80, 64), (60, 74, 50)), mousse=((62, 88, 68), (44, 64, 50)), dalles=((96, 100, 100), (58, 76, 54)))

# la clairiere, au sol : une ellipse autour de l'arc, en rayons de l'arc (demi-largeur, centre et demi-profondeur).
# Celle du sentier qui serpente commence juste derriere le heros : il se tient sur le sentier, pas dans la clairiere.
CLEARING = dict(a=1.25, zc=2.85, b=1.85)
CLEARING_RONDE = dict(a=1.95, zc=3.12, b=1.42)

VARIANTES = {
    "clairiere": dict(sol="terre", fond="ouvert",
                      sentier=[(0.0, 1.0), (0.02, 1.7), (0.12, 2.8), (0.38, 4.4), (0.85, 5.5), (1.35, 6.8), (1.65, 8.6)]),
    "serpente": dict(sol="terre", fond="ouvert", clairiere=CLEARING_RONDE, trace=False,
                     sentier=[(0.0, 1.0), (0.0, 1.8), (0.15, 3.2), (0.3, 4.6), (-0.15, 5.5), (-0.75, 6.5), (-0.6, 7.9),
                              (0.2, 9.6), (0.5, 11.6), (0.15, 14.0)]),
    "sentier_s": dict(sol="terre", fond="ouvert", clairiere=CLEARING_RONDE, trace="plein", largeur=0.12,
                      sentier=[(0.0, 1.0), (0.0, 1.44), (-0.08, 1.79), (-0.25, 2.26), (-0.37, 2.81), (-0.38, 3.69),
                               (0.0, 4.52), (0.56, 5.41), (0.96, 7.15), (0.98, 10.08)]),
    "fermee": dict(sol="mousse", fond="ferme", sentier=[(0.0, 1.0), (0.0, 1.6), (0.02, 2.2)]),
    "arene": dict(sol="mousse", fond="ouvert", clairiere=dict(a=1.6, zc=2.95, b=2.0),
                  sentier=[(0.0, 0.01), (0.0, 0.02)]),  # pas de sentier : un sentier hors de l'image
    "dalles": dict(sol="dalles", fond="ouvert",
                   sentier=[(0.0, 1.0), (0.0, 1.7), (-0.1, 2.8), (-0.45, 4.4), (-1.0, 5.4), (-1.5, 6.6), (-1.7, 8.2)]),
}


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def far(z):
    """La part du lointain : 0 au premier plan, 1 tout au fond. Les objets palissent vers la lumiere."""
    return min(1.0, max(0.0, (z - 2.5) / 22))


def clearing_edge(theta):
    """Le rayon du bord de la clairiere, irregulier, dans la direction theta (1 en moyenne)."""
    return 1 + 0.07 * math.sin(3 * theta + 0.8) + 0.04 * math.sin(7 * theta + 2.1)


def in_clearing(lat, z, cl=CLEARING):
    """La place de (lat, z) dans la clairiere cl : moins de 1 dedans, plus de 1 dehors."""
    u, v = lat / cl["a"], (z - cl["zc"]) / cl["b"]
    return math.hypot(u, v) / clearing_edge(math.atan2(v, u))


def path_at(points, z):
    """Le centre du sentier a la profondeur z (interpolation lissee) et sa pente, ou None hors de ses bouts."""
    if z < points[0][1] or z > points[-1][1]:
        return None
    for k in range(len(points) - 1):
        (l0, z0), (l1, z1) = points[k], points[k + 1]
        if z0 <= z <= z1:
            t = (z - z0) / (z1 - z0)
            t = t * t * (3 - 2 * t)
            return l0 + (l1 - l0) * t, (l1 - l0) / (z1 - z0)
    return None


def path_dist(points, lat, z, largeur=0.24):
    """La distance laterale au centre du sentier, rapportee a sa demi-largeur ; et sa part du bout (0 a 1)."""
    p = path_at(points, z)
    if p is None:
        return 9.0, 0.0
    c, slope = p
    half = largeur * math.sqrt(1 + slope * slope)
    end = (z - points[0][1]) / (points[-1][1] - points[0][1])
    return abs(lat - c) / half, end


def ground(variante):
    """Le sol, sous l'horizon, a la grille du decor (640 x 360) : la foret, la clairiere, le sentier."""
    v = VARIANTES[variante]
    cl = v.get("clairiere", CLEARING)
    floor, rim = SOLS[v["sol"]]
    g = dg.Camera(640)
    img = Image.new("RGB", (640, 360), NAVY)
    px = img.load()
    rnd = random.Random(5)
    cells = {}
    for y in range(math.ceil(g.horizon) + 1, 360):
        z = g.z(y + 0.5)
        t = far(z)
        base = mix(GROUND, GROUND_FAR, t ** 0.7)
        for x in range(640):
            lat = g.lateral(x + 0.5, z)
            col = base
            e = in_clearing(lat, z, cl)
            if e < 1:
                light = 1 - 0.25 * e
                col = mix(floor, rim, max(0.0, (e - 0.82) / 0.18) ** 1.5)
                if v["sol"] == "dalles" and e < 0.9:
                    cx, cz = math.floor(lat / 0.17 + 0.5 * (math.floor(z / 0.17) % 2)), math.floor(z / 0.17)
                    fx, fz = (lat / 0.17 + 0.5 * (cz % 2)) % 1, (z / 0.17) % 1
                    tone = cells.setdefault((cx, cz), rnd.uniform(-14, 10))
                    if (cx * 7 + cz * 13) % 9 == 0 or tone < -11:
                        col = mix(MOSS, floor, 0.3)
                    elif fx < 0.07 or fz < 0.09:
                        col = (58, 64, 64)
                    else:
                        col = tuple(round(c + tone) for c in floor)
                col = tuple(min(255, round(c * (0.9 + 0.2 * light))) for c in col)
            d, end = path_dist(v["sentier"], lat, z, v.get("largeur", 0.24))
            if d < 1:
                tone = mix(PATH, PATH_FAR, t ** 0.8)
                fade = max(0.0, (end - 0.7) / 0.3)  # le bout du sentier se perd dans le sol
                trace = v.get("trace", True)
                if e < 1 and trace != "plein":  # dans la clairiere, le sentier n'est plus qu'une trace, ou s'efface
                    tone = col if v["sol"] == "dalles" or not trace else mix(tone, col, 0.7)
                col = mix(tone, col, fade)
            px[x, y] = col
    return img


def plan(variante="clairiere"):
    v = VARIANTES[variante]
    cl = v.get("clairiere", CLEARING)
    rnd = random.Random(11)
    img = Image.new("RGB", (W, H), NAVY)
    d = ImageDraw.Draw(img)

    # la lumiere pale du fond, au point de fuite ; plus sourde quand la foret se ferme
    glow = 0.42 if v["fond"] == "ouvert" else 0.30
    for y in range(0, math.ceil(HZ) + 2, 2):
        for x in range(0, W, 2):
            r = math.hypot((x - W / 2) / (W * glow), (y - HZ) / (H * glow))
            d.rectangle([x, y, x + 1, y + 1], fill=mix(NAVY, LIGHT, max(0.0, 1 - r) ** 1.5))
    sol = ground(variante).resize((W, H), Image.NEAREST)
    img.paste(sol.crop((0, math.ceil(HZ) + 2, W, H)), (0, math.ceil(HZ) + 2))
    d = ImageDraw.Draw(img)

    def blocked(lat, z, size):
        """Un objet ne se pose ni dans la clairiere, ni sur le sentier."""
        if in_clearing(lat, z, cl) < 1 + size / cl["a"]:
            return True
        dist, _ = path_dist(v["sentier"], lat, z, v.get("largeur", 0.24))
        return dist < 1 + size / v.get("largeur", 0.24)

    things = []
    # des troncs lointains, fins et pales, sur toute la largeur
    for _ in range(140):
        z = rnd.uniform(6, 30)
        things.append(("tronc", z, cam.lateral(rnd.uniform(-60, W + 60), z), rnd.uniform(0.05, 0.09)))
    # des troncs et des sapins derriere la clairiere ; un mur serre quand la foret se ferme
    dense = v["fond"] == "ferme"
    for _ in range(90 if dense else 46):
        z = rnd.uniform(cam.z_fond + 0.2, 6.0 if dense else 6.5)
        x = rnd.uniform(-40, W + 40)
        if not dense and abs(x - W / 2) < 260 and rnd.random() < 0.6:
            continue
        things.append((rnd.choice(("tronc", "tronc", "sapin")), z, cam.lateral(x, z), rnd.uniform(0.07, 0.13)))
    # sur les cotes, devant : hors de la bande des ennemis
    for _ in range(30):
        z = rnd.uniform(cam.z_bas + 0.1, cam.z_fond + 0.2)
        side = rnd.choice((-1, 1))
        x_edge = dg.BAND[0] * cam.s if side < 0 else dg.BAND[1] * cam.s
        x = x_edge - side * rnd.uniform(20, 160)
        things.append((rnd.choice(("tronc", "sapin")), z, cam.lateral(x, z), rnd.uniform(0.06, 0.10)))
    # des buissons bas au bord de la clairiere, la ou ils ne cachent rien
    for _ in range(60):
        th = rnd.uniform(0, 2 * math.pi)
        r = clearing_edge(th) * rnd.uniform(1.04, 1.25)
        lat, z = cl["a"] * r * math.cos(th), cl["zc"] + cl["b"] * r * math.sin(th)
        if z > cam.z_bas:
            things.append(("buisson", z, lat, rnd.uniform(0.05, 0.09)))
    # les deux gros troncs du premier plan, aux bords
    for x in (30, W - 30):
        things.append(("gros", 1.38, cam.lateral(x, 1.38), 0.15))
    # des rochers et de la mousse au sol, hors de la clairiere et du sentier
    for _ in range(160):
        z = rnd.uniform(cam.z_bas, 9)
        lat = cam.lateral(rnd.uniform(0, W), z)
        things.append((rnd.choice(("rocher", "mousse", "mousse")), z, lat, rnd.uniform(0.04, 0.09)))

    blurred = False
    for kind, z, lat, size in sorted(things, key=lambda t: -t[1]):
        if not blurred and z < 9:
            img = img.filter(ImageFilter.GaussianBlur(1.5))  # le lointain, a peine flou
            d = ImageDraw.Draw(img)
            blurred = True
        if kind not in ("gros", "tronc") or (kind == "tronc" and z < 6):
            if blocked(lat, z, size * (3.2 if kind == "sapin" else 1.6)):
                continue
        x, y = cam.sol(lat, z)
        w = cam.px(size, z)
        t = far(z)
        if kind in ("rocher", "mousse") and any(cam.reserve(x + dx * w, y + dy * w * 0.3) for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
            continue  # rien au sol dans la zone des pieds ni a la place du heros
        if kind in ("tronc", "gros"):
            if not cam.libre(x - w / 2, x + w / 2, y):
                continue
            bark = mix(BARK, LIGHT, t ** 0.6)
            d.rectangle([x - w / 2, -2, x + w / 2, y], fill=bark)
            d.rectangle([x - w / 2 + w * 0.15, -2, x - w / 2 + w * 0.45, y], fill=mix(BARK_LIT, LIGHT, t ** 0.6))
            flare = w * (0.9 if kind == "gros" else 0.75)
            d.polygon([(x - w / 2, y - w * 0.8), (x + w / 2, y - w * 0.8), (x + flare, y), (x - flare, y)], fill=bark)
            if kind == "gros":
                for dx, reach in ((-1.6, 0.55), (-0.8, 0.8), (0.8, 0.8), (1.6, 0.55)):
                    d.polygon([(x - w * 0.3, y - w * 0.3), (x + w * 0.3, y - w * 0.3), (x + w * dx + w * 0.12, y + w * reach * 0.35),
                               (x + w * dx - w * 0.12, y + w * reach * 0.35)], fill=bark)
        elif kind == "sapin":
            hw, hgt = w * 3.2, cam.px(1.3, z)
            if not cam.libre(x - hw, x + hw, y):
                continue
            d.polygon([(x, y - hgt), (x + hw, y), (x - hw, y)], fill=mix(FIR, LIGHT, t ** 0.6))
        elif kind == "buisson":
            r = w * 2.2
            if not cam.libre(x - r, x + r, y):
                continue
            d.ellipse([x - r, y - r * 0.9, x + r, y + r * 0.15], fill=mix(BUSH, LIGHT, t ** 0.6))
        elif kind == "rocher":
            r = w
            gr = rnd.randint(-10, 10)
            d.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.2], fill=mix(tuple(c + gr for c in STONE), LIGHT, t ** 0.6))
        else:
            r = w * 1.6
            d.ellipse([x - r, y - r * 0.22, x + r, y + r * 0.22], fill=mix(MOSS, LIGHT, t ** 0.6))
    return img


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("plan")
    ap.add_argument("controle", nargs="?")
    ap.add_argument("--variante", default="clairiere", choices=sorted(VARIANTES))
    a = ap.parse_args()
    image = plan(a.variante)
    image.save(a.plan)
    if a.controle:
        canvas = dg.draw(image.convert("RGBA").resize(dg.SCREEN, Image.NEAREST), interface=True)
        dg.legend(canvas, interface=True).convert("RGB").save(a.controle)
