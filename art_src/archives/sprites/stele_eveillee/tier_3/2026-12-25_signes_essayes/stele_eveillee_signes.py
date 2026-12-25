"""Les signes de la figure 332053 : l'or dans les creux, puis un vrai double chevron ; cellules de 4 pixels."""
import math, random
from PIL import Image, ImageDraw
im = Image.open("../sprites/stele_eveillee/tier_3/stele_eveillee_figure_brute.png").convert("RGB"); Z = 4; random.seed(3)
PIERRE = im.getpixel((620, 880))
def dore(im, zones):
    m = Image.new("L", im.size, 0); d = ImageDraw.Draw(m)
    for z in zones: (d.ellipse if len(z) == 2 else d.polygon)(z, fill=255)
    p, q = im.load(), m.load()
    for y in range(300, 1030):
        for x in range(420, 730):
            if q[x, y]:
                c = p[x, y]; l = sum(c) / 3
                if 85 <= l < 126 and c[0] - c[2] > 34: p[x, y] = (246, 192, 58)
                elif 42 <= l < 85: p[x, y] = (176, 104, 26)
    return im
DISQUE = [(438, 316), (610, 502)]
CHEVRON = [(486, 540), (612, 530), (650, 800), (514, 800)]
CROISSANT = [(552, 846), (600, 828), (662, 830), (662, 842), (606, 880), (588, 930), (640, 974), (704, 972), (690, 1000), (620, 1012), (560, 980), (530, 930)]
a = dore(im.copy(), [DISQUE, CHEVRON, CROISSANT]); a.save(".work/stele_or.png")
b = im.copy(); s = Image.new("RGBA", (256, 384), (0,)*4); d = ImageDraw.Draw(s); q = lambda P: [(x/Z, y/Z) for x, y in P]
# le vieux signe, efface sous la teinte de pierre de chaque ligne, prise a gauche et a droite
mz = Image.new("L", im.size, 0); ImageDraw.Draw(mz).polygon([(482, 534), (618, 530), (654, 804), (512, 804)], fill=255); bp, mq = b.load(), mz.load()
def teinte(y, x0, x1):
    v = sorted((c for yy in range(y-14, y+15, 4) for x in range(x0, x1, 3) for c in [im.getpixel((x, yy))] if 135 < sum(c)/3 < 165), key=sum)
    return v[len(v)//2] if v else PIERRE
for y in range(528, 808, 4):
    g0, g1 = teinte(y, 462, 482), teinte(y, 656, 676)
    for yy in range(y, y+4):
        for x in range(476, 660):
            if mq[x, yy]: k = (x-476)/184; bp[x, yy] = tuple(int(u+(v-u)*k) for u, v in zip(g0, g1))
for _ in range(34):
    x, y = random.randint(490, 640), random.randint(536, 796); d.point((x//Z, y//Z), fill=(255, 248, 176))
t = math.radians(-12)
def chev(cx, cy, dx, dy, w, col):
    P = [(-66, 34), (0, -30), (66, 34), (66, 34+w), (0, -30+w), (-66, 34+w)]
    d.polygon(q([(cx+dx+x*math.cos(t)-y*math.sin(t), cy+dy+x*math.sin(t)+y*math.cos(t)) for x, y in P]), fill=col)
for cx, cy in ((556, 592), (576, 692)):
    chev(cx, cy, 2, 8, 34, (255, 248, 176)); chev(cx, cy, 0, -5, 34, (24, 14, 18)); chev(cx, cy, 0, 0, 32, (176, 104, 26)); chev(cx, cy, 2, 7, 24, (246, 192, 58))
g = s.resize(im.size, Image.NEAREST); b.paste(g, (0, 0), g); dore(b, [DISQUE, CROISSANT]).save(".work/stele_or_chevrons.png")
c = Image.new("RGB", (1950, 1230))
for i, f in enumerate((im, a, b)): c.paste(f.resize((900, 1350), Image.LANCZOS).crop((130, 100, 780, 1330)), (i*650, 0))
c.save(".work/stele_signes_planche.png")
