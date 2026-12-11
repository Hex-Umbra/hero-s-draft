"""Les valeurs du tier 4 sur les formules de la vague 7, hors du jeu, lues dans assets/data/encounters.json.

    python valeurs_tier4.py

Reprend EncounterRulesData.coefficientAt (le m de l'acte), EncounterSystem (le nœud, le ratio d'attaque, le poids
du champion, le decalage d'acte de tier de l'elite) et EnemyInstance._byFamily (PV, attaque, amortie, douce).
Les arrondis sont ceux de Dart (la demie vers le haut). C'est un calcul de maquette, pas le jeu.
"""
import json
import math
import os

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
R = json.load(open(os.path.join(REPO, "assets", "data", "encounters.json"), encoding="utf-8"))
OPEN = R["tiers"]["openingActs"]


def rnd(x):
    return math.floor(x + 0.5)


def open_tiers(a):
    return 1 + sum(1 for o in OPEN if o <= a)


def m_act(act):
    c = R["coefficient"]
    m = c["start"]
    for a in range(2, act + 1):
        m += c["slope"] * c["slopeFactor"] ** (open_tiers(a) - 1)
    return m


def node(act, kind="normal", champion=False):
    """(m, m d'attaque, k d'un ennemi du tier 1 et du tier 4)."""
    m = m_act(act) * R["nodeMultipliers"][kind] * (R["champion"]["weight"] if champion else 1)
    ma = m * R["attackRatios"][kind]
    tier_act = act + R["tiers"]["nodeActOffsets"][kind]
    k = {t: max(0, open_tiers(tier_act) - t) for t in (1, 2, 3, 4)}
    return m, ma, k


def hp(v, m):
    return max(1, rnd(v * m * R["hpBonus"]["ratio"] + (1 - R["hpBonus"]["ratio"]) * v))


def atk(v, ma):
    return max(1, rnd(v * ma))


def damped(v, m):
    return max(1, rnd(v * m ** R["damping"]["exponent"]))


CASES = [("Combat, acte 16", 16, "normal", False), ("Élite, acte 16", 16, "elite", False),
         ("Champion, acte 16", 16, "elite", True), ("Combat, acte 20", 20, "normal", False),
         ("Combat, acte 21", 21, "normal", False)]

if __name__ == "__main__":
    print("m par acte :", {a: round(m_act(a), 2) for a in (1, 5, 6, 10, 11, 15, 16, 20, 21, 25)})
    for label, act, kind, ch in CASES:
        m, ma, k = node(act, kind, ch)
        print(f"{label}: m {m:.2f}, attaque {ma:.2f}, k tier1 {k[1]} tier3 {k[3]} tier4 {k[4]}")


# --- les valeurs recommandees du tier 4, a l'acte 1 (m = 1) ---------------------------------------------------------
# chaque intention : (nom, [(genre, valeur)]) ; genre : atk, pierce, burn, freeze, shock, vuln, weak, heal, might
TIER4 = {
    "Élémentaire de feu": (56, 10, [("Poing ardent", [("atk", 12), ("burn", 2)]), ("Brasier", [("atk", 16), ("burn", 2)])]),
    "Élémentaire de givre": (70, 10, [("Poing de givre", [("atk", 10), ("freeze", 5)]), ("Avalanche", [("atk", 14), ("freeze", 5)])]),
    "Élémentaire de foudre": (48, 15, [("Éclair", [("atk", 14), ("shock", 4)]), ("Décharge", [("atk", 10), ("shock", 4)])]),
    "Chevalier spectral": (60, 15, [("Frappe spectrale", [("pierce", 12)]), ("Fauche spectrale", [("pierce", 16)])]),
    "Chaman orc": (42, 10, [("Soin", [("heal", 12)]), ("Renfort", [("might", 2)]), ("Coup de bâton", [("atk", 9)])]),
    "Docteur de la peste": (46, 10, [("Miasme", [("atk", 10), ("vuln", 1), ("weak", 1)]), ("Canne", [("atk", 13)])]),
}
WORD = dict(burn="Feu", freeze="Gel", shock="Foudre", vuln="Vulnérable", weak="Faiblesse")


def effective(kind, v, m, ma, k):
    if kind in ("atk", "pierce"):
        return atk(v, ma)
    if kind in ("heal",):
        return hp(v, m)
    if kind == "might":
        return atk(v, ma)          # la recommandation de Q3 : la Puissance donnee a un allie suit l'attaque
    if kind == "burn":
        return damped(v, m)
    if kind in ("freeze", "shock"):
        return v + k
    return v                        # Vulnerable et Faiblesse : la valeur ecrite, la duree + k


def intent_text(intents, m=1.0, ma=1.0, k=0):
    parts = []
    for name, effects in intents:
        bits = []
        for kind, v in effects:
            e = effective(kind, v, m, ma, k)
            if kind == "atk":
                bits.append(f"{name} {e}")
            elif kind == "pierce":
                bits.append(f"{name} {e}, perçante")
            elif kind == "heal":
                bits.append(f"Soin {e} à un allié")
            elif kind == "might":
                bits.append(f"Puissance +{e} à un allié")
            elif kind in ("vuln", "weak"):
                bits.append(f"{WORD[kind]} {e} ({2 + k} tours)")
            else:
                bits.append(f"{WORD[kind]} {e}")
        parts.append(" + ".join(bits))
    return " ; ".join(parts)


def table_rows():
    m, ma, k = node(16)
    rows = []
    for name, (pv, crit, intents) in TIER4.items():
        rows.append((name, pv, crit, intent_text(intents), hp(pv, m), intent_text(intents, m, ma, k[4])))
    return rows


def dose_rows():
    out = []
    for label, act, kind, ch in CASES[:3] + CASES[4:]:
        m, ma, k = node(act, kind, ch)
        out.append((label, damped(1, m), damped(2, m), 2 + k[1], 2 + k[4], 5 + k[4], 1 + k[1], 1 + k[4], 4 + k[4]))
    return out
