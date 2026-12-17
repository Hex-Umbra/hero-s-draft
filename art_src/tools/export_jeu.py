"""Exporte un .aseprite vers le PNG que le jeu charge : les calques visibles, aplatis.

python export_jeu.py <source.aseprite> <cible.png> [--calques NOM [NOM ...]] [--rogner] [--taille LxH]
    [--tete X0,Y0,X1,Y1 [--eclaircir F]]

--calques n'exporte que les calques nommes, masques ou non (un nom absent du fichier refuse
l'export) ; --rogner coupe l'image a son contenu, avant le controle de --taille.
--tete n'ecrit que ce cadre de l'image, la tete d'un boss : il se lit sur l'image entiere, que
--taille controle avant lui. --eclaircir multiplie les couleurs de la tete, pour une creature
trop sombre a la taille de la carte ; son alpha ne bouge pas.

L'outil affiche les calques exportes et ceux qu'il laisse, puis refuse une image dont la
taille n'est pas --taille : dans ce cas rien n'est ecrit sous la cible. Il ne convertit aucune
couleur (les cadres et les fonds restent en Apollo exact, le decor en couleurs peintes) : le PNG
reste indexe, comme Aseprite l'ecrit, et le jeu le decode en RGBA. Seule une tete s'ecrit en RGBA.
"""
import argparse
import os
import struct
import subprocess
import sys

from PIL import Image, ImageEnhance

import aseprite_io


def _layers(exe, source, all_layers):
    """Les noms de calques que --list-layers donne, tous ou seulement les visibles."""
    cmd = [exe, "-b"] + (["--all-layers"] if all_layers else []) + ["--list-layers", source]
    out = subprocess.run(cmd, check=True, capture_output=True).stdout.decode("utf-8")
    return [line.strip() for line in out.splitlines() if line.strip()]


def _png_size(path):
    """La taille d'un PNG, lue dans son en-tete IHDR sans decoder l'image."""
    with open(path, "rb") as f:
        head = f.read(24)
    return struct.unpack(">II", head[16:24])


def _parse_size(text):
    width, _, height = text.partition("x")
    return int(width), int(height)


def _parse_box(text):
    x0, y0, x1, y1 = (int(part) for part in text.split(","))
    if not (0 <= x0 < x1 and 0 <= y0 < y1):
        raise ValueError(text)
    return x0, y0, x1, y1


def _cut_head(path, box, brightness):
    """Ne garde que le cadre box de l'image, ses couleurs multipliees par brightness."""
    with Image.open(path) as image:
        head = image.convert("RGBA").crop(box)
    ImageEnhance.Brightness(head).enhance(brightness).save(path, optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("source")
    parser.add_argument("cible")
    parser.add_argument("--taille", type=_parse_size, help="la taille attendue, LxH")
    parser.add_argument("--calques", nargs="+", metavar="NOM", help="les seuls calques exportes")
    parser.add_argument("--rogner", action="store_true", help="rogner l'image a son contenu")
    parser.add_argument("--tete", type=_parse_box, metavar="X0,Y0,X1,Y1", help="n'ecrire que ce cadre, la tete d'un boss")
    parser.add_argument("--eclaircir", type=float, metavar="F", help="multiplier les couleurs de la tete")
    args = parser.parse_args()
    if args.eclaircir is not None and not args.tete:
        parser.error("--eclaircir ne va qu'avec --tete")
    sys.stdout.reconfigure(encoding="utf-8")

    exe = aseprite_io.aseprite_exe()
    every = _layers(exe, args.source, True)
    if args.calques:
        for name in args.calques:
            if name not in every:
                print(f"calque inconnu : {name}")
                return 1
        exported = [name for name in every if name in args.calques]
    else:
        exported = _layers(exe, args.source, False)
    left = [name for name in every if name not in exported]
    print("exportés :")
    for name in exported:
        print(f"  {name}")
    print("laissés :" if args.calques else "laissés, masqués :")
    for name in left or ["aucun"]:
        print(f"  {name}")

    staged = aseprite_io.work("export_jeu", os.path.basename(args.cible))
    cmd = [exe, "-b", args.source]
    for name in args.calques or []:
        cmd += ["--layer", name]
    if args.rogner:
        cmd.append("--trim")
    subprocess.run(cmd + ["--save-as", staged], check=True)
    size = _png_size(staged)
    if args.taille and size != args.taille:
        print(f"taille refusée : {size[0]}x{size[1]} au lieu de {args.taille[0]}x{args.taille[1]}")
        return 1
    if args.tete:
        if args.tete[2] > size[0] or args.tete[3] > size[1]:
            print(f"tête refusée : le cadre {args.tete} sort de l'image, {size[0]}x{size[1]}")
            return 1
        _cut_head(staged, args.tete, 1.0 if args.eclaircir is None else args.eclaircir)
        size = _png_size(staged)
    os.makedirs(os.path.dirname(os.path.abspath(args.cible)), exist_ok=True)
    os.replace(staged, args.cible)
    print(f"{args.cible} : {size[0]}x{size[1]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
