"""Les planches des tests de generation : le Gobelin et le Kobold, avec et sans le LoRA, bruts et sur une grille.

    python planches_generation.py <comfy_dir> <dossier_du_test> gobelin|kobold

<comfy_dir> contient les generations (test_<creature>_lora_libre_s<graine>.png, test_<creature>_sans_lora_...).
<dossier_du_test> contient scenes/ (maquette_test.py, et reference.png : la maquette retenue avec les sprites livres)
et grille/ (maquette_grille.py). Ecrit planche_cote_a_cote.png, planche_en_scene.png et gros_plan_x2.png,
et pour le Gobelin, les planches des grilles (grille_gros_plans_x2.png, grille_en_scene_taille_reelle.png).
"""
import sys

from PIL import Image, ImageDraw, ImageFont

CREATURES = {
    "gobelin": dict(seeds=[795443, 44909, 593369, 185867, 548677, 329753], livree=44909, nom="le Gobelin",
                    scene=(340, 90, 780, 520), gros=(430, 160, 690, 460),
                    rangs=[("scenes/lora_{s}.png", "Avec le LoRA, sans aucun traitement après la génération"),
                           ("scenes/sans_lora_{s}.png", "Sans le LoRA, sans aucun traitement après la génération")],
                    gros_cols=[("scenes/reference.png", "Livré : chaîne complète", ""), ("scenes/lora_{l}.png", "LoRA, brut (même graine)", ""),
                               ("scenes/sans_lora_{l}.png", "Sans LoRA, brut (même graine)", "")]),
    "kobold": dict(seeds=[480953, 743595, 848622, 195961, 138255, 985735], livree=743595, nom="le Kobold",
                   scene=(700, 20, 1220, 450), gros=(790, 60, 1130, 400),
                   rangs=[("scenes/lora_{s}.png", "Avec le LoRA · brut (lissé, sans grille)"),
                          ("grille/x1_c24_lora_{s}.png", "Avec le LoRA · grille fine ×1, 24 couleurs"),
                          ("grille/x1_c24_sans_lora_{s}.png", "Sans le LoRA · grille fine ×1, 24 couleurs")],
                   gros_cols=[("scenes/reference.png", "Livré", "chaîne complète, 2 px"), ("scenes/lora_{l}.png", "LoRA · brut", "lissé"),
                              ("grille/x1_c24_lora_{l}.png", "LoRA · grille ×1", "24 couleurs"), ("scenes/sans_lora_{l}.png", "Sans LoRA · brut", "lissé"),
                              ("grille/x1_c24_sans_lora_{l}.png", "Sans LoRA · grille ×1", "24 couleurs")]),
}
BG, GOLD, GREY, AMBER = (12, 11, 16), (240, 220, 160), (200, 200, 210), (255, 210, 120)
F = ImageFont.truetype("segoeuib.ttf", 26)
F2 = ImageFont.truetype("segoeui.ttf", 20)


def cote_a_cote(comfy, out, name, c):
    cw, ch, pad, top = 340, 510, 12, 56
    b = Image.new("RGB", (pad + 6 * (cw + pad), 2 * (ch + top + 40) + 10), BG)
    d = ImageDraw.Draw(b)
    for r, (tag, title) in enumerate((("lora", "Z-Image Turbo + LoRA elusarca 0.8"), ("sans_lora", "Z-Image Turbo seul"))):
        y0 = r * (ch + top + 40)
        d.text((pad, y0 + 10), title, font=F, fill=GOLD)
        for i, s in enumerate(c["seeds"]):
            x = pad + i * (cw + pad)
            b.paste(Image.open(f"{comfy}/test_{name}_{tag}_libre_s{s}.png").convert("RGB").resize((cw, ch), Image.LANCZOS), (x, y0 + top))
            d.text((x, y0 + top + ch + 6), f"graine {s}" + ("  (livrée)" if s == c["livree"] and tag == "lora" else ""), font=F2, fill=GREY)
    b.save(f"{out}/planche_cote_a_cote.png")


def en_scene(out, c):
    box = c["scene"]
    cw, ch, pad, top, lab = box[2] - box[0], box[3] - box[1], 10, 50, 32
    b = Image.new("RGB", (pad + 7 * (cw + pad), len(c["rangs"]) * (top + ch + lab) + pad), BG)
    d = ImageDraw.Draw(b)
    for r, (p, title) in enumerate(c["rangs"]):
        y0 = r * (top + ch + lab)
        d.text((pad, y0 + 10), title, font=F, fill=GOLD)
        for i, path in enumerate(["scenes/reference.png"] + [p.format(s=s) for s in c["seeds"]]):
            x = pad + i * (cw + pad)
            b.paste(Image.open(f"{out}/{path}").crop(box), (x, y0 + top))
            label = f"{c['nom']} livré (chaîne complète)" if i == 0 else f"graine {c['seeds'][i - 1]}"
            d.text((x + 4, y0 + top + ch + 4), label, font=F2, fill=AMBER if i == 0 else GREY)
    b.save(f"{out}/planche_en_scene.png")


def gros_plan(out, c, cols, box, name, seeds=None):
    """Des gros plans x2, une colonne par variante ; une rangee par graine quand seeds est donne."""
    gw, gh, pad, top = (box[2] - box[0]) * 2, (box[3] - box[1]) * 2, 10, 66
    rows = seeds or [c["livree"]]
    b = Image.new("RGB", (pad + len(cols) * (gw + pad), len(rows) * (gh + top) + pad), BG)
    d = ImageDraw.Draw(b)
    for r, seed in enumerate(rows):
        y = r * (gh + top)
        for i, (p, t, sub) in enumerate(cols):
            if r > 0 and "reference" in p:
                continue
            x = pad + i * (gw + pad)
            b.paste(Image.open(f"{out}/{p.format(l=seed, s=seed)}").crop(box).resize((gw, gh), Image.NEAREST), (x, y + top))
            d.text((x + 4, y + 6), t + ("" if "reference" in p else f" · graine {seed}"), font=F, fill=GOLD)
            d.text((x + 4, y + 36), sub, font=F2, fill=GREY)
    b.save(f"{out}/{name}")


def grilles_gobelin(out):
    cols = [("scenes/reference.png", "Livré", "chaîne complète · 2 px · 12 coul."), ("scenes/lora_{s}.png", "Brut", "lissé, sans grille"),
            ("grille/x2_c24_{s}.png", "Grille ×2", "cases de 2 px · 24 coul."), ("grille/x1_c24_{s}.png", "Grille fine ×1", "cases de 1 px · 24 coul."),
            ("grille/x1_c12_{s}.png", "Grille fine ×1", "cases de 1 px · 12 coul.")]
    gros_plan(out, None, cols, (430, 160, 690, 460), "grille_gros_plans_x2.png", seeds=[44909, 795443, 185867])
    box = (300, 60, 820, 520)
    cw, ch, pad, top = box[2] - box[0], box[3] - box[1], 12, 64
    b = Image.new("RGB", (pad + len(cols) * (cw + pad), ch + top + pad), BG)
    d = ImageDraw.Draw(b)
    for i, (p, t, sub) in enumerate(cols):
        x = pad + i * (cw + pad)
        b.paste(Image.open(f"{out}/{p.format(s=44909)}").crop(box), (x, top))
        d.text((x + 4, 8), t, font=F, fill=GOLD)
        d.text((x + 4, 38), sub, font=F2, fill=GREY)
    b.save(f"{out}/grille_en_scene_taille_reelle.png")


def main():
    comfy, out, name = sys.argv[1], sys.argv[2], sys.argv[3]
    c = CREATURES[name]
    cote_a_cote(comfy, out, name, c)
    en_scene(out, c)
    gros_plan(out, c, c["gros_cols"], c["gros"], "gros_plan_x2.png")
    if name == "gobelin":
        grilles_gobelin(out)
    print(out)


if __name__ == "__main__":
    main()
