"""La goutte que le moteur lance : la boule de la pose etiree (f3_etire), decoupee dans un disque.

    python goutte.py

Lit sprites/slime_attaque/f3_etire.png et ecrit sprites/goutte.png : les pixels de la boule a moins de
RAYON du centre, fond transparent. La maquette (rendu.js) ne s'en sert que pour la teinte de reference
et la vignette de la page ; la goutte en vol est redessinee pixel par pixel, etiree selon sa vitesse.
"""
import os

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
CENTRE, RAYON = (74.5, 13.5), 11.2  # mesures sur la pose etiree : la boule tient les rangees 4 a 23

frame = Image.open(os.path.join(HERE, "sprites", "slime_attaque", "f3_etire.png")).convert("RGBA")
box = (63, 2, 87, 26)
out = Image.new("RGBA", (box[2] - box[0], box[3] - box[1]), (0, 0, 0, 0))
for y in range(box[1], box[3]):
    for x in range(box[0], box[2]):
        if (x + 0.5 - CENTRE[0]) ** 2 + (y + 0.5 - CENTRE[1]) ** 2 <= RAYON ** 2:
            out.putpixel((x - box[0], y - box[1]), frame.getpixel((x, y)))
out.save(os.path.join(HERE, "sprites", "goutte.png"))
print("sprites/goutte.png", out.size, out.getbbox())
