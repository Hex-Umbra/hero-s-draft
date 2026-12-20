"""Les sprites des trois boss du Cimetiere (M40) : la grille fine de creature_grille.py, et ce qu'elle ne fait pas.

    python creature_boss_sprite.py <fossoyeur|sonneur_glas|roi_exhume>

Lit <nom>_figure.png et <nom>_masque.png dans ../sprites/<nom>/boss/, ecrit <nom>.aseprite au meme endroit et le
sprite a plat dans .work/<nom>_grille.png. En plus de la grille ordinaire :
- le corps est au milieu du canevas, et non la boite de l'image, que la cloche ou la pelle decentre ;
- l'ombre est posee boss par boss : sous les pieds, et sous la cloche qui pend ;
- les trois cartes du Fossoyeur ont chacune leur calque, au-dessus d'une terre nue (fossoyeur_sans_cartes.png) ;
- les trois os du Roi sortent dans roi_exhume_os.aseprite, un calque chacun, son ombre juste dessous, a l'echelle et
  sur la palette du Roi.
"""
import argparse
import math
import os

from PIL import Image, ImageChops

from aseprite_io import work
from creature_grille import BORD, CREATURE, MARGE, SHADOW, snap
from creature_layers import _lab, write

ICI = os.path.dirname(os.path.abspath(__file__))
# hauteur : la taille du jeu ; milieu : l'abscisse du corps depuis le milieu de la figure, en pixels du sprite ;
# ombres : (x depuis le corps, y depuis le sol, demi-largeur, demi-hauteur, opacite), la plus dense d'abord
BOSS = {
    "fossoyeur": dict(hauteur=423, milieu=11, ombres=[(15, -17, 105, 11, 170), (15, -16, 142, 17, 90)]),
    "sonneur_glas": dict(hauteur=449, milieu=0, ombres=[(0, -4, 104, 10, 170), (0, -3, 146, 14, 90), (166, -5, 62, 7, 80)]),
    "roi_exhume": dict(hauteur=461, milieu=-4, ombres=[(0, -17, 128, 15, 170), (0, -15, 176, 21, 90)]),
}
# ombres des os : (x depuis le milieu de l'os, y depuis son bas, demi-largeur, demi-hauteur, opacite) ; elles tiennent
# dans le cadre ou export_jeu.py decoupe l'os (--tete)
OS = {
    "Crâne": [(-11, -5, 29, 5, 170), (-11, -4, 39, 7, 90)],
    "Côtes": [(0, -6, 50, 6, 170), (0, -5, 72, 8, 90)],
    "Épée": [(2, -4, 22, 4, 170), (2, -3, 38, 6, 90)],
}


def reduire(im, masque, taille, palette):
    """Une image du meme cadre que la figure, ramenee a sa grille et a sa palette."""
    cover = masque.resize(taille, Image.BOX)
    canaux = [ImageChops.multiply(c, masque).resize(taille, Image.BOX).load() for c in im.split()]
    labs, out, cv = [_lab(v) for v in palette], Image.new("RGBA", taille, (0, 0, 0, 0)), cover.load()
    for y in range(taille[1]):
        for x in range(taille[0]):
            if cv[x, y] >= 128:
                lv = _lab(tuple(min(255, round(c[x, y] * 255 / cv[x, y])) for c in canaux))
                out.putpixel((x, y), palette[min(range(len(labs)), key=lambda i: math.dist(lv, labs[i]))] + (255,))
    return out


def ombre(taille, cx, sol, ellipses, couleur):
    im = Image.new("RGBA", taille, (0, 0, 0, 0))
    for y in range(taille[1]):
        for x in range(taille[0]):
            for dx, dy, rx, ry, a in ellipses:
                if math.hypot((x + .5 - cx - dx) / rx, (y + .5 - sol - dy) / ry) < 1:
                    im.putpixel((x, y), couleur + (a,))
                    break
    return im


def main(nom):
    b, dossier = BOSS[nom], os.path.join(ICI, "..", "sprites", nom, "boss")
    lire = lambda suffixe, mode="RGB": Image.open(os.path.join(dossier, f"{nom}_{suffixe}.png")).convert(mode)
    figure, masque = (os.path.join(dossier, f"{nom}_{s}.png") for s in ("figure", "masque"))
    petit, alpha, palette = snap(figure, masque, b["hauteur"], 24)
    corps = petit.convert("RGBA")
    corps.putalpha(alpha)
    plein = lire("masque", "L").resize(lire("figure").size).point(lambda a: 255 if a > 128 else 0)
    boite = plein.getbbox()

    calques = [(CREATURE, corps)]
    if nom == "fossoyeur":
        nue, cartes = lire("sans_cartes"), [lire(f"carte_{i}_masque", "L") for i in (1, 2, 3)]
        fond = nue.getpixel((3, 3))
        sans = ImageChops.subtract(plein, ImageChops.lighter(ImageChops.lighter(*cartes[:2]), cartes[2]))
        dessous = Image.new("L", nue.size, 0)
        for x in range(nue.width):
            for y in range(nue.height):
                if plein.getpixel((x, y)) and not sans.getpixel((x, y)) and sum(abs(p - q) for p, q in zip(nue.getpixel((x, y)), fond)) > 40:
                    dessous.putpixel((x, y), 255)
        terre = reduire(nue.crop(boite), ImageChops.lighter(sans, dessous).crop(boite), petit.size, palette)
        calques = [(CREATURE, terre)]
        for i, c in enumerate(cartes):
            calques.append((f"Carte {i + 1}", reduire(lire("figure").crop(boite), ImageChops.multiply(c, plein).crop(boite), petit.size, palette)))

    cote = [petit.width / 2 + b["milieu"], petit.width / 2 - b["milieu"]]
    demi = max(*cote, *(abs(dx) + rx for dx, _, rx, _, _ in b["ombres"]))
    W, H = 2 * (math.ceil(demi) + BORD), BORD + petit.height + MARGE
    ox = round(W / 2 - cote[0])
    sombre = min(palette, key=lambda v: _lab(v)[0])
    final = [(SHADOW, ombre((W, H), W / 2, H - MARGE, b["ombres"], sombre))]
    for n, im in calques:
        c = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        c.alpha_composite(im, (ox, BORD))
        final.append((n, c))
    write(nom + "_grille", final, os.path.join(dossier, nom + ".aseprite"), [n for n, _ in final], palette)
    plat = final[0][1]
    for _, im in final[1:]:
        plat = Image.alpha_composite(plat, im)
    plat.save(work(nom + "_grille.png"))
    print(f"{nom} : {W} x {H}, la creature {petit.width} x {petit.height}, {len(palette)} couleurs, calques : {', '.join(n for n, _ in final)}")

    if nom == "roi_exhume":
        os_ = lire("os_figure", "RGBA")
        k = b["hauteur"] / (boite[3] - boite[1])
        taille = (round(os_.width * k), round(os_.height * k))
        entier = reduire(os_.convert("RGB"), os_.getchannel("A").point(lambda a: 255 if a > 128 else 0), taille, palette)
        pleines = [x for x in range(taille[0]) if entier.getchannel("A").crop((x, 0, x + 1, taille[1])).getbbox()]
        coupes = [x for x, y in zip(pleines, pleines[1:]) if y - x > 8]
        bords = [0] + [x + 4 for x in coupes] + [taille[0]]
        assert len(bords) == 4, f"trois os attendus, {len(bords) - 1} trouves"
        morceaux = []
        for n, x0, x1 in zip(OS, bords, bords[1:]):
            c = Image.new("RGBA", taille, (0, 0, 0, 0))
            c.paste(entier.crop((x0, 0, x1, taille[1])), (x0, 0))
            x0, _, x1, bas = c.getbbox()
            morceaux += [(f"{SHADOW} {n}", ombre(taille, (x0 + x1) / 2, bas, OS[n], sombre)), (n, c)]
        write("roi_exhume_os_grille", morceaux, os.path.join(dossier, "roi_exhume_os.aseprite"), [n for n, _ in morceaux], palette)
        entier.save(work("roi_exhume_os_grille.png"))
        print("les os :", ", ".join(f"{n} {im.getbbox()}" for n, im in morceaux))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("boss", choices=BOSS)
    main(ap.parse_args().boss)
