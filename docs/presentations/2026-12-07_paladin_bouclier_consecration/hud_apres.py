"""Le HUD du heros apres le Bouclier sacre : 8 d'Armure au lieu de 0, 54 / 70 PV au lieu de 52 / 70.

    python hud_apres.py

Lit hero_hud.png (la capture du jeu reprise des maquettes du 04/12) et ecrit hero_hud_apres.png. La barre est
repeinte colonne par colonne a la couleur de sa rangee du haut, sans texte, puis prolongee de son degrade jusqu'a
54/70 ; les chiffres sont redessines en Segoe UI gras, au plus pres du jeu. Une maquette, pas une capture.
"""
from PIL import Image, ImageDraw, ImageFilter, ImageFont

BAR = (853, 574, 1006, 589)   # le remplissage de la barre a 52 / 70, rangees pleines
INNER_END = 1066              # le bout de la barre vide
ARMOR = (966, 541, 984, 558)  # le « 0 » de l'Armure
CYAN, INK = (0, 229, 255), (10, 8, 14)
FONT = "C:/Windows/Fonts/segoeuib.ttf"


def main():
    hud = Image.open("hero_hud.png").convert("RGBA")
    px = hud.load()
    x0, y0, x1, y1 = BAR
    cols = [px[x, y0][:3] for x in range(x0, x1 + 1)]
    slope = [(cols[-1][i] - cols[-8][i]) / 7 for i in range(3)]
    end = x0 + round((x1 - x0 + 1) * 54 / 52) - 1
    for x in range(x0, min(end, INNER_END) + 1):
        k = x - x0
        c = cols[k] if k < len(cols) else tuple(min(255, round(cols[-1][i] + slope[i] * (k - len(cols) + 1)))
                                                for i in range(3))
        for y in range(y0, y1 + 1):
            px[x, y] = c + (255,)
    for x in range(min(end, INNER_END) + 1, INNER_END + 1):
        for y in range(y0, y1 + 1):
            px[x, y] = (0, 0, 0, 200)
    font = ImageFont.truetype(FONT, 15)
    text = Image.new("RGBA", hud.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(text)
    d.text((960, 582), "54 / 70 PV", font=font, fill=(0, 0, 0, 230), anchor="mm")
    text = text.filter(ImageFilter.GaussianBlur(1.5))
    text = Image.composite(text, Image.new("RGBA", hud.size, (0, 0, 0, 0)), text.getchannel("A"))
    shadow = Image.new("RGBA", hud.size, (0, 0, 0, 0))
    shadow.paste(text, (2, 2))
    hud.alpha_composite(shadow)
    ImageDraw.Draw(hud).text((960, 582), "54 / 70 PV", font=font, fill=(255, 255, 255, 255), anchor="mm")
    ax0, ay0, ax1, ay1 = ARMOR
    for x in range(ax0, ax1 + 1):
        for y in range(ay0, ay1 + 1):
            px[x, y] = (0, 0, 0, 0)
    ImageDraw.Draw(hud).text(((ax0 + ax1) / 2, (ay0 + ay1) / 2 + 1), "8", font=ImageFont.truetype(FONT, 17),
                             fill=CYAN + (255,), anchor="mm", stroke_width=2, stroke_fill=INK + (255,))
    hud.save("hero_hud_apres.png")


if __name__ == "__main__":
    main()
