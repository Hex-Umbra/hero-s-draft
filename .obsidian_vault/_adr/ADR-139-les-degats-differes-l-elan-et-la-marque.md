---
description: Deferred damage and the tier-5 enemies (P-05 wave 9) — the wind-up, an announcement with no effect of its own ("wind_up" → self, WindUpStrategy writes nothing) whose amount is the next intent's blow, recomputed at every read (EnemyInstance.effectiveIntent), refused at load unless a blow on the hero follows it and every later phase opens on one; the mark, a status with a due date (StatusFamily.deadline, "mark") that counts its bearer's turns, strikes on its own before the enemy phase, armour then HP, outside the damage pipeline, its amount frozen when applied (MarkRules), symmetrical on an enemy in endEnemyTurn; a mark never merges with another; a finished combat writes nothing more (strikeNextMark, startEnemyTurn, resolveNextFireWave, resolveEnemyStatuses, enemyActions all guarded by isCombatOver); self-heal (heal → self, HealStrategy, formerly HealAllyStrategy); the countdown medallion right of the hero's health bar; a wind-up alone carries its intent name as tooltip title; five tier-5 enemies in data (lesser lich, executioner, death rider, monk golem, chained demon), 34 enemies; amends ADR-104, ADR-129 and ADR-130; completes ADR-122, ADR-124, ADR-131, ADR-136 and ADR-138
---

# ADR-139 — Les Dégâts Différés : l'Élan, la Marque, et un Combat Fini qui n'Écrit Plus

### Statut

✅ Accepté — 2026-12-15 (P-05, le bestiaire ; décisions du propriétaire **B273 à B286** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.33 et §1.34,
« Tout recommandé » ; **B287**, la carrure du Démon, le 2026-12-16). **Vague 9 du
[chantier du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md), le tier 5, dans `main`
depuis le 2026-12-16, fusionnée et taguée `v0.6.9`** ; sa clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
[Fichier de lot](../../docs/chantiers/chantier_bestiaire/spec/vague_9_tier_5_lourd_spec.md) (A1 à A37, §2 ;
options écartées, §6) ;
[compte rendu](../../docs/superpowers/reports/2026-12-15-bestiaire-vague-9-compte-rendu.md) (§2.2,
§2.3). Leurs motifs ne se recopient pas ici.

**Amende [ADR-104](ADR-104-un-statut-par-source-et-ratio-de-conversion.md)** (sa règle de fusion a une
exception, la marque), **[ADR-129](ADR-129-les-mecanismes-du-tier-2.md)** (trois familles de statuts au
lieu de deux, B167) **et [ADR-130](ADR-130-le-choix-d-intention.md)** (le nom d'une intention est le
titre de son infobulle quand elle n'est qu'un élan, B286 contre B180). **Complète
[ADR-122](ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md)** (la garde couvre la phase ennemie
entière), **[ADR-124](ADR-124-le-langage-des-intentions.md)** (trois lignes neuves de `castable`),
**[ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (un élan contraint les phases qui le suivent),
**[ADR-136](ADR-136-la-difficulte-sans-budget.md)** (trois lignes de familles) **et
[ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (le soin vise aussi son lanceur). Tous huit
ne changent que de Statut.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : l'élan sert au Roi des slimes sans règle neuve ; `WindUpStrategy`, partagée avec `countdown`, s'appelle désormais `AnnounceStrategy`.

### Contexte

Le tier 5 veut des coups qui se voient venir : le Bourreau lève sa hache un tour avant de frapper
(B278), le Cavalier de la mort pose une condamnation qui tombe deux tours plus tard (B276, B277). Jusque-là,
tout effet d'ennemi se jouait au tour où il s'annonçait, et un statut à durée agissait à chaque tour
ou modifiait un calcul, jamais à une date. Deux familles de statuts (B167) vieillissaient en début ou
en fin de tour ; aucune ne convenait à une échéance.

Une marque qui frappe avant la phase ennemie ouvrait aussi un trou : le Feu ou le Poison tuant le
dernier ennemi après la mort du héros lui donnait la victoire. ADR-122 ne gardait que l'ouverture d'un
tour.

### Décision

1. **L'élan n'a pas d'effet, il a une annonce.** `wind_up` → `self`, seul dans son intention, sans
   `value` ; `WindUpStrategy` n'écrit rien. Son montant est le coup de l'intention suivante du cycle,
   **recalculé à chaque lecture** par `effectiveIntent` : une Puissance reçue entre-temps se voit, et
   rien n'est stocké qui puisse diverger du coup réel. Un ennemi gelé au tour de l'élan frappe quand
   même au suivant ; gelé au tour du coup, il le perd et relève sa hache.
2. **Un élan sans coup derrière lui est refusé au chargement** : il exige un cycle, une intention
   suivante qui s'ouvre par un `damage` sur le héros, et que toute phase ultérieure soit un cycle
   ouvrant par un tel coup — un passage de phase sous l'élan ramène le pas à 0, et l'annonce montre
   alors le premier coup de la liste neuve.
3. **La marque est un statut à échéance**, troisième famille (`StatusFamily.deadline`) : `duration`
   compte les tours **de son porteur**, et `tickStatuses` ne la touche jamais. Elle frappe une fois,
   **avant la phase ennemie** pour le héros, en fin de phase pour un ennemi marqué : le mécanisme est
   symétrique.
4. **Son montant est figé à la pose**, acte, Puissance gagnée et Faiblesse du lanceur comprises. Elle
   frappe l'Armure puis les PV, **hors du calcul partagé** : ni critique, ni Vulnérable, ni Foudre, ni
   esquive, ni riposte, ni relique. Elle survit à la mort de celui qui l'a posée. C'est une
   condamnation, pas un coup : le joueur lit le montant exact et la date.
5. **Deux marques ne fusionnent jamais**, même égales : chacune garde sa date.
6. **Les marques se jouent une à une**, un rappel de la scène par marque : `StateSyncSystem` ne montre
   que le dernier état d'une image, et deux marques d'un coup n'en montreraient qu'une.
7. **Un combat fini n'écrit plus.** Chaque pas de la phase ennemie — marque, Feu, autres statuts,
   actions, clôture — lit `isCombatOver` et ne fait rien. Un héros mort d'une marque ne gagne pas
   parce que le Feu tue ensuite le dernier ennemi ; un dernier ennemi mort retient la marque.
   *Renversé le 2026-12-20 par M51 (biomes, vague 2)* : les dégâts du joueur passent d'abord, la
   marque frappe après le Feu et le Poison des ennemis, et un dernier ennemi tué par eux la retient.
8. **Le soin de soi** (B279) : `heal` admet `self`. La stratégie lit la cible sur l'effet et prend le
   nom de `HealStrategy`. Se soigner ne fait pas d'un ennemi un soutien.
9. **À l'écran** : l'élan en sablier ambre à montant nu, titré du nom de l'intention (« Hache levée :
   570 ») ; la marque en languette parmi les statuts et en **médaillon compte à rebours** à droite de la
   barre du héros, rouge au dernier tour. Le médaillon du soutien et celui-ci partagent un peintre.
10. **Cinq ennemis en donnée**, d'une place chacun, ordinaires (B273).

### Preuves dans le code

- `lib/game/systems/mark_rules.dart` (nouveau, pur : échéance, décompte, frappe) ;
  `lib/models/status_effect.dart` (`StatusFamily.deadline`, `mergesWith`),
  `lib/models/entity_stats.dart` (`tickStatuses`).
- `lib/models/enemy_intent.dart` (`castable`, `isWindUp`, `isMark`, `announcing`),
  `lib/models/enemy_instance.dart` (`effectiveIntent`), `lib/models/data/enemy_data.dart`
  (`_checkWindUps`).
- `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`HealStrategy`, `WindUpStrategy`) ;
  `lib/game/services/damage_pipeline.dart` (`weakened`).
- `lib/game/controllers/combat/turn_phase_manager.dart` (`strikeNextMark`, `_openEnemyPhase`,
  `_strikeEnemyMarks`, les gardes) ; `lib/game/heros_draft_game.dart` (`onStrikeNextMark`).
- `lib/game/systems/ornament_layout.dart`, `lib/game/components/entities/hero_crest.dart`,
  `lib/game/components/widgets/ornament_paint.dart` (`BarMedallionPainter`).
- `assets/data/encounters.json` (familles), les cinq dossiers sous `assets/data/enemies/`.
- Tests : `test/unit/combat_controller_test.dart`, `test/unit/enemy_intent_test.dart`,
  `test/unit/enemy_effect_family_test.dart`, `test/encounter_system_test.dart`.

### Conséquences

- Les boss peuvent reprendre l'élan et la marque sans code (B278).
- Une carte qui marquerait un ennemi n'a plus que sa donnée et son effet à écrire : la frappe existe.
- L'annonce et le montant posé diffèrent sous Faiblesse : la pastille montre la Puissance, pas la
  Faiblesse, comme pour un coup.
- **Laissés ouverts** (compte rendu §2.2 et §2.3) : la bannière peut couvrir la barre quand la marque
  frappe ; un élan devant un coup perçant n'en dit que le montant ; l'éditeur ne sait pas écrire un
  élan par son seul formulaire ; `skipEnemyPhase` (debug) entre deux marques les décompte deux fois.
- Toutes les valeurs des cinq sont de départ (B215), à calibrer avec le journal. Aucun effet animé
  (B282), à la file de P-56.
