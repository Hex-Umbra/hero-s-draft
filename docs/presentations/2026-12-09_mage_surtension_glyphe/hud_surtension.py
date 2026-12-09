"""Les trois calques d'interface de la maquette de la Surtension de mana (2026-12-09).

    py hud_surtension.py

back_3.png et front.png sont repris tels quels de ../2026-12-04_frappe_baton_mage/ (une capture du jeu, le decor de la
foret, les deux medaillons du Mage et l'orbe du mana a 2/3). Dans cette capture, la Surtension de mana est en recharge
(un « 1 » sur un disque noir). Le script n'y touche pas : il ecrit trois calques transparents de 1920 x 1080 que la page
pose par-dessus.

- medaillon_pret.png : la Surtension prete. Les pixels du medaillon du Projectile magique (pret, son anneau violet, ses
  epees croisees), ceux qui different du decor nu, recopies a la place de celui de la Surtension (le disque tel quel, le
  halo par son ecart au decor, pose sur le decor de droite), sauf sa pastille de cout « 0 », gardee.
- medaillon_recharge.png : la Surtension en recharge apres l'appui, « 2 » (le cooldown de mana_surge.json) au lieu du
  « 1 » de la capture : le chiffre est efface sur le disque noir et redessine en Segoe UI gras de 28 px.
- front_3.png : le premier plan a l'orbe a 3/3 au lieu de 2/3 (une copie de front.png, que la page pose a la place de
  l'autre : le fond de l'orbe y est translucide). Le texte est efface sur le fond de l'orbe et redessine en Segoe UI
  gras, 34 px, cale sur la capture (meme boite a 1 px pres).

Approche : le decor nu est assets/data/locations/forest/combat.png mis a l'echelle au pixel pres (il colle a back_3.png
hors interface) ; les polices sont celles de Windows, pas le rendu de Flutter. Une maquette, pas une capture.
"""
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
W, H = 1920, 1080
FONT = "C:/Windows/Fonts/segoeuib.ttf"
INK = (10, 8, 14)
LEFT, RIGHT = (770, 820), (1150, 820)    # les centres des deux medaillons
BADGE = (-28, -28)                        # la pastille de cout, depuis le centre (signature_medallion.dart)
ORB = (465, 1000)                         # le centre de l'orbe du mana


def near(p, q, r):
    return (p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 <= r * r


def pret(back, decor):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    b, d, o = back.load(), decor.load(), out.load()
    dx = RIGHT[0] - LEFT[0]
    for y in range(LEFT[1] - 50, LEFT[1] + 46):
        for x in range(LEFT[0] - 50, LEFT[0] + 50):
            if near((x, y), (LEFT[0] + BADGE[0], LEFT[1] + BADGE[1]), 15):
                continue
            if near((x, y), LEFT, 41):
                o[x + dx, y] = b[x, y] + (255,)
            elif sum(abs(b[x, y][k] - d[x, y][k]) for k in range(3)) > 12:
                # le halo : son ecart au decor nu, pose sur le decor nu de droite, pour qu'il suive le sol
                o[x + dx, y] = tuple(max(0, min(255, d[x + dx, y][k] + b[x, y][k] - d[x, y][k])) for k in range(3)) + (255,)
    # la pastille de cout de la Surtension, telle quelle, et le decor nu autour du medaillon droit d'origine
    for y in range(RIGHT[1] - 50, RIGHT[1] + 46):
        for x in range(RIGHT[0] - 50, RIGHT[0] + 50):
            if near((x, y), (RIGHT[0] + BADGE[0], RIGHT[1] + BADGE[1]), 15):
                o[x, y] = b[x, y] + (255,)
            elif o[x, y][3] == 0 and sum(abs(b[x, y][k] - d[x, y][k]) for k in range(3)) > 12:
                o[x, y] = d[x, y] + (255,)
    return out


def recharge(back):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    b, o = back.load(), out.load()
    cx, cy = RIGHT
    disc = b[cx - 20, cy]
    for y in range(cy - 30, cy + 31):
        for x in range(cx - 30, cx + 31):
            if near((x, y), (cx, cy), 30) and not near((x, y), (cx + BADGE[0], cy + BADGE[1]), 15):
                o[x, y] = disc + (255,)
    ImageDraw.Draw(out).text((cx + 0.5, cy + 1), "2", font=ImageFont.truetype(FONT, 28), fill=(255, 255, 255, 255),
                             anchor="mm", stroke_width=3, stroke_fill=(46, 46, 52, 255))
    return out


def orbe(front):
    out = front.copy()
    o = out.load()
    bg = o[ORB[0] - 45, ORB[1] - 8]
    for y in range(972, 1018):
        for x in range(426, 504):
            o[x, y] = bg
    ImageDraw.Draw(out).text((ORB[0] - 0.5, 992), "3/3", font=ImageFont.truetype(FONT, 34), fill=(190, 225, 255, 255),
                             anchor="mm", stroke_width=3, stroke_fill=INK + (255,))
    return out


def main():
    decor = Image.open(os.path.join(REPO, "assets", "data", "locations", "forest", "combat.png")).convert("RGB")
    decor = decor.resize((W, H), Image.NEAREST)
    back = Image.open(os.path.join(HERE, "back_3.png")).convert("RGB")
    front = Image.open(os.path.join(HERE, "front.png")).convert("RGBA")
    pret(back, decor).save(os.path.join(HERE, "medaillon_pret.png"), optimize=True)
    recharge(back).save(os.path.join(HERE, "medaillon_recharge.png"), optimize=True)
    orbe(front).save(os.path.join(HERE, "front_3.png"), optimize=True)


if __name__ == "__main__":
    main()
