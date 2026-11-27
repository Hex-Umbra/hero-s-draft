import sys
from PIL import Image, ImageDraw, ImageFont
o = sys.argv[1]; prev = sys.argv[2]
F = ImageFont.truetype("segoeuib.ttf", 34); f2 = ImageFont.truetype("segoeui.ttf", 24)
def board(items, name):
    rows = []
    for path, t, s in items:
        im = Image.open(path).crop((230, 60, 1740, 370))
        band = Image.new("RGB", (im.width, im.height + 60), (18, 16, 24)); band.paste(im, (0, 60))
        d = ImageDraw.Draw(band); d.text((16, 10), t, font=F, fill=(240, 220, 160)); d.text((26 + d.textlength(t, font=F), 18), s, font=f2, fill=(200, 200, 210))
        rows.append(band)
    b = Image.new("RGB", (rows[0].width, sum(r.height + 16 for r in rows)), (8, 8, 12)); y = 0
    for r in rows: b.paste(r, (0, y)); y += r.height + 16
    b.save(f"{o}/{name}.png")
board([(f"{prev}/forest_fenetre.png", "Rappel · aujourd'hui", "fond de fenêtre et cadre"),
       (f"{o}/forest_barre.png", "D1 · Écusson sous la barre", "la marque du cadre, accrochée à la barre de PV"),
       (f"{o}/forest_pastilles.png", "D2 · Gemmes seules", "à gauche de la barre"),
       (f"{o}/forest_sol.png", "D3 · Écusson au sol", "sous les pieds"),
       (f"{o}/forest_aucune.png", "D4 · Aucune marque", "le tier ne se lit plus qu'à la créature")], "planche_marques")
board([(f"{o}/forest_barre_cible.png", "Forêt", "cyan : cible possible · ambre : carte choisie (le Squelette)"),
       (f"{o}/dungeon_barre_cible.png", "Donjon", "le même ciblage sur un décor sombre"),
       (f"{o}/graveyard_barre.png", "Cimetière", "sans ciblage")], "planche_decors_ciblage")
im = Image.open(f"{o}/forest_barre_cible.png")
z = Image.new("RGB", (1240, 560), (8, 8, 12))
z.paste(im.crop((1180, 60, 1490, 340)).resize((620, 560), Image.NEAREST), (0, 0))
z.paste(Image.open(f"{o}/dungeon_barre_cible.png").crop((1180, 60, 1490, 340)).resize((620, 560), Image.NEAREST), (620, 0))
z.save(f"{o}/gros_plan_ciblage.png"); print("ok")
