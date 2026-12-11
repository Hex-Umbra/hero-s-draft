"""Les couches de la scene des trois ennemis armes du tier 3 : decor, heros, interface, chaque ennemi et sa pile.

    python plaques.py <depot> <dossier_des_sprites> <sortie>

Le heros deux fois : sans Armure, et avec (le Coup percant du Chevalier). Le Chevalier deux fois : sans et avec son
Armure. L'Orc deux fois : sans et avec sa Puissance.
"""
import json
import os
import shutil
import sys

REPO, SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:4])
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = ["x", SPRITES, OUT]
import maquettes_tier4 as m  # noqa: E402
from PIL import Image  # noqa: E402

t = m.t
MIGHT = 2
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
    wall, mine = m.hp(12), 18
    for key, sprite, name, hp, pips in (
            ("chevalier", "chevalier", "Chevalier déchu", 40, [m.atk(9)]),
            ("orc", "orc", "Orc Furieux", 50, [m.atk(8)]),
            ("faucheuse", "faucheuse", "Squelette faucheuse", 34, [m.atk(10), ("trending_down_r", m.WEAK_C, "1")])):
        t.ENEMIES[key] = dict(sprite=sprite, name=name, hp=hp, tier=3, pips=pips)
        print(key, pips, m.hp(hp))
    print("degats", {v: m.v4.atk(v, m.MA) for v in (8, 9, 10, 11, 12, 14)}, "armure", wall, "M", m.M, "MA", m.MA, "K", m.K)
    kw = dict(label=f"Acte {act} - Niveau : 12")
    board = lambda chevalier={}, orc={}: [m.e_("chevalier", **chevalier), m.e_("orc", **orc), m.e_("faucheuse")]
    sc = m.scene(board(), hero=dict(hp=90, max=90), **kw)
    print("k", sc.k)
    sc.canvas.convert("RGB").save(os.path.join(OUT, "a_decor.png"), optimize=True)
    for name, armor in (("a_heros", 0), ("a_heros_armure", mine)):
        s2 = m.scene(board(), hero=dict(hp=90, max=90, armor=armor), **kw)
        s2.canvas = BLANK()
        s2.hero_draw()
        s2.canvas.save(os.path.join(OUT, name + ".png"), optimize=True)
        print(name, s2.canvas.getchannel("A").getbbox())
    plan = {}
    for tag, scene in (("", sc), ("_armure", m.scene(board(dict(veil=1.0)), hero=dict(hp=90, max=90), **kw)),
                       ("_force", m.scene(board(orc=dict(statuses=[("⚡", f"+{MIGHT}", m.t.GREEN if hasattr(m.t, "GREEN") else (105, 240, 174))])), hero=dict(hp=90, max=90), **kw))):
        for e in scene.board:
            n = e["kind"]
            if tag and n != dict(_armure="chevalier", _force="orc")[tag]:
                continue
            im, at = pile(scene, e)
            im.save(os.path.join(OUT, "sprites", n + "_pile" + tag + ".png"), optimize=True)
            print(n, tag, at)
            if tag:
                continue
            plan[n] = dict(feet=[round(e["fx"], 1), round(e["fy"], 1)], size=e["body"].size, ax=e["m"]["feetX"],
                           gy=e["m"]["ground"], height=e["m"]["height"], pile=at)
            for kind in ("", "_ombre"):  # la page pose les sprites livres, sans les mettre a l'echelle
                shutil.copy(os.path.join(SPRITES, n + kind + ".png"), os.path.join(OUT, "sprites"))
    sc.canvas = BLANK()
    t.mi.hand(sc.canvas, cy=m.H, scale=0.5)
    sc.hud()
    sc.canvas.save(os.path.join(OUT, "a_ui.png"), optimize=True)
    json.dump(plan, open(os.path.join(OUT, "a_plan.json"), "w", encoding="utf-8"), indent=1)
    print(json.dumps(plan))


main()
