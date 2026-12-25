---
description: The intent language (P-05 bestiary, wave 3) — an enemy intent becomes an object holding a list of effects written with the card effect keys, each effect wrapped in an EnemyEffect that carries its own target seen from the caster (hero or self), a CardEffect left intact inside; what an enemy can cast is one table declared once on the model, EnemyEffect.castable (damage to hero, armor on self, apply_status might on self), read by the loader, the content editor and the tests, and a new row must bring its IntentKind and its readers, guarded by traversal tests; everything else, the old format, unknown keys, hits, mightRatio, scaleWith, statusId or duration outside apply_status, an empty intent list, is refused at load; an enemy-side interpreter, EnemyEffectResolver with its own strategy registry next to the card one, resolves effects on the pure layers the hero already shares (DamagePipeline, ChargeRules, StatGains, createStatus) while the hero's card path has no diff; the spawn scale moves to one function per effect, EnemyInstance.effectiveEffect, on damage only; IntentKind is the single source of the 6/12/20 attack thresholds, read by the pips, the panel, the sheet and the tutorial legend; the random draw of rollIntent is gone; the enemy turn order is a lazy iterable of the controller, enemyActions(), re-read after each action, with EnemyActionCue.of choosing the animation; _enemyRipostePhase becomes _playEnemyPhase; the game plays identically; completes ADR-061 and ADR-121 (Consequences)
---

# ADR-124 — Le Langage des Intentions

### Statut

✅ Accepté — 2026-11-27 (P-05, le bestiaire ; décisions du propriétaire B1, B6 pour la part qui dépend
de B1, B42 et B62 au cadrage, B31, B56, B10 et B13 tenues en réserve). **Vague 3 du
[cadrage du bestiaire](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), livrée
sur la branche `feat/v0.6.3-langage-des-intentions`, en attente du test, de la PR, de la fusion et du
tag du propriétaire.** Rien n'en est dans `main`.
[Spec](../../docs/superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md) (arbitrages A1 à
A17, deux tours), [plan](../../docs/superpowers/plans/2026-11-27-p05-langage-des-intentions.md)
(décisions D1 à D14, deux tours),
[compte rendu](../../docs/superpowers/reports/2026-11-27-bestiaire-vague-3-compte-rendu.md) (§2 : les
arbitrages et les décisions de SDD S1 à S7) ; code `10c78569`..`133b1de5` sur la base `3b97dbd7`, note
de version `31429b12`. Leurs motifs ne se recopient pas ici.

**Complète [ADR-061](ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md)** : un second
registre de stratégies, côté ennemi, à côté de celui des cartes, qui ne change pas.
**Complète [ADR-121](ADR-121-l-interface-des-ennemis-en-combat.md)** sur ses « Conséquences » : la
vague de B1 y devait fixer les pastilles de statut et les seuils 6, 12 et 20 écrits plusieurs fois —
une pastille par effet, et les seuils écrits une fois. Chacun de ces deux ADR ne change que de Statut.

**Testé et validé par le propriétaire le 2026-11-28** : 24 tests manuels sur 24 ([cahier](../../docs/superpowers/reports/2026-11-27-bestiaire-vague-3-tests-manuels.md)). La PR, la fusion et le tag attendent la seconde partie de la vague, la mise en scène, livrée sur la même branche (B99) — [ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md).

**Fusionné dans `main` le 2026-11-30 par la PR #64** (commit de fusion `6a4e8ee1`), avec la vague 3 entière, et tagué sur ce commit le même jour ; CI de `main` verte sur `1eabd370` et release verte — constaté le 2026-12-01 à la porte d'entrée de la vague 4 ([README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §4).

**Complété le 2026-12-01 par [ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (livré sur la branche `feat/v0.6.4-bestiaire-tier-1`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : ses extensions prévues construites — la table `castable` étendue (rôle et prix de chaque ligne), deux effets par intention, le contexte de résolution `EnemyStrike`, l'inventaire dans `EnemyCast`. ADR-127 est **fusionné dans `main` le 2026-12-02 par la PR #66, tagué `v0.6.4`** — constaté le 2026-12-03 à la porte d'entrée de la vague 5.

**Complété le 2026-12-04 par [ADR-129](ADR-129-les-mecanismes-du-tier-2.md) et [ADR-130](ADR-130-le-choix-d-intention.md)** (fusionnés dans `main` le 2026-12-04 par la PR #67, tagués `v0.6.5`) : la table `castable` gagne `break_armor` et `summon`, la ligne des statuts posés sur le héros admet la Faiblesse et le Vulnérable, un `damage` porte `hits` (ADR-129) ; une intention admet `weight`, `when` et un nom, `name_fr` et `name_en`, et le cycle n'est plus le seul mode (ADR-130).

**Complété le 2026-12-05 par [ADR-131](ADR-131-les-phases-d-un-ennemi.md) et [ADR-132](ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)** (livrés sur la branche `feat/v0.6.6-bestiaire-tier-3`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : un ennemi peut porter, à côté de sa liste `intents`, des listes de phase sous `phases` (ADR-131) ; un `damage` vers le héros porte `pierce` (ADR-132).

**Amendé le 2026-12-08 par [ADR-134](ADR-134-le-moteur-de-la-difficulte.md)** (vague 7 du chantier du bestiaire, fusionnée dans `main` le 2026-12-09 et taguée `v0.6.7`) : le point 6 — seuls les dégâts suivaient l'échelle d'apparition, par `M / baseDamage` — cède aux deux familles d'effets, lues par `effectiveEffect` sur m et k posés sur l'instance.

**Complété le 2026-12-12 par [ADR-138](ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)** (vague 8 du chantier du bestiaire, dans `main` depuis le 2026-12-13, fusionnée et taguée `v0.6.8`) : une troisième cible, `ally`, qui exige un sélecteur en donnée (`select`).

**Complété le 2026-12-15 par [ADR-139](ADR-139-les-degats-differes-l-elan-et-la-marque.md)** (vague 9 du chantier du bestiaire, dans `main` depuis le 2026-12-16, fusionnée et taguée `v0.6.9`) : la table `castable` gagne `wind_up` (l'élan, sans effet ni valeur), le statut `mark` posé sur le héros et `heal` vers son lanceur, tous trois en tête et seuls.

**Complété le 2026-12-17 par [ADR-140](ADR-140-les-boss.md)** (vague 10 du chantier du bestiaire, dans `main` depuis le 2026-12-17, fusionnée et taguée `v0.7.0`) : la table `castable` gagne `countdown` (le compte à rebours d'une éclosion) et `devour` → `ally` ; `armor` → `self` s'admet aussi en complément d'un coup unique ; une intention porte `needs: armor` et `skipUnless`.

**Complété le 2026-12-20 par [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (vague 2 du chantier des biomes) : la table `castable` gagne `bury`, complément d'un coup, et un `damage` peut porter `perBuried`.

**Complété le 2026-12-22 par [ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)** (vague 3 du chantier des biomes) : une intention peut porter `shelter`, un effet `fixed`, un `damage` `perCoin` ; la table `castable` gagne `burst_sack`, complément d'un coup.

**Complété le 2026-12-23 par [ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md) et [ADR-150](ADR-150-aider-tous-les-autres.md)** (vague 4 du chantier des biomes) : une intention peut porter `forbids`, `innocent` et `offers`, un `damage` `perFault` et `perContract` ; une troisième cible côté ennemi, `allies`.

**Complété le 2026-12-26 par [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md)** (vague 5 du chantier des biomes) : la table `castable` gagne `reflect`, seul dans son intention, `steal_card`, complément d'un coup, et `betray`.

### Contexte

Une intention ennemie était un couple `type` + `value` (`IntentType` : `attack`, `defend`, `buff`),
résolu par un `switch` de `TurnPhaseManager.resolveEnemyIntent` ; un type inconnu devenait en
silence une attaque, et un ennemi sans intention en tirait une au hasard (`rollIntent` : 60 %
d'attaque, 25 % de Défense, 15 % de Puissance), du contenu écrit en Dart qu'aucun ennemi livré
n'atteignait. L'ordre de la phase ennemie se décidait dans le rendu (`_enemyRipostePhase`), qui
choisissait aussi l'élan sur `intent.type`. Les seuils des paliers d'attaque étaient écrits quatre
fois. Les ennemis des vagues suivantes posent des statuts, volent, esquivent, ripostent : il leur
fallait un langage, celui des cartes (B1), sans toucher au chemin des cartes du héros, et sans que le
jeu change (B62).

### Décision

1. **Une intention est un objet, une liste d'effets.** `EnemyIntent` (`lib/models/enemy_intent.dart`)
   porte `effects`, une liste d'`EnemyEffect` ; la liste `intents` d'un ennemi reste le cycle, dans
   l'ordre (A2). Le premier effet, `lead`, nomme l'intention et dit sa phrase. Le chargement borne la
   liste à un effet (`EnemyIntent.maxEffects`, A5) ; le code des pastilles et de l'interprète est
   écrit pour une liste, et ses tests en construisent de deux.

2. **Chaque effet porte sa cible, vue de son lanceur.** `EnemyEffect` enveloppe un `CardEffect`
   intact et une `EnemyEffectTarget` — `hero` ou `self` —, exigée : aucune règle ne la devine (A3).
   `CardEffect` et `CardData`, du chemin du héros, ne changent pas.

3. **Ce qu'un ennemi sait porter est une table, déclarée une fois.** `EnemyEffect.castable` : trois
   lignes, `damage` → `hero`, `armor` → `self`, `apply_status` (`might`) → `self` — exactement les
   intentions d'avant. Elle est lue par le chargement, par l'éditeur de contenu (listes fermées du
   type, de la cible et du statut, A14) et par les tests (A4). **Une ligne neuve demande son genre
   dans `IntentKind.of` et ses lecteurs** — icône et valeur de pastille, phrase d'infobulle, phrase
   de la fiche — : depuis la revue d'ensemble (S5), deux tests de parcours lisent chaque ligne de la
   table et chaque intention de chaque ennemi livré par tous les lecteurs, et un troisième vérifie
   que chaque ligne a sa stratégie et chaque stratégie sa ligne. Sans eux, une ligne ajoutée sans
   genre aurait fait planter le HUD, suite verte.

4. **Le chargement refuse tout le reste**, faute accumulée par `GameDataLoader` et nommée par
   l'ennemi et l'indice de l'intention : `intents` absente ou vide (A10), une intention sans effet ou
   de plus d'effets que la borne, l'ancien format — `type` ou `value` à la racine, par un message qui
   le nomme (A15) —, une clé inconnue, `target` absente ou inconnue, `hits`, `mightRatio`,
   `scaleWith` (A6), **`statusId` ou `duration` hors d'`apply_status`** (ajouté après la revue
   d'ensemble, S5), et tout effet hors de la table — `draw`, `gain_mana`, `heal`, un statut sur le
   héros, une charge. `EnemyData.intents` devient une liste non nulle, `const []` pour les seuls
   registres de test.

5. **Un interprète côté ennemi, posé sur les couches pures.** `EnemyEffectResolver.resolve(EnemyCast,
   effects)` (`lib/game/services/enemy_effects/enemy_effect_resolver.dart`) résout les effets dans
   l'ordre, jusqu'au dernier, et s'arrête si le lanceur a quitté le plateau ; `EnemyCast` porte le
   lanceur (relu à chaque effet), les deux contrôleurs et le catalogue des charges. Son registre,
   `enemyEffectStrategies` (`enemy_effect_strategies.dart`), est une table constante de trois
   stratégies, à côté de l'`EffectRegistry` des cartes (A1) : `StrikeHeroStrategy`
   (`DamagePipeline.calculate`, `ChargeRules.noteHit`, `RunController.takeDamage`),
   `GainArmorStrategy` (`StatGains.apply`, `GainSource.enemyIntent`, sans règle de classe),
   `ApplyStatusStrategy` (`EffectResolver.createStatus`, source `StatusSource.enemy(id de la
   donnée)`). Elles refont à l'opération près les trois branches du `switch` qui disparaît. **Le
   chemin des cartes du héros n'a aucun diff** : une liste fermée des fichiers permis sous `lib/` et
   des plages bornées dans les quatre fichiers qui le portent aussi en font la preuve (spec §10).
   L'interprète est appelable hors de la phase ennemie : la riposte (B71) s'en servira.

6. **L'échelle d'apparition passe par effet.** `EnemyInstance.effectiveEffect` applique la formule
   d'avant, `round()` compris, aux seuls effets `damage` ; l'Armure et la Puissance gardent leur
   valeur écrite (A7). `effectiveIntent` l'applique à chaque effet. L'échelle des doses d'un statut
   posé par un ennemi n'est pas tranchée : elle est au propriétaire (B71, B64).

7. **`IntentKind`, seule source des seuils.** Le nom d'une intention ne s'écrit pas dans la donnée :
   il se lit sur ses effets, après l'échelle (A8). `IntentKind` (six genres) porte
   `attackThresholds = [6, 12, 20]`, écrits là et nulle part ailleurs ; `ofDamage` et `of` rendent le
   genre d'un effet. Les pastilles (`IntentPips`, une par effet, dans l'ordre — B6, sans « +1 », B56),
   le libellé et la phrase du panneau (`EnemyIntentsPanel.label`, extrait en fonction pure, et
   `.explanation`), la fiche (`EnemySheetView`) et la légende du tutoriel la lisent ;
   `IntentKindLabels` remplace `IntentTypeExtension`. Aucune clé ARB ne change.

8. **La Puissance d'une intention écrit sa durée**, `"duration": 99` dans le fichier de l'Orc (A9),
   au lieu d'un 99 écrit en Dart.

9. **Le tirage au hasard disparaît.** `rollIntent` pose `intents[intentStep]` puis avance le pas
   modulo la longueur ; sans intention, l'ennemi n'en a pas et ne fait rien (A10).

10. **La séquence du tour ennemi est au contrôleur.** `CombatController.enemyActions()`, délégué à
    `TurnPhaseManager`, est un itérable paresseux d'`EnemyAction` (`lib/models/enemy_action.dart`) :
    l'ordre du plateau au premier pas, chaque pas relisant l'état — rien après la fin du combat ou la
    mort du héros, rien pour un ennemi parti, rien pour un ennemi entré après le premier pas (A11).
    L'animation se lit sur les effets par une fonction pure, `EnemyActionCue.of` : `frozen` pour un
    ennemi gelé, `strike` pour un `damage`, `guard` pour de l'Armure, `empower` sinon (A12). Le rendu,
    **`_enemyRipostePhase` devenu `_playEnemyPhase`** (A16), garde son ouverture — la chaîne du Feu,
    les statuts — puis anime chaque action et la fait résoudre par `onResolveEnemyIntent` avant de
    demander la suivante ; `HerosDraftGame` reçoit le rappel `onEnemyActions`, que `GameScreen` câble.
    Les getters `currentIntent`, `effectiveIntent` et `skipsAction` d'`EnemyCard` partent ;
    `buffAnimation` lit l'indice.

11. **Les quatre ennemis migrent à valeurs identiques** : le Slime, le Gobelin et le Squelette en
    attaques, l'Orc en deux attaques et une Puissance de 2 pour 99 tours (spec §4.4). Aucun dossier ne
    s'ajoute, `pubspec.yaml` ne bouge pas.

### Preuves dans le code

- `lib/models/enemy_intent.dart` (`EnemyIntent`, `EnemyEffect`, `EnemyEffectTarget`,
  `CastableEffect`, `IntentKind`), `lib/models/enemy_action.dart`, `lib/models/enemy_instance.dart`
  (`effectiveEffect`), `lib/models/data/enemy_data.dart`,
  `lib/game/services/enemy_effects/enemy_effect_resolver.dart` et `enemy_effect_strategies.dart`,
  `lib/game/controllers/combat/turn_phase_manager.dart` (`resolveEnemyIntent`, `enemyActions`),
  `lib/game/heros_draft_game.dart` (`_playEnemyPhase`), `lib/models/data/model_extensions.dart`
  (`IntentKindLabels`), `lib/services/content_editor/entity_descriptor.dart` (l'onglet Ennemi).
- **Le filet, figé avant la bascule** : `test/unit/enemy_phase_characterization_test.dart`, mesuré sur
  le code d'avant (D1 : un combat normal, une élite, un boss, critique à 0 puis à 100, neuf variantes
  sur l'Orc), ce que le joueur lit compris, en français et en anglais ; il n'a pas bougé depuis
  `cbe414a6` (S4).
- `test/unit/enemy_intent_test.dart` (les refus, l'aller-retour, les quatre ennemis livrés, les deux
  parcours de `castable`), `enemy_effect_resolver_test.dart`, `enemy_phase_sequence_test.dart`,
  `intent_fixtures.dart`, `enemy_phase_helper.dart` (`runEnemyPhase`). **Aucun test d'écran neuf**
  ([ADR-113](ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)).
- `git grep -n -e IntentType -e _enemyRipostePhase -- lib test` ne rend rien ; sous `assets/data`, ne
  changent que les quatre `enemies/*/enemy.json` et la note de version.

### Conséquences

- ✅ Le jeu ne change pas : mêmes dégâts, même Armure, même Puissance, mêmes pastilles, mêmes phrases.
- ✅ Un mécanisme ennemi des vagues suivantes s'écrit comme une **extension prévue du format** — une
  ligne de `castable` avec son genre et ses lecteurs, une branche d'`ApplyStatusStrategy`, la borne
  portée à deux, un contexte de résolution pour le vol de vie et l'esquive, une clé de nom — et non
  comme une reprise du format (spec §7).
- ✅ Le rendu n'ordonne plus la phase : l'ordre, l'arrêt et l'animation se testent sans Flame.
- ⚠️ **Deux comportements par défaut laissés à la vague 4, sans code** (S6) : l'indice `empower`, et la
  valeur « +N », pour tout effet qui n'est pas un `damage`.
- ⚠️ **Un ennemi tué par le menu de debug pendant la phase ne s'élance plus** (S7, A11) — au test
  manuel M6.
- ⚠️ **Non atteignables en jeu** : une intention d'Armure, qu'aucun ennemi livré ne porte, et une
  intention de deux effets, refusée au chargement ; les tests les gardent.
- `CLAUDE.md` nomme désormais `lib/game/services/enemy_effects/` à côté d'`effects/`.
