"""Les HUD du heros quand Consecration et l'Egide durable sont prises ensemble : 2 de Puissance au lieu de 0.

    python hud_puissance.py

Lit hero_hud_apres.png (8 d'Armure), hero_hud_tour0.png et hero_hud_tour3.png (ecrits par hud_egide.py) et ecrit
hero_hud_puissance.png, hero_hud_tour0_puissance.png et hero_hud_tour3_puissance.png. Le « 0 » ambre du blason est
efface et redessine en « 2 », comme dans la maquette de la Consecration. Une maquette, pas une capture.
"""
from PIL import Image, ImageDraw, ImageFont

MIGHT = (919, 539, 934, 559)  # le « 0 » de la Puissance, contour compris
AMBER, INK = (255, 191, 64), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def with_might(src, dst):
    hud = Image.open(src).convert("RGBA")
    px = hud.load()
    x0, y0, x1, y1 = MIGHT
    for x in range(x0, x1 + 1):
        for y in range(y0, y1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(hud).text(((x0 + x1) / 2 + 0.5, (y0 + y1) / 2), "2", font=ImageFont.truetype(FONT, 17),
                             fill=AMBER + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    hud.save(dst)


def main():
    with_might("hero_hud_apres.png", "hero_hud_puissance.png")
    with_might("hero_hud_tour0.png", "hero_hud_tour0_puissance.png")
    with_might("hero_hud_tour3.png", "hero_hud_tour3_puissance.png")


if __name__ == "__main__":
    main()
