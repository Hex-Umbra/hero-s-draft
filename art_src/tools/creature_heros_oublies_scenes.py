"""Les scenes propres aux trois heritiers du Vide : les fils les saisissent, puis les transforment (M130, M173, M174).

    python creature_heros_oublies_scenes.py <classe> <dossier de l'ennemi> [seize] [transform] [--sans-controle] [--processus 6]
    python creature_heros_oublies_scenes.py <classe> <dossier> --planches [--processus 6]

<classe> : paladin, mage ou berserker. Le film est celui du Premier Heros, aux memes instants, joue par les memes scripts : la
saisie de creature_premier_heros_fils.py, puis la transformation de creature_premier_heros_transformation.py jusqu'a la fin de
l'eclair d'impact. L'export est celui de creature_premier_heros_scenes.py, dont scenes.json garde le format ; sa cle « from »
dit que toutes les autres scenes se prennent chez le Premier Heros.

Ce qui change : ses deux sprites, a genoux puis cambre des l'arrachement ; sa tete, qui ne se leve pas ; ses fissures, tracees
ici depuis le coeur puisque ses sprites n'en ont pas ; les objets qu'il lache, et qui restent au sol jusqu'a l'impact.
--planches ecrit, a la place des scenes, de quoi juger les attaches et les moments cles.
"""
import argparse
import math
import multiprocessing
import os
import types

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_premier_heros_attaque as at
import creature_premier_heros_couches as co
import creature_premier_heros_fils as fl
import creature_premier_heros_scenes as sc
import creature_premier_heros_souleve as so
import creature_premier_heros_souleve_figure as sf
import creature_premier_heros_transformation as tf
from aseprite_io import read_layers
from creature_grille import MARGE

SPRITES = os.path.join(arc.ART, "sprites", "heros")
# dans chaque sprite : l'axe du corps, et ou chaque fil se branche, dans l'ordre de at.COULEURS (epaule, jambe, tete, epaule,
# jambe) ; le coeur, d'ou partent les fissures ; les yeux qui blanchissent a genoux, un point par rang : deux
# rangs, pour qu'il en reste un a 1280 x 720, ou l'image se reduit sans lissage.
# Les objets laches : la place du milieu de leur bas depuis les pieds, celle d'ou ils tombent, et leur angle quand il les tenait.
CLASSES = dict(
    paladin=dict(base="paladin/oublie/paladin_oublie", axes=dict(assis=120, cambre=147), coeur=(147, 90), yeux=(),
                 attaches=dict(assis=((80, 52), (85, 185), (121, 16), (163, 52), (158, 185)), cambre=((105, 64), (130, 250), (147, 16), (190, 64), (172, 245))),
                 objets=dict(epee=((10, 45), (0, -60), -80))),
    mage=dict(base="mage/oublie/mage_oubliee", axes=dict(assis=112, cambre=155), coeur=(155, 80), yeux=(),
              attaches=dict(assis=((92, 133), (95, 225), (112, 62), (142, 115), (126, 250)), cambre=((120, 55), (146, 222), (155, 14), (192, 55), (164, 245))),
              objets=dict(chapeau=((127, 11), (0, -200), 0), baton=((-50, 50), (-63, -120), 100))),
    berserker=dict(base="berserker/oublie/berserker_oublie", axes=dict(assis=100, cambre=152), coeur=(152, 95), yeux=((88, 62), (88, 63), (106, 62), (106, 63)),
                   attaches=dict(assis=((55, 65), (25, 200), (97, 30), (140, 65), (145, 190)), cambre=((100, 66), (130, 240), (152, 22), (200, 66), (178, 235))),
                   objets={}))
CHUTE, REBOND, SAUT = 260, 120, 4                    # en ms, en ms, en pixels
ARRACHE = sum(p[2] for p in tf.FILM if p[0] == "assis")


def fichier(classe, quoi):
    return os.path.join(SPRITES, CLASSES[classe]["base"] + "_" + quoi + ".aseprite")


def fissures(corps, coeur):
    """Les fissures du Premier Heros cambre, a l'echelle des sprites, ouvertes depuis `coeur` et coupees au bord du corps."""
    grand = Image.new("RGBA", tuple(math.ceil(v / so.ECHELLE) for v in corps.size), (0, 0, 0, 0))
    c = tuple(v / so.ECHELLE for v in coeur)

    def place(q):
        return q[0] - sf.COEUR[0] + c[0] - so.OX, q[1] - sf.COEUR[1] + c[1] - so.OY
    so.fendre(types.SimpleNamespace(d=ImageDraw.Draw(grand)), place(sf.COEUR), [(ton, [place(q) for q in t]) for ton, t in sf.FISSURES])
    petit = sf.reduire(grand, 12)[0].crop((0, 0, *corps.size))
    petit.putalpha(ImageChops.darker(petit.getchannel("A"), corps.getchannel("A")))
    return petit


def preparer(classe):
    """Ce que tf.vue attend, avec les sprites de l'heritier."""
    c = CLASSES[classe]
    ombre, corps = (im for _, im in read_layers(fichier(classe, "genou"), "oublie_genou_" + classe))
    cambre = read_layers(fichier(classe, "cambre"), "oublie_cambre_" + classe)[-1][1]
    objets = dict(ombre=ombre)
    for nom, (_, _, angle) in c["objets"].items():
        dessous, seul = (im for _, im in read_layers(fichier(classe, nom), "oublie_" + nom))
        objets[nom] = Image.alpha_composite(dessous, seul)
        for t in temps_de_chute():                   # en l'air, il n'a pas d'ombre
            objets[nom, t] = seul.rotate(angle * (1 - t / CHUTE), Image.NEAREST, expand=True)
    return dict(entier=Image.alpha_composite(ombre, corps), assis=corps, cambre=[("Créature", cambre), ("Fissures", fissures(cambre, c["coeur"]))],
                yeux=c["yeux"], axes=c["axes"], attaches=c["attaches"], coeur=c["coeur"], objets=objets)


def instants():
    """Le film du Premier Heros jusqu'a l'impact, et l'instant de chaque image depuis l'arrachement."""
    t = -ARRACHE
    for p in tf.FILM:
        if p[0] == "apres":
            return
        yield t, p
        t += p[2]


def temps_de_chute():
    return [t for t, _ in instants() if 0 <= t < CHUTE]


def au_sol(classe, art, t):
    """Les objets laches, `t` ms apres l'arrachement : (image, x, y) depuis les pieds."""
    pieces = []
    for nom, ((x, y), (x0, y0), _) in CLASSES[classe]["objets"].items():
        pose = art["objets"][nom]
        cx, cy = x, y - (pose.height - MARGE) / 2
        if t < CHUTE:
            u = t / CHUTE
            im, cx, cy = (nom, t), x0 + (x - x0) * u, y0 + (cy - y0) * u * u
        else:
            u = min(1, (t - CHUTE) / REBOND)
            im, cy = nom, cy - SAUT * 4 * u * (1 - u)
        w, h = art["objets"][im].size
        # le milieu de l'objet, sans la marge de son ombre
        pieces.append((im, round(cx - w / 2), round(cy - (h if t < CHUTE else h - MARGE) / 2)))
    return pieces


def film(classe, art):
    """Celui de tf.FILM, sans son siege ni sa tete qui se leve, cambre des l'arrachement."""
    sorti = []
    for t, (pose, haut, ms, e) in instants():
        e = {k: v for k, v in e.items() if k not in ("tete", "eboule")}
        if pose == "assis" and haut:
            e["sol"] = [("ombre", -CLASSES[classe]["axes"]["assis"], 13 - art["entier"].height)]
        elif pose == "souleve":
            pose, e["fissures"] = "cambre", 0
        if pose == "cambre":
            e["sol"] = au_sol(classe, art, t)
        sorti.append((pose, haut, ms, e))
    return sorti


def scenes(classe):
    def transformation():
        art = preparer(classe)
        s = sc.transformation(art, film(classe, art), "transform")
        k, (pose, haut, ms, e), *reste = s["calmes"][-1]      # sans eclair pour les cacher, les objets restent jusqu'a la fin
        s["calmes"][-1] = k, (pose, haut, ms, dict(e, sol=au_sol(classe, art, CHUTE + REBOND))), *reste
        return s
    c = CLASSES[classe]
    return dict(seize=lambda: sc.saisie(fichier(classe, "genou"), c["attaches"]["assis"], c["axes"]["assis"]), transform=transformation)


def planches(classe, dossier, processus):
    """<classe>_attaches.png : les deux poses agrandies trois fois, les fissures seules, puis le tour de chaque attache ; <classe>_film.png : les moments cles."""
    c, art, table = CLASSES[classe], preparer(classe), scenes(classe)
    saisie, transfo = table["seize"](), table["transform"]()
    suite = list(instants())
    rang = {("decharge", r): next(k for k, (_, p) in enumerate(suite) if p[3].get("touche") == (r, 0)) for r in range(5)}
    debut = next(k for k, (t, _) in enumerate(suite) if t == 0)
    impact = next(k for k, (_, p) in enumerate(suite) if p[0] == "impact")
    cles = [("saisie, 1 700 ms", saisie, 1700 // fl.PAS), ("1er fil, 2 700", saisie, 2700 // fl.PAS), ("3e fil, 3 960", saisie, 3960 // fl.PAS),
            ("5e fil, 5 220", saisie, 5220 // fl.PAS), ("tous branches", saisie, 6000 // fl.PAS), ("les yeux, 1 000", transfo, 14),
            *((f"arrache + {suite[debut + k][0]}", transfo, debut + k) for k in (-1, 0, 1, 2, 3, 4, 5, 6, 12)),
            *((f"decharge {r + 1}", transfo, rang["decharge", r]) for r in range(5)),
            ("tout converge", transfo, impact - 2), ("impact", transfo, impact), ("eclair", transfo, impact + 1)]
    fissure = rang["decharge", 4] + 2                # les cinq fissures ouvertes, l'eclat eteint
    with multiprocessing.Pool(processus) as salle:
        vues = salle.starmap(co.filmer, [(s["vue"], s["plans"][k]) for _, s, k in cles] + [(saisie["vue"], saisie["plans"][5880 // fl.PAS]), (transfo["vue"], transfo["plans"][fissure])], chunksize=1)
    fx, fy = arc.feet(2)
    haut = suite[fissure][1][1]
    boites = (fx - 170, fy - 320, fx + 230, fy + 70), (fx - 210, fy - haut - 345, fx + 230, fy + 70)
    poses = [v.crop(b).resize(((b[2] - b[0]) * 3, (b[3] - b[1]) * 3), Image.NEAREST) for v, b in zip(vues[-2:], boites)]
    nu = Image.new("RGBA", art["cambre"][0][1].size, (150, 152, 160, 255))      # les fissures sans l'etoile du coeur qui les couvre
    for _, im in art["cambre"]:
        nu.alpha_composite(im)
    x, y = c["coeur"]
    poses.append(nu.crop((x - 65, y - 80, x + 65, y + 70)).resize((780, 900), Image.NEAREST).convert("RGB"))
    if c["yeux"]:                                    # et ses yeux qui blanchissent a genoux
        x, y = c["axes"]["assis"], c["yeux"][0][1]
        x, y = fx - x + sum(p[0] for p in c["yeux"]) // 2, fy + 13 - art["entier"].height + y
        poses[-1].paste(vues[5].crop((x - 24, y - 20, x + 24, y + 20)).resize((288, 240), Image.NEAREST), (0, 660))
    loupes = []
    for pose, v, h, marge in (("assis", vues[-2], 0, 13), ("cambre", vues[-1], haut, MARGE)):
        im = art["entier"] if pose == "assis" else art["cambre"][0][1]
        assert all(im.getpixel(a)[3] == 255 for a in c["attaches"][pose]), (classe, pose, "une attache hors du corps")
        for ton, (x, y) in zip(at.COULEURS, c["attaches"][pose]):
            px, py = fx - c["axes"][pose] + x, fy - h - (im.height - marge) + y
            z = v.crop((px - 38, py - 38, px + 38, py + 38)).resize((304, 304), Image.NEAREST)
            d = ImageDraw.Draw(z)
            d.rectangle([0, 0, 303, 303], outline=ton, width=4)
            for m in ((142, 152, 148, 152), (156, 152, 162, 152), (152, 142, 152, 148), (152, 156, 152, 162)):
                d.line(m, fill=(255, 255, 0), width=2)
            loupes.append(z)
    o = Image.new("RGB", (max(sum(p.width for p in poses) + 10, 3080), max(p.height for p in poses) + 320), (40, 42, 50))
    x = 0
    for p in poses:
        o.paste(p, (x, max(q.height for q in poses) - p.height))
        x += p.width + 10
    for k, z in enumerate(loupes):
        o.paste(z, (k * 308, o.height - 306))
    o.save(os.path.join(dossier, classe + "_attaches.png"))
    b, n = (fx - 250, 0, fx + 390, fy + 90), 6
    l, h = b[2] - b[0], b[3] - b[1] + 24
    o = Image.new("RGB", (l * n, h * math.ceil(len(cles) / n)), (20, 21, 28))
    for k, ((nom, *_), v) in enumerate(zip(cles, vues)):
        o.paste(v.crop(b), (k % n * l, k // n * h + 24))
        ImageDraw.Draw(o).text((k % n * l + 6, k // n * h + 5), nom, fill=(255, 255, 255), font_size=16)
    o.save(os.path.join(dossier, classe + "_film.png"))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("classe", choices=CLASSES)
    ap.add_argument("dossier")
    ap.add_argument("scenes", nargs="*", metavar="scene", help="seize, transform")
    ap.add_argument("--planches", action="store_true", help="les planches a relire, sans exporter")
    ap.add_argument("--sans-controle", action="store_true", help="ne pas comparer aux films")
    ap.add_argument("--processus", type=int, default=6)
    a = ap.parse_args()
    os.makedirs(a.dossier, exist_ok=True)
    if a.planches:
        return planches(a.classe, a.dossier, a.processus)
    table = scenes(a.classe)
    if inconnues := set(a.scenes) - set(table):
        ap.error("scene inconnue : " + ", ".join(sorted(inconnues)))
    sc.exporter(a.dossier, table, a.scenes, not a.sans_controle, a.processus, {"from": "premier_heros"})


if __name__ == "__main__":
    main()
