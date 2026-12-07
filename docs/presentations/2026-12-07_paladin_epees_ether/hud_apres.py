"""Le HUD du heros apres le Chatiment : 4 d'Armure au lieu de 0, les PV inchanges.

    python hud_apres.py

Lit hero_hud.png (la capture du jeu reprise des maquettes du 04/12) et ecrit hero_hud_apres.png. Seul le chiffre de
l'Armure est redessine, en Segoe UI gras, au plus pres du jeu. Une maquette, pas une capture.
"""
from PIL import Image, ImageDraw, ImageFont

ARMOR = (966, 541, 984, 558)  # le « 0 » de l'Armure
CYAN, INK = (0, 229, 255), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def main():
    hud = Image.open("hero_hud.png").convert("RGBA")
    px = hud.load()
    ax0, ay0, ax1, ay1 = ARMOR
    for x in range(ax0, ax1 + 1):
        for y in range(ay0, ay1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(hud).text(((ax0 + ax1) / 2, (ay0 + ay1) / 2 + 1), "4", font=ImageFont.truetype(FONT, 17),
                             fill=CYAN + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    hud.save("hero_hud_apres.png")


if __name__ == "__main__":
    main()
