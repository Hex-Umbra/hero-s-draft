"""Les creatures du combat, seules, sur un fond transparent : python creatures.py <sortie.webp> <place>=<ennemi> ... [--decor d.png apercu.png]"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "art_src", "tools"))
from PIL import Image
import creature_arc as ca
from creature_grille import MARGE
J = os.path.join(ca.ART, "..", "assets", "data")
def groupe(places, heros="paladin"):
    c = Image.new("RGBA", (1920, 1080), (0, 0, 0, 0))
    for i in sorted(places, key=lambda p: ca.feet(p)[1]):
        im = ca.png(os.path.join(J, "enemies", places[i])); fx, fy = ca.feet(i)
        s = Image.new("RGBA", (im.width, 24), (0, 0, 0, 0)); from PIL import ImageDraw, ImageFilter
        ImageDraw.Draw(s).ellipse([im.width * .2, 4, im.width * .8, 19], fill=(0, 0, 0, 130))
        c.alpha_composite(s.filter(ImageFilter.GaussianBlur(3)), (fx - im.width // 2, fy - 11))
        c.alpha_composite(im, (max(0, fx - im.width // 2), max(0, fy - (im.height - MARGE - 1))))
    ca.hero(c, os.path.join(J, "classes", heros, "combat.png"))
    return c
if __name__ == "__main__":
    out, *r = sys.argv[1:]
    groupe({int(a.split("=")[0]): a.split("=")[1] for a in r}).save(out, quality=90)
