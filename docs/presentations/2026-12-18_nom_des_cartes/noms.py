"""Le nom de la carte : en haut comme aujourd'hui, seulement au survol, ou en bas a cheval sur le cadre.

    python noms.py

Part de la carte retenue le 18/12 (chatons C, coin brule U2, sans texte de type,
../2026-12-18_haut_du_cadre_usage_unique/cadre_haut.py) ; ecrit noms.png, mains.png et les cartes de la page dans cartes/.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-18_haut_du_cadre_usage_unique"))
import cadre_haut as Hh  # noqa: E402

K, P, C, M = Hh.K, Hh.P, Hh.C, Hh.M
U, FP, MG, W, H, GRIS = P.U, P.FP, P.MG, P.W, P.H, P.GRIS
EX = 12  # la marge ajoutee en haut et en bas : l'etiquette du survol se pose au-dessus de la carte
FEN_HAUTE = (5, 9, 65, 57)  # sans bandeau de titre, la fenetre remonte de 8 pixels de cadre, a la meme taille
POLICE = 10.5


def largeur_nom(texte):
    """La largeur du nom ecrit par C.texte_espace, en unites."""
    d, police = ImageDraw.Draw(Image.new("RGBA", (1, 1))), C.f("seguibl.ttf", POLICE)
    return sum(d.textlength(ch, font=police) for ch in texte) / U + 0.5 * (len(texte) - 1)


def cartouche(px, r, cx, cy, texte):
    """Un cartouche de la matiere du cadre, centre en (cx, cy) pixels de cadre, a la mesure du nom ; rend sa boite."""
    met, contour = K.metal(r), P.CADRES[r]["contour"]
    w = math.ceil(largeur_nom(texte) / FP) + 6
    x0, y0 = round(cx - w / 2), round(cy - 4.5)
    x1, y1 = x0 + w - 1, y0 + 8
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x in (x0, x1)) and (y in (y0, y1)):
                continue
            if x in (x0, x1) or y in (y0, y1) or ((x in (x0 + 1, x1 - 1)) and (y in (y0 + 1, y1 - 1))):
                px(x, y, contour)
            elif x == x0 + 1 or y == y0 + 1:
                px(x, y, met[2])
            elif x == x1 - 1 or y == y1 - 1:
                px(x, y, met[0] if r < 3 else met[1])
            else:
                px(x, y, Hh.CREUX)
    return (x0 + x1 + 1) / 2, (y0 + y1 + 1) / 2


def carte(spec, r, dessin, nom="haut"):
    """La carte retenue ; nom : 'haut' (aujourd'hui), 'aucun', 'survol' (l'etiquette au-dessus) ou 'bas'."""
    couts = [("mana", spec["cout"])] + spec.get("couts", [])
    vide = dessin is None
    fen = P.FEN if nom == "haut" else FEN_HAUTE
    garde, P.FEN = P.FEN, fen
    try:
        base = P.cadre(r, spec["type"], vide, medaillons=False)
    finally:
        P.FEN = garde
    fond = Image.new("RGBA", (base.width, base.height + 2 * EX), (0, 0, 0, 0))
    fond.paste(base, (0, EX))
    pix = fond.load()

    def px(x, y, col):
        if 0 <= x + MG < fond.width and 0 <= y + MG + EX < fond.height:
            pix[x + MG, y + MG + EX] = col + (255,)

    def efface(x, y):
        if 0 <= x + MG < fond.width and 0 <= y + MG + EX < fond.height:
            pix[x + MG, y + MG + EX] = (0, 0, 0, 0)

    pose = Hh.h_sertis(px, r, couts)
    if spec.get("usage"):
        Hh.u_coin_brule(px, efface, r)
    etiquette = None
    if nom == "bas":
        etiquette = cartouche(px, r, W / 2, H - 0.5, spec["titre"])
    elif nom == "survol":
        etiquette = cartouche(px, r, W / 2, -10, spec["titre"])
    im = fond.resize((fond.width * FP * U, fond.height * FP * U), Image.NEAREST)
    d = ImageDraw.Draw(im)
    ox, oy = MG * FP, (MG + EX) * FP
    cx = ox + 70
    if nom == "haut":
        C.texte_espace(d, cx * U, (oy + pose["titre_y"]) * U, spec["titre"], C.f("seguibl.ttf", POLICE), (255, 255, 255), 0.5)
    elif etiquette:
        ex, ey = etiquette
        C.texte_espace(d, (ox + ex * FP) * U, (oy + ey * FP - 7) * U, spec["titre"], C.f("seguibl.ttf", POLICE), (255, 255, 255), 0.5)
    x0, x1 = (v * FP + ox for v in (fen[0], fen[2]))
    y0, y1 = (v * FP + oy for v in (fen[1], fen[3]))
    if vide:
        ic = P.icone(spec["effets"](r)[0][0])
        ic = ic.resize((ic.width * 8 * U, ic.height * 8 * U), Image.NEAREST)
        ic = Image.blend(Image.new("RGBA", ic.size, (0, 0, 0, 0)), ic, 0.16)
        im.alpha_composite(ic, (round((x0 + x1) / 2 * U - ic.width / 2), round((y0 + y1) / 2 * U - ic.height / 2)))
    else:
        im.paste(dessin.resize(((x1 - x0) * U, (y1 - y0) * U), Image.NEAREST), (x0 * U, y0 * U))
    rs = spec.get("runes", [])
    for i, cle_rune in enumerate(rs):
        ic = P.icone(cle_rune).resize((12 * U, 12 * U), Image.NEAREST)
        im.alpha_composite(ic, (round((cx - (len(rs) * 13 - 1) / 2 + i * 13) * U), round((y1 - 6) * U)))
    liste = spec["effets"](r)
    bas = oy + (176 if nom == "bas" else 186)
    P.effets(im, d, cx, (y1 + (7 if rs else 1) + bas - 4) / 2 - (5 if any(e[2] for e in liste) else 0), liste)
    for cle, fx, fy in pose["icones"]:
        im.alpha_composite(P.icone(cle).resize((12 * U, 12 * U), Image.NEAREST), ((ox + fx * FP) * U, (oy + fy * FP) * U))
    return im


NOMS = [
    ("N0", "En haut (aujourd'hui)", "Le nom dans le bandeau du haut, sous les chatons.", "haut"),
    ("N1", "Seulement au survol", "Pas de nom sur la carte ; la fenêtre remonte à la place du bandeau. Le nom apparaît dans un cartouche au-dessus de la carte quand on la survole.", "aucun"),
    ("N2", "En bas, à cheval sur le cadre", "Le nom dans un cartouche de la matière du cadre, à cheval sur le bas ; la fenêtre remonte à la place du bandeau.", "bas"),
]
CARTES = Hh.RETENUES
NOMS_CARTES = K.NOMS_CARTES + ["Concentration · 0 mana, usage unique"]


def planche():
    lignes = NOMS + [("N1", "N1, la carte survolée", "", "survol")]
    pl, d = M.planche(2500, 230 + 330 * len(lignes), "Le nom de la carte",
                      "Sur la carte retenue (chatons, coin brûlé, sans type). Chaque carte à sa taille en main levée, en 1080p (× 1,19) ; la dernière rangée, survolée (× 1,43).")
    Hh.libelles(d, NOMS_CARTES, 425, 360)
    for i, (lettre, nom, _, n) in enumerate(lignes):
        y = 200 + i * 330
        Hh.rang(d, y, lettre, nom, i == 0)
        for j, (cle, spec, r, c) in enumerate(CARTES):
            echelle = 1.43 if n == "survol" else 1.188
            P.coller(pl, P.reduire(carte(spec, r, Hh.dessin(c, r), n), echelle), 330 + j * 360 + (0 if n != "survol" else -20), y - (30 if n == "survol" else 0))
    return pl


def main(fabrique, n, pas, levee, bande=(510, 1410)):
    """Le bas d'un ecran 1080p : l'eventail de hand_geometry.dart, leve (raisedHandPoses) ou au repos (restingHandPoses)."""
    ecran = Image.new("RGBA", (K.ECRAN_L, K.ECRAN_H), (24, 22, 30, 255))
    if levee:
        rayon, cy, s = 1.5 * K.ECRAN_H, K.ECRAN_H + 1.5 * K.ECRAN_H - 0.1185 * K.ECRAN_H, 1.188
    else:
        rayon = 1.5 * K.ECRAN_H * 0.8
        cy, s = K.ECRAN_H + rayon, K.CARTE_REPOS
    s = s * 140 / (W * FP * U)
    for i in range(n):
        im = fabrique(i)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        a = (i - (n - 1) / 2) * pas
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        x = K.ECRAN_L / 2 + rayon * math.sin(a)
        y = cy - rayon * math.cos(a)
        ecran.alpha_composite(im, (round(x - im.width / 2), round(y - im.height / 2)))
    h = 300 if levee else 160
    return ecran.crop((bande[0], K.ECRAN_H - h, bande[1], K.ECRAN_H))


def planche_mains():
    pl, d = M.planche(2060, 230 + 2 * 3 * 250 + 120, "Le nom dans la main",
                      "Le bas d'un écran 1080p, à taille réelle : la main levée (le pointeur dessus) puis la main au repos, à cinq et dix cartes.")
    for j, (nom, _, _) in enumerate(K.MAINS):
        M.leg(d, 200 + j * 930 + 450, 150, nom, True, (255, 255, 255), 19)
    y = 190
    for levee, titre in ((True, "Main levée"), (False, "Main au repos")):
        d.text((40, y), titre, font=M.font("segoeuib.ttf", 24), fill=(255, 255, 255))
        y += 50
        for i, (lettre, nom, _, n) in enumerate(NOMS):
            d.text((40, y + 20), lettre, font=M.font("segoeuib.ttf", 34), fill=GRIS if i == 0 else (255, 200, 70))
            for k, t in enumerate(K.P_couper(d, nom, 140, 16)):
                d.text((40, y + 70 + k * 20), t, font=M.font("segoeuib.ttf", 16), fill=(255, 255, 255))
            for j, (_, cartes_n, pas) in enumerate(K.MAINS):
                def fabrique(k, n=n):
                    cle, spec, r, c = CARTES[k % len(CARTES)]
                    return carte(spec, r, Hh.dessin(c, r), n)
                bande = main(fabrique, cartes_n, pas, levee)
                pl.paste(bande.convert(pl.mode), (200 + j * 930, y))
            y += (320 if levee else 180)
    return pl.crop((0, 0, pl.width, y + 20))


def exporter():
    os.makedirs(os.path.join(HERE, "cartes"), exist_ok=True)
    for lettre, _, _, n in NOMS + [("N1s", "", "", "survol")]:
        for cle, spec, r, c in CARTES:
            carte(spec, r, Hh.dessin(c, r), n).save(os.path.join(HERE, "cartes", f"{lettre}_{cle}.png"))


if __name__ == "__main__":
    planche().save(os.path.join(HERE, "noms.png"))
    planche_mains().save(os.path.join(HERE, "mains.png"))
    exporter()
