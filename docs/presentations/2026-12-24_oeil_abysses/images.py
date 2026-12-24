"""Les images et les donnees de la page : python ../../docs/presentations/2026-12-24_oeil_abysses/images.py <decor.png> <oeil.png> <oeil.json>     (depuis art_src/tools)"""
import json
import os
import re
import sys

sys.path.insert(0, os.getcwd())
from PIL import Image

from creature_arc import feet, png
from creature_grille import MARGE

ICI = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(ICI, "..", "..", "..", "assets", "data")
ENNEMIS = ("elementaire_foudre", "golem_moine", "liche_mineure", "elementaire_givre", "chevalier_spectral")

if __name__ == "__main__":
    img = lambda n: os.path.join(ICI, "img", n + ".webp")
    Image.open(sys.argv[1]).convert("RGB").save(img("decor"), lossless=True)
    Image.open(sys.argv[2]).convert("RGB").save(img("oeil"), lossless=True)
    corps = []
    for i, nom in [*enumerate(ENNEMIS), (None, "paladin")]:
        s = png(os.path.join(DATA, "classes", nom, "combat.png") if i is None else os.path.join(DATA, "enemies", nom, "sprite.png"))
        x, y = feet(i) if i is not None else (960, 940)
        s.save(img(nom), quality=90)
        corps.append(dict(n=nom, x=x - s.width // 2, y=y - s.height + MARGE, l=s.width))
    d = json.load(open(sys.argv[3], encoding="utf-8"))
    page = os.path.join(ICI, "index.html")
    with open(page, encoding="utf-8") as f:
        html = f.read()
    html = re.sub(r"const DONNEES = .*?;</script>", lambda _: "const DONNEES = " + json.dumps(dict(d, corps=corps)) + ";</script>", html)
    with open(page, "w", encoding="utf-8", newline="\n") as f:
        f.write(html)
