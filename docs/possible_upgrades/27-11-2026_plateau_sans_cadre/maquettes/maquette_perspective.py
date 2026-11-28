"""Le gabarit de perspective des decors de combat (28/11/2026), sur le melange retenu pour l'interface.

    python maquette_perspective.py <tools_dir> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Le proprietaire veut reprendre tous les decors de combat, pour que les ennemis ne flottent plus, et les faire suivre
une meme perspective. Le gabarit la tire de l'arc : ses pieds vont de y = 530 (au centre) a 700 (aux bords), et le
heros a ses pieds en y = 940. L'arc est lu comme un cercle pose au sol, vu par une camera droite (sans plongee) : la
hauteur de l'horizon fixe tout le reste, l'ouverture de la camera et sa hauteur. Deux horizons sont compares :
  dedans  : l'horizon a y = 180, juste sous les icones du haut ; une ouverture d'environ 60 degres ; le lointain se voit
  dessus  : l'horizon au-dessus de l'ecran (y = -400) ; une ouverture d'environ 34 degres, le sol vu de haut, sans ciel
Le sol se tire de la camera : x = 960 + f X / Z, y = horizon + f h / Z. Le gabarit montre l'horizon et le point de fuite,
la grille du sol, la zone des pieds (le sol doit y etre libre et plat), la place du heros, et la taille qu'aurait le
heros, en vraie perspective, a la place de l'ennemi du centre : les ennemis gardent leur taille x1 (convention de scene).

Ecrit <sortie>_gabarit_<horizon>.png, <sortie>_exemple_<horizon>.png (un plan en aplats de foret qui suit le gabarit,
le combat pose dessus) et <sortie>_diagnostic.png (les trois decors actuels, leur horizon et celui du gabarit).
C'est une maquette, pas le jeu.
"""
import math
import random
import sys

import maquette_statuts as ms  # noqa: E402  (lit sys.argv[1] comme dossier des outils ; retire la ronce de la barre)
from PIL import Image, ImageDraw, ImageFilter

mp, mi, dc = ms.mp, ms.mi, ms.dc
TOOLS = sys.argv[1]
W, H = 1920, 1080
FAR, NEAR, HALF = 530, 1130, 760   # l'arc a l'ecran : son point le plus loin, le plus proche, sa demi-largeur
HERO_Y = 940
FEET_X = (260, 1660)  # les pieds les plus a gauche et a droite : la bande des ennemis, moins une demi-creature
LEGEND = 130
HORIZONS = dict(dedans=180, dessus=-400)
TITLES = dict(dedans="L'horizon dans l'écran, à y = 180", dessus="L'horizon au-dessus de l'écran, à y = −400")
GREEN, YELLOW, CYAN, RED = (105, 240, 174), (255, 214, 90), (0, 229, 255), (255, 82, 82)
DECORS = dict(forest=("Forêt", 600), graveyard=("Cimetière", 648), dungeon=("Donjon", 510))  # l'horizon de chaque plan


class Camera:
    """La camera droite qui voit l'arc comme un cercle de rayon 1 pose au sol."""

    def __init__(self, horizon):
        self.h = horizon
        a, b = FAR - horizon, NEAR - horizon
        self.zc = (b / a + 1) / (b / a - 1)       # la profondeur du centre du cercle
        self.fh = a * (self.zc + 1)               # f fois la hauteur de la camera
        self.f = HALF * self.zc
        self.fov = math.degrees(2 * math.atan(W / 2 / self.f))

    def y(self, z):
        return self.h + self.fh / z

    def x(self, lateral, z):
        return W / 2 + self.f * lateral / z

    def z(self, y):
        return self.fh / (y - self.h)

    def scale(self, y):
        """La taille, en vraie perspective, d'une chose dont les pieds sont en y, rapportee a celle du heros."""
        return (y - self.h) / (HERO_Y - self.h)


def grid(canvas, cam, alpha=110):
    """La grille du sol, l'horizon et le point de fuite."""
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    z_bottom = cam.z(H)
    for k in range(-30, 31):
        lat = k * 0.25
        d.line([(cam.x(lat, z_bottom), H), (cam.x(lat, 60), cam.y(60))], fill=CYAN + (alpha,), width=1)
    z = z_bottom
    while cam.y(z) - cam.h > 3:
        d.line([(0, cam.y(z)), (W, cam.y(z))], fill=CYAN + (alpha,), width=1)
        z += 0.25
    if 0 <= cam.h < H:
        d.line([(0, cam.h), (W, cam.h)], fill=YELLOW + (255,), width=3)
        d.ellipse([W / 2 - 9, cam.h - 9, W / 2 + 9, cam.h + 9], outline=YELLOW + (255,), width=3)
    canvas.alpha_composite(layer)


def zones(canvas, cam):
    """La zone des pieds (le sol libre et plat), la place du heros, et la taille vraie au centre de l'arc."""
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    top = [(x, mp.arc_y(x) - mp.LIFT) for x in range(FEET_X[0], FEET_X[1] + 1, 8)]
    bottom = [(x, mp.arc_y(x) + 14) for x in range(FEET_X[1], FEET_X[0] - 1, -8)]
    d.polygon(top + bottom, fill=GREEN + (60,), outline=GREEN + (255,), width=3)
    d.ellipse([W / 2 - 150, HERO_Y - 26, W / 2 + 150, HERO_Y + 26], fill=GREEN + (60,), outline=GREEN + (255,), width=3)
    canvas.alpha_composite(layer)
    d = ImageDraw.Draw(canvas)
    true_h = round(mi.HERO_H * cam.scale(FAR))
    x0 = W / 2 - 130
    for y in range(FAR - true_h, FAR, 14):
        d.line([(x0, y), (x0, min(FAR, y + 7))], fill=RED + (255,), width=4)
    mi.outlined(d, (x0, FAR + 22), f"{true_h} px", mi.f(18), RED + (255,), stroke=2)


def legend(canvas, cam):
    """La legende, sous l'ecran : le gabarit s'agrandit d'une bande."""
    out = Image.new("RGBA", (W, H + LEGEND), (12, 11, 16, 255))
    out.alpha_composite(canvas)
    d = ImageDraw.Draw(out)
    lines = [(YELLOW, f"L'horizon à y = {cam.h}" + ("" if 0 <= cam.h < H else ", hors de l'écran") + f", et son point de fuite ; une ouverture de {cam.fov:.0f}°"),
             (CYAN, "La grille du sol : un carré pour un quart du rayon de l'arc"),
             (GREEN, "La zone des pieds et la place du héros : le sol y est libre et plat"),
             (RED, f"La taille vraie du héros, à la place de l'ennemi du centre : ×{cam.scale(FAR):.2f} ; les ennemis gardent ×1".replace(".", ","))]
    for k, (col, text) in enumerate(lines):
        x, y = 40 + (k % 2) * 960, H + 34 + (k // 2) * 44
        d.rectangle([x, y - 9, x + 18, y + 9], fill=col + (255,))
        d.text((x + 32, y), text, font=mi.f(20, False), fill=mi.INK + (255,), anchor="lm")
    return out


def plan(cam, seed=7):
    """Un plan de foret en aplats, a la grille du decor (640 x 360, agrandie trois fois), qui suit la camera."""
    rnd = random.Random(seed)
    img = Image.new("RGB", (W, H), (34, 44, 48))
    d = ImageDraw.Draw(img)
    hz = max(0, cam.h)
    # le lointain : clair au centre, plus sombre vers les bords, jusqu'a l'horizon
    for x in range(0, W, 3):
        t = 1 - min(1.0, abs(x - W / 2) / (W * 0.5))
        d.line([(x, 0), (x, hz)], fill=tuple(round(b + (lt - b) * t ** 1.4) for b, lt in zip((44, 60, 66), (132, 154, 152))), width=3)
    # le sol : de plus en plus clair vers l'horizon (la profondeur), un sentier qui file vers le point de fuite
    for y in range(int(hz), H, 3):
        t = min(1.0, max(0.0, (cam.y(cam.z(HERO_Y) * 0.8) - y) / max(1, cam.y(cam.z(HERO_Y) * 0.8) - hz)))
        d.line([(0, y), (W, y)], fill=tuple(round(b + (lt - b) * t ** 1.2) for b, lt in zip((40, 50, 46), (98, 116, 110))), width=3)
    z0, z1 = cam.z(H), 40
    d.polygon([(cam.x(-0.28, z0), H), (cam.x(0.28, z0), H), (cam.x(0.06, z1), cam.y(z1)), (cam.x(-0.06, z1), cam.y(z1))], fill=(112, 74, 56))
    # des arbres poses au sol hors de l'arc : derriere lui et sur les cotes ; leur largeur suit leur profondeur
    trees = []
    for _ in range(70):
        z = rnd.uniform(cam.zc + 1.25, cam.zc + 9)
        trees.append((z, rnd.uniform(-1.9, 1.9) * z / cam.zc))
    for _ in range(14):
        z = rnd.uniform(cam.z(H) + 0.05, cam.zc + 1.2)
        side = rnd.choice((-1, 1))
        trees.append((z, side * rnd.uniform(1.25, 1.8)))
    for z, lat in sorted(trees, reverse=True):
        x, y = cam.x(lat, z), cam.y(z)
        if not (-200 < x < W + 200) or y < 0:
            continue
        w = 0.09 * cam.f / z
        near = min(1.0, cam.zc * 1.2 / z)
        bark = tuple(round(c * (0.55 + 0.45 * near) + 120 * (1 - near) * 0.5) for c in (104, 58, 40))
        d.rectangle([x - w / 2, -10, x + w / 2, y], fill=bark)
        d.ellipse([x - w * 0.9, y - w * 0.18, x + w * 0.9, y + w * 0.18], fill=tuple(round(c * 0.8) for c in bark))
    # des rochers et de la mousse sur les cotes du sol, hors de la zone des pieds
    for _ in range(40):
        z = rnd.uniform(cam.z(H), cam.zc + 1.2)
        lat = rnd.choice((-1, 1)) * rnd.uniform(1.15, 2.2)
        x, y, r = cam.x(lat, z), cam.y(z), 0.07 * cam.f / z
        g = rnd.randint(70, 100)
        d.ellipse([x - r, y - r * 0.55, x + r, y + r * 0.25], fill=(g - 6, g + 4, g + 8))
    small = img.resize((640, 360), Image.BOX).filter(ImageFilter.GaussianBlur(0.4))
    return small.resize((W, H), Image.NEAREST).convert("RGBA")


def main():
    sortie, paladin, squelette, faucheuse = sys.argv[2:6]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"perspective_{i}") for i, p in enumerate(paths)]

    def specs():
        return [dict(im=sprites[i], tier=mi.ROW[i][0], state=mi.ROW[i][2], intent=mi.ROW[i][3]) for i in range(5)]

    shots = {}
    for key, horizon in HORIZONS.items():
        cam = Camera(horizon)
        print(f"{key} : horizon {cam.h}, ouverture {cam.fov:.1f} degres, centre de l'arc a Z = {cam.zc:.2f}, "
              f"le heros a Z = {cam.z(HERO_Y):.2f}, taille vraie au centre x{cam.scale(FAR):.2f}, aux bords x{cam.scale(700):.2f}")
        canvas = Image.new("RGBA", (W, H), (26, 28, 34, 255))
        grid(canvas, cam, alpha=150)
        zones(canvas, cam)
        sp = specs()
        mi.mixte(canvas, None, paladin, board=lambda c: ms.board(c, sp, "barre"))
        legend(canvas, cam).convert("RGB").save(f"{sortie}_gabarit_{key}.png")
        canvas = plan(cam)
        sp = specs()
        mi.mixte(canvas, None, paladin, board=lambda c: ms.board(c, sp, "barre"))
        canvas.convert("RGB").save(f"{sortie}_exemple_{key}.png")
        shots[key] = canvas
    # le diagnostic : chaque decor actuel, son horizon (rouge) et celui du gabarit retenu (jaune)
    cam = Camera(HORIZONS["dedans"])
    tiles = []
    for name, (label, horizon) in DECORS.items():
        canvas = dc.backdrop(f"{TOOLS}/../decors/{name}/combat/{name}_combat_detail.aseprite")
        sp = specs()
        mi.mixte(canvas, None, paladin, board=lambda c: ms.board(c, sp, "barre"))
        d = ImageDraw.Draw(canvas)
        for y, col, text in ((horizon, RED, f"l'horizon du décor, y = {horizon}"), (cam.h, YELLOW, f"l'horizon du gabarit, y = {cam.h}")):
            for x in range(0, W, 40):
                d.line([(x, y), (x + 24, y)], fill=col + (255,), width=4)
            mi.outlined(d, (W - 30, y - 22), text, mi.f(26), col + (255,), anchor="rm", stroke=3)
        tiles.append((label, canvas))
    sheet = Image.new("RGB", (W // 2 * 3 + 48, H // 2 + 60), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    for k, (label, canvas) in enumerate(tiles):
        x = 12 + k * (W // 2 + 12)
        sheet.paste(canvas.convert("RGB").resize((W // 2, H // 2), Image.LANCZOS), (x, 48))
        d.text((x + W // 4, 24), label, font=mi.f(22), fill=mi.INK, anchor="mm")
    sheet.save(f"{sortie}_diagnostic.png")
    print(f"{sortie}_diagnostic.png")


if __name__ == "__main__":
    main()
