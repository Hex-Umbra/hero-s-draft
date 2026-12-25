"""La creature flotte 20 pixels au-dessus de son ombre."""
import sys
from PIL import Image, ImageDraw
import creature_arc as ca
from aseprite_io import read_layers
from creature_code import ecrire
from creature_grille import MARGE
src, out, png = sys.argv[1:4]
im = dict(read_layers(src, "roue_lu"))["Créature"]
im = im.crop(im.getbbox())
W, H = im.width + 10, 5 + im.height + 20 + MARGE + 1
S = Image.new("RGBA", (W, H), (0, 0, 0, 0)); O = S.copy(); S.paste(im, (5, 5))
n = (14, 8, 26, 255); l = round(im.width * .21); y = H - MARGE - 1
ImageDraw.Draw(O).ellipse([W // 2 - l, y - 7, W // 2 + l, y + 4], fill=n)
ecrire("roue", S, O, out); Image.alpha_composite(O, S).save(png)
print(out, W, H, "ombre", n)
