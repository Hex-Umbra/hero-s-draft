"""Crochets de corne au centre des ventouses de la figure 599053, dents du bout remplacees par trois ventouses ; dessin au quart."""
import math
from PIL import Image, ImageDraw
im = Image.open("../archives/sprites/tentacule/tier_2/2026-12-25_avant_les_crochets/tentacule_figure_599053.png").convert("RGB"); Z = 4
s = Image.new("RGBA", (256, 384), (0, 0, 0, 0)); d = ImageDraw.Draw(s)
q = lambda P: [(x / Z, y / Z) for x, y in P]
NOIR, CORNE, CORNE_O, CORNE_H = (14, 10, 18), (222, 206, 164), (150, 118, 90), (246, 238, 210)
ROUGE, ROUGE_O, ROUGE_H, CREUX = (146, 32, 52), (92, 18, 42), (208, 92, 100), (40, 8, 24)
FOND = im.getpixel((600, 420))
# les dents, effacees : le fond, puis le bord interieur de la chair
d.polygon(q([(628, 292), (640, 330), (690, 385), (735, 462), (766, 462), (764, 420), (752, 380), (716, 326), (672, 284), (640, 270)]), fill=FOND)
d.polygon(q([(622, 258), (668, 262), (722, 320), (762, 385), (774, 450), (764, 456), (752, 402), (712, 344), (664, 296), (628, 282)]), fill=(30, 48, 50))
d.line(q([(628, 284), (664, 298), (712, 346), (752, 404), (764, 458)]), fill=NOIR, width=1)
# la tache qui faisait un oeil
d.polygon(q([(682, 252), (704, 250), (722, 276), (716, 296), (696, 288)]), fill=(64, 104, 90))
def ventouse(x, y, a, b, ang):
    c, si = math.cos(ang), math.sin(ang)
    E = lambda k, dx=0, dy=0: q([(x + dx + k*a*math.cos(t)*c - k*b*math.sin(t)*si, y + dy + k*a*math.cos(t)*si + k*b*math.sin(t)*c) for t in [i*math.pi/16 for i in range(32)]])
    d.polygon(E(1.18), fill=NOIR); d.polygon(E(1), fill=ROUGE_O); d.polygon(E(.82, -2, -2), fill=ROUGE); d.polygon(E(.62, -2, -3), fill=ROUGE_H); d.polygon(E(.46), fill=CREUX)
for x, y, a, b, g in ((664, 306, 27, 19, 42), (708, 352, 23, 16, 50), (744, 404, 18, 12, 62)): ventouse(x, y, a, b, math.radians(g))
def crochet(x, y, ang, L, w):
    nx, ny = math.cos(math.radians(ang)), math.sin(math.radians(ang)); tx, ty = -ny, nx     # t : vers la base
    A, B, C = (x - nx*4, y - ny*4), (x + nx*L*.95 - tx*L*.12, y + ny*L*.95 - ty*L*.12), (x + nx*L*.85 + tx*L*.8, y + ny*L*.85 + ty*L*.8)
    P = lambda t: tuple((1-t)**2*a + 2*t*(1-t)*b + t*t*c for a, b, c in zip(A, B, C))
    for add, col, off in ((4.5, NOIR, 0), (0, CORNE_O, 0), (-2.5, CORNE, -1.6), (-6, CORNE_H, -3)):
        for i in range(61):
            t = i / 60; px, py = P(t); r = w * .95 * (1 - t) ** .95 + add * (1 - .45 * t) + (1.2 if add == 0 else 0)
            if r > 0:
                px -= tx*off*-1; py -= ty*off*-1
                d.ellipse([(px-r)/Z, (py-r)/Z, (px+r)/Z, (py+r)/Z], fill=col)
V = ((744, 404, 152, 26, 5), (708, 352, 140, 34, 7), (664, 306, 132, 42, 8), (605, 264, 122, 52, 10), (545, 234, 98, 54, 10), (485, 236, 84, 54, 10), (440, 262, 55, 54, 10),
     (408, 312, 22, 58, 11), (386, 372, 2, 60, 11), (390, 440, -8, 60, 11), (410, 500, -30, 58, 11), (446, 556, -44, 56, 11), (500, 616, -48, 56, 11), (562, 680, -46, 54, 10),
     (620, 744, -40, 52, 10), (660, 822, -28, 50, 10), (690, 900, -14, 44, 8))
for v in V: crochet(*v)
g = s.resize(im.size, Image.NEAREST); im.paste(g, (0, 0), g); im.save(".work/tentacule_base.png")
im.crop((200, 60, 860, 1500)).save(".work/tentacule_base_vue.png")
