"""Les planches des cartes de base par classe : python planches.py (les peintures retenues sont dans sources/)."""
import os

import dessins

import maquettes as M
import paliers as P
import pilot_cards
from PIL import Image, ImageDraw, ImageEnhance
from styles import font

HERE = dessins.HERE
LEGENDAIRE = dict(strike_paladin=32, strike_berserker=32, strike_mage=33, defend_paladin=33, defend_berserker=33, defend_mage=33, concentration=32)
EPIQUE = dict(strike_paladin=33, strike_berserker=31, strike_mage=31, defend_paladin=33, defend_berserker=33, defend_mage=31, concentration=32)

CLASSES = [("paladin", "Paladin"), ("berserker", "Berserker"), ("mage", "Mage")]
NOMS, GRILLES = M.NOMS, ["8 × 8", "16 × 16", "32 × 32", "64 × 64", "96 × 96"]
DEGATS = (pilot_cards.DATA["fireball"]["effects"][0][0], pilot_cards.RED, [6, 7, 8, 10, 12], None)
M.DATA = {"concentration": pilot_cards.DATA["concentration"]}
for c, _ in CLASSES:
    M.DATA["strike_" + c] = dict(title="FRAPPE", type="attack", cost=1, exhaust=False, effects=[DEGATS])
    M.DATA["defend_" + c] = pilot_cards.DATA["defend_basic"]


def peint(palier, key, graine, taille, couleurs):
    src = Image.open(os.path.join(HERE, "sources", f"{palier}_{key}_s{graine}.png")).convert("RGB")
    clair, contraste, vif = (1.12, 1.12, 1.25) if palier == "epique" else (1.18, 1.12, 1.08)
    src = ImageEnhance.Color(ImageEnhance.Contrast(ImageEnhance.Brightness(src).enhance(clair)).enhance(contraste)).enhance(vif)
    return src.resize(taille, Image.LANCZOS).quantize(couleurs, Image.MEDIANCUT, kmeans=3, dither=Image.NONE).convert("RGB")


P.peint = peint
M.LEGENDAIRE, M.EPIQUE = LEGENDAIRE, EPIQUE


def p_classe(c, nom):
    im, d = M.planche(1920, 1010, f"Les cartes de base du {nom}" if c != "mage" else "Les cartes de base de la Mage", "La Frappe et la Défense, de la commune à la légendaire.")
    for r, k in enumerate(("strike_" + c, "defend_" + c)):
        for i in range(5):
            s = M.a_l_echelle(M.carte(k, i), 1.9)
            im.paste(s, (70 + i * 365, 125 + r * 410), s)
    for i in range(5):
        M.leg(d, 218 + i * 365, 935, NOMS[i], True)
        M.leg(d, 218 + i * 365, 966, GRILLES[i], c=(200, 200, 212), taille=19)
    return im


def p_concentration():
    im, d = M.planche(1920, 600, "Concentration, la même pour toutes les classes")
    for i in range(5):
        s = M.a_l_echelle(M.carte("concentration", i), 1.9)
        im.paste(s, (70 + i * 365, 110), s)
        M.leg(d, 218 + i * 365, 520, NOMS[i], True)
        M.leg(d, 218 + i * 365, 551, GRILLES[i], c=(200, 200, 212), taille=19)
    return im


def p_grille():
    noms = {"strike": "Frappe", "defend": "Défense"}
    keys = list(dessins.MOTIFS)
    im, d = M.planche(1640, 180 + len(keys) * 206, "Les sept dessins aux cinq paliers")
    for i in range(5):
        M.leg(d, 330 + i * 256 + 120, 110, f"{NOMS[i]} · {GRILLES[i].split()[0]}", True, taille=20)
    for r, k in enumerate(keys):
        y = 150 + r * 206
        t, _, c = k.partition("_")
        d.text((40, y + 66), noms.get(t, "Concentration"), font=font("segoeuib.ttf", 24), fill=(255, 255, 255))
        d.text((40, y + 98), dict(CLASSES).get(c, "Toutes classes"), font=font("segoeui.ttf", 20), fill=(176, 176, 190))
        for i in range(5):
            im.paste(M.art(k, i).resize((240, 192), Image.NEAREST), (330 + i * 256, y))
    return im


def p_main(c, paliers):
    """La main de la classe en 1080p, son heros a gauche, sur le decor de la foret."""
    data = os.path.join(HERE, "..", "..", "..", "assets", "data")
    bg = Image.open(os.path.join(data, "locations", "forest", "combat.png")).convert("RGB").resize((1920, 1080), Image.NEAREST)
    h = Image.open(os.path.join(data, "classes", c, "combat.png")).convert("RGBA")
    bg.paste(h, (330 - h.width // 2, 880 - h.height), h)
    f, g, k = "strike_" + c, "defend_" + c, "concentration"
    main = list(zip((f, g, f, g, k), paliers))
    for i, (key, s) in enumerate(main):
        t = i - (len(main) - 1) / 2
        s = M.a_l_echelle(M.carte(key, s), 1.188).rotate(-t * 4.2, Image.BICUBIC, expand=True)
        bg.paste(s, (round(960 + t * 158 - s.width / 2), round(930 + t * t * 7 - s.height / 2)), s)
    return bg


if __name__ == "__main__":
    out = lambda nom, im: (im.save(os.path.join(HERE, nom + ".png")), print(nom))
    out("grille", p_grille())
    for c, nom in CLASSES:
        out("cartes_" + c, p_classe(c, nom))
    out("concentration", p_concentration())
    for c, p in (("paladin", (0, 0, 1, 2, 0)), ("berserker", (1, 2, 3, 1, 2)), ("mage", (4, 3, 2, 4, 4))):
        out("main_" + c, p_main(c, p))
