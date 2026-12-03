"""Tour 3 du Berserker de dos : l'esquisse peinte par le code sur 94337 a 0.75.
Le bras gauche leve, le poing sur le manche de la grande hache ; la bandouliere recouverte de peau."""
from PIL import Image, ImageDraw

SRC = '.work/comfy/berserker_dos_t2_d075_s94337_d0.75.png'
BG = (108, 108, 107)
SKIN, SKIN_D, SKIN_L = (196, 136, 96), (150, 94, 64), (226, 176, 132)
LINE = (46, 30, 24)
LEATHER, LEATHER_D = (66, 58, 62), (40, 34, 38)
FUR, FUR_D = (150, 150, 152), (96, 96, 100)

im = Image.open(SRC).convert('RGB')
src = im.copy().load()
px = im.load()


def skin(c):
    return c[0] > c[2] + 40 and c[0] > 110


# 1. la bandouliere : ses bords releves rangee par rangee, la bande remplacee par la peau
# interpolee entre la peau de ses deux bords
BORDS = [(345, 352, 402), (380, 340, 400), (405, 345, 405), (420, 356, 412), (450, 370, 442), (480, 398, 464),
         (495, 409, 477), (525, 435, 503), (555, 462, 537), (585, 492, 574), (615, 527, 613),
         (645, 566, 646), (662, 590, 668)]
def bords(y):
    for (y0, l0, r0), (y1, l1, r1) in zip(BORDS, BORDS[1:]):
        if y0 <= y <= y1:
            t = (y - y0) / (y1 - y0)
            return round(l0 + (l1 - l0) * t) - 3, round(r0 + (r1 - r0) * t) + 3
for y in range(345, 663):
    lo, hi = bords(y)
    left = next((src[x, y] for x in range(lo - 1, lo - 30, -1) if skin(src[x, y])), None)
    right = next((src[x, y] for x in range(hi + 1, hi + 30) if skin(src[x, y])), None)
    left, right = left or right or SKIN, right or left or SKIN
    for x in range(lo, hi + 1):
        t = (x - lo) / (hi - lo)
        px[x, y] = tuple(round(left[i] + (right[i] - left[i]) * t) for i in range(3))

# 2. le bras qui pendait, rendu au fond jusqu'au creux qui le separe du corps ;
# plus haut, ou bras et dos se touchent, jusqu'au flanc redessine
def isbg(c):
    return abs(c[0] - 108) < 12 and abs(c[2] - 107) < 12 and max(c) - min(c) < 10
d = ImageDraw.Draw(im)
for y in range(520, 940):
    if y < 615:
        flank = round(330 + (352 - 330) * (y - 520) / 95)
    else:
        flank = 420
        while flank > 200 and not isbg(src[flank - 1, y]):
            flank -= 1
    for x in range(100, flank):
        px[x, y] = BG
    if y < 615:
        px[flank, y] = LINE; px[flank + 1, y] = LINE; px[flank + 2, y] = SKIN_D

# 3. le bras leve, aussi epais que le bras droit : le haut du bras de l'epaule au coude,
# l'avant-bras du coude au poing
d.polygon([(228, 470), (346, 520), (224, 664), (98, 622)], fill=SKIN, outline=LINE)
d.polygon([(246, 490), (320, 522), (210, 628), (140, 606)], fill=SKIN_L)
d.polygon([(108, 652), (224, 654), (260, 422), (146, 412)], fill=LEATHER, outline=LINE)
d.polygon([(134, 640), (170, 640), (204, 426), (170, 420)], fill=LEATHER_D)
for y0 in (470, 525, 580):
    d.line([(132, y0 + 34), (246, y0 + 14)], fill=LEATHER_D, width=6)
# la bordure de fourrure au coude
d.polygon([(94, 608), (234, 612), (230, 672), (90, 666)], fill=FUR, outline=FUR_D)
for x in range(96, 232, 9):
    d.line([(x, 612), (x - 3, 668)], fill=FUR_D, width=2)
# le poignet et le poing serre sur le manche
d.polygon([(150, 422), (258, 426), (254, 400), (152, 396)], fill=SKIN_D, outline=LINE)
d.rounded_rectangle([(140, 304), (258, 404)], radius=22, fill=SKIN, outline=LINE, width=3)
d.rounded_rectangle([(152, 314), (214, 354)], radius=12, fill=SKIN_L)
for y0 in (330, 354, 378):
    d.line([(206, y0), (256, y0 - 5)], fill=SKIN_D, width=3)

im.save('.work/bers_dos3_base.png')
print('esquisse : .work/bers_dos3_base.png')
