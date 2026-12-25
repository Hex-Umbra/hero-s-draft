"""Esquisse d'un regard plus menacant sur la figure 57816, au quart de la taille puis agrandie sans lissage."""
import math, random
from PIL import Image, ImageDraw
F = "../sprites/oeil_errant/tier_2/oeil_errant_figure_brute.png"
im = Image.open(F).convert("RGB"); Z = 4
random.seed(4)
def curve(pts, n=24):                       # Catmull-Rom
    p = [pts[0], *pts, pts[-1]]; o = []
    for i in range(1, len(p) - 2):
        for k in range(n):
            t = k / n; o.append(tuple(.5 * (2*b + (c-a)*t + (2*a-5*b+4*c-d)*t*t + (3*b-a-3*c+d)*t**3) for a, b, c, d in zip(p[i-1], p[i], p[i+1], p[i+2])))
    return o + [pts[-1]]
q = lambda P: [(x / Z, y / Z) for x, y in P]
s = Image.new("RGBA", (320, 320), (0, 0, 0, 0)); d = ImageDraw.Draw(s)
NOIR, SOMBRE, PRUNE, CLAIR, HAUT = (22, 10, 26), (52, 32, 58), (88, 58, 88), (122, 86, 114), (158, 122, 140)
CORNE, CORNE_O, VEINE = (226, 214, 182), (140, 104, 92), (138, 30, 40)
# l'iris, repeint : rayons vert acide, plus clairs au centre ; ni pupille ronde ni reflet
cx, cy, R = 640/Z, 502/Z, 122/Z
G = [(30, 62, 40), (62, 116, 46), (112, 168, 44), (168, 212, 58), (216, 240, 104)]
for y in range(int(cy-R)-1, int(cy+R)+2):
    for x in range(int(cx-R)-1, int(cx+R)+2):
        r = math.hypot(x-cx, y-cy) / R
        if r <= 1:
            a = int((math.atan2(y-cy, x-cx) + math.pi) * 11); w = random.Random(a).random()
            s.putpixel((x, y), (*(NOIR if r > .94 else G[max(0, min(4, int((1.12 - r) * 4.2 + w * 1.6)))]), 255))
d.polygon(q([(640, 372), (662, 440), (668, 502), (662, 560), (640, 622), (618, 560), (612, 502), (618, 440)]), fill=NOIR)
# les veines, depuis les coins
for x0, y0, sx in ((400, 520, 1), (880, 520, -1)):
    for k in range(4):
        x, y = x0, y0 + (k - 1) * 16
        P = [(x, y)]
        for _ in range(5): x += sx * random.randint(12, 24); y += random.randint(-10, 14) + (k-1) * 4; P.append((x, y))
        d.line(q(P), fill=VEINE)
# la paupiere du bas, remontee, puis celle du haut, abattue en V
bas = curve([(384, 522), (470, 600), (640, 640), (810, 600), (896, 522)])
d.polygon(q(bas + [(896, 540), (800, 660), (640, 700), (480, 660), (384, 540)]), fill=SOMBRE)
d.line(q([(x, y+9) for x, y in bas]), fill=CLAIR, width=3); d.line(q(bas), fill=NOIR, width=2)
haut = curve([(366, 520), (440, 440), (540, 428), (640, 476), (740, 428), (840, 440), (914, 520)])
front = curve([(914, 500), (880, 390), (770, 300), (640, 345), (510, 300), (400, 390), (366, 500)])
d.polygon(q(haut + front), fill=PRUNE)
for dy, c, w in ((-74, HAUT, 4), (-60, CLAIR, 4), (-44, SOMBRE, 2), (-26, CLAIR, 3), (-12, SOMBRE, 4)):
    d.line(q([(x, y + dy * (1 - abs(x-640) / 330)) for x, y in haut]), fill=c, width=w)
d.line(q(haut), fill=NOIR, width=3)
for x in (618, 640, 662): d.line(q([(x, 330), (640 + (x-640) * .5, 420)]), fill=NOIR, width=1)
def corne(x, y, dx, dy, w):
    n = math.hypot(dx, dy); ux, uy = -dy / n * w, dx / n * w
    d.polygon(q([(x-ux, y-uy), (x+dx, y+dy), (x+ux, y+uy)]), fill=CORNE, outline=NOIR)
    d.line(q([(x-ux*.6, y-uy*.6), (x+ux*.6, y+uy*.6)]), fill=CORNE_O, width=2)
for x, y, l in ((452, 440, 46), (520, 430, 58), (586, 452, 62), (694, 452, 62), (760, 430, 58), (828, 440, 46)): corne(x, y, (640-x) * .10, l, 13)
for x, y, l in ((470, 602, 40), (550, 630, 48), (640, 642, 40), (730, 630, 48), (810, 602, 40)): corne(x, y, (640-x) * .08, -l, 12)
# trois cornes sur chaque arcade, a la place des petits clous
for x, y, dx, dy in ((420, 372, -54, -62), (486, 318, -40, -78), (860, 372, 54, -62), (794, 318, 40, -78)): corne(x, y, dx, dy, 19)
# les vieux clous, effaces sous un aplat de chair voisine
for x, y in ((512, 318), (468, 348), (428, 377), (398, 427), (782, 330), (821, 361), (863, 401), (889, 443)):
    b = im.crop((x-14, y-44, x+14, y-18)); im.paste(b, (x-14, y-13))
g = s.resize(im.size, Image.NEAREST); im.paste(g, (0, 0), g); im.save(".work/oeil_menace_base.png")
