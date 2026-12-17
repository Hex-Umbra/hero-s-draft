"""Concentration : cinq lieux calmes derriere la pioche, du campement au lac sous l'aurore.

    python serie.py

La pioche (../2026-12-17_pioche_concentration/) est en bas a gauche et ses cartes montent vers la droite : le ciel ou
le mur va en haut a gauche, le sujet en bas a droite, au-dessus du bandeau USAGE UNIQUE. Aucun de ces lieux n'est a une
classe. Les rayons et le halo sont reserves a la legendaire.
"""
import importlib.util
import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_pioche_concentration"))

import pioche as C  # noqa: E402

spec = importlib.util.spec_from_file_location("frappe_mage", os.path.join(HERE, "..", "2026-12-17_frappe_mage_serie", "serie.py"))
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)

S, X, F, Toile, BAYER = G.S, G.X, G.F, G.Toile, G.D.BAYER


def melange(a, b, k):
    return tuple(round(i + (j - i) * k) for i, j in zip(a, b))


def campement(n):
    t = Toile(n)
    return t.texte(["nsnnnnnnnn", "nnnnnnnnnn", "ntnnnnnnnn", "tTtnnnnnnn", "mmmmmmmmmm", "mmmmmmmmfm", "gggggggfFf", "gggggggggg"],
                   dict(n=(46, 54, 104), s=(226, 232, 250), t=(150, 92, 112), T=(88, 48, 76), m=(50, 82, 100), g=(66, 108, 92), f=(244, 128, 48), F=(255, 220, 116)))


def taverne(n):
    t = Toile(n, (98, 66, 66))
    for x in range(4, 20, 5):  # les planches du mur
        t.d.line([(x, 0), (x, 12)], fill=(78, 52, 58))
    for x, y, c in ((0, 0, 1), (6, 1, 1), (7, 2, 1), (1, 4, 1), (6, 3, 1)):
        t.d.point((x, y), fill=(130, 84, 68))
    F.sprite(t, 1, 0, [".rkkr.", "rkjjkr", "rkwjkr", ".rkkr."], dict(r=(148, 92, 66), k=(54, 34, 46), j=(250, 178, 74), w=(255, 240, 186)))  # la lanterne
    t.d.rectangle([0, 13, 19, 15], fill=(170, 112, 72))
    t.d.line([(0, 13), (19, 13)], fill=(206, 146, 92))
    F.sprite(t, 14, 9, [".www..", "wwvwk.", "kjjokk", "kJjokk", "kJjok.", "kkkkk."],
             dict(w=(252, 244, 226), v=(222, 206, 190), j=(236, 170, 62), J=(252, 208, 108), o=(190, 120, 44), k=(64, 40, 48)))  # la chope
    return t.im


def jardin(n):
    t = Toile(n)
    t.degrade([(112, 176, 180), (132, 192, 186), (158, 208, 190)], lambda u, v: v / 0.62)
    t.poly([(0, 0.7), (0, 0.5), (0.3, 0.38), (0.55, 0.5), (0.8, 0.58), (1.25, 0.48), (1.25, 0.7)], (92, 154, 142))
    for u, r in ((0.02, 0.1), (0.2, 0.08), (0.5, 0.09), (0.72, 0.08), (0.92, 0.09), (1.12, 0.1), (1.26, 0.09)):  # la haie
        t.disque(u, 0.68, r, (54, 112, 100))
        t.disque(u - 0.02, 0.655, r * 0.6, (76, 138, 110))
    t.rect(0, 0.7, 1.25, 1, (52, 104, 142))
    t.rect(0, 0.7, 1.25, 0.735, (34, 74, 96))
    for x0, x1, y in ((17, 22, 25), (28, 31, 24), (19, 21, 30), (33, 38, 30), (25, 30, 31), (1, 5, 31)):
        t.d.line([(x0, y), (x1, y)], fill=(108, 164, 188))
    F.sprite(t, 21, 25, ["..ooo..o", ".owoooo.", "..ooo..o"], dict(o=(236, 112, 60), w=(255, 226, 196)))  # la carpe
    F.sprite(t, 33, 20, ["..kkk..", ".ksssk.", "kssssdk", ".kjjjk.", ".kjjdk.", "kssssdk", ".kssdk.", ".kssdk.", "kssssdk", "kkkkkkk"],
             dict(k=(38, 48, 62), s=(160, 168, 170), d=(112, 122, 134), j=(255, 206, 112)))  # la lanterne de pierre
    t.d.line([(0, 1), (9, 2)], fill=(84, 58, 62))  # la branche de cerisier
    t.d.line([(9, 2), (17, 1)], fill=(84, 58, 62))
    t.d.line([(5, 2), (8, 5)], fill=(84, 58, 62))
    for x, y in ((1, 0), (3, 3), (6, 1), (8, 5), (10, 3), (12, 0), (14, 2), (17, 1), (0, 4)):
        F.sprite(t, x - 1, y - 1, [".p.", "pwp", ".q."], dict(p=(246, 170, 186), w=(255, 226, 226), q=(214, 116, 148)))
    for x, y in ((20, 5), (14, 8), (23, 9)):
        t.d.point((x, y), fill=(246, 170, 186))
    return t.im


def tresor(n):
    t = Toile(n, (34, 62, 68))
    for y in range(0, 64, 8):  # la pierre
        t.d.line([(0, y + 7), (79, y + 7)], fill=(24, 46, 54))
        for x in range((y // 8 % 2) * 8, 80, 16):
            t.d.line([(x, y), (x, y + 6)], fill=(24, 46, 54))
    px = t.im.load()
    for y in range(n):  # deux rais de jour tombent d'en haut a gauche
        for x in range(t.w):
            s = x - y * 0.62
            if 6 < s < 18 or 25 < s < 31:
                k = 0.5 - y / 64 * 0.3 + (BAYER[y % 4][x % 4] / 16 - 0.47) * 0.06
                px[x, y] = melange(px[x, y], (255, 226, 140), max(0, round(k * 6) / 6))
    for x0 in (30, 74):  # les colonnes
        t.d.rectangle([x0, 0, x0 + 7, 60], fill=(20, 36, 46))
        t.d.rectangle([x0 + 1, 0, x0 + 5, 60], fill=(62, 96, 98))
        t.d.line([(x0 + 1, 0), (x0 + 1, 60)], fill=(96, 136, 130))
        t.d.line([(x0 + 4, 0), (x0 + 4, 60)], fill=(46, 76, 82))
    tas(t, lambda x: 50 - 5 * math.exp(-((x - 4) / 12) ** 2) - 3 * math.sin(x / 7) - 7 * math.exp(-((x - 44) / 9) ** 2), 3)
    coffre(t, 52, 42)
    tas(t, lambda x: 59 - 2 * math.sin(x / 5 + 1), 8)
    for x, y, c in ((38, 47, 0), (45, 50, 1), (6, 52, 1), (34, 56, 2), (49, 58, 0), (77, 56, 1)):  # les pierres
        a, b = (((232, 72, 92), (140, 28, 62)), ((92, 214, 168), (32, 122, 112)), ((128, 176, 246), (52, 86, 180)))[c]
        F.sprite(t, x - 2, y - 2, [".kkk.", "kwaak", "kaabk", ".kbk.", "..k.."], dict(k=(34, 20, 34), w=(255, 255, 255), a=a, b=b))
    return t.im


def tas(t, haut, graine):
    """Un tas de pieces : des disques couches, du fond vers l'avant."""
    a = random.Random(graine)
    for x in range(t.w):
        t.d.line([(x, round(haut(x)) + 1), (x, 63)], fill=(96, 54, 28))
    pieces = [(y + a.randrange(2), x + a.randrange(3)) for y in range(36, 66, 2) for x in range(-3 + (y // 2 % 2) * 3, 82, 6)]
    for y, x in sorted(pieces):
        if y >= haut(x + 2):
            o = a.choice(("YyYo", "Yyyo", "yyod"))
            F.sprite(t, x, y, [f".{o[0]}{o[0]}{o[1]}.", f"{o[0]}{o[1]}{o[2]}{o[1]}{o[3]}", f"d{o[3]}{o[3]}dd", ".kkk."],
                     dict(Y=(255, 232, 144), y=(238, 188, 78), o=(200, 138, 46), d=(146, 90, 34), k=(96, 54, 28)))


def coffre(t, x0, y0):
    """Un coffre ouvert, plein d'or."""
    F.sprite(t, x0, y0, [
        "..kkkkkkkkkkkkkkkkkk..",
        ".kbbjbbbbbbbbbbbjbbbk.",
        "kbbBjBBBBBBBBBBBjBBbbk",
        "kbBBjBBBBBBBBBBBjBBBbk",
        "kjjjjjjjjjjjjjjjjjjjjk",
        "kdddddddddddddddddddDk",
        "kdyyYyydyYyyyYyydyYydk",
        "kyYyyyYyyyyYyyyyyyyYyk",
        "kjjjjjjjjjjjjjjjjjjjjk",
        "kbbbjbbbbjjjjbbbjbbbBk",
        "kbbbjbbbbjkkjbbbjbbBBk",
        "kBBBjBBBBjjkjBBBjBBBBk",
        "kbbbjbbbbbjjbbbbjbbBBk",
        "kbbbjbbbbbbbbbbbjbbBBk",
        "kBBBjBBBBBBBBBBBjBBBBk",
        "kkkkkkkkkkkkkkkkkkkkkk",
    ], dict(k=(30, 18, 30), b=(150, 78, 54), B=(112, 54, 46), j=(206, 158, 84), d=(62, 32, 36), D=(48, 26, 32), y=(240, 190, 78), Y=(255, 236, 160)))


def lac(n):
    t = Toile(n)
    t.degrade([(10, 12, 40), (14, 22, 58), (18, 36, 76), (26, 56, 94), (38, 80, 108)], lambda u, v: v / 0.78, trame=0.9)
    t.points(60, (150, 176, 220), (0, 0, 1.25, 0.6))
    t.points(24, (232, 242, 255), (0, 0, 1.25, 0.5))
    px, a = t.im.load(), random.Random(3)
    stries = [a.uniform(0.75, 1.15) for _ in range(t.w // 2 + 1)]
    for pied, long, cols in ((lambda u: 0.36 + 0.09 * math.sin(u * 5.2 + 0.6), 0.36, ((84, 226, 170), (62, 170, 172), (96, 92, 180))),
                             (lambda u: 0.62 + 0.06 * math.sin(u * 6.5 + 2.6), 0.26, ((70, 206, 180), (58, 130, 176), (128, 74, 168)))):  # les voiles de l'aurore
        for x in range(t.w):
            for y in range(n):
                k = (pied((x + 0.5) / n) - (y + 0.5) / n) / (long * stries[x // 2])
                if 0 <= k < 1:
                    f = 0.95 * (1 - k) ** 0.9 + (BAYER[y % 4][x % 4] / 16 - 0.47) * 0.16
                    px[x, y] = melange(px[x, y], cols[0 if k < 0.35 else 1 if k < 0.68 else 2], max(0, round(f * 6) / 6))
    avant, (X.CU, X.CV) = (X.CU, X.CV), (0.625, 0.5)
    try:
        X.eclat(t, (150, 240, 240), 14, 2, ((0.555, 0.016, (200, 252, 250)), (0.60, 0.011, (76, 190, 220))), 2.2)
    finally:
        X.CU, X.CV = avant
    rive = 0.78
    for pts, c in (([(0, 0.66), (0.1, 0.58), (0.2, 0.66), (0.36, 0.60), (0.52, 0.72), (0.74, 0.70), (0.9, 0.62), (1.0, 0.67), (1.12, 0.56), (1.25, 0.64)], (40, 72, 122)),
                   ([(0, 0.72), (0.16, 0.69), (0.4, 0.75), (0.8, 0.76), (1.02, 0.71), (1.25, 0.70)], (24, 44, 84))):
        t.poly([(0, rive)] + pts + [(1.25, rive)], c)
    y0 = round(rive * n)
    for y in range(y0, n):  # le lac rend le ciel, plus sombre et ride
        d = y - y0
        for x in range(t.w):
            xs = min(t.w - 1, max(0, x + round(1.3 * math.sin(y * 1.9) * (d / 8))))
            px[x, y] = melange(px[xs, max(0, y0 - 1 - round(d * 2.4))], (14, 28, 62), 0.25)
    t.d.line([(0, y0), (t.w, y0)], fill=(120, 214, 210))
    for x0, x1, y in ((66, 84, 80), (88, 96, 83), (54, 62, 86), (100, 106, 79), (72, 78, 90), (2, 10, 92)):
        t.d.line([(x0, y), (x1, y)], fill=(112, 196, 206))
    for x, h in ((119, 34), (111, 25), (103, 15), (0, 24), (7, 14)):  # les sapins de la rive
        sapin(t, x, 95, h)
    return t.im.quantize(128, dither=0).convert("RGB")  # les melanges de l'aurore : la palette tient dans un .aseprite


def sapin(t, x, bas, h):
    for y in range(h):
        l = (y % 6) * 0.45 + y * 0.17
        t.d.line([(x - round(l), bas - h + y), (x + round(l), bas - h + y)], fill=(10, 18, 36))
        if y % 6 == 5:
            t.d.point((x - round(l), bas - h + y), fill=(48, 104, 116))


SERIE = [(8, "commune", campement, "le campement et son feu"), (16, "peu_commune", taverne, "la table de taverne"), (32, "rare", jardin, "le jardin et son bassin"),
         (64, "epique", tresor, "la salle aux trésors"), (96, "legendaire", lac, "le lac sous l'aurore et la lumière des cartes")]

if __name__ == "__main__":
    images = S.fichiers("concentration", HERE, [(n, nom, [("Décor", lieu(n).convert("RGBA"))] + C.calques(n)) for n, nom, lieu, _ in SERIE])
    S.planche(images, "Concentration", "La même carte pour les trois classes, un lieu calme par matière.", "concentration", SERIE).save(os.path.join(HERE, "planche.png"))
