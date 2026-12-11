"""Les couches de la scene des trois derniers ennemis du tier 3 : decor, heros, interface, les sprites et les piles.

    python plaques.py <depot> <dossier_des_sprites> <sortie>

Deux plateaux : a trois (Necromancien, Ogre, Gargouille), puis a quatre, quand le Necromancien a son Squelette.
L'Ogre et la Gargouille ont leur pile de chaque phase, et celle de chaque intention.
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
BLANK = lambda: Image.new("RGBA", (m.W, m.H), (0, 0, 0, 0))
SHEETS = ("necromancien", "ogre", "gargouille_pierre", "gargouille_eveillee", "squelette")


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
    wall = [("shield", m.m3.DEFEND, "+" + str(m.hp(12)))]
    for key, sprite, name, hp, tier, pips in (
            ("necro", "necromancien", "Nécromancien novice", 26, 3, [("group_add", m.BUFF, "+1")]),
            ("squelette", "squelette", "Squelette", 22, 2, [m.atk(8), ("trending_down_r", m.WEAK_C, "1")]),
            ("ogre", "ogre", "Ogre bourrin", 60, 3, [m.atk(10)]),
            ("pierre", "gargouille_pierre", "Gargouille animée", 44, 3, wall),
            ("eveil", "gargouille_eveillee", "Gargouille animée", 44, 3, [m.atk(6, 2)])):
        t.ENEMIES[key] = dict(sprite=sprite, name=name, hp=hp, tier=tier, pips=pips)
    print("degats", {v: m.v4.atk(v, m.MA) for v in (6, 7, 9, 10, 13, 16, 20)}, "armure", wall)
    kw = dict(hero=dict(hp=90, max=90), label=f"Acte {act} - Niveau : 12")
    ogre = lambda **k: m.e_("ogre", **dict(dict(notch=0.5), **k))
    rock = lambda **k: m.e_("pierre", **dict(dict(notch=0.5), **k))
    rage, awake = dict(pct=0.45, notch=None, statuses=[m.m3.RAGE]), dict(pct=0.45, statuses=[m.m3.EVEIL])
    three = lambda o=None, g=None: m.scene([m.e_("necro"), o or ogre(), g or rock()], **kw)
    sc = three()
    print("k", sc.k)
    sc.canvas.convert("RGB").save(os.path.join(OUT, "g_decor.png"), optimize=True)
    sc.canvas = BLANK()
    sc.hero_draw()
    sc.canvas.save(os.path.join(OUT, "g_heros.png"), optimize=True)
    print("heros", sc.canvas.getchannel("A").getbbox())
    sc.canvas = BLANK()
    t.mi.hand(sc.canvas, cy=m.H, scale=0.5)
    sc.hud()
    sc.canvas.save(os.path.join(OUT, "g_ui.png"), optimize=True)
    plan = {}
    four = m.scene([m.e_("necro", pips=[m.atk(7)]), m.e_("squelette"), ogre(), rock()], **kw)
    print("k", four.k)
    for scene, names in (
            (three(), {"necro": "necro", "ogre": "ogre", "pierre": "gargouille"}),
            (four, {"necro": "necro_trait", "squelette": "squelette", "ogre": None, "pierre": None}),
            (three(ogre(pips=[m.atk(16)]), rock(veil=1.0)), {"ogre": "ogre_ecrase", "pierre": "gargouille_armure"}),
            (three(ogre(pips=[m.atk(13)], **rage), rock(pips=[m.atk(9)])), {"ogre": "ogre_rage", "pierre": "gargouille_chute"}),
            (three(ogre(pips=[m.atk(20)], **rage), m.e_("eveil", **awake)), {"ogre": "ogre_enorme", "eveil": "gargouille_eveil"})):
        for e in scene.board:
            n = e["kind"]
            if n not in names:
                continue
            p = plan.setdefault(n, {})
            p["feet4" if scene is four else "feet"] = [round(e["fx"], 1), round(e["fy"], 1)]
            p.update(size=e["body"].size, ax=e["m"]["feetX"], gy=e["m"]["ground"], height=e["m"]["height"])
            if names[n]:
                im, at = pile(scene, e)
                im.save(os.path.join(OUT, "sprites", names[n] + "_pile.png"), optimize=True)
                p[names[n]] = at
    for n in SHEETS:  # la page pose les sprites livres, sans les mettre a l'echelle
        for kind in ("", "_ombre"):
            shutil.copy(os.path.join(SPRITES, n + kind + ".png"), os.path.join(OUT, "sprites"))
    json.dump(plan, open(os.path.join(OUT, "g_plan.json"), "w", encoding="utf-8"), indent=1)
    print(json.dumps(plan))


main()
