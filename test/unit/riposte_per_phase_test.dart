import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations_fr.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// La riposte par phase (biomes, vague 3, M59, M67) : un porteur de test de
/// 100 PV rend 1, 2, 3 puis 4 Feu au coup qui le touche, ses seuils à 75, 50 et
/// 25 %, la dose lue dans sa phase d'avant le coup.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> intent() => {
        'effects': [
          {'type': 'damage', 'value': 1, 'target': 'hero'},
        ],
      };
  Map<String, dynamic> riposte({
    Object? perPhase = const [1, 2, 3, 4],
    int value = 1,
    bool fixed = true,
  }) =>
      {
        'type': 'riposte',
        'chance': 100,
        'effects': [
          {
            'type': 'apply_status',
            'statusId': 'burn',
            'value': value,
            if (fixed) 'fixed': true,
            'target': 'hero',
          },
        ],
        'perPhase': ?perPhase,
      };
  Map<String, dynamic> keeper(List<Map<String, dynamic>> traits) => {
        'id': 'gardien_test',
        'name_fr': 'Gardien',
        'name_en': 'Keeper',
        'maxHp': 100,
        'baseDamage': 1,
        'spritePath': 'gardien_test.png',
        'shadowPath': 'gardien_test_shadow.png',
        'intents': [intent()],
        'phases': [
          for (final below in [75, 50, 25])
            <String, dynamic>{
              'below': below,
              'intents': [intent()],
            },
        ],
        'traits': traits,
      };

  late EffectFamilyTable families;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUpAll(() async {
    final registry = await loadGameDataRegistry(rootBundle);
    families = registry.encounterRules!.families;
  });
  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 500, maxMana: 3),
    );
  });
  tearDown(() => container.dispose());

  EnemyInstance scaled(
    Map<String, dynamic> json, {
    double m = 1,
    int k = 0,
  }) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: families,
        coefficient: m,
        softSteps: k,
      ).copyWith(id: 'A');

  void fight(EnemyInstance enemy) => combat.state = CombatState(
        enemies: [combat.rollIntent(enemy)],
        selectedEnemyId: 'A',
      );

  EnemyInstance foe() =>
      combat.currentState.enemies.singleWhere((e) => e.id == 'A');
  int fire() => ChargeRules.points(run.currentState.heroStats, 'burn');
  int ripostes() => foe()
      .stats
      .traitLog
      .where((kind) => kind == TraitKind.riposte)
      .length;

  /// Un coup de [value], [hits] fois ; rend le Feu que le héros y gagne.
  int strike(int value, {int hits = 1}) {
    final before = fire();
    final card = CardInstance(
      data: CardData(
        id: 'test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: CardTarget.singleEnemy,
        effects: [CardEffect(type: 'damage', value: value, hits: hits)],
      ),
    );
    deck.state = deck.state.copyWith(hand: [card]);
    combat.applyPlayerCardPlay(card);
    return fire() - before;
  }

  test("🔒 M59, M67 : la dose est celle de la phase d'avant le coup", () {
    fight(scaled(keeper([riposte()])));
    expect(strike(10), 1);
    // Le coup qui franchit le seuil rend encore l'ancienne dose.
    expect(strike(20), 1);
    expect(foe().phaseIndex, 1);
    expect(strike(1), 2);
    // Deux seuils d'un coup.
    expect(strike(50), 2);
    expect(foe().phaseIndex, 3);
    expect(strike(1), 4);
  });

  test("🔒 M67 : chaque coup d'un coup multiple, a la dose du moment", () {
    fight(scaled(keeper([riposte()])));
    // 100 → 74 (1), → 48 (2), → 22 (3).
    expect(strike(26, hits: 3), 1 + 2 + 3);
    expect(ripostes(), 3);
  });

  test("🔒 M59 : un coup que l'Armure prend tout entier riposte ; celui qui le "
      'tue, non', () {
    final enemy = scaled(keeper([riposte()]));
    fight(enemy.copyWith(stats: enemy.stats.copyWith(armure: 50)));
    expect(strike(10), 1);
    expect(foe().stats.currentPv, 100);
    expect(strike(500), 0);
  });

  test("🔒 M59 : ni le Feu, ni le Poison, ni un coup esquive ne la leve", () {
    fight(
      scaled(keeper([riposte()])),
    );
    combat.updateEnemyStats(
      'A',
      ChargeRules.pose(
        foe().stats.addStatus(EffectResolver.createStatus('poison', 5, 3)!),
        shippedChargeCatalog()['burn']!,
        3,
        ChargeBearer.enemy,
      ),
    );
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    expect(foe().stats.currentPv, lessThan(95));
    expect(fire(), 0);
    expect(ripostes(), 0);

    fight(
      scaled(
        keeper([
          {'type': 'dodge', 'chance': 100},
          riposte(),
        ]),
      ),
    );
    expect(strike(10), 0);
    expect(ripostes(), 0);
  });

  test("la dose suit l'echelle, sauf `fixed`", () {
    int doseAt(bool fixed) {
      container.read(runProvider.notifier).updateHeroStats(
            (s) => s.copyWith(statuses: const [], charges: const {}),
          );
      fight(scaled(keeper([riposte(fixed: fixed)]), m: 4, k: 3));
      combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: foe().stats.maxPv * 6 ~/ 10),
      );
      expect(foe().phaseIndex, 1);
      return strike(1);
    }

    expect(doseAt(true), 2);
    // Le Feu est amorti : 2 x racine de 4.
    expect(doseAt(false), 4);
  });

  test('la fiche dit la dose de la phase qui vient, quand elle change', () {
    List<String> lines(Object? perPhase) {
      final json = keeper([riposte(perPhase: perPhase)]);
      for (final phase in json['phases'] as List) {
        (phase as Map<String, dynamic>).addAll({
          'icon': '🔥',
          'name_fr': 'le cran',
          'name_en': 'the notch',
          'state_fr': 'Cran',
          'state_en': 'Notch',
          'shout_fr': 'Oh !',
          'shout_en': 'Oh!',
        });
      }
      final enemy = combat.rollIntent(scaled(json));
      return EnemySheetView.of(
        enemy,
        board: [enemy],
        charges: shippedChargeCatalog(),
        l10n: AppLocalizationsFr(),
        locale: 'fr',
      ).phaseLines;
    }

    expect(lines([1, 2, 3, 4]).single, endsWith('Sa riposte posera 2 Feu.'));
    expect(lines([1, 1, 3, 4]).single, isNot(contains('riposte')));
    expect(lines(null).single, isNot(contains('riposte')));
  });

  group('la cle `perPhase` (E1, E2)', () {
    test('se relit, et survit aux copies', () {
      final data = EnemyData.fromJson(keeper([riposte()]));
      final trait = data.withTraits(data.traits).traits.single as RiposteTrait;
      expect(trait.toJson(), riposte());
      expect(trait.withChance(50).perPhase, [1, 2, 3, 4]);
      expect(trait.withChance(50).effectsAt(2).single.effect.value, 3);

      final plain = EnemyTrait.fromJson(riposte(perPhase: null));
      expect(plain.toJson(), riposte(perPhase: null));
      expect((plain as RiposteTrait).effectsAt(3).single.effect.value, 1);
    });

    test('chaque refus la nomme', () {
      // (cas, traits, raison).
      final cases = <(String, List<Map<String, dynamic>>, String)>[
        for (final bad in [
          <int>[],
          [1, 0, 2, 3],
          [1, '2', 3, 4],
          2,
        ])
          ('$bad', [riposte(perPhase: bad)], 'au moins 1'),
        (
          'trop courte',
          [
            riposte(perPhase: [1, 2, 3]),
          ],
          '3 valeurs pour 4 phases',
        ),
        (
          'trop longue',
          [
            riposte(perPhase: [1, 2, 3, 4, 5]),
          ],
          '5 valeurs pour 4 phases',
        ),
        ('la premiere n est pas la value', [riposte(value: 2)], '`value`'),
        (
          'hors d une riposte',
          [
            {
              'type': 'dodge',
              'chance': 10,
              'perPhase': [1, 2, 3, 4],
            },
          ],
          'riposte',
        ),
      ];
      for (final (label, traits, why) in cases) {
        expect(
          () => EnemyData.fromJson(keeper(traits)),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('`gardien_test`'),
                contains('perPhase'),
                contains(why),
              ),
            ),
          ),
          reason: label,
        );
      }
    });
  });
}
