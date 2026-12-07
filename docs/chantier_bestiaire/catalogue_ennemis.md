# Le catalogue des ennemis — le dictionnaire du bestiaire

> **Rôle** : la liste de tous les ennemis du programme, tier par tier, et **l'état de leur sprite**. Écrit le 23/11/2026 avec le propriétaire (B65) ; il réunit le cadrage (B2, B20, B43, B44, B48, B49, B52, B53, B57), les quatre fichiers `assets/data/enemies/*/enemy.json` et le brainstorm du [27/07](../possible_upgrades/27-07-2026_nouveaux_ennemis_par_tier_Sonnet5.md). Il est le pendant du [catalogue des mécanismes](catalogue_mecanismes.md) : là ce qu'un ennemi sait faire, ici qui le fait.
>
> **Les règles** :
> - **La porte des sprites (B51) se lit ici** : une vague d'ennemis ne s'ouvre que lorsque toutes les lignes de son tier sont à ✅.
> - Une ligne s'ajoute, se retire ou change de tier par une décision du propriétaire.
> - **Ce qui est écrit ici est une intention, non une spec** : les valeurs marquées « à fixer » se fixent dans les prérequis ou la spec de la vague.
> - **Une fois l'ennemi livré, sa donnée fait foi** (`assets/data/enemies/<id>/enemy.json`) : la vague remplace alors ses valeurs par un renvoi à ce fichier, et ne les recopie pas.

**La colonne « Sprite livré »** :

| Marque | Ce qu'elle dit |
|:---:|:---|
| ✅ | Le sprite neuf, sur la grille fine ×1 (le [workflow des créatures](../../art_src/docs/workflow_creature.md), depuis le 27/11/2026), est validé par le propriétaire : la vague peut s'en servir. La date de validation suit la marque. |
| 🟡 | Le sprite est produit dans `art_src/sprites/`, mais pas encore livré : en itération, ou sa validation n'est pas tracée. |
| ❌ | Le sprite est à produire, par `/workflow-creature`. |

Les quatre ennemis d'aujourd'hui ont un sprite en jeu, une peinture de 1696 × 2528 : il ne compte pas, tout le bestiaire est redessiné (B52).

---

## 1. Le compte

| Tier | Vague | Version | Apparaît à l'acte | Ennemis | Liste | Sprites livrés |
|:---:|:---:|:---|:---:|:---:|:---|:---:|
| 1 | 4 | `0.6.4` | 1 | 9 | fixée (B49, B53) | 9 / 9 |
| 2 | 5 | `0.6.5` | 6 | 7 | confirmée (B164) | 7 / 7 |
| 3 | 6 | `0.6.6` | 11 | 7 | confirmée (B185) | 7 / 7 |
| 4 | 8 | `0.6.8` | 16 (B60) | 6 | à confirmer ; l'Élémentaire de foudre ajouté le 07/12 | 4 / 6 |
| 5 | 9 | `0.6.9` | 21 (B60) | 5 | à confirmer | 0 / 5 |
| Boss | 10 | `0.7.0` | hors de l'échelle (B47) | aucun concept | — | — |
| **Total** | | | | **34**, hors boss | | **27 / 34** |

Compté le 23/11/2026, corrigé le 25/11 (l'essai du Rat géant est aux archives) le 26/11 (le Gobelin et le Slime livrés) et le 27/11 (le Kobold livré, puis les trois remis sur la grille fine ×1 depuis leur figure source, et validés le même jour : le propriétaire adopte cette recette pour tout le bestiaire), puis le 30/11 : tous les sprites d'ennemis, antérieurs aux index des tailles, repassent à « non livré » (décision du propriétaire), et le compte du tier 3 prend l'Orc à côté de la Faucheuse ; le même jour, le Rat livré, à `H1`, puis le Slime, le Gobelin et le Kobold remis sur son échelle et livrés, puis le Slime de givre ; le 01/12, le Slime de braise, puis le Slime d'orage, puis l'Araignée venimeuse, puis le Corbeau charognard : les neuf du tier 1 livrés ; les 01 et 02/12, les sept du tier 2, dont la liste est confirmée le 03/12 (B164), exportés dans le jeu en `0.6.5` le 04/12 ; le 04/12 aussi, l'Orc repris à `H8` depuis sa figure, puis la Faucheuse, sprite de l'ancienne chaîne jamais mis sur la grille fine, refaite sous Z-Image et livrée à `H9` (décision du propriétaire), puis l'Ogre bourrin, le premier de la liste du 04/12, livré dans une boîte `H8 × L9`, puis la Gargouille animée, deux sprites à `H7`, puis le Chevalier déchu, à `H8` ; le 05/12, le Nécromancien novice, à `H7`, puis la Sorcière des marais, à `H8` : les sept du tier 3 livrés. Les actes d'apparition sont ceux de la cadence d'aujourd'hui, un tier tous les cinq actes ; elle se réexamine avec la difficulté (B64), en vague 7, avant les tiers 4 et 5.

---

## 2. Tier 1 — dès l'acte 1 — vague 4

Liste fixée. **Les neuf sont livrés en `0.6.4`** (vague 4, sur la branche `feat/v0.6.4-bestiaire-tier-1`, le 01/12) : leur donnée fait foi, et leurs valeurs ne se recopient plus ici. Valeurs de départ : B53, B129, B130, B139. Les mécanismes renvoient au [catalogue](catalogue_mecanismes.md).

| Ennemi | Famille (B2) | État | PV · dégâts · critique | XP · or | Intentions | Mécanismes | Sprite livré |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Slime** | Slime — les charges | Existant, redessiné (B52) | [donnée](../../assets/data/enemies/slime/enemy.json) | [donnée](../../assets/data/enemies/slime/enemy.json) | Attaque 4 | — | ✅ 30/11 — remis à `L1` (106 pixels de haut) depuis sa figure du 27/11, sans régénérer, sur l'échelle du Rat ([son brief](../../art_src/sprites/slimes/tier_1/slime_brief.md)) ; le jeu montre encore la version d'avant, jusqu'à l'export de la vague |
| **Gobelin** | Gobelin — le larcin | Existant, redessiné (B52) ; gagne le larcin (B49) | [donnée](../../assets/data/enemies/gobelin/enemy.json) | [donnée](../../assets/data/enemies/gobelin/enemy.json) | Attaque 5, qui vole 5 or par coup (B57) | #7 larcin | ✅ 30/11 — remis à `H3` (180 pixels de haut) depuis sa figure du 27/11, sans régénérer, sur l'échelle du Rat ([son brief](../../art_src/sprites/gobelin/tier_1/gobelin_brief.md)) ; le jeu montre encore la version d'avant, jusqu'à l'export de la vague |
| **Rat** | Rat — la meute | Neuf | [donnée](../../assets/data/enemies/rat/enemy.json) | [donnée](../../assets/data/enemies/rat/enemy.json) | Attaque 3, un seul coup (B54) | #3 demi-place | ✅ 30/11 — à `H1` (89 × 120), deux rats côte à côte dans l'arc ([son brief](../../art_src/sprites/rat/tier_1/rat_brief.md)) ; le propriétaire garde cette taille, et c'est celle de ses voisins qui se revoit |
| **Slime de givre** | Slime | Neuf, créature à part (B44) | [donnée](../../assets/data/enemies/slime_givre/enemy.json) | [donnée](../../assets/data/enemies/slime_givre/enemy.json) | Attaque 3, qui pose 2 Gel ; riposte : le héros qui l'attaque a 50 % de chance de prendre 1 Gel (B71) | #5 pose d'une charge, #20 riposte | ✅ 30/11 — à `L1` (119 × 113), la silhouette de la famille en givre, un anneau de glace au pied ([son brief](../../art_src/sprites/slimes/tier_1/slime_givre_brief.md)) |
| **Slime de braise** | Slime | Neuf, créature à part (B44) | [donnée](../../assets/data/enemies/slime_braise/enemy.json) | [donnée](../../assets/data/enemies/slime_braise/enemy.json) | Attaque 3, qui pose 1 Feu ; riposte : 50 % de chance de prendre 1 Feu (B71) | #5 pose d'une charge, #20 riposte | ✅ 01/12 — à `L1` (120 × 108), la silhouette de la famille sous une croûte de lave refroidie, un anneau de charbons au pied ([son brief](../../art_src/sprites/slimes/tier_1/slime_braise_brief.md)) |
| **Slime d'orage** | Slime | Neuf, créature à part (B44) | [donnée](../../assets/data/enemies/slime_orage/enemy.json) | [donnée](../../assets/data/enemies/slime_orage/enemy.json) | Attaque 4, qui pose 1 Foudre ; riposte : 50 % de chance de prendre 1 Foudre (B71) | #5 pose d'une charge, #20 riposte | ✅ 01/12 — à `H1` (105 × 120), la silhouette de la famille dans une gelée violette à la matière de ciel d'orage, des veines et deux éclairs jaunes ([son brief](../../art_src/sprites/slimes/tier_1/slime_orage_brief.md)) |
| **Araignée venimeuse** | Araignée — le Poison | Neuve | [donnée](../../assets/data/enemies/araignee_venimeuse/enemy.json) | [donnée](../../assets/data/enemies/araignee_venimeuse/enemy.json) | Morsure 2, qui pose Poison 1 | #5 pose d'un statut | ✅ 02/12 — reprise à `L3` (179 × 182) : la version du 01/12, trop mignonne, refaite sèche et anguleuse, presque noire, vue de dessus, une grappe de huit yeux ; exportée dans le jeu le même jour ([son brief](../../art_src/sprites/araignee/tier_1/araignee_brief.md)) |
| **Corbeau charognard** | Corbeau — le vol de vie (B131) | Neuf | [donnée](../../assets/data/enemies/corbeau_charognard/enemy.json) | [donnée](../../assets/data/enemies/corbeau_charognard/enemy.json) | Attaque 4 ; se soigne de 50 % des dégâts portés aux PV | #6 vol de vie | ✅ 01/12 — à `H3` (188 × 180), de face, en vol bas, les ailes ouvertes, sans ombre, deux yeux jaune pâle ([son brief](../../art_src/sprites/corbeau/tier_1/corbeau_brief.md)) |
| **Kobold éclaireur** | Kobold — l'esquive (B131) | Neuf | [donnée](../../assets/data/enemies/kobold_eclaireur/enemy.json) | [donnée](../../assets/data/enemies/kobold_eclaireur/enemy.json) | Attaque 4 ; esquive 20 % par coup, en trait (B4, B55) | #8 esquive, #9 traits | ✅ 30/11 — remis à `H6` (270 pixels de haut) depuis sa figure du 27/11, sans régénérer, sur l'échelle du Rat ([son brief](../../art_src/sprites/kobold/tier_1/kobold_brief.md)) ; le jeu montre encore la version d'avant, jusqu'à l'export de la vague |

---

## 3. Tier 2 — dès l'acte 6 — vague 5

**Liste confirmée le 03/12 (B164)**, ses familles (B165) et ses valeurs (B179) avec elle. **Les sept sont livrés en `0.6.5`** (vague 5, sur la branche `feat/v0.6.5-bestiaire-tier-2`, le 04/12) : leur donnée fait foi, et leurs valeurs ne se recopient plus ici. Concepts : le 27/07, sauf le Rat alpha (cadrage §1.3) et le Squelette (B48). **Deux ennemis portent le choix d'intention** (#16, B166) : le Rat alpha par condition, le Loup des ombres par tirage. Les valeurs sont au prix de l'acte 1, niveau 1 ; la refonte de la difficulté les reverra (B64).

| Ennemi | Famille (B2) | État | PV · dégâts · critique | XP · or | Intentions | Mécanismes | Sprite livré |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Rat alpha** | Rat — la meute | Neuf (B20) | [donnée](../../assets/data/enemies/rat_alpha/enemy.json) | [donnée](../../assets/data/enemies/rat_alpha/enemy.json) | Invocation +1 Rat tant qu'il a moins de deux rats invoqués vivants, sinon Morsure 6 (B166) ; l'invocation s'annonce (B172), le rat agit au tour suivant (B173) ; trait Meute : +1 Puissance par rat, +1 au rat (B176, B177) ; 2 places dès l'entrée (B174) | #11 invocation, #12 aura | ✅ 01/12 — à `H3 × L4` (154 × 180), de face, le rat rond de la famille, une crête de piques noires dressée du crâne au dos, la gueule en rictus ; contrôlé dans l'arc en meute, entre deux Rats ([son brief](../../art_src/sprites/rat/tier_2/rat_alpha_brief.md)) ; l'essai du 14/11, le Rat géant, reste aux archives (`art_src/archives/sprites/rat/tier_1/2026-11-25_essai_du_workflow/`) |
| **Squelette** | Squelette — la Faiblesse | Existant, redessiné (B52) ; prend la Faiblesse (B48) | [donnée](../../assets/data/enemies/squelette/enemy.json) | [donnée](../../assets/data/enemies/squelette/enemy.json) | Attaque 8 + Faiblesse 1 (1 tour), puis Attaque 10 (B179) | #5 pose d'un statut | ✅ 02/12 — à `H7` (175 × 300), repris sur les [index des tailles](../../art_src/docs/tailles/gabarits.md) depuis sa figure du 29/11, sans régénérer : de face, en garde, l'épée rouillée levée, le bouclier rond, des haillons brun gris ([son brief](../../art_src/sprites/squelette/tier_2/squelette_brief.md)) ; exporté dans le jeu en `0.6.5` |
| **Zombie enragé** | Zombie — la contagion (B165) | Neuf | [donnée](../../assets/data/enemies/zombie_enrage/enemy.json) | [donnée](../../assets/data/enemies/zombie_enrage/enemy.json) | Morsure 5 + Poison 2 (3 tours), puis Morsure 7 + Poison 1 (3 tours) | #5 pose d'un statut | ✅ 01/12 — au gabarit `humanoide_moyen` (180 × 270), de face, un cadavre décharné prêt à charger, les bras en griffes, une coulée de bave verte pour le Poison, les yeux jaunes ([son brief](../../art_src/sprites/zombie/tier_2/zombie_brief.md)) |
| **Loup des ombres** | Loup — la curée (B165) | Neuf | [donnée](../../assets/data/enemies/loup_ombres/enemy.json) | [donnée](../../assets/data/enemies/loup_ombres/enemy.json) | Tirage (B166) : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3) ; « 3×2 » sur la pastille (B170) | #4 plusieurs coups | ✅ 01/12 — à `H5` (95 × 240), un loup noir naturel, debout, de face, à hauteur d'yeux, les yeux ambre, des reflets gris-bleu sur le pelage ([son brief](../../art_src/sprites/loup/tier_2/loup_brief.md)) |
| **Voleur des cryptes** | Voleur — briser l'armure (B165) | Neuf | [donnée](../../assets/data/enemies/voleur_cryptes/enemy.json) | [donnée](../../assets/data/enemies/voleur_cryptes/enemy.json) | Brise-armure 8 (détruit jusqu'à 8 d'armure, sans toucher les PV, B169), puis Dague 6 | #14 perce-armure | ✅ 02/12 — à `H6 × L6` (209 × 270), de trois quarts tourné vers le héros, un bandit des ombres vivant, tout en noir, capuchon et bande sur le visage, une seule dague en main, l'autre poing vide ([son brief](../../art_src/sprites/voleur/tier_2/voleur_brief.md)) |
| **Golem d'argile** | Golem — l'Armure (B165) | Neuf | [donnée](../../assets/data/enemies/golem_argile/enemy.json) | [donnée](../../assets/data/enemies/golem_argile/enemy.json) | Armure +10, puis Coup lourd 12 ; son armure retombe au début de son tour (B168) | #10 se renforcer | ✅ 01/12 — à `H6 × L6` (192 × 270), de face, une masse d'argile brun-ocre pétrie à la main, des galets de rivière enfoncés aux épaules et aux bras pour l'Armure, un glyphe gravé au front ([son brief](../../art_src/sprites/golem/tier_2/golem_brief.md)) |
| **Harpie** | Harpie — le Vulnérable (B165) | Neuve | [donnée](../../assets/data/enemies/harpie/enemy.json) | [donnée](../../assets/data/enemies/harpie/enemy.json) | Serres 6 + Vulnérable 1 (2 tours), puis Serres 7 | #5 pose d'un statut | ✅ 02/12 — à `H4 × L5` (176 × 210), de face, la harpie du mythe : un corps d'oiseau de proie brun-gris aux ailes levées, une tête de vieille femme aux yeux jaunes et au petit bec, la collerette crème, perchée sur ses serres ([son brief](../../art_src/sprites/harpie/tier_2/harpie_brief.md)) |

---

## 4. Tier 3 — dès l'acte 11 — vague 6

**Liste confirmée le 04/12 (B185)**, ses familles avec elle (B186). Concepts : le 27/07, sauf l'Orc (B48) et la Faucheuse (sprite existant). **Deux ennemis portent les phases** (#15) : l'Ogre, la rage, et la Gargouille, l'éveil. Valeurs, lignée et lecture des phases tranchées le 05/12 (B187 à B193). **Les sept sont livrés en `0.6.6`** (vague 6, sur la branche `feat/v0.6.6-bestiaire-tier-3`, le 05/12) : leur donnée fait foi, et leurs valeurs ne se recopient plus ici ; l'Orc garde la sienne (B192).

| Ennemi | Famille (B2) | État | PV · dégâts · critique | XP · or | Intentions | Mécanismes | Sprite livré |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Orc Furieux** | Orc — la Puissance | Existant, redessiné (B52) ; garde son cycle (B192) | [donnée](../../assets/data/enemies/orc/enemy.json) | [donnée](../../assets/data/enemies/orc/enemy.json) | Attaque 8, puis Puissance +2, puis attaque 12 | #10 se renforcer | ✅ 04/12 — à `H8` (310 × 330), repris sur les [index des tailles](../../art_src/docs/tailles/gabarits.md) depuis sa figure du 29/11, sans régénérer (B114) : massif, torse nu, la peau vert sombre, une hache dans chaque poing, tenues basses ([son brief](../../art_src/sprites/orc/tier_3/orc_brief.md))  ; exporté dans le jeu en `0.6.6`, canevas 318 × 346 |
| **Squelette faucheuse** | Squelette — la Faiblesse | Neuve ; un ennemi à part, qui croise le Squelette (B187) | [donnée](../../assets/data/enemies/squelette_faucheuse/enemy.json) | [donnée](../../assets/data/enemies/squelette_faucheuse/enemy.json) | Fauche 10 + Faiblesse 1 (2 tours), puis Fauche 14 (B193) | #5 pose d'un statut | ✅ 04/12 — à `H9` (216 × 360, faux comprise), refaite sous Z-Image (B94) sur les [index des tailles](../../art_src/docs/tailles/gabarits.md) : de face, accroupie, la grande faux de fer noir tenue debout à deux mains, une robe à capuche noir charbon, les os ivoire du Squelette ([son brief](../../art_src/sprites/squelette/tier_3/squelette_faucheuse_brief.md)) ; l'ancienne, de l'ancienne chaîne, est aux archives |
| **Nécromancien novice** | Nécromancien — relever les morts (B186) | Neuf | [donnée](../../assets/data/enemies/necromancien_novice/enemy.json) | [donnée](../../assets/data/enemies/necromancien_novice/enemy.json) | Invoque un Squelette s'il n'en a pas ; sinon, Trait d'ombre 7 (B190, B191) | #11 invocation | ✅ 05/12 — à `H7` (186 × 300), la taille de ses Squelettes : un cultiste maigre en robe à capuche rouge sang terni, un jeune visage hâve, un crâne dans une main, une flamme verte dans l'autre ([son brief](../../art_src/sprites/necromancien/tier_3/necromancien_brief.md)) |
| **Chevalier déchu** | Chevalier — ignorer l'armure (B186) | Neuf | [donnée](../../assets/data/enemies/chevalier_dechu/enemy.json) | [donnée](../../assets/data/enemies/chevalier_dechu/enemy.json) | Taille 9, puis Armure +12, puis Frappe perçante 11, qui ignore l'armure (B169, B193) | #10 se renforcer, #14 perce-armure | ✅ 04/12 — à `H8` (141 × 330), dans une boîte `H8 × L6` : le reflet sombre du Paladin, une armure de plates noircie, un heaume fermé où luit du violet, une cape en lambeaux, le tabard à la croix rouge souillée, planté les deux mains sur la garde d'une grande épée fichée en terre ; la corruption violette aux jointures. Le Chevalier spectral, sa forme du tier 4, sera un dullahan (le propriétaire, 04/12) ([son brief](../../art_src/sprites/chevalier/tier_3/chevalier_dechu_brief.md)) |
| **Sorcière des marais** | Sorcière — les maléfices alternés (B186) | Neuve | [donnée](../../assets/data/enemies/sorciere_marais/enemy.json) | [donnée](../../assets/data/enemies/sorciere_marais/enemy.json) | Maléfice 6 + Poison 3 (3 tours), puis Maléfice 6 + Gel 2 (B193) | #5 pose d'un statut ou d'une charge | ✅ 05/12 — à `H8` (219 × 330), la hauteur de la Mage : une jeune sorcière en robe vert de tourbe en lambeaux, un grand chapeau pointu affaissé, un corbeau sur son bord, le poison vert dans une main, le givre bleu dans l'autre ([son brief](../../art_src/sprites/sorciere/tier_3/sorciere_brief.md)) |
| **Ogre bourrin** | Ogre — la rage (B186) | Neuf | [donnée](../../assets/data/enemies/ogre_bourrin/enemy.json) | [donnée](../../assets/data/enemies/ogre_bourrin/enemy.json) | Massue 10, Massue 10, Frappe énorme 16 ; sous 50 % de ses PV, la rage : Massue 13, Frappe énorme 20 (B193) | #15 phases | ✅ 04/12 — dans une boîte `H8 × L9` (257 × 330), la hauteur de l'Orc : un colosse de face à la peau gris bleuté, hirsute et barbu de brun sombre, un pagne de peaux, appuyé de l'avant-bras sur un tronc arraché dressé au sol, des fers rompus aux poignets ; un seul sprite, la rage se lit par l'encoche, le texte et l'icône de B188 ([son brief](../../art_src/sprites/ogre/tier_3/ogre_brief.md)) |
| **Gargouille animée** | Golem — l'Armure ; sa forme de tier 3 y ajoute l'éveil (B186) | Neuve | [donnée](../../assets/data/enemies/gargouille_animee/enemy.json) | [donnée](../../assets/data/enemies/gargouille_animee/enemy.json) | En pierre, Armure +12, puis Coup de pierre 9 ; sous 50 % de ses PV, l'éveil : Griffes 6×2 (B185, B193) | #10 se renforcer, #15 phases | ✅ 04/12 — **deux sprites** à `H7` (300 px, socle compris), la même créature à la même échelle : un démon de granit aux cornes de bélier et aux ailes de chauve-souris, une croix gravée au front (le glyphe du Golem) ; **de pierre**, accroupie sur son socle taillé, les yeux éteints ; **éveillée**, dressée sur son socle brisé, les ailes ouvertes, les yeux orange ; l'un remplace l'autre au passage du seuil (B188) ([son brief](../../art_src/sprites/golem/tier_3/gargouille_brief.md)) |

---

## 5. Tier 4 — dès l'acte 16 — vague 8

**Liste à confirmer** : [fiche de la vague 8](vague_8_tier_4.md). Concepts : le 27/07, sauf l'Élémentaire de foudre, ajouté par le propriétaire le 07/12. Ses valeurs se fixent après la refonte de la difficulté (B69).

| Ennemi | Famille (B2) | État | PV · dégâts · critique | XP · or | Intentions | Mécanismes | Sprite livré |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Élémentaire de feu** | Élémentaire, une famille à part (le propriétaire, 07/12) | Neuf | à fixer | à fixer | Chaque coup pose du Feu | #5 pose d'une charge | ✅ 07/12 — à `H8` (198 × 330), dans une boîte `H8 × L7` : le haut d'un géant de croûte de charbon fendue de braise, sans jambes, le bas en colonne de flammes torsadée, une tête lisse aux fentes d'yeux jaunes, une couronne de flammes pleines, les restes d'une entrave (un large collier de fer à runes, des fers brisés aux poignets, des chaînes rompues) ; **les effets animés au moteur**, ancrés aux poings (30, 231) et (173, 231), aux épaules, à la tête et au pied de la colonne ([son brief](../../art_src/sprites/elementaire/tier_4/elementaire_feu_brief.md)) |
| **Élémentaire de givre** | Élémentaire, une famille à part (le propriétaire, 07/12) | Neuf | à fixer | à fixer | Chaque coup pose du Gel | #5 pose d'une charge | ✅ 07/12 — à `H8` (239 × 330), dans une boîte `H8 × L8` : un yéti de givre, une silhouette différente du feu (le propriétaire), massif et voûté, le corps en plaques de glace bleue à facettes, une toison de givre blanc en pointes, une crête de pics sur le dos, un masque de glace aux fentes d'yeux ; la même entrave que le feu ; **les effets animés au moteur**, ancrés aux poings (42, 231) et (216, 231), aux épaules, à la tête et aux pieds ([son brief](../../art_src/sprites/elementaire/tier_4/elementaire_givre_brief.md)) |
| **Élémentaire de foudre** | Élémentaire, une famille à part (le propriétaire, 07/12) | Neuf (le propriétaire, 07/12) | à fixer | à fixer | Chaque coup pose de la Foudre | #5 pose d'une charge | ❌ |
| **Chevalier spectral** | Chevalier — ignorer l'armure (B186) | Neuf | à fixer | à fixer | Une attaque qui perce toujours l'armure | #14 perce-armure | ✅ 07/12 — à `H8` (185 × 330), dans une boîte `H8 × L6` : le Chevalier déchu mort et revenu, un dullahan sans tête, de face, la même armure noircie, fendue et rouillée, le tabard beige à la croix rouge délavée, son heaume aux yeux violets calé sous le bras gauche, la grande épée tenue basse de la main droite ; **livré sans la flamme du col, que le moteur ajoutera, animée** (le propriétaire), ancrée au centre du col, (96, 16) sur le sprite ([son brief](../../art_src/sprites/chevalier/tier_4/chevalier_spectral_brief.md)) |
| **Chaman orc** | Orc — la Puissance (le propriétaire, 07/12) | Neuf | à fixer | à fixer | Soigne ou renforce les autres ennemis : le premier soutien | #13 viser un allié | ✅ 07/12 — à `H8` (214 × 330), dans une boîte `H8 × L6` : un autre orc que l'Orc Furieux, de la même race, un vieil ancien voûté et décharné, de face, les côtes saillantes, un crâne de loup en coiffe et sa peau en manteau, des colliers d'os, des peintures de craie blanche, le grand bâton noueux dans la main droite, la main gauche levée de côté, paume ouverte ; **les effets du soutien seront faits par le moteur**, partant du creux de la paume, (202, 111) sur le sprite ([son brief](../../art_src/sprites/orc/tier_4/chaman_orc_brief.md)) |
| **Aberration difforme** | Aberration, une famille neuve (le propriétaire, 07/12) | Neuve | à fixer | à fixer | Un coup qui pose à la fois le Vulnérable et la Faiblesse | #5 pose d'un statut | ❌ |

---

## 6. Tier 5 — dès l'acte 21 — vague 9

**Liste à confirmer** : [fiche de la vague 9](vague_9_tier_5.md). Concepts : le 27/07, qui les appelait des « quasi-boss ». Ses valeurs se fixent après la refonte de la difficulté (B69).

| Ennemi | Famille (B2) | État | PV · dégâts · critique | XP · or | Intentions | Mécanismes | Sprite livré |
|:---|:---|:---|:---|:---|:---|:---|:---|
| **Liche mineure** | à nommer | Neuve | à fixer | à fixer | Cycle de quatre : se renforcer, attaque lourde, se soigner, attaque perce-armure | #10 se renforcer et soin de soi, #14 perce-armure | ❌ |
| **Béhémoth de guerre** | à nommer | Neuf | à fixer | à fixer | Des PV énormes ; une attaque massive tous les deux tours, annoncée | une annonce à deux tours serait un mécanisme hors catalogue : à trancher | ❌ |
| **Cavalier de la mort** | à nommer | Neuf | à fixer | à fixer | Une marque à dégâts différés ; une esquive occasionnelle | #18 dégâts différés, #8 esquive | ❌ |
| **Chimère trifrons** | à nommer | Neuve | à fixer | à fixer | Trois intentions en alternance : Feu, Gel, Foudre | #5 pose d'une charge | ❌ |
| **Dragon juvénile** | à nommer | Neuf | à fixer | à fixer | La rage sous 50 % de ses PV | #15 phases | ❌ |

---

## 7. Sans tier ni vague

- **Le Bandit de grand chemin** : son larcin est passé au Gobelin (B49) ; il pourrait revenir comme une forme plus haute de la famille Gobelin.
- **Les boss** : aucun concept encore. Ils forment un tier à part (B47), et leur fiche est à écrire.

---

## 8. Ce que ce dictionnaire ne sait pas encore

- **L'XP et l'or des tiers 2 à 5** : la règle de B130 les tirera de leur prix, comme pour le tier 1 (le Rat, sur son prix final, demi-place comprise : 10 XP et 7 or).
- **Les signatures de famille** : B2 en nomme six (Rat, Slime, Araignée, Gobelin, Squelette, Orc), B131 deux de plus (Corbeau, le vol de vie ; Kobold, l'esquive) et la règle : la signature d'une famille est son mécanisme du tier 1. Les ennemis neufs des tiers 2 à 5 n'en ont pas encore. **Leur dossier, lui, est tranché** (décision du propriétaire du 25/11) : la famille d'un sprite est le nom de la créature, `art_src/sprites/corbeau/tier_1/`, car une famille n'est que l'évolution d'une même créature d'un tier à l'autre — et la plupart n'auront qu'un tier.
- **Les identifiants** : le nom du dossier de chaque ennemi neuf, fixé par la spec de sa vague — au tier 1 : `rat`, `slime_givre`, `slime_braise`, `slime_orage`, `araignee_venimeuse`, `corbeau_charognard`, `kobold_eclaireur` ; au tier 2 : `rat_alpha`, `zombie_enrage`, `loup_ombres`, `voleur_cryptes`, `golem_argile`, `harpie`.
- **Toutes les valeurs des tiers 3 à 5.**
- **L'ennemi du tier 2 qui porte le choix d'intention** (B70), et **le premier ennemi qui contre-attaque en dégâts** par la riposte (B71).
