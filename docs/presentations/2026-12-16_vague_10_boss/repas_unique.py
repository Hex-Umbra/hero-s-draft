"""Le repas unique de la Mere, au passage sous 50 % de ses PV. Modele grossier, pas le jeu.

    python repas_unique.py

Au passage : un petit vivant, elle est affamee et annonce ensuite un Festin ; aucun, elle est en colere et annonce
ensuite la Morsure furieuse. Si tous ses petits meurent avant le Festin, elle perd son tour, puis colere. Apres, son
cycle reprend (Ponte, Toile, Morsure). [lasting] : la Morsure furieuse remplace la Morsure jusqu'a la fin.
Joueurs : "mere", jamais les petits ; "petits", toujours eux d'abord ; "repas", les petits au seul tour du Festin.
"""
from rythme_mere import MERE, NID, PART, SPIDER


def fight(target, D, P, lasting=False, fury=20, limit=40):
    mere, adds, pois, hurt, step, worst, healed = MERE, [], [], 0, 0, 0, 0
    intent, weak, state, done, path = "ponte", False, None, False, "-"
    for turn in range(1, limit):
        taken = sum(v for v, _ in pois)
        pois = [(v, n - 1) for v, n in pois if n > 1]
        left, weak = (D * 3 // 4 if weak else D), False
        for a in sorted(adds, key=lambda a: a["wait"] if a["nest"] else -1):
            if mere > 0 and (target == "mere" or (target == "repas" and intent != "festin")):
                continue
            hit = min(left, a["pv"])
            a["pv"] -= hit
            left -= hit
        adds = [a for a in adds if a["pv"] > 0]
        mere -= left
        if mere <= 0 and not adds:
            return turn, hurt + taken, worst, healed, path
        if not done and 0 < mere < MERE / 2:
            done, state = True, "faim" if adds else "colere"
        blow = 0
        if mere > 0:
            if intent == "ponte" and len(adds) < 2:
                adds.append(dict(nest=True, pv=NID, wait=3, atk=0))
            elif intent == "toile":
                blow, weak = 6, True
            elif intent in ("venin", "furie"):
                blow = 14 if intent == "venin" else fury
                pois.append((2, 3))
            elif intent == "festin":
                if adds:
                    prey = max(adds, key=lambda a: (a["atk"], a["pv"]))
                    adds = [a for a in adds if a is not prey]
                    healed = min(prey["pv"], MERE - mere)
                    mere, path = mere + healed, "festin"
                else:
                    state, path = "colere", "tour perdu"
        for a in adds:
            if a["nest"]:
                a["wait"] -= 1
                if a["wait"] == 0:
                    pv, atk = SPIDER[PART(a["pv"])]
                    a.update(nest=False, pv=pv, atk=atk)
            else:
                blow += a["atk"]
                pois.append((1, 3))
        taken += max(0, blow - P)
        worst, hurt = max(worst, blow), hurt + taken
        if state == "faim" and not adds:
            state = "colere"
        if state:
            intent = "festin" if state == "faim" else "furie"
            path = "colere" if state == "colere" and path == "-" else path
            angry = state == "colere"
            state = None
            lasts = lasting and angry
            venin = "furie" if lasts else "venin"
            continue
        step = (step + 1) % 3
        if step == 0 and len(adds) >= 2:
            step = 1
        intent = ("ponte", "toile", venin if done else "venin")[step]
    return limit, hurt, worst, healed, path


if __name__ == "__main__":
    for lasting in (False, True):
        print("\n--- la colere :", "jusqu'a la fin" if lasting else "une seule morsure")
        for D, P in ((18, 5), (24, 6), (30, 8)):
            print(f"D {D} P {P} : " + " | ".join("%s %2d tours -%3d PV, pire %2d, soin %2d, %s" % ((tg,) + fight(tg, D, P, lasting))
                                                 for tg in ("mere", "repas", "petits")))
