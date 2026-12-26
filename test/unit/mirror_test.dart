import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/card_delta.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/gesture_table.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// Les gestes et le miroir (biomes, vague 5, V5 à V8) : un porteur de test de
/// 48 PV qui retient deux cartes, puis trois sous 67 % de ses PV, aux parts 75,
/// 100 et 125 %, à l'échelle d'un boss de l'acte 5 (m = 4). Un coup y vaut 6,
/// 8, 10 ; l'Armure 12, 16, 20 ; la Puissance 2, 2, 3.
void main() {
  const reflect = {
    'effects': [
      {'type': 'reflect', 'target': 'hero'},
    ],
  };
  const gestures = {'damage': 4, 'armor': 2, 'might': 1};
  Map<String, dynamic> mirror({Object? memory = const [2, 3, 3]}) =>
      {'type': 'mirror', 'memory': memory, 'gestures': gestures};
  Map<String, dynamic> bearer({
    List<Object?>? traits,
    Object? intent = reflect,
  }) =>
      {
        'id': 'miroir_test',
        'maxHp': 48,
        'baseDamage': 4,
        'spritePath': 'miroir_test.png',
        'shadowPath': 'miroir_test_shadow.png',
        'share': 75,
        'traits': traits ?? [mirror()],
        'intents': [intent],
        'phases': [
          {
            'below': 67,
            'share': 100,
            'intents': [reflect],
          },
          {
            'below': 34,
            'share': 125,
            'intents': [reflect],
          },
        ],
      };

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;
  late DeckNotifier deck;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    deck = container.read(deckProvider.notifier);
  });
  tearDown(() => container.dispose());

  CardInstance card(
    List<CardEffect> effects, {
    CardType type = CardType.skill,
    List<(CardDelta, int)> deltas = const [],
  }) =>
      CardInstance(
        data: CardData(
          id: 'carte_test',
          cost: 0,
          type: type,
          rarity: CardRarity.common,
          target: CardTarget.singleEnemy,
          effects: effects,
        ),
        extraDeltas: deltas,
      );
  CardInstance blow({List<(CardDelta, int)> deltas = const []}) => card(
        const [CardEffect(type: 'damage', value: 1)],
        type: CardType.attack,
        deltas: deltas,
      );
  CardInstance guard() => card(const [CardEffect(type: 'armor', value: 1)]);
  CardInstance draw() => card(const [CardEffect(type: 'draw', value: 1)]);

  EnemyInstance scaled(Map<String, dynamic> json, {double m = 4}) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: shippedEncounterRules().families,
        coefficient: m,
        hpExponent: 1.5,
        attackExponent: 0.5,
      ).copyWith(id: 'A');
  EnemyInstance foe() => combat.currentState.enemies.single;
  EntityStats hero() => run.currentState.heroStats;

  void fight({List<SignatureData> signatures = const []}) {
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 500, maxMana: 3),
      null,
      signatures,
    );
    deck.initializeStarterDeck([for (var i = 0; i < 10; i++) draw()]);
    deck.startCombat(handSize: 0, maxHandSize: 10);
    combat.state =
        CombatState(enemies: [combat.rollIntent(scaled(bearer()))]);
  }

  void play(CardInstance played) {
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, played]);
    combat.selectEnemy('A');
    combat.applyPlayerCardPlay(played);
  }

  void fallTo(int percent) => combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: foe().stats.maxPv * percent ~/ 100),
      );

  /// Le tour ennemi ; rend les PV que le héros y perd.
  int nextTurn() {
    final before = hero().currentPv;
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    final lost = before - hero().currentPv;
    combat.startPlayerTurn();
    return lost;
  }

  /// Les effets annoncés : leur type et leur valeur.
  List<(String, int)> announced() => [
        for (final effect in foe().effectiveIntent!.effects)
          (effect.effect.type, effect.effect.value),
      ];
  const nothing = [('reflect', 0)];

  group("🔒 V5 : le geste d'une carte", () {
    CardGesture of(CardInstance played) => CardGesture.of(played.effective);

    test('se lit sur ses effets, jamais sur son type', () {
      expect(of(blow()), CardGesture.damage);
      expect(
        of(
          card(const [
            CardEffect(type: 'armor', value: 5),
            CardEffect(type: 'damage', value: 1),
          ]),
        ),
        CardGesture.damage,
      );
      expect(of(guard()), CardGesture.armor);
      expect(
        of(card(const [CardEffect(type: 'heal', value: 1)])),
        CardGesture.armor,
      );
      for (final id in ['armor_regen', 'hp_regen']) {
        expect(
          of(
            card(
              [
                CardEffect(
                  type: 'apply_status',
                  statusId: id,
                  value: 1,
                  duration: 9,
                ),
              ],
              type: CardType.power,
            ),
          ),
          CardGesture.armor,
          reason: id,
        );
      }
      expect(of(draw()), CardGesture.might);
      expect(
        of(
          card(
            const [
              CardEffect(
                type: 'apply_status',
                statusId: 'might',
                value: 1,
                duration: 9,
              ),
            ],
            type: CardType.power,
          ),
        ),
        CardGesture.might,
      );
    });

    test("un effet qu'une rune ajoute compte", () {
      CardInstance runed(String effect) => card(
            const [CardEffect(type: 'draw', value: 1)],
            deltas: [(AddEffectDelta(effect: effect, valuePerLevel: 1), 1)],
          );
      expect(of(runed('damage')), CardGesture.damage);
      expect(of(runed('armor')), CardGesture.armor);
    });
  });

  group('🔒 V7 : ce qu il retient', () {
    test('le premier tour et un tour sans carte, rien', () {
      fight();
      expect(announced(), nothing);
      expect(nextTurn(), 0);
      expect(announced(), nothing);
      expect(foe().stats.armure, 0);
    });

    test('les deux dernieres cartes, dans leur ordre, une seule fois', () {
      fight();
      play(draw());
      play(guard());
      play(blow());
      expect(foe().heldGestures, [CardGesture.armor, CardGesture.damage]);
      nextTurn();
      expect(announced(), [('armor', 12), ('damage', 6)]);
      expect(foe().heldGestures, isEmpty);
      expect(nextTurn(), 6);
      expect(announced(), nothing);
    });

    test('la memoire et la part du palier au tirage', () {
      fight();
      play(blow());
      play(blow());
      nextTurn();
      expect(announced(), [('damage', 6), ('damage', 6)]);
      play(blow());
      play(guard());
      fallTo(60);
      play(blow());
      // L'annonce garde ses valeurs ; ce qu'il retient suit le palier.
      expect(announced(), [('damage', 6), ('damage', 6)]);
      expect(foe().heldGestures, hasLength(3));
      nextTurn();
      expect(announced(), [('damage', 8), ('armor', 16), ('damage', 8)]);
    });

    test('un Pouvoir compte', () {
      fight();
      play(
        card(
          const [CardEffect(type: 'draw', value: 1)],
          type: CardType.power,
        ),
      );
      expect(foe().watched, [CardGesture.might]);
    });

    test('un echo ne compte qu une fois', () {
      fight();
      play(
        blow(deltas: const [(EchoChanceDelta(valuePercentPerLevel: 100), 1)]),
      );
      expect(foe().watched, [CardGesture.damage]);
    });

    test('une signature compte', () {
      fight(
        signatures: const [
          SignatureData(
            id: 'sort_test',
            heroClass: 'h',
            nameEn: 'Test',
            nameFr: 'Test',
            cost: 0,
            cooldown: 1,
            type: CardType.skill,
            target: CardTarget.self,
            effects: [CardEffect(type: 'armor', value: 5)],
          ),
        ],
      );
      expect(combat.playSignature(run.currentState.signatures.single), isTrue);
      expect(foe().watched, [CardGesture.armor]);
    });
  });

  group('🔒 V8 : ce qu il renvoie', () {
    test('la Puissance est dans tous les coups du reflet, et de lui seul', () {
      fight();
      fallTo(60);
      play(blow());
      play(draw());
      play(blow());
      nextTurn();
      expect(
        announced(),
        [('damage', 10), ('apply_status', 2), ('damage', 10)],
      );
      play(blow());
      expect(nextTurn(), 20);
      expect(foe().stats.effectiveMight, foe().stats.might);
      expect(announced(), [('damage', 8)]);
    });

    test("un coup prend la part avec son plancher, d'un seul arrondi", () {
      // 4 x 4,4 = 17,6 : arrondi puis reduit, il vaudrait 14.
      final enemy =
          reflecting(scaled(bearer(), m: 19.36), const [CardGesture.damage]);
      expect(enemy.effectiveIntent!.lead.effect.value, 13);
    });

    test('sans coup, elle est perdue', () {
      fight();
      play(draw());
      nextTurn();
      expect(announced(), [('apply_status', 2)]);
      expect(foe().effectiveIntent!.cast, isEmpty);
      play(blow());
      expect(nextTurn(), 0);
      expect(foe().stats.effectiveMight, foe().stats.might);
      expect(announced(), [('damage', 6)]);
    });

    test('ni critique ni Puissance du heros', () {
      fight();
      run.updateHeroStats((s) => s.copyWith(might: 50, critChance: 100));
      play(
        card(const [CardEffect(type: 'damage', value: 9, hits: 2)]),
      );
      nextTurn();
      expect(announced(), [('damage', 6)]);
      expect(nextTurn(), 6);
    });

    test('l Armure se gagne a son action', () {
      fight();
      play(guard());
      nextTurn();
      expect(foe().stats.armure, 0);
      nextTurn();
      expect(foe().stats.armure, 12);
    });

    test('gele, il perd ce qu il devait renvoyer', () {
      fight();
      play(blow());
      nextTurn();
      combat.updateEnemyStats(
        'A',
        ChargeRules.pose(
          foe().stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(foe()),
        ),
      );
      play(guard());
      expect(EnemyActionCue.of(foe()), EnemyActionCue.frozen);
      expect(nextTurn(), 0);
      expect(announced(), [('armor', 12)]);
    });

    test("le signal de l'action", () {
      EnemyActionCue? cue(List<CardGesture> given) =>
          EnemyActionCue.of(reflecting(scaled(bearer()), given));
      expect(cue(const []), EnemyActionCue.watch);
      expect(EnemyActionCue.watch.isSilent, isTrue);
      expect(cue(const [CardGesture.might]), EnemyActionCue.empower);
      expect(
        cue(const [CardGesture.might, CardGesture.armor]),
        EnemyActionCue.guard,
      );
      expect(
        cue(const [CardGesture.armor, CardGesture.damage]),
        EnemyActionCue.strike,
      );
    });

    test('une pastille par geste, les coups reunis', () {
      final l10n = lookupAppLocalizations(const Locale('fr'));
      List<String> pips(List<CardGesture> given) => [
            for (final pip in IntentPips.of(
              reflecting(scaled(bearer()).copyWith(phaseIndex: 1), given)
                  .effectiveIntent,
              skipped: false,
              l10n: l10n,
            ))
              pip.value,
          ];
      const damage = CardGesture.damage;
      const armor = CardGesture.armor;
      const might = CardGesture.might;
      expect(pips([damage, damage, damage]), ['8×3']);
      expect(pips([damage, might, damage]), ['10×2']);
      expect(pips([armor, damage, armor]), ['8', '+32']);
      expect(pips([armor, might]), ['+16']);
      expect(pips([might, might]), ['+4']);
      expect(pips(const []), hasLength(1));
    });

    test('aucun lecteur ne leve, de zero a trois gestes', () {
      final charges = shippedChargeCatalog();
      final combinations = [
        <CardGesture>[],
        for (final a in CardGesture.values) ...[
          [a],
          for (final b in CardGesture.values) ...[
            [a, b],
            for (final c in CardGesture.values) [a, b, c],
          ],
        ],
      ];
      for (final locale in const ['fr', 'en']) {
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final given in combinations) {
          final enemy = reflecting(scaled(bearer()), given);
          expect(
            () {
              IntentTexts.label(l10n, enemy.effectiveIntent);
              IntentTexts.explanation(
                l10n,
                intent: enemy.effectiveIntent,
                enemyName: 'X',
              );
              EnemySheetView.of(
                enemy,
                board: [enemy],
                charges: charges,
                l10n: l10n,
                locale: locale,
              );
            },
            returnsNormally,
            reason: '$given',
          );
        }
      }
    });
  });

  group('la donnee', () {
    test('le trait et son effet se relisent, et survivent aux copies', () {
      final json = bearer();
      final data = EnemyData.fromJson(json);
      expect(data.withTraits(data.traits).mirror!.toJson(), mirror());
      expect(data.intents.single.toJson(), reflect);
      final enemy = reflecting(scaled(json), const [CardGesture.damage]);
      expect(enemy.copyWith(faults: 1).reflected, [CardGesture.damage]);
      expect(enemy.copyWith(clearIntent: true).reflected, isEmpty);
    });

    test('chaque refus dit pourquoi', () {
      void refused(Map<String, dynamic> json, String why) => expect(
            () => EnemyData.fromJson(json),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                allOf(contains('`miroir_test`'), contains(why)),
              ),
            ),
            reason: why,
          );
      refused(bearer(traits: const []), '`reflect` exige le trait `mirror`');
      refused(
        bearer(
          intent: const {
            'effects': [
              {'type': 'damage', 'value': 3, 'target': 'hero'},
            ],
          },
        ),
        '`mirror`',
      );
      refused(bearer(traits: [mirror(memory: const [2, 3])]), '`memory`');
      for (final bad in [null, 2, const <int>[], const [2, 0, 3]]) {
        refused(bearer(traits: [mirror(memory: bad)]), '`memory`');
      }
      for (final bad in <Object?>[
        null,
        const {'damage': 4, 'armor': 2},
        const {'damage': 4, 'armor': 2, 'might': 0},
        const {...gestures, 'heal': 1},
      ]) {
        refused(
          bearer(
            traits: [
              {...mirror(), 'gestures': bad},
            ],
          ),
          '`gestures`',
        );
      }
      refused(
        bearer(
          traits: [
            {...mirror(), 'chance': 10},
          ],
        ),
        '`chance`',
      );
      refused(
        bearer(
          traits: [
            mirror(),
            const {'type': 'pack', 'value': 1, 'memory': [1]},
          ],
        ),
        '`memory`',
      );
      refused(
        bearer(
          intent: const {
            'effects': [
              {'type': 'reflect', 'value': 3, 'target': 'hero'},
            ],
          },
        ),
        '`value`',
      );
    });

    test('les gestes ont leurs familles, toutes les trois', () {
      for (final CardGesture(:name) in CardGesture.values) {
        final json = shippedEncounterRulesJson();
        (json['families'] as List)
            .cast<Map<String, dynamic>>()
            .singleWhere((line) => line['type'] == 'gestures')
            .remove(name);
        expect(
          () => EncounterRulesData.fromJson(json),
          throwsA(
            isA<FormatException>()
                .having((e) => e.message, 'message', contains(name)),
          ),
        );
      }
      final json = shippedEncounterRulesJson();
      (json['families'] as List)
          .removeWhere((line) => (line as Map)['type'] == 'gestures');
      expect(
        () => EncounterRulesData.fromJson(json),
        throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains('gestures')),
        ),
      );
    });
  });

  test('un trait `mirror` lit la memoire de chaque phase', () {
    final trait = EnemyTrait.fromJson(mirror()) as MirrorTrait;
    expect([for (var i = 0; i < 3; i++) trait.memoryAt(i)], [2, 3, 3]);
  });
}

/// [enemy], qui annonce le reflet de [given], comme un tirage le fige.
EnemyInstance reflecting(EnemyInstance enemy, List<CardGesture> given) =>
    enemy.copyWith(
      currentIntent: enemy.data.intents.first,
      intentShare: enemy.data.shareAt(enemy.phaseIndex),
      reflected: given,
    );
