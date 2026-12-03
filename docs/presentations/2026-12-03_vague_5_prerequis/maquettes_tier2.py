"""Maquettes des prerequis de la vague 5 (le tier 2), en 1080p.

    python maquettes_tier2.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient, comme pour maquettes_tier1.py, <nom>.png (calque Creature) et <nom>_ombre.png
(calque Ombre) : les sprites du tier 1 copies de assets/data/enemies/<id>/sprite.png et sprite_shadow.png, et les
sept du tier 2 exportes de art_src/sprites/<famille>/tier_2/<nom>.aseprite par art_src/tools/export_jeu.py
(--calques Creature, puis --calques Ombre).

Tout le dessin vient de maquettes_tier1.py (l'arc, la pile d'un ennemi, les pastilles, la ligne des statuts, la
fiche, l'infobulle, les textes flottants, mesures lues dans le code). Les mesures ont ete revues dans le code de
main le 03/12/2026 (ornament_layout.dart, enemy_crest.dart, intent_texts.dart) : rien n'a bouge. Ce script ajoute
les ennemis du tier 2, la marque de leur tier, et ce qui n'existe pas encore dans le jeu : la pastille d'invocation,
celle de l'armure brisee, celle de la Faiblesse et du Vulnerable poses par un ennemi, plusieurs coups, le de d'une
intention tiree, le trait de la meute. Leurs icones et leurs couleurs sont des propositions. C'est une maquette,
pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SPRITES_ARG, OUT_ARG = sys.argv[1:3]
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-01_vague_4_questions_p"))
sys.argv = [sys.argv[0], SPRITES_ARG, OUT_ARG]

import maquettes_tier1 as t  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

W, H, REPO = t.W, t.H, t.REPO
t.CP.update(group_add=0xE2EC, remove_moderator=0xE51B, question_mark=0xF0555, whatshot=0xE6E3,
            trending_up=0xE67F, trending_down=0xE67D, my_location=0xE418)

QUICK = t.QUICK                    # 0xFFF39C12, moins de 6
ATTACK = (255, 118, 117)           # 0xFFFF7675, de 6 a 11
HEAVY = (231, 76, 60)              # 0xFFE74C3C, de 12 a 19
DEFEND = (68, 138, 255)            # 0xFF448AFF
BUFF = (224, 64, 251)              # 0xFFE040FB
POISON_C = (105, 240, 174)         # greenAccent
WEAK_C = (179, 136, 255)           # propose : deepPurpleAccent[100]
VULN_C = (255, 138, 128)           # propose : redAccent[100]
BREAK_C = (255, 110, 64)           # propose : deepOrangeAccent
GREEN, RED, DMG, SHIELD_TXT = t.GREEN, t.RED, t.DMG, t.SHIELD_TXT

MARKS = {n: Image.open(os.path.join(REPO, "assets", "data", "tier_marks", f"tier_{n}.png")).convert("RGBA").resize((24, 24), Image.NEAREST)
         for n in (1, 2)}

t.ENEMIES.update({
    "alpha": dict(sprite="rat_alpha", name="Rat alpha", hp=24, tier=2, pips=[("flash_on", ATTACK, "6")]),
    "squelette": dict(sprite="squelette", name="Squelette", hp=22, tier=2,
                      pips=[("flash_on", ATTACK, "8"), ("trending_down", WEAK_C, "1")]),
    "zombie": dict(sprite="zombie", name="Zombie enragé", hp=26, tier=2,
                   pips=[("bolt", QUICK, "5"), ("science_r", POISON_C, "2")]),
    "loup": dict(sprite="loup", name="Loup des ombres", hp=18, tier=2, pips=[("flash_on", ATTACK, "3×2")]),
    "voleur": dict(sprite="voleur", name="Voleur des cryptes", hp=20, tier=2, pips=[("remove_moderator", BREAK_C, "8")]),
    "golem": dict(sprite="golem", name="Golem d'argile", hp=30, tier=2, pips=[("shield", DEFEND, "+10")]),
    "harpie": dict(sprite="harpie", name="Harpie", hp=20, tier=2,
                   pips=[("flash_on", ATTACK, "6"), ("my_location", VULN_C, "1")]),
})

PACK = ("🐾", GREEN)
POISON = ("🧪", "2", RED)
WEAK = ("🥀", "1", RED)
VULN = ("🎯", "1", RED)


def might(v):
    return ("⚡", f"+{v}", GREEN)


class Scene(t.Scene):
    """La scene du tier 1, avec la marque du tier de chaque ennemi, ses traits et ses pastilles donnes par cas,
    a l'acte 7 : le tier 2 entre a l'acte 6."""

    def hud(self):
        c = self.canvas
        d = ImageDraw.Draw(c)
        t.outlined(d, (20, 22), "Acte 7 - Niveau : 5", t.f(22), t.AMBER + (255,), anchor="lm", stroke=3)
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
        left, top = e["fx"] - m["feetX"], e["fy"] - m["ground"]
        if e.get("inspect"):
            return
        c.alpha_composite(shadow, (left, top))
        c.alpha_composite(t.frost(body) if e.get("frozen") else body, (left, top))
        cx, cy = e["crown"]
        bar_top = cy - 86
        hp = e.get("hp", e["spec"]["hp"])
        t.health_bar(c, cx - 88, bar_top, 176, 26, hp / e["spec"]["hp"], t.ENEMY_FILL, f"{hp}/{e['spec']['hp']}", 18)
        c.alpha_composite(MARKS[e["spec"].get("tier", 1)], (cx - 12, bar_top - 24))
        intent = e.get("pips", e["spec"]["pips"])
        e["pip_boxes"] = t.pips(c, cx, bar_top - 28, intent, struck=e.get("frozen", False))
        e["intent"] = intent
        traits = [(g, v, GREEN) for g, v in e.get("traits", e["spec"].get("traits", []))]
        t.status_row(c, cx, cy - 38, traits + e.get("statuses", []))
        e["pile_top"] = (cx, cy - 147)
        e["body_center"] = (cx, (e["fy"] + cy) / 2)


def e_(kind, **kw):
    return dict(kind=kind, **kw)


def dice(canvas, box):
    """Un de, 18 px, pose au coin haut droit de la pastille : la marque d'une intention tiree."""
    d = ImageDraw.Draw(canvas)
    x, y = box[2] - 4, box[1] + 2
    d.ellipse([x - 12, y - 12, x + 12, y + 12], fill=(12, 10, 16, 240), outline=(255, 255, 255, 200), width=2)
    d.text((x, y), "🎲", font=t.emo(15), embedded_color=True, anchor="mm")


def pack_link(canvas, alpha, rats):
    """Le lien au sol : un trait ambre, fondu, des pieds de l'alpha a ceux de chaque rat."""
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for r in rats:
        x0, y0, x1, y1 = alpha["fx"], alpha["fy"] - 4, r["fx"], r["fy"] - 4
        cx_, cy_ = (x0 + x1) / 2, max(y0, y1) + 30
        pts = [((1 - u) ** 2 * x0 + 2 * (1 - u) * u * cx_ + u * u * x1, (1 - u) ** 2 * y0 + 2 * (1 - u) * u * cy_ + u * u * y1)
               for u in (k / 30 for k in range(31))]
        d.line(pts, fill=t.AMBER + (150,), width=9, joint="curve")
    glow = lay.filter(t.ImageFilter.GaussianBlur(5))
    canvas.alpha_composite(glow)
    lay2 = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay2).line(pts, fill=t.AMBER + (230,), width=3, joint="curve")
    canvas.alpha_composite(lay2)


def crop_around(sc, i, half=430, extra_top=40, bottom=None):
    e = sc.board[i]
    cx = e["crown"][0]
    top = min(b[1] for b in e["pip_boxes"]) - extra_top
    return (max(0, cx - half), max(0, top), min(W, cx + half), bottom or e["fy"] + 50)


# --- Q3d : plusieurs coups ---------------------------------------------------------------------------------------

def q3d():
    opts = {"a": lambda per, n: [("flash_on" if per * n >= 6 else "bolt", ATTACK if per * n >= 6 else QUICK, f"{per}×{n}")],
            "b": lambda per, n: [("bolt" if per < 6 else "flash_on", QUICK if per < 6 else ATTACK, str(per))] * n,
            "c": lambda per, n: [("flash_on" if per * n >= 6 else "bolt", ATTACK if per * n >= 6 else QUICK, str(per * n))]}
    for opt, fn in opts.items():
        sc = Scene([e_("squelette"), e_("loup", pips=fn(3, 2)), e_("zombie")])
        sc.render()
        t.save(sc.canvas, f"q3d_{opt}_reel", crop_around(sc, 1, 480))
        z = sc.board[1]
        b = z["pip_boxes"]
        t.save(sc.canvas, f"q3d_{opt}_reel_zoom", (min(x[0] for x in b) - 60, b[0][1] - 40, max(x[2] for x in b) + 60, b[0][3] + 70), zoom=2)
        board = [e_("rat", traits=[("🐾", "+1")]), e_("alpha", traits=[("🐾", "+2")], pips=[("flash_on", ATTACK, "8")]),
                 e_("rat", traits=[("🐾", "+1")]), e_("loup", pips=fn(5, 2), statuses=[might(2)]),
                 e_("golem"), e_("harpie")]
        for b_ in board:
            if b_["kind"] == "rat":
                b_["pips"] = [("bolt", QUICK, "4")]
        sc = Scene(board)
        sc.render()
        t.save(sc.canvas, f"q3d_{opt}_pire", (0, 0, W, 760))


# --- Q3e : l'annonce d'une intention tiree -----------------------------------------------------------------------

def q3e():
    sentence = "À son tour, Loup des ombres attaquera le héros 2 fois pour 3 dégâts."
    for opt in "abc":
        pipset = [("question_mark", (200, 200, 210), "")] if opt == "c" else [("flash_on", ATTACK, "3×2")]
        sc = Scene([e_("squelette"), e_("loup", pips=pipset), e_("zombie")])
        sc.render()
        z = sc.board[1]
        boxes = z["pip_boxes"]
        if opt == "b":
            dice(sc.canvas, boxes[0])
        if opt == "a":
            tb = t.tooltip(sc.canvas, boxes, "Attaque : 3×2", sentence, ATTACK)
        elif opt == "b":
            tb = t.tooltip(sc.canvas, boxes, "Attaque : 3×2 · tirée au hasard",
                           sentence + " Il tire son intention au hasard à chaque tour.", ATTACK)
        else:
            tb = t.tooltip(sc.canvas, boxes, "Intention inconnue",
                           "Loup des ombres fera l'une de ces deux attaques : Morsures, 2 fois 3 dégâts (2 chances sur 3), ou Croc, 9 dégâts (1 sur 3).",
                           (200, 200, 210))
        top = max(0, min(tb[1], boxes[0][1]) - 16)
        bottom = max(tb[3], boxes[0][3]) + 16
        t.save(sc.canvas, f"q3e_{opt}_reel", (z["crown"][0] - 480, top, z["crown"][0] + 480, z["fy"] + 50))
        t.save(sc.canvas, f"q3e_{opt}_zoom", (min(tb[0], boxes[0][0]) - 20, top, max(tb[2], boxes[0][2]) + 20, bottom), zoom=2)


# --- Q3f : l'invocation annoncee ----------------------------------------------------------------------------------

def q3f():
    summon = [("group_add", BUFF, "+1")]
    bite = [("flash_on", ATTACK, "6")]
    for opt, pipset in (("a", summon), ("b", bite)):
        sc = Scene([e_("squelette"), e_("alpha", pips=pipset, traits=[("🐾", "+0")]), e_("zombie")])
        sc.render()
        a = sc.board[1]
        if opt == "a":
            t.tooltip(sc.canvas, a["pip_boxes"], "Invocation : +1",
                      "À son tour, Rat alpha invoquera un Rat à ses côtés (il en a 0 sur 2).", BUFF)
        t.save(sc.canvas, f"q3f_{opt}_reel", (a["crown"][0] - 480, 120, a["crown"][0] + 480, a["fy"] + 50))
        bite1 = [("flash_on", ATTACK, "7")]
        board = [e_("rat", traits=[("🐾", "+1")], pips=[("bolt", QUICK, "4")]),
                 e_("alpha", pips=summon if opt == "a" else bite1, traits=[("🐾", "+1")]),
                 e_("voleur"), e_("golem"), e_("harpie")]
        sc = Scene(board)
        sc.render()
        t.save(sc.canvas, f"q3f_{opt}_pire", (0, 0, W, 760))
    # apres l'invocation : le rat neuf est a sa droite
    sc = Scene([e_("squelette"), e_("alpha", pips=[("flash_on", ATTACK, "7")], traits=[("🐾", "+1")]),
                e_("rat", traits=[("🐾", "+1")], pips=[("bolt", QUICK, "4")]), e_("zombie")])
    sc.render()
    t.save(sc.canvas, "q3f_apres", (sc.board[1]["crown"][0] - 560, 120, sc.board[1]["crown"][0] + 560, sc.board[1]["fy"] + 60))


# --- Q3k : la meute a l'ecran -------------------------------------------------------------------------------------

def alpha_sheet():
    return dict(title="RAT ALPHA", level="Niv. 7", hp=24, max=24, armor=0, might=2,
                pips=[("flash_on", ATTACK, "8")], intent_name="Attaque", sentence="Attaquera le héros pour 8 dégâts.",
                sections=[("TRAITS", GREEN, [("🐾 Meute +2", "+1 Puissance par rat invoqué vivant (2 sur 2). Ses rats gagnent +1 Puissance tant qu'il vit.")])])


def q3k():
    for case in ("reel", "pire"):
        for opt in "abc":
            if case == "reel":
                kinds = [("squelette", None), ("rat", 1), ("alpha", 2), ("rat", 1)]
                extra = {}
            else:
                kinds = [("zombie", None), ("rat", 1), ("alpha", 2), ("rat", 1), ("golem", None), ("harpie", None)]
                extra = {1: [POISON, VULN], 2: [WEAK, POISON], 3: [POISON]}
            board = []
            for i, (k, m) in enumerate(kinds):
                e = e_(k)
                sts = list(extra.get(i, []))
                if m is not None:
                    e["pips"] = [("bolt", QUICK, str(3 + m))] if k == "rat" else [("flash_on", ATTACK, str(6 + m))]
                    if opt == "b":
                        e["traits"] = []
                        sts = sts + [might(m)]
                    else:
                        e["traits"] = [("🐾", f"+{m}")]
                e["statuses"] = sts
                board.append(e)
            sc = Scene(board)
            if opt == "c":
                # le lien se dessine sous les creatures : on le pose sur le decor avant le rendu
                alpha = sc.board[2]
                pack_link(sc.canvas, alpha, [sc.board[1], sc.board[3]])
            sc.render()
            a = sc.board[2]
            if case == "reel":
                t.save(sc.canvas, f"q3k_{opt}_reel", (sc.board[0]["fx"] - 200, 100, sc.board[3]["fx"] + 200, sc.board[3]["fy"] + 40))
            else:
                t.save(sc.canvas, f"q3k_{opt}_pire", (0, 0, W, 760))
                cx, cy = a["crown"]
                if opt != "c":
                    t.save(sc.canvas, f"q3k_{opt}_pire_zoom", (sc.board[1]["crown"][0] - 120, cy - 200, sc.board[3]["crown"][0] + 120, cy + 10), zoom=2)
    # la fiche de l'alpha, option a
    sc = Scene([e_("squelette"), e_("rat", traits=[("🐾", "+1")], pips=[("bolt", QUICK, "4")]),
                e_("alpha", inspect=True, pips=[("flash_on", ATTACK, "8")]),
                e_("rat", traits=[("🐾", "+1")], pips=[("bolt", QUICK, "4")])])
    sc.render(inspect_sheet=alpha_sheet())
    t.save(sc.canvas, "q3k_fiche")
    box = sc.sheet_box
    z = Image.new("RGBA", (2 * (box[2] - box[0]) + 40, 2 * (box[3] - box[1]) + 40), (24, 27, 22, 255))
    t.sheet(z, 20, 20, alpha_sheet(), 2)
    t.save(z, "q3k_fiche_zoom")


# --- Q3c : le perce-armure ----------------------------------------------------------------------------------------

def q3c():
    cases = {
        "a": dict(pips=[("remove_moderator", ATTACK, "8")], hero=dict(hp=44, armor=8), floats=[("hero", "-8", DMG)]),
        "b": dict(pips=[("remove_moderator", BREAK_C, "8")], hero=dict(hp=52, armor=0), floats=[("hero_l", "🛡️ -8", SHIELD_TXT)]),
        "c": dict(pips=[("remove_moderator", BREAK_C, "8"), ("flash_on", ATTACK, "6")], hero=dict(hp=46, armor=0),
                  floats=[("hero_l", "🛡️ -8", SHIELD_TXT), ("hero", "-6", DMG)]),
        "avant": dict(pips=[("remove_moderator", BREAK_C, "8")], hero=dict(hp=52, armor=8), floats=[]),
    }
    for name, cfg in cases.items():
        sc = Scene([e_("squelette"), e_("voleur", pips=cfg["pips"]), e_("golem")], hero=dict(max=70, **cfg["hero"]))
        sc.render()
        y = sc.hero_crown - 100
        for where, text, col in cfg["floats"]:
            xy = (960 + 70, y) if where == "hero" else (960 - 80, y)
            t.floating(sc.canvas, xy, text, col)
        t.save(sc.canvas, f"q3c_{name}", (960 - 520, 30, 960 + 520, 1000))


if __name__ == "__main__":
    os.makedirs(OUT_ARG, exist_ok=True)
    q3c()
    q3d()
    q3e()
    q3f()
    q3k()
