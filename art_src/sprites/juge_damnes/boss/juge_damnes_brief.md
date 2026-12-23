# Brief — Le Juge des damnés (juge_damnes, boss)

**État :** **En jeu depuis la vague 4 des biomes (`0.7.4`).** ✅ **livré le 23/12/2026** : le design, la taille (464 × 340) et la tête de carte sont validés par le propriétaire dans l'arène des Enfers. **Sans balance :** elle passe au moteur, par décision du propriétaire du même jour.

## 1. Identité

- **Ce qui est décidé** ([M75 à M80](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : le boss des Enfers qui interdit un type de cartes à chaque tour et fait payer les fautes ; le Maillet, coup léger, la Sentence, coup lourd ; une balance qui penche avec les fautes. Un seul corps, aucun second sous 50 %.
- **Les pièces :** le corps et son ombre ; une tête de carte, son seul visage. **La balance de M80 n'est plus une pièce du sprite** (propriétaire, 23/12, après l'avoir vue pendue à sa main en trois états) : elle n'a rien de physique, le moteur l'affiche en combat, par-dessus le joueur.
- **Famille :** `juge_damnes`, sans autre forme. Le nom du dossier est de l'agent.
- **Lieu :** les Enfers, sous le [soleil noir](../../../decors/hell/arene/hell_arene_soleil_noir_brief.md).
- **Qui il est** (choix du propriétaire, 23/12/2026) : **le roi-juge sur son trône**, un ancien roi, sévère, qui juge les morts depuis toujours. Assis, massif, il ne se lève pas : il condamne. Écartés : le magistrat debout, la bête-juge.
- **Référence :** une image donnée par le propriétaire au bloc 2, **pour la pose et la taille du trône**. Décrite en mots ici ; elle n'entre dans aucune génération et n'est pas versée au dépôt.
- **À éviter :** les yeux bandés (le Tourmenteur et le Sonneur de glas sont déjà aveugles) ; un crâne couronné (le Roi exhumé).

## 2. Corps et pose

- **La pose de la référence** (23/12/2026) : assis de face, le buste penché en avant, la tête un peu baissée ; une jambe repliée à plat sur l'assise, l'autre descendue, le pied au sol ; un avant-bras posé sur la jambe repliée, l'autre main sur le genou levé. Il occupe le trône sans raideur, comme chez lui.
- **Le trône de la référence :** un bloc de pierre pâle, nu et fendu ; un très haut dossier droit qui dépasse largement la tête, deux accoudoirs en piliers carrés, à peine plus hauts que l'assise, larges de chaque côté du corps ; quelques marches larges devant.
- **La pose finale** (tour 1, 23/12) : assis droit, **jambes croisées**, les deux mains sur les accoudoirs ; le propriétaire la garde, à la place de celle de la référence.
- **La silhouette de la référence aussi** (23/12) : élancé, des cornes fines, une chevelure blanche, une armure sombre à pointes (remplacée au bloc 4 par un costume) ; le visage et les détails sont à nous. Écarté : le colosse barbu.
- **Le dossier raccourci** (23/12) : il dépasse juste les cornes, avec une ou deux marches seulement.
- **La taille :** 464 pixels de haut, trône compris, environ 400 de large ; l'homme assis en fait environ 380. À juger dans l'arène.
- **À distinguer de l'Ange déchu,** qui a aussi des cheveux blancs et une armure : le costume, les cornes, le trône, pas d'ailes ni de halo.

## 3. Équipement

Réponses du propriétaire, le 23/12/2026 :
- **Le maillet** de juge, grand comme une masse, dressé sur la marche et appuyé contre l'accoudoir de gauche (à l'écran), face au joueur. Demandé par le propriétaire au tour 1, à la place du petit maillet posé sur l'accoudoir. Il fait partie du corps.
- **Pas de balance sur lui,** ni à sa main, ni au trône : elle est au moteur (section 1).
- **Les cornes sont à lui,** elles poussent dans ses cheveux. Écartée : la couronne à cornes. Donc ni couronne, ni casque.
- **Rien d'autre :** ni épée, ni bouclier, ni ailes.

## 4. Tenue, couleurs, style

Réponses du propriétaire, le 23/12/2026 :
- **Le visage pâle et froid, visible** sous les mèches blanches : un homme sans âge, les traits durs, les yeux qui luisent. Écarté : le visage dans l'ombre.
- **L'accent violet froid,** pour les yeux et une touche de la tenue. Écartés : l'or, aucun accent ; le cyan est au Cerbère, le rouge se perdrait dans le ciel.
- **Pas d'armure : un air noble, un costume trois pièces de gentleman, noir et blanc.** *Détail proposé par l'agent :* une longue veste noire à basques, un gilet noir ajusté, une chemise blanche à col montant et manchettes, une lavallière blanche, des gants blancs, des bottines noires ; le violet sur la doublure de la veste et une pierre à la lavallière.
- **Le trône :** une pierre gris-beige, plus sombre que les âmes du fond, nue, fendue, tachée de coulures ; le noir du costume s'y détache.
- **Ce qu'il ne doit pas être :** un beau prince de manga, un démon rouge en flammes, un squelette.

## Le prompt en cours

- **La méthode :** le tour 1 cherche l'homme et son trône sans la balance.
- **Recette :** Z-Image Turbo et elusarca à 0.8, génération libre, toile en hauteur : `python comfy_gen.py .work/juge_t1 "<prompt>" --libre --creature --modele zimage --lora-z elusarca-pixel-art.safetensors --lora 0.8 --size 1216x1408 --graines 6`.
- **Prompt :** dark fantasy pixel art of a grim, menacing ancient king of hell seated on a colossal bare stone throne, seen exactly from the front at the viewer's eye level, a tall lean ageless man leaning forward with his head slightly lowered, staring at the viewer, one leg folded flat on the seat, the other leg bent with its foot planted on the ground, his forearm resting on his folded leg, his other wrist resting on his raised knee with his gloved hand closed in a fist and hanging in the empty air beside the throne seat, a cold gaunt pale face with hard stern features and sunken cheeks, two glowing cold violet eyes, long messy white hair falling around his face, two long thin black horns growing up from his hair, wearing an elegant black and white Victorian gentleman's three-piece suit, a long black tailcoat with a dark violet lining, a fitted black waistcoat, a white high-collared shirt with white cuffs, a white cravat pinned with a small violet gem, white gloves, black trousers, polished black ankle boots, a heavy dark wooden judge's gavel lying on the square stone armrest on the left, the throne carved from one massive block of cracked grey beige stone stained with dark streaks, a tall straight plain backrest rising just above his horns, two thick square stone pillars as armrests, two wide stone steps under it, clean readable silhouette, highly detailed, intricate details, rich shading, full body, the whole throne visible, nothing else in the image, isolated on a solid flat uniform medium neutral grey background, no texture, 16-bit, crisp pixels
- **Prompt du tour 2, pour la repeinte du maillet :** dark fantasy pixel art of a grim, menacing ancient king of hell seated on a colossal bare stone throne, seen exactly from the front at the viewer's eye level, a tall lean ageless man sitting upright, staring at the viewer, his legs crossed, both gloved hands resting on the armrests, a cold gaunt pale face with hard stern features and sunken cheeks, two glowing cold violet eyes, long messy white hair falling around his face, two long thin black horns growing up from his hair, wearing an elegant black and white Victorian gentleman's three-piece suit, a long black tailcoat with a dark violet lining, a fitted black waistcoat, a white high-collared shirt with white cuffs, a white cravat pinned with a small violet gem, white gloves, black trousers, polished black ankle boots, a huge heavy judge's gavel of dark polished wood with two brass bands standing on the stone step on the left, its big round wooden head resting on the step and its long straight handle leaning upright against the front of the armrest pillar, the throne carved from one massive block of cracked grey beige stone stained with dark streaks, a tall straight plain backrest rising just above his horns, two thick square stone pillars as armrests, two wide stone steps under it, clean readable silhouette, highly detailed, intricate details, rich shading, full body, the whole throne visible, nothing else in the image, isolated on a solid flat uniform medium neutral grey background, no texture, 16-bit, crisp pixels
- **Exclusions :** aucune : Z-Image les ignore. Hors du prompt : « judge » comme personnage, « demon », « anime », « crown ».
- **Taille à la grille :** `--hauteur 464 --largeur 420`.

## Le journal des tours

| Tour | Graines | Ce qui change | Retenue | Ce qu'on y voit |
|:---|:---|:---|:---|:---|
| 1 (23/12) | six graines neuves, 1216 × 1408 : 474801, 144542, 14466, 561914, 953454, 929625 | Le premier tour, le prompt du brief | **144542, retenue par le propriétaire,** jambes croisées ; le maillet à refaire | **L'homme, le costume, les cornes, le trône et le maillet sortent sur les six,** deux bras et deux jambes partout. **La pose de la référence ne sort sur aucune :** les jambes sont croisées, le dos est droit, les deux mains pendent des accoudoirs. 144542 : le visage le plus dur, creusé, les cheveux blancs les plus vifs ; le maillet tient en l'air. 561914 : une cape en plus, un dossier brisé. 14466 : des taches au visage. 953454 : cheveux blonds. 929625 : la peau orange, le maillet faux. 474801 : de trois quarts |
| 2 (23/12) | la figure au grand maillet repeinte à 0.45 : 398122, 337826 | `creature_juge_figure.py maillet` : le petit maillet retiré, un grand dessiné contre l'accoudoir | 398122, la zone du maillet seule, acceptée par le propriétaire | 398122 : une masse nette, deux bandes de laiton, le manche torsadé. 337826 : une griffe inventée au bout du manche |

## Après la génération

- **La figure :** `juge_damnes_figure_brute.png` est la graine 144542. `python creature_juge_figure.py maillet` retire le petit maillet et dessine le grand ; `fondre` reprend de `juge_damnes_maillet_brut.png` (la graine 398122) la seule zone du maillet.
- **Le masque :** `python comfy_masque.py` sur `juge_damnes_figure.png`.
- **La grille fine :** `python creature_juge_sprite.py ../sprites/juge_damnes/boss/juge_damnes 464 ../sprites/juge_damnes/boss/juge_damnes.aseprite`. Un canevas de 348 × 480, 30 couleurs, les calques `Ombre` et `Corps`. La palette validée est fixée dans le script : la médiane seule jaunissait les cheveux et perdait le violet des yeux.
- **La tête, pour la carte du monde :** `python export_jeu.py ../sprites/juge_damnes/boss/juge_damnes.aseprite ../sprites/juge_damnes/boss/juge_damnes_tete_trone.png --calques Corps --taille 348x480 --tete 110,26,230,146`, puis `python creature_juge_sprite.py tete` en tire `juge_damnes_tete.png`, sans le trône ; copiée telle quelle, c'est `head.png` dans le jeu. Écartée : la tête devant la pierre, qui se mêlait aux cheveux blancs.
