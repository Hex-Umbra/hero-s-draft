"""Les sept pictogrammes de la page des statistiques, dessinés pixel par pixel, 16 × 16 : une lettre par
pixel, le contour sombre ajouté autour, comme les reliques (reliques.py).

    python statistiques.py      → img/stat_<nom>.png, à l'échelle 1
"""
from pathlib import Path

from reliques import dessiner

ICI = Path(__file__).resolve().parent
STATS = {
    "pv": [
        "................",
        "................",
        "..rrrr....rrrr..",
        ".rRHHRr..rRRRRr.",
        ".RHHRRRrrRRRRRR.",
        ".RHRRRRRRRRRRRR.",
        ".RRRRRRRRRRRRRr.",
        ".rRRRRRRRRRRRRr.",
        "..rRRRRRRRRRRr..",
        "...rRRRRRRRRr...",
        "....rRRRRRRr....",
        ".....rRRRRr.....",
        "......rRRr......",
        ".......rr.......",
        "................",
        "................",
    ],
    "mana": [
        ".......A........",
        "......AHA.......",
        ".....AHHAa......",
        ".....AHAAa......",
        "....AHAAAAa.....",
        "....AHAAAAa.....",
        "...AHAAAAAAa....",
        "...AHAAAAAAa....",
        "...AAAAAAAAa....",
        "....AAAAAAa.....",
        "....aAAAAaa.....",
        ".....aAAaa......",
        "......aaa.......",
        "................",
        "................",
        "................",
    ],
    "puissance": [
        "..............L.",
        ".............LHS",
        "............LHS.",
        "...........LHS..",
        "..........LHS...",
        ".........LHS....",
        "........LHS.....",
        ".......LHS......",
        "..g...LHS.......",
        "..gG.LHS........",
        "...gGHS.........",
        "....gGG.........",
        "...kkgGG........",
        "..kk...gG.......",
        ".Gk.............",
        "GG..............",
    ],
    "maitrise": [
        ".......G........",
        ".......G........",
        "......GFG.......",
        "......GFG.......",
        "GGGGGGFFFGGGGGG.",
        ".gGFFFFFFFFFGg..",
        "..gGFFFFFFFGg...",
        "...gGFFFFFGg....",
        "....GFFFFFG.....",
        "...GFFFGFFFG....",
        "...GFFg.gFFG....",
        "..GFFg...gFFG...",
        "..GFg.....gFG...",
        ".GGg.......gGG..",
        ".g...........g..",
        "................",
    ],
    "chance": [
        "................",
        "...yyy...yyy....",
        "..yYHYy.yYHYy...",
        "..yYYYYyYYYYy...",
        "..yYYYYYYYYYy...",
        "...yYYYYYYYy....",
        ".yyyyYYYYYyyyy..",
        "yYHYYYYyYYYYHYy.",
        "yYYYYYyyyYYYYYy.",
        "yYYYYYYyYYYYYYy.",
        ".yyyyYYYYYyyyy..",
        "...yYYYYyYYy....",
        "..yYYYYy.yYYy...",
        "..yYYYy...yy....",
        "...yyykk........",
        ".......kk.......",
    ],
    "critique": [
        "..........GG....",
        ".........GFG....",
        "........GFG.....",
        ".......GFG......",
        "......GFFG......",
        ".....GFFG.......",
        "....GFFFGGGG....",
        "...GFFFFFFFG....",
        "...GGGGFFFG.....",
        "......GFFG......",
        ".....GFFG.......",
        ".....GFG........",
        "....GFG.........",
        "....GG..........",
        "...G............",
        "................",
    ],
    "passif": [
        ".....rRRRRr.....",
        "...rRRRRRRRRr...",
        "..rRRRrRRrRRRr..",
        ".rRRrRRRRRRrRRr.",
        ".RRrRRRHHRRRrRR.",
        "rRRRRRRHHRRRRRRr",
        "rRrRHHHHHHHHRrRr",
        "rRRRHHHHHHHHRRRr",
        "rRRRRRRHHRRRRRRr",
        "rRrRRRRHHRRRRrRr",
        ".RRRRRRHHRRRRRR.",
        ".rRRrRRHHRRrRRr.",
        "..rRRRrRRrRRRr..",
        "...rRRRRRRRRr...",
        ".....rrrrrr.....",
        "................",
    ],
}


def main():
    for k, lignes in STATS.items():
        dessiner(lignes).save(ICI / "img" / f"stat_{k}.png")
    print(len(STATS), "pictogrammes")


if __name__ == "__main__":
    main()
