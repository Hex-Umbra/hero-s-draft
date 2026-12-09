"""Le HUD du Mage aux debuts de tour du Glyphe de garde (2026-12-09) : l'Armure passe de 0 a 3.

    py hud_glyphe.py

Lit hero_hud.png (la capture du jeu, recopiee de la maquette de la Surtension : 45 / 60 PV, 0 d'Armure) et ecrit
hero_hud_3.png, le meme HUD avec un « 3 » d'Armure, redessine comme dans hud_egide.py (Segoe UI gras, cyan, contour
d'encre) a la place du « 0 ». Le HUD du Mage est pose comme celui du Paladin : le chiffre de l'Armure est dans la meme
boite. Une maquette, pas une capture.
"""
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ARMOR = (966, 541, 984, 558)  # le chiffre de l'Armure
CYAN, INK = (0, 229, 255), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def main():
    hud = Image.open(os.path.join(HERE, "hero_hud.png")).convert("RGBA")
    px = hud.load()
    x0, y0, x1, y1 = ARMOR
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(hud).text(((x0 + x1) / 2, (y0 + y1) / 2 + 1), "3", font=ImageFont.truetype(FONT, 17),
                             fill=CYAN + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    hud.save(os.path.join(HERE, "hero_hud_3.png"), optimize=True)


if __name__ == "__main__":
    main()
