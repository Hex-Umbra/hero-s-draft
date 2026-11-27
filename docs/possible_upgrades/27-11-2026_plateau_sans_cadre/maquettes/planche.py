import sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
F = ImageFont.truetype("segoeuib.ttf", 34); f2 = ImageFont.truetype("segoeui.ttf", 24)
LAB = {"fenetre": ("A · Aujourd'hui", "fond de fenêtre de forêt dans le cadre"),
       "voile": ("B · Sans fond, avec un voile", "le décor passe, assombri et plus dense vers le sol"),
       "nu": ("C · Sans fond du tout", "le sprite seul sur le décor, le cadre par-dessus")}
for decor in ("forest", "dungeon"):
    rows = []
    for m in ("fenetre", "voile", "nu"):
        im = Image.open(f"{out}/{decor}_{m}.png").crop((230, 60, 1740, 370))
        band = Image.new("RGB", (im.width, im.height + 60), (18, 16, 24))
        band.paste(im, (0, 60)); d = ImageDraw.Draw(band)
        d.text((16, 10), LAB[m][0], font=F, fill=(240, 220, 160)); d.text((16 + d.textlength(LAB[m][0], font=F) + 20, 18), LAB[m][1], font=f2, fill=(200, 200, 210))
        rows.append(band)
    board = Image.new("RGB", (rows[0].width, sum(r.height for r in rows) + 16 * 2), (8, 8, 12))
    y = 0
    for r in rows:
        board.paste(r, (0, y)); y += r.height + 16
    board.save(f"{out}/planche_{decor}.png")
# gros plans : gobelin (x=650) et faucheuse (x=1580), x2, foret et donjon
cells = []
for decor in ("forest", "dungeon"):
    for m in ("fenetre", "voile", "nu"):
        im = Image.open(f"{out}/{decor}_{m}.png")
        a = im.crop((560, 100, 740, 350)); b = im.crop((1480, 100, 1680, 360))
        c = Image.new("RGB", (a.width + b.width + 10, 260), (8, 8, 12)); c.paste(a, (0, 5)); c.paste(b, (a.width + 10, 0))
        cells.append(c.resize((c.width * 2, c.height * 2), Image.NEAREST))
cw, ch = cells[0].size
g = Image.new("RGB", (cw * 3 + 40, (ch + 50) * 2 + 10), (8, 8, 12)); d = ImageDraw.Draw(g)
for i, c in enumerate(cells):
    col, row = i % 3, i // 3
    x, y = col * (cw + 20), row * (ch + 60)
    d.text((x + 10, y + 6), ("Forêt" if row == 0 else "Donjon") + " · " + LAB[("fenetre", "voile", "nu")[col]][0], font=F, fill=(240, 220, 160))
    g.paste(c, (x, y + 50))
g.save(f"{out}/gros_plans.png")
print("ok")
