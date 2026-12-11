"""Les couches de la scene des quatre autres ennemis du tier 2 : decor, heros, interface, chaque ennemi et sa pile.

    python plaques.py <depot> <dossier_des_sprites> <sortie>

Le heros deux fois : sans Armure, et avec (le Brise-armure du Voleur). Le Golem deux fois : sans et avec son Armure.
"""
import json
import os
import sys

REPO, SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:4])
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = ["x", SPRITES, OUT]
import maquettes_tier4 as m  # noqa: E402
from PIL import Image  # noqa: E402

t = m.t
BLANK = lambda: Image.new("RGBA", (m.W, m.H), (0, 0, 0, 0))


def pile(sc, e):
    """La pile d'un ennemi, seule, sur fond transparent : rognee, avec sa place depuis le pied."""
    keep = sc.canvas, e["body"], e["shadow"]
    sc.canvas = BLANK()
    e["body"] = Image.new("RGBA", e["body"].size, (0, 0, 0, 0))
    e["shadow"] = e["body"].copy()
    sc.enemy(e)
    im = sc.canvas
    sc.canvas, e["body"], e["shadow"] = keep
    box = im.getchannel("A").getbbox()
    return im.crop(box), [round(box[0] - e["fx"], 1), round(box[1] - e["fy"], 1)]


def main():
    act = 6
    m.M, m.MA, m.K = m.v4.node(act)
    broken, stone = m.hp(8), m.hp(10)
    poison = [m.v4.damped(v, m.M) for v in (2, 1)]
    for key, sprite, name, hp, pips in (
            ("squelette", "squelette", "Squelette", 22, [m.atk(8), ("trending_down_r", m.WEAK_C, "1")]),
            ("voleur", "voleur", "Voleur des cryptes", 20, [("remove_moderator", m.m2.BREAK_C, str(broken))]),
            ("golem", "golem", "Golem d'argile", 30, [("shield", m.m2.DEFEND, f"+{stone}")]),
            ("zombie", "zombie", "Zombie enragé", 26, [m.atk(5), ("science_r", m.m2.POISON_C, str(poison[0]))])):
        t.ENEMIES[key] = dict(sprite=sprite, name=name, hp=hp, tier=2, pips=pips)
        print(key, pips, m.hp(hp))
    print("degats", {v: m.v4.atk(v, m.MA) for v in (5, 6, 7, 8, 10, 12)}, "armure", broken, stone, "poison", poison)
    kw = dict(label=f"Acte {act} - Niveau : 12")
    board = lambda **g: [m.e_("squelette"), m.e_("voleur"), m.e_("golem", **g), m.e_("zombie")]
    sc = m.scene(board(), hero=dict(hp=90, max=90), **kw)
    print("k", sc.k)
    sc.canvas.convert("RGB").save(os.path.join(OUT, "q_decor.png"), optimize=True)
    for name, armor in (("q_heros", 0), ("q_heros_armure", broken)):
        s2 = m.scene(board(), hero=dict(hp=90, max=90, armor=armor), **kw)
        s2.canvas = BLANK()
        s2.hero_draw()
        s2.canvas.save(os.path.join(OUT, name + ".png"), optimize=True)
        print(name, s2.canvas.getchannel("A").getbbox())
    plan = {}
    for tag, scene in (("", sc), ("_armure", m.scene(board(veil=1.0), hero=dict(hp=90, max=90), **kw))):
        for e in scene.board:
            n = e["kind"]
            if tag and n != "golem":
                continue
            im, at = pile(scene, e)
            im.save(os.path.join(OUT, "sprites", n + "_pile" + tag + ".png"), optimize=True)
            if tag:
                continue
            plan[n] = dict(feet=[round(e["fx"], 1), round(e["fy"], 1)], size=e["body"].size, ax=e["m"]["feetX"],
                           gy=e["m"]["ground"], height=e["m"]["height"], pile=at)
            e["body"].save(os.path.join(OUT, "sprites", n + ".png"), optimize=True)
            e["shadow"].save(os.path.join(OUT, "sprites", n + "_ombre.png"), optimize=True)
    sc.canvas = BLANK()
    t.mi.hand(sc.canvas, cy=m.H, scale=0.5)
    sc.hud()
    sc.canvas.save(os.path.join(OUT, "q_ui.png"), optimize=True)
    json.dump(plan, open(os.path.join(OUT, "q_plan.json"), "w", encoding="utf-8"), indent=1)
    print(json.dumps(plan))


main()
