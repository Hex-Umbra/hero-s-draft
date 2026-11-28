"""La passe de nettete d'une creature : reperer les details que les regles de l'etape 6 laissent, puis les retoucher case par case.

Les regles de la mise sur la grille fondent les grains, les points et les petites taches. Il reste ce
qu'une regle ne peut pas trier sans casser un detail voulu : une raie claire de la taille d'un reflet
d'arcade, un trait ou deux sombres de meme clarte alternent, une case seule dans un oeil. Cet outil
les repere, l'agent les regarde et choisit, le proprietaire valide, puis l'outil les retouche.

    python creature_retouche.py reperer <sprite.aseprite> <planche.png> [--brouillon <retouches.json>]
    python creature_retouche.py appliquer <sprite.aseprite> <retouches.json> <sortie.aseprite> <planche.png>
                                          [--apercu <apercu.aseprite> <sortie_apercu.aseprite>]

reperer numerote sur une planche les cases candidates, a cote du sprite net, de trois sortes :
- trait : une tache de 2 a 40 cases, entouree pour moitie au moins par une seule couleur, nettement
  plus claire ou plus sombre qu'elle. Un reflet de peau, une ombre en miettes. Les reflets qui
  dessinent le visage en sont aussi : c'est a l'oeil de trier ;
- deux tons : une petite tache collee a une couleur de meme clarte, mais d'une autre teinte. Un trait
  qui hesite entre deux sombres, comme une paupiere brune et olive ;
- dans un accent : une case d'une autre couleur qui mord dans un accent (un oeil, un croc), entouree
  par lui sur cinq cotes au moins.
Avec --brouillon, chaque candidat devient une retouche proposee, vers la couleur qui l'entoure :
l'agent ne garde que celles que le proprietaire valide.

appliquer lit les retouches, chacune de la forme
    {"zone": "reflet du ventre", "de": [r, g, b], "vers": [r, g, b], "cases": [[x, y], ...]}
Chaque case doit avoir la couleur `de` dans le calque visible a cet endroit, et `vers` doit etre une
couleur du sprite : la retouche ne change pas la palette. Une case qui n'a plus la couleur attendue
arrete l'outil (le sprite a change depuis le reperage). La planche montre l'avant et l'apres.
"""
import argparse
import collections
import json
import math

from PIL import Image, ImageDraw, ImageFont

from aseprite_io import read_layers
from bg_import import _lab
from creature_layers import CONTOUR_DROP, DECOR, N8, accents, write

TRAIT_SIZE = (2, 40)  # les cases d'un trait candidat : en dessous, les regles s'en chargent ; au-dela, c'est une surface
TRAIT_SURROUND = 0.5  # la part de son entourage que doit tenir la couleur qui l'entoure
TRAIT_CONTRAST = 10  # l'ecart de clarte qui le distingue de cette couleur
TWO_TONES_SIZE = 12  # au plus, les cases d'une tache de deux tons
TWO_TONES_LIGHTNESS = 4  # l'ecart de clarte sous lequel deux couleurs sont de meme clarte
TWO_TONES_GAP = 10  # l'ecart, en Lab, au-dela duquel ce sont deux teintes
TWO_TONES_SHARE = 0.2  # la part de son entourage que doit tenir l'autre ton
IN_ACCENT = 5  # les voisines, sur huit, qu'un accent doit tenir autour d'une case pour qu'elle soit dedans
ZOOM, CROP_ZOOM, PAD = 6, 12, 3
BACKGROUND = (40, 40, 48, 255)
MARK = (255, 0, 255)


def flatten(layers):
    out = Image.new("RGBA", layers[0][1].size, (0, 0, 0, 0))
    for _, im in layers:
        out = Image.alpha_composite(out, im)
    return out


def creature_layers(path, name):
    """Les calques d'un sprite, ou ceux d'un apercu avec son Décor en premier : (calques, index du premier calque de la creature)."""
    layers = read_layers(path, name)
    first = 1 if layers[0][0] == DECOR else 0
    return layers, first


def blobs(colour, cells):
    """Les taches d'une couleur, en voisinage a 8 : [(couleur, [cases])]."""
    seen, out = set(), []
    for start in sorted(cells):
        if start in seen:
            continue
        col, comp, stack = colour[start], [start], [start]
        seen.add(start)
        while stack:
            x, y = stack.pop()
            for dx, dy in N8:
                n = (x + dx, y + dy)
                if n in cells and n not in seen and colour[n] == col:
                    seen.add(n)
                    comp.append(n)
                    stack.append(n)
        out.append((col, comp))
    return out


def find(sprite):
    """Les candidats d'un sprite : [(sorte, de, vers, [cases])]."""
    p = sprite.load()
    cells = {(x, y) for y in range(sprite.height) for x in range(sprite.width) if p[x, y][3]}
    colour = {c: p[c][:3] for c in cells}
    keep = accents(sorted(set(colour.values())))
    L = {c: _lab(c)[0] for c in set(colour.values())}
    found = []
    for col, comp in blobs(colour, cells):
        inside = set(comp)
        ring = {(x + dx, y + dy) for x, y in comp for dx, dy in N8} - inside
        around = collections.Counter(colour[n] for n in ring if n in cells)
        if not around:
            continue
        outside = any(n not in cells for n in ring)
        top, k = around.most_common(1)[0]
        share = k / sum(around.values())
        if col in keep or top in keep:
            continue
        elif (TRAIT_SIZE[0] <= len(comp) <= TRAIT_SIZE[1] and share >= TRAIT_SURROUND
              and abs(L[col] - L[top]) >= TRAIT_CONTRAST
              and not (outside and L[col] < L[top] - CONTOUR_DROP)):
            found.append(("trait", col, top, comp))
        elif len(comp) <= TWO_TONES_SIZE:
            total = sum(around.values())
            twins = [c for c, n in around.items() if c not in keep and n / total >= TWO_TONES_SHARE
                     and abs(L[c] - L[col]) <= TWO_TONES_LIGHTNESS and math.dist(_lab(c), _lab(col)) >= TWO_TONES_GAP]
            if twins:
                found.append(("deux tons", col, max(twins, key=lambda c: around[c]), comp))
    for c in sorted(cells):  # une case d'une autre couleur qui mord dans un accent, meme reliee a sa tache
        around = collections.Counter(colour.get((c[0] + dx, c[1] + dy)) for dx, dy in N8)
        top, k = max(((a, n) for a, n in around.items() if a in keep and a != colour[c]), key=lambda t: t[1], default=(None, 0))
        if colour[c] not in keep and k >= IN_ACCENT:
            found = [(kind, col, to, [x for x in comp if x != c]) for kind, col, to, comp in found]
            found = [f for f in found if f[3]] + [("dans un accent", colour[c], top, [c])]
    return sorted(found, key=lambda f: (f[3][0][1], f[3][0][0]))


def font(size):
    try:
        return ImageFont.truetype("arial.ttf", size)
    except OSError:
        return ImageFont.load_default()


def on_background(im):
    return Image.alpha_composite(Image.new("RGBA", im.size, BACKGROUND), im).convert("RGB")


def reperer(a):
    layers, first = creature_layers(a.sprite, "retouche_reperer")
    sprite = flatten(layers[first:])
    found = find(sprite)
    clean = on_background(sprite).resize((sprite.width * ZOOM, sprite.height * ZOOM), Image.NEAREST)
    big = clean.copy()
    d = ImageDraw.Draw(big)
    f = font(14)
    for x in range(0, sprite.width, 8):  # un repere toutes les 8 cases, pour situer une case a l'oeil
        d.line([(x * ZOOM, 0), (x * ZOOM, 4)], fill=(200, 200, 200))
        d.text((x * ZOOM + 2, 4), str(x), fill=(200, 200, 200), font=font(10))
    for y in range(0, sprite.height, 8):
        d.line([(0, y * ZOOM), (4, y * ZOOM)], fill=(200, 200, 200))
        d.text((6, y * ZOOM + 1), str(y), fill=(200, 200, 200), font=font(10))
    for i, (kind, col, to, comp) in enumerate(found, 1):
        for x, y in comp:
            d.rectangle([x * ZOOM, y * ZOOM, (x + 1) * ZOOM - 1, (y + 1) * ZOOM - 1], outline=MARK)
        x0, y0 = min(c[0] for c in comp), min(c[1] for c in comp)
        d.text((x0 * ZOOM - 4, y0 * ZOOM - 16), str(i), fill=MARK, font=f)
        print(f"{i:3d}  {kind:15s} {len(comp):2d} case(s) en {comp[0]}  {col} -> {to}")
    out = Image.new("RGB", (2 * big.width + 12, big.height), (30, 30, 36))  # le sprite net a cote : les reperes cachent ce qu'ils designent
    out.paste(clean, (0, 0))
    out.paste(big, (big.width + 12, 0))
    out.save(a.planche)
    print(f"{len(found)} candidat(s), numerotes sur {a.planche}")
    if a.brouillon:
        with open(a.brouillon, "w", encoding="utf-8") as fh:
            json.dump({"retouches": [dict(zone=f"{i} : {kind}", de=list(col), vers=list(to), cases=[list(c) for c in sorted(comp)])
                                     for i, (kind, col, to, comp) in enumerate(found, 1)]}, fh, ensure_ascii=False, indent=1)
        print(f"brouillon des retouches : {a.brouillon}")


def apply(layers, first, retouches):
    """Retouche les calques de la creature en place ; renvoie les cases changees de chaque retouche."""
    sprite = flatten(layers[first:])
    used = {c[:3] for c in sprite.get_flattened_data() if c[3]}
    changed = []
    for r in retouches:
        de, vers = tuple(r["de"]), tuple(r["vers"])
        assert vers in used, f"« {r['zone']} » : {vers} n'est pas une couleur du sprite"
        cells = [tuple(c) for c in r["cases"]]
        assert cells, f"« {r['zone']} » ne designe aucune case"
        for x, y in cells:
            top = next((im for _, im in reversed(layers[first:]) if im.getpixel((x, y))[3]), None)
            assert top is not None, f"« {r['zone']} » : la case {(x, y)} est hors de la creature"
            here = top.getpixel((x, y))[:3]
            assert here == de, f"« {r['zone']} » : la case {(x, y)} est {here}, pas {de} : le sprite a change depuis le reperage"
            top.putpixel((x, y), vers + (255,))
        changed.append(cells)
    return changed


def board(before, after, changed, names, path):
    tiles = []
    for cells, zone in zip(changed, names):
        x0, y0 = max(min(c[0] for c in cells) - PAD, 0), max(min(c[1] for c in cells) - PAD, 0)
        x1, y1 = min(max(c[0] for c in cells) + PAD + 1, before.width), min(max(c[1] for c in cells) + PAD + 1, before.height)
        size = ((x1 - x0) * CROP_ZOOM, (y1 - y0) * CROP_ZOOM)
        tiles.append((zone, before.crop((x0, y0, x1, y1)).resize(size, Image.NEAREST), after.crop((x0, y0, x1, y1)).resize(size, Image.NEAREST)))
    whole = (before.width * 3, before.height * 3)
    tiles.append(("la creature entiere", before.resize(whole, Image.NEAREST), after.resize(whole, Image.NEAREST)))
    gap, label = 12, 24
    w = max(t[1].width for t in tiles)
    out = Image.new("RGB", (2 * w + 3 * gap, label + sum(t[1].height + label + gap for t in tiles)), (30, 30, 36))
    d, f = ImageDraw.Draw(out), font(16)
    d.text((gap, 4), "avant", fill=(235, 235, 235), font=f)
    d.text((2 * gap + w, 4), "apres", fill=(235, 235, 235), font=f)
    y = label
    for zone, a, b in tiles:
        d.text((gap, y + 4), zone, fill=(210, 210, 160), font=f)
        y += label
        out.paste(a, (gap, y))
        out.paste(b, (2 * gap + w, y))
        y += a.height + gap
    out.save(path)


def appliquer(a):
    with open(a.retouches, encoding="utf-8") as fh:
        retouches = json.load(fh)["retouches"]
    names = [r["zone"] for r in retouches]
    layers, first = creature_layers(a.sprite, "retouche_sprite")
    before = on_background(flatten(layers))
    changed = apply(layers, first, retouches)
    after = on_background(flatten(layers))
    palette = sorted({c[:3] for c in flatten(layers).get_flattened_data() if c[3]}, key=lambda c: _lab(c)[0])
    write("retouche_sprite", layers, a.sortie, tuple(n for n, _ in layers), palette)
    if a.apercu:
        view, vfirst = creature_layers(a.apercu[0], "retouche_apercu")
        assert vfirst == 1, f"{a.apercu[0]} n'a pas de calque « {DECOR} » en premier"
        before = flatten(view).convert("RGB")
        apply(view, vfirst, retouches)
        after = flatten(view).convert("RGB")
        write("retouche_apercu", view, a.apercu[1], (DECOR,), palette)
    board(before, after, changed, names, a.planche)
    print(f"{sum(map(len, changed))} case(s) retouchee(s) en {len(retouches)} retouche(s) ; avant et apres : {a.planche}")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="commande", required=True)
    r = sub.add_parser("reperer", help="numerote les candidats sur une planche")
    r.add_argument("sprite")
    r.add_argument("planche")
    r.add_argument("--brouillon", help="ecrit chaque candidat comme une retouche proposee, en .json")
    p = sub.add_parser("appliquer", help="applique les retouches validees, sur une copie")
    p.add_argument("sprite")
    p.add_argument("retouches")
    p.add_argument("sortie")
    p.add_argument("planche")
    p.add_argument("--apercu", nargs=2, metavar=("APERCU", "SORTIE"), help="retouche aussi l'apercu, en .aseprite")
    a = ap.parse_args()
    reperer(a) if a.commande == "reperer" else appliquer(a)


if __name__ == "__main__":
    main()
