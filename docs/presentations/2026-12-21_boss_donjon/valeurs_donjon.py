"""Les valeurs de depart des trois boss du Donjon (M5), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_donjon.py

Le heros et la courbe du boss sont ceux de valeurs_fossoyeur.py (M29 : m = (niveau + acte) / 2, PV x m^1,5, coups x
racine(m)). A l'acte 3, m = 2,5. Le heros frappe en COUPS coups par tour ; "fond" attaque a 85 %, "bloc" se protege a
moitie quand le coup annonce depasse 20 % de ses PV max. Les cibles d'un boss : 5 a 8 tours, usure et pic de 25 a 50 %.
Chaque ligne : tours, usure (PV perdus / PV max), pic (plus gros tour ennemi, Feu compris, avant l'Armure / PV max), et
une colonne propre au boss : la Puissance de la Bete, l'or perdu au Pillard en comptant le sac rendu a sa mort, les
points de Feu poses par tour par le Gardien.

Ce qui suit le cadrage du 21/12 (M56 a M62) :
- Bete en cage, un loup-garou en quatre phases (M62) : cycle [Barreaux, Charge, Charge] ; cage fermee pendant le tour
  du joueur ou Barreaux est annonce, Puissance a chaque Barreaux ; sous 75 %, la Charge prend PLUS75 ; sous 50 %, plus
  de cage, Charge en deux coups ; sous 25 %, en trois.
- Pillard : chaque coup vole OR_VOL, +0,5 degat par piece du sac ; au passage sous 50 %, le sac remplace l'intention
  annoncee (1 degat par piece, plus son coup), la moitie revient au heros ; puis il vole le double, frappe a la base et
  relance le sac tous les trois tours. OR : l'or du heros en entrant.
- Gardien du gouffre : riposte de 1, 2, 3 puis 4 Feu par coup qui le touche, seuils a 75, 50 et 25 % ; cycle
  [Griffe, Fouet + Feu (crans ouverts, 1 au moins)]. Le Feu du heros se resout a la fin du tour ennemi, sur l'Armure
  qui lui reste (le Feu : 4 par point par tranche de 3, 2 par point au-dela).
"""
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-19_fossoyeur_combat"))
from valeurs_fossoyeur import Heros, rnd  # noqa: E402

TIRAGES = 3000
BETE = dict(pv=50, charge=4, puissance=3, plus75=2)     # M62 ; la Charge 6 de M61 sans phase a 75 %
PILLARD = dict(pv=55, coup=6, vol=10, sac=6)
GARDIEN = dict(pv=50, griffe=4, fouet=3, riposte=(1, 2, 3, 4))   # M59 ; (2, 3, 4, 5) ecartees : mortelles des deux coups par tour


def feu(points):
    return points // 3 * 12 + points % 3 * 2


def tour_heros(h, jeu, vient, R, coups):
    part = 0.5 if jeu == "bloc" and vient > 0.2 * h.max else 0.85
    total = h.dmg * part / 0.85 * R.uniform(0.75, 1.25)
    return [total / coups] * coups, h.arm * (1 - part)


def bete(h, jeu, coups, R, v=BETE, limite=40):
    plein = pv = h.p(v["pv"])
    pas, puiss, perdu, pic, cage = 0, 0, 0, 0, True
    for tour in range(1, limite):
        rage = pv < plein / 2
        fermee = cage and not rage and pas % 3 == 0
        charge = h.c(v["charge"] + (v["plus75"] if pv < plein * .75 else 0)) + puiss
        vient = 0 if fermee else charge * (3 if pv < plein / 4 else 2 if rage else 1)
        frappes, arm = tour_heros(h, jeu, vient, R, coups)
        if not fermee:
            pv -= sum(frappes)
        if pv <= 0:
            return tour, 100 * perdu / h.max, 100 * pic / h.max, puiss
        if fermee:
            puiss += v["puissance"]
        else:
            pic, perdu = max(pic, vient), perdu + max(0, vient - arm)
        pas += 1
    return limite, 100 * perdu / h.max, 100 * pic / h.max, puiss


def pillard(h, jeu, or_, R, v=PILLARD, limite=40):
    plein = pv = h.p(v["pv"])
    depart = or_
    sac, perdu, pic, phase2, compte, rendu = 0, 0, 0, False, 0, 0
    lancer = False
    for tour in range(1, limite):
        if lancer:
            vient = h.c(v["sac"]) + sac
        else:
            vient = h.c(v["coup"]) + (0 if phase2 else rnd(0.5 * sac))
        frappes, arm = tour_heros(h, jeu, vient, R, 3)
        for f in frappes:
            pv -= f
            if pv <= 0:
                return tour, 100 * perdu / h.max, 100 * pic / h.max, depart - or_ - sac
            if not phase2 and pv < plein / 2:
                phase2, lancer = True, True               # le sac remplace l'intention annoncee
                vient = h.c(v["sac"]) + sac
        pic, perdu = max(pic, vient), perdu + max(0, vient - arm)
        if lancer:
            rendu += (sac + 1) // 2
            or_ += (sac + 1) // 2
            sac, lancer, compte = 0, False, 0
        else:
            pris = min(or_, v["vol"] * (2 if phase2 else 1))
            or_, sac = or_ - pris, sac + pris
            if phase2:
                compte += 1
                lancer = compte == 2                      # relance trois tours apres le precedent
    return limite, 100 * perdu / h.max, 100 * pic / h.max, depart - or_ - sac


def gardien(h, jeu, coups, R, v=GARDIEN, limite=40):
    plein = pv = h.p(v["pv"])
    pas, perdu, pic, points_total = 0, 0, 0, 0
    for tour in range(1, limite):
        crans = sum(pv < plein * s for s in (.75, .5, .25))
        fouet = pas % 2 == 1
        vient = h.c(v["fouet"] if fouet else v["griffe"])
        braise = 0
        frappes, arm = tour_heros(h, jeu, vient + 12, R, coups)
        for f in frappes:
            pv -= f
            if pv <= 0:
                return tour, 100 * perdu / h.max, 100 * pic / h.max, points_total / tour
            braise += v["riposte"][crans]
            crans = sum(pv < plein * s for s in (.75, .5, .25))
        if fouet:
            braise += max(1, crans)
        points_total += braise
        reste = max(0, arm - vient)
        tout = vient + feu(braise)
        pic, perdu = max(pic, tout), perdu + max(0, vient - arm) + max(0, feu(braise) - reste)
        pas += 1
    return limite, 100 * perdu / h.max, 100 * pic / h.max, points_total / limite


def table(nom, combat, cas, actes=(3, 8)):
    for acte in actes:
        for force, mot in ((0.75, "faible"), (1, "moyen"), (1.35, "fort")):
            h, R = Heros(acte, force), random.Random(1)
            lignes = []
            for x in cas:
                for jeu in ("fond", "bloc"):
                    r = [combat(h, jeu, x, R) for _ in range(TIRAGES)]
                    m = [sum(c[i] for c in r) / TIRAGES for i in range(4)]
                    lignes.append(f"{x:>3} {jeu} {m[0]:4.1f} t {m[1]:3.0f}% {m[2]:3.0f}% {m[3]:5.1f}")
            print(f"{nom:8} acte {acte} {mot:6} | " + " | ".join(lignes))


if __name__ == "__main__":
    h = Heros(3, 1)
    print(f"acte 3 : heros {h.dmg:.0f} degats par tour, {h.max:.0f} PV, Armure {h.arm:.0f} a pleine garde")
    print(f"Bete : PV {h.p(BETE['pv'])}, Charge {h.c(BETE['charge'])} puis {h.c(BETE['charge'] + BETE['plus75'])} "
          f"sous 75 %, Puissance +{BETE['puissance']}")
    print(f"Pillard : PV {h.p(PILLARD['pv'])}, Larcin {h.c(PILLARD['coup'])} et {PILLARD['vol']} or, sac {h.c(PILLARD['sac'])} + 1 par piece")
    print(f"Gardien : PV {h.p(GARDIEN['pv'])}, Griffe {h.c(GARDIEN['griffe'])}, Fouet {h.c(GARDIEN['fouet'])}, riposte {GARDIEN['riposte']}")
    table("bete", bete, (2, 3, 5))
    table("pillard", pillard, (20, 100, 200, 400))
    table("gardien", gardien, (1, 2, 3))
