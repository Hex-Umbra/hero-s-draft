"""Maquettes du tirage des trois boss sur les noeuds de fin d'acte, a la taille de la carte (1000 px de large).

    python maquettes_carte.py <dossier_des_sprites> <dossier_de_sortie>

Les noeuds, les liaisons et l'infobulle suivent map_node_widget.dart, map_connection_painter.dart et
map_tooltip_overlay.dart ; l'etage du boss tient trois noeuds a 167, 500 et 833, le repos 200 px plus bas.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier4 as m4  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

t = m4.t
t.CP.update(style=0xE613, auto_awesome=0xE0B7, diamond=0xF04ED, night=0xE42F)
PAPER, INK, SIENNA = (244, 234, 212), (74, 55, 40), (139, 69, 19)
NODE = (26, 26, 46)
REWARDS = (("style", (255, 171, 64), "Boss (Récompense Cartes)"), ("auto_awesome", (24, 255, 255), "Boss (XP x3)"),
           ("diamond", (124, 77, 255), "Boss (Récompense Relique)"))
HEADS = {"mere": ("mere_araignees", (226, 100, 416, 290), "la Mère des araignées"),
         "roi": ("roi_slimes", (195, 20, 415, 240), "le Roi des slimes"),
         "seigneur": ("seigneur_cornu", (140, 120, 320, 300), "le Seigneur cornu")}
XS = (167, 500, 833)
S = 4


def disc(canvas, x, y, r, color, icon=None, head=None, size=35, width=2):
    big = Image.new("RGBA", (2 * r * S + 8 * S,) * 2)
    d = ImageDraw.Draw(big)
    c = big.width / 2
    d.ellipse((c - r * S, c - r * S, c + r * S, c + r * S), fill=NODE + (255,), outline=color + (255,), width=width * S)
    big = big.resize((big.width // S,) * 2, Image.LANCZOS)
    if head:
        name, box, _ = HEADS[head]
        inner = 2 * (r - width)
        im = Image.open(os.path.join(SPRITES, name + ".png")).convert("RGBA").crop(box).resize((inner, inner), Image.LANCZOS)
        mask = Image.new("L", (inner * S,) * 2)
        ImageDraw.Draw(mask).ellipse((0, 0, inner * S, inner * S), fill=255)
        clipped = Image.new("RGBA", im.size)
        clipped.paste(im, (0, 0), mask.resize(im.size, Image.LANCZOS))
        big.alpha_composite(clipped, ((big.width - inner) // 2,) * 2)
    canvas.alpha_composite(big, (round(x - big.width / 2), round(y - big.height / 2)))
    if icon:
        ImageDraw.Draw(canvas).text((x, y), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, size), fill=color + (255,), anchor="mm")


def panel(title, heads, tip):
    """heads : le boss montre par noeud, ou None ; tip : (titre, texte) de l'infobulle du noeud du milieu."""
    im = Image.new("RGBA", (1000, 520), PAPER + (255,))
    d = ImageDraw.Draw(im)
    d.text((500, 26), title, font=t.f(24), fill=SIENNA + (255,), anchor="mm")
    d.rounded_rectangle((40, 56, 960, 148), 12, fill=(244, 236, 216), outline=SIENNA, width=2)
    d.text((56, 70), tip[0], font=t.f(18), fill=SIENNA)
    d.line((56, 100, 944, 100), fill=(215, 205, 185))
    d.text((56, 112), tip[1], font=t.f(14, False), fill=INK)
    for a, b in ((250, 0), (250, 1), (750, 1), (750, 2)):
        d.line((a, 440, XS[b], 240), fill=(163, 148, 130), width=3)
    for x in (250, 750):
        disc(im, x, 440, 35, (105, 240, 174), "night")
    for i, (x, (icon, color, _)) in enumerate(zip(XS, REWARDS)):
        if heads[i]:
            disc(im, x, 240, 42, color, head=heads[i], width=3)
            disc(im, x + 34, 272, 17, color, icon, size=19)
        else:
            disc(im, x, 240, 35, color, icon)
    return im


if __name__ == "__main__":
    xp = "Le triple d'XP et d'or, et une rune de votre deck gagne un niveau."
    panels = (
        panel("A. Un boss différent par nœud, montré sur la carte", ("seigneur", "mere", "roi"),
              ("La Mère des araignées (XP x3)", xp)),
        panel("B. Un boss différent par nœud, en surprise", (None,) * 3, ("Boss (XP x3)", xp)),
        panel("C. Le même boss sur les trois nœuds", ("mere",) * 3, ("La Mère des araignées (XP x3)", xp)),
    )
    out = Image.new("RGB", (1000, 3 * 520 + 2 * 16), (27, 29, 22))
    for i, p in enumerate(panels):
        out.paste(p.convert("RGB"), (0, i * 536))
    out.save(os.path.join(OUT, "tirage.png"), optimize=True)
