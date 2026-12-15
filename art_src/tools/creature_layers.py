"""Le decoupage d'une creature en calques : ce que toutes les formes de creature partagent.

Une recette dit quelles cases vont a quel calque, et ne contient que cela. Ce module fait le reste :
la mise sur la grille et sur la palette, les outils de tri que les recettes combinent, les controles et
l'ecriture des .aseprite. Deux recettes existent :

- creature_mots_layers.py, celle par defaut, pour toute forme de creature : SAM3 isole ce que
  designent les mots que la creature declare ;
- creature_squelette_layers.py, le repli sans ComfyUI : le tri par la couleur et la forme, ecrit
  pour les squelettes.

Une recette se lance comme un script :

    python creature_<recette>_layers.py <prefixe> <sprite.aseprite> [--sol 183]
                                        [--apercu <fond.aseprite> <apercu.aseprite>] [ses options]

<prefixe> est celui de creature_detour.py, dont on relit <prefixe>_cadree.png et
<prefixe>_silhouette.png. La grille se lit sur la creature elle-meme : son sprite ne depend
d'aucun fond. Sont ecrits :

- le sprite, la creature seule sur fond transparent : le livrable ;
- <prefixe>_calques.png, chaque calque seul sur un fond vif, pour le controle a l'oeil ;
- avec --apercu, la creature posee sur un fond de fenetre, au-dessus d'un calque « Décor ».

Ecrire une recette : une fonction separate(figure, options), qui renvoie les calques du bas vers le
haut, [(nom, {case: couleur})]. Ensemble, ils doivent redonner la creature, case pour case. Chaque
calque est un objet complet : fill le complete sous ceux qui le couvrent.

Toute creature a son ombre, dans le calque SHADOW, tout en bas (regle du 13/11/2026) : celle que
le generateur a peinte sous la ligne de sol, ou, s'il n'en a pas peint, celle que pose cast_shadow
sous ce qui repose au sol. Le calque se masque d'un clic : le jeu peut charger le sprite avec ou
sans son ombre, selon le fond.

Chaque creature a sa palette propre (decision du 26/11/2026) : ses couleurs principales, tirees de
l'image source, et quelques accents pour les petites taches vives (les yeux). Apollo n'a ni olive
ni vert-jaune terne, et y ramener une creature en perdait la tonalite. --apollo garde l'ancienne
mise sur Apollo, celle des creatures livrees avant cette date.
"""
import argparse
import math
import os

from PIL import Image

from aseprite_io import build, check_independent, read_layers, work, write_manifest
from bg_hall import APOLLO
from bg_import import MIN_SHARPNESS, _lab, grid_sharpness, lora_grid, tidy, to_grid
from creature_controle import sheet
from creature_detour import CELL

N8 = [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
N4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
SHADOW = "Ombre"  # le calque de l'ombre au sol : peinte avec la creature, ou posee par le code
DECOR = "Décor"  # le calque que l'apercu ajoute sous la creature
PALETTE_SIZE = 24  # la palette propre d'une creature : ses couleurs principales, par la mediane
ACCENTS = 8  # au plus, les couleurs ajoutees pour une petite tache vive que la mediane ecrase
ACCENT_GAP = 12  # l'ecart, en Lab, au-dela duquel une case n'est pas rendue par les couleurs principales
ACCENT_MIN = 3  # les cases qu'il faut a une tache pour gagner sa propre couleur
ISOLATED_GAP = 22  # l'ecart, en Lab, sous lequel un pixel isole prend la couleur de ses voisines
COLOURS = 12  # les couleurs du sprite, apres la fusion des plus proches (decision du 26/11/2026)
KEEP_APART = 25  # l'ecart, en Lab, au-dela duquel deux couleurs ne se fondent pas : un accent reste
SPECK_SIZE = 2  # au plus, les cases d'un point clair a retirer : un croc en a davantage
SPECK_RISE = 15  # la clarte dont un point clair depasse tout son entourage
BLOB_SUBTLE = 20  # l'ecart, en Lab, sous lequel une petite tache n'est qu'une nuance de ce qui l'entoure
BLOB_SUBTLE_SIZE = 16  # au plus, les cases d'une tache nuancee a fondre dans son entourage (un reflet de peau)
BLOB_SHARP_SIZE = 3  # au plus, les cases d'une tache contrastee a fondre (un point sombre, un grain)
BLOB_SURROUND = 0.6  # la part de l'entourage d'une tache que doit tenir une seule couleur
CONTOUR_DROP = 10  # la clarte dont un trait au bord de la silhouette doit etre plus sombre que son entourage pour en etre le contour


class Figure:
    """Ce qu'une recette lit : la creature sur la grille et sur sa palette, son image source et sa silhouette.

    cells : les cases de la creature ; colour et lab : leur couleur sur la grille ; ground : la ligne
    de sol. La grille fond ensemble des matieres que la source distingue encore : tone et core
    lisent la source."""

    def __init__(self, img, src, silhouette, ground, palette):
        self.img, self.src, self.ground, self.palette = img, src, ground, palette
        self.shadow_colour = min(palette, key=sum)  # l'ombre posee par le code : la couleur la plus sombre
        self.gw, self.gh = img.size
        ip, sp = img.load(), silhouette.load()
        self.cells = {(x, y) for y in range(self.gh) for x in range(self.gw) if sp[x, y]}
        self.colour = {c: ip[c] for c in self.cells}
        self.lab = {c: _lab(v) for c, v in self.colour.items()}
        self._tone = None

    @property
    def tone(self):
        """La couleur de chaque case dans la source, en Lab, sur la moyenne de la case : un cuir
        marbre y reste d'un seul ton, quand la grille le disperse entre plusieurs bruns."""
        if self._tone is None:
            means = self.src.resize((self.gw, self.gh), Image.BOX).load()
            self._tone = {c: _lab(means[c]) for c in self.cells}
        return self._tone

    def core(self, test):
        """Les cases dont la moitie du coeur, dans la source, passe test(L, a, b) : la lecture
        pixel par pixel, pour une matiere que la moyenne d'une case brouillerait."""
        sp = self.src.load()
        k = self.src.width // self.gw
        span = range(k // 4, k - k // 4)
        found = set()
        for cx, cy in self.cells:
            hits = sum(bool(test(*_lab(sp[cx * k + i, cy * k + j]))) for j in span for i in span)
            if hits * 2 >= len(span) ** 2:
                found.add((cx, cy))
        return found

    def below_ground(self):
        """Les cases sous la ligne de sol : l'ombre peinte avec la creature."""
        return {c for c in self.cells if c[1] > self.ground}

    def cast_shadow(self, standing):
        """L'ombre posee par le code, pour une creature dont le generateur n'a pas peint la sienne :
        une bande pleine, d'une seule couleur, en ellipse aplatie sous `standing`, les cases qui
        reposent au sol. On n'y compte pas l'arme, qui peut descendre plus bas que les pieds."""
        feet_row = max(y for _, y in standing)
        feet = [x for x, y in standing if feet_row - 2 <= y <= feet_row]
        cx, cy = (min(feet) + max(feet)) / 2 + 0.5, feet_row + 0.5
        rx, ry = 0.674 * ((max(feet) - min(feet)) / 2 + 6), 0.674 * 3.2  # un peu plus large que l'appui, haute de quatre cases
        return {(gx, gy): self.shadow_colour
                for gy in range(max(0, int(cy - ry) - 1), min(self.gh, int(cy + ry) + 2))
                for gx in range(max(0, int(cx - rx) - 1), min(self.gw, int(cx + rx) + 2))
                if math.hypot((gx + 0.5 - cx) / rx, (gy + 0.5 - cy) / ry) < 1}

    def footprint_shadow(self, lying, drop=3):
        """L'ombre posee par le code, pour une creature vue de dessus : l'empreinte de `lying`, les
        cases de ce qui repose au sol de tout son long, decalee de quelques cases vers le bas. Une
        bande sous les pieds n'a pas de sens ici : tout le corps touche le sol."""
        return {(x, y + drop): self.shadow_colour for x, y in lying if y + drop < self.gh}

    def pick(self, cells):
        """Les cases d'un calque, avec leur couleur sur la grille."""
        return {c: self.colour[c] for c in cells}

    def fill(self, own, area):
        """Le calque d'un objet complete sur `area` : chaque case manquante prend la couleur de ses
        voisines de l'objet, de proche en proche."""
        colour = self.pick(own)
        todo = set(area) - set(own)
        while todo:
            grown = {}
            for c in todo:
                near = [colour[n] for n in ((c[0] + dx, c[1] + dy) for dx, dy in N8) if n in colour]
                if near:
                    grown[c] = max(set(near), key=near.count)
            if not grown:
                break
            colour.update(grown)
            todo -= set(grown)
        return colour


def components(cells):
    """Les composantes connexes (voisinage a 4) d'un ensemble de cases, de la plus grande a la plus petite."""
    seen, comps = set(), []
    for start in cells:
        if start in seen:
            continue
        comp, stack = set(), [start]
        seen.add(start)
        while stack:
            c = stack.pop()
            comp.add(c)
            for dx, dy in N4:
                n = (c[0] + dx, c[1] + dy)
                if n in cells and n not in seen:
                    seen.add(n)
                    stack.append(n)
        comps.append(comp)
    return sorted(comps, key=len, reverse=True)


def grow(cells, k):
    """Les cases a `k` cases au plus d'un ensemble, en voisinage a 8."""
    out = set(cells)
    for _ in range(k):
        out |= {(c[0] + dx, c[1] + dy) for c in out for dx, dy in N8}
    return out


def touches(a, b):
    """Vrai si une case de `a` a une voisine (a 8) dans `b`."""
    return any((c[0] + dx, c[1] + dy) in b for c in a for dx, dy in N8)


def own_palette(colours, size=PALETTE_SIZE, final=COLOURS):
    """La palette propre d'une creature, tiree des couleurs de ses cases (une par case).

    La mediane en donne les couleurs principales, au plus size. Une petite tache vive, comme les
    yeux, y pese trop peu pour garder sa couleur : les cases que ces couleurs rendent mal (plus de
    ACCENT_GAP en Lab) en recoivent quelques autres, une par tache d'au moins ACCENT_MIN cases.
    Puis les deux couleurs les plus proches se fondent, en moyenne ponderee par leurs cases,
    jusqu'a final : la mediane laisse des tons presque en double, qui ne font que du bruit. Deux
    couleurs a plus de KEEP_APART ne se fondent jamais : un accent garde sa couleur, et la palette
    peut garder plus de final couleurs."""
    lab = {c: _lab(c) for c in set(colours)}

    def median(cols, n):
        m = Image.new("RGB", (len(cols), 1))
        m.putdata(cols)
        q = m.quantize(colors=n, method=Image.Quantize.MEDIANCUT, kmeans=3, dither=Image.Dither.NONE)
        p = q.getpalette()
        return [tuple(p[3 * i:3 * i + 3]) for i in sorted(set(q.get_flattened_data()))]

    def nearest(c, pal):
        return min(pal, key=lambda v: math.dist(lab[c], _lab(v)))

    pal = median(colours, size)
    far = [c for c in colours if math.dist(lab[c], _lab(nearest(c, pal))) > ACCENT_GAP]
    if far:
        extra = median(far, ACCENTS)
        count = {e: 0 for e in extra}
        for c in far:
            count[nearest(c, extra)] += 1
        pal += [e for e in extra if count[e] >= ACCENT_MIN and e not in pal]
    use = {v: 0 for v in pal}
    for c in colours:
        use[nearest(c, pal)] += 1
    return merge_close([(v, k) for v, k in use.items() if k], final)


def merge_close(weighted, final):
    """Fond deux a deux les couleurs [(couleur, poids)] jusqu'a final, sans jamais fondre deux
    couleurs a plus de KEEP_APART en Lab. A chaque pas se fond la paire qui coute le moins : son
    ecart au carre, multiplie par le poids de la plus petite des deux, a peu pres (methode de Ward).
    Deux tons presque en double se fondent d'abord ; deux grandes surfaces distinctes, comme une
    peau et des os, restent separees, meme proches."""
    groups = [(_lab(c), k, [(c, k)]) for c, k in weighted]
    while len(groups) > final:
        pairs = [(groups[i][1] * groups[j][1] / (groups[i][1] + groups[j][1]) * math.dist(groups[i][0], groups[j][0]) ** 2, i, j)
                 for i in range(len(groups)) for j in range(i + 1, len(groups))
                 if math.dist(groups[i][0], groups[j][0]) <= KEEP_APART]
        if not pairs:
            break
        _, i, j = min(pairs)
        members = groups[i][2] + groups[j][2]
        weight = sum(k for _, k in members)
        rgb = tuple(round(sum(c[t] * k for c, k in members) / weight) for t in range(3))
        groups[i] = (_lab(rgb), weight, members)
        del groups[j]
    return [tuple(round(sum(c[t] * k for c, k in g[2]) / g[1]) for t in range(3)) for g in groups]


def remove_specks(img, cells):
    """Retire les points clairs : une tache d'une couleur, de SPECK_SIZE cases au plus, plus claire
    de SPECK_RISE que toutes ses voisines, prend la couleur la plus frequente autour d'elle. Le
    generateur seme ces reflets sur une peau ; un croc, plus grand, reste. Renvoie les taches retirees."""
    cells = set(cells)
    p = img.load()
    lab = {}
    light = lambda v: lab.setdefault(v, _lab(v))[0]
    seen, removed = set(), 0
    for start in sorted(cells):
        if start in seen:
            continue
        colour = p[start]
        comp, stack = [start], [start]
        seen.add(start)
        while stack:
            x, y = stack.pop()
            for dx, dy in N8:
                n = (x + dx, y + dy)
                if n in cells and n not in seen and p[n] == colour:
                    seen.add(n)
                    comp.append(n)
                    stack.append(n)
        if len(comp) > SPECK_SIZE:
            continue
        ring = [n for n in {(x + dx, y + dy) for x, y in comp for dx, dy in N8} - set(comp) if n in cells]
        if ring and light(colour) - max(light(p[n]) for n in ring) > SPECK_RISE:
            around = [p[n] for n in ring]
            top = max(set(around), key=around.count)
            for c in comp:
                p[c] = top
            removed += 1
    return removed


def clean_isolated(img, cells, rounds=2):
    """Un pixel isole, qu'aucune voisine directe ne partage, prend la couleur la plus frequente de ses
    huit voisines de la creature, si elle en a au moins trois et qu'elle lui est proche (moins de
    ISOLATED_GAP en Lab). Un detail franc, un oeil ou un reflet, reste. Renvoie les pixels repris."""
    cells = set(cells)
    w, h = img.size
    lab = {}
    done = 0
    for _ in range(rounds):
        src = img.copy().load()
        p = img.load()
        for x, y in cells:
            c = src[x, y]
            if any(src[x + dx, y + dy] == c for dx, dy in N4 if 0 <= x + dx < w and 0 <= y + dy < h):
                continue
            near = [src[x + dx, y + dy] for dx, dy in N8 if (x + dx, y + dy) in cells]
            if not near:
                continue
            top = max(set(near), key=near.count)
            for v in (c, top):
                lab.setdefault(v, _lab(v))
            if near.count(top) >= 3 and math.dist(lab[c], lab[top]) < ISOLATED_GAP:
                p[x, y] = top
                done += 1
    return done


def accents(palette):
    """Les accents d'une palette : les couleurs a plus de KEEP_APART de toutes les autres (les yeux,
    les crocs, une gemme). Une tache ne se fond jamais dans un accent, et un accent ne se fond pas."""
    lab = [_lab(c) for c in palette]
    return {c for i, c in enumerate(palette)
            if all(math.dist(lab[i], lab[j]) > KEEP_APART for j in range(len(palette)) if j != i)}


def absorb_blobs(img, cells, palette, rounds=2):
    """Fond les petites taches dans la surface qui les entoure : une tache d'une couleur, entouree
    pour BLOB_SURROUND au moins par une seule autre, prend celle-ci. Une nuance (moins de BLOB_SUBTLE
    en Lab) se fond jusqu'a BLOB_SUBTLE_SIZE cases : un reflet qui raye la peau. Une tache contrastee,
    jusqu'a BLOB_SHARP_SIZE : un point sombre, un grain gris. Le generateur seme ces grains sur une
    peau ; a la taille du sprite, ils ne dessinent rien. Les accents restent (voir accents), sauf
    une case seule de leur couleur, comme un grain d'acier sur la peau ; et un trait sombre au bord
    de la silhouette aussi : c'est son contour.
    Renvoie les taches fondues."""
    cells = set(cells)
    keep = accents(palette)
    p = img.load()
    lab = {}
    near_lab = lambda v: lab.setdefault(v, _lab(v))
    done = 0
    for _ in range(rounds):
        seen = set()
        for start in sorted(cells):
            if start in seen:
                continue
            colour = p[start]
            comp, stack = [start], [start]
            seen.add(start)
            while stack:
                x, y = stack.pop()
                for dx, dy in N8:
                    n = (x + dx, y + dy)
                    if n in cells and n not in seen and p[n] == colour:
                        seen.add(n)
                        comp.append(n)
                        stack.append(n)
            if (colour in keep and len(comp) > 1) or len(comp) > BLOB_SUBTLE_SIZE:
                continue
            ring = [p[n] for n in {(x + dx, y + dy) for x, y in comp for dx, dy in N8} - set(comp) if n in cells]
            if not ring:
                continue
            top = max(set(ring), key=ring.count)
            if top in keep or ring.count(top) < BLOB_SURROUND * len(ring):
                continue
            outside = any((x + dx, y + dy) not in cells for x, y in comp for dx, dy in N8)
            if outside and near_lab(colour)[0] < near_lab(top)[0] - CONTOUR_DROP:
                continue  # un trait sombre au bord de la silhouette est son contour
            gap = math.dist(near_lab(colour), near_lab(top))
            if len(comp) <= (BLOB_SUBTLE_SIZE if gap < BLOB_SUBTLE else BLOB_SHARP_SIZE):
                for c in comp:
                    p[c] = top
                done += 1
    return done


def snap(im, t, gw, gh, cells, apollo=False, colours=COLOURS):
    """L'image sur la grille, en ne lisant que le coeur de chaque case, et sur sa palette.

    La palette propre se tire des cases de la creature (cells) ; chaque case prend la plus proche
    de ses couleurs, en Lab, sans trame : ses couleurs sont deja celles de l'image. Puis les pixels
    isoles proches de leurs voisines sont repris (clean_isolated), et les points clairs retires
    (remove_specks), puis les petites taches fondues dans leur entourage (absorb_blobs). Renvoie
    l'image et sa palette. colours : les couleurs apres la fusion des plus
    proches. apollo : l'ancienne mise sur Apollo, avec sa trame, sans ces reprises."""
    if apollo:
        out = to_grid(im, t, gw, gh, APOLLO, 0.25)
        tidy(out)
        return out, APOLLO
    out = to_grid(im, t, gw, gh, None, 0.25)
    op = out.load()
    palette = own_palette([op[c] for c in cells], final=colours)
    pal_lab = [_lab(c) for c in palette]
    for y in range(gh):
        for x in range(gw):
            v = _lab(op[x, y])
            op[x, y] = palette[min(range(len(palette)), key=lambda i: math.dist(v, pal_lab[i]))]
    tidy(out, palette)
    print(f"pixels isoles repris : {clean_isolated(out, cells)} ; points clairs retires : {remove_specks(out, cells)} ; "
          f"petites taches fondues : {absorb_blobs(out, cells, palette)}")
    used = {op[c] for c in cells}
    return out, [c for c in palette if c in used]


def layer(size, colour):
    im = Image.new("RGBA", size, (0, 0, 0, 0))
    p = im.load()
    for c, v in colour.items():
        p[c] = v + (255,)
    return im


def write(name, layers, out_aseprite, surfaces, palette):
    """Assemble le .aseprite sur sa palette, verifie apres aller-retour dans Aseprite. Les couleurs
    des calques qui n'y sont pas (celles du decor d'un apercu) s'ajoutent a sa suite, une couleur
    transparente (l'ombre large d'un boss) avec son alpha."""
    check_independent(layers, surfaces)
    flat = Image.new("RGBA", layers[0][1].size, (0, 0, 0, 0))
    entries = []
    for i, (n, im) in enumerate(layers):
        p = work(name, "layers", f"{i:02d}.png")
        im.save(p)
        entries.append(dict(name=n, png=p))
        flat = Image.alpha_composite(flat, im)
    ref = work(name, "detail_ref.png")
    flat.save(ref)
    colours = list(palette)
    for _, im in layers:
        colours += sorted({c[:3] if c[3] == 255 else c for c in im.get_flattened_data() if c[3]} - set(colours))
    assert len(colours) <= 255, f"{len(colours)} couleurs : un .aseprite indexe n'en tient que 255"
    build(write_manifest(name, [dict(out=out_aseprite, ref=ref, w=flat.width, h=flat.height,
                                     palette=[list(c) for c in colours], layers=entries)]))


def check_whole(figure, parts):
    """Les calques, l'un sur l'autre, doivent redonner la creature : toutes ses cases, et elles
    seules. Seule l'ombre, tout en bas, peut deborder de la silhouette : celle que pose le code."""
    assert parts and parts[0][0] == SHADOW, f"toute creature a son ombre : le premier calque doit etre « {SHADOW} »"
    seen = {}
    for _, cells in parts:
        seen.update(cells)
    assert set(seen) - set(parts[0][1]) <= figure.cells, "un calque deborde de la silhouette"
    assert figure.cells <= set(seen), "les calques ne couvrent pas toute la silhouette"
    assert all(seen[c] == figure.colour[c] for c in figure.cells), "les calques ne redonnent pas l'image"


def run(separate, add_options=None, description=None):
    """Le deroule commun a toutes les recettes : lire, mettre sur la grille, trier, controler, ecrire."""
    ap = argparse.ArgumentParser(description=description)
    ap.add_argument("prefix", help="le prefixe de creature_detour.py")
    ap.add_argument("sprite", help="le sprite a ecrire, en .aseprite")
    ap.add_argument("--sol", type=int, default=183, help="la ligne de sol : en dessous, l'ombre peinte avec la creature")
    ap.add_argument("--apercu", nargs=2, metavar=("FOND", "SORTIE"),
                    help="ecrit aussi la creature posee sur un fond de fenetre : le fond et l'apercu, en .aseprite")
    ap.add_argument("--grille-fixe", action="store_true",
                    help=f"lit la creature en cases fixes de {CELL} pixels, calees sur le cadre, sans chercher la grille "
                         f"peinte : pour une image de Z-Image, qui imite le pixel art sans le poser sur une grille")
    ap.add_argument("--couleurs", type=int, default=COLOURS,
                    help=f"les couleurs du sprite, apres la fusion des plus proches ({COLOURS} par defaut ; un accent garde toujours la sienne)")
    ap.add_argument("--apollo", action="store_true",
                    help="ramene la creature sur Apollo, comme celles livrees avant le 26/11/2026, au lieu de sa palette propre")
    if add_options:
        add_options(ap)
    a = ap.parse_args()
    silhouette = Image.open(f"{a.prefix}_silhouette.png").convert("L")
    size = gw, gh = silhouette.size
    src = Image.open(f"{a.prefix}_cadree.png").convert("RGB")
    assert src.size == (gw * CELL, gh * CELL), "la figure cadree et sa silhouette ne vont pas ensemble"
    sharp = grid_sharpness(src, gw, gh)
    if a.grille_fixe:
        t = (float(CELL), 0.0, float(CELL), 0.0)
        print(f"grille fixe de {CELL} pixels, calee sur le cadre ; la grille peinte n'est pas lue "
              f"(nettete {sharp[0]:.1f} et {sharp[1]:.1f})")
    else:
        t = lora_grid(src, gw, gh)
        if not t:
            raise SystemExit(f"la creature n'a pas de grille de {CELL} pixels lisible : nettete {sharp[0]:.1f} en largeur, "
                             f"{sharp[1]:.1f} en hauteur, pour un minimum de {MIN_SHARPNESS}. Une image d'un generateur "
                             f"qui ne peint pas de grille (Z-Image) se lit avec --grille-fixe")
        print(f"grille de la creature : cases de {t[0]:.2f} x {t[2]:.2f} px, decalage {t[1]:+.2f} {t[3]:+.2f}, "
              f"nettete {sharp[0]:.1f} et {sharp[1]:.1f} (minimum {MIN_SHARPNESS})")
    sp = silhouette.load()
    img, palette = snap(src, t, gw, gh, [(x, y) for y in range(gh) for x in range(gw) if sp[x, y]], a.apollo, a.couleurs)
    print("palette : Apollo" if a.apollo else f"palette propre : {len(palette)} couleurs")
    figure = Figure(img, src, silhouette, a.sol, palette)
    parts = [(n, cells) for n, cells in separate(figure, a) if cells]
    check_whole(figure, parts)
    print(", ".join(f"{n} {len(cells)} cases" for n, cells in parts))
    creature = [(n, layer(size, cells)) for n, cells in parts]
    name = os.path.basename(a.prefix)
    vivid = Image.new("RGBA", size, (255, 0, 255, 255))
    whole = vivid
    for _, im in creature:
        whole = Image.alpha_composite(whole, im)
    sheet([("Tous les calques", whole)] + [(n, Image.alpha_composite(vivid, im)) for n, im in creature]).save(f"{a.prefix}_calques.png")
    write(name + "_sprite", creature, a.sprite, tuple(n for n, _ in creature), palette)
    if a.apercu:
        decor = Image.new("RGBA", size, (0, 0, 0, 0))
        for _, im in read_layers(a.apercu[0], name + "_fond"):
            decor = Image.alpha_composite(decor, im)
        assert decor.size == size and decor.getchannel("A").getextrema()[0] == 255, "le fond doit couvrir tout le cadre du sprite"
        write(name + "_apercu", [(DECOR, decor)] + creature, a.apercu[1], (DECOR,), palette)
