"""La phase 2 du proprietaire : le Festin tant qu'un petit vit, la Colere sinon. Modele grossier, pas le jeu.

    python festin_colere.py

Phase 1 : Ponte, Toile, Morsure. Phase 2, sous 50 % : Ponte (ou rien de plus, selon [lays]), Toile, puis le repas :
Festin (elle mange le petit le plus fort et regagne les PV qui lui restent), ou Colere (une morsure de [fury]).
[decide] : "annonce", choisi un tour avant, et la proie morte fait perdre le tour ; "action", choisi quand elle agit.
Joueurs : "mere", jamais les petits ; "petits", toujours eux d'abord ; "repas", les petits au seul tour du repas.
"""
from rythme_mere import MERE, NID, PART, SPIDER


def fight(target, D, P, lays=True, decide="action", fury=20, heal_cap=999, limit=40):
    mere, adds, pois, hurt, step, two, worst, healed = MERE, [], [], 0, 0, False, 0, 0
    intent, weak, feast = "ponte", False, False
    for turn in range(1, limit):
        taken = sum(v for v, _ in pois)
        pois = [(v, n - 1) for v, n in pois if n > 1]
        left, weak = (D * 3 // 4 if weak else D), False
        for a in sorted(adds, key=lambda a: a["wait"] if a["nest"] else -1):
            if mere > 0 and (target == "mere" or (target == "repas" and not (two and intent == "repas"))):
                continue
            hit = min(left, a["pv"])
            a["pv"] -= hit
            left -= hit
        adds = [a for a in adds if a["pv"] > 0]
        mere -= left
        if mere <= 0 and not adds:
            return turn, hurt + taken, worst, healed
        blow = 0
        if mere > 0:
            if intent == "ponte" and len(adds) < 2:
                adds.append(dict(nest=True, pv=NID, wait=3, atk=0))
            elif intent == "toile":
                blow, weak = 6, True
            elif intent == "venin":
                blow = 14
                pois.append((2, 3))
            elif intent == "repas":
                eats = feast if decide == "annonce" else bool(adds)
                if eats and adds:
                    prey = max(adds, key=lambda a: (a["atk"], a["pv"]))
                    adds.remove(prey)
                    gain = min(prey["pv"], MERE - mere, heal_cap)
                    mere, healed = mere + gain, healed + gain
                elif not eats:
                    blow = fury
                    pois.append((2, 3))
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
        two = two or 0 < mere < MERE / 2
        names = ["ponte", "toile", "repas" if two else "venin"]
        if two and not lays:
            names = ["toile", "repas"]
        step = (step + 1) % len(names)
        if names[step] == "ponte" and len(adds) >= 2:
            step += 1
        intent = names[step]
        feast = bool(adds)
    return limit, hurt, worst, healed


if __name__ == "__main__":
    for lays in (True, False):
        for decide in ("annonce", "action"):
            print("\n---", "elle pond toujours" if lays else "elle ne pond plus", "| choisi a l'" + decide)
            for D, P in ((18, 5), (24, 6), (30, 8)):
                print(f"D {D} P {P} : " + "  ".join("%s %2d tours -%3d PV (pire %2d, soin %3d)" % ((tg,) + fight(tg, D, P, lays, decide))
                                                     for tg in ("mere", "repas", "petits")))
