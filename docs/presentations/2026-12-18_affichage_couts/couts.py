"""L'affichage des couts de carte (mana, PV, Armure) : cinq variantes, et la proposition du 18/12 pour comparer.

    python couts.py

Reprend le cadre, les icones et la mise en page retenus le 18/12 (../2026-12-18_icones_et_cadres/planches.py) ;
ecrit couts.png, mains.png et les cartes de la page dans cartes/.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-18_icones_et_cadres"))
import planches as P  # noqa: E402

C, M, U, FP, MG, W, H = P.C, P.M, P.U, P.FP, P.MG, P.W, P.H
R, GRIS = P.R, P.GRIS
CONTOUR = (14, 14, 22)

# --- Les cartes de la planche : les quatre cartes du jeu qui coutent des PV ou de l'Armure en ont inspire trois ----------

CARTES = [
    ("frappe", dict(titre="FRAPPE", type="attack", cout=1, effets=lambda r: [("damage", 6, None)]), 0, ("frappe", "paladin")),
    ("pacte", dict(titre="PACTE DE SANG", type="skill", cout=1, couts=[("pv", 3)], effets=lambda r: [("draw", 2, None)]), 2, None),
    ("sang", dict(titre="SANG VERSÉ", type="attack", cout=0, couts=[("pv", 4)], effets=lambda r: [("damage", 8, None)]), 1, None),
    ("eclat", dict(titre="ÉCLAT DE BOUCLIER", type="attack", cout=1, couts=[("armure", 6)], effets=lambda r: [("damage", 8, None)]), 3, None),
    ("pire", P.DONNEES["pire"], 4, ("frappe", "paladin")),
]
NOMS_CARTES = ["Frappe · 1 mana", "Pacte de sang · 1 mana, 3 PV", "Sang versé · 0 mana, 4 PV", "Éclat de bouclier · 1 mana, 6 Armure", "Le pire cas · 1 mana, 2 PV, 1 Armure"]

# --- Les pieces : le medaillon du 18/12 et une pepite de 5 x 5 ----------------------------------------------------------

RAMPE = {"mana": R["cyan"], "pv": R["rouge"], "armure": R["acier"]}
PEPITE = {
    "mana": ["..x..", ".xxx.", "xxxxx", ".xxx.", "..x.."],
    "pv": ["..x..", ".xxx.", "xxxxx", "xxxxx", ".xxx."],
    "armure": ["xxxxx", "xxxxx", "xxxxx", ".xxx.", "..x.."],
}


def metal(r):
    return P.OR if r >= 3 else P.CADRES[r]["rampe"]


def poseur(fond):
    pix = fond.load()

    def px(x, y, col):  # x, y en pixels de cadre depuis le coin de la carte
        if 0 <= x + MG < fond.width and 0 <= y + MG < fond.height:
            pix[x + MG, y + MG] = col + (255,)
    return px


def medaillon(px, r, ressource, cx, cy, s=1.0):
    """Le medaillon du 18/12, a l'echelle s : contour, cerclage de la matiere du cadre, interieur sombre."""
    met, contour = metal(r), P.CADRES[r]["contour"]
    e = int(8 * s) + 2
    for y in range(int(cy) - e, int(cy) + e + 1):
        for x in range(int(cx) - e, int(cx) + e + 1):
            n = P.niveau_medaillon(ressource, (x + 0.5 - cx) / s, (y + 0.5 - cy) / s)
            if n is not None:
                px(x, y, contour if n == 0 else (met[2] if (x - cx) + (y - cy) < 0 else met[1]) if n == 1 else P.INTERIEUR[ressource])


def pepite(px, ressource, x0, y0):
    """Une pepite de 5 x 5 et son contour : la lumiere en haut a gauche, comme les icones."""
    forme = PEPITE[ressource]
    dedans = {(x, y) for y, rang in enumerate(forme) for x, ch in enumerate(rang) if ch == "x"}
    ra = RAMPE[ressource]
    for x, y in dedans:
        haut, gauche = (x, y - 1) not in dedans, (x - 1, y) not in dedans
        bas, droite = (x, y + 1) not in dedans, (x + 1, y) not in dedans
        t = 2 if (haut or gauche) and not (bas and droite) else 0 if (bas or droite) else 1
        px(x0 + x, y0 + y, ra[t])
    px(x0 + min(x for x, y in dedans if y == min(yy for _, yy in dedans)), y0 + min(y for _, y in dedans), ra[3])
    for y in range(-1, 6):
        for x in range(-1, 6):
            if (x, y) not in dedans and any((x + dx, y + dy) in dedans for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px(x0 + x, y0 + y, CONTOUR)


# --- Les variantes : chacune pose ses pieces sur le cadre et dit ou ecrire les chiffres ----------------------------------
# Un chiffre : (ressource, nombre, x, y en pixels de cadre depuis le coin de la carte, taille de police).


def v_aujourdhui(px, r, couts):
    """Le 18/12 : les medaillons empiles dans le coin haut gauche."""
    chiffres = []
    for k, (res, n) in enumerate(couts):
        medaillon(px, r, res, 3.5, 3.5 + 13 * k)
        chiffres.append((res, n, 3.5, 3.5 + 13 * k, 11))
    return dict(chiffres=chiffres)


def v_grappe(px, r, couts):
    """A : le mana dans le coin ; les PV et l'Armure, plus petits, accroches a lui : dessous, puis a droite."""
    medaillon(px, r, "mana", 3.5, 3.5)
    chiffres = [("mana", couts[0][1], 3.5, 3.5, 11)]
    for (res, n), (cx, cy) in zip(couts[1:], ((3.0, 14.0), (14.0, 3.0))):
        medaillon(px, r, res, cx, cy, 0.85)
        chiffres.append((res, n, cx, cy + (0.6 if res == "pv" else -0.2), 9.5))
    return dict(chiffres=chiffres)


def v_plaque(px, r, couts):
    """B : une plaque dans le bandeau du titre, a gauche : une pepite et son chiffre par cout ; le titre prend la place qui reste."""
    met, contour = metal(r), P.CADRES[r]["contour"]
    larg = 2 + 12 * len(couts)
    x0, y0, x1, y1 = 2, 2, 2 + larg, 14
    for y in range(y0, y1):
        for x in range(x0, x1):
            bord = x in (x0, x1 - 1) or y in (y0, y1 - 1)
            reflet = x == x0 + 1 or y == y0 + 1
            px(x, y, contour if bord else met[2] if reflet else (16, 14, 22))
    chiffres = []
    for k, (res, n) in enumerate(couts):
        xk = x0 + 2 + 12 * k
        pepite(px, res, xk, y0 + 4)
        chiffres.append((res, n, xk + 8.5, y0 + 6.5, 9.5))
    return dict(chiffres=chiffres, titre_x=(x1 + W - 3) / 2, titre_larg=W - 3 - x1)


def v_partage(px, r, couts):
    """C : le mana a gauche, ce que la carte sacrifie (PV, Armure) a droite, en miroir."""
    medaillon(px, r, "mana", 3.5, 3.5)
    chiffres = [("mana", couts[0][1], 3.5, 3.5, 11)]
    for k, (res, n) in enumerate(couts[1:]):
        medaillon(px, r, res, W - 4.5, 3.5 + 13 * k)
        chiffres.append((res, n, W - 4.5, 3.5 + 13 * k, 11))
    return dict(chiffres=chiffres)


def v_bas(px, r, couts):
    """D : tous les couts en rangee, a cheval sur le bas du cadre, sous le type."""
    chiffres = []
    pas = 14
    xa = W / 2 - (len(couts) - 1) * pas / 2
    for k, (res, n) in enumerate(couts):
        cx = xa + k * pas
        medaillon(px, r, res, cx, H - 0.5)
        chiffres.append((res, n, cx, H - 0.5, 11))
    return dict(chiffres=chiffres)


def v_pepites(px, r, couts):
    """E : pas de chiffre ; une pepite par point de cout, a cheval sur le bord gauche, de haut en bas."""
    y = 2
    for res, n in couts:
        for _ in range(n):
            pepite(px, res, -2, y)
            y += 6
        if n:
            y += 2
    return dict(chiffres=[])

def rangee(px, couts, x, y, dx=6, dy=0, ecart=2):
    """Les pepites des couts mis bout a bout depuis (x, y), un groupe par ressource ; rend la case suivante."""
    for res, n in couts:
        for _ in range(n):
            pepite(px, res, x, y)
            x, y = x + dx, y + dy
        if n:
            x, y = x + (ecart if dx else 0), y + (ecart if dy else 0)
    return x, y


def largeur(couts, ecart=2):
    groupes = [n for _, n in couts if n]
    return 6 * sum(groupes) + ecart * (len(groupes) - 1) - 1


def v_haut_centre(px, r, couts):
    """F : les pepites en rangee, a cheval sur le haut du cadre, centrees a la place de la gemme."""
    rangee(px, couts, round(W / 2 - largeur(couts) / 2), -2)
    return dict(chiffres=[])


v_haut_centre.gemme = False


def v_haut_gauche(px, r, couts):
    """G : les pepites en rangee, a cheval sur le haut du cadre, depuis le coin gauche."""
    rangee(px, couts, 1, -2)
    return dict(chiffres=[])


def v_coin(px, r, couts):
    """H : le mana le long du haut depuis le coin, ce que la carte sacrifie le long du bord gauche, dessous."""
    rangee(px, couts[:1], 1, -2)
    rangee(px, couts[1:], -2, 5 if couts[0][1] else 1, dx=0, dy=6)
    return dict(chiffres=[])


ICONE_RESSOURCE = {"mana": "gain_mana", "pv": "cost:hp", "armure": "armor"}


def v_icones_coin(px, r, couts):
    """G2 : la rangee de G, une icone de la ressource par point de cout, a l'echelle des runes (12 unites)."""
    icones, x = [], 2
    for res, n in couts:
        for _ in range(n):
            icones.append((ICONE_RESSOURCE[res], x, -6))
            x += 12
        if n:
            x += 3
    return dict(chiffres=[], icones=icones)

VARIANTES = [
    ("18/12", "Aujourd'hui (18/12)", "Les médaillons empilés dans le coin haut gauche, à cheval sur le cadre.", v_aujourdhui),
    ("A", "En grappe", "Le mana reste dans le coin ; les PV et l'Armure, plus petits, s'accrochent à lui, dessous puis à droite.", v_grappe),
    ("B", "Une plaque dans le bandeau", "Une plaque de la matière du cadre, à gauche du titre : une pépite et son chiffre par coût.", v_plaque),
    ("C", "Mana à gauche, sacrifice à droite", "Ce que la carte dépense d'un côté, ce qu'elle coûte au héros de l'autre, en miroir.", v_partage),
    ("D", "En rangée, en bas", "Tous les coûts à cheval sur le bas du cadre, centrés sous le type de la carte.", v_bas),
    ("E", "Des pépites, sans chiffre", "Une pépite par point de coût, le long du bord gauche : on compte au lieu de lire. Un coût nul ne montre rien.", v_pepites),
    ("F", "Pépites en haut, au centre", "D et E réunis : les pépites en rangée, à cheval sur le haut du cadre, à la place de la gemme.", v_haut_centre),
    ("G", "Pépites en haut, depuis le coin", "D et E réunis : la même rangée, partie du coin gauche, la part de la carte qu'aucune voisine ne recouvre.", v_haut_gauche),
    ("H", "Pépites en équerre", "Le mana le long du haut depuis le coin ; les PV ou l'Armure le long du bord gauche, juste dessous.", v_coin),
    ("G2", "G, avec les icônes", "Le placement de G, retenu ; une icône de la ressource par point de coût au lieu d'une pépite : le cristal de mana, la goutte de PV, le bouclier d'Armure.", v_icones_coin),
]


def carte(spec, r, dessin, variante):
    """Une carte du 18/12 dont les couts sont poses par la variante."""
    couts = [("mana", spec["cout"])] + spec.get("couts", [])
    vide = dessin is None
    fond = P.cadre(r, spec["type"], vide, medaillons=False, gemme_haut=getattr(variante, "gemme", True))
    pose = variante(poseur(fond), r, couts)
    im = fond.resize((fond.width * FP * U, fond.height * FP * U), Image.NEAREST)
    d = ImageDraw.Draw(im)
    o = MG * FP
    cx = o + 70
    tx = o + pose.get("titre_x", W / 2) * FP
    police = 10.5
    if "titre_larg" in pose:  # le titre se resserre pour tenir dans la place laissee par la plaque
        while police > 6 and d.textlength(spec["titre"], font=C.f("seguibl.ttf", police)) / U + 0.5 * len(spec["titre"]) > pose["titre_larg"] * FP - 4:
            police -= 0.5
    C.texte_espace(d, tx * U, (o + 10) * U, spec["titre"], C.f("seguibl.ttf", police), (255, 255, 255), 0.5)
    x0, y0, x1, y1 = (v * FP + o for v in P.FEN)
    if vide:
        ic = P.icone(spec["effets"](r)[0][0])
        ic = ic.resize((ic.width * 8 * U, ic.height * 8 * U), Image.NEAREST)
        ic = Image.blend(Image.new("RGBA", ic.size, (0, 0, 0, 0)), ic, 0.16)
        im.alpha_composite(ic, (round((x0 + x1) / 2 * U - ic.width / 2), round((y0 + y1) / 2 * U - ic.height / 2)))
    else:
        im.paste(dessin.resize(((x1 - x0) * U, (y1 - y0) * U), Image.NEAREST), (x0 * U, y0 * U))
    rs = spec.get("runes", [])
    if spec.get("usage"):
        C.badge_usage(d, cx, y1 - 15 - (8 if rs else 0))
    for i, cle_rune in enumerate(rs):
        ic = P.icone(cle_rune).resize((12 * U, 12 * U), Image.NEAREST)
        im.alpha_composite(ic, (round((cx - (len(rs) * 13 - 1) / 2 + i * 13) * U), round((y1 - 6) * U)))
    liste = spec["effets"](r)
    bas = o + pose.get("type_y", 177)
    P.effets(im, d, cx, (y1 + (7 if rs else 1) + bas - 4) / 2 - (5 if any(e[2] for e in liste) else 0), liste)
    for cle_icone, x, y in pose.get("icones", []):
        im.alpha_composite(P.icone(cle_icone).resize((12 * U, 12 * U), Image.NEAREST), ((o + x) * U, (o + y) * U))
    for res, n, x, y, taille in pose["chiffres"]:
        d.text(((x + MG) * FP * U, (y + MG) * FP * U), str(n), font=C.f("segoeuib.ttf", taille), fill=P.CHIFFRE[res], anchor="mm")
    C.type_(d, spec, cx, bas, C.FOND[spec["type"]])
    return im


def dessin_de(c, r):
    return C.art(c[0], c[1], r) if c else None


def planche():
    pl, d = M.planche(2500, 230 + 300 * len(VARIANTES), "L'affichage des coûts · cinq variantes, D et E en haut, puis G avec les icônes",
                      "Le mana, les PV et l'Armure qu'une carte coûte, sur le cadre retenu le 18/12. Chaque carte à sa taille en main levée, en 1080p (× 1,19).")
    for j, nom in enumerate(NOMS_CARTES):
        for n, t in enumerate(nom.split(" · ")):
            M.leg(d, 520 + j * 400, 140 + n * 26, t, n == 0, (255, 255, 255) if n == 0 else GRIS, 19 if n == 0 else 17)
    for i, (lettre, nom, quoi, f) in enumerate(VARIANTES):
        y = 200 + i * 300
        d.text((40, y + 70), lettre, font=M.font("segoeuib.ttf", 34), fill=(255, 200, 70) if i else GRIS)
        lignes = P_couper(d, nom, 250, 19)
        for n, t in enumerate(lignes):
            d.text((40, y + 120 + n * 24), t, font=M.font("segoeuib.ttf", 19), fill=(255, 255, 255))
        for j, (cle, spec, r, c) in enumerate(CARTES):
            im = carte(spec, r, dessin_de(c, r), f)
            P.coller(pl, P.reduire(im, 1.188), 400 + j * 400, y)
    return pl


# --- La main au repos en 1080p : l'eventail de lib/game/systems/hand_geometry.dart (restingHandPoses) ----------------

ECRAN_L, ECRAN_H = 1920, 1080
CARTE_REPOS = 1.188 * 0.8  # handCardScaleFor(1080) x restingHandScale
MAINS = [("5 cartes", 5, 0.08), ("10 cartes, l'éventail le plus serré", 10, 0.04)]


def main_au_repos(f, n, pas, bande=(510, 1410, 150)):
    """Le bas d'un ecran 1080p : n cartes au repos, chacune recouvrant la droite de la precedente."""
    ecran = Image.new("RGBA", (ECRAN_L, ECRAN_H), (24, 22, 30, 255))
    rayon = 1.5 * ECRAN_H * 0.8
    s = CARTE_REPOS * 140 / (W * FP * U)
    for i in range(n):
        cle, spec, r, c = CARTES[i % len(CARTES)]
        im = carte(spec, r, dessin_de(c, r), f)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        a = (i - (n - 1) / 2) * pas
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        x = ECRAN_L / 2 + rayon * math.sin(a)
        y = ECRAN_H + rayon - rayon * math.cos(a)
        ecran.alpha_composite(im, (round(x - im.width / 2), round(y - im.height / 2)))
    x0, x1, h = bande
    return ecran.crop((x0, ECRAN_H - h, x1, ECRAN_H))


def planche_mains():
    retenues = [v for v in VARIANTES if v[0] in ("18/12", "E", "F", "G", "H", "G2")]
    pl, d = M.planche(2060, 230 + 200 * len(retenues), "La main au repos · où les coûts restent visibles",
                      "Le bas d'un écran 1080p, à taille réelle : la main rangée ne montre que le haut des cartes, et chaque carte cache la droite de la précédente.")
    for j, (nom, _, _) in enumerate(MAINS):
        M.leg(d, 200 + j * 930 + 450, 150, nom, True, (255, 255, 255), 19)
    for i, (lettre, nom, _, f) in enumerate(retenues):
        y = 190 + i * 200
        d.text((40, y + 30), lettre, font=M.font("segoeuib.ttf", 34), fill=(255, 200, 70) if lettre != "18/12" else GRIS)
        for k, t in enumerate(P_couper(d, nom, 140, 16)):
            d.text((40, y + 80 + k * 20), t, font=M.font("segoeuib.ttf", 16), fill=(255, 255, 255))
        for j, (_, n, pas) in enumerate(MAINS):
            pl.paste(main_au_repos(f, n, pas).convert(pl.mode), (200 + j * 930, y))
    return pl


def P_couper(d, texte, larg, taille):
    lignes, ligne = [], ""
    for m in texte.split():
        if d.textlength((ligne + " " + m).strip(), font=M.font("segoeuib.ttf", taille)) > larg:
            lignes.append(ligne)
            ligne = m
        else:
            ligne = (ligne + " " + m).strip()
    return lignes + [ligne]


def exporter():
    os.makedirs(os.path.join(HERE, "cartes"), exist_ok=True)
    for lettre, _, _, f in VARIANTES:
        for cle, spec, r, c in CARTES:
            carte(spec, r, dessin_de(c, r), f).save(os.path.join(HERE, "cartes", f"{lettre.replace('/', '')}_{cle}.png"))


if __name__ == "__main__":
    planche().save(os.path.join(HERE, "couts.png"))
    planche_mains().save(os.path.join(HERE, "mains.png"))
    exporter()
