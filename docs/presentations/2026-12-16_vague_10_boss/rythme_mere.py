"""Un modele grossier du combat contre la Mere, pour comparer deux rythmes de ponte. Ce n'est pas le jeu.

    python rythme_mere.py

Le heros inflige D degats par tour et pare P degats par tour (constants). Valeurs d'exemple au boss de l'acte 1.
Cibles : "mere" ne touche jamais aux oeufs ; "oeufs" casse tout avant la Mere ; "affaiblir" descend une Couvee sous
34 % puis revient a la Mere. Le Poison est compte en degats directs, non pares : value par tour, duree 3.
"""
MERE, NID = 120, 28
PART = lambda pv: 1.0 if pv * 100 >= 67 * NID else 0.8 if pv * 100 >= 34 * NID else 0.6
SPIDER = {1.0: (48, 4), 0.8: (38, 3), 0.6: (29, 2)}


def fight(rhythm, target, D, P, spider=SPIDER, ends_with_boss=False, web=False):
    """[ends_with_boss] : la mort de la Mere finit le combat ; sinon, comme le jeu d'aujourd'hui, il faut tout tuer."""
    mere, adds, pois, hurt, step, acts = MERE, [], [], 0, 0, 0
    intent, weak = "ponte", False
    names = ("ponte", "toile", "venin") if web else ("ponte", "morsure", "crochets")
    for turn in range(1, 40):
        hurt += sum(v for v, _ in pois)
        pois = [(v, n - 1) for v, n in pois if n > 1]
        left = D * 3 // 4 if weak else D
        weak = False
        for a in sorted(adds, key=lambda a: a["wait"] if a["nest"] else -1):
            if target == "mere" and mere > 0:
                break
            goal = 0 if target == "oeufs" or not a["nest"] or mere <= 0 else 9
            if target == "affaiblir" and not a["nest"] and mere > 0:
                continue
            hit = min(left, max(0, a["pv"] - goal))
            a["pv"] -= hit
            left -= hit
        adds = [a for a in adds if a["pv"] > 0]
        mere -= left
        if mere <= 0 and (ends_with_boss or not adds):
            return turn, hurt, acts, len(adds)
        blow = 0
        if mere <= 0:
            pass
        elif intent == "ponte" and len(adds) < 2:
            adds.append(dict(nest=True, pv=NID, wait=3))
        elif intent != "ponte":
            blow += {"morsure": 8, "crochets": 14, "toile": 6, "venin": 14}[intent]
            acts += 1
            weak = intent == "toile"
            if intent in ("morsure", "venin"):
                pois.append((2, 3))
        for a in adds:
            if a["nest"]:
                a["wait"] -= 1
                if a["wait"] == 0:
                    pv, atk = spider[PART(a["pv"])]
                    a.update(nest=False, pv=pv, atk=atk)
            else:
                blow += a["atk"]
                pois.append((1, 3))
        hurt += max(0, blow - P)
        if rhythm == "cycle":
            step = (step + 1) % 3
            if step == 0 and len(adds) >= 2:
                step = 1
            intent = names[step]
        else:
            if len(adds) < 2:
                intent = "ponte"
            else:
                step += 1
                intent = ("morsure", "crochets")[step % 2]
    return 40, hurt, acts, len(adds)


STRONG = {1.0: (72, 6), 0.8: (60, 5), 0.6: (48, 4)}      # l'option B de la force : 3 oeufs = une araignee ordinaire

if __name__ == "__main__":
    for ends in (False, True):
        print("\n--- la mort de la Mere", "finit le combat" if ends else "laisse ses petits (la regle d'aujourd'hui)")
        for name, spider in (("A, 5 oeufs = ordinaire", SPIDER), ("B, renforcee", STRONG)):
            for rhythm in ("cycle", "place libre"):
                for D, P in ((18, 5), (24, 6), (30, 8)):
                    cells = "  ".join("%s %2d tours -%3d PV" % ((tg,) + fight(rhythm, tg, D, P, spider, ends)[:2])
                                      for tg in ("mere", "affaiblir", "oeufs"))
                    print(f"{name:24} {rhythm:12} D {D} P {P} : {cells}")

    print("\n--- avec la Toile (Faiblesse 1 tour, le heros frappe 25 % moins fort), A, cycle, ses petits restent")
    for D, P in ((18, 5), (24, 6), (30, 8)):
        print(f"D {D} P {P} : " + "  ".join("%s %2d tours -%3d PV" % ((tg,) + fight("cycle", tg, D, P, web=True)[:2])
                                            for tg in ("mere", "affaiblir", "oeufs")))
