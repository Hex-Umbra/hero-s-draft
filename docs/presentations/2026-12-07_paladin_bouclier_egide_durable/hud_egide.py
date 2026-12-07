"""Le HUD du heros aux debuts de tour de l'Egide durable : 54 / 70 PV, l'Armure remise a 0 puis a 3.

    python hud_egide.py

Lit hero_hud_apres.png (8 d'Armure, 54 / 70 PV, la retouche de la maquette de la colonne divine) et hero_hud.png (la
capture du jeu, 0 d'Armure). Ecrit hero_hud_tour0.png (le « 0 » d'origine recolle) et hero_hud_tour3.png (un « 3 »
redessine comme le « 8 » de hud_apres.py, en Segoe UI gras). Une maquette, pas une capture.
"""
from PIL import Image, ImageDraw, ImageFont

ARMOR = (966, 541, 984, 558)  # le chiffre de l'Armure
CYAN, INK = (0, 229, 255), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def main():
    after = Image.open("hero_hud_apres.png").convert("RGBA")
    zero = Image.open("hero_hud.png").convert("RGBA")
    x0, y0, x1, y1 = ARMOR
    box = (x0, y0, x1 + 1, y1 + 1)

    tour0 = after.copy()
    tour0.paste(zero.crop(box), box[:2])
    tour0.save("hero_hud_tour0.png")

    tour3 = after.copy()
    px = tour3.load()
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(tour3).text(((x0 + x1) / 2, (y0 + y1) / 2 + 1), "3", font=ImageFont.truetype(FONT, 17),
                               fill=CYAN + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    tour3.save("hero_hud_tour3.png")


if __name__ == "__main__":
    main()
