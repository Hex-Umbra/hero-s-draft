# Brief — Docteur de la peste (peste, tier 4)

**État :** livré à `H7` le 07/12/2026 — blocs 1 à 4 validés le 07/12/2026 ; brief validé ; graine 823607 retenue au tour 1, le design bon sur les six (le propriétaire, 07/12/2026) ; les fioles à corriger, placées derrière la sacoche ; v2 du tour 2 retenue pour les fioles, la pose du tour 1 à garder (le propriétaire) ; greffe v2 du tour 3 retenue (le propriétaire), reprise sans couture ; masque, grille et arc faits ; validé à `H7` (le propriétaire, 07/12/2026). Il remplace au tier 4 l'Aberration difforme, abandonnée le même jour (le propriétaire) : elle se détachait trop des autres ennemis.

## 1. Identité

Proposé par l'agent le 07/12/2026, d'après le catalogue des ennemis (§5) et la fiche de la vague 8 :

- **Famille :** `peste`, une famille neuve : `art_src/sprites/peste/tier_4/`. Elle laisse la place à d'autres formes de la maladie plus tard, un pestiféré au tier bas, par exemple.
- **Nom de la forme :** `docteur_peste` (fichiers `docteur_peste_*`) ; en jeu, « Docteur de la peste ».
- **Tier :** 4, le vocabulaire du tier 4 du workflow, trouvé sur le Chevalier spectral.
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : un coup qui pose à la fois le Vulnérable et la Faiblesse (#5, pose d'un statut) : le miasme qui rend malade et ronge les défenses. Ce brief ne décrit que le sprite.
- **Lignée :** aucune parente directe. Il est un humain, comme le Nécromancien novice et la Sorcière des marais, des savants de la mort qu'on reconnaît d'un coup d'œil : il se lira à côté d'eux.
- **Les effets animés vont au moteur** (décision du propriétaire du 07/12/2026, sur le Chevalier spectral) : le miasme, une fumée verdâtre qui bouge, ne se peint pas ; le brief donne son point d'ancrage, en pixels du sprite (le bec, un encensoir, une main).
- **Biome :** la forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7), entre les autres ennemis du tier 4.
- **Une créature neuve,** qui ne repart d'aucune image ; **un seul sprite**, sans phase.

**La famille et le nom** validés (le propriétaire, 07/12/2026). **Ce qu'il y a sous le masque :** le propriétaire n'a pas tranché ; l'agent propose que rien ne s'en voie, le masque, les gants et le manteau couvrant tout le corps : le costume suffit à faire peur.

**Résumé validé (07/12/2026) :** un humain de tier 4, première forme de la famille neuve `peste` (`peste/tier_4/`, fichiers `docteur_peste_*`), dans la forêt, sans parent, à côté du Nécromancien et de la Sorcière ; le corps entièrement couvert ; un coup qui pose le Vulnérable et la Faiblesse ; le miasme au moteur ; un seul sprite.

## 2. Corps et pose

Proposé par l'agent le 07/12/2026, à valider :

- **Humanoïde :** oui. Il sort d'abord en génération libre.
- **Orientation :** de face, tourné vers le joueur.
- **Morphologie :** grand, maigre, un peu voûté, les épaules étroites ; le long manteau qui tombe jusqu'au sol, le chapeau à large bord, le masque à long bec aux verres ronds. « Plague doctor » est un archétype que le générateur connaît : le nom porte la silhouette, la maigreur et la voussure s'écrivent.
- **Geste,** deux propositions, qui sortent en génération libre :
  - **la canne dans une main, l'encensoir dans l'autre,** tenu bas au bout de sa chaîne : l'attente du médecin ; le miasme du moteur partirait de l'encensoir ;
  - **penché vers le joueur, une main gantée tendue,** les doigts ouverts, l'autre sur la canne : il examine sa proie ; le miasme partirait de la main.
- **Taille :** **une boîte `H8 × L5`** (330 × 240 au plus) : la hauteur du Chaman et du Chevalier spectral, mince comme eux. Le chapeau compte dans la hauteur.
- **Le geste retenu : la canne dans une main, l'encensoir dans l'autre,** tenu bas au bout de sa chaîne (le propriétaire, 07/12/2026) ; le miasme du moteur partira de l'encensoir.

**Résumé validé (07/12/2026) :** un humanoïde de face, en génération libre d'abord ; grand, maigre, un peu voûté, le long manteau jusqu'au sol, le chapeau à large bord, le masque à long bec aux verres ronds ; la canne dans une main, l'encensoir bas dans l'autre ; dans une boîte `H8 × L5`, à revoir dans l'arc.

## 3. Équipement

Proposé par l'agent le 07/12/2026, à valider :

- **La canne :** longue, en bois noir, plantée au sol à côté de lui, un pommeau de laiton terni. Le médecin de peste s'en servait pour toucher les malades sans les approcher.
- **L'encensoir :** un globe de laiton noirci, ajouré, au bout d'une chaîne courte, tenu bas ; il est éteint sur le sprite : la fumée est au moteur.
- **Bouclier :** aucun.
- **Accessoires,** deux possibles :
  - **aucun autre :** la silhouette reste nette, le masque, le chapeau, la canne et l'encensoir ;
  - **une ceinture de médecin :** des fioles de verre et une sacoche de cuir pendues à la taille, par-dessus le manteau.
- **Facture :** du cuir ciré, vieux et craquelé ; du laiton terni ; du verre sale aux yeux du masque.

**La ceinture de médecin retenue** (le propriétaire, 07/12/2026) : des fioles de verre et une sacoche de cuir à la taille, par-dessus le manteau.

**Résumé validé (07/12/2026) :** la canne de bois noir au pommeau de laiton, plantée au sol ; l'encensoir de laiton noirci, ajouré, éteint, au bout d'une chaîne courte, tenu bas ; une ceinture de médecin, fioles et sacoche ; ni bouclier, ni arme ; du cuir ciré vieux et craquelé, du laiton terni, du verre sale.

## 4. Tenue, couleurs, style

Proposé par l'agent le 07/12/2026, à valider :

- **Tenue :** un long manteau de cuir ciré, boutonné jusqu'au col montant, qui tombe jusqu'au sol ; des gants de cuir épais ; le chapeau de cuir à large bord ; le masque à bec en cuir, cousu, aux deux verres ronds. Des mots à éviter : « cloak » et « robe » appellent une capuche ou un moine ; « goggles » appelle le steampunk.
- **Couleurs,** deux palettes possibles :
  - **le masque pâle :** le manteau, le chapeau et les gants noirs ; le masque en cuir ivoire jauni, la seule tache claire, qui se lit même sur le donjon ; les verres vert sombre et sales ; le laiton terni de l'encensoir et du pommeau ;
  - **tout en noir :** le masque noir comme le reste, les verres ambrés qui accrochent la lumière ; plus sinistre, mais sombre sur le donjon, comme la première foudre.
- **Ce qu'il ne doit pas être :** halloween, chibi, cartoon ; **steampunk** (des lunettes, des engrenages, du cuivre brillant) ; **un homme-oiseau** (le bec qui devient une tête de corbeau, des plumes : le domaine du Corbeau) ; **un masque de carnaval** décoré ; **un vert vif de poison**, le domaine de l'Araignée et du Gobelin.

**La palette retenue : le masque pâle** (le propriétaire, 07/12/2026). Les exclusions proposées, non contredites, sont gardées.

**Résumé validé (07/12/2026) :** le long manteau de cuir ciré noir au col montant, jusqu'au sol, les gants et le chapeau à large bord noirs ; le masque à bec en cuir cousu ivoire jauni, la seule tache claire, aux verres ronds vert sombre et sales ; le laiton terni. Ni halloween, ni chibi, ni cartoon ; ni steampunk, ni homme-oiseau, ni masque de carnaval, ni vert vif de poison.

## Le prompt en cours

Proposé par l'agent le 07/12/2026, à valider avec le brief complet. Sous Z-Image, le prompt négatif ne joue pas : ce qui manque s'écrit par ce qui le remplace.

> dark fantasy pixel art of a grim, menacing plague doctor, a tall gaunt thin man standing slightly hunched with narrow shoulders, his whole body covered, a long black waxed leather coat buttoned up to a high collar and falling to the ground, thick black leather gloves, a black leather hat with a wide brim, a long curved beak mask of stitched pale yellowed ivory leather with two round dirty dark green glass eye lenses, in one hand a long black wooden walking cane with a tarnished brass knob planted on the ground beside him, in his other hand an unlit pierced blackened brass censer hanging low on a short chain, a doctor's belt around his waist over the coat with small glass vials and a worn leather satchel, clean readable silhouette, highly detailed, intricate details, rich shading, cracked waxed leather texture, stitched leather mask, tarnished brass, seen from the front, facing the viewer, full body, standing on the ground, isolated on a solid flat uniform pale cool grey background, no texture, 16-bit, crisp pixels

**Le vocabulaire du tier 4,** pour cette créature : cracked waxed leather texture, stitched leather mask, tarnished brass.

**Les exclusions** (pour la trace) :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, halo, aura, glow, glowing, smoke, steampunk, goggles, gears, copper, bird, feathers, crow, raven, carnival, venetian mask, poison, hood, cloak, robe, monk

**Le premier tour,** l'étalonnage : 6 graines neuves, en génération libre (Z-Image, elusarca 0.8, 1024 × 1536), sans guide.

## Le journal des tours
| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 113195, 538659, 880238, 570277, 974775, 823607 (`docteur_peste_t1`) | Premier tour, l'étalonnage : le prompt du brief, en génération libre (Z-Image, elusarca 0.8, 1024 × 1536) | **823607** (le propriétaire) | **L'archétype sort sur les six,** de face : le long manteau noir jusqu'au sol, le chapeau à large bord, le masque à bec ivoire, la canne dans la main droite (à gauche de l'écran), l'encensoir à la chaîne dans la gauche, la ceinture aux fioles et la sacoche. **Les verres sortent bleu-vert vif,** cyan, plutôt que vert sombre et sales. **L'encensoir prend des formes de lampe :** un globe sombre au laiton (823607), une petite poire (113195), une gourde ronde (880238), une théière à bec (538659, 570277), une lampe à huile de laiton (974775). **La maigreur et la voussure sortent peu :** des carrures ordinaires, droites ; 823607 et 113195 un peu voûtés. **570277 tourne la tête de trois quarts,** le bec de profil. **823607, le plus sinistre :** le bas du masque cousu, le globe de l'encensoir, la tête penchée. Une ombre peinte au sol sur les six ; **les fioles sont posées derrière la sacoche,** sans en sortir ni tenir à la ceinture : incohérent (le propriétaire) |
| 2 | 3 variantes sur la graine 823607 (`docteur_peste_t2_v1` à `v3`) | La phrase de la ceinture seule, à la place de « a doctor's belt around his waist over the coat with small glass vials and a worn leather satchel » : v1 « …, a row of small glass vials held upright in leather loops along the belt on one hip, and a worn leather satchel hanging on the other hip » ; v2 « … with a worn leather satchel at his hip, its flap open, the necks of small glass vials sticking out of the satchel » ; v3 « … with a worn leather satchel at his hip, and small glass vials hanging from the belt in front of the satchel on short leather straps » | **v2, la sacoche ouverte**, à reporter sur la pose du tour 1 (le propriétaire) | **Les fioles tiennent sur les trois :** v1 une rangée de six fioles debout dans des passants, le long de la ceinture, la sacoche sur l'autre hanche ; v2 les cols des fioles qui sortent de la sacoche ouverte, le plus cohérent ; v3 deux petites fioles pendues à des lanières, peu lisibles. **Mais la pose a bougé :** le corps tourne de trois quarts vers la droite (v1 et v2 nettement, v3 un peu), le bec de profil sur v1 et v2 ; **l'encensoir passe dans la main de la canne,** et l'autre main, vide, se pose près de la sacoche. Une phrase plus longue sur une graine retenue déplace la pose, même quand elle ne parle que d'un accessoire |
| 3 | 3 variantes sur la graine 823607 (`docteur_peste_t3_v1` à `v3`), puis leur sacoche greffée sur la figure du tour 1 (`.work/docteur_peste_t3_greffe_v1` à `v3`) | Une phrase de la sacoche aussi courte qu'au tour 1, à la place de « with small glass vials and a worn leather satchel » : v1 « with a worn leather satchel full of small glass vials » ; v2 « with an open worn leather satchel of small glass vials » ; v3 « with small glass vials in an open worn leather satchel ». La greffe : le rectangle x 560 à 775, y 690 à 1005, la sacoche, la ceinture voisine et la main, fondu sur 6 pixels, sur la figure du tour 1 ; la greffe de v2 reprise sans couture (`.work/docteur_peste_t3_greffe_v2c`) : les fioles du tour 1 au-dessus de la ceinture (x 575 à 690, y 675 à 760), puis la sacoche (x 575 à 720 jusqu'à y 792, sous la manchette, puis jusqu'à 748), fondu sur 1,5 pixel | **greffe v2** (le propriétaire) | **La pose du tour 1 tient sur les trois,** de face, la canne à gauche de l'écran. **Les fioles sont dans la sacoche :** v1 et v2 dans une poche ouverte sur le devant, v3 les cols qui sortent du haut de la sacoche ouverte, la lecture de v2 du tour 2. **Mais l'encensoir devient un bol suspendu à trois chaînes, une louche dedans,** sur les trois : le globe du tour 1 est perdu. **Les greffes gardent le globe et la pose du tour 1 :** v1 et v2 laissent une couture claire sur le manteau, à droite de la sacoche ; **la greffe de v3 est propre,** les fioles qui sortent de la sacoche ouverte |

## Après la génération

**La figure :** `docteur_peste_figure_brute.png` est la graine 823607 du tour 1 ; `docteur_peste_figure.png` est la greffe v2 du tour 3, reprise sans couture : la sacoche ouverte et ses fioles de v2 sur la pose, le globe et la canne du tour 1. La première greffe laissait une bande claire à droite de la sacoche et un flou sur la manchette ; un masque qui contourne la manchette, fondu sur 1,5 pixel au lieu de 6, les efface.

**Étape 4, l'anatomie :** une tête, le masque à bec ; deux mains gantées, la canne dans la droite (à gauche de l'écran), la chaîne de l'encensoir dans la gauche ; deux pieds. La sacoche ouverte à la hanche gauche de l'écran, quatre fioles dans sa poche avant. Rien à corriger.

**Étape 5, le masque :** `python comfy_masque.py ../sprites/peste/tier_4/docteur_peste_figure.png ../sprites/peste/tier_4/docteur_peste_masque.png` : propre ; la canne, la chaîne et l'encensoir gardés entiers, l'ombre peinte au sol retirée. Contrôle : `.work/docteur_peste_masque_controle.png`.

**Étape 6, la grille :** `python creature_grille.py ../sprites/peste/tier_4/docteur_peste_figure.png ../sprites/peste/tier_4/docteur_peste_masque.png ../sprites/peste/tier_4/docteur_peste.aseprite --taille-h 8 --taille-l 5` : 166 × 346, la créature en 158 × 330, 24 couleurs, la hauteur a décidé. Le plus étroit du tier 4 : une silhouette humaine droite, sans ailes ni carrure. Rejouée dans `.work/` à `H7` (144 × 300) et `H9` (173 × 360) pour comparer. **Le propriétaire a retenu `H7`** (07/12/2026) : la grille rejouée dans le dossier, 152 × 316, la créature en 144 × 300, 24 couleurs, la hauteur a décidé.

**Étape 7, l'arc :** `python creature_arc.py .work/docteur_peste_arc 0=../sprites/orc/tier_4/chaman_orc.aseprite 1=../sprites/elementaire/tier_4/elementaire_givre.aseprite 2=../sprites/peste/tier_4/docteur_peste.aseprite 3=../sprites/elementaire/tier_4/elementaire_foudre.aseprite 4=../sprites/chevalier/tier_4/chevalier_spectral.aseprite --heros .work/heros_paladin.png` : la tête à 109 pixels sous la barre, à la place 2, en `H8`. Le manteau noir se fond un peu dans le donjon ; le bec ivoire, le bord du chapeau, la sacoche et le laiton de l'encensoir le détachent. Sur le cimetière, il est chez lui. La comparaison des tailles : `.work/docteur_peste_tailles` avec le Chevalier spectral, les trois hauteurs et le Chaman.

**Les ancres du moteur,** en pixels du sprite à `H7` (contrôle : `.work/docteur_peste_ancres_controle.png`) : la tête, entre les verres du masque, **(76, 43)** ; la pointe du bec, **(91, 77)** ; **l'encensoir, d'où sort le miasme**, le globe centré sur **(137, 251)** ; la main de l'encensoir, **(136, 178)** ; la main de la canne, **(16, 158)**, et le bout de la canne au sol, **(23, 302)** ; la sacoche, **(109, 175)** ; les pieds, **(54, 299)** et **(105, 299)**. Le miasme, une fumée verdâtre qui bouge, ne se peint pas : il part du globe et peut monter vers le bec.
