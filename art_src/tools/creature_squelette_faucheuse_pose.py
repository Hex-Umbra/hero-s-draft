"""Les guides de pose de la Squelette faucheuse (tier 3), refaite sous Z-Image le 04/12/2026.

De face, l'appui large, prete a faucher : la faux armee a 45 degres au-dessus de son epaule
droite, tenue a deux mains, la main droite haute au-dessus de l'epaule, la main gauche basse, a la
taille ; la lame, perpendiculaire au manche, se courbe par-dessus la capuche, sans passer devant le
crane. La faux, que
OpenPose ne connait pas, est tracee a part, en contours. Le dessin du bonhomme et l'ecriture des
guides sont dans pose.py. L'ancienne Faucheuse (SDXL, de trois quarts) avait son propre script,
creature_faucheuse_pose.py.

    python creature_squelette_faucheuse_pose.py <prefixe>

Ecrit <prefixe>_pose.png, <prefixe>_edges.png et <prefixe>_guide.png.
"""
import sys

from PIL import Image, ImageDraw

from pose import EDGE, H, W, at, write_guides

# en fractions de l'image ; sa droite est a gauche de l'image
KEYPOINTS = {
    0: (0.50, 0.33), 1: (0.50, 0.40),
    2: (0.40, 0.42), 3: (0.28, 0.40), 4: (0.22, 0.31),
    5: (0.60, 0.42), 6: (0.63, 0.50), 7: (0.50, 0.50),
    8: (0.45, 0.60), 9: (0.37, 0.76), 10: (0.31, 0.93),
    11: (0.55, 0.60), 12: (0.63, 0.76), 13: (0.69, 0.93),
    14: (0.485, 0.32), 15: (0.515, 0.32), 16: (0.47, 0.325), 17: (0.53, 0.325),
}

# la lame, de la douille vers la pointe : le dos, puis le fil, en fractions de l'image
BLADE_BACK = [(0.20, 0.12), (0.32, 0.06), (0.46, 0.035), (0.60, 0.045), (0.70, 0.09)]
BLADE_EDGE = [(0.70, 0.09), (0.58, 0.07), (0.46, 0.08), (0.34, 0.11), (0.23, 0.17), (0.15, 0.225)]


def scythe_edges(points):
    """La faux en contours : le manche passe par les deux mains, de la main gauche vers le bas jusque
    devant le genou gauche, et de la main droite vers le haut jusqu'a la douille ; la lame part de la douille
    et se courbe par-dessus la capuche, la pointe vers la droite de l'image."""
    low, high = points[7], points[4]
    dx, dy = high[0] - low[0], high[1] - low[1]
    butt = (low[0] - 0.8 * dx, low[1] - 0.8 * dy)
    head = (high[0] + 0.4 * dx, high[1] + 0.4 * dy)
    out = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(out)
    d.line([at(butt), at(head)], fill=255, width=EDGE)
    d.line([at(head)] + [at(q) for q in BLADE_BACK + BLADE_EDGE] + [at(head)], fill=255, width=EDGE, joint="curve")
    return out


if __name__ == "__main__":
    write_guides(sys.argv[1], KEYPOINTS, scythe_edges(KEYPOINTS))
