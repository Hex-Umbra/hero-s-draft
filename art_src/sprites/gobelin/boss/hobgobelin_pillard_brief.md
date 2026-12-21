# Brief — Le Hobgobelin pillard (boss du Donjon)

**État :** **livré.** Design et taille validés par le propriétaire le 21/12/2026, à 420 pixels ; le sac, en quatre états, validé le même jour (le crevé : A, éventré). La suite, l'ennemi jouable, est une autre demande.

## 1. Identité

- **L'idée** ([M55, M57, M58, M61](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : un pillard qui remplit un sac de l'or qu'il vole au héros, frappe plus fort à mesure que le sac gonfle, puis le lui lance.
- **En combat :** chaque coup vole de l'or, qui tombe dans le sac ; chaque pièce ajoute 0,5 dégât. Au passage sous 50 %, il lance le sac, qui crève. Ensuite il vole le double, et relance un sac tous les trois tours. À sa mort, l'or du sac revient au héros.
- **L'objet qui compte :** le sac, plein, lancé, crevé.
- **Nom :** le Hobgobelin pillard.
- **Lieu :** le Donjon, au sommet de l'acte 3 ; contrôlé dans l'[arène du donjon](../../../decors/dungeon/arene/dungeon_arene_brief.md).
- **Niveau de détail :** celui des boss, le vocabulaire du tier 5 sous Z-Image.
- **Lien avec le Gobelin :** **la même race, en grand et plus musclé** (le propriétaire, 21/12). Il reprend ses longues oreilles pointues et ses yeux jaunes ; son nez est large et cassé, pour dégager le rictus (tour 2). Son dossier : `art_src/sprites/gobelin/boss/`.
- **À surveiller :** un grand corps musclé à la peau verte se confondrait avec l'[Orc](../../orc/tier_3/orc_brief.md) ; la carrure (bloc 2) et la couleur (bloc 4) l'en séparent.

**Résumé validé :** un gobelin devenu chef, grand et musclé, qui remplit un sac de l'or qu'il vole et le lance sous 50 % ; boss du Donjon, au niveau de détail des boss.

## 2. Corps et pose

Réponses du 21/12 (le port du sac choisi par le propriétaire, le reste proposé et non repris) :
- **Orientation :** de face, à hauteur d'yeux.
- **Carrure :** grand et musclé, épaules larges et taille fine, bras longs, muscles secs ; la grosse tête du Gobelin, ses longues oreilles étalées sur les côtés. L'Orc est trapu, à petite tête ; lui est élancé.
- **Geste :** un pas en avant, penché vers le joueur, un rictus avide. **Une main, à bout de bras, serre le col du sac, qui traîne au sol à côté de lui** ; l'autre tient l'arme. Écartés : le sac sur l'épaule, le sac serré contre lui.
- **Taille :** environ 420 pixels de haut, entre le Bourreau (390, hache comprise) et la Bête énorme (460) ; à juger dans l'arène.

**Résumé validé :** de face, élancé et musclé, penché vers le joueur, il traîne son sac au sol d'une main et tient son arme de l'autre.

## 3. Équipement

Réponses du 21/12 (le sac à part choisi par le propriétaire, le reste proposé et non repris) :
- **L'arme :** un hachoir énorme à lame large et courbe, tenu pointe en bas (choisi par le propriétaire au tour 3) ; les ébréchures se posent par le code. Pas de bouclier.
- **Le sac se fait à part de la figure,** sur ses propres calques, comme la cage de la Bête (`tools/creature_loup_garou_cage.py`) : le Pillard se génère seul, le poing fermé, et le sac vient se placer dans son poing. **Quatre états :** presque vide, à moitié, plein, crevé ; le sac lancé est le sac plein, que le moteur déplace. Le code en donne la forme, ComfyUI peint la toile, pour que la matière aille avec le corps.
- **Sa facture :** une grosse toile rapiécée, nouée d'une corde, des pièces d'or qui dépassent quand il est plein.

**Résumé validé :** un gros coutelas courbe ébréché dans une main ; l'autre, fermée, tient un sac de toile fait à part, en quatre états.

## 4. Tenue, couleurs, style

Réponses du 21/12 (la peau choisie par le propriétaire, le reste proposé et non repris) :
- **Peau : rouille,** un brun-rouge terne, sur une planche de quatre teintes posées dans l'arène avec l'Orc. Écartés : le vert olive (la teinte de l'Orc), l'ocre jaune, le gris ardoise.
- **Tenue :** un butin dépareillé : une seule épaulière d'acier cabossée, un baudrier et une ceinture de cuir usé, un pagne sombre, des bandes aux avant-bras, pieds nus.
- **Accents :** l'or volé, en petites touches : des anneaux aux oreilles, un collier de pièces. Les yeux jaunes du Gobelin.
- **Le sac :** une toile beige-gris, qui tranche sur la peau rouille.
- **À éviter :** un roi ou un marchand, une armure complète, un air comique ou mignon ; un Orc : ni défenses, ni corps trapu. Sous Z-Image, ces mots ne s'écrivent nulle part : on dit ce qu'on veut à la place.

**Résumé validé :** un hobgobelin à la peau rouille, harnaché de cuir et d'une épaulière dépareillée, de l'or volé aux oreilles et au cou.

## Le prompt en cours

- **Recette :** Z-Image Turbo et elusarca à 0.8, en génération libre : `--libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8`.
- **Vocabulaire :** celui du tier 5, avec la matière en mots. **Fond :** gris pâle froid, qui va à une peau rouge-brun (le Slime de braise).
- **L'arme** est dans sa main droite, à gauche de l'image, comme le Gobelin ; **le poing du sac** est à droite de l'image.
- **Prompt complet :** dark fantasy pixel art of a grim, menacing huge hobgoblin raider, one single tall muscular goblin warrior with dull rust red-brown skin, a big goblin head with very long pointed ears spread wide to both sides, a broad crooked nose with a bent bridge, sharp yellow eyes and a greedy grin of small pointed teeth, broad shoulders, a narrow waist, long sinewy muscular arms and long legs, seen from the front at the viewer's eye level, facing the viewer, one foot forward, his upper body leaning toward the viewer, his right hand gripping a huge curved broad-bladed cleaver with a chipped edge held low at his side, his left arm stretched down and away from his body, his left hand clenched into a tight fist at the height of his thigh, a single dented steel pauldron on one shoulder, a worn leather baldric across his bare chest, a wide worn leather belt, a dark ragged loincloth, cloth wraps on his forearms, bare clawed feet, gold rings in his ears and a necklace of gold coins, clean readable silhouette, highly detailed, intricate ornate details, rich shading, worn leather texture, scarred skin texture, dented steel, full body, nothing else in the image, isolated on a solid flat uniform pale cold grey background, no texture, muted colors, 16-bit, crisp pixels
- **Exclusions :** halloween, cute, scenery, landscape, textured background, vignette, gradient background, chibi, multiple figures (pour mémoire : Z-Image les ignore).
- **L'étalonnage (tour 1), six graines neuves :** le prompt sans le coutelas, l'épaulière, le baudrier ni l'or, les deux poings fermés ; ils viennent ensuite, un à la fois, sur la graine retenue.

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 (21/12) | six graines neuves : 830182, 335342, 268834, 970757, 917899, 626866 | L'étalonnage : le prompt sans coutelas, épaulière, baudrier ni or, « both hands clenched into tight fists at the height of his thighs » | **268834** | Six hobgobelins de face, peau rouille, deux bras, deux jambes, rien en trop. **Le nez sort en trompe** (« a long hooked nose ») jusqu'à la poitrine, sur les six. Droits, pas penchés. Les poings sont sortis à demi ouverts, en anneau : bons pour y passer un manche et le col du sac. Un baudrier non demandé sur quatre. 335342 : le meilleur rictus, un pied en avant, le nez le moins long ; 830182 : le plus élancé, les oreilles les plus proches du Gobelin ; 268834 : le plus sombre, la bouche cachée ; 970757 : une tête de crâne, des piquants aux avant-bras ; 917899 : le plus massif, bracelets à poils ; 626866 : couvert d'éclats jaunes |
| 2 (21/12) | trois tournures du nez sur 268834, à la place de « a long hooked nose » : a « a short hooked nose that ends above his mouth » ; b « a hooked eagle-like nose no longer than his chin » ; c « a broad crooked nose with a bent bridge » | Raccourcir le nez | **c**, le propriétaire | Le corps, les oreilles et la pose n'ont pas bougé sur les trois. a : un petit nez, la bouche tombante, deux crocs du bas qui rappellent l'Orc ; b : encore un bec, qui cache la bouche ; c : un petit nez cassé, un large rictus toutes dents dehors, le baudrier refait. Ni a ni c n'ont gardé le nez crochu du Gobelin. La peau tire vers le brun sombre plus que vers la rouille |
| 3 (21/12) | trois tournures du coutelas sur 268834, à la place de la phrase des mains : a « his left hand clenched into a tight fist at the height of his thigh, his right hand gripping a huge curved broad-bladed cleaver, the wide blade pointing down toward the ground » ; b « his right fist clenched around the handle of a heavy curved falchion with a chipped edge, the wide blade hanging straight down along his right leg, his left hand clenched into a tight fist » ; c « in his right hand on the left side of the image a big brutal single-edged war cleaver with a wide notched blade held low, its tip near the ground, his left hand clenched… » | Le coutelas | **a**, le propriétaire, avec le visage du tour 2 c greffé | Une arme au bon poing sur les trois, un corps plus élancé, un pied en avant, le poing du sac fermé en anneau. a : un hachoir énorme, la silhouette la plus forte ; b : un long sabre qui croise la jambe et touche le sol ; c : un cimeterre à garde, dégagé du corps. Aucune lame ébréchée (Z-Image dessine une lame nette). **Le visage a viré au singe sur les trois :** celui du tour 2 c s'y greffe par le code sans raccord visible (même cadrage : 12 pixels d'écart sur a, 0 sur b et c ; un polygone des yeux au menton, fondu sur 3, la teinte ramenée à celle du front) |
| 4 (21/12) | sur le prompt du tour 3 a, graine 268834 : a « a single dented steel pauldron strapped over his left shoulder » avant la ceinture ; b « pierced with gold rings » après les oreilles, et « a necklace of stolen gold coins hanging on his bare chest » ; c les deux | L'épaulière et l'or | **c, corrigée** : retenue (`hobgobelin_pillard_figure_brute.png`, `_figure.png`) | La pose, le hachoir et le poing du sac n'ont pas bougé. a et c : l'épaulière est du côté du baudrier, à gauche de l'image, et un second manche d'arme dépasse derrière elle ; b : l'or seul, sans baudrier, le nez redevenu un bec ; le collier pend des boucles d'oreilles. Le visage redevient un singe sur a et c. **Proposé : c, le second manche effacé (le fond de la même rangée), le visage du tour 2 c greffé** (décalage 20, 4) |

## Après la génération

- **Anatomie (étape 4) :** deux bras, deux mains, deux jambes, une seule arme. Corrections, par le code, sur la figure du tour 4 c :
  - **le second manche** derrière l'épaulière, effacé : dans un polygone tracé autour de lui, le fond de la même rangée ;
  - **le visage du tour 2 c, greffé :** un polygone du haut du nez au menton, décalé de (20, 4), fondu sur 2,5 pixels, la teinte ramenée à celle du front, canal par canal ;
  - **trois entailles** dans le tranchant du hachoir, de 20 à 30 pixels dans la figure, au fond de la figure, bordées d'un liseré d'acier clair ;
  - **la peau vers la rouille** (force 2, « rouille franche », choisie par le propriétaire sur trois) : pour les teintes de −45 à 27° et de saturation au-dessus de 0,2, la teinte va à 6° dans l'ombre et 17° dans la lumière, la saturation gagne 28 % (sauf l'intérieur des oreilles, déjà vif) et la clarté 14 % ; les dents, plus claires que 0,82, ne changent pas.
- **Masque (étape 5) :** BiRefNet, propre du premier coup ; l'ombre peinte au sol est partie, l'anneau du poing est resté ouvert.
- **Tailles essayées (étape 7) :** 390, 420 et 450 (`creature_grille.py --hauteur`), une par une : `creature_arc.py` lancé en parallèle sur plusieurs tailles partage un fichier de travail et montre la même partout.
- **La taille : 420, validée par le propriétaire le 21/12/2026** dans l'arène du Donjon : 256 × 420, 24 couleurs, 19 pixels de marge sous la barre du haut. `python creature_grille.py ../sprites/gobelin/boss/hobgobelin_pillard_figure.png ../sprites/gobelin/boss/hobgobelin_pillard_masque.png ../sprites/gobelin/boss/hobgobelin_pillard.aseprite --hauteur 420`

## Le sac

Quatre états : presque vide, à moitié, plein, crevé. **Formes validées par le propriétaire le 21/12/2026.** Le code dessine l'esquisse au cadrage de la figure, ComfyUI repeint la toile.

- Esquisse : `python creature_pillard_sac.py esquisse <vide|moitie|plein|creve> .work/pillard_sac_<état>_base.png`
- Repeinte : `python comfy_gen.py .work/pillard_sac_<état> "<prompt>" --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --guide base --pose 0 --edges 0 --depth 0 --size 1024x1024 --denoise <force> --seed 268834`
- Prompt du sac plein :

  > pixel art, a large bulging burlap loot sack full of gold coins, resting on the ground, coarse grey-beige woven sackcloth with deep folds gathered at a narrow neck tied with rough brown rope, lumpy shapes of coins pushing the cloth from inside, a small tear in the cloth showing shining gold coins, a darker square patch sewn with big light stitches, a few gold coins on the ground, light from the upper left, dark shadowed right side, dark outline, crisp pixels, dark fantasy game asset, single object alone on a plain flat grey background

| Tour | Ce qui change | Vu | Choix |
|:---|:---|:---|:---|
| 1, plein | la force : 0,45, 0,6, 0,75 | 0,45 : forme exacte, toile en facettes de roche, pièce recousue en trou ; 0,6 : vraie toile, plis souples, un coin de col dépasse du poing, damier sur la pièce recousue ; 0,75 : beau sac, mais redessiné, col trop bas pour le poing, ombre peinte derrière | **0,6**, choisie par le propriétaire le 21/12/2026 (`hobgobelin_pillard_sac_plein_brute.png`) |
| 2, les trois autres | un prompt par état, force 0,6 ; crevé aussi à 0,75 | vide et moitié : la même toile que le plein, avec une ombre noire peinte derrière, ôtée au détourage ; crevé 0,6 (A) : éventré, l'or qui coule ; crevé 0,75 (B) : renversé, le col ouvert, sans déchirure | vide et moitié à 0,6 ; crevé : **A, éventré**, choisi par le propriétaire le 21/12/2026 |

- Prompt « presque vide » : `pixel art, a tall limp nearly empty burlap loot sack hanging down from its narrow neck tied with rough brown rope, coarse grey-beige woven sackcloth falling in long vertical folds, a small sagging bottom resting on the ground, light from the upper left, dark shadowed right side, dark outline, crisp pixels, dark fantasy game asset, single object alone on a plain flat grey background`
- Prompt « à moitié » : `pixel art, a half full burlap loot sack resting on the ground, coarse grey-beige woven sackcloth with long loose folds hanging from a narrow neck tied with rough brown rope, the rounded bottom bulging with coins inside, a small darker square patch sewn with a few big light stitches, light from the upper left, dark shadowed right side, dark outline, crisp pixels, dark fantasy game asset, single object alone on a plain flat grey background`
- Prompt « crevé » : `pixel art, a burst burlap loot sack lying flat and collapsed on the ground, crumpled coarse grey-beige woven sackcloth with soft folds, ripped wide open at the front with frayed torn edges, a pile of shining gold coins spilling out of the tear toward the viewer, scattered gold coins on the ground, a loose brown rope at the right end, light from the upper left, dark shadowed right side, dark outline, crisp pixels, dark fantasy game asset, single object alone on a plain flat grey background`

**Mise à la taille du jeu :** `python creature_pillard_sac.py sprites` détoure les quatre images, calme le damier de la pièce recousue du sac plein, les met sur la grille du Pillard avec une palette commune de 20 couleurs, et pose l'ombre. Les trois sacs tenus se superposent derrière `hobgobelin_pillard.aseprite`, milieux et bas alignés.

**L'ombre du Pillard** est large et transparente, centrée sur les deux pieds : `python creature_grille.py … --hauteur 420 --ombre-corps --appui 14`. `--appui` est nouveau : le pied avant est 9 pixels plus haut que l'autre, et l'outil ne cherchait les pieds que sur 4 rangées.

**Les fichiers livrés**, tous au sol à 12 pixels du bas :

| Fichier | Taille | Calques |
|:---|:---|:---|
| `hobgobelin_pillard.aseprite` | 264 × 436 | Ombre, Créature (sans sac : il vient de le lancer) |
| `hobgobelin_pillard_sac_vide.aseprite`, `_sac_moitie`, `_sac_plein` | 460 × 436 | Ombre, Sac ; derrière le Pillard |
| `hobgobelin_pillard_sac_creve.aseprite` | 243 × 96 | Ombre, Sac ; seul au sol |

**La tête, pour la carte du monde :** `hobgobelin_pillard_tete.png`, avec les oreilles et le collier de pièces, choisie par le propriétaire le 21/12/2026 : `python export_jeu.py ../sprites/gobelin/boss/hobgobelin_pillard.aseprite ../sprites/gobelin/boss/hobgobelin_pillard_tete.png --calques Créature --taille 264x436 --tete 60,0,236,176 --eclaircir 1.1`. La vague 3 l'exporte en `head.png`.

**Pour l'intégration :** le sac lancé est le plein, déplacé par le moteur, son calque Ombre masqué en vol. La place du sac crevé au sol n'est pas fixée : la maquette le posait entre le Pillard et le héros.

**À reprendre à la main, si le propriétaire le veut :** les yeux jaunes, petits et peu vifs à cette taille ; sur le sac à moitié, la pièce recousue, un peu brouillée.
