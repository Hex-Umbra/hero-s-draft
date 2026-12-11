"""Le baton du Chaman orc, detoure de son sprite livre, et ses quatre couches spectrales violettes, sur le principe de la
hache rouge du Berserker (2026-12-07_berserker_frappe_temeraire_lancer) : le halo flou, le corps eclairci et teinte, le
lisere clair d'un pixel, la silhouette blanche. Sortent aussi : le baton seul, le Chaman sans son baton,
et la main qui passe devant le manche. Rassembles, ils redonnent le sprite livre.

    python baton.py <sprite_du_chaman> <dossier_de_sortie>

La main couvre le manche de y = 140 a y = 162 : ce bout est repris du morceau de manche juste au-dessus. Les images ont une
marge de 18 px : le point (x, y) du sprite y est en (x + 18, y + 18).
"""
import os
import sys

from PIL import Image, ImageChops, ImageEnhance, ImageFilter, ImageOps

SRC, OUT = sys.argv[1:3]
M = 18
VIOLET, LIGHT, WHITE = (165, 61, 240), (236, 208, 255), (255, 246, 255)
im = Image.open(SRC).convert("RGBA")
cut = Image.new("RGBA", (68, im.height), (0, 0, 0, 0))
px = im.load()
for y in range(im.height):
    for x in range(68):
        if 139 <= y <= 162 or (160 <= y <= 180 and x >= 54):
            continue
        if px[x, y][3] > 200:
            cut.putpixel((x, y), px[x, y][:3] + (255,))
bare = im.copy()                                # le Chaman sans son baton : sa main reste
bare.paste((0, 0, 0, 0), (0, 0), cut.getchannel("A"))
bare.save(os.path.join(OUT, "chaman_sans_baton.png"), optimize=True)
hand = Image.new("RGBA", im.size, (0, 0, 0, 0))
hand.paste(im.crop((0, 139, 60, 163)), (0, 139))
hand.crop((0, 0, 68, im.height)).save(os.path.join(OUT, "baton_main.png"), optimize=True)
for y in range(139, 163):                       # le manche, sous la main
    for x in range(34, 52):
        p = px[x, y - 23]
        if p[3] > 200:
            cut.putpixel((x + 1 + (y - 139) // 12, y), p[:3] + (255,))
base = Image.new("RGBA", (cut.width + 2 * M, cut.height + 2 * M), (0, 0, 0, 0))
base.paste(cut, (M, M))
A = base.getchannel("A")
base.save(os.path.join(OUT, "baton.png"), optimize=True)


def flat(color, alpha):
    out = Image.new("RGBA", base.size, color + (0,))
    out.putalpha(alpha)
    return out


grown = A.filter(ImageFilter.MaxFilter(7))
aura = flat(VIOLET, grown.filter(ImageFilter.GaussianBlur(7)))
gray = ImageEnhance.Contrast(ImageEnhance.Brightness(ImageOps.grayscale(base.convert("RGB"))).enhance(1.45)).enhance(0.9)
body = Image.blend(gray.convert("RGB"), Image.new("RGB", base.size, VIOLET), 0.5)
for x0, y0, x1, y1 in ((21, 46, 27, 55), (45, 44, 50, 53)):       # les orbites du crane, allumees
    for y in range(y0, y1):
        for x in range(x0, x1):
            p = px[x, y]
            if p[3] > 200 and p[0] < 60:
                body.putpixel((x + M, y + M), WHITE)
body.putalpha(A)
rim = flat(LIGHT, ImageChops.subtract(A.filter(ImageFilter.MaxFilter(3)), A))
for name, layer in (("halo", aura), ("corps", body), ("lisere", rim), ("blanc", flat(WHITE, A))):
    layer.save(os.path.join(OUT, f"baton_{name}.png"), optimize=True)
print(base.size)
