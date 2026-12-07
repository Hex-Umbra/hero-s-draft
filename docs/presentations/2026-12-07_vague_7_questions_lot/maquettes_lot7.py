"""Maquettes des questions ouvertes du fichier de lot de la vague 7 (la difficulte, §2.4, Q2, Q3, Q7, Q8, Q9), en 1080p.

    python maquettes_lot7.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient <nom>.png et <nom>_ombre.png, copies de assets/data/enemies/<id>/sprite.png et
sprite_shadow.png (noms courts des maquettes des vagues 4 a 6 : rat, slime, slime_givre, squelette, zombie, loup,
golem, voleur... ; la Gargouille eveillee vient de sprite_eveil.png).

Reprend, copies et adaptes ici, images_selection.py et maquettes_champion.py de la video de la selection du
champion (2026-12-06_selection_champion_elite) : la scene de maquettes_tier3.py (vague 6, l'arc de B184, la pile d'un
ennemi), la marque retenue (B207, option c : la barre cerclee d'or, la couronne a sa gauche, l'aura doree au sol), et
le deroule de la selection, avec ses valeurs (Q8) : roulette a 0,8 s, neuf sauts de 0,14 a 0,50 s, echange a 3,6 s en
1,0 s, croissance a 4,6 s en 0,7 s, x1,15. Ce script generalise le deroule a un nombre quelconque d'ennemis : le
champion echange sa place avec celui du milieu (B4 du lot, le milieu de droite en nombre pair), et la roulette
finit sur lui.

Les valeurs ne sont plus celles de l'ancienne echelle (niveau, facteur d'acte) : ce sont celles du moteur de la
vague 7, calculees hors du depot sur le vrai registre des ennemis (assets/data/enemies/*/enemy.json) par la formule
de B205 (A10) et le partage de A11 : part = budget x prix x poids du tier (x2,5 pour le champion) / somme ; PV et
coups = arrondi(valeur du fichier x m), m = part / prix ; Poison x m ; Faiblesse et Gel + k (A19). Les valeurs
« a hauteur d'escorte » du champion sont celles d'un poids x1 : m / 2,5. C'est une maquette, pas le jeu.
"""
import os
import sys

REPO = r"C:/Users/Gpdac/Documents/GameDev and Godot/Roguelike Card Game/roguelike_card_game"
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-05_vague_6_questions_p"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier3 as m3  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter  # noqa: E402

t, qp, m2 = m3.t, m3.qp, m3.m2
W, H = t.W, t.H
GOLD, GOLD_DARK = (255, 196, 64), (122, 78, 16)
GROW = 1.15
HOPS = [0.14, 0.14, 0.15, 0.17, 0.20, 0.24, 0.30, 0.38, 0.50]
T_ROULETTE, T_SWAP, D_SWAP, T_GROW, D_GROW = 0.8, 3.6, 1.0, 4.6, 0.7
T_STOP = T_ROULETTE + sum(HOPS)
m3.STACK = 147 + 60   # de la place au-dessus de l'arc pour le champion grandi, comme la video

t.ENEMIES["slime"] = dict(sprite="slime", name="Slime", hp=18, tier=1, pips=[("bolt", t.QUICK, "4")])


def atk(v, hits=1):
    return qp.attack_pip(v, hits)


def weak(v):
    return ("trending_down_r", qp.WEAK_C, str(v))


def poison(v):
    return ("science_r", m2.POISON_C, str(v))


def gel(v):
    return ("ac_unit_r", t.LBLUE, str(v))


def armor(v):
    return ("shield", m2.DEFEND, f"+{v}")


# --- les cas, et leurs valeurs (moteur de la vague 7) ------------------------------------------------------------
# chaque ennemi : (sorte, PV, pastilles) ; le champion : en plus, ses PV et pastilles a hauteur d'escorte

def u(kind, hp, pips, esc=None):
    return dict(kind=kind, hp=hp, pips=pips, esc=esc)


CASES = {
    # le cas realiste : une elite de l'acte 6 (budget 472,5), trois ennemis du tier 2, le Loup champion a droite
    "trio": dict(label="Élite - Acte 6 - Niveau : 11", hero=dict(hp=120, max=120), champ=2, units=[
        u("squelette", 39, [atk(14), weak(1)]),
        u("zombie", 47, [atk(9), poison(4)]),
        u("loup", 81, [atk(13, 2)], esc=(32, [atk(5, 2)])),
    ]),
    # le pire cas : une elite de l'acte 8 (budget 637,5), cinq places, six ennemis dont deux Rats ; le Rat de gauche
    # est champion et traverse trois places jusqu'au milieu de droite. La Faiblesse du Squelette : 1 + k, k = 1.
    "cinq": dict(label="Élite - Acte 8 - Niveau : 15", hero=dict(hp=124, max=128), champ=0, units=[
        u("rat", 37, [atk(14)], esc=(15, [atk(6)])),
        u("rat", 15, [atk(6)]),
        u("squelette", 51, [atk(19), weak(2)]),
        u("zombie", 60, [atk(12), poison(5)]),
        u("loup", 42, [atk(7, 2)]),
        u("golem", 70, [armor(23)]),
    ]),
    # Q9 : une elite d'un seul ennemi, acte 2 (budget 91,5) : il prend tout le budget, champion ou non
    "seul": dict(label="Élite - Acte 2 - Niveau : 3", hero=dict(hp=100, max=100), champ=0, units=[
        u("givre", 63, [atk(10), gel(2)], esc=(63, [atk(10), gel(2)])),
    ]),
    # Q2 : une elite de l'acte 6, deux Rats (une place), un Squelette, un Loup ; le champion tire au sort
    "q2_rat": dict(label="Élite - Acte 6 - Niveau : 11", hero=dict(hp=120, max=120), champ=0, units=[
        u("rat", 50, [atk(19)], esc=(20, [atk(8)])),
        u("rat", 20, [atk(8)]),
        u("squelette", 69, [atk(25), weak(1)]),
        u("loup", 57, [atk(9, 2)]),
    ]),
    "q2_sq": dict(label="Élite - Acte 6 - Niveau : 11", hero=dict(hp=120, max=120), champ=2, units=[
        u("rat", 13, [atk(5)]),
        u("rat", 13, [atk(5)]),
        u("squelette", 109, [atk(40), weak(1)], esc=(44, [atk(16), weak(1)])),
        u("loup", 36, [atk(6, 2)]),
    ]),
    # Q2 d : la part du champion mesuree a l'escorte, C = 2,5 x B / (E + 2,5) = 214,77 ; le reste partage dans
    # l'escorte selon A11. Le Rat couronne : m 24,2
    "q2d_rat": dict(label="Élite - Acte 6 - Niveau : 11", hero=dict(hp=120, max=120), champ=0, units=[
        u("rat", 194, [atk(73)], esc=(12, [atk(5)])),
        u("rat", 12, [atk(5)]),
        u("squelette", 43, [atk(16), weak(1)]),
        u("loup", 35, [atk(6, 2)]),
    ]),
    # Q3 : le boss de l'acte 1 (budget 56) et de l'acte 6 (budget 630), un seul ennemi, tout le budget
    "q3_rat": dict(label="Boss - Acte 1 - Niveau : 3", hero=dict(hp=100, max=100), champ=None, units=[
        u("rat", 50, [atk(19)])]),
    "q3_slime": dict(label="Boss - Acte 1 - Niveau : 3", hero=dict(hp=100, max=100), champ=None, units=[
        u("slime", 40, [atk(9)])]),
    "q3_rat6": dict(label="Boss - Acte 6 - Niveau : 13", hero=dict(hp=120, max=120), champ=None, units=[
        u("rat", 568, [atk(213)])]),
    "q3_sq6": dict(label="Boss - Acte 6 - Niveau : 13", hero=dict(hp=120, max=120), champ=None, units=[
        u("squelette", 208, [atk(76), weak(1)])]),
}


# --- la marque du champion (option c) ------------------------------------------------------------------------------

class Scene(m3.Scene):
    def enemy(self, e):
        if e.get("mark"):
            aura(self.canvas, e)
        if e.get("hidden"):
            body_only(self.canvas, e)
        else:
            super().enemy(e)
        if e.get("mark"):
            crown_bar(self.canvas, e)


def body_only(canvas, e):
    """L'ennemi sans sa pile (Q7 b) : le sprite et son ombre, rien au-dessus."""
    m, k = e["m"], e.get("bump", 1.0)
    body, shadow = e["body"], e["shadow"]
    if k != 1.0:
        body = body.resize((round(body.width * k), round(body.height * k)), Image.NEAREST)
        shadow = shadow.resize(body.size, Image.NEAREST)
    left, top = round(e["fx"] - m["feetX"] * k), round(e["fy"] - m["ground"] * k)
    canvas.alpha_composite(shadow, (left, top))
    canvas.alpha_composite(body, (left, top))
    e["bar_top"] = e["crown"][1] - 86
    e["pip_boxes"] = [(e["fx"] - 40, e["bar_top"] - 61, e["fx"] + 40, e["bar_top"] - 28)]


def aura(canvas, e):
    m = e["m"]
    half = (m["left"] + m["right"]) * 0.5 * e.get("bump", 1.0) * 0.95
    half = max(half, 46)
    cx, cy = e["fx"], e["fy"]
    boost = 1 + 0.5 * e.get("pulse", 0.0)
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for k, alpha in ((1.25, 40), (1.0, 70), (0.75, 90)):
        rx, ry = half * k, half * k * 0.26
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=GOLD + (min(255, round(alpha * boost)),))
    d.ellipse([cx - half, cy - half * 0.26, cx + half, cy + half * 0.26], outline=GOLD + (220,), width=3)
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(2)))


def crown_bar(canvas, e):
    cx, top = e["crown"][0], e["bar_top"]
    d = ImageDraw.Draw(canvas)
    if not e.get("hidden"):
        d.rectangle([cx - 92, top - 4, cx + 91, top + 29], outline=GOLD_DARK + (255,), width=2)
        d.rectangle([cx - 90, top - 2, cx + 89, top + 27], outline=GOLD + (255,), width=2)
    size = round(26 * (1 + 0.4 * e.get("pulse", 0.0)))
    # sans barre (Q7 b), la couronne se pose au-dessus de la tete, la ou la barre serait
    xy = (cx, e["crown"][1] - 26) if e.get("hidden") else (cx - 110, top + 13)
    d.text(xy, "👑", font=t.emo(size), embedded_color=True, anchor="mm")


# --- le deroule de la selection ------------------------------------------------------------------------------------

def ease(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def hop_index(s):
    acc = T_ROULETTE
    for i, d in enumerate(HOPS):
        if s < acc + d:
            return i
        acc += d
    return len(HOPS) - 1


def final_order(n, champ):
    order = list(range(n))
    if champ is not None and n > 1:
        mid = n // 2
        order[champ], order[mid] = order[mid], order[champ]
    return order


def board_of(case, order, values):
    out = []
    for i in order:
        un = case["units"][i]
        hp, pips = values[i]
        out.append(m3.e_(un["kind"], hpmax=hp, hp=hp, pips=pips, idx=i))
    return out


def feet(case, order):
    n = len(case["units"])
    vals = {i: (un["hp"], un["pips"]) for i, un in enumerate(case["units"])}
    sc = Scene(board_of(case, order, vals), hero=case["hero"], label=case["label"])
    return {e["idx"]: (e["fx"], e["fy"]) for e in sc.board}, n


def render(case, s, mode="a", roulette=True, blink=False, tag=None):
    """La scene a l'instant s. mode : a (escorte pendant la roulette), b (tout cache jusqu'a la croissance),
    c (les vraies valeurs des l'ouverture). roulette False : la couronne se pose a 0,8 s (Q9 a). blink : la
    roulette sur un seul, la couronne qui s'allume un saut sur deux (Q9 b)."""
    units, champ = case["units"], case["champ"]
    n = len(units)
    start_order = list(range(n))
    end_order = final_order(n, champ)
    start, _ = feet(case, start_order)
    end, _ = feet(case, end_order)
    mark, pulse = None, 0.0
    if champ is not None and s >= T_ROULETTE:
        if roulette:
            i = hop_index(s)
            mark = (champ - (len(HOPS) - 1) + i) % n
            if blink and i % 2 == 1:
                mark = None
            if s >= T_STOP:
                mark, pulse = champ, max(0.0, 1 - (s - T_STOP) / 0.6)
        else:
            mark, pulse = champ, max(0.0, 1 - (s - T_ROULETTE) / 0.6)
    t_swap, t_grow = (T_SWAP, T_GROW) if roulette else (T_ROULETTE + 0.8, T_ROULETTE + 0.8)
    swap = ease((s - t_swap) / D_SWAP) if (champ is not None and s >= t_swap) else 0.0
    grow = ease((s - t_grow) / D_GROW) if (champ is not None and s >= t_grow) else 0.0
    values = {}
    for i, un in enumerate(units):
        hp, pips = un["hp"], un["pips"]
        if un["esc"] is not None and mode in "ab":
            ehp, epips = un["esc"]
            hp = round(ehp + (hp - ehp) * grow)
            if grow < 0.5:
                pips = epips
        values[i] = (hp, pips)
    order = end_order if swap >= 0.5 else start_order
    sc = Scene(board_of(case, order, values), hero=case["hero"], label=case["label"])
    hidden = mode == "b" and champ is not None and s < t_grow
    for e in sc.board:
        i = e["idx"]
        (x0, y0), (x1, y1) = start[i], end[i]
        e["fx"] = round(x0 + (x1 - x0) * swap)
        e["fy"] = round(y0 + (y1 - y0) * swap)
        k = 1 + (GROW - 1) * grow if i == champ else 1.0
        if k != 1.0:
            e["bump"] = k
        e["crown"] = (e["fx"], round(e["fy"] - e["m"]["height"] * k))
        if hidden:
            e["hidden"] = True
        if mark is not None and i == mark:
            e["mark"] = True
            e["pulse"] = round(pulse, 2)
    sc.render()
    if tag:
        d = ImageDraw.Draw(sc.canvas)
        t.outlined(d, (W // 2, 62), tag, t.f(24), (255, 236, 179, 255), anchor="mm", stroke=3)
    return sc


ARENA = (0, 40, W, 820)


def save(im, name, box=None, zoom=1, half=False):
    if box:
        im = im.crop(tuple(round(v) for v in box))
    if half:
        im = im.resize((im.width // 2, im.height // 2), Image.LANCZOS)
    if zoom != 1:
        im = im.resize((round(im.width * zoom), round(im.height * zoom)), Image.LANCZOS)
    im.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, im.size)


def champ_zoom(sc, idx, pad=250):
    e = next(x for x in sc.board if x["idx"] == idx)
    cx = e["crown"][0]
    top = min(b[1] for b in e["pip_boxes"]) - 24
    return (cx - pad, top, cx + pad, e["bar_top"] + 70)


# --- Q7 : ce qui se voit pendant la selection ------------------------------------------------------------------------

def q7():
    for case_name in ("trio", "cinq"):
        case = CASES[case_name]
        champ = case["champ"]
        for mode in "abc":
            sc = render(case, 2.0, mode)
            save(sc.canvas, f"q7_{case_name}_{mode}_roulette", ARENA)
            save(sc.canvas, f"q7_{case_name}_{mode}_roulette_zoom", champ_zoom(sc, champ), zoom=1.5)
        sc = render(case, 0.0, "c")
        save(sc.canvas, f"q7_{case_name}_c_ouverture", ARENA)
        sc = render(case, 6.0, "a")
        save(sc.canvas, f"q7_{case_name}_fin", ARENA)
        save(sc.canvas, f"q7_{case_name}_fin_zoom", champ_zoom(sc, champ), zoom=1.5)


# --- Q8 : la frise des instants ----------------------------------------------------------------------------------

def q8():
    case = CASES["trio"]
    for k, (s, tag) in enumerate(((0.0, "0 s · l'ouverture"), (1.5, "1,5 s · la roulette"),
                                   (3.1, "3,1 s · l'arrêt"), (4.1, "4,1 s · l'échange"),
                                   (5.0, "5,0 s · la croissance"), (5.6, "5,6 s · le combat"))):
        sc = render(case, s, "a", tag=tag)
        save(sc.canvas, f"q8_{k}", ARENA, half=True)


# --- Q9 : l'elite d'un seul ----------------------------------------------------------------------------------------

def q9():
    case = CASES["seul"]
    box = (960 - 330, 60, 960 + 330, 800)
    crops = []
    for s in (0.0, 0.9, 2.0):
        crops.append(render(case, s, "a", roulette=False).canvas.crop(box))
    save(qp.strip(crops, ["0 s · l'ouverture", "0,9 s · la couronne se pose", "2 s · il a grandi"]), "q9_a")
    crops = []
    acc = T_ROULETTE
    times = []
    for d in HOPS:
        times.append(acc + d / 2)
        acc += d
    for s in (0.0, times[0], times[1], times[6], T_STOP + 0.1, 6.0):
        crops.append(render(case, s, "a", blink=True).canvas.crop(box))
    heads = ["0 s", f"{times[0]:.2f} s · allumée".replace(".", ","), f"{times[1]:.2f} s · éteinte".replace(".", ","),
             f"{times[6]:.2f} s · allumée".replace(".", ","), "3,1 s · l'arrêt", "6 s · il a grandi"]
    save(qp.strip(crops[:3], heads[:3]), "q9_b_1")
    save(qp.strip(crops[3:], heads[3:]), "q9_b_2")


# --- Q2 et Q3 : les valeurs sur le plateau ----------------------------------------------------------------------

def q2_q3():
    for name in ("q2_rat", "q2_sq", "q2d_rat"):
        case = CASES[name]
        sc = render(case, 6.0, "a")
        save(sc.canvas, name, ARENA)
        save(sc.canvas, name + "_zoom", champ_zoom(sc, case["champ"], pad=520), zoom=1)
    for name in ("q3_rat", "q3_slime", "q3_rat6", "q3_sq6"):
        sc = render(CASES[name], 0.0, "c")
        save(sc.canvas, name, (960 - 520, 40, 960 + 520, 900))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    print("arret de la roulette a", round(T_STOP, 2), "s")
    q7()
    q8()
    q9()
    q2_q3()
