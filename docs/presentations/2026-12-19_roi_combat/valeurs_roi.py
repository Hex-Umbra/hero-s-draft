"""Les valeurs de depart du Roi exhume (M40), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_roi.py

Le heros et la courbe du boss sont ceux de valeurs_fossoyeur.py ; le heros joue COUPS cartes d'attaque par tour, et ce
qui depasse d'un os est perdu. A 0 PV, le Roi tombe en os, pour deux tours du joueur, sans attaquer ; le reste du
tour ou il tombe compte deja. Trois regles, les cas du tableau :
  os   : trois os, un seul relevement ; le crane casse divise ses PV par deux, l'epee ses coups, les cotes otent l'Armure ;
  tas  : un seul tas, aux PV des trois os reunis ; il se releve avec la part du tas qui reste ;
  sur  : il se releve toujours, rien a casser.
Les facons de jouer : "fond" attaque a 85 % tout le temps ; "bloc" se protege a moitie quand le Roi frappe ; "rate"
laisse les os. L'Estoc passe l'Armure. La derniere colonne est la part des combats ou il se releve.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-19_fossoyeur_combat"))
from valeurs_fossoyeur import Heros, table  # noqa: E402

ROI = dict(pv=42, taille=14, estoc=6, os=8, retour=0.5, armure=4)
COUPS = 3


def roi(h, jeu, regle, R, v=ROI, limite=40):
    pv, vie, perdu, pic, pas, attente = h.p(v["pv"]), 1, 0, 0, 0, 0
    os_, force, arm = [], 1, 0
    for tour in range(1, limite):
        vivant = attente == 0
        part = 0.5 if jeu == "bloc" and vivant else 0.85
        coups = [h.dmg * part / 0.85 * R.uniform(0.75, 1.25) / COUPS] * COUPS
        for c in coups:
            if attente:
                if jeu != "rate" and any(os_):
                    i = next(i for i, x in enumerate(os_) if x)
                    os_[i] = max(0, os_[i] - c)
            else:
                pv -= max(0, c - arm)
                arm = max(0, arm - c)
                if pv <= 0:
                    if vie == 2:
                        return tour, 100 * perdu / h.max, 100 * pic / h.max, 100
                    vie, attente = 2, 3
                    n = h.p(v["os"])
                    os_ = [n] * 3 if regle == "os" else [3 * n] if regle == "tas" else []
        if attente:
            if os_ and not any(os_):
                return tour, 100 * perdu / h.max, 100 * pic / h.max, 0
            attente -= 1
            if attente == 0:
                plein = h.p(v["pv"]) * v["retour"]
                pv, pas = plein, 0
                if regle == "tas":
                    pv = plein * os_[0] / (3 * h.p(v["os"]))
                if regle == "os":
                    pv, force = plein * (1 if os_[0] else 0.5), 1 if os_[1] else 0.5
                    arm = h.p(v["armure"]) if os_[2] else 0
            continue
        coup = h.c(v["estoc"] if pas % 2 else v["taille"]) * force
        pic, perdu = max(pic, coup), perdu + max(0, coup - (0 if pas % 2 else h.arm * (1 - part)))
        pas += 1
        arm = h.p(v["armure"]) if regle == "os" and vie == 2 and os_[2] else 0
    return limite, 100 * perdu / h.max, 100 * pic / h.max, 100


if __name__ == "__main__":
    for acte in (2, 7, 10):
        h, v = Heros(acte, 1), ROI
        print(f"acte {acte} : PV {h.p(v['pv'])}, taille {h.c(v['taille'])}, estoc {h.c(v['estoc'])} percant, os 3 x {h.p(v['os'])}, armure {h.p(v['armure'])}")
    table(roi, ("fond", "bloc", "rate"), ("os", "tas", "sur"), (2, 7))
