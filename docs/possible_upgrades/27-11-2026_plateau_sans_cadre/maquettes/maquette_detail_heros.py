"""Le detail du heros sans panneau (28/11/2026) : quatre affichages, sur le melange retenu pour l'interface.

    python maquette_detail_heros.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Le melange retire tous les panneaux, dont celui des effets du heros (B38), qui etait au doigt le seul detail du heros.
Au repos, ses statuts restent des languettes contre ses flancs : l'icone et la valeur. Le heros porte ici cinq effets,
deux bonus et trois alterations. Quatre facons d'en donner le detail (le nom, la valeur, la duree) :
  fiche     : la fiche du heros, comme celle des ennemis (B106) : un toucher ou un clic sur le heros, le voile, le heros
              agrandi sur place, et un panneau avec ses PV, son armure, sa Puissance, ses effets et ses signatures
  languettes: les languettes se deroulent sur place, vers l'exterieur, au survol ou au toucher du heros
  bulle     : une infobulle par icone, au survol ou a l'appui long, comme celle des intentions (B10)
  tiroir    : un bouton « Effets » pres de la barre du heros ouvre l'ancien panneau, en tiroir, et le referme

Ecrit <sortie>_<affichage>.png (l'ecran entier, le detail ouvert) et <sortie>_planche.png. C'est une maquette, pas le jeu.
"""
import sys

import maquette_statuts as ms  # noqa: E402  (lit sys.argv[1] comme dossier des outils ; retire la ronce de la barre)
from PIL import Image, ImageDraw

mp, mi, mb, dc = ms.mp, ms.mi, ms.mb, ms.dc
W, H = dc.SCREEN
PINK, CYAN, ORANGE, GREEN_P, PURPLE = (255, 64, 129), (24, 255, 255), (255, 145, 0), (105, 240, 174), (224, 64, 251)
# les effets du heros : (icone, valeur, couleur, nom, duree, phrase)
EFFECTS = dict(
    bonus=[("\U0001F496", "2", PINK, "Régénération", "3 tours", "Rend 2 PV au début de son tour."),
           ("\U0001F48E", "1", CYAN, "Afflux de mana", "2 tours", "Rend 1 mana au début de son tour.")],
    malus=[("\U0001F525", "1", ORANGE, "Brûlure", "2 tours", "Subit 1 dégât au début de son tour."),
           ("\U0001F9EA", "3", GREEN_P, "Poison", "—", "Subit 3 dégâts, puis le poison baisse de 1."),
           ("\U0001F4C9", "1", PURPLE, "Faiblesse", "1 tour", "Ses attaques infligent 25 % de dégâts en moins.")])
NAMES = dict(fiche="La fiche du héros", languettes="Les languettes qui se déroulent", bulle="Une infobulle par icône",
             tiroir="Le tiroir des effets")


def scene(decor, paladin, sprites):
    """Le combat du melange, le heros avec ses cinq effets ; rend le canevas et la place du heros."""
    mi.HERO["bonus"] = [e[:3] for e in EFFECTS["bonus"]]
    mi.HERO["malus"] = [e[:3] for e in EFFECTS["malus"]]
    specs = [dict(im=sprites[i], tier=mi.ROW[i][0], state=mi.ROW[i][2], intent=mi.ROW[i][3]) for i in range(5)]
    canvas = dc.backdrop(decor)
    mi.mixte(canvas, None, paladin, board=lambda c: ms.board(c, specs, "barre"))
    hero = Image.open(paladin).convert("RGBA")
    w = round(hero.width * mi.HERO_H / hero.height)
    left, top = W // 2 - w // 2, mi.HERO_FEET - mi.HERO_H
    return canvas, (left, top, left + w)


def tab_points(left, top, right):
    """La place de chaque languette, comme mi.hero_tabs la dessine : (x, y, cote, effet)."""
    out = []
    for side, entries in (("l", EFFECTS["bonus"]), ("r", EFFECTS["malus"])):
        x = left - 44 if side == "l" else right + 8
        for k, e in enumerate(entries):
            out.append((x, top + 70 + k * 52, side, e))
    return out


def effect_line(d, x, y, e, width):
    icon, value, col, name, turns, _ = e
    d.text((x + 14, y), icon, font=mi.emoji(20), embedded_color=True, anchor="mm")
    d.text((x + 34, y), f"{name} {value}", font=mi.f(16), fill=col + (255,), anchor="lm")
    d.text((x + width, y), turns, font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="rm")


def fiche(canvas, place, paladin):
    """La fiche du heros : le voile, le heros double sur place, ancre a ses pieds, et son panneau a cote."""
    canvas.alpha_composite(Image.new("RGBA", canvas.size, (0, 0, 0, 150)))
    hero = Image.open(paladin).convert("RGBA")
    k = min(2.0, (mi.HERO_FEET - 66 - 8) / mi.HERO_H)
    h = round(mi.HERO_H * k)
    big = hero.resize((round(hero.width * h / hero.height), h), Image.LANCZOS)
    left, top = W // 2 - big.width // 2, mi.HERO_FEET - h
    body = big.getchannel("A").point(lambda a: 255 if a > 128 else 0)
    canvas.alpha_composite(mb.outline(body, mb.AMBER, True), (left, top))
    canvas.alpha_composite(big, (left, top))
    x, y, pw, ph = left + big.width + 28, top + 10, 380, 470
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle([x, y, x + pw, y + ph], 12, fill=(20, 20, 30, 245), outline=mi.GOLD + (255,), width=2)
    d.text((x + 18, y + 26), "Paladin", font=mi.f(24), fill=mi.AMBER + (255,), anchor="lm")
    d.text((x + 18, y + 54), "Acte 1 · Niveau 3", font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="lm")
    dc.bar(canvas, x + 18, y + 72, pw - 36, f"{mi.HERO['hp']}/{mi.HERO['max']}", mi.HERO["hp"] / mi.HERO["max"])
    for sx, icon, text, col in ((x + 18, "\U0001F6E1", f"Armure {mi.HERO['armor']}", (68, 138, 255)),
                                (x + 200, "⚡", f"Puissance {mi.HERO['might']}", (255, 145, 0))):
        d.text((sx + 12, y + 124), icon, font=mi.emoji(18), embedded_color=True, anchor="mm")
        d.text((sx + 30, y + 124), text, font=mi.f(16), fill=col + (255,), anchor="lm")
    yy = y + 164
    for title, entries in (("ALTÉRATIONS", EFFECTS["malus"]), ("BONUS", EFFECTS["bonus"])):
        d.text((x + 18, yy), title, font=mi.f(13), fill=mi.MUTED + (255,), anchor="lm")
        yy += 30
        for e in entries:
            effect_line(d, x + 18, yy, e, pw - 36)
            yy += 30
        yy += 6
    d.text((x + 18, yy + 4), "SIGNATURES", font=mi.f(13), fill=mi.MUTED + (255,), anchor="lm")
    for k2, (name, _, cost, cooldown, col) in enumerate(mi.SIGNATURES):
        state = "prête" if cooldown is None else f"dans {cooldown} tour"
        d.text((x + 18, yy + 34 + k2 * 28), f"{name} · {cost} mana", font=mi.f(15), fill=col + (255,), anchor="lm")
        d.text((x + pw - 18, yy + 34 + k2 * 28), state, font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="rm")


def languettes(canvas, place):
    """Les languettes deroulees sur place, vers l'exterieur : l'icone, le nom, la valeur, la duree."""
    d = ImageDraw.Draw(canvas)
    for x, y, side, e in tab_points(*place):
        icon, value, col, name, turns, _ = e
        text = f"{name} {value} · {turns}"
        tw = round(d.textlength(text, font=mi.f(15))) + 54
        box = [x + 36 - tw, y, x + 36, y + 46] if side == "l" else [x, y, x + tw, y + 46]
        d.rounded_rectangle(box, 6, fill=(20, 20, 30, 245), outline=mi.GOLD + (255,), width=2)
        ix = box[0] + 20
        d.text((ix, y + 23), icon, font=mi.emoji(20), embedded_color=True, anchor="mm")
        d.text((ix + 18, y + 23), text, font=mi.f(15), fill=col + (255,), anchor="lm")


def bulle(canvas, place):
    """L'infobulle de la Brulure, au survol de sa languette (la premiere a droite)."""
    x, y, _, e = [p for p in tab_points(*place) if p[2] == "r"][0]
    icon, value, col, name, turns, sentence = e
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle([x - 3, y - 3, x + 39, y + 49], 8, outline=mi.AMBER + (255,), width=3)
    bw, bh = 340, 92
    bx, by = x + 18 - 40, y - bh - 18
    d.rounded_rectangle([bx, by, bx + bw, by + bh], 10, fill=(20, 20, 30, 248), outline=col + (255,), width=2)
    d.polygon([(x + 10, by + bh), (x + 26, by + bh), (x + 18, by + bh + 12)], fill=col + (255,))
    d.text((bx + 16, by + 24), icon, font=mi.emoji(20), embedded_color=True, anchor="mm")
    d.text((bx + 34, by + 24), f"{name} {value}", font=mi.f(17), fill=col + (255,), anchor="lm")
    d.text((bx + bw - 14, by + 24), turns, font=mi.f(14, False), fill=mi.MUTED + (255,), anchor="rm")
    d.text((bx + 16, by + 60), sentence, font=mi.f(15, False), fill=mi.INK + (255,), anchor="lm")


def tiroir(canvas, place):
    """Le bouton « Effets » a droite de la barre du heros, et le tiroir ouvert au-dessus de l'orbe du mana."""
    left, top, right = place
    d = ImageDraw.Draw(canvas)
    bx, by = 960 + 110 + 12, top - 40
    d.rounded_rectangle([bx, by, bx + 104, by + 26], 13, fill=(20, 20, 30, 240), outline=mi.AMBER + (255,), width=2)
    d.text((bx + 52, by + 13), "Effets · 5", font=mi.f(14), fill=mi.AMBER + (255,), anchor="mm")
    px, py, pw = 30, 560, 360
    rows = len(EFFECTS["malus"]) + len(EFFECTS["bonus"])
    ph = 56 + rows * 32
    d.rounded_rectangle([px, py, px + pw, py + ph], 10, fill=(20, 20, 30, 245), outline=mi.GOLD + (255,), width=2)
    d.text((px + 16, py + 26), "Effets du héros", font=mi.f(18), fill=mi.AMBER + (255,), anchor="lm")
    for k, e in enumerate(EFFECTS["malus"] + EFFECTS["bonus"]):
        effect_line(d, px + 14, py + 62 + k * 32, e, pw - 30)


def main():
    decor, sortie, paladin, squelette, faucheuse = sys.argv[2:7]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"detail_heros_{i}") for i, p in enumerate(paths)]
    shots = []
    for key in NAMES:
        canvas, place = scene(decor, paladin, sprites)
        if key == "fiche":
            fiche(canvas, place, paladin)
        else:
            dict(languettes=languettes, bulle=bulle, tiroir=tiroir)[key](canvas, place)
        canvas.convert("RGB").save(f"{sortie}_{key}.png")
        shots.append((key, canvas))
        print(f"{sortie}_{key}.png")
    hw, hh = W // 2, H // 2
    sheet = Image.new("RGB", (2 * hw + 36, 2 * (hh + 52) + 12), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    for n, (key, canvas) in enumerate(shots):
        r, c = divmod(n, 2)
        x, y = 12 + c * (hw + 12), 12 + r * (hh + 52)
        d.text((x + hw // 2, y + 18), f"{n + 1}. {NAMES[key]}", font=mi.f(22), fill=mi.INK, anchor="mm")
        sheet.paste(canvas.convert("RGB").resize((hw, hh), Image.LANCZOS), (x, y + 40))
    sheet.save(f"{sortie}_planche.png")
    print(f"{sortie}_planche.png")


if __name__ == "__main__":
    main()
