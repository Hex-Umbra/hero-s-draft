"""Les tirages de l'acte 5 et la Foudre a plusieurs coups, pour la repartition des Abysses (O7). Hors du jeu.

    python -X utf8 tirages_abysses.py

Le tirage suit lib/game/systems/tier_rules.dart, les regles et les ennemis se lisent dans assets/data. Une creature
nouvelle est un nom et un tier, sans valeurs. A l'acte 5 un combat a deux ou trois places, et le plancher est le tier 2.
"Deja vues" : ce que les actes 1 a 4 d'une premiere boucle peuvent montrer. La part tiree partout (M18) est comptee.
"""
import glob
import json
import math
import os
import random

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")
REGLES = json.load(open(os.path.join(RACINE, "assets/data/encounters.json"), encoding="utf-8"))
ORDRE = REGLES["loop"]["order"]
ENNEMIS = {}
for f in glob.glob(os.path.join(RACINE, "assets/data/enemies/*/enemy.json")):
    e = json.load(open(f, encoding="utf-8"))
    if "boss" not in e and not e.get("summonedOnly"):
        ENNEMIS[e["id"]] = e

PARTAGEES = ["elementaire_givre", "elementaire_foudre", "golem_moine", "liche_mineure"]
NEUVES = {"Méduse luisante": 1, "Étoile tombée": 1, "Œil errant": 2, "Tentacule": 2, "Stèle éveillée": 3, "Cultiste": 3,
          "Murène d'étoiles": 3, "Roue d'yeux": 4}
RETRAITS = {"demon_enchaine": "forest", "elementaire_givre": "forest"}   # ce que la Foret rend (M94)


def niveau(acte):
    return REGLES["levels"]["places"][(acte - 1) % 5] + (acte - 1) // 5 * REGLES["levels"]["perLoop"]


def parts(acte, elite=False):
    ligne = REGLES["tierTable"][min((acte - 1) // 5, len(REGLES["tierTable"]) - 1)]
    r = {}
    for k, p in ligne.items():
        t = max(1, niveau(acte) + int(k)) + (REGLES["elite"]["tierOffset"] if elite else 0)
        r[t] = r.get(t, 0) + p
    return r


def places(acte):
    p = REGLES["places"]
    haut = 1 + (acte - 1) // p["maxEvery"]
    return min(haut, 1 + (acte - 1) // p["minEvery"]), haut


def une_place(peuple, acte, lieu, elite=False):
    """La chance de chaque ennemi a une place : le tier, puis le lieu ou partout (M18, M19), puis l'ennemi."""
    plancher, sommet = min(parts(acte)), max(t for t, _, _ in peuple.values())
    partout = min(1, REGLES["everywhere"]["start"] + (acte - 1) // 5 * REGLES["everywhere"]["perLoop"])
    r = {}
    for t, p in parts(acte, elite).items():
        tous = [n for n, (k, _, _) in peuple.items() if (k == sommet if t > max(sommet, plancher) else max(k, plancher) == t)]
        ici = [n for n in tous if lieu in peuple[n][1]] or tous
        for groupe, q in ((ici, 1 - partout), (tous, partout)):
            for n in groupe if q else ():
                r[n] = r.get(n, 0) + p * q / len(groupe)
    return r


def peuple(ajouts=(), neuves=(), retraits=()):
    r = {}
    for i, e in ENNEMIS.items():
        lieux = [l for l in e.get("locations", []) if not (i in retraits and RETRAITS[i] == l)]
        if i in ajouts and "abyss" not in lieux:
            lieux.append("abyss")
        tenues = 1 + sum(x.get("max", 0) for n in e["intents"] for x in n["effects"] if x["type"] == "summon")
        r[i] = (e["tier"], lieux, tenues)
    for n in neuves:
        r[n] = (NEUVES[n], ["abyss"], 1)
    return r


def vues(p, jusqu_a):
    return {n for a in range(1, jusqu_a + 1) for elite in (False, True)
            for n, v in une_place(p, a, ORDRE[a - 1], elite).items() if v and p[n][2] <= places(a)[1]}


def mesure(p, acte, lieu, graine=1, essais=10000):
    deja, out = vues(p, acte - 1), []
    tir = [une_place(p, acte, lieu, e) for e in (False, True)]
    for r in tir:
        out += [max(r.values()), sum(v for n, v in r.items() if n in deja), len(r)]
    R, total, (bas, haut) = random.Random(graine), 0, places(acte)
    for _ in range(essais):
        s = set()
        for k in [0] * 5 + [1]:
            s |= set(R.choices(list(tir[k]), list(tir[k].values()), k=R.randint(bas, haut)))
        total += len(s)
    return out + [total / essais]


def rnd(x):
    return math.floor(x + 0.5)


def coup(base, acte, naturel, elite=False):
    tier = max(naturel, min(parts(acte)))
    m = (niveau(acte) + tier + acte) / REGLES["strength"]["divisor"] * (REGLES["nodeMultipliers"]["elite"] if elite else 1)
    return rnd(base * m * REGLES["attackRatios"]["elite" if elite else "normal"] * REGLES["promotion"]["attack"] ** (tier - naturel))


def par_tier(p):
    return {l: [sum(1 for t, li, _ in p.values() if l in li and t == k) for k in range(1, 6)] for l in ORDRE}


if __name__ == "__main__":
    print("acte 5 : places", places(5), "combat", parts(5), "elite", parts(5, True))
    sans = lambda *x: [n for n in NEUVES if n not in x]
    for nom, a, n in [
        ("aujourd'hui, en Foret", (), ()),
        ("partagees seules", PARTAGEES, ()),
        ("4 : 0, 2, 1, 1", PARTAGEES, sans("Méduse luisante", "Étoile tombée", "Cultiste", "Murène d'étoiles")),
        ("5 : 0, 2, 2, 1", PARTAGEES, sans("Méduse luisante", "Étoile tombée", "Murène d'étoiles")),
        ("6 : 0, 2, 3, 1", PARTAGEES, sans("Méduse luisante", "Étoile tombée")),
        ("7 : 1, 2, 3, 1", PARTAGEES, sans("Étoile tombée")),
        ("7 : 2, 2, 2, 1", PARTAGEES, sans("Murène d'étoiles")),
        ("8 : 2, 2, 3, 1 (retenue)", PARTAGEES, NEUVES),
        ("8, avec le Slime de givre", PARTAGEES + ["slime_givre"], NEUVES),
        ("8, avec la Gargouille", PARTAGEES + ["gargouille_animee"], NEUVES),
    ]:
        m = mesure(peuple(a, n), 5, "abyss" if a else "forest")
        print("%-30s combat max %2.0f %% deja %2.0f %% especes %d | elite max %2.0f %% deja %2.0f %% especes %d | acte %.1f"
              % (nom, 100 * m[0], 100 * m[1], m[2], 100 * m[3], 100 * m[4], m[5], m[6]))
    for a, lab, n in [(a, lab, n) for a in (6, 7, 9, 10) for lab, n in
                      (("8", NEUVES), ("sans Étoile", sans("Étoile tombée")), ("sans Roue", sans("Roue d'yeux")))]:
        r, s = (une_place(peuple(PARTAGEES, n), a, "abyss", e) for e in (False, True))
        print("Abysses a l'acte", a, lab, "combat", max((round(v, 2), k) for k, v in r.items()), "elite", max((round(v, 2), k) for k, v in s.items()))
    p = peuple(PARTAGEES, NEUVES)
    print("deja vues avant l'acte 5 :", [n for n in PARTAGEES if n in vues(p, 4)])
    for lab, q in (("tout garder", ()), ("rendre le Demon", ("demon_enchaine",)), ("rendre les deux", RETRAITS)):
        p = peuple(PARTAGEES, NEUVES, q)
        print("Foret,", lab, par_tier(p)["forest"])
        for a in (6, 7, 9, 10):
            r, s = (une_place(p, a, "forest", e) for e in (False, True))
            print("   acte", a, "combat", max((round(v, 2), k) for k, v in r.items()), "elite", max((round(v, 2), k) for k, v in s.items()))
        for l in ORDRE:
            autres = [k for k in ORDRE if k != l]
            n = [x for x in p.values() if l in x[1]]
            if q == () or l in ("forest", "abyss", "hell"):
                print("   ", l, len(n), "a lui seul", sum(1 for x in n if not any(k in x[1] for k in autres)), par_tier(p)[l])
    choc = [x["value"] for n in ENNEMIS["elementaire_foudre"]["intents"] for x in n["effects"] if x.get("statusId") == "shock"][0]
    print("Foudre : l'Elementaire en pose", choc, "; charge des 3 points, chaque coup suivant +%d" % (2 * choc))
    for k in (2, 3, 4):
        print("   une attaque de 12 en", k, "coups, elite acte 5 :", k * coup(12 / k, 5, 4, True), "sans Foudre,", k * (coup(12 / k, 5, 4, True) + 2 * choc), "avec")
