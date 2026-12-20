"""Les valeurs de depart du Sonneur de glas (M40), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_sonneur.py

Le heros et la courbe du boss sont ceux de valeurs_fossoyeur.py. Chaque carte jouee fait sonner la cloche ; au dernier
coup, le glas tombe, et la cloche se tait jusqu'a la fin du tour. Les cas (2.5, 3.5, 5) sont le nombre moyen de cartes
jouees par tour : une hypothese, que les journaux ne mesurent pas (3 de mana, la plupart des cartes a 1 ou 2).
Les facons de jouer : "armure" se protege les tours ou le glas tombe ; "ignore" joue toujours pareil. Les limites du
calcul sont les memes. La derniere colonne compte les glas.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-19_fossoyeur_combat"))
from valeurs_fossoyeur import Heros, table  # noqa: E402

SONNEUR = dict(pv=60, glas=18, coups=10, coups2=8, clochettes=2, bourdon=5)


def sonneur(h, jeu, cartes, R, v=SONNEUR, limite=40):
    pv = plein = h.p(v["pv"])
    compte = perdu = pic = glas = 0
    for tour in range(1, limite):
        n = max(1, int(cartes) + (R.random() < cartes % 1) + R.choice((-1, 0, 0, 1)))
        tombe = compte + n >= (v["coups"] if pv >= plein / 2 else v["coups2"])
        part = 0.25 if tombe and jeu == "armure" else 0.85
        pv -= h.dmg * part / 0.85 * R.uniform(0.75, 1.25)
        if pv <= 0:
            break
        compte, glas = (0, glas + 1) if tombe else (compte + n, glas)
        coup = h.c(v["glas"]) if tombe else 0
        pic = max(pic, coup)
        coup += 2 * h.c(v["clochettes"]) if tour % 2 else h.c(v["bourdon"])
        perdu += max(0, coup - h.arm * (1 - part))
    return tour, 100 * perdu / h.max, 100 * pic / h.max, glas


if __name__ == "__main__":
    for acte in (2, 7, 10):
        h, v = Heros(acte, 1), SONNEUR
        print(f"acte {acte} : PV {h.p(v['pv'])}, glas {h.c(v['glas'])}, clochettes 2 x {h.c(v['clochettes'])}, bourdon {h.c(v['bourdon'])}")
    table(sonneur, ("armure", "ignore"), (2.5, 3.5, 5), (2, 7))
