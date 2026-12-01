# Brief — Slime d'orage (slimes, tier 1)

**État :** **livré sur la grille fine ×1, design et taille validés par le propriétaire le 01/12/2026** (étape 7, dans l'arc, à côté du Slime, du Slime de givre et du Slime de braise, sur la forêt, le donjon et le cimetière), à **`H1`** et non à `L1` : la créature fait 105 × 120, la hauteur du Slime ; la figure est la graine 755136 du tour 1, telle quelle.
**État précédent, jusqu'au 01/12/2026 :** en cours — refait de zéro à partir du bloc 2 ; brief complet validé, deux tours ; la mise sur la grille à `L1` (120 × 137, le plus haut des slimes), jamais validée, est aux archives : `art_src/archives/sprites/slimes/tier_1/2026-12-01_slime_orage_a_L1/`. Le premier Slime d'orage, sous un guide en contours (graine 234178 v2), refait de zéro parce que son nuage en anneau lui donnait une forme de gâteau à étages et le guide un rendu en aplats, est aux archives avec son brief, ses quatre tours et son guide : `art_src/archives/sprites/slimes/tier_1/2026-12-01_premier_slime_orage/`.

## 1. Identité

Proposé par l'agent le 01/12/2026, d'après le catalogue des ennemis (§2), le cadrage du bestiaire (B44, B53, B71) et les briefs du Slime de givre et du Slime de braise, **validé tel quel par le propriétaire le 01/12/2026** :

- **Famille :** `slimes` : `art_src/sprites/slimes/tier_1/`.
- **Nom de la forme :** `slime_orage` (fichiers `slime_orage_*`).
- **Tier :** 1.
- **Lignée :** une créature neuve, générée de zéro (B44). Elle reprend en mots la silhouette des élémentaires, fixée par le Slime de givre et tenue par le Slime de braise : une goutte de gelée, la base étalée en lobes, deux yeux simples sans bouche, aucun geste ; et, à sa place, ce qui dit l'élément (le givre : des cristaux au dos et un anneau de glace au pied ; la braise : une croûte fendue et un anneau de charbons ; ici, l'orage). Pas d'image de départ.
- **Biome :** la forêt, comme les trois autres slimes ; le contrôle se fait dans l'arc, sur les trois décors de combat (étape 7).
- **Ce qu'il fait en combat** (catalogue, pour mémoire) : 18 PV, 4 dégâts, le plus dur des trois élémentaires ; chaque coup pose 1 Foudre ; il riposte : le héros qui l'attaque a une chance sur deux de prendre 1 Foudre (B71). Ce brief ne décrit que le sprite.
- **Ce que l'image doit dire :** l'orage, d'un coup d'œil, distinct du Slime (vert bleuté), du Slime de givre (blanc et bleu) et du Slime de braise (rouge-orange et charbon).

**Résumé validé (01/12/2026) :** le Slime d'orage, `slime_orage`, de tier 1, dans la famille `slimes` ; une créature neuve, générée de zéro, sur la silhouette des élémentaires ; dans la forêt ; l'orage se lit d'un coup d'œil, distinct des trois autres slimes.

## 2. Corps et pose

Proposé à nouveau par l'agent le 01/12/2026, après le premier Slime d'orage, **validé tel quel par le propriétaire le 01/12/2026**. Ce que ses quatre tours ont appris :
- **« storm cloud » appelle un nuage qui flotte au-dessus du slime,** où que le prompt le place : douze images sur douze sans guide, six sur six sous un guide qui le traçait autour du corps.
- **Sous le guide, le nuage en anneau a donné un gâteau à étages,** et un rendu en aplats cernés de noir, loin des gelées brillantes de la famille.
- **Ce qui a marché :** les veines jaunes fines dans la gelée violette (dès le tour 1) ; trois éclairs jaunes pleins sur le sommet ; le visage lilas plus clair, où les yeux se lisent ; la flaque au pied, sur toutes les images.

La proposition :
- **Humanoïde :** non. **Génération libre, sans guide :** c'est elle qui donne la gelée brillante de la famille.
- **Morphologie :** la silhouette des élémentaires : une goutte de gelée plus large que haute à la base, le sommet arrondi, la base étalée en lobes, aucun membre. **Ce qui dit l'orage :**
  - **la gelée elle-même a la matière d'un ciel d'orage :** violet sombre, avec, dans sa masse, des volutes plus sombres, comme des nuées qui roulent sous sa surface. Le mot « cloud » reste hors du prompt ;
  - **des veines d'éclair jaunes, fines, en zigzag,** qui courent dans la gelée, comme au premier tour ;
  - **trois petits éclairs jaunes pleins plantés sur le sommet,** à la place des cristaux du givre et des charbons de la braise ;
  - **la flaque d'eau de pluie sombre au pied,** en anneau mince.
- **Pas de nuage détaché, pas d'éclair qui tombe ou qui jaillit, pas d'étincelle, pas de pluie, pas de halo** (une créature n'est jamais transparente).
- **Orientation, geste, ton :** comme les trois autres slimes : de face, sans geste, l'air inoffensif, deux yeux simples sans bouche sur un visage plus clair. C'est l'orage qui dit la menace.
- **Taille :** la boîte des slimes, **`L1`** ; rejouée à **`H1`** au contrôle dans l'arc, à la demande du propriétaire (voir « Après la génération »).
- **Le premier tour :** l'étalonnage, en génération libre sous Z-Image et elusarca, le slime seul, nommé en tête du prompt.

**Résumé validé (01/12/2026) :** en génération libre, sans guide ; la goutte des élémentaires, plus large que haute, la base en lobes, sans membre ; une gelée violet sombre à la matière de ciel d'orage, des volutes plus sombres roulant sous sa surface, sans le mot « cloud » ; des veines d'éclair jaunes, fines, en zigzag ; trois petits éclairs jaunes pleins plantés sur le sommet ; une flaque d'eau de pluie sombre au pied ; ni nuage détaché, ni éclair qui tombe ou jaillit, ni étincelle, ni pluie, ni halo ; de face, sans geste, l'air inoffensif, deux yeux sans bouche sur un visage plus clair ; dans la boîte `L1`.

## 3. Équipement

Proposé par l'agent le 01/12/2026, en miroir des deux autres élémentaires, **validé tel quel par le propriétaire le 01/12/2026**. La question de l'arme et du bouclier ne s'applique pas : c'est un slime.

- **Ce qui tient lieu d'arme :** rien de plus que les veines d'éclair et les trois éclairs du sommet. Ils portent à eux seuls l'idée de la Foudre.
- **Accessoires :** **explicitement aucun** : rien de pris dans la gelée (ni os, ni pierre, ni objet), pas de paratonnerre, pas de chaîne, pas de couronne. Le générateur ajoute volontiers une sphère d'énergie ou un noyau lumineux : « glowing core, energy orb, plasma ball, gem » vont aux exclusions.
- **État, facture :** une gelée épaisse, opaque et brillante, comme celle des trois autres slimes, avec ses reflets ; les volutes sombres dans sa masse, sous la surface, jamais au-dessus d'elle ; les veines nettes et fines ; les trois éclairs pleins, à bords nets ; au pied, l'eau de la flaque, plate et sombre. Sans brume, sans vapeur, sans gouttes qui tombent (elles se détoureraient comme du fond).

**Résumé validé (01/12/2026) :** ni arme ni bouclier ; les veines et les trois éclairs portent la Foudre ; aucun accessoire, rien dans la gelée (« glowing core, energy orb, plasma ball, gem » aux exclusions) ; une gelée épaisse, opaque et brillante, comme la famille ; les volutes sous la surface ; veines fines, éclairs pleins à bords nets ; une flaque plate et sombre ; ni brume, ni vapeur, ni gouttes.

## 4. Tenue, couleurs, style

Proposé par l'agent le 01/12/2026, d'après le bloc 4 du premier Slime d'orage, que ses tours ont confirmé, **validé tel quel par le propriétaire le 01/12/2026** :

- **Tenue :** aucune : la gelée.
- **Couleur du corps :** une gelée **violet-indigo sombre, couleur de ciel d'orage**, brillante. Le violet le sépare des trois autres : le vert bleuté du Slime, le blanc et bleu du givre, le rouge-orange de la braise.
- **Les volutes :** un **indigo presque noir**, dans la masse de la gelée.
- **Veines et éclairs :** un **jaune vif qui tourne au blanc** au cœur : le seul ton vif, l'accent. C'est la couleur de la Foudre dans le jeu (B32) : le halo jaune de la Foudre chargée s'y accorde sans le couvrir.
- **La flaque du pied :** un **bleu-gris très sombre**, avec un reflet violet.
- **Yeux :** noirs, comme la famille, sur un visage **violet lilas, plus clair** : au premier essai, c'est ce visage qui les a rendus lisibles.
- **Le fond du générateur :** un **gris pâle froid**, comme le Slime de braise : un ocre ou un jaune pâle seraient trop proches des éclairs pour le détourage.
- **Ce qu'il ne doit pas être :** mignon (ni joues, ni sourire, ni yeux d'anime) ; un nuage, flottant ou enroulé ; un élémentaire d'éclairs qui crépite ; un orbe d'énergie ; vert, sarcelle, bleu clair, blanc ou orange ; transparent. Aux exclusions, en plus de la base et du tier : « cloud, storm scene, rain, falling drops, mist, vapor, lightning bolt striking, electric arcs, sparks, halo, glowing aura, energy orb, plasma ball, green, teal, light blue, white, ice, orange, red, transparent, translucent, see-through, blush, smile, open mouth, sparkling eyes, anime ».

**Résumé validé (01/12/2026) :** pas de tenue ; une gelée violet-indigo sombre et brillante ; des volutes indigo presque noir dans sa masse ; veines et éclairs jaune vif, blancs au cœur, la couleur de la Foudre (B32) ; une flaque bleu-gris très sombre au reflet violet ; deux yeux noirs sur un visage violet lilas plus clair ; généré sur gris pâle froid ; ni mignon, ni nuage, ni éclairs qui crépitent, ni orbe, ni vert, bleu clair, blanc ou orange, ni transparent.

## Le prompt en cours

Proposé par l'agent le 01/12/2026, **validé avec le brief complet par le propriétaire le 01/12/2026**. **Tour 1, l'étalonnage** : le slime seul, en génération libre, sans guide. Il reprend le prompt du premier Slime d'orage et ce qui y a marché (les veines « zigzag », le visage lilas, la flaque posée au sol autour de lui, la lumière dite par les veines), avec deux changements : **le nuage passe dans la matière de la gelée**, « holding darker swirls rolling under its surface like a stormy sky », le mot « cloud » hors du prompt ; **la gelée est dite brillante**, « glossy … with soft highlights », comme celle de la famille. Les pointes deviennent « three small short solid yellow zigzag spikes planted on its rounded top ». Sous Z-Image, la pondération est retirée et le négatif ne joue pas ; les exclusions restent écrites pour mémoire.

- **Prompt :** dark fantasy pixel art of a storm slime, a small gelatinous blob creature shaped like a low wide drop, wider than tall, its glossy dark violet-indigo jelly holding darker swirls rolling under its surface like a stormy sky, thin bright yellow zigzag veins running through the jelly, three small short solid yellow zigzag spikes planted on its rounded top, its base spreading on the ground in soft lobes inside a thin ring of flat dark rainwater puddle around it, thick opaque glossy jelly with soft highlights, the light only in the thin zigzag veins, two small simple solid black oval eyes on its lighter lilac-violet face, no mouth, no limbs, simple readable silhouette, low detail, chunky simple shapes, flat colors, simple shading, front view, facing the viewer, sitting still, nothing else in the image, full body, isolated on a solid flat uniform pale cool grey background, no texture, muted dark violet-indigo storm jelly, almost black indigo swirls, bright yellow veins and spikes turning white at their core, very dark blue-grey puddle, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, highly detailed, intricate, detailed anatomy, chibi, cloud, storm scene, rain, falling drops, mist, vapor, lightning bolt striking, electric arcs, sparks, halo, glowing aura, energy orb, plasma ball, green, teal, light blue, white, ice, orange, red, transparent, translucent, see-through, blush, smile, open mouth, sparkling eyes, anime, glowing core, gem, objects, crown, hat, lightning rod, chain
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, 6 graines neuves, depuis `art_src/tools/` :
  `python comfy_gen.py slime_orage_r1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"` (le préfixe `slime_orage_r` sépare les images de ce second essai de celles du premier, `slime_orage_t`).
- **Guide :** aucun.
- **Taille à la grille :** `--taille-l 1`, comme les trois autres slimes.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (01/12) | 6 graines neuves : 755136, 646124, 779293, 437984, 921857, 174631 | L'étalonnage du second essai : le slime seul, en génération libre, Z-Image et elusarca à 0.8, le prompt du brief | **755136**, retenue par le propriétaire le 01/12/2026 | **Plus aucun nuage, sur les six** : sans le mot « cloud », l'orage reste dans la gelée. La gelée est brillante, violet sombre, avec ses volutes ; les veines jaunes fines et le visage lilas sortent sur les six, la flaque au pied aussi. **Mais les volutes se peignent en mèches qui tombent,** comme une chevelure ou un capuchon, sur 646124, 779293, 921857 et 174631. **Les pointes ne se lisent en éclairs que sur 755136** (deux zigzags jaunes, l'un penché) ; ailleurs, ce sont des cônes, des cristaux ou des flammes jaunes. La forme est haute, en cloche, sur cinq. **174631** : la seule plus large que haute, basse, la base en lobes sur la flaque, le visage net ; trois pointes en flammes jaunes. **755136** : une goutte ronde aux volutes de gelée, les seuls vrais éclairs. Défauts : une bouche boudeuse sur 646124, **un second visage au bas du corps sur 921857**. Fond gris, beige sur 755136, vert-de-gris sur 646124, 921857 et 174631 |
| 2 (01/12) | 3 variantes sur la graine 755136 (`--seed 755136 --nom slime_orage_r2_v1`…) | Les veines seules : sur cette graine, elles sortaient en courbes douces. « thin bright yellow zigzag veins running through the jelly » remplacé par v1 « … jagged zigzag veins with sharp angles like tiny lightning bolts running across the jelly », v2 « a few thin bright yellow forked zigzag lines branching across the jelly », v3 « thin bright yellow broken zigzag lines with sharp corners running across the jelly » | **755136 du tour 1**, retenue telle quelle par le propriétaire le 01/12/2026 | La graine garde le slime : même goutte, mêmes volutes, même visage, même flaque. **Les veines restent des courbes douces sur les trois** : elles suivent les volutes de la gelée, et aucune tournure ne les casse en zigzag. Ce sont les éclairs du sommet qui bougent : **v1** les détache en deux éclairs fins, blanc-jaune, qui flottent à côté de la tête (le masque les perdrait) ; **v2** en fait deux cornes jaunes ; **v3** garde deux petits zigzags plantés, presque ceux du tour 1. L'image du tour 1 reste la plus juste |

## Après la génération
- **La figure (étape 3), le 01/12/2026 :** l'image de la graine 755136 au tour 1, copiée en `slime_orage_figure_brute.png` et `slime_orage_figure.png`.
- **L'anatomie (étape 4), le 01/12/2026 :** deux yeux, pas de bouche, aucun membre ; deux éclairs plantés au sommet (le brief en voulait trois : la graine en donne deux, le propriétaire l'a gardée ainsi) ; des veines jaunes en courbes, qui suivent les volutes ; cinq lobes au pied. Rien à corriger.
- **Le masque (étape 5), le 01/12/2026 :** `python comfy_masque.py ../sprites/slimes/tier_1/slime_orage_figure.png ../sprites/slimes/tier_1/slime_orage_masque.png`. Rien effacé avant lui : il garde le slime, ses lobes et ses deux éclairs ; **il laisse la flaque**, peinte comme une ombre bleu-gris claire, que le détourage a prise pour du fond. L'ombre des pieds (`--pieds`) en tient lieu.
- **La grille fine (étape 6), le 01/12/2026 :** `python creature_grille.py ../sprites/slimes/tier_1/slime_orage_figure.png ../sprites/slimes/tier_1/slime_orage_masque.png ../sprites/slimes/tier_1/slime_orage.aseprite --taille-l 1`, `--couleurs` et `--pieds` par défaut. Le sprite fait 128 × 153, la créature 120 × 137, 24 couleurs, 5 pixels en trait d'un pixel ; la largeur a décidé : plus haut que large, c'est le plus grand des quatre slimes.
- **Le contrôle dans l'arc (étape 7), le 01/12/2026 :** `python creature_arc.py .work/slime_orage_arc 0=.work/rat_paire.png 1=../sprites/slimes/tier_1/slime.aseprite 2=../sprites/slimes/tier_1/slime_orage.aseprite 3=../sprites/slimes/tier_1/slime_braise.aseprite 4=../sprites/slimes/tier_1/slime_givre.aseprite --heros .work/heros_paladin_neuf.png`, les quatre slimes ensemble.
- **La taille, rejouée à `H1` (étapes 6 et 7), le 01/12/2026, à la demande du propriétaire :** à `L1`, la créature faisait 120 × 137, la plus haute des quatre slimes. En essai, `python creature_grille.py ../sprites/slimes/tier_1/slime_orage_figure.png ../sprites/slimes/tier_1/slime_orage_masque.png .work/slime_orage_h1.aseprite --taille-h 1` : le sprite fait 113 × 136, la créature 105 × 120, 3 pixels en trait d'un pixel ; la hauteur a décidé. Puis `creature_arc.py .work/slime_orage_h1_arc …`, les mêmes voisins. Le sprite à `L1` est aux archives (`2026-12-01_slime_orage_a_L1/`) ; celui à `H1` le remplace en `slime_orage.aseprite`.
- **La validation (étape 7), le 01/12/2026 :** le propriétaire valide le design et la taille, à `H1`, tel quel.
