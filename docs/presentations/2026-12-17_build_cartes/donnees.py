"""Les données de la page « le build du Paladin, avec le nouvel art des cartes » (17/12/2026), lues dans le jeu.

Lit assets/data/ (les classes, leurs signatures, les passifs, les cartes neutres et les
cartes de lot) et réécrit, dans index.html, l'objet JavaScript placé entre les marqueurs
/*DONNEES*/ et /*FIN*/. Les textes et les valeurs de la maquette sont donc ceux du jeu.

    python docs/presentations/2026-12-17_build_cartes/donnees.py
"""
import json
import re
from pathlib import Path

ICI = Path(__file__).resolve().parent
DATA = ICI.parents[2] / "assets" / "data"
TRIGGERS = {
    "startOfTurn": "Début du tour", "endOfTurn": "Fin du tour", "onDamageTaken": "Quand votre Armure encaisse",
    "onAttackPlayed": "Quand vous jouez une Attaque", "onSkillPlayed": "Quand vous jouez une Compétence",
    "onDamagingCardPlayed": "Quand vous jouez une carte de dégâts", "onEnemyKilled": "Quand un ennemi est abattu",
    "onCardPlayed": "Quand vous jouez une carte", "onPowerPlayed": "Quand vous jouez un Pouvoir",
    "startOfCombat": "Début du combat", "startOfRun": "Début de la partie",
}


def lire(p: Path) -> dict:
    return json.loads(p.read_text(encoding="utf-8"))


def carte(p: Path) -> dict:
    d = lire(p)
    c = {"id": p.stem, "nom": d["name_fr"], "cout": d.get("cost"), "type": d["type"], "texte": d["description_fr"],
         "ordre": d.get("displayOrder", 999)}
    # L'image de la carte, dessinée par preparer_images.py : aux cinq raretés si elle a un art, sinon en commune.
    if (ICI / "img" / "cartes" / f"{p.stem}_commune.png").exists():
        c["art"] = [f"img/cartes/{p.stem}_{r}.png" for r in ("commune", "peu_commune", "rare", "epique", "legendaire")]
    elif (ICI / "img" / "cartes" / f"{p.stem}.png").exists():
        c["img"] = f"img/cartes/{p.stem}.png"
    return c


def signature(p: Path) -> dict:
    d = lire(p)
    # Une valeur se nomme par le type de son effet, ou par son statut pour apply_status ({might}).
    valeurs = {(e.get("statusId") if e["type"] == "apply_status" else e["type"]): e.get("value") for e in d.get("effects", [])}
    texte = re.sub(r"\{(\w+)\}", lambda m: str(valeurs.get(m.group(1), m.group(0))), d["description_fr"])
    if "{" in texte:
        raise SystemExit(f"signature {p.stem} : valeur introuvable dans {texte!r}")
    return {"nom": d["name_fr"], "cout": d["cost"], "recharge": d["cooldown"], "texte": texte}


def main() -> None:
    neutres = sorted((carte(p) for p in (DATA / "cards").glob("*.json") if lire(p)["type"] != "status"),
                     key=lambda c: (c["ordre"], c["nom"]))
    heros = {}
    for dossier in sorted((DATA / "classes").iterdir()):
        c = lire(dossier / "class.json")
        maitrise = c.get("mastery", 0)
        passifs = []
        for p in sorted((DATA / "passives").glob("*.json")):
            d = lire(p)
            if dossier.name not in d.get("classes", []):
                continue
            m = d.get("mastery")
            # À Maîtrise 0, la ligne dit ce qu'un point donnerait, « Maîtrise 0 au départ » (A8 de la spec du 02/12).
            effet = m["description_fr"].replace("{amount}", str(m["perPoint"] * (maitrise or 1))) if m else ""
            lot = sorted((carte(q) for q in (DATA / "cards" / p.stem).glob("*.json")), key=lambda x: (x["ordre"], x["nom"]))
            passifs.append({"id": p.stem, "nom": d["name_fr"], "quand": TRIGGERS.get(d["trigger"], d["trigger"]),
                            "texte": d["description_fr"], "maitrise": (f"Maîtrise {maitrise} : {effet}" if maitrise else f"Maîtrise 0 au départ : {effet}") if effet else "",
                            "ordre": d.get("displayOrder", 999), "lot": lot})
        passifs.sort(key=lambda x: x["ordre"])
        heros[dossier.name] = {
            "nom": c["name_fr"], "role": c["description_fr"],
            # La règle de heroStats (lib/game/systems/hero_selection.dart) : PV et Mana toujours, le reste s'il n'est pas nul.
            "stats": [["PV max", c["maxHp"]], ["Mana", c["maxMana"]]] + [
                [nom, v] for nom, v in (("Maîtrise", maitrise), ("Critique", f"{c['critChance']} %" if c.get("critChance") else 0),
                                        ("Chance", c.get("luck", 0))) if v],
            "signatures": [signature(DATA / "classes" / dossier.name / "skills" / f"{s}.json") for s in c.get("skills", [])],
            "passifs": passifs,
        }
    js = json.dumps({"heros": heros, "neutres": neutres}, ensure_ascii=False, indent=1)
    page = ICI / "index.html"
    s = page.read_text(encoding="utf-8")
    s2, n = re.subn(r"/\*DONNEES\*/.*?/\*FIN\*/", lambda _: "/*DONNEES*/" + js + "/*FIN*/", s, flags=re.S)
    if n != 1:
        raise SystemExit("marqueurs /*DONNEES*/ … /*FIN*/ introuvables dans index.html")
    # Les balises des images de cartes, en toutes lettres : le panneau de prévisualisation ne charge que les chemins écrits ainsi.
    chemins = sorted(p.relative_to(ICI).as_posix() for p in (ICI / "img" / "cartes").glob("*.png"))
    imgs = "{\n" + ",\n".join(f"    '{c}': '<img src=\"{c}\" alt=\"\">'" for c in chemins) + "\n  }"
    s2, n = re.subn(r"/\*IMAGES\*/.*?/\*FIN_IMAGES\*/", lambda _: "/*IMAGES*/" + imgs + "/*FIN_IMAGES*/", s2, flags=re.S)
    if n != 1:
        raise SystemExit("marqueurs /*IMAGES*/ et /*FIN_IMAGES*/ introuvables dans index.html")
    page.write_text(s2, encoding="utf-8")
    print({k: [p["nom"] + f" ({len(p['lot'])})" for p in v["passifs"]] for k, v in heros.items()}, len(neutres), "neutres")


if __name__ == "__main__":
    main()
