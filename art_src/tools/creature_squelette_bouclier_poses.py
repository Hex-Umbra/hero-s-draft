"""Les poses repeintes du Bouclier du Squelette (12/12/2026) : les poses cles, montees par le code depuis la
figure retenue. Le Squelette ramene son bouclier contre lui, puis le pousse devant lui, le bras tendu : le
bouclier se montre alors de face.

    python creature_squelette_bouclier_poses.py <sortie/> [--figure <figure.png>] [--masque <masque.png>]

La figure et le masque sont ceux du Squelette livre par defaut ; ils sont lus, jamais modifies. Chaque pose
ecrit <nom>.png, <nom>_masque.png, et, quand le bras quitte sa place, <nom>_zone.png : le bras et le bouclier,
la ou ils etaient et la ou ils sont, elargis de GROW pixels, la zone que Z-Image repeint
(creature_anim_hybride.py). poses.json donne l'ordre et la duree ; bras_masque.png, le bras et le bouclier au
repos. Le canevas de chaque pose est elargi de SIDE pixels de chaque cote : le bouclier pousse sort de la figure.
Une pose ou le bouclier est de face ecrit aussi <nom>_piece.png : la place de ce bouclier, que la maquette met
sur un calque a part pour le grossir au moment du coup.

Le bras gauche (a droite de l'image) est decoupe en deux pieces rigides : le haut du bras, qui tourne autour
de l'epaule, et le bouclier, qui cache l'avant-bras et la main. Le bouclier est deplace et incline d'un bloc,
pose par-dessus le corps et le haut du bras. L'avant-bras, que la figure ne montre pas, est esquisse par le
code : un os droit, du coude au centre du bouclier, sous lui. De face, le bouclier est celui de la figure, elargi
de FACE : la figure le montre de trois quarts. L'encoche que le haut du bras y laisse est comblee par son reflet.

Derriere le bouclier, le corps n'est pas dessine dans la figure : la ou le bouclier s'en va, le code laisse le
fond, et Z-Image repeint le bord du corps avec le bras (la zone le couvre).

Le corps ne bouge pas : hors de la zone, chaque image reprend le sprite livre (creature_anim_grille.py
--livre-hors-zone). Le bond, l'ecrasement et le recul sont des deplacements que le moteur fait.
"""
import argparse
import json
import math
import os

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SQUELETTE = os.path.join(HERE, "..", "sprites", "squelette", "tier_2")
GROW = 8
SIDE = 200
FACE = 1.45  # le bouclier de face : sa largeur, par rapport a celle de la figure, de trois quarts

# Le bras gauche et son bouclier, dans la figure (1024 x 1536).
SHIELD = (794, 811, 118, 241)  # le bouclier : le centre et les deux rayons de son ovale
UPPER = [(668, 462), (752, 462), (762, 520), (778, 600), (782, 646), (752, 660), (728, 640), (712, 600),
         (696, 560), (676, 535), (664, 500)]  # le haut du bras, de l'epaule au bord du bouclier, devant lui
SHOULDER = (705, 492)
ELBOW = (765, 645)             # le bout du haut du bras
BONE = [(30, 22, 20), (222, 208, 158), (176, 158, 112)]  # l'avant-bras esquisse : le trait, l'os, son ombre

POSES = [
    # nom, rotation du haut du bras (degres, sens horaire), deplacement et inclinaison du bouclier, de face,
    # duree (ms)
    ("f0_repos", 0, (0, 0), 0, False, 220),
    ("f1_elan", 22, (-112, -78), -12, False, 380),   # le bouclier ramene contre la poitrine
    ("f2_coup", -25, (166, -89), 0, True, 300),      # le bras tendu, le bouclier pousse devant lui, de face
]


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


def forearm(size, a, b):
    """L'avant-bras esquisse, du coude a au centre du bouclier b : un os droit, a trois couleurs."""
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    nx, ny = (b[1] - a[1]), -(b[0] - a[0])
    n = math.hypot(nx, ny)
    nx, ny = nx / n, ny / n
    for width, shift, tone in ((40, 0, BONE[0]), (28, 0, BONE[1]), (10, 9, BONE[2])):
        p, q = (a[0] + nx * shift, a[1] + ny * shift), (b[0] + nx * shift, b[1] + ny * shift)
        d.line((p, q), fill=tone + (255,), width=width)
    return out


def facing(layer, centre, rx, ry):
    """Le bouclier de face : l'encoche du haut du bras comblee par son reflet, puis elargi de FACE."""
    cx, cy = centre
    box = (cx - rx, cy - ry, cx + rx, cy + ry)
    part = layer.crop(box)
    hole = Image.new("L", part.size, 0)
    ImageDraw.Draw(hole).ellipse((0, 0, part.width - 1, part.height - 1), fill=255)
    hole = Image.composite(hole, Image.new("L", part.size, 0), part.getchannel("A").point(lambda v: 255 - v))
    part.paste(part.transpose(Image.FLIP_LEFT_RIGHT), (0, 0), hole)
    wide = part.resize((round(part.width * FACE), part.height), Image.NEAREST)
    out = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    out.paste(wide, (cx - wide.width // 2, cy - ry))
    return out


def widened(im, fill):
    """L'image sur un canevas elargi de SIDE pixels de chaque cote."""
    out = Image.new(im.mode, (im.width + 2 * SIDE, im.height), fill)
    out.paste(im, (SIDE, 0))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--figure", default=os.path.join(SQUELETTE, "squelette_figure.png"))
    ap.add_argument("--masque", default=os.path.join(SQUELETTE, "squelette_masque.png"))
    a = ap.parse_args()
    out = a.sortie
    os.makedirs(out, exist_ok=True)
    fig = Image.open(a.figure).convert("RGB")
    W, H = fig.size
    bg = fig.getpixel((8, 8))
    mask = Image.open(a.masque).convert("L").resize(fig.size).point(lambda v: 255 if v > 128 else 0)
    none = Image.new("L", (W, H), 0)

    cx, cy, rx, ry = SHIELD
    shield = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shield).ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=255)
    upper = Image.new("L", (W, H), 0)
    ImageDraw.Draw(upper).polygon(UPPER, fill=255)
    upper = Image.composite(upper, none, mask)
    shield = Image.composite(Image.composite(shield, none, mask), none, upper.point(lambda v: 255 - v))
    arm = Image.composite(Image.new("L", (W, H), 255), upper, shield)
    arm.save(os.path.join(out, "bras_masque.png"))

    # Le corps sans le bras ni le bouclier : derriere eux, le fond.
    body = widened(Image.composite(Image.new("RGB", (W, H), bg), fig, arm.filter(ImageFilter.MaxFilter(5))), bg)
    bmask = widened(Image.composite(none, mask, arm), 0)
    lay_upper, lay_shield = widened(piece(fig, upper), (0, 0, 0, 0)), widened(piece(fig, shield), (0, 0, 0, 0))
    sh = lambda q: (q[0] + SIDE, q[1])

    meta = []
    for name, au, (dx, dy), tilt, face, ms in POSES:
        if au == 0 and (dx, dy) == (0, 0) and tilt == 0:
            rgb, m = widened(fig, bg), widened(mask, 0)
        else:
            rgb, m = body.copy(), bmask.copy()
            layers = [forearm(rgb.size, sh(turn(ELBOW, au, SHOULDER)), sh((cx + dx, cy + dy))),
                      rotated(lay_upper, au, sh(SHOULDER), sh(SHOULDER)),
                      rotated(facing(lay_shield, sh((cx, cy)), rx, ry) if face else lay_shield, tilt, sh((cx, cy)),
                              sh((cx + dx, cy + dy)))]
            if face:
                layers[-1].getchannel("A").point(lambda v: 255 if v > 128 else 0).save(
                    os.path.join(out, f"{name}_piece.png"))
            new = Image.new("L", rgb.size, 0)
            for lay in layers:
                al = lay.getchannel("A").point(lambda v: 255 if v > 128 else 0)
                rgb.paste(lay.convert("RGB"), (0, 0), al)
                m.paste(255, (0, 0), al)
                new.paste(255, (0, 0), al)
            zone = Image.composite(Image.new("L", rgb.size, 255), new, widened(arm, 0))
            zone.filter(ImageFilter.MaxFilter(2 * GROW + 1)).save(os.path.join(out, f"{name}_zone.png"))
        rgb.save(os.path.join(out, f"{name}.png"))
        m.save(os.path.join(out, f"{name}_masque.png"))
        meta.append(dict(nom=name, duree=ms))
        print(name, m.getbbox())
    with open(os.path.join(out, "poses.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=1)


if __name__ == "__main__":
    main()
