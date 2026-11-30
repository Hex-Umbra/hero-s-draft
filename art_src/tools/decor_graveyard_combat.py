"""Le plan du decor de combat du cimetiere, sur le gabarit de perspective (B111, B112) : des aplats poses par la camera.

Le plan n'est pas le decor : c'est l'image de depart de sa generation, qui tient sa composition (workflow des decors,
etape 2). Il garde le sujet du decor du 24/11 : un vieux cimetiere la nuit, une grande lune pale, des croix de pierre,
des arbres morts, un sentier clair. Mais tout s'y pose au sol par la camera du gabarit (decor_gabarit.py) : l'horizon a
y = 120 sur le plan, le point de fuite au centre, chaque objet a la taille de sa profondeur. Les ennemis se tiennent sur
une terre battue, nue et plate, qui couvre la zone des pieds et la place du heros ; les croix, les steles et les arbres
restent derriere l'arc ou sur les cotes, hors de la bande des ennemis. La lune est au ciel, en haut a droite, au-dessus
des tetes.

    python decor_graveyard_combat.py <plan.png> [<controle.png>] [--variante allee|cercle|eparses|chapelle|arene|scene]

Six variantes, faites le 28/11 ; eparses est le plan du decor installe, scene celui du decor d'arene :
  allee     l'allee : des rangees de tombes fuient de part et d'autre de la terre battue ; le sentier part de sous le
            heros, la traverse et tourne vers une grille, au fond a droite
  cercle    le cercle : un muret de pierre rompu entoure la terre battue, comme une arene, et les tombes rayonnent
            au-dela ; un grand arbre mort au fond a gauche ; le sentier s'arrete au bord du cercle
  eparses   les tombes eparses (proposee le 28/11) : pas de sol a part, un seul sentier etroit en S, sans grille au bout :
            il passe entre le Kobold et la Faucheuse (places 1 et 2), derriere l'arc, puis repart a droite et se perd au
            loin ; au milieu de l'ecran, derriere la Faucheuse, deux chemins plus etroits s'en ecartent et filent en
            biais vers les coins du fond, a gauche et a droite, entre les tombes ; les tombes sont semees par-ci par-la autour des places des ennemis, sans en
            recouvrir aucun
  chapelle  la chapelle en ruine : le dallage de sa nef fait le sol des ennemis, son mur aux arches brisees ferme le
            fond ; quelques tombes sur les cotes
  scene     la scene (28/11) : un sol de cimetiere partout, sans bord marque ; le milieu reste libre pour les
            ennemis, des tombes a toutes les profondeurs autour, plus serrees au fond, un mausolee a gauche, de grosses
            tombes aux coins du premier plan. Faite apres l'arene, qui se lisait trop comme une arene
  arene     l'arene (28/11) : une grande terre battue, sans sentier, qui couvre tout le milieu et le bas de l'ecran,
            bordee de deux rangs de tombes, comme le cercle sans son muret ; les ennemis y sont poses a des
            emplacements choisis a la main. Son plan se texture avec decor_plan_theme.py, theme cimetiere

L'image fait 1280 x 720, deux fois la grille du decor. <controle.png> recoit le plan sous le gabarit et ce que
l'interface recouvre, a la taille de l'ecran (decor_gabarit.py --interface --legende).
"""
import argparse
import math
import random

from PIL import Image, ImageDraw, ImageFilter

import decor_gabarit as dg
from decor_forest_combat import CLEARING_RONDE, clearing_edge, far, in_clearing, mix, path_dist

W, H = 1280, 720
cam = dg.Camera(W)
HZ = cam.horizon
SKY_TOP, SKY_LOW, MOON = (18, 28, 46), (52, 80, 98), (236, 226, 206)
GROUND, GROUND_FAR = (30, 38, 48), (62, 80, 92)
EARTH, EARTH_RIM = (96, 94, 92), (66, 72, 76)
ARENA_EARTH = ((58, 66, 70), (44, 52, 60))  # la terre de l'arene, plus sombre : elle couvre tout le bas de l'ecran
PATH, PATH_FAR = (150, 136, 122), (128, 130, 132)
STONE, STONE_LIT, TREE, IRON = (66, 70, 86), (124, 130, 144), (34, 32, 44), (26, 26, 34)
FLAG, FLAG_JOINT = (104, 106, 110), (62, 66, 72)
MOON_AT = (1000, 70, 36)  # la lune, sur le plan : au ciel, a droite, au-dessus de la tete du Gobelin

VARIANTES = {
    "allee": dict(sol="terre", sentier=[(0.0, 1.0), (0.0, 1.5), (0.2, 2.2), (0.4, 2.8), (0.45, 3.3), (0.7, 4.4), (1.0, 5.8)]),
    "cercle": dict(sol="terre", sentier=[(0.0, 1.0), (0.0, 1.5), (0.0, 1.75)]),
    "eparses": dict(sol="aucun", sentier=[(0.0, 1.0), (0.0, 1.44), (-0.08, 1.79), (-0.25, 2.26), (-0.37, 2.81),
                                          (-0.38, 3.69), (0.0, 4.52), (0.56, 5.41), (0.96, 7.15), (0.98, 10.08)],
                    branches=[[(-0.32, 3.95), (-0.8, 4.8), (-2.0, 6.2), (-3.8, 8.2), (-6.0, 10.5)],
                              [(0.12, 4.65), (0.9, 5.4), (2.2, 6.7), (4.0, 8.6), (6.2, 11.0)]]),
    "chapelle": dict(sol="dalles", sentier=[(0.0, 1.0), (0.0, 1.5), (0.0, 1.7)]),
    "scene": dict(sol="aucun", fond_sol=((54, 62, 64), GROUND_FAR), sentier=[(0.0, 0.01), (0.0, 0.02)]),
    "arene": dict(sol="terre", clairiere=dict(a=1.6, zc=2.95, b=2.0), terre=ARENA_EARTH,
                  sentier=[(0.0, 0.01), (0.0, 0.02)]),  # pas de sentier : un sentier hors de l'image
}
WALL_Z = 5.3  # le mur de la chapelle
PATH_HALF = 0.12  # la demi-largeur du sentier, en rayons de l'arc
BRANCH_HALF = 0.08  # et celle des chemins qui s'en ecartent


def paths(v, lat, z):
    """La distance au plus proche des chemins, rapportee a sa demi-largeur, et sa part du bout : le sentier, puis ses
    branches."""
    best = path_dist(v["sentier"], lat, z, PATH_HALF)
    for b in v.get("branches", ()):
        d, end = path_dist(b, lat, z, BRANCH_HALF)
        if d < best[0]:
            best = (d, end)
    return best


def ground(variante):
    """Le sol, sous l'horizon, a la grille du decor (640 x 360) : la terre du cimetiere, la terre battue, le sentier."""
    v = VARIANTES[variante]
    g = dg.Camera(640)
    img = Image.new("RGB", (640, 360), GROUND)
    px = img.load()
    rnd = random.Random(5)
    cells = {}
    for y in range(math.ceil(g.horizon) + 1, 360):
        z = g.z(y + 0.5)
        t = far(z)
        base = mix(*v.get("fond_sol", (GROUND, GROUND_FAR)), t ** 0.7)
        for x in range(640):
            lat = g.lateral(x + 0.5, z)
            col = base
            e = 9.0 if v["sol"] == "aucun" else in_clearing(lat, z, v.get("clairiere", CLEARING_RONDE))
            if v["sol"] == "dalles" and abs(lat) < 2.4 and z < WALL_Z:
                e = min(e, 0.5)  # la nef : le dallage va du bas de l'ecran jusqu'au mur
            if e < 1:
                earth, rim = v.get("terre", (EARTH, EARTH_RIM))
                col = mix(earth, rim, max(0.0, (e - 0.8) / 0.2) ** 1.5)
                if v["sol"] == "dalles":
                    s = 0.22
                    cz = math.floor(z / s)
                    cx = math.floor(lat / s + 0.5 * (cz % 2))
                    fx, fz = (lat / s + 0.5 * (cz % 2)) % 1, (z / s) % 1
                    tone = cells.setdefault((cx, cz), rnd.uniform(-12, 8))
                    if tone < -10:
                        col = mix(GROUND, FLAG, 0.4)  # une dalle manque, la terre parait
                    elif fx < 0.05 or fz < 0.07:
                        col = mix(FLAG_JOINT, FLAG, 0.35)
                    else:
                        col = tuple(round(c + tone) for c in FLAG)
                    col = mix(col, GROUND_FAR, t ** 0.8 * 0.6)
            d, end = paths(v, lat, z)
            if d < 1:
                tone = mix(PATH, PATH_FAR, t ** 0.8)
                col = mix(tone, col, max(0.0, (end - 0.75) / 0.25))  # le bout du sentier se perd dans la terre
            px[x, y] = col
    return img


def cross(d, x, y, h, w, fill, lit):
    """Une croix de pierre sur son socle : (x, y) est le milieu de son pied, h et w sa hauteur et sa largeur."""
    t = max(1.5, w / 6)
    d.rectangle([x - w * 0.55, y - h * 0.12, x + w * 0.55, y], fill=fill)
    d.rectangle([x - t, y - h, x + t, y], fill=fill)
    d.rectangle([x - w / 2, y - h * 0.74 - t, x + w / 2, y - h * 0.74 + t], fill=fill)
    if lit and w > 8:
        d.rectangle([x - t, y - h, x - t + max(1, t / 2), y - h * 0.14], fill=lit)


def slab(d, x, y, h, w, fill, lit):
    """Une stele au sommet arrondi."""
    d.rectangle([x - w / 2, y - h + w / 2, x + w / 2, y], fill=fill)
    d.pieslice([x - w / 2, y - h, x + w / 2, y - h + w], 180, 360, fill=fill)
    if lit and w > 8:
        d.arc([x - w / 2, y - h, x + w / 2, y - h + w], 190, 290, fill=lit, width=max(1, round(w / 10)))


def dead_tree(d, x, y, h, w, fill, rnd, lean=0.0, angles=(0.6, 1.25, 1.9, 2.5)):
    """Un arbre mort : un tronc qui s'affine, et des branches nues qui se divisent, dans les directions angles."""
    top = (x + lean * h, y - h * 0.62)
    d.polygon([(x - w, y), (x - w * 0.35 + lean * h * 0.5, y - h * 0.4), (top[0] - w * 0.2, top[1]),
               (top[0] + w * 0.2, top[1]), (x + w * 0.35 + lean * h * 0.5, y - h * 0.4), (x + w, y)], fill=fill)
    for side in (-1, 1):  # deux racines
        d.polygon([(x - w * 0.4, y - w * 0.4), (x + w * 0.4, y - w * 0.4), (x + side * w * 2.2, y + w * 0.3),
                   (x + side * w * 1.6, y + w * 0.4)], fill=fill)

    def branch(p, angle, length, width, depth):
        q = (p[0] + math.cos(angle) * length, p[1] - math.sin(angle) * length)
        d.line([p, q], fill=fill, width=max(1, round(width)))
        if depth:
            for da in (-0.5, 0.45):
                branch(q, angle + da + rnd.uniform(-0.2, 0.2), length * rnd.uniform(0.55, 0.75), width * 0.6, depth - 1)

    for a in angles:
        branch(top, a + rnd.uniform(-0.15, 0.15), h * rnd.uniform(0.2, 0.3), w * 0.7, 3)


def gate(d, x, y, h, w, fill):
    """La grille du cimetiere : deux piliers de pierre et un arc de fer forge."""
    p = w * 0.12
    for side in (-1, 1):
        d.rectangle([x + side * w / 2 - p, y - h, x + side * w / 2 + p, y], fill=STONE)
        d.rectangle([x + side * w / 2 - p * 1.4, y - h - p, x + side * w / 2 + p * 1.4, y - h], fill=STONE)
    d.arc([x - w / 2, y - h * 1.35, x + w / 2, y - h * 0.65], 180, 360, fill=fill, width=max(1, round(p * 0.5)))
    for k in range(1, 8):
        bx = x - w / 2 + w * k / 8
        d.line([(bx, y), (bx, y - h * 0.8)], fill=fill, width=max(1, round(p * 0.3)))


def mausoleum(d, x, y, h, w, fill, lit, dark):
    """Un mausolee : un petit edifice de pierre, son fronton et sa porte noire ; (x, y) est le milieu de son pied."""
    d.rectangle([x - w / 2, y - h * 0.72, x + w / 2, y], fill=fill)
    d.polygon([(x - w * 0.6, y - h * 0.72), (x, y - h), (x + w * 0.6, y - h * 0.72)], fill=fill)
    d.line([(x - w * 0.6, y - h * 0.72), (x, y - h)], fill=lit, width=max(1, round(w / 30)))
    d.rectangle([x - w * 0.16, y - h * 0.46, x + w * 0.16, y], fill=dark)
    d.pieslice([x - w * 0.16, y - h * 0.56, x + w * 0.16, y - h * 0.36], 180, 360, fill=dark)


def free_middle(lat, z, rnd_edge):
    """La scene laisse libre le milieu de son sol, ou se tiendront les ennemis : une zone sans bord marque, dont la
    limite varie d'une tombe a l'autre (rnd_edge, de 0 a 1)."""
    return (lat / 1.2) ** 2 + ((z - 2.75) / 1.5) ** 2 < 1.0 + 0.45 * rnd_edge


def chapel_wall(img, background, rnd):
    """Le mur de la chapelle en ruine, a la profondeur WALL_Z : des baies en arc brise, un faite rompu, ouvert sur
    le ciel la ou la lune se leve. Les baies laissent voir ce qui est derriere le mur (le plan sans le mur)."""
    y0 = cam.y(WALL_Z)
    xl, xr = cam.x(-3.2, WALL_Z), cam.x(3.2, WALL_Z)
    hmax = cam.px(0.95, WALL_Z)
    mask = Image.new("L", img.size, 0)
    md = ImageDraw.Draw(mask)
    # le faite : rompu, et effondre a droite, sous la lune
    top = [(xl, y0)]
    for i in range(13):
        x = xl + (xr - xl) * i / 12
        drop = 0.55 if 0.62 < i / 12 < 0.9 else rnd.uniform(0.0, 0.18)
        top.append((x, y0 - hmax * (1 - drop)))
    top.append((xr, y0))
    md.polygon(top, fill=255)
    # les baies : cinq arcs brises, ouverts sur le fond
    bays = 5
    bw = (xr - xl) / bays
    hole = Image.new("L", img.size, 0)
    hd = ImageDraw.Draw(hole)
    for i in range(bays):
        cx = xl + bw * (i + 0.5)
        half = bw * 0.3
        spring = y0 - hmax * 0.42
        tip = y0 - hmax * 0.78
        hd.rectangle([cx - half, spring, cx + half, y0], fill=255)
        hd.pieslice([cx - half, tip, cx + half, spring + (spring - tip)], 180, 360, fill=255)
    wall = Image.new("RGB", img.size, mix(STONE, GROUND_FAR, 0.35))
    wd = ImageDraw.Draw(wall)
    for k in range(int(hmax / 6)):  # les assises de pierre
        yy = y0 - k * 6
        wd.line([(xl, yy), (xr, yy)], fill=mix(STONE, GROUND_FAR, 0.5), width=1)
    img.paste(wall, (0, 0), mask)
    md2 = Image.new("L", img.size, 0)
    md2.paste(hole, (0, 0), mask)
    img.paste(background, (0, 0), md2)


# les places des ennemis sur l'arc (B104), en 1080p : les tombes eparses les evitent, et celle du heros
SLOTS = [(dg.ARC["cx"] + dg.ARC["rx"] * math.sin(math.radians(a)), dg.ARC_CY - dg.ARC["ry"] * math.cos(math.radians(a)))
         for a in (-64, -32, 0, 32, 64)]


def around_enemies(x, y, w, h):
    """Une tombe de pied x - w/2 a x + w/2 en y et de hauteur h (pixels du plan) laisse-t-elle chaque ennemi et le heros
    visibles ? Elle peut se tenir entre deux ennemis, derriere eux ou devant eux, pourvu qu'elle ne recouvre ni leur
    silhouette ni le sol sous leurs pieds, et elle laisse au heros et a ses medaillons leur place."""
    x0, x1, top, ye = (x - w / 2) / cam.s, (x + w / 2) / cam.s, (y - h) / cam.s, y / cam.s
    for xs, ys in SLOTS:  # la silhouette d'un ennemi : 260 pixels de large, 320 de haut, et 40 de sol sous ses pieds
        if x1 > xs - 130 and x0 < xs + 130 and top < ys + 40 and ye > ys - 320:
            return False
    return not (x1 > dg.ARC["cx"] - 260 and x0 < dg.ARC["cx"] + 260 and ye > dg.HERO_FEET - 340)


def plan(variante="allee"):
    v = VARIANTES[variante]
    rnd = random.Random(11)
    img = Image.new("RGB", (W, H), SKY_TOP)
    d = ImageDraw.Draw(img)

    # le ciel de nuit, ses etoiles et la lune, avec son halo
    for y in range(0, math.ceil(HZ) + 2):
        t = (y / HZ) ** 1.3
        d.line([(0, y), (W, y)], fill=mix(SKY_TOP, SKY_LOW, min(1.0, t)))
    mx, my, mr = MOON_AT
    halo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for r in range(mr * 4, mr, -3):
        hd.ellipse([mx - r, my - r, mx + r, my + r], fill=(120, 140, 150, round(10 + 60 * (1 - (r - mr) / (mr * 3)) ** 2)))
    img = Image.alpha_composite(img.convert("RGBA"), halo).convert("RGB")
    d = ImageDraw.Draw(img)
    for _ in range(70):
        sx, sy = rnd.uniform(0, W), rnd.uniform(40, HZ - 10)
        if math.hypot(sx - mx, sy - my) > mr * 2.5:
            d.rectangle([sx, sy, sx + 1, sy + 1], fill=(150, 160, 170))
    d.ellipse([mx - mr, my - mr, mx + mr, my + mr], fill=MOON)
    # des collines basses a l'horizon, et des arbres morts lointains
    d.polygon([(0, HZ - 10), (260, HZ - 18), (560, HZ - 8), (820, HZ - 20), (1080, HZ - 12), (W, HZ - 16), (W, HZ + 2), (0, HZ + 2)],
              fill=mix(SKY_LOW, GROUND_FAR, 0.6))
    sol = ground(variante).resize((W, H), Image.NEAREST)
    img.paste(sol.crop((0, math.ceil(HZ) + 2, W, H)), (0, math.ceil(HZ) + 2))
    d = ImageDraw.Draw(img)

    cl = v.get("clairiere", CLEARING_RONDE)

    def blocked(lat, z, size):
        """Rien ne se pose sur la terre battue des ennemis ni sur le sentier."""
        if v["sol"] not in ("dalles", "aucun") and in_clearing(lat, z, cl) < 1 + size / cl["a"]:
            return True
        dist, _ = paths(v, lat, z)
        return dist < 1 + size / PATH_HALF

    things = []
    for _ in range(26):  # des arbres morts lointains, sur l'horizon
        z = rnd.uniform(9, 30)
        things.append(("arbre", z, cam.lateral(rnd.uniform(-40, W + 40), z), rnd.uniform(0.9, 1.4)))
    for _ in range(90):  # des tombes lointaines
        z = rnd.uniform(6, 16)
        things.append((rnd.choice(("croix", "stele")), z, cam.lateral(rnd.uniform(0, W), z), 0.0))
    if variante == "allee":
        for side in (-1, 1):
            for row in range(4):
                lat0 = side * (2.05 + 0.32 * row)
                for k in range(26):
                    z = 1.3 + 0.42 * k + 0.2 * row
                    things.append((rnd.choice(("croix", "stele", "stele")), z, lat0 + 0.12 * (z - 1.3) * side * 0.1, 0.0))
            # une rangee qui fuit derriere la terre battue, de part et d'autre du sentier
        for k in range(10):
            for lat in (-1.6, -1.1, -0.6, 1.5, 2.0):
                things.append((rnd.choice(("croix", "stele")), 4.7 + 0.5 * k, lat + rnd.uniform(-0.08, 0.08), 0.0))
        things.append(("grille", 6.0, 1.05, 0.0))
    elif variante in ("cercle", "arene"):
        steps = 90
        for i in range(steps if variante == "cercle" else 0):  # le muret, en troncons, rompu par endroits
            if rnd.random() < 0.18:
                continue
            pts = []
            for th in (2 * math.pi * i / steps, 2 * math.pi * (i + 1) / steps):
                r = 1.04 * clearing_edge(th)
                pts.append((cl["a"] * r * math.cos(th), cl["zc"] + cl["b"] * r * math.sin(th)))
            if min(p[1] for p in pts) > cam.z_bas:
                things.append(("muret", max(p[1] for p in pts), pts[0][0], pts))
        for ring, count in ((1.2, 30), (1.42, 38)):
            for i in range(count):
                th = 2 * math.pi * i / count + ring
                r = ring * clearing_edge(th)
                lat = cl["a"] * r * math.cos(th)
                z = cl["zc"] + cl["b"] * r * math.sin(th)
                if z > cam.z_bas:
                    things.append((rnd.choice(("croix", "croix", "stele")), z, lat, 0.0))
        things.append(("grand", 5.6, -1.9, 1.0))
    elif variante == "eparses":
        for _ in range(260):  # semees par-ci par-la autour de l'arc, quelques-unes seulement au premier plan
            z = rnd.uniform(cam.z_bas + 0.05, 1.8) if rnd.random() < 0.12 else rnd.uniform(1.8, 6.5)
            lat = cam.lateral(rnd.uniform(-60, W + 60), z)
            things.append((rnd.choice(("croix", "stele", "stele", "penchee")), z, lat, 0.0))
        things.append(("grand", 6.8, -2.2, 1.0))
    elif variante == "scene":
        for _ in range(300):  # des tombes a toutes les profondeurs, hors du milieu ; plus serrees au fond
            z = rnd.uniform(cam.z_bas + 0.25, 4.4) if rnd.random() < 0.55 else rnd.uniform(4.4, 9.0)
            lat = cam.lateral(rnd.uniform(-60, W + 60), z)
            if not free_middle(lat, z, rnd.random()):
                things.append((rnd.choice(("croix", "stele", "stele", "penchee")), z, lat, 0.0))
        for x in (40, 130, 230, 1050, 1150, 1240):  # aux coins du premier plan, de grosses tombes
            z = rnd.uniform(1.26, 1.4)
            things.append((rnd.choice(("croix", "stele")) + "_coin", z, cam.lateral(x, z), 0.0))
        things.append(("mausolee", 6.4, -2.5, 0.0))
        things.append(("grand", 8.0, 0.9, 1.0))
    else:
        for side in (-1, 1):
            for k in range(14):
                z = rnd.uniform(cam.z_bas + 0.1, WALL_Z - 0.2)
                lat = side * rnd.uniform(2.5, 3.4)
                things.append((rnd.choice(("croix", "stele")), z, lat, 0.0))
    for x in (40, W - 40):  # les deux grands arbres morts du premier plan, aux bords
        things.append(("bord", 1.38, cam.lateral(x, 1.38), 1.0))

    placed = []  # les pieds des tombes eparses deja posees : deux tombes ne se recouvrent pas
    walled = variante != "chapelle"
    blurred = False
    for kind, z, lat, size in sorted(things, key=lambda t: -t[1]):
        if not walled and z < WALL_Z:
            chapel_wall(img, img.copy(), rnd)
            d = ImageDraw.Draw(img)
            walled = True
        if not blurred and z < 9:
            img = img.filter(ImageFilter.GaussianBlur(1.2))  # le lointain, a peine flou
            d = ImageDraw.Draw(img)
            blurred = True
        if variante == "chapelle" and z > WALL_Z and kind in ("croix", "stele"):
            continue
        x, y = cam.sol(lat, z)
        t = far(z)
        stone, lit = mix(STONE, GROUND_FAR, t ** 0.6), mix(STONE_LIT, GROUND_FAR, t ** 0.6)
        if kind == "muret":
            (la, za), (lb, zb) = size
            (xa, ya), (xb, yb) = cam.sol(la, za), cam.sol(lb, zb)
            ha, hb = cam.px(0.05, za), cam.px(0.05, zb)
            if cam.libre(min(xa, xb), max(xa, xb), max(ya, yb)):
                d.polygon([(xa, ya), (xb, yb), (xb, yb - hb), (xa, ya - ha)], fill=stone)
                d.line([(xa, ya - ha), (xb, yb - hb)], fill=lit, width=max(1, round(ha / 5)))
        elif kind in ("croix_coin", "stele_coin"):
            h = min(cam.px(0.2 if kind == "croix_coin" else 0.14, z), 150 * cam.s) * rnd.uniform(0.7, 1.0)
            w = min(cam.px(0.11 if kind == "croix_coin" else 0.1, z), 80 * cam.s) * rnd.uniform(0.8, 1.0)
            (cross if kind == "croix_coin" else slab)(d, x, y, h, w, stone, lit)
        elif kind == "mausolee":
            w, h = cam.px(0.55, z), cam.px(0.62, z)
            mausoleum(d, x, y, h, w, stone, lit, IRON)
        elif kind in ("croix", "stele", "penchee"):
            h = cam.px(0.2 if kind == "croix" else 0.13, z) * rnd.uniform(0.85, 1.15)
            w = cam.px(0.11 if kind == "croix" else 0.09, z)
            if variante == "eparses":
                h, w = min(h, 120 * cam.s), min(w, 64 * cam.s)  # au premier plan, des tombes basses, qui ne barrent rien
                free = around_enemies(x, y, w * 1.4, h) and all(
                    abs(x - px_) > (w + pw) * 0.9 or abs(y - py_) > max(h, ph) * 0.45 for px_, py_, pw, ph in placed)
            elif variante == "scene":
                h, w = min(h, 120 * cam.s), min(w, 64 * cam.s)
                free = all(abs(x - px_) > (w + pw) * 0.9 or abs(y - py_) > max(h, ph) * 0.45 for px_, py_, pw, ph in placed)
            else:
                free = cam.libre(x - w * 0.6, x + w * 0.6, y)
            if z < 6 and (blocked(lat, z, 0.08) or not free):
                continue
            if variante in ("eparses", "scene"):
                placed.append((x, y, w, h))
            if variante in ("eparses", "scene") and z < 8:  # la tombe a sa butte de terre retournee
                d.ellipse([x - w * 0.8, y - w * 0.12, x + w * 0.8, y + w * 0.3], fill=mix(GROUND, EARTH, 0.3))
            if kind == "penchee":  # une stele qui penche : dessinee a part, puis tournee sur son pied
                tile = Image.new("RGBA", (round(w * 3) + 4, round(h * 1.6) + 4), (0, 0, 0, 0))
                slab(ImageDraw.Draw(tile), tile.width / 2, tile.height - 2, h, w, stone + (255,), lit + (255,))
                tile = tile.rotate(rnd.choice((-1, 1)) * rnd.uniform(8, 18), resample=Image.BICUBIC,
                                   center=(tile.width / 2, tile.height - 2))
                img.paste(tile, (round(x - tile.width / 2), round(y - tile.height + 2)), tile)
                d = ImageDraw.Draw(img)
            else:
                (cross if kind == "croix" else slab)(d, x, y, h, w, stone, lit)
        elif kind == "grille":
            w, h = cam.px(0.5, z), cam.px(0.32, z)
            if cam.libre(x - w / 2, x + w / 2, y):
                gate(d, x, y, h, w, IRON)
        elif kind in ("arbre", "grand", "bord"):
            h = cam.px(size, z)
            w = cam.px(0.06 if kind == "arbre" else 0.05, z)
            if kind != "bord" and not cam.libre(x - w, x + w, y):
                continue
            if variante == "scene" and kind == "arbre" and abs(x - MOON_AT[0]) < MOON_AT[2] * 2.5:
                continue  # la lune reste degagee
            if kind == "bord":  # les branches des arbres du bord partent vers l'exterieur, et laissent la lune libre
                left = lat < 0
                dead_tree(d, x, y, h, w, TREE, rnd, 0.1 if left else -0.1, (1.5, 2.0, 2.6) if left else (0.5, 1.05, 1.5))
            else:
                dead_tree(d, x, y, h, w, mix(TREE, GROUND_FAR, t ** 0.6), rnd)
    return img


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("plan")
    ap.add_argument("controle", nargs="?")
    ap.add_argument("--variante", default="allee", choices=sorted(VARIANTES))
    a = ap.parse_args()
    image = plan(a.variante)
    image.save(a.plan)
    if a.controle:
        canvas = dg.draw(image.convert("RGBA").resize(dg.SCREEN, Image.NEAREST), interface=True)
        dg.legend(canvas, interface=True).convert("RGB").save(a.controle)
