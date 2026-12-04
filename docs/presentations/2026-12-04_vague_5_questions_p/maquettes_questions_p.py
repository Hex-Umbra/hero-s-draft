"""Maquettes des quatre questions P de la spec du tier 2 (2026-12-03, §1.3), en 1080p.

    python maquettes_questions_p.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> est celui de maquettes_tier2.py : rat.png et rat_ombre.png copies de
assets/data/enemies/rat/sprite.png et sprite_shadow.png, et les sept sprites du tier 2 exportes de
art_src/sprites/<famille>/tier_2/<nom>.aseprite par art_src/tools/export_jeu.py (--calques Creature vers <nom>.png,
puis --calques Ombre vers <nom>_ombre.png ; noms : rat_alpha, squelette, zombie, loup, voleur, golem, harpie).

Tout le dessin vient de maquettes_tier2.py et de maquettes_tier1.py (l'arc, la pile d'un ennemi, les pastilles, la
ligne des statuts, l'infobulle, les textes flottants). La fiche est celle de maquettes_tier1.py, reprise ici pour
y ajouter la ligne de la regle sous la phrase de l'intention (A29) et ses libelles anglais. Les mesures relues dans
le code de feat/v0.6.5-bestiaire-tier-2 le 04/12/2026 :
  - la fiche : lib/ui/widgets/hud/enemy_sheet_panel.dart (310 de large, marges 15 x 13, ecart 5, aide 0xFFC9C9D6
    en 12) ; la regle n'existe pas encore : elle est dessinee comme la phrase, une ligne plus bas ;
  - les valeurs : lib/models/enemy_instance.dart (effectiveEffect) et lib/game/systems/encounter_system.dart
    (getDamageMultiplier : (1 + 0,04 (niveau - 1)) x 1,25^tranche x (1 + 0,03 position), tranche de deux actes) ;
    l'arrondi de Dart, au demi superieur ; le coup multiple sans plancher (A2) ;
  - les paliers d'une attaque : enemy_intent.dart (6, 12, 20) et intent_texts.dart (bolt, flash_on, whatshot,
    gavel) ;
  - les textes flottants : floating_text.dart et game_constants.dart (26 ; critique 36 « 💥 CRIT », 0xFFF59E0B ;
    poison 22 « 🧪 », 0xFF10B981 ; armure « 🛡️ », 0xFF3B82F6), combat_entity.dart (le diff des stats :
    armure perdue et PV perdus au centre du corps) ;
  - la ruee : combat_entity.dart dashAnimation (50 px vers le heros) ; le bonus : enemy_card.dart buffAnimation
    (effect_icon.dart, les epees croisees, 40 x 40, au haut de la pile) ; le coup encaisse sur l'armure :
    shieldHitAnimation (x 1,08) ;
  - le voile d'armure d'un ennemi : armor_veil.dart (armure / plus haut montant depuis 0).
C'est une maquette, pas le jeu.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SPRITES_ARG, OUT_ARG = sys.argv[1:3]
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-03_vague_5_prerequis"))
sys.argv = [sys.argv[0], SPRITES_ARG, OUT_ARG]

import maquettes_tier2 as m2  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

t = m2.t
W, H = t.W, t.H
t.CP.update(gavel=0xE2D3)

QUICK, ATTACK, HEAVY, BUFF, BREAK_C = m2.QUICK, m2.ATTACK, m2.HEAVY, m2.BUFF, m2.BREAK_C
DEVAST = (192, 57, 43)            # 0xFFC0392B
GREEN, DMG, SHIELD_TXT = t.GREEN, t.DMG, t.SHIELD_TXT
CRIT_C = (245, 158, 11)           # 0xFFF59E0B
POISON_TXT = (16, 185, 129)       # 0xFF10B981
HINT = t.HINT
BG = (24, 27, 22, 255)
WEAK_C = (224, 64, 251)           # purpleAccent, le statut Faiblesse (A10)
t.CP.update(trending_down_r=0xF0252, gps_fixed_r=0xF7B6)
# les pastilles de la Faiblesse et du Vulnerable que la spec fixe (A10), a la place des propositions de la page des
# prerequis
t.ENEMIES["squelette"]["pips"] = [("flash_on", ATTACK, "8"), ("trending_down_r", WEAK_C, "1")]
t.ENEMIES["harpie"]["pips"] = [("flash_on", ATTACK, "6"), ("gps_fixed_r", BREAK_C, "1")]


# --- les valeurs du jeu ---------------------------------------------------------------------------------------------

def rnd(x):
    """double.round() de Dart : le demi s'arrondit loin de zero."""
    return int(math.floor(x + 0.5))


def act_factor(act, hp=False):
    """encounter_system.dart : getDamageActFactor (1,25 ; 0,03) ou getHpActFactor (1,35 ; 0,05)."""
    bracket, pos = (act - 1) // 2, (act - 1) % 2
    return (1.35 if hp else 1.25) ** bracket * (1 + pos * (0.05 if hp else 0.03))


def might_of(base, act, lvl):
    return rnd(base * (1 + 0.04 * (lvl - 1)) * act_factor(act))


def hp_of(base, act, lvl):
    return rnd(base * (1 + 0.06 * (lvl - 1)) * act_factor(act, hp=True))


def eff(v, base, m, aura=0, hits=1):
    """effectiveEffect, la Puissance de meute comprise (A23) ; un coup multiple sans plancher (A2)."""
    scaled = rnd(v * m / base) + aura
    return scaled if hits > 1 else max(m + aura, scaled)


def attack_pip(per, hits=1):
    total = per * hits
    val = f"{per}×{hits}" if hits > 1 else str(per)
    if total < 6:
        return ("bolt", QUICK, val)
    if total < 12:
        return ("flash_on", ATTACK, val)
    if total < 20:
        return ("whatshot", HEAVY, val)
    return ("gavel", DEVAST, val)


KIND_NAME = {"fr": {"bolt": "Attaque Rapide", "flash_on": "Attaque", "whatshot": "Attaque Lourde", "gavel": "Attaque Dévastatrice"},
             "en": {"bolt": "Quick Attack", "flash_on": "Attack", "whatshot": "Heavy Attack", "gavel": "Devastating Attack"}}


def kind_label(pip, lang):
    sep = " : " if lang == "fr" else ": "
    return KIND_NAME[lang][pip[0]] + sep + pip[2]


# --- la scene -------------------------------------------------------------------------------------------------------

class Scene(m2.Scene):
    """La scene du tier 2, avec le libelle de l'acte, le voile d'armure d'un ennemi, sa ruee (dy) et le sursaut
    d'un coup encaisse (bump), et la fiche qui porte la regle."""

    def __init__(self, board, hero=None, label="Acte 1 - Niveau : 1"):
        super().__init__(board, hero)
        self.label = label
        for e in self.board:
            dy = e.get("dy", 0)
            if dy:
                e["fy"] += dy
                e["crown"] = (e["crown"][0], e["crown"][1] + dy)

    def hud(self):
        c = self.canvas
        d = ImageDraw.Draw(c)
        t.outlined(d, (20, 22), self.label, t.f(22), t.AMBER + (255,), anchor="lm", stroke=3)
        for k, icon in enumerate(("⏸", "🃏", "🔊")):
            d.text((W - 48 - k * 56, 28), icon, font=t.emo(26), embedded_color=True, anchor="mm")
        t.mi.mana_orb(c, 465, 1000)
        t.mi.pile(c, 70, 1010, "Pioche", 12, scale=0.85)
        t.mi.pile(c, W - 70, 1010, "Défausse", 4, flip=True, scale=0.85)
        t.mi.seal(c, W - 465, 1000, r=60)
        t.mi.turn_counter(c, (W - 465, 915))

    def enemy(self, e):
        c = self.canvas
        m, body, shadow = e["m"], e["body"], e["shadow"]
        if e.get("inspect"):
            return
        k = e.get("bump", 1.0)
        if k != 1.0:
            body = body.resize((round(body.width * k), round(body.height * k)), Image.NEAREST)
            shadow = shadow.resize(body.size, Image.NEAREST)
        left, top = round(e["fx"] - m["feetX"] * k), round(e["fy"] - m["ground"] * k)
        c.alpha_composite(shadow, (left, top))
        c.alpha_composite(body, (left, top))
        cx, cy = e["crown"]
        bar_top = cy - 86
        mx = e.get("hpmax", e["spec"]["hp"])
        hp = e.get("hp", mx)
        t.health_bar(c, cx - 88, bar_top, 176, 26, hp / mx, t.ENEMY_FILL, f"{hp}/{mx}", 18, veil=e.get("veil", 0.0))
        c.alpha_composite(m2.MARKS[e["spec"].get("tier", 1)], (cx - 12, bar_top - 24))
        intent = e.get("pips", e["spec"]["pips"])
        e["pip_boxes"] = t.pips(c, cx, bar_top - 28, intent)
        e["intent"] = intent
        traits = [(g, v, GREEN) for g, v in e.get("traits", e["spec"].get("traits", []))]
        t.status_row(c, cx, cy - 38, traits + e.get("statuses", []))
        e["pile_top"] = (cx, cy - 147)
        e["body_center"] = (cx, (e["fy"] + cy) / 2)
        e["bar_top"] = bar_top

    def inspect(self, e, info):
        m, body, shadow = e["m"], e["body"], e["shadow"]
        k = min(2.0, (e["fy"] - t.GUARD - 8) / m["height"])
        big = body.resize((round(body.width * k), round(body.height * k)), Image.NEAREST)
        bigs = shadow.resize(big.size, Image.NEAREST)
        left = round(e["fx"] - m["feetX"] * k)
        top = round(e["fy"] - m["ground"] * k)
        self.canvas.alpha_composite(bigs, (left, top))
        self.canvas.alpha_composite(t.amber_outline(big), (left, top))
        x0, y0, x1, y1 = big.getchannel("A").getbbox()
        card = (left + x0, top + y0, left + x1, top + y1)
        sx = card[2] + 24 if card[2] + 24 + 310 <= W - 16 else card[0] - 24 - 310
        self.sheet_box = sheet(self.canvas, sx, max(card[1], 16), info, 1)


def e_(kind, **kw):
    return dict(kind=kind, **kw)


# --- la fiche, avec sa regle ----------------------------------------------------------------------------------------

LABELS = {"fr": dict(intent="INTENTION", traits="TRAITS", armor="Armure", might="Puissance"),
          "en": dict(intent="INTENT", traits="TRAITS", armor="Armor", might="Might")}


def sheet(canvas, x, y, info, s=1):
    """enemy_sheet_panel.dart a l'echelle s (la fiche de maquettes_tier1.py) ; info : title, level, hp, max, armor,
    might, pips, intent_name, sentence, rule (la ligne neuve d'A29), traits : [(texte, aide)], lang."""
    lab = LABELS[info.get("lang", "fr")]
    w, inner, lh = 310 * s, 280 * s, round(16 * s)
    ops, yy = [], 13 * s

    def text(tx, col, bold=True):
        nonlocal yy
        for line in t.wrap(tx, t.f(round(12 * s), bold), inner):
            ops.append(("t", yy, line, col, bold))
            yy += lh

    ops.append(("title", yy))
    yy += round(19 * s)
    ops.append(("div", yy + 6 * s))
    yy += 12 * s
    ops.append(("bar", yy))
    yy += 25 * s
    ops.append(("fig", yy))
    yy += lh
    ops.append(("div", yy + 6 * s))
    yy += 12 * s
    text(lab["intent"], t.SECTION)
    yy += 5 * s
    ops.append(("pips", yy))
    yy += round(22 * s) + 5 * s
    text(info["sentence"], HINT, bold=False)
    if info.get("rule"):
        yy += 5 * s
        text(info["rule"], HINT, bold=False)
    if info.get("traits"):
        yy += 5 * s
        text(lab["traits"], t.SECTION)
        for tx, hint in info["traits"]:
            yy += 5 * s
            text(tx, GREEN)
            if hint:
                text(hint, HINT, bold=False)
    hgt = yy + 13 * s
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([x, y + 4 * s, x + w, y + hgt + 4 * s], 12 * s, fill=(0, 0, 0, 150))
    canvas.alpha_composite(sh.filter(t.ImageFilter.GaussianBlur(4 * s)))
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    ld.rounded_rectangle([x, y, x + w, y + hgt], 12 * s, fill=(30, 30, 44, 245))
    ld.rounded_rectangle([x, y, x + w, y + hgt], 12 * s, outline=(255, 215, 64, 100), width=max(1, round(1.5 * s)))
    canvas.alpha_composite(lay)
    d = ImageDraw.Draw(canvas)
    X = x + 15 * s
    for op in ops:
        kind = op[0]
        if kind == "title":
            yt = y + op[1] + 9 * s
            tf = t.f(round(14 * s))
            d.text((X, yt), info["title"], font=tf, fill=t.TITLE_C + (255,), anchor="lm")
            tw = d.textlength(info["title"], font=tf) + len(info["title"]) * 0.5 * s
            d.text((X + tw + 8 * s, yt + s), info["level"], font=t.f(round(12 * s), False), fill=t.LEVEL_C + (255,), anchor="lm")
        elif kind == "div":
            d.line([(X, y + op[1]), (X + inner, y + op[1])], fill=(255, 255, 255, 31), width=max(1, s))
        elif kind == "bar":
            by = y + op[1]
            t.dc.rounded(canvas, Image.new("RGBA", (inner, 20 * s), (0, 0, 0, 200)), X, by, 6 * s)
            t.dc.rounded(canvas, t.dc.gradient((inner, 20 * s), [(139, 0, 0, 255), (231, 76, 60, 255), (255, 118, 117, 255)]), X, by, 6 * s)
            hp = f"{info['hp']}/{info['max']}"
            d = ImageDraw.Draw(canvas)
            d.text((X + inner / 2 + s, by + 11 * s), hp, font=t.f(round(12 * s)), fill=(0, 0, 0, 255), anchor="mm")
            d.text((X + inner / 2, by + 10 * s), hp, font=t.f(round(12 * s)), fill=(255, 255, 255, 255), anchor="mm")
        elif kind == "fig":
            fy = y + op[1] + 8 * s
            ic = ImageFont.truetype(t.ICONS.path, round(12 * s))
            d.text((X + 6 * s, fy), chr(t.CP["shield"]), font=ic, fill=(33, 150, 243, 255), anchor="mm")
            t1 = f"{lab['armor']} {info['armor']}"
            d.text((X + 16 * s, fy), t1, font=t.f(round(12 * s)), fill=(0, 229, 255, 255), anchor="lm")
            x2 = X + 16 * s + d.textlength(t1, font=t.f(round(12 * s))) + 18 * s
            d.text((x2, fy), "⚡", font=t.emo(round(11 * s)), embedded_color=True, anchor="lm")
            d.text((x2 + 16 * s, fy), f"{lab['might']} {info['might']}", font=t.f(round(12 * s)), fill=(255, 82, 82, 255), anchor="lm")
        elif kind == "pips":
            py, px = y + op[1], X
            for icon, col, val in info["pips"]:
                vf = t.f(round(12 * s))
                cw = 30 * s + d.textlength(val, font=vf)
                bx = px + 6 * s
                lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
                ImageDraw.Draw(lay).rounded_rectangle([bx, py + 2 * s, bx + cw, py + 20 * s], 6 * s, fill=col + (20,), outline=col + (60,), width=max(1, s))
                canvas.alpha_composite(lay)
                d = ImageDraw.Draw(canvas)
                d.text((bx + 13 * s, py + 11 * s), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, round(14 * s)), fill=col + (255,), anchor="mm")
                d.text((bx + 24 * s, py + 11 * s), val, font=vf, fill=col + (255,), anchor="lm")
                px = bx + cw + 10 * s
            d.text((px - 2 * s, py + 11 * s), info["intent_name"], font=t.f(round(12 * s)), fill=(255, 255, 255, 255), anchor="lm")
        elif kind == "t":
            _, ty, line, col, bold = op
            t.rich(d, (X, y + ty + lh / 2), line, t.f(round(12 * s), bold), col + (255,))
    return (x, y, x + w, y + hgt)


def sheet_panel(infos, s=2, gap=40, heads=None):
    """Des fiches cote a cote, dessinees a l'echelle s sur un fond sombre, chacune sous un titre."""
    probe = Image.new("RGBA", (2000, 3000), (0, 0, 0, 0))
    boxes = [sheet(probe, 0, 0, i, s) for i in infos]
    head = 54 if heads else 0
    width = sum(b[2] - b[0] for b in boxes) + gap * (len(infos) + 1)
    height = max(b[3] - b[1] for b in boxes) + gap * 2 + head
    out = Image.new("RGBA", (width, height), BG)
    x = gap
    d = ImageDraw.Draw(out)
    for k, (info, b) in enumerate(zip(infos, boxes)):
        if heads:
            d.text((x, gap + 16), heads[k], font=t.f(26), fill=t.AMBER + (255,), anchor="lm")
        sheet(out, x, gap + head, info, s)
        x += (b[2] - b[0]) + gap
    return out


def strip(frames, heads, gap=14, vertical=False):
    """Une sequence de vignettes, chacune sous son titre, cote a cote ou l'une sous l'autre."""
    head = 52
    if vertical:
        width = max(f.width for f in frames) + 2 * gap
        height = sum(f.height + head for f in frames) + gap * len(frames)
    else:
        width = sum(f.width for f in frames) + gap * (len(frames) + 1)
        height = max(f.height for f in frames) + head + gap
    out = Image.new("RGBA", (width, height), BG)
    d = ImageDraw.Draw(out)
    x, y = gap, 0
    for f, h in zip(frames, heads):
        d.text((x + 6, y + head / 2 + 4), h, font=t.f(28), fill=t.AMBER + (255,), anchor="lm")
        out.alpha_composite(f, (x, y + head))
        if vertical:
            y += head + f.height + gap
        else:
            x += f.width + gap
    return out


def save(im, name, box=None, zoom=1):
    t.save(im, name, box, zoom)


# --- P1 : les noms des intentions, la regle de la fiche -------------------------------------------------------------

def wolf_rule(opt, lang, per, croc):
    multi, single = attack_pip(per, 2), attack_pip(croc)
    if lang == "fr":
        if opt == "a":
            return f"Choisit au hasard : {kind_label(multi, 'fr')} (2 chances sur 3) ou {kind_label(single, 'fr')} (1 chance sur 3)."
        return f"Choisit au hasard : Morsures {per}×2 (2 chances sur 3) ou Croc {croc} (1 sur 3)."
    if opt == "a":
        return f"Picks at random: {kind_label(multi, 'en')} (2 in 3) or {kind_label(single, 'en')} (1 in 3)."
    return f"Picks at random: Bites {per}×2 (2 in 3) or Fang {croc} (1 in 3)."


def alpha_rule(opt, lang, bite):
    if lang == "fr":
        tail = f" ; sinon : {kind_label(attack_pip(bite), 'fr')}" if opt == "a" else f" ; sinon, Morsure {bite}."
        return "Invoque tant qu'il a moins de deux rats" + tail
    tail = f"; otherwise: {kind_label(attack_pip(bite), 'en')}" if opt == "a" else f"; otherwise, Bite {bite}."
    return "Summons while it has fewer than two rats" + tail


def wolf_sheet(opt, lang="fr", act=1, lvl=1):
    m = might_of(6, act, lvl)
    per, croc = eff(3, 6, m, hits=2), eff(9, 6, m)
    pip = attack_pip(per, 2)
    if lang == "fr":
        name = "Morsures" if opt == "b" else KIND_NAME["fr"][pip[0]]
        sent = (f"Attaquera le héros avec Morsures, 2 fois, pour {per} dégâts par coup." if opt == "b"
                else f"Attaquera le héros 2 fois, pour {per} dégâts par coup.")
        title, level = "LOUP DES OMBRES", f"Niv. {lvl}"
    else:
        name = "Bites" if opt == "b" else KIND_NAME["en"][pip[0]]
        sent = (f"Will attack the hero with Bites, 2 times, for {per} damage per hit." if opt == "b"
                else f"Will attack the hero 2 times, for {per} damage per hit.")
        title, level = "SHADOW WOLF", f"Lvl. {lvl}"
    hp = hp_of(18, act, lvl)
    return dict(title=title, level=level, hp=hp, max=hp, armor=0, might=m, pips=[pip], intent_name=name,
                sentence=sent, rule=wolf_rule(opt, lang, per, croc), lang=lang)


def alpha_sheet(opt, rats, lang="fr", act=1, lvl=1):
    m = might_of(6, act, lvl)
    bite = eff(6, 6, m, aura=rats)
    hp = hp_of(24, act, lvl)
    fr = lang == "fr"
    if rats < 2:
        pips = [("group_add", BUFF, "+1")]
        name = "Invocation" if fr else "Summon"
        sent = (f"Invoquera un Rat à ses côtés (il en a {rats} sur 2)." if fr
                else f"Will summon a Rat at its side (it has {rats} of 2).")
    else:
        pips = [attack_pip(bite)]
        if opt == "b":
            name = "Morsure" if fr else "Bite"
            sent = (f"Attaquera le héros avec Morsure, pour {bite} dégâts." if fr
                    else f"Will attack the hero with Bite, for {bite} damage.")
        else:
            name = KIND_NAME[lang][pips[0][0]]
            sent = f"Attaquera le héros pour {bite} dégâts." if fr else f"Will attack the hero for {bite} damage."
    trait = ((f"🐾 Meute +{rats}", f"+1 Puissance par invoqué vivant ({rats} sur 2). Ses invoqués gagnent +1 Puissance tant qu'il vit.")
             if fr else
             (f"🐾 Pack +{rats}", f"+1 Might per living summon ({rats} of 2). Its summons gain +1 Might while it lives."))
    return dict(title="RAT ALPHA" if fr else "ALPHA RAT", level=f"Niv. {lvl}" if fr else f"Lvl. {lvl}", hp=hp, max=hp,
                armor=0, might=m + rats, pips=pips, intent_name=name, sentence=sent,
                rule=alpha_rule(opt, lang, eff(6, 6, m, aura=rats)), traits=[trait], lang=lang)


def tooltip_texts(opt, who, lang="fr", act=1, lvl=1):
    """Le libelle et la phrase de l'infobulle ; sous (b), le nom y entre (la phrase est une proposition)."""
    m = might_of(6, act, lvl)
    if who == "loup":
        per = eff(3, 6, m, hits=2)
        pip = attack_pip(per, 2)
        if lang == "fr":
            if opt == "b":
                return pip, f"Morsures : {per}×2", f"À son tour, Loup des ombres attaquera le héros avec Morsures, 2 fois, pour {per} dégâts par coup."
            return pip, kind_label(pip, "fr"), f"À son tour, Loup des ombres attaquera le héros 2 fois, pour {per} dégâts par coup."
        if opt == "b":
            return pip, f"Bites: {per}×2", f"On its turn, Shadow Wolf will attack the hero with Bites, 2 times, for {per} damage per hit."
        return pip, kind_label(pip, "en"), f"On its turn, Shadow Wolf will attack the hero 2 times, for {per} damage per hit."
    bite = eff(6, 6, m, aura=2)
    pip = attack_pip(bite)
    if lang == "fr":
        if opt == "b":
            return pip, f"Morsure : {bite}", f"À son tour, Rat alpha attaquera le héros avec Morsure, pour {bite} dégâts."
        return pip, kind_label(pip, "fr"), f"À son tour, Rat alpha attaquera le héros pour {bite} dégâts."
    if opt == "b":
        return pip, f"Bite: {bite}", f"On its turn, Alpha Rat will attack the hero with Bite, for {bite} damage."
    return pip, kind_label(pip, "en"), f"On its turn, Alpha Rat will attack the hero for {bite} damage."


def pack_board(alpha_extra, act=1, lvl=1):
    """Le Squelette, puis l'alpha entre ses deux rats invoques."""
    rm = might_of(3, act, lvl)
    rat = dict(traits=[("🐾", "+1")], pips=[attack_pip(eff(3, 3, rm, aura=1))])
    return [e_("squelette"), e_("rat", **rat), e_("alpha", traits=[("🐾", "+2")], **alpha_extra), e_("rat", **rat)]


def p1():
    for opt in "abc":
        # l'ecran : la fiche du Loup ouverte, sur le plateau
        sc = Scene([e_("squelette"), e_("loup", inspect=True), e_("zombie")])
        sc.render(inspect_sheet=wolf_sheet(opt))
        save(sc.canvas, f"p1_{opt}_ecran")
        heads = ["Loup des ombres", "Rat alpha et ses deux rats", "Rat alpha seul"]
        save(sheet_panel([wolf_sheet(opt), alpha_sheet(opt, 2), alpha_sheet(opt, 0)], heads=heads), f"p1_{opt}_fiches_reel")
        heads = ["Le plus long : français, acte 10", "Anglais, acte 10", "Anglais, acte 10"]
        save(sheet_panel([wolf_sheet(opt, "fr", 10, 10), alpha_sheet(opt, 2, "en", 10, 10), alpha_sheet(opt, 1, "en", 10, 10)], heads=heads),
             f"p1_{opt}_fiches_pire")
    # les infobulles : sous (a) et (c), le libelle du genre ; sous (b), le nom
    for opt in ("ac", "b"):
        o = opt[0]
        crops = []
        for who, lang, act, lvl in (("loup", "fr", 1, 1), ("alpha", "fr", 1, 1), ("loup", "en", 10, 10)):
            pip, label, sentence = tooltip_texts(o, who, lang, act, lvl)
            if who == "loup":
                board = [e_("squelette"), e_("loup", pips=[pip]), e_("zombie")]
                i = 1
            else:
                board = pack_board(dict(pips=[pip]))
                i = 2
            if act != 1:
                for b in board:
                    b["hpmax"] = hp_of(b.get("base_hp", m2.t.ENEMIES[b["kind"]]["hp"]), act, lvl)
            sc = Scene(board, label=f"Acte {act} - Niveau : {lvl}")
            sc.render()
            z = sc.board[i]
            boxes = z["pip_boxes"]
            t.pip(sc.canvas, boxes[0][0], boxes[0][3], pip[0], pip[1], pip[2], hover=pip[1])
            tb = t.tooltip(sc.canvas, boxes, label, sentence, pip[1])
            top = min(tb[1], boxes[0][1]) - 16
            bottom = max(tb[3], boxes[0][3]) + 16
            box = (min(tb[0], boxes[0][0]) - 24, top, max(tb[2], boxes[0][2]) + 24, bottom)
            crops.append(sc.canvas.crop(tuple(round(v) for v in box)).resize((round((box[2] - box[0]) * 2), round((box[3] - box[1]) * 2)), Image.LANCZOS))
        heads = ["Loup des ombres", "Rat alpha, deux rats", "Anglais, acte 10"]
        save(strip(crops, heads), f"p1_{opt}_infobulles")


# --- P2 : l'echelle d'un Brise-armure -------------------------------------------------------------------------------

def break_value(opt, act, lvl):
    if opt == "a":
        return 8
    if opt == "b":
        return rnd(8 * might_of(6, act, lvl) / 6)
    return rnd(8 * act_factor(act))


def p2_table():
    rows = []
    for act, lvl in ((1, 1), (10, 1), (10, 10), (20, 1), (20, 20)):
        m = might_of(6, act, lvl)
        rows.append((act, lvl, m, eff(6, 6, m), break_value("a", act, lvl), break_value("b", act, lvl), break_value("c", act, lvl)))
    for r in rows:
        print("P2", r)
    return rows


def p2():
    act, lvl = 20, 20
    m = might_of(6, act, lvl)
    dague = attack_pip(eff(6, 6, m))
    for opt in "abc":
        crops = []
        for pips in ([("remove_moderator", BREAK_C, str(break_value(opt, act, lvl)))], [dague]):
            board = [e_("squelette"), e_("voleur", pips=pips), e_("golem")]
            for b in board:
                b["hpmax"] = hp_of(m2.t.ENEMIES[b["kind"]]["hp"], act, lvl)
            sc = Scene(board, label=f"Acte {act} - Niveau : {lvl}")
            sc.render()
            v = sc.board[1]
            cx = v["crown"][0]
            box = (cx - 170, v["pip_boxes"][0][1] - 20, cx + 170, v["bar_top"] + 46)
            crops.append(sc.canvas.crop(box).resize((680, (box[3] - box[1]) * 2), Image.LANCZOS))
        save(strip(crops, ["Tour 1 : Brise-armure", "Tour 2 : la Dague"]), f"p2_{opt}_pire")


# --- P3 : le cote du premier invoque --------------------------------------------------------------------------------

def p3():
    rat = dict(traits=[("🐾", "+1")], pips=[("bolt", QUICK, "4")])
    summon = [("group_add", BUFF, "+1")]

    def alpha(n):
        return e_("alpha", traits=[("🐾", f"+{n}")], pips=summon if n < 2 else [("flash_on", ATTACK, "8")])

    cases = {
        "reel": dict(left=[e_("squelette")], right=[e_("zombie")]),
        "pire": dict(left=[e_("zombie"), e_("golem"), e_("harpie")], right=[]),
    }
    for case, cfg in cases.items():
        def board(l_rats, r_rats, n):
            return ([dict(b) for b in cfg["left"]] + [e_("rat", **rat) for _ in range(l_rats)] + [alpha(n)]
                    + [e_("rat", **rat) for _ in range(r_rats)] + [dict(b) for b in cfg["right"]])

        def shot(b, name):
            sc = Scene(b)
            sc.render()
            if case == "reel":
                save(sc.canvas, name, (960 - 740, 110, 960 + 740, 800))
            else:
                save(sc.canvas, name, (0, 60, W, 800))
        shot(board(0, 0, 0), f"p3_{case}_avant")
        shot(board(0, 1, 1), f"p3_a_{case}_un")
        shot(board(1, 0, 1), f"p3_b_{case}_un")
        if case == "pire":
            # l'alpha au bord droit : le centre de l'arc est a sa gauche, (c) y met le premier rat, comme (b)
            shot(board(1, 0, 1), f"p3_c_{case}_un")
        shot(board(1, 1, 2), f"p3_{case}_deux")


# --- P4 : la mise en scene des coups neufs --------------------------------------------------------------------------

def frame(board, hero, floats=(), crop=None, label="Acte 1 - Niveau : 1", center=1, icon=False, focus="hero"):
    """Une vignette : la scene, puis ses textes flottants ((ou, dx, dy, texte, couleur, taille)), rognee autour de
    l'ennemi [center] et du heros, au meme cadre qu'il fonce ou non ; et un zoom x2 autour de [focus] (le heros, ou
    l'indice d'un ennemi)."""
    sc = Scene(board, hero=hero, label=label)
    sc.render()
    e = sc.board[center]
    if icon:
        swords(sc.canvas, e["pile_top"])
    for where, dx, dy, text, col, size in floats:
        x, y = (sc.hero_center if where == "hero" else sc.board[where]["body_center"])
        t.floating(sc.canvas, (x + dx, y + dy), text, col, size)
    cx = e["crown"][0]
    top = min(b[1] for b in e["pip_boxes"]) - 70 - e.get("dy", 0)
    box = crop or (cx - 300, top, cx + 300, 975)
    if focus == "hero":
        fx, fy = sc.hero_center
        zbox = (fx - 170, fy - 95, fx + 170, fy + 95)
    else:
        f_ = sc.board[focus]
        fx, fy = f_["body_center"]
        zbox = (fx - 170, f_["bar_top"] - 14, fx + 170, fy + 40)
    zbox = tuple(round(v) for v in zbox)
    zoom = sc.canvas.crop(zbox).resize(((zbox[2] - zbox[0]) * 2, (zbox[3] - zbox[1]) * 2), Image.LANCZOS)
    return sc.canvas.crop(tuple(round(v) for v in box)), zoom


def swords(canvas, xy):
    """effect_icon.dart, 'buff' : deux epees croisees, trait blanc 3 et or, halo orange flou, 40 x 40, au haut de la
    pile, a mi-course de sa montee (1,4 au plus fort du sursaut)."""
    x, y = xy[0], xy[1] - 20
    k = 1.4
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    seg = [((-12, 12), (12, -12)), ((12, 12), (-12, -12))]
    for a, b in seg:
        ld.line([(x + a[0] * k, y + a[1] * k), (x + b[0] * k, y + b[1] * k)], fill=(255, 171, 64, 255), width=9)
    canvas.alpha_composite(lay.filter(t.ImageFilter.GaussianBlur(4)))
    d = ImageDraw.Draw(canvas)
    for a, b in seg:
        d.line([(x + a[0] * k, y + a[1] * k), (x + b[0] * k, y + b[1] * k)], fill=(255, 255, 255, 255), width=4)
    for gx in (-1, 1):  # les gardes, en or
        d.line([(x + gx * 9 * k - 4 * k, y + 5 * k), (x + gx * 9 * k + 4 * k, y + 13 * k)], fill=(255, 215, 64, 255), width=4)
        d.line([(x + gx * 9 * k + 4 * k, y + 5 * k), (x + gx * 9 * k - 4 * k, y + 13 * k)], fill=(255, 215, 64, 255), width=4)


SH = "🛡️ "


def seq(name, frames, heads, zoomed=(), vertical=False):
    """La sequence [frames] (des paires vignette, zoom), puis le zoom x2 de ses vignettes d'indice [zoomed]."""
    save(strip([f[0] for f in frames], heads, vertical=vertical), name)
    if zoomed:
        save(strip([frames[k][1] for k in zoomed], [heads[k] + " · zoom ×2" for k in zoomed]), name + "_zoom")


def p4_multi():
    wolf = lambda **kw: [e_("squelette"), e_("loup", **kw), e_("zombie")]  # noqa: E731
    p32 = [attack_pip(3, 2)]
    # reel : 3x2 sur un heros a 4 d'armure, 52 PV ; coup 1 : 3 dans l'armure ; coup 2 : 1 dans l'armure, 2 PV
    avant = frame(wolf(pips=p32), dict(hp=52, armor=4))
    apres = frame(wolf(pips=p32), dict(hp=50, armor=0))
    a = frame(wolf(pips=p32, dy=50), dict(hp=50, armor=0), [("hero", -50, 10, SH + "-4", SHIELD_TXT, 26), ("hero", 30, -20, "-2", DMG, 26)])
    seq("p4_i_a_reel", [avant, a, apres], ["Avant", "Pendant : un texte", "Après"], (1,))
    b1 = frame(wolf(pips=p32, dy=50), dict(hp=52, armor=1), [("hero", -50, 10, SH + "-3", SHIELD_TXT, 26)])
    b2 = frame(wolf(pips=p32, dy=50), dict(hp=50, armor=0), [("hero", -50, 10, SH + "-1", SHIELD_TXT, 26), ("hero", 30, -20, "-2", DMG, 26)])
    seq("p4_i_b_reel", [avant, b1, b2, apres], ["Avant", "Coup 1", "Coup 2", "Après"], (1, 2))
    # pire : acte 10, niveau 10, 11x2, le second critique (x 1,5 : 17) ; heros 96/110, 5 d'armure
    act, lvl = 10, 10
    lab = f"Acte {act} - Niveau : {lvl}"
    m = might_of(6, act, lvl)
    per = eff(3, 6, m, hits=2)
    crit = rnd(per * 1.5)
    hpmax = {k: hp_of(m2.t.ENEMIES[k]["hp"], act, lvl) for k in ("squelette", "loup", "zombie")}

    def wolf10(**kw):
        b = wolf(**kw)
        for e in b:
            e["hpmax"] = hpmax[e["kind"]]
        return b
    pp = [attack_pip(per, 2)]
    hp1 = 96 - (per - 5)
    hp2 = hp1 - crit
    avant = frame(wolf10(pips=pp), dict(hp=96, max=110, armor=5), label=lab)
    apres = frame(wolf10(pips=pp), dict(hp=hp2, max=110, armor=0), label=lab)
    a = frame(wolf10(pips=pp, dy=50), dict(hp=hp2, max=110, armor=0),
              [("hero", -60, 10, SH + "-5", SHIELD_TXT, 26), ("hero", 40, -24, f"💥 CRIT -{per - 5 + crit}", CRIT_C, 36)], label=lab)
    seq("p4_i_a_pire", [avant, a, apres], ["Avant", "Pendant : tout en critique", "Après"], (1,))
    b1 = frame(wolf10(pips=pp, dy=50), dict(hp=hp1, max=110, armor=0),
               [("hero", -50, 10, SH + "-5", SHIELD_TXT, 26), ("hero", 30, -20, f"-{per - 5}", DMG, 26)], label=lab)
    b2 = frame(wolf10(pips=pp, dy=50), dict(hp=hp2, max=110, armor=0), [("hero", 40, -24, f"💥 CRIT -{crit}", CRIT_C, 36)], label=lab)
    seq("p4_i_b_pire", [avant, b1, b2, apres], ["Avant", "Coup 1", "Coup 2, critique", "Après"], (1, 2))
    return dict(per=per, crit=crit, hp1=hp1, hp2=hp2)


def p4_break():
    thief = lambda **kw: [e_("squelette"), e_("voleur", **kw), e_("golem")]  # noqa: E731
    ba = [("remove_moderator", BREAK_C, "8")]
    dague = [("flash_on", ATTACK, "6")]
    for case, armor in (("reel", 8), ("pire", 0)):
        avant = frame(thief(pips=ba), dict(hp=52, armor=armor))
        apres = frame(thief(pips=dague), dict(hp=52, armor=0))
        txt = [("hero", -50, 10, SH + "-8", SHIELD_TXT, 26)] if armor else []
        a = frame(thief(pips=ba, dy=50), dict(hp=52, armor=0), txt)
        b = frame(thief(pips=ba), dict(hp=52, armor=0), txt, icon=True)
        z = (1,) if armor else ()
        seq(f"p4_ii_a_{case}", [avant, a, apres], ["Avant", "Pendant : la ruée", "Après"], z)
        seq(f"p4_ii_b_{case}", [avant, b, apres], ["Avant", "Pendant : un bonus", "Après"], z)


def p4_golem():
    heavy = [("whatshot", HEAVY, "12")]
    for case in ("reel", "pire"):
        if case == "reel":
            def board(armor, **kw):
                return [e_("squelette"), e_("golem", pips=heavy, veil=1.0 if armor else 0.0, **kw), e_("harpie")]
            muted = []
            loud = [(1, 0, 0, SH + "-10", SHIELD_TXT, 26)]
            crop = None
        else:
            # deux Golems, l'un a 10, l'autre entame a 4 sur 10 et empoisonne ; le Poison agit apres la retombee
            def board(armor, **kw):
                g1 = e_("golem", pips=heavy, veil=1.0 if armor else 0.0, **kw)
                g2 = e_("golem", pips=[("shield", m2.DEFEND, "+10")], veil=0.4 if armor else 0.0,
                        statuses=[m2.POISON], hp=30 if armor else 28, **kw)
                return [e_("squelette"), g1, e_("voleur"), g2]
            muted = [(3, 0, 10, "🧪 -2", POISON_TXT, 22)]
            loud = [(1, 0, 0, SH + "-10", SHIELD_TXT, 26), (3, -40, -30, SH + "-4", SHIELD_TXT, 26), (3, 30, 20, "🧪 -2", POISON_TXT, 22)]
            crop = (180, 40, 1740, 560)
        avant = frame(board(True), None, crop=crop, focus=1)
        apres = frame(board(False), None, crop=crop, focus=1)
        mute = frame(board(False), None, muted, crop=crop, focus=1)
        bump = board(False)
        for e in bump:
            if e["kind"] == "golem":
                e["bump"] = 1.08
        loud_f = frame(bump, None, loud, crop=crop, focus=1)
        vertical = case == "pire"
        z = () if vertical else (0, 1)
        seq(f"p4_iii_muette_{case}", [avant, mute, apres], ["Fin de votre tour", "Son tour : rien", "Après"], z, vertical)
        seq(f"p4_iii_bruyante_{case}", [avant, loud_f, apres], ["Fin de votre tour", "Son tour : « −10 »", "Après"], z, vertical)


if __name__ == "__main__":
    os.makedirs(OUT_ARG, exist_ok=True)
    p1()
    p2_table()
    p2()
    p3()
    print("P4", p4_multi())
    p4_break()
    p4_golem()
