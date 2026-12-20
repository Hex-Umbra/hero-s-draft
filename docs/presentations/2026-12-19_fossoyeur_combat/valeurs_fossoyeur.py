"""Les valeurs de depart du Fossoyeur (M40, M41), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_fossoyeur.py

Le boss suit M29 : m = (niveau + acte) / 2, PV et seuil x m^1,5, coups x racine(m). Le heros est celui de
valeurs_boss.py (vague 10) : ses degats, ses PV et son Armure par tour, lisses sur les journaux de parties, suivent
l'ancien coefficient d'acte, lu dans encounters.json a v0.7.0. Ses degats varient d'un quart d'un tour a l'autre.

PERDUE est la part des Pelletees ou le joueur ne joue pas la carte marquee : 0, il la sauve toujours ; 1, jamais.
Les facons de jouer : "fosse" attaque a fond quand cela suffit a deterrer ; "bloc" se protege des gros coups ;
"ignore" joue toujours pareil. Ce qui n'est pas compte : ce que coute de jouer la carte marquee au mauvais moment, la
perte d'une carte sur les degats du heros, les critiques, le soin, les statuts. Les moyennes portent sur TIRAGES combats.
"""
import json
import math
import os
import random
import subprocess

DMG, GUARD, HP = 22, 18, 90
NIVEAU = [1, 2, 2, 3, 3]
TIRAGES = 3000
PERDUE = (0, 0.35, 0.7)
FOSSOYEUR = dict(pv=65, seuil=12, pelletee=4, pelle=14, par_carte=5, fosse=3)
_a = json.loads(subprocess.run(["git", "show", "v0.7.0:assets/data/encounters.json"], capture_output=True,
                               cwd=os.path.dirname(os.path.abspath(__file__))).stdout)
COEF = (_a["coefficient"]["slope"], _a["coefficient"]["slopeFactor"], _a["tiers"]["openingActs"])


def rnd(x):
    return math.floor(x + 0.5)


def m_boss(a):
    return (NIVEAU[(a - 1) % 5] + (a - 1) // 5 + a) / 2


def m_heros(a):
    pente, facteur, ouvertures = COEF
    return 1 + sum(pente * facteur ** sum(o <= x for o in ouvertures) for x in range(2, a + 1))


class Heros:
    def __init__(self, a, force):
        h = m_heros(a)
        self.dmg, self.max, self.arm = DMG * h ** 2.27 * force, HP * h ** 0.3, GUARD * h ** 1.2
        self.kp, self.kc = m_boss(a) ** 1.5, m_boss(a) ** 0.5

    def p(self, x):
        return rnd(x * self.kp)

    def c(self, x):
        return rnd(x * self.kc)


def fossoyeur(h, jeu, perdue, R, v=FOSSOYEUR, limite=40):
    pv = plein = h.p(v["pv"])
    seuil, plus = h.p(v["seuil"]), h.c(v["par_carte"])
    fosse = perdu = pic = sorties = 0
    for tour in range(1, limite):
        pelletee, deux = tour % 2 == 1, pv < plein / 2
        vient = h.c(v["pelletee"]) if pelletee else h.c(v["pelle"]) + (fosse * plus if deux else 0)
        part = 0.85
        if jeu == "fosse" and fosse and h.dmg / 0.85 >= seuil:
            part = 1.0
        elif jeu == "bloc" and vient > 0.2 * h.max:
            part = 0.5
        coup = h.dmg * part / 0.85 * R.uniform(0.75, 1.25)
        pv -= coup
        if pv <= 0:
            break
        if fosse and coup >= seuil:
            fosse, sorties = fosse - 1, sorties + 1
            vient -= plus if deux and not pelletee else 0
        pic, perdu = max(pic, vient), perdu + max(0, vient - h.arm * (1 - part))
        if pelletee and R.random() < perdue:
            fosse = min(v["fosse"], fosse + 1)
    return tour, 100 * perdu / h.max, 100 * pic / h.max, sorties


def table(combat, jeux, cas, actes=(2, 7, 10)):
    for acte in actes:
        for force, mot in ((0.75, "faible"), (1, "moyen"), (1.35, "fort")):
            h, R = Heros(acte, force), random.Random(1)
            for x in cas:
                lignes = []
                for jeu in jeux:
                    r = [combat(h, jeu, x, R) for _ in range(TIRAGES)]
                    lignes.append("%s %4.1f t, usure %3.0f %%, pic %2.0f %%, %.1f" % ((jeu,) + tuple(sum(c[i] for c in r) / TIRAGES for i in range(4))))
                print(f"acte {acte:2} {mot:6} {x:>4} | " + " | ".join(lignes))


if __name__ == "__main__":
    for acte in (2, 7, 10):
        h, v = Heros(acte, 1), FOSSOYEUR
        print(f"acte {acte} : m {m_boss(acte)}, heros {h.dmg:.0f} degats par tour, {h.max:.0f} PV | PV {h.p(v['pv'])}, seuil {h.p(v['seuil'])}, "
              f"pelletee {h.c(v['pelletee'])}, pelle {h.c(v['pelle'])}, + {h.c(v['par_carte'])} par carte sous 50 %")
    table(fossoyeur, ("fosse", "bloc", "ignore"), PERDUE)
