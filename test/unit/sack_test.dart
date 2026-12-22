import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/inventory_state.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// Le sac (biomes, vague 3, M57, M65) : l'or volé qui pèse dans les coups, qui
/// crève après le lancer et qui revient à la mort de son porteur. Le porteur de
/// test vole 10 or par coup de 6, chaque pièce pour un demi-dégât ; sous 50 % de
/// ses PV, il coupe son intention et lance : 6, plus 1 par pièce.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> blow(int value, {Object? perCoin, int? hits}) => {
        'type': 'damage',
        'value': value,
        'hits': ?hits,
        'perCoin': ?perCoin,
        'target': 'hero',
      };
  Map<String, dynamic> steal(int gold) =>
      {'type': 'steal_gold', 'value': gold, 'target': 'hero'};
  const burst = {'type': 'burst_sack', 'target': 'self'};
  const sack = {'type': 'sack'};
  Map<String, dynamic> intent(List<Map<String, dynamic>> effects) =>
      {'effects': effects};
  Map<String, dynamic> burn(int points, {Object? fixed}) => {
        'type': 'apply_status',
        'statusId': 'burn',
        'value': points,
        'fixed': ?fixed,
        'target': 'hero',
      };

  final larceny = intent([blow(6, perCoin: 50), steal(10)]);
  final throwSack = intent([blow(6, perCoin: 100), burst]);

  Map<String, dynamic> raider({
    Object? intents,
    Object? phases,
    Object? traits = const [sack],
  }) =>
      {
        'id': 'pillard_test',
        'name_fr': 'Pillard',
        'name_en': 'Raider',
        'maxHp': 100,
        'baseDamage': 6,
        'spritePath': 'pillard_test.png',
        'shadowPath': 'pillard_test_shadow.png',
        'intents': intents ?? [larceny],
        'phases': phases ??
            [
              {
                'below': 50,
                'cutsIntent': true,
                'opening': [throwSack],
                'intents': [
                  intent([blow(6), steal(20)]),
                  intent([blow(6), steal(20)]),
                  throwSack,
                ],
              },
            ],
        'traits': ?traits,
      };

  late EffectFamilyTable families;
  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late InventoryController inventory;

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
    inventory = container.read(inventoryProvider.notifier);
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 200, maxMana: 3),
    );
    inventory.hydrate(const InventoryState(gold: 100));
  });
  tearDown(() => container.dispose());

  /// Un ennemi de [json], à m et k.
  EnemyInstance scaled(
    Map<String, dynamic> json, {
    double m = 1,
    int k = 0,
    int loot = 0,
  }) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: families,
        coefficient: m,
        softSteps: k,
      ).copyWith(id: 'A', loot: loot);

  void fight(List<EnemyInstance> enemies) => combat.state = CombatState(
        enemies: [
          for (final enemy in enemies) combat.rollIntent(enemy, board: enemies),
        ],
        selectedEnemyId: 'A',
      );

  EnemyInstance foe([String id = 'A']) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  int gold() => container.read(inventoryProvider).gold;
  EntityStats hero() => run.currentState.heroStats;

  int announced(EnemyInstance enemy, Map<String, dynamic> effect) =>
      enemy.effectiveEffect(EnemyEffect.fromJson(effect)).effect.value;

  void enemiesPlay() {
    runEnemyPhase(combat);
    combat.endEnemyTurn();
  }

  void hurt(int pv, {String id = 'A'}) => combat.updateEnemyStats(
        id,
        foe(id).stats.copyWith(currentPv: foe(id).stats.currentPv - pv),
      );

  void status(String id, int value) =>
      run.addStatus(EffectResolver.createStatus(id, value, 3)!);

  group('🔒 M57, chaque piece pese dans le coup', () {
    test('une demie par piece, la demie vers le haut, lue en direct', () {
      final enemy = scaled(raider());
      for (final (coins, total) in [(0, 6), (1, 7), (2, 7), (5, 9), (30, 21)]) {
        expect(
          announced(enemy.copyWith(loot: coins), blow(6, perCoin: 50)),
          total,
          reason: '$coins',
        );
      }
      expect(
        announced(enemy.copyWith(loot: 30), blow(6, perCoin: 100)),
        36,
      );
    });

    test('le coup grandit avec l acte, pas la piece', () {
      final enemy = scaled(raider(), m: 2.5, k: 2);
      final base = announced(enemy, blow(6, perCoin: 50));
      expect(base, 15);
      expect(announced(enemy.copyWith(loot: 11), blow(6, perCoin: 50)), 21);
    });

    test('le bonus passe par les ratios de combat, et vaut a chaque coup', () {
      fight([
        scaled(
          raider(
            intents: [
              intent([blow(6, perCoin: 50, hits: 2)]),
              larceny,
            ],
          ),
          loot: 8,
        ),
      ]);
      status('vulnerable', 2);
      runEnemyPhase(combat);
      // (6 + 4) x 1,5, deux fois.
      expect(hero().currentPv, 200 - 30);
    });

    test('Larcin compte les pieces d avant son vol', () {
      fight([scaled(raider(), loot: 5)]);
      enemiesPlay();
      expect(hero().currentPv, 200 - 9);
      expect(foe().loot, 15);
      expect(gold(), 90);
      expect(foe().effectiveIntent!.lead.effect.value, 6 + 8);
    });

    test('l elan montre deja les pieces du coup qui le suit', () {
      final enemy = scaled(
        raider(
          intents: [
            intent([
              {'type': 'wind_up', 'target': 'self'},
            ]),
            larceny,
          ],
        ),
        loot: 10,
      );
      fight([enemy]);
      final lead = foe().effectiveIntent!.lead;
      expect(lead.isWindUp, isTrue);
      expect(lead.effect.value, 11);
      expect(lead.perCoin, 50);
    });
  });

  group('🔒 M57, M65, le sac creve apres le coup', () {
    test('le seuil franchi, il lance : 1 par piece, la moitie revient, la piece '
        'impaire au heros', () {
      fight([scaled(raider(), loot: 31)]);
      hurt(60);
      expect(foe().effectiveIntent!.lead.effect.value, 37);
      enemiesPlay();
      expect(hero().currentPv, 200 - 37);
      expect(foe().loot, 0);
      expect(gold(), 100 + 16);
    });

    test('un coup que l Armure prend tout entier le creve aussi', () {
      fight([scaled(raider(), loot: 10)]);
      hurt(60);
      run.updateHeroStats((s) => s.copyWith(armure: 50));
      runEnemyPhase(combat);
      expect(hero().currentPv, 200);
      expect(foe().loot, 0);
      expect(gold(), 105);
    });

    test('un sac vide ne fait que son coup', () {
      fight([scaled(raider())]);
      hurt(60);
      enemiesPlay();
      expect(hero().currentPv, 200 - 6);
      expect(gold(), 100);
    });

    test('le coup qui tue le heros ne leve rien', () {
      fight([scaled(raider(), loot: 10)]);
      hurt(60);
      run.updateHeroStats((s) => s.copyWith(currentPv: 1));
      expect(enemiesPlay, returnsNormally);
      expect(run.currentState.isDead, isTrue);
    });
  });

  group('🔒 M57, a la mort du porteur, tout son or revient', () {
    test('sous un coup, une seule fois, avant la recompense', () {
      final goldAtVictory = <int>[];
      container.listen(combatProvider, (previous, next) {
        if (next.isCombatEnded) goldAtVictory.add(gold());
      });
      fight([scaled(raider(), loot: 31)]);
      final card = CardInstance(
        data: const CardData(
          id: 'test',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: CardTarget.singleEnemy,
          effects: [CardEffect(type: 'damage', value: 500)],
        ),
      );
      final deck = container.read(deckProvider.notifier);
      deck.state = deck.state.copyWith(hand: [card]);
      combat.applyPlayerCardPlay(card);
      expect(combat.currentState.isVictory, isTrue);
      expect(goldAtVictory.first, 131);
      combat.cleanDeadEnemies();
      expect(gold(), 131);
    });

    test('sous le Poison, sous une marque, et invoque', () {
      for (final (id, summonerId) in [
        ('poison', null),
        ('mark', null),
        ('poison', 'B'),
      ]) {
        inventory.hydrate(const InventoryState(gold: 0));
        // Sa seconde phase, hors d'atteinte, ne lui fait pas lancer son sac.
        final carrier = scaled(
          raider(phases: [
            {
              'below': 1,
              'intents': [
                intent([blow(6)]),
              ],
            },
          ]),
          loot: 7,
        );
        fight([
          EnemyInstance(
            id: 'A',
            data: carrier.data,
            stats: carrier.stats.copyWith(currentPv: 3).addStatus(
                  EffectResolver.createStatus(id, 9, 1)!,
                ),
            loot: 7,
            summonerId: summonerId,
          ),
          scaled(raider(intents: [
            intent([blow(1), steal(1)]),
          ])).copyWith(id: 'B'),
        ]);
        runEnemyPhase(combat);
        combat.closeEnemyPhase();
        expect(
          combat.currentState.enemies.map((e) => e.id),
          ['B'],
          reason: '$id $summonerId',
        );
        // La marque tombe après le vol de B, le Poison avant.
        expect(gold() + foe('B').loot, 7, reason: '$id $summonerId');
      }
    });

    test('devore, il le rend aussi', () {
      fight([
        scaled(raider(), loot: 12),
        scaled(raider()).copyWith(id: 'B'),
      ]);
      combat.devour('B', 'A');
      expect(gold(), 112);
    });
  });

  test('🔒 B57 : l or d un voleur sans sac meurt avec lui', () {
    fight([
      scaled(
        raider(
          intents: [
            intent([blow(6), steal(5)]),
          ],
          phases: [
            {
              'below': 50,
              'intents': [
                intent([blow(6)]),
              ],
            },
          ],
          traits: null,
        ),
      ),
    ]);
    enemiesPlay();
    expect((gold(), foe().loot), (95, 5));
    hurt(100);
    combat.cleanDeadEnemies();
    expect(combat.currentState.isVictory, isTrue);
    expect(gold(), 95);
  });

  group('🔒 M59, M67, `fixed` sort l effet de l echelle', () {
    test('le complement d un coup', () {
      final enemy = scaled(raider(), m: 4, k: 3);
      expect(announced(enemy, burn(2)), 4);
      expect(announced(enemy, burn(2, fixed: true)), 2);
      final poison = {
        'type': 'apply_status',
        'statusId': 'weakness',
        'value': 1,
        'duration': 2,
        'target': 'hero',
      };
      int turns(Map<String, dynamic> json) => enemy
          .effectiveEffect(EnemyEffect.fromJson(json))
          .effect
          .duration!;
      expect(turns(poison), 5);
      expect(turns({...poison, 'fixed': true}), 2);
    });

    test('M62, une Puissance vers soi, en tete : la valeur ecrite', () {
      final roar = {
        'type': 'apply_status',
        'statusId': 'might',
        'value': 3,
        'duration': 99,
        'target': 'self',
      };
      int gained(Map<String, dynamic> effect) {
        fight([
          scaled(
            raider(intents: [intent([effect]), larceny]),
            m: 2.5,
            k: 2,
          ),
        ]);
        enemiesPlay();
        return foe()
            .stats
            .statuses
            .singleWhere((status) => status.id == 'might')
            .value;
      }

      expect(gained(roar), greaterThan(3));
      expect(gained({...roar, 'fixed': true}), 3);
    });
  });

  group('Les cles du sac et `fixed` (E1, E2)', () {
    test('se relisent, et survivent aux copies', () {
      final json = raider(
        intents: [
          larceny,
          intent([blow(6), burn(2, fixed: true)]),
        ],
      );
      final data = EnemyData.fromJson(json);
      final again = data.withTraits(data.traits);
      expect([for (final i in again.intents) i.toJson()], json['intents']);
      expect(
        [for (final i in again.phases.single.opening) i.toJson()],
        [throwSack],
      );
      expect([for (final t in again.traits) t.toJson()], [sack]);

      final enemy = scaled(json, m: 2.5);
      final thrown = enemy
          .effectiveIntentOf(EnemyIntent.fromJson(larceny))
          .lead
          .withValue(3);
      expect(thrown.perCoin, 50);
      final whip = enemy.effectiveIntentOf(data.intents.last).effects.last;
      expect(whip.withValue(3).fixed, isTrue);
      expect(whip.withScaledFields((_, value) => value).fixed, isTrue);
    });

    test('chaque refus nomme la cle', () {
      final riposte = {
        'type': 'riposte',
        'chance': 100,
        'effects': [burn(1, fixed: true)],
      };
      expect(
        () => EnemyData.fromJson(raider(traits: [sack, riposte])),
        returnsNormally,
      );
      final plain = intent([blow(6)]);
      // (cas, fichier, clé nommée, raison).
      final cases = <(String, Map<String, dynamic>, String, String)>[
        for (final bad in [0, -1, '50', null])
          (
            'perCoin $bad',
            raider(intents: [
              intent([
                {...blow(6), 'perCoin': bad},
                steal(10),
              ]),
            ]),
            'perCoin',
            'au moins 1',
          ),
        (
          'perCoin hors d un coup',
          raider(intents: [
            larceny,
            intent([
              {'type': 'armor', 'value': 3, 'perCoin': 50, 'target': 'self'},
            ]),
          ]),
          'perCoin',
          'ne se lit que sur un `damage`',
        ),
        (
          'perCoin sans sac',
          raider(phases: [
            {
              'below': 50,
              'intents': [plain],
            },
          ], traits: null),
          'perCoin',
          'exige le trait `sack`',
        ),
        (
          'perCoin d un glas sans sac',
          raider(intents: [plain], phases: [
            {
              'below': 50,
              'intents': [plain],
            },
          ], traits: [
            {
              'type': 'toll',
              'every': [6, 4],
              'effects': [blow(9, perCoin: 50)],
            },
          ]),
          'perCoin',
          'exige le trait `sack`',
        ),
        (
          'burst_sack sans sac',
          raider(intents: [
            intent([blow(6), burst]),
          ], phases: [
            {
              'below': 50,
              'intents': [plain],
            },
          ], traits: null),
          'burst_sack',
          'exige le trait `sack`',
        ),
        (
          'burst_sack a valeur',
          raider(intents: [
            larceny,
            intent([
              blow(6),
              {...burst, 'value': 1},
            ]),
          ]),
          'value',
          '`burst_sack`',
        ),
        (
          'burst_sack en tete',
          raider(intents: [
            larceny,
            intent([burst]),
          ]),
          'burst_sack',
          'est un complément',
        ),
        (
          'sack sans vol',
          raider(intents: [plain], phases: [
            {
              'below': 50,
              'intents': [throwSack],
            },
          ]),
          'sack',
          '`steal_gold`',
        ),
        for (final (key, value) in <(String, Object)>[
          ('chance', 20),
          ('effects', [blow(1)]),
          ('value', 3),
          ('every', [3, 3]),
        ])
          (
            'sack a $key',
            raider(traits: [
              {...sack, key: value},
            ]),
            key,
            'sack',
          ),
        (
          'fixed autre que true',
          raider(intents: [
            larceny,
            intent([blow(6), burn(1, fixed: false)]),
          ]),
          'fixed',
          "ne s'écrit que `true`",
        ),
        (
          'fixed en tete',
          raider(intents: [
            larceny,
            intent([
              {...blow(6), 'fixed': true},
            ]),
          ]),
          'fixed',
          'complément',
        ),
        (
          'fixed en tete, sur un autre effet vers soi',
          raider(intents: [
            larceny,
            intent([
              {
                'type': 'armor',
                'value': 3,
                'fixed': true,
                'target': 'self',
              },
            ]),
          ]),
          'fixed',
          'Puissance',
        ),
        (
          'fixed sur un glas',
          raider(traits: [
            sack,
            {
              'type': 'toll',
              'every': [6, 4],
              'effects': [
                {...blow(9), 'fixed': true},
              ],
            },
          ]),
          'fixed',
          'complément',
        ),
      ];
      for (final (label, json, key, why) in cases) {
        expect(
          () => EnemyData.fromJson(json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('`pillard_test`'), contains(key), contains(why)),
            ),
          ),
          reason: label,
        );
      }
    });

    test('la table des familles laisse `burst_sack` tel qu ecrit', () {
      expect(
        families.familyOf('burst_sack', null, 'value'),
        EffectFamily.asWritten,
      );
      expect(const SackTrait().kind, TraitKind.sack);
    });
  });
}
