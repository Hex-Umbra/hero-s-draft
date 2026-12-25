"""Le masque a l'oeil fendu, brise en deux aux pieds du Cultiste revele (571287) ; cellules de 5 pixels."""
import math
from PIL import Image, ImageDraw
D = "../sprites/cultiste/tier_3/"; im = Image.open(D + "cultiste_revele_figure_brute.png").convert("RGB"); Z = 5
s = Image.new("RGBA", (256, 308), (0,)*4); d = ImageDraw.Draw(s); q = lambda P: [(x/Z, y/Z) for x, y in P]
NOIR, BRUN, BRUN2, BRUN3 = (12, 6, 10), (78, 54, 24), (98, 70, 30), (56, 38, 20)
# le soulier gris et le masque a face de crane, remplaces par l'ourlet de la robe
d.polygon(q([(440, 1425), (452, 1380), (480, 1350), (530, 1350), (560, 1385), (640, 1426)]), fill=BRUN)
d.polygon(q([(690, 1426), (700, 1395), (735, 1375), (760, 1345), (840, 1345), (872, 1385), (874, 1426)]), fill=BRUN)
for P, c in (([(470, 1424), (486, 1352), (500, 1352), (496, 1424)], BRUN3), ([(520, 1424), (516, 1354), (526, 1354), (540, 1424)], BRUN2), ([(566, 1424), (560, 1390), (590, 1404), (600, 1424)], BRUN3),
             ([(716, 1424), (726, 1380), (742, 1372), (740, 1424)], BRUN3), ([(764, 1424), (766, 1346), (786, 1346), (790, 1424)], BRUN2), ([(816, 1424), (812, 1346), (832, 1346), (850, 1424)], BRUN3)): d.polygon(q(P), fill=c)
d.rectangle([436/Z, 1426/Z, 880/Z, 1446/Z], fill=(36, 34, 38)); d.line(q([(440, 1426), (876, 1426)]), fill=NOIR)
W, H = 66, 90                                   # demi-axes du masque entier, en pixels
def reste(u, v):                               # distance a la cassure, en biais sous l'oeil, en dents de scie
    t = (-u*.8 + v*.6 + 400) % 34
    return 40 + (t if t < 17 else 34 - t) * .8 - (u*.6 + v*.8)
def morceau(cx, cy, ang, plat, cote):           # cote +1 : le grand morceau et son oeil ; -1 : l'eclat
    c, si = math.cos(math.radians(ang)), math.sin(math.radians(ang)); C = {}
    for j in range(230, 300):
        for i in range(60, 200):
            x, y = i*Z + 2 - cx, (j*Z + 2 - cy) / plat
            u, v = x*c + y*si, -x*si + y*c
            r = math.hypot(u/W, v/(H if v < 0 else H*.95))
            if r > 1 or reste(u, v) * cote < 0: continue
            col = (236, 230, 208) if r < .8 else (204, 196, 170)
            if u + v*.8 > 62: col = (176, 166, 142)
            a = abs(u)/48; k = abs(v)/ (27 * max(0, 1 - a*a) + .01)
            if a < 1 and .72 < k < 1.12: col = NOIR
            if abs(u) < 9*(1 - abs(v)/26) + 3 and abs(v) < 22: col = NOIR
            C[i, j] = col
    for (i, j) in C:
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (i+a, j+b) not in C: s.putpixel((i+a, j+b), (*NOIR, 255))
    for k, col in C.items(): s.putpixel(k, (*col, 255))
morceau(780, 1376, 16, .92, 1); morceau(470, 1382, -14, .7, -1)
g = s.resize((1280, 1540), Image.NEAREST).crop((0, 0, 1280, 1536)); im.paste(g, (0, 0), g); im.save(".work/cultiste_revele_masque.png")
c = Image.new("RGB", (1400, 1150)); c.paste(im.crop((200, 1200, 1100, 1480)).resize((1400, 436), 0), (0, 0)); c.paste(im.resize((580, 696)), (0, 450))
b = Image.open(D + "cultiste_revele_figure_brute.png").convert("RGB"); c.paste(b.crop((100, 390, 320, 590)).resize((400, 364), 0), (590, 450)); c.paste(b.crop((980, 390, 1200, 590)).resize((400, 364), 0), (1000, 450)); c.save(".work/cultiste_z3.png")
