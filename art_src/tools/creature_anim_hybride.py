"""L'hybride d'une animation : les poses du code, ou seule la matiere neuve vient de Z-Image.

    python creature_anim_hybride.py <poses du code/> <poses repeintes/> <sortie/>

<poses du code/> est la sortie d'un script de poses (creature_slime_attaque_poses.py) : <nom>.png,
<nom>_masque.png, poses.json, et <nom>_zone.png pour une pose qui ajoute de la matiere. <poses repeintes/>
tient, sous les memes noms, chaque pose repeinte par Z-Image en img2img (comfy_gen.py --guide base) et son
masque BiRefNet (comfy_masque.py). Dans la zone, la pose repeinte et son masque remplacent ceux du code ;
partout ailleurs, et dans toute pose sans zone, le code reste tel quel : le corps ne repasse jamais par le
generateur, qui le retoucherait autrement a chaque image (essai du Slime, 07/12/2026 :
art_src/docs/exemples/essai_animation_slime.md).
"""
import json
import os
import shutil
import sys

from PIL import Image


def main():
    code, painted, out = sys.argv[1:4]
    os.makedirs(out, exist_ok=True)
    shutil.copy(os.path.join(code, "poses.json"), os.path.join(out, "poses.json"))
    for pose in json.load(open(os.path.join(code, "poses.json"), encoding="utf-8")):
        name = pose["nom"]
        rgb = Image.open(os.path.join(code, f"{name}.png")).convert("RGB")
        m = Image.open(os.path.join(code, f"{name}_masque.png")).convert("L")
        zone_path = os.path.join(code, f"{name}_zone.png")
        if os.path.exists(zone_path):
            region = Image.open(zone_path).convert("L")
            zr = Image.open(os.path.join(painted, f"{name}.png")).convert("RGB").resize(rgb.size)
            zm = Image.open(os.path.join(painted, f"{name}_masque.png")).convert("L").resize(rgb.size)
            rgb = Image.composite(zr, rgb, region)
            m = Image.composite(zm.point(lambda v: 255 if v > 128 else 0), m, region)
            print(name, "matiere neuve repeinte, zone", region.getbbox())
        rgb.save(os.path.join(out, f"{name}.png"))
        m.save(os.path.join(out, f"{name}_masque.png"))


if __name__ == "__main__":
    main()
