---
description: Bosses (P-05 wave 10) — a boss is an enemy whose file names its place ("boss": "<location>", head.png required, tier and place refused); a location without a boss fails the load; placeBosses shuffles the reserve onto the three top nodes when the map is generated and MapNode.bossId is saved with it; EncounterSystem.compose opens on the named boss, or draws one from the location's reserve; own strength curve (encounters.json "boss" — hp × m^2, attack × m^0.5, m of the act without node multiplier, no hpBonus nor attack ratio, its minions on the same curve); a phase acts when it begins (onEnter makes an EnemyValues minion enter, opening plays once before the cycle, when has_minion / no_minion picks between two sibling phases at one threshold), a phase counted in turns hatches (afterTurns, countdown, EnemyHatching); devour eats the strongest own minion; needs armor cancels an announced blow in the player's turn when the armour is gone (CancelRules); the boss flag follows the data, not the node; the boss stands at the centre of the arc under a bar at the top of the screen; three heads on the map; the m × 2 fallback, boss_ prefix and nodeMultipliers.boss are gone; three forest bosses and the Brood, 38 enemies; amends ADR-134, ADR-136 and ADR-117; completes ADR-124, ADR-125, ADR-129, ADR-130, ADR-131, ADR-138 and ADR-139
---

# ADR-140 — Les Boss : une Réserve par Lieu, une Courbe à Eux, des Phases qui Agissent

### Statut

✅ Accepté — 2026-12-17 (P-05, le bestiaire, et P-09 ; décisions du propriétaire **B288 à B318** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.35 à §1.37).
**Vague 10 du [chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), la dernière, dans `main`
depuis le 2026-12-17, fusionnée et taguée `v0.7.0`** ; sa clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
[Fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_10_boss_lourd_spec.md) (A1 à A44, §2 ;
options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-17-bestiaire-vague-10-compte-rendu.md) (§2, §4).
Leurs motifs ne se recopient pas ici.

**Amende [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (le boss : ni m × 2, ni acte de tier
avancé, ni tirage parmi les ennemis ordinaires), **[ADR-134](ADR-134-le-moteur-de-la-difficulte.md)**
(l'ennemi au préfixe `boss_`, retiré) **et [ADR-117](ADR-117-les-charges-elementaires.md)** (le seuil de
Gel de 6 suit l'ennemi, et non plus le combat). **Complète
[ADR-124](ADR-124-le-langage-des-intentions.md)** (`countdown`, `devour`, `needs`),
**[ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)** (un boss au centre, sa barre en
haut), **[ADR-129](ADR-129-les-mecanismes-du-tier-2.md)** (un ennemi entre aussi par une phase),
**[ADR-130](ADR-130-le-choix-d-intention.md)** (`skipUnless` mêle cycle et condition),
**[ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (une phase agit quand elle commence, se compte en
tours, ou a une sœur), **[ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (viser ses propres
petits) **et [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (l'élan du Roi ;
`WindUpStrategy` devient `AnnounceStrategy`). Tous dix ne changent que de Statut.

**Amendé le 2026-12-19** (vague 1 du chantier des biomes, livrée sur la branche `feat/v0.7.1-moteur-des-biomes`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : par [ADR-143](ADR-143-la-difficulte-par-niveau.md), la force d'un boss est (niveau + acte) / 2 au lieu du m de l'acte, et l'exposant de ses PV passe de 2 à 1,5 (B307) ; par [ADR-144](ADR-144-le-biome-donnee-de-la-run.md), les boss d'une carte sont ceux du lieu qui joue le biome de l'acte.

**Complété le 2026-12-20 par [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (vague 2 du chantier des biomes) : `collapse`, un ennemi à 0 PV qui tombe en pièces et se relève ; la victoire attend aussi les tombés, et la récompense, son cri.

**Complété le 2026-12-23 par [ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md)** (vague 4 du chantier des biomes) : un boss peut n'être que ses parties, `parts`, chacune à sa barre sur le plateau ; seul son nom reste en haut de l'écran.

**Complété le 2026-12-26 par [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md)** (vague 5 du chantier des biomes) : trois boss à trois paliers, à 75, 100 et 125 % de leurs valeurs écrites.

**Complété le 2026-12-28 par [ADR-155](ADR-155-le-boss-final-en-donnee.md)** (vague 6 du chantier des biomes) : les entrants d'une phase peuvent être tirés parmi les lieux visités.

### Contexte

Un nœud de boss ouvrait sur un ennemi ordinaire, seul, à m × 2, tiré à l'entrée du combat : le joueur
choisissait une récompense, jamais un adversaire. Ce repli, provisoire depuis B208, tenait lieu de tier
boss. Deux choses manquaient pour écrire un vrai combat de boss en donnée :

- **la courbe** : de l'acte 1 à l'acte 8, les dégâts d'un héros par tour se multiplient par dix, ses PV
  max par 1,4 (journaux de run, B307). Au m des autres ennemis, un boss meurt trop vite et frappe trop
  fort ;
- **le moment où une phase agit.** Les phases d'ADR-131 changent une liste d'intentions au tirage
  suivant. Le Roi qui se divise, la Mère qui se jette sur un petit ou l'œuf qui éclot veulent un effet
  au passage même, et les œufs se comptent en tours, pas en PV.

### Décision

1. **Un boss se dit par son lieu.** `"boss": "forest"` dans `enemy.json` ; `head.png` y est exigé et
   refusé ailleurs, `tier` et `place` y sont refusés. **Un lieu sans boss est une faute de chargement** :
   le jeu ne démarre pas sur une carte dont le sommet serait vide. Un nouveau biome apporte donc ses
   boss sans code. `summonedOnly` écarte de même la Couvée : un seul prédicat, `isDrawable`, dit ce
   qu'un combat ordinaire ou d'élite peut tirer.
2. **Le nœud nomme son boss, et la carte le garde.** La réserve du lieu est mélangée à la génération de
   la carte, un boss par nœud, chacun une fois avant tout doublon ; `MapNode.bossId` se sauvegarde. Le
   joueur choisit un adversaire autant qu'une récompense. Un `bossId` absent, inconnu ou d'un autre lieu
   se tire dans la réserve à l'entrée du combat, sans être récrit sur le nœud.
3. **Un boss a sa courbe** : PV et Armure × m^**2**, coups × m^**0,5**, m étant celui de l'acte **sans
   multiplicateur de nœud**, sans bonus de PV ni ratio d'attaque. Les PV montent
   vite, l'attaque doucement. Ses petits suivent la même courbe. Il porte à lui seul
   la récompense du nœud, inchangée (× 2).
4. **Un petit a ses valeurs, pas son fichier.** `{enemyId, maxHp, attack}` (`EnemyValues`) décrit « un
   ennemi du jeu, ses valeurs », lu par l'entrée à un seuil et par l'éclosion ; un seul arrondi,
   valeur × part × coefficient.
5. **Une phase agit quand elle commence.** `onEnter` fait entrer des ennemis au passage, réglé à
   l'écriture de l'état ; `opening` est une ouverture jouée une fois avant la liste. L'ennemi entré agit
   à la phase suivante et **ne subit rien de la carte qui l'a détaché** (B316).
6. **Deux phases sœurs partagent un seuil**, départagées par `when` : `has_minion` (le Festin) puis
   `no_minion` (la colère). Choisie au passage, elle se relit tant que l'ouverture n'est pas annoncée ;
   sans proie à l'heure du Festin, le tour est perdu et la colère prend la suite. **Gelée à ce tour, la
   Mère perd le Festin et reprend son cycle** (B311, B312) : le Gel l'emporte sur la colère.
7. **L'éclosion est une phase comptée en tours** (`afterTurns`), dernière de sa liste. Un tour gelé ne
   compte pas. L'ennemi éclos garde l'id, la place, l'invocateur, les statuts et les charges de l'œuf, à
   pleins PV ; chaque phase quittée avant l'éclosion lui ôte une part.
8. **Le Festin** (`devour`) vise le plus fort de **ses propres petits** vivants, lui prend ses PV courants
   et le retire dans la même écriture, sans mort : ni relique, ni récompense, ni *Frénésie*.
9. **Un coup peut exiger l'Armure de son porteur** (`needs: armor`). Le contrôle se fait **au tour du
   joueur seulement** : l'Armure d'un ennemi tombe à 0 à l'ouverture de la phase ennemie, et la lire
   alors annulerait tout. Une intention annulée est perdue, dite aussitôt, barrée à la pastille.
10. **Le drapeau de boss suit la donnée, et non le nœud** : les petits d'un boss gèlent à 3 et ont le rang
    ordinaire (B296, B317).
11. **À l'écran, le boss ne bouge pas** : au centre de l'arc, ses petits de part et d'autre, l'arc glissant
    en 0,3 s ; sa barre, son nom, ses statuts, ses encoches et son intention en haut, au milieu. Sur la
    carte, trois têtes de 84 px, la récompense en pastille (B314).
12. **Le repli disparaît** : `isCustomBoss`, `boss.minPlace`, `nodeMultipliers.boss`,
    `attackRatios.boss` et `nodeActOffsets.boss` avec lui. Un nœud de boss n'ouvre plus que sur un boss.
13. **Trois boss et la Couvée en donnée.** Aucun code ne nomme la Mère, le Roi ni le Seigneur.

### Preuves dans le code

- `lib/models/data/enemy_data.dart` (`boss`, `headPath`, `summonedOnly`, `hatching`),
  `lib/models/data/enemy_phase_data.dart`, `lib/models/data/enemy_hatching.dart`,
  `lib/models/data/enemy_values.dart` ; `lib/services/game_data_service.dart` (`bossLocationFaults`).
- `lib/services/map/map_content_placer.dart` (`placeBosses`), `lib/models/map_node.dart` (`bossId`),
  `lib/game/systems/encounter_system.dart` (`isDrawable`, `compose`),
  `lib/models/data/encounter_rules_data.dart` (`BossCurve`).
- `lib/game/systems/phase_rules.dart` (`crossed`, `withoutPrey`), `lib/game/systems/cancel_rules.dart`,
  `lib/game/controllers/combat_controller.dart` (setter de `state`, `devour`, `hatched`),
  `lib/game/controllers/combat/turn_phase_manager.dart` ;
  `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`AnnounceStrategy`, `DevourStrategy`).
- `lib/game/systems/boss_bar_layout.dart`, `lib/game/systems/arc_layout.dart` (`placeAroundBoss`),
  `lib/game/components/entities/boss_card.dart`, `lib/game/components/entities/boss_crest.dart` ;
  `lib/ui/widgets/map/map_node_widget.dart`.
- `assets/data/encounters.json` (bloc `boss`), `assets/data/enemies/mere_araignees/`, `couvee/`,
  `roi_slimes/`, `seigneur_cornu/`.
- Tests : `test/unit/` — `boss_reserve_test.dart`, `boss_map_test.dart`, `boss_curve_test.dart`,
  `enemy_boss_data_test.dart`, `enemy_values_test.dart`, `phase_entrance_test.dart`,
  `hatching_test.dart`, `devour_test.dart`, `cancelled_blow_test.dart`.

### Conséquences

- Un biome de plus (P-12) est un dossier de lieu et ses boss, sans code. Il ne peut plus se livrer sans
  eux.
- Les phases qui agissent, l'éclosion, le Festin et le coup annulé servent à tout ennemi, sous deux
  bornes : l'éclosion est refusée sur un boss, et la phase muette (sans icône ni cri) l'est aussi.
- Les combats ordinaires et d'élite ne changent pas.
- **Laissés ouverts** (compte rendu §0, §2 et §4) : l'arc d'un combat ordinaire ne glisse toujours pas
  (B174) ; un coup qui exige une Armure que sa liste ne donne jamais se charge sans faute ; la fiche ne
  dit ni l'Armure de la seconde Écorce du Seigneur, ni le slime qui sort du Roi ; nettoyer les petits de
  la Mère n'est pas toujours le meilleur choix d'un héros fort (B298).
- Toutes les valeurs sont de départ (B308), calculées et jamais jouées, à calibrer avec le journal.
  Aucun effet animé (B291), à la file de P-56.
