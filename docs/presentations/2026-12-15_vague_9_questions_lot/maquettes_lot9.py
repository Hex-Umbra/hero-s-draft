"""Maquettes des questions P1 a P3 et Q4 du fichier de lot de la vague 9 (le tier 5), en 1080p.

    python maquettes_lot9.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> est celui de maquettes_tier5.py (page des prerequis de la vague 9, 2026-12-15) : les ennemis du
jeu copies de assets/data/enemies/<id>/, et les sept sprites du tier 5 exportes de art_src/sprites/<famille>/tier_5/
par art_src/tools/export_jeu.py.

La scene, les pastilles, l'infobulle et le medaillon viennent de maquettes_tier5.py. Relu dans le code de
feat/v0.6.9-bestiaire-tier-5 le 15/12/2026 :
  - la valeur d'un coup : enemy_instance.dart (effectiveEffect : arrondi(valeur x m x ratio) + la Puissance recue), puis
    damage_pipeline.dart et proportional_status.dart (la Faiblesse : -25 % par point, deux points au plus, arrondi) ;
  - la fiche : enemy_sheet_panel.dart (310 de large) et hero_sheet_panel.dart (380), enemy_sheet_view.dart (sa
    Puissance est effectiveMight : les degats de base fois m, plus la Puissance recue) ;
  - la ligne des statuts d'un ennemi : ornament_layout.dart, statusIcons (traits, alterations, bonus) ;
  - les gestes : combat_entity.dart dashAnimation (50 px vers le heros en 0,1 s, retour en 0,15 s) ; enemy_card.dart
    buffAnimation et effect_icon.dart (les epees croisees, au haut de la pile, +65 px et fondu en 1,1 s, echelle 1,4 a
    0,25 s) ; heros_draft_game.dart _playEnemyPhase et game_constants.dart (l'effet se pose 0,2 s apres le geste).
Ce qui n'existe pas encore (la marque, l'elan, le soin de soi) est dessine selon le fichier de lot. Les valeurs sont
celles de B281, a l'acte 21, combat normal ; le heros est un exemple. C'est une maquette, pas le jeu.
"""
import json
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-15_vague_9_prerequis"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier5 as m5  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter, ImageFont  # noqa: E402

t, qp, m3, v4, e_ = m5.t, m5.qp, m5.m3, m5.v4, m5.e_
MA = m5.MA
MARK_C, WIND_C, PINK, RED, GREEN = m5.MARK_C, m5.WIND_C, m5.PINK, t.RED, t.GREEN
BUFF = (224, 64, 251)                                  # 0xFFE040FB : le genre buff
t.CP.update(trending_up=0xE67F)
ALTER_C = (255, 138, 128)                              # 0xFFFF8A80 : les alterations d'une fiche


# --- les nombres de P1, sur les formules du jeu ----------------------------------------------------------------------

def read(path):
    with open(os.path.join(REPO, path), encoding="utf-8") as f:
        return f.read()


PER_POINT, MAX_POINTS = (int(x) for x in re.search(
    r"weakness = ProportionalStatus\._\('weakness', (\d+), (\d+)\)", read("lib/game/services/proportional_status.dart")).groups())
RENFORT = next(fx["value"] for i in json.loads(read("assets/data/enemies/chaman_orc/enemy.json"))["intents"]
               for fx in i["effects"] if fx.get("statusId") == "might")
MARK_BASE, CHARGE_BASE = 18, 15                        # B281, a m = 1
MARK, MIGHT = v4.atk(MARK_BASE, MA), v4.atk(RENFORT, MA)


def weakened(value, points):
    """damage_pipeline.dart, etape 1 : (valeur x (100 - pourcentage) / 100).round()."""
    pct = PER_POINT * min(points, MAX_POINTS)
    return v4.rnd(value * (100 - pct) / 100)


def amounts(opt, might, points):
    """(la pastille du Cavalier, la languette du heros) sous l'option [opt]."""
    pip = MARK + (might if opt in "ab" else 0)
    return pip, (weakened(pip, points) if opt == "a" else pip)


CASES = {"rien": (0, 0), "faible": (0, 2), "chaman": (MIGHT, 0), "deux": (MIGHT, 2)}


# --- les sorties -------------------------------------------------------------------------------------------------------

def save(im, name, box=None, zoom=1):
    if box:
        im = im.crop(tuple(round(v) for v in box))
    if zoom != 1:
        im = im.resize((round(im.width * zoom), round(im.height * zoom)), Image.LANCZOS)
    im.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(f'{name}.png" width="{im.width}" height="{im.height}"')


def mark_pip(v):
    return ("curse", MARK_C, str(v))


def cav_statuses(might, points):
    """L'ordre du jeu : les alterations, puis les bonus, apres le trait."""
    return ([("🥀", str(points), RED)] if points else []) + ([("⚡", str(might), GREEN)] if might else [])


def hero_marks(sc, marks, extra=()):
    """Les languettes du cote droit, les marques en tete (A29), trois montrees puis « +N », et le medaillon (A30).
    marks : [(montant, tours restants)]."""
    entries = [("💀", str(v), RED) for v, _ in marks] + list(extra)
    sc.hero["malus"] = entries[:3]
    return len(entries) - 3


def scene(board, marks=(), extra=(), hero=None, after=None):
    sc = m5.Scene(board, hero=hero)
    hidden = hero_marks(sc, marks, extra)
    sc.render()
    if hidden > 0:                                     # hero_tabs, la quatrieme place
        body = Image.open(os.path.join(REPO, "assets", "data", "classes", "paladin", "combat.png")).convert("RGBA")
        x = 960 - t.metrics(body)["feetX"] + body.getchannel("A").getbbox()[2] + 8 + 18
        y = sc.hero_crown + 70 + 3 * 52
        d = ImageDraw.Draw(sc.canvas)
        d.rounded_rectangle([x - 19, y, x + 19, y + 22], 11, fill=(20, 20, 30, 240), outline=(118, 103, 52, 255), width=2)
        t.outlined(d, (x, y + 11), f"+{hidden}", t.f(14), t.AMBER + (255,))
    if marks:
        n = min(k for _, k in marks)
        m5.medal(sc.canvas, sc, n, n == 1)
    if after:
        after(sc)
    return sc


# --- P1 : la pastille, puis la languette --------------------------------------------------------------------------------

def p1():
    for case, (might, points) in CASES.items():
        for opt in ("a" if case == "rien" else "abc"):
            pip, tab = amounts(opt, might, points)
            board = [e_("spectral"), e_("cavalier", pips=[mark_pip(pip)], statuses=cav_statuses(might, points)), e_("docteur")]
            before = scene(board)
            e = before.board[1]
            cx, top = e["crown"][0], min(b[1] for b in e["pip_boxes"]) - 12
            left = before.canvas.crop((cx - 125, round(top), cx + 125, round(top) + 215))
            after = scene([e_("spectral"), e_("cavalier", statuses=cav_statuses(might, points)), e_("docteur")], marks=[(tab, 2)])
            y = after.hero_crown
            right = after.canvas.crop((960 - 120, round(y - 78), 960 + 165, round(y + 137)))
            save(qp.strip([left, right], ["Il annonce", "Le héros porte"]), "p1_rien" if case == "rien" else f"p1_{opt}_{case}")
    # le pire cas en combat, sous a : le Cavalier annonce sa marque suivante, la precedente est a son dernier tour
    pip, tab = amounts("a", MIGHT, 2)
    board = [e_("ogre", pct=0.45), e_("chaman"), e_("cavalier", pips=[mark_pip(pip)], statuses=cav_statuses(MIGHT, 2)),
             e_("faucheuse"), e_("feu")]
    for k in board:
        if k["kind"] == "faucheuse":
            k["pips"] = [m5.atk(10), ("trending_down_r", BUFF, "1")]
    sc = scene(board, marks=[(tab, 1)], extra=[("🥀", "1", RED), ("🎯", "1", RED), ("🔥", "9", RED)],
               after=lambda s: target_mark(s, 0))
    save(sc.canvas, "p1_a_pire_plateau", (0, 0, 1920, 1080))


def target_mark(sc, i):
    """La marque du Chaman sur l'allie qu'il soigne (B240)."""
    e = sc.board[i]
    x, y, r = e["crown"][0] + 110, e["bar_top"] + 13, 15
    d = ImageDraw.Draw(sc.canvas)
    d.ellipse([x - r - 2, y - r - 2, x + r + 2, y + r + 2], fill=t.INK + (255,))
    d.ellipse([x - r, y - r, x + r, y + r], fill=(12, 10, 16, 255), outline=PINK + (255,), width=3)
    d.text((x, y), chr(t.CP["favorite_r"]), font=ImageFont.truetype(t.ICONS.path, 20), fill=PINK + (255,), anchor="mm")


# --- les infobulles -----------------------------------------------------------------------------------------------------

def bubble(name, kind, label, sentence, color, pips=None, board=None, index=1, pct=None):
    kw = dict(pips=pips) if pips else {}
    if pct:
        kw["pct"] = pct
    sc = m5.Scene(board or [e_("spectral"), e_(kind, **kw), e_("docteur")])
    sc.render()
    e = sc.board[index]
    box = t.tooltip(sc.canvas, e["pip_boxes"], label, sentence, color)
    top = min(box[1], min(b[1] for b in e["pip_boxes"])) - 16
    mid = (box[0] + box[2]) / 2
    x0 = max(0, mid - 165)
    save(sc.canvas, name, (x0, top, x0 + 330, max(box[3] + 16, e["bar_top"] + 66)), zoom=2)


def p2_bubbles():
    for opt, word in (("a", "Marque"), ("b", "Marque de mort")):
        bubble(f"p2_bulle_marque_{opt}", "cavalier", f"{word} : {MARK}",
               f"À son tour, Cavalier de la mort marquera le héros : {MARK} dégâts à la fin de son deuxième tour.", MARK_C)
    heal = m5.hp(12)
    bubble("p2_bulle_soin", "liche", f"Soin : +{heal}", f"À son tour, Liche mineure se soignera de {heal} PV.", PINK,
           pips=[("favorite_r", PINK, f"+{heal}")], pct=0.55)
    big = v4.atk(MARK_BASE, v4.node(21, "elite", True)[1])
    board = [e_("cavalier", pips=[mark_pip(big)]), e_("ogre"), e_("feu"), e_("docteur"), e_("orc")]
    bubble("p2_bulle_pire", "cavalier", f"Marque : {big}",
           f"À son tour, Cavalier de la mort marquera le héros : {big} dégâts à la fin de son deuxième tour.", MARK_C,
           board=board, index=0)


# --- les fiches -----------------------------------------------------------------------------------------------------------

def sheet(name, info, width=310, s=2, pad=12):
    """enemy_sheet_panel.dart et hero_sheet_panel.dart a l'echelle s. info : title, level, hp, armor, might,
    pips et intent_name (ennemi), lines (les phrases sous l'intention), sections : [(titre, couleur, [(texte, aide)])],
    signatures : [(texte, etat, prete)]."""
    hero = "intent_name" not in info
    w, inner, lh = width * s, (width - 30) * s, round(16 * s)
    ops, yy = [], 13 * s

    def text(tx, col, bold=True):
        nonlocal yy
        for line in t.wrap(tx.replace(" ", " "), t.f(round(12 * s), bold), inner):
            ops.append(("t", yy, line.replace(" ", " "), col, bold))
            yy += lh

    for op, step in (("title", 19), ("div", 12), ("bar", 25), ("fig", 16)):
        ops.append((op, yy))
        yy += step * s
    if not hero:
        ops.append(("div", yy))
        yy += 12 * s
        text("INTENTION", t.SECTION)
        yy += 5 * s
        ops.append(("pips", yy))
        yy += 27 * s
        for k, line in enumerate(info["lines"]):
            yy += 5 * s if k else 0
            text(line, t.HINT, bold=False)
    for title, col, entries in info.get("sections", []):
        yy += 5 * s
        text(title, t.SECTION)
        for tx, hint in entries:
            yy += 5 * s
            text(tx, col)
            if hint:
                text(hint, t.HINT, bold=False)
    for k, sig in enumerate(info.get("signatures", [])):
        yy += 5 * s
        if not k:
            text("SIGNATURES", t.SECTION)
            yy += 5 * s
        ops.append(("sig", yy, sig))
        yy += lh
    h = yy + 13 * s
    im = Image.new("RGBA", (w + 2 * pad * s, h + 2 * pad * s), qp.BG)
    x = y = pad * s
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle([x, y, x + w, y + h], 12 * s, fill=(30, 30, 44, 245), outline=(255, 215, 64, 100), width=round(1.5 * s))
    im.alpha_composite(lay)
    d = ImageDraw.Draw(im)
    X, small, bold = x + 15 * s, t.f(12 * s, False), t.f(12 * s)
    for op in ops:
        kind, oy = op[0], y + op[1]
        if kind == "title":
            tf = t.f(14 * s)
            px = X
            for ch in info["title"]:                   # letterSpacing 0.5
                d.text((px, oy + 9 * s), ch, font=tf, fill=t.TITLE_C + (255,), anchor="lm")
                px += d.textlength(ch, font=tf) + 0.5 * s
            if info.get("level"):
                d.text((px + 8 * s, oy + 10 * s), info["level"], font=small, fill=t.LEVEL_C + (255,), anchor="lm")
        elif kind == "div":
            d.line([(X, oy + 6 * s), (X + inner, oy + 6 * s)], fill=(62, 62, 74, 255), width=s)
        elif kind == "bar":
            hp, mx = info["hp"]
            t.dc.rounded(im, Image.new("RGBA", (inner, 20 * s), (12, 12, 18, 255)), X, oy, 6 * s)
            fill = [c + (255,) for c in (t.HERO_FILL if hero else t.ENEMY_FILL)]
            t.dc.rounded(im, t.dc.gradient((round(inner * hp / mx), 20 * s), fill), X, oy, 6 * s)
            for frac in info.get("notches", ()):
                m3.notch(im, X, oy, inner, 20 * s, frac)
            d = ImageDraw.Draw(im)
            label = f"{hp} / {mx} PV" if hero else f"{hp}/{mx}"
            for o, col in ((s, (0, 0, 0, 255)), (0, (255, 255, 255, 255))):
                d.text((X + inner / 2 + o, oy + 10 * s + o), label, font=bold, fill=col, anchor="mm")
        elif kind == "fig":
            fy, fx = oy + 8 * s, X
            if not hero:
                d.text((X + 6 * s, fy), chr(t.CP["shield"]), font=ImageFont.truetype(t.ICONS.path, 12 * s), fill=(33, 150, 243, 255), anchor="mm")
                fx += 16 * s
            tx = f"Armure {info.get('armor', 0)}"
            d.text((fx, fy), tx, font=bold, fill=(0, 229, 255, 255), anchor="lm")
            fx += d.textlength(tx, font=bold) + 18 * s
            t.rich(d, (fx, fy), f"⚡ Puissance {info['might']}", bold, (255, 82, 82, 255))
        elif kind == "pips":
            px = X
            for icon, col, val in info["pips"]:
                bx, cw = px + 6 * s, 30 * s + d.textlength(val, font=bold)
                lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
                ImageDraw.Draw(lay).rounded_rectangle([bx, oy + 2 * s, bx + cw, oy + 20 * s], 6 * s, fill=col + (20,), outline=col + (60,), width=s)
                im.alpha_composite(lay)
                d = ImageDraw.Draw(im)
                d.text((bx + 13 * s, oy + 11 * s), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, 14 * s), fill=col + (255,), anchor="mm")
                d.text((bx + 24 * s, oy + 11 * s), val, font=bold, fill=col + (255,), anchor="lm")
                px = bx + cw + 10 * s
            d.text((px - 2 * s, oy + 11 * s), info["intent_name"], font=bold, fill=(255, 255, 255, 255), anchor="lm")
        elif kind == "sig":
            tx, state, ready = op[2]
            d.text((X, oy + lh / 2), tx, font=bold, fill=(255, 255, 255, 255), anchor="lm")
            d.text((X + inner, oy + lh / 2), state, font=bold, fill=(GREEN if ready else t.AMBER) + (255,), anchor="rm")
        else:
            _, _, line, col, is_bold = op
            t.rich(d, (X, oy + lh / 2), line, bold if is_bold else small, col + (255,))
    save(im, name)


DODGE = ("TRAITS", GREEN, [("💨 Esquive 15 %", "Esquive 15 % des coups du héros : un coup esquivé n'inflige rien, et ne pose rien de "
                            "ce que la carte pose ensuite sur lui.")])


def mark_entry(word, v, turns):
    left = f"encore {turns} tour" + ("s" if turns > 1 else "")
    when = "à la fin de ce tour" if turns == 1 else f"à la fin de son {turns}e tour, celui-ci compris"
    return (f"💀 {word} {v} · {left}", f"Frappera pour {v} dégâts {when} ; l'Armure l'absorbe.")


def p2_sheets():
    hp, atk = m5.hp, lambda b: v4.atk(b, MA)
    for opt, word in (("a", "Marque"), ("b", "Marque de mort")):
        sheet(f"p2_fiche_cavalier_{opt}", dict(
            title="CAVALIER DE LA MORT", hp=(hp(60), hp(60)), might=atk(CHARGE_BASE), pips=[mark_pip(MARK)], intent_name=word,
            lines=[f"Marquera le héros : {MARK} dégâts à la fin de son deuxième tour."], sections=[DODGE]))
        # deux marques, la seconde renforcee
        sheet(f"p2_fiche_heros_{opt}", dict(
            title="PALADIN", level="Niv. 41", hp=(196, 220), armor=90, might=0,
            sections=[("ALTÉRATIONS", ALTER_C, [mark_entry(word, MARK, 1), mark_entry(word, MARK + MIGHT, 2)])],
            signatures=[("Bouclier Sacré · 1 Mana", "prête", True)]), width=380)
    heal = hp(12)
    sheet("p2_fiche_liche", dict(
        title="LICHE MINEURE", hp=(round(hp(62) * 0.55), hp(62)), might=atk(16), pips=[("favorite_r", PINK, f"+{heal}")],
        intent_name="Soin", lines=[f"Se soignera de {heal} PV."]))
    mx = hp(72)
    sheet("p2_fiche_demon", dict(
        title="DÉMON ENCHAÎNÉ", hp=(round(mx * 0.6), mx), might=atk(10), pips=[m5.atk(15)], intent_name="Attaque Dévastatrice",
        notches=(0.34,), lines=[f"Attaquera le héros pour {atk(15)} dégâts.", f"⛓️ Debout : Coup de cornes {atk(15)}, à chaque tour.",
                                f"Sous 34 % de ses PV, il se déchaîne : Griffes {atk(11)}×2, puis Ruée {atk(24)}."]))


# --- P3 : les gestes --------------------------------------------------------------------------------------------------------

def swords(canvas, xy, at):
    """effect_icon.dart, « buff », a l'instant [at] : montee de 65 (easeOutCubic), fondu (easeIn), echelle 1,4 a 0,25 s."""
    p = at / 1.1
    y = xy[1] - 65 * (1 - (1 - p) ** 3)
    x, alpha = xy[0], round(255 * (1 - p ** 2))
    k = 1 + 0.4 * (1 - abs(min(at, 0.5) - 0.25) / 0.25)
    pts = lambda *q: [(x + a * k, y + b * k) for a, b in q]  # noqa: E731
    blades = [pts((-12, 12), (12, -12)), pts((12, 12), (-12, -12))]
    guards = [pts((-8, 2), (-2, 8)), pts((8, 2), (2, 8))]
    glow, lines = (Image.new("RGBA", canvas.size, (0, 0, 0, 0)) for _ in range(2))
    for b in blades:
        ImageDraw.Draw(glow).line(b, fill=(255, 171, 64, alpha), width=round(6 * k))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(3)))
    for b, g in zip(blades, guards):
        ImageDraw.Draw(lines).line(b, fill=(255, 255, 255, alpha), width=round(3 * k))
        ImageDraw.Draw(lines).line(g, fill=(255, 215, 64, alpha), width=round(3 * k))
    canvas.alpha_composite(lines)


def gesture(name, kind, pip, then, steps):
    """steps : [(dy, instant des epees ou None, marque posee, la pastille du tour suivant)]."""
    box = None
    for i, (dy, at, marked, next_turn) in enumerate(steps):
        board = [e_("spectral"), e_(kind, pips=[then if next_turn else pip], dy=dy), e_("docteur")]
        sc = scene(board, marks=[(MARK, 2)] if marked else [])
        e = sc.board[1]
        if box is None:
            box = (760, 0, 1160, 930)
        if at is not None:
            swords(sc.canvas, e["pile_top"], at)
        save(sc.canvas, f"{name}_{i + 1}", box, zoom=0.8)


def p3():
    charge, blow = m5.atk(CHARGE_BASE), m5.atk(30)
    # l'effet se pose 0,2 s apres le debut du geste ; a 0,2 s il reste 7 px du retour (bounceOut)
    gesture("p3_a_cavalier", "cavalier", m5.P_MARK, charge,
            [(0, None, False, False), (50, None, False, False), (7, None, True, False), (0, None, True, True)])
    gesture("p3_b_cavalier", "cavalier", m5.P_MARK, charge,
            [(0, None, False, False), (0, 0.1, False, False), (0, 0.3, True, False), (0, None, True, True)])
    gesture("p3_bourreau", "bourreau", m5.P_WIND, blow,
            [(0, None, False, False), (0, 0.1, False, False), (0, 0.3, False, False), (0, None, False, True)])


# --- Q4 : le titre de l'elan ----------------------------------------------------------------------------------------------------

def q4():
    blow, mx = v4.atk(30, MA), m5.hp(100)
    for opt, word in (("a", "Hache levée"), ("b", "Élan")):
        bubble(f"q4_bulle_{opt}", "bourreau", f"{word} : {blow}",
               f"À son tour, Bourreau prépare son coup : il frappera pour {blow} dégâts au tour d'après.", WIND_C)
        sheet(f"q4_fiche_{opt}", dict(
            title="BOURREAU", hp=(mx, mx), might=blow, pips=[m5.P_WIND], intent_name=word,
            lines=[f"Prépare son coup : il frappera pour {blow} dégâts au tour d'après."]))
    sheet("q4_fiche_coup", dict(title="BOURREAU", hp=(mx, mx), might=blow, pips=[m5.atk(30)], intent_name="Attaque Dévastatrice",
                                lines=[f"Attaquera le héros pour {blow} dégâts."]))


def numbers():
    print(f"attaque x{MA} ; marque {MARK_BASE} -> {MARK} ; renfort {RENFORT} -> +{MIGHT} ; Faiblesse -{PER_POINT} % par point, {MAX_POINTS} au plus")
    for label, (might, points) in dict(CASES, un_point=(0, 1), chaman_un_point=(MIGHT, 1)).items():
        print(f"  {label:16}", {o: amounts(o, might, points) for o in "abc"})


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    assert math.isclose(MA, 19)
    numbers()
    for q in (p1, p2_bubbles, p2_sheets, p3, q4):
        q()
