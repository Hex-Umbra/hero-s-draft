"""Maquettes des questions P1 et P2 du fichier de lot de la vague 8 (le tier 4), et la fiche du Chaman de P3, en 1080p.

    python maquettes_lot8.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> est celui de maquettes_tier4.py (page des prerequis de la vague 8, 2026-12-10) : les ennemis du
jeu copies de assets/data/enemies/<id>/sprite.png et sprite_shadow.png (noms courts : orc, ogre, faucheuse, sorciere),
et les six du tier 4 exportes de art_src/sprites/<famille>/tier_4/<nom>.aseprite par art_src/tools/export_jeu.py
(--calques Créature, puis --calques Ombre ; noms : feu, givre4, foudre, spectral, chaman, docteur).

Toute la scene vient de maquettes_tier4.py, qui reprend celles des vagues 4 a 7 (l'arc de B184, la pile d'un ennemi,
les pastilles, la ligne des statuts, l'infobulle, la fiche). Mesures relues dans le code de
feat/v0.6.8-bestiaire-tier-4 le 12/12/2026 :
  - les pastilles : intent_texts.dart (le renfort, genre buff : Icons.trending_up 0xE67F, 0xFFE040FB ; la Faiblesse :
    purpleAccent, la meme teinte ; le Feu : orangeAccent ; une pastille sautee : Colors.white38, barree, l.79) et
    ornament_layout.dart (hauteur 33, ecart 6, rayon 10, icone 22 a 22,5, valeur 22 a 40,5) ; enemy_crest.dart
    (fond 0xEB0C0A10, lisere 2) ;
  - le « +N » des statuts : ornament_paint.dart:129-161 (fond 0xFF14141E a 240, lisere d'or 0xFF766734 de 2, texte
    ambre 0xFFFFBF40 de 14) et ornament_layout.dart (38 x 22, rayon 11) ;
  - la couronne du champion : ornament_layout.dart:83 et :154-161 (son centre a 22 du bord gauche de la barre, a sa
    mi-hauteur) : la marque de A19 est son symetrique, a 22 du bord droit ;
  - les couleurs : assets/data/effect_icons.json (le soin : favorite_rounded, pinkAccent 0xFFFF4081 ; le statut
    Puissance : orangeAccent 0xFFFFAB40) ; le gris de P2 a : 0xFFBDBDBD ;
  - la fiche : intent_pip_chip.dart (marge 6, retrait 6 x 2, rayon 6, fond a 20, lisere a 60, icone 14, texte 12).
La maquette des prerequis dessinait le renfort avec le code 0xE8E5, absent de la police de Flutter (un « ⊖ ») : le
code d'Icons.trending_up est 0xE67F. Ce qui n'existe pas encore dans le jeu est dessine selon le fichier de lot : la
pastille du soin, la marque (rayon 15, anneau 3, icone 20), la pastille « +N ». Les valeurs sont celles du fichier de
lot, a l'acte 16, combat normal (valeurs_tier4.py de la page des prerequis) ; le heros est un exemple. C'est une
maquette, pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier4 as m4  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter, ImageFont  # noqa: E402

t, qp, m2, m3, v4 = m4.t, m4.qp, m4.m2, m4.m3, m4.v4
W, H, M, MA, K = m4.W, m4.H, m4.M, m4.MA, m4.K
ARENA = m4.ARENA
t.CP.update(trending_up=0xE67F)            # Icons.trending_up de material_ui, ce que dessine le genre buff

PINK = (255, 64, 129)                      # pinkAccent : le soin (effect_icons.json, « heal »)
BUFF = (224, 64, 251)                      # 0xFFE040FB : le genre buff (intent_texts.dart:103)
ORANGE = (255, 171, 64)                    # orangeAccent : le statut Puissance (effect_icons.json), le Feu
WEAK_C = (224, 64, 251)                    # purpleAccent : la Faiblesse (intent_texts.dart:121)
VULN_C = (255, 110, 64)                    # deepOrangeAccent : le Vulnerable
GREY_A = (189, 189, 189)                   # 0xFFBDBDBD : le « +N » de P2 a
GOLD, AMBER, PANEL = (118, 103, 52), (255, 191, 64), (20, 20, 30)   # le « +N » des statuts (P2 b)
PIP_FILL = (12, 10, 16)
# Colors.white38 pose sur le fond de la pastille : la couleur d'une pastille sautee, et de la marque d'un gele (A20)
STRUCK = tuple(round(255 * 0.38 + c * 0.62) for c in PIP_FILL)
RED = t.RED

HEAL_V, BUFF_V, STAFF_V = v4.hp(12, M), v4.atk(2, MA), v4.atk(9, MA)       # 113, +19, 85 (fichier de lot, B6)
ORC_SELF = 2 + K[3]                                                          # la Puissance que l'Orc se donne, douce
HEAL = ("favorite_r", PINK, f"+{HEAL_V}")
RENFORT = {"a": ("trending_up", BUFF, f"+{BUFF_V}"), "b": ("trending_up", ORANGE, f"+{BUFF_V}")}
RENFORT_C = {"a": BUFF, "b": ORANGE}
GELE = ("❄️", "Gelé", RED)


# --- les pieces -----------------------------------------------------------------------------------------------------

def count_width(n):
    return 20 + ImageDraw.Draw(Image.new("L", (1, 1))).textlength(f"+{n}", font=t.f(22))


def count_pip(canvas, left, bottom, n, style):
    """La pastille « +N » d'une intention (A22), sans icone, de la hauteur des autres : a, grise ; b, l'aspect du
    « +N » des statuts."""
    d = ImageDraw.Draw(canvas)
    w = count_width(n)
    box = [left, bottom - 33, left + w, bottom]
    fill, line, text = ((PIP_FILL + (235,), GREY_A, GREY_A) if style == "a" else (PANEL + (240,), GOLD, AMBER))
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle(box, 10, fill=fill)
    canvas.alpha_composite(lay)
    d.rounded_rectangle([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], 9, outline=line + (255,), width=2)
    t.outlined(d, ((box[0] + box[2]) / 2, bottom - 16.5), f"+{n}", t.f(22), text + (255,))
    return box


def pip_row(canvas, cx, bottom, entries, struck=False, count=None):
    """Les pastilles d'une intention, centrees ; [count] (« a » ou « b ») : deux pastilles puis « +N » (B244)."""
    head, rest = (entries[:2], len(entries) - 2) if count and len(entries) > 2 else (entries, 0)
    widths = [t.pip_width(v) for _, _, v in head] + ([count_width(rest)] if rest else [])
    x = cx - (sum(widths) + 6 * (len(widths) - 1)) / 2
    boxes = []
    for (icon, col, v), w in zip(head, widths):
        boxes.append(t.pip(canvas, x, bottom, icon, STRUCK if struck else col, v, struck))
        x += w + 6
    if rest:
        boxes.append(count_pip(canvas, x, bottom, rest, count))
    return boxes


def mark(canvas, e, icon, color, rank=0):
    """La marque de la cible (A19) : un medaillon a droite de sa barre, symetrique de la couronne du champion (son
    centre a 22 du bord de la barre, a sa mi-hauteur) ; disque sombre, anneau de 3 et icone de 20 a la couleur de la
    pastille du soutien ; [rank] : le n-ieme soutien qui la vise, vers la droite."""
    cx, top = e["crown"][0], e["bar_top"]
    x, y, r = cx + 88 + 22 + rank * 36, top + 13, 15
    d = ImageDraw.Draw(canvas)
    d.ellipse([x - r - 2, y - r - 2, x + r + 2, y + r + 2], fill=t.INK + (255,))
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).ellipse([x - r, y - r, x + r, y + r], fill=PIP_FILL + (235,))
    canvas.alpha_composite(lay)
    d = ImageDraw.Draw(canvas)
    d.ellipse([x - r, y - r, x + r, y + r], outline=color + (255,), width=3)
    d.text((x, y), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, 20), fill=color + (255,), anchor="mm")
    return (x - r - 2, y - r - 2, x + r + 2, y + r + 2)


class Scene(m3.Scene):
    """La scene de la page des prerequis ; un ennemi gele y prend le voile de givre et ses pastilles barrees grises,
    une intention a trois effets se lit selon P2 ([count])."""

    def __init__(self, board, count=None):
        self.count = count
        super().__init__(board, hero=m4.HERO, label=m4.LABEL)

    def enemy(self, e):
        c = self.canvas
        m, body, shadow = e["m"], e["body"], e["shadow"]
        left, top = e["fx"] - m["feetX"], e["fy"] - m["ground"]
        c.alpha_composite(shadow, (left, top))
        c.alpha_composite(t.frost(body) if e.get("frozen") else body, (left, top))
        cx, cy = e["crown"]
        bar_top = cy - 86
        mx = e["hpmax"]
        hp = e.get("hp", mx)
        t.health_bar(c, cx - 88, bar_top, 176, 26, hp / mx, t.ENEMY_FILL, f"{hp}/{mx}", 18)
        c.alpha_composite(m2.MARKS[e["spec"].get("tier", 1)], (cx - 12, bar_top - 24))
        intent = e.get("pips", e["spec"]["pips"])
        e["pip_boxes"] = pip_row(c, cx, bar_top - 28, intent, struck=e.get("frozen", False), count=self.count)
        statuses = e.get("statuses", [])
        t.status_row(c, cx, cy - 38, statuses)
        e["bar_top"] = bar_top
        e["status_y"] = cy - 38


def e_(kind, **kw):
    return m4.e_(kind, **kw)


def render(board, count=None, marks=(), tip=None):
    """marks : [(index de la cible, icone, couleur)] ; tip : (index de l'ennemi, libelle, phrase, couleur)."""
    sc = Scene(board, count)
    sc.render()
    sc.mark_boxes = [mark(sc.canvas, sc.board[i], icon, col) for i, icon, col in marks]
    if tip:
        i, label, sentence, col = tip
        sc.tip_box = t.tooltip(sc.canvas, sc.board[i]["pip_boxes"], label, sentence, col)
    return sc


def span(sc, idx, pad=40, up=40, down=60, extra=()):
    """La boite qui tient les piles des ennemis [idx] et les boites [extra], avec ses marges."""
    xs, ys = [], []
    for i in idx:
        e = sc.board[i]
        xs += [e["crown"][0] - 88 - 40, e["crown"][0] + 88 + 40]
        ys += [min(b[1] for b in e["pip_boxes"]), e["bar_top"] + 26, e.get("status_y", e["bar_top"]) + 20]
    for b in extra:
        xs += [b[0], b[2]]
        ys += [b[1], b[3]]
    return (max(0, min(xs) - pad), max(0, min(ys) - up), min(W, max(xs) + pad), min(H, max(ys) + down))


save = m4.save


# --- P1 : les couleurs du soutien ----------------------------------------------------------------------------------

def p1():
    # Le soin, commun aux deux options : l'Ogre a 45 %, le plus blesse ; l'infobulle de P3 a.
    board = [e_("ogre", pct=0.45), e_("chaman", pips=[HEAL]), e_("spectral"), e_("sorciere")]
    sc = render(board, marks=[(0, "favorite_r", PINK)],
                tip=(1, f"Soin : +{HEAL_V}", f"À son tour, Chaman orc soignera l'Ogre bourrin de {HEAL_V} PV.", PINK))
    save(sc.canvas, "p1_soin_reel", ARENA)
    save(sc.canvas, "p1_soin_reel_zoom", span(sc, [0, 1], down=20, extra=[sc.tip_box] + sc.mark_boxes), zoom=2)

    # Le renfort, cas reel : personne n'a perdu un quart ; l'Ogre (Frappe enorme 150) frappe le plus fort.
    for opt in "ab":
        board = [e_("ogre"), e_("chaman", pips=[RENFORT[opt]]), e_("faucheuse"), e_("sorciere")]
        sc = render(board, marks=[(0, "trending_up", RENFORT_C[opt])],
                    tip=(1, f"Buff Puissance : +{BUFF_V}",
                         f"À son tour, Chaman orc donnera {BUFF_V} de Puissance à l'Ogre bourrin.", RENFORT_C[opt]))
        save(sc.canvas, f"p1_{opt}_renfort_reel", ARENA)
        save(sc.canvas, f"p1_{opt}_renfort_reel_zoom", span(sc, [0, 1, 2], extra=[sc.tip_box] + sc.mark_boxes))

    # Le pire cas : cinq ennemis. L'Orc annonce sa propre Puissance, le Chaman renforce l'Elementaire de feu (Brasier
    # 150, le plus fort), dont la marque cotoie la Faucheuse et sa Faiblesse ; le Feu de l'Elementaire est orange.
    for opt in "ab":
        board = [e_("orc", pips=[("trending_up", BUFF, f"+{ORC_SELF}")]), e_("chaman", pips=[RENFORT[opt]]),
                 e_("feu"), e_("faucheuse"), e_("givre4")]
        sc = render(board, marks=[(2, "trending_up", RENFORT_C[opt])])
        save(sc.canvas, f"p1_{opt}_pire", ARENA)
        x0, y0, x1, y1 = span(sc, [0, 1, 2, 3], pad=10, extra=sc.mark_boxes)
        save(sc.canvas, f"p1_{opt}_pire_zoom", (max(x0, 250), y0, x1, y1))   # sans le libelle de l'acte

    # Le Chaman gele (A20) : sa pastille barree et grise, la marque prend ce gris.
    board = [e_("ogre", pct=0.45), e_("chaman", pips=[HEAL], frozen=True, statuses=[GELE]), e_("spectral"),
             e_("sorciere")]
    sc = render(board, marks=[(0, "favorite_r", STRUCK)])
    save(sc.canvas, "p1_gel", ARENA)
    save(sc.canvas, "p1_gel_zoom", span(sc, [0, 1], down=10, extra=sc.mark_boxes), zoom=2)


# --- P2 : la pastille « +N » ------------------------------------------------------------------------------------------

MIASME = [m4.atk(10), ("gps_fixed_r", VULN_C, "1"), ("trending_down_r", WEAK_C, "1")]
# Quatre statuts poses par le heros sur l'Ogre : trois montres, puis le « +1 » des statuts (ornament_layout.dart)
OGRE_STATUSES = [("🧪", "5", RED), ("🎯", "2", RED), ("🥀", "1", RED), ("🔥", "6", RED)]


def p2():
    for opt in "ab":
        sc = render([e_("docteur", pips=MIASME)], count=opt)
        save(sc.canvas, f"p2_{opt}_seul", ARENA)
        e = sc.board[0]
        save(sc.canvas, f"p2_{opt}_seul_zoom", (e["crown"][0] - 170, min(b[1] for b in e["pip_boxes"]) - 24,
                                                e["crown"][0] + 170, e["bar_top"] + 46), zoom=2)
        board = [e_("spectral"), e_("ogre", statuses=OGRE_STATUSES), e_("docteur", pips=MIASME), e_("foudre")]
        sc = render(board, count=opt)
        save(sc.canvas, f"p2_{opt}_pire", ARENA)
        save(sc.canvas, f"p2_{opt}_pire_zoom", span(sc, [1, 2], pad=0, up=24, down=36), zoom=2)
    save(fiche_panel([docteur_info("a"), docteur_info("b")], ["a : la pastille grise", "b : l'aspect des statuts"]),
         "p2_fiches")


# --- la fiche : celle de maquettes_questions_p.py (vague 5), avec la pastille « +N » de la fiche ---------------------

LABELS = {"fr": dict(intent="INTENTION", armor="Armure", might="Puissance"),
          "en": dict(intent="INTENT", armor="Armor", might="Might")}


def chip_width(d, val, vf, s, count):
    return (12 * s if count else 30 * s) + d.textlength(val, font=vf)


def sheet(canvas, x, y, info, s=1):
    """enemy_sheet_panel.dart a l'echelle s ; info : title, level, hp, max, armor, might, pips (une entree
    (« count », option, « +N ») est la pastille « +N »), intent_name, sentence, rule, lang."""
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
    text(info["sentence"], t.HINT, bold=False)
    if info.get("rule"):
        yy += 5 * s
        text(info["rule"], t.HINT, bold=False)
    hgt = yy + 13 * s
    sh = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([x, y + 4 * s, x + w, y + hgt + 4 * s], 12 * s, fill=(0, 0, 0, 150))
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(4 * s)))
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
            d.text((X, yt), info["title"], font=t.f(round(14 * s)), fill=t.TITLE_C + (255,), anchor="lm")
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
                count = icon == "count"
                vf = t.f(round(12 * s))
                cw = chip_width(d, val, vf, s, count)
                bx = px + 6 * s
                if count:
                    fill, line, tc = ((GREY_A + (20,), GREY_A + (60,), GREY_A) if col == "a"
                                      else (AMBER + (20,), GOLD + (255,), AMBER))
                else:
                    fill, line, tc = col + (20,), col + (60,), col
                lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
                ImageDraw.Draw(lay).rounded_rectangle([bx, py + 2 * s, bx + cw, py + 20 * s], 6 * s, fill=fill, outline=line, width=max(1, s))
                canvas.alpha_composite(lay)
                d = ImageDraw.Draw(canvas)
                if count:
                    d.text((bx + 6 * s, py + 11 * s), val, font=vf, fill=tc + (255,), anchor="lm")
                else:
                    d.text((bx + 13 * s, py + 11 * s), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, round(14 * s)), fill=tc + (255,), anchor="mm")
                    d.text((bx + 24 * s, py + 11 * s), val, font=vf, fill=tc + (255,), anchor="lm")
                px = bx + cw + 10 * s
            d.text((px - 2 * s, py + 11 * s), info["intent_name"], font=t.f(round(12 * s)), fill=(255, 255, 255, 255), anchor="lm")
        elif kind == "t":
            _, ty, line, col, bold = op
            t.rich(d, (X, y + ty + lh / 2), line, t.f(round(12 * s), bold), col + (255,))
    return (x, y, x + w, y + hgt)


def fiche_panel(infos, heads, s=2, gap=40):
    probe = Image.new("RGBA", (3000, 3000), (0, 0, 0, 0))
    boxes = [sheet(probe, 0, 0, i, s) for i in infos]
    head = 54
    width = sum(b[2] - b[0] for b in boxes) + gap * (len(infos) + 1)
    height = max(b[3] - b[1] for b in boxes) + gap * 2 + head
    out = Image.new("RGBA", (width, height), qp.BG)
    d = ImageDraw.Draw(out)
    x = gap
    for k, (info, b) in enumerate(zip(infos, boxes)):
        d.text((x, gap + 16), heads[k], font=t.f(26), fill=t.AMBER + (255,), anchor="lm")
        sheet(out, x, gap + head, info, s)
        x += (b[2] - b[0]) + gap
    return out


def docteur_info(opt):
    hp = v4.hp(46, M)
    return dict(title="DOCTEUR DE LA PESTE", hp=hp, max=hp, armor=0, might=0,
                pips=MIASME[:2] + [("count", opt, "+1")], intent_name="Attaque Dévastatrice",
                sentence=f"Attaquera le héros pour {v4.atk(10, MA)} dégâts et lui posera 1 Vulnérable et 1 Faiblesse.")


# --- P3 : la fiche du Chaman, option a, en francais et en anglais ------------------------------------------------------

def p3():
    hp = v4.hp(42, M)
    fr = dict(title="CHAMAN ORC", hp=hp, max=hp, armor=0, might=0, pips=[HEAL], intent_name="Soin", lang="fr",
              sentence=f"Soignera l'Ogre bourrin de {HEAL_V} PV.",
              rule=(f"Soigne l'allié le plus blessé, s'il a perdu au moins 25\u00a0% de ses PV ; sinon, Puissance "
                    f"+{BUFF_V} à l'allié qui frappe le plus fort ; sans allié, Coup de bâton {STAFF_V}."))
    en = dict(title="ORC SHAMAN", hp=hp, max=hp, armor=0, might=0, pips=[HEAL], intent_name="Heal", lang="en",
              sentence=f"Will heal Brute Ogre for {HEAL_V} HP.",
              rule=(f"Heals the most wounded ally, if it has lost at least 25% of its HP; otherwise, Might "
                    f"+{BUFF_V} to the ally that hits hardest; with no ally, Staff Strike {STAFF_V}."))
    save(fiche_panel([fr, en], ["Français", "English"]), "p3_fiches")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    p1()
    p2()
    p3()
