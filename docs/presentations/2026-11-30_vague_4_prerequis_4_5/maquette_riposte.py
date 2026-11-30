"""Maquettes : comment se lit la riposte d'un slime, sur la capture du proprietaire (Slime au centre).

Mesures du jeu (lib/game/systems/ornament_layout.dart, ornament_paint.dart) : la ligne des statuts a
38 px ref au-dessus du haut de la creature, au pas de 46 ; l'emoji en 22, la valeur cernee en 16 gras,
decalee de (13, 13), verte pour un bonus (#69F0AE), rouge pour une alteration (#FF5252) ; la pastille
"+N" en ambre (#FFBF40). Capture : 1130 px de jeu pour 1080 px ref, k = 1,046.
"""
import sys
from PIL import Image, ImageDraw, ImageFont

SRC, OUT = sys.argv[1], sys.argv[2]
K = 1130 / 1080
TOP = 120
FEET_X = 1000
CROWN_Y = 532 - TOP          # le haut du Slime dans la zone de jeu
ROW_Y = CROWN_Y - 38 * K
PITCH = 46 * K
GREEN, RED, AMBER, ICE, INK = (105, 240, 174), (255, 82, 82), (255, 191, 64), (64, 196, 255), (10, 8, 14)

EMOJI = ImageFont.truetype("C:/Windows/Fonts/seguiemj.ttf", 109)   # rendu net puis reduit
BOLD = "C:/Windows/Fonts/arialbd.ttf"

base = Image.open(SRC).convert("RGBA")
game = base.crop((0, TOP, base.width, base.height))


def emoji(ch, size):
    im = Image.new("RGBA", (400, 400), (0, 0, 0, 0))
    ImageDraw.Draw(im).text((200, 200), ch, font=EMOJI, embedded_color=True, anchor="mm")
    im = im.crop(im.getbbox())
    s = size / max(im.size)
    return im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)


def outlined(d, xy, text, size, color, anchor="mm"):
    f = ImageFont.truetype(BOLD, round(size))
    d.text(xy, text, font=f, fill=color, stroke_width=max(2, round(2 * K)), stroke_fill=INK, anchor=anchor)


def status_row(im, icons, more=0):
    """icons : liste de (emoji, valeur, couleur) ; more : le nombre cache derriere "+N"."""
    d = ImageDraw.Draw(im)
    n = len(icons)
    for i, (ch, value, color) in enumerate(icons):
        cx = FEET_X + (i - (n - 1) / 2) * PITCH
        g = emoji(ch, 22 * K)
        im.alpha_composite(g, (round(cx - g.width / 2), round(ROW_Y - g.height / 2)))
        outlined(d, (cx + 13 * K, ROW_Y + 13 * K), value, 16 * K, color)
    if more:
        cx = FEET_X + ((n - 1) / 2) * PITCH + 34 * K
        w, h = 30 * K, 22 * K
        d.rounded_rectangle((cx - w / 2, ROW_Y - h / 2, cx + w / 2, ROW_Y + h / 2), radius=6, fill=(20, 20, 30, 240),
                            outline=AMBER, width=2)
        outlined(d, (cx, ROW_Y), f"+{more}", 14 * K, AMBER)


def floating(im, xy, text, size, color):
    outlined(ImageDraw.Draw(im), xy, text, size * K, color)


def scene(icons=(), more=0, fired=False):
    im = game.copy()
    status_row(im, list(icons), more)
    if fired:
        floating(im, (FEET_X + 170 * K, CROWN_Y + 10 * K), "Riposte !", 26, ICE)
        floating(im, (FEET_X + 70 * K, 820 - TOP), "+1", 26, ICE)
        g = emoji("❄️", 26 * K)
        im.alpha_composite(g, (round(FEET_X + 100 * K), round(820 - TOP - g.height / 2)))
    return im.crop((620, 260, 1380, 1000 - TOP + 40)).convert("RGB")


RIPOSTE = "↩️"
ALTS = [("❄️", "2/3", RED), ("🔥", "3", RED), ("⚡", "1/3", RED)]
shots = {
    "q5e_a_reel": scene([(RIPOSTE, "50%", GREEN)]),
    "q5e_a_pire": scene([(RIPOSTE, "50%", GREEN)] + ALTS[:2], more=1),
    "q5e_b_pire": scene(ALTS, more=1),
    "q5e_c_reel": scene([("❄️", "50%", GREEN)]),
    "q5e_c_pire": scene([("❄️", "50%", GREEN), ("❄️", "2/3", RED), ("🔥", "3", RED)], more=1),
    "q5e_d_reel": scene([]),
    "q5e_part": scene([(RIPOSTE, "50%", GREEN)], fired=True),
}
for name, im in shots.items():
    im.save(f"{OUT}/{name}.png")
print("ok", list(shots), im.size)
