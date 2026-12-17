"""Maquettes des questions P2, P3 et P4 du fichier de lot de la vague 10 (les boss), en 1080p. D1 est un schema, dans
la page.

    python maquettes_lot10.py <dossier_des_sprites> <dossier_de_sortie> [p2 p3 p4]

<dossier_des_sprites> est celui de maquettes_boss.py (page des boss, 2026-12-16) : <nom>.png et <nom>_ombre.png, pour
araignee (l'Araignee venimeuse), slime_orage, slime_givre et slime_braise, copies de assets/data/enemies/<id>/, et pour
mere_araignees, roi_slimes, seigneur_cornu et couvee_3 a couvee_5, exportes de art_src/sprites/**/boss/*.aseprite par
art_src/tools/export_jeu.py (--calques Créature, puis --calques Ombre).

Le combat vient de maquettes_boss.py, les tetes et les couleurs des noeuds de maquettes_carte.py, importes sans les
modifier. Relu dans le code de feat/v0.7.0-boss le 16/12/2026, et redessine ici quand les maquettes des boss s'en
ecartaient :
  - une pastille d'un ennemi qui ne jouera pas : intent_texts.dart (Colors.white38, icone, liseré et valeur barree) ;
  - le cri d'une phase : enemy_card.dart _shout (l'icone puis le cri, 26 gras, 0xFFFF6E40 pour toute phase, entre la
    couronne et le centre du corps) ; les degats et l'armure perdue, au centre du corps (combat_entity.dart) ;
  - le voile d'armure : armor_veil.dart (armure / plus haut montant atteint, donc plein tant qu'elle est intacte) ;
  - les statuts : status_readout.dart (les emojis, rouge 0xFFFF5252, jaune pour une Foudre chargee ; la phase, puis les
    alterations, les charges, les bonus) ; le Gel d'un boss se lit sur 6 (charges/freeze.json) ;
  - les encoches : phase_notch.dart, et la regle de B309 (sous le texte des PV, la pointe seule) ;
  - la carte : map_screen.dart (la camera a 0,8 : un noeud de 70 fait 56 pixels a l'ecran ; ni zoom ni recadrage),
    map_node_widget.dart (70 px, opacites 0,4 / 1 / 0,2, l'anneau et l'icone a demi transparents hors d'atteinte),
    map_connection_painter.dart (tirets 12 et 8), map_legend.dart, map_tooltip_overlay.dart, player_pawn.dart,
    hero_mini_stats_panel.dart, map_node_generator.dart (trois boss a 167, 500 et 833, un etage tous les 200).
Les valeurs sont celles de B308, a l'acte 1. Ce que le fichier de lot ne dit pas est une proposition, signalee dans la
page : la place du « +N », le noeud survole a 102 px, les lignes neuves de la legende. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
SPRITES, OUT = (os.path.abspath(a) for a in sys.argv[1:3])
ASKED = sys.argv[3:]
sys.path.insert(0, os.path.join(REPO, "docs", "presentations", "2026-12-16_vague_10_boss"))
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_boss as mb  # noqa: E402
sys.argv = [sys.argv[0], SPRITES, OUT]
import maquettes_carte as mc  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter, ImageFont  # noqa: E402

t, qp, m3, m4, e_ = mb.t, mb.qp, mb.m3, mb.m4, mb.e_
RED, BLUE, YELLOW = t.RED, (64, 196, 255), (255, 255, 0)
SHOUT = (255, 110, 64)                                  # 0xFFFF6E40, le cri de toute phase
MOSS = (129, 199, 132)                                  # le vert mousse de P4
SKIP = (104, 103, 107)                                  # Colors.white38 sur le fond d'une pastille (12, 10, 16)
DEFEND = (68, 138, 255)                                 # 0xFF448AFF, la pastille d'armure
BARK = ("shield", DEFEND, "+24")
RAMURE = qp.attack_pip(28)
BAR_X, BAR_Y, BAR_W, BAR_H = 660, 28, 600, 28


def save(im, name, box=None, zoom=1):
    if box:
        im = im.crop(tuple(round(v) for v in box))
    if zoom != 1:
        im = im.resize((round(im.width * zoom), round(im.height * zoom)), Image.NEAREST if zoom >= 2 else Image.LANCZOS)
    im.convert("RGB").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(f'{name}.png" width="{im.width}" height="{im.height}"')


# --- le combat ---------------------------------------------------------------------------------------------------------

class Scene(mb.Scene):
    """La scene des boss, la barre d'apres B309 et le code : le voile, le gris, les encoches, quatre statuts et « +N »."""

    def __init__(self, board, **kw):
        super().__init__(board, **kw)
        for e in self.board:
            if e.get("frozen"):
                e["body"] = t.frost(e["body"])

    def placeholder_bar(self, e):
        c, d = self.canvas, ImageDraw.Draw(self.canvas)
        mx = e["hpmax"]
        cur, text = e.get("hp", mx), f"{e.get('hp', mx)}/{mx}"
        t.outlined(d, (960, 14), e["spec"]["name"], t.f(20), (255, 236, 179, 255), stroke=3)
        armor = e.get("armor", 0)
        t.health_bar(c, BAR_X, BAR_Y, BAR_W, BAR_H, cur / mx, t.ENEMY_FILL, text, 19, veil=armor / e.get("peak", armor or 1))
        half = d.textlength(text, font=t.f(19)) / 2 + 4
        for frac in e.get("notches", ()):
            if abs(BAR_X + BAR_W * frac - 960) <= half:
                tip_only(d, round(BAR_X + BAR_W * frac), BAR_Y + BAR_H + 2)
            else:
                m3.notch(c, BAR_X, BAR_Y + 1, BAR_W, BAR_H - 2, frac)
        x, boxes = 1274, []
        for k, (icon, color, value) in enumerate(e.get("pips", e["spec"]["pips"])):
            off = e.get("skip") or e.get("grey")
            boxes.append(t.pip(c, x, 58, icon, SKIP if off else color, value, struck=bool(e.get("skip"))))
            x += t.pip_width(value) + 6
        e["pip_boxes"] = boxes
        entries = ([(e["phase"], "", RED)] if e.get("phase") else []) + list(e.get("statuses", []))
        shown, hidden = entries[:4], entries[4:]
        if armor:
            shown = entries[:3] + [("🛡", str(armor), BLUE)]
            hidden = entries[3:]
        d = ImageDraw.Draw(c)
        for i, (glyph, value, color) in enumerate(shown):
            t.status_icon(d, 628 - 46 * (len(shown) - 1 - i), 42, plain(glyph), value, color)
        if hidden:                                      # la place du « +N » : une proposition, sous le bord de la barre
            d.rounded_rectangle([654, 60, 692, 82], 11, fill=(20, 20, 30, 240), outline=(118, 103, 52, 255), width=2)
            t.outlined(d, (673, 71), f"+{len(hidden)}", t.f(14), t.AMBER + (255,))


def plain(text):
    """Sans le selecteur d'emoji : PIL le compte comme un caractere de plus et decentre le dessin."""
    return text.replace(chr(0xFE0F), "")


def tip_only(d, x, tip):
    d.polygon([(x, tip), (x - 7, tip + 9), (x + 7, tip + 9)], fill=(10, 8, 14, 255))
    d.polygon([(x, tip + 2), (x - 5, tip + 8), (x + 5, tip + 8)], fill=(255, 236, 179, 255))


def boss_of(sc):
    return next(e for e in sc.board if e["spec"].get("boss"))


def cry_at(sc):
    """Entre la couronne et le centre du corps (enemy_card.dart, _shout)."""
    e = boss_of(sc)
    return (960, (e["crown"][1] + e["body_center"][1]) / 2)


def play(board, cry=None, floats=(), after=None, **kw):
    """Une scene ; cry : (texte, couleur), a la place du cri ; floats : (dx, dy depuis le centre du corps, texte,
    couleur)."""
    sc = Scene(board, **kw)
    boss = boss_of(sc)
    boss["body_center"] = (boss["fx"], (boss["fy"] + boss["crown"][1]) / 2)
    cx, cy = boss["body_center"]
    sc.floats = [((cx + dx, cy + dy), plain(text), col) for dx, dy, text, col in floats]
    for text, col in ([cry] if isinstance(cry, tuple) else cry or []):
        sc.floats.append((cry_at(sc), plain(text), col))
    sc.render()
    if after:
        after(sc)
    return sc


WIDE = (360, 0, 1560, 640)                              # 1200 de large : la page la montre a sa taille reelle
LEFT = (440, 0, 960, 92)                                # les statuts et le debut de la barre


# --- P2 : les phases ----------------------------------------------------------------------------------------------------

KING = "Il se divise !"
WEAK, VULN = ("🥀", "2", RED), ("🎯", "1", RED)


def shock(v):
    return ("⚡", v, YELLOW if "/" not in v else RED)


def slime(kind, **kw):
    hp, hit = {"s_orage": (14, 6), "s_givre": (14, 5), "s_braise": (14, 5)}[kind]
    return e_(kind, hpmax=hp, pips=[qp.attack_pip(hit), t.ENEMIES[kind]["pips"][1]], **kw)


def king(pct, icon, statuses, charge, left=3):
    return e_("roi", hpmax=100, pct=pct, phase=icon, statuses=statuses, pips=[qp.attack_pip(10), charge],
              notches=(0.75, 0.5, 0.25)[left - 1:])


def p2_king():
    """Realiste : l'encoche des 75 %, un peu de Gel. Pire : celle des 50 %, Faiblesse, Foudre, Gel et Feu.
    Au passage, le coup annonce garde son element (B300, A21)."""
    bolt, frost = mb.FOUDRE + ("1",), mb.GEL + ("2",)
    for opt, icons in (("a", ("💧", "💧")), ("b", ("⚡", "❄️"))):
        sc = play([king(0.71, icons[0], [("❄️", "2/6", RED)], bolt, left=2), slime("s_orage")], cry=(f"{icons[0]} {KING}", SHOUT),
                  floats=[(-20, 30, "-8", t.DMG)])
        save(sc.canvas, f"p2_{opt}_reel", WIDE)
        save(sc.canvas, f"p2_{opt}_reel_zoom", LEFT, 2)
        sc = play([slime("s_givre"), king(0.46, icons[1], [WEAK, shock("2/3"), ("❄️", "4/6", RED), ("🔥", "5", RED)], frost, left=3),
                   slime("s_orage", pct=0.6)],
                  cry=(f"{icons[1]} {KING}", SHOUT), floats=[(-20, 30, "-12", t.DMG)])
        save(sc.canvas, f"p2_{opt}_pire", WIDE)
        save(sc.canvas, f"p2_{opt}_pire_zoom", LEFT, 2)
    # avec le Vulnerable en plus, dans l'ordre du jeu : le Gel passe dans le « +N »
    sc = play([king(0.46, "💧", [WEAK, VULN, shock("2/3"), ("❄️", "4/6", RED), ("🔥", "5", RED)], frost, left=3)])
    save(sc.canvas, "p2_cache_zoom", LEFT, 2)
    # un seul statut, la Foudre du joueur, a cote de l'icone de b
    sc = play([king(0.71, "⚡", [shock("2/3")], bolt, left=2), slime("s_orage")])
    save(sc.canvas, "p2_b_foudre_zoom", LEFT, 2)


SPIDER = [qp.attack_pip(6), ("science_r", mb.POISON, "1")]
BITE = [qp.attack_pip(12), ("science_r", mb.POISON, "1")]
MEAL = ("favorite_r", mb.HEAL, "+48")


def mother(hp, phase, pips, **kw):
    return e_("mere", hpmax=120, hp=hp, phase=phase, pips=pips, **kw)


def p2_mother():
    spider = lambda: e_("araignee", hpmax=48, pips=SPIDER)  # noqa: E731
    nest = lambda n=2: e_("couvee5", hpmax=10, pips=[mb.wait(n)], notches=(0.67, 0.34))  # noqa: E731
    sc = play([spider(), mother(58, "🍖", BITE), nest()], cry=("🍖 Affamée !", SHOUT), floats=[(-20, 30, "-9", t.DMG)])
    save(sc.canvas, "p2_mere_1", WIDE)

    def festin(sc):
        m4.target_mark(sc.canvas, sc.board[0], "favorite_r", mb.HEAL)
        t.tooltip(sc.canvas, boss_of(sc)["pip_boxes"], "Festin : +48 PV",
                  "Dévorera l'Araignée venimeuse et regagnera ses PV restants. Sans petit, Morsure furieuse : 24 dégâts.", mb.HEAL)
    sc = play([spider(), mother(58, "🍖", [MEAL]), nest()], after=festin)
    save(sc.canvas, "p2_mere_2", WIDE)
    sc = play([mother(106, "🍖", [("group_add", mb.BUFF, "+1")]), nest(1)])
    save(sc.canvas, "p2_mere_3", WIDE)
    sc = play([mother(55, "💢", [qp.attack_pip(24), ("science_r", mb.POISON, "1")])], cry=("💢 En colère !", SHOUT))
    cries = [sc]
    cries.append(play([slime("s_givre"), king(0.22, "👑", [], mb.FEU + ("1",), left=4), slime("s_orage"), slime("s_braise")],
                      cry=("👑 Le Roi se dresse !", SHOUT)))
    cries.append(play([e_("seigneur", hpmax=110, hp=52, phase="🌲", pips=[qp.attack_pip(4, 3)])], cry=("🌲 La forêt s'éveille !", SHOUT)))
    # les icones des phases, seules a gauche de la barre, sur le decor de la foret
    icons = Image.new("RGBA", (5 * 80, 56))
    for i, icon in enumerate(("🍖", "💢", "💧", "👑", "🌲")):
        sc = play([e_("seigneur", hpmax=110, hp=52, phase=icon, pips=[qp.attack_pip(10)])])
        icons.paste(sc.canvas.crop((596, 14, 676, 70)), (80 * i, 0))
    save(icons, "p2_icones_zoom", zoom=3)
    for name, sc in zip(("mere", "roi", "seigneur"), cries):
        save(sc.canvas, f"p2_cri_{name}", (470, 0, 1450, 400))


def sheets():
    """La fiche : l'etat d'une phase s'y lit, et nulle part ailleurs (status_readout.dart, ofPhase)."""
    group = [("group_add", mb.BUFF, "+1")]
    infos = [
        dict(title="MÈRE DES ARAIGNÉES", level="", hp=106, max=120, armor=0, might=6, pips=group, intent_name="Invocation",
             sentence="À son tour, Mère des araignées invoquera un Couvée à ses côtés (il en a 1 sur 2).", sections=[],
             under_intent=[("🍖 Vorace : Invocation : +1, puis Attaque : 6, puis Attaque Lourde : 12.", None, t.HINT)]),
        dict(title="ROI DES SLIMES", level="", hp=71, max=100, armor=0, might=10, pips=[qp.attack_pip(10), mb.GEL + ("2",)],
             intent_name="Attaque", sentence="À son tour, Roi des slimes attaquera le héros pour 10 dégâts et lui posera 2 Gel.", sections=[],
             under_intent=[("💧 Divisé : Attaque : 10, puis Attaque : 10.", None, t.HINT),
                           ("Sous 50 % de ses PV, la division : Attaque : 10, à chaque tour.", None, t.HINT)]),
    ]
    pad, s = 12, 1
    probe = Image.new("RGBA", (400, 600), (0, 0, 0, 0))
    for name, info in zip(("mere", "roi"), infos):
        h = t.sheet(probe, 0, 0, info, s)[3]
        out = Image.new("RGBA", (310 + 2 * pad, h + 2 * pad), qp.BG)
        t.sheet(out, pad, pad, info, s)
        save(out, f"p2_fiche_{name}")


def p2():
    p2_king()
    p2_mother()
    sheets()


# --- P4 : l'ecorce casse --------------------------------------------------------------------------------------------------

P4_BOX = (470, 0, 1490, 560)
PIP_BOX = (1250, 12, 1490, 72)
TITLE = "Attaque Dévastatrice : 28"
BLOW = "À son tour, Seigneur cornu attaquera le héros pour 28 dégâts."


def lord(hp, pips, **kw):
    return e_("seigneur", hpmax=110, hp=hp, pips=pips, **dict(dict(notches=(0.5,)), **kw))


def struck_tooltip(sc, label, sentence, color):
    box = t.tooltip(sc.canvas, boss_of(sc)["pip_boxes"], label, sentence, color)
    d = ImageDraw.Draw(sc.canvas)
    d.line([(box[0] + 14, box[1] + 19), (box[0] + 14 + d.textlength(label, font=t.f(13)), box[1] + 19)], fill=color + (255,), width=1)


def p4():
    yields = ("L'écorce cède !", MOSS)
    hit = [(-45, 45, "🛡️ -9", t.SHIELD_TXT), (45, 60, "-5", t.DMG)]
    intact = play([lord(85, [RAMURE], armor=24, peak=24)], after=lambda s: t.tooltip(
        s.canvas, boss_of(s)["pip_boxes"], TITLE, BLOW + " Annulé s'il ne lui reste plus d'Armure à la fin de votre tour.", qp.DEVAST))
    save(intact.canvas, "p4_avant", P4_BOX)
    worn = play([lord(85, [RAMURE], armor=9, peak=24)], floats=[(-20, 45, "🛡️ -15", t.SHIELD_TXT)])
    save(worn.canvas, "p4_entame", P4_BOX)
    for opt, cry, kw in (("a", yields, dict(pips=[RAMURE], skip=True)), ("b", yields, dict(pips=[RAMURE[:2] + ("0",)], grey=True)),
                         ("c", None, dict(pips=[RAMURE], skip=True))):
        sc = play([lord(80, **kw)], cry=cry, floats=hit)
        save(sc.canvas, f"p4_{opt}", P4_BOX)
        if opt != "c":                                  # la pastille de c est celle de a
            save(sc.canvas, f"p4_{opt}_zoom", PIP_BOX, 2)
    sc = play([lord(80, [RAMURE], skip=True)],
              after=lambda s: struck_tooltip(s, TITLE, "Sans Armure, ce coup ne partira pas.", (189, 189, 189)))
    save(sc.canvas, "p4_bulle", (960, 0, 1560, 170))
    # gele au tour de l'Ecorce, puis la Ramure nait annulee
    sc = play([lord(85, [BARK], frozen=True, skip=True, statuses=[("❄️", "Gelé", RED)])])
    save(sc.canvas, "p4_gel_1", P4_BOX)
    sc = play([lord(78, [RAMURE], skip=True)])
    save(sc.canvas, "p4_gel_2", P4_BOX)
    # le meme coup brise l'ecorce et franchit les 50 % : deux textes au meme point
    sc = play([lord(52, [RAMURE], skip=True, phase="🌲", notches=())], cry=[yields, ("🌲 La forêt s'éveille !", SHOUT)], floats=hit)
    save(sc.canvas, "p4_double", P4_BOX)


# --- P3 : la carte ----------------------------------------------------------------------------------------------------------

CAM, SS = 0.8, 4                                        # la camera de map_screen.dart ; le surechantillonnage
BODY_TOP = 56                                           # la barre du haut, hors de la carte
VIEW = (560, 1360)                                      # les 1000 px de la carte, a l'ecran
BROWN, TAN, CREAM = (74, 55, 40), (210, 180, 140), (232, 213, 181)
GREEN_A, RED_A, AMBER_M, BLUE_A, PURPLE_A = (105, 240, 174), (255, 82, 82), (255, 193, 7), (68, 138, 255), (124, 77, 255)
t.CP.update(warning=0xF02A0, cart=0xF37F, help=0xE30B, check=0xE159, pin=0xE498, layers=0xF847, coin=0xE3F7, pause=0xE47F,
            heart=0xE25B, mana=0xF0306, shield_o=0xF379, casino=0xEF32, bolt_o=0xEEDD, chart=0xF5A9, inventory=0xF134)
KINDS = {"combat": ("flash_on", (255, 255, 255)), "elite": ("warning", RED_A), "shop": ("cart", AMBER_M),
         "rest": ("night", GREEN_A), "event": ("help", BLUE_A)}
BOSSES = ("seigneur", "mere", "roi")
# (x, y de la carte, genre), du sommet vers le bas ; un etage tous les 200, le milieu force en elite
FLOORS = [[(167, 80, "boss"), (500, 80, "boss"), (833, 80, "boss")],
          [(250, 280, "rest"), (750, 280, "rest")],
          [(167, 480, "combat"), (500, 480, "event"), (833, 480, "combat")],
          [(125, 680, "shop"), (375, 680, "combat"), (625, 680, "combat"), (875, 680, "event")],
          [(500, 880, "elite")]]
LINKS = [(1, 0, 0, 0), (1, 0, 0, 1), (1, 1, 0, 1), (1, 1, 0, 2), (2, 0, 1, 0), (2, 1, 1, 0), (2, 1, 1, 1), (2, 2, 1, 1),
         (3, 0, 2, 0), (3, 1, 2, 0), (3, 1, 2, 1), (3, 2, 2, 1), (3, 3, 2, 2), (4, 0, 3, 0), (4, 0, 3, 1), (4, 0, 3, 2), (4, 0, 3, 3)]
TRAIL = {(3, 2), (2, 1), (1, 1), (4, 0)}                # les noeuds faits ; le repos (1, 1) est le noeud courant
# (diametre du noeud de boss, opacite hors d'atteinte, rayon et decalage de la pastille)
OPTIONS = {"a": (84, 1.0, 17, 34, 32), "b": (70, 0.2, 14, 28, 27), "c": (84, 0.5, 17, 34, 32)}


def icon_font(size):
    return ImageFont.truetype(t.ICONS.path, max(1, round(size)))


def parchment(w, h, top):
    """Le degrade radial du conteneur de la carte (3000 x 5000, rayon 1,5), vu par la camera posee sur le repos."""
    stops = ((245, 222, 179), (232, 213, 181), (210, 180, 140))
    small = Image.new("RGB", (48, 48))
    for i in range(48):
        for j in range(48):
            sx, sy = w * (i + 0.5) / 48, top + h * (j + 0.5) / 48
            dx, dy = (sx - 960) / CAM, (sy - 596) / CAM + 280 + 1000 - 2500
            u = min(1.0, math.hypot(dx, dy) / 4500) * 2
            a, b = (stops[0], stops[1]) if u < 1 else (stops[1], stops[2])
            k = u if u < 1 else u - 1
            small.putpixel((i, j), tuple(round(p + (q - p) * k) for p, q in zip(a, b)))
    return small.resize((w, h), Image.BICUBIC).convert("RGBA")


def node_layer(size, ring, width, icon=None, icon_size=35, head=None, bg=mc.NODE, dim=False, glow=None, reward=None, k=CAM * SS):
    """Un noeud, a l'echelle k : le disque, l'anneau a l'interieur de son bord, l'icone ou la tete, puis la pastille."""
    half = round((size / 2 + 40) * k)
    im = Image.new("RGBA", (2 * half, 2 * half))
    if glow:
        color, blur, spread = glow
        r = (size / 2 + spread) * k
        g = Image.new("RGBA", im.size, color + (0,))
        ImageDraw.Draw(g).ellipse((half - r, half - r, half + r, half + r), fill=color + (128,))
        im.alpha_composite(g.filter(ImageFilter.GaussianBlur(blur * k / 2)))
    d, r, alpha = ImageDraw.Draw(im), size / 2 * k, 128 if dim else 255
    d.ellipse((half - r, half - r, half + r, half + r), fill=bg + (255,))
    if head:
        name, box, _ = mc.HEADS[head]
        inner = round(2 * (size / 2 - width) * k)
        px = round(inner / SS)                          # la tete passe d'abord a ses pixels d'ecran
        face = Image.open(os.path.join(SPRITES, name + ".png")).convert("RGBA").crop(box).resize((px, px), Image.LANCZOS)
        face = face.resize((inner, inner), Image.BICUBIC)
        mask = Image.new("L", (inner, inner))
        ImageDraw.Draw(mask).ellipse((0, 0, inner - 1, inner - 1), fill=255)
        clipped = Image.new("RGBA", face.size)
        clipped.paste(face, (0, 0), mask)
        im.alpha_composite(clipped, (half - inner // 2, half - inner // 2))
    over = Image.new("RGBA", im.size)
    od = ImageDraw.Draw(over)
    od.ellipse((half - r, half - r, half + r, half + r), outline=ring + (alpha,), width=round(width * k))
    if icon:
        od.text((half, half), chr(t.CP[icon]), font=icon_font(icon_size * k), fill=ring + (alpha,), anchor="mm")
    if reward:
        name, color, pr, dx, dy = reward
        x, y, rr = half + dx * k, half + dy * k, pr * k
        od.ellipse((x - rr, y - rr, x + rr, y + rr), fill=mc.NODE + (255,))
        od.ellipse((x - rr, y - rr, x + rr, y + rr), outline=color + (alpha,), width=round(2 * k))
        od.text((x, y), chr(t.CP[name]), font=icon_font(pr * 19 / 17 * k), fill=color + (alpha,), anchor="mm")
    im.alpha_composite(over)
    return im


def boss_layer(opt, i, reachable, hovered=False, k=CAM * SS):
    size, faded, pr, dx, dy = OPTIONS[opt]
    icon, color, _ = mc.REWARDS[i]
    width = 3 if size == 84 else 2
    if hovered:                                         # 85 pour 70 aujourd'hui ; la meme proportion
        grown = size * 85 / 70
        g = grown / size
        im = node_layer(grown, (255, 255, 255), 4, head=BOSSES[i], glow=(color, 20, 4), reward=(icon, color, pr * g, dx * g, dy * g), k=k)
    else:
        im = node_layer(size, color, width, head=BOSSES[i], dim=not reachable, reward=(icon, color, pr, dx, dy), k=k)
    return fade(im, 1.0 if reachable else faded)


def fade(im, opacity):
    if opacity < 1:
        im.putalpha(im.getchannel("A").point(lambda a: round(a * opacity)))
    return im


def dashes(d, a, b, color, width, k):
    length = math.dist(a, b)
    ux, uy = (b[0] - a[0]) / length, (b[1] - a[1]) / length
    s = 0.0
    while s < length:
        e = min(length, s + 12 * k)
        d.line((a[0] + ux * s, a[1] + uy * s, a[0] + ux * e, a[1] + uy * e), fill=color, width=round(width * k))
        s += 20 * k


def world(opt, reached, hover=None):
    """Les 1080 x 1024 pixels de la carte, sous la barre du haut ; reached : le joueur a fini le repos de droite."""
    w, h = VIEW[1] - VIEW[0] + 280, 1080 - BODY_TOP
    k = CAM * SS
    left = VIEW[0] - 140
    at = lambda x, y: ((960 + (x - 500) * CAM - left) * SS, ((y - 280) * CAM + 596 - BODY_TOP) * SS)  # noqa: E731
    im = parchment(w, h, BODY_TOP).resize((w * SS, h * SS), Image.BICUBIC)
    lines = Image.new("RGBA", im.size, BROWN + (0,))
    ld = ImageDraw.Draw(lines)
    for f0, i0, f1, i1 in LINKS:
        a, b = FLOORS[f0][i0][:2], FLOORS[f1][i1][:2]
        lit = hover is not None and (f0, i0, f1, i1) == (1, 1, 0, hover)
        dashes(ld, at(*a), at(*b), (139, 69, 19, 255) if lit else BROWN + (80,), 5 if lit else 3, k)
    im.alpha_composite(lines)
    for f in range(len(FLOORS) - 1, -1, -1):
        for i, (x, y, kind) in enumerate(FLOORS[f]):
            px, py = at(x, y)
            if kind == "boss":
                lay = boss_layer(opt, i, reached and i in (1, 2), hover == i)
            else:
                icon, color = KINDS[kind]
                done, current = reached and (f, i) in TRAIL, reached and (f, i) == (1, 1)
                lay = node_layer(70, (255, 235, 59) if current else color, 4 if current else 2, icon, dim=not current,
                                 bg=(42, 42, 64) if current else mc.NODE, glow=((255, 235, 59), 15, 2) if current else None)
                if current:                             # l'icone garde la couleur du repos
                    ImageDraw.Draw(lay).text((lay.width / 2, lay.height / 2), chr(t.CP[icon]), font=icon_font(35 * k), fill=color + (255,), anchor="mm")
                fade(lay, 0.4 if done else 0.2)
                if done:
                    ImageDraw.Draw(im).text((px, py + 45 * k), chr(t.CP["check"]), font=icon_font(20 * k), fill=(76, 175, 80, 255), anchor="mm")
            im.alpha_composite(lay, (round(px - lay.width / 2), round(py - lay.height / 2)))
    if reached:
        px, py = at(750, 280)
        d = ImageDraw.Draw(im)
        cy = py - 45 * k
        halo = Image.new("RGBA", im.size, (255, 255, 255, 0))
        ImageDraw.Draw(halo).ellipse((px - 22 * k, cy - 22 * k, px + 22 * k, cy + 22 * k), fill=(255, 255, 255, 150))
        im.alpha_composite(halo.filter(ImageFilter.GaussianBlur(5 * k)))
        d = ImageDraw.Draw(im)
        d.ellipse((px - 20 * k, cy - 20 * k, px + 20 * k, cy + 20 * k), fill=(255, 255, 255, 255))
        d.polygon([(px - 5 * k, py - 25 * k), (px + 5 * k, py - 25 * k), (px, py - 15 * k)], fill=(255, 255, 255, 255))
        d.text((px, cy), chr(t.CP["pin"]), font=icon_font(32 * k), fill=BLUE_A + (255,), anchor="mm")
    return im.resize((w, h), Image.LANCZOS), left


PANEL = (74, 55, 40, 230)


def panel(rows, width, s):
    """Un panneau brun de la carte ; rows : (hauteur, dessin(d, x, y, s))."""
    h = sum(r[0] for r in rows) + 24
    im = Image.new("RGBA", (round(width * s), round(h * s)))
    ImageDraw.Draw(im).rounded_rectangle((0, 0, im.width - 1, im.height - 1), 12 * s, fill=PANEL, outline=TAN + (255,), width=round(s))
    y = 12
    for height, draw in rows:
        draw(ImageDraw.Draw(im), 12, y, s)
        y += height
    return im


def legend(new, s=1):
    """map_legend.dart ; new : les trois lignes des boss disent la recompense, une quatrieme dit l'adversaire."""
    def title(text, color=CREAM):
        return 16, lambda d, x, y, s: d.text((x * s, (y + 8) * s), text, font=t.f(round(12 * s)), fill=color + (255,), anchor="lm")

    def rule(height):
        return height, lambda d, x, y, s: d.line((x * s, (y + height / 2) * s, (width - 12) * s, (y + height / 2) * s), fill=(255, 255, 255, 61), width=round(s))

    def item(icon, color, label):
        def draw(d, x, y, s):
            if icon in t.CP:
                d.text(((x + 10) * s, (y + 14) * s), chr(t.CP[icon]), font=icon_font(20 * s), fill=color + (255,), anchor="mm")
            else:
                d.text(((x + 10) * s, (y + 14) * s), icon, font=t.emo(round(14 * s)), embedded_color=True, anchor="mm")
            d.text(((x + 28) * s, (y + 14) * s), label, font=t.f(round(12 * s), False), fill=(255, 255, 255, 179), anchor="lm")
        return 28, draw

    labels = ("Récompense : Cartes", "Récompense : XP & Or x3", "Récompense : Relique") if new else \
        ("Boss (Récompense Cartes)", "Boss (XP & Or x3)", "Boss (Récompense Relique)")
    rows = [title("LÉGENDE"), rule(16), item("flash_on", (255, 255, 255), "Combat Normal"), item("warning", RED_A, "Combat Élite"),
            item("cart", AMBER_M, "Boutique Marchand"), item("night", GREEN_A, "Camp de Repos"), item("help", BLUE_A, "Événement Inconnu"),
            item("🔄", None, "Autel des Reliques"), item("layers", PURPLE_A, "Puits d'échange"), rule(12)]
    if new:
        rows.append(item("💀", None, "La tête : le boss à affronter"))
    rows += [item(icon, color, label) for (icon, color, _), label in zip(mc.REWARDS, labels)]
    probe = ImageDraw.Draw(Image.new("L", (1, 1)))
    longest = max(probe.textlength(x, font=t.f(120, False)) / 10 for x in labels + (("La tête : le boss à affronter",) if new else ()))
    width = round(24 + 28 + longest) + 1
    return panel(rows, width, s)


def stats_panel():
    """hero_mini_stats_panel.dart, sans ses deux boutons."""
    def row(icon, color, text):
        return 22, lambda d, x, y, s: (d.text((x + 10, y + 8), chr(t.CP[icon]), font=icon_font(16), fill=color + (255,), anchor="mm"),
                                       d.text((x + 26, y + 8), text, font=t.f(12), fill=CREAM + (255,), anchor="lm"))

    def bar(d, x, y, s):
        d.text((x + 2, y + 8), "XP: 64/120", font=t.f(10), fill=CREAM + (255,), anchor="lm")
        d.text((x + 167, y + 8), "Niv. 3", font=t.f(9), fill=(255, 215, 64, 255), anchor="rm")
        d.rounded_rectangle((x + 2, y + 22, x + 167, y + 28), 3, fill=(0, 0, 0, 97))
        d.rounded_rectangle((x + 2, y + 22, x + 90, y + 28), 3, fill=(255, 215, 64, 255))
    rows = [(28, lambda d, x, y, s: d.text((x + 2, y + 8), "STATS DU HÉROS", font=t.f(11), fill=CREAM + (255,), anchor="lm")),
            row("heart", RED_A, "58/76 PV"), row("mana", (24, 255, 255), "3/3 Mana"), row("flash_on", (255, 171, 64), "0 Puissance"),
            row("shield_o", BLUE, "+0 Maîtrise"), row("casino", (255, 215, 64), "0 Chance"), row("bolt_o", RED_A, "5% Critique (x1.5)"), (30, bar)]
    return panel(rows, 195, 1)


def screen(opt, reached, hover=None, tip=None):
    """L'ecran entier de la carte, en 1080p."""
    im = parchment(1920, 1080, 0)
    ImageDraw.Draw(im).rectangle((0, 0, 1920, BODY_TOP - 1), fill=CREAM + (255,))
    layer, left = world(opt, reached, hover)
    im.alpha_composite(layer, (left, BODY_TOP))
    d = ImageDraw.Draw(im)
    d.text((960, 28), "Carte du Monde - Acte 1", font=t.f(22), fill=BROWN + (255,), anchor="mm")
    d.text((1800, 28), chr(t.CP["coin"]), font=icon_font(24), fill=(139, 69, 19, 255), anchor="mm")
    d.text((1816, 28), "84", font=t.f(18), fill=(139, 69, 19, 255), anchor="lm")
    d.text((1892, 28), chr(t.CP["pause"]), font=icon_font(24), fill=BROWN + (255,), anchor="mm")
    x = 24
    for icon, label in (("style", "MON DECK"), ("chart", "STATS"), ("inventory", "RELIQUES"), ("casino", "CHANCES")):
        d.text((x + 10, 28), chr(t.CP[icon]), font=icon_font(20), fill=BROWN + (255,), anchor="mm")
        d.text((x + 26, 28), label, font=t.f(11), fill=BROWN + (255,), anchor="lm")
        x += 106
    for part, right in ((legend(new=True), False), (stats_panel(), True)):
        im.alpha_composite(part, (1900 - part.width if right else 20, 1060 - part.height))
    if tip:
        tooltip(im, *tip)
    return im


def tooltip(im, title, text):
    """map_tooltip_overlay.dart : de bord a bord, 40 de marge, a 100 sous la barre du haut."""
    x0, y0, x1, y1 = 40, BODY_TOP + 100, 1880, BODY_TOP + 100 + 93
    sh = Image.new("RGBA", im.size)
    ImageDraw.Draw(sh).rounded_rectangle((x0 - 5, y0 - 5, x1 + 5, y1 + 5), 12, fill=(0, 0, 0, 100))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(7)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((x0, y0, x1, y1), 12, fill=(244, 236, 216, 255), outline=(139, 69, 19, 255), width=2)
    d.text((x0 + 18, y0 + 30), title, font=t.f(18), fill=(139, 69, 19, 255), anchor="lm")
    d.line((x0 + 18, y0 + 50, x1 - 18, y0 + 50), fill=(215, 208, 190, 255))
    d.text((x0 + 18, y0 + 68), text, font=t.f(14, False), fill=BROWN + (255,), anchor="lm")


def p3():
    crop = (540, 340, 1380, 720)
    for opt in OPTIONS:
        for state, reached in (("debut", False), ("atteignable", True)):
            im = screen(opt, reached)
            save(im, f"p3_{opt}_{state}", crop)
            if state == "debut":
                heads = [im.crop((x - 45, 436 - 45, x + 45, 436 + 45)) for x in (693, 960, 1226)]
                strip = Image.new("RGBA", (270, 90))
                for i, part in enumerate(heads):
                    strip.paste(part, (90 * i, 0))
                save(strip, f"p3_{opt}_zoom", zoom=2)
    tip = ("Mère des araignées (XP x3)",
           "Le triple d'XP et d'or, et une rune de votre deck, si l'une peut encore monter, gagne un niveau.")
    save(screen("a", True, hover=1, tip=tip), "p3_a_ecran")
    # l'anneau : hors d'atteinte, atteignable, survole
    strip = Image.new("RGBA", (3 * 130, 130))
    for i, (reachable, hovered) in enumerate(((False, False), (True, False), (True, True))):
        tile = parchment(130, 130, 372)
        big = boss_layer("a", 1, reachable, hovered)
        tile.alpha_composite(big.resize((round(big.width / SS), round(big.height / SS)), Image.LANCZOS), (round(65 - big.width / SS / 2), round(62 - big.height / SS / 2)))
        strip.paste(tile, (130 * i, 0))
    save(strip, "p3_anneau", zoom=2)
    old, new = legend(False), legend(True)
    out = Image.new("RGBA", (old.width + new.width + 60, new.height + 40), (232, 213, 181, 255))
    out.alpha_composite(old, (20, 20 + new.height - old.height))
    out.alpha_composite(new, (old.width + 40, 20))
    save(out, "p3_legende")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for q in ASKED or ("p2", "p3", "p4"):
        {"p2": p2, "p3": p3, "p4": p4}[q]()
