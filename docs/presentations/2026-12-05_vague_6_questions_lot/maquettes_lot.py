"""Maquettes des questions P ouvertes du fichier de lot de la vague 6 (le tier 3, §6, P1 a P4), en 1080p.

    python maquettes_lot.py <dossier_des_sprites> <dossier_de_sortie>

<dossier_des_sprites> est celui de maquettes_tier3.py (la page des questions P du tier 3, la veille) : les seize
ennemis des tiers 1 et 2 copies de assets/data/enemies/<id>/sprite.png et sprite_shadow.png, et les sept du tier 3
exportes de art_src/sprites/<famille>/tier_3/ par art_src/tools/export_jeu.py (--calques Créature, puis --calques
Ombre ; noms : orc, faucheuse, necromancien, chevalier, sorciere, ogre, gargouille_pierre, gargouille_eveillee).

Tout le dessin vient de maquettes_tier3.py, qui reprend maquettes_questions_p.py (vague 5), maquettes_tier2.py et
maquettes_tier1.py : l'arc de B184 et son facteur de hauteur, la pile d'un ennemi, l'encoche, les pastilles, la
ligne des statuts, l'infobulle, la fiche, les textes flottants. Ce script n'ajoute que :
  - la mort d'un ennemi (enemy_card.dart, playDeath) : la pile disparait, la creature et son ombre s'estompent et
    s'ecrasent vers ses pieds en 0,4 s ; la vignette la montre a mi-course ;
  - l'icone propre du coup perçant, proposee pour P4 b : une fleche qui traverse un bouclier, dessinee en pixels a
    la taille des icones des pastilles (22) ; et la pastille de marque de P4 c, sans valeur.
Les valeurs sont celles de B193, a l'acte 11, niveau 8, par la formule du jeu (effectiveEffect,
getDamageMultiplier, getHpMultiplier). Ce qui n'existe pas encore dans le jeu est une proposition. C'est une
maquette, pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SPRITES_ARG, OUT_ARG = sys.argv[1:3]
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-05_vague_6_questions_p"))
sys.argv = [sys.argv[0], SPRITES_ARG, OUT_ARG]

import maquettes_tier3 as m3  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

qp, t = m3.qp, m3.t
e_, save, LABEL = m3.e_, m3.save, m3.LABEL
RAGE, EVEIL, RAGE_C, DMG, RED = m3.RAGE, m3.EVEIL, m3.RAGE_C, m3.DMG, m3.RED
SHIELD_C = (59, 130, 246)          # 0xFF3B82F6, le bleu de l'armure (le texte de l'armure perdue)

# les altérations posées sur un ennemi : l'émoji de status_readout.dart, la valeur en rouge
WEAK = ("🥀", "1", RED)
POISON = ("🧪", "3", RED)
VULN = ("🎯", "2", RED)
BURN = ("🔥", "5", RED)
TRAIT = ("↩️", "50 %", m3.GREEN)   # un trait pour l'exemple : la riposte des slimes ; aucun ennemi du tier 3 n'en a


# --- les valeurs, a l'acte 11, niveau 8 ---------------------------------------------------------------------------

OGRE_MAX = m3.hp(60)
GARG_MAX = m3.hp(44)
_m10, _m9 = m3.mt(10), m3.mt(9)
MASSUE, R_MASSUE, R_FRAPPE = qp.eff(10, 10, _m10), qp.eff(13, 10, _m10), qp.eff(20, 10, _m10)
PIERCE = qp.eff(11, 9, _m9)
P_MASSUE = qp.attack_pip(MASSUE)


# --- la mort d'un ennemi ------------------------------------------------------------------------------------------

class Scene(qp.Scene):
    """La scene de maquettes_tier3.py, et un ennemi qui meurt (dying : la part de sa taille et de son opacite)."""

    def enemy(self, e):
        k = e.get("dying")
        if k is None:
            super().enemy(e)
            return
        m = e["m"]
        cx, cy = e["crown"]
        e["bar_top"] = cy - 86
        e["pip_boxes"] = [(cx - 40, e["bar_top"] - 61, cx + 40, e["bar_top"] - 28)]
        e["pile_top"] = (cx, cy - 147)
        e["body_center"] = (cx, (e["fy"] + cy) / 2)
        size = (max(1, round(e["body"].width * k)), max(1, round(e["body"].height * k)))
        left, top = round(e["fx"] - m["feetX"] * k), round(e["fy"] - m["ground"] * k)
        for im in (e["shadow"], e["body"]):
            small = im.resize(size, Image.NEAREST)
            small.putalpha(small.getchannel("A").point(lambda a: round(a * k)))
            self.canvas.alpha_composite(small, (left, top))


qp.Scene = Scene


# --- l'icone du coup perçant (P4 b) et la pastille de marque (P4 c) -----------------------------------------------

def pierce_icon(color):
    """Proposition : un bouclier (son contour, 2 pixels) traverse de gauche a droite par une fleche, 22 x 22, sans
    lissage : l'empennage a gauche, le fer qui ressort a droite. Le bouclier est evide d'un pixel autour de la hampe,
    pour qu'elle passe au travers."""
    shield = Image.new("L", (22, 22), 0)
    d = ImageDraw.Draw(shield)
    d.polygon([(5, 2), (16, 2), (16, 11), (11, 19), (10, 19), (5, 11)], fill=255)
    d.polygon([(7, 4), (14, 4), (14, 10), (11, 15), (10, 15), (7, 10)], fill=0)
    d.rectangle([4, 9, 17, 12], fill=0)
    arrow = Image.new("L", (22, 22), 0)
    a = ImageDraw.Draw(arrow)
    a.rectangle([2, 10, 16, 11], fill=255)
    a.polygon([(15, 6), (21, 10), (21, 11), (15, 15)], fill=255)
    for k in (0, 1):
        a.line([(k, 7), (k + 3, 10)], fill=255)
        a.line([(k, 14), (k + 3, 11)], fill=255)
    mask = Image.composite(Image.new("L", (22, 22), 255), shield, arrow)
    out = Image.new("RGBA", (22, 22), color + (0,))
    out.putalpha(mask)
    return out


_pip, _pip_width = t.pip, t.pip_width


def pip_width(value):
    """La pastille de marque, sans valeur, n'a que la place de son icone."""
    return 45 if value == "" else _pip_width(value)


def pip(canvas, left, bottom, icon, color, value, struck=False, hover=None):
    """t.pip, et l'icone du coup perçant ('pierce') a la place d'un glyphe Material."""
    if icon != "pierce" and value != "":
        return _pip(canvas, left, bottom, icon, color, value, struck, hover)
    d = ImageDraw.Draw(canvas)
    w = pip_width(value)
    box = [left, bottom - 33, left + w, bottom]
    d.rounded_rectangle(box, 10, fill=(12, 10, 16, 235))
    d.rounded_rectangle([box[0] + 1, box[1] + 1, box[2] - 1, box[3] - 1], 9, outline=(hover or color) + (255,),
                        width=3 if hover else 2)
    cy = bottom - 16.5
    ix = left + (w / 2 if value == "" else 22.5)
    if icon == "pierce":
        canvas.alpha_composite(pierce_icon(color), (round(ix - 11), round(cy - 11)))
    else:
        d.text((ix, cy), chr(t.CP[icon]), font=t.ICONS, fill=color + (255,), anchor="mm")
    if value:
        t.outlined(d, (left + 40.5, cy), value, t.f(22), color + (255,), anchor="lm")
    return box


t.pip, t.pip_width = pip, pip_width


# --- les fiches de l'Ogre -----------------------------------------------------------------------------------------

def ogre_info(pct, rage):
    """La fiche juste avant et juste apres le passage : l'intention annoncee reste la Massue (B189). Titre et phrase
    au libelle du genre (B180, A21 du fichier de lot) ; le nom ne vit que dans la ligne de phase. La Puissance est
    celle du jeu : stats.might d'un ennemi, ses degats de base a l'echelle d'apparition (combat_controller.dart)."""
    rule = (f"💢 En rage : Massue {R_MASSUE}, puis Frappe énorme {R_FRAPPE}." if rage
            else f"Sous 50 % de ses PV, la rage : Massue {R_MASSUE}, puis Frappe énorme {R_FRAPPE}.")
    return dict(title="OGRE BOURRIN", level=f"Niv. {m3.LVL}", hp=round(OGRE_MAX * pct), max=OGRE_MAX, armor=0,
                might=_m10, pips=[P_MASSUE], intent_name=qp.KIND_NAME["fr"][P_MASSUE[0]],
                sentence=f"Attaquera le héros pour {MASSUE} dégâts.", rule=rule, lang="fr")


# --- P1 : l'encoche apres le passage -------------------------------------------------------------------------------

def p1():
    ogre = lambda **kw: [e_("chevalier"), e_("ogre", pips=[P_MASSUE], **kw), e_("sorciere")]  # noqa: E731
    avant = qp.frame(ogre(pct=0.56, notch=0.5), None, label=LABEL, focus=1)
    lost = round(OGRE_MAX * 0.56) - round(OGRE_MAX * 0.44)
    for opt in "ab":
        nt = None if opt == "a" else 0.5
        apres = qp.frame(ogre(pct=0.44, notch=nt, statuses=[RAGE]), None,
                         [(1, 0, -60, "💢 Rage !", RAGE_C, 30), (1, 30, 0, f"-{lost}", DMG, 26)], label=LABEL, focus=1)
        heads = ["Avant : 56 %, l'encoche à 50 %", "Votre coup : 44 %, il enrage"]
        qp.seq(f"p1_{opt}_plateau", [avant, apres], heads, (0, 1))
        save(m3.panel([ogre_info(0.56, False), ogre_info(0.44, True)], ["Avant", "En rage"], notches=[0.5, nt]),
             f"p1_{opt}_fiches")
        # le pire : la Gargouille passee, a cote d'un Ogre qui ne l'est pas encore
        board = [e_("chevalier"), e_("garg_eveil", pct=0.44, notch=nt, statuses=[EVEIL]),
                 e_("ogre", pct=0.62, notch=0.5, pips=[P_MASSUE])]
        sc = Scene(board, label=LABEL)
        sc.render()
        g, o = sc.board[1], sc.board[2]
        top = min(b[1] for b in g["pip_boxes"] + o["pip_boxes"]) - 40
        save(sc.canvas, f"p1_{opt}_pire", (g["crown"][0] - 260, top, o["crown"][0] + 260, max(g["fy"], o["fy"]) + 15))
        zx0, zx1 = g["crown"][0] - 120, o["crown"][0] + 120
        zy0 = min(g["bar_top"], o["bar_top"]) - 70
        zy1 = max(g["bar_top"], o["bar_top"]) + 80
        save(sc.canvas, f"p1_{opt}_pire_zoom", (zx0, zy0, zx1, zy1), zoom=2)


# --- P2 : le coup mortel qui franchit le seuil ---------------------------------------------------------------------

def p2():
    out = {}
    for who, kind, awake, mx, shout in (("ogre", "ogre", None, OGRE_MAX, "💢 Rage !"),
                                        ("gargouille", "garg_pierre", "garg_eveil", GARG_MAX, "👁️ Éveil !")):
        hp0 = round(mx * 0.6)
        hit = round(mx * 0.7)
        out[who] = (hp0, mx, hit)
        status = RAGE if who == "ogre" else EVEIL
        # l'intention annoncee reste celle d'avant le coup (B189) : Massue, ou l'Armure de la pierre
        base = dict(pips=[P_MASSUE] if who == "ogre" else [("shield", m3.DEFEND, "+12")])

        def board(k, **kw):
            return [e_("chevalier"), e_(k, **dict(base, **kw)), e_("sorciere")]
        f1 = qp.frame(board(kind, hp=hp0, notch=0.5), None, label=LABEL, focus=1)
        dy_shout = -60 if who == "ogre" else -80
        for opt in "ab":
            k2 = awake if (opt == "b" and awake) else kind
            if opt == "a":
                f2 = qp.frame(board(kind, hp=0, notch=0.5), None, [(1, 30, 0, f"-{hp0}", DMG, 26)], label=LABEL, focus=1)
                f3 = qp.frame(board(kind, dying=0.5), None, [(1, 30, -40, f"-{hp0}", DMG, 26)], label=LABEL, focus=1)
            else:
                f2 = qp.frame(board(k2, hp=0, statuses=[status]), None,
                              [(1, 0, dy_shout, shout, RAGE_C, 30), (1, 30, 0, f"-{hp0}", DMG, 26)], label=LABEL, focus=1)
                f3 = qp.frame(board(k2, dying=0.5), None,
                              [(1, 0, dy_shout - 40, shout, RAGE_C, 30), (1, 30, -40, f"-{hp0}", DMG, 26)],
                              label=LABEL, focus=1)
            name = "L'Ogre" if who == "ogre" else "La Gargouille"
            shown = " : rien de plus" if opt == "a" else f" : « {shout.split(' ', 1)[1]} »"
            heads = [f"{name} à 60 % : {hp0}/{mx}", f"Votre coup de {hit}{shown}", "Puis : la mort"]
            qp.seq(f"p2_{opt}_{who}", [f1, f2, f3], heads, (1, 2))
    return out


# --- P3 : l'icone de phase dans la ligne des statuts ---------------------------------------------------------------

def p3_row(opt, traits, alts):
    """L'ordre de la ligne sous chaque option ; la Gargouille n'a pas de bonus."""
    if opt == "a":
        return traits + [EVEIL] + alts
    if opt == "b":
        return traits + alts + [EVEIL]
    return [EVEIL] + traits + alts


def p3():
    cases = [("Faiblesse et Poison", [], [WEAK, POISON]),
             ("Avec un trait, pour l'exemple", [TRAIT], [WEAK, POISON]),
             ("Le pire : quatre altérations", [], [WEAK, POISON, VULN, BURN])]
    pa = [qp.attack_pip(qp.eff(6, 9, _m9, hits=2), 2)]
    for opt in "abc":
        crops = []
        for _, traits, alts in cases:
            sc = Scene([e_("chevalier"), e_("garg_eveil", pct=0.44, pips=pa, statuses=p3_row(opt, traits, alts)),
                        e_("sorciere")], label=LABEL)
            sc.render()
            g = sc.board[1]
            cx, cy = g["crown"]
            box = (cx - 150, min(b[1] for b in g["pip_boxes"]) - 14, cx + 150, cy + 40)
            box = tuple(round(v) for v in box)
            crops.append(sc.canvas.crop(box).resize(((box[2] - box[0]) * 2, (box[3] - box[1]) * 2), Image.LANCZOS))
        save(qp.strip(crops, [c[0] for c in cases]), f"p3_{opt}")


# --- P4 : la lecture du coup perçant -------------------------------------------------------------------------------

def p4():
    total = PIERCE
    tier = qp.attack_pip(total)
    sentence = f"À son tour, Chevalier déchu attaquera le héros pour {total} dégâts, en ignorant son armure."
    kind_fr = qp.KIND_NAME["fr"][tier[0]]
    options = {
        "a": ([tier], f"{kind_fr} : {total}"),
        "b": ([("pierce", tier[1], str(total))], f"Attaque perçante : {total}"),
        "c": ([tier, ("pierce", SHIELD_C, "")], f"{kind_fr} : {total}"),
    }
    hero = dict(armor=15)
    for opt, (pips, label) in options.items():
        sc = Scene([e_("ogre", pips=[P_MASSUE]), e_("chevalier", pips=pips), e_("sorciere")], hero=hero, label=LABEL)
        sc.render()
        c = sc.board[1]
        boxes = c["pip_boxes"]
        t.pip(sc.canvas, boxes[0][0], boxes[0][3], pips[0][0], pips[0][1], pips[0][2], hover=pips[0][1])
        tb = t.tooltip(sc.canvas, boxes, label, sentence, pips[0][1])
        top = min(tb[1], boxes[0][1]) - 20
        save(sc.canvas, f"p4_{opt}", (960 - 480, top, 960 + 480, 1000))
        zb = (min(tb[0], boxes[0][0]) - 24, top, max(tb[2], boxes[-1][2]) + 24, max(tb[3], boxes[0][3]) + 70)
        save(sc.canvas, f"p4_{opt}_zoom", zb, zoom=2)
    # l'icone seule, agrandie x8, pour juger son dessin pixel par pixel
    big = Image.new("RGBA", (22 * 8 * 2 + 3 * 24, 22 * 8 + 48), qp.BG)
    for k, col in enumerate((tier[1], SHIELD_C)):
        big.alpha_composite(pierce_icon(col).resize((176, 176), Image.NEAREST), (24 + k * (176 + 24), 24))
    save(big, "p4_icone_x8")
    return total, tier


if __name__ == "__main__":
    os.makedirs(OUT_ARG, exist_ok=True)
    print("valeurs", dict(ogre_max=OGRE_MAX, garg_max=GARG_MAX, massue=MASSUE, r_massue=R_MASSUE,
                          r_frappe=R_FRAPPE, pierce=PIERCE))
    p1()
    print("p2", p2())
    p3()
    print("p4", p4())
