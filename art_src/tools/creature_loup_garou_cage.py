"""La cage de la Bête en cage, dessinée par le code à la taille du jeu.

Trois états (fermée, porte ouverte, brisée), chacun en deux calques :
l'arrière, derrière la créature, et l'avant, devant elle. Un pixel d'art
par pixel de 1080p, le sol à 12 pixels du bas du canevas, comme les
sprites de `creature_grille.py`.

    python creature_loup_garou_cage.py <dossier de sortie> [--largeur 300] [--hauteur 400]

Écrit `cage_<état>_arriere.png` et `cage_<état>_avant.png`, et
`apercu_<état>.png` avec le sprite de la phase posé dedans s'il est donné
par `--sprites homme=... debut=... moitie=... enorme=...`.
"""
import argparse
import math
import os
import random

from PIL import Image, ImageDraw

# Fer noir rouillé, une lumière en haut à gauche.
NOIR = (18, 16, 18)
FER_OMBRE = (34, 30, 32)
FER = (52, 46, 46)
FER_CLAIR = (84, 76, 72)
FER_ECLAT = (122, 112, 104)
ROUILLE_SOMBRE = (78, 42, 28)
ROUILLE = (112, 60, 34)
ROUILLE_CLAIRE = (146, 86, 48)
ARRIERE = (26, 23, 25)
ARRIERE_CLAIR = (44, 39, 40)
SOL = 12


class Toile:
    def __init__(self, l, h):
        self.im = Image.new('RGBA', (l, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def rect(self, x0, y0, x1, y1, c):
        if x1 >= x0 and y1 >= y0:
            self.d.rectangle((x0, y0, x1, y1), fill=c + (255,))

    def px(self, x, y, c):
        if 0 <= x < self.im.width and 0 <= y < self.im.height:
            self.im.putpixel((x, y), c + (255,))


def barre_v(t, x, y0, y1, ep, arriere=False):
    """Un barreau vertical : contour noir, flanc éclairé à gauche, ombre à droite."""
    if arriere:
        t.rect(x, y0, x + ep - 1, y1, ARRIERE)
        t.rect(x, y0, x, y1, ARRIERE_CLAIR)
        return
    t.rect(x - 1, y0, x + ep, y1, NOIR)
    t.rect(x, y0, x + ep - 1, y1, FER)
    t.rect(x, y0, x, y1, FER_CLAIR)
    if ep >= 4:
        t.rect(x + 1, y0, x + 1, y1, FER_ECLAT)
    t.rect(x + ep - 1, y0, x + ep - 1, y1, FER_OMBRE)


def poutre_h(t, x0, x1, y, ep, rivets=True):
    """Une traverse : arête claire en haut, ombre en bas, rivets."""
    t.rect(x0 - 1, y - 1, x1 + 1, y + ep, NOIR)
    t.rect(x0, y, x1, y + ep - 1, FER)
    t.rect(x0, y, x1, y, FER_ECLAT)
    t.rect(x0, y + 1, x1, y + 1, FER_CLAIR)
    t.rect(x0, y + ep - 1, x1, y + ep - 1, FER_OMBRE)
    if rivets and ep >= 8:
        cy = y + ep // 2
        for x in range(x0 + 6, x1 - 3, 16):
            t.rect(x - 1, cy - 1, x + 1, cy + 1, NOIR)
            t.px(x - 1, cy - 1, FER_ECLAT)
            t.px(x, cy - 1, FER_CLAIR)


def rouille(t, zone, graine, n=140):
    """Des taches de rouille posées sur le fer seul, en grappes."""
    r = random.Random(graine)
    x0, y0, x1, y1 = zone
    im = t.im
    for _ in range(n):
        cx, cy = r.randint(x0, x1), r.randint(y0, y1)
        for _ in range(r.randint(2, 7)):
            x, y = cx + r.randint(-2, 2), cy + r.randint(-3, 3)
            if 0 <= x < im.width and 0 <= y < im.height:
                p = im.getpixel((x, y))
                if p[3] and p[:3] in (FER, FER_CLAIR, FER_OMBRE):
                    t.px(x, y, r.choice((ROUILLE_SOMBRE, ROUILLE, ROUILLE, ROUILLE_CLAIRE)))


def cadenas(t, x, y, ouvert=False):
    """Le gros cadenas : un corps de fer, l'anse en arc au-dessus."""
    l, h = 22, 24
    if ouvert:
        # anse ouverte, décalée d'un côté
        for a in range(0, 181, 4):
            ax = int(x + l // 2 + 7 * math.cos(math.radians(a))) + 5
            ay = int(y - 12 - 9 * math.sin(math.radians(a)))
            t.rect(ax - 1, ay - 1, ax + 1, ay + 1, NOIR)
            t.px(ax, ay, FER_CLAIR)
    else:
        for a in range(0, 181, 4):
            ax = int(x + l // 2 + 7 * math.cos(math.radians(a)))
            ay = int(y - 9 * math.sin(math.radians(a)))
            t.rect(ax - 1, ay - 1, ax + 1, ay + 1, NOIR)
            t.px(ax, ay, FER_CLAIR)
    t.rect(x - 1, y - 1, x + l, y + h, NOIR)
    t.rect(x, y, x + l - 1, y + h - 1, FER)
    t.rect(x, y, x + l - 1, y + 1, FER_ECLAT)
    t.rect(x, y, x + 1, y + h - 1, FER_CLAIR)
    t.rect(x + l - 2, y, x + l - 1, y + h - 1, FER_OMBRE)
    t.rect(x, y + h - 2, x + l - 1, y + h - 1, FER_OMBRE)
    # la serrure
    t.rect(x + l // 2 - 2, y + 8, x + l // 2 + 1, y + 13, NOIR)
    t.rect(x + l // 2 - 1, y + 14, x + l // 2, y + 18, NOIR)
    for k in range(6):
        t.px(x + 3 + k * 3, y + h - 4, ROUILLE)


class Cage:
    def __init__(self, largeur, hauteur):
        self.L, self.H = largeur, hauteur
        self.W = largeur + 120          # place pour la porte ouverte et les débris
        self.Hc = max(hauteur, 464) + SOL   # la borne des boss (B292) : l'énorme tient dans le même canevas
        self.ox = 60                    # bord gauche de la façade
        self.bas = self.Hc - SOL - 1    # ligne de sol
        self.haut = self.bas - hauteur + 1
        self.prof = 18                  # retrait du cadre arrière (la profondeur)
        self.ep_poteau = 10
        self.ep_barre = 6
        self.porte = (self.ox + largeur // 2 - 56, self.ox + largeur // 2 + 56)

    def barreaux(self, x0, x1, n):
        pas = (x1 - x0) / (n + 1)
        return [int(x0 + pas * (i + 1)) for i in range(n)]

    def arriere(self, brisee=False):
        t = Toile(self.W, self.Hc)
        x0 = self.ox + self.prof
        x1 = self.ox + self.L - 1 - self.prof
        y0 = self.haut - 10             # vu d'un peu haut : le fond monte
        y1 = self.bas - self.prof
        # le plancher, vu d'un peu haut
        for y in range(y1, self.bas - 6):
            k = (y - y1) / max(1, self.bas - 6 - y1)
            xa = int(x0 - (x0 - self.ox) * k)
            xb = int(x1 + (self.ox + self.L - 1 - x1) * k)
            t.rect(xa, y, xb, y, FER_OMBRE if (y - y1) % 5 else NOIR)
        if brisee:
            hauts = random.Random(3)
            for x in self.barreaux(x0, x1, 8):
                yb = y0 + hauts.randint(40, 200)
                barre_v(t, x, yb, y1, 4, arriere=True)
            t.rect(x0, y1 - 3, x1, y1, ARRIERE)
            return t.im
        t.rect(x0, y0, x1, y0 + 6, ARRIERE)
        t.rect(x0, y0, x1, y0, ARRIERE_CLAIR)
        t.rect(x0, y1 - 6, x1, y1, ARRIERE)
        for x in [x0] + self.barreaux(x0, x1, 8) + [x1 - 6]:
            barre_v(t, x, y0, y1, 5 if x in (x0, x1 - 6) else 4, arriere=True)
        # le toit à barreaux, de la façade au fond
        for x in self.barreaux(self.ox, self.ox + self.L, 8):
            xb = x0 + (x - self.ox) * (x1 - x0) / self.L
            t.d.line((x + 2, self.haut, xb + 2, y0), fill=ARRIERE + (255,), width=3)
        return t.im

    def facade_cadre(self, t, porte_ouverte):
        L, ox, haut, bas = self.L, self.ox, self.haut, self.bas
        e = self.ep_poteau
        # les deux poteaux d'angle
        barre_v(t, ox, haut, bas, e)
        barre_v(t, ox + L - e, haut, bas, e)
        # les barreaux hors de la porte
        p0, p1 = self.porte
        for x in self.barreaux(ox + e, ox + L - e, 9):
            if p0 - 4 <= x <= p1 + 4:
                continue
            barre_v(t, x, haut + 12, bas - 14, self.ep_barre)
        # les montants de la porte
        barre_v(t, p0 - 8, haut + 12, bas - 14, 8)
        barre_v(t, p1 + 1, haut + 12, bas - 14, 8)
        # les traverses
        poutre_h(t, ox, ox + L - 1, haut, 13)
        poutre_h(t, ox, ox + L - 1, bas - 14, 15)
        mid = haut + int((bas - haut) * 0.52)
        poutre_h(t, ox + e, p0 - 9, mid, 7, rivets=False)
        poutre_h(t, p1 + 9, ox + L - e - 1, mid, 7, rivets=False)
        return mid

    def porte_fermee(self, t, mid):
        p0, p1 = self.porte
        haut, bas = self.haut, self.bas
        for x in self.barreaux(p0, p1, 3):
            barre_v(t, x - 3, haut + 20, bas - 22, self.ep_barre)
        poutre_h(t, p0, p1, haut + 16, 7, rivets=False)
        poutre_h(t, p0, p1, bas - 26, 7, rivets=False)
        poutre_h(t, p0, p1, mid, 7, rivets=False)
        # le moraillon et le cadenas, sur le montant droit
        t.rect(p1 - 10, mid - 3, p1 + 12, mid + 9, NOIR)
        t.rect(p1 - 9, mid - 2, p1 + 11, mid + 8, FER_CLAIR)
        cadenas(t, p1 - 10, mid + 14)

    def porte_ouverte(self, t, mid):
        """La porte rabattue vers nous sur la droite : un panneau vu de biais."""
        p0, p1 = self.porte
        haut, bas = self.haut + 16, self.bas - 22
        gond = p1 + 9                     # la porte tourne sur le montant droit
        prof = 54                         # sa largeur vue de biais
        def pt(u, v):                     # u de 0 (gond) à 1 (bord libre), v de 0 (haut) à 1 (bas)
            x = gond + u * prof
            y = haut + v * (bas - haut) + u * 10 * (2 * v - 1)   # le bord libre s'agrandit, plus proche
            return x, y
        for u in (0.0, 0.34, 0.67, 1.0):
            xa, ya = pt(u, 0)
            xb, yb = pt(u, 1)
            t.d.line((xa, ya, xb, yb), fill=NOIR + (255,), width=8)
            t.d.line((xa, ya, xb, yb), fill=FER + (255,), width=5)
            t.d.line((xa - 1, ya, xb - 1, yb), fill=FER_CLAIR + (255,), width=1)
        for v in (0.0, 0.52, 1.0):
            xa, ya = pt(0, v)
            xb, yb = pt(1, v)
            t.d.line((xa, ya, xb, yb), fill=NOIR + (255,), width=9)
            t.d.line((xa, ya, xb, yb), fill=FER + (255,), width=6)
            t.d.line((xa, ya - 2, xb, yb - 2), fill=FER_CLAIR + (255,), width=1)
        # le cadenas ouvert, pendu au moraillon du montant gauche
        t.rect(p0 - 16, mid - 3, p0 + 2, mid + 9, NOIR)
        t.rect(p0 - 15, mid - 2, p0 + 1, mid + 8, FER_CLAIR)
        cadenas(t, p0 - 18, mid + 26, ouvert=True)

    def avant(self, etat):
        t = Toile(self.W, self.Hc)
        if etat == 'brisee':
            self.facade_brisee(t)
        else:
            mid = self.facade_cadre(t, etat == 'ouverte')
            if etat == 'fermee':
                self.porte_fermee(t, mid)
            else:
                self.porte_ouverte(t, mid)
        rouille(t, (0, 0, self.W - 1, self.Hc - 1), {'fermee': 1, 'ouverte': 2, 'brisee': 3}[etat], 260)
        return t.im

    def facade_brisee(self, t):
        """Éventrée : des tronçons de barreaux tordus vers l'extérieur, la porte au sol, le cadenas en morceaux."""
        r = random.Random(11)
        L, ox, bas = self.L, self.ox, self.bas
        cx = ox + L // 2
        # la traverse basse, cassée en trois morceaux
        poutre_h(t, ox - 18, cx - 70, bas - 14, 15)
        poutre_h(t, cx - 52, cx + 40, bas - 12, 13)
        poutre_h(t, cx + 60, ox + L + 18, bas - 14, 15)
        # les tronçons de barreaux, couchés vers l'extérieur, plus loin du centre plus couchés
        for x in self.barreaux(ox - 18, ox + L + 18, 11):
            if abs(x - cx) < 46:
                continue
            cote = -1 if x < cx else 1
            long_ = r.randint(36, 130)
            ang = math.radians(cote * (18 + 50 * abs(x - cx) / (L / 2 + 18) + r.randint(-8, 8)))
            x2 = x + long_ * math.sin(ang)
            y2 = bas - 14 - long_ * math.cos(ang)
            t.d.line((x, bas - 14, x2, y2), fill=NOIR + (255,), width=9)
            t.d.line((x, bas - 14, x2, y2), fill=FER + (255,), width=6)
            t.d.line((x - 2, bas - 14, x2 - 2, y2), fill=FER_CLAIR + (255,), width=1)
            # le bout cassé, déchiqueté
            t.rect(int(x2) - 3, int(y2) - 2, int(x2) + 3, int(y2) + 1, NOIR)
            t.px(int(x2), int(y2) - 3, NOIR)
        # les poteaux d'angle, pliés vers l'extérieur
        for cote, x in ((-1, ox - 4), (1, ox + L + 4)):
            coude = (x + cote * 22, bas - 120)
            bout = (x + cote * 70, bas - 170)
            for a, b in (((x, bas - 14), coude), (coude, bout)):
                t.d.line(a + b, fill=NOIR + (255,), width=13)
                t.d.line(a + b, fill=FER + (255,), width=10)
                t.d.line((a[0] - 3, a[1], b[0] - 3, b[1]), fill=FER_CLAIR + (255,), width=2)
        # la porte arrachée, à plat au sol devant, vue de biais
        px0, py0 = cx - 96, bas + 4
        for i in range(4):
            xa = px0 + i * 22
            t.d.line((xa, py0 - 14, xa + 30, py0 + 2), fill=NOIR + (255,), width=7)
            t.d.line((xa, py0 - 14, xa + 30, py0 + 2), fill=FER + (255,), width=4)
        t.d.line((px0 - 4, py0 - 14, px0 + 70, py0 - 14), fill=NOIR + (255,), width=7)
        t.d.line((px0 - 4, py0 - 14, px0 + 70, py0 - 14), fill=FER_CLAIR + (255,), width=4)
        t.d.line((px0 + 26, py0 + 2, px0 + 100, py0 + 2), fill=NOIR + (255,), width=7)
        t.d.line((px0 + 26, py0 + 2, px0 + 100, py0 + 2), fill=FER + (255,), width=4)
        # le cadenas en morceaux : le corps fendu, l'anse à part
        cadenas(t, cx + 70, bas - 8)
        t.d.line((cx + 81, bas - 8, cx + 79, bas + 15), fill=NOIR + (255,), width=2)
        for a in range(0, 121, 6):
            ax = int(cx + 112 + 7 * math.cos(math.radians(a)))
            ay = int(bas + 4 - 7 * math.sin(math.radians(a)))
            t.rect(ax - 1, ay - 1, ax + 1, ay + 1, NOIR)
            t.px(ax, ay, FER_CLAIR)


def poser(fond, sprite, cage):
    """Le sprite posé au centre de la cage, pieds sur le même sol."""
    s = Image.open(sprite).convert('RGBA')
    x = cage.ox + cage.L // 2 - s.width // 2
    y = cage.Hc - s.height
    fond.alpha_composite(s, (max(0, x), max(0, y)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('sortie')
    ap.add_argument('--largeur', type=int, default=300)
    ap.add_argument('--hauteur', type=int, default=400)
    ap.add_argument('--sprites', nargs='*', default=[])
    a = ap.parse_args()
    os.makedirs(a.sortie, exist_ok=True)
    cage = Cage(a.largeur, a.hauteur)
    sprites = dict(s.split('=', 1) for s in a.sprites)
    pour = {'fermee': 'homme', 'ouverte': 'debut', 'brisee': 'moitie', 'brisee_enorme': 'enorme'}
    for etat in ('fermee', 'ouverte', 'brisee', 'brisee_enorme'):
        ar = cage.arriere(brisee=etat.startswith('brisee'))
        av = cage.avant(etat.split('_')[0])
        if etat in ('fermee', 'ouverte', 'brisee'):
            ar.save(os.path.join(a.sortie, f'cage_{etat}_arriere.png'))
            av.save(os.path.join(a.sortie, f'cage_{etat}_avant.png'))
        ap_ = ar.copy()
        if pour[etat] in sprites:
            # l'aperçu agrandit le canevas si le sprite est plus large
            s = Image.open(sprites[pour[etat]])
            if s.width > ap_.width:
                print(f'{etat} : le sprite ({s.width}) déborde la cage ({ap_.width})')
            poser(ap_, sprites[pour[etat]], cage)
        ap_.alpha_composite(av)
        ap_.save(os.path.join(a.sortie, f'apercu_{etat}.png'))
    print(f'cage {a.largeur} x {a.hauteur}, canevas {cage.W} x {cage.Hc}, sol à {SOL} pixels du bas')


if __name__ == '__main__':
    main()
