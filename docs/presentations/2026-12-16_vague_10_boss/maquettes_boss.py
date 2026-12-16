"""Maquettes du cadrage des boss de la foret (vague 10, 0.7.0), en 1080p.

    python maquettes_boss.py <dossier_des_sprites> <dossier_de_sortie> [question ...]

<dossier_des_sprites> tient <id>.png et <id>_ombre.png : les ennemis du jeu copies de assets/data/enemies/<id>/
(araignee : l'Araignee venimeuse), et les boss et la Couvee exportes de art_src/sprites/**/boss/*.aseprite par
art_src/tools/export_jeu.py (--calques Créature, puis --calques Ombre).

La scene est celle des vagues 5 a 9 ; l'arc suit arc_layout.dart (B184) et la regle de B292 : un boss n'a pas de
pile au-dessus de lui (10 px de marge), ceux qui l'accompagnent gardent la leur (147). La barre du haut est un
bouche-trou tant que son dessin n'est pas tranche. Les valeurs sont des exemples, au boss de l'acte 1 (m = 2).
C'est une maquette, pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
ASKED = sys.argv[3:]
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier4 as m4  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

t, qp, m2, m3, v4 = m4.t, m4.qp, m4.m2, m4.m3, m4.v4
W, H = t.W, t.H
ARENA = (0, 0, W, H)
BOSS_STACK = 10
POISON = m2.POISON_C
BUFF, HEAL, WAIT = m4.BUFF, m4.PINK, (255, 191, 64)
t.CP.update(hourglass=0xF800, style_r=0xF01E8, bell=0xF002A, forest=0xF0322, egg=0xE1CB, group_add=0xE2EC, shield=0xE596)

M, MA, K = v4.node(1, "boss")


def hp(v):
    return v4.hp(v, M)


def atk(v, hits=1):
    return qp.attack_pip(v4.atk(v, MA), hits)


t.ENEMIES.update({
    "mere": dict(sprite="mere_araignees", name="Mère des araignées", hp=100, boss=True, pips=[("group_add", BUFF, "+1")]),
    "couvee3": dict(sprite="couvee_3", name="Couvée", hp=14, tier=1, pips=[]),
    "couvee4": dict(sprite="couvee_4", name="Couvée", hp=14, tier=1, pips=[]),
    "couvee5": dict(sprite="couvee_5", name="Couvée", hp=14, tier=1, pips=[]),
    "araignee": dict(sprite="araignee", name="Araignée venimeuse", hp=24, tier=1,
                     pips=[atk(2), ("science_r", POISON, str(v4.damped(1, M)))]),
})

GEL, FEU, FOUDRE = [next(p for p in t.ENEMIES[k]["pips"] if p[0] == icon)[:2]
                    for k, icon in (("givre4", "ac_unit_r"), ("feu", "fire_r"), ("foudre", "flash_on_r"))]


def slime(name, base, *charge):
    return dict(sprite=name[0], name=name[1], hp=23, tier=1, pips=[atk(base), *charge])


t.ENEMIES.update({
    "roi": dict(sprite="roi_slimes", name="Roi des slimes", hp=100, boss=True, pips=[]),
    "seigneur": dict(sprite="seigneur_cornu", name="Seigneur cornu", hp=100, boss=True, pips=[]),
    "s_orage": slime(("slime_orage", "Slime d'orage"), 4, FOUDRE + ("1",)),
    "s_givre": slime(("slime_givre", "Slime de givre"), 3, GEL + ("2",)),
    "s_braise": slime(("slime_braise", "Slime de braise"), 3, FEU + ("1",)),
})


BAR = "provisoire"      # le dessin de la barre du haut : "provisoire", "ligne" ou "dessous"


class Scene(m3.Base):
    def __init__(self, board, hero=None, label="Acte 1 - Niveau : 3", centered=True):
        for e in board:
            e.setdefault("hpmax", hp(t.ENEMIES[e["kind"]]["hp"]))
            if "pct" in e:
                e["hp"] = round(e["hpmax"] * e["pct"])
        super().__init__(board, dict(dict(hp=58, max=76), **(hero or {})), label)
        boss = next((i for i, e in enumerate(self.board) if e["spec"].get("boss")), None)
        if centered and boss is not None:
            # proposition : le boss garde le centre ; des places vides completent le cote le moins fourni
            none = dict(left=0, right=0, height=0)
            before, after = boss, len(self.board) - 1 - boss
            side = max(before, after)
            slots = [none] * (side - before) + [e["m"] for e in self.board] + [none] * (side - after)
            feet = t.place_on_arc(slots)[side - before:]
            dx = 960 - feet[boss][0]
            for e, (x, y) in zip(self.board, feet):
                e["fx"], e["fy"] = round(x + dx), round(y)
                e["crown"] = (e["fx"], e["fy"] - e["m"]["height"])
        self.k = min([1.0] + [(e["fy"] - t.GUARD - (BOSS_STACK if e["spec"].get("boss") else m3.STACK)) / e["m"]["height"]
                              for e in self.board])
        if self.k < 1:
            for e in self.board:
                size = (round(e["body"].width * self.k), round(e["body"].height * self.k))
                e["body"], e["shadow"] = (im.resize(size, Image.NEAREST) for im in (e["body"], e["shadow"]))
                e["m"] = {key: round(v * self.k) for key, v in e["m"].items()}
                e["crown"] = (e["fx"], e["fy"] - e["m"]["height"])

    def enemy(self, e):
        if not e["spec"].get("boss"):
            super().enemy(e)
            for frac in e.get("notches", ()):
                m3.notch(self.canvas, e["crown"][0] - 88, e["bar_top"], 176, 26, frac)
            return
        left, top = e["fx"] - e["m"]["feetX"], e["fy"] - e["m"]["ground"]
        self.canvas.alpha_composite(e["shadow"], (left, top))
        self.canvas.alpha_composite(e["body"], (left, top))
        e["body_center"] = (e["fx"], (e["fy"] + e["crown"][1]) / 2)

    def hud(self):
        super().hud()
        for e in self.board:
            if e["spec"].get("boss"):
                self.placeholder_bar(e)

    def placeholder_bar(self, e):
        """Bouche-trou de la barre du haut (B292) : son dessin est une question a part."""
        c, d = self.canvas, ImageDraw.Draw(self.canvas)
        if BAR != "provisoire":
            self.real_bar(e)
            return
        t.outlined(d, (960, 16), e["spec"]["name"], t.f(20), (255, 236, 179, 255), stroke=3)
        mx = e["hpmax"]
        cur = e.get("hp", mx)
        t.health_bar(c, 960 - 300, 30, 600, 26, cur / mx, t.ENEMY_FILL, f"{cur}/{mx}", 18,
                     veil=e.get("armor", 0) / mx)
        if e.get("armor"):
            t.pips(c, 1300, 43, [("shield", (64, 196, 255), str(e["armor"]))])
        for frac in e.get("notches", ()):
            m3.notch(c, 660, 30, 600, 26, frac)
        if e.get("phase"):
            d.text((636, 43), e["phase"], font=t.emo(24), embedded_color=True, anchor="mm")
        e["pip_boxes"] = t.pips(c, 960, 96, e.get("pips", e["spec"]["pips"]))


    def real_bar(self, e):
        """Les deux dessins proposes : tout sur une ligne, ou les statuts et les pastilles sous la barre."""
        c, d = self.canvas, ImageDraw.Draw(self.canvas)
        mx, pips, statuses = e["hpmax"], e.get("pips", e["spec"]["pips"]), list(e.get("statuses", []))
        if e.get("phase"):
            statuses.insert(0, (e["phase"], "", (255, 255, 255)))
        if e.get("armor"):
            statuses.append(("🛡", str(e["armor"]), (64, 196, 255)))
        cur = e.get("hp", mx)
        t.outlined(d, (960, 14), e["spec"]["name"], t.f(20), (255, 236, 179, 255), stroke=3)
        t.health_bar(c, 660, 28, 600, 28, cur / mx, t.ENEMY_FILL, f"{cur}/{mx}", 19, veil=e.get("armor", 0) / mx)
        for frac in e.get("notches", ()):
            m3.notch(c, 660, 29, 600, 26, frac)
        total = sum(t.pip_width(v) for _, _, v in pips) + 6 * (len(pips) - 1)
        if BAR == "ligne":
            e["pip_boxes"] = t.pips(c, 1274 + total / 2, 58, pips)
            for i, (glyph, value, color) in enumerate(statuses):      # la place permet six icones sans « +N »
                t.status_icon(d, 628 - 46 * (len(statuses) - 1 - i), 42, glyph, value, color)
        else:
            row = 46 * len(statuses)
            gap = 14 if statuses else 0
            left = 960 - (row + gap + total) / 2
            if statuses:
                t.status_row(c, left + row / 2, 82, statuses)
            e["pip_boxes"] = t.pips(c, left + row + gap + total / 2, 98, pips)


def e_(kind, **kw):
    return dict(kind=kind, **kw)


def wait(n):
    return ("hourglass", WAIT, str(n))


def shot(name, board, floats=(), **kw):
    sc = Scene(board, **kw)
    sc.floats = [(xy(sc), text, col) for xy, text, col in floats]
    sc.render()
    sc.canvas.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, "k =", round(sc.k, 3), [(e["kind"], e["fx"], e["fy"]) for e in sc.board])
    return sc


BITE = [atk(5), ("science_r", POISON, "3")]


def mere_coeur():
    """Q1 : le coeur du combat. a la course (deux temps), b le rempart, c le garde-manger."""
    shot("mere_a1", [e_("couvee4", pips=[wait(1)]), e_("mere", pct=0.85, pips=BITE), e_("couvee4", pips=[wait(2)], pct=0.5)])
    shot("mere_a2", [e_("araignee"), e_("mere", pct=0.7, pips=[("group_add", BUFF, "+1")]), e_("couvee4", pips=[wait(1)], pct=0.5)])
    shot("mere_b", [e_("couvee4"), e_("mere", pct=0.85, pips=BITE), e_("couvee4", pct=0.5)],
         floats=[(lambda s: (s.board[1]["fx"], s.board[1]["fy"] - 190), "🛡️ Protégée", (120, 180, 255))])
    shot("mere_c", [e_("couvee4"), e_("mere", pct=0.6, pips=[("favorite_r", HEAL, f"+{hp(12)}")]), e_("couvee4", pct=0.5)])


EGGS = {5: 1.0, 4: 0.8, 3: 0.6}        # un oeuf vaut un cinquieme de l'Araignee venimeuse


def spider(eggs):
    """L'araignee qui sort d'une Couvee a [eggs] oeufs : PV, attaque et Poison, son m reduit a la part des oeufs."""
    m = M * EGGS[eggs]
    return v4.hp(24, m), v4.atk(2, m), v4.damped(1, m)


def couvee_fiche():
    """Q2 : la Couvee perd ses oeufs avec ses PV (seuils 67 et 34 %), l'araignee qui en sort suit les oeufs restants."""
    pad, cw, ch, gap, label = 24, 330, 300, 60, 46
    out = Image.new("RGBA", (pad * 2 + 3 * cw + 2 * pad, pad * 2 + 2 * (ch + label) + gap), qp.BG)
    d = ImageDraw.Draw(out)
    for col, (eggs, pct, notches) in enumerate(((5, 1.0, (0.67, 0.34)), (4, 0.6, (0.34,)), (3, 0.25, ()))):
        pv, dmg, psn = spider(eggs)
        nest = e_(f"couvee{eggs}", pct=pct, pips=[wait(2 if eggs == 5 else 1)], notches=notches)
        born = e_("araignee", hpmax=pv, pips=[qp.attack_pip(dmg), ("science_r", POISON, str(psn))])
        x = pad + col * (cw + pad)
        for row, e in enumerate((nest, born)):
            sc = Scene([e])
            sc.canvas = sc.canvas.copy()
            e["fx"], e["fy"] = 560, 640
            e["crown"] = (560, 640 - e["m"]["height"])
            sc.enemy(e)
            y = pad + row * (ch + label + gap)
            if row == 1:
                y = pad + ch + label + gap
            text = f"{eggs} œufs" if row == 0 else f"à l'éclosion : {pv} PV, attaque {dmg}"
            d.text((x + cw / 2, y + label / 2 - 4), text, font=t.f(22), fill=t.AMBER + (255,), anchor="mm")
            crop = sc.canvas.crop((560 - cw // 2, 640 - ch + 30, 560 + cw - cw // 2, 640 + 30)) if row == 0 else \
                sc.canvas.crop((560 - cw // 2, 640 - 345, 560 + cw - cw // 2, 640 + 30)).resize((cw, 375))
            if row == 1:
                need = y + label + crop.height + pad
                if need > out.height:
                    bigger = Image.new("RGBA", (out.width, need), qp.BG)
                    bigger.paste(out, (0, 0))
                    out, d = bigger, ImageDraw.Draw(bigger)
            else:
                mid = (x + cw / 2, y + label + ch + gap / 2)
                d.polygon([(mid[0] - 16, mid[1] - 10), (mid[0] + 16, mid[1] - 10), (mid[0], mid[1] + 14)], fill=t.AMBER + (255,))
            out.paste(crop, (x, y + label))
        print(eggs, pv, dmg, psn)
    out.convert("RGB").save(os.path.join(OUT, "couvee_oeufs.png"), optimize=True)
    sc = Scene([e_("couvee5", pips=[wait(2)], notches=(0.67, 0.34)), e_("mere", pct=0.85, pips=BITE),
                e_("couvee3", pips=[wait(1)], pct=0.25)])
    sc.render()
    pv, dmg, psn = spider(5)
    t.tooltip(sc.canvas, sc.board[0]["pip_boxes"], "Éclosion : 2 tours",
              f"Dans 2 tours, une Araignée venimeuse en sortira : {pv} PV, attaque {dmg}. Chaque œuf détruit l'affaiblit.", WAIT)
    sc.canvas.convert("RGB").save(os.path.join(OUT, "couvee_scene.png"), optimize=True)


def mere_cycle():
    """Q3 : le cycle de la Mere, trois vignettes cote a cote."""
    turns = (("Tour 1 : elle pond", [e_("mere", pips=[("group_add", BUFF, "+1")])]),
             ("Tour 2 : la Toile", [e_("mere", pips=[atk(3), ("trending_down_r", m4.WEAK_C, "1")]),
                                    e_("couvee5", pips=[wait(2)], notches=(0.67, 0.34))]),
             ("Tour 3 : la Morsure venimeuse", [e_("mere", pct=0.8, pips=[atk(7), ("science_r", POISON, "2")]),
                                                e_("couvee4", pct=0.6, pips=[wait(1)], notches=(0.34,))]))
    w, h, pad, head = 1200, 620, 20, 50
    out = Image.new("RGBA", (w + 2 * pad, 3 * (h + head) + pad), qp.BG)
    d = ImageDraw.Draw(out)
    for i, (title, board) in enumerate(turns):
        sc = Scene(board)
        sc.render()
        y = i * (h + head)
        d.text((out.width / 2, y + head / 2), title, font=t.f(26), fill=t.AMBER + (255,), anchor="mm")
        out.paste(sc.canvas.crop((360, 0, 360 + w, h)), (pad, y + head))
    out.convert("RGB").save(os.path.join(OUT, "mere_cycle.png"), optimize=True)


def boss_centre():
    """Le placement : la regle d'aujourd'hui contre un boss fixe au centre, quand un oeuf casse."""
    w, h, pad, head = 900, 400, 16, 44
    out = Image.new("RGBA", (2 * w + 3 * pad, 2 * (h + head) + pad), qp.BG)
    d = ImageDraw.Draw(out)
    for col, centered in enumerate((False, True)):
        for row, (kind, pct, n, notches) in enumerate((("couvee5", 1.0, 2, (0.67, 0.34)), ("couvee4", 0.6, 1, (0.34,)))):
            sc = Scene([e_("mere", pips=BITE), e_(kind, pct=pct, pips=[wait(n)], notches=notches)], centered=centered)
            sc.render()
            x, y = pad + col * (w + pad), row * (h + head)
            title = ("La règle d'aujourd'hui" if not centered else "Le boss fixé au centre") + (", 5 œufs" if row == 0 else ", puis 4 œufs")
            d.text((x + w / 2, y + head / 2), title, font=t.f(24), fill=t.AMBER + (255,), anchor="mm")
            crop = sc.canvas.crop((260, 0, 1660, 622)).resize((w, h), Image.LANCZOS)
            out.paste(crop, (x, y + head))
            ImageDraw.Draw(out).line([(x + w / 2, y + head), (x + w / 2, y + head + h)], fill=(255, 255, 255, 90), width=1)
    out.convert("RGB").save(os.path.join(OUT, "boss_centre.png"), optimize=True)


def two_rows(name, rows, after=None, w=1400, h=640):
    """Deux scenes l'une sous l'autre, titrees ; rows : (titre, plateau, flottants)."""
    pad, head = 20, 50
    out = Image.new("RGBA", (w + 2 * pad, len(rows) * (h + head) + pad), qp.BG)
    d = ImageDraw.Draw(out)
    for i, (title, board, floats) in enumerate(rows):
        sc = Scene(board)
        sc.floats = floats
        sc.render()
        if after:
            after(i, sc)
        y = i * (h + head)
        d.text((out.width / 2, y + head / 2), title, font=t.f(26), fill=t.AMBER + (255,), anchor="mm")
        out.paste(sc.canvas.crop(((W - w) // 2, 0, (W + w) // 2, h)), (pad, y + head))
    out.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)


def mere_phase2():
    """Q4 : la phase 2, la colere : avant et apres le seuil."""
    rage = (255, 110, 64)
    two_rows("mere_phase2", (
        ("Avant le seuil : deux Couvées, la Mère à 54 %",
         [e_("couvee5", pips=[wait(1)], notches=(0.67, 0.34)), e_("mere", pct=0.54, pips=[atk(7), ("science_r", POISON, "2")], notches=(0.5,)),
          e_("couvee3", pct=0.25, pips=[wait(2)])], []),
        ("Sous 50 % : tout éclot, et chaque petit vivant renforce la Mère",
         [e_("araignee"), e_("mere", pct=0.44, pips=[qp.attack_pip(18), ("science_r", POISON, "2")], phase="💢"),
          e_("araignee", hpmax=spider(3)[0], pips=[qp.attack_pip(spider(3)[1]), ("science_r", POISON, "1")])],
         [((960, 250), "💢 La Mère enrage !", rage), ((527, 440), "Éclosion !", WAIT), ((1393, 440), "Éclosion !", WAIT)]),
    ))


def mere_festin():
    """Q5 : la phase 2 retenue par le proprietaire : le Festin tant qu'un petit vit, la Colere sinon."""
    def after(i, sc):
        if i == 0:
            m4.target_mark(sc.canvas, sc.board[0], "favorite_r", HEAL)
            boxes = [tuple(v + (0, 132, 0, 132)[k] for k, v in enumerate(b)) for b in sc.board[1]["pip_boxes"]]
            t.tooltip(sc.canvas, boxes, "Festin : +48 PV",
                      "Dévorera l'Araignée venimeuse et regagnera ses PV restants. Sans petit, Morsure furieuse : 20 dégâts.", HEAL)
    two_rows("mere_festin", (
        ("Un petit vit encore : elle va le dévorer",
         [e_("araignee"), e_("mere", pct=0.4, pips=[("favorite_r", HEAL, "+48")], phase="💢"),
          e_("couvee5", pips=[wait(2)], notches=(0.67, 0.34))], []),
        ("Le joueur a tué ses petits ce tour-ci : elle se met en colère",
         [e_("mere", pct=0.4, pips=[qp.attack_pip(20), ("science_r", POISON, "2")], phase="💢")],
         [((960, 250), "💢 En colère !", (255, 110, 64))]),
    ), after)


def mere_colere():
    """Q6 : le Festin manque : le tour perdu, puis la Morsure furieuse annoncee."""
    rage = (255, 110, 64)
    two_rows("mere_colere", (
        ("1. Elle annonce un Festin",
         [e_("araignee", pct=0.5), e_("mere", pct=0.4, pips=[("favorite_r", HEAL, "+24")], phase="💢")], []),
        ("2. Le joueur tue son dernier petit : elle perd son tour et se met en colère",
         [e_("mere", pct=0.4, pips=[("favorite_r", (120, 120, 130), "0")], phase="💢")],
         [((960, 250), "💢 En colère !", rage)]),
        ("3. Au tour suivant, elle annonce sa Morsure furieuse",
         [e_("mere", pct=0.34, pips=[qp.attack_pip(20), ("science_r", POISON, "2")], phase="💢")], []),
    ), lambda i, sc: m4.target_mark(sc.canvas, sc.board[0], "favorite_r", HEAL) if i == 0 else None)


def mere_seuil():
    """Q7 : le repas unique, au passage sous 50 % : affamee s'il y a un petit, en colere sinon."""
    rage, venin = (255, 110, 64), [atk(7), ("science_r", POISON, "2")]
    two_rows("mere_seuil", (
        ("Elle passe sous 50 %, il reste un petit : elle a faim (son action annoncée se joue d'abord)",
         [e_("araignee", pct=0.5), e_("mere", pct=0.46, pips=venin, phase="🍖")],
         [((960, 250), "🍖 Affamée !", HEAL)]),
        ("Au tour suivant, elle annonce le Festin : le joueur a un tour pour tuer ses petits",
         [e_("araignee", pct=0.5), e_("mere", pct=0.46, pips=[("favorite_r", HEAL, "+24")], phase="🍖")], []),
        ("Elle passe sous 50 % sans petit, ou ils meurent avant le Festin : elle se met en colère",
         [e_("mere", pct=0.46, pips=[qp.attack_pip(20), ("science_r", POISON, "2")], phase="💢")],
         [((960, 250), "💢 En colère !", rage)]),
    ), lambda i, sc: m4.target_mark(sc.canvas, sc.board[0], "favorite_r", HEAL) if i == 1 else None)


def roi_coeur():
    """Q8 : le coeur du combat du Roi des slimes, trois identites."""
    cuts = (0.75, 0.5, 0.25)
    two_rows("roi_a", (
        ("A. Il se divise : entier, il porte les trois éléments",
         [e_("roi", pct=0.8, pips=[atk(5), FOUDRE + ("1",)], notches=cuts)], []),
        ("À chaque encoche, un slime se détache et emporte son élément",
         [e_("s_orage"), e_("roi", pct=0.46, pips=[atk(5), FEU + ("1",)], notches=cuts[2:]), e_("s_givre")],
         [((960, 250), "Il se divise !", (170, 240, 190))]),
    ))
    two_rows("roi_b", (
        ("B. Il change d'élément à chaque tour : ce tour-ci, le givre",
         [e_("roi", pct=0.8, pips=[atk(5), GEL + ("2",)], phase="❄️")], []),
        ("Au tour suivant, la braise",
         [e_("roi", pct=0.7, pips=[atk(5), FEU + ("2",)], phase="🔥")], []),
    ))
    two_rows("roi_c", (
        ("C. Il avale une carte de la main ; il la recrache quand il a perdu assez de PV",
         [e_("roi", pct=0.8, pips=[("style_r", BUFF, "-1")], notches=(0.6,))], []),
    ))


def roi_fin():
    """Q9 : les attaques du Roi d'une encoche a l'autre, et sa fin sous 25 %."""
    rest = [e_("s_orage", pct=0.4), e_("s_givre", pct=0.7)]
    two_rows("roi_fin", (
        ("Entier, il frappe avec ses trois éléments à tour de rôle : ce tour-ci, le givre",
         [e_("roi", pct=0.85, pips=[atk(5), GEL + ("2",)], notches=(0.75, 0.5, 0.25))], []),
        ("Sous 25 %, plus d'élément. Un tour, il se dresse : le coup à venir est déjà affiché",
         [dict(rest[0]), e_("roi", pct=0.22, pips=[wait(26)], phase="👑"), dict(rest[1]), e_("s_braise")],
         [((960, 250), "👑 Le Roi se dresse !", (255, 214, 120))]),
        ("Le tour suivant : l'Écrasement royal",
         [dict(rest[0]), e_("roi", pct=0.15, pips=[qp.attack_pip(26)], phase="👑"), dict(rest[1]), e_("s_braise", pct=0.8)], []),
    ), w=1600, h=720)


def roi_place():
    """Le Roi et ses trois slimes a l'ecran entier : la place du troisieme, boss fixe au centre ou non."""
    full = lambda: [e_("s_orage"), e_("roi", pct=0.2, pips=[wait(26)], phase="👑"), e_("s_givre"), e_("s_braise")]
    for name, centered in (("roi_place_centre", True), ("roi_place_arc", False)):
        shot(name, full(), centered=centered)


def seigneur_coeur():
    """Q10 : le coeur du combat du Seigneur cornu, trois identites."""
    moss, brass = (129, 199, 132), (230, 180, 90)
    two_rows("seigneur_a", (
        ("A. L'écorce : il se couvre d'Armure et prépare un gros coup",
         [e_("seigneur", pct=0.8, armor=30, pips=[wait(30)])], []),
        ("Le joueur brise toute l'écorce à temps : le coup est annulé",
         [e_("seigneur", pct=0.77, pips=[("hourglass", (120, 120, 130), "0")])],
         [((960, 250), "L'écorce cède !", moss)]),
    ))
    two_rows("seigneur_b", (
        ("B. La forêt se referme : plus le combat dure, plus ses coups sont forts",
         [e_("seigneur", pct=0.5, pips=[qp.attack_pip(18), ("forest", moss, "+2")])], []),
    ))
    two_rows("seigneur_c", (
        ("C. Les cloches : chaque carte jouée en sonne une ; à la dixième, il frappe aussitôt",
         [e_("seigneur", pct=0.7, pips=[qp.attack_pip(10), ("bell", brass, "7/10")])], []),
    ))


def seigneur_cycle():
    """Q11 : le cycle du Seigneur cornu et sa phase 2."""
    moss, blue = (129, 199, 132), (64, 196, 255)
    two_rows("seigneur_cycle", (
        ("1. Griffes : trois petits coups", [e_("seigneur", pct=0.95, pips=[qp.attack_pip(4, 3)], notches=(0.5,))], []),
        ("2. Écorce : il va se couvrir d'Armure, sans frapper",
         [e_("seigneur", pct=0.85, pips=[("shield", blue, "24")], notches=(0.5,))], []),
        ("3. Ramure : le gros coup, annulé si le joueur brise les 24 d'Armure",
         [e_("seigneur", pct=0.75, armor=24, pips=[qp.attack_pip(28)], notches=(0.5,))], []),
        ("Sous 50 % : plus de Griffes, et il frappe en se couvrant d'écorce",
         [e_("seigneur", pct=0.45, pips=[qp.attack_pip(8), ("shield", blue, "24")], phase="🌲")],
         [((960, 300), "🌲 La forêt s'éveille !", moss)]),
    ))


def barre():
    """Q14 : le dessin de la barre, sur le cas le plus charge de chaque boss."""
    global BAR
    boards = lambda: (
        ("seigneur", [e_("seigneur", hpmax=110, pct=0.45, armor=24, pips=[qp.attack_pip(10), ("shield", (64, 196, 255), "24")], phase="🌲",
                         statuses=[("🧪", "3", POISON), ("💔", "2", (255, 112, 112))])]),
        ("mere", [e_("araignee", hpmax=48, pips=[qp.attack_pip(6), ("science_r", POISON, "1")]), e_("mere", hpmax=120, pct=0.8, pips=[qp.attack_pip(6), ("trending_down_r", m4.WEAK_C, "1")], notches=(0.5,),
                                     statuses=[("🔥", "4", (255, 140, 60))]), e_("couvee5", hpmax=10, pips=[wait(2)], notches=(0.67, 0.34))]),
        ("roi", [e_("roi", hpmax=100, pct=0.85, pips=[qp.attack_pip(10), GEL + ("2",)], notches=(0.75, 0.5, 0.25))]),
    )
    out = Image.new("RGBA", (1960, 6 * 350 + 2 * 50 + 10), qp.BG)
    d, y = ImageDraw.Draw(out), 0
    for mode, title in (("ligne", "A. Tout sur une ligne : statuts à gauche, intention à droite"),
                        ("dessous", "B. Les statuts et l'intention sous la barre")):
        BAR = mode
        d.text((980, y + 25), title, font=t.f(26), fill=t.AMBER + (255,), anchor="mm")
        y += 50
        for _, board in boards():
            sc = Scene(board)
            sc.render()
            out.paste(sc.canvas.crop((0, 0, 1920, 340)), (20, y))
            y += 350
    out.convert("RGB").save(os.path.join(OUT, "barre.png"), optimize=True)
    BAR = "provisoire"


QUESTIONS = {"barre": barre, "seigneur_cycle": seigneur_cycle, "seigneur_coeur": seigneur_coeur, "roi_place": roi_place, "roi_fin": roi_fin, "roi_coeur": roi_coeur, "mere_seuil": mere_seuil, "mere_colere": mere_colere, "mere_festin": mere_festin, "mere_phase2": mere_phase2, "boss_centre": boss_centre, "mere_coeur": mere_coeur, "mere_cycle": mere_cycle, "couvee_fiche": couvee_fiche}
if __name__ == "__main__":
    for q in ASKED or QUESTIONS:
        QUESTIONS[q]()
