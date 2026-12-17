"""Les paliers epique et legendaire des sept cartes, peints par Z-Image Turbo et le LoRA pixel art.

    python peinture.py <legendaire|epique> [graines, ex. 31,32,33] [cartes]

Le guide est l'image et les contours du motif (dessins.py) ; les images arrivent dans .work/cartes/.
"""
import sys

import dessins

import comfy_gen as cg
import ladder
from aseprite_io import work
from PIL import Image, ImageDraw

W, H = 1280, 1024
LORA = ("elusarca-pixel-art.safetensors", 0.8)
CONTOURS = (0.45, 0.3)  # un peu plus tenu que l'essai du 16/12 : l'arme doit rester celle du heros

TETE = {
    "legendaire": "Intricate pixel art illustration for a legendary fantasy card, 16-bit masterpiece, dense detail, dithering, strong contrast and dramatic lighting, vivid colors. ",
    "epique": "Clean pixel art icon for a fantasy card, 16-bit, chunky readable shapes, limited vivid palette, bold dark outline, cel shading, one large centered subject filling the image. ",
}
FOND = {
    "paladin": " Background: a stormy sky torn open by golden divine light, rays and warm clouds, floating golden sparks.",
    "berserker": " Background: a blood red stormy sky, black smoke, a burning battlefield horizon, flying embers.",
    "mage": " Background: a deep violet night sky, swirling arcane mist, stars and floating purple sparks.",
    "commun": " Background: dark violet storm clouds, glowing embers and a molten red horizon.",
}
FOND_EPIQUE = " Background: a plain deep teal night sky with a few tiny stars, no ground, no horizon, nothing else."
SUJETS = {
    "strike_paladin": ("A crusader's longsword lies diagonally, its point to the upper right: a long straight polished steel blade, a straight silver steel crossguard with round ends, a red ruby lozenge in the middle of the guard, a brown leather grip, a round silver pommel with a red gem.",
                       " The blade is finely engraved and shines with holy light. A blazing white and golden crescent slash of light, made of rays and sparks, sweeps on the right of the blade.",
                       " A pale golden crescent slash of light curves on the right of the blade."),
    "strike_berserker": ("Two crude one-handed viking bearded axes crossed in an X, heads at the top, blades facing outward: dark rough iron heads with a bright sharpened edge, brown wooden handles wrapped in leather.",
                         " The iron is chipped, engraved with red glowing runes. Two furious blood-red slashes of energy and sparks sweep down on both sides.",
                         " Two red slash marks curve down on both sides."),
    "strike_mage": ("A gnarled dark wooden wizard staff lies diagonally from the lower left, its forked top clasps a burning violet magic flame at the upper center; a violet magic orb shoots from the flame to the lower right, leaving a curved violet trail.",
                    " The flame is tall, white-hot in its heart, with curling purple tongues; the wood is carved with glowing violet runes; arcane lightning and sparks fly around the orb.",
                    " The flame is bright violet with a white heart."),
    "defend_paladin": ("A crusader's kite shield seen from the front, rounded top and long pointed bottom: a white field with a large plain red cross, a thick polished steel rim.",
                       " The steel rim is finely engraved and riveted, the white enamel bears battle scratches and reflections. A blazing golden arc of holy light, made of rays and sparks, curves above the shield.",
                       " A pale golden arc of light curves above the shield."),
    "defend_berserker": ("An empty viking iron helmet seen from the front, two large curved ivory horns, a riveted bronze brow band, a nasal guard, cheek plates, darkness inside with two glowing red eyes.",
                         " The iron is dented and engraved with knotwork, grey fur hangs under the cheek plates. A furious blood-red arc of energy and sparks curves above the helmet.",
                         " A red arc of light curves above the helmet."),
    "defend_mage": ("A round glowing violet magic circle seen from the front, a protective arcane ward: a thick outer ring, a large diamond shape inside, four small white gems on its corners, a bright white crystal in the center.",
                    " The rings are covered with tiny glowing runes, crackling violet lightning and energy run along them, translucent purple force field inside.",
                    " Simple bright violet lines on a dark violet disc."),
    "concentration": ("A deck of blue playing cards with a golden diamond emblem on the left; two ivory cards with a golden diamond fly out of the deck to the upper right.",
                      " The cards are ornate, with golden filigree; trails of cyan light, runes and sparks follow the two flying cards.",
                      " Pale cyan light trails follow the two flying cards."),
}


def guides(key):
    m = dessins.MOTIFS[key]
    g = ladder.G(W, H, m)
    edges = Image.new("RGB", (W, H), (0, 0, 0))
    d = ImageDraw.Draw(edges)
    for pts in g.lines(fx=key != "strike_berserker"):
        d.line([tuple(p) for p in pts], fill=(255, 255, 255), width=4)
    a, b = work("cartes", f"{key}_start.png"), work("cartes", f"{key}_edges.png")
    ladder.smooth(g).convert("RGB").save(a)
    edges.save(b)
    return a, b


def main():
    palier = sys.argv[1]
    seeds = [int(s) for s in (sys.argv[2] if len(sys.argv) > 2 else "31,32,33").split(",")]
    keys = sys.argv[3].split(",") if len(sys.argv) > 3 else list(SUJETS)
    tiles = []
    for key in keys:
        start, edges = (cg.upload(p) for p in guides(key))
        sujet, riche, simple = SUJETS[key]
        classe = key.split("_")[-1]
        texte = TETE[palier] + sujet + (riche + FOND.get(classe, FOND["commun"]) if palier == "legendaire" else simple + FOND_EPIQUE)
        for s in seeds:
            out = work("cartes", f"{palier}_{key}_s{s}.png")
            print(palier, key, s, f"{cg.run(cg.zimage_workflow(texte, s, (W, H), start, [(edges, *CONTOURS)], 1.0, LORA), out):.0f} s", flush=True)
            tiles.append((f"{key} {s}", out))
    cg.contact_sheet(tiles, work("cartes", f"planche_{palier}_{seeds[0]}_{len(keys)}.png"), width=300, per_row=6)


if __name__ == "__main__":
    main()
