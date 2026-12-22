"""Le socle des decors d'interieur dessines par le code : des volumes simples, des feux, et leurs ombres.

Une salle fermee se dessine rayon par rayon, dans la camera du gabarit (decor_gabarit.py) : chaque pixel cherche la
surface qu'il voit, puis les feux qui l'atteignent. Une position est (X, Y, Z), en rayons de l'arc : X lateral, Y la
hauteur au-dessus du sol, Z la profondeur. Le heros fait 0,24 de haut ; l'oeil est a 0,67.

- Feu : une source ; elle faiblit avec la distance, et s'arrete net derriere un obstacle.
- Tour : un volume tourne (pilier, tonneau, vasque), une pile de troncons (rayon, bas, haut).
- Boite : un pave droit, tourne ou non autour de la verticale (coffre, marche, pilier carre).
- appareil, dalles : la pierre des murs et celle du sol, en ecarts de clarte.
- flamme : un feu, en langues aux bords nets.

Les rampes, le bruit et ton viennent de decor_matiere.py.
"""
import math
import random

from decor_matiere import H, W, bruit, calque, cam, case, put, ton

F = cam._f * cam.s                # la focale, en pixels du decor
OEIL = cam._fh / cam._f           # la hauteur de l'oeil
HORIZON = cam.horizon


def ecran(X, Y, Z):
    return W / 2 + F * X / Z, HORIZON + F * (OEIL - Y) / Z


def rayon(x, y):
    """La direction du rayon d'un pixel, pour une profondeur de 1."""
    return (x + 0.5 - W / 2) / F, (HORIZON - y - 0.5) / F


# ---------------------------------------------------------------- les volumes
class Tour:
    """Une pile de troncons (rayon, bas, haut) autour d'un axe vertical."""

    def __init__(self, X, Z, *troncons):
        self.X, self.Z, self.troncons = X, Z, troncons

    def cadre(self):
        r = max(t[0] for t in self.troncons)
        bas, haut = min(t[1] for t in self.troncons), max(t[2] for t in self.troncons)
        pts = [ecran(self.X + a * r, y, self.Z + b * r) for a in (-1, 1) for b in (-1, 1) for y in (bas, haut)]
        return min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)

    def touche(self, dx, dy):
        """(z, normale, u, v, numero du troncon) du premier point touche, u l'angle, v la hauteur dans le troncon."""
        mieux = None
        a = dx * dx + 1
        b = dx * self.X + self.Z
        for n, (r, bas, haut) in enumerate(self.troncons):
            c = self.X ** 2 + self.Z ** 2 - r * r
            q = b * b - a * c
            if q >= 0:
                z = (b - math.sqrt(q)) / a
                y = OEIL + dy * z
                if bas <= y <= haut and (mieux is None or z < mieux[0]):
                    nx, nz = (dx * z - self.X) / r, (z - self.Z) / r
                    mieux = z, (nx, 0.0, nz), math.atan2(nx, -nz), y - bas, n
            if haut < OEIL and dy < 0:
                z = (haut - OEIL) / dy
                if (dx * z - self.X) ** 2 + (z - self.Z) ** 2 <= r * r and (mieux is None or z < mieux[0]):
                    mieux = z, (0.0, 1.0, 0.0), dx * z - self.X, z - self.Z, -1 - n
        return mieux

    def coupe(self, P, L):
        """Le volume arrete-t-il le rayon qui va du point P au feu L ?"""
        vx, vz = L[0] - P[0], L[2] - P[2]
        n = vx * vx + vz * vz
        t = ((self.X - P[0]) * vx + (self.Z - P[2]) * vz) / n if n else 0
        if not 0.0 < t < 1.0:
            return False
        d2 = (P[0] + vx * t - self.X) ** 2 + (P[2] + vz * t - self.Z) ** 2
        y = P[1] + (L[1] - P[1]) * t
        return any(d2 < r * r and bas <= y <= haut for r, bas, haut in self.troncons)


class Boite:
    """Un pave : son centre (X, Z), ses demi-cotes, son bas et son haut, tourne de angle radians.
    cassure (nx, ny, d) : on n'en garde que nx * x + ny * y <= d, x le long du pave et y la hauteur."""

    def __init__(self, X, Z, demi_x, demi_z, bas, haut, angle=0.0, cassure=None):
        self.cassure = cassure
        self.X, self.Z, self.a, self.b, self.bas, self.haut = X, Z, demi_x, demi_z, bas, haut
        self.c, self.s = math.cos(angle), math.sin(angle)

    def local(self, x, z):
        x, z = x - self.X, z - self.Z
        return x * self.c + z * self.s, -x * self.s + z * self.c

    def cadre(self):
        pts = []
        for i in (-1, 1):
            for j in (-1, 1):
                x, z = self.X + i * self.a * self.c - j * self.b * self.s, self.Z + i * self.a * self.s + j * self.b * self.c
                pts += [ecran(x, y, z) for y in (self.bas, self.haut)]
        return min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)

    def _entre(self, O, D):
        t0, t1, axe = 0.0, 1e9, None
        ox, oz = self.local(O[0], O[2])
        ex, ez = D[0] * self.c + D[2] * self.s, -D[0] * self.s + D[2] * self.c
        for k, (o, d, bas, haut) in enumerate(((ox, ex, -self.a, self.a), (O[1], D[1], self.bas, self.haut), (oz, ez, -self.b, self.b))):
            if abs(d) < 1e-9:
                if not bas <= o <= haut:
                    return None
                continue
            p, q = (bas - o) / d, (haut - o) / d
            s = -1
            if p > q:
                p, q, s = q, p, 1
            if p > t0:
                t0, axe = p, (k, s)
            t1 = min(t1, q)
        if self.cassure:
            nx, ny, n = self.cassure
            reste, pente = n - nx * ox - ny * O[1], nx * ex + ny * D[1]
            if pente < 0 and reste / pente > t0:
                t0, axe = reste / pente, (3, 1)
            elif pente > 0:
                t1 = min(t1, reste / pente)
            elif not pente and reste < 0:
                return None
        return (t0, axe) if t0 < t1 and axe else None

    def touche(self, dx, dy):
        """(z, normale, u, v, face) ; face : 'cote', 'dessus', 'devant' ou 'cassure'."""
        e = self._entre((0.0, OEIL, 0.0), (dx, dy, 1.0))
        if not e:
            return None
        z, (k, s) = e
        lx, lz = self.local(dx * z, z)
        y = OEIL + dy * z
        if k == 3:
            nx, ny, _ = self.cassure
            return z, (nx * self.c, ny, nx * self.s), lz, y, "cassure"
        if k == 1:
            return z, (0.0, float(s), 0.0), lx, lz, "dessus"
        if k == 0:
            return z, (s * self.c, 0.0, s * self.s), lz, y, "cote"
        return z, (-s * self.s, 0.0, s * self.c), lx, y, "devant"

    def coupe(self, P, L):
        e = self._entre(P, (L[0] - P[0], L[1] - P[1], L[2] - P[2]))
        return e is not None and 0.001 < e[0] < 1.0


# ---------------------------------------------------------------- les feux
class Feu:
    def __init__(self, X, Y, Z, force, portee):
        self.P, self.force, self.portee = (X, Y, Z), force, portee

    def eclat(self, P, N, obstacles=(), doux=0.35):
        """Ce que le point P, de normale N, recoit du feu. doux : la part qui passe meme a contre-jour, sans quoi la
        lumiere rasante d'un feu bas laisserait le sol noir."""
        v = [a - b for a, b in zip(self.P, P)]
        d = math.sqrt(v[0] ** 2 + v[1] ** 2 + v[2] ** 2) or 1e-6
        face = (v[0] * N[0] + v[1] * N[1] + v[2] * N[2]) / d
        k = max(0.0, (face + doux) / (1 + doux))
        if not k or any(o.coupe(P, self.P) for o in obstacles):
            return 0.0
        return self.force * k / (1 + (d / self.portee) ** 2)


def recu(P, N, feux, obstacles=(), doux=0.35):
    return sum(f.eclat(P, N, obstacles, doux) for f in feux)


# ---------------------------------------------------------------- la pierre
def appareil(u, v, rang_h, larg, g, pu, pv, vieux=1.0):
    """L'ecart de clarte d'un mur de pierres de taille au point (u, v) ; pu et pv : les pixels par unite."""
    rang = math.floor(v / rang_h)
    lg = larg * (.72 + .56 * case(rang, g))
    pos = u / lg + case(rang, g + 7) * 3
    k = math.floor(pos)
    w = .15 * (case(k, rang + g) - .5) + .20 * (bruit(u * 5 + g, v * 5, 3) - .5) * vieux
    fh, fp = (v / rang_h) % 1, pos % 1
    if fh * rang_h * pv < 1 or min(fp, 1 - fp) * lg * pu < .55:
        return w - .13
    if (1 - fh) * rang_h * pv < 1.05 and case(k, rang + 40) > .35:
        return w + .08
    if case(k + 9, rang + g + 9) > .94:
        return w - .10
    return w


def dalles(X, Z, dl=.36, dz=.28, g=0):
    """L'ecart de clarte du dallage, en quinconce : un ton par dalle, des joints, des eclats et des fissures."""
    pas = cam.px(1, Z)
    rang = math.floor(Z / dz)
    pos = X / dl + .5 * (rang & 1) + .16 * (case(rang, 5 + g) - .5)
    k = math.floor(pos)
    w = .13 * (case(k, rang + g) - .5) + .13 * (bruit(X * 3 + g, Z * 2.4, 3) - .5)
    grain = bruit(X * 17, Z * 9, 2)
    w += -.045 if grain < .27 else .035 if grain > .76 else 0
    ey = cam.y(Z) - cam.y((rang + 1) * dz)
    ex = min(pos % 1, 1 - pos % 1) * dl * pas
    if ey < 1 or ex < .7:
        return w - (.13 if bruit(X * 2.1 + 30, Z * 2.1, 2) < .64 else .07)
    if ey < 2:
        w += .06
    if abs(bruit(X * 1.2 + 50 + g, Z * 1.1 + 7, 4) - .5) < .0042 * Z:
        w -= .11
    return w


# ---------------------------------------------------------------- peindre
def volume(im, objet, matiere, feux, obstacles=(), ambiance=.12, doux=.12):
    """Peint un volume. matiere(face, u, v, z) rend (rampe, ecart) ; None laisse un trou."""
    px = im.load()
    x0, y0, x1, y1 = objet.cadre()
    autres = [o for o in obstacles if o is not objet]
    for y in range(max(0, math.floor(y0)), min(H, math.ceil(y1) + 1)):
        for x in range(max(0, math.floor(x0)), min(W, math.ceil(x1) + 1)):
            dx, dy = rayon(x, y)
            t = objet.touche(dx, dy)
            if not t:
                continue
            z, N, u, v, face = t
            m = matiere(face, u, v, z)
            if m is None:
                continue
            P = (dx * z, OEIL + dy * z, z)
            L = recu(P, N, feux, autres, doux)
            put(px, x, y, ton(m[0], ambiance + m[1] * (.55 + min(1, L)) + L, x, y, .2))


def flamme(im, x, y, demi, haut, rampe, graine, langues=5):
    """Un feu dont le pied est en (x, y) : des langues qui ondulent, du bord sombre au coeur clair, sans point perdu."""
    px = im.load()
    r = random.Random(graine)
    L = []
    for k in range(langues):
        c = (k + .5) / langues * 2 - 1
        L.append((c * .72, r.uniform(.26, .42), (1 - .55 * abs(c)) * r.uniform(.72, 1.0), r.uniform(0, 6)))
    for yy in range(math.floor(y - haut), math.ceil(y) + 1):
        v = (y - yy) / haut
        for xx in range(math.floor(x - demi * 1.2), math.ceil(x + demi * 1.2) + 1):
            u = (xx + .5 - x) / demi
            m = 0.0
            for c, l, h, p in L:
                t = v / h
                if 0 <= t < 1:
                    axe = c * (1 - .35 * t) + .16 * t * math.sin(t * 5 + p)
                    m = max(m, 1 - abs(u - axe) / (l * (1 - t) ** .75 * (1.05 + .25 * math.sin(t * 9 + p)) + 1e-6))
            if m > 0:
                q = min(1, m * 1.15) * (1 - .55 * v)
                put(px, xx, yy, rampe[min(len(rampe) - 1, math.floor(q * len(rampe) * 1.15))])


__all__ = ["F", "OEIL", "HORIZON", "ecran", "rayon", "Tour", "Boite", "Feu", "recu", "appareil", "dalles", "volume", "flamme", "calque"]
