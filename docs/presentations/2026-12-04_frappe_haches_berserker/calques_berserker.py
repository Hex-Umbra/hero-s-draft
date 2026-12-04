"""Les calques de la maquette de la Frappe du berserker (2026-12-04) : la scene a trois ennemis, avec le berserker.

    python calques_berserker.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient, comme pour maquettes_tier1.py, <nom>.png et <nom>_ombre.png : les sprites de
assets/data/enemies/<id>/sprite.png et sprite_shadow.png, copies sous les noms kobold, gobelin, rat.

C'est la decoupe de ../2026-12-04_effets_visuels_questions_p/maquettes_vfx.py, le heros en plus : le berserker,
ses deux signatures (Posture de Rage, Frappe Temeraire) et ses PV (60 / 80, sur les 80 de class.json).
  - back_3.png : le decor, les ombres, les barres et les pastilles des ennemis, les medaillons du heros, sans corps ;
  - front.png : la main au repos et le HUD ;
  - hero_hud.png : la barre du heros, ses deux valeurs et ses onglets ;
  - card.png : la carte jouee, Frappe, a sa taille en main en 1080p ;
  - sprites/<nom>.png et sprites/berserker.png : les corps, que la page pose et fait bouger.
Il imprime ou poser chaque corps, que rendu.js reprend. C'est une maquette, pas le jeu.
"""
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SPRITES_ARG, OUT_ARG = sys.argv[1:3]
OUT = os.path.abspath(OUT_ARG)  # avant tout import : maquette_interfaces change de dossier
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-01_vague_4_questions_p"))
sys.argv = [sys.argv[0], SPRITES_ARG, OUT_ARG]

import maquettes_tier1 as t  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

W, H, REPO, mi = t.W, t.H, t.REPO, t.mi
CLASS = os.path.join(REPO, "assets", "data", "classes", "berserker")
SIGNATURES = [("Posture de Rage", "Compétence", 1, None, (230, 126, 34)),
              ("Frappe Téméraire", "Attaque", 2, 1, (231, 76, 60))]
os.makedirs(os.path.join(OUT, "sprites"), exist_ok=True)


class Layers(t.Scene):
    """La scene de maquettes_tier1.py, coupee en calques, avec le berserker : les corps sont laisses a la page."""

    def enemy(self, e):
        c = self.canvas
        m, shadow = e["m"], e["shadow"]
        left, top = e["fx"] - m["feetX"], e["fy"] - m["ground"]
        c.alpha_composite(shadow, (left, top))
        cx, cy = e["crown"]
        bar_top = cy - 86
        hp = e["spec"]["hp"]
        t.health_bar(c, cx - 88, bar_top, 176, 26, 1.0, t.ENEMY_FILL, f"{hp}/{hp}", 18)
        c.alpha_composite(t.MARK, (cx - 12, bar_top - 24))
        t.pips(c, cx, bar_top - 28, e["spec"]["pips"])
        traits = [(g, v, t.GREEN) for g, v in e["spec"].get("traits", [])]
        t.status_row(c, cx, cy - 38, traits)
        x0, y0, x1, y1 = e["body"].getchannel("A").getbbox()
        e["geo"] = dict(sprite=e["spec"]["sprite"], left=left, top=top, center=[cx, (e["fy"] + cy) / 2],
                        feet=[e["fx"], e["fy"]], silhouette=[x1 - x0, y1 - y0])

    def hero_draw(self, veil=None):
        c = self.canvas
        body = Image.open(os.path.join(CLASS, "combat.png")).convert("RGBA")
        shadow = Image.open(os.path.join(CLASS, "combat_shadow.png")).convert("RGBA")
        m = t.metrics(body)
        left, top = 960 - m["feetX"], 940 - m["ground"]
        c.alpha_composite(shadow, (left, top))
        x0, y0, x1, _ = body.getchannel("A").getbbox()
        crown = top + y0
        hh = dict(self.hero, hp=60, max=80)
        mi.HERO.clear()
        mi.HERO.update(hh)
        hud = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        t.health_bar(hud, 960 - 110, crown - 40, 220, 24, hh["hp"] / hh["max"], t.HERO_FILL,
                     f"{hh['hp']} / {hh['max']} PV", 15)
        mi.stat_pair(hud, 960 - 62, crown - 62, "left")
        mi.hero_tabs(hud, left + x0, crown, left + x1)
        self.hero_hud = hud
        mi.medallion(c, left + x0 - 110, 940 - 120, SIGNATURES[0])
        mi.medallion(c, left + x1 + 110, 940 - 120, SIGNATURES[1])
        self.hero_geo = dict(left=left, top=top, center=[960, (940 + crown) / 2], feet=[960, 940])

    def layers(self):
        for e in sorted(self.board, key=lambda e: e["fy"]):
            self.enemy(e)
        self.hero_draw()
        back = self.canvas
        self.canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        mi.hand(self.canvas, cy=H, scale=0.5)
        self.hud()
        return back, self.canvas


def card():
    """La tuile de la main de maquette_interfaces.py, pour Frappe, a 167 x 233."""
    name, col, mana = mi.HAND[0]
    tile = Image.new("RGBA", (167, 233), (0, 0, 0, 0))
    d = ImageDraw.Draw(tile)
    d.rounded_rectangle([0, 0, 166, 232], 12, fill=col + (255,), outline=(201, 176, 112, 200), width=2)
    d.rounded_rectangle([14, 52, 152, 150], 6, fill=tuple(max(0, c - 22) for c in col) + (255,))
    d.text((92, 24), name, font=mi.f(13), fill=(255, 255, 255, 255), anchor="mm")
    d.text((83, 214), "Attaque", font=mi.f(11, False), fill=(220, 210, 190, 255), anchor="mm")
    d.ellipse([6, 6, 32, 32], fill=(30, 90, 200, 255), outline=(200, 230, 255, 255), width=2)
    d.text((19, 19), str(mana), font=mi.f(15), fill=(255, 255, 255, 255), anchor="mm")
    return tile


def main():
    sc = Layers([dict(kind=k) for k in ("kobold", "gobelin", "rat")])
    back, front = sc.layers()
    back.convert("RGB").save(os.path.join(OUT, "back_3.png"), optimize=True)
    front.save(os.path.join(OUT, "front.png"), optimize=True)
    sc.hero_hud.save(os.path.join(OUT, "hero_hud.png"), optimize=True)
    card().save(os.path.join(OUT, "card.png"))
    for e in sc.board:
        e["body"].save(os.path.join(OUT, "sprites", e["spec"]["sprite"] + ".png"))
    shutil.copy(os.path.join(CLASS, "combat.png"), os.path.join(OUT, "sprites", "berserker.png"))
    print(json.dumps(dict(enemies=[e["geo"] for e in sc.board], hero=sc.hero_geo)))


main()
