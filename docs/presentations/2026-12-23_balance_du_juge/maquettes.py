"""Les maquettes de la balance du Juge des damnes : trois places et le melange retenu, trois etats, sur un ecran de combat en 1080p.

    python ../../docs/presentations/2026-12-23_balance_du_juge/maquettes.py     (depuis art_src/tools)

Ecrit img/<place>_<etat>.webp, « melange » avec chaque heros au plus bas, et .work/balance_<place>_<etat>.png. Les places de l'interface viennent du jeu
(hero_ornament, hud_layout, boss_bar_layout, hand_geometry) ; les traits de l'interface sont simplifies. La balance
se dessine au quadruple, puis se reduit a un pixel d'ecran par pixel, le grain des sprites. Le dessin reprend celui
de la balance que le Juge tenait, le 23/12. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, os.getcwd())
import decor_controle as dc
import decor_gabarit as dg
from creature_arc import feet
from creature_grille import MARGE

ICI = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(ICI, "..", "..", ".."))
ART = os.path.join(REPO, "art_src")
CARTES = os.path.join(REPO, "docs", "presentations", "2026-12-22_boss_enfers", "img")
NOIR = (20, 14, 18)
LAITON = [(62, 44, 30), (112, 82, 46), (164, 126, 70), (212, 178, 112), (240, 220, 168)]
VIOLET = [(70, 24, 120), (150, 60, 220), (224, 170, 255)]
K = 4
# pivot, demi-fleau, chaine, demi-plateau, epaisseur, angles des trois etats
PLACES = {
    "autour": dict(pivot=(960, 534), bras=246, chaine=128, plateau=54, e=1.0, angles=(0, 6, 13)),
    "tete": dict(pivot=(960, 452), bras=86, chaine=62, plateau=30, e=.62, angles=(0, 13, 27)),
    "spectre": dict(pivot=(960, 628), bras=160, chaine=76, plateau=44, e=.9, angles=(0, 9, 18)),
}
PLACES["melange"] = PLACES["autour"]                         # la place de A, la lumiere de C
ETATS = [("droite", 0, 9), ("penchee", 1, 13), ("basse", 2, 17)]


def balance(pivot, bras, chaine, plateau, e, angle):
    """La balance seule, sur un calque de la taille de l'ecran."""
    x0, y0 = pivot[0] - bras - plateau - 30, pivot[1] - bras - 40
    w, h = 2 * (bras + plateau + 30), 2 * bras + chaine + 90
    im = Image.new("RGBA", (w * K, h * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    a = math.radians(angle)

    def t(x, y):
        return (x - x0) * K, (y - y0) * K

    def trait(pts, c, l):
        d.line([t(*p) for p in pts], fill=c, width=max(1, round(l * e * K)), joint="curve")

    def rond(x, y, r, c, q=None):
        q = q or r
        X, Y = t(x, y)
        d.ellipse((X - r * K, Y - q * K, X + r * K, Y + q * K), fill=c)

    def forme(pts, c):
        d.polygon([t(*p) for p in pts], fill=c)

    px, py = pivot

    def au(u, v):
        return px + u * math.cos(a) - v * math.sin(a), py + u * math.sin(a) + v * math.cos(a)
    P = plateau
    for s in (-1, 1):
        bx, by = au(s * bras, 2)
        fy = by + chaine
        rond(bx, fy, P + 2, NOIR, P * .3)
        cuve = [(bx + P * math.cos(v), fy + P * .55 * math.sin(v) ** .8) for v in (math.pi * k / 24 for k in range(25))]
        forme([(x + (2 if x > bx else -2), y + 2.5) for x, y in cuve], NOIR)
        forme(cuve, LAITON[1])
        forme([(bx + (x - bx) * .82 - P * .1, fy + (y - fy) * .72) for x, y in cuve], LAITON[2])
        forme([(bx + (x - bx) * .34 - P * .35, fy + P * .1 + (y - fy) * .42) for x, y in cuve], LAITON[3])
        rond(bx, fy, P, LAITON[3], P * .23)
        rond(bx, fy + 1, P * .88, LAITON[0], P * .15)
        for c in (-1, 0, 1):
            q = (bx + c * P * .9, fy + (P * .12 if c == 0 else 0))
            trait([(bx, by), q], NOIR, 5)
            n = max(6, round(chaine / 7))
            for k in range(n):
                u, v = k / n, (k + 1) / n
                trait([(bx + (q[0] - bx) * u, by + (q[1] - by) * u), (bx + (q[0] - bx) * v, by + (q[1] - by) * v)], LAITON[3 if k % 2 else 1], 2.4)
    pas = max(3, bras // 24)
    ep = 6.5 * e
    haut = [au(u, -ep * math.cos(u / bras * 1.35)) for u in range(-bras, bras + 1, pas)]
    bas = [au(u, ep * math.cos(u / bras * 1.35) + 1) for u in range(bras, -bras - 1, -pas)]
    trait(haut + bas + haut[:1], NOIR, 5)
    forme(haut + bas, LAITON[2])
    trait([(x, y + 1.6) for x, y in haut], LAITON[4], 2)
    trait([(x, y - 1) for x, y in bas], LAITON[0], 2)
    for s in (-1, 1):
        x, y = au(s * bras, 1)
        for r, c, dx in ((8, NOIR, 0), (6, LAITON[2], 0), (2.6, LAITON[4], -1.6)):
            rond(x + dx, y + dx, r * e, c)
    for r, c, dx in ((17, NOIR, 0), (14.5, LAITON[2], 0), (10.5, NOIR, 0), (8.5, VIOLET[1], 0), (5.5, VIOLET[0], 1.6), (3, VIOLET[2], -2.4)):
        rond(px + dx * e, py + dx * e, r * e, c)
    petit = im.resize((w, h), Image.BOX)
    al = petit.getchannel("A").point(lambda v: 255 * (v >= 120))
    pal = [NOIR] + LAITON + VIOLET
    src, out = petit.load(), Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for y in range(h):
        for x in range(w):
            if al.getpixel((x, y)):
                v = src[x, y][:3]
                out.putpixel((x, y), min(pal, key=lambda p: math.dist(p, v)) + (255,))
    plein = Image.new("RGBA", dc.SCREEN, (0, 0, 0, 0))
    plein.paste(out, (x0, y0))
    return plein, au(bras, 2)[0], au(bras, 2)[1] + chaine


def spectre(b):
    """La meme balance, en lumiere violette, a demi transparente."""
    g = b.convert("L")
    teinte = Image.merge("RGB", [g.point(lambda v, c=c: round(c[0] + (c[1] - c[0]) * min(1, v / 210))) for c in ((70, 246), (30, 226), (130, 255))])
    al = b.getchannel("A")
    out = Image.new("RGBA", b.size, (0, 0, 0, 0))
    halo = Image.new("RGBA", b.size, (170, 80, 245, 0))
    halo.putalpha(al.filter(ImageFilter.GaussianBlur(9)).point(lambda v: round(v * .6)))
    out.alpha_composite(halo)
    teinte.putalpha(al.point(lambda v: round(v * .68)))
    out.alpha_composite(teinte)
    return out


def texte(d, xy, s, taille, c=(255, 255, 255), ancre="mm"):
    d.text(xy, s, font=dc.font(taille), fill=c + (255,), anchor=ancre, stroke_width=3, stroke_fill=(10, 8, 12, 255))


def barre(d, x, y, l, h, part, s):
    d.rounded_rectangle((x, y, x + l, y + h), 5, fill=(14, 12, 16, 235), outline=(120, 112, 120, 255), width=2)
    d.rounded_rectangle((x + 3, y + 3, x + 3 + (l - 6) * part, y + h - 3), 3, fill=(196, 52, 44, 255))
    texte(d, (x + l / 2, y + h / 2), s, 17)


def fond():
    c = dg.load(os.path.join(ART, "decors", "hell", "arene", "hell_arene_soleil_noir.png")).convert("RGBA")
    juge = dc.flat(os.path.join(ART, "sprites", "juge_damnes", "boss", "juge_damnes.aseprite"), "maquette_juge")
    x, y = feet(2)
    c.alpha_composite(juge, (x - juge.width // 2, y - (juge.height - MARGE - 1)))
    return c


def heros(c, classe):
    """Pose le heros, centre sur ses pieds comme dans le jeu, et rend les bords de sa silhouette."""
    base = os.path.join(REPO, "assets", "data", "classes", classe)
    im = Image.open(os.path.join(base, "combat.png")).convert("RGBA")
    om = Image.open(os.path.join(base, "combat_shadow.png")).convert("RGBA")
    x0, _, x1, y1 = im.getchannel("A").getbbox()
    bas = im.getchannel("A").crop((0, y1 - 12, im.width, y1)).getbbox()
    gauche = 960 - (bas[0] + bas[2]) // 2 if classe == "paladin" else 960 - im.width // 2
    for calque in (om, im):
        c.alpha_composite(calque, (gauche, 940 - y1))
    return gauche + x0, gauche + x1


def interface(c, sentence, bords):
    d = ImageDraw.Draw(c)
    barre(d, 660, 28, 600, 28, .84, "220 / 262")
    texte(d, (960, 14), "Le Juge des damnés", 20, (255, 236, 179))
    d.rounded_rectangle((1274, 25, 1364, 58), 10, fill=(13, 10, 20, 240), outline=(255, 177, 77, 255), width=2)
    texte(d, (1331, 41), str(sentence), 22, (255, 177, 77))
    d.text((1297, 41), "⚖", font=dc.font(24, "seguisym.ttf"), fill=(255, 177, 77, 255), anchor="mm")
    d.rectangle((800, 68, 1120, 100), fill=(42, 15, 16, 238), outline=(217, 164, 65, 255), width=2)
    texte(d, (960, 84), "Interdit : Compétences", 21, (255, 207, 122))
    barre(d, 850, 572, 220, 24, .8, "86 / 108")
    for x in (bords[0] - 110, bords[1] + 110):
        d.ellipse((x - 40, 780, x + 40, 860), fill=(24, 20, 30, 255), outline=(217, 164, 65, 255), width=3)
    for x, r, t, col in ((465, 70, "3/3", (38, 92, 190)), (1455, 60, "Fin", (120, 40, 34))):
        d.ellipse((x - r, 1000 - r, x + r, 1000 + r), fill=col + (255,), outline=(217, 190, 130, 255), width=4)
        texte(d, (x, 1000), t, 30)
    noms = ["concentration", "frappe", "pacte", "sang", "eclat"]
    for i, n in enumerate(noms):
        im = Image.open(os.path.join(CARTES, n + ".webp")).convert("RGBA").resize((133, 202), Image.LANCZOS)
        if n in ("concentration", "pacte"):
            q = ImageDraw.Draw(im)
            q.ellipse((44, 26, 90, 72), fill=(163, 32, 28, 255), outline=(240, 185, 160, 255), width=3)
            q.line((57, 39, 77, 59), fill=(255, 255, 255, 255), width=5)
            q.line((77, 39, 57, 59), fill=(255, 255, 255, 255), width=5)
        a = (i - 2) * .08
        r = 1.5 * 1080 * .8
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        c.alpha_composite(im.crop((0, 0, im.width, min(im.height, 1080 - round(1080 + r - r * math.cos(a) - im.height / 2)))),
                          (round(960 + r * math.sin(a) - im.width / 2), round(1080 + r - r * math.cos(a) - im.height / 2)))


def scene(f, place, i, classe):
    p, (etat, fautes, sentence) = PLACES[place], ETATS[i]
    c = f.copy()
    b, bx, by = balance(p["pivot"], p["bras"], p["chaine"], p["plateau"], p["e"], p["angles"][i])
    fantome = place in ("spectre", "melange")
    if not fantome:
        c.alpha_composite(b)
    bords = heros(c, classe)
    if fantome:
        c.alpha_composite(spectre(b))
    interface(c, sentence, bords)
    if fautes:
        couleur = (214, 160, 255) if place == "melange" else (255, 177, 77)
        texte(ImageDraw.Draw(c), (bx + p["plateau"] + 14, by + 4), f"{fautes} faute{'s' if fautes > 1 else ''}", 22, couleur, "lm")
    return c.convert("RGB")


def main():
    f = fond()
    os.makedirs(os.path.join(ICI, "img"), exist_ok=True)
    vues = [(p, i, "paladin", f"{p}_{ETATS[i][0]}") for p in PLACES for i in range(3)]
    vues += [("melange", 2, h, f"melange_{h}") for h in ("mage", "berserker")]
    for place, i, classe, nom in vues:
        c = scene(f, place, i, classe)
        c.save(f".work/balance_{nom}.png")
        c.save(os.path.join(ICI, "img", f"{nom}.webp"), quality=90, method=6)
    print(f"{len(vues)} maquettes")


if __name__ == "__main__":
    main()
