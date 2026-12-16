"""Ce que fait la colere apres un Festin manque. Modele grossier (celui de festin_colere.py), pas le jeu.

    python colere_apres.py

Le Repas se choisit a l'annonce : un petit vivant, Festin ; aucun, Morsure furieuse. Si tous ses petits meurent avant,
la Mere perd son tour, puis : "rien" ; "morsure", elle annonce aussitot la Morsure furieuse, puis reprend son cycle ;
"force", +[gain] degats a toutes ses attaques jusqu'a la fin du combat, cumulables.
Joueurs : "mere", jamais les petits ; "petits", toujours eux d'abord ; "repas", les petits au seul tour du Festin.
"""
from rythme_mere import MERE, NID, PART, SPIDER


def fight(target, D, P, anger, fury=20, gain=3, limit=40):
    mere, adds, pois, hurt, step, two = MERE, [], [], 0, 0, False
    intent, weak, prey, rage, worst, lost, healed = "ponte", False, None, 0, 0, 0, 0
    for turn in range(1, limit):
        taken = sum(v for v, _ in pois)
        pois = [(v, n - 1) for v, n in pois if n > 1]
        left, weak = (D * 3 // 4 if weak else D), False
        order = sorted(adds, key=lambda a: (a is not prey, a["wait"] if a["nest"] else -1))
        for a in order:
            if mere > 0 and (target == "mere" or (target == "repas" and a is not prey)):
                continue
            hit = min(left, a["pv"])
            a["pv"] -= hit
            left -= hit
        adds = [a for a in adds if a["pv"] > 0]
        mere -= left
        if mere <= 0 and not adds:
            return turn, hurt + taken, worst, lost, healed
        blow, angry = 0, False
        if mere > 0:
            if intent == "ponte" and len(adds) < 2:
                adds.append(dict(nest=True, pv=NID, wait=3, atk=0))
            elif intent == "toile":
                blow, weak = 6 + rage, True
            elif intent in ("venin", "furie"):
                blow = (14 if intent == "venin" else fury) + rage
                pois.append((2, 3))
            elif intent == "festin":
                if adds:
                    # la proie morte est remplacee par une autre (B239) ; sans aucun petit, le tour est perdu
                    if not any(a is prey for a in adds):
                        prey = max(adds, key=lambda a: (a["atk"], a["pv"]))
                    adds = [a for a in adds if a is not prey]
                    back = min(prey["pv"], MERE - mere)
                    mere, healed = mere + back, healed + back
                else:
                    lost, angry = lost + 1, True
                    rage += gain if anger == "force" else 0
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
        two, prey = two or 0 < mere < MERE / 2, None
        if angry and anger == "morsure":
            intent = "furie"
            continue
        step = (step + 1) % 3
        if step == 0 and len(adds) >= 2:
            step = 1
        intent = ("ponte", "toile", "repas" if two else "venin")[step]
        if intent == "repas":
            prey = max(adds, key=lambda a: (a["atk"], a["pv"])) if adds else None
            intent = "festin" if prey else "furie"
    return limit, hurt, worst, lost, healed


if __name__ == "__main__":
    for anger in ("rien", "morsure", "force"):
        print("\n--- apres un Festin manque :", anger)
        for D, P in ((18, 5), (24, 6), (30, 8)):
            print(f"D {D} P {P} : " + " | ".join("%s %2d tours -%3d PV, pire %2d, perdus %d, soin %3d" % ((tg,) + fight(tg, D, P, anger))
                                                 for tg in ("mere", "repas", "petits")))
