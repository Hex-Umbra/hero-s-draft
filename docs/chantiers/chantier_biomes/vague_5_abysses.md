# Vague 5 — `0.7.5` — les Abysses

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026 ; répartition et boss écrits le 24/12. La marche à suivre pour un biome est au [README](README.md), §6.4, écrite à l'entrée du [Cimetière](vague_2_cimetiere.md).

**Poids** : à fixer au triage, selon les boss et les mécanismes des créatures nouvelles.

## Ce qu'elle livre

- **Les Abysses, à la cinquième place de la boucle** (M1), la dernière avant le choix de la vague 6 : leur dossier, leur nom, leur décor de combat.
- **Leurs créatures** (M20), presque toutes nouvelles, et **leurs trois boss** (M5).
- **La boucle complète** : cinq biomes pour cinq places. La Forêt ne remplace plus personne (A9), et la règle de non-répétition (M21) se tient enfin à l'écran.

## Prérequis — avant l'ouverture

1. ✅ **La vague 4 close**, le 23/12.
2. ✅ **Ce que sont les Abysses** : « l'autre côté », un lieu hors du monde (M91), choisi par le propriétaire le 23/12 sur [quatre maquettes](../../presentations/2026-12-23_theme_abysses/index.html). **Reste à les distinguer du Vide** (M6), qui les suit dans une run gagnée.
3. ✅ **La répartition des créatures**, décidée par le propriétaire le 24/12 (M92 à M94), [ci-dessous](#les-créatures-décidées-le-2412-o7).
4. ✅ **Le cadrage de chacun de ses trois boss** (M5), le 24/12 : le Reflet, la Tentatrice et le Passeur (M95 à M100), [ci-dessous](#les-trois-boss).
5. ✅ **Tous les sprites**, livrés le 25/12 : les créatures nouvelles, les trois boss, qui n'ont pas de petits, les ombres, les têtes de carte.
6. ✅ **Le décor de combat**, retenu par le propriétaire le 24/12 : [l'autre côté](../../../art_src/decors/abyss/arene/abyss_arene_autre_cote_brief.md), en noir et blanc, avec un œil animé (M101, M102).

| Art des Abysses | État |
|:---|:---|
| Le thème | ✅ « l'autre côté » (M91), en noir et blanc (M101) |
| Décor | ✅ [l'autre côté](../../../art_src/decors/abyss/arene/abyss_arene_autre_cote_brief.md), dessiné par le code, retenu le 24/12 ([page](../../presentations/2026-12-24_decor_abysses/index.html)) ; à exporter par la vague |
| L'œil du décor | ✅ 27 poses et leur boucle, « il rôde » (M102, [page](../../presentations/2026-12-24_oeil_abysses/index.html)) ; à exporter par la vague |
| Créatures nouvelles | huit (M93), neuf sprites avec les deux du Cultiste : ✅ la [Méduse luisante](../../../art_src/sprites/meduse_luisante/tier_1/meduse_luisante_brief.md), et l'[Étoile tombée](../../../art_src/sprites/etoile_tombee/tier_1/etoile_tombee_brief.md), livrées le 24/12, l'[Œil errant](../../../art_src/sprites/oeil_errant/tier_2/oeil_errant_brief.md), le [Tentacule](../../../art_src/sprites/tentacule/tier_2/tentacule_brief.md), la [Stèle éveillée](../../../art_src/sprites/stele_eveillee/tier_3/stele_eveillee_brief.md), le [Cultiste](../../../art_src/sprites/cultiste/tier_3/cultiste_brief.md), la [Murène d'étoiles](../../../art_src/sprites/murene_etoiles/tier_3/murene_etoiles_brief.md) et la [Roue d'yeux](../../../art_src/sprites/roue_yeux/tier_4/roue_yeux_brief.md), le 25/12 ; toutes livrées |
| Les trois boss | cadrés (M95 à M100) ; sprites, [liste ci-dessous](#les-trois-boss) : ✅ [le Reflet](../../../art_src/sprites/reflet/boss/reflet_brief.md), [la Tentatrice](../../../art_src/sprites/tentatrice/boss/tentatrice_brief.md), [le Passeur](../../../art_src/sprites/passeur/boss/passeur_brief.md) |

## Les questions que la vague tranche

**O7, pour les Abysses** : ✅ tranchée le 24/12, et **la répartition est finie** : chaque ennemi a ses biomes définitifs. Les boss sont cadrés le même jour (M95).

## Les créatures, décidées le 24/12 (O7)

Décisions [M92 à M94](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) ; les sprites des cinq lieux et les tirages sont sur [la page de la répartition](../../presentations/2026-12-24_abysses_repartition/index.html), calculés par son script `tirages_abysses.py`.

| Tier | Existantes | Nouvelles, à dessiner |
|:---:|:---|:---|
| 1 | — | Méduse luisante ; Étoile tombée |
| 2 | — | Œil errant ; Tentacule |
| 3 | — | Stèle éveillée ; Cultiste ; Murène d'étoiles |
| 4 | Élémentaire de foudre (Forêt) ; Élémentaire de givre, aux Abysses seules | Roue d'yeux |
| 5 | Golem moine (Forêt, Donjon) ; Liche mineure (Cimetière) | — |

**12 créatures, 2, 2, 3, 3 et 2 du tier 1 au tier 5.** À l'acte 5, la plus fréquente fait 19 % des ennemis ordinaires et 25 % de ceux de l'élite ; dans une première boucle, aucune n'a pu être vue avant. La Forêt rend l'Élémentaire de givre et le Démon enchaîné, qui reste aux seuls Enfers : elle garde 19 créatures, 7, 5, 3, 2 et 2 (M94).

| À dessiner | Tier | Son rôle | Pour le sprite |
|:---|:---:|:---|:---|
| **Méduse luisante** | 1 | Soigne l'ennemi le plus blessé ; seule, elle pique | Claire, elle flotte |
| **Étoile tombée** | 1 | Riposte : un coup reçu peut rendre le héros Vulnérable | Claire, petite |
| **Œil errant** | 2 | Rend Vulnérable, puis un rayon à travers l'Armure | Le petit de l'œil de l'horizon |
| **Tentacule** | 2 | Vol de vie : l'Armure du héros l'en prive | Sort de l'eau ; un ton plus clair que ceux du décor |
| **Stèle éveillée** | 3 | Donne de l'Armure à tous les ennemis, puis frappe lourdement | Pierre claire, runes dorées |
| **Cultiste** | 3 | Une phase à 50 % de ses PV : le masque tombe, il frappe bien plus fort | **Deux sprites**, avant et après |
| **Murène d'étoiles** | 3 | Prend son élan en plongeant, mord au tour suivant ; esquive parfois | Dressée hors de l'eau |
| **Roue d'yeux** | 4 | Trois rayons, puis un éclat qui affaiblit le héros | Des anneaux d'or, qui flottent |

La colonne « Pour le sprite » est une proposition de l'agent, à reprendre avec le propriétaire dans `/workflow-creature`. L'eau est sombre (M91) : toutes gagnent à être claires.

## Les trois boss

Leurs règles : M96 (le Reflet), M97 (la Tentatrice), M98 (le Passeur) ; leurs valeurs de départ, M99 ; les trois paliers qu'ils partagent, M95. Tout se joue étape par étape sur la [maquette](../../presentations/2026-12-24_boss_abysses/index.html) ; calculs : [`valeurs_abysses.py`](../../presentations/2026-12-24_boss_abysses/valeurs_abysses.py).

**Les sprites à produire.** Le propriétaire a décidé l'allure du Reflet (M100) ; le découpage des images est le conseil de l'agent, à confirmer au `/workflow-creature` de chacun.

| Boss | Corps | Pièces à part | Ombres | Tête sur la carte |
|:---|:---|:---|:---|:---|
| ✅ **[Le Reflet](../../../art_src/sprites/reflet/boss/reflet_brief.md)** | trois, un par classe, à 330 pixels, la taille du héros : une silhouette toute blanche ; l'arme et deux yeux ronds en noir (M100), et, par décision du propriétaire du 25/12, le bouclier du Paladin et le livre de la Mage. Le code les tire des portraits ([`creature_reflet.py`](../../../art_src/tools/creature_reflet.py)) | une, la même pour les trois : le tourbillon noir du torse, qui tourne ; 24 images pour un demi-tour ; sa place sur chaque corps est au brief | trois, une par corps | trois, une par classe, le liseré violet dessiné dedans |
| ✅ **[La Tentatrice](../../../art_src/sprites/tentatrice/boss/tentatrice_brief.md)** | un, à 420 pixels : une sirène en robe noire, une dizaine de tentacules dessous | aucune : le jeu dessine la carte volée à côté d'elle | une | une |
| ✅ **[Le Passeur](../../../art_src/sprites/passeur/boss/passeur_brief.md)** | un, à 420 pixels : un vieux mort soudé à sa barque, une perche et sa lanterne | aucune : la barque qui avance est sur la piste, dessinée par le jeu | une | une |

Soit **cinq corps, cinq ombres, cinq têtes de carte et le tourbillon**. Les paliers ne changent pas les corps. Les cartes retenues, la Séduction et ses chances, la piste et l'obole sont de l'interface. Les grains du tourbillon et le liseré violet du Reflet sont des particules du code ([`particules.js`](../../presentations/2026-12-24_boss_abysses/particules.js)).

## Le fichier de lot doit fixer

1. **La répartition définitive** (M92, M94), en donnée : les `locations` de cinq ennemis existants, l'Élémentaire de foudre, l'Élémentaire de givre, le Golem moine, la Liche mineure et le Démon enchaîné.
2. **Les huit créatures nouvelles** (M93) : valeurs, intentions, mécanismes, textes en français et en anglais.
3. **Les trois boss** (M95 à M100) et leurs mécanismes neufs, portés par la donnée et symétriques quand ils peuvent l'être : la mémoire des cartes jouées, le vol d'une carte, la Séduction, la traversée et l'obole. **Un sprite de boss choisi selon la classe du héros** est neuf aussi, tête de carte comprise.
4. **Le sort du repli sur la Forêt** (A9) : ne servant plus, il se retire, ou il reste comme garde-fou annoncé au chargement.
5. **La mesure de la boucle entière**, au journal de run, une fois les cinq biomes en jeu.
6. **L'animation du décor** (M102) : le jeu ne charge qu'une image par décor. Fixer où vont la planche des poses et sa boucle, en donnée, pour qu'un autre lieu puisse s'en servir, et ce que voit un joueur qui réduit les animations. **Le chargeur refuse aujourd'hui tout fichier d'un dossier de lieu qui n'est ni `location.json` ni un PNG attendu.**

## Pièges

Ceux des vagues [2](vague_2_cimetiere.md), [3](vague_3_donjon.md) et [4](vague_4_enfers.md) valent ici. S'y ajoutent :

- **Trois ombres voulues que `referential_integrity_test` refuse** (export à blanc du 25/12) : leur exception s'y inscrit avec le sprite, aucun n'est à refaire. Le Tentacule n'a pas d'ombre, son anneau d'eau le pose : l'ajouter aux ombres vides admises de la règle stricte. L'ombre de la Tentatrice finit 6 pixels au-dessus de la bande du sol, celle du Passeur 3 : les ajouter à `_shadowAboveFloor`.
- **Le boss de l'acte 5 est aujourd'hui un boss comme les autres.** Il deviendra le dernier avant le portail : ses cadrages doivent savoir qu'ils précèdent le choix de la vague 6, sans le construire.
- **Les Abysses et le Vide peuvent se ressembler**, plus encore depuis M91 : deux lieux hors du monde, qui se suivent. Leurs décors se jugent côte à côte. Le noir et blanc et l'œil géant sont pris par les Abysses (M101).
- **La carte volée est hors des piles** : l'invariant de conservation des cartes doit la compter, comme la fosse du Fossoyeur, et elle revient à la mort de la Tentatrice.
- **Classer une carte par ce qu'elle fait**, et non par son type : le Mage blesse surtout avec des Compétences.
- **L'obole passe avant *Canalisation***, qui met en réserve le mana non dépensé (M98).
- **Le Berserker n'a jamais d'Armure** : rien n'absorbe ses coups sur lui-même. À jouer contre la Tentatrice.
- **Retirer le repli de la Forêt est une suppression d'ancien chemin** : à prouver par comparaison (P11, README §6.3).
- **La Foudre et les coups multiples** : l'Élémentaire de foudre charge le héros d'un seul coup, et chaque coup suivant fait 8 de plus. À l'élite de l'acte 5, une attaque de base 12 en trois coups passe de 57 à 81. Les rencontres se calculent à plusieurs.
- **Trois ennemis dès le combat ordinaire**, pour la première fois : la Méduse et la Stèle à côté d'un troisième ennemi peuvent allonger le combat. À calculer ensemble.
- **Les boucles suivantes changent de visage** : avec cinq biomes, chaque ordre tiré est neuf. Le cas à vérifier est le passage d'une boucle à l'autre, où le premier lieu ne doit pas répéter le dernier.

## À arbitrer

Le thème, la répartition et les boss ont leur réponse. Toute autre question P naît du fichier de lot.

## Ne pas absorber

Ni le portail, ni le Vide, ni l'écran des scores ; aucune variante de biome (M4) ; l'Astral reste une idée (cadrage §5) ; aucun affixe.

## Tâches à risque

Le vol de carte et la Séduction, qui touchent au jeu des cartes du héros ; l'obole, à la fin du tour ; le retrait du repli, s'il est décidé.

## Pour `memory-bank-sync`

Un ADR par famille de mécanismes neufs ; les fiches du bestiaire et des boss ; **la ligne P-12 de la ROADMAP se clôt ici**, les cinq biomes livrés.

## Ce que le joueur voit

Cinq actes, cinq lieux, de la Forêt aux Abysses. Au-delà, ils reviennent dans un ordre chaque fois différent.
