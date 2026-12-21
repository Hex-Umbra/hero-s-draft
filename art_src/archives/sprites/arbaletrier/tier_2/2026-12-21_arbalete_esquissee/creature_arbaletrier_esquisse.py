"""Esquisse de l'Arbaletrier, d'apres l'exemple du proprietaire : l'arbalete en diagonale devant le
corps, la crosse sous le bras droit, le nez en bas a droite, la main gauche sous le fut."""
import math, random
from PIL import Image, ImageDraw
W, H = 1024, 1536
FOND = (101, 101, 99); TR = (30, 24, 26)
MOU, MOUS, MOUC = (178, 148, 64), (136, 110, 46), (204, 176, 92)
GRIS, GRISS = (98, 98, 94), (70, 70, 68)
PEAU, PEAUS = (200, 152, 118), (150, 104, 82)
FER, FERS, FERC = (150, 154, 160), (104, 108, 116), (206, 212, 218)
BOIS, BOISS, BOISC = (124, 80, 46), (88, 56, 34), (160, 110, 66)
CUIR, CUIRS = (96, 60, 40), (66, 40, 28)
JAM, JAMS = (100, 94, 82), (74, 70, 62)
BOT, BOTS = (112, 76, 50), (80, 52, 36)
im = Image.new('RGB', (W, H), FOND); d = ImageDraw.Draw(im)
def poly(p, c, o=TR, w=5): d.polygon(p, fill=c); d.line(p + p[:1], fill=o, width=w, joint='curve')
def trait(p, w, c, o=TR):
    for ww, cc in ((w + 10, o), (w, c)):
        d.line(p, fill=cc, width=ww, joint='curve')
        for x, y in (p[0], p[-1]): d.ellipse([x - ww / 2, y - ww / 2, x + ww / 2, y + ww / 2], fill=cc)
def ell(b, c, o=TR, w=5): d.ellipse(b, fill=c, outline=o, width=w)
# l'ombre au sol
d.ellipse([300, 1408, 730, 1452], fill=(80, 80, 78))
# les jambes et les bottes
poly([(372, 990), (506, 990), (492, 1250), (382, 1250)], JAM); poly([(518, 990), (652, 990), (642, 1250), (532, 1250)], JAM)
d.polygon([(470, 1000), (500, 1000), (488, 1240), (462, 1240)], fill=JAMS); d.polygon([(616, 1000), (646, 1000), (636, 1240), (610, 1240)], fill=JAMS)
poly([(376, 1230), (496, 1230), (500, 1400), (520, 1430), (338, 1432), (344, 1400), (372, 1380)], BOT)
poly([(530, 1230), (650, 1230), (652, 1380), (684, 1400), (690, 1432), (508, 1430), (526, 1400)], BOT)
d.line([(380, 1290), (492, 1290)], fill=BOTS, width=8); d.line([(534, 1290), (646, 1290)], fill=BOTS, width=8)
# le gambison, jusqu'a mi-cuisse
corps = [(338, 430), (686, 430), (716, 520), (700, 700), (722, 1050), (302, 1050), (324, 700), (308, 520)]
poly(corps, MOU)
d.polygon([(620, 440), (686, 440), (712, 520), (696, 700), (716, 1040), (640, 1040)], fill=MOUS)
r = random.Random(3)
for x in range(350, 700, 38):
    d.line([(x + r.randint(-3, 3), 440), (x + r.randint(-6, 6), 1040)], fill=MOUS, width=4)
for _ in range(9):
    x, y = r.randint(340, 680), r.randint(460, 1020); d.ellipse([x, y, x + r.randint(14, 30), y + r.randint(10, 22)], fill=(118, 84, 52))
d.line([(512, 1050), (512, 960)], fill=TR, width=5)
# la ceinture et le carquois, a la hanche gauche (a droite de l'image)
poly([(318, 770), (706, 770), (708, 812), (316, 812)], CUIR); poly([(488, 764), (536, 764), (536, 818), (488, 818)], FER)
d.rectangle([500, 776, 524, 806], fill=CUIRS)
poly([(694, 800), (748, 790), (770, 960), (716, 972)], CUIR)
for i, (x, y) in enumerate(((700, 728), (718, 718), (736, 724))):
    trait([(x + 8, 800), (x, y + 20)], 5, BOISC); d.polygon([(x - 10, y + 30), (x, y), (x + 10, y + 30)], fill=(140, 30, 40), outline=TR)
# l'ecusson au trou de serrure
poly([(578, 506), (636, 506), (636, 552), (607, 582), (578, 552)], FER)
ell([598, 520, 616, 538], TR, TR, 1); d.polygon([(602, 532), (612, 532), (616, 558), (598, 558)], fill=TR)
# le col et la tete
ell([440, 384, 584, 444], GRISS)
ell([450, 236, 574, 404], PEAU)
d.chord([450, 236, 574, 404], 200, 340, fill=PEAUS)
d.rectangle([470, 318, 500, 326], fill=TR); d.rectangle([524, 318, 554, 326], fill=TR)
d.line([(512, 326), (506, 352), (516, 356)], fill=PEAUS, width=5); d.line([(488, 372), (536, 370)], fill=TR, width=5)
# le chapel de fer
ell([440, 160, 584, 284], FER); d.chord([440, 160, 584, 284], 200, 340, fill=FERC)
ell([360, 258, 664, 314], FER); d.ellipse([380, 276, 644, 304], fill=FERS)
# les demi-manches du gambison et les manches grises
trait([(338, 470), (300, 580)], 86, MOU); trait([(686, 470), (724, 580)], 86, MOU)
trait([(296, 590), (252, 660)], 64, GRIS)          # bras droit (a gauche) : le coude, sous la crosse
trait([(728, 590), (752, 720)], 64, GRIS)          # bras gauche : il descend
trait([(752, 720), (642, 856)], 58, GRIS)          # avant-bras gauche, sous le fut
# l'arbalete : la crosse en haut a gauche, le nez en bas a droite
A, B = (268, 640), (804, 1016)
vx, vy = B[0] - A[0], B[1] - A[1]; n = math.hypot(vx, vy); vx, vy = vx / n, vy / n; nx, ny = -vy, vx
def P(t, s=0): return (A[0] + vx * t + nx * s, A[1] + vy * t + ny * s)
# l'arc d'acier, en travers du nez, ses branches tirees vers l'homme
arc = [P(n - 40 - 70 * (abs(k) / 200) ** 1.6, k) for k in range(-200, 201, 10)]
trait(arc, 16, FER); d.line(arc, fill=FERC, width=4)
# la corde, tendue de chaque pointe vers la noix
noix = P(n - 250)
for s in (arc[0], arc[-1]): d.line([s, noix], fill=(226, 214, 186), width=4)
# le fut et la crosse
fut = [P(0, -30), P(110, -22), P(n - 20, -14), P(n + 4, -8), P(n + 4, 10), P(n - 20, 16), P(110, 22), P(0, 34)]
poly(fut, BOIS); d.line([P(10, -18), P(n - 30, -8)], fill=BOISC, width=6); d.line([P(10, 22), P(n - 30, 10)], fill=BOISS, width=6)
poly([P(n - 30, -16), P(n + 10, -12), P(n + 10, 12), P(n - 30, 16)], FER)  # la tete d'acier
ell([P(n + 24)[0] - 26, P(n + 24)[1] - 26, P(n + 24)[0] + 26, P(n + 24)[1] + 26], None, FER, 9)  # l'etrier
poly([P(n - 262, -14), P(n - 238, -14), P(n - 238, 14), P(n - 262, 14)], FER)
trait([P(n - 250, 0), P(n - 60, 0)], 6, (206, 190, 150))                       # le carreau
d.polygon([P(n - 250, -12), P(n - 214, -4), P(n - 214, 4), P(n - 250, 12)], fill=(140, 30, 40), outline=TR)
d.polygon([P(n - 66, -10), P(n - 40, 0), P(n - 66, 10)], fill=FERC, outline=TR)
# la main droite (a gauche) : le poing sur la crosse, le pouce dessus
h = P(120, 0); trait([(252, 660), (h[0] - 20, h[1] - 6)], 56, GRIS); ell([h[0] - 40, h[1] - 44, h[0] + 40, h[1] + 30], PEAU)
for k in (-18, -2, 14): d.line([(h[0] + k, h[1] + 4), (h[0] + k + 2, h[1] + 28)], fill=PEAUS, width=5)
# la main gauche, sous le fut : la paume dessous, les doigts qui remontent devant le bois
m = P(420, 0); ell([m[0] - 44, m[1] - 4, m[0] + 40, m[1] + 56], PEAU)
for k in (-26, -9, 8, 24):
    trait([(m[0] + k, m[1] + 26), (m[0] + k + 6, m[1] - 14)], 12, PEAU)
trait([(m[0] - 40, m[1] + 18), (m[0] - 50, m[1] - 4)], 12, PEAU)
im.save('.work/arbaletrier_esquisse.png')
im.resize((512, 768), Image.LANCZOS).save('.work/arbaletrier_esquisse_petite.png')
