"""Les planches du test de la grille fine sur le Slime, le Squelette et la Faucheuse.

    python planches_autres.py <dossier_du_test> <reference.png>

<dossier_du_test> contient scenes/brut_<nom>.png et scenes/x1_<nom>.png ; <reference.png> est la maquette retenue
avec les sprites livres. Ecrit gros_plans_x2.png : pour chaque creature, le livre, le brut et la grille fine, agrandis x2.
"""
import sys

from PIL import Image, ImageDraw, ImageFont

CREATURES = [("slime", "Le Slime", (127, 330, 427, 610)), ("squelette", "Le Squelette", (1213, 150, 1513, 470)),
             ("faucheuse", "La Faucheuse", (1478, 150, 1808, 580))]
BG, GOLD, GREY = (12, 11, 16), (240, 220, 160), (200, 200, 210)
F = ImageFont.truetype("segoeuib.ttf", 26)
F2 = ImageFont.truetype("segoeui.ttf", 20)


def main():
    out, ref = sys.argv[1], sys.argv[2]
    cols = [(lambda n: ref, "Livré", "chaîne complète, 2 px"), (lambda n: f"{out}/scenes/brut_{n}.png", "Brut", "détouré, lissé"),
            (lambda n: f"{out}/scenes/x1_{n}.png", "Grille fine ×1", "24 couleurs")]
    pad, top = 12, 66
    cells = [[(Image.open(path(n)).crop(box)) for path, _, _ in cols] for n, _, box in CREATURES]
    widths = [max(c.width for c in row) * 2 for row in cells]
    heights = [max(c.height for c in row) * 2 for row in cells]
    b = Image.new("RGB", (pad + 3 * (max(widths) + pad), sum(h + top for h in heights) + pad), BG)
    d = ImageDraw.Draw(b)
    y = 0
    for (n, title, _), row, h in zip(CREATURES, cells, heights):
        for i, ((_, t, sub), im) in enumerate(zip(cols, row)):
            x = pad + i * (max(widths) + pad)
            b.paste(im.resize((im.width * 2, im.height * 2), Image.NEAREST), (x, y + top))
            d.text((x + 4, y + 6), f"{title} · {t}", font=F, fill=GOLD)
            d.text((x + 4, y + 36), sub, font=F2, fill=GREY)
        y += h + top
    b.save(f"{out}/gros_plans_x2.png")
    print(b.size)


if __name__ == "__main__":
    main()
