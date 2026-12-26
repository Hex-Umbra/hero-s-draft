import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/crossing_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/mana_reserve.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/ferry_boat.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// La traversée et l'obole (biomes, vague 5, V18 à V20) : un porteur de test
/// qui rame à chaque tour, aux parts 75, 100 et 125 %, à l'échelle d'un boss de
/// l'acte 5 (m = 4). Sa rame vaut 8, 10 puis 13 ; sa rive, 33, 44 puis 55 ; sa
/// traversée, 4 tours, puis 3 dès le deuxième palier.
void main() {
  const oar = {
    'effects': [
      {'type': 'damage', 'value': 5, 'target': 'hero'},
    ],
  };
  const landing = {
    'name_fr': 'La rive',
    'name_en': 'The shore',
    'effects': [
      {'type': 'damage', 'value': 22, 'target': 'hero'},
    ],
  };
  const crossing = {
    'type': 'crossing',
    'turns': [4, 3, 3],
    'fare': 1,
    'landing': landing,
  };
  Map<String, dynamic> bearer({
    List<Object?> traits = const [crossing],
    List<Object?> intents = const [oar],
  }) =>
      {
        'id': 'rameur_test',
        'maxHp': 50,
        'baseDamage': 5,
        'spritePath': 'rameur_test.png',
        'shadowPath': 'rameur_test_shadow.png',
        'share': 75,
        'traits': traits,
        'intents': intents,
        'phases': [
          for (final (below, share) in const [(67, 100), (34, 125)])
            {'below': below, 'share': share, 'intents': intents},
        ],
      };

  const channeling = PassiveData(
    id: 'channeling',
    trigger: RelicTrigger.endOfTurn,
    effectType: ManaReserve.effectType,
    value: 0,
  );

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

  EnemyInstance scaled(Map<String, dynamic> json, {String id = 'A'}) =>
      CombatController.scaledEnemy(
        EnemyData.fromJson(json),
        families: shippedEncounterRules().families,
        coefficient: 4,
        hpExponent: 1.5,
        attackExponent: 0.5,
      ).copyWith(id: id);
  EnemyInstance foe([String id = 'A']) =>
      combat.currentState.enemies.firstWhere((e) => e.id == id);
  EntityStats hero() => run.currentState.heroStats;
  int blow() => foe().effectiveIntent!.lead.effect.value;
  int due() => CrossingRules.fareDue(combat.currentState, hero());

  void setMana(int mana) =>
      run.updateHeroStats((s) => s.copyWith(currentMana: mana));

  /// Un combat au premier tour, le héros sans mana.
  void fight({
    Map<String, dynamic>? json,
    PassiveData? passive,
    List<String> ids = const ['A'],
  }) {
    run.startNewRun(
      const HeroData(id: 'h', classCard: '', maxHp: 5000, maxMana: 3),
      passive,
    );
    combat.state = CombatState(
      enemies: [
        for (final id in ids)
          combat.rollIntent(scaled(json ?? bearer(), id: id)),
      ],
    );
    setMana(0);
  }

  /// Une seule carte, en main.
  void holdOneCard() {
    deck.initializeStarterDeck([
      CardInstance(
        data: const CardData(
          id: 'carte_test',
          cost: 1,
          type: CardType.skill,
          rarity: CardRarity.common,
          target: CardTarget.self,
          effects: [CardEffect(type: 'armor', value: 1)],
        ),
      ),
    ]);
    deck.startCombat(handSize: 1, maxHandSize: 10);
  }

  void setShare(int percent) => combat.updateEnemyStats(
        'A',
        foe().stats.copyWith(currentPv: foe().stats.maxPv * percent ~/ 100),
      );
  void freeze() => combat.updateEnemyStats(
        'A',
        ChargeRules.pose(
          foe().stats,
          shippedChargeCatalog()['freeze']!,
          3,
          ChargeRules.bearerOf(foe()),
        ),
      );

  /// Finit le tour avec [mana] et joue le tour ennemi ; rend les PV que le
  /// héros y perd. Le tour suivant s'ouvre sans mana.
  int nextTurn({int mana = 0}) {
    setMana(mana);
    final before = hero().currentPv;
    combat.endPlayerTurn();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    final lost = before - hero().currentPv;
    combat.startPlayerTurn();
    setMana(0);
    return lost;
  }

  List<int> turns(int count, {int mana = 0}) =>
      [for (var i = 0; i < count; i++) nextTurn(mana: mana)];

  group('la traversee', () {
    test('trois rames, puis la rive au quatrieme tour, et elle recommence', () {
      fight();
      expect((foe().turnsToShore, foe().crossingLength), (4, 4));
      expect(turns(8), [8, 8, 8, 33, 8, 8, 8, 33]);
    });

    test('la rive s annonce quand la barque est a un cran d elle', () {
      fight();
      turns(2);
      expect(foe().isLanding, isFalse);
      nextTurn();
      expect((foe().turnsToShore, foe().isLanding, blow()), (1, true, 33));
    });

    test('la traversee en cours garde sa longueur ; la neuve se lit a l arrivee',
        () {
      fight();
      nextTurn();
      setShare(50);
      expect((foe().turnsToShore, foe().crossingLength), (3, 4));
      // Le coup annoncé garde sa part, le tirage suivant prend la neuve.
      expect(turns(3), [8, 10, 44]);
      expect((foe().turnsToShore, foe().crossingLength), (3, 3));
      expect(turns(3), [10, 10, 44]);
    });

    test('deux paliers d un coup, la rive annoncee : elle garde sa part, la '
        'traversee suivante prend la longueur du dernier', () {
      fight(
        json: bearer(
          traits: [
            {
              ...crossing,
              'turns': [2, 5, 3],
            },
          ],
        ),
      );
      nextTurn();
      expect(foe().isLanding, isTrue);
      setShare(20);
      expect(nextTurn(), 33);
      expect(foe().crossingLength, 3);
      expect(turns(3), [13, 13, 55]);
    });

    test('gele, il ne bouge pas, et la rive reste annoncee', () {
      fight();
      freeze();
      expect(nextTurn(), 0);
      expect(foe().turnsToShore, 4);
      fight();
      turns(3);
      expect(foe().isLanding, isTrue);
      freeze();
      expect(nextTurn(), 0);
      expect((foe().turnsToShore, foe().isLanding), (1, true));
      expect(nextTurn(), 33);
    });

    test('le heros tue par la rive : rien ne se rejoue', () {
      fight();
      turns(3);
      run.updateHeroStats((s) => s.copyWith(currentPv: 10));
      final turn = combat.currentState.turnCount;
      nextTurn();
      expect(run.currentState.isDead, isTrue);
      expect(combat.currentState.turnCount, turn);
      setMana(3);
      combat.endPlayerTurn();
      expect(hero().currentMana, 3);
      expect(combat.enemyActions(), isEmpty);
    });
  });

  group('l obole', () {
    test('elle retient la barque en chemin, autant de fois qu on la paie', () {
      fight();
      nextTurn();
      expect(turns(3, mana: 1), [8, 8, 8]);
      expect(foe().turnsToShore, 3);
      expect(turns(3), [8, 8, 33]);
    });

    test('a la rive, il ne fait que ramer, autant de fois qu on la paie', () {
      fight();
      turns(3);
      for (var i = 0; i < 3; i++) {
        expect(foe().isLanding, isTrue);
        expect(nextTurn(mana: 1), 8);
        expect(foe().turnsToShore, 1);
      }
      expect(nextTurn(), 33);
    });

    test('un mana et jamais plus, meme si la fin du tour s appelle deux fois',
        () {
      fight();
      setMana(3);
      expect(due(), 1);
      combat.endPlayerTurn();
      expect((hero().currentMana, foe().boat.isHeld, due()), (2, true, 0));
      combat.endPlayerTurn();
      expect(hero().currentMana, 2);
    });

    test('un prix de deux se paie entier, ou pas du tout', () {
      fight(
        json: bearer(
          traits: [
            {...crossing, 'fare': 2},
          ],
        ),
      );
      setMana(1);
      expect(due(), 0);
      combat.endPlayerTurn();
      expect((hero().currentMana, foe().boat.isHeld), (1, false));
      fight(
        json: bearer(
          traits: [
            {...crossing, 'fare': 2},
          ],
        ),
      );
      setMana(3);
      expect(due(), 2);
      combat.endPlayerTurn();
      expect((hero().currentMana, foe().boat.isHeld), (1, true));
    });

    test('deux porteurs : chacun la sienne, tant qu il reste du mana', () {
      fight(ids: const ['A', 'B']);
      setMana(1);
      expect(due(), 1);
      combat.endPlayerTurn();
      expect(hero().currentMana, 0);
      expect((foe().boat.isHeld, foe('B').boat.isHeld), (true, false));
    });

    test('elle passe avant Canalisation, et l apercu le dit', () {
      fight(passive: channeling);
      setMana(3);
      final preview = ManaReserve.shown(
        run.currentState,
        enemyTurn: false,
        fare: due(),
      );
      expect(preview, (banked: 2, capped: false));
      combat.endPlayerTurn();
      expect(run.currentState.manaReserve, 2);
      expect(
        ManaReserve.shown(run.currentState, enemyTurn: false, fare: due()),
        preview,
      );
    });

    test('sans porteur, la fin du tour garde tout le mana en reserve', () {
      fight(passive: channeling, json: bearer(traits: const []));
      setMana(3);
      expect(due(), 0);
      combat.endPlayerTurn();
      expect(run.currentState.manaReserve, 3);
    });

    test('elle passe avant les reliques : le mana de l une ne la paie pas', () {
      fight();
      container.read(inventoryProvider.notifier).addRelic(
            const RelicData(
              id: 'relique_test',
              trigger: RelicTrigger.endOfTurn,
              effectType: 'gain_mana',
              value: 1,
              rarity: RelicRarity.common,
              emoji: '',
            ),
          );
      setMana(0);
      combat.endPlayerTurn();
      expect((hero().currentMana, foe().boat.isHeld), (1, false));
    });

    test('la fin du tour defausse la main', () {
      fight();
      holdOneCard();
      expect(deck.state.hand, hasLength(1));
      combat.endPlayerTurn();
      expect(deck.state.hand, isEmpty);
      expect(deck.state.discardPile, hasLength(1));
    });

    test('les effets de fin de tour jouent avant la defausse', () {
      fight();
      holdOneCard();
      container.read(inventoryProvider.notifier).addRelic(
            const RelicData(
              id: 'relique_test',
              trigger: RelicTrigger.endOfTurn,
              effectType: 'gain_armor',
              value: 1,
              rarity: RelicRarity.common,
              emoji: '',
            ),
          );
      final handAtEffect = <int>[];
      container.listen(
        runProvider.select((run) => run.heroStats.armure),
        (_, _) => handAtEffect.add(deck.state.hand.length),
      );
      combat.endPlayerTurn();
      expect(handAtEffect, [1]);
      expect(deck.state.hand, isEmpty);
    });

    group('rien n est pris', () {
      void expectFree() {
        setMana(3);
        expect(due(), 0);
        combat.endPlayerTurn();
        expect(hero().currentMana, 3);
        expect(
          combat.currentState.enemies.where((e) => e.boat.isHeld),
          isEmpty,
        );
      }

      test('d un porteur gele', () {
        fight();
        freeze();
        expectFree();
      });

      test('d un porteur gele a la rive, qui reste annoncee', () {
        fight();
        turns(3);
        freeze();
        expectFree();
        expect(foe().isLanding, isTrue);
      });

      test('d un porteur mort, encore sur le plateau', () {
        fight(ids: const ['A', 'B']);
        combat.state = combat.currentState.copyWith(
          enemies: [
            for (final enemy in combat.currentState.enemies)
              enemy.copyWith(stats: enemy.stats.copyWith(currentPv: 0)),
          ],
        );
        expectFree();
      });

      test('d un porteur dont le coup est annule', () {
        fight(
          json: bearer(
            intents: const [
              {
                ...oar,
                'needs': 'armor',
                'broken_fr': 'Rompu',
                'broken_en': 'Broken',
              },
            ],
          ),
        );
        expect(foe().isCancelled, isTrue);
        expectFree();
        runEnemyPhase(combat);
        expect(foe().turnsToShore, 4);
      });

      test('d un porteur absent', () {
        fight(json: bearer(traits: const []));
        expectFree();
      });

      test('pendant la phase ennemie, meme si du mana revient', () {
        fight();
        combat.endPlayerTurn();
        runEnemyPhase(combat);
        setMana(1);
        expect(due(), 0);
        combat.endPlayerTurn();
        expect(hero().currentMana, 1);
      });
    });

    test('la rame qui remplace la rive garde la part de l annonce, le tirage '
        'suivant prend la neuve', () {
      fight();
      turns(3);
      setShare(50);
      expect(blow(), 33);
      expect(foe().effectiveOar!.lead.effect.value, 8);
      setMana(1);
      combat.endPlayerTurn();
      expect((foe().isLanding, blow()), (false, 8));
      runEnemyPhase(combat);
      combat.endEnemyTurn();
      expect((foe().isLanding, blow()), (true, 44));
      expect(foe().effectiveOar!.lead.effect.value, 10);
    });

    test('payee puis gele avant d agir : ni coup, ni cran, ni retenue au tour '
        'suivant', () {
      fight();
      turns(3);
      setMana(1);
      combat.endPlayerTurn();
      freeze();
      final before = hero().currentPv;
      runEnemyPhase(combat);
      expect(hero().currentPv, before);
      combat.endEnemyTurn();
      expect(foe().boat.isHeld, isFalse);
      expect((foe().turnsToShore, foe().isLanding), (1, true));
    });
  });

  group('ce que l ecran lit', () {
    test('le coup de l accostage : la part de la phase, puis celle de '
        'l annonce', () {
      fight();
      int shore() => foe().effectiveLanding!.lead.effect.value;
      expect(shore(), 33);
      setShare(50);
      expect(shore(), 44);
      turns(3);
      setShare(20);
      expect((shore(), blow()), (44, 44));
      setMana(1);
      combat.endPlayerTurn();
      expect((shore(), blow()), (55, 10));
    });

    test('sans traversee, rien', () {
      fight(json: bearer(traits: const []));
      expect(
        [
          foe().turnsToShore,
          foe().crossingLength,
          foe().effectiveLanding,
          foe().effectiveOar,
        ],
        everyElement(isNull),
      );
    });

    test('aucun lecteur ne leve, en chemin comme a la rive', () {
      fight();
      for (var turn = 0; turn < 5; turn++) {
        for (final locale in const ['fr', 'en']) {
          final l10n = lookupAppLocalizations(Locale(locale));
          expect(
            () {
              IntentPips.of(foe().effectiveIntent, skipped: false, l10n: l10n);
              IntentTexts.label(l10n, foe().effectiveIntent);
              EnemySheetView.of(
                foe(),
                board: [foe()],
                charges: shippedChargeCatalog(),
                l10n: l10n,
                locale: locale,
              );
            },
            returnsNormally,
          );
        }
        nextTurn();
      }
    });
  });

  group('la donnee', () {
    test('le trait se relit, survit aux copies, et sa rive est une intention '
        'du porteur', () {
      final data = EnemyData.fromJson(bearer());
      expect(data.withTraits(data.traits).crossing!.toJson(), crossing);
      expect(
        data.allIntents.map((intent) => intent.toJson()),
        [oar, oar, oar, landing],
      );
    });

    test('la barque et la rame remplacee survivent aux copies', () {
      fight();
      turns(3);
      final copy = foe().copyWith(faults: 1);
      expect(copy.boat, same(foe().boat));
      expect(copy.oar, same(foe().oar));
      expect(copy.isLanding, isTrue);
      final silent = foe().copyWith(clearIntent: true);
      expect((silent.isLanding, silent.turnsToShore), (false, 1));
      expect(foe().copyWith(boat: const FerryBoat()).turnsToShore, 4);
    });

    test('chaque refus dit pourquoi', () {
      void refused(Map<String, dynamic> json, String why) => expect(
            () => EnemyData.fromJson(json),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                allOf(contains('`rameur_test`'), contains(why)),
              ),
            ),
            reason: why,
          );
      void refusedTrait(Map<String, Object?> change, String why) => refused(
            bearer(
              traits: [
                {...crossing, ...change},
              ],
            ),
            why,
          );
      for (final bad in <Object?>[
        null,
        4,
        const [],
        const [4, 1, 3],
        const ['4', 3, 3],
        const [4, 3],
      ]) {
        refusedTrait({'turns': bad}, '`turns`');
      }
      for (final bad in <Object?>[null, 0, '1']) {
        refusedTrait({'fare': bad}, '`fare`');
      }
      for (final bad in <Object?>[
        null,
        const [],
        oar,
        {...landing, 'weight': 1},
        {
          ...landing,
          'effects': [
            {'type': 'armor', 'value': 2, 'target': 'self'},
          ],
        },
      ]) {
        refusedTrait({'landing': bad}, '`landing`');
      }
      refusedTrait(const {'chance': 10}, '`chance`');
      refused(
        bearer(
          traits: const [
            {'type': 'dodge', 'chance': 10, 'fare': 1},
          ],
        ),
        '`fare`',
      );
      refused(bearer(intents: const [oar, oar]), '`crossing`');
      final opened = bearer();
      (opened['phases'] as List).first['opening'] = const [oar];
      refused(opened, '`crossing`');
      // Une rive se juge comme toute intention du porteur.
      refusedTrait(
        {
          'landing': {
            ...landing,
            'effects': [
              {
                'type': 'damage',
                'value': 22,
                'target': 'hero',
                'perCoin': 1,
              },
            ],
          },
        },
        '`perCoin`',
      );
    });
  });
}
