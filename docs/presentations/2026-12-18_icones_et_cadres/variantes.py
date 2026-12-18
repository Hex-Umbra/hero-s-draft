"""Les pistes a choisir apres le 18/12 : le survol des cadres, quatre icones et six runes a redessiner.

    python variantes.py

Reprend planches.py (les memes regles de dessin) ; ecrit survol.png, variantes.png et les sprites de la page.
"""
import os

from PIL import Image, ImageDraw, ImageFilter

import planches as P

HERE = P.HERE
U, FP, MG, W, H = P.U, P.FP, P.MG, P.W, P.H
M, C = P.M, P.C
GRIS = P.GRIS

P.R.update(
    bleu_sombre=[(16, 28, 80), (30, 62, 150), (56, 104, 200), (120, 170, 240)],
)

# --- Le survol des cadres ----------------------------------------------------------------------------------------------

TEINTE = [(210, 210, 222)] + P.GEMME[1:]  # la couleur de la rarete ; la commune, sans gemme, prend un blanc gris
SURVOLS = {
    "A": "Un liseré de la couleur de la rareté autour de la carte",
    "B": "Le cadre s'allume : sa matière s'éclaircit et ses gemmes brillent",
    "C": "Un halo de la couleur de la rareté, comme la sélection d'aujourd'hui",
}


def masque_carte(im):
    """Le masque de la carte rendue, a la resolution des pixels de cadre (8 pixels d'ecran)."""
    k = FP * U
    a = im.getchannel("A").resize((im.width // k, im.height // k), Image.NEAREST)
    return a.point(lambda v: 255 if v > 0 else 0)


def survol(cle, r, dessin, option):
    im = P.carte(cle, r, dessin)
    k = FP * U
    teinte = TEINTE[r]
    if option == "A":  # deux anneaux de pixels autour de la silhouette : le premier plein, le second a moitie
        m = masque_carte(im)
        un = m.filter(ImageFilter.MaxFilter(3))
        deux = un.filter(ImageFilter.MaxFilter(3))
        fond = Image.new("RGBA", m.size, (0, 0, 0, 0))
        fond.paste(Image.new("RGBA", m.size, teinte + (110,)), (0, 0), deux)
        fond.paste(Image.new("RGBA", m.size, teinte + (255,)), (0, 0), un)
        fond = fond.resize(im.size, Image.NEAREST)
        fond.alpha_composite(im)
        return fond
    if option == "B":  # la bande du cadre et les gemmes eclaircies, pixel de cadre par pixel de cadre
        bande = Image.new("L", (W + 2 * MG, H + 2 * MG), 0)
        t = P.CADRES[r]["t"]
        for y in range(H):
            for x in range(W):
                if min(x, y, W - 1 - x, H - 1 - y) < t:
                    bande.putpixel((x + MG, y + MG), 255)
        bande = bande.resize(im.size, Image.NEAREST)
        clair = Image.blend(im, Image.new("RGBA", im.size, teinte + (255,)), 0.32)
        clair = Image.blend(clair, Image.new("RGBA", im.size, (255, 255, 255, 255)), 0.18)
        out = im.copy()
        masque = Image.composite(bande, Image.new("L", im.size, 0), im.getchannel("A"))
        ImageDraw.Draw(masque).ellipse([0, 0, (MG + 9) * k, (MG + 9) * k], fill=0)  # le medaillon de mana garde sa couleur
        out.paste(clair, (0, 0), masque)
        return out
    # C : un halo doux autour de la carte
    a = im.getchannel("A")
    halo = a.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(14))
    fond = Image.new("RGBA", im.size, teinte + (0,))
    fond.putalpha(halo.point(lambda v: min(255, int(v * 1.1))))
    fond.alpha_composite(im)
    return fond


def avec_marge(im, m=10 * U):
    out = Image.new("RGBA", (im.width + 2 * m, im.height + 2 * m), (0, 0, 0, 0))
    out.paste(im, (m, m))
    return out


# --- Les pistes d'icones et de runes ----------------------------------------------------------------------------------


def trace(taille, *formes):
    """Une silhouette tracee au crayon : chaque forme est (lettre, fonction qui dessine sur un ImageDraw en '1')."""
    g = [["."] * taille for _ in range(taille)]
    for lettre, f in formes:
        m = Image.new("1", (taille, taille), 0)
        f(ImageDraw.Draw(m))
        for y in range(taille):
            for x in range(taille):
                if m.getpixel((x, y)):
                    g[y][x] = lettre
    return ["".join(rang) for rang in g]


def ondes():
    rangs = []
    for y in range(10):
        rang = ""
        for x in range(10):
            d = ((x - 0.5) ** 2 + (y - 4.5) ** 2) ** 0.5
            angle = abs(y - 4.5) <= (x + 0.2) * 1.25
            if d <= 1.3 or (angle and x >= 2 and any(abs(d - rr) <= 0.6 for rr in (3.4, 6.2, 9.0))):
                rang += "e"
            else:
                rang += "."
        rangs.append(rang)
    return rangs


def anneau():
    rangs = []
    for y in range(10):
        rang = ""
        for x in range(10):
            dx, dy = x - 4.5, y - 4.5
            d = (dx * dx + dy * dy) ** 0.5
            haut_droite = dx > 0.3 and dy < -0.3
            rang += "e" if 2.6 <= d <= 4.6 and not haut_droite else "."
        rangs.append(rang)
    g = [list(r) for r in rangs]
    for x, y in ((5, 0), (6, 0), (7, 0), (8, 0), (6, 1), (7, 1), (7, 2)):  # la pointe, au bout de l'anneau
        g[y][x] = "e"
    return ["".join(r) for r in g]


def zigzag():
    return trace(10, ("l", lambda d: (d.line([(0, 1), (4, 8), (8, 2)], fill=1, width=2), d.polygon([(9, 0), (6, 1), (9, 4)], fill=1))))


def fourche():
    return trace(10, ("n", lambda d: (d.line([(4, 9), (4, 5)], fill=1, width=2), d.line([(4, 5), (1, 2)], fill=1, width=1),
                                      d.line([(5, 5), (8, 2)], fill=1, width=1), d.line([(4, 5), (4, 1)], fill=1, width=2),
                                      d.polygon([(0, 0), (2, 0), (0, 2)], fill=1), d.polygon([(9, 0), (7, 0), (9, 2)], fill=1),
                                      d.polygon([(4, 0), (5, 0), (6, 1), (3, 1)], fill=1))))


def perce():
    bouclier = [".rrrrrrr..", ".rsssssr..", ".rsssssr..", ".rsssssr..", ".rsssssr..", "..rsssr...", "..rsssr...", "...rsr....", "....r.....", ".........."]
    g = [list(r) for r in bouclier]
    for i in range(10):
        x, y = 9 - i, i
        if 0 <= x < 10 and y < 10:
            g[y][x] = "n"
    for x, y in ((9, 1), (8, 0), (7, 0), (9, 2)):
        g[y][x] = "n"
    g[9][0], g[8][0], g[9][1] = "f", "f", "f"
    return ["".join(r) for r in g]


VAR_ICONES = {
    "status:armor_regen": ("Armure par tour", [
        ("A", "Deux boucliers", (10, 16, 50), dict(r="acier", s="bleu", k="bleu_sombre"), [
            "...kkkkkkk", "...kkkkkkk", "rrrrrrrkkk", "rsssssrkkk", "rsSsssrkkk", "rsssssrkk.", ".rsssr.kk.", ".rsssr..k.", "..rsr.....", "...r......"]),
        ("B", "Un bouclier marqué d'une croix", (10, 16, 50), dict(r="acier", s="bleu", w="blanc"), [
            ".rrrrrrrr.", ".rsswwssr.", ".rsswwssr.", ".rwwwwwwr.", ".rwwwwwwr.", ".rsswwssr.", "..rswwsr..", "..rssssr..", "...rssr...", "....rr...."]),
        ("C", "Un bouclier sous une flèche qui tourne", (10, 16, 50), dict(r="acier", s="bleu", a="glace"), [
            "..aaaaaa..", ".a.....aaa", ".a......a.", "..rrrrrr..", "..rssssr..", "..rsSssr..", "..rssssr..", "...rssr...", "...rssr...", "....rr...."]),
    ]),
    "status:might": ("Puissance", [
        ("A", "Un marteau de guerre levé", (90, 34, 8), dict(m="acier", h="cuir", o="orange"), [
            "....mmmmm.", "...mmMmmmm", "...mmmmmmm", "....mmmmm.", "....hh....", "...hh.....", "..hh......", ".hh..o....", "hh..ooo...", "h..ooooo.."]),
        ("B", "Une épée dressée et un chevron", (90, 34, 8), dict(b="blanc", o="orange", g="orange", h="cuir", p="orange"), [
            "....bb....", "....bb....", "...obbo...", "..o.bb.o..", ".o..bb..o.", "o...bb...o", "..gggggg..", "....hh....", "....hh....", "....pp...."]),
        ("C", "Trois chevrons qui montent", (90, 34, 8), dict(o="orange"), [
            "....oo....", "...oooo...", "..oo..oo..", "....oo....", "...oooo...", "..oo..oo..", "....oo....", "...oooo...", "..oo..oo..", ".........."]),
    ]),
    "crit": ("Critique", [
        ("A", "Un éclat déchiqueté", (70, 36, 0), dict(s="ambre", w="blanc"), [
            "s...ss...s", ".s..ss..s.", "..ssssss..", "..sswwss..", "ssswwwwsss", "ssswwwwsss", "..sswwss..", "..ssssss..", ".s..ss..s.", "s...ss...s"]),
        ("B", "Un point d'exclamation dans un éclat", (70, 36, 0), dict(s="ambre", w="blanc"), [
            "s...ss...s", ".s.ssss.s.", "..sswwss..", ".ssswwsss.", "sssswwssss", "ssssssssss", ".ssswwsss.", "..sswwss..", ".s.ssss.s.", "s...ss...s"]),
        ("C", "Une grande étoile et une petite", (70, 36, 0), dict(s="ambre"), [
            "...s......", "...s......", "..sss.....", "sssSsss...", "..sss.....", "...s...s..", "...s..sss.", ".......s..", "..........", ".........."]),
    ]),
    "target:allEnemies": ("Tous les ennemis", [
        ("A", "Un balayage en croissant", (40, 16, 80), dict(s="violet"), [
            "ssss......", "..ssss....", "....sss...", ".....sss..", "......ss..", "......ss..", ".....sss..", "....sss...", "..ssss....", "ssss......"]),
        ("B", "Trois ennemis", (40, 16, 80), dict(k="violet"), [
            ".kk....kk.", "kkkk..kkkk", "kkkk..kkkk", ".kk....kk.", "..........", "....kk....", "...kkkk...", "...kkkk...", "....kk....", ".........."]),
        ("C", "Une zone entre quatre coins", (40, 16, 80), dict(a="violet", c="violet_sombre"), [
            "aaa....aaa", "a........a", "a........a", "....cc....", "...cccc...", "...cccc...", "....cc....", "a........a", "a........a", "aaa....aaa"]),
    ]),
}

VAR_RUNES = {
    "cheap": ("Allégé", "sarcelle", [
        ("A", "La gemme de mana et une flèche qui descend", dict(m="cyan", a="sarcelle"), [
            "........aa", ".mmmmmm.aa", "mMmmmmmmaa", ".mmmmmm.aa", "..mmmm..aa", "...mm...aa", "......aaaa", ".......aa.", "..........", ".........."]),
        ("B", "Une plume", dict(a="sarcelle"), [
            ".......aaa", "......aaaa", ".....aaaA.", "....aaaa..", "...aaaa...", "..aaaa....", "..aaa.....", ".a.a......", ".a........", "a........."]),
        ("C", "Une pièce gravée d'une flèche vers le bas", dict(c="sarcelle"), [
            "...cccc...", ".cccccccc.", ".ccc##ccc.", "cccc##cccc", "cccc##cccc", "cc######cc", "ccc####ccc", ".ccc##ccc.", ".cccccccc.", "...cccc..."]),
    ]),
    "echo": ("Résonant", "violet", [
        ("A", "Des ondes", dict(e="violet"), ondes()),
        ("B", "Une flèche qui revient", dict(e="violet"), anneau()),
        ("C", "Une carte et son double", dict(c="violet", e="violet_sombre"), [
            "...eeeeeee", "...e.....e", "cccccc...e", "cccccc...e", "ccCccc...e", "cccccc...e", "ccccccheee"[:6] + "eeee", "cccccc....", "cccccc....", "cccccc...."]),
    ]),
    "eco": ("Économe", "cyan", [
        ("A", "La gemme et un plus", dict(m="cyan", p="blanc"), [
            "........p.", ".......ppp", "........p.", ".mmmmmm...", "mMmmmmmm..", ".mmmmmm...", "..mmmm....", "...mm.....", "..........", ".........."]),
        ("B", "Une bourse et sa gemme", dict(m="cyan", k="ambre", c="cuir"), [
            "....mm....", "...mMmm...", "....mm....", "...kkkk...", "..cccccc..", ".cccccccc.", "cccccccccc", "cccccccccc", ".cccccccc.", "..cccccc.."]),
        ("C", "La gemme et une flèche qui monte", dict(m="cyan", a="cyan"), [
            "....aa....", "..aaaaaa..", ".aaaaaaaa.", "....aa....", "....aa....", "..mmmmmm..", ".mMmmmmmm.", "..mmmmmm..", "...mmmm...", "....mm...."]),
    ]),
    "piercing": ("Perforant", "indigo", [
        ("A", "Une flèche qui traverse un bouclier", dict(r="acier", s="bleu_sombre", n="indigo", f="blanc"), perce()),
        ("B", "Une pointe de lance", dict(n="indigo", h="cuir"), [
            "....nn....", "...nnnn...", "...nnnn...", "..nnnnnn..", "..nnNnnn..", "...nnnn...", "....nn....", "....hh....", "....hh....", "....hh...."]),
        ("C", "Un bouclier fendu", dict(r="acier", s="indigo"), [
            ".rrrrrrrr.", ".rssss#sr.", ".rsss#ssr.", ".rss#sssr.", ".rsss#ssr.", ".rss#sssr.", "..rs#ssr..", "..rss#sr..", "...rs#r...", "....rr...."]),
    ]),
    "spectral": ("Spectral", "violet", [
        ("A", "Un fantôme qui s'effiloche", dict(g="violet"), [
            "...gggg...", "..gggggg..", ".gg#gg#gg.", ".gg#gg#gg.", ".gggggggg.", ".ggggggg..", "..ggggggg.", "...ggggg..", "....ggg...", ".....g...."]),
        ("B", "Un crâne", dict(g="violet"), [
            "..gggggg..", ".gggggggg.", ".gggggggg.", ".g##gg##g.", ".g##gg##g.", ".ggg##ggg.", "..gggggg..", "..g#gg#g..", "...gggg...", ".........."]),
        ("C", "Une flamme spectrale", dict(f="violet", y="blanc"), P.ICONES["status:burn"][5]),
    ]),
    "splash": ("Ricochant", "citron", [
        ("A", "Un rebond", dict(l="citron"), zigzag()),
        ("B", "Une flèche qui se divise", dict(n="citron"), fourche()),
        ("C", "Une gerbe", dict(l="citron"), [
            "..l....l..", "...l..l...", "l...ll...l", ".l.llll.l.", "...llll...", "..llllll..", ".llllllll.", "llllllllll", "..........", ".........."]),
    ]),
}


def enregistrer():
    """Ajoute chaque piste aux tables de planches.py, pour que icone() la dessine."""
    for cle, (nom, pistes) in VAR_ICONES.items():
        for lettre, quoi, contour, mats, rangs in pistes:
            P.ICONES[f"{cle}~{lettre}"] = (f"{nom} {lettre}", 0, (0, 0, 0), contour, mats, rangs)
    for cle, (nom, _, pistes) in VAR_RUNES.items():
        emoji, couleur = P.RUNES[cle][1], P.RUNES[cle][2]
        for lettre, quoi, mats, rangs in pistes:
            P.RUNES[f"{cle}~{lettre}"] = P.rune(f"{nom} {lettre}", emoji, couleur, mats, rangs)


# --- Les planches ------------------------------------------------------------------------------------------------------


def planche_survol():
    pl, d = M.planche(2500, 1500, "Le survol des cadres · trois pistes",
                      "La Frappe du Paladin, au repos puis survolée. Aujourd'hui, le survol épaissit la bordure aux couleurs de la rareté ; ici, trois façons de le garder avec les cadres en pixels.")
    for r in range(5):
        M.leg(d, 150 + r * 480 + 90, 140, M.NOMS[r], True, (255, 255, 255), 21)
    lignes = [("Au repos", None)] + [(f"{k} · {v}", k) for k, v in SURVOLS.items()]
    for i, (nom, opt) in enumerate(lignes):
        y = 170 + i * 330
        d.text((40, y), nom, font=M.font("segoeuib.ttf", 21), fill=(255, 200, 70))
        for r in range(5):
            dessin = C.art("frappe", "paladin", r)
            im = avec_marge(P.carte("frappe", r, dessin)) if opt is None else avec_marge(survol("frappe", r, dessin, opt))
            P.coller(pl, P.reduire(im, 1.188), 150 + r * 480 - 24, y + 28)
    M.leg(d, 1250, 1465, "Chaque carte à sa taille en 1080p, main levée (× 1,19). En jeu, la carte survolée grandit encore, jusqu'à × 1,43.", False, GRIS, 20)
    return pl


def planche_variantes():
    pl, d = M.planche(2500, 2150, "Quatre icônes et six runes · trois pistes chacune",
                      "La version du 18/12 à gauche de chaque ligne, puis les pistes A, B et C ; en grand, puis à la taille de la carte (main levée en 1080p).")
    lignes = [(cle, nom, [(l, q) for l, q, *_ in pistes]) for cle, (nom, pistes) in VAR_ICONES.items()]
    lignes += [(cle, nom, [(l, q) for l, q, *_ in pistes]) for cle, (nom, _, pistes) in VAR_RUNES.items()]
    for i, (cle, nom, pistes) in enumerate(lignes):
        col, rang = i % 2, i // 2
        x, y = 40 + col * 1230, 140 + rang * 395
        d.rounded_rectangle([x, y, x + 1200, y + 375], 14, fill=(30, 30, 38))
        d.text((x + 20, y + 14), nom, font=M.font("segoeuib.ttf", 24), fill=(255, 255, 255))
        for j, (lettre, quoi) in enumerate([("18/12", "Aujourd'hui")] + pistes):
            k = cle if j == 0 else f"{cle}~{lettre}"
            ic = P.icone(k)
            e = 96 // ic.width * ic.width and 8 if ic.width == 12 else 6
            grand = ic.resize((ic.width * e, ic.height * e), Image.NEAREST)
            cx = x + 150 + j * 300
            pl.paste(grand, (cx - grand.width // 2, y + 70), grand)
            reel = round((24 if ic.width == 12 else 12) * 1.188)
            petit = ic.resize((reel, reel), Image.LANCZOS)
            pl.paste(petit, (cx - reel // 2, y + 185), petit)
            M.leg(d, cx, y + 238, lettre, True, (255, 200, 70) if j else GRIS, 22)
            mots, ligne, lignes_txt = quoi.split(), "", []
            for m in mots:
                if d.textlength(ligne + " " + m, font=M.font("segoeui.ttf", 17)) > 260:
                    lignes_txt.append(ligne)
                    ligne = m
                else:
                    ligne = (ligne + " " + m).strip()
            lignes_txt.append(ligne)
            for n, t in enumerate(lignes_txt[:3]):
                M.leg(d, cx, y + 272 + n * 24, t, False, (200, 200, 212), 17)
    return pl


def exporter():
    dossier = os.path.join(HERE, "sprites", "variantes")
    os.makedirs(dossier, exist_ok=True)
    for cle in list(VAR_ICONES) + list(VAR_RUNES):
        for lettre in "ABC":
            P.icone(f"{cle}~{lettre}").save(os.path.join(dossier, f"{cle.replace(':', '_')}_{lettre}.png"))
    dossier = os.path.join(HERE, "sprites", "survol")
    os.makedirs(dossier, exist_ok=True)
    for r in range(5):
        dessin = C.art("frappe", "paladin", r)
        avec_marge(P.carte("frappe", r, dessin)).save(os.path.join(dossier, f"frappe_{r}_repos.png"))
        for opt in SURVOLS:
            avec_marge(survol("frappe", r, dessin, opt)).save(os.path.join(dossier, f"frappe_{r}_{opt}.png"))


if __name__ == "__main__":
    enregistrer()
    planche_survol().save(os.path.join(HERE, "survol.png"))
    planche_variantes().save(os.path.join(HERE, "variantes.png"))
    exporter()
