# Brief — Le Noyé (noye, tier 5)

**État :** **En jeu depuis la vague 6 des biomes (`0.7.6`).** livré ; le design et la taille validés par le propriétaire le 26/12/2026

**Le style commun des cinq créatures du Vide** (l'encre, le regard en trou blanc, la flaque) est validé : il est écrit dans le [brief de la Ronce](../../ronce/tier_1/ronce_brief.md). Il se génère au prompt seul, sans esquisse de départ.

## 1. Identité

Validé par le propriétaire le 26/12/2026 :

- **L'idée** ([M120](../../../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)) : l'ombre du tentacule des Abysses, décollée du sol. Un corps rendu par l'eau, qui agrippe, gèle et se nourrit des PV. Pour mémoire, ce brief ne décrit que le sprite.
- **Famille :** `noye`, la créature elle-même ; créature nouvelle, sans autre forme.
- **Tier et lieu :** tier 5, dans le Vide seul, sur [son décor](../../../decors/void/arene/void_arene_statues_brief.md) ; la plus forte des cinq.
- **Le ton :** l'effroi, froid et lent.
- **À ne pas confondre avec :** le Zombie, autre cadavre debout ; la Tentatrice et le Passeur, boss des Abysses à tentacules ; le Tentacule, seul et sans corps.
- **Le signe de sa statue :** quatre tentacules qui poussent de son dos (le nombre est du propriétaire), enroulés en crosse comme la statue, à deux rangs de ventouses. Écartés : un bras devenu tentacule ; des tentacules à la place de la bouche.

## 2. Corps et pose

Validé par le propriétaire le 26/12/2026, sur trois esquisses posées dans l'arène ([page](../../../../docs/presentations/2026-12-26_creatures_vide/index.html)) :

- **Un corps d'homme,** gonflé d'eau, voûté, la tête pendante sous de longs cheveux trempés ; de face, le regard sur le héros.
- **La pose, celle du propriétaire : deux portent, deux dressés.** Deux tentacules plantés au sol, de part et d'autre, soulèvent le corps, qui pend, les pieds dans le vide ; deux autres se dressent au-dessus de lui, enroulés en crosse. Écartées : les quatre plantés ; les quatre dressés, debout ; deux dressés et deux tendus bas, debout.
- **La taille, validée avec le bloc 3 :** `H9`, 360 pixels, environ 290 de large ; il domine les quatre autres sans toucher ses voisins.

## 3. Équipement

Validé par le propriétaire le 26/12/2026 :

- **Aucune arme.** Ce qui en tient lieu :
- **Les quatre tentacules :** épais à la base, effilés au bout, à deux rangs de ventouses rondes sur la face interne, comme la statue ; les deux porteurs plus gros que les deux dressés.
- **Les mains :** deux bras d'homme trop longs, qui pendent ; des doigts longs, en crochets, à demi ouverts.
- **Le givre :** de petits glaçons sous les avant-bras et les épaules, pour dire qu'il gèle ; pas de souffle, pas de brume.
- **Pas de corde, d'ancre ni de chaîne :** rien qui rappelle le Passeur ou les Démons.

## 4. Tenue, couleurs, style

Validé par le propriétaire le 26/12/2026 :

- **La tenue :** un pantalon de marin en lambeaux, arrêté aux genoux, mêlé d'algues noires qui pendent de la taille ; le torse et les pieds nus.
- **La matière,** celle du tier 5 : une peau pâlie devenue noire, gonflée, plissée par l'eau, aux veines en relief ; des tentacules luisants d'humidité, à la peau grenue et aux ventouses cerclées ; des cheveux longs, collés en mèches ; des glaçons taillés net.
- **La tête :** penchée de côté, le visage presque caché par les cheveux, la bouche entrouverte et noire, deux yeux blancs.
- **Les couleurs :** un noir à peine violet dans la masse ; les violets de l'ombre du tentacule, `32255c` à `6e5da6`, sur les seules arêtes éclairées, en haut à gauche, sur le bord des ventouses et les glaçons. Le blanc du Vide (251, 250, 246) pour les yeux seuls, sans lueur. La teinte se reprend par le code (`creature_vide.py teinte noye`).
- **Le pied :** la flaque déchirée, sous les deux tentacules porteurs ; les pieds du corps ne la touchent pas.
- **À éviter :** Cthulhu et l'homme-poulpe, le zombie, le pirate, l'araignée, le sang, la bioluminescence.

## Le prompt en cours

Validé par le propriétaire le 26/12/2026.

> dark fantasy pixel art of a grim, menacing drowned man hanging limp in the air, carried by four huge tentacles growing out of his back, clean readable silhouette, highly detailed, intricate ornate details, rich shading, seen straight from the front, two thick tentacles arching out from his back on each side and planted on the ground like legs, lifting his whole body, his bare feet dangling high above the ground, two thinner tentacles rising up behind his head and curling into hooks, two rows of round ringed suckers along the tentacles, his head tilted to one side, long wet black hair hanging over his face, a dark half open mouth, two blank flat white eyes, two overlong human arms hanging down with long hooked fingers, small sharp icicles under his forearms, bloated wrinkled drowned skin texture with raised veins, wet grainy tentacle skin texture, torn sailor trousers ending at the knees, black seaweed hanging from his waist, his whole body and the tentacles almost pure black, deep violet light only along the upper left edges, no other color, full body, isolated on a solid flat uniform pale grey background, no texture, 16-bit, crisp pixels

- **Exclusions,** pour mémoire (elles ne jouent pas sous Z-Image) : octopus head, cthulhu, zombie, pirate hat, spider legs, standing feet, chains, rope, anchor, blood, bioluminescence, green, teal, glow, halo, water, waves.
- **La recette :** génération libre, Z-Image et elusarca à 0.8, sur une toile en hauteur de 1152 × 1408 : la créature est plus haute que large.
- **Tour 1 :** l'étalonnage, six images à graines neuves.

## Le journal des tours

| Tour | Graines | Ce qui change | Verdict | Leçon |
|:---|:---|:---|:---|:---|
| 1 | 329712, 356264, 437237, 520804, 694391, 734297 | Étalonnage, prompt ci-dessus | **694391 retenue par le propriétaire, avec la découpe** | « four huge tentacles » en donne quatre à six : le générateur additionne la phrase du nombre et celles des deux paires. Les pieds descendent toujours aussi bas que les porteurs. Le corps sort musclé, pas gonflé. Essai montré : la 694391, deux tentacules retirés, les deux porteurs allongés de 22 % |

## Après la génération

- **L'anatomie :** `creature_noye_decoupe.py` retire deux des six tentacules et allonge les deux porteurs de 22 % sous la hanche : quatre tentacules, deux bras, deux jambes, les pieds dans le vide. `noye_figure_brute.png` garde l'originale.
- **Le masque :** celui de BiRefNet, passé par la même découpe, qui en retire aussi les restes de fond pris dans les mèches.
- **Les yeux :** la pupille effacée, deux trous blancs pleins ; les points blancs du pantalon et du ventre effacés, le blanc reste aux yeux seuls.
- **La couleur :** `creature_vide.py teinte noye … --force 0.46`.
- **La grille, taille validée :** `creature_grille.py … --taille-h 9 --ombre-flaque` : 206 × 360, 24 couleurs, canevas de 214 × 376. Essayé aussi à `H10` : 224 × 390.
- **Le contrôle dans l'arène du Vide,** places 0 à 4 : écart de clarté de 180, 145, 188, 198 et 215 sur 255. Il ne touche pas le Cornu, sa voisine la plus large.
- **Les écarts au brief, acceptés :** un corps musclé et sec au lieu de gonflé ; les glaçons presque invisibles à la taille du jeu ; la bouche fermée ; 206 pixels de large au lieu de 290.
