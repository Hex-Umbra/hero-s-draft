"""Les medaillons des deux signatures du Mage pour la maquette de la couche Surcharge sur les traits arcaniques (2026-12-09).

    py hud_medaillons.py

back_3.png, repris de ../2026-12-04_frappe_baton_mage/, montre la Surtension de mana en recharge (un « 1 » sur un
voile). Ici les deux signatures sont pretes. Le script repeint le decor (assets/data/locations/forest/combat.png, mis
a l'echelle comme par maquettes_tier1.py) sous chaque medaillon, puis les redessine au trait de
maquette_interfaces.py (medallion), prets ; et il ecrit medaillon_recharge.png, un calque transparent : le medaillon du
Projectile magique en recharge, « 2 » (le cooldown de magic_missile.json), que la page pose apres le tir, et
medaillon_recharge_3.png, le meme en « 3 » : Surcharge allonge la recharge d'un tour (maquette de la couche Surcharge).
Approche : la couleur, le pictogramme (des epees croisees, comme dans les maquettes du 04/12) et les polices sont ceux
des maquettes, pas une capture du jeu. Une maquette.
"""
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
W, H = 1920, 1080
R = 40
INK, TEXT = (10, 8, 14), (236, 230, 216)
FONTS = "C:/Windows/Fonts/"
PROJECTILE = ("Projectile Magique", 1, (156, 39, 176), (770, 820))   # class.json : themeColor #9C27B0
SURTENSION = ("Surtension de Mana", 0, (33, 150, 243), (1150, 820))


def font(size, name="segoeuib.ttf"):
    return ImageFont.truetype(FONTS + name, size)


def outlined(d, xy, text, fnt, fill, stroke=3):
    d.text(xy, text, font=fnt, fill=fill, anchor="mm", stroke_width=stroke, stroke_fill=INK + (255,))


def medallion(canvas, sig, cooldown=None):
    name, cost, col, (cx, cy) = sig
    ready = cooldown is None
    d = ImageDraw.Draw(canvas)
    if ready:
        glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
        ImageDraw.Draw(glow).ellipse([cx - R - 8, cy - R - 8, cx + R + 8, cy + R + 8], fill=col + (110,))
        canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(6)))
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(20, 20, 30, 240), outline=(col if ready else (90, 90, 100)) + (255,),
              width=3)
    d.text((cx, cy - 4), "⚔", font=font(30, "seguiemj.ttf"), embedded_color=True, anchor="mm")
    if not ready:
        d.ellipse([cx - R + 3, cy - R + 3, cx + R - 3, cy + R - 3], fill=(0, 0, 0, 120))
        outlined(d, (cx, cy), str(cooldown), font(28), (255, 255, 255, 255))
    d.ellipse([cx - R - 4, cy - R - 4, cx - R + 22, cy - R + 22], fill=(30, 90, 200, 255), outline=(200, 230, 255, 255),
              width=2)
    d.text((cx - R + 9, cy - R + 9), str(cost), font=font(14), fill=(255, 255, 255, 255), anchor="mm")
    outlined(d, (cx, cy + R + 14), name, font(14), TEXT + (255,))


def zone(sig):
    cx, cy = sig[3]
    return (cx - 96, cy - 60, cx + 96, cy + 70)


def main():
    decor = Image.open(os.path.join(REPO, "assets", "data", "locations", "forest", "combat.png")).convert("RGBA")
    decor = decor.resize((W, H), Image.NEAREST)
    back = Image.open(os.path.join(HERE, "back_3.png")).convert("RGBA")
    for sig in (PROJECTILE, SURTENSION):
        z = zone(sig)
        back.paste(decor.crop(z), z[:2])
        medallion(back, sig)
    back.convert("RGB").save(os.path.join(HERE, "back_3.png"), optimize=True)
    for cooldown, name in ((2, "medaillon_recharge.png"), (3, "medaillon_recharge_3.png")):
        over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        z = zone(PROJECTILE)
        over.paste(decor.crop(z), z[:2])
        medallion(over, PROJECTILE, cooldown=cooldown)
        over.save(os.path.join(HERE, name), optimize=True)


if __name__ == "__main__":
    main()
