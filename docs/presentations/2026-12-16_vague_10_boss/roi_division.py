"""Le Roi des slimes qui se divise a 75, 50 et 25 % de ses PV. Modele grossier, pas le jeu.

    python roi_division.py

Il frappe a 10 ; un slime detache a 24 PV, frappe a 4 des le tour ennemi suivant. Les charges ne sont pas comptees.
La fin, sous 25 % : "simple", un coup a 10 par tour ; "elan", un tour d'elan puis un coup a 26 ; "rappel", il rappelle
un slime vivant et regagne ses PV, un tour sur deux, sinon un coup a 10.
Joueurs : "roi", lui d'abord ; "slimes", eux d'abord. Un coup qui franchit deux encoches detache deux slimes.
"""
ROI, SLIME, CUTS = 120, 24, (90, 60, 30)


def fight(end, target, D, P, limit=40):
    roi, adds, cut, hurt, worst, beat = ROI, [], 0, 0, 0, 0
    for turn in range(1, limit):
        left = D
        for who in (("roi", "slimes") if target == "roi" else ("slimes", "roi")):
            if who == "roi" and roi > 0:
                hit = min(left, roi)
                roi, left = roi - hit, left - hit
            elif who == "slimes":
                for a in adds:
                    hit = min(left, a[0])
                    a[0], left = a[0] - hit, left - hit
        adds = [a for a in adds if a[0] > 0]
        if roi <= 0 and not adds:
            return turn, hurt, worst
        blow = 4 * len(adds)
        while roi > 0 and cut < 3 and roi < CUTS[cut]:
            adds.append([SLIME])
            cut += 1
        if roi > 0:
            if cut < 3 or end == "simple":
                blow += 10
            else:
                beat += 1
                if end == "elan":
                    blow += 26 if beat % 2 == 0 else 0
                elif beat % 2 and adds:
                    roi += adds.pop(0)[0]
                else:
                    blow += 10
        worst, hurt = max(worst, blow), hurt + max(0, blow - P)
    return limit, hurt, worst


if __name__ == "__main__":
    for end in ("simple", "elan", "rappel"):
        for D, P in ((18, 5), (24, 6), (30, 8)):
            print(f"{end:7} D {D} P {P} : " + " | ".join("%s d'abord %2d tours -%3d PV, pire %2d" % ((tg,) + fight(end, tg, D, P))
                                                          for tg in ("roi", "slimes")))
