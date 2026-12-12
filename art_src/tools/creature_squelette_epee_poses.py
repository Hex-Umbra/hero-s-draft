"""L'essai d'animation de l'Epee du Squelette (12/12/2026) : les poses cles, montees par le code depuis la
figure retenue. Le Squelette leve son epee au-dessus de son crane, puis l'abat devant lui.

    python creature_squelette_epee_poses.py <sortie/> [--figure <figure.png>] [--masque <masque.png>]

La figure et le masque sont ceux du Squelette livre par defaut ; ils sont lus, jamais modifies. Chaque pose
ecrit <nom>.png, <nom>_masque.png, et, quand le bras quitte sa place, <nom>_zone.png : le bras et l'epee, la
ou ils etaient et la ou ils sont, elargis de GROW pixels, la zone que Z-Image repeint
(creature_anim_hybride.py). poses.json donne l'ordre et la duree ; bras_masque.png, le bras et l'epee au repos.

Le bras droit (a gauche de l'image) est decoupe en trois pieces rigides : le haut du bras et le coude, qui
tournent autour de l'epaule ; l'avant-bras, autour du coude ; la main et l'epee. Pour l'elan, la main et l'epee
suivent l'avant-bras, autour du poignet. Pour le coup, elles tournent autour de la main, posee au bout de
l'avant-bras : le bras est tendu vers le bas, l'epee pointe devant lui, un peu sous l'horizontale, le pommeau
derriere le poignet (les croquis du proprietaire, 12/12/2026). Cette pose deborde de la figure : son canevas est
elargi.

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

# Le bras droit et son epee, dans la figure (1024 x 1536).
LOWER_X, LOWER_Y = 352, 870   # a gauche et au-dessus : l'avant-bras, la main et l'epee
UPPER = [(376, 520), (400, 520), (402, 560), (420, 600), (422, 640), (414, 650), (414, 745), (352, 745),
         (352, 640), (385, 615), (388, 560), (376, 545)]  # le haut du bras et le coude
SHOULDER = (392, 545)
ELBOW = (384, 696)
WRIST = (288, 697)            # a gauche : la main et l'epee
GUARD_Y = 650                 # au-dessus, a gauche du coude : la garde, qui depasse le poignet
HAND = (228, 688)             # le milieu de la main, sur la poignee
GRIP = 40                     # du poignet au milieu de la main, le long de l'avant-bras

POSES = [
    # nom, rotation du haut du bras, de l'avant-bras, de la main et de l'epee (degres, sens horaire), le pivot de
    # la main et de l'epee (le poignet ou la main), l'elargissement du canevas de chaque cote, duree (ms)
    ("f0_repos", 0, 0, 0, WRIST, 0, 220),
    ("f1_elan", 120, 70, 70, WRIST, 0, 380),
    # le bras tendu vers le bas ; l'epee part de la main, plus couchee que l'avant-bras : le pommeau en sort
    ("f2_coup", 17, -45, -106, HAND, 352, 300),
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


def widened(im, side, fill):
    """L'image sur un canevas elargi de side pixels de chaque cote."""
    out = Image.new(im.mode, (im.width + 2 * side, im.height), fill)
    out.paste(im, (side, 0))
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

    lower = Image.new("L", (W, H), 0)
    ImageDraw.Draw(lower).rectangle((0, 0, LOWER_X - 1, LOWER_Y), fill=255)
    lower = Image.composite(lower, none, mask)
    upper = Image.new("L", (W, H), 0)
    ImageDraw.Draw(upper).polygon(UPPER, fill=255)
    upper = Image.composite(Image.composite(upper, none, mask), none, lower.point(lambda v: 255 - v))
    arm = Image.composite(Image.new("L", (W, H), 255), upper, lower)
    arm.save(os.path.join(out, "bras_masque.png"))

    # Le corps sans le bras : le bras ne cachait que du fond.
    body = Image.composite(Image.new("RGB", (W, H), bg), fig, arm.filter(ImageFilter.MaxFilter(5)))
    bmask = Image.composite(none, mask, arm)
    hand = lower.copy()
    ImageDraw.Draw(hand).rectangle((WRIST[0], GUARD_Y, W, H), fill=0)
    fore = Image.composite(none, lower, hand)
    lay_hand, lay_fore, lay_upper = piece(fig, hand), piece(fig, fore), piece(fig, upper)

    meta = []
    for name, au, af, ah, pivot, side, ms in POSES:
        if au == 0 and af == 0 and ah == 0:
            rgb, m = fig.copy(), mask.copy()
        else:
            sh = lambda q: (q[0] + side, q[1])
            rgb, m = widened(body, side, bg), widened(bmask, side, 0)
            e2 = turn(ELBOW, au, SHOULDER)
            w2 = turn(WRIST, af, ELBOW)
            w2 = (w2[0] + e2[0] - ELBOW[0], w2[1] + e2[1] - ELBOW[1])
            if pivot is HAND:  # la main au bout de l'avant-bras, dans son axe
                reach = math.hypot(w2[0] - e2[0], w2[1] - e2[1])
                w2 = (w2[0] + GRIP * (w2[0] - e2[0]) / reach, w2[1] + GRIP * (w2[1] - e2[1]) / reach)
            layers = [rotated(widened(lay_upper, side, (0, 0, 0, 0)), au, sh(SHOULDER), sh(SHOULDER)),
                      rotated(widened(lay_fore, side, (0, 0, 0, 0)), af, sh(ELBOW), sh(e2)),
                      rotated(widened(lay_hand, side, (0, 0, 0, 0)), ah, sh(pivot), sh(w2))]
            if pivot is HAND:  # l'avant-bras passe devant la poignee : il reste entier, le pommeau depasse
                layers = [layers[0], layers[2], layers[1]]
            new = Image.new("L", rgb.size, 0)
            for lay in layers:
                al = lay.getchannel("A").point(lambda v: 255 if v > 128 else 0)
                rgb.paste(lay.convert("RGB"), (0, 0), al)
                m.paste(255, (0, 0), al)
                new.paste(255, (0, 0), al)
            zone = Image.composite(Image.new("L", rgb.size, 255), new, widened(arm, side, 0))
            zone.filter(ImageFilter.MaxFilter(2 * GROW + 1)).save(os.path.join(out, f"{name}_zone.png"))
        rgb.save(os.path.join(out, f"{name}.png"))
        m.save(os.path.join(out, f"{name}_masque.png"))
        meta.append(dict(nom=name, duree=ms))
        print(name, m.getbbox())
    with open(os.path.join(out, "poses.json"), "w", encoding="utf-8") as f:
        json.dump(meta, f, indent=1)


if __name__ == "__main__":
    main()
