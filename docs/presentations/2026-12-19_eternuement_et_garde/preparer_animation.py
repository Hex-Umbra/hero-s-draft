"""Prépare l'animation des héros du menu : pour chaque sprite, des cartes de poids (où et combien ça bouge).

Aucun pixel n'est redessiné. Chaque carte dit, pixel par pixel, à quel point il suit un mouvement ;
`anim.js` décale ensuite les pixels du sprite d'un nombre entier de cases.

    python preparer_animation.py        # écrit donnees.js (sprites et cartes, en base64)

Carte 1 : R = souffle, montée ; G = souffle, largeur (128 = immobile) ; B = balancement
Carte 2 : R = tissus ; G = lumière reçue ; B = flamme
"""
import base64
import functools
import io
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

import gestes_tetes
import page_mage

ICI = Path(__file__).parent
MARGE = gestes_tetes.MARGE  # cases ajoutées autour du sprite, pour qu'un mouvement ne soit jamais coupé


def clip(v, bas, haut):
    return min(max(v, bas), haut)


def ramp(v, a, b):
    """0 en a, 1 en b (a peut dépasser b), adouci."""
    t = clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def cloche(v, centre, demi):
    return clip(1 - abs(v - centre) / demi, 0, 1) ** .7


@functools.cache
def _masque(points, flou):
    im = Image.new('L', (280, 360), 0)
    ImageDraw.Draw(im).polygon([(x + MARGE, y + MARGE) for x, y in points], fill=255)
    return im.filter(ImageFilter.GaussianBlur(flou)).load()


def forme(X, Y, points, flou=1.5):
    """Un polygone plein, aux bords adoucis : une pièce qui bouge d'un bloc."""
    return _masque(tuple(points), flou)[X + MARGE, Y + MARGE] / 255


def mele(fond, masque, valeur):
    return fond * (1 - masque) + valeur * masque


def mage_assise(X, Y):
    buste = ramp(Y, 128, 82)
    # Le livre et les mains ; au-dessus de lui, la place de la feuille dressée.
    livre = max(ramp(X, 112, 96) * ramp(Y, 76, 82), ramp(X, 98, 94) * ramp(Y, 62, 66)) * ramp(Y, 123, 119)
    return dict(
        souffle=mele(buste, livre, .5),
        largeur=clip((X - 122) / 38, -.4, 1) * cloche(Y, 82, 46) * ramp(X, 96, 104),
        balance=ramp(Y, 78, 62),
        tissu=max(ramp(X, 118, 150) * ramp(Y, 22, 6),
                         ramp(X, 138, 172) * ramp(Y, 78, 112) * ramp(Y, 158, 138)),
        cote=ramp(X, 165, 70))


def paladin_adosse(X, Y):
    tronc, bras = ramp(Y, 116, 62), ramp(Y, 138, 58)
    return dict(
        souffle=mele(tronc, ramp(X, 68, 60), bras),
        largeur=clip((X - 82) / 28, -.6, 1) * cloche(Y, 68, 40) * ramp(X, 130, 116),
        balance=ramp(Y, 47, 39),
        tissu=ramp(X, 15, 4) * ramp(Y, 146, 152),
        cote=ramp(X, 10, 130))


def berserker_assis(X, Y):
    bras = ramp(abs(X - 122), 34, 46)
    souffle = mele(ramp(Y, 126, 98), bras, ramp(Y, 116, 84))
    souffle = souffle * (1 - ramp(X, 53, 47) * ramp(Y, 88, 94))
    tete = forme(X, Y, [(80, -6), (164, -6), (164, 28), (150, 32), (153, 62), (141, 92), (108, 92), (92, 62), (94, 32), (80, 28)])
    braies = forme(X, Y, [(104, 150), (143, 150), (143, 222), (104, 222)]) * ramp(Y, 150, 212)
    tresse = forme(X, Y, [(112, 88), (136, 88), (140, 124), (112, 124)]) * .4
    return dict(
        souffle=souffle,
        largeur=clip((X - 122) / 62, -1, 1) * cloche(Y, 76, 42),
        balance=tete * ramp(Y, 94, 64),
        tissu=max(braies, tresse),
        cote=1 - .6 * clip(math.hypot((X - 122) / 130, (Y - 190) / 190), 0, 1))


def mage_face(X, Y):
    livre = ramp(X, 108, 116) * ramp(Y, 112, 136)
    corps = mele(ramp(Y, 152, 100), livre, .5 * ramp(Y, 208, 192))
    libre = ramp(X, 46, 72)  # la main et le bâton restent plantés
    traine = ramp(X, 152, 200) * ramp(Y, 165, 240) * ramp(Y, 306, 284)
    jupe = forme(X, Y, [(82, 165), (112, 165), (112, 270), (82, 270)], 2.5) * ramp(Y, 165, 265) * .45
    gauche = ramp(X, 62, 50) * ramp(X, 40, 44) * cloche(Y, 245, 55) * .4
    return dict(
        souffle=corps * libre,
        largeur=clip((X - 100) / 45, -.8, 1) * cloche(Y, 88, 36) * libre,
        balance=(.55 * ramp(Y, 300, 90) + .45 * ramp(Y, 72, 56)) * libre,
        tissu=max(max(traine, jupe), gauche),
        flamme=ramp(X, 49, 46) * ramp(Y, 52, 10),
        cote=ramp(X, 175, 45))


def paladin_face(X, Y):
    ecu = forme(X, Y, [(140, 114), (183, 94), (211, 118), (209, 182), (173, 234), (141, 172)])
    epee = 48 + (Y - 140) * (110 - 48) / 190  # l'axe de la lame, plantée au sol
    corps = mele(ramp(Y, 134, 92), ramp(X, 92, 82), ramp(Y, 166, 88))
    tabard = forme(X, Y, [(91, 160), (127, 160), (127, 272), (91, 272)]) * ramp(Y, 160, 258) * ramp(X - epee, 12, 17)
    capes = max(ramp(X, 64, 46) * cloche(Y, 262, 46), ramp(X, 176, 192) * cloche(Y, 268, 40))
    return dict(
        souffle=mele(corps, ecu, .5),
        largeur=clip((X - 112) / 50, -1, 1) * cloche(Y, 74, 34) * (1 - ecu),
        balance=mele(.5 * ramp(Y, 200, 80) + .5 * ramp(Y, 62, 46), ecu, .3) * (1 - ramp(X, 92, 80) * ramp(Y, 100, 140)),
        tissu=max(tabard, capes * .7),
        cote=0)


def berserker_face(X, Y):
    bras = forme(X, Y, [(-6, 128), (60, 128), (62, 190), (118, 205), (112, 272), (50, 244), (36, 210), (-6, 180)])
    droit = ramp(X, 142, 150)
    corps = mele(ramp(Y, 146, 108), ramp(X, 66, 58), .5 + .5 * ramp(Y, 130, 92))
    corps = mele(corps, droit, ramp(Y, 150, 134)) * ramp(Y, 275, 262)
    rabat = forme(X, Y, [(104, 178), (150, 178), (150, 248), (104, 248)]) * ramp(Y, 178, 240) * (1 - bras) * .6
    tresse = forme(X, Y, [(114, 88), (134, 88), (134, 122), (114, 122)]) * .4
    return dict(
        souffle=mele(corps, bras, .5),
        largeur=clip((X - 105) / 50, -1, 1) * cloche(Y, 104, 26) * (1 - bras),
        balance=mele(ramp(Y, 250, 70), bras, .3),
        tissu=max(rabat, tresse),
        cote=0)


HEROS = dict(mage_assise=mage_assise, paladin_adosse=paladin_adosse, berserker_assis=berserker_assis,
             mage_face=mage_face, paladin_face=paladin_face, berserker_face=berserker_face)

# Les petites actions : la zone du sprite qui change (marge comprise), et les poses montrées dans la page.
GESTES = dict(mage_assise=((56, 74, 110, 124), ()),
              berserker_assis=((92, 0, 178, 114), ('a', 'c', 'e', 'jet', 'jet2', 'suit', 'ferme')),
              paladin_adosse=((64, 0, 122, 66), ('p1', 'p3', 'p5', 'sursaut', 'retour')))


def png64(im):
    tampon = io.BytesIO()
    im.save(tampon, 'PNG', optimize=True)
    return 'data:image/png;base64,' + base64.b64encode(tampon.getvalue()).decode()


def octet(v):
    return round(clip(v, 0, 1) * 255)


def detourer_flammes():
    """Les flammes sont peintes sur du noir : leur noir devient transparent, sans cadre sombre dans la scène."""
    for i in range(1, 6):
        chemin = ICI / 'img' / f'flamme_{i}.png'
        im = Image.open(chemin)
        if im.mode == 'RGBA':
            continue
        im = im.convert('RGB')
        sortie = Image.new('RGBA', im.size)
        sortie.putdata([(*(min(255, round(c * 255 / max(p))) for c in p), max(p)) if max(p) > 16 else (0, 0, 0, 0)
                        for p in im.getdata()])
        sortie.save(chemin, optimize=True)


def main():
    detourer_flammes()
    sortie = {}
    for nom, regle in HEROS.items():
        fig = Image.open(ICI / 'img' / f'{nom}.png').convert('RGBA')
        w, h = fig.width + 2 * MARGE, fig.height + 2 * MARGE
        src = Image.new('RGBA', (w, h))
        src.paste(fig, (MARGE, MARGE))
        pix = src.load()
        m1, m2 = Image.new('RGB', (w, h)), Image.new('RGB', (w, h))
        p1, p2 = m1.load(), m2.load()
        for y in range(h):
            for x in range(w):
                c = regle(x - MARGE, y - MARGE)
                r, g, b, _ = pix[x, y]
                if nom == 'mage_face':  # la lumière du bâton : les reflets violets
                    lumiere = clip((min(r, b) - g) / 60, 0, 1) * c['cote']
                else:  # le feu : les reflets chauds, et les surfaces claires tournées vers lui
                    lumiere = clip((r - b) / 190 + (r + g + b) / 1500, 0, 1) * c['cote']
                p1[x, y] = octet(c['souffle']), 128 + round(clip(c['largeur'], -1, 1) * 127), octet(c['balance'])
                p2[x, y] = octet(c['tissu']), octet(lumiere), octet(c.get('flamme', 0))
        sortie[nom] = dict(w=w, h=h, img=png64(src), m1=png64(m1), m2=png64(m2))
        if nom in GESTES:
            boite, retenues = GESTES[nom]
            if nom == 'mage_assise':
                images = {str(n): gestes_tetes.Toile(i).im for n, i in enumerate(page_mage.images(fig))}
            else:
                images = gestes_tetes.poses(nom, fig)
            sortie[nom]['gestes'] = dict(x=boite[0], y=boite[1], images={k: png64(i.crop(boite)) for k, i in images.items()})
            if retenues:  # la planche montrée dans la page
                vues = [src, *(images[k] for k in retenues)]
                larg, haut = boite[2] - boite[0], boite[3] - boite[1]
                bande = Image.new('RGBA', ((larg + 4) * len(vues), haut))
                for n, i in enumerate(vues):
                    bande.paste(i.crop(boite), ((larg + 4) * n, 0))
                bande.save(ICI / 'img' / f'poses_{nom}.png', optimize=True)
        print(nom, fig.size)
    (ICI / 'donnees.js').write_text(
        '// Écrit par preparer_animation.py : ne pas modifier à la main.\nwindow.HEROS = ' + json.dumps(sortie) + ';\n',
        encoding='utf-8')


if __name__ == '__main__':
    main()
