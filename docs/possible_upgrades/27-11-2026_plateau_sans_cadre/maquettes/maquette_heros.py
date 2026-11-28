"""Q14 (28/11/2026) : le heros sans fond, les trois classes, sur le melange retenu pour l'interface.

    python maquette_heros.py <tools_dir> <decor.aseprite> <sortie> <paladin_detoure.png> <mage_detoure.png>
                             <berserker_detoure.png> <squelette.aseprite> <faucheuse.aseprite>

L'illustration de chaque classe (assets/data/classes/<id>/<id>.png) est detouree : BiRefNet (comfy_masque.py),
moins ce que SAM3 appelle « castle » derriere le Paladin et le Mage ; pour le Berserker, ce que SAM3 appelle
« barbarian man » et « axe », pour laisser le rocher. Les trois gardent l'echelle de leur illustration : une seule
echelle, celle qui met le Paladin a 268 px, la taille du heros des maquettes precedentes. Deux rendus :
  lisse  : l'illustration reduite, lissee (Lanczos), comme dans le jeu aujourd'hui
  grille : l'illustration mise sur la grille fine x1, 24 couleurs, la recette des ennemis (creature_grille.snap)

Ecrit <sortie>_<classe>_<rendu>.png (l'ecran entier) et <sortie>_planche.png (le heros a un pixel pour un pixel,
les trois classes en colonnes, les deux rendus en lignes). C'est une maquette, pas le jeu.
"""
import sys

import maquette_statuts as ms  # noqa: E402  (lit sys.argv[1] comme dossier des outils ; retire la ronce de la barre)
from PIL import Image, ImageDraw

import creature_grille as cg  # noqa: E402  (dans le dossier des outils)
from aseprite_io import work  # noqa: E402

mp, mi, dc = ms.mp, ms.mi, ms.dc
BASE_H = 268        # le Paladin, a la taille du heros des maquettes precedentes
CLASSES = ("paladin", "mage", "berserker")
NAMES = dict(paladin="Paladin", mage="Mage", berserker="Berserker")
SIGNATURES = dict(
    paladin=mi.SIGNATURES,
    mage=[("Projectile Magique", "Compétence", 1, None, (155, 89, 182)), ("Surtension de Mana", "Compétence", 0, 1, (0, 229, 255))],
    berserker=[("Posture de Rage", "Compétence", 1, None, (231, 76, 60)), ("Frappe Téméraire", "Attaque", 2, 1, (231, 76, 60))])
RENDUS = dict(lisse="Lissé, comme aujourd'hui", grille="Sur la grille fine ×1, 24 couleurs")


def gridded(cut, height, name):
    """Le heros detoure sur la grille fine : la figure et son masque passent par creature_grille.snap."""
    fig, mask = work(f"heros_{name}_figure.png"), work(f"heros_{name}_masque.png")
    cut.convert("RGB").save(fig)
    cut.getchannel("A").save(mask)
    small, alpha, _ = cg.snap(fig, mask, height, 24)
    out = small.convert("RGBA")
    out.putalpha(alpha)
    return out


def main():
    decor, sortie = sys.argv[2:4]
    cuts = dict(zip(CLASSES, sys.argv[4:7]))
    squelette, faucheuse = sys.argv[7:9]
    mi.HERO_FEET = mi.MIXTE_FEET
    paths = [mi.ROW[0][1], mi.ROW[1][1], mi.ROW[2][1], squelette, faucheuse]
    sprites = [dc.flat(p, f"heros_{i}") for i, p in enumerate(paths)]
    scale = BASE_H / Image.open(cuts["paladin"]).height
    shots = {}
    for who in CLASSES:
        cut = Image.open(cuts[who]).convert("RGBA")
        h = round(cut.height * scale)
        images = dict(lisse=cut.resize((round(cut.width * scale), h), Image.LANCZOS), grille=gridded(cut, h, who))
        for rendu, im in images.items():
            path = work(f"heros_{who}_{rendu}.png")
            im.save(path)
            specs = []
            for i in range(5):
                tier, _, st, intent = mi.ROW[i]
                specs.append(dict(im=sprites[i], tier=tier, state=st, intent=intent))
            mi.HERO_H, mi.SIGNATURES = im.height, SIGNATURES[who]
            canvas = dc.backdrop(decor)
            mi.mixte(canvas, None, path, board=lambda c: ms.board(c, specs, "barre"))
            out = f"{sortie}_{who}_{rendu}.png"
            canvas.convert("RGB").save(out)
            shots[who, rendu] = canvas
            print(f"{out} : {im.width} x {im.height} px")
    # la planche : le heros a un pixel pour un pixel, avec sa barre, ses languettes et ses signatures
    CW, CH, PAD, LAB, HEAD = 640, 580, 12, 190, 44
    box = (960 - CW // 2, 1080 - CH, 960 + CW // 2, 1080)
    sheet = Image.new("RGB", (LAB + 3 * (CW + PAD), HEAD + 2 * (CH + PAD)), (12, 11, 16))
    d = ImageDraw.Draw(sheet)
    for c, who in enumerate(CLASSES):
        x = LAB + c * (CW + PAD)
        d.text((x + CW // 2, HEAD // 2), NAMES[who], font=mi.f(22), fill=mi.INK, anchor="mm")
        for r, rendu in enumerate(RENDUS):
            sheet.paste(shots[who, rendu].crop(box).convert("RGB"), (x, HEAD + r * (CH + PAD)))
    for r, rendu in enumerate(RENDUS):
        y = HEAD + r * (CH + PAD) + CH // 2
        for k, line in enumerate(RENDUS[rendu].split(", ")):
            d.text((LAB // 2, y + (k - 0.5) * 28), line, font=mi.f(18), fill=mi.INK, anchor="mm")
    sheet.save(f"{sortie}_planche.png")
    print(f"{sortie}_planche.png")
    # le gros plan : le Mage lisse et sur la grille, agrandis deux fois
    zoom = (860, 660, 1060, 940)
    pair = Image.new("RGB", (2 * 400 + 3 * PAD, 560 + HEAD + PAD), (12, 11, 16))
    d = ImageDraw.Draw(pair)
    for k, rendu in enumerate(RENDUS):
        x = PAD + k * (400 + PAD)
        pair.paste(shots["mage", rendu].crop(zoom).resize((400, 560), Image.NEAREST).convert("RGB"), (x, HEAD))
        d.text((x + 200, HEAD // 2), RENDUS[rendu].split(",")[0] + " (×2)", font=mi.f(18), fill=mi.INK, anchor="mm")
    pair.save(f"{sortie}_zoom_mage.png")
    print(f"{sortie}_zoom_mage.png")


if __name__ == "__main__":
    main()
