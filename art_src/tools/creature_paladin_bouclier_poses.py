"""L'essai d'animation de la signature Bouclier sacre du Paladin (07/12/2026) : les poses cles, montees par
le code depuis la figure de dos retenue. Le Paladin ecarte un peu son bras gauche, le fait monter par le cote, puis il
tient son ecu au-dessus de sa tete, la face blanche et la croix tournees vers le ciel et inclinees vers le
joueur, et redescend.

    python creature_paladin_bouclier_poses.py <sortie/> [--figure <figure.png>] [--masque <masque.png>]
                                                        [--face <figure de face.png>]

Les figures et le masque sont ceux du Paladin livre par defaut ; ils sont lus, jamais modifies. Le canevas
est rehausse de TOP pixels de fond, la place de l'ecu leve. Chaque pose ecrit <nom>.png, <nom>_masque.png,
et, quand le bras quitte sa place, <nom>_zone.png : le bras, l'ecu et la cape qu'ils decouvrent, elargis de
GROW pixels, la zone que Z-Image repeint (creature_anim_hybride.py). poses.json donne l'ordre et la duree.

Le bras est decoupe en deux pieces rigides : l'epaule et le haut du bras, qui tournent autour de l'epaule,
puis l'avant-bras et le dos de l'ecu, autour du coude. De dos, lever le bras par le cote est une rotation
dans le plan de l'image. Leve, l'ecu montre sa face : elle est decoupee dans la figure de face, ecrasee en
hauteur (vue en raccourci) et posee au bout du bras, la main cachee derriere elle. La cape que le bras
cachait est esquissee par le code, a ses couleurs, et Z-Image la repeint avec le bras.

Le corps ne bouge pas : hors de la zone, chaque image reprend le sprite livre (creature_anim_grille.py
--livre-hors-zone). L'appui avant le geste, s'il en faut un, est un deplacement que le moteur fait.
"""
import argparse
import json
import math
import os

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
PALADIN = os.path.join(HERE, "..", "sprites", "heros", "paladin")
TOP = 384   # le canevas rehausse : 1024 x 1920
GROW = 14
BG = (75, 73, 74)

# Le bras gauche et son ecu, dans la figure de dos (1024 x 1536).
ARM = [(373, 318), (392, 335), (392, 430), (392, 470), (390, 560), (386, 640), (381, 700), (376, 820),
       (373, 900), (346, 962), (314, 978), (280, 905), (250, 822), (228, 722), (214, 690), (212, 600),
       (216, 505), (244, 498), (262, 528), (281, 518), (283, 420), (290, 358), (330, 330)]
ELBOW_Y = 600              # sous cette rangee, la piece de l'avant-bras
SHOULDER = (370, 350)      # le pivot de l'epaule, en haut de l'epauliere : elle reste sur l'epaule
ELBOW = (325, 610)         # le pivot du coude
FOREARM_X = (268, 374)     # l'avant-bras seul, sans le dos de l'ecu, pour la pose levee
WRIST_Y = 880
CAPE = [(214, 216, 204), (190, 192, 182), (162, 163, 156)]  # la cape : clair, mi-ton, ombre du bord

# La face de l'ecu, dans la figure de face (1024 x 1536).
SHIELD = [(620, 590), (810, 505), (835, 500), (900, 595), (885, 790), (842, 915), (770, 1035), (710, 960),
          (642, 840), (622, 710)]

POSES = [
    # nom, rotation du haut du bras, de l'avant-bras (degres, sens horaire depuis le bras pendant),
    # ecu de face (largeur, ecrasement, inclinaison) ou None, duree (ms)
    ("f0_repos", 0, 0, None, 220),
    ("f1_ecarte", 10, 14, None, 200),
    ("f2_monte", 110, 168, None, 90),
    ("f3_leve", 166, 204, (0.92, 0.58, -8), 500),
    ("f4_redescend", 30, 26, None, 120),
]


CAPE_EDGE = ((398, 430), (300, 1000))  # le bord gauche de la cape, une fois le bras leve : droit, de l'epaule


def cape_left(y):
    """Le bord gauche de la cape, bras leve : la droite CAPE_EDGE, de l'epaule au bas de l'ancien ecu."""
    (x0, y0), (x1, y1) = CAPE_EDGE
    return round(x0 + (x1 - x0) * (y - y0) / (y1 - y0))


def sh(p):
    return (p[0], p[1] + TOP)


def piece(fig, region):
    out = Image.new("RGBA", fig.size, (0, 0, 0, 0))
    out.paste(fig, (0, 0), region)
    return out


def rotated(layer, angle, pivot, dest):
    """La piece tournee de angle degres (sens horaire) autour de pivot, pivot amene sur dest."""
    return layer.rotate(-angle, resample=Image.NEAREST, center=pivot,
                        translate=(dest[0] - pivot[0], dest[1] - pivot[1]))


def turn(p, angle, pivot):
    a = math.radians(angle)
    x, y = p[0] - pivot[0], p[1] - pivot[1]
    return (pivot[0] + x * math.cos(a) - y * math.sin(a), pivot[1] + x * math.sin(a) + y * math.cos(a))


def shield_face(face_path, width, squash, tilt):
    face = Image.open(face_path).convert("RGB")
    m = Image.new("L", face.size, 0)
    ImageDraw.Draw(m).polygon(SHIELD, fill=255)
    box = m.getbbox()
    s = Image.new("RGBA", face.size, (0, 0, 0, 0))
    s.paste(face, (0, 0), m)
    s = s.crop(box)
    w = round(s.width * width)
    s = s.resize((w, round(s.height * width * squash)), Image.NEAREST)
    return s.rotate(-tilt, resample=Image.NEAREST, expand=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--figure", default=os.path.join(PALADIN, "dos", "paladin_dos_figure.png"))
    ap.add_argument("--masque", default=os.path.join(PALADIN, "dos", "paladin_dos_masque.png"))
    ap.add_argument("--face", default=os.path.join(PALADIN, "paladin_figure.png"))
    a = ap.parse_args()
    out = a.sortie
    os.makedirs(out, exist_ok=True)
    src = Image.open(a.figure).convert("RGB")
    W, H = src.width, src.height + TOP
    fig = Image.new("RGB", (W, H), BG)
    fig.paste(src, (0, TOP))
    mask = Image.new("L", (W, H), 0)
    mask.paste(Image.open(a.masque).convert("L").resize(src.size).point(lambda v: 255 if v > 128 else 0), (0, TOP))

    arm = Image.new("L", (W, H), 0)
    ImageDraw.Draw(arm).polygon([sh(p) for p in ARM], fill=255)
    arm = Image.composite(arm.filter(ImageFilter.MaxFilter(7)), Image.new("L", (W, H), 0), mask)
    upper = arm.copy()
    ImageDraw.Draw(upper).rectangle((0, ELBOW_Y + TOP, W, H), fill=0)
    lower = Image.composite(Image.new("L", (W, H), 0), arm, upper)
    fore = lower.copy()
    dr = ImageDraw.Draw(fore)
    dr.rectangle((0, 0, FOREARM_X[0], H), fill=0)
    dr.rectangle((FOREARM_X[1], 0, W, H), fill=0)
    dr.rectangle((0, WRIST_Y + TOP, W, H), fill=0)

    # Le corps sans le bras : tout ce qui depasse a gauche du bord de la cape s'en va (le bras, l'ecu, le pan
    # de cape qui debordait sous lui) ; la cape que le bras cachait est esquissee, le reste rendu au fond.
    body, bmask = fig.copy(), mask.copy()
    revealed = Image.new("L", (W, H), 0)
    mk, am = mask.load(), arm.load()
    pb, pm, rv = body.load(), bmask.load(), revealed.load()
    y_top, y_bot = CAPE_EDGE[0][1], CAPE_EDGE[1][1]
    for y in range(TOP, H):
        yf = y - TOP
        cl = cape_left(yf) if y_top <= yf <= y_bot else None
        for x in range(150, 520):
            if not mk[x, y]:
                if cl is not None and x < cl:
                    pb[x, y] = BG  # le trait de l'ancien ecu, hors du masque : il guiderait la repeinte
                continue
            if cl is not None and x < cl:
                pb[x, y], pm[x, y], rv[x, y] = BG, 0, 255
            elif am[x, y]:
                rv[x, y] = 255
                if cl is not None:
                    edge = x - cl
                    pb[x, y] = CAPE[2] if edge < 6 else CAPE[1] if edge < 30 else CAPE[0]
                else:
                    pb[x, y], pm[x, y] = BG, 0

    sp, ep = sh(SHOULDER), sh(ELBOW)
    meta = []
    for name, au, af, face, ms in POSES:
        if au == 0 and af == 0:
            rgb, m = fig.copy(), mask.copy()
        else:
            rgb, m = body.copy(), bmask.copy()
            e2 = turn(ep, au, sp)
            lay_u = rotated(piece(fig, upper), au, sp, sp)
            lo = fore if face else lower
            lay_l = rotated(piece(fig, lo), af, ep, e2)
            layers = [lay_l, lay_u]
            if face:
                wrist = turn((ep[0], WRIST_Y + TOP), af, ep)
                wrist = (wrist[0] + e2[0] - ep[0], wrist[1] + e2[1] - ep[1])
                sf = shield_face(a.face, *face)
                fl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                fl.paste(sf, (round(wrist[0] - sf.width * 0.45), round(wrist[1] - sf.height * 0.62)), sf)
                layers.append(fl)
            new = Image.new("L", (W, H), 0)
            for lay in layers:
                rgb.paste(lay.convert("RGB"), (0, 0), lay.getchannel("A"))
                al = lay.getchannel("A").point(lambda v: 255 if v > 128 else 0)
                m.paste(255, (0, 0), al)
                new.paste(255, (0, 0), al)
            zone = Image.composite(Image.new("L", (W, H), 255), new, revealed)
            zone.filter(ImageFilter.MaxFilter(2 * GROW + 1)).save(os.path.join(out, f"{name}_zone.png"))
        rgb.save(os.path.join(out, f"{name}.png"))
        m.save(os.path.join(out, f"{name}_masque.png"))
        meta.append(dict(nom=name, duree=ms))
        print(name, m.getbbox())
    with open(os.path.join(out, "poses.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=1)


if __name__ == "__main__":
    main()
