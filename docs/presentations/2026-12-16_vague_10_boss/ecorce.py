"""L'ecorce du Seigneur cornu. Modele grossier, pas le jeu.

    python ecorce.py

Cycle : Griffes (3 x 4), Ecorce (Armure, sans frapper), Ramure (un gros coup, annule si l'ecorce est brisee avant).
L'Armure protege un seul tour du heros (B168). Le heros a un tour de [A] degats ou [B] d'Armure, qu'il partage ; hors de
l'ecorce, 70 % en attaque. Face a l'ecorce : "brise", tout en attaque si ca suffit, sinon tout en defense ; "bloc", tout
en defense ; "ignore", son partage habituel.
Phase 2, sous 50 % : "aucune" ; "serre", plus de Griffes, et l'Ecorce frappe aussi (8) ; "a vif", plus d'ecorce, il
subit 25 % de plus et frappe a 16 a chaque tour.
"""
PV, BARK, BLOW = 130, 24, 28


def fight(phase, play, A, B, bark=BARK, limit=40):
    pv, armor, step, hurt, worst, broken, two = PV, 0, 0, 0, 0, 0, False
    names = ["griffes", "ecorce", "ramure"]
    for turn in range(1, limit):
        share = 0.7
        if armor and play != "ignore":
            share = 1.0 if play == "brise" and A >= armor else 0.0
        hit, block = A * share, B * (1 - share)
        if two and phase == "a vif":
            hit *= 1.25
        cancelled = armor > 0 and hit >= armor
        pv -= max(0, hit - armor)
        armor = 0
        if pv <= 0:
            return turn, round(hurt), worst, broken
        act = names[step]
        blow = {"griffes": 12, "ecorce": 0, "coup": 8, "ramure": BLOW, "vif": 16}[act]
        if act in ("ecorce", "coup"):
            armor = bark
        if act == "ramure" and cancelled:
            blow, broken = 0, broken + 1
        worst, hurt = max(worst, blow), hurt + max(0, blow - block)
        step = (step + 1) % len(names)
        if not two and pv < PV / 2 and phase != "aucune" and not armor:
            two, step = True, 0
            names = ["coup", "ramure"] if phase == "serre" else ["vif"]
    return limit, round(hurt), worst, broken


if __name__ == "__main__":
    for phase in ("aucune", "serre", "a vif"):
        for A, B in ((20, 18), (28, 22), (38, 28)):
            print(f"{phase:7} attaque {A} defense {B} : " + " | ".join(
                "%s %2d tours -%3d PV, %d brisees" % ((p,) + tuple(fight(phase, p, A, B)[i] for i in (0, 1, 3)))
                for p in ("brise", "bloc", "ignore")))
