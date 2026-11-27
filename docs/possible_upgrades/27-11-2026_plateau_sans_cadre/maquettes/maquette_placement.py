"""Les reponses du proprietaire a Q9, Q11 et Q13 (27/11/2026), sur le melange retenu pour l'interface.

    python maquette_placement.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

Q9, le placement : le moteur place lui-meme les ennemis du combat sur l'arc, d'apres la largeur reelle de chaque
sprite (son alpha). Jusqu'a cinq, ils prennent les places de l'arc, a 32 degres l'une de l'autre ; a six, l'ecart se
resserre. Si un bord deborde de l'ecran, l'arc se resserre degre par degre. Si deux voisins se touchent, ils sont ranges cote a cote, au plus pres, groupe centre. S'ils ne tiennent
pas, deux traitements a comparer : « reduire » (tous a la meme echelle, non entiere) ou « echelonner » (un sur deux
recule et monte, en partie derriere ses voisins, a sa taille ; la moitie la moins haute recule, et jamais
sous la barre du haut).
Q11, la barre : posee au-dessus du pixel opaque le plus haut du sprite, centree sur ses pieds.
Q13, les statuts : trois icones, les malus d'abord ; au-dela, une pastille « +N » en bas a droite ; au survol, les
autres apparaissent en dessous.

Ecrit <sortie>_un.png, _trois.png, _six.png, _six_grands_reduire.png, _six_grands_echelonner.png, _statuts.png et
_echelle.png (le Kobold a x1 et reduit, en gros plan).
C'est une maquette, pas le jeu.
"""
import math
import sys

import maquette_interfaces as mi  # noqa: E402  (lit sys.argv[1] comme dossier des outils)
from PIL import Image, ImageDraw

mb, dc = mi.mb, mi.dc
U = mb.U
CX, RX, RY = 960, 760, 300
XMIN, XMAX = 190, 1730   # la bande de l'ecran ouverte aux ennemis
GAP = 24                 # l'ecart minimal entre deux silhouettes voisines
LIFT = 80                # de combien recule et monte un ennemi echelonne
POISON = ("\U0001F9EA", "3", mi.RED)
KINDS = dict(slime=0, kobold=1, gobelin=2, squelette=3, faucheuse=4)


def arc_y(fx):
    t = max(0.0, 1 - ((fx - CX) / RX) ** 2)
    return mi.HERO_FEET - 110 - RY * math.sqrt(t)


def extents(im):
    x0, _, x1, _ = im.getchannel("A").getbbox()
    return im.width / 2 - x0, x1 - im.width / 2   # a gauche et a droite des pieds


def place(specs, mode):
    """Les pieds de chaque ennemi, son echelle et s'il recule : (fx, fy, k, recule), puis le traitement retenu."""
    n = len(specs)
    ext = [extents(s["im"]) for s in specs]
    widths = [a + b for a, b in ext]
    step0 = 32 if n <= 5 else 128 / (n - 1)
    step = step0
    while step >= 12:  # l'arc se resserre d'abord, degre par degre, si un bord deborde de l'ecran
        xs = [CX + RX * math.sin(math.radians((k - (n - 1) / 2) * step)) for k in range(n)]
        fits = all(xs[k + 1] - xs[k] >= ext[k][1] + ext[k + 1][0] + GAP for k in range(n - 1))
        if fits and xs[0] - ext[0][0] >= XMIN and xs[-1] + ext[-1][1] <= XMAX:
            how = "les places de l'arc" + (f", resserrees a {step:.0f} degres" if step < step0 else "")
            return [(x, arc_y(x), 1.0, False) for x in xs], how
        if not fits:
            break
        step -= 1
    room = XMAX - XMIN
    k, gap, how = 1.0, GAP, "cote a cote"
    if sum(widths) + GAP * (n - 1) > room:
        if mode == "reduire":
            k, how = (room - GAP * (n - 1)) / sum(widths), "reduits"
        else:
            gap, how = (room - sum(widths)) / (n - 1), "echelonnes"
    total = sum(w * k for w in widths) + gap * (n - 1)
    cursor, out = CX - total / 2, []
    # echelonnes : un sur deux recule, la moitie la moins haute, pour que les plus hautes restent devant
    heights = [s["im"].getchannel("A").getbbox()[3] - s["im"].getchannel("A").getbbox()[1] for s in specs]
    parity = 0 if sum(heights[0::2]) < sum(heights[1::2]) else 1
    for i, ((a, b), w) in enumerate(zip(ext, widths)):
        fx = cursor + a * k
        back = how == "echelonnes" and i % 2 == parity
        out.append((fx, arc_y(fx) - (LIFT if back else 0), k, back))
        cursor += w * k + gap
    return out, how + (f" a {k:.3f}" if k != 1.0 else "")


def statuses(canvas, cx, top, state, opened):
    """Trois icones, les malus d'abord ; « +N » en bas a droite ; ouvert, les autres en dessous."""
    items = state.get("right", []) + state.get("left", [])
    shown, rest = items[:3], items[3:]
    mb.statuses(canvas, cx, top, [], shown)
    if not rest:
        return
    d = ImageDraw.Draw(canvas)
    x = cx + 26 * U * len(shown) / 2 + 2
    y = top + 24 * U
    d.rounded_rectangle([x, y - 12, x + 40, y + 12], 12, fill=(20, 20, 30, 240), outline=mi.GOLD + (255,), width=2)
    mi.outlined(d, (x + 20, y), f"+{len(rest)}", mi.f(15), mi.AMBER + (255,), stroke=2)
    if opened:
        w = 26 * U * len(rest) + 20
        y0 = top + 26 * U + 6
        d.rounded_rectangle([cx - w / 2, y0, cx + w / 2, y0 + 23 * U], 8, fill=(20, 20, 30, 235), outline=mi.GOLD + (255,), width=2)
        mb.statuses(canvas, cx, y0 + 2, [], rest)


def board(canvas, specs, mode="echelonner", report=None):
    spots, how = place(specs, mode)
    order = sorted(range(len(specs)), key=lambda i: (not spots[i][3], spots[i][1]))  # ceux qui reculent, puis du loin au pres
    room = []
    for i in order:
        s, (fx, fy, k, _) = specs[i], spots[i]
        im = s["im"]
        if k != 1.0:
            im = im.resize((round(im.width * k), round(im.height * k)), Image.NEAREST)
        ground = round((im.height - mi.MARGE - 1) if k == 1.0 else (s["im"].height - mi.MARGE - 1) * k)
        top_room = fy - ground + im.getchannel("A").getbbox()[1] - 13 * U - 10 - mb.BORDER[s["tier"]] * U - 20 - 17 - 56
        if spots[i][3] and top_room < 8:          # celui qui recule ne monte pas sous la barre du haut (B93)
            fy += 8 - top_room
        left, top = round(fx - im.width / 2), round(fy - ground)
        canvas.alpha_composite(im, (left, top))
        head = top + im.getchannel("A").getbbox()[1]          # Q11 : le pixel opaque le plus haut
        bar_top = head - 13 * U - 10
        mb.enemy_bar(canvas, round(fx), bar_top, s["tier"], s["state"])
        pip = bar_top - mb.BORDER[s["tier"]] * U - 20
        mi.intent_pip(canvas, round(fx), pip, s["intent"], True)
        statuses(canvas, round(fx), round(fy) + 4, s["state"], False)
        room.append(pip - 17 - 56)
        s["spot"] = (round(fx), round(fy), left, top, im.width, im.height)
    if report is not None:
        report.append(f"{how} ; place minimale sous la barre du haut : {min(room)} px")


def main():
    decor, sortie, paladin, squelette, faucheuse = sys.argv[2:7]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"placement_{i}") for i, p in enumerate(paths)]

    def spec(kind, **state):
        i = KINDS[kind]
        tier, _, st, intent = mi.ROW[i]
        return dict(im=sprites[i], tier=tier, state=dict(st, **state), intent=intent)

    crowded = dict(right=[dc.FIRE, dc.SHOCK, dc.FROST, POISON], left=[dc.MIGHT])
    scenes = {
        "un": ([spec("faucheuse")], "echelonner"),
        "trois": ([spec("slime"), spec("squelette", **crowded), spec("gobelin")], "echelonner"),
        "six": ([spec("slime"), spec("gobelin"), spec("kobold"), spec("squelette"), spec("gobelin"), spec("slime")], "echelonner"),
        "six_grands_reduire": ([spec(k) for k in ("kobold", "faucheuse") * 3], "reduire"),
        "six_grands_echelonner": ([spec(k) for k in ("kobold", "faucheuse") * 3], "echelonner"),
    }
    for name, (specs, mode) in scenes.items():
        canvas, report = dc.backdrop(decor), []
        mi.mixte(canvas, None, paladin, board=lambda c: board(c, specs, mode, report=report))
        canvas.convert("RGB").save(f"{sortie}_{name}.png")
        print(f"{sortie}_{name}.png : {report[0]}")
    # Q13 en gros plan : le Squelette a cinq statuts, au repos puis au survol
    shots = []
    for opened in (False, True):
        specs, _ = scenes["trois"]
        canvas = dc.backdrop(decor)
        mi.mixte(canvas, None, paladin, board=lambda c: board(c, specs, "echelonner"))
        fx, fy, *_ = specs[1]["spot"]
        if opened:  # le survol se peint par-dessus tout, la barre du heros comprise
            statuses(canvas, fx, fy + 4, specs[1]["state"], True)
        shots.append(canvas.crop((fx - 190, fy - 330, fx + 190, fy + 130)).resize((760, 920), Image.NEAREST))
    sheet = Image.new("RGB", (760 * 2 + 36, 920 + 64), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    for k, (shot, label) in enumerate(zip(shots, ("Au repos : trois statuts et « +2 »", "Au survol : les deux autres en dessous"))):
        sheet.paste(shot.convert("RGB"), (12 + k * 772, 52))
        d.text((12 + k * 772 + 380, 26), label, font=mi.f(22), fill=mi.INK, anchor="mm")
    sheet.save(f"{sortie}_statuts.png")
    print(f"{sortie}_statuts.png")
    # Q9 en gros plan : le Kobold a x1 et reduit a l'echelle des six grands, agrandis trois fois
    _, how = place(scenes["six_grands_reduire"][0], "reduire")
    k = float(how.split(" a ")[1])
    kob = sprites[KINDS["kobold"]]
    small = kob.resize((round(kob.width * k), round(kob.height * k)), Image.NEAREST)
    pair = Image.new("RGB", (kob.width * 3 * 2 + 36, kob.height * 3 + 64), (12, 11, 16))
    d = ImageDraw.Draw(pair)
    for j, (im, label) in enumerate(((kob, "×1 : la grille fine"), (small, f"réduit à {k:.3f}".replace(".", ",")))):
        tile = Image.new("RGBA", kob.size, (40, 44, 52, 255))
        tile.alpha_composite(im, ((kob.width - im.width) // 2, kob.height - im.height))
        pair.paste(tile.resize((kob.width * 3, kob.height * 3), Image.NEAREST).convert("RGB"), (12 + j * (kob.width * 3 + 12), 52))
        d.text((12 + j * (kob.width * 3 + 12) + kob.width * 3 // 2, 26), label, font=mi.f(22), fill=mi.INK, anchor="mm")
    pair.save(f"{sortie}_echelle.png")
    print(f"{sortie}_echelle.png")


if __name__ == "__main__":
    main()
