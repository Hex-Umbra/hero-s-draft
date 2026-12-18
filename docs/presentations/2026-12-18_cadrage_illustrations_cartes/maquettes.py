"""Les maquettes des quatre questions visibles du cadrage des illustrations de cartes (Q3, Q4, Q5, Q8).

    python maquettes.py

La carte d'aujourd'hui est redessinee a partir du code (card_renderer.dart, card_text_renderer.dart pour le combat,
ui_card.dart pour la carte de Flutter) : memes couleurs, memes tailles de police, memes positions, avec Segoe UI et les
icones Material du SDK. C'est une approximation : l'interlignage et la crenelure du texte different un peu du jeu.
Les dessins sont ceux valides le 17/12 (../2026-12-17_<carte>_serie/).
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-16_echelle_pixel_cartes"))

import maquettes as M  # noqa: E402
import pilot_cards  # noqa: E402

U = 4
CW, CH = 140, 196
MARGE = 10  # les medaillons de cout depassent du coin
ICONES = pilot_cards.ICONS
DOSSIER = os.path.join(HERE, "..")

FOND = {"attack": (0x4A, 0x1D, 0x1D), "skill": (0x15, 0x2A, 0x4A), "power": (0x45, 0x32, 0x15)}
TYPE = {"attack": ((0xFF, 0x52, 0x52), "ATTAQUE"), "skill": ((0x44, 0x8A, 0xFF), "COMPÉTENCE"), "power": ((0xFF, 0xC1, 0x07), "POUVOIR")}
RARETE = [(0xB3, 0xB3, 0xB3), (0x69, 0xF0, 0xAE), (0x44, 0x8A, 0xFF), (0xE0, 0x40, 0xFB), (0xFF, 0xAB, 0x40)]  # white70, greenAccent... de getRarityColor
PALIERS = ["commune", "peu_commune", "rare", "epique", "legendaire"]
CYAN, ROUGE_PV, GRIS_ARMURE = (0x18, 0xFF, 0xFF), (0xFF, 0x52, 0x52), (0xB0, 0xBE, 0xC5)
DEGAT, ARMURE, PIOCHE, FEU, TIMER, GOUTTE = 0xF7CD, 0xF016B, 0xF01E8, 0xF86B, 0xF44A, 0xF03B4
ROUGE, BLEU, AMBRE, ORANGE = (0xFF, 0x52, 0x52), (0x44, 0x8A, 0xFF), (0xFF, 0xC1, 0x07), (0xFF, 0xAB, 0x40)
RUNES = ["🔥", "❄️", "⚡", "🔨", "🧭", "✨", "💧", "🔁", "💥"]

CARTES = {
    "frappe": dict(titre="FRAPPE", type="attack", cout=1, effets=lambda r: [(DEGAT, ROUGE, [6, 7, 8, 10, 12][r], None)]),
    "defense": dict(titre="DÉFENSE", type="skill", cout=1, effets=lambda r: [(ARMURE, BLEU, [5, 6, 7, 8, 10][r], None)]),
    "concentration": dict(titre="CONCENTRATION", type="skill", cout=0, usage=True, effets=lambda r: [(PIOCHE, AMBRE, 2, None)]),
    "frappe_lourde": dict(titre="FRAPPE LOURDE", type="attack", cout=2, effets=lambda r: [(DEGAT, ROUGE, 12, None)]),
    "attaque_rapide": dict(titre="ATTAQUE RAPIDE", type="attack", cout=1, effets=lambda r: [(DEGAT, ROUGE, 3, None), (PIOCHE, AMBRE, 1, None)]),
}
PIRE = dict(titre="FRAPPE", type="attack", cout=1, usage=True, runes=RUNES, couts=[("pv", 2), ("armure", 1)],
            effets=lambda r: [(DEGAT, ROUGE, 15, None), (FEU, ORANGE, 3, 2)])


def f(nom, taille):
    return ImageFont.truetype(ICONES if nom == "icones" else f"C:/Windows/Fonts/{nom}", round(taille * U))


def art(carte, classe, r):
    nom = "concentration" if carte == "concentration" else f"{carte}_{classe}"
    return Image.open(os.path.join(DOSSIER, f"2026-12-17_{nom}_serie", f"{nom}_{PALIERS[r]}.png")).convert("RGB")


def alpha(c, a, fond):
    return tuple(round(x * a + y * (1 - a)) for x, y in zip(c, fond))


def texte_espace(d, xc, y, t, police, couleur, espace):
    """Un texte centre en xc, avec l'espacement des lettres de Flutter (letterSpacing)."""
    largeur = sum(d.textlength(ch, font=police) for ch in t) + espace * U * (len(t) - 1)
    x = xc - largeur / 2
    for ch in t:
        d.text((x, y), ch, font=police, fill=couleur)
        x += d.textlength(ch, font=police) + espace * U


def medaillon(d, cx, cy, r, ressource, n, taille=11, icone=17):
    c = {"mana": CYAN, "pv": ROUGE_PV, "armure": GRIS_ARMURE}[ressource]
    fond = (0x0D, 0x1B, 0x2A)
    d.ellipse([(cx - r) * U, (cy - r) * U, (cx + r) * U, (cy + r) * U], fill=fond, outline=alpha(c, 0.8, fond), width=round(1.5 * U))
    if ressource != "mana":
        d.text((cx * U, cy * U), chr(GOUTTE if ressource == "pv" else ARMURE), font=f("icones", icone), fill=alpha(c, 0.25, fond), anchor="mm")
    d.text((cx * U, cy * U), str(n), font=f("segoeuib.ttf", taille), fill=c, anchor="mm")


def runes(d, cx, y, emojis, diametre=14.0, par_rangee=5, emoji=8.0, fond=(0, 0, 0)):
    """Les prises de rune, centrees en cx a partir de y ; rend la hauteur occupee."""
    rangs = [emojis[i:i + par_rangee] for i in range(0, len(emojis), par_rangee)]
    pas = diametre + 2
    for k, rang in enumerate(rangs):
        x0 = cx - (len(rang) * pas - 2) / 2
        for i, e in enumerate(rang):
            x, yy = x0 + i * pas + diametre / 2, y + k * pas + diametre / 2
            r = diametre / 2
            d.ellipse([(x - r) * U, (yy - r) * U, (x + r) * U, (yy + r) * U], fill=alpha((0, 0, 0), 0.45, fond), outline=alpha(CYAN, 0.8, fond), width=max(1, round(0.5 * U)))
            try:
                d.text((x * U, yy * U), e, font=f("seguiemj.ttf", emoji), embedded_color=True, anchor="mm")
            except OSError:
                d.text((x * U, yy * U), e, font=f("seguiemj.ttf", emoji), fill=(255, 255, 255), anchor="mm")
    return len(rangs) * pas - 2 if rangs else 0


def badge_usage(d, cx, y, taille=7.0, haut=14.0, rayon=4):
    police = f("seguibl.ttf", taille)
    w = d.textlength("USAGE UNIQUE", font=police) + 12 * U
    d.rounded_rectangle([cx * U - w / 2, y * U, cx * U + w / 2, (y + haut) * U], rayon * U, fill=(0xE0, 0x4E, 0x4E))
    d.text((cx * U, (y + haut / 2) * U), "USAGE UNIQUE", font=police, fill=(255, 255, 255), anchor="mm")


def effets(d, cx, y, liste, fond, icone=19.0, valeur=12.0):
    """La rangee des effets, comme les badges du combat : icone, valeur, separateur, minuteur dessous."""
    fi, fv, fs, ft, fd = f("icones", icone), f("segoeuib.ttf", valeur), f("segoeui.ttf", 15), f("icones", 8), f("segoeuib.ttf", 8)
    items = []
    for cp, c, v, dur in liste:
        items.append((chr(cp), c, f" {v}", dur, d.textlength(chr(cp), font=fi) + d.textlength(f" {v}", font=fv)))
    sep = "  |  "
    total = sum(it[4] for it in items) + d.textlength(sep, font=fs) * (len(items) - 1)
    x = cx * U - total / 2
    for k, (g, c, v, dur, w) in enumerate(items):
        d.text((x, y * U), g, font=fi, fill=c, anchor="lt")
        d.text((x + d.textlength(g, font=fi), (y + icone / 2) * U), v, font=fv, fill=(255, 255, 255), anchor="lm")
        if dur:
            t = chr(TIMER) + f" {dur}"
            d.text((x + w / 2, (y + icone + 6) * U), t[0], font=ft, fill=alpha((255, 255, 255), 0.6, fond), anchor="rm")
            d.text((x + w / 2, (y + icone + 6) * U), t[1:], font=fd, fill=alpha((255, 255, 255), 0.6, fond), anchor="lm")
        x += w
        if k < len(items) - 1:
            d.text((x, (y + icone / 2) * U), sep, font=fs, fill=alpha((255, 255, 255), 0.24, fond), anchor="lm")
            x += d.textlength(sep, font=fs)


def hauteur_effets(liste, icone=19.0):
    return icone + (12 if any(e[3] for e in liste) else 0)


def toile(w=CW, h=CH):
    im = Image.new("RGBA", ((w + 2 * MARGE) * U, (h + 2 * MARGE) * U), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def corps(d, spec, bordure, w=CW, h=CH, rayon=12, trait=1.5):
    fond = FOND[spec["type"]]
    d.rounded_rectangle([MARGE * U, MARGE * U, (MARGE + w) * U - 1, (MARGE + h) * U - 1], rayon * U, fill=fond, outline=alpha(bordure, 0.5, fond), width=round(trait * U))
    return fond


def actuelle(spec, r, rarete_affichee=0):
    """La carte de combat d'aujourd'hui (card_renderer.dart et card_text_renderer.dart). Sa bordure prend la rarete du
    JSON, commune pour toutes les cartes : rarete_affichee=0 reproduit le jeu."""
    im, d = toile()
    fond = corps(d, spec, RARETE[rarete_affichee])
    ox, cx = MARGE, MARGE + CW / 2
    y = MARGE + 10
    texte_espace(d, cx * U, y * U, spec["titre"], f("seguibl.ttf", 10.5), (255, 255, 255), 0.5)
    y += 14 + 6
    d.line([((cx - 20) * U, y * U), ((cx + 20) * U, y * U)], fill=alpha(TYPE[spec["type"]][0], 0.3, fond), width=round(1.5 * U))
    y += 1.5 + 6
    h = runes(d, cx, y, spec.get("runes", []), fond=fond)
    y += (h + 6) if h else 6
    if spec.get("usage"):
        badge_usage(d, cx, y)
    bas_entete = y + (14 + 6 if spec.get("usage") else 0)
    liste = spec["effets"](r)
    he = hauteur_effets(liste)
    effets(d, cx, max(bas_entete, MARGE + CH / 2 - he / 2 + 5), liste, fond)
    medaillons(d, spec, ox)
    type_(d, spec, cx, MARGE + 175, fond)
    return im


def medaillons(d, spec, ox, y0=6, pas=26, r=12):
    medaillon(d, ox + 6, MARGE + y0, r, "mana", spec["cout"])
    y = y0 + pas
    for ressource, n in spec.get("couts", []):
        medaillon(d, ox + 6, MARGE + y, r, ressource, n)
        y += pas


def type_(d, spec, cx, y, fond, taille=7.0):
    c, label = TYPE[spec["type"]]
    texte_espace(d, cx * U, y * U, label, f("segoeuib.ttf", taille), alpha(c, 0.7, fond), 1.0)


FEN = (10, 34, 130, 130)


def fenetre(spec, r, dessin, runes_place="petites", rarete_affichee=None, vide=False):
    """La carte de combat avec la fenetre de 120 x 96. runes_place : 'haut' (les prises d'aujourd'hui, posees sur le
    haut du dessin) ou 'petites' (une seule rangee de petites prises, a cheval sur le bas de la fenetre)."""
    im, d = toile()
    fond = corps(d, spec, RARETE[r if rarete_affichee is None else rarete_affichee])
    cx = MARGE + CW / 2
    texte_espace(d, cx * U, (MARGE + 10) * U, spec["titre"], f("seguibl.ttf", 10.5), (255, 255, 255), 0.5)
    x0, y0, x1, y1 = (MARGE + v for v in FEN)
    d.rectangle([(x0 - 1) * U, (y0 - 1) * U, (x1 + 1) * U - 1, (y1 + 1) * U - 1], fill=alpha(TYPE[spec["type"]][0], 0.35, fond))
    if vide:
        d.rectangle([x0 * U, y0 * U, x1 * U - 1, y1 * U - 1], fill=alpha((0, 0, 0), 0.35, fond))
        d.text(((x0 + x1) / 2 * U, (y0 + y1) / 2 * U), chr(DEGAT if spec["type"] == "attack" else ARMURE), font=f("icones", 54), fill=alpha(TYPE[spec["type"]][0], 0.18, alpha((0, 0, 0), 0.35, fond)), anchor="mm")
    else:
        im.paste(dessin.resize(((x1 - x0) * U, (y1 - y0) * U), Image.NEAREST), (x0 * U, y0 * U))
    rs = spec.get("runes", [])
    if runes_place == "haut":
        runes(d, cx, y0 + 3, rs, fond=(30, 30, 40))
    if spec.get("usage"):
        badge_usage(d, cx, y1 - 15 - (6 if rs and runes_place == "petites" else 0))
    if rs and runes_place == "petites":
        runes(d, cx, y1 - 5, rs, diametre=10, par_rangee=9, emoji=6, fond=(30, 30, 40))
    liste = spec["effets"](r)
    haut_bande = y1 + (7 if rs and runes_place == "petites" else 2)
    effets(d, cx, (haut_bande + MARGE + 173) / 2 - hauteur_effets(liste) / 2, liste, fond)
    medaillons(d, spec, MARGE)
    type_(d, spec, cx, MARGE + 177, fond)
    return im


def reduire(im, e):
    return im.resize((round(im.width * e / U), round(im.height * e / U)), Image.LANCZOS)


def coller(planche, im, x, y):
    planche.paste(im, (round(x), round(y)), im)


# --- Q3 -------------------------------------------------------------------------------------------------------------


def q3():
    pl, d = M.planche(2500, 1200, "Q3 · La carte de combat avec une fenêtre",
                      "La Frappe du Paladin, légendaire. Aujourd'hui, puis deux places pour les runes. En haut une carte simple, en bas le pire cas : 9 runes, Usage unique, 3 coûts, 2 effets.")
    simple = dict(CARTES["frappe"], usage=False)
    colonnes = [("Aujourd'hui", lambda s: actuelle(s, 4)),
                ("A · les runes sur le haut du dessin", lambda s: fenetre(s, 4, art("frappe", "paladin", 4), "haut")),
                ("B · une rangée de petites runes, au bas de la fenêtre", lambda s: fenetre(s, 4, art("frappe", "paladin", 4), "petites"))]
    for c, (nom, rendu) in enumerate(colonnes):
        x = 60 + c * 820
        M.leg(d, x + 380, 145, nom, True, taille=24)
        for k, spec in enumerate((simple, PIRE)):
            im = rendu(spec)
            coller(pl, reduire(im, 2.0), x, 190 + k * 480)
            coller(pl, reduire(im, 1.188), x + 340, 190 + k * 480 + 70)
            coller(pl, reduire(im, 0.95), x + 540, 190 + k * 480 + 110)
    M.leg(d, 1250, 1150, "Chaque carte : en grand (× 2), puis à sa taille en 1080p, main levée (× 1,19) et au repos (× 0,95).", False, (176, 176, 190), 20)
    return pl


# --- Q4 -------------------------------------------------------------------------------------------------------------


def main(cartes, e, ecart):
    """Une main en eventail leger, a l'echelle e."""
    w = round((CW + 2 * MARGE) * e)
    out = Image.new("RGBA", (w + ecart * (len(cartes) - 1) + 80, round((CH + 2 * MARGE) * e) + 80), (0, 0, 0, 0))
    n = len(cartes)
    for i, im in enumerate(cartes):
        a = (i - (n - 1) / 2) * -4
        im = reduire(im, e).rotate(a, Image.BICUBIC, expand=True)
        out.paste(im, (40 + i * ecart, 40 + round(abs(i - (n - 1) / 2) ** 2 * 6 * e)), im)
    return out


def q4():
    pl, d = M.planche(2500, 1480, "Q4 · Les cartes sans dessin, dans la même main",
                      "Trois cartes dessinées (Paladin, rare) et deux sans dessin. Aujourd'hui, A : elles gardent leur mise en page, B : elles prennent la nouvelle, fenêtre vide.")
    avec = [lambda **k: fenetre(CARTES["frappe"], 2, art("frappe", "paladin", 2), **k),
            lambda **k: fenetre(CARTES["defense"], 2, art("defense", "paladin", 2), **k),
            lambda **k: fenetre(CARTES["concentration"], 2, art("concentration", None, 2), **k)]
    sans = [CARTES["frappe_lourde"], CARTES["attaque_rapide"]]
    lignes = [("Aujourd'hui", [actuelle(CARTES[k], 2) for k in ("frappe", "defense", "concentration")] + [actuelle(s, 0) for s in sans]),
              ("A · les autres gardent leur mise en page", [g() for g in avec] + [actuelle(s, 0) for s in sans]),
              ("B · toutes prennent la fenêtre", [g() for g in avec] + [fenetre(s, 0, None, vide=True) for s in sans])]
    for k, (nom, cartes) in enumerate(lignes):
        y = 140 + k * 440
        M.leg(d, 240, y + 180, nom, True, taille=22)
        coller(pl, main([cartes[i] for i in (0, 3, 1, 4, 2)], 1.188, 150), 470, y)
        coller(pl, main([cartes[i] for i in (0, 3, 1, 4, 2)], 0.95, 120), 1450, y + 50)
    M.leg(d, 1250, 1440, "À gauche la main levée en 1080p (× 1,19), à droite au repos (× 0,95). Les cartes sont mêlées : dessinée, sans dessin, dessinée...", False, (176, 176, 190), 20)
    return pl


# --- Q5 -------------------------------------------------------------------------------------------------------------

UW, UH = 140, 220  # une UiCard de 140 de large, au format 70:110 (le deck en montre de 100 a 200)


def ui_corps(spec, r):
    im, d = toile(UW, UH)
    fond = corps(d, spec, RARETE[r], UW, UH, trait=2)
    return im, d, fond, MARGE + UW / 2


def ui_actuelle(spec, r):
    """La carte de Flutter d'aujourd'hui (ui_card.dart) : sa bordure prend bien la rarete de la carte."""
    im, d, fond, cx = ui_corps(spec, r)
    y = MARGE + 10
    texte_espace(d, cx * U, y * U, spec["titre"], f("seguibl.ttf", 9), (255, 255, 255), 0.5)
    y += 12 + 3
    d.line([((cx - 15) * U, y * U), ((cx + 15) * U, y * U)], fill=alpha(TYPE[spec["type"]][0], 0.3, fond), width=round(1.5 * U))
    y += 1.5 + 3
    h = runes(d, cx, y, spec.get("runes", []), diametre=10, emoji=7, fond=fond)
    y += h + 3
    if spec.get("usage"):
        badge_usage(d, cx, y, taille=6, haut=10, rayon=3)
    haut = MARGE + (52 if spec.get("usage") else 40)
    liste = spec["effets"](r)
    effets(d, cx, (haut + MARGE + UH - 22) / 2 - hauteur_effets(liste) / 2, liste, fond, valeur=12)
    type_(d, spec, cx, MARGE + UH - 6 - 8, fond, taille=6)
    medaillon(d, MARGE + 6, MARGE + 6, 15, "mana", spec["cout"], taille=12, icone=20)
    return im


def ui_fenetre(spec, r, dessin):
    """A : la meme image, la fenetre a la largeur de la carte (124 x 99), le texte compact dessous."""
    im, d, fond, cx = ui_corps(spec, r)
    texte_espace(d, cx * U, (MARGE + 9) * U, spec["titre"], f("seguibl.ttf", 9), (255, 255, 255), 0.5)
    x0, y0 = MARGE + 8, MARGE + 26
    x1, y1 = x0 + 124, y0 + 99
    d.rectangle([(x0 - 1) * U, (y0 - 1) * U, (x1 + 1) * U - 1, (y1 + 1) * U - 1], fill=alpha(TYPE[spec["type"]][0], 0.35, fond))
    im.paste(dessin.resize((124 * U, 99 * U), Image.NEAREST), (x0 * U, y0 * U))
    rs = spec.get("runes", [])
    if spec.get("usage"):
        badge_usage(d, cx, y1 - 13 - (5 if rs else 0), taille=6, haut=10, rayon=3)
    if rs:
        runes(d, cx, y1 - 5, rs, diametre=10, par_rangee=9, emoji=6, fond=(30, 30, 40))
    liste = spec["effets"](r)
    effets(d, cx, (y1 + 6 + MARGE + UH - 18) / 2 - hauteur_effets(liste) / 2, liste, fond, valeur=12)
    type_(d, spec, cx, MARGE + UH - 6 - 8, fond, taille=6)
    medaillon(d, MARGE + 6, MARGE + 6, 15, "mana", spec["cout"], taille=12, icone=20)
    return im


def q5():
    pl, d = M.planche(2500, 1160, "Q5 · La carte du deck, de la boutique et de la forge",
                      "UiCard, au format 70:110. Aujourd'hui (B : pas de dessin), puis A : la même image, la fenêtre à la largeur de la carte, le texte dessous.")
    jeu = [("frappe", "berserker", 3, dict(CARTES["frappe"])), ("defense", "mage", 1, dict(CARTES["defense"])),
           ("concentration", None, 4, dict(CARTES["concentration"])), ("frappe", "paladin", 4, dict(PIRE))]
    for k, (nom, rendu) in enumerate((("Aujourd'hui · B, sans dessin", lambda c, cl, r, s: ui_actuelle(s, r)),
                                      ("A · avec le dessin", lambda c, cl, r, s: ui_fenetre(s, r, art(c, cl, r))))):
        y = 140 + k * 480
        M.leg(d, 1250, y, nom, True, taille=24)
        for i, (c, cl, r, s) in enumerate(jeu):
            im = rendu(c, cl, r, s)
            coller(pl, reduire(im, 1.6), 60 + i * 610, y + 45)
            coller(pl, reduire(im, 1.0), 60 + i * 610 + 290, y + 175)
    M.leg(d, 1250, 1115, "Chaque carte : agrandie (× 1,6), puis à 140 de large, une taille courante du deck en 1080p. Les fenêtres étroites en montrent jusqu'à 100.", False, (176, 176, 190), 20)
    return pl


# --- Q8 -------------------------------------------------------------------------------------------------------------


def q8():
    pl, d = M.planche(2500, 1700, "Q8 · Les cadres de rareté",
                      "La Frappe du Paladin aux cinq raretés. Aujourd'hui en combat, puis A : la bordure d'aujourd'hui, à la bonne rareté, puis B : les cadres en pixel art des maquettes du 17/12.")
    lignes = [("Aujourd'hui", lambda r: actuelle(CARTES["frappe"], r)),
              ("A · la bordure fine, à la rareté de la carte", lambda r: fenetre(CARTES["frappe"], r, art("frappe", "paladin", r))),
              ("B · les cadres des maquettes", lambda r: M.carte("strike_basic", r, image=art("frappe", "paladin", r)))]
    for k, (nom, rendu) in enumerate(lignes):
        y = 150 + k * 510
        d.text((70, y), nom, font=M.font("segoeuib.ttf", 24), fill=(255, 200, 70))
        for r in range(5):
            im = rendu(r)
            e = 1.5 if k < 2 else 1.5 * (CW + 2 * MARGE) / (im.width / U)
            coller(pl, reduire(im, e), 70 + r * 490, y + 40)
            coller(pl, reduire(im, 0.95 * e / 1.5), 70 + r * 490 + 270, y + 170)
            if k == 0:
                M.leg(d, 70 + r * 490 + 200, 112, M.NOMS[r], True, (255, 255, 255), 22)
    M.leg(d, 1250, 1655, "Aujourd'hui, la bordure de combat prend la rareté écrite dans le JSON, commune pour toutes les cartes : une légendaire a la bordure d'une commune.", False, (255, 140, 120), 20)
    return pl


if __name__ == "__main__":
    for nom, faire in (("q3", q3), ("q4", q4), ("q5", q5), ("q8", q8)):
        faire().save(os.path.join(HERE, f"{nom}.png"))
