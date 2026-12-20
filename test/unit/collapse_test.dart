import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/debug_run_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/inventory_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/debug_actions.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_collapse.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/enemy_phase_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/fallen_enemy.dart';
import 'package:roguelike_card_game/models/inventory_state.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// La chute, les os, le relèvement (biomes, vague 2, C18 à C25) sur un roi de
/// test : 99 PV, une Taille de 21 puis un Estoc de 7, sa Puissance. Il tombe en
/// trois os, se relève au bout de deux tours à 50 % de ses PV, à 25 % sans
/// crâne, sans ses 5 d'Armure si les côtes sont brisées, à la moitié de ses
/// coups sans épée.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  EnemyData bone(String id, int maxHp) => EnemyData(
        id: id,
        maxHp: maxHp,
        baseDamage: 0,
        spritePath: '$id.png',
        shadowPath: '${id}_shadow.png',
        summonedOnly: true,
      );
  final bones = {
    'crane': bone('crane', 10),
    'cotes': bone('cotes', 12),
    'epee': bone('epee', 14),
  };

  EnemyData kingOf({
    List<EnemyIntent>? intents,
    List<EnemyPhaseData> phases = const [],
    double place = 1,
  }) =>
      EnemyData(
        id: 'roi_test',
        nameFr: 'Roi',
        nameEn: 'King',
        maxHp: 99,
        baseDamage: 7,
        spritePath: 'roi_test.png',
        shadowPath: 'roi_test_shadow.png',
        place: place,
        intents: intents ?? [attackIntent(21), pierceIntent(7)],
        phases: phases,
        collapse: const EnemyCollapse(
          afterTurns: 2,
          share: 50,
          riseFr: 'Il se relève !',
          riseEn: 'It rises!',
          defeatFr: 'Il est vaincu',
          defeatEn: 'It is defeated',
          pieces: [
            CollapsePiece(
              enemyId: 'crane',
              brokenShare: 25,
              brokenFr: 'La pièce se brise !',
              brokenEn: 'The piece shatters!',
            ),
            CollapsePiece(
              enemyId: 'cotes',
              armor: 5,
              brokenFr: 'La pièce se brise !',
              brokenEn: 'The piece shatters!',
            ),
            CollapsePiece(
              enemyId: 'epee',
              brokenAttack: 50,
              brokenFr: 'La pièce se brise !',
              brokenEn: 'The piece shatters!',
            ),
          ],
        ),
      ).withEntrants(bones);
  final king = kingOf();

  const frenzy = PassiveData(
    id: 'frenzy',
    trigger: RelicTrigger.onEnemyKilled,
    effectType: 'frenzy',
    value: 2,
    duration: 9,
  );
  const fang = RelicData(
    id: 'croc_test',
    trigger: RelicTrigger.onEnemyKilled,
    effectType: 'gain_might',
    value: 1,
    rarity: RelicRarity.common,
    emoji: '🦷',
  );

  CardInstance strike(int value, {CardTarget target = CardTarget.singleEnemy}) =>
      CardInstance(
        data: CardData(
          id: 'frappe_test',
          cost: 0,
          type: CardType.attack,
          rarity: CardRarity.common,
          target: target,
          effects: [CardEffect(type: 'damage', value: value)],
        ),
      );

  CombatState state() => combat.currentState;
  EntityStats hero() => run.currentState.heroStats;
  EnemyInstance enemy(String id) =>
      state().enemies.singleWhere((e) => e.id == id);
  EnemyInstance boneOf(String species) =>
      state().enemies.singleWhere((e) => e.data.id == species);
  FallenEnemy fallen() => state().fallen.single;
  List<String> species() => [for (final e in state().enemies) e.data.id];

  /// Combien de fois le passif et la relique de mort sont partis : 2 et 1 de
  /// Puissance, chacun sous sa source.
  int kills() {
    final gained = [
      for (final status in hero().statuses)
        if (status.id == 'might') status.value,
    ]..sort();
    if (gained.isEmpty) return 0;
    expect(gained, [gained.first, gained.first * 2],
        reason: 'le passif et la relique partent ensemble');
    return gained.first;
  }

  /// Un combat ouvert sur [enemies], le héros sans main, son passif et sa
  /// relique de mort posés.
  void pose(
    List<EnemyInstance> enemies, {
    List<EnemyInstance> reserve = const [],
  }) {
    run.startNewRun(
      const HeroData(
        id: 'berserker',
        classCard: 'b.png',
        maxHp: 2000,
        maxMana: 3,
      ),
      frenzy,
    );
    container
        .read(inventoryProvider.notifier)
        .hydrate(const InventoryState(relics: [fang]));
    deck.initializeStarterDeck([for (var i = 0; i < 10; i++) strike(0)]);
    deck.startCombat(handSize: 0, maxHandSize: 10);
    combat.state = CombatState(
      enemies: PackRules.refresh(
        [for (final enemy in enemies) combat.rollIntent(enemy, board: enemies)],
      ),
      pendingEnemies: reserve,
    );
  }

  EnemyInstance theKing([EnemyData? data]) => instance(data ?? king, id: 'R')
      .copyWith(xpReward: 11, goldReward: 5);

  void play(CardInstance card, {String? target}) {
    deck.state = deck.state.copyWith(hand: [...deck.state.hand, card]);
    combat.selectEnemy(target);
    combat.applyPlayerCardPlay(card);
  }

  void endTurn() {
    run.endTurn();
    deck.discardHand();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    combat.startPlayerTurn();
  }

  void fall() => play(strike(900), target: 'R');
  void breakBone(String species) =>
      play(strike(100), target: boneOf(species).id);

  /// Le Roi tombé, les os [broken] brisés, puis relevé, un tour du joueur
  /// ouvert.
  void riseWithout(List<String> broken) {
    pose([theKing()]);
    fall();
    broken.forEach(breakBone);
    for (var i = 0; i < 3; i++) {
      endTurn();
    }
  }

  /// Le coup unique qu'il porterait de chacune de ses intentions.
  List<int> blows() => [
        for (final intent in enemy('R').currentIntents)
          enemy('R').effectiveEffect(intent.lead).effect.value,
      ];

  group('La chute', () {
    // M44 : il tombe en os, il n'est pas vaincu.
    test('🔒 la premiere chute ne vaut ni victoire, ni recompense, ni passif, '
        'ni relique', () {
      pose([theKing()]);
      fall();

      expect(state().isCombatEnded, isFalse);
      expect(state().isVictory, isFalse);
      expect(state().defeatedEnemies, isEmpty);
      expect(kills(), 0);
      expect(species(), ['crane', 'cotes', 'epee']);
      expect(fallen().enemy.id, 'R');
      expect(fallen().enemy.hasRisen, isFalse);
      expect(fallen().pieces.keys, [for (final e in state().enemies) e.id]);
    });

    EntityStats withStatus(EntityStats stats, String id) =>
        stats.addStatus(EffectResolver.createStatus(id, 200, 1)!);
    final causes = <String, EntityStats Function(EntityStats)?>{
      'une carte': null,
      'le Feu': (stats) => ChargeRules.pose(
            stats.copyWith(currentPv: 1),
            shippedChargeCatalog()['burn']!,
            9,
            ChargeBearer.enemy,
          ),
      'le Poison': (stats) => withStatus(stats, 'poison'),
      'une marque': (stats) => withStatus(stats, 'mark'),
    };
    for (final MapEntry(key: cause, value: afflict) in causes.entries) {
      test('la meme chute par $cause', () {
        pose([theKing()]);
        if (afflict == null) {
          fall();
        } else {
          combat.updateEnemyStats('R', afflict(enemy('R').stats));
          endTurn();
        }

        expect(species(), ['crane', 'cotes', 'epee']);
        expect(fallen().enemy.stats.statuses, isEmpty);
        expect(fallen().enemy.stats.charges, isEmpty);
        expect(state().defeatedEnemies, isEmpty);
        expect(kills(), 0);
        expect(fallen().fellOnTurn, 1);
      });
    }

    // M44 : les dégâts en trop, sur le coup qui le fait tomber, sont perdus.
    test('🔒 la carte de la chute ne touche aucun os, ses degats en trop sont '
        'perdus', () {
      pose([theKing()]);
      play(strike(500, target: CardTarget.allEnemies));

      expect(species(), ['crane', 'cotes', 'epee']);
      for (final bone in state().enemies) {
        expect(bone.stats.currentPv, bone.data.maxHp);
      }

      // La carte de groupe suivante les touche tous.
      play(strike(2, target: CardTarget.allEnemies));
      for (final bone in state().enemies) {
        expect(bone.stats.currentPv, bone.data.maxHp - 2);
      }
    });

    test('cinq autres ennemis sur le plateau : les trois os entrent, a la place '
        'du Roi', () {
      pose([
        instance(slimeTest, id: 'a'),
        instance(slimeTest, id: 'b'),
        theKing(),
        for (final id in ['c', 'd', 'e']) instance(slimeTest, id: id),
      ]);
      fall();

      expect(species(), [
        'slime_test',
        'slime_test',
        'crane',
        'cotes',
        'epee',
        'slime_test',
        'slime_test',
        'slime_test',
      ]);
    });

    // L'écran garde le Roi visible le temps que la carte de sa chute se pose :
    // un coup qui le vise encore ne part pas.
    group('un coup qui vise le Roi deja tombe est refuse', () {
      const effects = [CardEffect(type: 'damage', value: 5)];

      void expectNothingHappened() {
        expect(hero().currentMana, 3);
        expect(state().cardsPlayedThisTurn, 1);
        for (final bone in state().enemies) {
          expect(bone.stats.currentPv, bone.data.maxHp);
        }
      }

      test('une carte reste en main, son mana aussi', () {
        pose([theKing()]);
        fall();
        final card = CardInstance(
          data: const CardData(
            id: 'coup_test',
            cost: 1,
            type: CardType.attack,
            rarity: CardRarity.common,
            target: CardTarget.singleEnemy,
            effects: effects,
          ),
        );
        play(card, target: 'R');

        expectNothingHappened();
        expect(container.read(deckProvider).hand, contains(card));

        // La même carte, sur un os, se joue.
        combat.selectEnemy(boneOf('crane').id);
        combat.applyPlayerCardPlay(card);
        expect(hero().currentMana, 2);
        expect(boneOf('crane').stats.currentPv, 5);
      });

      test('une signature ne recharge pas, son mana reste', () {
        pose([theKing()]);
        const signature = SignatureInstance(
          SignatureData(
            id: 'signature_test',
            heroClass: 'berserker',
            nameEn: 'Test',
            nameFr: 'Test',
            descriptionEn: 'Test',
            descriptionFr: 'Test',
            cost: 1,
            cooldown: 2,
            type: CardType.attack,
            target: CardTarget.singleEnemy,
            effects: effects,
          ),
        );
        run.updateState(run.currentState.copyWith(signatures: [signature]));
        fall();

        expect(combat.playSignature(signature, enemyId: 'R'), isFalse);
        expectNothingHappened();
        expect(state().isSignatureReady('signature_test'), isTrue);

        expect(
          combat.playSignature(signature, enemyId: boneOf('crane').id),
          isTrue,
        );
      });
    });

    // M49 : aucun os n'est visé d'office.
    test('🔒 la selection tombe avec le Roi, aucun os ne la prend', () {
      pose([theKing()]);
      fall();

      expect(species(), ['crane', 'cotes', 'epee']);
      expect(state().selectedEnemyId, isNull);
    });

    test('un porteur de fosse qui tombe rend ses cartes', () {
      final digger = kingOf(
        intents: [
          EnemyIntent.fromJson(const {
            'effects': [
              {'type': 'damage', 'value': 5, 'target': 'hero'},
              {'type': 'bury', 'value': 1, 'max': 2, 'target': 'hero'},
            ],
          }),
        ],
      );
      pose([theKing(digger)]);
      final buried = strike(1);
      combat.state = state().copyWith(
        pit: state().pit.copyWith(buried: [buried]),
      );
      fall();

      expect(state().pit.buried, isEmpty);
      expect(deck.state.discardPile, contains(buried));
    });

    test('la reserve ne prend pas la place du Roi', () {
      final small = {
        for (final MapEntry(:key, :value) in bones.entries)
          key: EnemyData(
            id: key,
            maxHp: value.maxHp,
            baseDamage: 0,
            spritePath: value.spritePath,
            place: 0.5,
            summonedOnly: true,
          ),
      };
      pose(
        [
          theKing(king.withEntrants(small)),
          for (final id in ['a', 'b', 'c', 'd']) instance(slimeTest, id: id),
        ],
        reserve: [instance(ratTest, id: 'reserve')],
      );
      fall();
      breakBone('crane');
      breakBone('cotes');

      expect(species(), ['epee', ...List.filled(4, 'slime_test')]);
      expect(state().pendingEnemies, hasLength(1));
    });
  });

  group('Les os', () {
    test('un os brise ne rapporte rien et ne declenche ni passif ni relique',
        () {
      pose([theKing()]);
      fall();
      breakBone('cotes');
      breakBone('crane');

      expect(species(), ['epee']);
      expect(state().isCombatEnded, isFalse);
      expect(state().defeatedEnemies, isEmpty);
      expect(kills(), 0);
      // L'ordre où ils se sont brisés.
      expect(
        [for (final piece in fallen().brokenPieces) piece.enemyId],
        ['cotes', 'crane'],
      );
      expect(state().fallenOf(boneOf('epee').id), same(fallen()));
      expect(state().fallenOf('inconnu'), isNull);
    });

    test("un os n'annonce rien et ne fait rien, la phase ennemie passe sans lui",
        () {
      pose([theKing(), instance(slimeTest, id: 'a')]);
      fall();
      // Le slime a 5 % de critique : à 0, son coup vaut toujours 4.
      combat.updateEnemyStats('a', enemy('a').stats.copyWith(critChance: 0));
      final before = hero().currentPv;
      runEnemyPhaseStart(combat);

      expect(
        [
          for (final action in combat.enemyActions())
            () {
              combat.resolveEnemyIntent(action.enemyId);
              return action.enemyId;
            }(),
        ],
        ['a'],
      );
      expect(before - hero().currentPv, 4);
      combat.endEnemyTurn();
      for (final id in bones.keys) {
        expect(boneOf(id).currentIntent, isNull);
      }
    });

    test("leurs PV et l'Armure des cotes suivent la courbe de PV du Roi", () {
      pose([theKing().copyWith(coefficient: 3, hpExponent: 1.5)]);
      fall();

      // 3 ^ 1,5 = 5,196 : 10, 12 et 14 PV, 5 d'Armure.
      expect([for (final e in state().enemies) e.stats.maxPv], [52, 62, 73]);
      for (var i = 0; i < 3; i++) {
        endTurn();
      }
      expect(enemy('R').stats.armure, 26);
    });
  });

  group('Le relevement', () {
    // M46 : le reste du tour de la chute, puis deux tours entiers ; le sablier
    // montre 2, 2, puis 1.
    for (final byPoison in [false, true]) {
      test(
          '🔒 releve apres deux tours entiers, tombe '
          '${byPoison ? 'en phase ennemie' : 'au tour du heros'} ; un os gele '
          "n'y change rien (M46)", () {
        pose([theKing()]);
        if (byPoison) {
          combat.updateEnemyStats(
            'R',
            enemy('R')
                .stats
                .addStatus(EffectResolver.createStatus('poison', 200, 1)!),
          );
        } else {
          fall();
          expect(fallen().turnsLeftOn(state().turnCount), 2);
        }

        endTurn();
        expect(state().turnCount, 2);
        expect(fallen().turnsLeftOn(state().turnCount), 2);
        for (final id in bones.keys) {
          combat.updateEnemyStats(
            boneOf(id).id,
            ChargeRules.pose(
              boneOf(id).stats,
              shippedChargeCatalog()['freeze']!,
              9,
              ChargeBearer.enemy,
            ),
          );
          expect(boneOf(id).skipsAction, isTrue);
        }

        endTurn();
        expect(state().turnCount, 3);
        expect(fallen().turnsLeftOn(state().turnCount), 1);

        endTurn();
        expect(species(), ['roi_test']);
        expect(state().fallen, isEmpty);
        expect(enemy('R').hasRisen, isTrue);
      });
    }

    test('les os debout partent, sans recompense ni declenchement ; la '
        'selection part avec eux, les voisins restent a leur place', () {
      pose([
        instance(slimeTest, id: 'a'),
        theKing(),
        instance(slimeTest, id: 'b'),
      ]);
      fall();
      breakBone('crane');
      endTurn();
      endTurn();
      combat.selectEnemy(boneOf('epee').id);
      endTurn();

      expect([for (final e in state().enemies) e.id], ['a', 'R', 'b']);
      expect(state().defeatedEnemies, isEmpty);
      expect(state().selectedEnemyId, isNull);
      expect(kills(), 0);
      expect(enemy('R').brokenPieces, ['crane']);
    });

    // M43, M44 : le crâne, la moitié de ses PV de retour ; les côtes, son
    // Armure ; l'épée, la moitié de ses coups.
    test('🔒 chaque os brise retire sa part, et elle seule ; sans epee, aucun '
        "coup ne garde l'ancien plancher", () {
      final costs = {
        '': (pv: 50, armor: 5, blows: [21, 7]),
        'crane': (pv: 25, armor: 5, blows: [21, 7]),
        'cotes': (pv: 50, armor: 0, blows: [21, 7]),
        // 10,5 et 3,5 : la demie vers le haut.
        'epee': (pv: 50, armor: 5, blows: [11, 4]),
      };
      for (final MapEntry(key: broken, value: cost) in costs.entries) {
        riseWithout([if (broken.isNotEmpty) broken]);
        final risen = enemy('R');
        expect(risen.stats.maxPv, 99, reason: broken);
        expect(risen.stats.currentPv, cost.pv, reason: broken);
        expect(risen.stats.armure, cost.armor, reason: broken);
        expect(blows(), cost.blows, reason: broken);
      }
    });

    test('la Puissance gagnee apres le relevement compte entiere ; la part '
        "suit l'attaque de l'acte", () {
      riseWithout(['epee']);
      combat.updateEnemyStats(
        'R',
        enemy('R')
            .stats
            .addStatus(EffectResolver.createStatus('might', 3, 9)!),
      );
      expect(blows(), [14, 7]);

      pose([
        CombatController.scaledEnemy(
          king,
          coefficient: 2,
          families: const EffectFamilyTable([
            EffectFamilyLine('damage', null, {'value': EffectFamily.attack}),
          ]),
        ).copyWith(id: 'R'),
      ]);
      fall();
      breakBone('epee');
      for (var i = 0; i < 3; i++) {
        endTurn();
      }
      expect(blows(), [21, 7]);
    });

    test("ses cotes entieres le recouvrent a la fin de chaque phase ennemie",
        () {
      riseWithout(const []);
      play(strike(5), target: 'R');
      expect(enemy('R').stats.armure, 0);

      endTurn();
      expect(enemy('R').stats.armure, 5);
      endTurn();
      expect(enemy('R').stats.armure, 5);
    });

    test('il revient sans statut, par la premiere intention de son cycle', () {
      pose([theKing()]);
      // Il est tombé en annonçant l'Estoc.
      endTurn();
      expect(enemy('R').currentIntent, same(king.intents[1]));
      combat.updateEnemyStats(
        'R',
        enemy('R')
            .stats
            .copyWith(armure: 30)
            .addStatus(EffectResolver.createStatus('weakness', 2, 9)!),
      );
      fall();
      for (var i = 0; i < 3; i++) {
        endTurn();
      }

      expect(enemy('R').stats.statuses, isEmpty);
      expect(enemy('R').stats.armure, 5);
      expect(enemy('R').currentIntent, same(king.intents.first));
      endTurn();
      expect(enemy('R').currentIntent, same(king.intents[1]));
    });

    test('releve sous un seuil, il passe sa phase comme par un coup', () {
      pose([
        theKing(
          kingOf(phases: [
            phaseTest(below: 60, intents: [attackIntent(9)]),
          ]),
        ),
      ]);
      fall();
      expect(fallen().enemy.phaseIndex, 0);
      for (var i = 0; i < 3; i++) {
        endTurn();
      }

      expect(enemy('R').phaseIndex, 1);
      expect(
        enemy('R').currentIntent,
        same(enemy('R').data.intents.first),
      );
      endTurn();
      expect(enemy('R').currentIntent?.lead.effect.value, 9);
    });

    test("ses petits l'attendent, et le comptent de nouveau", () {
      final leader = kingOf(
        intents: alphaTest.intents,
      ).withTraits(alphaTest.traits).withSummon(alphaTest.summon!);
      pose([
        theKing(leader),
        for (final id in ['r', 's']) instance(ratTest, id: id, summonerId: 'R'),
      ]);
      expect(enemy('R').livingSummons, 2);
      fall();
      play(strike(100), target: 's');
      for (var i = 0; i < 3; i++) {
        endTurn();
      }

      expect([for (final e in state().enemies) e.id], ['R', 'r']);
      expect(enemy('R').livingSummons, 1);
      expect(enemy('R').auraMight, 1);
    });
  });

  group('La fin du combat', () {
    void expectWonOnce() {
      expect(state().isCombatEnded, isTrue);
      expect(state().isVictory, isTrue);
      expect(state().enemies, isEmpty);
      expect(state().fallen, isEmpty);
      final defeated = state().defeatedEnemies.single;
      expect(defeated.id, 'R');
      expect(defeated.xpReward, 11);
      expect(defeated.goldReward, 5);
      expect(kills(), 1);
    }

    // M43, M49 : les trois brisés à temps, le combat est gagné aussitôt, et les
    // effets à la mort d'un ennemi partent une fois.
    test('🔒 les trois brises dans le tour de la chute : victoire aussitot, le '
        'Roi vaincu une seule fois', () {
      pose([theKing()]);
      fall();
      expect(state().isCombatEnded, isFalse);
      play(strike(100, target: CardTarget.allEnemies));

      expectWonOnce();
    });

    test('🔒 les trois brises, le dernier par le Feu du dernier tour : la '
        'victoire passe avant le relevement', () {
      pose([theKing()]);
      fall();
      breakBone('crane');
      endTurn();
      breakBone('epee');
      endTurn();
      final last = boneOf('cotes');
      combat.updateEnemyStats(
        last.id,
        ChargeRules.pose(
          last.stats.copyWith(currentPv: 1),
          shippedChargeCatalog()['burn']!,
          9,
          ChargeBearer.enemy,
        ),
      );
      expect(fallen().turnsLeftOn(state().turnCount), 1);
      endTurn();

      expectWonOnce();
    });

    // M44 : sa deuxième chute finit le combat.
    test('🔒 la seconde chute est la derniere', () {
      riseWithout(['crane', 'epee']);
      fall();

      expectWonOnce();
    });

    test('un autre ennemi vit encore : le Roi est vaincu, le combat continue',
        () {
      pose([theKing(), instance(slimeTest, id: 'a')]);
      fall();
      bones.keys.forEach(breakBone);

      expect(state().isCombatEnded, isFalse);
      expect(state().fallen, isEmpty);
      expect([for (final e in state().defeatedEnemies) e.id], ['R']);
      expect(kills(), 1);

      play(strike(100), target: 'a');
      expect(state().isVictory, isTrue);
      expect([for (final e in state().defeatedEnemies) e.id], ['R', 'a']);
      expect(kills(), 2);
    });

    test('« tout tuer » du debug finit le combat, gagner sans mort le vide',
        () {
      // Chaque run consomme la demande.
      final debug = container.read(debugRunProvider.notifier);
      debug.requestDebugRun();
      pose([theKing()]);
      DebugActions.killAllEnemies(container.read);
      expectWonOnce();

      debug.requestDebugRun();
      pose([theKing()]);
      fall();
      DebugActions.winCombat(container.read);
      expect(state().fallen, isEmpty);
    });
  });
}
