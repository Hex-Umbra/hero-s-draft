"""Les couches de la scene des trois betes du tier 2 : decor, heros, interface, chaque ennemi et sa pile.

    python plaques.py <depot> <dossier_des_sprites> <sortie>

Deux plateaux : a trois (Loup, Rat alpha, Harpie), puis a quatre, quand l'alpha a invoque son Rat.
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


def layer(name, draw):
    im = BLANK()
    draw(im)
    im.save(os.path.join(OUT, name + ".png"), optimize=True)


def main():
    act = 6
    m.M, m.MA, m.K = m.v4.node(act)
    summon = [("group_add", m.BUFF, "+1")]
    for key, sprite, name, hp, tier, pips in (
            ("loup", "loup", "Loup des ombres", 18, 2, [m.atk(3, 2)]),
            ("alpha", "rat_alpha", "Rat alpha", 24, 2, summon),
            ("harpie", "harpie", "Harpie", 20, 2, [m.atk(6), ("gps_fixed_r", m.VULN_C, "1")]),
            ("rat", "rat", "Rat", 12, 1, [m.qp.attack_pip(m.v4.atk(3, m.MA) + 1)])):
        t.ENEMIES[key] = dict(sprite=sprite, name=name, hp=hp, tier=tier, pips=pips)
        print(key, pips, m.hp(hp))
    print("degats", {v: m.v4.atk(v, m.MA) for v in (3, 6, 7, 9)})
    kw = dict(hero=dict(hp=90, max=90), label=f"Acte {act} - Niveau : 12")
    three = m.scene([m.e_("loup"), m.e_("alpha"), m.e_("harpie")], **kw)
    four = m.scene([m.e_("loup"), m.e_("alpha", traits=[("🐾", "+1")]), m.e_("rat", traits=[("🐾", "+1")]), m.e_("harpie")], **kw)
    print("k", three.k, four.k)
    three.canvas.convert("RGB").save(os.path.join(OUT, "b_decor.png"), optimize=True)
    three.canvas = BLANK()
    three.hero_draw()
    three.canvas.save(os.path.join(OUT, "b_heros.png"), optimize=True)
    print("heros", three.canvas.getchannel("A").getbbox())
    three.canvas = BLANK()
    t.mi.hand(three.canvas, cy=m.H, scale=0.5)
    three.hud()
    three.canvas.save(os.path.join(OUT, "b_ui.png"), optimize=True)
    plan = {}
    for tag, sc in (("3", three), ("4", four)):
        for e in sc.board:
            n = e["kind"]
            p = plan.setdefault(n, {})
            p["feet" + tag] = [round(e["fx"], 1), round(e["fy"], 1)]
            p.update(size=e["body"].size, ax=e["m"]["feetX"], gy=e["m"]["ground"], height=e["m"]["height"])
            if tag == "4" and n in ("loup", "harpie"):
                continue
            im, at = pile(sc, e)
            name = n + "_pile" + ("_meute" if n == "alpha" and tag == "4" else "")
            im.save(os.path.join(OUT, "sprites", name + ".png"), optimize=True)
            p["pile" + ("_meute" if "meute" in name else "")] = at
            e["body"].save(os.path.join(OUT, "sprites", n + ".png"), optimize=True)
            e["shadow"].save(os.path.join(OUT, "sprites", n + "_ombre.png"), optimize=True)
    json.dump(plan, open(os.path.join(OUT, "b_plan.json"), "w", encoding="utf-8"), indent=1)
    print(json.dumps(plan))


main()
