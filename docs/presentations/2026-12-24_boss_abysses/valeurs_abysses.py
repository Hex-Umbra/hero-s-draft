"""Les valeurs de depart des trois boss des Abysses (M5), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_abysses.py [actes]

Le heros et la courbe du boss sont ceux de valeurs_fossoyeur.py (M29 : m = (niveau + acte) / 2, PV et Armure x m^1,5,
coups x racine(m)). A l'acte 5, m = 4. Cibles d'un boss : 5 a 8 tours, usure et pic de 25 a 50 %.
Le heros joue 3 ou 4 cartes par tour : "fond" attaque surtout, "bloc" se protege quand le coup annonce depasse 20 % de
ses PV max. Les cartes valent ce que vaut le tour moyen, divise par 3,5 cartes.
"""
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-19_fossoyeur_combat"))
from valeurs_fossoyeur import Heros, m_boss  # noqa: E402

TIRAGES = 600
FORCES = ((0.75, "faible"), (1, "moyen"), (1.35, "fort"))
MAINS = {"fond": (0.78, 0.12), "bloc": (0.45, 0.45)}    # part des cartes qui blessent, qui protegent ; le reste : autres


def tour_du_heros(h, garde, R, taille):
    """Les cartes d'un tour, et ce que valent un coup et une garde. taille : "petites" 5 cartes, "grosses" 2, sinon 3 ou 4."""
    n = {"petites": 5, "grosses": 2}.get(taille) or R.choice((3, 4))
    a, d = MAINS["bloc" if garde else "fond"]
    cartes = ["coup" if (x := R.random()) < a else "garde" if x < a + d else "autre" for _ in range(n)]
    base = 3.5 / {"petites": 5, "grosses": 2}.get(taille, 3.5)
    return cartes, h.dmg / 0.85 / 3.5 * base * R.uniform(0.75, 1.25), h.arm / 3.5 * base


# Trois paliers pour chaque boss des Abysses : au-dessus de 67 % de ses PV, puis sous 67 %, puis sous 34 %.
SEUILS = (67, 34)


def palier(pv, plein):
    return sum(pv * 100 < s * plein for s in SEUILS)


# Le Reflet : un geste par carte du tour precedent. A chaque palier, le nombre des dernieres cartes qu'il retient et la
# part de ses valeurs, lus quand l'intention s'annonce : elle ne change plus (B171). La Puissance d'une carte "autre" ne vaut que pour les coups du meme reflet. cas "ruse" : le heros
# finit son tour par ses cartes qui ne blessent pas.
REFLET = dict(pv=48, coup=4, garde=2, puissance=1, memoire=(2, 3, 3), part=(0.75, 1, 1.25))


def reflet(h, jeu, cas, R, v=REFLET, limite=40):
    plein = pv = h.p(v["pv"])
    armure = perdu = pic = 0
    avant = []

    def geste(n):
        vues, part = avant[-v["memoire"][n]:], v["part"][n]
        c = h.c(v["coup"] * part) + h.c(v["puissance"] * part) * vues.count("autre")
        return vues.count("coup") * c, vues.count("garde") * h.p(v["garde"] * part)

    for tour in range(1, limite):
        vient, pose = geste(palier(pv, plein))
        garde = jeu == "bloc" and vient > 0.2 * h.max
        cartes, d, a = tour_du_heros(h, garde, R, cas)
        if cas == "ruse":
            cartes.sort(key=lambda x: x != "coup")
        for x in cartes:
            if x == "coup":
                pris = min(armure, d)
                armure -= pris
                pv -= d - pris
        if pv <= 0:
            break
        armure = pose
        pic, perdu = max(pic, vient), perdu + max(0, vient - a * cartes.count("garde"))
        avant = cartes
    return tour, 100 * perdu / h.max, 100 * pic / h.max


# La Tentatrice : tours impairs, le Baiser, un coup leger, et elle vole la derniere carte jouee ; tours pairs, la
# Trahison, elle joue la carte volee, qui vaut par mana de son cout (1 au moins) : un coup de VOLE si elle blesse, de
# l'ARMURE si elle protege, de la PUISSANCE pour le Baiser suivant sinon. cas "ruse" : le heros finit par une carte qui
# ne blesse pas, s'il en a. SEDUCTION : charges posees a l'entree de chaque palier ;
# chaque charge donne CHANCE % a une carte qui blesse d'etre seduite : une fois sur deux elle est refusee (le mana est
# rendu, une autre carte se joue s'il en reste), une fois sur deux le heros se frappe a RETOUR de la carte. plafond : la
# part de ses PV max qu'un tel coup ne depasse pas. L'Armure absorbe. part : la part de ses valeurs, par palier. Decide : aucun plafond.
TENTATRICE = dict(pv=44, leger=3, vole=3, armure=2, puissance=1, seduction=(1, 1, 1), chance=10, retour=0.75, plafond=None,
                  part=(0.75, 1, 1.25))


def tentatrice(h, jeu, cas, R, v=TENTATRICE, limite=40):
    """Rend aussi, par combat, les cartes refusees, les coups que le heros se donne, et le plus gros, en % de ses PV."""
    plein = pv = h.p(v["pv"])
    armure = perdu = pic = refus = soi = max_soi = 0
    volee, cout, plus, atteint, charges = "", 1, 0, 0, v["seduction"][0]
    def frappe(n):
        if impair or not volee:
            return h.c(v["leger"] * v["part"][n]) + plus
        return h.c(v["vole"] * v["part"][n]) * cout if volee == "coup" else 0

    for tour in range(1, limite):
        n, impair = palier(pv, plein), tour % 2 == 1
        vient, pose, gain = frappe(n), h.p(v["armure"] * v["part"][n]) * cout, h.c(v["puissance"] * v["part"][n]) * cout
        cartes, d, a = tour_du_heros(h, jeu == "bloc" and vient > 0.15 * h.max, R, cas)
        if cas == "ruse":
            cartes.sort(key=lambda x: x != "coup")
        reste, garde, i = 5 - len(cartes), 0, 0
        while i < len(cartes):
            x = cartes[i]
            i += 1
            if x == "garde":
                garde += a
            if x != "coup":
                continue
            if R.random() * 100 < charges * v["chance"]:
                if R.random() < 0.5:
                    refus += 1
                    if reste > 0:
                        cartes.append("coup" if R.random() < 0.6 else "garde")
                        reste -= 1
                else:
                    soi += 1
                    coup = d * v["retour"]
                    if v["plafond"]:
                        coup = min(coup, v["plafond"] * h.max)
                    pris = min(garde, coup)
                    garde -= pris
                    perdu += coup - pris
                    max_soi = max(max_soi, coup)
                continue
            pris = min(armure, d)
            armure -= pris
            pv -= d - pris
        if pv <= 0:
            break
        n = palier(pv, plein)
        while atteint < n:
            atteint += 1
            charges += v["seduction"][atteint]
        armure = pose if volee == "garde" and not impair else 0
        pic, perdu = max(pic, vient), perdu + max(0, vient - garde)
        if impair:
            volee, cout, plus = cartes[-1], R.choices((1, 2, 3), (55, 35, 10))[0], 0
        elif volee == "autre":
            plus = gain
    return tour, 100 * perdu / h.max, 100 * pic / h.max, refus, soi, 100 * max_soi / h.max


# Le Passeur : un coup de rame a chaque tour, et la barque avance d'un cran ; au dernier cran, l'autre rive : un coup
# terrible, puis la traversee recommence, a la longueur du palier ; celle en cours garde la sienne. facon : "obole", la regle retenue, garder 1 mana (un tiers du tour) la retient quand la rive est
# a un cran ; "toujours", a chaque tour ; "force", un tour qui depasse SEUIL la fait reculer d'un cran ; "rien".
PASSEUR = dict(pv=50, rame=5, rive=22, crans=(4, 3, 3), seuil=14, part=(0.75, 1, 1.25))


def passeur(h, jeu, facon, R, v=PASSEUR, limite=40):
    """Rend aussi le nombre de rives atteintes."""
    plein = pv = h.p(v["pv"])
    perdu = pic = cran = rives = 0
    long = v["crans"][0]
    for tour in range(1, limite):
        n = palier(pv, plein)
        proche = cran + 1 >= long
        paie = facon == "toujours" or facon == "obole" and proche
        vient = h.c((v["rive"] if proche and not paie else v["rame"]) * v["part"][n])
        cartes, d, a = tour_du_heros(h, jeu == "bloc" and vient > 0.2 * h.max, R, None)
        reste = 2 / 3 if paie else 1
        coup, avant = cartes.count("coup") * d * reste, n
        pv -= coup
        if pv <= 0:
            break
        n = palier(pv, plein)
        vient = h.c((v["rive"] if proche and not paie else v["rame"]) * v["part"][avant])
        if facon == "force" and coup >= h.p(v["seuil"]):
            cran = max(0, cran - 1)
            vient = h.c(v["rame"] * v["part"][avant])
        elif not paie:
            cran += 1
        arrive = cran >= long
        if arrive:
            cran, rives, long = 0, rives + 1, v["crans"][n]
        pic, perdu = max(pic, vient), perdu + max(0, vient - a * cartes.count("garde") * reste)
    return tour, 100 * perdu / h.max, 100 * pic / h.max, rives


def moyenne(combat, h, jeu, cas, **k):
    R = random.Random(1)
    r = [combat(h, jeu, cas, R, **k) for _ in range(TIRAGES)]
    return [sum(c[i] for c in r) / TIRAGES for i in range(len(r[0]))]


def table(nom, combat, cas, acte, **k):
    for force, mot in FORCES:
        h = Heros(acte, force)
        for x in cas:
            print(f"{nom} acte {acte} {mot:6} {x!s:>8} | " + " | ".join(
                f"{jeu} {m[0]:4.1f} t, usure {m[1]:3.0f} %, pic {m[2]:3.0f} %" + "".join(f", {y:.1f}" for y in m[3:])
                for jeu in ("fond", "bloc") for m in [moyenne(combat, h, jeu, x, **k)]))


def tout(acte):
    """Les valeurs et les tables d'un acte, pour les trois boss."""
    h = Heros(acte, 1)
    r, t, p = REFLET, TENTATRICE, PASSEUR

    def parts(v, f, k):
        return [f(v[k] * x) for x in v["part"]]
    carte = h.dmg / 0.85 / 3.5
    print(f"\nacte {acte} : m {m_boss(acte)}, heros {h.dmg:.0f} degats par tour, {h.max:.0f} PV, Armure {h.arm:.0f} a pleine garde ; "
          f"une carte qui blesse {carte:.0f}, 75 % {0.75 * carte:.0f}")
    print(f"Reflet : PV {h.p(r['pv'])}, coup {parts(r, h.c, 'coup')}, Armure {parts(r, h.p, 'garde')}, "
          f"Puissance {parts(r, h.c, 'puissance')}, memoire {r['memoire']}")
    print(f"Tentatrice : PV {h.p(t['pv'])}, Baiser {parts(t, h.c, 'leger')}, Trahison par mana {parts(t, h.c, 'vole')}, "
          f"Armure {parts(t, h.p, 'armure')}, Puissance {parts(t, h.c, 'puissance')}, {t['chance']} % par charge")
    print(f"Passeur : PV {h.p(p['pv'])}, rame {parts(p, h.c, 'rame')}, rive {parts(p, h.c, 'rive')}, crans {p['crans']}")
    table("Reflet", reflet, ("moyennes", "ruse", "petites", "grosses"), acte)
    table("Tentatrice", tentatrice, ("moyennes", "ruse"), acte)
    table("Passeur", passeur, ("rien", "obole", "toujours"), acte)


if __name__ == "__main__":
    for a in map(int, sys.argv[1:] or (5, 10)):
        tout(a)
