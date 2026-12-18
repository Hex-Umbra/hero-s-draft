"""Le haut du cadre qui accueille les icones de cout, la carte sans le texte de son type, et l'usage unique autrement.

    python cadre_haut.py

Part de l'affichage des couts retenu le 18/12 (G2, ../2026-12-18_affichage_couts/couts.py) ;
ecrit haut.png, usage.png, repos.png, retenu.png et les cartes de la page dans cartes/.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-18_affichage_couts"))
import couts as K  # noqa: E402

P, C, M = K.P, K.C, K.M
U, FP, MG, W, H, GRIS = P.U, P.FP, P.MG, P.W, P.H, P.GRIS
EX = 6  # la marge ajoutee en haut et en bas, ou depasse l'onglet
CREUX, CREUX_OMBRE = (22, 18, 28), (10, 8, 14)

# --- L'icone de l'usage unique : une carte qui part en braises ---------------------------------------------------------

P.ICONES["exhaust"] = ("Usage unique", 0, (0xFF, 0x82, 0x46), (44, 20, 10), dict(c="creme", b="braise"), [
    "cccccc....",
    "cCccccb...",
    "ccccbb..b.",
    "cccccb....",
    "ccccb..b..",
    "cccbb.....",
    "ccccb.....",
    "cccb..b...",
    "ccccb.....",
])
ICONE = dict(K.ICONE_RESSOURCE, usage="exhaust")


def rangee(couts, x, y, pas=6, ecart=2):
    """Les icones des couts, une par point, depuis (x, y) en pixels de cadre ; rend (icones, largeur)."""
    icones, x0 = [], x
    for res, n in couts:
        for _ in range(n):
            icones.append((ICONE[res], x, y))
            x += pas
        if n:
            x += ecart
    return icones, max(0, x - ecart - x0)


# --- Les hauts de cadre : chacun pose son relief et rend les icones et la hauteur du titre ------------------------------


def h_aujourdhui(px, r, couts):
    """G2 : la rangee a cheval sur le haut du cadre, sans rien pour la recevoir."""
    icones, _ = rangee(couts, 1, -3)
    return dict(icones=icones, titre_y=10)


def h_rainure(px, r, couts):
    """A : une rainure creusee dans le haut du cadre depuis le coin, a la longueur de la rangee ; le titre descend."""
    icones, L = rangee(couts, 2, 1)
    if not L:
        return dict(icones=[], titre_y=17)
    met, contour = K.metal(r), P.CADRES[r]["contour"]
    xe = L + 4
    for y in range(1, 10):
        for x in range(1, xe + 1):
            if (x, y) == (xe, 9):
                continue
            if x == xe or y == 9:
                px(x, y, contour)
            elif x == xe - 1 or y == 8:
                px(x, y, met[2] if y == 8 else met[1])
            else:
                px(x, y, CREUX_OMBRE if x == 1 or y == 1 else CREUX)
    return dict(icones=icones, titre_y=17)


def h_onglet(px, r, couts):
    """B : un onglet de la matiere du cadre, leve au-dessus du coin, qui porte la rangee dans un creux."""
    icones, L = rangee(couts, 3, -7)
    if not L:
        return dict(icones=[], titre_y=10)
    met, contour = K.metal(r), P.CADRES[r]["contour"]
    xe = L + 5
    for y in range(-10, 1):
        for x in range(0, xe + 1):
            coin = (x in (0, xe)) and y == -10
            if coin:
                continue
            if y == -10 or x in (0, xe) or (x in (1, xe - 1) and y == -9):
                px(x, y, contour)
            elif y == -9 or x == 1:
                px(x, y, met[2])
            elif x == xe - 1 or y == 0:
                px(x, y, met[1])
            else:
                px(x, y, CREUX_OMBRE if x == 2 or y == -8 else CREUX)
    return dict(icones=icones, titre_y=10)


def h_sertis(px, r, couts):
    """C : chaque icone sertie dans son chaton, comme les gemmes, les chatons en chaine a cheval sur le haut du cadre."""
    icones, x = [], 0
    met, contour = K.metal(r), P.CADRES[r]["contour"]
    for res, n in couts:
        for _ in range(n):
            for j in range(10):
                for i in range(10):
                    coin = min(i + j, 9 - i + j, i + 9 - j, 18 - i - j)
                    if coin < 2:
                        continue
                    m = min(i, j, 9 - i, 9 - j)
                    if m == 0 or coin == 2:
                        px(x + i, -4 + j, contour)
                    elif m == 1 or coin == 3:
                        px(x + i, -4 + j, met[2] if i + j < 9 else met[0] if r < 3 else met[1])
                    else:
                        px(x + i, -4 + j, CREUX)
            icones.append((ICONE[res], x + 2, -2))
            x += 9
        if n:
            x += 1
    return dict(icones=icones, titre_y=20)


HAUTS = [
    ("G2", "Aujourd'hui (G2)", "La rangée retenue, posée sur le cadre sans rien pour la recevoir.", h_aujourdhui),
    ("A", "Une rainure", "Le haut du cadre se creuse depuis le coin, à la longueur de la rangée ; le titre descend d'un cran.", h_rainure),
    ("B", "Un onglet", "Un onglet de la matière du cadre se lève au-dessus du coin et porte les icônes dans un creux, comme l'onglet d'un classeur.", h_onglet),
    ("C", "Des chatons", "Chaque icône est sertie dans son chaton, comme les gemmes du cadre ; les chatons se suivent à cheval sur le haut.", h_sertis),
]

# --- L'usage unique : chaque marque se pose sur le cadre ; U1 passe par la rangee ---------------------------------------


def u_coin_brule(px, efface, r):
    """U2 : le coin haut droit de la carte a brule : bord charbonneux, braises, suie autour."""
    alea = random.Random(5)
    for y in range(-1, 24):
        k = 17 + alea.choice((-1, 0, 0, 1, 2))
        for x in range(W - 26, W + 1):
            d = (W - 1 - x) + y
            if d < k:
                efface(x, y)
            elif d < k + 2 and 0 <= x < W and 0 <= y < H:
                braise = alea.random() < 0.35
                px(x, y, alea.choice(((255, 150, 70), (240, 90, 30))) if braise else (30, 18, 14))
            elif d < k + 5 and 0 <= x < W and 0 <= y < H and alea.random() < 0.55:
                px(x, y, (52, 34, 26) if d < k + 4 else (74, 50, 36))


def u_sceau(px, efface, r):
    """U3 : un sceau de cire rouge appose sur le coin haut droit de l'illustration."""
    cx, cy, ra = 60.5, 21.5, 4.6
    cire = P.R["rouge"]
    for y in range(14, 30):
        for x in range(53, 69):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            goutte = (x, y) in ((64, 26), (64, 27), (65, 26))
            if d < ra - 0.9 or goutte:
                lum = (x - cx) + (y - cy)
                px(x, y, cire[2] if lum < -3 else cire[0] if lum > 3 or goutte else cire[1])
            elif d < ra + 0.2 or any((x + dx, y + dy) in ((64, 26), (64, 27), (65, 26)) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px(x, y, (60, 8, 16))
    for x, y in ((60, 19), (59, 20), (60, 20), (61, 20), (59, 21), (60, 21), (61, 21), (60, 22)):  # la flamme en relief
        px(x, y, (96, 14, 24) if y > 20 else cire[0])
    px(60, 19, cire[3])


def u_fele(px, efface, r):
    """U4 : le cadre se fend et s'ebreche par endroits ; les fentes mordent sur la carte."""
    contour = P.CADRES[r]["contour"]
    clair = tuple(min(255, v + 40) for v in K.metal(r)[2])
    for x0, y0, dx, dy, n in ((22, 0, 0, 1, 9), (W - 1, 34, -1, 0, 10), (0, 52, 1, 0, 8), (47, H - 1, 0, -1, 9), (W - 1, 80, -1, 0, 7)):
        for ex, ey in ((0, 0), (dy, dx), (dx, dy)):
            efface(x0 + ex, y0 + ey)
        x, y = x0, y0
        for k in range(n):
            biais = (1 if k % 3 == 0 else -1 if k % 3 == 1 else 0)
            x, y = x + dx + dy * biais, y + dy + dx * biais
            px(x, y, contour)
            px(x + abs(dy), y + abs(dx), contour if k < 3 else clair)


USAGES = [
    ("U0", "Aujourd'hui", "Le bandeau rouge « Usage unique » posé sur l'illustration.", None),
    ("U1", "Dans la rangée des coûts", "Une icône au bout de la rangée : une carte qui part en braises. Jouer la carte coûte aussi la carte.", "rangee"),
    ("U2", "Un coin brûlé", "Le coin haut droit du cadre a brûlé : bord charbonneux et braises.", u_coin_brule),
    ("U3", "Un sceau de cire", "Un sceau rouge apposé sur le coin de l'illustration, une flamme en relief.", u_sceau),
    ("U4", "Un cadre fêlé", "Le cadre se fend et s'ébrèche par endroits : la carte ne tiendra pas.", u_fele),
]


def carte(spec, r, dessin, haut=h_aujourdhui, usage=None):
    """Une carte sans le texte de son type : le haut de cadre `haut`, l'usage unique marque par `usage` (None : U0)."""
    couts = [("mana", spec["cout"])] + spec.get("couts", [])
    if spec.get("usage") and usage == "rangee":
        couts = couts + [("usage", 1)]
    vide = dessin is None
    base = P.cadre(r, spec["type"], vide, medaillons=False)
    fond = Image.new("RGBA", (base.width, base.height + 2 * EX), (0, 0, 0, 0))
    fond.paste(base, (0, EX))
    pix = fond.load()

    def px(x, y, col):
        if 0 <= x + MG < fond.width and 0 <= y + MG + EX < fond.height:
            pix[x + MG, y + MG + EX] = col + (255,)

    def efface(x, y):
        if 0 <= x + MG < fond.width and 0 <= y + MG + EX < fond.height:
            pix[x + MG, y + MG + EX] = (0, 0, 0, 0)

    pose = haut(px, r, couts)
    marque = spec.get("usage") and callable(usage)
    if marque and usage is not u_sceau:
        usage(px, efface, r)
    im = fond.resize((fond.width * FP * U, fond.height * FP * U), Image.NEAREST)
    d = ImageDraw.Draw(im)
    ox, oy = MG * FP, (MG + EX) * FP
    cx = ox + 70
    C.texte_espace(d, cx * U, (oy + pose["titre_y"]) * U, spec["titre"], C.f("seguibl.ttf", 10.5), (255, 255, 255), 0.5)
    x0, x1 = (v * FP + ox for v in (P.FEN[0], P.FEN[2]))
    y0, y1 = (v * FP + oy for v in (P.FEN[1], P.FEN[3]))
    if vide:
        ic = P.icone(spec["effets"](r)[0][0])
        ic = ic.resize((ic.width * 8 * U, ic.height * 8 * U), Image.NEAREST)
        ic = Image.blend(Image.new("RGBA", ic.size, (0, 0, 0, 0)), ic, 0.16)
        im.alpha_composite(ic, (round((x0 + x1) / 2 * U - ic.width / 2), round((y0 + y1) / 2 * U - ic.height / 2)))
    else:
        im.paste(dessin.resize(((x1 - x0) * U, (y1 - y0) * U), Image.NEAREST), (x0 * U, y0 * U))
    if marque and usage is u_sceau:  # le sceau se pose sur l'illustration
        cachet = Image.new("RGBA", fond.size, (0, 0, 0, 0))
        cp = cachet.load()
        usage(lambda x, y, col: cp.__setitem__((x + MG, y + MG + EX), col + (255,)), lambda x, y: None, r)
        im.alpha_composite(cachet.resize(im.size, Image.NEAREST))
    rs = spec.get("runes", [])
    if spec.get("usage") and usage is None:
        C.badge_usage(d, cx, y1 - 15 - (8 if rs else 0))
    for i, cle_rune in enumerate(rs):
        ic = P.icone(cle_rune).resize((12 * U, 12 * U), Image.NEAREST)
        im.alpha_composite(ic, (round((cx - (len(rs) * 13 - 1) / 2 + i * 13) * U), round((y1 - 6) * U)))
    liste = spec["effets"](r)
    bas = oy + 186
    P.effets(im, d, cx, (y1 + (7 if rs else 1) + bas - 4) / 2 - (5 if any(e[2] for e in liste) else 0), liste)
    for cle, fx, fy in pose["icones"]:
        im.alpha_composite(P.icone(cle).resize((12 * U, 12 * U), Image.NEAREST), ((ox + fx * FP) * U, (oy + fy * FP) * U))
    return im


# --- Les planches ------------------------------------------------------------------------------------------------------

CARTES_USAGE = [
    ("concentration", P.DONNEES["concentration"], 2, ("concentration", None), "Concentration · 0 mana, usage unique"),
    ("frappe", dict(P.DONNEES["frappe"], usage=True), 0, ("frappe", "paladin"), "Une Frappe à usage unique · bois"),
    ("pacte", dict(K.CARTES[1][1], usage=True), 1, None, "Un Pacte de sang à usage unique · 1 mana, 3 PV"),
    ("pire", P.DONNEES["pire"], 4, ("frappe", "paladin"), "Le pire cas · runes et usage unique"),
]


def dessin(c, r):
    return C.art(c[0], c[1], r) if c else None


def libelles(d, noms, x0, pas):
    for j, nom in enumerate(noms):
        for n, t in enumerate(nom.split(" · ")):
            M.leg(d, x0 + j * pas, 140 + n * 26, t, n == 0, (255, 255, 255) if n == 0 else GRIS, 19 if n == 0 else 17)


def rang(d, y, lettre, nom, reference):
    d.text((40, y + 70), lettre, font=M.font("segoeuib.ttf", 34), fill=GRIS if reference else (255, 200, 70))
    for n, t in enumerate(K.P_couper(d, nom, 250, 19)):
        d.text((40, y + 120 + n * 24), t, font=M.font("segoeuib.ttf", 19), fill=(255, 255, 255))


def planche_haut():
    pl, d = M.planche(2500, 230 + 320 * len(HAUTS), "Un haut de cadre qui accueille les coûts",
                      "Trois façons de recevoir la rangée d'icônes retenue (G2), sans le texte du type. Chaque carte à sa taille en main levée, en 1080p (× 1,19).")
    libelles(d, K.NOMS_CARTES, 520, 400)
    for i, (lettre, nom, _, f) in enumerate(HAUTS):
        y = 200 + i * 320
        rang(d, y, lettre, nom, i == 0)
        for j, (cle, spec, r, c) in enumerate(K.CARTES):
            P.coller(pl, P.reduire(carte(spec, r, dessin(c, r), f), 1.188), 400 + j * 400, y)
    return pl


def planche_usage():
    pl, d = M.planche(2100, 230 + 320 * len(USAGES), "L'usage unique, autrement",
                      "Quatre marques à la place du bandeau, sur le haut de cadre G2, sans le texte du type. Chaque carte à sa taille en main levée, en 1080p.")
    libelles(d, [c[4] for c in CARTES_USAGE], 520, 400)
    for i, (lettre, nom, _, u) in enumerate(USAGES):
        y = 200 + i * 320
        rang(d, y, lettre, nom, i == 0)
        for j, (cle, spec, r, c, _) in enumerate(CARTES_USAGE):
            P.coller(pl, P.reduire(carte(spec, r, dessin(c, r), usage=u), 1.188), 400 + j * 400, y)
    return pl


def main_au_repos(fabrique, n, pas, bande=(510, 1410, 160)):
    """Le bas d'un ecran 1080p : la main au repos de K.main_au_repos, avec la carte que rend fabrique(i)."""
    ecran = Image.new("RGBA", (K.ECRAN_L, K.ECRAN_H), (24, 22, 30, 255))
    rayon = 1.5 * K.ECRAN_H * 0.8
    s = K.CARTE_REPOS * 140 / (W * FP * U)
    for i in range(n):
        im = fabrique(i)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        a = (i - (n - 1) / 2) * pas
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        ecran.alpha_composite(im, (round(ECRAN_X(a, rayon) - im.width / 2), round(K.ECRAN_H + rayon - rayon * math.cos(a) - im.height / 2)))
    x0, x1, h = bande
    return ecran.crop((x0, K.ECRAN_H - h, x1, K.ECRAN_H))


def ECRAN_X(a, rayon):
    return K.ECRAN_L / 2 + rayon * math.sin(a)


def planche_repos():
    lignes = [(lettre, nom, f, None) for lettre, nom, _, f in HAUTS] + [(lettre, nom, h_aujourdhui, u) for lettre, nom, _, u in USAGES[1:]]
    pl, d = M.planche(2060, 230 + 210 * len(lignes), "La main au repos",
                      "Le bas d'un écran 1080p, à taille réelle. En haut les hauts de cadre ; en bas les marques d'usage unique, avec Concentration et le pire cas dans la main.")
    for j, (nom, _, _) in enumerate(K.MAINS):
        M.leg(d, 200 + j * 930 + 450, 150, nom, True, (255, 255, 255), 19)
    jeu = [(c[1], c[2], c[3]) for c in K.CARTES]
    jeu_usage = [jeu[0], (P.DONNEES["concentration"], 2, ("concentration", None)), jeu[1], jeu[3], (P.DONNEES["pire"], 4, ("frappe", "paladin"))]
    for i, (lettre, nom, f, u) in enumerate(lignes):
        y = 190 + i * 210
        d.text((40, y + 30), lettre, font=M.font("segoeuib.ttf", 34), fill=GRIS if i == 0 else (255, 200, 70))
        for k, t in enumerate(K.P_couper(d, nom, 140, 16)):
            d.text((40, y + 80 + k * 20), t, font=M.font("segoeuib.ttf", 16), fill=(255, 255, 255))
        cartes = jeu if u is None else jeu_usage
        for j, (_, n, pas) in enumerate(K.MAINS):
            def fabrique(k, cartes=cartes, f=f, u=u):
                spec, r, c = cartes[k % len(cartes)]
                return carte(spec, r, dessin(c, r), f, u)
            pl.paste(main_au_repos(fabrique, n, pas).convert(pl.mode), (200 + j * 930, y))
    return pl


RETENUES = [(cle, spec, r, c) for cle, spec, r, c in K.CARTES] + [("concentration", P.DONNEES["concentration"], 2, ("concentration", None))]


def planche_retenu():
    pl, d = M.planche(2500, 560, "Retenu le 18/12 : les chatons (C) et le coin brûlé (U2)",
                      "Le haut du cadre sertit chaque icône de coût ; une carte à usage unique a le coin haut droit brûlé ; plus de texte de type. Taille en main levée, en 1080p.")
    libelles(d, K.NOMS_CARTES + ["Concentration · 0 mana, usage unique"], 230, 380)
    for j, (cle, spec, r, c) in enumerate(RETENUES):
        P.coller(pl, P.reduire(carte(spec, r, dessin(c, r), h_sertis, u_coin_brule), 1.188), 110 + j * 380, 220)
    return pl


def exporter():
    for cle, spec, r, c in RETENUES:
        os.makedirs(os.path.join(HERE, "cartes"), exist_ok=True)
        carte(spec, r, dessin(c, r), h_sertis, u_coin_brule).save(os.path.join(HERE, "cartes", f"retenu_{cle}.png"))
    os.makedirs(os.path.join(HERE, "cartes"), exist_ok=True)
    for lettre, _, _, f in HAUTS:
        for cle, spec, r, c in K.CARTES:
            carte(spec, r, dessin(c, r), f).save(os.path.join(HERE, "cartes", f"haut_{lettre}_{cle}.png"))
    for lettre, _, _, u in USAGES:
        for cle, spec, r, c, _ in CARTES_USAGE:
            carte(spec, r, dessin(c, r), usage=u).save(os.path.join(HERE, "cartes", f"usage_{lettre}_{cle}.png"))


if __name__ == "__main__":
    planche_haut().save(os.path.join(HERE, "haut.png"))
    planche_usage().save(os.path.join(HERE, "usage.png"))
    planche_repos().save(os.path.join(HERE, "repos.png"))
    planche_retenu().save(os.path.join(HERE, "retenu.png"))
    exporter()
