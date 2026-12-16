"""Les valeurs de depart des trois boss, jugees sur B209 (usure 25-50 %) et B212 (pic 25-50 %). Hors du jeu.

    python valeurs_boss.py

Le boss suit B307 : PV et Armure x m^2, attaque et Poison x racine(m), ecrits pour l'acte 1. m vient du jeu.
Le heros : degats, PV max et Armure par tour lisses sur les journaux de parties (force_par_acte.py) ; tout en attaque,
il frappe 1/0,85 fois plus fort et n'a pas d'Armure ; tout en defense, il gagne GUARD. D'habitude il attaque a 85 %,
et a 50 % quand les coups annonces depassent 20 % de ses PV max. Ce qui n'est pas compte : le
Gel, le Feu et la Foudre sur le heros, les critiques, le hasard de la main, le soin, la riposte des slimes.
Chaque ligne donne, par facon de jouer : tours, usure (PV perdus / PV max), pic (plus gros tour ennemi avant
l'Armure / PV max).
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "2026-12-10_vague_8_prerequis"))
from valeurs_tier4 import m_act, rnd  # noqa: E402

DMG, GUARD, ACTS = 22, 18, (1, 3, 5, 8)
HP_EXP, ATTACK_EXP = 2, 0.5        # B307 : les deux reglages de la courbe des boss

# Les valeurs a l'acte 1. "petits" multiplie les PV et l'attaque des petits, lus dans leur fiche du jeu.
MERE = dict(pv=120, toile=6, venin=12, poison=1, furie=24, nid=10, petits=(2.0, 3.0))
ROI = dict(pv=100, coup=10, royal=26, petits=(0.6, 1.5))
SEIGNEUR = dict(pv=110, griffes=4, ecorce=24, ramure=28, frappe=10)
SPIDER, SLIMES = (24, 2, 1), ((23, 4), (23, 3), (23, 3))      # PV, attaque, Poison ; orage, givre, braise


class Hero:
    def __init__(self, act, dmg=1.0):
        m = m_act(act)
        self.k, self.a = m ** HP_EXP, m ** ATTACK_EXP
        self.dmg, self.max = DMG * m ** 2.27 * dmg, 90 * m ** 0.3
        self.guard = GUARD * m ** 1.2

    def hp(self, v):
        return rnd(v * self.k)

    def at(self, v):
        return rnd(v * self.a)


class Log:
    def __init__(self, hero):
        self.h, self.lost, self.peak, self.poison = hero, 0, 0, []

    def poisoned(self):
        self.lost += sum(v for v, _ in self.poison)
        self.poison = [(v, n - 1) for v, n in self.poison if n > 1]

    def blow(self, amount, block):
        self.peak = max(self.peak, amount)
        self.lost += max(0, amount - block)

    def out(self, turn):
        return turn, self.lost / self.h.max, self.peak / self.h.max


def spend(adds, left, worth=lambda a: True):
    for a in adds:
        if worth(a):
            hit = min(left, a["pv"])
            a["pv"] -= hit
            left -= hit
    adds[:] = [a for a in adds if a["pv"] > 0]
    return left


def stance(h, coming):
    """Les degats du heros et ce qu'il bloque : il se protege davantage quand un gros coup est annonce."""
    share = 0.5 if coming > 0.2 * h.max else 0.85
    return h.dmg * share / 0.85, h.guard * (1 - share)


def mere(h, play, v=MERE, limit=40):
    """play : "mere" d'abord ; "petits" d'abord ; "festin" : les petits a partir de 70 % de ses PV, elle sinon."""
    full = pv = h.hp(v["pv"])
    nest = h.hp(v["nid"])
    log, adds, step, weak, done, state, intent = Log(h), [], 0, False, False, None, "ponte"
    path = "-"
    for turn in range(1, limit):
        log.poisoned()
        coming = h.at(v[intent]) if intent in ("toile", "venin", "furie") and pv > 0 else 0
        left, block = stance(h, coming + sum(a.get("atk", 0) for a in adds))
        left, weak = left * (0.75 if weak else 1), False
        clean = play == "petits" or (play == "festin" and not (done and path != "-") and pv < full * 0.7)
        if clean or pv <= 0:
            adds.sort(key=lambda a: a.get("wait", 0))
            left = spend(adds, left)
        hit = min(left, max(0, pv))
        pv -= hit
        if pv <= 0:
            spend(adds, left - hit)
            if not adds:
                return log.out(turn) + (path,)
        if not done and 0 < pv < full / 2:
            done, state = True, "faim" if adds else "colere"
        blow = 0
        if pv > 0:
            if intent == "ponte" and len(adds) < 2:
                adds.append(dict(pv=nest, wait=3))
            elif intent == "toile":
                blow, weak = h.at(v["toile"]), True
            elif intent in ("venin", "furie"):
                blow = h.at(v[intent])
                log.poison.append((h.at(v["poison"]), 3))
            elif intent == "festin":
                if adds:
                    prey = max(adds, key=lambda a: (a.get("atk", 0), a["pv"]))
                    adds = [a for a in adds if a is not prey]
                    pv, path = min(full, pv + prey["pv"]), "festin"
                else:
                    state, path = "colere", "tour perdu"
        for a in adds:
            if "wait" in a:
                a["wait"] -= 1
                if a["wait"] == 0:
                    part = 1.0 if a["pv"] >= nest * 0.67 else 0.8 if a["pv"] >= nest * 0.34 else 0.6
                    a.clear()
                    a.update(pv=h.hp(SPIDER[0] * v["petits"][0] * part), atk=h.at(SPIDER[1] * v["petits"][1] * part))
            else:
                blow += a["atk"]
                log.poison.append((h.at(SPIDER[2]), 3))
        log.blow(blow, block)
        if state == "faim" and not adds:
            state = "colere"
        if state:
            intent = "festin" if state == "faim" else "furie"
            path = "colere" if state == "colere" and path == "-" else path
            state, step = None, 2
            continue
        step = (step + 1) % 3
        if step == 0 and len(adds) >= 2:
            step = 1
        intent = ("ponte", "toile", "venin")[step]
    return log.out(limit) + (path,)


def roi(h, play, v=ROI, limit=40):
    """play : "roi" d'abord ; "slimes" d'abord."""
    full = pv = h.hp(v["pv"])
    log, adds, cut, beat = Log(h), [], 0, 0
    for turn in range(1, limit):
        coming = h.at(v["coup"]) if cut < 3 else h.at(v["royal"]) if beat % 2 else 0
        left, block = stance(h, (coming if pv > 0 else 0) + sum(a["atk"] for a in adds))
        if play == "slimes" or pv <= 0:
            left = spend(adds, left)
        hit = min(left, max(0, pv))
        pv -= hit
        if pv <= 0:
            spend(adds, left - hit)
            if not adds:
                return log.out(turn) + ("-",)
        blow = sum(a["atk"] for a in adds)
        before = cut
        while pv > 0 and cut < 3 and pv < full * (0.75, 0.5, 0.25)[cut]:
            s = SLIMES[cut]
            adds.append(dict(pv=h.hp(s[0] * v["petits"][0]), atk=h.at(s[1] * v["petits"][1])))
            cut += 1
        if pv > 0:
            if before < 3:
                blow += h.at(v["coup"])         # l'action annoncee se joue (B189)
            else:
                beat += 1
                blow += h.at(v["royal"]) if beat % 2 == 0 else 0
        log.blow(blow, block)
    return log.out(limit) + ("-",)


def seigneur(h, play, v=SEIGNEUR, limit=40):
    """play : "brise" si possible, sinon se protege ; "bloc", se protege ; "ignore", joue comme d'habitude."""
    full = pv = h.hp(v["pv"])
    bark, log, armor, step, two, broken = h.hp(v["ecorce"]), Log(h), 0, 0, False, 0
    names = ("griffes", "ecorce", "ramure")
    for turn in range(1, limit):
        share = 0.85
        if armor and play != "ignore":
            share = 1.0 if play == "brise" and h.dmg / 0.85 >= armor else 0.0
        elif names[step] == "griffes" and 3 * h.at(v["griffes"]) > 0.2 * h.max:
            share = 0.5
        hit, block = h.dmg * share / 0.85, h.guard * (1 - share)
        cancelled = armor > 0 and hit >= armor
        pv -= max(0, hit - armor)
        armor = 0
        if pv <= 0:
            return log.out(turn) + (f"{broken} brisees",)
        act = names[step]
        blow = {"griffes": 3 * h.at(v["griffes"]), "ecorce": 0, "frappe": h.at(v["frappe"]), "ramure": h.at(v["ramure"])}[act]
        if act in ("ecorce", "frappe"):
            armor = bark
        if act == "ramure" and cancelled:
            blow, broken = 0, broken + 1
        log.blow(blow, block)
        step = (step + 1) % len(names)
        if not two and pv < full / 2 and not armor:
            two, step, names = True, 0, ("frappe", "ramure")
    return log.out(limit) + (f"{broken} brisees",)


BOSSES = (("Mere", mere, ("mere", "festin", "petits")), ("Roi", roi, ("roi", "slimes")),
          ("Seigneur", seigneur, ("brise", "bloc", "ignore")))

if __name__ == "__main__":
    for name, fight, plays in BOSSES:
        print("---", name)
        for act in ACTS:
            for level, word in ((0.75, "faible"), (1.0, "moyen"), (1.35, "fort")):
                h = Hero(act, level)
                print(f"acte {act} {word:6}: " + " | ".join(
                    "%s %2d t, usure %3d %%, pic %2d %% %s" % ((p,) + (lambda r: (r[0], round(r[1] * 100), round(r[2] * 100), r[3]))(fight(h, p)))
                    for p in plays))
