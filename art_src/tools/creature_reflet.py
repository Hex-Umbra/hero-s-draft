"""Le Reflet, boss des Abysses : un corps blanc par classe, tire du portrait de face du heros. Rien n'est genere.

    python creature_reflet.py ../sprites/reflet/boss

Une silhouette d'un seul blanc, retournee comme dans un miroir ; l'arme, le bouclier, le livre et deux yeux
ronds en noir, traces a la main dans le repere du portrait non retourne. Le tourbillon est une planche a part, que le
moteur fait tourner ; ses grains et le lisere violet du combat sont des particules du moteur. Parti de
docs/presentations/2026-12-24_boss_abysses/encre.py, aux contours repris.
"""
import argparse
import math
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from creature_grille import CREATURE, SHADOW, body_shadow
from creature_layers import write

ICI = os.path.dirname(os.path.abspath(__file__))
CLASSES = os.path.join(ICI, "..", "..", "assets", "data", "classes")
RAYON, POSES = 26, 24  # le tourbillon, et ses images pour un demi-tour
BLANC, NOIR = (250, 250, 254, 255), (8, 8, 12, 255)

# Ce que le heros tient : des contours pleins, puis ce qui passe devant eux (la main, le corps).
ARMES = {
    "paladin": ([[(44, 140), (57, 140), (60, 165), (52, 168)],
                 [(47, 196), (82, 182), (88, 182), (88, 190), (58, 204), (47, 204)],
                 [(62, 196), (79, 189), (117, 318), (115, 335), (109, 330)]], []),
    "mage": ([[(16, 4), (50, 4), (50, 119), (28, 119)],
              [(32, 119), (43, 119), (43, 305), (40, 309), (40, 328), (37, 328), (36, 309), (32, 305)],
              [(121, 154), (141, 147), (147, 156), (151, 168), (151, 188), (140, 194)]],
             [[(29, 120), (46, 120), (47, 138), (29, 138)],
              [(146, 171), (150, 168), (165, 172), (165, 186), (150, 186), (146, 183)]]),
    "berserker": ([[(48, 6), (99, 6), (99, 20), (84, 24), (76, 36), (97, 39), (97, 49), (74, 46), (72, 53), (66, 55),
                    (60, 59), (55, 60), (48, 60)],
                   [(134, 48), (168, 57), (168, 66), (134, 56)], [(198, 62), (230, 62), (230, 84), (198, 74)],
                   [(3, 168), (24, 168), (28, 186), (3, 186)],
                   [(53, 200), (57, 199), (66, 206), (78, 215), (82, 214), (85, 218), (91, 219), (95, 214), (98, 210),
                    (100, 204), (95, 199), (97, 197), (105, 203), (118, 213), (110, 215), (104, 222), (99, 228),
                    (102, 230), (103, 236), (100, 241), (95, 242), (92, 240), (93, 249), (95, 255), (100, 264),
                    (104, 268), (102, 270), (95, 272), (87, 272), (79, 270), (69, 263), (61, 254), (56, 245), (55, 241),
                    (60, 242), (66, 240), (74, 240), (79, 236), (81, 233), (76, 229), (75, 221), (70, 218), (54, 208)]],
                  [[(87, 30), (87, 19), (90, 12), (94, 8), (91, 6), (91, 3), (97, 3), (98, 10), (95, 17), (96, 37)]]),
}
YEUX = {"paladin": ((110, 33), (123, 33), 4), "mage": ((102, 47), (113, 47), 3), "berserker": ((110, 51), (125, 51), 4)}
TRANCHE = [(127, 156), (143, 191)]  # la tranche du livre de la Mage : un trait blanc dans le noir
POINTE = (97, 11, 104, 18)  # le bout de la hache qui depasse derriere la corne du Berserker : quatre pixels perdus
TETES = {"paladin": (119, 46), "mage": (120, 52), "berserker": (115, 52)}  # le centre de la tete de carte, retournee
TETE = 104  # son cote
VIOLETS = ((168, 92, 240), (112, 56, 172), (68, 38, 112))  # son lisere, du corps vers le fond
BOUCLIER = [(186, 101), (212, 124), (208, 168), (192, 213), (176, 233), (160, 213), (145, 168), (144, 116)]
FLAMME = (0, 0, 56, 62)  # la flamme de la Mage : ses langues d'un pixel s'epaississent


def seul(m):
    """Le plus grand morceau de [m], huit voisins : les pixels perdus s'en vont."""
    p, vus, grand = m.load(), set(), []
    for x0 in range(m.width):
        for y0 in range(m.height):
            if not p[x0, y0] or (x0, y0) in vus:
                continue
            pile, morceau = [(x0, y0)], []
            vus.add((x0, y0))
            while pile:
                x, y = pile.pop()
                morceau.append((x, y))
                for i in (-1, 0, 1):
                    for j in (-1, 0, 1):
                        v = (x + i, y + j)
                        if 0 <= v[0] < m.width and 0 <= v[1] < m.height and v not in vus and p[v]:
                            vus.add(v)
                            pile.append(v)
            grand = max(grand, morceau, key=len)
    r = Image.new("L", m.size)
    for v in grand:
        r.putpixel(v, 255)
    return r


def reflet(nom, arme_visible=True):
    a = Image.open(os.path.join(CLASSES, nom, "portrait.png")).convert("RGBA").getchannel("A")
    corps = seul(a.point(lambda v: 255 if v > 127 else 0))
    if nom == "berserker":
        corps.paste(0, POINTE)
    if nom == "mage":
        z = corps.crop(FLAMME)
        for dx, dy in ((1, 0), (0, 1)):
            decale = Image.new("L", z.size)  # pas ImageChops.offset : il ramene un bord sur l'autre
            decale.paste(z, (dx, dy))
            z = ImageChops.lighter(z, decale)
        corps.paste(z, FLAMME)
    trait = Image.new("L", a.size)
    d = ImageDraw.Draw(trait)
    for i, formes in enumerate(ARMES[nom]):
        for f in formes:
            d.polygon(f, fill=0 if i else 255)
    arme = ImageChops.multiply(trait, corps)
    # Les bords du corps s'adoucissent ; ceux de l'arme restent.
    doux = corps.filter(ImageFilter.MedianFilter(3))
    corps = ImageChops.lighter(doux, arme)
    if nom == "paladin":
        b = Image.new("L", a.size)
        ImageDraw.Draw(b).polygon(BOUCLIER, fill=255)
        arme = ImageChops.lighter(arme, ImageChops.multiply(b, corps))
    if not arme_visible:
        corps, arme = seul(ImageChops.subtract(corps, arme)), Image.new("L", a.size)
    im = Image.new("RGBA", a.size)
    im.paste(BLANC, (0, 0), corps)
    # L'arme noire se detache du corps et de l'eau noire par un filet blanc.
    im.paste(BLANC, (0, 0), arme.filter(ImageFilter.MaxFilter(3)))
    im.paste(NOIR, (0, 0), arme)
    *centres, r = YEUX[nom]
    d = ImageDraw.Draw(im)
    if nom == "mage":
        d.line(TRANCHE, fill=BLANC, width=2)
    for x, y in centres:
        d.ellipse((x - r, y - r, x + r, y + r), fill=NOIR)
    return im.transpose(Image.FLIP_LEFT_RIGHT)


def ombre(im):
    """L'ombre sous tout le corps, comme --ombre-corps de creature_grille.py."""
    alpha = im.getchannel("A")
    boite = alpha.getbbox()
    s = Image.new("RGBA", im.size)
    d = ImageDraw.Draw(s)
    for cx, cy, rx, ry, a in reversed(body_shadow(alpha.crop(boite), boite[3] - boite[1] - 1, 20)):
        cx, cy = cx + boite[0], cy + boite[1]
        d.ellipse((round(cx - rx), round(cy - ry), round(cx + rx) - 1, round(cy + ry) - 1), fill=NOIR[:3] + (a,))
    return s


def tete(nom):
    """La tete de carte : le visage seul, sans l'arme, noire elle se perd sur le fond de la carte, et le lisere violet."""
    im = reflet(nom, arme_visible=False)
    autour = im.getchannel("A")
    fond = Image.new("RGBA", im.size)
    for violet in VIOLETS:
        for _ in range(2):
            autour = autour.filter(ImageFilter.MaxFilter(3))
        dessous = Image.new("RGBA", im.size)
        dessous.paste(violet + (255,), (0, 0), autour)
        fond = Image.alpha_composite(dessous, fond)
    x, y = TETES[nom][0] - TETE // 2, TETES[nom][1] - TETE // 2
    return Image.alpha_composite(fond, im).crop((x, y, x + TETE, y + TETE))


def tourbillon():
    """Les poses d'un demi-tour, bout a bout : deux bras pareils, epais au coeur, effiles au bout, dessines huit fois
    plus grand puis reduits. Il tourne dans le sens de son enroulement : les bras semblent aspires vers le coeur."""
    z, cote = 8, 2 * RAYON + 5
    planche = Image.new("RGBA", (cote * POSES, cote))
    for pose in range(POSES):
        m = Image.new("L", (cote * z, cote * z))
        d = ImageDraw.Draw(m)
        for bras in (0, math.pi):
            for i in range(901):
                t = i / 900
                rayon, angle = z * RAYON * (0.06 + 0.94 * t), math.pi * (pose / POSES + 3 * t) + bras
                e = z * RAYON * (0.135 - 0.1 * t)
                x, y = cote * z / 2 + rayon * math.cos(angle), cote * z / 2 + rayon * math.sin(angle)
                d.ellipse((x - e, y - e, x + e, y + e), fill=255)
        planche.paste(NOIR, (cote * pose, 0), m.resize((cote, cote), Image.BOX).point(lambda v: 255 if v > 110 else 0))
    return planche


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier", help="recoit reflet_<heros>.aseprite, reflet_<heros>_tete.png et reflet_tourbillon.png")
    o = ap.parse_args()
    for heros in ARMES:
        im = reflet(heros)
        write(f"reflet_{heros}", [(SHADOW, ombre(im)), (CREATURE, im)], os.path.join(o.dossier, f"reflet_{heros}.aseprite"),
              (SHADOW, CREATURE), [NOIR[:3], BLANC[:3]])
        tete(heros).save(os.path.join(o.dossier, f"reflet_{heros}_tete.png"))
    tourbillon().save(os.path.join(o.dossier, "reflet_tourbillon.png"))
