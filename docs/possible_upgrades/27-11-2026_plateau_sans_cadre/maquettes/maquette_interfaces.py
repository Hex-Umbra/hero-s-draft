"""Quatre dispositions de l'interface du combat, sur l'arc des ennemis sur la grille fine, en 1080p.

    python maquette_interfaces.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Ecrit <sortie>_colonnes.png, <sortie>_coins.png, <sortie>_bandeau.png, <sortie>_scene.png, puis le melange retenu
par le proprietaire, <sortie>_mixte.png (la main au repos) et <sortie>_mixte_survol.png (la souris sur la main). Chacune montre tout ce
que l'ecran de combat de la vague 3 affiche (inventaire lu dans le code de feat/v0.6.3, le 27/11/2026) : l'acte et
le niveau, les boutons son, deck et pause, le mana, les PV, l'armure et la puissance du heros, ses statuts, les deux
signatures du paladin, la pioche, la defausse, la fin de tour, le compteur de tours, les intentions des ennemis.
Les etats sont factices. Le Squelette et la Faucheuse sont leurs generations Z-Image mises sur la grille fine pour la
maquette, pas des sprites livres. C'est une maquette, pas le jeu.
"""
import math
import sys

import maquette_barre as mb  # noqa: E402  (lit sys.argv[1] comme dossier des outils)
from PIL import Image, ImageDraw, ImageFilter

dc = mb.dc
W, H = dc.SCREEN
MARGE = 12
HERO_FEET, HERO_H = 800, 268
HAND_CY = 952
GOLD, PANEL, INK, MUTED = (118, 103, 52), (20, 20, 30), (236, 230, 216), (169, 163, 180)
AMBER, CYAN, GREEN, RED = (255, 191, 64), (0, 229, 255), (105, 240, 174), (255, 82, 82)

# les places de l'arc : les creatures hautes aux bords (Q9), le Kobold sur la place 1
ROW = [(1, "../sprites/slimes/tier_1/slime.aseprite", dict(hp="14/14", pct=1.0, right=[dc.FIRE]), ("⚡", "5", (255, 152, 0))),
       (1, "../sprites/kobold/tier_1/kobold.aseprite", dict(hp="22/30", pct=0.73, armor="6", veil=1.0, left=[dc.WARD]), ("\U0001F6E1", "+6", (68, 138, 255))),
       (1, "../sprites/gobelin/tier_1/gobelin.aseprite", dict(hp="12/18", pct=0.67), ("⚡", "8", (255, 112, 0))),
       (2, None, dict(hp="46/60", pct=0.77, left=[dc.MIGHT], right=[dc.FIRE, dc.SHOCK, dc.FROST]), ("\U0001F525", "14", (230, 60, 40))),
       (3, None, dict(hp="40/40", pct=1.0), ("\U0001F528", "22", (183, 28, 28)))]
NAMES = ["Slime", "Kobold", "Gobelin", "Squelette", "Faucheuse"]
LEVELS = [1, 1, 1, 2, 3]
HAND = [("FRAPPE", (74, 28, 28), 1), ("DÉFENSE", (24, 40, 72), 1), ("ATTAQUE RAPIDE", (74, 28, 28), 0),
        ("PERCÉE", (74, 28, 28), 2), ("REMPART BRISÉ", (74, 28, 28), 2)]
SIGNATURES = [("Bouclier Sacré", "Compétence", 1, None, (68, 138, 255)), ("Châtiment", "Attaque", 1, 1, (231, 76, 60))]
HERO = dict(hp=52, max=70, armor=6, might=2, mana=2, mana_max=3, bonus=[("\U0001F33F", "2", GREEN)], malus=[("\U0001F525", "1", RED)])


def f(size, bold=True):
    return dc.font(size, "segoeuib.ttf" if bold else "segoeui.ttf")


def emoji(size):
    return dc.font(size, "seguiemj.ttf")


def outlined(d, xy, text, fnt, fill, anchor="mm", stroke=3):
    d.text(xy, text, font=fnt, fill=fill, anchor=anchor, stroke_width=stroke, stroke_fill=(10, 8, 14, 255))


def panel(canvas, box, radius=10, alpha=225, border=GOLD):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, radius, fill=PANEL + (alpha,), outline=border + (255,), width=2)
    canvas.alpha_composite(layer)


# --- la scene : decor, heros, ennemis, main -------------------------------------------------------------------

def arc_feet(i, rx):
    a = math.radians((-64, -32, 0, 32, 64)[i])
    return round(960 + rx * math.sin(a)), round(HERO_FEET - 110 - 300 * math.cos(a))


def hero(canvas, path):
    im = Image.open(path).convert("RGBA")
    im = im.resize((round(im.width * HERO_H / im.height), HERO_H), Image.LANCZOS)
    shadow = Image.new("RGBA", (im.width + 40, 30), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse([0, 4, shadow.width - 1, 26], fill=(0, 0, 0, 110))
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(4)), (W // 2 - shadow.width // 2, HERO_FEET - 16))
    canvas.alpha_composite(im, (W // 2 - im.width // 2, HERO_FEET - HERO_H))
    body = im.getchannel("A").getbbox()
    return W // 2 - im.width // 2 + body[0], HERO_FEET - HERO_H + body[1], W // 2 - im.width // 2 + body[2]


def intent_pip(canvas, cx, cy, intent, big=False):
    icon, value, col = intent
    d = ImageDraw.Draw(canvas)
    k = 1.5 if big else 1.25
    fnt, ico = f(round(15 * k)), emoji(round(15 * k))
    w = round((24 + d.textlength(value, font=fnt) / k + 14) * k)
    h = round(22 * k)
    box = [cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2]
    d.rounded_rectangle(box, round(7 * k), fill=(12, 10, 16, 235), outline=col + (255,), width=2)
    d.text((box[0] + 15 * k, cy + 1), icon, font=ico, embedded_color=True, anchor="mm")
    outlined(d, (box[0] + 27 * k, cy), value, fnt, col + (255,), anchor="lm", stroke=2)


def enemies(canvas, sprites, rx=760, intents_on_heads=True, big_intents=False):
    """L'arc, du plus lointain au plus proche : chaque creature, sa barre dans sa ronce, ses statuts sous ses pieds."""
    order = sorted(range(5), key=lambda i: arc_feet(i, rx)[1])
    heads = {}
    for i in order:
        tier, _, state, intent = ROW[i]
        im = sprites[i]
        fx, fy = arc_feet(i, rx)
        left, top = fx - im.width // 2, fy - (im.height - MARGE - 1)
        canvas.alpha_composite(im, (left, top))
        head = top + im.getchannel("A").getbbox()[1]
        bar_top = head - 13 * mb.U - 10
        mb.enemy_bar(canvas, fx, bar_top, tier, state)
        mb.statuses(canvas, fx, fy + 4, state.get("left", []), state.get("right", []))
        if intents_on_heads:
            intent_pip(canvas, fx, bar_top - mb.BORDER[tier] * mb.U - (20 if big_intents else 16), intent, big_intents)
        heads[i] = (fx, head)
    return heads


def hand(canvas, cy=HAND_CY, spread=4.8, scale=1.0, hover=None):
    """La main en eventail sur un cercle de 1620 px ; scale la reduit (eventail et cartes), hover fait sortir une carte."""
    fnt, small, cost = f(13), f(11, False), f(15)
    tiles = []
    for i, (name, col, mana) in enumerate(HAND):
        tile = Image.new("RGBA", (167, 233), (0, 0, 0, 0))
        d = ImageDraw.Draw(tile)
        d.rounded_rectangle([0, 0, 166, 232], 12, fill=col + (255,), outline=(201, 176, 112, 200), width=2)
        d.rounded_rectangle([14, 52, 152, 150], 6, fill=tuple(max(0, c - 22) for c in col) + (255,))
        d.text((92, 24), name, font=fnt, fill=(255, 255, 255, 255), anchor="mm")
        d.text((83, 214), "Attaque" if col[0] > col[2] else "Compétence", font=small, fill=(220, 210, 190, 255), anchor="mm")
        d.ellipse([6, 6, 32, 32], fill=(30, 90, 200, 255), outline=(200, 230, 255, 255), width=2)
        d.text((19, 19), str(mana), font=cost, fill=(255, 255, 255, 255), anchor="mm")
        k = scale * (1.2 if i == hover else 1.0)
        if k != 1.0:
            tile = tile.resize((round(167 * k), round(233 * k)), Image.LANCZOS)
        a = 0 if i == hover else (i - 2) * spread
        tile = tile.rotate(-a, resample=Image.BICUBIC, expand=True)
        a = (i - 2) * spread
        x = W / 2 + 1620 * scale * math.sin(math.radians(a))
        y = cy + 1620 * scale * (1 - math.cos(math.radians(a))) - (60 if i == hover else 0)
        tiles.append((i == hover, tile, (round(x - tile.width / 2), round(y - tile.height / 2))))
    for _, tile, pos in sorted(tiles, key=lambda t: t[0]):
        canvas.alpha_composite(tile, pos)


# --- les pieces de l'interface ----------------------------------------------------------------------------------

def top_corners(canvas, compact=False):
    d = ImageDraw.Draw(canvas)
    outlined(d, (20, 22), "Acte 1 · Niveau 3", f(20 if compact else 24), AMBER + (255,), anchor="lm")
    ico = emoji(26 if compact else 32)
    for k, icon in enumerate(("⏸", "\U0001F0CF", "\U0001F50A")):
        x = W - 48 - k * 56
        if not compact:
            d.rounded_rectangle([x - 24, 4, x + 24, 52], 10, fill=(12, 10, 16, 150))
        d.text((x, 28), icon, font=ico, embedded_color=True, anchor="mm")


def crystals(canvas, x, y, size=24, gap=8, vertical=False):
    d = ImageDraw.Draw(canvas)
    for k in range(HERO["mana_max"]):
        cx = x + (0 if vertical else k * (size + gap)) + size / 2
        cy = y + (k * (size + gap) if vertical else 0) + size / 2
        pts = [(cx, cy - size / 2), (cx + size * 0.38, cy), (cx, cy + size / 2), (cx - size * 0.38, cy)]
        full = k < HERO["mana"]
        d.polygon(pts, fill=(64, 160, 255, 255) if full else (24, 32, 52, 255), outline=(200, 230, 255, 255) if full else (80, 100, 140, 255))
        if full:
            d.polygon([(cx, cy - size / 2 + 4), (cx + size * 0.18, cy - 2), (cx, cy)], fill=(190, 230, 255, 255))


def hp_bar(canvas, left, top, width, height=26, with_stats=True, font_size=16):
    pct = HERO["hp"] / HERO["max"]
    dc.rounded(canvas, Image.new("RGBA", (width, height), (0, 0, 0, 210)), left, top, 6)
    dc.rounded(canvas, dc.gradient((width * pct - 4, height - 6), [(27, 94, 32, 255), (67, 160, 71, 255), (129, 199, 132, 255)]), left + 2, top + 3, 4)
    dc.rounded(canvas, dc.gradient((width * 0.35, height - 2), [(68, 138, 255, 90), (64, 196, 255, 140)]), left + 1, top + 1, 5)
    d = ImageDraw.Draw(canvas)
    outlined(d, (left + width / 2, top + height / 2), f"{HERO['hp']} / {HERO['max']} PV", f(font_size), (255, 255, 255, 255), stroke=2)
    if with_stats:
        stat_pair(canvas, left - 10, top + height / 2, "right")


def stat_pair(canvas, x, cy, align):
    d = ImageDraw.Draw(canvas)
    items = [("⚡", f"{HERO['might']}", AMBER), ("\U0001F6E1", f"{HERO['armor']}", CYAN)]
    fnt, ico = f(17), emoji(19)
    widths = [26 + d.textlength(v, font=fnt) + 12 for _, v, _ in items]
    cx = x - sum(widths) if align == "right" else x
    for (icon, v, col), w in zip(items, widths):
        d.text((cx + 11, cy + 1), icon, font=ico, embedded_color=True, anchor="mm")
        outlined(d, (cx + 24, cy), v, fnt, col + (255,), anchor="lm", stroke=2)
        cx += w


def status_chips(canvas, x, y, scale=1.0):
    d = ImageDraw.Draw(canvas)
    ico, fnt = emoji(round(18 * scale)), f(round(14 * scale))
    for icon, v, col in HERO["bonus"] + HERO["malus"]:
        w = round(54 * scale)
        d.rounded_rectangle([x, y, x + w, y + round(30 * scale)], 6, fill=(12, 10, 16, 220), outline=col + (200,), width=2)
        d.text((x + 15 * scale, y + 15 * scale + 1), icon, font=ico, embedded_color=True, anchor="mm")
        outlined(d, (x + 38 * scale, y + 15 * scale), v, fnt, col + (255,), stroke=2)
        x += w + 6


def hero_tabs(canvas, left, top, right):
    """Les statuts du heros contre ses flancs, comme les languettes de Flame : bonus a gauche, malus a droite."""
    d = ImageDraw.Draw(canvas)
    ico, fnt = emoji(22), f(14)
    for side, entries in (("l", HERO["bonus"]), ("r", HERO["malus"])):
        x = left - 44 if side == "l" else right + 8
        for k, (icon, v, col) in enumerate(entries):
            y = top + 70 + k * 52
            d.rounded_rectangle([x, y, x + 36, y + 46], 6, fill=(20, 20, 30, 235), outline=GOLD + (255,), width=2)
            d.text((x + 18, y + 15), icon, font=ico, embedded_color=True, anchor="mm")
            outlined(d, (x + 18, y + 35), v, fnt, col + (255,), stroke=2)


def signature_tile(canvas, box, sig, compact=False):
    name, kind, cost, cooldown, col = sig
    ready = cooldown is None
    panel(canvas, box, 8, 235, col if ready else (90, 90, 100))
    d = ImageDraw.Draw(canvas)
    x0, y0, x1, y1 = box
    d.ellipse([x0 + 8, y0 + 8, x0 + 32, y0 + 32], fill=(30, 90, 200, 255), outline=(200, 230, 255, 255), width=2)
    d.text((x0 + 20, y0 + 20), str(cost), font=f(14), fill=(255, 255, 255, 255), anchor="mm")
    d.text((x0 + 42, y0 + 20), name, font=f(15 if not compact else 14), fill=(INK if ready else MUTED) + (255,), anchor="lm")
    if not compact:
        d.text((x0 + 42, y0 + 42), f"{kind} · niv. 1", font=f(11, False), fill=MUTED + (255,), anchor="lm")
    d.text((x1 - 10, y1 - 14), "Recharge : 1 tour" if not ready else "Prête", font=f(12), fill=(AMBER if not ready else GREEN) + (255,), anchor="rm")


def medallion(canvas, cx, cy, sig, r=40):
    name, _, cost, cooldown, col = sig
    ready = cooldown is None
    d = ImageDraw.Draw(canvas)
    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    if ready:
        ImageDraw.Draw(glow).ellipse([cx - r - 8, cy - r - 8, cx + r + 8, cy + r + 8], fill=col + (110,))
        canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(6)))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(20, 20, 30, 240), outline=(col if ready else (90, 90, 100)) + (255,), width=3)
    d.text((cx, cy - 4), "\U0001F6E1" if "Bouclier" in name else "⚔", font=emoji(30), embedded_color=True, anchor="mm")
    if not ready:
        d.ellipse([cx - r + 3, cy - r + 3, cx + r - 3, cy + r - 3], fill=(0, 0, 0, 120))
        outlined(d, (cx, cy), "1", f(28), (255, 255, 255, 255))
    d.ellipse([cx - r - 4, cy - r - 4, cx - r + 22, cy - r + 22], fill=(30, 90, 200, 255), outline=(200, 230, 255, 255), width=2)
    d.text((cx - r + 9, cy - r + 9), str(cost), font=f(14), fill=(255, 255, 255, 255), anchor="mm")
    outlined(d, (cx, cy + r + 14), name, f(14), INK + (255,), stroke=3)


def end_turn(canvas, box, big=False):
    x0, y0, x1, y1 = box
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, 12, fill=(46, 125, 50, 245), outline=(165, 214, 167, 255), width=3)
    canvas.alpha_composite(layer)
    d = ImageDraw.Draw(canvas)
    outlined(d, ((x0 + x1) / 2, (y0 + y1) / 2), "Fin de tour", f(22 if big else 18), (255, 255, 255, 255), stroke=2)


def seal(canvas, cx, cy, r=58):
    d = ImageDraw.Draw(canvas)
    pts = [(cx + (r + (6 if k % 2 else 0)) * math.cos(k * math.pi / 12), cy + (r + (6 if k % 2 else 0)) * math.sin(k * math.pi / 12)) for k in range(24)]
    d.polygon(pts, fill=(130, 30, 30, 255), outline=(220, 150, 110, 255))
    d.ellipse([cx - r + 10, cy - r + 10, cx + r - 10, cy + r - 10], outline=(220, 150, 110, 255), width=2)
    outlined(d, (cx, cy - 10), "FIN DE", f(17), (255, 236, 210, 255), stroke=2)
    outlined(d, (cx, cy + 12), "TOUR", f(21), (255, 236, 210, 255), stroke=2)


def mana_orb(canvas, cx=465, cy=1000):
    d = ImageDraw.Draw(canvas)
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).ellipse([cx - 70, cy - 70, cx + 70, cy + 70], fill=(12, 20, 40, 220), outline=(100, 170, 255, 255), width=3)
    canvas.alpha_composite(layer)
    outlined(d, (cx, cy - 8), "2/3", f(34), (190, 225, 255, 255), stroke=3)
    crystals(canvas, cx - 40, cy + 30, size=18, gap=6)


def turn_counter(canvas, xy, anchor="mm", size=16):
    outlined(ImageDraw.Draw(canvas), xy, "Tour 3", f(size), MUTED + (255,), anchor=anchor, stroke=2)


def pile(canvas, cx, cy, label, count, flip=False, scale=1.0):
    d = ImageDraw.Draw(canvas)
    w, h = round(46 * scale), round(64 * scale)
    for k in range(3, -1, -1):
        ox = (-k if flip else k) * 3
        d.rounded_rectangle([cx - w / 2 + ox, cy - h / 2 - k * 3, cx + w / 2 + ox, cy + h / 2 - k * 3], 6,
                            fill=(60, 40, 30, 255) if not flip else (40, 36, 52, 255), outline=(201, 176, 112, 255), width=2)
    outlined(d, (cx, cy - 6), str(count), f(round(22 * scale)), (255, 255, 255, 255), stroke=3)
    if label:
        outlined(d, (cx, cy + h / 2 + 14), label, f(13), MUTED + (255,), stroke=2)


def intents_list(canvas, box, sprites_order=range(5)):
    panel(canvas, box)
    d = ImageDraw.Draw(canvas)
    x0, y0, x1, _ = box
    d.text((x0 + 14, y0 + 20), "INTENTIONS ENNEMIES", font=f(13), fill=AMBER + (255,), anchor="lm")
    for n, i in enumerate(sprites_order):
        y = y0 + 54 + n * 38
        d.text((x0 + 14, y), f"niv. {LEVELS[i]}", font=f(12, False), fill=MUTED + (255,), anchor="lm")
        d.text((x0 + 62, y), NAMES[i], font=f(14), fill=INK + (255,), anchor="lm")
        intent_pip(canvas, x1 - 46, y, ROW[i][3])


# --- les quatre dispositions -----------------------------------------------------------------------------------

def colonnes(canvas, sprites, paladin):
    """1. Les colonnes : les widgets d'aujourd'hui gardes, ranges en deux colonnes ; l'arc resserre entre elles."""
    hero(canvas, paladin)
    enemies(canvas, sprites, rx=600, intents_on_heads=False)
    hand(canvas)
    top_corners(canvas)
    # a gauche : les signatures, puis la fiche du heros, puis la pioche
    for k, sig in enumerate(SIGNATURES):
        signature_tile(canvas, (20, 330 + k * 92, 260, 414 + k * 92), sig)
    panel(canvas, (20, 640, 260, 960))
    d = ImageDraw.Draw(canvas)
    d.text((34, 662), "LE PALADIN", font=f(13), fill=AMBER + (255,), anchor="lm")
    hp_bar(canvas, 34, 682, 212, with_stats=False)
    stat_pair(canvas, 34, 730, "left")
    crystals(canvas, 34, 756, size=26)
    d.text((140, 769), "2 / 3 mana", font=f(13, False), fill=(144, 202, 249, 255), anchor="lm")
    d.text((34, 812), "EFFETS", font=f(12), fill=MUTED + (255,), anchor="lm")
    status_chips(canvas, 34, 828)
    d.text((34, 886), "Charge de foudre 1/3", font=f(12, False), fill=(255, 213, 79, 255), anchor="lm")
    d.text((34, 908), "Régénération : 2 trs", font=f(12, False), fill=MUTED + (255,), anchor="lm")
    pile(canvas, 64, 1022, None, 12)
    d.text((100, 1022), "Pioche", font=f(15), fill=INK + (255,), anchor="lm")
    # a droite : les intentions, la fin de tour, le compteur, la defausse
    intents_list(canvas, (1660, 80, 1900, 300), range(5))
    end_turn(canvas, (1680, 500, 1900, 560))
    turn_counter(canvas, (1790, 584))
    pile(canvas, 1856, 1022, None, 4, flip=True)
    d.text((1820, 1022), "Défausse", font=f(15), fill=INK + (255,), anchor="rm")


def coins(canvas, sprites, paladin):
    """2. Les coins : le heros porte ses PV comme les ennemis, chaque ennemi son intention ; le reste aux quatre coins."""
    left, top, right = hero(canvas, paladin)
    enemies(canvas, sprites)
    hand(canvas)
    top_corners(canvas)
    hp_bar(canvas, 960 - 110, top - 40, 220, height=24, with_stats=False, font_size=15)
    stat_pair(canvas, 960 - 62, top - 62, "left")
    hero_tabs(canvas, left, top, right)
    # en bas a gauche : les signatures, le mana contre la main, la pioche
    for k, sig in enumerate(SIGNATURES):
        signature_tile(canvas, (20, 760 + k * 78, 250, 830 + k * 78), sig, compact=True)
    mana_orb(canvas)
    pile(canvas, 300, 1010, "Pioche", 12)
    # en bas a droite : le tour, la fin de tour, la defausse
    turn_counter(canvas, (1780, 880))
    end_turn(canvas, (1660, 900, 1900, 966), big=True)
    pile(canvas, 1620, 1010, "Défausse", 4, flip=True)


def bandeau(canvas, sprites, paladin):
    """3. Le bandeau : tout ce qui est au joueur dans une console au bas de l'ecran, la main au milieu ; le plateau libre."""
    hero(canvas, paladin)
    enemies(canvas, sprites)
    band = Image.new("RGBA", (W, 200), (0, 0, 0, 0))
    px = band.load()
    for y in range(200):
        a = 0 if y < 20 else min(225, round((y - 20) * 225 / 60))
        for x in range(W):
            px[x, y] = (12, 10, 18, a)
    canvas.alpha_composite(band, (0, H - 200))
    ImageDraw.Draw(canvas).line([(0, H - 150), (W, H - 150)], fill=GOLD + (200,), width=2)
    hand(canvas, cy=HAND_CY + 6)
    top_corners(canvas)
    d = ImageDraw.Draw(canvas)
    # a gauche : le heros
    d.text((28, H - 128), "LE PALADIN", font=f(14), fill=AMBER + (255,), anchor="lm")
    hp_bar(canvas, 28, H - 110, 380, height=30, with_stats=False, font_size=17)
    stat_pair(canvas, 420, H - 95, "left")
    crystals(canvas, 28, H - 66, size=30, gap=8)
    d.text((150, H - 51), "mana", font=f(14, False), fill=(144, 202, 249, 255), anchor="lm")
    status_chips(canvas, 230, H - 66)
    pile(canvas, 600, H - 70, "Pioche", 12, scale=0.9)
    # a droite : les signatures, la fin de tour, le tour
    pile(canvas, 1320, H - 70, "Défausse", 4, flip=True, scale=0.9)
    for k, sig in enumerate(SIGNATURES):
        signature_tile(canvas, (1400 + k * 200, H - 132, 1588 + k * 200, H - 62), sig, compact=True)
    end_turn(canvas, (1400, H - 52, 1900, H - 12))
    turn_counter(canvas, (1900, H - 134), anchor="rm")


def scene(canvas, sprites, paladin):
    """4. Sur la scene : aucun panneau. Les signatures autour du heros, le mana contre la main, un sceau pour finir le tour."""
    left, top, right = hero(canvas, paladin)
    enemies(canvas, sprites, big_intents=True)
    hand(canvas)
    top_corners(canvas, compact=True)
    frame, b = mb.bar_frame(1)
    hp_bar(canvas, 960 - 88, top - 44, 176, height=26, with_stats=False, font_size=15)
    canvas.alpha_composite(frame, (960 - 88 - b * mb.U, top - 44 - b * mb.U))
    stat_pair(canvas, 960 + 100, top - 31, "left")
    mb.statuses(canvas, 960, HERO_FEET - 16, HERO["bonus"], HERO["malus"])
    medallion(canvas, left - 70, 690, SIGNATURES[0])
    medallion(canvas, right + 70, 690, SIGNATURES[1])
    crystals(canvas, 560, 868, size=34, gap=10, vertical=True)
    seal(canvas, 1395, 950)
    turn_counter(canvas, (1395, 1030))
    pile(canvas, 70, 1010, "Pioche", 12, scale=0.85)
    pile(canvas, W - 70, 1010, "Défausse", 4, flip=True, scale=0.85)


MIXTE_FEET = 940  # le heros et l'arc descendus de 140 px : la main au repos ne depasse plus que de 58 px


def mixte(canvas, sprites, paladin, survol=False, board=None):
    """5. Le melange du proprietaire (27/11) : la scene, avec l'orbe du mana, la barre et les languettes du heros des coins ;
    la main au repos a 50 %, a moitie sous le bas de l'ecran ; au survol, toute la main remonte a sa taille normale.
    Le sceau de fin de tour ne suit pas la main : il est le symetrique de l'orbe du mana. board(canvas), s'il est donne,
    pose les ennemis a la place de l'arc a cinq places."""
    left, top, right = hero(canvas, paladin)
    if board:
        board(canvas)
    else:
        enemies(canvas, sprites, big_intents=True)
    top_corners(canvas, compact=True)
    hp_bar(canvas, 960 - 110, top - 40, 220, height=24, with_stats=False, font_size=15)
    stat_pair(canvas, 960 - 62, top - 62, "left")
    hero_tabs(canvas, left, top, right)
    medallion(canvas, left - 110, HERO_FEET - 120, SIGNATURES[0])
    medallion(canvas, right + 110, HERO_FEET - 120, SIGNATURES[1])
    mana_orb(canvas)
    pile(canvas, 70, 1010, "Pioche", 12, scale=0.85)
    pile(canvas, W - 70, 1010, "Défausse", 4, flip=True, scale=0.85)
    # le sceau, independant de la main : le symetrique de l'orbe du mana par rapport au centre de l'ecran
    seal(canvas, W - 465, 1000, r=60)
    turn_counter(canvas, (W - 465, 915))
    if survol:
        hand(canvas, hover=1)
    else:
        hand(canvas, cy=H, scale=0.5)


def mixte_survol(canvas, sprites, paladin):
    mixte(canvas, sprites, paladin, survol=True)


LAYOUTS = dict(colonnes=colonnes, coins=coins, bandeau=bandeau, scene=scene, mixte=mixte, mixte_survol=mixte_survol)


def main():
    decor, sortie, paladin, squelette, faucheuse = sys.argv[2:7]
    paths = [ROW[0][1], ROW[1][1], ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"interfaces_{i}") for i, p in enumerate(paths)]
    global HERO_FEET
    for name, layout in LAYOUTS.items():
        HERO_FEET = MIXTE_FEET if name.startswith("mixte") else 800
        canvas = dc.backdrop(decor)
        layout(canvas, sprites, paladin)
        canvas.convert("RGB").save(f"{sortie}_{name}.png")
        print(f"{sortie}_{name}.png")


if __name__ == "__main__":
    main()
