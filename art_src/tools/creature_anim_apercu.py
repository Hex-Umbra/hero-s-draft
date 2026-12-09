"""La planche et le GIF d'une animation, ou de plusieurs versions cote a cote.

    python creature_anim_apercu.py <sortie sans extension> <images x1/> [<images x1/> ...] [--echelle 4]

Chaque <images x1/> est une sortie de creature_anim_grille.py : poses.json et une image par pose, sur un
canevas commun. Avec un seul dossier, ecrit <sortie>_planche.png (le spritesheet : les images cote a cote,
x1, fond transparent), <sortie>_planche_x4.png (agrandie, sur fond sombre, la ligne de sol tracee) et
<sortie>.gif (agrandi, en boucle, un repos de REPOS ms devant). Avec plusieurs, les versions sont cote a cote
dans le GIF et l'une sous l'autre dans la planche agrandie ; pas de spritesheet.
"""
import argparse
import json
import os

from PIL import Image, ImageDraw

from creature_grille import MARGE

BG = (34, 36, 46)
GROUND = (60, 64, 78)
REPOS = 600  # le repos avant l'attaque, dans le GIF


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("dossiers", nargs="+")
    ap.add_argument("--echelle", type=int, default=4)
    a = ap.parse_args()
    poses = json.load(open(os.path.join(a.dossiers[0], "poses.json"), encoding="utf-8"))
    versions = [[Image.open(os.path.join(d, f"{p['nom']}.png")).convert("RGBA") for p in poses] for d in a.dossiers]
    w, h = versions[0][0].size
    s = a.echelle

    def on_bg(f):
        bg = Image.new("RGBA", f.size, BG + (255,))
        ImageDraw.Draw(bg).line([(0, h - MARGE), (w, h - MARGE)], fill=GROUND + (255,))
        bg.alpha_composite(f)
        return bg.convert("RGB").resize((w * s, h * s), Image.NEAREST)

    if len(versions) == 1:
        sheet = Image.new("RGBA", (w * len(poses), h), (0, 0, 0, 0))
        for i, f in enumerate(versions[0]):
            sheet.alpha_composite(f, (i * w, 0))
        sheet.save(a.sortie + "_planche.png")
    big = Image.new("RGB", (w * s * len(poses), h * s * len(versions)), BG)
    for r, frames in enumerate(versions):
        for i, f in enumerate(frames):
            big.paste(on_bg(f), (i * w * s, r * h * s))
    big.save(a.sortie + "_planche_x4.png")
    seq = []
    for i in [0] + list(range(len(poses))):
        frame = Image.new("RGB", (w * s * len(versions), h * s), BG)
        for c, frames in enumerate(versions):
            frame.paste(on_bg(frames[i]), (c * w * s, 0))
        seq.append(frame)
    durations = [REPOS] + [p["duree"] for p in poses]
    seq[0].save(a.sortie + ".gif", save_all=True, append_images=seq[1:], duration=durations, loop=0)
    print(a.sortie + ".gif", sum(durations), "ms")


if __name__ == "__main__":
    main()
