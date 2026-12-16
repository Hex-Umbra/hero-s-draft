"""Le meme modele grossier que rythme_mere.py, avec une phase 2 sous 50 % des PV. Ce n'est pas le jeu.

    python phase2_mere.py

Phases : "aucune" ; "colere" : toutes les Couvees eclosent au passage, elle ne pond plus, +2 de Puissance par petit
vivant, Toile puis Morsure ; "ponte" : elle pond deux Couvees a la fois, trois petits au plus ; "festin" : elle mange
une Couvee (ou un petit) et rend 24 PV a la place de la Ponte, quand il y en a une.
Cibles : "mere", "oeufs" comme avant ; "net" : casse les oeufs seulement juste avant de passer le seuil.
"""
from rythme_mere import MERE, NID, PART, SPIDER


def fight(phase, target, D, P, limit=40):
    mere, adds, pois, hurt, step, two, worst = MERE, [], [], 0, 0, False, 0
    intent, weak = "ponte", False
    for turn in range(1, limit):
        taken = sum(v for v, _ in pois)
        pois = [(v, n - 1) for v, n in pois if n > 1]
        left, weak = (D * 3 // 4 if weak else D), False
        near = not two and 0 < mere - left < MERE / 2 + left
        for a in sorted(adds, key=lambda a: a["wait"] if a["nest"] else -1):
            if mere > 0 and (target == "mere" or (target == "net" and not (near and a["nest"]))):
                continue
            hit = min(left, a["pv"])
            a["pv"] -= hit
            left -= hit
        adds = [a for a in adds if a["pv"] > 0]
        mere -= left
        if mere <= 0 and not adds:
            return turn, hurt + taken, worst
        if phase != "aucune" and not two and 0 < mere < MERE / 2:
            two = True
            if phase == "colere":
                for a in adds:
                    if a["nest"]:
                        pv, atk = SPIDER[PART(a["pv"])]
                        a.update(nest=False, pv=pv, atk=atk, fresh=True)
        cap = 3 if two and phase == "ponte" else 2
        blow = 0
        if mere > 0:
            if intent == "ponte":
                for _ in range(2 if two and phase == "ponte" else 1):
                    if len(adds) < cap:
                        adds.append(dict(nest=True, pv=NID, wait=3))
            elif intent == "festin":
                if adds:
                    adds.pop(0)
                    mere = min(MERE, mere + 24)
            else:
                blow += 6 if intent == "toile" else 14
                if two and phase == "colere":
                    blow += 2 * len(adds)
                weak = intent == "toile"
                if intent == "venin":
                    pois.append((2, 3))
        for a in adds:
            if a.pop("fresh", False):
                continue
            if a["nest"]:
                a["wait"] -= 1
                if a["wait"] == 0:
                    pv, atk = SPIDER[PART(a["pv"])]
                    a.update(nest=False, pv=pv, atk=atk)
            else:
                blow += a["atk"]
                pois.append((1, 3))
        taken += max(0, blow - P)
        worst = max(worst, blow)
        hurt += taken
        names = ["ponte", "toile", "venin"]
        if two and phase == "colere":
            names = ["toile", "venin"]
        if two and phase == "festin" and adds:
            names[0] = "festin"
        step = (step + 1) % len(names)
        if names[step] == "ponte" and len(adds) >= cap:
            step += 1
        intent = names[step]
    return limit, hurt, worst


if __name__ == "__main__":
    for phase in ("aucune", "colere", "ponte", "festin"):
        for D, P in ((18, 5), (24, 6), (30, 8)):
            print(f"{phase:8} D {D} P {P} : " + "  ".join("%s %2d tours -%3d PV (pire tour %2d)" % ((tg,) + fight(phase, tg, D, P))
                                                           for tg in ("mere", "net", "oeufs")))
