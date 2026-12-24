"""L'oeil anime du decor des Abysses : ses poses, tirees du decor lui-meme (decor_autre_cote.py).

    python decor_autre_cote_oeil.py <oeil.png> <oeil.json>

Une pose est un morceau opaque du decor, le cadre CADRE, a poser tel quel sur l'image fixe : l'oeil, son reflet, et les
steles qui passent devant y sont deja. Une planche d'une ligne de poses, et un .json : le cadre, et le nom de chaque pose.

- regard_<n> : l'iris se deplace de n pixels, de la gauche a la droite de l'arc ; regard_0 est l'image fixe.
- pupille_<p> : la fente, en pour cent de sa largeur ; ouvert_<p> : la paupiere, en pour cent de son ouverture.

Le .json porte aussi la boucle retenue, « il rode » : des paires [pose, duree en ms], a jouer sans fin. L'oeil fixe le
heros, regarde a gauche puis a droite, ouvre sa pupille et cligne, sans suivre le combat.
"""
import json
import sys

from PIL import Image, ImageChops

import decor_autre_cote as d

CADRE = (68, 6, 306, 118)
REGARDS = range(-32, 37, 4)
PUPILLES = (35, 65, 140, 190)
OUVERTS = (82, 60, 38, 18, 0)
PAS = 33                          # ms, d'une pose de regard a la suivante quand l'oeil tourne


def boucle():
    out, ou = [], 0

    def fixer(n, ms):                                # l'oeil part vite, et se pose
        nonlocal ou
        while ou != n:
            reste = n - ou
            ou += (1 if reste > 0 else -1) * (8 if abs(reste) > 16 else 4)
            out.append([f"regard_{ou}", PAS])
        out[-1:] = [[f"regard_{n}", ms]]

    def poser(*suite):
        out.extend([list(p) for p in suite])

    poser(("regard_0", 2400))
    fixer(-24, 1300)
    fixer(0, 400)
    fixer(28, 1700)
    fixer(0, 2200)
    poser(("pupille_140", 120), ("pupille_190", 1500), ("pupille_140", 140), ("regard_0", 1900))
    poser(*((f"ouvert_{o}", 90) for o in OUVERTS[:-1]), ("ouvert_0", 285), *((f"ouvert_{o}", 130) for o in OUVERTS[-2::-1]))
    poser(("regard_0", 2600))
    fixer(-12, 900)
    fixer(0, 600)
    return out


def poses():
    out = [(f"regard_{n}", dict(regard=n)) for n in REGARDS]
    out += [(f"pupille_{p}", dict(pupille=p / 100)) for p in PUPILLES]
    return out + [(f"ouvert_{p}", dict(ouvert=p / 100)) for p in OUVERTS]


def main():
    calques = d.scene()
    fixe = d.plat(calques)
    k = [n for n, _ in calques].index("Œil")
    dessous, dessus = d.plat(calques[:k]).convert("RGBA"), d.calque()
    for _, im in calques[k + 1:]:
        dessus.alpha_composite(im)
    x0, y0, x1, y1 = CADRE
    P = poses()
    planche = Image.new("RGB", ((x1 - x0) * len(P), y1 - y0))
    for i, (nom, reglage) in enumerate(P):
        d.COUVERT = d.calque()
        im = dessous.copy()
        im.alpha_composite(d.oeil(**reglage))
        im.alpha_composite(dessus)
        im = im.convert("RGB")
        ecart = ImageChops.difference(im, fixe).getbbox()
        if nom == "regard_0" and ecart:
            raise SystemExit(f"la pose de repos n'est pas l'image fixe : {ecart}")
        if ecart and not (x0 <= ecart[0] and y0 <= ecart[1] and ecart[2] <= x1 and ecart[3] <= y1):
            raise SystemExit(f"{nom} sort du cadre : {ecart}")
        planche.paste(im.crop(CADRE), ((x1 - x0) * i, 0))
    planche.save(sys.argv[1])
    with open(sys.argv[2], "w", encoding="utf-8") as f:
        json.dump(dict(cadre=CADRE, poses=[n for n, _ in P], boucle=boucle()), f)
    print(f"{sys.argv[1]} : {len(P)} poses de {x1 - x0} x {y1 - y0} ; une boucle de {sum(ms for _, ms in boucle()) / 1000:.1f} s")


if __name__ == "__main__":
    main()
