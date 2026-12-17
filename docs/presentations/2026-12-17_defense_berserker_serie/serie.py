"""La Defense du Berserker : les cinq lieux du Nord de sa Frappe, recomposes autour du casque.

    python serie.py

Le casque (../2026-12-17_casque_berserker/) cache le centre et ses cornes tiennent le haut : les sujets vont dans les
deux coins du bas. La lumiere de l'arme (les rayons et le halo) est reservee a la legendaire.
"""
import importlib.util
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FRAPPE = os.path.join(HERE, "..", "2026-12-17_frappe_berserker_serie")
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_casque_berserker"))

import casque as K  # noqa: E402

spec = importlib.util.spec_from_file_location("frappe_berserker", os.path.join(FRAPPE, "serie.py"))
S = importlib.util.module_from_spec(spec)
spec.loader.exec_module(S)

M, F, Toile, dist = S.M, S.F, S.Toile, S.dist


def neige(n):
    t = Toile(n)
    return t.texte(["ssssssssss", "ssssssssss", "ssssssssss", "snssssssns", "nmmssssnmm", "mmmhhhhmmm", "wwwwwwwwww", "vvwwwwwwvv"],
                   dict(s=(150, 190, 216), n=(240, 246, 250), m=(112, 144, 182), h=(128, 162, 196), w=(226, 236, 244), v=(184, 206, 228)))


def pinede(n):
    t = Toile(n)
    t.degrade([(118, 150, 168), (138, 168, 182), (162, 188, 196), (186, 208, 212)], lambda u, v: v / 0.85)
    for x, l, c in ((5, 1, (104, 134, 150)), (9, 2, (104, 134, 150)), (14, 1, (104, 134, 150)), (0, 1, (48, 70, 84)), (19, 1, (48, 70, 84))):
        t.d.rectangle([x, 0, x + l - 1, 12], fill=c)
    t.d.rectangle([0, 13, 19, 15], fill=(226, 236, 240))
    t.d.line([(0, 15), (19, 15)], fill=(186, 206, 218))
    sapin = ["..v..", "..v..", ".vvV.", ".vvV.", "vvvVV", "vvVVV", "..b.."]
    for x0 in (-1, 16):
        F.sprite(t, x0, 8, sapin, dict(v=(58, 104, 98), V=(40, 78, 80), b=(74, 52, 46)))
    return t.im


def fjord(n):
    t = Toile(n)
    t.degrade([(70, 50, 104), (112, 62, 112), (166, 80, 104), (218, 112, 88), (246, 156, 88)], lambda u, v: v / 0.7)
    t.disque(1.11, 0.66, 0.15, (255, 214, 130))
    t.poly([(0.2, 0.72), (0.36, 0.56), (0.5, 0.44), (0.7, 0.42), (0.84, 0.54), (0.95, 0.72)], (72, 48, 92))
    t.rect(0, 0.72, 1.25, 1, (88, 78, 142))
    t.rect(0, 0.72, 1.25, 0.75, (206, 112, 104))
    for x0, x1, y, c in ((33, 38, 24, 1), (34, 37, 26, 1), (32, 39, 28, 1), (35, 36, 30, 1), (1, 8, 27, 0), (10, 14, 29, 0), (3, 7, 30, 0), (27, 30, 30, 0)):
        t.d.line([(x0, y), (x1, y)], fill=((122, 108, 170), (255, 186, 116))[c])
    F.sprite(t, 0, 16, [
        ".rwrwrwr..",
        ".rwrwrwr..",
        ".rwrwrwr..",
        ".rwrwrwr..",
        "j...m....j",
        "hh..m...hh",
        "hhjrjrjrhh",
        ".hhhhhhhh.",
        "..kkkkkk..",
    ], dict(m=(58, 36, 40), r=(186, 44, 48), w=(240, 222, 196), k=(38, 22, 34), j=(232, 172, 74), h=(122, 74, 52)))
    return t.im


def salle(n):
    gauche, droite = dist(0.12, 0.95, 0.62), dist(1.13, 0.95, 0.62)
    t = S.mur(n, lambda u, v: min(gauche(u, v), droite(u, v)))
    S.rondache(t, 0.15, 0.60)
    S.rondache(t, 1.10, 0.60)
    S.feu(t, [(1, 6), (4, 10), (8, 14), (12, 11), (16, 7), (20, 4), (59, 4), (63, 7), (67, 11), (71, 14), (75, 10), (78, 6)])
    S.pierres(t, [x for x in range(-2, 80, 6)])
    S.etincelles(t, ((2, 27, "o"), (21, 46, "j"), (19, 30, "o"), (60, 45, "o"), (78, 29, "j"), (58, 30, "o"), (40, 8, "o")))
    return t.im


def panache(t, cu, v0, sens):
    """La fumee, puis la gerbe de lave, au-dessus d'un cratere ; sens : le cote ou le vent les pousse."""
    fumee = ((0.0, 0.05, 0.045), (0.02, 0.10, 0.055), (-0.02, 0.15, 0.06), (0.05, 0.19, 0.06), (0.09, 0.235, 0.05))
    for c, k, dy in (((58, 28, 58), 1.0, 0), ((98, 42, 72), 0.72, 0.012)):
        for du, h, r in fumee:
            t.disque(cu + du * sens, v0 - h - dy, r * k, c)
    lave = ((0.0, 0.0, 0.034), (0.004, 0.035, 0.028), (-0.008, 0.066, 0.026), (0.012, 0.096, 0.02), (0.004, 0.122, 0.013), (-0.04, 0.055, 0.012), (0.045, 0.06, 0.012))
    for c, k in (((206, 52, 34), 1.0), ((255, 140, 48), 0.66), ((255, 232, 140), 0.34)):
        for du, h, r in lave:
            t.disque(cu + du * sens, v0 - h, r * k, c)
    for du, h in ((-0.07, 0.03), (0.075, 0.035), (-0.055, 0.095), (0.06, 0.1)):  # des gouttes
        t.d.point((round((cu + du) * t.n), round((v0 - h) * t.n)), fill=(255, 170, 70))


def volcan(n):
    t = S.orage(n, 0.40, 0.335, 0)  # un halo plus petit, qui se voit entre les cornes
    for cu, v0, sens in ((0.12, 0.83, -1), (1.12, 0.77, 1)):
        panache(t, cu, v0, sens)
        S.cratere(t, cu, v0, (), ((0.0, 0.06, 34), (-0.05, -0.62, 30), (0.05, 0.62, 34)))
        for c, r in (((255, 140, 48), 0.026), ((255, 232, 140), 0.014)):  # la gerbe sort du cratere
            t.disque(cu, v0, r, c)
    S.cendres(t)
    return t.im


SERIE = [(8, "commune", neige, "la montagne enneigée"), (16, "peu_commune", pinede, "la pinède dans la brume"), (32, "rare", fjord, "le fjord et le drakkar"),
         (64, "epique", salle, "la grande salle et son foyer"), (96, "legendaire", volcan, "les volcans et la lumière de l'arme")]


def planche(images, classe="berserker", nom_classe="Berserker", serie=SERIE, frappe=FRAPPE):
    im, d = M.planche(2500, 1180, f"Les deux cartes de base du {nom_classe}", "La Frappe validée, puis la Défense dans les mêmes lieux. À droite de chaque carte, sa taille réelle au repos, en 1080p.")
    for r, (cle, arts) in enumerate(((f"strike_{classe}", None), (f"defend_{classe}", images))):
        for i, (_, nom, _, lieu) in enumerate(serie):
            art = arts[i] if arts else Image.open(os.path.join(frappe, f"frappe_{classe}_{nom}.png"))
            c = M.carte(cle, i, image=art.convert("RGB"))
            for e, dx, dy in ((1.9, 0, 130), (0.95, 300, 325)):
                s = M.a_l_echelle(c, e)
                im.paste(s, (40 + i * 485 + dx, dy + r * 450), s)
            if r:
                M.leg(d, 188 + i * 485, 1040, M.NOMS[i], True)
                M.leg(d, 188 + i * 485, 1075, lieu, c=(200, 200, 212), taille=20)
    return im


if __name__ == "__main__":
    images = S.fichiers("defense_berserker", HERE, [(n, nom, [("Décor", lieu(n).convert("RGBA"))] + K.calques(n)) for n, nom, lieu, _ in SERIE])
    planche(images).save(os.path.join(HERE, "planche.png"))
