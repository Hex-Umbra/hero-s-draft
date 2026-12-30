"""Exporte les scenes du Premier Heros que le jeu joue, tirees des films valides image pour image.

    python creature_premier_heros_scenes.py <dossier de l'ennemi> [scene ...] [--sans-controle] [--processus 6]

Ecrit sprite.png et sprite_shadow.png, la premiere image du repos et son ombre, puis scenes/ : les WebP animes, sans perte et
transparents, et scenes.json. Avec des noms de scenes, seules celles-la sont refaites ; les autres restent dans scenes.json.
Chaque image recomposee est comparee au film, et chaque WebP est relu ; un ecart de plus d'un niveau s'affiche.

scenes.json, une scene par cle ; `from`, la seule autre cle, nomme l'ennemi chez qui se prend toute scene absente. Les instants sont en millisecondes depuis le debut de la scene, jamais des numeros d'image
(l'encodeur fond en une seule deux images identiques) ; les places sont en pixels de l'arene de 1920 x 1080, depuis les pieds :

- duration, loop : la duree, et si la scene se repete ;
- hit : l'instant ou le coup de la regle tombe ; kneeling : ou entrer dans la scene si le boss est deja a genoux ;
- back, front : ce qui se dessine derriere les invoques et le heros, puis devant eux. Une couche est une suite de morceaux :
  image, start, at (son coin haut gauche), size, durations (celles des images du fichier). Hors d'un morceau, la couche est vide ;
- shake : [instant, dx, dy, duree], le decalage de tout l'ecran ; dim : [instant, opacite sur 255], le voile sombre sur le decor ;
- ink : [instant, duree, nom, tous], le decor en deux tons ; `tous`, le heros et les invoques aussi ;
- calm : la meme scene sans ses eclats de lumiere, la ou elle change : start, end, et ses propres back et front.
"""
import argparse
import json
import multiprocessing
import os
import shutil

from PIL import Image

import creature_arc as arc
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_couches as co
import creature_premier_heros_etourdi as et
import creature_premier_heros_fils as fl
import creature_premier_heros_fin as fi
import creature_premier_heros_frappe as fr
import creature_premier_heros_montee as mo
import creature_premier_heros_repos as re_
import creature_premier_heros_reveil as rv
import creature_premier_heros_sort as so
import creature_premier_heros_transformation as tf
import decor_controle as dc
from aseprite_io import read_layers, work
from creature_grille import BORD, MARGE

GRAND = 1_000_000                                    # au-dela de cette surface, une image va dans un morceau a part
PIEDS = arc.feet(2)[0], arc.feet(2)[1] + 1           # la ligne de sol du jeu : la rangee sous le dernier pixel des pieds
# un film rejoue au pas de fi.PAS : le dernier fil a fini de palir a 4 720 ms, la respiration tourne ensuite seule
FIN_BOUCLE, SOUFFLE = 4740, 37


def scene(vue, plans, durees, invoques=True, calmes=None, **champs):
    """`calmes` : les plans de la version calme, ou True si ce sont les memes, sans leurs eclats."""
    return dict(vue=vue, plans=plans, durees=durees, invoques=invoques, calmes=plans if calmes is True else calmes, champs=champs)


def plat(chemin):
    return dc.flat(chemin, "scenes_" + os.path.splitext(os.path.basename(chemin))[0])


def debout():
    """L'ombre et le corps du sprite debout."""
    return tuple(im for _, im in read_layers(ai.SPRITE, "scenes_debout"))


def vue_repos(plan):
    parts, k = plan
    return ai.arene(re_.corps_anime(parts, k / re_.IMAGES), ai.ailes("manteau", k / re_.IMAGES))[0].convert("RGB")


def repos():
    parts = re_.couches(plat(ai.SPRITE))
    return scene(vue_repos, [(parts, k) for k in range(re_.IMAGES)], [re_.DUREE] * re_.IMAGES, loop=True)


def attaque():
    dossier = work("scenes_montee")
    os.makedirs(dossier, exist_ok=True)
    mo.tout(dossier)
    sprites = {}
    for n in at.POSES:
        ombre, corps = (im for _, im in read_layers(at.BASE + n + ".aseprite", "scenes_" + n))
        sprites[n] = Image.alpha_composite(ombre, corps), at.BASE + n + "_masque.png"
    for i in range(len(mo.IMAGES)):
        nom = os.path.join(dossier, f"montee_{i}")
        with Image.open(nom + ".png") as im:
            sprites[i] = im.convert("RGBA"), nom + "_masque.png"
    film = [(*p, {}) if len(p) == 3 else p for p in at.FILM[1:]]
    calme = [(*p[:3], {**p[3], "lueur": 1.7}) if p[3].get("lueur") == 1.2 and p[0] == "preparation" else p for p in film]     # l'etoile ne scintille plus
    calme = [calme[k - 1] if p[3].get("geante") else p for k, p in enumerate(calme)]     # et ne devient pas geante
    impact = next(k for k, p in enumerate(film) if p[3].get("flash"))
    return scene(at.vue, [(*p, *sprites[p[0]]) for p in film], [p[2] for p in film], calmes=[(*p, *sprites[p[0]]) for p in calme],
                 hit=sum(p[2] for p in film[:impact]))


def sort():
    corps, film = plat(ai.SPRITE), list(enumerate(so.FILM))[1:]
    impact = next(k for k, (_, p) in enumerate(film) if len(p) > 3 and p[3].get("explosion") == 0)
    return scene(so.vue, [(i, p, corps) for i, p in film], [p[2] for _, p in film], calmes=True, hit=sum(p[2] for _, p in film[:impact]))


def etourdi(tranche, **champs):
    d, g = plat(ai.SPRITE), plat(et.GENOU)
    film = list(enumerate(et.FILM))[tranche]
    return scene(et.vue, [(i, p, d, g) for i, p in film], [p[3] for _, p in film], **champs)


def cocon(pose, images, calmes=None, **champs):
    s = plat(et.GENOU if pose == "genou" else ai.SPRITE)
    return scene(bo.vue, [(pose, i, e, s) for i, e in enumerate(images)], [e["ms"] for e in images], calmes=calmes, **champs)


def reveil():
    genou, corps, film = plat(et.GENOU), debout(), list(enumerate(rv.FILM))[6:-1]
    return scene(rv.vue, [(i, p, corps, genou) for i, p in film], [p[4] for _, p in film], invoques=False, calmes=True)


def reveil_cocon():
    hauteurs, film = (plat(et.GENOU).height, debout()[1].height), list(enumerate(rv.COCON))[8:-12]
    return scene(rv.vue_cocon, [(i, p, hauteurs) for i, p in film], [p[5] for _, p in film])


def saisie(sprite, attaches=fl.ASSIS, axe=fl.AXE):
    s, temps = plat(sprite), range(0, fl.FIN, fl.PAS)
    return scene(fl.vue, [(t, s, attaches, axe) for t in temps], [fl.PAS] * len(temps), invoques=False, calmes=True)


def transformation(art, film, moment):
    """Le film en deux moments : `transform` jusqu'a la fin de l'eclair d'impact, `divine` ensuite."""
    corps, premier = debout(), next((k for k, p in enumerate(film) if p[0] == "apres"), len(film))
    plans = [(k, p, art, corps, k - premier) for k, p in enumerate(film)]
    calmes = [plans[k - 1] if p[0] == "impact" else plans[k] for k, p in enumerate(film)]
    part = slice(premier) if moment == "transform" else slice(premier, None)
    return scene(tf.vue, plans[part], [p[2] for p in film[part]], invoques=False, calmes=calmes[part])


def fin(debut, terme, **champs):
    (ombre, corps), (ombre_g, genou), temps = debout(), (im for _, im in read_layers(et.GENOU, "scenes_genou")), range(debut, terme, fi.PAS)
    return scene(fi.vue, [(t, (ombre, corps), genou, ombre_g) for t in temps], [fi.PAS] * len(temps), invoques=False, calmes=debut < FIN_BOUCLE or None, **champs)


# bo.film() : 0 le repos, 1-8 la fermeture, 9-32 la boucle, 33-34 le coup du heros, 35-40 le choc, 41-64 la boucle, 65-69 l'ouverture
SCENES = dict(
    idle=repos, attack=attaque, spell=sort,
    stun_fall=lambda: etourdi(slice(1, -24)), stun_loop=lambda: etourdi(slice(-24, -12), loop=True),
    **{f"shield_{nom}_{moment}": (lambda pose=pose, a=a, b=b, c=c: cocon(pose, bo.film()[a:b], **c)) for pose, nom in (("genou", "kneeling"), ("debout", "standing"))
       for moment, a, b, c in (("close", 1, 9, {}), ("loop", 9, 33, dict(loop=True)), ("hit", 35, 41, dict(calmes=True)), ("open", 65, 70, {}))},
    shield_before_attack=lambda: cocon("debout", bo.AVANT), shield_after_attack=lambda: cocon("debout", bo.APRES),
    wake=reveil, shield_wake=reveil_cocon, seize=lambda: saisie(os.path.join(fr.DOSSIER, "premier_heros_assis.aseprite")),
    transform=lambda: transformation(tf.preparer(), tf.FILM[:-1], "transform"), divine=lambda: transformation(tf.preparer(), tf.FILM[:-1], "divine"),
    end_fall=lambda: fin(420, FIN_BOUCLE, kneeling=300), end_loop=lambda: fin(FIN_BOUCLE, FIN_BOUCLE + SOUFFLE * fi.PAS, loop=True),
    end_dust=lambda: fin(-(-fi.PART // fi.PAS) * fi.PAS, fi.FIN))


def rendre(tache):
    """Une image : ses couches, ses notes, ses couches calmes si elles different, et son ecart au film."""
    vue, plan, calme, invoques, controle = tache
    back, front, notes = co.capturer(vue, plan)
    e = co.ecart(co.filmer(vue, plan), co.recomposer(back, front, notes, invoques)) if controle else (0, 0)
    c = co.capturer(vue, calme, True)[:2] if calme else None
    if c and c[0].tobytes() == back.tobytes() and c[1].tobytes() == front.tobytes():
        c = None
    return (back, front), notes, c, e


def ecrire(chemin, images, durees):
    """Toujours sans fin (loop=0) : sinon le repli web de Flutter donne -1 ms a la derniere image. C'est `loop` de scenes.json
    qui dit si la scene se repete. Rend les durees des images du fichier, relu et compare."""
    images[0].save(chemin, save_all=True, append_images=images[1:], duration=durees, loop=0, lossless=True, method=4, quality=80,
                   minimize_size=False, background=(0, 0, 0, 0))
    voir = lambda im: Image.composite(im, Image.new("RGBA", im.size), im.getchannel("A").point(lambda v: 255 if v else 0)).tobytes()
    with Image.open(chemin) as f:
        if f.n_frames == 1:                          # un fichier d'une seule image n'a pas de duree
            assert all(voir(im) == voir(f.convert("RGBA")) for im in images), chemin
            return [sum(durees)]
        lues, k, t = [], 0, 0
        for n in range(f.n_frames):
            f.seek(n)
            f.load()
            lue, fin_ = voir(f.convert("RGBA")), t + int(f.info["duration"])
            lues.append(fin_ - t)
            while t < fin_:
                assert voir(images[k]) == lue, (chemin, k)
                t, k = t + durees[k], k + 1
            assert t == fin_, (chemin, k)
        assert k == len(images), chemin
    return lues


def couche(dossier, base, images, durees, t=0):
    """Une couche en morceaux : quelques images plein ecran feraient sinon decoder toutes les autres a 1920 x 1080. Un trou au
    milieu d'un morceau y reste, transparent."""
    boites = [im.getbbox() for im in images]
    genres = [0 if q is None else 2 if (q[2] - q[0]) * (q[3] - q[1]) > GRAND else 1 for q in boites]
    suites, debuts = [], []
    for k, g in enumerate(genres):
        debuts.append(t)
        t += durees[k]
        suivant = g or next((v for v in genres[k:] if v), 0)
        if suites and suites[-1][0] == suivant and suites[-1][1][-1] == k - 1:
            suites[-1][1].append(k)
        elif g:
            suites.append((g, [k]))
    morceaux = []
    for n, (_, ks) in enumerate(suites):
        b = [boites[k] for k in ks if boites[k]]
        b = min(q[0] for q in b), min(q[1] for q in b), max(q[2] for q in b), max(q[3] for q in b)
        nom = f"{base}{f'_{n + 1}' if len(suites) > 1 else ''}.webp"
        lues = ecrire(os.path.join(dossier, nom), [images[k].crop(b) for k in ks], [durees[k] for k in ks])
        morceaux.append(dict(image=nom, start=debuts[ks[0]], at=[b[0] - PIEDS[0], b[1] - PIEDS[1]], size=[b[2] - b[0], b[3] - b[1]], durations=lues))
    return morceaux


def couches(dossier, base, images, durees, t=0):
    """Les couches qui ne sont pas vides."""
    f = {n: couche(dossier, f"{base}_{n}", [im[j] for im in images], durees, t) for j, n in enumerate(("back", "front"))}
    return {n: v for n, v in f.items() if v}


def reperes(notes, durees):
    r, t, voile = dict(shake=[], dim=[], ink=[]), 0, 0
    for n, d in zip(notes, durees):
        if "shake" in n:
            r["shake"].append([t, *n["shake"], d])
        if n.get("dim", 0) != voile:
            voile = n.get("dim", 0)
            r["dim"].append([t, voile])
        if "ink" in n:
            r["ink"].append([t, d, *n["ink"]])
        t += d
    return {k: v for k, v in r.items() if v}


def calmes(dossier, nom, rendus, durees):
    """Les plages ou la version calme differe, a deux images pres."""
    plages = []
    for k in (k for k, r in enumerate(rendus) if r[2]):
        if plages and k - plages[-1][1] <= 3:
            plages[-1][1] = k
        else:
            plages.append([k, k])
    sortie = []
    for n, (a, b) in enumerate(plages):
        debut, base = sum(durees[:a]), f"{nom}_calm{f'_{n + 1}' if len(plages) > 1 else ''}"
        images = [r[2] or r[0] for r in rendus[a:b + 1]]
        sortie.append(dict(start=debut, end=debut + sum(durees[a:b + 1]), **couches(dossier, base, images, durees[a:b + 1], debut)))
    return sortie


def fiches(dossier):
    """sprite.png et sprite_shadow.png : la premiere image du repos, ses pixels pleins d'un cote, l'ombre entiere de l'autre."""
    s = repos()
    back = co.capturer(s["vue"], s["plans"][0])[0]
    corps = co.vide()
    corps.paste(back, (0, 0), back.getchannel("A").point(lambda v: 255 if v == 255 else 0))
    ombre, (l, h) = co.vide(), s["plans"][0][0][0].size
    ombre.alpha_composite(s["plans"][0][0][0], (PIEDS[0] - l // 2, PIEDS[1] + MARGE - h))
    x0, y0, x1, _ = corps.getbbox()
    demi = max(PIEDS[0] - x0, x1 - PIEDS[0]) + BORD
    cadre = PIEDS[0] - demi, y0 - BORD, PIEDS[0] + demi, PIEDS[1] + MARGE
    for nom, im in (("sprite", corps), ("sprite_shadow", ombre)):
        im.crop(cadre).save(os.path.join(dossier, nom + ".png"), optimize=True)
    assert Image.alpha_composite(ombre, corps).tobytes() == back.tobytes(), "le sprite et son ombre ne refont pas la premiere image du repos"
    print(f"sprite.png et sprite_shadow.png : {2 * demi} x {cadre[3] - cadre[1]}", flush=True)


def exporter(dossier, table, noms=(), controle=True, processus=6, entete=None):
    """Ecrit <dossier>/scenes : les scenes `noms` de la `table`, ou toutes. `entete` : les cles de scenes.json qui ne sont pas des scenes."""
    dossier = os.path.join(dossier, "scenes")
    fichier = os.path.join(dossier, "scenes.json")
    if not noms:
        shutil.rmtree(dossier, ignore_errors=True)
    os.makedirs(dossier, exist_ok=True)
    donnee = {}
    if noms and os.path.isfile(fichier):
        with open(fichier, encoding="utf-8") as f:
            donnee = json.load(f)
    donnee.update(entete or {})
    ordre = [*(entete or {}), *table]
    with multiprocessing.Pool(processus) as salle:
        for nom in noms or table:
            s = table[nom]()
            doux = s["calmes"] or [None] * len(s["plans"])
            r = salle.map(rendre, [(s["vue"], p, c, s["invoques"], controle) for p, c in zip(s["plans"], doux)], chunksize=1)
            for f in os.listdir(dossier):            # les morceaux d'un export precedent
                if f.startswith((nom + "_back", nom + "_front", nom + "_calm")):
                    os.remove(os.path.join(dossier, f))
            durees = s["durees"]
            fiche = dict(duration=sum(durees), **s["champs"], **couches(dossier, nom, [x[0] for x in r], durees), **reperes([x[1] for x in r], durees))
            if calme := calmes(dossier, nom, r, durees):
                fiche["calm"] = calme
            donnee[nom] = fiche
            with open(fichier, "w", encoding="utf-8", newline="\n") as f:      # une scene par ligne
                lignes = (f"  {json.dumps(n)}: {json.dumps(donnee[n], separators=(',', ':'))}" for n in ordre if n in donnee)
                f.write("{\n" + ",\n".join(lignes) + "\n}\n")
            poids = sum(os.path.getsize(os.path.join(dossier, f)) for f in os.listdir(dossier) if f.startswith((nom + "_back", nom + "_front", nom + "_calm")))
            print(f"{nom} : {len(r)} images, {sum(durees)} ms, {poids} octets", flush=True)
            for k, x in enumerate(r):
                if x[3][0] > 1:
                    print(f"  image {k} {x[1]} : ecart {x[3][0]}, {x[3][1]} pixels")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("scenes", nargs="*", metavar="scene", help=", ".join(SCENES))
    ap.add_argument("--sans-controle", action="store_true", help="ne pas comparer aux films")
    ap.add_argument("--processus", type=int, default=6)
    a = ap.parse_args()
    if inconnues := set(a.scenes) - set(SCENES):
        ap.error("scene inconnue : " + ", ".join(sorted(inconnues)))
    os.makedirs(a.dossier, exist_ok=True)
    fiches(a.dossier)
    exporter(a.dossier, SCENES, a.scenes, not a.sans_controle, a.processus)


if __name__ == "__main__":
    main()
