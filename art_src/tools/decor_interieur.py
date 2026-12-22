"""Le socle des decors d'interieur dessines par le code : des volumes simples, des feux, et leurs ombres.

Une salle fermee se dessine rayon par rayon, dans la camera du gabarit (decor_gabarit.py) : chaque pixel cherche la
surface qu'il voit, puis les feux qui l'atteignent. Une position est (X, Y, Z), en rayons de l'arc : X lateral, Y la
hauteur au-dessus du sol, Z la profondeur. Le heros fait 0,24 de haut ; l'oeil est a 0,67.

- Feu : une source ; elle faiblit avec la distance, et s'arrete net derriere un obstacle.
- Boite : un pave droit, tourne ou non autour de la verticale, casse ou non en biais (coffre, marche, pilier carre).
- appareil : la pierre des murs, en ecarts de clarte.

Le bruit vient de decor_matiere.py. decor_piliers.py est le premier decor a s'en servir.
"""
import math

from decor_matiere import W, bruit, cam, case

F = cam._f * cam.s                # la focale, en pixels du decor
OEIL = cam._fh / cam._f           # la hauteur de l'oeil
HORIZON = cam.horizon


def ecran(X, Y, Z):
    return W / 2 + F * X / Z, HORIZON + F * (OEIL - Y) / Z


def rayon(x, y):
    """La direction du rayon d'un pixel, pour une profondeur de 1."""
    return (x + 0.5 - W / 2) / F, (HORIZON - y - 0.5) / F


# ---------------------------------------------------------------- les volumes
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
