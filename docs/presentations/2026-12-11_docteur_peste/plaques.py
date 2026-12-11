"""Les couches de la scene du Docteur de la peste : decor, heros, interface, le Docteur et ses deux piles.

    python plaques.py <depot> <dossier_des_sprites> <sortie>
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
t.CP["trending_up"] = 0xf0254     # trending_up_rounded : la page des prerequis prenait un autre glyphe
BLANK = lambda: Image.new("RGBA", (m.W, m.H), (0, 0, 0, 0))


def pile(sc, e, **kw):
    """La pile d'un ennemi, seule, sur fond transparent : rognee, avec sa place."""
    keep = sc.canvas, e["body"], e["shadow"]
    sc.canvas = BLANK()
    e["body"] = Image.new("RGBA", e["body"].size, (0, 0, 0, 0))
    e["shadow"] = e["body"].copy()
    saved = {k: e.get(k) for k in kw}
    e.update(kw)
    sc.enemy(e)
    im = sc.canvas
    sc.canvas, e["body"], e["shadow"] = keep
    for k, v in saved.items():
        if v is None:
            e.pop(k, None)
        else:
            e[k] = v
    box = im.getchannel("A").getbbox()
    return im.crop(box), box[:2]


def export(sc, out, moving, variants, pre):
    """[moving] : les indices des ennemis animes. [variants] : {nom: (indice, etat de la pile)}."""
    os.makedirs(os.path.join(out, "sprites"), exist_ok=True)
    plan = {}
    for i, e in enumerate(sc.board):
        sc.enemy(e) if i not in moving else None
    sc.canvas.convert("RGB").save(os.path.join(out, pre + "decor.png"), optimize=True)
    sc.canvas = BLANK()
    sc.hero_draw()
    sc.canvas.save(os.path.join(out, pre + "heros.png"), optimize=True)
    print("heros", sc.canvas.getchannel("A").getbbox())
    sc.canvas = BLANK()
    t.mi.hand(sc.canvas, cy=m.H, scale=0.5)
    sc.hud()
    sc.canvas.save(os.path.join(out, pre + "ui.png"), optimize=True)
    for i in moving:
        e = sc.board[i]
        n = e["kind"]
        e["body"].save(os.path.join(out, "sprites", n + ".png"), optimize=True)
        e["shadow"].save(os.path.join(out, "sprites", n + "_ombre.png"), optimize=True)
        im, at = pile(sc, e)
        im.save(os.path.join(out, "sprites", n + "_pile.png"), optimize=True)
        plan[n] = dict(x=e["fx"] - e["m"]["feetX"], y=e["fy"] - e["m"]["ground"], feet=[e["fx"], e["fy"]],
                       crown=list(e["crown"]), bar=[e["crown"][0] - 88, e["bar_top"], 176, 26], pile=list(at),
                       pips=[list(b) for b in e["pip_boxes"]])
    for name, (i, kw) in variants.items():
        im, at = pile(sc, sc.board[i], **kw)
        im.save(os.path.join(out, "sprites", name + ".png"), optimize=True)
        plan[name] = list(at)
    json.dump(plan, open(os.path.join(out, pre + "plan.json"), "w", encoding="utf-8"), indent=1)
    print(out, json.dumps(plan))


def main():
    # la pastille « +N » de B244 : deux effets, puis un compteur
    width, pip = t.pip_width, t.pip
    t.pip_width = lambda v: 20 + m.ImageDraw.Draw(Image.new("L", (1, 1))).textlength(v, font=t.f(22)) if v == "+1" else width(v)
    t.pip = lambda c, left, bottom, icon, color, value, *a: m.count_pip(c, left, bottom, 1)[0] if icon == "count" else pip(c, left, bottom, icon, color, value, *a)
    full = t.ENEMIES["docteur"]["pips"]
    miasme = full[:2] + [("count", m.COUNT_C, "+1")]
    canne = [m.atk(13)]
    print("degats", miasme[0], canne[0])
    export(m.scene([m.e_("spectral"), m.e_("docteur", pips=miasme), m.e_("foudre")]), OUT, {1},
           {"docteur_pile_canne": (1, dict(pips=canne))}, "d_")


main()
