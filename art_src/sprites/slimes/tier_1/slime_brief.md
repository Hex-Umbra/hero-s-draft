# Brief — Slime (slimes, tier 1)

**État :** **livré sur les index des tailles, à `L1`, taille validée par le propriétaire le 30/11/2026** (étape 7, dans l'arc, à côté des deux rats, sur la forêt, le donjon et le cimetière : le jeu D de la planche des voisins du Rat). Remis sur la grille depuis sa figure retenue, sans régénérer : le design est celui du 27/11/2026. La version d'avant, à 136 de haut sur un canevas de 162 × 152 pixels, est aux archives, `archives/sprites/slimes/tier_1/2026-11-30_avant_index_tailles/`. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9). Voir « Sur les index des tailles » à la fin du brief.

**État précédent, jusqu'au 30/11/2026 :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 27/11/2026** (étape 7, dans l'arc, sur la forêt, le donjon et le cimetière). Voir « Sur la grille fine » à la fin du brief. La version 128 × 192 de l'ancienne chaîne est aux archives, `archives/sprites/slimes/tier_1/2026-11-27_grille_128x192/`. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9).

## 1. Identité

- **Famille et nom :** la famille **`slimes`**, au pluriel, pour dire que plusieurs formes sont prévues (décision du propriétaire du 26/11/2026) ; le nom de la forme est `slime`. Dossier `art_src/sprites/slimes/tier_1/`, fichiers `slime_*`. Les trois slimes élémentaires (de givre, de braise, d'orage, B44) iront dans la même famille.
- **Tier :** 1. Une silhouette simple et lisible, peu de détail, des aplats : la description simple du workflow, pour le moment.
- **Lignée :** **une créature entièrement neuve.** Rien n'est repris de l'ancien sprite du jeu (la cloche vert d'eau translucide, aux débris pris dans la gelée, sur une carte peinte).
- **Les formes à venir :** les trois slimes élémentaires auront **une silhouette proche de celle-ci**, avec des détails propres à leur élément. Le design du Slime fixe donc la silhouette de la famille.
- **Biome :** la forêt, pour le moment. L'aperçu et le contrôle se font sur les fonds de `art_src/fonds/forest/`.

**Résumé (26/11/2026) :** un slime de tier 1, neuf, simple et lisible, qui vit dans la forêt. Sa silhouette servira de base aux trois slimes élémentaires.

## 2. Corps et pose

- **Humanoïde :** non, c'est un slime. Pas d'OpenPose : on explore d'abord en génération libre, et un guide en contours ne vient que si la forme voulue ne sort pas (précédent du Rat géant).
- **Orientation :** de face, vers le joueur.
- **Geste :** **aucun.** Le propriétaire veut le côté « blob » et inoffensif du slime : un simple slime posé en face du joueur, sans geste particulier (26/11/2026).
- **Taille dans le cadre :** **la moitié basse du cadre** : au plus 50 % de la hauteur, ou à peine plus, et environ 85 % de la largeur au plus (un dôme une fois et demie plus large que haut y fait environ 40 % de la hauteur). **Plus petit est permis** (le propriétaire, 26/11/2026). Le dôme est posé sur la ligne de sol.
- **La matière :** **opaque**, rien du décor ne se voit à travers (décision du propriétaire du 26/11/2026). Les références sont transparentes, mais un sprite greffé sur n'importe quel fond ne peut pas l'être : le générateur peindrait son propre fond dans la gelée, et le détourage le prendrait pour du fond. La brillance passe par des reflets clairs.
- **Le ton :** inoffensif, sans « grim, menacing » ; le prompt garde « dark fantasy », pour rester dans le monde du jeu, et « cute » reste exclu, contre le chibi et les joues roses (décision du propriétaire du 26/11/2026).
- **Les références** (trois images Pinterest montrées par le propriétaire le 26/11/2026, décrites ici en mots, non versées au dépôt) :
  1. un dôme bleu ciel translucide, très brillant, plus large que haut, posé sur la mousse d'un sous-bois ; deux yeux noirs ovales verticaux, sans bouche ; de petites gouttes et une collerette qui s'étale au pied ;
  2. un dôme bleu-vert translucide, aplati, en gelée, posé sur une table ; deux grands yeux brillants et des joues roses, l'air mignon ;
  3. un dôme bleu clair en goutte écrasée, plus large que haut, la base aplatie ; deux traits obliques pour les yeux, des reflets blancs en haut à droite. Le dessin rappelle un personnage d'anime connu : on n'en garde que la forme générique.
- **Ce qu'elles ont en commun :** un dôme bas, plus large que haut, à base plate et bord arrondi ; une matière lisse et brillante, aux reflets clairs ; un visage réduit à deux yeux simples, sans bouche ; aucun membre. **On garde tout cela, sauf la transparence.**

**Résumé validé (26/11/2026) :** un slime en dôme bas, plus large que haut, posé de face sur la ligne de sol, sans geste ni membre, l'air inoffensif. Une gelée opaque, lisse et brillante, aux reflets clairs ; deux yeux simples, sans bouche. Il tient dans la moitié basse du cadre, jusqu'à 85 % de sa largeur environ, et peut être plus petit.

## 3. Équipement

- **Aucun.** Un slime n'a ni arme ni bouclier, et rien n'en tient lieu : c'est un simple slime (le propriétaire, 26/11/2026).
- **Tout objet est exclu :** rien dans la gelée, rien dessus, rien autour. Ni couronne, ni chapeau, ni objet flottant ; ni gouttes ni flaque au pied, à défaut d'une demande contraire.
- **Aucun détail d'élément :** le Slime de base est la forme neutre de la famille. Les détails d'élément viendront avec les trois slimes élémentaires.

**Résumé (26/11/2026) :** aucun équipement, aucun objet, aucun élément : la gelée seule.

## 4. Tenue, couleurs, style

- **Tenue :** aucune. Le prompt ne parle que de la gelée.
- **Couleur du corps :** un **vert un peu bleuté** (le propriétaire, 26/11/2026, donné avec le bloc 3), doux et terne, pas fluo.
- **Ombres :** un vert-bleu sombre, plus froid que le corps (accepté par le propriétaire, 26/11/2026). Pas le bleu nuit des os du Squelette.
- **Reflets :** laissés au choix de l'agent selon la palette : **un vert très pâle, presque blanc**, pris dans la famille du corps.
- **Yeux :** **noirs**, le seul accent.
- **La palette, 4 couleurs de base à 3 clartés, soit 12** (le propriétaire, 26/11/2026, « comme le Gobelin », pour toutes les créatures à partir de maintenant). Pour le Slime : le corps vert bleuté, ses ombres froides, ses reflets pâles, le noir des yeux. **Un écart avec l'outil, signalé au propriétaire :** `creature_mots_layers.py` réduit à 12 couleurs en fondant les plus proches (Ward), sans les ranger en 4 × 3. **Tranché le 26/11/2026 :** la règle est la cible ; on regarde à l'étape 6 si la fusion la tient, et l'outil n'aura un mode 4 × 3 que si elle ne la tient pas. Une couleur qui n'a pas besoin de trois clartés en prend moins : le Slime peut avoir moins de 12 couleurs.
- **Ce qu'il ne doit pas être** (acceptés par le propriétaire, 26/11/2026 ; on en ajoutera après les essais) : halloween, chibi, mignon (« cute » exclu) ; **toxique** (un vert vif d'acide, de poison ou radioactif, une lueur : ce serait le domaine de l'Araignée et du Gobelin, et un vert vif déteint sur le fond) ; **glacé** (trop de bleu le ferait passer pour le Slime de givre) ; **mascotte** (joues roses, sourire, yeux d'anime à reflets).
- **Mots à éviter :** aucune préférence. « jelly » (un bonbon) et « goo » (sale, dégoulinant) ne sont pas pris d'emblée ; on verra après les premiers essais.

**Résumé (26/11/2026) :** pas de tenue. Un vert un peu bleuté, doux et terne, aux ombres vert-bleu sombre et froides, aux reflets vert très pâle ; deux yeux noirs. Ni toxique, ni glacé, ni mascotte.

## Le prompt en cours

**Validé avec le brief complet (26/11/2026).** Premier tour : un tour d'étalonnage, 6 graines neuves, en génération libre (`--libre --creature`), avec Z-Image Turbo et elusarca (`--modele zimage --lora-z elusarca-pixel-art.safetensors`).

**Le prompt :**

> dark fantasy pixel art of a (slime:1.4), a small round gelatinous blob creature, (low wide dome shape, wider than tall:1.3), flat base resting on the ground, smooth glossy opaque surface, two small simple solid black oval eyes, no mouth, no limbs, (simple readable silhouette:1.3), (low detail:1.3), chunky simple shapes, flat colors, simple shading, front view, facing the viewer, sitting still, nothing else in the image, full body, isolated on a solid flat uniform pale ochre background, no texture, soft muted blue-green slime with darker cold teal shading and deep dark teal shadows, pale minty white highlights, 16-bit, crisp pixels

**Les exclusions :**

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, highly detailed, intricate, detailed anatomy, chibi, toxic, acid, radioactive, glowing, neon, ice, frozen, crystal, blush, smile, open mouth, sparkling eyes, anime, crown, hat, objects, puddle, drips, transparent, translucent, see-through

**Pour Z-Image** (workflow, étape 3) : les poids `(…:1.3)` sont retirés, et le prompt négatif ne joue pas. Les exclusions sont gardées pour le journal et pour un repli sur SDXL ; ce qu'on refuse et qui compte est aussi écrit en positif (« opaque », « no mouth », « nothing else in the image »).

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| É1 (26/11) | 6 graines neuves : 768791, 697173, 617365, 354466, 754540, 829578 (`slime_e1`, libre) | Tour d'étalonnage : le prompt du brief, sans guide (`--libre --creature`), Z-Image Turbo et elusarca à 0.8 (8 pas, CFG 1, le négatif ne joue pas). ComfyUI 0.46.3 | — | **La couleur, la matière et le visage tiennent sur les six :** un vert bleuté terne, opaque, brillant, aux reflets pâles ; deux yeux noirs, pas de bouche, aucun objet, aucune joue rose. Une ombre peinte au sol partout. **La forme ne tient pas :** cinq slimes sur six sont plus hauts que larges, en cloche ou en fantôme, et occupent 60 à 80 % de la hauteur. **617365** : le seul dôme bas, plus large que haut, la base en bourrelets étalés, à 45 % de la hauteur environ ; des yeux en petits points. **829578** : une cloche qui s'étale en flaque, la base la plus large. **354466** : des bourrelets qui se lisent comme des pattes et des bras assis, un contour noir épais. **768791** : des coulures en tentacules, une pieuvre. **697173**, **754540** : des fantômes hauts. Le fond est uni mais pas toujours ocre : rose-ocre, ou taupe sombre (617365, 829578) |

## Après la génération

**617365 (É1) retenue par le propriétaire le 26/11/2026**, copiée en `slime_figure_brute.png` et `slime_figure.png`.

### Étape 4 — Anatomie (26/11/2026)

Rien à compter ni à retirer : un dôme sans membre, deux yeux, pas de bouche, aucun objet. Les bourrelets de la base sont de la gelée, pas des pattes.

### Étape 5 — Détourage (26/11/2026)

- **L'ombre peinte remontait au-dessus du sol**, en ellipse brun-taupe autour de la base : effacée de `slime_figure.png` par le code, selon la règle de l'étape 5. Chaque pixel de la bande y = 900 à 1300 où le rouge l'emporte sur le vert et plus sombre que le fond (somme RVB inférieure de plus de 12 à celle du fond) reprend la couleur du fond, (177, 139, 115) : 18 709 pixels. La gelée, verte, n'est pas touchée.
- `python creature_detour.py ../sprites/slimes/tier_1/slime_figure.png .work/slime`, sans `--ombre-peinte` : la silhouette tient les rangées 86 à 183, **51 % de la hauteur**, environ 86 % de la largeur ; décalage de +312 px. `_detouree.png` est propre : aucune tache du fond.

### Étape 6 — Calques (26/11/2026, en cours)

- **Les mots** (planche `.work/slime_mots.png`) : « slime » 7205 cases et « blob » 7218, le corps entier ; « eyes » 149, les deux yeux ; « eye » 75, un seul œil.
- **La recette**, `slime_calques.json` : Ombre, Corps, Yeux ; « eyes » puis « eye » pour les Yeux, « slime » pour le Corps. Rien sous le sol. L'ombre est celle du code (105 cases), la peinte ayant été effacée.
- `python creature_mots_layers.py .work/slime ../sprites/slimes/tier_1/slime.aseprite --recette ../sprites/slimes/tier_1/slime_calques.json --apercu ../fonds/forest/forest_window_1.aseprite ../sprites/slimes/tier_1/slime_foret.aseprite --grille-fixe` : 53 pixels isolés repris, 2 points clairs retirés, 10 petites taches fondues ; 7198 cases sur 7255 réclamées par un mot.
- **La palette à 12 ne tient pas la cible 4 × 3 :** dix verts presque en double (de clarté 19 à 59, par pas de 3 à 6), un reflet, un noir (le contour, les yeux et l'ombre), et une case brune. Comparaison à 12, 8, 6 et 5 couleurs : `.work/slime_palettes.png`. À 6 : le noir, trois verts, le reflet, et la case brune. À 5, le contour noir se fond dans le vert sombre.
- **Une case brune**, (153, 135, 117), au bord gauche du contour (case 15, 153) : la grille fixe la coupe à moitié sur le fond et à moitié sur le contour. Elle garde une couleur de la palette, comme un accent. À reprendre dans la passe de netteté.
- **8 couleurs, choisies par le propriétaire le 26/11/2026** (`--couleurs 8`) : le noir, cinq verts, le reflet, et la case brune. La version à 12 couleurs, jamais validée, est aux archives (`archives/sprites/slimes/tier_1/2026-11-26_douze_couleurs/`). Rejoué : 23 pixels isolés repris, 1 point clair retiré, 14 petites taches fondues ; mêmes calques.

### Passe de netteté (26/11/2026, en cours)

`creature_retouche.py reperer` : 9 candidats (`.work/slime_reperes.png`). Le tri à l'œil, proposé au propriétaire :
- **Retenus** (6 zones, 22 cases) : le contour du sommet, 2 cases vert sombre dans le trait noir (candidat 1) → le noir ; la case brune du bord gauche (ajoutée) → le noir ; le trait noir au centre de la base (candidat 7) et le pli noir à sa droite (candidat 8) → le vert sombre (33, 78, 72) du reste du pli, et non le vert moyen que l'outil proposait pour le 7 ; le tiret noir du bourrelet droit (candidat 4) et l'éclat clair à côté (candidat 6) → le vert sombre.
- **Gardés** : les trois reflets (candidats 2, 3 et 5), qui font la brillance voulue par le brief, et l'ovale clair du bourrelet du milieu (candidat 9), qui le modèle.
- **Liste validée par le propriétaire le 26/11/2026**, écrite dans `slime_retouches.json`. Appliquée sur une copie : `.work/slime_retouche.aseprite` et `.work/slime_retouche_foret.aseprite`, planche `.work/slime_avant_apres.png`. **Premier avant / après refusé** (le propriétaire, 26/11/2026) : les zones étaient les bonnes, mais les couleurs d'arrivée avaient été choisies zone par zone, sans regarder l'image autour. Elles sont reprises case par case, d'après les surfaces voisines (règle écrite au workflow) ; la première version de `slime_retouches.json` est aux archives (`archives/sprites/slimes/tier_1/2026-11-26_retouches_premieres_couleurs/`).
- **Le contour du sommet :** les deux cases vert sombre sont sous le contour, qui est déjà continu au-dessus : elles prennent la gelée claire de dessous, (107, 155, 133), au lieu du noir qui épaississait le contour.
- **La case brune :** le noir, inchangé. Elle ferme la marche du contour entre (16, 152) et (15, 154).
- **Le trait noir au centre de la base :** il était posé sur la frontière entre le vert moyen (79, 136, 119), en haut à gauche, et le vert (58, 118, 105), en bas à droite. Les quatre cases du haut prennent le premier, les quatre du bas le second : la frontière descend en biais, sans tache plus sombre.
- **Le pli noir à droite du centre :** trois cases entre le vert moyen et le lobe sombre prennent le vert (58, 118, 105), qui fait la transition ; la case qui touche le lobe sombre prend son vert sombre (33, 78, 72).
- **Le tiret noir et l'éclat clair du bourrelet droit :** le vert sombre (33, 78, 72), inchangé. La frontière entre le vert et le vert sombre y suit déjà la même diagonale au-dessus et au-dessous.

8 retouches, 22 cases. **Second avant / après validé par le propriétaire le 26/11/2026.** Le sprite et l'aperçu d'avant la retouche sont aux archives (`archives/sprites/slimes/tier_1/2026-11-26_avant_retouche/`) ; la commande rejouée sur eux a écrit `slime.aseprite` et `slime_foret.aseprite`, et redonne au pixel près la planche validée.

### Étape 7 — Contrôle en situation (26/11/2026, en cours)

`python creature_controle.py ../sprites/slimes/tier_1/slime.aseprite 1 .work/slime_controle.png --voisins ../sprites/gobelin/tier_1/gobelin.aseprite ../sprites/squelette/tier_2/squelette.aseprite ../sprites/squelette/tier_3/squelette_faucheuse.aseprite` : les trois fonds de la forêt, le cadre du tier 1, et le Gobelin, le Squelette et la Faucheuse à côté. **Le design n'est pas validé tel quel : à réduire** (le propriétaire, 26/11/2026). À 51 % de la hauteur et 86 % de la largeur, il paraît massif à côté du Gobelin.

### La réduction (26/11/2026, en cours)

- **Un écart avec l'outil, corrigé :** `creature_reduire.py reduire` exigeait une carte de contours (`_edges.png`), que le Slime, généré sans guide, n'a pas. Elle est devenue facultative, comme la carte de pose : seule la base est écrite.
- `python creature_reduire.py reduire ../sprites/slimes/tier_1/slime_figure.png ../sprites/slimes/tier_1/slime .work/slime_r<f> <facteur> --ancre 512,1155`, à 0.8, 0.7 et 0.6 ; l'ancre est le milieu du bas de la gelée, sur la figure sans ombre.
- **La repeinte**, sur la graine 617365 et avec le prompt du tour É1 : `comfy_gen.py .work/slime_r<f> "<prompt>" --creature --guide base --pose 0 --edges 0 --denoise 0.35 --seed 617365 --modele zimage --lora-z elusarca-pixel-art.safetensors`. Z-Image ne peint pas de grille : la repeinte ne sert pas ici à la rendre, comme pour SDXL. Elle trouble un peu la gelée, et sème quelques points sombres à 60 % (planche `.work/slime_reductions.png`).
- Chacune des six (réduite seule, ou repeinte) détourée et mise sur la grille, en grille fixe et à 8 couleurs : 80 % → 41 % de la hauteur, 70 % → 35 %, 60 % → 31 %. Planches : `.work/slime_controle_reductions.png` (en situation, à côté du Gobelin) et `.work/slime_reductions_zoom.png` (agrandies). À la taille du sprite, la réduite seule et la repeinte se ressemblent presque au pixel.
- **70 %, sans repeinte, retenue par le propriétaire le 26/11/2026.** `.work/slime_r7_base.png` devient `slime_figure_brute.png` et `slime_figure.png` (elle n'embarque pas de réglages : elle vient de 617365, É1, sans l'ombre peinte, réduite à 70 % autour de (512, 1155)). La version pleine taille (figures, sprite, aperçu, retouches) est aux archives : `archives/sprites/slimes/tier_1/2026-11-26_pleine_taille/`.

### Reprise à l'étape 4, sur la figure réduite (26/11/2026)

- **Étape 4 :** rien à corriger.
- **Étape 5 :** `python creature_detour.py ../sprites/slimes/tier_1/slime_figure.png .work/slime`, sans `--ombre-peinte` : rangées 116 à 183, **35 % de la hauteur**, environ 60 % de la largeur ; décalage de +320 px.
- **Étape 6 :** la même recette, `--grille-fixe --couleurs 8`, avec l'aperçu sur `forest_window_1` : 19 pixels isolés repris, 8 petites taches fondues ; Ombre 140 cases, Corps 3569, Yeux 72 ; 3499 cases sur 3569 réclamées par un mot.
- **Passe de netteté, refaite :** 7 candidats. Les deux yeux entiers en sont (candidats 2 et 3), et sont gardés. Gardés aussi : les trois reflets (1, 4, 7), le liseré plus clair du flanc droit, qui fait le volume du côté sombre (5), et le pli sombre entre les bourrelets du bas (6). **Ajoutés, que l'outil n'a pas vus :** le contour du haut à gauche, ouvert sur trois cases, dont deux brunes du fond, (153, 133, 114) ; et la pointe que la réduction a donnée au bas de chaque œil. Retouches proposées, couleurs choisies case par case : (45, 125), la gelée, et (44, 126), (43, 127), les brunes, → le noir du contour, qui redescend alors en marches régulières ; (52, 146), (53, 146), le bas de l'œil gauche → la gelée (107, 154, 133) qui l'entoure ; (74, 146) → la même gelée et (75, 146) → le vert (80, 137, 120) de l'ombre qui la borde à droite. 7 cases en 5 retouches, `.work/slime_retouches_r7.json`, appliquées sur une copie : `.work/slime_avant_apres.png`. **Calques, liste et avant / après validés par le propriétaire le 26/11/2026.** Les retouches sont dans `slime_retouches.json`. Le sprite et l'aperçu réduits d'avant la retouche sont aux archives (`archives/sprites/slimes/tier_1/2026-11-26_reduite_avant_retouche/`), et la commande rejouée sur eux redonne au pixel près la planche validée.
- **Étape 7, refaite :** `.work/slime_controle.png`, avec les mêmes voisins. **Design validé par le propriétaire le 26/11/2026**, à 70 %. Le propriétaire a relevé que le Gobelin des voisins était l'ancien : le dossier `gobelin/tier_1/` garde le sprite du 25/11, et le Gobelin de Z-Image (graine 44909 d'elusarca, 12 couleurs, retouché) n'existe encore que dans `tools/.work/essai_z/gz_12e.aseprite`. Planche refaite avec lui à côté : `.work/slime_controle_gz.png`.

### Étape 8 — Ce qui reste à retoucher dans Aseprite

- **Ombre :** la bande posée par le code est fine ; une case manque à son bord gauche, en (46, 182).
- **Corps :** deux traces sombres sous les yeux, dans le Corps complété, invisibles tant que les Yeux sont affichés ; le bas de la gelée, à gauche et à droite (rangées 173 à 181), finit en vert sombre sans trait noir de contour.
- **Yeux :** le calque garde quelques cases de gelée autour des yeux (le bord que « eyes » a pris, et le bas des yeux retouché) ; à vider si l'on veut un calque d'yeux pur, pour les slimes élémentaires.

## Sur la grille fine (27/11/2026)

Le propriétaire adopte la grille fine ×1 pour tout le bestiaire (27/11/2026, [étude du plateau sans cadre](../../../../docs/possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md), §8.1). Sans régénérer :

- **La source :** la figure pleine taille, l'ombre peinte effacée (celle de `archives/sprites/slimes/tier_1/2026-11-26_pleine_taille/`), revenue dans le dossier : la grille fine fixe la taille, la réduction à 70 % n'a plus d'objet.
- **Le masque (étape 5) :** `python comfy_masque.py ../sprites/slimes/tier_1/slime_figure.png ../sprites/slimes/tier_1/slime_masque.png`, BiRefNet ; propre, sans retouche.
- **La grille fine (étape 6) :** `python creature_grille.py ../sprites/slimes/tier_1/slime_figure.png ../sprites/slimes/tier_1/slime_masque.png ../sprites/slimes/tier_1/slime.aseprite --hauteur 136` : 162 × 152, la créature 154 × 136, 24 couleurs, 1 pixels en trait d'un pixel de large ; calques Ombre (posée par le code) et Créature.
- **Le contrôle (étape 7) :** dans l'arc, avec le Slime, le Gobelin et le Kobold aux places 0, 1 et 2 et le paladin détouré, sur les trois décors de combat. Validé tel quel par le propriétaire le 27/11/2026.
- **Aux archives** (`archives/sprites/slimes/tier_1/2026-11-27_grille_128x192/`) : le sprite 128 × 192 à 8 couleurs, son aperçu, sa recette de calques, ses 5 retouches, et les figures réduites à 70 %.

## Un essai d'animation d'attaque (06 et 07/12/2026)

Le sprite livré n'a pas été touché. Un essai a tiré de sa figure une planche d'attaque en six images : il se tasse les yeux fermés, pousse une bosse au sommet, l'étire en boule et la lâche (le moteur prendra le relais par une particule), puis rebondit. Les poses sont faites par le code ; Z-Image n'en a repeint que la boule. Rien n'est décidé. Récit, mesures et commandes : [l'exemple de l'essai](../../../docs/exemples/essai_animation_slime.md) ; fichiers : [`essai_attaque/`](essai_attaque/).

## Sur les index des tailles (30/11/2026)

Le 30/11/2026, à l'ouverture des sprites de la vague 4, le propriétaire repasse tous les ennemis à « non livré » : ils sont antérieurs aux index des tailles. Le Rat, livré le même jour à `H1` (120 pixels), a fixé l'échelle du tier 1 : le propriétaire l'a gardé à `H1` et a jugé ses voisins trop grands. **Le Slime est remis sur la grille à `L1`**, depuis la même figure et le même masque, sans régénérer :

`python creature_grille.py ../sprites/slimes/tier_1/slime_figure.png ../sprites/slimes/tier_1/slime_masque.png ../sprites/slimes/tier_1/slime.aseprite --taille-l 1`

- **Le sprite :** la créature fait 120 × 106 (largeur × hauteur), sur un canevas de 128 × 122 ; la largeur a décidé, 24 couleurs, `--couleurs` et `--pieds` par défaut.
- **Le choix de la taille :** trois jeux comparés dans l'arc, à côté des deux rats et du Paladin (`.work/voisins_tailles_planche.png`, puis `.work/voisins_tailles_planche_D.png`) : A, les tailles d'avant ; B, Slime `H1`, Gobelin `H5`, Kobold `H6` ; C, Slime `L1`, Gobelin `H4`, Kobold `H5`. L'agent penchait pour C ; **le propriétaire veut le Kobold plus grand que le Gobelin, et le Gobelin plus petit encore** : le jeu D, Slime `L1`, Gobelin `H3`, Kobold `H6`, validé le 30/11/2026. L'échelle du tier 1 se lit ainsi : les rats, le Slime, le Gobelin, puis le Kobold.
