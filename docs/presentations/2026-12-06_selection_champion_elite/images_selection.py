"""Les images de la video de la selection du champion d'elite (cadrage de la vague 7), en 1080p, 30 images par seconde.

    python images_selection.py <dossier_des_sprites> <dossier_des_images>

Reprend la scene de maquettes_tier3.py (vague 6) et les deux marques du champion retenues le 06/12 : la barre cerclee
d'or avec sa couronne, et l'aura doree au sol. Le deroule est celui que le proprietaire a decrit : le combat
commence sans elite ; la couronne et l'aura passent d'un ennemi a l'autre, ralentissent et s'arretent sur un seul ;
le champion rejoint le milieu de l'arene et grandit un peu. Le renfort (x2,5 PV, x1,5 degats) et le x1,15 de taille
sont des valeurs d'exemple. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

REPO = r"C:/Users/Gpdac/Documents/GameDev and Godot/Roguelike Card Game/roguelike_card_game"
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-05_vague_6_questions_p"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_tier3 as m3  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter  # noqa: E402

t, qp = m3.t, m3.qp
W, H, FPS = t.W, t.H, 30
GOLD, GOLD_DARK = (255, 196, 64), (122, 78, 16)
HP_K, DMG_K, GROW = 2.5, 1.5, 1.15
LABEL = f"Élite - Acte {m3.ACT} - Niveau : {m3.LVL}"
KINDS = ["chevalier", "sorciere", "ogre"]       # l'ordre de l'arc au debut
CHAMP = 2                                         # l'Ogre, a droite
HOPS = [0.14, 0.14, 0.15, 0.17, 0.20, 0.24, 0.30, 0.38, 0.50]
T_ROULETTE, T_SWAP, T_GROW, T_END = 0.8, 3.6, 4.6, 8.0
T_STOP = T_ROULETTE + sum(HOPS)
m3.STACK = 147 + 60   # de la place au-dessus de l'arc pour le champion grandi : toute la scene est un peu reduite


def ease(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def slots():
    """Les pieds des trois places, calcules par l'arc de la vague 6 sur l'ordre de debut et sur l'ordre final."""
    a = m3.Scene([m3.e_(k) for k in KINDS], label=LABEL)
    final = [KINDS[0], KINDS[2], KINDS[1]]
    b = m3.Scene([m3.e_(k) for k in final], label=LABEL)
    start = {k: (e["fx"], e["fy"]) for k, e in zip(KINDS, a.board)}
    end = {k: (e["fx"], e["fy"]) for k, e in zip(final, b.board)}
    return start, end


START, END = slots()
OGRE_HP = qp.hp_of(60, m3.ACT, m3.LVL)
OGRE_MIGHT = qp.might_of(10, m3.ACT, m3.LVL)
CHAMP_HP = round(OGRE_HP * HP_K)
CHAMP_HIT = qp.eff(10, 10, round(OGRE_MIGHT * DMG_K))
BASE_HIT = qp.eff(10, 10, OGRE_MIGHT)


def state(s):
    """L'etat de la scene a l'instant s : ou est la marque, ou sont les ennemis, la taille et les PV du champion."""
    mark, pulse, caption = None, 0.0, "Le combat d'élite commence : aucun champion encore"
    if s >= T_ROULETTE:
        caption = "La sélection : la couronne et l'aura passent d'un ennemi à l'autre"
        acc, i = T_ROULETTE, 0
        for i, d in enumerate(HOPS):
            if s < acc + d:
                break
            acc += d
        else:
            i = len(HOPS) - 1
        mark = i % 3
    if s >= T_STOP:
        mark = CHAMP
        pulse = max(0.0, 1 - (s - T_STOP) / 0.6)
        caption = "Elle s'arrête : l'Ogre bourrin est le champion"
    swap = ease((s - T_SWAP) / 1.0) if s >= T_SWAP else 0.0
    if s >= T_SWAP:
        caption = "Le champion rejoint le milieu de l'arène"
    grow = ease((s - T_GROW) / 0.7) if s >= T_GROW else 0.0
    if s >= T_GROW:
        caption = "Il grandit un peu et prend son renfort"
    if s >= T_GROW + 1.2:
        caption = "Le combat commence"
    return dict(mark=mark, pulse=round(pulse, 2), swap=round(swap, 3), grow=round(grow, 3), caption=caption)


class Scene(m3.Scene):
    def enemy(self, e):
        if e.get("mark"):
            aura(self.canvas, e)
        super().enemy(e)
        if e.get("mark"):
            crown_bar(self.canvas, e)


def aura(canvas, e):
    m = e["m"]
    half = (m["left"] + m["right"]) * 0.5 * e.get("bump", 1.0) * 0.95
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
    d.rectangle([cx - 92, top - 4, cx + 91, top + 29], outline=GOLD_DARK + (255,), width=2)
    d.rectangle([cx - 90, top - 2, cx + 89, top + 27], outline=GOLD + (255,), width=2)
    size = round(26 * (1 + 0.4 * e.get("pulse", 0.0)))
    d.text((cx - 110, top + 13), "👑", font=t.emo(size), embedded_color=True, anchor="mm")


def render(st):
    final = [KINDS[0], KINDS[2], KINDS[1]] if st["swap"] >= 0.5 else KINDS
    board = []
    for k in final:
        e = m3.e_(k)
        if k == "ogre":
            hp = round(OGRE_HP + (CHAMP_HP - OGRE_HP) * st["grow"])
            hit = BASE_HIT if st["grow"] == 0 else round(BASE_HIT + (CHAMP_HIT - BASE_HIT) * st["grow"])
            e.update(hpmax=hp, hp=hp, pips=[qp.attack_pip(hit)])
        board.append(e)
    sc = Scene(board, label=LABEL)
    for e in sc.board:
        (x0, y0), (x1, y1) = START[e["kind"]], END[e["kind"]]
        e["fx"] = round(x0 + (x1 - x0) * st["swap"])
        e["fy"] = round(y0 + (y1 - y0) * st["swap"])
        k = 1.0
        if e["kind"] == "ogre":
            k = 1 + (GROW - 1) * st["grow"]
            if k != 1.0:
                e["bump"] = k
        e["crown"] = (e["fx"], round(e["fy"] - e["m"]["height"] * k))
        if st["mark"] is not None and e["kind"] == KINDS[st["mark"]]:
            e["mark"] = True
            e["pulse"] = st["pulse"]
    sc.render()
    c = sc.canvas
    d = ImageDraw.Draw(c)
    band = Image.new("RGBA", (W, 70), (12, 11, 16, 200))
    c.alpha_composite(band, (0, H - 70))
    t.outlined(d, (W // 2, H - 35), st["caption"], t.f(34), (255, 236, 179, 255), anchor="mm", stroke=4)
    t.outlined(d, (W // 2, 26), "Maquette · renfort et taille : valeurs d'exemple", t.f(20),
               (201, 201, 214, 255), anchor="mm", stroke=3)
    return c.convert("RGB")


def card(lines):
    im = Image.new("RGB", (W, H), (20, 19, 26))
    d = ImageDraw.Draw(im)
    for text, y, size, color in lines:
        d.text((140, y), text, font=t.f(size), fill=color, anchor="ls")
    return im


def main():
    os.makedirs(OUT, exist_ok=True)
    frames = []
    title = card([("Hero's Draft · vague 7 · une idée, une maquette", 330, 32, (255, 191, 64)),
                  ("La sélection du champion d'élite", 450, 78, (236, 230, 216)),
                  ("La couronne et l'aura passent d'un ennemi à l'autre, s'arrêtent sur le champion,", 560, 30,
                   (236, 230, 216)),
                  ("qui rejoint le milieu de l'arène et grandit un peu.", 605, 30, (236, 230, 216)),
                  ("Décor de la forêt, vrais sprites, acte 11. C'est une maquette, pas une capture du jeu.", 700, 26,
                   (169, 163, 180))])
    frames += [("title", title)] * round(3.0 * FPS)
    cache = {}
    scene = []
    for i in range(round(T_END * FPS)):
        st = state(i / FPS)
        key = tuple(sorted(st.items()))
        if key not in cache:
            cache[key] = render(st)
        scene.append((key, cache[key]))
    frames += scene + scene
    end = card([("Ce qui est montré", 330, 32, (255, 191, 64)),
                ("Le champion porte les deux marques retenues :", 450, 44, (236, 230, 216)),
                ("la barre cerclée d'or avec sa couronne, et l'aura dorée au sol.", 520, 44, (236, 230, 216)),
                ("À fixer dans la vague : la durée de la sélection, la vitesse du déplacement, la taille finale.", 640,
                 28, (169, 163, 180))])
    frames += [("end", end)] * round(3.0 * FPS)
    for n, (_, im) in enumerate(frames):
        im.save(os.path.join(OUT, f"f{n:04d}.jpg"), quality=92)
    print(len(frames), "images,", len(cache), "etats rendus")


if __name__ == "__main__":
    main()
