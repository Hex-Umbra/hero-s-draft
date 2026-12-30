---
description: "Shape of a run and its end — at the end of each loop the player chooses between another loop and the Void; the finale is a data block outside the loop's order; beating its boss is the only victory, scored by data, and a won or lost run erases its save."
---

# ADR-154 — La forme de la run et sa fin

### Statut

✅ Accepté — 2026-12-28 (P-10, la condition de victoire). Décisions du propriétaire **M3, M6, M9, M22, M23,
M121, M122, M132, M133, M136, M138, M141 à M143, M145 et M146** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3, et choix A11, A12,
A17 et A18, §4. **M149 à M151, M153, M154, M156, M158, M159, M161 et M163 ont été prises en continu, à juger
par le propriétaire** ; M155, tranchée par lui
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md)). Vague 6 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md),
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_6_finale_lourd_spec.md), W1 à W13, W24 à W30,
W37 et W38. Dans `main` depuis le 2026-12-28 ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
Livrée avec [ADR-155](ADR-155-le-boss-final-en-donnee.md).

**Amende [ADR-144](ADR-144-le-biome-donnee-de-la-run.md) et [ADR-153](ADR-153-chaque-biome-a-son-lieu.md)** :
un lieu peut être hors de l'ordre de la boucle, s'il est celui de la finale. **Amende
[ADR-143](ADR-143-la-difficulte-par-niveau.md)** : le niveau vient de l'étape, plus de l'acte seul. **Complète
[ADR-069](ADR-069-systeme-de-sauvegarde-de-run-checkpoint-carte-refr.md) et
[ADR-146](ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md)** : ce qui se sauve, et
quand. Les uns et les autres ne changent que de Statut.

**Amendé le 2026-12-30 par [ADR-156](ADR-156-le-heros-vainqueur-devenu-boss.md)** (vague 7) : la finale a le
Premier Héros et un boss par classe, un seul par run ; la mémoire ne compte plus les victoires ; l'écran des scores a trois temps.

### Contexte

Une run n'avait qu'une fin, la mort. Le boss de l'acte 5 ouvrait l'acte 6, et ainsi de suite : rien à gagner,
rien à comparer d'une run à l'autre. Trois faits du code bornaient la solution :

1. Tout lieu devait être dans `loop.order`, et tout biome de l'ordre avait un niveau à son rang ; la finale
   n'a ni rang, ni place dans la boucle.
2. Le niveau se calculait de l'acte seul, `TierRules.levelAt(rules, act)`. L'acte 6 aurait eu le même niveau
   dans la Forêt de la deuxième boucle et dans la finale.
3. La mort se jugeait à chaque écriture des PV. Un héros à 0 au milieu d'une carte, que son Vol de vie allait
   relever, perdait sa sauvegarde ; un combat gagné et perdu à la fois n'avait pas de règle.

### Décision

**La boucle, puis un choix, puis au besoin le Vide, dont le boss clôt la run.**

1. **La finale est un bloc optionnel d'`encounters.json`**, `finale` : son lieu (`location`), ce qu'elle ajoute
   au niveau (`levelBonus`, 2), les nœuds de son sommet (1), son plafond de promotion (5) et les points
   (`score`). Sans lui, le dernier boss ouvre l'acte suivant, comme avant. Le lieu qu'il nomme est hors de
   `loop.order` : le chargement refuse qu'il y soit aussi, et lui veut un seul boss.
2. **Une étape se calcule une fois**, `ActStage` (`BiomeRules.stageOf`) : l'acte, la boucle, la place — nulle
   dans la finale —, le niveau et le plafond. Tout ce qui demandait le niveau d'un acte lit l'étape. Le Vide se
   joue à la dernière place de la boucle finie, plus 2 : niveau 5 à l'acte 6, 6 à l'acte 11.
3. **La carte du Vide est une carte comme une autre** (M136), à dix étages, au sommet d'un seul nœud, sans
   récompense annoncée. N'y sortent que ses créatures, qui répondent à tous les tiers (M121).
4. **Le choix attend dans la run.** La récompense du dernier boss prise, `RunState.nextLoopOrder` reçoit
   l'ordre de la boucle suivante, tiré à ce moment et jamais retiré. `continueLoop()` et `enterFinale()` y
   répondent, chacun en une seule écriture, qui l'efface. Rouvrir le jeu redonne le même choix, le même ordre.
5. **Le portail remplace la carte tant que le choix attend** : le décor du boss vaincu, deux ouvertures, gains
   et risques au survol, le tout calculé (`PortalForecast`). Sans confirmation. Si ses images manquent, le
   choix reste possible.
6. **La victoire a un seul chemin** : `CombatController.winCombat` → `RunController.combatWon` →
   `ScoreRules.endsRun`. `RunState.score` non nul est la victoire (`isWon`), et elle l'emporte sur la mort
   (M142). Un combat se juge **après** la résolution de la carte, de la signature ou de l'action ennemie, par
   `combatVerdictProvider`.
7. **Ce qui se sauve, et quand** : un point de sauvegarde à la récompense du boss, choix compris, un autre à la
   réponse ; **la sauvegarde s'efface à la mort et à la victoire**, avant toute scène, et `SaveService.save`
   refuse une run finie. `RunState.score` ne se sérialise jamais.
8. **Le score est une donnée et un calcul pur** (`ScoreRules.scoreOf`) : le boss final, chaque boucle au-delà
   de la première, chaque boss, chaque élite, chaque ennemi. `RunStats` tient les comptes au fil de la run,
   ajoutés par combat gagné : un combat rejoué compte une fois.
9. **La mémoire du boss final survit aux runs**, sous sa propre clé (`final_boss_memory_v1`) : défaites,
   victoires, combat commencé et abandonné. Une run de debug la lit et ne l'écrit jamais.

### Options écartées

- **`void` dans `loop.order`, avec une exception** : chaque lecteur de l'ordre aurait dû la connaître.
- **Un nœud « portail » sur la carte** : le choix se fait dans l'arène (M122), et la carte de l'acte fini
  n'avait plus rien à dire.
- **Ouvrir l'acte suivant, puis le défaire** si le joueur prend le Vide : deux cartes tirées, deux journaux, un
  instant où la run ment.
- **La victoire prononcée par l'écran, après la dernière scène** : fermer le jeu pendant la scène aurait perdu
  la run gagnée, ou l'aurait fait rejouer.
- **Les statistiques tirées du journal de run** : il n'existe qu'en debug.
- **Une fenêtre de confirmation** : le survol, ou le premier appui au doigt, dit déjà ce que coûte le choix.
- **Un décor du Vide par ordre de boucle** : 120 images, contre 51 pièces que le jeu compose.

### Preuves dans le code

- `lib/models/act_stage.dart`, `lib/game/systems/biome_rules.dart` (`stageOf`, `openAct`),
  `lib/game/systems/tier_rules.dart` (`belongsToFinale`), `lib/models/data/encounter_rules_data.dart`.
- `lib/game/controllers/run/map_progression_manager.dart`, `lib/game/controllers/run_controller.dart`,
  `lib/game/controllers/combat_controller.dart`, `lib/game/controllers/checkpoint_controller.dart`,
  `lib/services/save_service.dart`.
- `lib/game/systems/score_rules.dart`, `lib/models/run_score.dart`, `lib/models/run_stats.dart`,
  `lib/game/services/run_clock.dart`.
- `lib/models/final_boss_memory.dart`, `lib/services/final_boss_memory_service.dart`,
  `lib/game/controllers/final_boss_memory_controller.dart`.
- `lib/ui/screens/portal_screen.dart`, `lib/ui/screens/scores_screen.dart`,
  `lib/game/systems/portal_forecast.dart`.
- Tests : `test/unit/finale_rules_test.dart`, `test/unit/finale_location_test.dart`,
  `test/unit/loop_choice_test.dart`, `test/unit/run_victory_test.dart`, `test/unit/finale_run_test.dart`,
  `test/unit/final_boss_memory_test.dart`.

### Conséquences

- **Une run se gagne.** Continuer reste possible sans limite : la boucle suivante rapporte 1 000 points et
  rend le boss final plus fort.
- **Hors de la finale, trois choses changent** : le choix à la fin de chaque boucle ; un héros qui tombe avec
  le dernier ennemi meurt, sans récompense ; un Vol de vie qui le relève ne coûte plus la sauvegarde. Le banc
  de combats, comparé à la `0.7.5`, ne trouve aucun écart ailleurs.
- **Un sixième biome doit aussi apporter son portail et ses pièces du Vide** : `layers` représente exactement
  les biomes de l'ordre, le chargement refuse une pièce en moins ou en trop.
- **Le niveau gagné contre le dernier boss se choisit après le portail**, sur la carte neuve.
- **« Le prix » et « la suite » de l'écran des scores** (M123) attendent la vague 7, qui lira `lastVictor`,
  déjà retenu.
- **Limite** : une ombre du Vide tirée sous son tier d'origine garde ses valeurs écrites et prend la force du
  tier voulu (M159), environ 6 % de moins qu'un ennemi de ce tier.
