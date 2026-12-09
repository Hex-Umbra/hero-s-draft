"""Le HUD du Berserker apres la Posture de rage : 2 de Puissance au lieu de 0.

    python hud_puissance.py

Lit hero_hud.png (la capture du jeu reprise de la maquette de la Frappe du berserker du 04/12) et ecrit
hero_hud_puissance.png. Le « 0 » ambre du blason (hero_crest.dart, la Puissance effective) est efface et redessine en
« 2 », en Segoe UI gras, au plus pres du jeu. Une maquette, pas une capture.
"""
from PIL import Image, ImageDraw, ImageFont

MIGHT = (919, 539, 934, 559)  # le « 0 » de la Puissance, contour compris
AMBER, INK = (255, 191, 64), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def main():
    hud = Image.open("hero_hud.png").convert("RGBA")
    px = hud.load()
    x0, y0, x1, y1 = MIGHT
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(hud).text(((x0 + x1) / 2 + 0.5, (y0 + y1) / 2), "2", font=ImageFont.truetype(FONT, 17),
                             fill=AMBER + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    hud.save("hero_hud_puissance.png")


if __name__ == "__main__":
    main()
