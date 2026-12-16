# Brief — Liche mineure (necromancien, tier 5)

**État :** **livrée le 13/12/2026 sur la grille fine ×1, à `H9`** — brief validé le 12/12/2026 ; figure retenue : la graine **370836** du tour 1 ; deux griffes du bas de la robe retirées par le code (étape 4) ; design et taille validés par le propriétaire à l'étape 7, **à `H9`** dans la boîte `H9 × L7` : `liche_mineure.aseprite` à 263 × 376, la créature 255 × 360 ; **le point d'ancrage du sort du moteur, dans la paume : (222, 111)**. Reste, si le propriétaire le veut : les calques (étape 8) et la retouche à la main (étape 9) : la peau parcheminée sur le crâne, sorti en os nu ; la tache sombre dans l'ourlet de droite, laissée par la correction des griffes ; les glands des manches, à garder ou à effacer.

## 1. Identité

Proposé par l'agent le 12/12/2026, d'après le catalogue des ennemis (§6), la fiche de la vague 9, B186, B269 et le brief du [Nécromancien novice](../tier_3/necromancien_brief.md) :

- **Famille :** `necromancien` : `art_src/sprites/necromancien/tier_5/`. **La forme haute du Nécromancien novice** (le propriétaire, 12/12/2026, option A ; B186 le proposait). Ce choix ne vaut que pour le sprite : la famille de jeu (B2) reste une question P de la vague 9, la signature du Nécromancien (relever les morts) n'étant pas dans le cycle de la Liche.
- **Nom de la forme :** `liche_mineure` (fichiers `liche_mineure_*`) ; en jeu, « Liche mineure ».
- **Tier :** 5, le premier tier 5 du bestiaire : son vocabulaire est encore « à trouver » au workflow, et se proposera avec le brief complet.
- **Ce qu'elle fait en combat** (catalogue, pour mémoire) : un cycle de quatre intentions, se renforcer, une attaque lourde, se soigner, une attaque qui perce l'armure ; le premier ennemi du soin de soi (B46, B68). Ce brief ne décrit que le sprite.
- **Lignée :** le cultiste novice devenu liche, des siècles plus tard, comme le Chevalier déchu devenu le Chevalier spectral. **Ce qu'elle garde de lui, proposé par l'agent, gardé sans correction par le propriétaire :** la robe à capuche **rouge sang terni**, devenue riche et ancienne ; la magie **vert spectral** ; **le crâne tenu dans une paume**, devenu son phylactère. **Ce qui en fait une liche :** un corps squelettique desséché, une peau parcheminée sur les os, des yeux de lueur verte, une couronne ou un diadème.
- **Biome :** forêt, le seul lieu du jeu ; le contrôle se fait sur les trois décors de combat (étape 7), le Nécromancien novice à côté d'elle.
- **Une créature neuve,** qui ne repart d'aucune image ; **un seul sprite**.

**Résumé validé (12/12/2026) :** une liche de tier 5, forme haute du Nécromancien novice (`necromancien/tier_5/`, fichiers `liche_mineure_*`), dans la forêt ; le cultiste devenu liche, qui garde sa robe rouge sang, sa magie verte et son crâne, devenu phylactère ; un seul sprite.

## 2. Corps et pose

**La pose suit une référence du propriétaire** (12/12/2026) : une épingle Pinterest, « The Emerald Soul Reaper » de Drakonverse, marquée « modifiée par IA », <https://fr.pinterest.com/pin/1071153092651194511/>. L'œuvre de quelqu'un d'autre : elle se décrit ici, elle n'est pas versée au dépôt. **On n'en prend que la pose**, les couleurs et l'équipement restant ceux du brief.

Ce que la référence montre :
- **Debout, de face,** à peine tournée, la tête un peu penchée vers le spectateur ; grande et décharnée, une tête de mort sous la capuche, une couronne de pointes au-dessus.
- **Sa main droite** (à gauche de l'image) **tient un long bâton planté droit au sol,** plus haut que sa tête, coiffé d'une grande lanterne de fer ouvragée où brûle la lueur verte ; des chaînes pendent du bâton.
- **Son bras gauche** (à droite de l'image) **tendu de côté, écarté du corps, à hauteur de poitrine,** la main griffue ouverte, les doigts écartés : le geste du sort.
- **La robe** longue, en lambeaux, évasée en traîne large au sol ; des épaulières à pointes.
- **Autour d'elle,** des crânes verts flottants et des volutes de fumée verte : **ils ne vont pas dans le sprite.** Un halo ne passe pas le masque, et ce qui bouge va au moteur (le Chevalier spectral, l'Élémentaire de foudre).

Proposé par l'agent d'après la référence, validé par le propriétaire le 12/12/2026 :
- **Humanoïde :** oui, générée d'abord sans guide ; la paume ouverte se place en phrase, bras levé et écarté (le Chaman orc).
- **Orientation :** de face, tournée vers le joueur.
- **Debout,** la robe au sol, pas en lévitation.
- **Le bâton** compte dans la hauteur, comme une arme levée : la créature se jugera à son crâne (le Squelette, la Faucheuse). Sa lanterne peut être **le phylactère** (bloc 3).
- **Taille :** une boîte **`H9 × L7`**, 360 × 300 au plus : `H9` dépasse le tier 4 (`H8`) et reste sous `colosse` (`H10`, les boss) ; `L7` plutôt que `L6`, pour le bras tendu et la traîne.

**Résumé validé (12/12/2026) :** debout, de face, grande et décharnée ; la main droite tient un long bâton planté droit au sol, plus haut que sa tête, coiffé d'une lanterne ; le bras gauche tendu de côté à hauteur de poitrine, la main griffue ouverte ; la robe longue en lambeaux, en traîne au sol ; ni crânes flottants ni fumée ; une boîte `H9 × L7`.

## 3. Équipement

Proposé par l'agent le 12/12/2026, validé tel que proposé par le propriétaire le même jour :

- **Arme :** le bâton du bloc 2, tenu de la main droite, planté droit ; une hampe de **fer noirci**, plus haute que sa tête.
- **Le phylactère :** la lanterne de fer ouvragée au sommet du bâton, une cage où brûle son âme en vert spectral ; il remplace le crâne tenu en paume du Nécromancien, la main gauche restant ouverte pour le sort. **La lueur dans la lanterne : peinte dans le sprite,** close dans sa cage, qui la tient au masque ; elle ne bouge pas.
- **Bouclier :** aucun.
- **Accessoires :** la couronne de pointes de fer sur la capuche ; des épaulières à pointes ; des chaînes qui pendent du bâton ; le collier de phalanges du novice, repris pour la lignée.
- **La main ouverte :** vide ; l'effet du sort part de la paume et va au moteur, avec son point d'ancrage.
- **État, facture :** ancienne et ouvragée, le palier le plus riche : du fer noirci gravé, de l'or terni sur la couronne et la lanterne ; le novice n'avait rien de doré, la liche en a.

**Résumé validé (12/12/2026) :** le bâton de fer noirci planté, coiffé de la lanterne-phylactère où son âme brûle en vert, peinte dans le sprite ; ni bouclier ni crâne en main ; la main gauche ouverte et vide, le sort au moteur, ancré dans la paume ; une couronne de pointes de fer sur la capuche, des épaulières à pointes, des chaînes au bâton, le collier de phalanges du novice ; du fer noirci gravé et de l'or terni sur la couronne et la lanterne.

## 4. Tenue, couleurs, style

Proposé par l'agent le 12/12/2026, validé tel que proposé par le propriétaire le même jour :

- **Tenue :** la robe à capuche du novice devenue celle d'une liche : un lourd tissu ancien, **brodé d'or terni** aux bords, la capuche rabattue, en lambeaux au bas, en traîne au sol ; les épaulières de fer noirci par-dessus.
- **Mots à éviter :** « reaper », « grim reaper », « scythe » (la Faucheuse) ; « lich king », qui l'armerait de plates ; « demon ». « skull » et « bone » sont permis ici : son visage est une tête de mort.
- **Le corps :** os ivoire jauni et peau parcheminée brun-gris tendue dessus, aux mains et au visage.
- **La robe :** **rouge sang terni**, plus sombre et plus profond que celui du novice, la lignée se lisant d'un coup d'œil.
- **Les accents :** **le vert spectral**, écrit deux fois seulement : la lanterne et les yeux (le vert répété déteint sur la peau et le fond, le Zombie) ; l'or terni ; le fer noirci.
- **Fond de génération :** **gris moyen**, pour les os clairs (le Squelette, le Nécromancien).
- **À ne pas être :** les exclusions de base et du tier 4 ; ni Halloween, ni mignon ; ni la Faucheuse (robe noire, faux), ni un roi-liche en armure ; pas de vert partout comme sur la référence.

**Résumé validé (12/12/2026) :** la robe à capuche du novice devenue robe de liche, un lourd tissu ancien rouge sang terni, plus sombre que le sien, brodé d'or terni aux bords, en lambeaux et en traîne ; des os ivoire jauni sous une peau parcheminée brun-gris ; le vert spectral à la lanterne et aux yeux seulement ; l'or terni et le fer noirci ; un fond gris moyen ; ni Halloween, ni Faucheuse, ni roi-liche en armure, ni vert partout.

## Le prompt en cours

**Validé avec le brief complet le 12/12/2026,** tenu au premier tour. En génération libre, sous Z-Image Turbo et elusarca, six graines neuves au premier tour (l'étalonnage) :

`python comfy_gen.py liche_mineure_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --graines 6 --exclure "<exclusions>"`

**Le vocabulaire du tier 5, proposé** (le workflow le marque « à trouver ») : celui du tier 4, un cran plus riche par l'ornement ; « intricate ornate details » à la place de « intricate details », l'ornement étant ce que le novice excluait (« ornate, rich ») et ce que la forme haute gagne ; l'aura toujours écrite dans la matière, jamais en « aura » ou en « glow ».

> clean readable silhouette, highly detailed, intricate ornate details, rich shading, + la matière en mots, propre à la créature (ici : engraved blackened iron, heavy embroidered fabric, dried parchment skin, carved bone) ; aux exclusions : cartoon, flat shading, simple shapes, mobile game, glossy, halo

**Le prompt :**

> dark fantasy pixel art of a grim, menacing lich, an ancient undead sorcerer, tall and emaciated, a skull face with dried brown-grey parchment skin stretched over yellowed bone, two small points of spectral green light in its dark eye sockets, wearing a heavy hooded robe of deep dark blood-red ancient fabric embroidered with tarnished gold along its edges, the hood raised over its head, a crown of sharp blackened iron spikes rimmed with tarnished gold on top of the hood, spiked blackened iron pauldrons over its shoulders, a necklace of finger bones around its neck, the robe long and tattered at the bottom, spreading into a wide trailing hem on the ground, standing, its head tilted slightly toward the viewer, its right hand gripping a tall blackened iron staff planted straight in the ground, the staff taller than its head, topped by an ornate engraved iron lantern trimmed with tarnished gold, an iron cage in which a spectral green soul flame burns, heavy iron chains hanging from the staff, its left arm lifted and stretched out sideways away from its body, its bony clawed left hand held out at chest height with the palm open and the skeletal fingers spread, clean readable silhouette, highly detailed, intricate ornate details, rich shading, engraved blackened iron, heavy embroidered fabric, dried parchment skin, carved bone, seen from the front, facing the viewer, full body, isolated on a solid flat uniform medium grey background, no texture, yellowed ivory bone with brown-grey parchment shading and deep umber shadows, 16-bit, crisp pixels

**Les exclusions** (sous Z-Image, le négatif ne joue pas : elles valent pour la trace, ce qu'on refuse s'écrit en positif dans le prompt) :

> halloween, cute, scenery, landscape, ground details, parchment, paper texture, grunge, textured background, vignette, gradient background, stains, chibi, cartoon, mobile game, glossy, flat shading, simple shapes, halo, reaper, scythe, black robe, green robe, full plate armor, shield, sword, floating skulls, smoke, levitating

## Le journal des tours

| Tour | Variantes | Ce qui change | Graine retenue | Pourquoi |
|:---|:---|:---|:---|:---|
| 1 | 6 graines neuves : 648721, 446962, 223138, 590011, 935615, 370836 (`liche_mineure_t1`) | Premier tour, l'étalonnage : le prompt du brief en génération libre (Z-Image, elusarca 0.8, 1024 × 1536, 8 pas, CFG 1) | | **La créature sort sur six images sur six :** de face, debout, la robe rouge sombre bordée d'une large broderie d'or terni, en traîne au sol ; la couronne de pointes de fer sur la capuche ; les épaulières à pointes ; le bâton de fer noir tenu de la main droite (à gauche de l'image), planté au sol, coiffé d'une lanterne ouvragée où brûle une flamme verte, des chaînes pendantes ; les yeux verts. **L'or n'a pas déteint :** il reste aux bordures, à la couronne et à la lanterne. **Le visage est une tête de mort nue sur les six,** sans peau parcheminée. **La main gauche ne s'ouvre en paume, doigts écartés, que sur 590011 et 370836** ; sur 648721, 223138 et 935615, les doigts se pincent, comme pour tenir un fil ; sur 446962, la main griffue est tendue en avant, plus bas, à hauteur de taille. Le torse : cage thoracique à nu sur 446962 et 935615 ; collier d'os sur 648721 et 223138 ; un chapelet sur 590011 ; un collier en fer à cheval avec une main d'os en pendentif sur 370836. Des coulures aux manches sur 648721, 370836 et 935615. **Un halo vert déborde de la lanterne sur 446962,** un halo pâle sur 590011, dont le fond tourne au gris bleu plus sombre : à surveiller au masque. Les quatre autres fonds sont gris moyen unis. Aucun membre en trop ; un pied osseux sous la robe sur 935615, une main d'os au bas de la robe sur 370836 |

## Après la génération

- **La graine retenue :** **370836** du tour 1, par le propriétaire (12/12/2026), copiée en `liche_mineure_figure_brute.png` et `liche_mineure_figure.png`.
- **Le compte d'anatomie (étape 4) :** une tête, deux bras, deux mains de cinq doigts : la droite serrée sur le bâton, en chair parcheminée ; la gauche ouverte en coupe, paume en l'air, os nus. Un bâton, une lanterne, des chaînes. Le pendentif en main d'os, au collier, est un ornement, pas un membre. Des glands cuivrés pendent des deux manches. **Deux griffes osseuses sortent du bas de la robe,** loin des pieds : à gauche du pied du bâton (x 148 à 245, y 1422 à 1467) et à droite (un os et ses griffes, x 731 à 796, y 1434 à 1478), plus un point isolé (888, 1468).
- **La correction proposée, sur une copie :** `.work/liche_griffes.py`, sur la figure brute : sous la ligne du bas de la robe, les griffes redeviennent du fond (gris 113, 117, 116) ; au-dessus, leurs pixels clairs deviennent l'ombre de la robe (40, 18, 24) ; le point isolé est effacé. Écrit `.work/liche_sans_griffes.png`, l'avant et l'après dans `.work/liche_griffes_avant_apres.png`. **Validée par le propriétaire (12/12/2026),** copiée en `liche_mineure_figure.png` ; la figure brute garde les griffes.
- **Le masque (étape 5) :** `python comfy_masque.py ../sprites/necromancien/tier_5/liche_mineure_figure.png ../sprites/necromancien/tier_5/liche_mineure_masque.png`, BiRefNet ; propre : les chaînes gardées, l'intérieur de leurs maillons vidé, la lanterne et sa flamme entières, sans halo ; les glands des manches gardés ; l'ombre peinte au sol retirée ; rien à effacer de la figure.
- **La grille fine (étape 6) :** `python creature_grille.py ../sprites/necromancien/tier_5/liche_mineure_figure.png ../sprites/necromancien/tier_5/liche_mineure_masque.png ../sprites/necromancien/tier_5/liche_mineure.aseprite --taille-h 9 --taille-l 7` : 263 × 376, la créature 255 × 360, 24 couleurs, 101 pixels en trait d'un pixel de large ; la hauteur a décidé. Le bâton ne dépasse la couronne que de quelques pixels : la liche fait environ 350 de la pointe de la couronne aux pieds, environ 325 du haut de la capuche aux pieds.
- **Le contrôle dans l'arc (étape 7), le 13/12/2026 :** `python creature_arc.py .work/liche_arc 0=../sprites/orc/tier_4/chaman_orc.aseprite 1=../sprites/necromancien/tier_3/necromancien.aseprite 2=../sprites/necromancien/tier_5/liche_mineure.aseprite 3=../sprites/chevalier/tier_4/chevalier_spectral.aseprite 4=../sprites/peste/tier_4/docteur_peste.aseprite --heros .work/heros_paladin.png` (le Paladin : `assets/data/classes/paladin/combat.png`, rogné). La tête à 79 pixels sous la barre du haut, au centre. La silhouette se lit sur les trois décors, portée par les bandes d'or, la tête de mort claire et la lanterne verte, même dans le donjon où la robe se fond ; la couronne, les chaînes, les doigts et les yeux tiennent ; les glands des manches ne font plus que des traits d'un pixel. Au niveau du Chevalier spectral, une tête au-dessus du Nécromancien novice. **Validée à `H9` par le propriétaire (13/12/2026).**
- **Le point d'ancrage du sort du moteur,** sur le sprite livré (canevas 263 × 376, origine en haut à gauche) : **le creux de la main gauche ouverte à (222, 111)**, la paume entre x = 212 et 235, à y = 114 à 116, les doigts levés jusqu'à y = 100. La lueur de la lanterne est peinte : elle n'a pas d'ancrage.
- **Les fichiers :** `liche_mineure_figure_brute.png` (la génération, griffes comprises), `liche_mineure_figure.png` (sans les griffes), `liche_mineure_masque.png` (BiRefNet), `liche_mineure.aseprite`.
- **L'ombre reprise le 16/12/2026,** au test du propriétaire dans le jeu : le calque est vidé, la robe traîne au sol.
