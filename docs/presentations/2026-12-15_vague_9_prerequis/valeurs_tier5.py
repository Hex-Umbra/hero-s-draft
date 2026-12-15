"""Les valeurs du tier 5 sur les formules de la vague 7, hors du jeu, lues dans assets/data/encounters.json.

    python valeurs_tier5.py

Reprend valeurs_tier4.py (le m de l'acte, le noeud, les familles d'effets) et y ajoute les tirages par tier
(EncounterSystem : le fondu et le vieillissement de B231) et les places (B230). C'est un calcul de maquette, pas le jeu.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-10_vague_8_prerequis"))
import valeurs_tier4 as v4  # noqa: E402

# (nom, PV, critique, [(intention, [(genre, valeur)], coups)]) a m = 1 ; genre "mark" : la marque, famille attaque
TIER5 = {
    "Liche": (62, 10, [("Égide d'os", [("armor", 16)], 1), ("Trait funèbre", [("atk", 22)], 1),
                       ("Soin", [("heal", 12)], 1), ("Lance d'âme", [("pierce", 16)], 1)]),
    "Bourreau": (100, 10, [("Hache levée", [], 1), ("Exécution", [("atk", 30)], 1)]),
    "Cavalier": (60, 15, [("Marque", [("mark", 18)], 1), ("Charge", [("atk", 15)], 1)]),
    "Golem": (66, 10, [("Paume de feu", [("atk", 14), ("burn", 2)], 1), ("Paume de givre", [("atk", 14), ("freeze", 6)], 1),
                       ("Paume d'orage", [("atk", 14), ("shock", 5)], 1), ("Méditation", [("armor", 16)], 1)]),
    "Démon, à genoux": (72, 15, [("Coup de chaîne", [("atk", 10)], 1)]),
    "Démon, debout": (72, 15, [("Coup de cornes", [("atk", 15)], 1)]),
    "Démon, déchaîné": (72, 15, [("Griffes", [("atk", 11)], 2), ("Ruée", [("atk", 24)], 1)]),
}


def weight(tier, act):
    """B231 : 0 a l'ouverture - 1, la moitie a l'ouverture, plein ensuite ; -10 % par acte apres huit actes, plancher."""
    c = v4.R["tiers"]["weightCurve"]
    open_act = 1 if tier == 1 else v4.OPEN[tier - 2]
    if act < open_act:
        return 0.0
    if tier > 1 and act == open_act:
        return 0.5
    late = act - open_act - c["decayAfterActs"]
    return max(c["floor"], c["decay"] ** late) if late > 0 else 1.0


def share(tier, act):
    return weight(tier, act) / sum(weight(t, act) for t in range(1, 6))


def places(act):
    p = v4.R["places"]
    hi = 1 + (act - 1) // p["maxEvery"]
    return min(hi, 1 + (act - 1) // p["minEvery"]), hi


def eff(kind, v, m, ma):
    if kind in ("atk", "pierce", "mark"):
        return v4.atk(v, ma)
    if kind in ("heal", "armor"):
        return v4.hp(v, m)
    if kind == "burn":
        return v4.damped(v, m)
    return v      # Gel et Foudre : k = 0 tant que le tier 5 est le dernier ouvert


if __name__ == "__main__":
    print("tirage du tier 5 :", {a: round(share(5, a) * 100, 1) for a in (18, 19, 21, 22, 25)}, "| tier 4 a 16, 17 (controle) :",
          round(share(4, 16) * 100, 1), round(share(4, 17) * 100, 1))
    for a in (16, 18, 21, 22, 25):
        lo, hi = places(a)
        print(f"acte {a} : places {lo} a {hi}, moyenne {(lo + hi) / 2}, tiers 5 attendus {(lo + hi) / 2 * share(5, a):.1f}")
    cases = [("Élite, acte 18", 18, "elite", False), ("Champion, acte 18", 18, "elite", True), ("Combat, acte 21", 21, "normal", False),
             ("Élite, acte 21", 21, "elite", False), ("Champion, acte 21", 21, "elite", True), ("Combat, acte 25", 25, "normal", False)]
    for label, act, kind, ch in cases:
        m, ma, _ = v4.node(act, kind, ch)
        print(f"\n{label} : m {m:.1f}, attaque {ma:.1f}")
        for name, (pv, crit, intents) in TIER5.items():
            print("  ", name, v4.hp(pv, m), "PV |", " ; ".join(
                f"{n} " + " + ".join(f"{g} {eff(g, v, m, ma)}" + (f"×{h}" if h > 1 else "") for g, v in fx) for n, fx, h in intents))
    pv4 = [x[0] for x in v4.TIER4.values()]
    pv5 = [62, 100, 60, 66, 72]
    print("\nPV moyens : tier 4", sum(pv4) / 6, "tier 5", sum(pv5) / 5, "ratio", sum(pv5) / 5 / (sum(pv4) / 6))

    def per_turn(intents):
        return sum(v * h for _, fx, h in intents for g, v in fx if g in ("atk", "pierce", "mark")) / len(intents)

    t4 = {n: per_turn([(i, fx, 1) for i, fx in x[2]]) for n, x in v4.TIER4.items() if n != "Chaman orc"}
    t5 = {n: per_turn(x[2]) for n, x in TIER5.items()}
    print("degats par tour, tier 4 sans le Chaman :", {k: round(v, 1) for k, v in t4.items()}, round(sum(t4.values()) / 5, 1))
    demon = sum(t5[k] for k in t5 if k.startswith("Démon")) / 3
    rest = [t5[k] for k in t5 if not k.startswith("Démon")]
    print("degats par tour, tier 5 :", {k: round(v, 1) for k, v in t5.items()}, round((sum(rest) + demon) / 5, 1))
    print("Feu a l'acte 21 : slime 1 ->", v4.damped(1, 19), "; elementaire et golem 2 ->", v4.damped(2, 19), "; 3 ->", v4.damped(3, 19))
