"""Le gabarit de perspective des decors de combat (B111), et le controle d'une image sur lui.

Tous les decors de combat suivent la meme camera. L'arc des ennemis (B104) se lit comme un cercle pose au sol, vu
par une camera droite, sans plongee : en 1080p, ses pieds vont de y = 530 au centre a y = 700 aux bords, son point
le plus proche passe sous le heros en y = 1130, sa demi-largeur est de 760 ; les pieds du heros sont en y = 940
(B109), sur le meme sol. L'horizon est a y = 180 (y = 60 sur la grille du decor), le point de fuite au centre de
l'ecran : la camera en decoule, une ouverture de 60 degres. Le sol est libre et plat dans la zone des pieds et a la
place du heros ; les objets debout se posent derriere l'arc ou sur les cotes, a l'echelle de leur profondeur. Les
ennemis gardent leur taille x1 : c'est une convention de scene, la vraie taille serait x0,46 au centre de l'arc.

Pour un script de plan (decor_<nom>.py), les mesures du sol sont en rayons de l'arc : un rayon vaut 760 pixels
d'ecran a la profondeur du centre de l'arc. La profondeur z se compte depuis la camera.

    from decor_gabarit import Camera
    cam = Camera(1280)                  # la camera, dans les pixels d'une image de 1280 de large (le plan)
    x, y = cam.sol(lateral, z)          # ou tombe un point du sol
    cam.px(longueur, z)                 # combien de pixels fait une longueur du sol, ou une hauteur, a la profondeur z
    cam.libre(x0, x1, y)                # un objet debout, son pied de x0 a x1 en y, laisse-t-il l'arc et le heros ?
    cam.reserve(x, y)                   # ce point du sol est-il dans la zone des pieds ou a la place du heros ?
    cam.zc, cam.z_fond, cam.z_heros     # le centre de l'arc, l'arriere de la zone des pieds, le heros

En ligne de commande, le gabarit pose ses reperes sur une image, a la taille d'un ecran en 1080p :

    python decor_gabarit.py <sortie.png> [<image>] [--interface] [--legende]

<image> est un plan, une image generee ou le .aseprite d'un decor ; sans elle, le gabarit est pose sur un fond
neutre. --interface ajoute, en voile clair, ce que l'interface du combat recouvre (B108, B109) ; --legende ajoute une
bande de legende sous l'ecran. Voir ../docs/workflow_decor.md, etape 2.
"""
import argparse
import math

from PIL import Image, ImageDraw

SCREEN = (1920, 1080)
HORIZON = 180                     # B111
ARC = dict(cx=960, rx=760, ry=300)  # B104
HERO_FEET = 940                   # B109
ARC_CY = HERO_FEET - 110          # le centre de l'ellipse de l'arc a l'ecran : ses pieds vont de 530 a 700
FAR, NEAR = ARC_CY - ARC["ry"], ARC_CY + ARC["ry"]
BAND = (190, 1730)                # la bande ou se tiennent les ennemis, leurs bords compris (B104)
FEET_X = (260, 1660)              # les pieds les plus a gauche et a droite
FOND = 80                         # la zone des pieds s'etend de 80 pixels derriere l'arc...
DEVANT = 14                       # ...et de 14 devant
HERO_PLACE = (150, 26)            # la place du heros : une ellipse sous ses pieds, demi-axes en pixels
HERO_H = 268                      # la hauteur du heros a l'ecran, en 1080p

GREEN, YELLOW, CYAN, RED, VEIL = (105, 240, 174), (255, 214, 90), (0, 229, 255), (255, 82, 82), (236, 230, 216)
# ce que l'interface recouvre, en 1080p (B108, B109) : la barre du haut, l'orbe du mana et le sceau, les piles, la
# main au repos (a 50 %, a moitie sous le bas de l'ecran), les medaillons des signatures et la barre du heros
INTERFACE = [("rect", (0, 0, 1920, 56)),
             ("disque", (465, 1000, 72)), ("disque", (1455, 1000, 68)),
             ("rect", (30, 960, 112, 1080)), ("rect", (1808, 960, 1890, 1080)),
             ("rect", (770, 1018, 1150, 1080)),
             ("disque", (765, 820, 44)), ("disque", (1155, 820, 44)),
             ("rect", (850, 610, 1070, 660))]


def arc_y(x):
    """Les pieds d'un ennemi place en x sur l'arc, a l'ecran en 1080p."""
    t = max(0.0, 1 - ((x - ARC["cx"]) / ARC["rx"]) ** 2)
    return ARC_CY - ARC["ry"] * math.sqrt(t)


class Camera:
    """La camera du gabarit, dans les pixels d'une image de `largeur` de large, au format 16:9."""

    def __init__(self, largeur=SCREEN[0]):
        self.s = largeur / SCREEN[0]
        self.size = (largeur, round(SCREEN[1] * self.s))
        a, b = FAR - HORIZON, NEAR - HORIZON
        self.zc = (b / a + 1) / (b / a - 1)   # la profondeur du centre de l'arc
        self._fh = a * (self.zc + 1)          # la focale fois la hauteur de la camera, en pixels d'ecran
        self._f = ARC["rx"] * self.zc         # la focale, en pixels d'ecran
        self.fov = math.degrees(2 * math.atan(SCREEN[0] / 2 / self._f))
        self.horizon = HORIZON * self.s
        self.z_heros = self._z(HERO_FEET)
        self.z_fond = self._z(FAR - FOND)     # l'arriere de la zone des pieds, au centre
        self.z_bas = self._z(SCREEN[1])       # le sol au bas de l'ecran

    def _z(self, y_ecran):
        return self._fh / (y_ecran - HORIZON)

    def y(self, z):
        return (HORIZON + self._fh / z) * self.s

    def x(self, lateral, z):
        return (SCREEN[0] / 2 + self._f * lateral / z) * self.s

    def sol(self, lateral, z):
        return self.x(lateral, z), self.y(z)

    def z(self, y):
        """La profondeur du sol a la hauteur y de l'image (sous l'horizon)."""
        return self._z(y / self.s)

    def lateral(self, x, z):
        return (x / self.s - SCREEN[0] / 2) * z / self._f

    def px(self, longueur, z):
        return self._f * longueur / z * self.s

    def taille_vraie(self, y):
        """La taille, en vraie perspective, d'une chose dont les pieds sont en y, rapportee a celle du heros."""
        return (y / self.s - HORIZON) / (HERO_FEET - HORIZON)

    def reserve(self, x, y):
        """Ce point du sol est-il dans la zone des pieds ou a la place du heros ?"""
        xe, ye = x / self.s, y / self.s
        if FEET_X[0] <= xe <= FEET_X[1] and arc_y(xe) - FOND <= ye <= arc_y(xe) + DEVANT:
            return True
        return ((xe - SCREEN[0] / 2) / HERO_PLACE[0]) ** 2 + ((ye - HERO_FEET) / HERO_PLACE[1]) ** 2 <= 1

    def libre(self, x0, x1, y):
        """Un objet debout, dont le pied va de x0 a x1 a la hauteur y, laisse-t-il libres l'arc et le heros ?
        Il le fait s'il se tient derriere la zone des pieds, ou sur les cotes, hors de la bande des ennemis."""
        ye = y / self.s
        for k in range(17):
            xe = (x0 + (x1 - x0) * k / 16) / self.s
            if BAND[0] <= xe <= BAND[1] and ye >= arc_y(min(max(xe, FEET_X[0]), FEET_X[1])) - FOND:
                return False
        return True


def _font(size):
    from decor_controle import font
    return font(size)


def load(path):
    """Une image a la taille de l'ecran : un plan, une image generee, ou le .aseprite d'un decor."""
    if path.lower().endswith(".aseprite"):
        from decor_controle import flat
        im = flat(path, "gabarit_decor")
    else:
        im = Image.open(path)
    im = im.convert("RGBA")
    if im.width * 9 != im.height * 16:
        raise SystemExit(f"{path} : {im.width} x {im.height} n'est pas au format 16:9")
    return im.resize(SCREEN, Image.NEAREST if im.width <= SCREEN[0] else Image.LANCZOS)


def draw(canvas, interface=False, alpha=130):
    """Les reperes du gabarit sur une image de la taille de l'ecran : l'horizon et son point de fuite, la grille du
    sol, la zone des pieds et la place du heros, et la taille vraie du heros a la place de l'ennemi du centre."""
    cam = Camera()
    W, H = SCREEN
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    if interface:
        for kind, g in INTERFACE:
            if kind == "rect":
                d.rectangle(g, fill=VEIL + (70,), outline=VEIL + (160,), width=2)
            else:
                cx, cy, r = g
                d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=VEIL + (70,), outline=VEIL + (160,), width=2)
    for k in range(-30, 31):
        lat = k * 0.25
        d.line([cam.sol(lat, cam.z_bas), cam.sol(lat, 60)], fill=CYAN + (alpha,), width=1)
    z = cam.z_bas
    while cam.y(z) - cam.y(z + 0.25) > 4:  # la grille s'arrete ou ses lignes se toucheraient
        d.line([(0, cam.y(z)), (W, cam.y(z))], fill=CYAN + (alpha,), width=1)
        z += 0.25
    top = [(x, arc_y(x) - FOND) for x in range(FEET_X[0], FEET_X[1] + 1, 8)]
    bottom = [(x, arc_y(x) + DEVANT) for x in range(FEET_X[1], FEET_X[0] - 1, -8)]
    d.polygon(top + bottom, fill=GREEN + (60,), outline=GREEN + (255,), width=3)
    hw, hh = HERO_PLACE
    d.ellipse([W / 2 - hw, HERO_FEET - hh, W / 2 + hw, HERO_FEET + hh], fill=GREEN + (60,), outline=GREEN + (255,), width=3)
    for x in (BAND[0], BAND[1]):
        for y in range(round(FAR - FOND - 60), H, 24):
            d.line([(x, y), (x, y + 12)], fill=GREEN + (200,), width=2)
    d.line([(0, HORIZON), (W, HORIZON)], fill=YELLOW + (255,), width=3)
    d.ellipse([W / 2 - 9, HORIZON - 9, W / 2 + 9, HORIZON + 9], outline=YELLOW + (255,), width=3)
    true_h = round(HERO_H * cam.taille_vraie(FAR))
    x0 = W / 2 - 130
    for y in range(FAR - true_h, FAR, 14):
        d.line([(x0, y), (x0, min(FAR, y + 7))], fill=RED + (255,), width=4)
    canvas.alpha_composite(layer)
    ImageDraw.Draw(canvas).text((x0, FAR + 22), f"{true_h} px", font=_font(18), fill=RED + (255,), anchor="mm",
                                stroke_width=2, stroke_fill=(0, 0, 0))
    return canvas


def legend(canvas, interface=False):
    """La legende, dans une bande sous l'ecran."""
    cam = Camera()
    W, H = SCREEN
    lines = [(YELLOW, f"L'horizon à y = {HORIZON} (y = {HORIZON // 3} sur la grille du décor), son point de fuite ; une ouverture de {cam.fov:.0f}°"),
             (CYAN, "La grille du sol : un carré pour un quart du rayon de l'arc"),
             (GREEN, "La zone des pieds, la place du héros et la bande des ennemis : le sol y est libre et plat, rien ne s'y dresse devant l'arc"),
             (RED, f"La taille vraie du héros à la place de l'ennemi du centre : ×{cam.taille_vraie(FAR):.2f} ; les ennemis gardent ×1".replace(".", ","))]
    if interface:
        lines.append((VEIL, "En voile clair : ce que l'interface du combat recouvre"))
    band = 34 + 40 * len(lines)
    out = Image.new("RGBA", (W, H + band), (12, 11, 16, 255))
    out.alpha_composite(canvas)
    d = ImageDraw.Draw(out)
    for k, (col, text) in enumerate(lines):
        y = H + 30 + k * 40
        d.rectangle([40, y - 9, 58, y + 9], fill=col + (255,))
        d.text((72, y), text, font=_font(20), fill=VEIL + (255,), anchor="lm")
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("image", nargs="?")
    ap.add_argument("--interface", action="store_true")
    ap.add_argument("--legende", action="store_true")
    a = ap.parse_args()
    canvas = load(a.image) if a.image else Image.new("RGBA", SCREEN, (26, 28, 34, 255))
    draw(canvas, a.interface)
    if a.legende:
        canvas = legend(canvas, a.interface)
    canvas.convert("RGB").save(a.sortie)
    cam = Camera()
    print(f"{a.sortie} : horizon y = {HORIZON}, ouverture {cam.fov:.1f} degres ; profondeurs (en rayons de l'arc) : "
          f"bas de l'ecran {cam.z_bas:.2f}, heros {cam.z_heros:.2f}, centre de l'arc {cam.zc:.2f}, arriere de la zone des pieds {cam.z_fond:.2f}")


if __name__ == "__main__":
    main()
