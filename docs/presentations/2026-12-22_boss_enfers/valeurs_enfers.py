"""Les valeurs de depart des trois boss des Enfers (M5), jugees sur les cibles du journal. Hors du jeu.

    python valeurs_enfers.py [actes]

Le heros et la courbe du boss sont ceux de valeurs_fossoyeur.py (M29 : m = (niveau + acte) / 2, PV et Armure x m^1,5,
coups x racine(m)). A l'acte 4, m = 3,5. Cibles d'un boss : 5 a 8 tours, usure et pic de 25 a 50 %. "fond" attaque a
85 %, "bloc" se protege a moitie quand le coup annonce depasse 20 % de ses PV max.
"""
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-19_fossoyeur_combat"))
from valeurs_fossoyeur import Heros, m_boss  # noqa: E402

TIRAGES = 1500
COUPS = 3
FORCES = ((0.75, "faible"), (1, "moyen"), (1.35, "fort"))
# Cerbere : tetes M (mord), H (hurle), V (veille). H et V alternent leur soutien et leur coup ; seules, elles frappent.
CERBERE = dict(pv=(24, 10, 10), mord=(4, 8), hurle=4, veille=4, puissance=2, armure=3, rage="puissance", plus=2, toujours=False)


def cerbere(h, jeu, ordre, R, v=CERBERE, zone=0.0, limite=40):
    """ordre : les tetes de la premiere visee a la derniere ; zone : part des degats portee par des cartes de zone."""
    noms = "MHV"
    pv = {n: h.p(x) for n, x in zip(noms, v["pv"])}
    arm = dict.fromkeys(noms, 0)
    puiss = dict.fromkeys(noms, 0)
    base = {"M": 0, "H": h.c(v["hurle"]), "V": h.c(v["veille"])}
    perdu = pic = 0
    coupee = {}

    def blesse(n, x):
        a = min(arm[n], x)
        arm[n] -= a
        pv[n] -= x - a
        if pv[n] <= 0 and n not in coupee:
            coupee[n] = tour
            for o in noms:
                if pv[o] > 0 and v["rage"] == "puissance":
                    puiss[o] += v["plus"]

    for tour in range(1, limite):
        def coup(n):
            vivantes = [o for o in noms if pv[o] > 0]
            if pv[n] <= 0 or (len(vivantes) > 1 and (n == "H" and (tour % 2 or v["toujours"]) or n == "V" and tour % 2 == 0)):
                return 0
            return ((h.c(v["mord"][(tour + 1) % 2]) if n == "M" else base[n]) + puiss[n]) * (2 if v["rage"] == "double" and len(vivantes) == 1 else 1)
        vient = sum(map(coup, noms))
        part = 0.5 if jeu == "bloc" and vient > 0.2 * h.max else 0.85
        total = h.dmg * part / 0.85 * R.uniform(0.75, 1.25)
        for _ in range(COUPS):
            if zone:
                for n in noms:
                    if pv[n] > 0:
                        blesse(n, total * zone / COUPS * 0.6)     # une carte de zone frappe a 60 % d'une carte seule
            cible = next((n for n in ordre if pv[n] > 0), None)
            if cible:
                blesse(cible, total * (1 - zone) / COUPS)
        if max(pv.values()) <= 0:
            break
        vient = sum(map(coup, noms))
        pic, perdu = max(pic, vient), perdu + max(0, vient - h.arm * (1 - part))
        vivantes = [n for n in noms if pv[n] > 0]
        arm = dict.fromkeys(noms, 0)
        if len(vivantes) > 1:
            for o in vivantes:
                if (tour % 2 or v["toujours"]) and "H" in vivantes and o != "H":
                    puiss[o] += v["puissance"]
                if tour % 2 == 0 and "V" in vivantes and o != "V":
                    arm[o] = h.p(v["armure"])
        if v["rage"] == "repousse":
            for n, t in list(coupee.items()):
                if tour - t >= 3 and len(vivantes):
                    pv[n] = h.p(v["pv"][noms.index(n)]) / 2
                    del coupee[n]
    return tour, 100 * perdu / h.max, 100 * pic / h.max


# Le Juge : tour impair, Attaques interdites et Maillet ; tour pair, Competences interdites et Sentence, + FAUTE par carte
# interdite jouee depuis la derniere. Sans aucune faute, acquitte="vuln" : il prend 2 Vulnerable pour les deux tours du
# heros qui suivent (degats x 1,5) ; "rien" : la Sentence ne tombe pas. phase : ce qui change sous 50 %.
JUGE = dict(pv=40, maillet=6, sentence=5, faute=2, phase="double", acquitte="vuln")


def main_du_tour(h, R):
    """La main : 5 cartes, Attaque a 60 %, 3 ou 4 jouees ; ce que valent une Attaque et une Competence."""
    att = sum(R.random() < 0.6 for _ in range(5))
    return att, 5 - att, R.choice((3, 4)), h.dmg / 0.85 / 3.5 * R.uniform(0.75, 1.25), h.arm / 3.5


def juge(h, jeu, facon, R, v=JUGE, limite=40):
    """facon : obeit ; triche, deux Attaques interdites au plus ; ignore. "bloc" joue deux Competences sous la Sentence."""
    plein = pv = h.p(v["pv"])
    fautes = perdu = pic = total = vuln = 0
    for tour in range(1, limite):
        att, comp, n, d, a = main_du_tour(h, R)
        bas = pv < plein / 2
        impair = tour % 2 == 1
        poids = h.c(v["faute"] * (2 if bas and v["phase"] == "double" else 1))
        if facon == "ignore":
            ja = min(att, n)
            jc = min(comp, n - ja)
        elif impair:
            ja = min(att, {"obeit": 0, "triche": 2}[facon])
            jc = min(comp, n - ja)
        else:
            jc = min(comp, 2) if jeu == "bloc" else 0
            ja = min(att, n - jc)
        pv -= ja * d * (1.5 if vuln else 1)
        vuln = max(0, vuln - 1)
        if pv <= 0:
            break
        f = ja + jc if bas and v["phase"] == "tout" else ja if impair else jc
        fautes, total = fautes + f, total + f
        vient = h.c(v["maillet"]) if impair else h.c(v["sentence"]) + fautes * poids
        if not impair and not fautes and v["acquitte"]:
            vuln = 2 if v["acquitte"] == "vuln" else 0
            if v["acquitte"] == "rien":
                vient = 0
        pic, perdu = max(pic, vient), perdu + max(0, vient - jc * a)
        if not impair and not (bas and v["phase"] == "garde"):
            fautes = 0
    return tour, 100 * perdu / h.max, 100 * pic / h.max, total


# Le Marchand : tours impairs, il offre un Contrat et donne un coup leger ; tours pairs, un gros coup. Un Contrat signe
# prend DETTE PV a la fin de chaque tour ennemi, a travers l'Armure. Les trois tournent : force (+20 % de degats par
# point de FORCE, une approximation de la Puissance : FORCE par coup, 3 coups par tour), mana (+1 mana, donc un tiers de
# jeu en plus), sang (rend SANG % des PV max). refus : "rien" ; "puissance", il gagne REFUS de Puissance ; "miroir", il
# prend le Contrat pour lui (Puissance, second petit coup, soin de SOIN % de ses PV max). Sous 50 % : MOITIE s'ajoute a
# la dette de chaque Contrat ; presse, il en offre un a chaque tour.
MARCHAND = dict(pv=54, offre=5, coup=8, dette=4, force=5, sang=15, soin=6, refus="miroir", gain=2, moitie=0, presse=True)


def marchand(h, jeu, facon, R, v=MARCHAND, limite=40):
    """facon : signe tout ; refuse tout ; tot, le premier seulement ; tard, sous 50 % seulement ; ou des noms, "force+mana"."""
    plein = pv = h.p(v["pv"])
    vie = h.max
    rang = puiss = dettes = perdu = pic = gros = force = mana = bis = signes = 0
    for tour in range(1, limite):
        leger = tour % 2 == 1
        offre = leger or v["presse"] and pv < plein / 2
        if offre:
            nom = ("force", "mana", "sang")[rang % 3]
            rang += 1
            oui = facon == "signe" or nom in facon.split("+") or facon == "tot" and tour == 1 or facon == "tard" and pv < plein / 2
            if oui:
                dettes, signes = dettes + 1, signes + 1
                if nom == "force":
                    force += v["force"]
                elif nom == "mana":
                    mana += 1
                else:
                    perdu = max(0, perdu - h.max * v["sang"] / 100)
        vient = h.c(v["offre"] if leger else v["coup"]) + puiss
        vient += (h.c(v["offre"]) + puiss) * bis if leger else 0
        part = 0.5 if jeu == "bloc" and vient > 0.12 * h.max else 0.85
        total = (h.dmg * part / 0.85 * R.uniform(0.75, 1.25) + 3 * force * part) * (1 + mana / 3)
        pv -= total
        if pv <= 0:
            break
        dette = h.c(v["dette"]) * dettes + (h.c(v["moitie"]) * dettes if pv < plein / 2 else 0)
        pic, perdu = max(pic, vient + dette), perdu + max(0, vient - h.arm * (1 - part) * (1 + mana / 3)) + dette
        if offre and not oui:
            if v["refus"] == "puissance":
                puiss += v["gain"]
            elif v["refus"] == "miroir":
                if nom == "force":
                    puiss += v["gain"]
                elif nom == "mana":
                    bis += 1
                else:
                    pv = min(plein, pv + plein * v["soin"] / 100)
    return tour, 100 * perdu / h.max, 100 * pic / h.max, signes


def moyenne(combat, h, jeu, cas, **k):
    R = random.Random(1)
    r = [combat(h, jeu, cas, R, **k) for _ in range(TIRAGES)]
    return [sum(c[i] for c in r) / TIRAGES for i in range(len(r[0]))]


def table(nom, combat, cas, actes=(4, 9), **k):
    for acte in actes:
        for force, mot in FORCES:
            h = Heros(acte, force)
            for x in cas:
                print(f"{nom} acte {acte} {mot:6} {x!s:>6} | " + " | ".join(
                    f"{jeu} {m[0]:4.1f} t, usure {m[1]:3.0f} %, pic {m[2]:3.0f} %" + "".join(f", {y:.1f}" for y in m[3:])
                    for jeu in ("fond", "bloc") for m in [moyenne(combat, h, jeu, x, **k)]))


def tout(acte):
    """Les tables d'un acte, pour les trois boss, aux valeurs retenues."""
    h = Heros(acte, 1)
    c, j, m = CERBERE, JUGE, MARCHAND
    print(f"\nacte {acte} : m {m_boss(acte)}, heros {h.dmg:.0f} degats par tour, {h.max:.0f} PV, Armure {h.arm:.0f} a pleine garde")
    print(f"Cerbere : PV {[h.p(x) for x in c['pv']]}, Mordeuse {[h.c(x) for x in c['mord']]}, Hurleuse {h.c(c['hurle'])}, "
          f"Veilleuse {h.c(c['veille'])}, Armure {h.p(c['armure'])}, hurlement +{c['puissance']}, rage +{c['plus']}")
    print(f"Juge : PV {h.p(j['pv'])}, Maillet {h.c(j['maillet'])}, Sentence {h.c(j['sentence'])}, + {h.c(j['faute'])} par faute, "
          f"+ {h.c(2 * j['faute'])} sous 50 %")
    print(f"Marchand : PV {h.p(m['pv'])}, {h.c(m['offre'])} puis {h.c(m['coup'])}, dette {h.c(m['dette'])} par Contrat et par tour, "
          f"force +{m['force']} (lui +{m['gain']}), sang {h.max * m['sang'] / 100:.0f} PV (lui {h.p(m['pv']) * m['soin'] / 100:.0f})")
    table("Cerbere", cerbere, ("VHM", "HVM", "MHV"), (acte,))
    table("Juge", juge, ("obeit", "triche", "ignore"), (acte,))
    table("Marchand", marchand, ("signe", "refuse", "tard", "force", "mana", "sang", "force+mana"), (acte,))


if __name__ == "__main__":
    for a in map(int, sys.argv[1:] or (4, 9)):
        tout(a)
