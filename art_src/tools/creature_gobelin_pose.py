"""Les guides de pose du Gobelin (tier 1), pour une generation guidee par ComfyUI.

Le Gobelin se tient de face, l'appui large, et crie sur le spectateur, les bras grands ouverts et
releves de chaque cote, la tete degagee. Sa main gauche serre une dague ebrechee, la lame levee et
penchee vers l'exterieur, pour que la lame et son poison se voient ; sa main droite est fermee en
poing, vide. De face, la droite du personnage est a gauche de l'image. La dague, que OpenPose ne
connait pas, est tracee a part, en contours. Le dessin du bonhomme et l'ecriture des guides sont
dans pose.py.

    python creature_gobelin_pose.py <prefixe>

Ecrit <prefixe>_pose.png, <prefixe>_edges.png et <prefixe>_guide.png, a donner a
comfy_gen.py --creature.
"""
import math
import sys

from PIL import Image, ImageDraw

from pose import EDGE, H, W, at, write_guides

# en fractions de l'image ; la silhouette occupe la moitie basse du cadre, les pieds sur la ligne de sol
# (y = 183 / 192), et les jambes presque droites, le genou a peine ouvert
KEYPOINTS = {
    0: (0.50, 0.525), 1: (0.50, 0.5675), 2: (0.4425, 0.5825), 3: (0.38, 0.6225), 4: (0.335, 0.5975),
    5: (0.5575, 0.5825), 6: (0.62, 0.6225), 7: (0.665, 0.5975), 8: (0.475, 0.7175), 9: (0.4525, 0.8175),
    10: (0.435, 0.915), 11: (0.525, 0.7175), 12: (0.5475, 0.8175), 13: (0.565, 0.915), 14: (0.4775, 0.515),
    15: (0.5225, 0.515), 16: (0.445, 0.5175), 17: (0.555, 0.5175),
}
DAGGER_ANGLE = 60  # la lame, en degres au-dessus de l'horizontale, penchee vers l'exterieur (la droite de l'image)
GRIP, GUARD, BLADE, WIDTH = 14, 11, 88, 8  # en pixels depuis le poignet : la poignee, la garde, la lame, sa demi-largeur
NOTCH = (0.45, 5)  # l'ebrechure : sa place le long de la lame, en part de sa longueur, et sa profondeur en pixels


def dagger_edges():
    """La dague en contours : la poignee qui sort du poing, la garde, puis la lame ebrechee."""
    out = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(out)
    wx, wy = at(KEYPOINTS[7])
    a = math.radians(DAGGER_ANGLE)
    ux, uy = math.cos(a), -math.sin(a)  # le long de la lame
    nx, ny = -uy, ux  # en travers

    def p(along, across=0.0):
        return wx + ux * along + nx * across, wy + uy * along + ny * across

    d.line([p(-GRIP), p(GRIP)], fill=255, width=EDGE)  # la poignee, de part et d'autre du poing
    d.line([p(GRIP, -GUARD), p(GRIP, GUARD)], fill=255, width=EDGE)  # la garde
    base, tip = GRIP + 2, GRIP + 2 + BLADE
    notch = base + NOTCH[0] * BLADE
    blade = [p(base, -WIDTH), p(notch - 5, -WIDTH), p(notch, -WIDTH + NOTCH[1]), p(notch + 5, -WIDTH),
             p(tip - 22, -WIDTH * 0.8), p(tip), p(tip - 22, WIDTH * 0.8), p(base, WIDTH)]
    d.line(blade + [blade[0]], fill=255, width=EDGE, joint="curve")
    return out


if __name__ == "__main__":
    write_guides(sys.argv[1], KEYPOINTS, dagger_edges())
