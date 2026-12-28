"""Les films valides du Premier Heros, captures en couches transparentes, sans en changer le dessin.

Chaque film compose l'ecran par les memes portes : dg.load (le decor), ph.invoque (les invoques), arc.hero (le heros), puis
copy() et paste() pour la secousse. Ce module remplace ces portes, le temps d'une image :

- le decor devient une toile transparente ;
- au passage du heros, ce qui est deja peint devient la couche « back », la suite va a la couche « front » ;
- la secousse, l'encre du decor et le voile sombre sont notes, pas appliques : c'est le jeu qui les joue ;
- la bulle du dernier dialogue et le coup du heros sur le cocon disparaissent : ils sont au jeu.

`calme` capture la meme image sans ses eclats de lumiere, pour le reglage des flashs (M152). `recomposer` refait l'ecran comme
le jeu le fera, et `ecart` le compare au film. Usage : creature_premier_heros_scenes.py.
"""
from PIL import Image, ImageChops

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_fils as fl
import creature_premier_heros_fin as fi
import creature_premier_heros_reveil as rv
import creature_premier_heros_sort as so
import decor_gabarit as dg

ECRAN = (1920, 1080)
SEUIL = 78                                           # la luminance qui separe les deux tons
# les trois images d'encre : le ton des pixels clairs, celui des sombres, et le premier gris clair
ENCRES = dict(impact=(at.ENCRE, (58, 48, 96), SEUIL), eye=(at.ENCRE, (58, 48, 96), SEUIL), flash=((255, 255, 255), at.ENCRE, SEUIL + 1))
VRAI = dict(load=dg.load, hero=arc.hero, invoque=ph.invoque, geante=at.geante, regard=so.regard, eclair=at.eclair, dessus=at.dessus,
            gloire=rv.gloire, eclat=fl.eclat, choc=bo.choc, ailes=bo.ailes, bulle=fi.bulle, coup=bo.coup)


def vide():
    return Image.new("RGBA", ECRAN, (0, 0, 0, 0))


class Toile(Image.Image):
    """L'ecran transparent, qui note ce que le jeu fera lui-meme."""

    def __init__(self, notes=None):
        super().__init__()
        v = vide()
        self.im, self._mode, self._size = v.im, v.mode, v.size
        self.notes = {} if notes is None else notes
        self.back = None

    def convert(self, *_, **__):
        return self

    def copy(self):                                  # la copie que le film va secouer : ce qui s'y dessine ensuite reste fixe
        return Fixe(self)

    def plat(self):
        return Image.frombytes("RGBA", self.size, self.tobytes())

    def poser(self, im):
        """Remplace tout le contenu."""
        Image.Image.paste(self, im, (0, 0))

    def figer(self):
        self.back = self.plat()
        self.poser(vide())


class Fixe(Toile):
    def __init__(self, source):
        super().__init__(source.notes)
        self.source = source

    def paste(self, im, box=None, mask=None):
        if im is self.source:
            if tuple(box) != (0, 0):
                self.notes["shake"] = tuple(box)
            return
        super().paste(im, box, mask)


def deux_tons(im, nom):
    clair, sombre, seuil = ENCRES[nom]
    r = Image.new("RGBA", im.size, clair + (255,))
    r.paste(sombre + (255,), (0, 0), im.convert("RGB").convert("L").point(lambda v: 255 if v < seuil else 0))
    return r


def encrer(im, nom):
    """Les pixels pleins passent a deux tons ; les demi-transparents, des ombres au sol, ne se lisent plus sur un decor encre."""
    r = Image.new("RGBA", im.size, (0, 0, 0, 0))
    r.paste(deux_tons(im, nom), (0, 0), im.getchannel("A").point(lambda a: 255 if a > 250 else 0))
    return r


def encre(c, nom):
    c.notes["ink"] = nom, c.back is not None         # vrai si le heros et les invoques, deja peints, y passent aussi
    if c.back is not None:
        c.back = encrer(c.back, nom)
    c.poser(encrer(c.plat(), nom))


def sans_fond(vraie, nom):
    """L'image d'impact, dessinee sur un ecran vierge et sans son fond : il ne reste que l'etoile, ou l'oeil."""
    def faire(c, *a):
        encre(c, nom)
        seule = vide()
        at.dessus = lambda _, dessin: VRAI["dessus"](seule, dessin)
        try:
            vraie(Image.new("RGBA", ECRAN, (0, 0, 0, 255)), *a)
        finally:
            at.dessus = VRAI["dessus"]
        c.alpha_composite(seule)
    return faire


def gloire(rayons):
    def faire(c, x, y, force, tour):
        a = c.notes["dim"] = round(105 * force)
        deja = c.plat()                              # ce qui etait deja peint s'assombrit avec le decor
        teinte = Image.blend(deja.convert("RGB"), Image.new("RGB", ECRAN, at.ENCRE), a / 255).convert("RGBA")
        teinte.putalpha(deja.getchannel("A"))
        c.poser(teinte)
        seule = vide()
        at.dessus = lambda _, dessin: VRAI["dessus"](seule, dessin) if rayons or dessin.__name__ != "rayons" else None
        try:
            VRAI["gloire"](vide(), x, y, force, tour)
        finally:
            at.dessus = VRAI["dessus"]
        c.alpha_composite(seule)
    return faire


class SansEtoile:
    """Un pinceau qui saute l'etoile blanche du choc, son seul polygone a seize pointes."""

    def __init__(self, d):
        self.d = d

    def __getattr__(self, nom):
        return getattr(self.d, nom)

    def polygon(self, points, **k):
        if len(points) != 16:
            self.d.polygon(points, **k)


def choc_calme(c, *a):
    at.dessus = lambda t, dessin: VRAI["dessus"](t, lambda d: dessin(SansEtoile(d)))
    try:
        VRAI["choc"](c, *a)
    finally:
        at.dessus = VRAI["dessus"]


def ailes_calmes(pose, k, temps, souffle=0.0, eclat=0.0):
    return VRAI["ailes"](pose, k, temps, souffle, eclat if eclat <= .05 else 0)      # le cocon qui se dresse blanchit a peine : il le garde


def rien(*_):
    """Une porte fermee."""


def poser_portes(capture, calme=False):
    """Les portes de la capture, ou celles des films. La bulle et le coup du heros sont fermes dans les deux cas."""
    dg.load = (lambda p: Toile() if p == ph.DECOR else VRAI["load"](p)) if capture else VRAI["load"]
    arc.hero = (lambda c, _: c.figer()) if capture else VRAI["hero"]
    ph.invoque = rien if capture else VRAI["invoque"]
    at.geante = sans_fond(VRAI["geante"], "impact") if capture else VRAI["geante"]
    so.regard = rien if calme else sans_fond(VRAI["regard"], "eye") if capture else VRAI["regard"]
    at.eclair = rien if calme else (lambda c: encre(c, "flash")) if capture else VRAI["eclair"]
    rv.gloire = gloire(not calme) if capture else VRAI["gloire"]
    fl.eclat = rien if calme else VRAI["eclat"]
    bo.choc = choc_calme if calme else VRAI["choc"]
    bo.ailes = ailes_calmes if calme else VRAI["ailes"]
    fi.bulle = bo.coup = rien


def capturer(vue, plan, calme=False):
    """Les couches « back » et « front » d'une image, et ses notes : shake, ink, dim."""
    poser_portes(True, calme)
    try:
        r = vue(plan)
    finally:
        poser_portes(False)
    c = r.source if isinstance(r, Fixe) else r
    front = c.plat()
    if isinstance(r, Fixe) and r.getbbox():          # dessine apres la secousse : decale d'avance a l'envers
        dx, dy = c.notes.get("shake", (0, 0))
        fixe = vide()
        fixe.paste(r.plat(), (-dx, -dy))
        front.alpha_composite(fixe)
    return c.back, front, c.notes


def filmer(vue, plan):
    """L'image du film, sans la bulle ni le coup du heros."""
    poser_portes(False)
    return vue(plan)


def recomposer(back, front, notes, avec_invoques):
    """L'ecran que fera le jeu : son decor, le voile, les couches, ses personnages, puis la secousse."""
    c = VRAI["load"](ph.DECOR).convert("RGBA")
    encre_, tous = notes.get("ink", (None, False))
    if encre_:
        c = deux_tons(c, encre_)
    if "dim" in notes:
        c.alpha_composite(Image.new("RGBA", ECRAN, at.ENCRE + (notes["dim"],)))
    c.alpha_composite(back)
    gens = vide()
    if avec_invoques:
        VRAI["invoque"](gens, "gobelin", 1)
        VRAI["invoque"](gens, "squelette", 3)
    VRAI["hero"](gens, ph.HEROS)
    c.alpha_composite(encrer(gens, encre_) if tous else gens)
    c.alpha_composite(front)
    t = c.copy()
    t.paste(c, notes.get("shake", (0, 0)))
    return t.convert("RGB")


def ecart(a, b):
    """L'ecart maximal entre deux ecrans et le nombre de pixels qui s'ecartent de plus d'un niveau."""
    r, v, bl = ImageChops.difference(a.convert("RGB"), b.convert("RGB")).split()
    h = ImageChops.lighter(ImageChops.lighter(r, v), bl).histogram()
    return max(k for k in range(256) if h[k]), sum(h[2:])
