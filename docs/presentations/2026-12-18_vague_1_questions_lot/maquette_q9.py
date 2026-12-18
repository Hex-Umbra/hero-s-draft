"""Biomes, vague 1, Q9 : la marque de tier d'un Gobelin promu au tier 3, a l'acte 12. Une maquette, pas le jeu.

La scene et ses pieces viennent des maquettes des vagues 4 et 5 du bestiaire ; les sprites, des assets du jeu.
Les valeurs suivent les recommandations de Q1 et Q2 : force (niveau + tier + acte) / 3, hausse 1,3 et 1,45 par tier gravi.

Usage : python maquette_q9.py <dossier_de_travail_des_sprites>
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
WORK = os.path.abspath(sys.argv[1])
os.makedirs(WORK, exist_ok=True)
for name in ("gobelin", "orc", "chevalier_dechu"):
    src = os.path.join(REPO, "assets", "data", "enemies", name)
    shutil.copy(os.path.join(src, "sprite.png"), os.path.join(WORK, f"{name}.png"))
    shutil.copy(os.path.join(src, "sprite_shadow.png"), os.path.join(WORK, f"{name}_ombre.png"))

sys.path.insert(0, os.path.join(HERE, "..", "2026-12-04_vague_5_questions_p"))
sys.argv = [sys.argv[0], WORK, WORK]
import maquettes_questions_p as qp  # noqa: E402
from PIL import Image  # noqa: E402

m2, t = qp.m2, qp.t
m2.MARKS[3] = Image.open(os.path.join(REPO, "assets", "data", "tier_marks", "tier_3.png")).convert("RGBA").resize((24, 24), Image.NEAREST)

ACT, LEVEL, TIER = 12, 4, 3
FORCE = (LEVEL + TIER + ACT) / 3


def spec(sprite, name, hp, dmg, climbed=0, extra=()):
    return dict(sprite=sprite, name=name, tier=TIER, hp=round(hp * FORCE * 1.3 ** climbed),
                pips=[qp.attack_pip(round(dmg * FORCE * 1.45 ** climbed), 1), *extra])


t.ENEMIES.update({
    "q9_chevalier": spec("chevalier_dechu", "Chevalier déchu", 40, 9),
    "q9_gobelin": spec("gobelin", "Gobelin", 42, 5, 2, [("paid_r", t.GOLD, "5")]),
    "q9_orc": spec("orc", "Orc Furieux", 50, 8),
})

for letter, mark in (("a", 3), ("b", 1)):
    t.ENEMIES["q9_gobelin"]["tier"] = mark
    sc = m2.Scene([dict(kind=k) for k in ("q9_chevalier", "q9_gobelin", "q9_orc")])
    sc.hud = sc.hero_draw = lambda: None  # le bandeau et le heros de la vague 5 sont ceux d'un autre acte
    sc.render()
    xs = [e["crown"][0] for e in sc.board]
    top = min(b[1] for e in sc.board for b in e["pip_boxes"]) - 24
    bottom = max(e["fy"] for e in sc.board) + 24
    im = sc.canvas.crop((round(xs[0] - 190), round(top), round(xs[-1] + 190), round(bottom))).convert("RGB")
    im.save(os.path.join(HERE, f"q9_{letter}.png"), optimize=True)
    gob = sc.board[1]
    cx, bar = gob["crown"][0], gob["crown"][1] - 86
    zoom = sc.canvas.crop((cx - 110, bar - 70, cx + 110, bar + 32)).convert("RGB")
    zoom.resize((zoom.width * 3, zoom.height * 3), Image.NEAREST).save(os.path.join(HERE, f"q9_{letter}_zoom.png"), optimize=True)
    print(letter, im.size, [(e["spec"]["name"], e["spec"]["tier"], e["spec"]["hp"], e["spec"]["pips"]) for e in sc.board])
