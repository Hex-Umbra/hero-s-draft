"""Maquettes des prerequis de la vague 9 (le tier 5), en 1080p.

    python maquettes_tier5.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> est celui de maquettes_tier4.py (vague 8), ou les six du tier 4 viennent maintenant de
assets/data/enemies/<id>/, plus les sept sprites du tier 5 exportes de art_src/sprites/<famille>/tier_5/*.aseprite par
art_src/tools/export_jeu.py (--calques Créature, puis --calques Ombre ; noms : liche, bourreau, cavalier, golem5,
demon1 a genoux, demon2 debout, demon3 dechaine).

La scene, la pile d'un ennemi, les pastilles et la fiche sont celles des vagues 6 a 8. Les valeurs sont celles que la
page recommande, a l'acte 21, combat normal (valeurs_tier5.py). Ce qui n'existe pas encore dans le jeu est une
proposition : la pastille et la languette de la marque, son medaillon, la pastille de l'elan, les icones et les cris des
phases du Demon, le soin de soi. Le heros (220 PV) et son niveau sont des exemples. C'est une maquette, pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.path.insert(0, HERE)
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier4 as m4  # noqa: E402
import valeurs_tier5 as v5  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

t, qp, m2, m3, v4 = m4.t, m4.qp, m4.m2, m4.m3, m4.v4
W, H = t.W, t.H
ACT, LABEL = 21, "Acte 21 - Niveau : 41"
HERO = dict(hp=196, max=220, armor=90)
# le module de la vague 8 calcule a l'acte 16 : on le passe a l'acte 21
m4.ACT, m4.LABEL, m4.HERO = ACT, LABEL, HERO
m4.M, m4.MA, m4.K = v4.node(ACT)
M, MA = m4.M, m4.MA
ARENA = m4.ARENA
m2.MARKS[5] = Image.open(os.path.join(REPO, "assets", "data", "tier_marks", "tier_5.png")).convert("RGBA").resize((24, 24), Image.NEAREST)
t.CP.update(hourglass=0xF800, curse=0xF07EC, gavel_r=0xF7AD)

ARMOR_C = m3.DEFEND
PINK = m4.PINK
MARK_C = (255, 82, 82)          # proposition : la marque, rouge vif
WIND_C = (255, 191, 64)         # proposition : l'elan, ambre (le coup n'est pas encore pour ce tour)
CHAIN_C = (255, 110, 64)
atk, pierce, hp = m4.atk, m4.pierce, m4.hp
BURN, FREEZE, SHOCK = str(v4.damped(2, M)), "6", "5"
MARK, BLOW = str(v4.atk(18, MA)), str(v4.atk(30, MA))
P_MARK = ("curse", MARK_C, MARK)
P_WIND = ("hourglass", WIND_C, BLOW)
P_ARMOR = ("shield", ARMOR_C, f"+{hp(16)}")

# les voisins, a leurs valeurs de l'acte 21 (m4 les a calcules a l'acte 16)
K4 = 1
t.ENEMIES["feu"]["pips"] = [atk(12), ("fire_r", t.ORANGE_A, BURN)]
t.ENEMIES["givre4"]["pips"] = [atk(10), ("ac_unit_r", t.LBLUE, "6")]
t.ENEMIES["spectral"]["pips"] = [pierce(12)]
t.ENEMIES["docteur"]["pips"] = [atk(13)]
t.ENEMIES["chaman"]["pips"] = [("favorite_r", PINK, f"+{hp(12)}")]
t.ENEMIES["ogre"]["pips"] = [atk(10)]
t.ENEMIES["orc"]["pips"] = [atk(8)]
t.ENEMIES["chevalier"]["pips"] = [atk(9)]
t.ENEMIES.update({
    "liche": dict(sprite="liche", name="Liche mineure", hp=62, tier=5, pips=[atk(22)]),
    "bourreau": dict(sprite="bourreau", name="Bourreau", hp=100, tier=5, pips=[P_WIND]),
    "cavalier": dict(sprite="cavalier", name="Cavalier de la mort", hp=60, tier=5, pips=[P_MARK], traits=[("💨", "15 %")]),
    "golem5": dict(sprite="golem5", name="Golem runique", hp=66, tier=5, pips=[atk(14), ("ac_unit_r", t.LBLUE, FREEZE)]),
    "demon1": dict(sprite="demon1", name="Démon enchaîné", hp=72, tier=5, pips=[atk(10)]),
    "demon2": dict(sprite="demon2", name="Démon enchaîné", hp=72, tier=5, pips=[atk(15)]),
    "demon3": dict(sprite="demon3", name="Démon enchaîné", hp=72, tier=5, pips=[atk(11, 2)]),
})


def e_(kind, **kw):
    kw.setdefault("hpmax", hp(t.ENEMIES[kind]["hp"]))
    return m3.e_(kind, **kw)


class Scene(m3.Scene):
    """La scene de la vague 6, avec plusieurs encoches de seuil sur une barre."""

    def __init__(self, board, hero=None):
        super().__init__(board, hero=dict(HERO, **(hero or {})), label=LABEL)

    def enemy(self, e):
        super().enemy(e)
        for frac in e.get("notches", ()):
            m3.notch(self.canvas, e["crown"][0] - 88, e["bar_top"], 176, 26, frac)


save = m4.save
plain_sheet = qp.sheet


def sheet(canvas, x, y, info, s=1):
    """La fiche des vagues precedentes, sa barre a la mesure des PV restants et ses encoches (plusieurs seuils)."""
    box = plain_sheet(canvas, x, y, info, s)
    bx, by, w, h = x + 15 * s, y + 44 * s, 280 * s, 20 * s
    cut = round(w * info["hp"] / info["max"])
    if cut < w:
        bar = Image.new("RGBA", (w, h), (12, 12, 18, 255))
        bar.paste(t.dc.gradient((w, h), [(139, 0, 0, 255), (231, 76, 60, 255), (255, 118, 117, 255)]).crop((0, 0, cut, h)), (0, 0))
        t.dc.rounded(canvas, bar, bx, by, 6 * s)
    for frac in info.get("notches", ()):
        m3.notch(canvas, bx, by, w, h, frac)
    d = ImageDraw.Draw(canvas)
    for o, col in ((s, (0, 0, 0, 255)), (0, (255, 255, 255, 255))):
        d.text((bx + w / 2 + o, by + 10 * s + o), f"{info['hp']}/{info['max']}", font=t.f(round(12 * s)), fill=col, anchor="mm")
    return box


qp.sheet = sheet


def zoom_enemy(sc, i, pad_x=170, up=14, down=None):
    e = sc.board[i]
    cx = e["crown"][0]
    top = min(b[1] for b in e["pip_boxes"]) - up
    return sc.canvas.crop((round(cx - pad_x), round(top), round(cx + pad_x), round(down or e["fy"] + 20)))


def cycle(name, kind, steps, neighbours=("spectral", "docteur"), pad_x=170, **kw):
    """Un ennemi a chaque pas de son cycle : une vignette par pas, du meme cadre."""
    frames, heads = [], []
    for head, over in steps:
        sc = Scene([e_(neighbours[0]), e_(over.pop("kind", kind), **dict(kw, **over)), e_(neighbours[1])])
        sc.render()
        frames.append((sc, head))
    top = min(min(b[1] for b in sc.board[1]["pip_boxes"]) for sc, _ in frames) - 24
    bottom = max(sc.board[1]["fy"] for sc, _ in frames) + 20
    crops = []
    for sc, head in frames:
        cx = sc.board[1]["crown"][0]
        crops.append(sc.canvas.crop((round(cx - pad_x), round(top), round(cx + pad_x), round(bottom))))
        heads.append(head)
    save(qp.strip(crops, heads), name)


# --- Q1 : le plateau -------------------------------------------------------------------------------------------------

def q1():
    sc = Scene([e_("golem5"), e_("cavalier"), e_("bourreau"), e_("liche"), e_("demon1", notches=(0.67, 0.34))])
    sc.render()
    save(sc.canvas, "q1_cinq", ARENA)
    print("facteur de l'arc, les cinq :", round(sc.k, 3))
    sc = Scene([e_("ogre"), e_("feu"), e_("bourreau"), e_("spectral"), e_("docteur")])
    sc.render()
    save(sc.canvas, "q1_type", ARENA)
    print("facteur de l'arc, un combat type :", round(sc.k, 3))


# --- Q2 : le Golem et sa Meditation ------------------------------------------------------------------------------------

def q2():
    cycle("q2_golem", "golem5", [
        ("1. Feu", dict(pips=[atk(14), ("fire_r", t.ORANGE_A, BURN)])),
        ("2. Gel", dict(pips=[atk(14), ("ac_unit_r", t.LBLUE, FREEZE)])),
        ("3. Foudre", dict(pips=[atk(14), ("flash_on_r", t.AMBER_A, SHOCK)])),
        ("4. Méditation", dict(pips=[P_ARMOR]))])


# --- Q3 : la marque ------------------------------------------------------------------------------------------------------

def medal(canvas, sc, n, last):
    """Proposition : le medaillon du compte a rebours, a droite de la barre du heros, comme la marque d'un soutien
    (B240) a droite de celle d'un ennemi."""
    x, y, r = 960 + 110 + 24, sc.hero_crown - 28, 18
    col = MARK_C if last else WIND_C
    d = ImageDraw.Draw(canvas)
    d.ellipse([x - r - 2, y - r - 2, x + r + 2, y + r + 2], fill=t.INK + (255,))
    d.ellipse([x - r, y - r, x + r, y + r], fill=(60, 8, 12, 245) if last else (12, 10, 16, 235), outline=col + (255,), width=3)
    t.outlined(d, (x, y), str(n), t.f(20), col + (255,))


def mark_frame(opt, n, floats=(), hero=None, pips=None, gone=False):
    value = MARK if opt != "c" else f"{n} t."
    tabs = [] if gone else [("💀", value, t.RED)]
    sc = Scene([e_("spectral"), e_("cavalier", pips=pips or [atk(15)]), e_("docteur")], hero=dict(hero or {}, malus=tabs))
    sc.render()
    if opt == "b" and not gone:
        medal(sc.canvas, sc, n, n == 1)
    for dx, dy, text, col, size in floats:
        x, y = sc.hero_center
        t.floating(sc.canvas, (x + dx, y + dy), text, col, size)
    return sc


def hero_crop(sc, k=1):
    x, y = 960, sc.hero_crown
    return sc.canvas.crop((x - 190, round(y - 90), x + 190, round(y + 190)))


def q3():
    for opt in "abc":
        frames = [hero_crop(mark_frame(opt, 2)), hero_crop(mark_frame(opt, 1))]
        save(qp.strip(frames, ["Encore deux tours", "Dernier tour"]), f"q3_{opt}")
    # le deroule, sous la recommandation
    left = int(MARK) - 260
    seq = [
        (mark_frame("b", 2, pips=[P_MARK], gone=True), "1. Il annonce la marque"),
        (mark_frame("b", 2), "2. Posée : deux tours"),
        (mark_frame("b", 1, pips=[P_MARK], hero=dict(armor=260)), "3. Dernier tour : 260 d'Armure"),
        (mark_frame("b", 1, pips=[P_MARK], hero=dict(armor=0, hp=196 - left), gone=True,
                    floats=[(-70, -10, "🛡️ -260", t.SHIELD_TXT, 26), (40, -50, f"💀 -{left}", t.DMG, 30)]), "4. Fin du tour : elle frappe"),
    ]
    crops = [sc.canvas.crop((700, 60, 1220, 960)) for sc, _ in seq]
    save(qp.strip(crops, [h for _, h in seq]), "q3_deroule")
    # l'infobulle de la pastille
    sc = Scene([e_("spectral"), e_("cavalier"), e_("docteur")])
    sc.render()
    e = sc.board[1]
    t.tooltip(sc.canvas, e["pip_boxes"], f"Marque : {MARK}",
              f"Marquera le héros : {MARK} dégâts à la fin de son deuxième tour.", MARK_C)
    cx = e["crown"][0]
    save(sc.canvas, "q3_infobulle", (cx - 260, max(0, min(b[1] for b in e["pip_boxes"]) - 100), cx + 260, e["bar_top"] + 150))


# --- Q4 : le Bourreau -----------------------------------------------------------------------------------------------------

def q4():
    blow = atk(30)
    cycle("q4_a", "bourreau", [("Tour 1 : il lève la hache", dict(pips=[P_WIND])), ("Tour 2 : elle s'abat", dict(pips=[blow]))], pad_x=200)
    cycle("q4_b", "bourreau", [("Tour 1 : il frappe", dict(pips=[atk(10)])), ("Tour 2 : elle s'abat", dict(pips=[blow]))], pad_x=200)
    cycle("q4_c", "bourreau", [("Tour 1 : il se couvre", dict(pips=[P_ARMOR])), ("Tour 2 : elle s'abat", dict(pips=[blow]))], pad_x=200)
    sc = Scene([e_("spectral"), e_("bourreau"), e_("docteur")])
    sc.render()
    e = sc.board[1]
    x1 = max(b[2] for b in e["pip_boxes"])
    t.tooltip(sc.canvas, e["pip_boxes"], f"Hache levée : {BLOW}",
              f"Lève sa hache : il frappera pour {BLOW} dégâts au tour d'après.", WIND_C)
    save(sc.canvas, "q4_infobulle", (x1 - 260, 40, x1 + 240, e["bar_top"] + 130))


# --- Q5 : la Liche ----------------------------------------------------------------------------------------------------------

def q5():
    steps = lambda first: [first, ("2. Trait funèbre", dict(pips=[atk(22)])),  # noqa: E731
                           ("3. Elle se soigne", dict(pips=[("favorite_r", PINK, f"+{hp(12)}")], pct=0.55)),
                           ("4. Lance d'âme", dict(pips=[pierce(16)], pct=0.74))]
    cycle("q5_a", "liche", steps(("1. Armure", dict(pips=[P_ARMOR]))))


# --- Q6 : le Demon ------------------------------------------------------------------------------------------------------------

def q6():
    cycle("q6_phases", "demon1", [
        ("À genoux : 100 %", dict(notches=(0.67, 0.34))),
        ("Debout : sous 67 %", dict(kind="demon2", pct=0.6, notches=(0.34,), statuses=[("⛓️", "", CHAIN_C)])),
        ("Déchaîné : sous 34 %", dict(kind="demon3", pct=0.3, statuses=[("💥", "", CHAIN_C)]))], pad_x=190)
    sc = Scene([e_("ogre"), e_("demon3", pct=0.3, statuses=[("💥", "", CHAIN_C)]), e_("liche"), e_("feu")])
    sc.render()
    t.floating(sc.canvas, (sc.board[1]["body_center"][0], sc.board[1]["body_center"][1] - 60), "💥 Déchaîné !", CHAIN_C, 30)
    save(sc.canvas, "q6_arc", ARENA)
    mx = hp(72)
    g1, g2, g3 = v4.atk(15, MA), v4.atk(11, MA), v4.atk(24, MA)

    def info(pct, pips, name, sentence, rule, notches=()):
        return dict(title="DÉMON ENCHAÎNÉ", level="", hp=round(mx * pct), max=mx, armor=0, might=0, pips=pips,
                    intent_name=name, sentence=sentence, rule=rule, notches=notches, lang="fr")

    save(m3.panel([
        info(1, [atk(10)], "Coup de chaîne", f"Attaquera le héros pour {v4.atk(10, MA)} dégâts.",
             f"Sous 67 % de ses PV, il se relève : Coup de cornes {g1}, à chaque tour.", (0.67, 0.34)),
        info(0.6, [atk(15)], "Coup de cornes", f"Attaquera le héros pour {g1} dégâts.",
             f"Sous 34 % de ses PV, il se déchaîne : Griffes {g2}×2, puis Ruée {g3}.", (0.34,)),
        info(0.3, [atk(11, 2)], "Griffes", f"Attaquera le héros 2 fois, pour {g2} dégâts par coup.",
             f"💥 Déchaîné : Griffes {g2}×2, puis Ruée {g3}."),
    ], ["À genoux", "Debout", "Déchaîné"]), "q6_fiches")


# --- Q8 : les paumes du Golem -----------------------------------------------------------------------------------------------

def q8():
    sc = Scene([e_("feu"), e_("golem5"), e_("cavalier")])
    sc.render()
    e = sc.board[1]
    crop = sc.canvas.crop((e["crown"][0] - 230, round(min(b[1] for b in e["pip_boxes"]) - 20), e["crown"][0] + 230, round(e["fy"] + 24)))
    save(crop.resize((crop.width * 2, crop.height * 2), Image.NEAREST), "q8_golem")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for q in (q1, q2, q3, q4, q5, q6, q8):
        q()
