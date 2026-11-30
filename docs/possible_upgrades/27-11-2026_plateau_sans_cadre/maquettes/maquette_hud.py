"""Le HUD Flutter du combat, superpose a une maquette de l'arc en 1080p.

    python maquette_hud.py <maquette.png> <sortie.png>

Les zones sont lues dans le code de `main` (vague 2) et approchees : la barre du haut (B93, 56 px visibles),
la colonne des signatures (220 px, a mi-hauteur), le bouton de fin de tour (170 px, a droite, H/2 - 85),
le HUD du bas (mana et PV du heros, 52 % de la largeur, 88 a 140 px), les panneaux des coins.
"""
import sys

from PIL import Image, ImageDraw, ImageFont

W, H = 1920, 1080
ZONES = [
    ("Barre du haut", (0, 0, W, 56), (90, 160, 255)),
    ("Signatures", (20, 380, 240, 700), (255, 190, 60)),
    ("Fin de tour", (W - 190, H // 2 - 85, W - 20, H // 2 + 85), (255, 190, 60)),
    ("Mana et PV du héros", (int(W * 0.24), H - 110, int(W * 0.76), H), (255, 80, 80)),
    ("Effets du héros", (20, H - 200, 260, H - 80), (180, 120, 255)),
    ("Intentions", (W - 300, H - 260, W - 20, H - 80), (180, 120, 255)),
    ("Pioche", (20, H - 76, 160, H - 20), (150, 150, 150)),
    ("Défausse", (W - 160, H - 76, W - 20, H - 20), (150, 150, 150)),
]
F = ImageFont.truetype("segoeuib.ttf", 22)


def main():
    src, out = sys.argv[1:3]
    base = Image.open(src).convert("RGBA")
    veil = Image.new("RGBA", base.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(veil)
    for label, box, col in ZONES:
        d.rectangle(box, fill=col + (70,), outline=col + (255,), width=3)
        d.text((box[0] + 8, box[1] + 6), label, font=F, fill=(255, 255, 255, 255), stroke_width=3, stroke_fill=(0, 0, 0, 255))
    Image.alpha_composite(base, veil).convert("RGB").save(out)


if __name__ == "__main__":
    main()
