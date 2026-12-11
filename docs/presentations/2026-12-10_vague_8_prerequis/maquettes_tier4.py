"""Maquettes des prerequis 1 et 3 de la vague 8 (le tier 4), en 1080p.

    python maquettes_tier4.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient <nom>.png et <nom>_ombre.png : les vingt-trois ennemis du jeu copies de
assets/data/enemies/<id>/sprite.png et sprite_shadow.png (noms courts des maquettes des vagues 4 a 7), et les six du
tier 4 exportes de art_src/sprites/<famille>/tier_4/<nom>.aseprite par art_src/tools/export_jeu.py (--calques
Créature, puis --calques Ombre ; noms : feu, givre4, foudre, spectral, chaman, docteur).

La scene est celle de maquettes_tier3.py (vague 6 : l'arc de B184, le facteur de hauteur de la pile), reprise par
maquettes_lot7.py. Les valeurs sont celles que la page recommande, a l'acte 16, combat normal, sur les formules de la
vague 7 (valeurs_tier4.py). Ce qui n'existe pas encore dans le jeu est une proposition : la pastille du soin, la marque
de la cible, le fil, la pastille « +N ». Le heros (180 PV) et son niveau sont des exemples. C'est une maquette, pas le
jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-05_vague_6_questions_p"))
sys.path.insert(0, HERE)
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier3 as m3  # noqa: E402
import valeurs_tier4 as v4  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

t, qp, m2 = m3.t, m3.qp, m3.m2
W, H = t.W, t.H
ACT = 16
LABEL = "Acte 16 - Niveau : 31"
HERO = dict(hp=180, max=180)
M, MA, K = v4.node(ACT)
ARENA = (0, 40, W, 820)

PINK = (255, 64, 129)          # pinkAccent, le soin (effect_icons.json, "heal")
BUFF = (224, 64, 251)          # IntentKind.buff
VULN_C = (255, 110, 64)        # deepOrangeAccent, le Vulnerable
WEAK_C = (224, 64, 251)        # purpleAccent, la Faiblesse
COUNT_C = (189, 189, 189)      # proposition : la pastille « +N », grise
t.CP.update(trending_up=0xE8E5, gps_fixed_r=0xF7B6, trending_down_r=0xF0252, local_fire_r=0xF86B)
m2.MARKS[4] = Image.open(os.path.join(REPO, "assets", "data", "tier_marks", "tier_4.png")).convert("RGBA").resize((24, 24), Image.NEAREST)


def atk(base, hits=1):
    return qp.attack_pip(v4.atk(base, MA), hits)


def pierce(base):
    """Le coup qui ignore l'armure (B197) : l'icone propre, a la couleur du palier de son total."""
    _, color, value = atk(base)
    return ("pierce", color, value)


def pierce_icon(color):
    """L'icone de B197, reprise de maquettes_lot.py (vague 6) : un bouclier traverse par une fleche, 22 x 22."""
    shield = Image.new("L", (22, 22), 0)
    d = ImageDraw.Draw(shield)
    d.polygon([(5, 2), (16, 2), (16, 11), (11, 19), (10, 19), (5, 11)], fill=255)
    d.polygon([(7, 4), (14, 4), (14, 10), (11, 15), (10, 15), (7, 10)], fill=0)
    d.rectangle([4, 9, 17, 12], fill=0)
    arrow = Image.new("L", (22, 22), 0)
    a = ImageDraw.Draw(arrow)
    a.rectangle([2, 10, 16, 11], fill=255)
    a.polygon([(15, 6), (21, 10), (21, 11), (15, 15)], fill=255)
    for k in (0, 1):
        a.line([(k, 7), (k + 3, 10)], fill=255)
        a.line([(k, 14), (k + 3, 11)], fill=255)
    mask = Image.composite(Image.new("L", (22, 22), 255), shield, arrow)
    out = Image.new("RGBA", (22, 22), color + (0,))
    out.putalpha(mask)
    return out


_pip = t.pip


def pip(canvas, left, bottom, icon, color, value, struck=False, hover=None):
    if icon != "pierce":
        return _pip(canvas, left, bottom, icon, color, value, struck, hover)
    box = _pip(canvas, left, bottom, "shield", color, value, struck, hover)
    d = ImageDraw.Draw(canvas)
    d.rectangle([left + 10, bottom - 28, left + 35, bottom - 5], fill=(12, 10, 16, 255))
    canvas.alpha_composite(pierce_icon(color), (round(left + 11.5), round(bottom - 27.5)))
    return box


t.pip = pip


def hp(base):
    return v4.hp(base, M)


# --- les ennemis : le tier 4 a ses valeurs recommandees, les voisins du tier 3 a leurs donnees, a l'acte 16 ---------

t.ENEMIES.update({
    "feu": dict(sprite="feu", name="Élémentaire de feu", hp=56, tier=4,
                pips=[atk(12), ("fire_r", t.ORANGE_A, str(v4.damped(2, M)))]),
    "givre4": dict(sprite="givre4", name="Élémentaire de givre", hp=70, tier=4,
                   pips=[atk(10), ("ac_unit_r", t.LBLUE, str(5 + K[4]))]),
    "foudre": dict(sprite="foudre", name="Élémentaire de foudre", hp=48, tier=4,
                   pips=[atk(14), ("flash_on_r", t.AMBER_A, str(4 + K[4]))]),
    "spectral": dict(sprite="spectral", name="Chevalier spectral", hp=60, tier=4, pips=[pierce(12)]),
    "chaman": dict(sprite="chaman", name="Chaman orc", hp=42, tier=4, pips=[("favorite_r", PINK, f"+{hp(12)}")]),
    "docteur": dict(sprite="docteur", name="Docteur de la peste", hp=46, tier=4,
                    pips=[atk(10), ("gps_fixed_r", VULN_C, "1"), ("trending_down_r", WEAK_C, "1")]),
    "orc": dict(sprite="orc", name="Orc Furieux", hp=50, tier=3, pips=[atk(8)]),
    "ogre": dict(sprite="ogre", name="Ogre bourrin", hp=60, tier=3, pips=[atk(10)]),
    "sorciere": dict(sprite="sorciere", name="Sorcière des marais", hp=28, tier=3,
                     pips=[atk(6), ("science_r", m2.POISON_C, str(v4.damped(3, M)))]),
    "faucheuse": dict(sprite="faucheuse", name="Squelette faucheuse", hp=34, tier=3,
                      pips=[atk(10), ("trending_down_r", WEAK_C, "1")]),
    "chevalier": dict(sprite="chevalier", name="Chevalier déchu", hp=40, tier=3, pips=[atk(9)]),
})


def e_(kind, **kw):
    spec = t.ENEMIES[kind]
    kw.setdefault("hpmax", hp(spec["hp"]))
    return m3.e_(kind, **kw)


def scene(board, **kw):
    return m3.Scene(board, hero=kw.get("hero", HERO), label=kw.get("label", LABEL))


def save(im, name, box=None, zoom=1):
    if box:
        im = im.crop(tuple(round(v) for v in box))
    if zoom != 1:
        im = im.resize((round(im.width * zoom), round(im.height * zoom)), Image.LANCZOS)
    im.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, im.size)


def around(e, pad_x=230, up=40, down=120):
    cx = e["crown"][0]
    top = min(b[1] for b in e["pip_boxes"]) - up
    return (cx - pad_x, top, cx + pad_x, e["bar_top"] + down)


# --- les pieces proposees ------------------------------------------------------------------------------------------

def target_mark(canvas, e, icon, color):
    """Proposition (Q2 b) : la marque de la cible, un medaillon a droite de sa barre, a l'icone et a la couleur de la
    pastille du Chaman."""
    cx, top = e["crown"][0], e["bar_top"]
    x, y, r = cx + 88 + 20, top + 13, 15
    d = ImageDraw.Draw(canvas)
    d.ellipse([x - r - 2, y - r - 2, x + r + 2, y + r + 2], fill=t.INK + (255,))
    d.ellipse([x - r, y - r, x + r, y + r], fill=(12, 10, 16, 235), outline=color + (255,), width=3)
    d.text((x, y), chr(t.CP[icon]), font=ImageFont.truetype(t.ICONS.path, 20), fill=color + (255,), anchor="mm")
    return (x, y)


def thread(canvas, start, end, color, lift=110):
    """Proposition (Q2 c) : un fil en pointilles, en arc, de la pastille du Chaman a la marque de sa cible."""
    (x0, y0), (x1, y1) = start, end
    cx, cy = (x0 + x1) / 2, min(y0, y1) - lift
    pts = []
    for i in range(61):
        s = i / 60
        pts.append(((1 - s) ** 2 * x0 + 2 * (1 - s) * s * cx + s * s * x1,
                    (1 - s) ** 2 * y0 + 2 * (1 - s) * s * cy + s * s * y1))
    d = ImageDraw.Draw(canvas)
    for i in range(0, 60, 2):
        d.line([pts[i], pts[i + 1]], fill=t.INK + (255,), width=6)
        d.line([pts[i], pts[i + 1]], fill=color + (255,), width=3)
    x, y = pts[-1]
    d.ellipse([x - 5, y - 5, x + 5, y + 5], fill=color + (255,), outline=t.INK + (255,), width=2)


def count_pip(canvas, left, bottom, n):
    """Proposition (Q6) : la pastille « +N », sans icone, grise, de la hauteur des autres."""
    d = ImageDraw.Draw(canvas)
    text = f"+{n}"
    w = 20 + d.textlength(text, font=t.f(22))
    box = [left, bottom - 33, left + w, bottom]
    d.rounded_rectangle(box, 10, fill=(12, 10, 16, 235))
    d.rounded_rectangle([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], 9, outline=COUNT_C + (255,), width=2)
    t.outlined(d, ((box[0] + box[2]) / 2, bottom - 16.5), text, t.f(22), COUNT_C + (255,))
    return box, w


def pips_with_count(canvas, cx, bottom, entries, shown):
    """Les [shown] premieres pastilles, puis « +N » pour le reste (B6)."""
    head, rest = entries[:shown], len(entries) - shown
    d = ImageDraw.Draw(Image.new("L", (1, 1)))
    cw = 20 + d.textlength(f"+{rest}", font=t.f(22))
    widths = [t.pip_width(v) for _, _, v in head] + [cw]
    x = cx - (sum(widths) + 6 * (len(widths) - 1)) / 2
    boxes = []
    for (icon, col, v), w in zip(head, widths):
        boxes.append(t.pip(canvas, x, bottom, icon, col, v))
        x += w + 6
    box, _ = count_pip(canvas, x, bottom, rest)
    boxes.append(box)
    return boxes


class Scene6(m3.Scene):
    """La scene, ou les pastilles du Docteur se dessinent selon l'option de Q6."""

    def __init__(self, board, option, **kw):
        self.option = option
        super().__init__(board, hero=HERO, label=LABEL)

    def enemy(self, e):
        if e["kind"] != "docteur" or self.option == "c":
            return super().enemy(e)
        full = e.get("pips", e["spec"]["pips"])
        e["pips"] = full[:1]
        super().enemy(e)
        c = self.canvas
        cx, bar_top = e["crown"][0], e["bar_top"]
        # efface la pastille d'essai : on redessine la ligne entiere sous la garde de la pile
        pad = Image.open(os.path.join(REPO, "assets", "data", "locations", "forest", "combat.png")).convert("RGBA").resize((W, H), Image.NEAREST)
        x0 = min(b[0] for b in e["pip_boxes"]) - 2
        x1 = max(b[2] for b in e["pip_boxes"]) + 2
        y0 = min(b[1] for b in e["pip_boxes"]) - 2
        c.paste(pad.crop((round(x0), round(y0), round(x1), round(bar_top - 26))), (round(x0), round(y0)))
        e["pip_boxes"] = pips_with_count(c, cx, bar_top - 28, full, 2 if self.option == "a" else 1)
        e["pips"] = full


# --- Q1 : la liste ---------------------------------------------------------------------------------------------------

def q1():
    sc = Scene6([e_("feu"), e_("givre4"), e_("foudre"), e_("spectral"), e_("docteur")], "a")
    sc.render()
    save(sc.canvas, "q1_cinq", ARENA)
    sc = scene([e_("orc", pct=0.62), e_("chaman"), e_("spectral")])
    sc.render()
    save(sc.canvas, "q1_chaman", ARENA)


# --- Q2 : le soutien a l'ecran -----------------------------------------------------------------------------------------

def q2():
    heal = ("favorite_r", PINK, f"+{hp(12)}")
    for case, board, target in (
        ("reel", lambda: [e_("ogre", pct=0.45), e_("chaman", pips=[heal]), e_("spectral"), e_("sorciere")], 0),
        ("pire", lambda: [e_("chaman", pips=[heal]), e_("faucheuse"), e_("spectral"), e_("sorciere"),
                          e_("ogre", pct=0.3)], 4),
    ):
        for opt in "abc":
            sc = scene(board())
            sc.render()
            ch = next(e for e in sc.board if e["kind"] == "chaman")
            tg = sc.board[target]
            if opt in "bc":
                mark = target_mark(sc.canvas, tg, "favorite_r", PINK)
                if opt == "c":
                    b = ch["pip_boxes"][0]
                    start = (b[0] - 4, (b[1] + b[3]) / 2) if mark[0] < b[0] else (b[2] + 4, (b[1] + b[3]) / 2)
                    thread(sc.canvas, start, (mark[0], mark[1] - 16), PINK, lift=30)
                    target_mark(sc.canvas, tg, "favorite_r", PINK)
            if opt == "a" and case == "reel":
                t.tooltip(sc.canvas, ch["pip_boxes"], f"Soin : +{hp(12)}",
                          f"Soignera l'Ogre bourrin de {hp(12)} PV.", PINK)
            save(sc.canvas, f"q2_{opt}_{case}", ARENA)
            if case == "reel":
                x0 = min(tg["crown"][0], ch["crown"][0]) - 220
                x1 = max(tg["crown"][0], ch["crown"][0]) + 220
                y0 = min(b[1] for b in ch["pip_boxes"] + tg["pip_boxes"]) - (150 if opt != "b" else 60)
                save(sc.canvas, f"q2_{opt}_zoom", (x0, max(0, y0), x1, max(tg["bar_top"], ch["bar_top"]) + 80))
    # la Puissance : la marque prend l'icone et la couleur du renfort
    buff = ("trending_up", BUFF, "+19")
    sc = scene([e_("ogre"), e_("chaman", pips=[buff]), e_("spectral"), e_("sorciere")])
    sc.render()
    target_mark(sc.canvas, sc.board[0], "trending_up", BUFF)
    ch, tg = sc.board[1], sc.board[0]
    save(sc.canvas, "q2_b_puissance_zoom", (tg["crown"][0] - 220, min(b[1] for b in ch["pip_boxes"]) - 60,
                                           ch["crown"][0] + 220, ch["bar_top"] + 80))
    # la fiche du Chaman, sa regle sous la phrase
    info = dict(title="CHAMAN ORC", level="", hp=hp(42), max=hp(42), armor=0, might=0,
                pips=[heal], intent_name="Soin", sentence=f"Soignera l'Ogre bourrin de {hp(12)} PV.",
                rule=(f"Soigne l'allié le plus blessé, s'il a perdu au moins un quart de ses PV ; sinon, "
                      f"Puissance +19 à l'allié qui frappe le plus fort ; seul, Coup de bâton {v4.atk(9, MA)}."),
                lang="fr")
    save(m3.panel([info], ["La fiche du Chaman"]), "q2_fiche")


# --- Q6 : le « +1 » -------------------------------------------------------------------------------------------------

def q6():
    for case, board in (("reel", lambda: [e_("spectral"), e_("docteur"), e_("foudre")]),
                        ("pire", lambda: [e_("givre4"), e_("foudre"), e_("docteur"), e_("ogre"), e_("orc")])):
        for opt in "abc":
            sc = Scene6(board(), opt)
            sc.render()
            doc = next(e for e in sc.board if e["kind"] == "docteur")
            save(sc.canvas, f"q6_{opt}_{case}", ARENA)
            save(sc.canvas, f"q6_{opt}_{case}_zoom", around(doc, pad_x=300 if case == "pire" else 260), zoom=1)


# --- Q7 : les ancres des effets animes -------------------------------------------------------------------------------

ANCHORS = {
    "feu": [("tête", 102, 62), ("épaule", 44, 103), ("épaule", 162, 103), ("poing", 30, 231), ("poing", 173, 231),
            ("tourbillon", 102, 337)],
    "givre4": [("tête", 130, 82), ("épaule", 64, 99), ("épaule", 196, 99), ("poing", 42, 231), ("poing", 216, 231),
               ("pieds", 130, 334)],
    "foudre": [("tête", 116, 51), ("épaule", 82, 88), ("épaule", 146, 88), ("main", 43, 147), ("main", 185, 147),
               ("anneau", 115, 128), ("impact", 114, 320)],
    "spectral": [("flamme du col", 96, 16)],
    "chaman": [("lueur du soutien", 202, 111)],
    "docteur": [("bec", 91, 77), ("encensoir", 137, 251)],
}
TITLES = {"feu": "Élémentaire de feu", "givre4": "Élémentaire de givre", "foudre": "Élémentaire de foudre",
          "spectral": "Chevalier spectral", "chaman": "Chaman orc", "docteur": "Docteur de la peste"}


def q7():
    names = list(ANCHORS)
    sprites = {n: t.sprite(n)[0] for n in names}
    gap, top, head = 40, 70, 40
    width = sum(s.width for s in sprites.values()) + gap * (len(names) + 1)
    height = max(s.height for s in sprites.values()) + top + head + 30
    out = Image.new("RGBA", (width, height), qp.BG)
    d = ImageDraw.Draw(out)
    x = gap
    for n in names:
        s = sprites[n]
        y = top + head + (346 - s.height)
        out.alpha_composite(s, (x, y))
        d.text((x + s.width / 2, top), TITLES[n], font=t.f(20), fill=t.AMBER + (255,), anchor="mm")
        for _, ax, ay in ANCHORS[n]:
            if n == "foudre" and (ax, ay) == (115, 128):
                d.ellipse([x + ax - 51, y + ay - 51, x + ax + 51, y + ay + 51], outline=(255, 215, 64, 255), width=2)
            d.ellipse([x + ax - 7, y + ay - 7, x + ax + 7, y + ay + 7], fill=(0, 229, 255, 255), outline=t.INK + (255,), width=2)
        x += s.width + gap
    save(out, "q7_ancres")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    q1()
    q2()
    q6()
    q7()
