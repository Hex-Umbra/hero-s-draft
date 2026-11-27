"""Les planches du Squelette et de la Faucheuse regeneres sous Z-Image : en scene, puis en gros plan x2.

    python planches_squelettes.py <dossier_du_test> <reference.png> <x1_squelette_livre.png> <x1_faucheuse_livree.png>

<dossier_du_test>/grille/ contient squelette_<graine>.png et faucheuse_<graine>.png (maquette_grille.py, grille x1).
<reference.png> est la maquette retenue avec les sprites livres ; les deux images x1 sont les figures livrees sur la
grille fine (planches_autres.py). Ecrit planche_en_scene.png et gros_plans_x2.png.
"""
import sys

from PIL import Image, ImageDraw, ImageFont

ROWS = [("squelette", "Le Squelette", [261130, 707860, 871139, 415857, 481675, 179175], (1163, 150, 1563, 500)),
        ("faucheuse", "La Faucheuse", [777028, 368447, 6859, 910131, 164670, 110928], (1423, 110, 1863, 620))]
BG, GOLD, GREY, AMBER = (12, 11, 16), (240, 220, 160), (200, 200, 210), (255, 210, 120)
F = ImageFont.truetype("segoeuib.ttf", 26)
F2 = ImageFont.truetype("segoeui.ttf", 20)


def main():
    out, ref, x1_sq, x1_fa = sys.argv[1:5]
    livres = {"squelette": x1_sq, "faucheuse": x1_fa}
    pad, top, lab = 10, 50, 32
    width = max(b[2] - b[0] for *_, b in ROWS)
    board = Image.new("RGB", (pad + 8 * (width + pad), sum(top + (b[3] - b[1]) + lab for *_, b in ROWS) + pad), BG)
    d = ImageDraw.Draw(board)
    y0 = 0
    for name, title, seeds, box in ROWS:
        d.text((pad, y0 + 10), f"{title} · régénéré sous Z-Image et elusarca, grille fine ×1, 24 couleurs", font=F, fill=GOLD)
        cells = [(ref, "livré (chaîne complète)", AMBER), (livres[name], "livré, figure sur la grille ×1", AMBER)]
        cells += [(f"{out}/grille/{name}_{s}.png", f"graine {s}", GREY) for s in seeds]
        for i, (path, label, col) in enumerate(cells):
            x = pad + i * (width + pad)
            board.paste(Image.open(path).crop(box), (x, y0 + top))
            d.text((x + 4, y0 + top + (box[3] - box[1]) + 4), label, font=F2, fill=col)
        y0 += top + (box[3] - box[1]) + lab
    board.save(f"{out}/planche_en_scene.png")
    picks = {"squelette": 415857, "faucheuse": 164670}
    gw = max((b[2] - b[0]) * 2 for *_, b in ROWS)
    rows_h = [(b[3] - b[1]) * 2 for *_, b in ROWS]
    g = Image.new("RGB", (pad + 3 * (gw + pad), sum(h + 66 for h in rows_h) + pad), BG)
    d = ImageDraw.Draw(g)
    y = 0
    for (name, title, _, box), h in zip(ROWS, rows_h):
        cols = [(ref, "Livré", "chaîne complète, 2 px"), (livres[name], "Figure livrée, grille ×1", "SDXL guidé par la pose"),
                (f"{out}/grille/{name}_{picks[name]}.png", "Z-Image, grille ×1", f"graine {picks[name]}")]
        for i, (path, t, sub) in enumerate(cols):
            x = pad + i * (gw + pad)
            im = Image.open(path).crop(box)
            g.paste(im.resize((im.width * 2, im.height * 2), Image.NEAREST), (x, y + 66))
            d.text((x + 4, y + 6), f"{title} · {t}", font=F, fill=GOLD)
            d.text((x + 4, y + 36), sub, font=F2, fill=GREY)
        y += h + 66
    g.save(f"{out}/gros_plans_x2.png")
    print(board.size, g.size)


if __name__ == "__main__":
    main()
