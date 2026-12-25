"""L'oeil du masque porte, refait a pupille fendue comme sur le masque brise ; cellules de 5 pixels."""
from PIL import Image
im = Image.open("../sprites/cultiste/tier_3/cultiste_masque_figure_brute.png").convert("RGB"); p = im.load(); Z = 5
CX, CY = 626, 289; NOIR = (12, 6, 10); IV = p[626, 215]; print(IV, p[626, 289])
for j in range(48, 68):
    for i in range(110, 141):
        x, y = i*Z + 2, j*Z + 2; u, v = x - CX, y - CY
        a = abs(u)/52; k = abs(v)/(30*max(0, 1 - a*a) + .01); col = None
        if a < 1.08 and abs(v) < 34*(1 - .6*a) : col = IV
        if a < 1 and .72 < k < 1.14: col = NOIR
        if abs(u) < 9*(1 - abs(v)/28) + 3.5 and abs(v) < 25: col = NOIR
        if col:
            for yy in range(j*Z, j*Z+Z):
                for xx in range(i*Z, i*Z+Z): p[xx, yy] = col
im.save(".work/cultiste_masque_fendu.png")
c = Image.new("RGB", (1960, 1000), (24, 24, 28)); r = Image.open(".work/cultiste_revele_masque.png")
c.paste(im.resize((800, 960), Image.LANCZOS), (0, 20)); c.paste(r.resize((800, 960), Image.LANCZOS), (800, 20)); c.paste(im.crop((500, 100, 760, 460)).resize((347, 480), 0), (1606, 20)); c.paste(r.crop((660, 1260, 920, 1460)).resize((347, 267), 0), (1606, 520)); c.save(".work/cultiste_deux_formes.png")
