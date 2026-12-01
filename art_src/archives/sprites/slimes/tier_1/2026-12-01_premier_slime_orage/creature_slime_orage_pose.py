"""Le guide du Slime d'orage (tier 1), pour une generation guidee par ComfyUI.

Le Slime d'orage n'est pas humanoide : il n'a pas de carte OpenPose, seulement sa silhouette en
contours. Sans guide, deux tours de six images ont sorti son nuage d'orage detache, au-dessus de lui ;
le proprietaire le veut autour du slime (01/12/2026). Le guide trace donc la goutte des elementaires,
de face, sa base en lobes dans une flaque, et un anneau de nuage en bouffees rondes qui la ceint par
le milieu, plus large qu'elle, sous les yeux ; trois petites pointes en zigzag sur le sommet.

Les formes se posent de l'arriere vers l'avant, chacune cachant celles qu'elle couvre ; les contours
se tracent ensuite la ou deux formes visibles se touchent. Les lobes voisins sont des formes distinctes :
leur contour commun dit les rondeurs ; ce sont des demi-ovales poses sur la flaque, pour ne pas se lire
comme d'autres bouffees. Le nuage est un cumulus d'une seule forme : des bouffees rondes en haut, un bas
plat, et quelques plis en arc traces dedans ; trace en bouffees distinctes, il se lisait comme des bulles.

    python creature_slime_orage_pose.py <prefixe>

Ecrit <prefixe>_edges.png et <prefixe>_guide.png, a donner a comfy_gen.py --creature --pose 0.
"""
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from pose import EDGE, START, H, W

# en pixels de l'image 1024 x 1536 ; le sol est a 1260, 0.82 de la hauteur
PUDDLE = (145, 1195, 879, 1285)  # la flaque, une ellipse plate sous lui
BASE = 1240  # la ligne ou la gelee touche la flaque
BODY = ((512, 1000), (250, 290))  # la goutte : centre et demi-axes, coupee a BASE
LOBES = [(300, 1215, 100, 50), (430, 1222, 92, 50), (594, 1222, 92, 50), (724, 1215, 100, 50)]  # la base en lobes, sous le nuage
PUFFS = [(215, 1050, 60), (318, 1015, 72), (440, 995, 72), (580, 998, 76), (700, 1015, 72), (808, 1050, 60)]  # les bouffees du nuage
BAND = (150, 1015, 874, 1140)  # le bas du nuage, plat, qui ceint le corps par le milieu
SEAMS = [(270, 1060, 380, 1110), (390, 1035, 500, 1100), (520, 1040, 640, 1100), (650, 1060, 760, 1110)]  # quelques plis en arc dans le nuage
EYES = [(440, 860, 18, 28), (584, 860, 18, 28)]  # les deux yeux, au-dessus du nuage
SPIKES = [(420, 735), (512, 715), (604, 735)]  # le pied des trois pointes en zigzag, sur le sommet
SPIKE = [(-22, 0), (-8, -48), (-24, -48), (4, -112), (-2, -62), (14, -62), (22, 0)]  # un eclair fige, court et plein


def labels():
    """Chaque forme peinte de son numero, de l'arriere vers l'avant : la derniere cache les autres."""
    im = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(im)
    d.ellipse(PUDDLE, fill=1)
    (cx, cy), (rx, ry) = BODY
    body = Image.new("L", (W, H), 0)
    ImageDraw.Draw(body).ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=255)
    for i, (x, y, rx, ry) in enumerate(LOBES):
        lobe = Image.new("L", (W, H), 0)
        ImageDraw.Draw(lobe).ellipse((x - rx, y - ry, x + rx, y + ry), fill=255)
        body.paste(0, mask=lobe)
        ImageDraw.Draw(lobe).rectangle((0, BASE, W, H), fill=0)
        im.paste(3 + i % 2, mask=lobe)
    ImageDraw.Draw(body).rectangle((0, BASE, W, H), fill=0)
    im.paste(2, mask=body)
    for x, y in SPIKES:
        d.polygon([(x + dx, y + dy) for dx, dy in SPIKE], fill=5)
    for i, (x, y, r) in enumerate(PUFFS):
        d.ellipse((x - r, y - r, x + r, y + r), fill=10)
    d.ellipse(BAND, fill=10)
    for x, y, rx, ry in EYES:
        d.ellipse((x - rx, y - ry, x + rx, y + ry), fill=6)
    return im


def slime_edges():
    """Les contours, blanc sur noir : la ou deux formes visibles se touchent, epaissis a EDGE."""
    lab = labels()
    edge = Image.new("L", (W, H), 0)
    for dx, dy in ((1, 0), (0, 1)):
        moved = ImageChops.offset(lab, dx, dy)
        edge = ImageChops.lighter(edge, ImageChops.difference(lab, moved).point(lambda v: 255 if v else 0))
    edge = edge.filter(ImageFilter.MaxFilter(EDGE if EDGE % 2 else EDGE + 1))
    d = ImageDraw.Draw(edge)
    for box in SEAMS:
        d.arc(box, 200, 340, fill=255, width=EDGE)
    return edge


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage : creature_slime_orage_pose.py <prefixe>")
    prefix = sys.argv[1]
    slime_edges().save(prefix + "_edges.png")
    Image.new("RGB", (W, H), START).save(prefix + "_guide.png")
