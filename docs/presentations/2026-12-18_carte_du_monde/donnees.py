"""Écrit la carte tirée par `carte_plan.py` dans la page : les boutons des lieux, puis les données.

    python donnees.py

Les lieux sont écrits en HTML, une balise <img> par lieu avec son chemin en toutes lettres (le
panneau de prévisualisation ne charge que ceux-là), entre <!--LIEUX--> et <!--FIN_LIEUX-->. Les
nœuds, leurs liaisons et le tracé des sentiers vont entre /*DONNEES*/ et /*FIN*/.
"""
import json
import re
from pathlib import Path

ICI = Path(__file__).resolve().parent
NOMS = {"combat": "Combat", "elite": "Combat d'élite", "shop": "La boutique", "rest": "Un repos", "event": "Un événement"}
BOSS = {"mere_araignees": "La Mère des araignées", "roi_slimes": "Le Roi des slimes", "seigneur_cornu": "Le Seigneur cornu"}


def bouton(n, l, h):
    style = f'left:{n["px"] / l * 100:.3f}%;top:{n["py"] / h * 100:.3f}%'
    if n["type"] == "boss":
        return (f'<button type="button" class="lieu boss" data-id="{n["id"]}" style="{style}" aria-label="{BOSS[n["boss"]]}">'
                f'<span class="halo"></span><span class="tete"><img src="img/tete_{n["boss"]}.png" alt=""></span>'
                f'<span class="rec"><img src="img/rec_{n["recompense"]}.png" alt=""></span></button>')
    return (f'<button type="button" class="lieu" data-id="{n["id"]}" style="{style}" aria-label="{NOMS[n["type"]]}">'
            f'<span class="halo"></span><img class="pic" src="img/picto_{n["type"]}.png" alt=""><span class="sceau"></span></button>')


def main():
    c = json.loads((ICI / "carte.json").read_text(encoding="utf-8"))
    page = ICI / "index.html"
    s = page.read_text(encoding="utf-8")
    lieux = "\n".join("          " + bouton(n, c["largeur"], c["hauteur"]) for n in c["noeuds"])
    s, n1 = re.subn(r"<!--LIEUX-->.*?<!--FIN_LIEUX-->", lambda _: "<!--LIEUX-->\n" + lieux + "\n<!--FIN_LIEUX-->", s, flags=re.S)
    donnees = json.dumps({k: c[k] for k in ("entree", "noeuds", "sentiers")}, ensure_ascii=False, separators=(",", ":"))
    s, n2 = re.subn(r"/\*DONNEES\*/.*?/\*FIN\*/", lambda _: "/*DONNEES*/" + donnees + "/*FIN*/", s, flags=re.S)
    if (n1, n2) != (1, 1):
        raise SystemExit("marqueurs introuvables dans index.html")
    page.write_text(s, encoding="utf-8")
    print(len(c["noeuds"]), "lieux,", len(c["sentiers"]), "sentiers")


if __name__ == "__main__":
    main()
