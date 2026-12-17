"""Les cinq paliers tout en pixel art d'une carte, chacun sur sa propre grille (fenetre de 5:4).

    commune 10 x 8, peu commune 20 x 16, rare 40 x 32, epique 80 x 64, legendaire 120 x 96 ou 160 x 128
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "art_src", "tools"))

from PIL import Image, ImageDraw, ImageEnhance

import aseprite_layers
import ladder
import motifs
import styles

MOTIFS = {"strike_basic": None, **{m.key: m for m in motifs.PILOT}}

# Commune : le griffonnage en 8 x 8, au stylo bleu et au stylo rouge sur une feuille lignee.
ENCRE = {"b": (44, 66, 158), "l": (158, 174, 216), "r": (206, 62, 62)}
PAPIER, LIGNE = (242, 235, 214), (222, 225, 220)
GRIFFONNAGE = {
    "strike_basic": [".......bb.", "......blb.", ".....blb..", ".r..blb..l", ".rrblb...l", "..rrb...l.", ".b.rr.....", "b........."],
    "defend_basic": [".bbbbbbbb.", ".b..rr..b.", ".brrrrrrb.", ".b..rr..b.", ".b..rr..b.", "..b.rr.b..", "...b..b...", "....bb...."],
    "fireball": ["r..r......", ".r..r.....", "..rrbbb...", "r.rb...b..", ".rb.rr..b.", "..b.rr..b.", "...b...b..", "....bbb..."],
    "heal_potion": ["...bbbb...", "....ll....", "...b..b...", "..b....b..", "..brrrrb..", "..brrrrb..", "...brrb...", "....bb...."],
    "metallicize": [".bb....bb.", ".b.bbbb.b.", "lb..rr..bl", "l.b.rr.b.l", "l.b.rr.b.l", "..bbbbbb..", "..b.rr.b..", "..bbbbbb.."],
    "concentration": [".....bbbbb", ".l...b...b", "...l.b.r.b", "bbbb.b...b", "b..b.bbbbb", "b.rb......", "b..b......", "bbbb......"],
    "demon_form": ["b........b", "bb......bb", ".bbbbbbbb.", "..b....b..", "..br..rb..", "..b....b..", "..b.ll.b..", "...bbbb..."],
}
# Rare : trois bandes franches, sans trame, pour ne pas ressembler a l'epique en plus gros
CREPUSCULE = [(52, 38, 92), (86, 56, 124), (134, 84, 146)]


def commune(key):
    im = Image.new("RGB", (10, 8), PAPIER)
    for y in (1, 4, 7):
        for x in range(10):
            im.putpixel((x, y), LIGNE)
    for y, row in enumerate(GRIFFONNAGE[key]):
        assert len(row) == 10, (key, y)
        for x, ch in enumerate(row):
            if ch in ENCRE:
                im.putpixel((x, y), ENCRE[ch])
    return im


def trait_fin(key, res=32):
    """L'autre griffonnage : le motif au trait d'un pixel, tremble, sur la feuille lignee."""
    w, h = round(res * 1.25), res
    m = MOTIFS[key]
    im = Image.new("RGB", (w, h), PAPIER)
    d = ImageDraw.Draw(im)
    for y in range(3, h, 5):
        d.line([(0, y), (w, y)], fill=(206, 214, 224))
    d.line([(3, 0), (3, h)], fill=(232, 176, 170))
    g = styles.Ctx(w, h, 5) if m is None else ladder.G(w, h, m, 5)
    for pts in g.lines():
        d.line(styles.wobble(g, pts, 0.55, 3), fill=ENCRE["b"])
    return im


def peu_commune(key):
    m = MOTIFS[key]
    rows = aseprite_layers.STRIKE16 if m is None else m.sprite
    pal = {"k": (20, 16, 40), "w": (240, 244, 250), "g": (130, 150, 180), "y": (240, 180, 50), "b": (130, 76, 40), "c": (120, 225, 245)} if m is None else m.spal
    im = Image.new("RGB", (20, 16), (46, 58, 116))
    ox = (20 - len(rows[0])) // 2
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in pal and 0 <= x + ox < 20:
                im.putpixel((x + ox, y), pal[ch])
    return im


def motif(key, res, ciel=None):
    """Le rendu par le motif, sur une grille de `res` pixels de haut ; ciel : des bandes franches, sans etincelles."""
    w, h = round(res * 1.25), res
    m = MOTIFS[key]
    garde = ladder.SKY64, ladder.bayer, styles.bayer
    if ciel:
        ladder.SKY64 = ciel
        ladder.bayer = styles.bayer = lambda x, y: 0.5
    try:
        if m is None:
            im = styles.pix_n(styles.Ctx(w, h), res, ciel or ladder.SKY64, [(255, 214, 120), (255, 248, 214)], styles.LV)
        else:
            im = ladder.pix64(ladder.G(w, h, m), res)
    finally:
        ladder.SKY64, ladder.bayer, styles.bayer = garde
    return im.convert("RGB")


def peint(palier, key, graine, taille, couleurs):
    """Une image peinte (peindre.py), ramenee sur sa grille, puis sur sa propre palette."""
    src = Image.open(os.path.join(HERE, "sources", f"{palier}_{key}_s{graine}.png")).convert("RGB")
    if palier == "epique":  # le sujet y est peint petit et terne : recadre, puis ravive
        w, h = src.size
        src = src.crop((round(w * 0.06), round(h * 0.06), round(w * 0.94), round(h * 0.94)))
        src = ImageEnhance.Color(ImageEnhance.Contrast(ImageEnhance.Brightness(src).enhance(1.16)).enhance(1.18)).enhance(1.45)
    im = src.resize(taille, Image.LANCZOS)  # plus franc que la moyenne : les traits fins gardent leur contraste
    if palier == "legendaire":  # sombre par son fond : sans cela, son sujet s'eteint a la taille de la main
        im = ImageEnhance.Contrast(ImageEnhance.Brightness(im).enhance(1.22)).enhance(1.12)
    return im.quantize(couleurs, Image.MEDIANCUT, kmeans=3, dither=Image.NONE).convert("RGB")
