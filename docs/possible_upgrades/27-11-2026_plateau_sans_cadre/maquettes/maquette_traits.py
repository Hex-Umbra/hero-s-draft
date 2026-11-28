"""Q15 (28/11/2026) : les traits fins, et les creatures sombres sur les decors sombres.

    python maquette_traits.py <tools_dir> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

1. Les traits fins. creature_grille.thin_pixels compte deja les pixels d'un trait d'un pixel de large. Il est
   mesure sur les cinq ennemis de la grille fine, et montre en magenta : ce sont des pointes (la lance, les
   griffes, la faux), pas des traits. La hampe du Kobold fait 6 a 7 pixels de large (4 sur l'ancienne recette).
2. Les creatures sombres. Aucune creature sombre n'est encore produite (le Loup des ombres, la Liche) : la
   Faucheuse, assombrie a 40 %, en tient lieu. Elle est au centre de l'arc, sur les trois decors de combat, avec
   trois traitements :
     rien    : le sprite tel quel
     lisere  : un lisere clair permanent d'un pixel autour de chaque ennemi
     bande   : aucun lisere ; le decor garde une bande claire derriere l'arc (simulee ici par une brume du ton du decor)

Ecrit <sortie>_fins_mesure.txt, <sortie>_fins.png et <sortie>_sombres.png.
C'est une maquette, pas le jeu.
"""
import sys

import maquette_statuts as ms  # noqa: E402  (lit sys.argv[1] comme dossier des outils ; retire la ronce de la barre)
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter  # noqa: E402

import creature_grille as cg  # noqa: E402  (dans le dossier des outils)

mp, mi, mb, dc = ms.mp, ms.mi, ms.mb, ms.dc
TOOLS = sys.argv[1]
DECORS = dict(forest="Forêt", graveyard="Cimetière", dungeon="Donjon")
TRAITEMENTS = dict(rien="Tel quel", lisere="Liseré clair permanent", bande="Bande claire du décor")
LIGHT = (214, 208, 196)
MAGENTA = (255, 0, 255, 255)


def thin_mask(alpha):
    """Les pixels d'un trait d'un pixel de large, comme creature_grille.thin_pixels les compte."""
    al = alpha.load()
    w, h = alpha.size
    out = Image.new("L", alpha.size, 0)
    o = out.load()

    def on(x, y):
        return 0 <= x < w and 0 <= y < h and al[x, y]
    for y in range(h):
        for x in range(w):
            if al[x, y] and ((not on(x - 1, y) and not on(x + 1, y)) or (not on(x, y - 1) and not on(x, y + 1))):
                o[x, y] = 255
    return out


def ring(im, color):
    """Le lisere : un pixel clair tout autour de la silhouette."""
    body = im.getchannel("A").point(lambda a: 255 if a else 0)
    edge = ImageChops.subtract(body.filter(ImageFilter.MaxFilter(3)), body)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(Image.new("RGBA", im.size, color + (230,)), (0, 0), edge)
    out.alpha_composite(im)
    return out


def darken(im, k=0.4):
    rgb = ImageEnhance.Brightness(im.convert("RGB")).enhance(k).convert("RGBA")
    rgb.putalpha(im.getchannel("A"))
    return rgb


def band(canvas):
    """La bande claire derriere l'arc, simulee : une brume claire du ton du decor, sous une ellipse floue qui
    suit l'arc. Le vrai decor serait repeint avec des valeurs claires a cet endroit."""
    mask = Image.new("L", canvas.size, 0)
    cy = mi.HERO_FEET - 110
    ImageDraw.Draw(mask).ellipse([960 - 820, cy - 300 - 300, 960 + 820, cy + 40], fill=150)
    ImageDraw.Draw(mask).ellipse([960 - 560, cy - 120, 960 + 560, cy + 400], fill=0)
    mask = mask.filter(ImageFilter.GaussianBlur(60))
    mean = canvas.convert("RGB").resize((1, 1), Image.BOX).getpixel((0, 0))
    haze = tuple(min(255, round(v * 0.5 + 255 * 0.5 * (v / max(mean)))) for v in mean)
    return Image.composite(Image.new("RGBA", canvas.size, haze + (255,)), canvas, mask)


def main():
    sortie, paladin, squelette, faucheuse = sys.argv[2:6]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"traits_{i}") for i, p in enumerate(paths)]
    # 1. les traits fins
    lines = []
    for name, im in zip(mi.NAMES, sprites):
        a = im.getchannel("A").point(lambda v: 255 if v else 0)
        lines.append(f"{name} : {cg.thin_pixels(a)} pixels en trait d'un pixel, sur {a.histogram()[255]}")
    open(f"{sortie}_fins_mesure.txt", "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print("\n".join(lines))
    # les cinq, agrandis deux fois, leurs traits d'un pixel en magenta
    Z, PAD, HEAD = 2, 16, 48
    tall = max(im.height for im in sprites) * Z
    sheet = Image.new("RGB", (sum(im.width * Z + PAD for im in sprites) + PAD, tall + 2 * HEAD + PAD), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    x = PAD
    for name, im, line in zip(mi.NAMES, sprites, lines):
        marked = Image.new("RGBA", im.size, (52, 58, 62, 255))
        marked.alpha_composite(im)
        marked.paste(Image.new("RGBA", im.size, MAGENTA), (0, 0), thin_mask(im.getchannel("A")))
        w = im.width * Z
        sheet.paste(marked.resize((w, im.height * Z), Image.NEAREST).convert("RGB"), (x, HEAD + tall - im.height * Z))
        d.text((x + w // 2, HEAD // 2), name, font=mi.f(22), fill=mi.INK, anchor="mm")
        d.text((x + w // 2, HEAD + tall + HEAD // 2), line.split(" : ")[1].split(",")[0], font=mi.f(17, False), fill=mi.MUTED, anchor="mm")
        x += w + PAD
    sheet.save(f"{sortie}_fins.png")
    # 2. les creatures sombres
    dark = darken(sprites[mp.KINDS["faucheuse"]])
    CW, CH, LAB = 560, 560, 170
    board = Image.new("RGB", (LAB + 3 * (CW + PAD), HEAD + 3 * (CH + PAD)), (12, 11, 16))
    d = ImageDraw.Draw(board)
    for r, (key, label) in enumerate(DECORS.items()):
        d.text((LAB // 2, HEAD + r * (CH + PAD) + CH // 2), label, font=mi.f(24), fill=mi.INK, anchor="mm")
        for c, (how, title) in enumerate(TRAITEMENTS.items()):
            ims = [sprites[mp.KINDS["gobelin"]], dark, sprites[mp.KINDS["squelette"]]]
            if how == "lisere":
                ims = [ring(im, LIGHT) for im in ims]
            specs = [dict(im=im, tier=t, state=dict(hp="40/40", pct=1.0), intent=mi.ROW[4][3]) for im, t in zip(ims, (1, 3, 2))]
            canvas = dc.backdrop(f"{TOOLS}/../decors/{key}/combat/{key}_combat_detail.aseprite")
            if how == "bande":
                canvas = band(canvas)
            mi.mixte(canvas, None, paladin, board=lambda cv: ms.board(cv, specs, "barre"))
            g = specs[1]["geo"]
            x = LAB + c * (CW + PAD)
            board.paste(canvas.crop((g["fx"] - CW // 2, g["fy"] - CH + 40, g["fx"] + CW // 2, g["fy"] + 40)).convert("RGB"),
                        (x, HEAD + r * (CH + PAD)))
            if r == 0:
                d.text((x + CW // 2, HEAD // 2), title, font=mi.f(22), fill=mi.INK, anchor="mm")
    board.save(f"{sortie}_sombres.png")
    print(f"{sortie}_sombres.png")


if __name__ == "__main__":
    main()
