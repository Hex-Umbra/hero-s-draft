"""Les tirages de l'acte 4 et le Feu a plusieurs, pour la repartition des Enfers (O7). Hors du jeu.

    python tirages_enfers.py

Le tirage suit lib/game/systems/tier_rules.dart et encounter_system.dart, les regles et les ennemis se lisent dans
assets/data. Une creature nouvelle est un nom et un tier, sans valeurs. A l'acte 4 un combat a toujours deux places, et
le plancher est le tier 2 : une creature de tier 1 y est promue. "Deja vues" : ce que les actes 1 a 3 peuvent montrer.
Le Feu du heros se resout a la fin du tour ennemi (M60) : 12 par tranche de 3 points, 2 par point qui reste.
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

PARTAGEES = ["slime_braise", "ogre_bourrin", "chevalier_dechu", "elementaire_feu", "demon_enchaine", "bourreau"]
NEUVES = {"Diablotin": 1, "Damné": 1, "Chien des enfers": 2, "Fondeur": 2, "Tourmenteur": 3, "Ange déchu": 4}


def niveau(acte):
    return REGLES["levels"]["places"][(acte - 1) % 5] + (acte - 1) // 5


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


def candidats(peuple, acte, lieu, tier):
    """peuple : {nom: (tier, lieux, places tenues)} ; le tier effectif, puis le lieu, sinon tous (M19)."""
    plancher = min(parts(acte))
    tous = [n for n, (t, _, _) in peuple.items() if max(t, plancher) == tier]
    return [n for n in tous if lieu in peuple[n][1]] or tous


def une_place(peuple, acte, lieu, elite=False):
    r = {}
    for t, p in parts(acte, elite).items():
        c = candidats(peuple, acte, lieu, t)
        for n in c:
            r[n] = r.get(n, 0) + p / len(c)
    return r


def peuple(ajouts=(), neuves=()):
    """Les ennemis du jeu ; ajouts : ceux qui entrent aussi aux Enfers."""
    r = {}
    for i, e in ENNEMIS.items():
        lieux = list(e.get("locations", [])) + (["hell"] if i in ajouts else [])
        tenues = 1 + sum(x.get("max", 0) for n in e["intents"] for x in n["effects"] if x["type"] == "summon")
        r[i] = (e["tier"], lieux, tenues)
    for n in neuves:
        r[n] = (NEUVES[n], ["hell"], 1)
    return r


def vues(p, jusqu_a):
    r = set()
    for a in range(1, jusqu_a + 1):
        for elite in (False, True):
            r |= {n for n in une_place(p, a, ORDRE[a - 1], elite) if p[n][2] <= places(a)[1]}
    return r


def mesure(p, acte, lieu, graine=1, essais=20000):
    deja = vues(p, acte - 1)
    out = []
    for elite in (False, True):
        r = une_place(p, acte, lieu, elite)
        out += [max(r.values()), sum(v for n, v in r.items() if n in deja), len(r)]
    R, total = random.Random(graine), 0
    tir = [une_place(p, acte, lieu, e) for e in (False, True)]
    bas, haut = places(acte)
    for _ in range(essais):
        s = set()
        for k in [0] * 5 + [1]:
            s |= set(R.choices(list(tir[k]), list(tir[k].values()), k=R.randint(bas, haut)))
        total += len(s)
    return out + [total / essais]


def rnd(x):
    return math.floor(x + 0.5)


def feu(points):
    return points // 3 * 12 + points % 3 * 2


def force(acte, tier, elite=False, champion=False):
    m = (niveau(acte) + tier + acte) / REGLES["strength"]["divisor"]
    return m * (REGLES["nodeMultipliers"]["elite"] if elite else 1) * (REGLES["champion"]["weight"] if champion else 1)


def coup(base, acte, naturel, elite=False, champion=False):
    tier = max(naturel, min(parts(acte)))
    ratio = REGLES["attackRatios"]["elite" if elite else "normal"]
    return rnd(base * force(acte, tier, elite, champion) * ratio * REGLES["promotion"]["attack"] ** (tier - naturel))


def dose(base, acte, naturel, elite=False, champion=False):
    tier = max(naturel, min(parts(acte)))
    return rnd(base * force(acte, tier, elite, champion) ** REGLES["damping"]["exponent"])


if __name__ == "__main__":
    print("acte 4 : places", places(4), "combat", parts(4), "elite", parts(4, True))
    print("controle, le Donjon a l'acte 3 :", ["%.2f" % x for x in mesure(peuple(), 3, "dungeon")])
    for nom, a, n in [
        ("aujourd'hui, en Foret", (), ()),
        ("partagees seules", PARTAGEES, ()),
        ("+ 2 au tier 2", PARTAGEES, ("Chien des enfers", "Fondeur")),
        ("+ 1 au tier 1, 2 au tier 2", PARTAGEES, ("Diablotin", "Chien des enfers", "Fondeur")),
        ("+ 1, 2, 1 (4)", PARTAGEES, ("Diablotin", "Chien des enfers", "Fondeur", "Tourmenteur")),
        ("+ 2, 2, 1 (5)", PARTAGEES, ("Diablotin", "Damné", "Chien des enfers", "Fondeur", "Tourmenteur")),
        ("+ 2, 2, 1, 1 (6)", PARTAGEES, NEUVES),
        ("6, sans le Chevalier dechu", [x for x in PARTAGEES if x != "chevalier_dechu"], NEUVES),
        ("6, avec la Harpie", PARTAGEES + ["harpie"], NEUVES),
        ("6, sans le Slime", [x for x in PARTAGEES if x != "slime_braise"], NEUVES),
    ]:
        lieu = "hell" if a else "forest"
        m = mesure(peuple(a, n), 4, lieu)
        print("%-30s combat max %2.0f %% deja %2.0f %% especes %d | elite max %2.0f %% deja %2.0f %% especes %d | acte %.1f"
              % (nom, 100 * m[0], 100 * m[1], m[2], 100 * m[3], 100 * m[4], m[5], m[6]))
    for acte in (6, 7, 9):
        for lab, n in (("6 neuves", NEUVES), ("4 neuves", ("Diablotin", "Chien des enfers", "Fondeur", "Tourmenteur")), ("5 neuves", [x for x in NEUVES if x != "Ange déchu"])):
            r, s = (une_place(peuple(PARTAGEES, n), acte, "hell", e) for e in (False, True))
            print("Enfers a l'acte", acte, lab, "combat max", max((round(v, 2), k) for k, v in r.items()), "elite max", max((round(v, 2), k) for k, v in s.items()))
    print("Slime de braise, acte 4 : PV", rnd(23 * force(4, 2) * 1.3), "coup", coup(3, 4, 1), "Feu", dose(1, 4, 1))
    d = dose(1, 4, 1)
    print("Feu, un / deux porteurs de 1 au tier 2 :", feu(d), feu(2 * d), "; ripostes en plus :", feu(2 * d + dose(1, 4, 1)))
    for ch in (False, True):
        print("Elementaire de feu, elite acte 4, champion", ch, ": coups", coup(12, 4, 4, True, ch), coup(16, 4, 4, True, ch), "Feu", dose(2, 4, 4, True, ch), "->", feu(dose(2, 4, 4, True, ch)))
    e, c = dose(2, 4, 4, True), dose(2, 4, 4, True, True)
    print("deux Elementaires, dont le champion : Feu", e + c, "->", feu(e + c), "coups", coup(16, 4, 4, True) + coup(16, 4, 4, True, True))
    f = {l: [sum(1 for t, li, _ in peuple(PARTAGEES, NEUVES).values() if l in li and t == k) for k in range(1, 6)] for l in ORDRE[:4]}
    print("par tier", f)
