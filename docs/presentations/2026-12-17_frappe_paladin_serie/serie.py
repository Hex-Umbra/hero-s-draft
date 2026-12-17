"""La Frappe du Paladin, la serie retenue par le proprietaire : un lieu par matiere, et la lumiere de l'arme (les rayons
et le halo) seulement sur la legendaire.

    python serie.py

L'epee vient de ../2026-12-17_epee_paladin_legendaire/, les lieux de ../2026-12-17_epee_paladin_decors/,
l'enclume de la rare de ../2026-12-17_frappe_paladin_forges/.
"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
for d in ("2026-12-17_epee_paladin_decors", "2026-12-17_frappe_paladin_forges"):
    sys.path.insert(0, os.path.join(HERE, "..", d))

import melange as X  # noqa: E402
import forges  # noqa: E402
import legendaire as L  # noqa: E402  (le chemin vient de decors.py)
from aseprite_io import build, work, write_manifest  # noqa: E402

D, M = X.X, X.M
SERIE = [(8, "commune", D.a_pre, "le pré d'entraînement"), (16, "peu_commune", D.a_bois, "le sous-bois"),
         (32, "rare", lambda n: forges.enclume(), "la forge et son enclume"), (64, "epique", lambda n: X.chapelle(n, 0), "la chapelle"),
         (96, "legendaire", lambda n: X.ciel(n, 2), "le ciel et la lumière de l'arme")]


def calques(n, lieu):
    """Le decor, puis chaque piece de l'epee, a la taille de la fenetre de la carte (5:4)."""
    out = [("Décor", lieu(n).convert("RGBA"))]
    for nom, piece in L.calques("retenue") if n == L.N else L.G.calques(n):
        c = Image.new("RGBA", (n * 5 // 4, n), (0, 0, 0, 0))
        c.paste(piece, ((c.width - n) // 2, 0))
        out.append((nom, c))
    return out


def a_plat(cs):
    im = cs[0][1].copy()
    for _, c in cs[1:]:
        im.alpha_composite(c)
    return im


def planche(images):
    im, d = M.planche(2500, 660, "La Frappe du Paladin, de la commune à la légendaire", "À droite de chaque carte, sa taille réelle au repos dans la main, en 1080p.")
    for i, ((_, _, _, lieu), art) in enumerate(zip(SERIE, images)):
        c = M.carte("strike_paladin", i, image=art.convert("RGB"))
        for e, dx, dy in ((1.9, 0, 130), (0.95, 300, 325)):
            s = M.a_l_echelle(c, e)
            im.paste(s, (40 + i * 485 + dx, dy), s)
        M.leg(d, 188 + i * 485, 545, M.NOMS[i], True)
        M.leg(d, 188 + i * 485, 580, lieu, c=(200, 200, 212), taille=20)
    return im


if __name__ == "__main__":
    images, entrees = [], []
    for n, nom, lieu, _ in SERIE:
        cs = calques(n, lieu)
        images.append(a_plat(cs))
        images[-1].save(os.path.join(HERE, f"frappe_paladin_{nom}.png"))
        e = dict(out=os.path.join(HERE, f"frappe_paladin_{nom}.aseprite"), ref=work("frappe", f"{n}_ref.png"), w=n * 5 // 4, h=n, layers=[])
        images[-1].save(e["ref"])
        teintes = set()
        for i, (calque, c) in enumerate(cs):
            png = work("frappe", f"{n}_{i}.png")
            c.save(png)
            teintes |= {k[1][:3] for k in c.getcolors(99999) if k[1][3]}
            e["layers"].append(dict(name=calque, png=png))
        e["palette"] = [list(t) for t in sorted(teintes)][:256]
        print(nom, images[-1].size, len(teintes), "couleurs", [c[0] for c in cs])
        entrees.append(e)
    planche(images).save(os.path.join(HERE, "planche.png"))
    build(write_manifest("frappe", entrees))
