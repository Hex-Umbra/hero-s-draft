"""La cloche du Sonneur de glas, detachee de son sprite : le jeu la balance, le corps reste immobile.

    python creature_sonneur_cloche.py <sprite.png> <dossier> [--planche <planche.png>]

Lit le sprite.png que le jeu charge (export_jeu.py) et ecrit dans <dossier>, au meme cadre :
- sprite_swing.png : la cloche et sa chaine, decoupees au contour CONTOUR, avec les restes de leur bord ;
- sprite_still.png : le corps sans elle, la robe refaite sous le bord gauche de la cloche.
Superposees, les deux images rendent le sprite, a 7 pixels pres : le bord de la robe refaite. --planche ecrit le corps seul,
puis la cloche au repos et a deux angles, pour regarder la decoupe. CONTOUR et la robe sont releves sur le sprite du
20/12/2026 (528 x 465) : une pose ou un cadre qui change les redemande.
"""
import argparse
import os

from PIL import Image, ImageDraw

TAILLE = (528, 465)
# le contour de la cloche, releve sur la maquette des gestes : trois fois le sprite, origine en (190, 60)
CONTOUR = [(650, 245), (676, 245), (692, 300), (712, 370), (705, 440), (760, 448), (835, 500), (850, 560), (852, 640),
           (892, 740), (1010, 890), (1006, 918), (785, 962), (778, 1000), (745, 1024), (690, 1020), (668, 980),
           (500, 980), (426, 944), (432, 918), (486, 862), (508, 770), (508, 560), (536, 482), (618, 448), (616, 384),
           (636, 300)]
# les rangees de la robe que le bord gauche de la cloche cache, et les colonnes ou la chercher
HAUT, BAS, GAUCHE, DROITE = 352, 388, 300, 400
PLI = 12  # rangees reprises au-dessus, en aller et retour
PIVOT = (410, 141)  # le haut de la chaine, pour la planche seulement
ANGLES = (0, -14, 10)


def masque(sprite):
    """Le contour en masque dur, plus les pixels du corps detaches de lui : des restes du bord de la cloche."""
    w, h = sprite.size
    grand = Image.new("L", (w * 4, h * 4))
    ImageDraw.Draw(grand).polygon([((190 + x / 3) * 4, (60 + y / 3) * 4) for x, y in CONTOUR], fill=255)
    m = grand.resize(sprite.size, Image.BOX).point(lambda v: 255 if v > 127 else 0)
    mk, s = m.load(), sprite.load()
    corps = {(x, y) for y in range(h) for x in range(w) if s[x, y][3] and not mk[x, y]}
    vus, groupes = set(), []
    for depart in sorted(corps):
        if depart in vus:
            continue
        vus.add(depart)
        pile, groupe = [depart], []
        while pile:
            x, y = pile.pop()
            groupe.append((x, y))
            for q in ((x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
                if q in corps and q not in vus:
                    vus.add(q)
                    pile.append(q)
        groupes.append(groupe)
    for groupe in sorted(groupes, key=len, reverse=True)[1:]:
        for q in groupe:
            mk[q] = 255
    return m


def refaire_robe(corps):
    """Les plis et le bord de la robe, sous la cloche, continuent ceux du dessus, au meme biais."""
    a = corps.load()

    def bord(y):
        return max(x for x in range(250, DROITE) if a[x, y][3])

    haut = bord(HAUT)
    pente = (bord(BAS) - haut) / (BAS - HAUT)
    for y in range(HAUT + 1, BAS):
        d = (y - HAUT) % (2 * PLI)
        source = HAUT - (d if d < PLI else 2 * PLI - d)
        dx = round(haut + pente * (y - HAUT)) - bord(source)
        for x in range(GAUCHE, DROITE):
            if a[x, y][3] < 255 and x - dx <= bord(source) and a[x - dx, source][3]:
                a[x, y] = a[x - dx, source]


def main():
    ap = argparse.ArgumentParser(description="La cloche du Sonneur de glas, detachee de son sprite.")
    ap.add_argument("sprite")
    ap.add_argument("dossier")
    ap.add_argument("--planche")
    args = ap.parse_args()

    sprite = Image.open(args.sprite).convert("RGBA")
    if sprite.size != TAILLE:
        raise SystemExit(f"{args.sprite} : {sprite.size}, le contour est releve sur {TAILLE}")
    vide, m = Image.new("RGBA", sprite.size), masque(sprite)
    cloche, corps = Image.composite(sprite, vide, m), Image.composite(vide, sprite, m)
    refaire_robe(corps)

    repos = corps.copy()
    repos.alpha_composite(cloche)
    a, b = repos.load(), sprite.load()
    ecart = sum(a[x, y] != b[x, y] for y in range(sprite.height) for x in range(sprite.width))
    print(f"cloche {cloche.getbbox()}, ecart au repos : {ecart} pixels")
    cloche.save(os.path.join(args.dossier, "sprite_swing.png"), optimize=True)
    corps.save(os.path.join(args.dossier, "sprite_still.png"), optimize=True)

    if args.planche:
        w, h = sprite.size
        planche = Image.new("RGBA", (w * (1 + len(ANGLES)), h), (120, 70, 150, 255))
        planche.alpha_composite(corps, (0, 0))
        for i, angle in enumerate(ANGLES, 1):
            planche.alpha_composite(corps, (i * w, 0))
            planche.alpha_composite(cloche.rotate(angle, Image.NEAREST, center=PIVOT), (i * w, 0))
        planche.save(args.planche)


if __name__ == "__main__":
    main()
