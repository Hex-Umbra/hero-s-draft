"""Les images de base des deux maquettes animees du tier 4 (B245) : la flamme du col, la lueur du soutien.

    python plaques.py <depot> <dossier_des_sprites> <sortie_flamme> <sortie_lueur>

La scene est celle de maquettes_tier4.py (la page des prerequis de la vague 8) : elle est rendue en couches pour que la
page puisse animer un ennemi et sa pile. decor.png : la foret et les ennemis qui ne bougent pas. avant.png : le heros, sa
main et l'interface. sprites/ : chaque ennemi anime, son ombre, sa pile (pastilles, barre, marque du tier). plan.json :
leurs places, en pixels de la scene 1920 x 1080.
"""
import json
import os
import sys

REPO, SPRITES, OUT_F, OUT_L = (os.path.abspath(a) for a in sys.argv[1:5])
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-10_vague_8_prerequis"))
sys.argv = ["x", SPRITES, OUT_F]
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


def export(sc, out, moving, variants):
    """[moving] : les indices des ennemis animes. [variants] : {nom: (indice, etat de la pile)}."""
    os.makedirs(os.path.join(out, "sprites"), exist_ok=True)
    plan = {}
    for i, e in enumerate(sc.board):
        sc.enemy(e) if i not in moving else None
    sc.canvas.convert("RGB").save(os.path.join(out, "decor.png"), optimize=True)
    sc.canvas = BLANK()
    sc.hero_draw()
    t.mi.hand(sc.canvas, cy=m.H, scale=0.5)
    sc.hud()
    sc.canvas.save(os.path.join(out, "avant.png"), optimize=True)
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
    json.dump(plan, open(os.path.join(out, "plan.json"), "w", encoding="utf-8"), indent=1)
    print(out, json.dumps(plan))


def main():
    P, W, V = ("☠️", "9", t.GREEN), ("📉", "1", m.WEAK_C), ("🎯", "1", m.VULN_C)
    sc = m.scene([m.e_("orc"), m.e_("spectral"), m.e_("feu")])
    export(sc, OUT_F, {1}, {"spectral_pile_statuts": (1, dict(statuses=[P, W, V], hp=310)), "spectral_pile_coup": (1, dict(hp=468)), "spectral_pile_gel": (1, dict(hp=468)), "spectral_pile_mort": (1, dict(hp=40))})
    sc = m.scene([m.e_("ogre", pct=0.45), m.e_("chaman"), m.e_("feu"), m.e_("sorciere")])
    feu = m.t.ENEMIES["feu"]["pips"]
    renfort = [(feu[0][0], feu[0][1], str(int(feu[0][2]) + 19))] + list(feu[1:])
    export(sc, OUT_L, {0, 1, 2}, {
        "ogre_pile_soigne": (0, dict(hp=367)),
        "ogre_pile_sain": (0, dict(hp=508)),
        "chaman_pile_renfort": (1, dict(pips=[("trending_up", m.BUFF, "+19")])),
        "feu_pile_renfort": (2, dict(pips=renfort, statuses=[("\u26a1", "19", t.ORANGE_A)])),
    })
    # Les deux medaillons de B240, au centre d'un carre de 64 px.
    for name, icon, color in (("marque_soin", "favorite_r", m.PINK), ("marque_renfort", "trending_up", m.BUFF)):
        im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        m.target_mark(im, dict(crown=(32 - 108, 0), bar_top=32 - 13), icon, color)
        im.save(os.path.join(OUT_L, "sprites", name + ".png"), optimize=True)


main()
