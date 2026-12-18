"""Le deuxieme tour du 18/12 : les choix du proprietaire, le halo et ses faisceaux, les quatre elements a reprendre.

    python retouches.py

Reprend planches.py et variantes.py ; ecrit retouches.png, retenus.png, halo.png et les sprites de la page.
"""
import os

from PIL import Image, ImageDraw

import planches as P
import variantes as V

HERE = P.HERE
M, C, U, FP, MG, W, H = P.M, P.C, P.U, P.FP, P.MG, P.W, P.H
GRIS = P.GRIS
K = FP * U  # un pixel de cadre en pixels d'ecran

# --- Les choix du 18/12 ------------------------------------------------------------------------------------------------
# cle -> piste retenue : une lettre de variantes.py (premier tour) ou de RETOUCHES ci-dessous (deuxieme tour)

CHOIX = {
    "status:armor_regen": "A",
    "status:might": "C",
    "crit": "C",
    "target:allEnemies": "F",
    "cheap": "A3",
    "echo": "A",
    "eco": "A",
    "piercing": "C1",
    "spectral": "B3",
    "splash": "A",
}
SURVOL = "C"  # le halo, avec des faisceaux qui tournent autour du cadre

# --- Le halo et ses faisceaux ------------------------------------------------------------------------------------------
# Le chemin des faisceaux : un pixel de cadre hors du corps de la carte. Le meme calcul anime la page HTML.

FAISCEAUX, TOUR, TRAINE = 3, 4.0, 10  # combien, la duree d'un tour en secondes, la longueur de la traine en pixels de cadre
MARGE = 10 * U // K  # la marge d'avec_marge, en pixels de cadre (5)


def chemin():
    """Les pixels de cadre du tour, dans le sens des aiguilles d'une montre, depuis le coin haut gauche."""
    x0, y0, x1, y1 = MG - 1 + MARGE, MG - 1 + MARGE, MG + W + MARGE, MG + H + MARGE
    pts = [(x, y0, 0, -1) for x in range(x0, x1)] + [(x1, y, 1, 0) for y in range(y0, y1)]
    pts += [(x, y1, 0, 1) for x in range(x1, x0, -1)] + [(x0, y, -1, 0) for y in range(y1, y0, -1)]
    return pts  # chaque point porte sa normale : le faisceau a deux pixels d'epaisseur, vers l'exterieur


def faisceaux(r, t):
    """La carte survolee au temps t (secondes) : halo, faisceaux par-dessous, carte par-dessus."""
    dessin = C.art("frappe", "paladin", r)
    halo = V.avec_marge(V.survol("frappe", r, dessin, "C"))
    carte = V.avec_marge(P.carte("frappe", r, dessin))
    teinte = V.TEINTE[r]
    pts = chemin()
    calque = Image.new("RGBA", halo.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(calque)
    for i in range(FAISCEAUX):
        tete = int((t / TOUR + i / FAISCEAUX) * len(pts)) % len(pts)
        for j in range(TRAINE, -1, -1):
            x, y, nx, ny = pts[(tete - j) % len(pts)]
            a = 1 - j / (TRAINE + 1)
            c = tuple(int(teinte[n] + (255 - teinte[n]) * (a ** 2)) for n in range(3))
            d.rectangle([x * K, y * K, x * K + K - 1, y * K + K - 1], fill=c + (int(255 * a),))
            if j < TRAINE // 2:  # l'epaisseur exterieure, plus courte : la tete est un trait, la traine un fil
                d.rectangle([(x + nx) * K, (y + ny) * K, (x + nx) * K + K - 1, (y + ny) * K + K - 1], fill=teinte + (int(150 * a),))
    halo.alpha_composite(calque)
    halo.alpha_composite(carte)
    return halo


# --- Les retouches -----------------------------------------------------------------------------------------------------


def anneaux():
    g = [["."] * 10 for _ in range(10)]
    anneau = [".ttt.", "t...t", "t.W.t", "t...t", ".ttt."]
    for ox, oy in ((3, 0), (0, 5), (5, 5)):
        for y, rang in enumerate(anneau):
            for x, ch in enumerate(rang):
                if ch != ".":
                    g[oy + y][ox + x] = ch
    return ["".join(r) for r in g]


def volee():
    g = [["."] * 10 for _ in range(9)]
    for i, (debut, pointe) in enumerate(((3, 9), (0, 7), (3, 9))):
        y = 3 * i
        for x in range(debut, pointe + 1):
            g[y + 1][x] = "a"
        for x in (pointe - 2, pointe - 1):
            g[y][x] = g[y + 2][x] = "a"
    return ["".join(r) for r in g]


BOUCLIER = ["rrrrrrrrrr", "rssssssssr", "rssssssssr", "rssssssssr", ".rssssssr.", ".rssssssr.", "..rssssr..", "..rssssr..", "...rssr...", "....rr...."]


def fendu(fente, ecart=0, chute=0, eclats=(), pointe=False):
    """Le bouclier fendu le long de `fente` (une colonne par rang) : moitie droite decalee de `ecart` et `chute` pixels."""
    larg = 10 + ecart
    g = [["."] * larg for _ in range(10 + chute)]
    for y, rang in enumerate(BOUCLIER):
        for x, ch in enumerate(rang):
            if ch == "." or x == fente[y]:
                continue
            if x < fente[y]:
                g[y][x] = ch
            elif y + chute < len(g):
                g[y + chute][x + ecart] = ch
    for x, y in eclats:
        g[y][x] = "e"
    if pointe:  # une pointe de fleche sort par la fente, en bas
        for x, y in ((4, 6), (5, 6), (4, 7), (5, 7), (3, 8), (4, 8), (5, 8), (6, 8), (4, 9), (5, 9)):
            g[y][x] = "n"
    return ["".join(r) for r in g[:10]]


ZIGZAG = [6, 5, 4, 5, 4, 5, 4, 5, 4, 5]

RETOUCHES_ICONES = {
    "target:allEnemies": ("Tous les ennemis", (40, 16, 80), [
        ("D", "Trois cibles", dict(t="violet", w="blanc"), anneaux()),
        ("E", "Un coup qui balaie trois diablotins", dict(w="blanc", k="violet_sombre", v="violet"), [
            "ww.......", ".www.....", "...wwww..", "......www", ".........",
            "k.kv.vk.k", "kkkvvvkkk", "k#kv#vk#k", "kkkvvvkkk", ".k..v..k."]),
        ("F", "Une volée de trois flèches", dict(a="violet"), volee()),
    ]),
}

RETOUCHES_RUNES = {
    "cheap": ("Allégé", [
        ("A2", "Le diamant à gauche, la flèche à droite", dict(m="cyan", a="sarcelle"), [
            ".mmmmmm.....", "mMmmmmmm....", ".mmmmmm.aa..", "..mmmm..aa..", "...mm...aa..",
            "........aa..", "......aaaaaa", ".......aaaa.", "........aa..", "............"], 1),
        ("A3", "Le diamant contre le bord, une flèche plus longue", dict(m="cyan", a="sarcelle"), [
            ".........aa..", ".........aa..", ".........aa..", ".mmmmmm..aa..", "mMmmmmmm.aa..",
            ".mmmmmm..aa..", "..mmmm.aaaaaa", "...mm...aaaa.", ".........aa..", "............."], 0),
    ]),
    "piercing": ("Perforant", [
        ("C1", "Fendu en zigzag de haut en bas", dict(r="acier", s="indigo"), fendu(ZIGZAG)),
        ("C2", "Les deux moitiés écartées, des éclats", dict(r="acier", s="indigo", e="blanc"),
         fendu([5, 4, 5, 4, 5, 4, 5, 4, 4, 5], ecart=1, chute=1, eclats=((10, 0), (0, 9)))),
        ("C3", "Fendu, une pointe passe au travers", dict(r="acier", s="bleu_sombre", n="indigo"), fendu(ZIGZAG, pointe=True)),
    ]),
    "spectral": ("Spectral", [
        ("B1", "Un crâne de face, la mâchoire dentée", dict(g="violet"), [
            "..gggggg..", ".gggggggg.", "gggggggggg", "gg##gg##gg", "gg##gg##gg",
            "gggg##gggg", ".gggggggg.", "..gggggg..", "..g#gg#g..", "...gggg..."]),
        ("B2", "Le même crâne, les orbites qui luisent", dict(g="violet", l="glace"), [
            "..gggggg..", ".gggggggg.", "gggggggggg", "ggLlggLlgg", "gglLgglLgg",
            "gggg##gggg", ".gggggggg.", "..gggggg..", "..g#gg#g..", "...gggg..."]),
        ("B3", "Un crâne qui finit en traîne de fantôme", dict(g="violet"), [
            "..gggggg..", ".gggggggg.", "gggggggggg", "gg##gg##gg", "gg##gg##gg",
            "gggg##gggg", ".gggggggg.", ".ggggggg..", "..gg.ggg..", "...g...g.."]),
    ]),
}


def enregistrer():
    V.enregistrer()
    for cle, (nom, contour, pistes) in RETOUCHES_ICONES.items():
        for lettre, quoi, mats, rangs in pistes:
            P.ICONES[f"{cle}~{lettre}"] = (f"{nom} {lettre}", 0, (0, 0, 0), contour, mats, rangs)
    for cle, (nom, pistes) in RETOUCHES_RUNES.items():
        emoji, couleur = P.RUNES[cle][1], P.RUNES[cle][2]
        for lettre, quoi, mats, rangs, *ox in pistes:
            P.RUNES[f"{cle}~{lettre}"] = P.rune(f"{nom} {lettre}", emoji, couleur, mats, rangs, *ox)


def retenue(cle):
    """La cle de dessin de l'element dans le jeu retenu : sa piste choisie, sinon sa version du 18/12."""
    return f"{cle}~{CHOIX[cle]}" if CHOIX.get(cle) else cle


# --- Les planches ------------------------------------------------------------------------------------------------------


def planche_halo():
    pl, d = M.planche(2500, 820, "Le survol retenu · le halo et ses faisceaux",
                      f"Au survol, un halo de la couleur de la rareté, et {FAISCEAUX} faisceaux qui font le tour du cadre en {TOUR:g} s, sur la grille des pixels du cadre. Ici, un instant du tour.")
    for r in range(5):
        im = faisceaux(r, 0.35 + r * 0.17)
        P.coller(pl, P.reduire(im, 2.4), 40 + r * 490, 150)
        M.leg(d, 40 + r * 490 + 216, 770, M.NOMS[r], True, (255, 255, 255), 21)
    return pl


def planche_retouches():
    lignes = [(cle, nom, [("18/12", "Aujourd'hui")] + [(l, q) for l, q, *_ in pistes]) for cle, (nom, _, pistes) in RETOUCHES_ICONES.items()]
    lignes += [(cle, nom, [(CHOIX_PRECEDENT[cle], "Le premier tour")] + [(l, q) for l, q, *_ in pistes]) for cle, (nom, pistes) in RETOUCHES_RUNES.items()]
    pl, d = M.planche(2500, 140 + 2 * 420 + 20, "Les quatre éléments à reprendre · deuxième tour",
                      "À gauche de chaque ligne, le point de départ ; puis les nouvelles pistes, en grand puis à la taille de la carte (main levée en 1080p).")
    for i, (cle, nom, pistes) in enumerate(lignes):
        col, rang = i % 2, i // 2
        x, y = 40 + col * 1230, 140 + rang * 420
        d.rounded_rectangle([x, y, x + 1200, y + 400], 14, fill=(30, 30, 38))
        d.text((x + 20, y + 14), nom, font=M.font("segoeuib.ttf", 24), fill=(255, 255, 255))
        for j, (lettre, quoi) in enumerate(pistes):
            k = (cle if lettre == "18/12" else f"{cle}~{lettre}")
            ic = P.icone(k)
            e = 8 if ic.width == 12 else 6
            grand = ic.resize((ic.width * e, ic.height * e), Image.NEAREST)
            cx = x + 150 + j * 300
            pl.paste(grand, (cx - grand.width // 2, y + 70), grand)
            reel = round((24 if ic.width == 12 else 12) * 1.188)
            petit = ic.resize((reel, reel), Image.LANCZOS)
            pl.paste(petit, (cx - reel // 2, y + 185), petit)
            M.leg(d, cx, y + 238, lettre, True, GRIS if j == 0 else (255, 200, 70), 22)
            for n, t in enumerate(couper(d, quoi)):
                M.leg(d, cx, y + 272 + n * 24, t, False, (200, 200, 212), 17)
    return pl


CHOIX_PRECEDENT = {"cheap": "A", "piercing": "C", "spectral": "B"}  # la piste du premier tour que le proprietaire a gardee pour la reprendre


def couper(d, texte, larg=260):
    lignes, ligne = [], ""
    for m in texte.split():
        if d.textlength((ligne + " " + m).strip(), font=M.font("segoeui.ttf", 17)) > larg:
            lignes.append(ligne)
            ligne = m
        else:
            ligne = (ligne + " " + m).strip()
    return lignes + [ligne]


def planche_retenus():
    pl, d = M.planche(2500, 1180, "Le jeu retenu au 18/12",
                      "Les dix-sept icônes et les seize runes telles qu'elles sont choisies ; sous chacune changée, la piste retenue.")
    for i, cle in enumerate(P.ICONES_ORDRE if hasattr(P, "ICONES_ORDRE") else [k for k in P.ICONES if "~" not in k]):
        coller_case(pl, d, cle, 60 + (i % 9) * 270, 150 + (i // 9) * 250)
    for i, cle in enumerate([k for k in P.RUNES if "~" not in k]):
        coller_case(pl, d, cle, 60 + (i % 8) * 300, 660 + (i // 8) * 250)
    return pl


def coller_case(pl, d, cle, x, y):
    ic = P.icone(retenue(cle))
    e = 8 if ic.width == 12 else 6
    grand = ic.resize((ic.width * e, ic.height * e), Image.NEAREST)
    pl.paste(grand, (x + 48 - grand.width // 2 + 40, y), grand)
    a_reprendre = cle in CHOIX and CHOIX[cle] is None
    nom = P.ICONES[cle][0] if cle in P.ICONES else P.RUNES[cle][0]
    M.leg(d, x + 88, y + 125, nom, True, (255, 200, 70) if a_reprendre else (230, 230, 238), 18)
    if cle in CHOIX:
        M.leg(d, x + 88, y + 152, "à reprendre" if a_reprendre else f"piste {CHOIX[cle]}", False, (255, 200, 70) if a_reprendre else GRIS, 16)


def exporter():
    dossier = os.path.join(HERE, "sprites", "retouches")
    os.makedirs(dossier, exist_ok=True)
    for cle, (_, _, pistes) in RETOUCHES_ICONES.items():
        for lettre, *_ in pistes:
            P.icone(f"{cle}~{lettre}").save(os.path.join(dossier, f"{cle.replace(':', '_')}_{lettre}.png"))
    for cle, (_, pistes) in RETOUCHES_RUNES.items():
        for lettre, *_ in pistes:
            P.icone(f"{cle}~{lettre}").save(os.path.join(dossier, f"{cle}_{lettre}.png"))
    for dos, cles in (("icones", [k for k in P.ICONES if "~" not in k]), ("runes", [k for k in P.RUNES if "~" not in k])):
        os.makedirs(os.path.join(HERE, "sprites", "retenus", dos), exist_ok=True)
        for cle in cles:
            P.icone(retenue(cle)).save(os.path.join(HERE, "sprites", "retenus", dos, cle.replace(":", "_") + ".png"))


if __name__ == "__main__":
    enregistrer()
    planche_halo().save(os.path.join(HERE, "halo.png"))
    planche_retouches().save(os.path.join(HERE, "retouches.png"))
    planche_retenus().save(os.path.join(HERE, "retenus.png"))
    exporter()
