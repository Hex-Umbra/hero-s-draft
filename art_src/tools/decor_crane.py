"""Un crane de demon en volume, pour les decors dessines par le code : on le tourne, on l'incline, on l'enfonce.

Le crane est une somme de volumes fondus, creusee aux orbites, au nez et aux tempes ; chaque pixel y lance un rayon. Son
repere : x vers sa gauche, y vers le haut, z vers l'avant de la face ; une unite vaut environ sa demi-largeur. De la
machoire au sommet, la tete va de y = -1,55 a y = 0,97. decor_soleil_noir.py s'en sert.

    C = Crane(lacet, tangage, roulis)         # en radians : tourne vers la droite, renverse, penche
    C.point(p)                                # un point du crane, dans le repere de la vue
    C.touche(x, y)                            # ce qu'on voit en (x, y), y vers le haut : (z, normale, point du crane, creux)
"""
import math


def _ell(p, c, r):
    a, b, d = (p[0] - c[0]) / r[0], (p[1] - c[1]) / r[1], (p[2] - c[2]) / r[2]
    k = math.sqrt(a * a + b * b + d * d)
    if k < 1e-6:
        return -min(r)
    g = math.sqrt((a / r[0]) ** 2 + (b / r[1]) ** 2 + (d / r[2]) ** 2)
    return k * (k - 1) / g


def _cap(p, a, b, ra, rb):
    ab = [b[i] - a[i] for i in range(3)]
    ap = [p[i] - a[i] for i in range(3)]
    t = max(0, min(1, sum(u * v for u, v in zip(ap, ab)) / sum(u * u for u in ab)))
    return math.sqrt(sum((ap[i] - ab[i] * t) ** 2 for i in range(3))) - ra - (rb - ra) * t


def _fond(a, b, k):
    h = max(k - abs(a - b), 0) / k
    return min(a, b) - h * h * k * .25


def creux(q):
    """La distance aux cavites : orbites et nez. q : un point, ramene du cote x > 0."""
    o = _ell(q, (.345, -.10, .86), (.235, .185, .42))
    # l'arcade coupe l'orbite en biais : un oeil mauvais
    o = max(o, (q[1] - (-.02 + .42 * (q[0] - .20))) * .92)
    return min(o, _ell(q, (.075, -.52, 1.16), (.060, .15, .26)))


def distance(p):
    q = (abs(p[0]), p[1], p[2])
    d = _ell(q, (0, .26, -.30), (.76, .71, .98))
    d = _fond(d, _ell(q, (0, .16, .34), (.60, .44, .44)), .16)
    d = _fond(d, _ell(q, (.40, -.10, .40), (.26, .34, .34)), .10)                 # le bord de l'orbite
    d = _fond(d, _cap(q, (.33, -.40, .72), (.70, -.24, .36), .15, .13), .09)      # la pommette
    d = _fond(d, _cap(q, (.70, -.24, .36), (.72, -.12, -.25), .10, .07), .05)     # son arcade
    d = _fond(d, _ell(q, (0, -.55, .66), (.37, .50, .50)), .12)                   # le museau
    d = max(d, -_ell(q, (.86, .02, .16), (.20, .24, .30)))                        # la tempe
    d = _fond(d, _cap(q, (0, .04, .80), (0, -.34, 1.10), .11, .09), .07)          # l'arete du nez
    d = _fond(d, _cap(q, (.09, .00, .86), (.66, .27, .52), .105, .125), .045)     # l'arcade, froncee
    d = _fond(d, _cap(q, (0, .22, .80), (0, .92, .10), .035, .05), .10)           # une crete au milieu du front
    return max(d, -creux(q))


class Crane:
    def __init__(self, lacet, tangage, roulis):
        (a, b), (c, d), (e, f) = ((math.cos(t), math.sin(t)) for t in (lacet, tangage, roulis))
        # crane -> vue : tangage (autour de x), puis lacet (autour de y), puis roulis (autour de z)
        X = ((1, 0, 0), (0, c, d), (0, -d, c))
        Y = ((a, 0, b), (0, 1, 0), (-b, 0, a))
        Z = ((e, -f, 0), (f, e, 0), (0, 0, 1))
        mul = lambda M, N: tuple(tuple(sum(M[i][k] * N[k][j] for k in range(3)) for j in range(3)) for i in range(3))
        self.M = mul(Z, mul(Y, X))

    def point(self, p):
        return tuple(sum(self.M[i][j] * p[j] for j in range(3)) for i in range(3))

    def _inverse(self, v):
        return tuple(sum(self.M[i][j] * v[i] for i in range(3)) for j in range(3))

    def touche(self, x, y):
        z = 1.8
        o, k = self._inverse((x, y, 0)), self._inverse((0, 0, 1))
        for _ in range(70):
            p = tuple(o[i] + k[i] * z for i in range(3))
            d = distance(p)
            if d < .004:
                break
            z -= d * .9
            if z < -1.9:
                return None
        else:
            return None
        e = .012
        n = [distance(tuple(p[i] + e * (i == j) for i in range(3))) - distance(tuple(p[i] - e * (i == j) for i in range(3))) for j in range(3)]
        L = math.sqrt(sum(v * v for v in n)) or 1
        return z, self.point([v / L for v in n]), p, creux((abs(p[0]), p[1], p[2]))
