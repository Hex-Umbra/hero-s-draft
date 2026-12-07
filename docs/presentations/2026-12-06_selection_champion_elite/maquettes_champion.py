"""Maquettes du champion d'elite (cadrage de la vague 7), en 1080p.

    python maquettes_champion.py <dossier_des_sprites> <dossier_de_sortie>

Reprend maquettes_tier3.py (vague 6) : l'arc, la pile d'un ennemi, la barre, les pastilles. A l'acte 11, niveau 8.
Le champion est au milieu de l'arc ; son renfort (x2,5 PV, x1,5 degats) est une valeur d'exemple, non decidee.
Trois marques proposees : (a) la barre doree et la couronne, (b) l'aura au sol, (c) les deux.
"""
import os
import sys

REPO = r"C:/Users/Gpdac/Documents/GameDev and Godot/Roguelike Card Game/roguelike_card_game"
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-05_vague_6_questions_p"))
import maquettes_tier3 as m3  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter  # noqa: E402

t, qp = m3.t, m3.qp
W, H = t.W, t.H
GOLD = (255, 196, 64)
GOLD_DARK = (122, 78, 16)
HP_K, DMG_K = 2.5, 1.5


class Scene(m3.Scene):
    mode = "a"

    def enemy(self, e):
        champion = e.get("champion")
        if champion and self.mode in "bc" and not e.get("inspect"):
            aura(self.canvas, e)
        super().enemy(e)
        if champion and self.mode in "ac" and not e.get("inspect"):
            crown_bar(self.canvas, e)


def aura(canvas, e):
    """Proposition (b) : une aura doree au sol, sous les pieds du champion, plus large que lui."""
    m = e["m"]
    half = max(70, round(m.get("width", 160) * 0.62)) if "width" in m else 110
    cx, cy = e["fx"], e["fy"]
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for k, alpha in ((1.25, 40), (1.0, 70), (0.75, 90)):
        rx, ry = half * k, half * k * 0.26
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=GOLD + (alpha,))
    d.ellipse([cx - half, cy - half * 0.26, cx + half, cy + half * 0.26], outline=GOLD + (220,), width=3)
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(2)))


def crown_bar(canvas, e):
    """Proposition (a) : la barre cerclee d'or, et une couronne a sa gauche, a la hauteur de l'ecusson du tier."""
    cx, top = e["crown"][0], e["bar_top"]
    d = ImageDraw.Draw(canvas)
    d.rectangle([cx - 88 - 4, top - 4, cx + 88 + 3, top + 26 + 3], outline=GOLD_DARK + (255,), width=2)
    d.rectangle([cx - 88 - 2, top - 2, cx + 88 + 1, top + 26 + 1], outline=GOLD + (255,), width=2)
    d.text((cx - 88 - 22, top + 13), "👑", font=t.emo(26), embedded_color=True, anchor="mm")


def champion(kind, base_hp, base_dmg, value):
    hp = round(qp.hp_of(base_hp, m3.ACT, m3.LVL) * HP_K)
    might = round(qp.might_of(base_dmg, m3.ACT, m3.LVL) * DMG_K)
    v = qp.eff(value, base_dmg, might)
    return m3.e_(kind, champion=True, hpmax=hp, pips=[qp.attack_pip(v)])


def board():
    return [m3.e_("chevalier"), champion("ogre", 60, 10, 10), m3.e_("sorciere")]


if __name__ == "__main__":
    os.makedirs(m3.OUT_ARG, exist_ok=True)
    label = f"Élite - Acte {m3.ACT} - Niveau : {m3.LVL}"
    for mode in "abc":
        Scene.mode = mode
        sc = Scene(board(), label=label)
        sc.render()
        m3.save(sc.canvas, f"champion_{mode}", (0, 40, W, 820))
        m3.save(sc.canvas, f"champion_{mode}_zoom", (560, 60, 1360, 560))
    Scene.mode = "z"
    sc = Scene(board(), label=label)
    sc.render()
    m3.save(sc.canvas, "champion_sans_marque", (0, 40, W, 820))
