"""Maquettes des questions P3, P4, P5, P7 et P8 de la spec du tier 1 (2026-12-01), en 1080p.

    python maquettes_tier1.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient les neuf sprites du tier 1 exportes par art_src/tools/export_jeu.py,
<nom>.png (calque Creature) et <nom>_ombre.png (calque Ombre), dans un dossier temporaire.

Les mesures sont lues dans le code de feat/v0.6.4-bestiaire-tier-1 (01/12/2026) :
  - l'arc : lib/game/systems/arc_layout.dart (centre 960, 830 ; 760 x 300 ; 32 deg jusqu'a cinq, 128/(n-1) au-dela) ;
  - la pile d'un ennemi : lib/game/systems/ornament_layout.dart (barre 176 x 26 a 86 au-dessus de la couronne,
    marque du tier x2, pastilles hautes de 33 a 4 au-dessus, statuts a 38 au-dessus de la couronne au pas de 46) ;
  - les pastilles : lib/game/components/entities/enemy_crest.dart (fond 0xEB0C0A10, lisere 2, rayon 10,
    icone Material 22 a 22,5, valeur 22 grasse cernee a 40,5) ; les statuts : ornament_paint.dart (emoji 22,
    valeur 16 cernee a +13, +13) ;
  - le heros : pieds en (960, 940) (board_unit.dart), barre 220 x 24 a 40 au-dessus de la couronne ;
  - la fiche : lib/ui/widgets/hud/enemy_sheet_panel.dart (310 de large, textes 12 a 14) ;
  - l'infobulle : lib/ui/widgets/hud/intent_tooltip.dart (280 de large au plus, 13 gras puis 12) ;
  - les textes flottants : lib/game/components/floating_text.dart (26 gras, ombre noire 2, 2).
Le HUD (orbe, sceau, piles, main, medaillons) reprend maquette_interfaces.py de l'etude du plateau sans cadre.
C'est une maquette, pas le jeu.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
TOOLS = os.path.join(REPO, "art_src", "tools")
MAQ = os.path.join(REPO, "docs", "possible_upgrades", "27-11-2026_plateau_sans_cadre", "maquettes")
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.argv = [sys.argv[0], TOOLS]          # maquette_barre lit le dossier des outils en sys.argv[1]
sys.path.insert(0, MAQ)

import maquette_interfaces as mi  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter, ImageFont  # noqa: E402

dc = mi.dc
W, H = 1920, 1080
INK = (10, 8, 14)
GREEN = (105, 240, 174)        # 0xFF69F0AE, le vert des bonus
RED = (255, 82, 82)            # 0xFFFF5252
DMG = (248, 113, 113)          # 0xFFF87171, le texte des degats
SHIELD_TXT = (59, 130, 246)    # 0xFF3B82F6, l'armure perdue
AMBER = (255, 191, 64)
GUARD = 56

ICONS = ImageFont.truetype(os.path.join(REPO, "build", "flutter_assets", "fonts", "MaterialIcons-Regular.otf"), 22)
CP = dict(bolt=0xE0EE, flash_on=0xE293, ac_unit_r=0xF516, science_r=0xF012F, fire_r=0xF86B, flash_on_r=0xF76D,
          favorite_r=0xF738, paid_r=0xF0040, shield=0xE596)
QUICK = (243, 156, 18)          # 0xFFF39C12, Attaque Rapide
LBLUE, ORANGE_A, AMBER_A, GREEN_A, GOLD = (64, 196, 255), (255, 171, 64), (255, 215, 64), (105, 240, 174), (255, 213, 79)

ENEMIES = {
    "rat": dict(sprite="rat", name="Rat", hp=8, pips=[("bolt", QUICK, "3")]),
    "givre": dict(sprite="slime_givre", name="Slime de givre", hp=18,
                  pips=[("bolt", QUICK, "3"), ("ac_unit_r", LBLUE, "2")], traits=[("↩️", "50 %")]),
    "braise": dict(sprite="slime_braise", name="Slime de braise", hp=18,
                   pips=[("bolt", QUICK, "3"), ("fire_r", ORANGE_A, "1")], traits=[("↩️", "50 %")]),
    "orage": dict(sprite="slime_orage", name="Slime d'orage", hp=18,
                  pips=[("bolt", QUICK, "4"), ("flash_on_r", AMBER_A, "1")], traits=[("↩️", "50 %")]),
    "araignee": dict(sprite="araignee", name="Araignée venimeuse", hp=16,
                     pips=[("bolt", QUICK, "2"), ("science_r", GREEN_A, "1")]),
    "corbeau": dict(sprite="corbeau", name="Corbeau charognard", hp=16,
                    pips=[("bolt", QUICK, "4"), ("favorite_r", GREEN_A, "50 %")]),
    "kobold": dict(sprite="kobold", name="Kobold éclaireur", hp=14, pips=[("bolt", QUICK, "4")], traits=[("💨", "20 %")]),
    "gobelin": dict(sprite="gobelin", name="Gobelin", hp=28, pips=[("bolt", QUICK, "5"), ("paid_r", GOLD, "5")]),
}
MARK = Image.open(os.path.join(REPO, "assets", "data", "tier_marks", "tier_1.png")).convert("RGBA").resize((24, 24), Image.NEAREST)
_cache = {}


def f(size, bold=True):
    return dc.font(size, "segoeuib.ttf" if bold else "segoeui.ttf")


def emo(size):
    return dc.font(size, "seguiemj.ttf")


def sprite(name):
    if name not in _cache:
        body = Image.open(os.path.join(SPRITES, f"{name}.png")).convert("RGBA")
        shadow = Image.open(os.path.join(SPRITES, f"{name}_ombre.png")).convert("RGBA")
        _cache[name] = (body, shadow)
    return _cache[name]


def metrics(im):
    """sprite_metrics.dart : le sol a H - 12, les pieds au milieu, la couronne au plus haut pixel opaque."""
    x0, y0, x1, _ = im.getchannel("A").getbbox()
    ground, fx = im.height - 12, im.width // 2
    return dict(ground=ground, feetX=fx, top=y0, left=fx - x0, right=x1 - fx, height=ground - y0)


def place_on_arc(ents):
    """arc_layout.dart:placeOnArc, sans la passe de la hauteur (aucune maquette ne la declenche)."""
    n, low, high = len(ents), 960 - 770, 960 + 770
    step = 32.0 if n <= 5 else 128 / (n - 1)
    while step >= 12:
        angles = [(i - (n - 1) / 2) * step * math.pi / 180 for i in range(n)]
        xs = [960 + 760 * math.sin(a) for a in angles]
        if any(xs[i + 1] - xs[i] < ents[i]["right"] + ents[i + 1]["left"] + 24 for i in range(n - 1)):
            break
        if xs[0] - ents[0]["left"] >= low and xs[-1] + ents[-1]["right"] <= high:
            return [(xs[i], 830 - 300 * math.cos(angles[i])) for i in range(n)]
        step -= 1
    total = sum(e["left"] + e["right"] for e in ents) + 24 * (n - 1)
    cur, feet = 960 - total / 2, []
    for e in ents:
        x = cur + e["left"]
        t = max(-1, min(1, (x - 960) / 760))
        feet.append((x, 830 - 300 * math.sqrt(1 - t * t)))
        cur += e["left"] + e["right"] + 24
    return feet


# --- les pieces dessinees ---------------------------------------------------------------------------------------

def outlined(d, xy, text, fnt, fill, anchor="mm", stroke=2):
    d.text(xy, text, font=fnt, fill=fill, anchor=anchor, stroke_width=stroke, stroke_fill=INK + (255,))


def pip_width(value):
    return 57 + ImageDraw.Draw(Image.new("L", (1, 1))).textlength(value, font=f(22))


def pip(canvas, left, bottom, icon, color, value, struck=False, hover=None):
    d = ImageDraw.Draw(canvas)
    w = pip_width(value)
    box = [left, bottom - 33, left + w, bottom]
    d.rounded_rectangle(box, 10, fill=(12, 10, 16, 235))
    d.rounded_rectangle([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], 9, outline=(hover or color) + (255,), width=3 if hover else 2)
    cy = bottom - 16.5
    d.text((left + 22.5, cy), chr(CP[icon]), font=ICONS, fill=color + (255,), anchor="mm")
    outlined(d, (left + 40.5, cy), value, f(22), color + (255,), anchor="lm")
    if struck:
        tw = d.textlength(value, font=f(22))
        d.line([(left + 40.5, cy + 1), (left + 40.5 + tw, cy + 1)], fill=color + (255,), width=2)
    return box


def pips(canvas, cx, bottom, entries, struck=False):
    widths = [pip_width(v) for _, _, v in entries]
    x = cx - (sum(widths) + 6 * (len(widths) - 1)) / 2
    boxes = []
    for (icon, col, v), w in zip(entries, widths):
        boxes.append(pip(canvas, x, bottom, icon, (158, 158, 158) if struck else col, v, struck))
        x += w + 6
    return boxes


def status_icon(d, x, y, glyph, value, color):
    d.text((x, y), glyph, font=emo(22), embedded_color=True, anchor="mm")
    outlined(d, (x + 13, y + 13), value, f(16), color + (255,))


def status_row(canvas, cx, y, entries):
    """entries : (glyph, valeur, couleur) dans l'ordre d'A20 ; trois montrees, puis « +N »."""
    d = ImageDraw.Draw(canvas)
    shown, hidden = entries[:3], entries[3:]
    n = len(shown)
    for i, (g, v, col) in enumerate(shown):
        status_icon(d, cx + (i - (n - 1) / 2) * 46, y, g, v, col)
    if hidden:
        third = cx + 46
        x0, y0 = third + 26, y + 22 - 11
        d.rounded_rectangle([x0, y0, x0 + 38, y0 + 22], 11, fill=(20, 20, 30, 240))
        d.rounded_rectangle([x0 + 1, y0 + 1, x0 + 37, y0 + 21], 10, outline=(118, 103, 52, 255), width=2)
        outlined(d, (x0 + 19, y0 + 11), f"+{len(hidden)}", f(14), AMBER + (255,))


def floating(canvas, xy, text, color, size=26):
    """Un texte flottant : 26 gras, ombre noire a 90 % decalee de (2, 2), floue de 4 ; un emoji en tete se dessine
    a part (la police d'emoji de repli, comme Flutter)."""
    fnt = f(size)
    glyph = None
    if text and ord(text[0]) > 0x2000:
        glyph, text = text.split(" ", 1)
    d0 = ImageDraw.Draw(Image.new("L", (1, 1)))
    gw = (size + 6) if glyph else 0
    tw = d0.textlength(text, font=fnt)
    x = xy[0] - (gw + tw) / 2
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).text((x + gw + 2, xy[1] + 2), text, font=fnt, fill=(0, 0, 0, 230), anchor="lm")
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(2)))
    d = ImageDraw.Draw(canvas)
    if glyph:
        d.text((x + size / 2, xy[1]), glyph, font=emo(size - 4), embedded_color=True, anchor="mm")
    d.text((x + gw, xy[1]), text, font=fnt, fill=color + (255,), anchor="lm")


def health_bar(canvas, left, top, width, height, pct, colors, text, font_size, veil=0.0):
    """linear_progress_bar.dart et combat_health_bar.dart, a 2 px par pixel de cadre : fond noir a 200, rayon 8,
    remplissage en retrait de 3 x 4 au degrade de sa longueur, voile d'armure, liseré blanc a 80, texte gras ombre."""
    U = 2
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    ld.rounded_rectangle([left, top, left + width - 1, top + height - 1], 4 * U, fill=(0, 0, 0, 200))
    canvas.alpha_composite(lay)
    fw = width * max(0.0, min(1.0, pct)) - 3 * U
    if fw > 0:
        dc.rounded(canvas, dc.gradient((fw, height - 4 * U), [c + (255,) for c in colors]), left + 1.5 * U, top + 2 * U, 2 * U)
    if veil > 0:
        dc.rounded(canvas, dc.gradient((width * veil - U, height - U), [(68, 138, 255, 115), (64, 196, 255, 166)]), left + 0.5 * U, top + 0.5 * U, 3.5 * U)
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle([left, top, left + width - 1, top + height - 1], 4 * U, outline=(255, 255, 255, 80), width=U)
    canvas.alpha_composite(lay)
    fnt = f(font_size)
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).text((left + width / 2 + U, top + height / 2 + U), text, font=fnt, fill=(0, 0, 0, 255), anchor="mm")
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(1)))
    ImageDraw.Draw(canvas).text((left + width / 2, top + height / 2), text, font=fnt, fill=(255, 255, 255, 255), anchor="mm")


ENEMY_FILL = [(139, 0, 0), (231, 76, 60), (255, 118, 117)]
HERO_FILL = [(30, 130, 76), (39, 174, 96), (88, 214, 141)]


def frost(im):
    """Le voile de givre d'un ennemi gele : 0xFF81D4FA a 45 % sur sa silhouette."""
    veil = Image.new("RGBA", im.size, (129, 212, 250, 0))
    veil.putalpha(im.getchannel("A").point(lambda a: round(a * 0.45)))
    out = im.copy()
    out.alpha_composite(veil)
    return out


def amber_outline(im):
    body = im.getchannel("A").point(lambda a: 255 if a else 0)
    halo = body.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(5)).point(lambda a: round(a * 150 / 255))
    ring = body.filter(ImageFilter.MaxFilter(5))
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(Image.new("RGBA", im.size, AMBER + (255,)), (0, 0), halo)
    out.paste(Image.new("RGBA", im.size, AMBER + (255,)), (0, 0), ring)
    out.alpha_composite(im)
    return out


# --- la scene -----------------------------------------------------------------------------------------------------

class Scene:
    def __init__(self, board, hero=None):
        """board : liste de dicts {kind, hp, statuses (liste de (glyph, valeur, couleur) apres les traits),
        frozen, inspect}. hero : dict pour mi.HERO (hp, max, armor, might, bonus, malus)."""
        self.canvas = Image.open(os.path.join(REPO, "assets", "data", "locations", "forest", "combat.png")).convert("RGBA").resize((W, H), Image.NEAREST)
        self.board = board
        self.hero = dict(hp=52, max=70, armor=0, might=0, mana=3, mana_max=3, bonus=[], malus=[])
        self.hero.update(hero or {})
        self.geo = []
        self.floats = []
        for e in board:
            spec = ENEMIES[e["kind"]]
            body, shadow = sprite(spec["sprite"])
            e.update(spec=spec, body=body, shadow=shadow, m=metrics(body))
        feet = place_on_arc([e["m"] for e in board])
        for e, (x, y) in zip(board, feet):
            e["fx"], e["fy"] = round(x), round(y)
            e["crown"] = (e["fx"], e["fy"] - e["m"]["height"])

    def enemy(self, e):
        c = self.canvas
        m, body, shadow = e["m"], e["body"], e["shadow"]
        left, top = e["fx"] - m["feetX"], e["fy"] - m["ground"]
        if e.get("inspect"):
            return
        c.alpha_composite(shadow, (left, top))
        c.alpha_composite(frost(body) if e.get("frozen") else body, (left, top))
        cx, cy = e["crown"]
        bar_top = cy - 86
        hp = e.get("hp", e["spec"]["hp"])
        health_bar(c, cx - 88, bar_top, 176, 26, hp / e["spec"]["hp"], ENEMY_FILL, f"{hp}/{e['spec']['hp']}", 18)
        c.alpha_composite(MARK, (cx - 12, bar_top - 24))
        intent = e.get("pips", e["spec"]["pips"])
        if e.get("might"):
            intent = [(i, col, str(int(v) + e["might"])) if i == "bolt" else (i, col, v) for i, col, v in intent]
        e["pip_boxes"] = pips(c, cx, bar_top - 28, intent, struck=e.get("frozen", False))
        e["intent"] = intent
        traits = [(g, v, GREEN) for g, v in e["spec"].get("traits", [])]
        status_row(c, cx, cy - 38, traits + e.get("statuses", []))
        e["pile_top"] = (cx, cy - 147)
        e["body_center"] = (cx, (e["fy"] + cy) / 2)

    def hero_draw(self, veil=None):
        c = self.canvas
        body = Image.open(os.path.join(REPO, "assets", "data", "classes", "paladin", "combat.png")).convert("RGBA")
        shadow = Image.open(os.path.join(REPO, "assets", "data", "classes", "paladin", "combat_shadow.png")).convert("RGBA")
        m = metrics(body)
        left, top = 960 - m["feetX"], 940 - m["ground"]
        c.alpha_composite(shadow, (left, top))
        c.alpha_composite(body, (left, top))
        x0, y0, x1, _ = body.getchannel("A").getbbox()
        crown = top + y0
        self.hero_crown = crown
        self.hero_center = (960, (940 + crown) / 2)
        mi.HERO.clear()
        mi.HERO.update(self.hero)
        hh = self.hero
        health_bar(c, 960 - 110, crown - 40, 220, 24, hh["hp"] / hh["max"], HERO_FILL, f"{hh['hp']} / {hh['max']} PV", 15,
                   veil=hh["armor"] / hh["max"])
        mi.stat_pair(c, 960 - 62, crown - 62, "left")
        mi.hero_tabs(c, left + x0, crown, left + x1)
        mi.medallion(c, left + x0 - 110, 940 - 120, mi.SIGNATURES[0])
        mi.medallion(c, left + x1 + 110, 940 - 120, mi.SIGNATURES[1])

    def hud(self):
        c = self.canvas
        d = ImageDraw.Draw(c)
        outlined(d, (20, 22), "Acte 1 - Niveau : 2", f(22), AMBER + (255,), anchor="lm", stroke=3)
        for k, icon in enumerate(("⏸", "\U0001F0CF", "\U0001F50A")):
            d.text((W - 48 - k * 56, 28), icon, font=emo(26), embedded_color=True, anchor="mm")
        mi.mana_orb(c, 465, 1000)
        mi.pile(c, 70, 1010, "Pioche", 12, scale=0.85)
        mi.pile(c, W - 70, 1010, "Défausse", 4, flip=True, scale=0.85)
        mi.seal(c, W - 465, 1000, r=60)
        mi.turn_counter(c, (W - 465, 915))

    def render(self, inspect_sheet=None):
        order = sorted(self.board, key=lambda e: e["fy"])
        for e in order:
            self.enemy(e)
        self.hero_draw()
        mi.hand(self.canvas, cy=H, scale=0.5)
        if inspect_sheet is not None:
            self.canvas.alpha_composite(Image.new("RGBA", (W, H), (0, 0, 0, 140)))
            for e in self.board:
                if e.get("inspect"):
                    self.inspect(e, inspect_sheet)
        self.hud()
        for xy, text, col in self.floats:
            floating(self.canvas, xy, text, col)
        return self.canvas

    def inspect(self, e, sheet_info):
        m, body, shadow = e["m"], e["body"], e["shadow"]
        k = min(2.0, (e["fy"] - GUARD - 8) / m["height"])
        if e.get("frozen"):
            body = frost(body)
        big = body.resize((round(body.width * k), round(body.height * k)), Image.NEAREST)
        bigs = shadow.resize(big.size, Image.NEAREST)
        left = round(e["fx"] - m["feetX"] * k)
        top = round(e["fy"] - m["ground"] * k)
        self.canvas.alpha_composite(bigs, (left, top))
        self.canvas.alpha_composite(amber_outline(big), (left, top))
        x0, y0, x1, y1 = big.getchannel("A").getbbox()
        card = (left + x0, top + y0, left + x1, top + y1)
        if card[2] + 24 + 310 <= W - 16:
            sx = card[2] + 24
        else:
            sx = card[0] - 24 - 310
        sy = max(card[1], 16)
        self.sheet_box = sheet(self.canvas, sx, sy, sheet_info, 1)
        self.card = card


# --- la fiche ------------------------------------------------------------------------------------------------------

HINT, SECTION, TITLE_C, LEVEL_C = (201, 201, 214), (142, 142, 156), (255, 215, 64), (124, 124, 138)


def wrap(text, fnt, width):
    d = ImageDraw.Draw(Image.new("L", (1, 1)))
    words, lines, cur = text.split(" "), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if d.textlength(t, font=fnt) <= width:
            cur = t
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return lines


def is_emoji(ch):
    return ord(ch) >= 0x2190 and ch not in "→←"


def rich(d, xy, text, fnt, fill):
    """Un texte cale a gauche et centre en hauteur, ses emojis dans la police d'emoji (le repli de Flutter)."""
    x, y = xy
    run = ""
    size = fnt.size
    for ch in text + "\0":
        if ch == "\ufe0f":
            continue
        if ch != "\0" and not is_emoji(ch):
            run += ch
            continue
        if run:
            d.text((x, y), run, font=fnt, fill=fill, anchor="lm")
            x += d.textlength(run, font=fnt)
            run = ""
        if ch != "\0":
            d.text((x + size * 0.55, y), ch, font=emo(round(size * 0.92)), embedded_color=True, anchor="mm")
            x += size * 1.15


def sheet(canvas, x, y, info, s=1):
    """enemy_sheet_panel.dart, dessine a l'echelle s. info : title, level, hp, max, armor, might, pips, struck,
    intent_name, sentence, sections : liste de (titre, couleur, [(texte, aide)]) ; under_intent : lignes ajoutees
    sous la phrase de l'intention (option c)."""
    w = 310 * s
    inner = w - 30 * s
    lh = round(16 * s)
    ops = []
    yy = 13 * s

    def text(t, size, col, bold=True, gap=0):
        nonlocal yy
        for line in wrap(t, f(round(size * s), bold), inner):
            ops.append(("t", yy, line, round(size * s), col, bold))
            yy += lh
        yy += gap

    ops.append(("title", yy))
    yy += round(19 * s)
    ops.append(("div", yy + 6 * s))
    yy += 12 * s
    ops.append(("bar", yy))
    yy += 20 * s + 5 * s
    ops.append(("fig", yy))
    yy += lh
    ops.append(("div", yy + 6 * s))
    yy += 12 * s
    text("INTENTION", 12, SECTION)
    yy += 5 * s
    ops.append(("pips", yy))
    yy += round(22 * s) + 5 * s
    text(info["sentence"], 12, HINT, bold=False)
    for t, hint, col in info.get("under_intent", []):
        yy += 5 * s
        text(t, 12, col)
        if hint:
            text(hint, 12, HINT, bold=False)
    for title, col, entries in info["sections"]:
        yy += 5 * s
        text(title, 12, SECTION)
        for t, hint in entries:
            yy += 5 * s
            text(t, 12, col)
            if hint:
                text(hint, 12, HINT, bold=False)
    hgt = yy + 13 * s
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([x, y + 4 * s, x + w, y + hgt + 4 * s], 12 * s, fill=(0, 0, 0, 150))
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4 * s)))
    ld.rounded_rectangle([x, y, x + w, y + hgt], 12 * s, fill=(30, 30, 44, 245))
    ld.rounded_rectangle([x, y, x + w, y + hgt], 12 * s, outline=(255, 215, 64, 100), width=max(1, round(1.5 * s)))
    canvas.alpha_composite(layer)
    d = ImageDraw.Draw(canvas)
    X = x + 15 * s
    for op in ops:
        kind = op[0]
        if kind == "title":
            yt = y + op[1] + 9 * s
            tf = f(round(14 * s))
            d.text((X, yt), info["title"], font=tf, fill=TITLE_C + (255,), anchor="lm")
            tw = d.textlength(info["title"], font=tf) + len(info["title"]) * 0.5 * s
            d.text((X + tw + 8 * s, yt + 1 * s), info["level"], font=f(round(12 * s), False), fill=LEVEL_C + (255,), anchor="lm")
        elif kind == "div":
            d.line([(X, y + op[1]), (X + inner, y + op[1])], fill=(255, 255, 255, 31), width=max(1, s))
        elif kind == "bar":
            by = y + op[1]
            dc.rounded(canvas, Image.new("RGBA", (inner, 20 * s), (0, 0, 0, 200)), X, by, 6 * s)
            pct = info["hp"] / info["max"]
            if pct > 0:
                dc.rounded(canvas, dc.gradient((inner * pct, 20 * s), [(139, 0, 0, 255), (231, 76, 60, 255), (255, 118, 117, 255)]), X, by, 6 * s)
            d.text((X + inner / 2 + s, by + 10 * s + s), f"{info['hp']}/{info['max']}", font=f(round(12 * s)), fill=(0, 0, 0, 255), anchor="mm")
            d.text((X + inner / 2, by + 10 * s), f"{info['hp']}/{info['max']}", font=f(round(12 * s)), fill=(255, 255, 255, 255), anchor="mm")
        elif kind == "fig":
            fy = y + op[1] + 8 * s
            ic = ImageFont.truetype(ICONS.path, round(12 * s))
            d.text((X + 6 * s, fy), chr(CP["shield"]), font=ic, fill=(33, 150, 243, 255), anchor="mm")
            t1 = f"Armure {info['armor']}"
            d.text((X + 16 * s, fy), t1, font=f(round(12 * s)), fill=(0, 229, 255, 255), anchor="lm")
            x2 = X + 16 * s + d.textlength(t1, font=f(round(12 * s))) + 18 * s
            d.text((x2, fy), "⚡", font=emo(round(11 * s)), embedded_color=True, anchor="lm")
            d.text((x2 + 16 * s, fy), f"Puissance {info['might']}", font=f(round(12 * s)), fill=(255, 82, 82, 255), anchor="lm")
        elif kind == "pips":
            py = y + op[1]
            px = X
            for icon, col, val in info["pips"]:
                col = (158, 158, 158) if info.get("struck") else col
                vf = f(round(12 * s))
                cw = (6 + 14 + 4 + 6) * s + d.textlength(val, font=vf)
                bx = px + 6 * s
                lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
                ImageDraw.Draw(lay).rounded_rectangle([bx, py + 2 * s, bx + cw, py + 20 * s], 6 * s, fill=col + (20,), outline=col + (60,), width=max(1, s))
                canvas.alpha_composite(lay)
                d = ImageDraw.Draw(canvas)
                d.text((bx + 6 * s + 7 * s, py + 11 * s), chr(CP[icon]), font=ImageFont.truetype(ICONS.path, round(14 * s)), fill=col + (255,), anchor="mm")
                d.text((bx + 24 * s, py + 11 * s), val, font=vf, fill=col + (255,), anchor="lm")
                if info.get("struck"):
                    tw = d.textlength(val, font=vf)
                    d.line([(bx + 24 * s, py + 12 * s), (bx + 24 * s + tw, py + 12 * s)], fill=col + (255,), width=max(1, s))
                px = bx + cw + 6 * s + 4 * s
            d.text((px - 4 * s + 2 * s, py + 11 * s), info["intent_name"], font=f(round(12 * s)), fill=(255, 255, 255, 255), anchor="lm")
        elif kind == "t":
            _, ty, line, size, col, bold = op
            rich(d, (X, y + ty + lh / 2), line, f(size, bold), col + (255,))
    return (x, y, x + w, y + hgt)


# --- l'infobulle ---------------------------------------------------------------------------------------------------

def tooltip(canvas, pip_boxes, label, sentence, color, s=1):
    """intent_tooltip.dart : 280 au plus, marge 14 x 10, au-dessus des pastilles s'il y a la place (garde 56)."""
    lf, sf = f(round(13 * s)), f(round(12 * s), False)
    d = ImageDraw.Draw(canvas)
    maxw = (280 - 28) * s
    lines = wrap(sentence, sf, maxw)
    tw = max([d.textlength(label, font=lf)] + [d.textlength(l_, font=sf) for l_ in lines])
    w, lh = tw + 28 * s, round(15.6 * s)
    h = 10 * s + round(17 * s) + lh * len(lines) + 10 * s
    x0 = min(b[0] for b in pip_boxes)
    x1 = max(b[2] for b in pip_boxes)
    top = min(b[1] for b in pip_boxes)
    bottom = max(b[3] for b in pip_boxes)
    cx = (x0 + x1) / 2
    x = max(16, min(cx - w / 2, canvas.width - 16 - w))
    y = top - 8 * s - h if top - 8 * s - h >= GUARD * s else bottom + 8 * s
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([x, y + 6 * s, x + w, y + h + 6 * s], 12 * s, fill=(0, 0, 0, 185))
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(6 * s)))
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle([x, y, x + w, y + h], 12 * s, fill=(30, 30, 44, 245), outline=color + (255,), width=max(1, round(1.5 * s)))
    canvas.alpha_composite(lay)
    d = ImageDraw.Draw(canvas)
    d.text((x + 14 * s, y + 10 * s + 8 * s), label, font=lf, fill=color + (255,), anchor="lm")
    for i, line in enumerate(lines):
        d.text((x + 14 * s, y + 10 * s + 17 * s + lh * i + lh / 2), line, font=sf, fill=(255, 255, 255, 255), anchor="lm")
    return (x, y, x + w, y + h)


# --- les sorties ---------------------------------------------------------------------------------------------------

def save(im, name, box=None, zoom=1):
    if box:
        im = im.crop(tuple(round(v) for v in box))
    if zoom != 1:
        im = im.resize((im.width * zoom, im.height * zoom), Image.LANCZOS)
    im.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, im.size)


def e_(kind, **kw):
    return dict(kind=kind, **kw)


POISON = ("🧪", "2", RED)
GELE = ("❄️", "Gelé", RED)


def p3():
    """Le vol de vie : apres la morsure du Corbeau (10/16), le heros a perdu 4 PV (reel) ou 3 PV, 1 absorbe (pire)."""
    for case, lost, absorbed in (("reel", 4, 0), ("pire", 3, 1)):
        for opt in "abc":
            if case == "reel" and opt == "c":
                continue
            heal = (50 * lost + 50) // 100 if opt in "ab" else (50 * lost) // 100
            board = [e_("rat"), e_("corbeau", hp=10 + heal), e_("rat", hp=5)]
            sc = Scene(board, hero=dict(hp=52 - lost, max=70, armor=0))
            sc.render()
            hc = sc.hero_center
            sc.floats.append(((hc[0] + 30, hc[1] - 20), f"-{lost}", DMG))
            if absorbed:
                sc.floats.append(((hc[0] - 50, hc[1] + 10), f"🛡️ -{absorbed}", SHIELD_TXT))
            crow = board[1]
            if opt == "b":
                sc.floats.append(((crow["pile_top"][0], crow["pile_top"][1] - 18), f"+{heal}", GREEN))
            for xy, t, col in sc.floats:
                floating(sc.canvas, xy, t, col)
            name = f"p3_{opt}_{case}"
            if case == "reel" and opt == "a":
                save(sc.canvas, "p3_ecran")
            save(sc.canvas, name, (960 - 380, crow["pile_top"][1] - 40, 960 + 380, crow["pile_top"][1] + 640))
            cx, cy = crow["crown"]
            if (opt, case) in (("a", "reel"), ("b", "reel"), ("c", "pire")):
                save(sc.canvas, name + "_zoom", (cx - 130, cy - 190, cx + 130, cy + 10), zoom=2)
    # la barre avant la morsure, pour la comparaison
    sc = Scene([e_("rat"), e_("corbeau", hp=10), e_("rat", hp=5)])
    sc.render()
    cx, cy = sc.board[1]["crown"]
    save(sc.canvas, "p3_avant_zoom", (cx - 130, cy - 190, cx + 130, cy + 10), zoom=2)


def p4():
    label = {"a": "Attaque Rapide : 2", "b": "Morsure : 2"}
    sentence = "À son tour, Araignée venimeuse attaquera le héros pour 2 dégâts et lui posera 1 Poison."
    for case in ("reel", "pire"):
        if case == "reel":
            board = [e_("kobold"), e_("araignee")]
            ai = 1
        else:
            board = [e_("rat"), e_("rat"), e_("kobold"), e_("araignee"), e_("orage"), e_("corbeau")]
            ai = 3
        for opt in "ab":
            sc = Scene(board=[dict(b) for b in board])
            sc.render()
            sp = sc.board[ai]
            boxes = sp["pip_boxes"]
            # le survol : la pastille prend le lisere de l'infobulle
            pip(sc.canvas, boxes[0][0], boxes[0][3], "bolt", QUICK, "2", hover=QUICK)
            tb = tooltip(sc.canvas, boxes, label[opt], sentence, QUICK)
            name = f"p4_{opt}_{case}"
            if case == "pire":
                save(sc.canvas, name, (0, 0, W, 780))
            else:
                cx = sp["crown"][0]
                save(sc.canvas, name, (cx - 400, tb[1] - 30, cx + 400, sp["fy"] + 40))
            if case == "reel":
                save(sc.canvas, name + "_zoom", (tb[0] - 20, tb[1] - 14, tb[2] + 20, boxes[0][3] + 14), zoom=2)


def sheet_info(kind):
    if kind == "kobold":
        return dict(title="KOBOLD ÉCLAIREUR", level="Niv. 1", hp=14, max=14, armor=0, might=0, pips=[("bolt", QUICK, "4")],
                    intent_name="Attaque Rapide", sentence="Attaquera le héros pour 4 dégâts.",
                    trait=("💨 Esquive 20 %", "Esquive 20 % des coups du héros : un coup esquivé n'inflige rien, et ne pose rien de ce que la carte pose ensuite sur lui."),
                    bonuses=[], alterations=[])
    return dict(title="SLIME DE GIVRE", level="Niv. 1", hp=11, max=18, armor=0, might=2, struck=True,
                pips=[("bolt", QUICK, "5"), ("ac_unit_r", LBLUE, "2")], intent_name="Attaque Rapide",
                sentence="Gelé : ne fait rien ce tour",
                trait=("↩️ Riposte 50 %", "Quand le héros le frappe : 50 % de chances de lui poser 1 Gel."),
                bonuses=[("⚡ Puissance +2", "+2 aux dégâts de ses attaques"), ("💖 Source de Vie +2 · encore 2 tours", "Récupère 2 PV au début de son tour")],
                alterations=[("🧪 Poison 2 · encore 2 tours", "Subit 2 dégâts au début de son tour"), ("❄️ Gelé", "Au seuil, gèle : perd sa prochaine action.")])


def with_option(info, opt):
    info = dict(info)
    bon = ("BONUS", GREEN, info["bonuses"])
    alt = ("ALTÉRATIONS", (255, 138, 128), info["alterations"])
    trait = info["trait"]
    secs = []
    if opt == "a":
        secs.append(("TRAITS", GREEN, [trait]))
        if info["bonuses"]:
            secs.append(bon)
    elif opt == "b":
        secs.append(("BONUS", GREEN, [trait] + info["bonuses"]))
    else:
        info["under_intent"] = [(trait[0], trait[1], GREEN)]
        if info["bonuses"]:
            secs.append(bon)
    if info["alterations"]:
        secs.append(alt)
    info["sections"] = secs
    return info


def p5():
    for case in ("reel", "pire"):
        for opt in "abc":
            if case == "reel":
                board = [e_("rat"), e_("kobold", inspect=True), e_("rat")]
                info = with_option(sheet_info("kobold"), opt)
            else:
                board = [e_("kobold"), e_("givre", inspect=True, frozen=True, hp=11, might=2), e_("araignee")]
                info = with_option(sheet_info("givre"), opt)
            sc = Scene(board)
            sc.render(inspect_sheet=info)
            name = f"p5_{opt}_{case}"
            save(sc.canvas, name)
            # le zoom : la fiche redessinee a x2
            box = sc.sheet_box
            z = Image.new("RGBA", (2 * (box[2] - box[0]) + 40, 2 * (box[3] - box[1]) + 40), (24, 27, 22, 255))
            sheet(z, 20, 20, info, 2)
            save(z, name + "_zoom")


def p7():
    """Un porteur gele garde-t-il ses traits ? Le Kobold gele, frappe pour 6."""
    for opt in "ab":
        board = [e_("rat"), e_("kobold", frozen=True, statuses=[GELE]), e_("araignee")]
        if opt == "b":
            board[1]["hp"] = 8
        sc = Scene(board)
        sc.render()
        k = sc.board[1]
        if opt == "a":
            sc.floats.append(((k["pile_top"][0], k["pile_top"][1] - 20), "Esquive !", GREEN))
        else:
            sc.floats.append(((k["body_center"][0], k["body_center"][1]), "-6", DMG))
        for xy, t, col in sc.floats:
            floating(sc.canvas, xy, t, col)
        cx = k["crown"][0]
        save(sc.canvas, f"p7_{opt}", (cx - 420, k["pile_top"][1] - 40, cx + 420, k["fy"] + 60))


def p8():
    """Ricochant (25 %) sur le Kobold, une carte « Inflige 6 » : l'eclaboussure vaut max(1, (25 x 6 + 50) // 100) = 2."""
    for case in ("reel", "pire"):
        for opt in "ab":
            if case == "reel":
                board = [e_("rat"), e_("kobold"), e_("araignee")]
                ki = 1
            else:
                board = [e_("rat"), e_("givre"), e_("rat"), e_("kobold"), e_("araignee"), e_("corbeau")]
                ki = 3
            if opt == "b":
                for i, b in enumerate(board):
                    if i != ki:
                        b["hp"] = ENEMIES[b["kind"]]["hp"] - 2
            hero = dict(malus=[("❄️", "1/5", RED)]) if (opt == "b" and case == "pire") else None
            sc = Scene(board, hero=hero)
            sc.render()
            k = sc.board[ki]
            sc.floats.append(((k["pile_top"][0], k["pile_top"][1] - 20), "Esquive !", GREEN))
            if opt == "b":
                for i, b in enumerate(sc.board):
                    if i != ki:
                        sc.floats.append((b["body_center"], "-2", DMG))
                if case == "pire":
                    g = sc.board[1]
                    sc.floats.append(((g["pile_top"][0] + 120, g["pile_top"][1] + 40), "Riposte !", GREEN))
            for xy, t, col in sc.floats:
                floating(sc.canvas, xy, t, col)
            name = f"p8_{opt}_{case}"
            if case == "pire":
                save(sc.canvas, name)
            else:
                save(sc.canvas, name, (960 - 560, k["pile_top"][1] - 40, 960 + 560, 700))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    p3()
    p4()
    p5()
    p7()
    p8()
