"""Q12 (27/11/2026) : la fiche d'un ennemi ouverte, l'ennemi agrandi. Trois facteurs, sur la plus haute et la plus petite.

    python maquette_fiche.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Le proprietaire veut que l'ennemi s'agrandisse quand sa fiche s'ouvre. Le combat est celui du melange retenu, cinq
ennemis sur l'arc, la barre sans ronce et les statuts entre la barre et la tete. A l'ouverture, un voile estompe la
scene ; l'ennemi s'agrandit sur place, ancre a ses pieds, avec son contour ambre ; sa barre, son intention et ses
statuts passent dans la fiche, posee du cote ou il y a la place. Trois facteurs :
  x1_5      : x1,5 pour tous
  x2_plafond: x2, ramene a la hauteur disponible sous les icones du haut s'il ne tient pas
  cible     : la meme hauteur pour tous, 480 px

Ecrit <sortie>_<facteur>_<ennemi>.png, et <sortie>_planche.png, les six a moitie de leur taille. C'est une maquette.
"""
import sys

import maquette_statuts as ms  # noqa: E402  (lit sys.argv[1] comme dossier des outils ; retire la ronce de la barre)
from PIL import Image, ImageDraw

mp, mi, mb, dc = ms.mp, ms.mi, ms.mb, ms.dc
TOP = 66            # le bas des icones du haut
TARGET = 480
FACTORS = [("x1_5", "×1,5 pour tous", lambda h, cap: 1.5),
           ("x2_plafond", "×2, plafonné à la place disponible", lambda h, cap: min(2.0, cap / h)),
           ("cible", f"La même hauteur pour tous, {TARGET} px", lambda h, cap: TARGET / h)]
SHEETS = dict(
    faucheuse=dict(name="Faucheuse", level="Niveau 3 · Tier 3", hp=(40, 40), armor=0, might=0,
                   intent=("Moisson", "Inflige 22 dégâts au héros."), lines=[("\U0001F525", "Brûlure", "1", "2 tours", mi.RED)]),
    slime=dict(name="Slime", level="Niveau 1 · Tier 1", hp=(14, 14), armor=0, might=0,
               intent=("Éclaboussure", "Inflige 5 dégâts au héros."), lines=[("\U0001F525", "Brûlure", "1", "1 tour", mi.RED)]))


def sheet(canvas, x, y, info, intent):
    w, h = 330, 330
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle([x, y, x + w, y + h], 12, fill=(20, 20, 30, 245), outline=mi.GOLD + (255,), width=2)
    d.text((x + 18, y + 26), info["name"], font=mi.f(24), fill=mi.AMBER + (255,), anchor="lm")
    d.text((x + 18, y + 54), info["level"], font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="lm")
    cur, mx = info["hp"]
    dc.bar(canvas, x + 18, y + 72, w - 36, f"{cur}/{mx}", cur / mx)
    d.text((x + 18, y + 128), "INTENTION", font=mi.f(13), fill=mi.MUTED + (255,), anchor="lm")
    mi.intent_pip(canvas, x + 54, y + 160, intent, True)
    d.text((x + 100, y + 160), info["intent"][0], font=mi.f(17), fill=mi.INK + (255,), anchor="lm")
    d.text((x + 18, y + 194), info["intent"][1], font=mi.f(14, False), fill=mi.INK + (255,), anchor="lm")
    d.text((x + 18, y + 236), "ALTÉRATIONS", font=mi.f(13), fill=mi.MUTED + (255,), anchor="lm")
    for k, (icon, name, value, turns, col) in enumerate(info["lines"]):
        yy = y + 268 + k * 30
        d.text((x + 30, yy), icon, font=dc.font(18, "seguiemj.ttf"), embedded_color=True, anchor="mm")
        d.text((x + 50, yy), f"{name} {value}", font=mi.f(15), fill=col + (255,), anchor="lm")
        d.text((x + w - 18, yy), turns, font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="rm")


def main():
    decor, sortie, paladin, squelette, faucheuse = sys.argv[2:7]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"fiche_{i}") for i, p in enumerate(paths)]
    kinds = ["slime", "kobold", "gobelin", "squelette", "faucheuse"]
    shots = []
    for key, label, factor in FACTORS:
        for who in ("faucheuse", "slime"):
            specs = []
            for i, kind in enumerate(kinds):
                tier, _, st, intent = mi.ROW[i]
                specs.append(dict(im=sprites[i], tier=tier, state=st, intent=intent))
            canvas = dc.backdrop(decor)
            mi.mixte(canvas, None, paladin, board=lambda c: ms.board(c, specs, "barre"))
            veil = Image.new("RGBA", canvas.size, (0, 0, 0, 150))
            canvas.alpha_composite(veil)
            s = specs[kinds.index(who)]
            g = s["geo"]
            im = s["im"]
            body_h = im.getchannel("A").getbbox()[3] - im.getchannel("A").getbbox()[1]
            cap = g["fy"] - TOP - 8
            k = factor(body_h, cap)
            big = im.resize((round(im.width * k), round(im.height * k)), Image.NEAREST)
            body = big.getchannel("A").point(lambda a: 255 if a else 0)
            ground = round((im.height - mi.MARGE - 1) * k)
            left, top = round(g["fx"] - big.width / 2), round(g["fy"] - ground)
            canvas.alpha_composite(mb.outline(body, mb.AMBER, True), (left, top))
            canvas.alpha_composite(big, (left, top))
            bx0, by0, bx1, by1 = big.getchannel("A").getbbox()
            sx = left + bx1 + 24 if g["fx"] < dc.SCREEN[0] / 2 else left + bx0 - 24 - 330
            sy = max(TOP + 10, min(top + by0, dc.SCREEN[1] - 330 - 150))
            sheet(canvas, sx, sy, SHEETS[who], s["intent"])
            out = f"{sortie}_{key}_{who}.png"
            canvas.convert("RGB").save(out)
            shots.append((label, who, k, body_h, canvas))
            print(f"{out} : x{k:.2f}, {round(body_h * k)} px de haut")
    W, H = dc.SCREEN[0] // 2, dc.SCREEN[1] // 2
    board = Image.new("RGB", (2 * W + 36, 3 * (H + 52) + 12), (12, 11, 16))
    d = ImageDraw.Draw(board)
    for n, (label, who, k, body_h, canvas) in enumerate(shots):
        r, c = divmod(n, 2)
        x, y = 12 + c * (W + 12), 12 + r * (H + 52)
        d.text((x + W // 2, y + 18), f"{label} · {SHEETS[who]['name']} ×{k:.2f}".replace(".", ",") + f" ({round(body_h * k)} px)",
               font=mi.f(20), fill=mi.INK, anchor="mm")
        board.paste(canvas.convert("RGB").resize((W, H), Image.LANCZOS), (x, y + 40))
    board.save(f"{sortie}_planche.png")
    print(f"{sortie}_planche.png")


if __name__ == "__main__":
    main()
