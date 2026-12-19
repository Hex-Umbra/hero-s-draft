# Vague 1 — `0.7.1` — le moteur des biomes — tests manuels

**Branche** : `feat/v0.7.1-moteur-des-biomes` · **Compte rendu** : [2026-12-19-biomes-vague-1-compte-rendu.md](2026-12-19-biomes-vague-1-compte-rendu.md) · **Fichier de lot** : [lourd — S2, S4, S5, S6, S7](../../chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md), §4 (les risques)
**Testé le** : 19/12/2026, sur `0170333f`, par le propriétaire (plateforme non précisée)
**Résultat** : 14 ✅ · 0 ❌ · 0 non testés (T1 à T14) — validés d'un bloc par le propriétaire ; les onze points à juger, sans réponse une à une, sont gardés tels quels

## À tester d'abord
<!-- du plus risqué au moins risqué -->

**La difficulté, jouée pour de vrai** (le risque n° 5) — *personne ne l'a encore fait*
1. **T1** — Actes 1 à 3, avec les trois héros ; l'élite de l'acte 2 surtout.
2. **T2** — L'acte 4 : coups × 3,6 par rapport à `0.7.0`.
3. **T3** — L'acte 5, puis l'acte 6, qui est **plus facile** que le 5.

**Ce que le moteur neuf pose sur le plateau** (le risque n° 2)
4. **T4** — Le champion seul de l'acte 1.
5. **T5** — Les promus de l'acte 4, leurs valeurs et leur marque.
6. **T6** — L'élite aux actes 4, 5 et 6.
7. **T7** — Les trois boss aux actes 4, 5 et 6, et leurs petits.
8. **T8** — Le Rat alpha et ses Rats, aux actes 4 et 9.

**La deuxième boucle et la sauvegarde**
9. **T9** — L'ordre neuf de la boucle 2, puis de la boucle 3.
10. **T10** — Quitter et reprendre une vraie partie. *Vu seulement sur une sauvegarde modifiée à la main.*

**La plateforme et les outils**
11. **T11** — Windows, et le son. *Jamais lancé.*
12. **T12** — Le menu de debug : « Aller à l'acte », le biome, et le piège.
13. **T13** — Le journal de run et sa page.
14. **T14** — Le tutoriel.

**[À juger](#à-juger)** : une ligne par point, à la fin.

---

**Ce que la vague change, en bref.** Toujours la même forêt, mais une run qui monte autrement. Chaque acte a un **niveau** (1, 2, 2, 3, 3 sur les cinq premiers), qui choisit les tiers : le tier 2 sort dès l'acte 2, le tier 3 dès l'acte 4, et l'élite est toujours d'un tier au-dessus. La **force** d'un ennemi suit le niveau, son tier et l'acte. Dès l'acte 4, les créatures du tier 1 reviennent **promues** au tier 2 : plus de PV, des coups plus forts, la marque du tier 2. Un boss a sa propre courbe. Passé l'acte 5, une **deuxième boucle** commence.

**Ce qu'elle change sans que cela se voie.** Les cinq biomes existent dans la run, mais **tout se joue en Forêt** tant que les quatre autres ne sont pas faits. Aucun test manuel ne peut donc montrer, **avant la vague 2** : la part des ennemis tirée dans tous les biomes (10 % en boucle 2, 20 % en boucle 3), le repli sur un autre biome quand celui du lieu n'a personne du tier voulu, ni l'ordre tiré des lieux, que seul le menu de debug écrit. Les tests automatiques les gardent.

**Déjà essayé, et ce qui ne l'a pas été.** Un agent a lancé le jeu **en build web de debug, avec le Paladin seul** : un combat, l'élite et un boss aux actes 1, 2, 4, 6, 9 et 11 ; un promu et sa marque ; un Rat alpha promu, ajouté par le debug ; l'ordre de la boucle 2 ; le choix du biome ; le tutoriel ; la page du journal. **Tous les combats y étaient gagnés par « Gagner le combat »** : les valeurs sont bonnes, la difficulté n'est pas jugée. Personne n'a vu le Berserker ni le Mage, l'application Windows, une partie reprise sans retouche, ni entendu le jeu.

## Repères communs

- **Menu de debug.** Seulement dans une « RUN DEBUG » (colonne DEBUG de l'accueil) ; rien n'y est sauvegardé ; poignée violette « DEBUG » au bord gauche. Les champs se valident par **Entrée**.
- **Sur la carte**, onglet « Run » : « Acte suivant (regenere la carte) » ; **neuf**, le champ **« Aller a l'acte (regenere la carte) »** ; **neuf**, la ligne « Boucle …, place … — biome …, joue a forest » et, sous « Biome de l'acte (regenere la carte) », un bouton par biome : « forest », « graveyard », « dungeon », « hell », « abyss » ; puis « Boss de fin d'acte (sur les trois noeuds) ». Onglet « Heros » : « PV max », « Puissance ».
- **En combat**, onglet « Combat » : « Soin complet », « Mana plein » ; par ennemi, un champ de PV, « 0 PV », « Passer le seuil (N PV) » ; « Faire apparaitre » : « + <nom> (tier N) », six ennemis au plus ; « Gagner le combat ».
- **Un ennemi ajouté par « Faire apparaitre »** prend la force de l'acte et du nœud, promotion comprise, sans être champion : c'est le moyen sûr de lire une valeur des tables. Le tier écrit sur le bouton est toujours son tier **naturel**.
- **Le piège du debug.** Pour changer de boucle, passer par **« Aller a l'acte (regenere la carte) » seul** (ou « Acte suivant »). « Acte (sans regenerer la carte) » change la force des ennemis, mais **garde la carte, l'ordre et le biome** : c'est voulu. Et si l'on y entre ainsi dans la boucle 2, « Aller a l'acte » ne tire plus d'ordre neuf ensuite, la run y étant déjà.
- **Les marques de tier**, sous la pastille : 1 gemme verte, 2 violettes, 3 rouges, puis 4 et 5 gemmes.
- **La pastille** montre un coup de la liste, dans l'ordre ; le Loup des ombres tire le sien au hasard.

### Les valeurs attendues

Calculées depuis `encounters.json` et les `enemy.json`, avec l'arrondi du code (au plus proche, une fois, à la fin) ; celles que le jeu lancé a montrées concordent. **PV / coups**, dans l'ordre des actions ; entre parenthèses, l'Armure prise. **↑ : promu au tier 2.**

| Combat ordinaire | Tier | Acte 1 | Acte 2 | Acte 4 | Acte 5 | Acte 6 |
|:--|:-:|:--|:--|:--|:--|:--|
| Rat | 1 | 12 / 3 | 20 / 5 | **47 / 13 ↑** | 52 / 15 ↑ | 36 / 9 |
| Slime de givre | 1 | 23 / 3 | 38 / 5 | **90 / 13 ↑** | 100 / 15 ↑ | 69 / 9 |
| Slime | 1 | 23 / 4 | 38 / 7 | **90 / 17 ↑** | 100 / 19 ↑ | 69 / 12 |
| Gobelin | 1 | 42 / 5 | 70 / 8 | **164 / 22 ↑** | 182 / 24 ↑ | 126 / 15 |
| Squelette | 2 | — | 44 / 16, 20 | 66 / 24, 30 | 73 / 27, 33 | 73 / 27, 33 |
| Loup des ombres | 2 | — | 36 / 6×2 ou 18 | 54 / 9×2 ou 27 | 60 / 10×2 ou 30 | 60 / 10×2 ou 30 |
| Golem d'argile | 2 | — | 60 / (+20), 24 | 90 / (+30), 36 | 100 / (+33), 40 | 100 / (+33), 40 |
| Gargouille animée | 3 | — | — | 147 / (+40), 30 | 161 / (+44), 33 | 161 / (+44), 33 |
| Ogre bourrin | 3 | — | — | 200 / 33, 33, 53 | 220 / 37, 37, 59 | 220 / 37, 37, 59 |
| *Places par combat* | | *1* | *1* | *2* | *2 ou 3* | *2 ou 3* |

| Champion d'élite | Tier | Acte 1 | Acte 2 | Acte 4 | Acte 6 |
|:--|:-:|:--|:--|:--|:--|
| Loup des ombres | 2 | 54 / 7×2 ou 22 | 81 / 11×2 ou 32 | — | 135 / 18×2 ou 54 |
| Squelette | 2 | 66 / 19, 24 | 99 / 29, 36 | — | 165 / 48, 60 |
| Golem d'argile | 2 | 90 / (+30), 29 | 135 / (+45), 43 | — | 225 / (+75), 72 |
| Squelette faucheuse | 3 | — | 179 / 42, 59 | 255 / 60, 84 | 281 / 66, 92 |
| Ogre bourrin | 3 | — | 315 / 42, 42, **67** | 450 / 60, 60, 96 | 495 / 66, 66, 106 |
| Chevalier spectral | 4 | — | — | 495 / 79, 106 | 540 / 86, 115 |

Une place, un ennemi ; mais le Nécromancien novice en prend deux et le Rat alpha trois, avec ceux qu'ils invoqueront.

Une **escorte** d'élite vaut le champion de même nom divisé par 1,5 : Squelette faucheuse à l'acte 4, 170 / 40, 56.

| Boss | Acte 1 | 2 | 3 | 4 | 5 | 6 |
|:--|:--|:--|:--|:--|:--|:--|
| **Mère**, PV | 120 | 339 | 474 | **786** | 960 | 960 |
| Toile · Morsure · Morsure furieuse | 6 · 12 · 24 | 8 · 17 · 34 | 9 · 19 · 38 | 11 · 22 · 45 | 12 · 24 · 48 | 12 · 24 · 48 |
| Poison de la Morsure | 1 | 1 | **2** | 2 | 2 | 2 |
| Couvée, PV · son Araignée | 10 · 48 / 6 | 28 · 136 / 8 | 40 · 190 / 9 | 65 · 314 / 11 | 80 · 384 / 12 | 80 · 384 / 12 |
| **Roi**, PV | 100 | 283 | 395 | **655** | 800 | 800 |
| Coup · Écrasement royal | 10 · 26 | 14 · 37 | 16 · 41 | 19 · 49 | 20 · 52 | 20 · 52 |
| Feu du Roi · PV de ses slimes | 1 · 14 | 1 · 40 | **2** · 55 | 2 · 92 | 2 · 112 | 2 · 112 |
| **Seigneur**, PV | 110 | 311 | 435 | **720** | 880 | 880 |
| Griffes · Écorce · Ramure | 4×3 · +24 · 28 | 6×3 · +68 · 40 | 6×3 · +95 · 44 | 7×3 · +157 · 52 | 8×3 · +192 · 56 | 8×3 · +192 · 56 |

---

## T1 — Actes 1 à 3, pour de vrai, avec les trois héros
*(M10, M11, M14, M22, M26 ; risque n° 5)*
- **Atteindre la situation** : **trois runs normales**, sans debug, sous Windows si possible (le journal s'y écrit dans un fichier) : Paladin (100 PV), Berserker (80), Mage (60). Passer par **au moins une élite par acte**.
- **Faire** : jouer normalement. Le journal note seul les PV perdus, les tours et le plus gros coup ; noter soi-même, par combat marquant : l'ennemi, ce qui a manqué (dégâts, Armure, soin), les cartes qui ont sauvé ou pesé, et si la mort était évitable.
- **À regarder** :
  - **l'acte 1** : combats et boss inchangés ; seule l'élite a durci (T4) ;
  - **l'élite de l'acte 2**, la marche la plus raide avant l'acte 4 : le champion, seul, a en moyenne × 2,1 de PV et **× 3,7 de coups** par rapport à `0.7.0`. Une fois sur quatre il est du tier 3 : un **Ogre bourrin annonce 67 à son troisième tour**, plus que les 60 PV du Mage ;
  - **les combats des actes 2 et 3** : PV × 1,4 et × 1,5, coups × 1,9 ; **les boss des actes 2 et 3** : PV × 2.
- **Repères du journal** : PV perdus, 5 à 15 % en combat, 15 à 30 % à l'élite, 25 à 50 % au boss ; 2 à 4 tours en combat, 3 à 6 à l'élite, 5 à 8 au boss.
- **Ce qui règle quoi** (`assets/data/encounters.json`, relancer le jeu ensuite) : `strength`, la force de tous les ennemis sauf les boss — le poids `act` pour la pente d'acte en acte, `divisor` pour tout d'un coup ; `tierTable`, première ligne, la part des tiers ; `levels`, le niveau de chaque place, qui touche aux tiers, à la force **et** aux boss ; `promotion`, les seuls promus ; `boss`, les seuls boss. Pour la seule élite : `elite`, `nodeMultipliers`, `attackRatios` et `champion.weight`.
- **Résultat** : ✅

## T2 — L'acte 4
*(M15, M22, M25, M26 ; risque n° 5)*
- **Atteindre la situation** : la suite des runs de T1, au moins une fois. À défaut, RUN DEBUG, « Aller a l'acte (regenere la carte) » à **4**, un deck et des PV réglés à la main : ce n'est alors qu'une **impression**.
- **Faire** : jouer deux combats, une élite et le boss **sans « Gagner le combat »**. Noter les PV perdus, les tours, et à quel tour l'issue était jouée.
- **À regarder** : un ennemi a en moyenne 96 PV et frappe à 20 (38 et 6 en `0.7.0`), et ils sont **deux** (un Nécromancien novice, qui occupe deux places, vient seul et invoque) : PV × 2,5, coups × 3,6. À l'élite, le champion a en moyenne 337 PV et frappe à 55, son escorte 225 et 37. Le boss : PV × 2,6, coups × 1,5. La récompense, elle, **n'a pas bougé** (176 XP pour le nœud d'un combat, 264 pour l'élite).
- **Se demander** : le pas entre les actes 3 et 4 est-il un mur ? Vient-il du nombre d'ennemis, des promus, des tiers 3, ou des coups de tous ?
- **Ce qui règle quoi** : comme T1 ; si seuls les promus gênent, `promotion` ; si c'est le tier 3, la première ligne de `tierTable` ; si c'est tout, `strength` ou le quatrième nombre de `levels.places`.
- **Résultat** : ✅

## T3 — L'acte 5, puis l'acte 6
*(M10, M25, M29)*
- **Atteindre la situation** : la meilleure run de T1 ; à défaut, RUN DEBUG, « Aller a l'acte (regenere la carte) » à 5, puis à 6, avec **le même deck et les mêmes PV**.
- **Faire** : à chaque acte, deux combats, une élite, un boss ; comparer.
- **À regarder** : l'acte 6 ouvre la deuxième boucle **au niveau 2**, après un acte 5 de niveau 3. Son ennemi moyen est donc **plus faible** : 85 PV et 18 de coup, contre 106 et 23 ; le champion 274 et 52, contre 370 et 61 ; autant d'ennemis (2 ou 3), et **le boss a les mêmes PV et les mêmes coups**. La récompense monte quand même : 315 XP contre 278. C'est une conséquence des décisions M10 et M29, pas un défaut. **La même chose revient à l'acte 11.**
- **Se demander** : est-ce un répit bienvenu après un boss, ou une boucle « plus dure » qui commence par mollir ?
- **Ce qui règle quoi** : `levels.perLoop`, ce que chaque boucle ajoute ; la deuxième ligne de `tierTable` ; pour le boss, les poids `level` et `act` du bloc `boss`.
- **Résultat** : ✅

## T4 — Le champion seul de l'acte 1
*(M14, M28)*
- **Atteindre la situation** : une run normale ou une RUN DEBUG, acte 1, un nœud « Combat Élite ». Trois ou quatre fois (« Aller a l'acte (regenere la carte) » à 1 refait une carte).
- **Faire** : regarder l'ouverture, lire la marque, les PV et la pastille ; jouer le combat **avec le Mage** au moins une fois.
- **Attendu** : **un seul** ennemi, **toujours du tier 2** (deux gemmes violettes), couronne et barre dorée, aux valeurs de la table. Il entre à ses valeurs d'escorte (Loup 36 PV, Squelette 44, Golem d'argile 60), puis **grandit** : 54, 66, 90. Pas de roulette, il est seul. La Harpie et le Voleur des cryptes ont 60 PV, le Zombie enragé 78.
- **Ne doit pas changer** : les combats ordinaires de l'acte 1, un ennemi du tier 1 à ses valeurs du fichier ; les trois boss de l'acte 1, aux mêmes chiffres qu'en `0.7.0`. Le Rat alpha ne sort pas ici : avec ses Rats, il lui faut trois places.
- **Résultat** : ✅

## T5 — Les promus de l'acte 4 et leur marque
*(M15, M25, M26, M33)*
- **Atteindre la situation** : RUN DEBUG, « Heros » › « PV max » à 1 000 ; « Run » › « Aller a l'acte (regenere la carte) » à **4** ; entrer dans un combat **ordinaire**.
- **Faire** : (a) lire les deux ennemis tirés. (b) « Faire apparaitre » : « + Slime de givre (tier 1) », « + Rat (tier 1) », « + Squelette (tier 2) », « + Gargouille animée (tier 3) ». Lire PV, pastille et marque, puis finir un tour et encaisser. (c) Refaire (b) à l'acte **3**, puis à l'acte **6**.
- **Attendu** : (a) **deux** ennemis, ou un Nécromancien novice seul ; deux ou trois gemmes, **jamais une seule**, sauf pour un invoqué. (b) Slime de givre **90/90**, coup **13**, Gel **2** ; Rat **47/47**, **13** ; tous deux à **deux gemmes violettes**, comme le Squelette (**66/66**, **24**) ; Gargouille **147/147**, **+40** d'Armure, puis **30**, trois gemmes. Le coup encaissé est celui de la pastille, hors critique (× 1,5), Armure du héros et charges. (c) Acte 3 : Slime de givre **46**, coup **6**, une gemme ; acte 6 : **69**, coup **9**, **une gemme**, Gel **3**.
- **Ne doit pas changer** : les sprites, les noms, le texte des fiches, qui ne disent rien de la promotion ; Poison et Feu, qui montent sans la hausse des promus.
- **Résultat** : ✅

## T6 — L'élite aux actes 4, 5 et 6
*(M14, M32 ; A8)*
- **Atteindre la situation** : RUN DEBUG, « PV max » à 1 000, « Aller a l'acte (regenere la carte) » à 4, 5, puis 6 ; marcher jusqu'à un nœud « Combat Élite ».
- **Faire** : deux élites par acte ; regarder la roulette, l'échange de place et la croissance ; lire marques, PV et coups.
- **Attendu** : actes 4 et 5, **des tiers 3 et 4 seulement**, deux ennemis à l'acte 4, deux ou trois à l'acte 5, un de moins avec un Nécromancien novice ; acte 6, des **tiers 2, 3 et 4**, une fois sur deux le tier 2. **Aucun promu** à ces actes-là. Le champion finit au milieu, aux valeurs de la table ; avant de grandir il montre les valeurs d'escorte (Squelette faucheuse à l'acte 4 : 170, puis 255).
- **Ne doit pas changer** : une relique et une carte à gagner ; un seul champion ; la réserve qui attend quand la place manque.
- **Résultat** : ✅

## T7 — Les trois boss aux actes 4, 5 et 6
*(M29)*
- **Atteindre la situation** : RUN DEBUG, « PV max » à 1 000 ; « Aller a l'acte (regenere la carte) », puis « Boss de fin d'acte (sur les trois noeuds) » › le boss voulu, et entrer dans un nœud de boss.
- **Faire** : (a) à l'acte 4, jouer trois ou quatre tours contre chacun, « Passer le seuil (N PV) » compris. (b) Lire les PV et les coups aux actes 5 et 6. (c) Laisser éclore une Couvée à l'acte 4.
- **Attendu** : (a) et (b) la table des boss. Le **Poison** de la Mère et le **Feu** du Roi valent **2 dès l'acte 3**. Aux actes 5 et 6, **mêmes PV, mêmes coups** ; à l'acte 6, seuls les effets prennent un cran : la Faiblesse de la Toile dure 2 tours, la Foudre du Roi vaut 2, son Gel 3. (c) Couvée **65 PV**, l'Araignée en sort à **314/314**, coup **11**. Les petits d'un boss gardent la marque de leur tier, une gemme.
- **Ne doit pas changer** : les cycles, les seuils, les cris, l'écorce qui annule la Ramure, les trois récompenses.
- **Résultat** : ✅

## T8 — Le Rat alpha et ses Rats, aux actes 4 et 9
*(M17, M33, M35)*
- **Atteindre la situation** : RUN DEBUG, « PV max » à 1 000. Acte **4**, un combat ordinaire ; « + Rat alpha (tier 2) », puis « 0 PV » sur les autres. Refaire à l'acte **9**.
- **Faire** : finir trois tours ; lire marques, PV et coups. Au passage, à l'acte 9, ouvrir une élite.
- **Attendu** : acte 4, **pas de promotion** : Rat alpha **72**, coup **18**, deux gemmes ; ses Rats **36**, coup **9**, **une** gemme. Acte 9, il est **promu au tier 3** : **166**, coup **46**, **trois** gemmes ; ses Rats **83**, coup **23**, **deux** gemmes. La meute ajoute 1 au coup de l'alpha par Rat vivant, et 1 à chaque Rat : avec deux Rats, l'écran montre 20 et 10 à l'acte 4, **48 et 24** à l'acte 9. À l'élite de l'acte 9, une place sur sept environ tire au-delà du tier 5 : l'ennemi garde **cinq gemmes**.
- **Ne doit pas changer** : deux Rats au plus ; un Rat invoqué ne rapporte rien.
- **Résultat** : ✅

## T9 — La deuxième boucle, puis la troisième
*(M1, M4, M21)*
- **Atteindre la situation** : RUN DEBUG, une run neuve.
- **Faire** : (a) « Acte suivant (regenere la carte) » de 1 à 11, en lisant à chaque acte la ligne « Boucle …, place … — biome …, joue a forest ». (b) Une run neuve, « Aller a l'acte (regenere la carte) » à 6, puis à 1, puis à 6. (c) Une fois, passer de 5 à 6 **en gagnant le boss**.
- **Attendu** : (a) boucle 1, toujours **forest, graveyard, dungeon, hell, abyss**. Boucle 2, les cinq dans un ordre tiré, **chacun une seule fois**, et le premier n'est **jamais** le dernier de la boucle d'avant : jamais `abyss` à l'acte 6. De même à l'acte 11. (b) Un ordre de nouveau tiré à chaque entrée en boucle 2. (c) Le même passage, en jouant.
- **Ne doit pas changer** : à l'écran du jeu, rien : toujours « Acte N », le décor de la Forêt et ses trois boss.
- **Résultat** : ✅

## T10 — Quitter et reprendre une vraie partie
*(L5 ; risque n° 1)*
- **Atteindre la situation** : une run **normale commencée sur cette branche** (une RUN DEBUG ne s'enregistre pas), au moins à l'**acte 2**, un nœud déjà gagné ; si possible, refaire au plus loin atteint dans T1.
- **Faire** : (a) noter la carte, les trois têtes, l'or, l'XP, les PV. « Retour au Menu Principal », **fermer le jeu**, le relancer, « Continuer ». (b) Jouer un combat. (c) Facultatif, sous Windows, jeu fermé, lire le biome gardé, sans rien modifier :
  ```powershell
  $p = "$env:APPDATA\com.example\roguelike_card_game\shared_preferences.json"
  [regex]::Match([IO.File]::ReadAllText($p), 'biomeOrder.*?biome\\":[^,}]+').Value
  ```
- **Attendu** : (a) tout est identique, liens et têtes compris. (b) Les ennemis ont les valeurs **de l'acte repris** (un Slime à 38 PV à l'acte 2). (c) Les cinq biomes dans l'ordre, puis celui de l'acte : `graveyard` à l'acte 2.
- **Ne doit pas changer** : aucune sauvegarde en plein combat ; la sauvegarde effacée à la mort. Une sauvegarde d'avant la vague n'a pas de biome, la commande n'y trouve rien : elles sont jetables avant la 1.0.
- **Résultat** : ✅

## T11 — Windows, et le son
- **Atteindre la situation** : `flutter run -d windows` (la fenêtre s'ouvre maximisée). Si Smart App Control bloque l'exécutable, noter « Windows non testé ».
- **Faire** : y jouer T1, ou au moins un combat, une élite et un boss. Regarder les marques, la fluidité à cinq ou six ennemis (acte 11), la console. Écouter une partie.
- **Attendu** : comme dans le navigateur, **aucune exception**. À chaque combat, la console écrit l'encadré de la rencontre : « niveau 3 · boucle 1, place 4 · recompense 176.0 · places 2 », et un promu y est « Tier 1 → 2 ».
- **Ne doit pas changer** : les sons ; aucune musique n'est attendue.
- **Résultat** : ✅

## T12 — Le menu de debug : l'acte, le biome, le piège
*(L13)*
- **Atteindre la situation** : RUN DEBUG, sur la carte, onglet « Run ».
- **Faire** : (a) « Aller a l'acte (regenere la carte) » à 2 ; lire la ligne du biome ; appuyer sur « hell ». (b) « Aller a l'acte (regenere la carte) » à 4. (c) Entrer dans un combat. (d) **Le piège** : une run neuve, « Aller a l'acte (regenere la carte) » à 5, puis « Acte (sans regenerer la carte) » à 6.
- **Attendu** : (a) « Acte 2 — carte regeneree », puis « Boucle 1, place 2 — biome graveyard, joue a forest ». Après « hell » : « Biome hell — carte regeneree », une carte neuve, « biome hell » ; les boutons se suivent désormais forest, hell, dungeon, graveyard, abyss. (b) « Boucle 1, place 4 — biome graveyard » : les deux ont **échangé leur place**. (c) Le décor, les ennemis et les têtes restent ceux de la Forêt, à la force de l'**acte**, quel que soit le biome. (d) « Boucle 2, place 1 — biome abyss » : même carte, même biome, l'ordre non retiré ; **c'est voulu**.
- **Ne doit pas changer** : rien de tout cela dans une run normale, dont le tiroir n'a que le journal.
- **Résultat** : ✅

## T13 — Le journal de run et sa page
*(M30 ; L27)*
- **Atteindre la situation** : les runs de T1 à T3, sous Windows en debug ; un build web n'écrit que dans la console.
- **Faire** : (a) En combat, ouvrir la poignée (« JOURNAL » dans une run normale, « DEBUG » › « Journal » dans une RUN DEBUG). (b) Sur la carte, après la fin de l'acte 1, puis de l'acte 2, lire la colonne des cibles. (c) `python tool/run_journal/analyse_journal.py --ouvrir`.
- **Attendu** : (a) « niveau 3 · boucle 1, place 4 » à l'acte 4. (b) Acte 1, des cibles à une seule borne (« < 15 % » pour l'usure d'un combat, « < 4.0 » tours) ; acte 2, les cibles de base (« 5–15 % », « 2.0–4.0 »). (c) La colonne « Niveau de l'acte » écrit « 3 (boucle 1, place 4) » ; un promu, **« 1 → 2 »** ; un boss, « — ». Les XP d'un combat de l'acte 4 font 176 à elles toutes, à une unité près.
- **Ne doit pas changer** : les journaux plus anciens se lisent encore, avec leur colonne du m de l'acte.
- **Résultat** : ✅

## T14 — Le tutoriel
- **Atteindre la situation** : accueil, « TUTORIEL ».
- **Faire** : le parcourir en entier, l'étape de l'XP comprise.
- **Attendu** : « Battre un Gobelin (+28 XP) » ; aucune exception ; il se finit.
- **Ne doit pas changer** : rien n'y change dans cette vague.
- **Résultat** : ✅

---

## À juger
*(rien n'est faux ici : le propriétaire tranche, une réponse par ligne)*

1. **L'acte 4** : le pas est-il juste, trop raide, injouable ? Avec quel héros (T2) :
2. **L'élite de l'acte 2** : coups × 3,7, un Ogre qui annonce 67 quand le Mage a 60 PV (T1) :
3. **L'élite de l'acte 1** toujours de tier 2, surtout pour le Mage (T4) :
4. **L'acte 6 plus facile que l'acte 5**, et l'acte 11 que le 10 (T3) :
5. **Le boss identique aux actes 5 et 6**, en PV et en coups (T7) :
6. **Les coups d'un boss face à ceux du champion** : à l'acte 4, 45 à 52 au plus fort, contre 55 au champion moyen et 106 au Chevalier spectral (T6, T7) :
7. **Le Gobelin promu**, 164 PV à l'acte 4 : plus que la Gargouille du tier 3, qui en a 147 (T5) :
8. **Deux Rats différents au même acte 4** : tiré, 47 PV et deux gemmes ; invoqué, 36 PV et une gemme (T5, T8) :
9. **La promotion ne se dit nulle part** que par la marque : le joueur comprend-il qu'un Slime a grandi (T5) :
10. **La récompense inchangée** pour des combats 2,5 fois plus longs à l'acte 4 (T2) :
11. **L'élite de l'acte 9**, vue à quatre ennemis et environ 2 700 PV en tout (T8) :

## À ne pas noter comme un défaut
- **La Forêt partout** : décor, ennemis et boss, quel que soit le biome écrit par le debug.
- **Ni le nom du lieu ni le niveau de l'acte ne s'affichent** : la question revient à la vague 2 (M31). Le « Niveau » en haut du combat compte les nœuds passés.
- **Les mêmes PV et coups de boss aux actes 5 et 6**, puis 10 et 11 ; **les ennemis plus faibles à l'acte 6 qu'à l'acte 5** : à juger, pas à noter.
- **Une seule gemme à l'acte 6** pour un Slime qui en avait deux à l'acte 5 : cet acte tire de nouveau le tier 1, personne n'y est promu.
- **L'acte 2 plus souvent rouge au journal** : il se juge désormais aux cibles de base. Et tout est rouge dans une run jouée par « Gagner le combat ».
- **« +0 Or et +0 XP »** après « Gagner le combat » ; un ennemi ajouté par le debug rapporte, lui, une récompense entière.
- **Aucune musique** ; aucun effet de charge, de critique ou de meute compté dans les tables.

## Ce qui doit rester inchangé
- **L'acte 1 hors élite** : ses combats et ses trois boss.
- **Le nombre d'ennemis par combat** et **la récompense de chaque nœud**, qui ne lisent que l'acte.
- **Un combat ne lit jamais le héros** : même force quels que soient la classe, le deck et le niveau.
- **Les boss** : un de chaque sur la carte, seul à son nœud ; jamais de boss ni de Couvée ailleurs.
- **La carte** : dix étages, un repos avant le sommet ; l'Autel des Reliques tous les cinq actes, le Puits d'échange tous les trois.
- **La boutique, le butin, la courbe d'XP**.
- **Les intentions, les phases, les charges, la meute, la réserve, la roulette du champion**.
- **Le héros**, ses cartes, ses signatures, ses reliques.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
