"""Les images de la page « Le nuage du feu et le panoramique vers le Paladin » (17/12/2026).

Le décor, le feu, les flammes et les héros sont repris tels quels de la page
« L'écran du build, en F3 » (2026-12-17_ecran_build_f3). Le nuage du bouton et les
bouffées qui montent du feu sont dessinés ici, en pixel art, sur la grille fine x1
des sprites (un pixel de l'image = un pixel de la grille fine, 1920 de large) :
des boules empilées, peintes de l'arrière vers l'avant, chacune ombrée comme une
boule claire dessus et sombre dessous (un nuage, pas une sphère), un pli là où une boule
passe devant une autre, la base aplatie, un contour d'un pixel. La nuit, la lumière
vient du feu : un dégradé traverse tout le nuage, sombre en haut, orangé en bas, et
chaque boule n'y garde qu'un léger modelé.

    python docs/presentations/2026-12-17_ecran_build_nuage/preparer_images.py
"""
import shutil
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
AVANT = ICI.parent / "2026-12-17_ecran_build_f3" / "img"
IMG = ICI / "img"

REPRIS = ["decor_foret.png", "feu_bas.png", "berserker_assis.png", "mage_assise.png", "paladin_adosse.png",
          "paladin_face.png", "mage_face.png", "berserker_face.png"] + [f"flamme_{i}.png" for i in range(1, 6)]

# Quatre tons, du plus sombre au plus clair, le contour, la lueur du feu, et d'où vient la lumière :
# le jour d'en haut, la nuit d'en bas (le feu).
PALETTES = {
    "nuit": {"tons": [(48, 46, 58), (74, 70, 84), (116, 98, 98), (184, 124, 84)], "contour": (26, 24, 32), "feu": None, "dessous": True},
    "jour": {"tons": [(164, 170, 182), (198, 204, 214), (228, 231, 236), (248, 249, 251)], "contour": (112, 118, 132), "feu": None, "dessous": False},
}
# Le nuage du bouton, dessiné sur 240 x 100 (base aplatie à 96) puis agrandi de 1,35 avant d'être peint,
# et une bouffée (32 x 26) : (centre x, centre y, rayon), la base, et s'il porte des plis.
E = 1.35
NUAGE = (round(240 * E), round(100 * E), [(round(x * E), round(y * E), round(r * E)) for x, y, r in (
    (34, 74, 20), (62, 58, 26), (96, 44, 30), (132, 34, 32), (168, 46, 28), (200, 62, 24), (222, 76, 14),
    (50, 84, 16), (84, 80, 22), (122, 78, 26), (160, 80, 22), (194, 84, 16))], round(96 * E), True)
BOUFFEE = (32, 26, [(12, 15, 8), (20, 12, 9), (18, 18, 7)], 24, False)


def dessiner(forme, pal) -> Image.Image:
    largeur, hauteur, boules, base, plis = forme
    img = Image.new("RGBA", (largeur, hauteur), (0, 0, 0, 0))
    px = img.load()
    pris = [[False] * largeur for _ in range(hauteur)]
    # De l'arrière (le haut) vers l'avant (le bas) : une boule plus basse passe devant.
    for cx, cy, r in sorted(boules, key=lambda b: b[1]):
        for y in range(max(0, cy - r), min(base, cy + r + 1)):
            for x in range(max(0, cx - r), min(largeur, cx + r + 1)):
                dx, dy = x + .5 - cx, y + .5 - cy
                d = (dx * dx + dy * dy) ** .5
                if d > r:
                    continue
                nx, ny = dx / r, dy / r
                nz = max(0.0, 1 - nx * nx - ny * ny) ** .5
                if pal["dessous"]:
                    lum = 1.15 * (y / base - .55) + .4 * nz - .2 * nx - .08
                else:
                    lum = -.62 * ny - .18 * nx + .35 * nz
                ton = 0 if lum < -.25 else 1 if lum < .1 else 2 if lum < .42 else 3
                # Le pli : le haut d'une boule qui passe devant une autre.
                if plis and pris[y][x] and d > r - 1.3 and dy < -r * .2:
                    ton = 1
                couleur = pal["tons"][ton]
                if pal["feu"] and ny > .1 and y > base * .6:
                    t = min(.35, (ny - .1) * .5 + (y - base * .6) / base * .3)
                    couleur = tuple(round(c * (1 - t) + f * t) for c, f in zip(couleur, pal["feu"]))
                px[x, y] = (*couleur, 255)
                pris[y][x] = True
    # Le contour : un pixel autour de la forme.
    for y in range(hauteur):
        for x in range(largeur):
            if pris[y][x]:
                continue
            if any(0 <= x + a < largeur and 0 <= y + b < hauteur and pris[y + b][x + a] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = (*pal["contour"], 255)
    return img


def main() -> None:
    IMG.mkdir(exist_ok=True)
    for nom in REPRIS:
        shutil.copy2(AVANT / nom, IMG / nom)
    for scene, pal in PALETTES.items():
        dessiner(NUAGE, pal).save(IMG / f"nuage_{scene}.png")
        dessiner(BOUFFEE, pal).save(IMG / f"bouffee_{scene}.png")
    print(len(REPRIS) + 4, "images dans", IMG)


if __name__ == "__main__":
    main()
