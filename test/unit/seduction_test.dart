import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/seduction_rules.dart';
import 'package:roguelike_card_game/game/systems/theft_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/gesture_table.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/data/signature_evolution_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/grave_pit.dart';
import 'package:roguelike_card_game/models/seduced_play.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'shipped_data.dart';

/// Un dé écrit d'avance, qui compte ses jets et lève sans jet écrit.
class _Die implements Random {
  final List<int> rolls = [];
  int thrown = 0;

  @override
  int nextInt(int max) {
    thrown++;
    return rolls.removeAt(0);
  }

  @override
  double nextDouble() => throw UnimplementedError();

  @override
  bool nextBool() => throw UnimplementedError();
}

/// La Séduction (biomes, vague 5, V14 à V17) : une porteuse de test qui pose
/// une charge par phase, 10 % chacune ; séduite, une carte est refusée sous 50
/// au second jet, sinon retournée à 75 %.
void main() {
  const seduction = {
    'type': 'seduction',
    'perPhase': [1, 1, 1],
    'chance': 10,
    'refusal': 50,
    'selfShare': 75,
  };
  const blowIntent = {
    'effects': [
      {'type': 'damage', 'value': 2, 'target': 'hero'},
    ],
  };
  Map<String, dynamic> bearer({List<Object?> traits = const [seduction]}) => {
        'id': 'seductrice_test',
        'maxHp': 1000,
        'baseDamage': 2,
        'spritePath': 'seductrice_test.png',
        'shadowPath': 'seductrice_test_shadow.png',
        'traits': traits,
        'intents': [blowIntent],
        'phases': [
          for (final below in const [67, 34])
            {
              'below': below,
              'intents': [blowIntent],
            },
        ],
      };

  // Les jets d'une première charge : 9 passe, 10 manque ; 49 refuse, 50
  // retourne.
  const refused = [9, 49];
  const turned = [9, 50];
  const missed = [10];

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;
  late _Die die;

  setUp(() {
    die = _Die();
    container = ProviderContainer(
      overrides: [
        shippedChargeOverride(),
        shippedEncounterRulesOverride(),
        intentRandomProvider.overrideWithValue(die),
      ],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
  });
  tearDown(() => container.dispose());

  CardInstance card(
    List<CardEffect> effects, {
    int cost = 1,
    int hpCost = 0,
    int armorCost = 0,
    CardType type = CardType.attack,
    CardTarget target = CardTarget.singleEnemy,
    bool isExhaust = false,
    List<CardDelta> deltas = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'carte_test',
          cost: cost,
          hpCost: hpCost,
          armorCost: armorCost,
          type: type,
          rarity: CardRarity.common,
          target: target,
          isExhaust: isExhaust,
          effects: effects,
        ),
        extraDeltas: [for (final delta in deltas) (delta, 1)],
      );
  CardEffect damage(int value, {int hits = 1, double mightRatio = 0}) =>
      CardEffect(
        type: 'damage',
        value: value,
        hits: hits,
        mightRatio: mightRatio,
      );

  /// Une signature qui blesse de 20, portant [deltas] par une évolution prise.
  SignatureInstance signature({
    List<CardDelta> deltas = const [],
    List<CardEffect>? effects,
  }) =>
      SignatureInstance(
        SignatureData(
          id: 'sort_test',
          heroClass: 'h',
          nameEn: 'Test',
          nameFr: 'Test',
          cost: 2,
          cooldown: 3,
          type: CardType.attack,
          target: CardTarget.singleEnemy,
          effects: effects ?? [damage(20)],
          evolutions: [
            SignatureEvolutionData(
              id: 'evo',
              tier: EvolutionTier.minor,
              deltas: deltas,
              icon: '',
              color: '',
            ),
          ],
        ),
        evolutions: const ['evo:1'],
      );

  EnemyInstance built(Map<String, dynamic> json, String id) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: shippedEncounterRules().families,
      ).copyWith(id: id);
  EnemyInstance foe([String id = 'A']) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  EntityStats hero() => run.currentState.heroStats;
  SeducedPlay? outcome() => combat.currentState.seducedPlay;

  /// Deux ennemis : la porteuse A, et B, un miroir.
  void fight({
    List<Object?> traits = const [seduction],
    PassiveData? passive,
    int heroHp = 500,
  }) {
    run.startNewRun(
      HeroData(id: 'h', classCard: '', maxHp: heroHp, maxMana: 9),
      passive,
      [signature().data],
    );
    final mirror = {
      'id': 'miroir_test',
      'maxHp': 1000,
      'baseDamage': 2,
      'spritePath': 'miroir_test.png',
      'shadowPath': 'miroir_test_shadow.png',
      'traits': [
        {
          'type': 'mirror',
          'memory': [3],
          'gestures': {'damage': 1, 'armor': 1, 'might': 1},
        },
      ],
      'intents': [
        {
          'effects': [
            {'type': 'reflect', 'target': 'hero'},
          ],
        },
      ],
    };
    combat.state = CombatState(
      enemies: [
        combat.rollIntent(built(bearer(traits: traits), 'A')),
        built(mirror, 'B'),
      ],
    );
  }

  void play(CardInstance played, List<int> rolls) {
    die.rolls
      ..clear()
      ..addAll(rolls);
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, played]);
    combat.selectEnemy('A');
    combat.applyPlayerCardPlay(played);
    expect(die.rolls, isEmpty, reason: 'tous les jets écrits sont tirés');
  }

  bool cast(SignatureInstance played, List<int> rolls) {
    die.rolls
      ..clear()
      ..addAll(rolls);
    final done = combat.playSignature(played, enemyId: 'A');
    expect(die.rolls, isEmpty, reason: 'tous les jets écrits sont tirés');
    return done;
  }

  void fallTo(int pv) => combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: pv),
      );
  bool isIn(List<CardInstance> pile, CardInstance wanted) =>
      pile.any((c) => c.uniqueId == wanted.uniqueId);

  /// Ce que porte chaque ennemi : rien d'une carte séduite ne le change.
  List<Object> wounds() => [
        for (final enemy in combat.currentState.enemies)
          (
            enemy.stats.currentPv,
            enemy.stats.armure,
            enemy.stats.statuses.length,
            enemy.stats.charges.length,
          ),
      ];

  group('🔒 V14 : la chance', () {
    int chance() => SeductionRules.chanceOf(combat.currentState.enemies);

    test('une charge, puis trois quand deux paliers tombent d un coup', () {
      fight();
      expect(chance(), 10);
      fallTo(600);
      expect(chance(), 20);
      fight();
      fallTo(300);
      expect(chance(), 30);
    });

    test('jamais plus de 100, d un porteur comme de plusieurs', () {
      const heavy = SeductionTrait(
        [1, 1, 1],
        chance: 40,
        refusal: 50,
        selfShare: 75,
      );
      expect([for (final phase in [0, 1, 2]) heavy.chanceAt(phase)],
          [40, 80, 100]);
      final bearers = [
        for (final id in const ['A', 'B'])
          built(bearer(traits: [{...seduction, 'chance': 60}]), id),
      ];
      expect(SeductionRules.chanceOf(bearers), 100);
    });

    test('plus rien a sa mort, ni sans porteur', () {
      fight();
      fallTo(300);
      fallTo(0);
      expect(chance(), 0);
      combat.cleanDeadEnemies();
      expect(chance(), 0);
      play(card([damage(5)]), const []);
      expect(die.thrown, 0);
      expect(outcome(), isNull);
    });

    test('la chance d une carte est nulle si elle ne blesse pas', () {
      fight();
      int of(CardInstance played) =>
          SeductionRules.chanceFor(played, combat.currentState.enemies);
      expect(of(card([damage(5)])), 10);
      expect(of(signature().asCard), 10);
      expect(of(card(const [CardEffect(type: 'armor', value: 5)])), 0);
      expect(
        of(
          card(
            const [CardEffect(type: 'armor', value: 5)],
            deltas: const [AddEffectDelta(effect: 'damage', valuePerLevel: 1)],
          ),
        ),
        10,
      );
    });
  });

  group('🔒 V15 : le tirage', () {
    test('une carte sans degats n est jamais tiree', () {
      fight();
      play(
        card(
          const [CardEffect(type: 'armor', value: 5)],
          type: CardType.skill,
        ),
        const [],
      );
      expect(die.thrown, 0);
      expect(hero().armure, 5);
    });

    test('manque, la carte joue, et son resultat d avant s oublie', () {
      fight();
      play(card([damage(5)]), refused);
      expect(outcome(), isNotNull);
      play(card([damage(5)]), missed);
      expect(outcome(), isNull);
      expect(foe().stats.currentPv, 995);
    });

    test('la chance est celle d avant la carte', () {
      fight();
      fallTo(671);
      // La carte fait passer un palier : le jet à 10 manque encore.
      play(card([damage(5)]), missed);
      expect(foe().phaseIndex, 1);
      expect(foe().stats.currentPv, 666);
    });

    test('un seul tirage par carte, echo compris', () {
      fight();
      play(
        card(
          [damage(5, hits: 3)],
          target: CardTarget.allEnemies,
          deltas: const [EchoChanceDelta(valuePercentPerLevel: 100)],
        ),
        missed,
      );
      expect(die.thrown, 1);
      expect(foe().stats.currentPv, 970);
    });
  });

  group('🔒 V16 : refusee', () {
    test('tous les couts restent, rien ne joue, la carte est a la defausse',
        () {
      fight();
      run.updateHeroStats((s) => s.copyWith(armure: 7));
      final before = hero();
      final wounded = wounds();
      final played = card(
        [damage(20), const CardEffect(type: 'armor', value: 5)],
        cost: 2,
        hpCost: 3,
        armorCost: 4,
        isExhaust: true,
      );
      play(played, refused);
      expect(outcome()!.isRefused, isTrue);
      expect(outcome()!.damage, isNull);
      expect(outcome()!.card, same(played));
      expect(hero(), same(before));
      expect(wounds(), wounded);
      expect(isIn(deck.state.hand, played), isFalse);
      expect(isIn(deck.state.discardPile, played), isTrue);
      expect(deck.state.exhaustPile, isEmpty);
    });

    test('rien ne l a entendue : ni passif, ni relique, ni compte, ni miroir',
        () {
      for (final id in ['bloodthirst', 'mage_mark']) {
        fight(passive: shippedPassive(id));
        container
            .read(inventoryProvider.notifier)
            .addRelic(shippedRelic('kunai'));
        play(card([damage(20)]), refused);
        cast(signature(), refused);
        expect(hero().statuses, isEmpty);
        expect(combat.currentState.cardsPlayedThisTurn, 0);
        expect(foe('B').watched, isEmpty);
      }
    });

    test('elle se vole', () {
      fight();
      final played = card([damage(20)]);
      play(played, refused);
      expect(
        TheftRules.targetOf(foe(), combat.currentState, deck.state)?.uniqueId,
        played.uniqueId,
      );
    });

    test('une carte marquee qu elle sort de la main est sauvee', () {
      fight();
      final played = card([damage(20)]);
      // La marque ne tient que sous l'enterrement annoncé d'un porteur.
      final digger = built({
        ...bearer(traits: const []),
        'intents': [
          {
            'effects': [
              {'type': 'damage', 'value': 2, 'target': 'hero'},
              {'type': 'bury', 'value': 1, 'max': 2, 'target': 'hero'},
            ],
          },
        ],
      }..remove('phases'), 'C');
      combat.state = combat.currentState.copyWith(
        enemies: [...combat.currentState.enemies, combat.rollIntent(digger)],
        pit: GravePit(markedCardId: played.uniqueId),
      );
      expect(combat.currentState.pit.markedCardId, played.uniqueId);
      play(played, refused);
      expect(combat.currentState.pit.markedCardId, isNull);
    });

    test('une signature refusee part en recharge, son cout garde', () {
      fight();
      final before = hero();
      final wounded = wounds();
      expect(cast(signature(), refused), isTrue);
      expect(outcome()!.isRefused, isTrue);
      expect(outcome()!.card.data.id, 'sort_test');
      expect(hero(), same(before));
      expect(wounds(), wounded);
      expect(combat.currentState.signatureTurnsLeft('sort_test'), 3);
      expect(combat.currentState.stealableIds, isEmpty);
    });
  });

  group('🔒 V17 : retournee', () {
    int lost(void Function() played) {
      final before = hero().currentPv;
      played();
      return before - hero().currentPv;
    }

    test('75 % des degats affiches, la demie vers le haut, au moins 1', () {
      for (final (value, taken) in [(20, 15), (10, 8), (1, 1), (0, 1)]) {
        fight();
        expect(lost(() => play(card([damage(value)]), turned)), taken);
        expect(outcome()!.damage, taken);
        expect(outcome()!.isRefused, isFalse);
      }
    });

    test('tous les coups, une fois meme sur un groupe, Puissance comprise', () {
      fight();
      run.updateHeroStats((s) => s.copyWith(might: 4));
      final played = card(
        [damage(6, hits: 3, mightRatio: 1)],
        target: CardTarget.allEnemies,
        // L'effet d'une rune compte aussi.
        deltas: const [AddEffectDelta(effect: 'damage', valuePerLevel: 10)],
      );
      // 3 coups de 6 + 4, et 10 : 40.
      expect(lost(() => play(played, turned)), 30);
    });

    test('la croissance compte, lue avant de payer', () {
      fight();
      run.updateHeroStats((s) => s.copyWith(armure: 10));
      final played = card(
        const [
          CardEffect(
            type: 'damage',
            value: 10,
            scaleWith: ScaleWith(source: ScaleSource.armor, ratio: 1),
          ),
        ],
        armorCost: 10,
      );
      expect(lost(() => play(played, turned)), 15);
    });

    test('le cout est paye, la carte part comme une carte jouee', () {
      fight();
      final spent = card([damage(20)], cost: 2, isExhaust: true);
      play(spent, turned);
      expect(hero().currentMana, 7);
      expect(isIn(deck.state.exhaustPile, spent), isTrue);
      final kept = card([damage(20)]);
      play(kept, turned);
      expect(isIn(deck.state.discardPile, kept), isTrue);
      expect(cast(signature(), turned), isTrue);
      expect(hero().currentMana, 4);
      expect(combat.currentState.signatureTurnsLeft('sort_test'), 3);
    });

    test('l Armure absorbe, et Ferveur repond', () {
      fight(passive: shippedPassive('fervor'));
      run.updateHeroStats((s) => s.copyWith(armure: 10));
      expect(lost(() => play(card([damage(20)]), turned)), 5);
      expect(hero().armure, 0);
      expect(hero().statuses.single.id, 'might');
    });

    test('ni critique, ni Vulnerable, ni aucun autre effet', () {
      fight();
      run.updateHeroStats((s) => s.copyWith(critChance: 100));
      final played = card(
        [
          damage(20),
          const CardEffect(type: 'armor', value: 50),
          const CardEffect(
            type: 'apply_status',
            statusId: 'vulnerable',
            value: 50,
            duration: 3,
          ),
        ],
      );
      expect(lost(() => play(played, turned)), 15);
      expect(hero().armure, 0);
      expect(hero().statuses, isEmpty);
      expect(hero().charges, isEmpty);
    });

    test('c est une carte jouee, ou une signature : compte, relique et miroir',
        () {
      for (final act in <void Function()>[
        () => play(card([damage(20)]), turned),
        () => cast(signature(), turned),
      ]) {
        fight(passive: shippedPassive('bloodthirst'));
        container
            .read(inventoryProvider.notifier)
            .addRelic(shippedRelic('kunai'));
        act();
        expect(combat.currentState.cardsPlayedThisTurn, 1);
        expect(foe('B').watched, [CardGesture.damage]);
        expect(hero().statuses.map((s) => s.id), contains('kunai_charge'));
        expect(hero().statuses.map((s) => s.id), contains('lifesteal'));
      }
    });

    test('le heros peut en mourir, une fois, et rien ne repond ensuite', () {
      final played = card([damage(20)]);
      for (final act in <void Function()>[
        () => play(played, turned),
        () => cast(signature(), turned),
      ]) {
        fight(heroHp: 10, passive: shippedPassive('bloodthirst'));
        var ends = 0;
        final watch =
            container.listen(runProvider.select((r) => r.isDead), (_, dead) {
          if (dead) ends++;
        });
        act();
        watch.close();
        expect(run.currentState.isDead, isTrue);
        expect(ends, 1);
        expect(hero().statuses, isEmpty);
        expect(combat.currentState.isCombatEnded, isFalse);
        play(card([damage(20)]), const []);
        expect(combat.currentState.cardsPlayedThisTurn, 0);
      }
      expect(isIn(deck.state.discardPile, played), isTrue);
    });

    test('un heros Vulnerable et charge de Foudre ne se frappe pas plus fort',
        () {
      fight();
      run.updateHeroStats(
        (s) => ChargeRules.pose(
          s.addStatus(EffectResolver.createStatus('vulnerable', 50, 2)!),
          shippedChargeCatalog()['shock']!,
          3,
          ChargeBearer.hero,
        ),
      );
      final charged = hero().charges;
      expect(charged, isNotEmpty);
      expect(lost(() => play(card([damage(20)]), turned)), 15);
      expect(hero().charges, charged);
    });
  });

  group('🔒 Risque 2 : une carte seduite ne touche personne', () {
    // Chaque piège, en carte et en signature, refusée et retournée.
    for (final (name, deltas, passive) in <(String, List<CardDelta>, String?)>[
      ('l echo', const [EchoChanceDelta(valuePercentPerLevel: 100)], null),
      (
        'l eclaboussure',
        const [SplashPercentDelta(valuePercentPerLevel: 100)],
        null,
      ),
      (
        'le vol de vie',
        const [LifestealPercentDelta(valuePercentPerLevel: 100)],
        null,
      ),
      ('un passif qui marque', const [], 'mage_mark'),
      (
        'une rune qui pose une charge',
        const [
          AddEffectDelta(
            effect: 'apply_status',
            statusId: 'burn',
            valuePerLevel: 3,
          ),
        ],
        null,
      ),
    ]) {
      test(name, () {
        for (final rolls in [refused, turned]) {
          final taken = identical(rolls, refused) ? 0 : 15;
          for (final act in <void Function()>[
            () => play(card([damage(20)], deltas: deltas), rolls),
            () => cast(signature(deltas: deltas), rolls),
          ]) {
            fight(
              passive: passive == null ? null : shippedPassive(passive),
            );
            final before = hero().currentPv;
            final wounded = wounds();
            act();
            expect(wounds(), wounded);
            expect(before - hero().currentPv, taken);
          }
        }
      });
    }

    test('le passif qui marque attend la carte suivante', () {
      fight(passive: shippedPassive('mage_mark'));
      play(card([damage(20)]), turned);
      expect(foe().stats.statuses, isEmpty);
      play(card([damage(1)]), missed);
      expect(foe().stats.statuses.single.id, 'vulnerable');
    });

    test('un vol de vie deja arme n en rend rien', () {
      fight();
      run.applyLifestealBuff(value: 50, duration: 2);
      run.updateHeroStats((s) => s.copyWith(currentPv: 100));
      play(card([damage(20)]), turned);
      expect(hero().currentPv, 85);
      cast(signature(), turned);
      expect(hero().currentPv, 70);
    });

    test('Transfusion ne rembourse rien', () {
      fight();
      play(
        card(
          [damage(20)],
          hpCost: 10,
          deltas: const [RefundHpCostDelta(valuePercentPerLevel: 50)],
        ),
        turned,
      );
      expect(hero().currentPv, 500 - 10 - 15);
    });
  });

  group('la donnee', () {
    test('le trait se relit, et survit aux copies', () {
      final data = EnemyData.fromJson(bearer());
      expect(
        data.withTraits(data.traits).traits.whereType<SeductionTrait>().single
            .toJson(),
        seduction,
      );
    });

    test('chaque refus dit pourquoi', () {
      void refuses(Map<String, dynamic> trait, String why) => expect(
            () => EnemyData.fromJson(bearer(traits: [trait])),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                allOf(contains('`seductrice_test`'), contains(why)),
              ),
            ),
            reason: '$trait',
          );
      for (final key in const ['chance', 'refusal', 'selfShare']) {
        for (final bad in [null, 0, 101, '10']) {
          refuses({...seduction, key: bad}, '`$key`');
        }
      }
      for (final bad in [
        null,
        const <int>[],
        const [1, 0, 1],
        const [1, 1],
      ]) {
        refuses({...seduction, 'perPhase': bad}, '`perPhase`');
      }
      refuses({...seduction, 'memory': const [1]}, '`memory`');
      refuses(
        const {'type': 'dodge', 'chance': 10, 'refusal': 50},
        '`refusal`',
      );
      refuses(
        const {'type': 'dodge', 'chance': 10, 'perPhase': [1, 1, 1]},
        '`perPhase`',
      );
    });

    test('la fiche la lit sans lever', () {
      fight();
      for (final locale in const ['fr', 'en']) {
        expect(
          () => EnemySheetView.of(
            foe(),
            board: [foe()],
            charges: shippedChargeCatalog(),
            l10n: lookupAppLocalizations(Locale(locale)),
            locale: locale,
          ),
          returnsNormally,
        );
      }
    });
  });
}
