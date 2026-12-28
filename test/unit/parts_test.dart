import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_journal_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';

import 'package:roguelike_card_game/game/systems/parts_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/map_node.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'enemy_phase_helper.dart';
import 'journal/journal_test_support.dart';
import 'parts_fixtures.dart';
import 'shipped_data.dart';

/// Un ennemi fait de parties (biomes, vague 4, F4, F5, F8, F9) : ses membres se
/// battent à sa place, il est vaincu quand tous sont brisés, et chaque perte
/// enrage les autres. L'hydre de test est décrite dans `parts_fixtures.dart`.
void main() {
  late ProviderContainer container;
  late CombatController combat;
  late RunController run;
  late DeckNotifier deck;
  late int victories;

  /// Chaque mort fêtée donne 2 de Puissance au héros.
  const frenzy = PassiveData(
    id: 'frenzy',
    trigger: RelicTrigger.onEnemyKilled,
    effectType: 'frenzy',
    value: 2,
    duration: 9,
  );

  /// Une course neuve dans [opened], le conteneur du test.
  void startIn(ProviderContainer opened) {
    container = opened;
    combat = container.read(combatProvider.notifier);
    run = container.read(runProvider.notifier)
      ..startNewRun(
        const HeroData(
          id: 'berserker',
          classCard: 'b.png',
          maxHp: 100000,
          maxMana: 3,
        ),
        frenzy,
      );
    deck = container.read(deckProvider.notifier);
    victories = 0;
    container.listen(combatProvider, (before, after) {
      if (after.isVictory && !(before?.isVictory ?? false)) victories++;
    });
  }

  ProviderContainer combatContainer() => ProviderContainer(
        overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
      );

  setUp(() => startIn(combatContainer()));
  tearDown(() => container.dispose());

  CombatState state() => combat.currentState;
  List<String> species() => [for (final e in state().enemies) e.data.id];
  EnemyInstance head(String id) =>
      state().enemies.singleWhere((e) => e.data.id == id);
  int kills() =>
      run.currentState.heroStats.statuses
          .where((s) => s.id == 'might')
          .fold(0, (sum, s) => sum + s.value) ~/
      2;
  int rageOn(String id) => head(id)
      .stats
      .statuses
      .where((s) => s.id == 'might')
      .fold(0, (sum, s) => sum + s.value);

  List<EnemyData> hydra({
    bool boss = true,
    List<Map<String, dynamic>>? middle,
  }) {
    final (:enemies, :faults) = resolveSummons([
      for (final json in hydraJson(boss: boss, middle: middle))
        EnemyData.fromJson(json),
    ]);
    expect(faults, isEmpty);
    return enemies;
  }

  /// Ouvre le combat de l'hydre au nœud de boss, comme l'écran.
  void open({int act = 1, List<Map<String, dynamic>>? middle}) {
    deck.initializeStarterDeck([
      for (var i = 0; i < 10; i++)
        CardInstance(
          data: const CardData(
            id: 'vide',
            cost: 9,
            type: CardType.skill,
            rarity: CardRarity.common,
            target: CardTarget.self,
            effects: [],
          ),
        ),
    ]);
    combat.startPlayerCombat();
    combat.initializeCombat(
      1,
      MapNodeType.boss,
      hydra(middle: middle),
      act: act,
      bossId: 'hydre',
    );
  }

  const lethal = 90000;
  void play(int damage, {String? on}) {
    final card = CardInstance(
      data: CardData(
        id: 'coup_test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: on == null ? CardTarget.allEnemies : CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: damage)],
      ),
    );
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, card]);
    if (on != null) combat.selectEnemy(head(on).id);
    combat.applyPlayerCardPlay(card);
  }

  void debugRun() {
    container.read(debugRunProvider.notifier)
      ..requestDebugRun()
      ..applyRequestedMode();
  }

  void setPv(String id, int pv) => combat.updateEnemyStats(
        head(id).id,
        head(id).stats.copyWith(currentPv: pv),
      );

  void endTurn() {
    runEnemyPhase(combat);
    combat.closeEnemyPhase();
    combat.endEnemyTurn();
    combat.startPlayerTurn();
  }

  group('L ouverture', () {
    test('les membres sont la des la fin de l ouverture, dans l ordre du '
        'fichier, leur intention tiree ; le corps n y est pas', () {
      open();

      expect(species(), ['gauche', 'milieu', 'droite']);
      for (final enemy in state().enemies) {
        expect(enemy.currentIntent, same(enemy.data.intents.first));
      }
      expect(state().pendingEnemies, isEmpty);
      expect(state().isCombatEnded, isFalse);
      expect(state().divided.single.enemy.data.id, 'hydre');
      expect(state().divided.single.partIds,
          [for (final enemy in state().enemies) enemy.id]);
    });

    test('a l echelle du porteur, dont ils prennent le rang de boss', () {
      open(act: 4);
      final share = EncounterSystem.alone(
        shippedEncounterRules(),
        hydra().last,
        stage: stageAt(shippedEncounterRules(), 4),
        isBoss: true,
      );

      for (final (id, pv, blow) in [
        ('gauche', 20, 3),
        ('milieu', 30, 4),
        ('droite', 40, 5),
      ]) {
        expect(head(id).stats.maxPv, (pv * share.hpCoefficient).round());
        expect(head(id).stats.currentPv, head(id).stats.maxPv);
        expect(
          head(id).effectiveIntent!.lead.effect.value,
          (blow * share.attackCoefficient).round(),
        );
        expect(head(id).isBoss, isTrue);
        expect(head(id).xpReward, 0);
        expect(head(id).goldReward, 0);
      }
    });

    test('ils agissent dans l ordre du fichier', () {
      open();
      runEnemyPhaseStart(combat);
      expect(
        [
          for (final action in combat.enemyActions())
            state().enemies.singleWhere((e) => e.id == action.enemyId).data.id,
        ],
        ['gauche', 'milieu', 'droite'],
      );
    });

    test('le journal ecrit le porteur, ses PV a un point pres par tete', () {
      container.dispose();
      final sink = MemoryJournalSink();
      startIn(
        journalContainer(sink: sink, overrides: [shippedChargeOverride()]),
      );
      container.read(runJournalProvider.notifier).openRun();
      open(act: 4);

      final event = sink.events.singleWhere((e) => e['type'] == 'encounter');
      final written =
          (event['enemies'] as List).cast<Map<String, Object?>>().single;
      expect(written['id'], 'hydre');
      expect(
        written['hp'],
        closeTo(state().enemies.fold(0, (sum, e) => sum + e.stats.maxPv), 3),
      );
    });

    test('un porteur de la reserve s ouvre en entrant, sans rang de boss', () {
      final species_ = hydra(boss: false);
      final families = shippedEncounterRules().families;
      final guard =
          CombatController.scaledEnemy(species_.first, families: families);
      combat.updateState(CombatState(
        enemies: [guard],
        pendingEnemies: [
          CombatController.scaledEnemy(species_.last, families: families),
        ],
      ));
      combat.updateEnemyStats(guard.id, guard.stats.copyWith(currentPv: 0));
      combat.cleanDeadEnemies();

      expect(species(), ['gauche', 'milieu', 'droite']);
      expect(state().pendingEnemies, isEmpty);
      expect(state().isCombatEnded, isFalse);
      for (final enemy in state().enemies) {
        expect(enemy.currentIntent, isNotNull);
        expect(enemy.isBoss, isFalse);
      }
    });
  });

  group('La fin : une seule victoire, une seule recompense', () {
    /// L'hydre vaincue une fois, avec toute la récompense de son nœud.
    void wonOnce(String cause) {
      final alone = EncounterSystem.alone(
        shippedEncounterRules(),
        hydra().last,
        stage: stageAt(shippedEncounterRules(), 1),
        isBoss: true,
      );
      expect(state().isCombatEnded, isTrue, reason: cause);
      expect(state().isVictory, isTrue, reason: cause);
      expect(victories, 1, reason: cause);
      expect([for (final e in state().defeatedEnemies) e.data.id], ['hydre'],
          reason: cause);
      expect(state().defeatedEnemies.single.xpReward, alone.xp, reason: cause);
      expect(state().defeatedEnemies.single.goldReward, alone.gold,
          reason: cause);
      expect(alone.xp, greaterThan(0));
      expect(kills(), 1, reason: cause);
      expect(state().divided, isEmpty, reason: cause);

      // Rien ne la redonne ensuite.
      combat.cleanDeadEnemies();
      endTurn();
      expect(victories, 1, reason: cause);
      expect(state().defeatedEnemies, hasLength(1), reason: cause);
      expect(kills(), 1, reason: cause);
    }

    /// Deux têtes tombées : ni victoire, ni récompense, ni passif de mort.
    void leaveOnly(String last) {
      open();
      for (final id in ['gauche', 'milieu', 'droite']) {
        if (id != last) play(lethal, on: id);
      }
      expect(species(), [last]);
      expect(state().isCombatEnded, isFalse);
      expect(state().defeatedEnemies, isEmpty);
      expect(kills(), 0);
    }

    test('par une carte, la derniere tete quelle qu elle soit', () {
      for (final last in ['gauche', 'milieu', 'droite']) {
        container.dispose();
        startIn(combatContainer());
        leaveOnly(last);
        play(lethal, on: last);
        wonOnce('une carte sur $last');
      }
    });

    test('par une carte de zone, les trois a la fois', () {
      open();
      play(lethal);
      wonOnce('une carte de zone');
    });

    test('par une carte de zone, la derniere seule', () {
      leaveOnly('gauche');
      play(lethal);
      wonOnce('une carte de zone');
    });

    test('par une signature', () {
      leaveOnly('milieu');
      const signature = SignatureInstance(
        SignatureData(
          id: 'signature_test',
          heroClass: 'berserker',
          nameEn: 'Test',
          nameFr: 'Test',
          descriptionEn: 'Test',
          descriptionFr: 'Test',
          cost: 0,
          cooldown: 2,
          type: CardType.attack,
          target: CardTarget.singleEnemy,
          effects: [CardEffect(type: 'damage', value: lethal)],
        ),
      );
      run.updateState(run.currentState.copyWith(signatures: [signature]));
      expect(
        combat.playSignature(signature, enemyId: head('milieu').id),
        isTrue,
      );
      wonOnce('une signature');
    });

    EntityStats afflicted(EnemyInstance enemy, String cause) {
      final weak = enemy.stats.copyWith(currentPv: 1);
      return switch (cause) {
        'le Feu' => ChargeRules.pose(
            weak,
            shippedChargeCatalog()['burn']!,
            9,
            ChargeRules.bearerOf(enemy),
          ),
        'le Poison' =>
          weak.addStatus(EffectResolver.createStatus('poison', 5, 3)!),
        _ => weak.addStatus(EffectResolver.createStatus('mark', 9, 1)!),
      };
    }

    for (final cause in ['le Feu', 'le Poison', 'une marque']) {
      test('par $cause, la derniere seule', () {
        leaveOnly('droite');
        final last = head('droite');
        combat.updateEnemyStats(last.id, afflicted(last, cause));
        endTurn();
        wonOnce(cause);
      });

      test('par $cause, les trois a la fois', () {
        open();
        for (final enemy in [...state().enemies]) {
          combat.updateEnemyStats(enemy.id, afflicted(enemy, cause));
        }
        endTurn();
        wonOnce(cause);
      });
    }

    test('une tete seule tient le combat ouvert, et rien ne se releve', () {
      leaveOnly('droite');
      for (var turn = 0; turn < 5; turn++) {
        endTurn();
        expect(species(), ['droite']);
      }
      expect(state().fallen, isEmpty);
      expect(state().isCombatEnded, isFalse);
    });

    test('« tout tuer » du debug la donne une fois ; « gagner » vide tout', () {
      open();
      debugRun();
      DebugActions.killAllEnemies(container.read);
      wonOnce('le debug');

      open();
      DebugActions.winCombat(container.read);
      expect(state().isVictory, isTrue);
      expect(state().divided, isEmpty);
    });
  });

  test('une tete au sac rend son or en tombant, avant le porteur', () {
    final (:enemies, :faults) = resolveSummons([
      EnemyData.fromJson(headJson('gauche', intents: [
        {
          'effects': [
            blowJson(3),
            {'type': 'steal_gold', 'value': 5, 'target': 'hero'},
          ],
        },
      ], more: {
        'traits': [
          {'type': 'sack'},
        ],
      })),
      for (final json in hydraJson().skip(1)) EnemyData.fromJson(json),
    ]);
    expect(faults, isEmpty);
    combat.initializeCombat(1, MapNodeType.boss, enemies, bossId: 'hydre');
    combat.updateEnemy(head('gauche').copyWith(loot: 30));
    final gold = container.read(inventoryProvider).gold;

    play(lethal, on: 'gauche');

    expect(container.read(inventoryProvider).gold, gold + 30);
    expect(state().defeatedEnemies, isEmpty);
  });

  test('a l elite, un porteur n est jamais le champion ; seul de son espece, '
      'l elite n en a pas', () {
    final carrier = hydra(boss: false).last;
    final rat = EnemyData.fromJson({
      ...headJson('rat'),
      'summonedOnly': false,
    });
    List<EncounterShare> elite(List<EnemyData> pool, int seed) =>
        EncounterSystem.compose(
          rules: shippedEncounterRules(),
          pool: pool,
          stage: stageAt(shippedEncounterRules(), 30),
          isElite: true,
          random: Random(seed),
        ).enemies;

    var mixed = 0;
    var alone = 0;
    for (var seed = 0; seed < 200; seed++) {
      final drawn = elite([carrier, rat], seed);
      final entered = drawn.take(
        EncounterSystem.boardEntrants(const [], [
          for (final share in drawn)
            CombatController.scaledShare(
              share,
              families: shippedEncounterRules().families,
            ),
        ]),
      );
      final species = {for (final share in entered) share.data.id};
      if (species.length == 2) mixed++;
      expect(
        [
          for (final share in drawn)
            if (share.isChampion) share.data.id,
        ],
        species.contains('rat') ? ['rat'] : isEmpty,
        reason: 'graine $seed',
      );

      // Vide quand la graine tire moins de places que l'hydre n'en prend.
      final bodies = elite([carrier], seed);
      if (bodies.isNotEmpty) alone++;
      expect(bodies.where((share) => share.isChampion), isEmpty);
    }
    expect(mixed, greaterThan(0));
    expect(alone, greaterThan(0));
  });

  test('les degats en trop sur une tete sont perdus', () {
    open();
    play(lethal, on: 'milieu');
    for (final id in ['gauche', 'droite']) {
      expect(head(id).stats.currentPv, head(id).stats.maxPv);
    }
  });

  group('🔒 M85, la rage', () {
    test('une perte la donne a chacun des autres, telle qu ecrite, sous sa '
        'propre source', () {
      open(act: 4);
      final before = head('gauche').effectiveIntent!.lead.effect.value;
      play(lethal, on: 'milieu');

      expect(rageOn('gauche'), 2);
      expect(rageOn('droite'), 2);
      final status = head('gauche').stats.statuses.single;
      expect(status.sourceId, 'rage:hydre');
      expect(status.duration, 99);
      expect(head('gauche').effectiveIntent!.lead.effect.value, before + 2);
    });

    test('une seconde perte s y ajoute', () {
      open();
      play(lethal, on: 'milieu');
      play(lethal, on: 'gauche');
      expect(rageOn('droite'), 4);
      expect(head('droite').stats.statuses, hasLength(1));
    });

    test('deux pertes d un coup s ajoutent', () {
      open();
      setPv('gauche', 1);
      setPv('milieu', 1);
      play(1);
      expect(species(), ['droite']);
      expect(rageOn('droite'), 4);
    });

    test('le Feu la donne avant que les autres frappent', () {
      open();
      final lost = head('gauche');
      combat.updateEnemyStats(
        lost.id,
        ChargeRules.pose(
          lost.stats.copyWith(currentPv: 1),
          shippedChargeCatalog()['burn']!,
          1,
          ChargeBearer.boss,
        ),
      );
      runEnemyPhaseStart(combat);
      expect(species(), ['milieu', 'droite']);
      expect([rageOn('milieu'), rageOn('droite')], [2, 2]);
    });

    test('une seule tete tuee par une marque, a la fermeture de la phase : les '
        'deux autres enragent, avancent d un seul pas, et rien n est gagne', () {
      open(middle: [
        for (final blow in [4, 6, 8]) intentJson(blowJson(blow)),
      ]);
      final marked = head('gauche');
      combat.updateEnemyStats(
        marked.id,
        marked.stats
            .copyWith(currentPv: 1)
            .addStatus(EffectResolver.createStatus('mark', 9, 1)!),
      );
      final step = head('milieu').intentStep;

      runEnemyPhase(combat);
      expect(species(), ['gauche', 'milieu', 'droite']);
      combat.closeEnemyPhase();
      expect(species(), ['milieu', 'droite']);
      expect([rageOn('milieu'), rageOn('droite')], [2, 2]);

      combat.endEnemyTurn();
      expect([rageOn('milieu'), rageOn('droite')], [2, 2]);
      expect(head('milieu').intentStep, step + 1);
      expect(head('milieu').currentIntent, same(head('milieu').data.intents[1]));
      expect(state().isCombatEnded, isFalse);
      expect(state().defeatedEnemies, isEmpty);
      expect(kills(), 0);
    });

    test('elle ne va pas a un ennemi qui n est pas du corps', () {
      open();
      debugRun();
      final other = EnemyData.fromJson({
        ...headJson('rat'),
        'summonedOnly': false,
      });
      DebugActions.spawnEnemy(container.read, other);
      play(lethal, on: 'gauche');
      expect(rageOn('rat'), 0);
      expect(rageOn('milieu'), 2);
    });

    test('le cri dit la Puissance que les autres gagnent ; au dernier, aucun',
        () {
      open();
      final opened = state().divided;
      expect(PartsRules.rages(const [], opened), isEmpty);

      setPv('gauche', 1);
      setPv('milieu', 1);
      play(1);
      final two = state().divided;
      final (:bearer, :might) = PartsRules.rages(opened, two).single;
      expect(might, 4);
      expect(PartsRules.rages(two, two), isEmpty);
      for (final (language, shout) in [
        ('fr', 'Elles enragent ! +4 Puissance'),
        ('en', 'They rage! +4 Might'),
      ]) {
        expect(
          PartsRules.shoutOf(
            bearer.enemy.data.parts!,
            might,
            lookupAppLocalizations(Locale(language)),
            language,
          ),
          shout,
        );
      }

      play(lethal, on: 'droite');
      expect(PartsRules.rages(two, state().divided), isEmpty);
    });
  });

  test('🔒 M85, une tete gele au seuil des boss', () {
    open();
    final freeze = shippedChargeCatalog()['freeze']!;
    void chill(int points) => combat.updateEnemyStats(
          head('gauche').id,
          ChargeRules.pose(
            head('gauche').stats,
            freeze,
            points,
            ChargeRules.bearerOf(head('gauche')),
          ),
        );
    chill(freeze.startThreshold(ChargeBearer.enemy));
    expect(head('gauche').skipsAction, isFalse);
    chill(freeze.startThreshold(ChargeBearer.boss) -
        freeze.startThreshold(ChargeBearer.enemy));
    expect(head('gauche').skipsAction, isTrue);
  });

  test('la tete restee seule n attend plus personne a aider', () {
    open(middle: [
      intentJson(
        {'type': 'armor', 'value': 8, 'target': 'allies'},
        skipUnless: 'has_others',
      ),
      intentJson(blowJson(4)),
    ]);
    play(lethal, on: 'gauche');
    expect(head('milieu').currentIntent, same(head('milieu').data.intents[0]));
    play(lethal, on: 'droite');
    expect(head('milieu').currentIntent, same(head('milieu').data.intents[1]));
  });

  test('la fiche d un membre montre son intention, sans le dire invoque ni en '
      'pieces', () {
    open();
    final enemy = head('gauche');
    final l10n = lookupAppLocalizations(const Locale('fr'));
    final view = EnemySheetView.of(
      enemy,
      board: state().enemies,
      charges: shippedChargeCatalog(),
      l10n: l10n,
      locale: 'fr',
      owner: state().dividedOf(enemy.id),
    );
    expect(view.pips, hasLength(1));
    expect(view.intentSentence, isNot(l10n.sheetIntentNone));
    expect(view.traits, isEmpty);
  });

  test('le debug ajoute un porteur par ses membres, ou pas du tout sans la '
      'place', () {
    debugRun();
    final carrier = hydra(boss: false).last;
    combat.updateState(CombatState());

    DebugActions.spawnEnemy(container.read, carrier);
    expect(species(), ['gauche', 'milieu', 'droite']);
    expect(state().divided, hasLength(1));

    DebugActions.spawnEnemy(container.read, carrier);
    expect(state().enemies, hasLength(6));
    expect(state().divided, hasLength(2));

    combat.updateState(
      state().copyWith(enemies: state().enemies.sublist(0, 4)),
    );
    DebugActions.spawnEnemy(container.read, carrier);
    expect(state().enemies, hasLength(4));
  });
}
