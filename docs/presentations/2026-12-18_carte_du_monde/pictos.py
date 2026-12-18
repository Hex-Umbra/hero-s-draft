"""Les pictogrammes des lieux de la carte, dessinés pixel par pixel.

Chaque lieu est un petit objet posé dans sa clairière : deux épées croisées pour un combat, un crâne
cornu pour une élite, une tente rayée pour la boutique, un feu pour le repos, un panneau pour un
événement, un puits pour le Puits d'échange, une pierre levée pour l'Autel des reliques. Les
récompenses des boss sont des pastilles plus petites. Les lignes se lisent comme une image : une
lettre par pixel, la légende de chaque dessin donne sa couleur ; le contour sombre est ajouté autour.
"""
from PIL import Image

CONTOUR = (22, 18, 20, 255)
OMBRE_SOL = (10, 14, 12, 110)

C = dict(
    L=(226, 230, 234), S=(158, 168, 178), D=(92, 100, 112),             # l'acier
    G=(232, 182, 64), g=(160, 112, 40),                                 # l'or
    W=(160, 106, 62), w=(112, 72, 44), V=(70, 44, 30),                  # le bois
    B=(232, 220, 192), b=(176, 160, 130), K=(30, 22, 24),               # l'os
    R=(196, 58, 46), r=(132, 36, 32), E=(255, 92, 60),                  # le rouge, l'œil qui luit
    c=(236, 220, 180), C=(196, 176, 134),                               # la toile
    F=(255, 214, 96), O=(244, 140, 40), o=(190, 70, 30),                # le feu
    P=(138, 138, 132), p=(96, 96, 94), Q=(186, 186, 178),               # la pierre
    A=(70, 130, 190), a=(40, 76, 130),                                  # l'eau
    M=(170, 90, 220), m=(110, 50, 160), N=(230, 190, 255),              # la gemme
    T=(110, 220, 230), t=(50, 150, 170),                                # l'éclat de l'expérience
)

DESSINS = {
    "combat": [
        "S..............S",
        "LS............SL",
        ".LS..........SL.",
        "..LS........SL..",
        "...LS......SL...",
        "....LS....SL....",
        ".....LS..SL.....",
        "......LSSL......",
        "......SLLS......",
        "....G.LS.SL.G...",
        "....GGS....SGG..",
        ".....GG....GG...",
        "....wGGw..wGGw..",
        "...ww..ww.ww.ww.",
        "..GG........GG..",
        "..GG........GG..",
    ],
    "elite": [
        "w..............w",
        "ww............ww",
        ".ww..........ww.",
        ".Www..bbbb..wwW.",
        "..WWwbBBBBbwWW..",
        "...WBBBBBBBBW...",
        "...BBBBBBBBBB...",
        "..bBKKKBBKKKBb..",
        "..bBKEKBBKEKBb..",
        "..bBKKKBBKKKBb..",
        "...BBBBKKBBBB...",
        "....bBBBBBBb....",
        ".....BKBKBKB....",
        ".....BBBBBBB....",
        "......bbbbb.....",
        "................",
    ],
    "shop": [
        ".......Rr.......",
        ".......VRr......",
        ".......V........",
        "......cVR.......",
        ".....cRcRc......",
        "....cRRcRRc.....",
        "...cRRccRRcc....",
        "..cRRccRRccRR...",
        ".cRRccRRccRRcc..",
        "cRRccRRccRRccRR.",
        ".CCCCCKKKCCCCC..",
        ".CCCCKKKKKCCCC..",
        ".CCCKKGgKKKCCC..",
        ".CCCKGGGgKKCCC..",
        ".CCCKKKKKKKCCC..",
        "................",
    ],
    "rest": [
        "................",
        ".......F........",
        "......FO........",
        "......FOO.......",
        ".....OFFO.......",
        ".....OFFOO......",
        "....oOFFFOo.....",
        "....oOFFFOo.....",
        ".....oOOOo......",
        "..WwV.oOo.VwW...",
        "...WwVVoVVwW....",
        "....VWwVwWV.....",
        "..PpVWw.wWVpP...",
        ".QPp..VVV..pPQ..",
        "..Pp.......pP...",
        "................",
    ],
    "event": [
        "................",
        ".WWWWWWWWWWWWW..",
        ".WcccccBcccccW..",
        ".Wcccc...ccccW..",
        ".Wcccccc.ccccW..",
        ".Wccccc.cccccW..",
        ".Wcccccccccccw..",
        ".Wcccccc.ccccw..",
        ".wwwwwwVVwwwww..",
        "......WV........",
        "......WV........",
        "......WV........",
        "......WV........",
        ".....wWVw.......",
        "....PpWVpP......",
        "................",
    ],
    "forgeFusion": [
        "......VV........",
        "....VVWWVV......",
        "..VVWWWWWWVV....",
        ".VWWWWWWWWWWV...",
        "..W........W....",
        "..W....w...W....",
        "..W...wWw..W....",
        "..W...wWw..W....",
        ".QPPPPPPPPPPp...",
        "QPpaaaaaaaapPp..",
        "QPaAAAAAAAAaPp..",
        "QPPPPPPPPPPPPp..",
        "QPpQPpQPpQPpPp..",
        ".pppppppppppp...",
        "................",
        "................",
    ],
    "relicExchange": [
        "................",
        "......QPPp......",
        ".....QPPPPp.....",
        ".....QPMNPp.....",
        ".....QPmMPp.....",
        ".....QPPPPp.....",
        ".....QPPPPp.....",
        ".....QPpPPp.....",
        "...QQQQQQQQp....",
        "..QPPPPPPPPPp...",
        "..QPPpPPPPpPp...",
        "..PPPPPPPPPPp...",
        "...pppppppppp...",
        "................",
        "................",
        "................",
    ],
}

# les pastilles des récompenses des boss, plus petites
PASTILLES = {
    "cartes": [
        ".CCCCCb.",
        ".CcccCb.",
        ".CcRcCb.",
        ".CRRRCb.",
        ".CcRcCb.",
        ".CcccCb.",
        ".CCCCCb.",
        "..bbbbb.",
    ],
    "xp": [
        "...T....",
        "...T....",
        "..tTt...",
        "TTTTTTT.",
        "..tTt...",
        "...T....",
        "...T....",
        "........",
    ],
    "relique": [
        "..NNN...",
        ".NMMMm..",
        "NMMMMMm.",
        "mMMMMmm.",
        ".mMMmm..",
        "..mmm...",
        "........",
        "........",
    ],
}


def dessiner(lignes, ombre=True):
    """Le dessin, avec un pixel de contour autour et, sous lui, son ombre posée au sol."""
    h, l = len(lignes), max(len(x) for x in lignes)
    im = Image.new("RGBA", (l + 2, h + 4), (0, 0, 0, 0))
    px = im.load()
    for y, ligne in enumerate(lignes):
        for x, ch in enumerate(ligne):
            if ch in C:
                px[x + 1, y + 1] = C[ch] + (255,)
    plein = {(x, y) for x in range(im.width) for y in range(im.height) if px[x, y][3]}
    for x, y in plein:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if 0 <= q[0] < im.width and 0 <= q[1] < im.height and q not in plein and px[q][3] == 0:
                px[q] = CONTOUR
    if ombre:
        fond = Image.new("RGBA", im.size, (0, 0, 0, 0))
        fp = fond.load()
        bas = max(y for _, y in plein) + 1
        for x in range(2, im.width - 2):
            for dy in (0, 1):
                if 0 <= bas + dy < im.height:
                    fp[x, bas + dy] = OMBRE_SOL
        fond.alpha_composite(im)
        im = fond
    return im


def tous(echelle):
    """Les pictogrammes et les pastilles, agrandis sans lissage."""
    agr = lambda im: im.resize((im.width * echelle, im.height * echelle), Image.NEAREST)
    return ({k: agr(dessiner(v)) for k, v in DESSINS.items()},
            {k: agr(dessiner(v, ombre=False)) for k, v in PASTILLES.items()})
