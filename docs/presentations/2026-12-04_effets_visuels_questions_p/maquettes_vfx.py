"""Les calques des maquettes animees des questions P1 et P2 des effets visuels (2026-12-04), en 1080p.

    python maquettes_vfx.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> tient, comme pour maquettes_tier1.py, <nom>.png et <nom>_ombre.png : les sprites de
assets/data/enemies/<id>/sprite.png et sprite_shadow.png, copies sous les noms rat, gobelin, kobold, araignee,
corbeau.

Le dessin de la scene vient de maquettes_tier1.py (l'arc, les piles des ennemis, la barre du heros, le HUD, la main
au repos). Ce script ne dessine aucun effet : il pose les calques que la page anime.
  - back_<n>.png : le decor, les ombres, les barres et les pastilles des n ennemis, les medaillons du heros, sans
    aucun corps ;
  - front.png : la main au repos et le HUD, sur fond transparent ;
  - hero_hud.png : la barre du heros, ses deux valeurs et ses onglets, qui suivent son elan ;
  - card.png : la carte jouee, Frappe, a sa taille en main en 1080p (140 x 196 x 1,35 x 0,88) ;
  - sprites/<nom>.png et sprites/paladin.png : les corps, que la page pose et fait bouger ;
  - geo.json : ou poser chaque corps, son centre (bodyCenter), sa couronne et la taille de sa silhouette ; la page
    en tient une copie en ligne, une page ouverte en fichier local ne pouvant pas le lire.
C'est une maquette, pas le jeu.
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
os.makedirs(os.path.join(OUT, "sprites"), exist_ok=True)

BOARDS = {
    3: ["kobold", "gobelin", "rat"],
    5: ["araignee", "kobold", "gobelin", "corbeau", "rat"],
}


class Layers(t.Scene):
    """La scene de maquettes_tier1.py, coupee en calques : les corps sont laisses a la page."""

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
        e["geo"] = dict(sprite=e["spec"]["sprite"], left=left, top=top, w=e["body"].width, h=e["body"].height,
                        center=[cx, (e["fy"] + cy) / 2], crown=[cx, cy], feet=[e["fx"], e["fy"]],
                        silhouette=[x1 - x0, y1 - y0])

    def hero_draw(self, veil=None):
        c = self.canvas
        path = os.path.join(REPO, "assets", "data", "classes", "paladin")
        body = Image.open(os.path.join(path, "combat.png")).convert("RGBA")
        shadow = Image.open(os.path.join(path, "combat_shadow.png")).convert("RGBA")
        m = t.metrics(body)
        left, top = 960 - m["feetX"], 940 - m["ground"]
        c.alpha_composite(shadow, (left, top))
        x0, y0, x1, _ = body.getchannel("A").getbbox()
        crown = top + y0
        mi.HERO.clear()
        mi.HERO.update(self.hero)
        hh = self.hero
        hud = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        t.health_bar(hud, 960 - 110, crown - 40, 220, 24, hh["hp"] / hh["max"], t.HERO_FILL,
                     f"{hh['hp']} / {hh['max']} PV", 15)
        mi.stat_pair(hud, 960 - 62, crown - 62, "left")
        mi.hero_tabs(hud, left + x0, crown, left + x1)
        self.hero_hud = hud
        mi.medallion(c, left + x0 - 110, 940 - 120, mi.SIGNATURES[0])
        mi.medallion(c, left + x1 + 110, 940 - 120, mi.SIGNATURES[1])
        self.hero_geo = dict(left=left, top=top, w=body.width, h=body.height,
                             center=[960, (940 + crown) / 2], crown=[960, crown], feet=[960, 940])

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
    geo = {}
    front = None
    for n, kinds in BOARDS.items():
        sc = Layers([dict(kind=k) for k in kinds])
        back, front = sc.layers()
        back.convert("RGB").save(os.path.join(OUT, f"back_{n}.png"), optimize=True)
        geo[str(n)] = dict(enemies=[e["geo"] for e in sc.board], hero=sc.hero_geo)
        for e in sc.board:
            e["body"].save(os.path.join(OUT, "sprites", e["spec"]["sprite"] + ".png"))
    front.save(os.path.join(OUT, "front.png"), optimize=True)
    sc.hero_hud.save(os.path.join(OUT, "hero_hud.png"), optimize=True)
    card().save(os.path.join(OUT, "card.png"))
    shutil.copy(os.path.join(REPO, "assets", "data", "classes", "paladin", "combat.png"),
                os.path.join(OUT, "sprites", "paladin.png"))
    with open(os.path.join(OUT, "geo.json"), "w", encoding="utf-8") as fh:
        json.dump(geo, fh, indent=1)
    print(json.dumps(geo)[:600])


main()
