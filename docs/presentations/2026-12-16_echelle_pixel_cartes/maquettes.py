"""Les planches de l'echelle tout en pixel art : python maquettes.py (les images peintes retenues sont dans sources/)."""
import os

import paliers as P
from PIL import Image, ImageDraw

import cards
import ladder
import pilot_cards
from styles import fill, font

HERE = P.HERE
U, CW, CH, MARGIN = cards.U, cards.CW, cards.CH, cards.MARGIN
FEN = (10 * U, 34 * U, 130 * U, 130 * U)  # 120 x 96 : 5:4, la ou toutes les grilles tombent juste
FOND = (23, 23, 29)
NOMS = ["Commune", "Peu commune", "Rare", "Épique", "Légendaire"]
# la graine retenue de chaque image peinte
LEGENDAIRE = dict(strike_basic=22, defend_basic=21, fireball=22, heal_potion=21, metallicize=21, concentration=21, demon_form=22)
EPIQUE = dict(strike_basic=22, defend_basic=21, fireball=22, heal_potion=21, metallicize=21, concentration=21, demon_form=21)

DATA = dict(pilot_cards.DATA, strike_basic=dict(title="FRAPPE", type="attack", cost=1, exhaust=False, effects=[(0xF7CD, pilot_cards.RED, [6, 7, 8, 10, 12], None)]))
DATA["strike_basic"]["effects"] = [(DATA["fireball"]["effects"][0][0], pilot_cards.RED, [6, 7, 8, 10, 12], None)]

# le support de chaque palier : encre, voile (teinte ensuite par le type), bordures en blocs de 3 unites
SUPPORT = [
    dict(ink=(36, 52, 130), veil=(242, 235, 214), bords=[(44, 66, 158)]),
    dict(ink=(255, 255, 255), veil=(46, 58, 116), bords=[(20, 16, 40), (120, 136, 200)]),
    dict(ink=(255, 255, 255), veil=(52, 38, 92), bords=[(20, 16, 40), (206, 150, 214)]),
    dict(ink=(255, 255, 255), veil=(10, 38, 58), bords=[(14, 12, 30), (94, 206, 170), (24, 92, 96)]),
    dict(ink=(255, 244, 214), veil=(24, 10, 34), bords=[(60, 28, 10), (255, 208, 92), (168, 96, 26)]),
]


def art(key, palier, variante=None):
    """variante : 'trait' (commune), '64' (epique par le motif), '128' (legendaire)."""
    if palier == 0:
        return P.trait_fin(key) if variante == "trait" else P.commune(key)
    if palier == 1:
        return P.peu_commune(key)
    if palier == 2:
        return P.motif(key, 32, P.CREPUSCULE)
    if palier == 3:
        return P.motif(key, 64) if variante == "64" else P.peint("epique", key, EPIQUE[key], (80, 64), 44)
    return P.peint("legendaire", key, LEGENDAIRE[key], (160, 128) if variante == "128" else (120, 96), 56)


def bordure(im, palier):
    W, H = im.size
    d = ImageDraw.Draw(im)
    p = 3 * U
    for i, c in enumerate(SUPPORT[palier]["bords"]):
        o = i * p if palier else p
        tirets = palier == 0
        for x in range(o + p, W - o - p, p):
            if not tirets or (x // p) % 7:
                d.rectangle([x, o, x + p - 1, o + p // (2 if tirets else 1) - 1], fill=c)
                d.rectangle([x, H - o - p // (2 if tirets else 1), x + p - 1, H - o - 1], fill=c)
        for y in range(o + p, H - o - p, p):
            if not tirets or (y // p) % 9:
                d.rectangle([o, y, o + p // (2 if tirets else 1) - 1, y + p - 1], fill=c)
                d.rectangle([W - o - p // (2 if tirets else 1), y, W - o - 1, y + p - 1], fill=c)
    if palier >= 3:  # les coins ornes : un losange, puis une gemme pour la legendaire
        c1, c2 = (SUPPORT[palier]["bords"][1], (206, 250, 226) if palier == 3 else (226, 60, 60))
        for cx in (p * 2, W - p * 2):
            for cy in (p * 2, H - p * 2):
                r = p * (1 if palier == 3 else 2)
                for k in range(-r + U, r, U):
                    s = r - abs(k)
                    d.rectangle([cx - s, cy + k, cx + s - 1, cy + k + U - 1], fill=c1)
                s = p // 2 if palier == 3 else p - U
                d.rectangle([cx - s, cy - s, cx + s - 1, cy + s - 1], fill=c2)


def titre(im, texte, ink):
    """Le titre en lettres de pixels : ecrit petit, sans lissage, puis agrandi."""
    k = 3
    taille = 13
    W = im.width // k
    while True:
        f = font("consolab.ttf", taille)
        l = Image.new("1", (W, 20), 0)
        d = ImageDraw.Draw(l)
        d.fontmode = "1"
        if d.textlength(texte, font=f) <= W - 44 or taille <= 9:
            break
        taille -= 1
    d.text((W // 2, 10), texte, font=f, fill=1, anchor="mm")
    big = l.convert("L").resize((W * k, 20 * k), Image.NEAREST)
    im.paste(ink, ((im.width - W * k) // 2, 11 * U), big)


def carte(key, palier, variante=None, neutre=False, image=None):
    data, s = DATA[key], SUPPORT[palier]
    label, tcol = pilot_cards.TYPES[data["type"]]
    ink, veil = s["ink"], ladder.mix(s["veil"], tcol, 0.26)
    W, H = CW * U, CH * U
    im = fill(W, H, veil)
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = FEN
    cadre = s["bords"][-1] if palier != 2 else s["bords"][1]
    d.rectangle([x0 - U, y0 - U, x1 + U - 1, y1 + U - 1], fill=cadre)
    im.paste((image or art(key, palier, variante)).resize((x1 - x0, y1 - y0), Image.NEAREST), (x0, y0))
    bordure(im, palier)
    titre(im, data["title"], ink)
    if data["exhaust"]:
        f = font("arialbd.ttf", 7 * U)
        bw = d.textlength("USAGE UNIQUE", font=f) + 12 * U
        d.rectangle([W / 2 - bw / 2, y1 - 13 * U, W / 2 + bw / 2, y1 - 1 * U], fill=(226, 66, 66))
        d.text((W / 2, y1 - 7 * U), "USAGE UNIQUE", font=f, fill=(255, 255, 255), anchor="mm")
    if not neutre:
        pilot_cards._badges(d, data["effects"], palier, ink, veil, 147 * U)
    d.text((W / 2, 176 * U), label, font=font("arialbd.ttf", 7 * U), fill=ink, anchor="ma")
    out = Image.new("RGBA", (W + 2 * MARGIN * U, H + 2 * MARGIN * U), (0, 0, 0, 0))
    m = Image.new("L", (W, H), 255)  # des coins en escalier, pas d'arrondi
    md, p = ImageDraw.Draw(m), 3 * U
    for cx in (0, W - p):
        for cy in (0, H - p):
            md.rectangle([cx, cy, cx + p - 1, cy + p - 1], fill=0)
    out.paste(im.convert("RGBA"), (MARGIN * U, MARGIN * U), m)
    d2 = ImageDraw.Draw(out)
    c, r = (MARGIN + 6) * U, 12 * U
    d2.ellipse([c - r, c - r, c + r, c + r], fill=(13, 27, 42, 255), outline=(24, 255, 255, 255), width=int(1.2 * U))
    d2.text((c, c), str(data["cost"]), font=font("arialbd.ttf", 12 * U), fill=(255, 255, 255, 255), anchor="mm")
    return out


def a_l_echelle(c, e):
    """La carte a l'echelle e du jeu (1,188 en main levee en 1080p)."""
    return c.resize((round(c.width * e / U), round(c.height * e / U)), Image.LANCZOS)


def planche(w, h, t, sous=None):
    im = Image.new("RGB", (w, h), FOND)
    d = ImageDraw.Draw(im)
    d.text((40, 28), t, font=font("segoeuib.ttf", 36), fill=(255, 255, 255))
    if sous:
        d.text((40, 80), sous, font=font("segoeui.ttf", 21), fill=(176, 176, 190))
    return im, d


def leg(d, x, y, t, gras=False, c=(255, 200, 70), taille=22):
    d.text((x, y), t, font=font("segoeuib.ttf" if gras else "segoeui.ttf", taille), fill=c, anchor="ma")


def p_echelle():
    im, d = planche(1920, 1010, "L'échelle tout en pixel art, sur la vraie carte", "Chaque palier est dessiné sur une grille plus fine ; le fond et le cadre s'enrichissent avec lui.")
    tailles = ["8 × 8, griffonnage", "16 × 16", "32 × 32", "64 × 64", "96 × 96"]
    for r, key in enumerate(("strike_basic", "heal_potion")):
        for i in range(5):
            c = a_l_echelle(carte(key, i), 1.9)
            im.paste(c, (70 + i * 365, 125 + r * 410), c)
    for i in range(5):
        leg(d, 218 + i * 365, 935, NOMS[i], True)
        leg(d, 218 + i * 365, 966, tailles[i], c=(200, 200, 212), taille=19)
    return im


def p_grille():
    keys = list(P.MOTIFS)
    im, d = planche(1690, 190 + len(keys) * 206, "Sept cartes aux cinq paliers", "Les images seules, agrandies.")
    for i in range(5):
        leg(d, 380 + i * 256 + 120, 122, NOMS[i] + " · " + ["8", "16", "32", "64", "96"][i], True, taille=20)
    for r, k in enumerate(keys):
        y = 160 + r * 206
        d.text((40, y + 80), DATA[k]["title"].capitalize(), font=font("segoeuib.ttf", 24), fill=(255, 255, 255))
        for i in range(5):
            a = art(k, i)
            im.paste(a.resize((240, 192), Image.NEAREST), (380 + i * 256, y))
    return im


def p_commune():
    keys = list(P.MOTIFS)
    im, d = planche(1920, 900, "Commune : le 8 × 8, ou un trait fin", "En haut, ta demande. En bas, le même griffonnage au trait d'un pixel sur une grille de 32.")
    for i, k in enumerate(keys):
        for r, v in enumerate((None, "trait")):
            c = a_l_echelle(carte(k, 0, v), 1.6)
            im.paste(c, (30 + i * 268, 130 + r * 375), c)
    return im


def p_epique():
    keys = list(P.MOTIFS)
    im, d = planche(1920, 900, "Épique : le 64 × 64 d'aujourd'hui, ou un 64 plus travaillé", "En haut, celui de novembre. En bas, peint par ComfyUI puis ramené sur la même grille.")
    for i, k in enumerate(keys):
        for r, v in enumerate(("64", None)):
            c = a_l_echelle(carte(k, 3, v), 1.6)
            im.paste(c, (30 + i * 268, 130 + r * 375), c)
    return im


def p_legendaire():
    im, d = planche(1920, 980, "Légendaire : 96 ou 128 ?", "En haut, la taille réelle en 1080p. En bas, les mêmes images agrandies.")
    x = 60
    for k in ("strike_basic", "demon_form"):
        for v, n in ((None, "96"), ("128", "128")):
            c = carte(k, 4, v)
            for e, t in ((1.188, "levée"), (1.188 * 1.2, "survolée")):
                s = a_l_echelle(c, e)
                im.paste(s, (x, 130), s)
                leg(d, x + s.width // 2, 435, f"{n} · {t}", c=(200, 200, 212), taille=18)
                x += s.width + 14
            x += 20
    x = 0
    for k in ("strike_basic", "demon_form"):
        for v, n in ((None, "96"), ("128", "128")):
            a = art(k, 4, v).resize((480, 384), Image.NEAREST)
            im.paste(a, (x, 520))
            leg(d, x + 240, 915, f"{n} × {n}", True)
            x += 480
    return im


def p_tri():
    im, d = planche(1500, 520, "Le test du tri", "Cinq cartes différentes, sans chiffres, à leur taille réelle en 1080p. Quel est l'ordre ?")
    r = [("defend_basic", 3), ("fireball", 1), ("demon_form", 4), ("heal_potion", 0), ("metallicize", 2)]
    for i, (k, s) in enumerate(r):
        c = a_l_echelle(carte(k, s, neutre=True), 1.188 * 1.2)
        im.paste(c, (70 + i * 280, 130), c)
        leg(d, 70 + i * 280 + c.width // 2, 465, "ABCDE"[i], True)
    return im


def p_main(lieu="forest"):
    bg = Image.open(os.path.join(HERE, "..", "..", "..", "assets", "data", "locations", lieu, "combat.png")).convert("RGB").resize((1920, 1080), Image.NEAREST)
    main = [("strike_basic", 0), ("fireball", 1), ("defend_basic", 2), ("demon_form", 4), ("concentration", 3), ("heal_potion", 0)]
    n = len(main)
    for i, (k, s) in enumerate(main):
        t = i - (n - 1) / 2
        c = a_l_echelle(carte(k, s), 1.188).rotate(-t * 4.2, Image.BICUBIC, expand=True)
        bg.paste(c, (round(960 + t * 158 - c.width / 2), round(930 + t * t * 7 - c.height / 2)), c)
    return bg


if __name__ == "__main__":
    for nom, f in dict(echelle=p_echelle, grille=p_grille, commune=p_commune, epique=p_epique, legendaire=p_legendaire, tri=p_tri, main=p_main).items():
        f().save(os.path.join(HERE, nom + ".png"))
        print(nom)
