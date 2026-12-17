"""Les paliers peints des cartes, epique et legendaire : Z-Image Turbo et le LoRA pixel art.

Le motif de art_src/tools/motifs.py donne la composition (image de depart et contours, guide lache),
pour que chaque palier montre le meme objet, au meme endroit. La grille se lit ensuite (assembler.py).

    python peindre.py <legendaire|epique> [graines, ex. 21,22] [cartes, ex. strike_basic,fireball]
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "art_src", "tools"))

from PIL import Image, ImageDraw

import comfy_gen as cg
import ladder
import motifs
import styles
from aseprite_io import work

W, H = 1280, 1024  # 8 fois 160 x 128
LORA = ("elusarca-pixel-art.safetensors", 0.8)
CONTOURS = (0.3, 0.2)  # force et fin d'effet : au-dela, le dessin reste aussi sec que le motif
MOTIFS = {m.key: m for m in motifs.PILOT}
MOTIFS["strike_basic"] = None  # la Frappe vit dans styles.py

STYLE = {
    "legendaire": ("Intricate pixel art illustration for a legendary fantasy card, 16-bit masterpiece, dense detail, dithering, strong contrast and dramatic lighting. ",
                   " Background: dark violet storm clouds, glowing embers and a molten red horizon."),
    "epique": ("Clean pixel art icon for a fantasy card, 16-bit, chunky readable shapes, limited palette, bold dark outline, simple cel shading, large centered subject, few details. ",
               " Background: a plain deep teal night sky fading to soft green at the bottom, a few small stars, nothing else."),
}
SUJETS = {
    "strike_basic": {
        "legendaire": "A legendary knight's longsword lies diagonally, its point to the upper right: the steel blade is engraved with glowing golden runes and covered in reflections, the winged golden crossguard is finely sculpted, the grip is wrapped in worn leather, the pommel holds a faceted red ruby. A fiery golden crescent of light, made of flames and sparks, sweeps on the right of the blade.",
        "epique": "A knight's sword lies diagonally, its point to the upper right: a shiny steel blade, a golden crossguard, a brown leather grip, a red round pommel. A pale golden crescent slash of light on the right of the blade.",
    },
    "defend_basic": {
        "legendaire": "A legendary knight's heater shield seen from the front: blue enamel with a sculpted silver cross, a thick engraved golden rim with rivets, a faceted red ruby in the centre, scratches and reflections. A blazing cyan arc of protective magic, made of runes and sparks, curves above the shield.",
        "epique": "A knight's heater shield seen from the front: blue with a white cross, a golden rim, a red round gem in the centre. A pale cyan arc of light curves above the shield.",
    },
    "fireball": {
        "legendaire": "A colossal fireball comet rushes to the lower right: a white-hot cracked molten core, swirling layers of yellow, orange and crimson fire, long curling tongues of flame trailing to the upper left, burning rocks and sparks flying off.",
        "epique": "A round fireball flies to the lower right: a white and yellow core, an orange flame around it, a few red tongues of flame trailing to the upper left.",
    },
    "heal_potion": {
        "legendaire": "A legendary round glass flask with a carved cork and a golden collar, filled with swirling glowing crimson elixir, a radiant pink heart floating inside the liquid, bubbles, sharp reflections on the glass, glowing pink healing crosses and sparks floating around it.",
        "epique": "A round glass potion flask with a brown cork, filled with red liquid, a pale pink heart in the liquid, a white reflection on the glass, three small pink healing crosses around it.",
    },
    "metallicize": {
        "legendaire": "A legendary steel breastplate, torso armour without a body, seen from the front: finely engraved polished steel plates, sculpted golden trim, rivets and reflections. Two blazing cyan circular arrows made of runes and sparks spin around the armour.",
        "epique": "A steel breastplate, torso armour without a body, seen from the front, with a golden trim down the middle. Two pale cyan curved arrows circle around the armour.",
    },
    "concentration": {
        "legendaire": "A thick deck of ornate blue playing cards with a golden diamond emblem stands on the left; two glowing ivory cards with golden filigree and a golden diamond fly out of the deck to the upper right, leaving trails of cyan light, runes and sparks.",
        "epique": "A deck of blue playing cards with a golden diamond on the left; two ivory cards with a golden diamond fly out of it to the upper right, leaving pale cyan trails.",
    },
    "demon_form": {
        "legendaire": "A legendary demon mask seen from the front, symmetrical: cracked crimson skin with glowing molten cracks, long ridged ivory horns curving upward, furious glowing yellow eyes, heavy black brows, a snarling mouth with sharp fangs, surrounded by a halo of roaring orange flames and sparks.",
        "epique": "A red demon mask seen from the front, symmetrical: two ivory horns, yellow angry eyes, dark brows, a dark mouth with two white fangs. A simple orange flame halo behind it.",
    },
}


def guides(key):
    m = MOTIFS[key]
    if m is None:
        g = styles.Ctx(W, H)
        start, lines = styles.smooth(g), g.lines()
    else:
        g = ladder.G(W, H, m)
        start, lines = ladder.smooth(g), g.lines(fx=key != "fireball")
    edges = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(edges)
    for pts in lines:
        d.line([tuple(p) for p in pts], fill=(255, 255, 255), width=4)
    a, b = work("cartes", f"{key}_start.png"), work("cartes", f"{key}_edges.png")
    start.convert("RGB").save(a)
    edges.save(b)
    return a, b


def main():
    palier = sys.argv[1]
    seeds = [int(s) for s in (sys.argv[2] if len(sys.argv) > 2 else "21,22").split(",")]
    keys = sys.argv[3].split(",") if len(sys.argv) > 3 else list(SUJETS)
    head, tail = STYLE[palier]
    tiles = []
    for key in keys:
        a, b = guides(key)
        start, edges = cg.upload(a), cg.upload(b)
        for s in seeds:
            out = work("cartes", f"{palier}_{key}_s{s}.png")
            graph = cg.zimage_workflow(head + SUJETS[key][palier] + tail, s, (W, H), start, [(edges, *CONTOURS)], 1.0, LORA)
            print(palier, key, s, f"{cg.run(graph, out):.0f} s", flush=True)
            tiles.append((f"{key} {s}", out))
    cg.contact_sheet(tiles, work("cartes", f"planche_{palier}_{seeds[0]}_{len(keys)}.png"), width=440, per_row=4)


if __name__ == "__main__":
    main()
