"""L'esquisse du cercle du feu, vu de la caméra des héros assis (17/12/2026).

Le premier cercle généré était vu presque de dessus (ellipse de rapport 0,77).
Les héros sont vus de côté, à hauteur d'homme assis : leur sol est une ellipse
très aplatie. Cette esquisse pose le cercle à ce rapport (0,30) : des pierres
plus grosses devant, plus petites derrière, des bûches dressées en tipi, des
braises. Elle sert d'image de départ et de carte des contours à comfy_gen.py.

    python docs/presentations/2026-12-17_menu_accueil_f3/feu_esquisse.py <préfixe>

Écrit <préfixe>_base.png (l'esquisse en couleurs) et <préfixe>_edges.png (ses contours, blanc sur noir).
"""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

TAILLE = 1024
CX, CY = 512, 700          # le centre du cercle au sol
RX, RY = 360, 108          # rapport 0,30
FOND = (128, 128, 128)


def pierre(d: ImageDraw.ImageDraw, x: float, y: float, s: float, rng: random.Random) -> None:
    w, h = s * rng.uniform(1.0, 1.3), s * rng.uniform(.7, .9)
    d.ellipse((x - w, y - h, x + w, y + h * .55), fill=(62, 62, 66), outline=(30, 30, 34), width=4)
    d.ellipse((x - w * .75, y - h * .95, x + w * .55, y - h * .15), fill=(104, 102, 104))


def buche(d: ImageDraw.ImageDraw, x0, y0, x1, y1, e: int) -> None:
    d.line((x0, y0, x1, y1), fill=(52, 32, 18), width=e + 8)
    d.line((x0, y0, x1, y1), fill=(110, 68, 36), width=e)


def main(prefixe: str) -> None:
    rng = random.Random(7)
    im = Image.new("RGB", (TAILLE, TAILLE), FOND)
    d = ImageDraw.Draw(im)
    pierres = []
    n = 18
    for i in range(n):
        a = 2 * math.pi * i / n
        x, y = CX + RX * math.cos(a), CY + RY * math.sin(a)
        prof = (math.sin(a) + 1) / 2            # 0 au fond, 1 devant
        pierres.append((y, x, 34 + 30 * prof))
    pierres.sort()
    fond = [p for p in pierres if p[0] <= CY]
    devant = [p for p in pierres if p[0] > CY]
    for y, x, s in fond:
        pierre(d, x, y, s, rng)
    d.ellipse((CX - RX * .85, CY - RY * .8, CX + RX * .85, CY + RY * .8), fill=(46, 40, 38))
    d.ellipse((CX - 150, CY - 40, CX + 150, CY + 40), fill=(200, 90, 30))
    d.ellipse((CX - 90, CY - 22, CX + 90, CY + 22), fill=(255, 190, 80))
    for x0, y0, x1, y1 in [(CX - 190, CY + 30, CX + 20, CY - 210), (CX + 190, CY + 30, CX - 20, CY - 210),
                           (CX - 120, CY + 55, CX + 40, CY - 180), (CX + 130, CY + 50, CX - 30, CY - 185),
                           (CX - 230, CY + 20, CX + 230, CY + 40)]:
        buche(d, x0, y0, x1, y1, 30)
    for y, x, s in devant:
        pierre(d, x, y, s, rng)
    im.save(f"{prefixe}_base.png")
    bords = im.convert("L").filter(ImageFilter.FIND_EDGES).point(lambda v: 255 if v > 40 else 0)
    bords.save(f"{prefixe}_edges.png")
    print(f"{prefixe}_base.png, {prefixe}_edges.png")


if __name__ == "__main__":
    main(sys.argv[1])
