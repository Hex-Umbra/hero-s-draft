import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/guard_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/charge_track.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_action.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';

import 'enemy_phase_helper.dart';
import 'intent_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Le bouclier, le coup arrêté et l'étourdissement (biomes, vague 6, W14 à W17).
/// Le gardé de test, « G », a 100 PV et trois coups, 4, 5 et 6 ; sous 80 puis
/// 60 %, un coup s'arrête et l'étourdit un tour, le pas du cycle gardé.
void main() {
  const hero = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );

  Map<String, dynamic> blow(int value) => {
        'effects': [
          {'type': 'damage', 'value': value, 'target': 'hero'},
        ],
      };

  Map<String, dynamic> guardedJson({
    int? stun,
    bool guarded = true,
    Map<String, dynamic> phase = const {'stopsBlow': true, 'stun': 1},
  }) =>
      {
        'id': 'garde_test',
        'maxHp': 100,
        'baseDamage': 1,
        'spritePath': 'garde_test.png',
        'shadowPath': 'garde_test_shadow.png',
        'stun': ?stun,
        if (guarded)
          'traits': [
            {'type': 'guarded'},
          ],
        'intents': [blow(4), blow(5), blow(6)],
        'phases': [
          for (final below in [80, 60])
            {
              'below': below,
              'keepStep': true,
              ...phase,
              'intents': [blow(4), blow(5), blow(6)],
            },
        ],
      };

  late ProviderContainer container;
  late CombatController combat;
  late RunController run;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    combat = container.read(combatProvider.notifier);
    run = container.read(runProvider.notifier)..startNewRun(hero);
  });
  tearDown(() => container.dispose());

  ChargeData charge(String id) => shippedChargeCatalog()[id]!;
  int blast() => ChargeTrack.start(charge('burn'), ChargeBearer.enemy).threshold;

  EnemyInstance guardian({int? stun, bool guarded = true}) => instance(
        EnemyData.fromJson(guardedJson(stun: stun, guarded: guarded)),
        id: 'G',
      );

  EnemyInstance foe(
    String id, {
    int pv = 50,
    List<EnemyIntent>? intents,
    EnemyData? data,
  }) {
    final built = instance(
      data ??
          EnemyData(
            id: 'autre_test',
            maxHp: 50,
            baseDamage: 1,
            spritePath: '',
            intents: intents ?? [attackIntent(1)],
          ),
      id: id,
    );
    return built.copyWith(stats: built.stats.copyWith(currentPv: pv));
  }

  void fight(
    List<EnemyInstance> enemies, {
    List<EnemyInstance> reserve = const [],
  }) =>
      combat.state = CombatState(
        enemies: [
          for (final enemy in enemies) combat.rollIntent(enemy, board: enemies),
        ],
        pendingEnemies: reserve,
        selectedEnemyId: 'G',
      );

  EnemyInstance byId(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  EnemyInstance guarded() => byId('G');
  int pv() => guarded().stats.currentPv;
  int announced() => guarded().currentIntent!.lead.effect.value;
  int heroPv() => run.currentState.heroStats.currentPv;

  void change(String id, EntityStats Function(EntityStats) edit) =>
      combat.updateEnemyStats(id, edit(byId(id).stats));
  void kill(String id) => change(id, (s) => s.copyWith(currentPv: 0));
  void status(String id, String statusId, int value, int turns) => change(
        id,
        (s) => s.addStatus(
          EffectResolver.createStatus(statusId, value, turns)!,
        ),
      );
  void pose(String id, String chargeId, int points) => change(
        id,
        (s) =>
            ChargeRules.pose(s, charge(chargeId), points, ChargeBearer.enemy),
      );

  void play(
    int value, {
    int hits = 1,
    CardTarget target = CardTarget.singleEnemy,
    List<String> runes = const [],
  }) {
    final card = CardInstance(
      data: CardData(
        id: 'coup_test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: target,
        effects: [CardEffect(type: 'damage', value: value, hits: hits)],
      ),
      forgeUpgrades: runes,
    );
    container.read(deckProvider.notifier).state =
        container.read(deckProvider).copyWith(hand: [card]);
    combat.applyPlayerCardPlay(card);
  }

  void enemyTurn() {
    runEnemyPhase(combat);
    combat.endEnemyTurn();
  }

  group('W14, la donnee', () {
    test('le trait, la phase et la racine se relisent, et survivent aux copies',
        () {
      final data = EnemyData.fromJson(guardedJson(stun: 2));
      expect(data.stun, 2);
      expect(data.bearsGuard, isTrue);
      expect(data.traits.single.toJson(), {'type': 'guarded'});
      expect(data.phases.first.stopsBlow, isTrue);
      expect(data.phases.first.stun, 1);
      final written = data.phases.first.toJson();
      expect((written['stopsBlow'], written['stun']), (true, 1));
      expect(data.withTraits(const []).stun, 2);
    });

    test('les fautes', () {
      void refuses(Map<String, dynamic> json, String key) => expect(
            () => EnemyData.fromJson(json),
            throwsA(
              isA<FormatException>()
                  .having((e) => e.message, 'message', contains(key)),
            ),
          );
      refuses(guardedJson(stun: 0), '`stun`');
      refuses(guardedJson(phase: {'stun': 'un'}), '`stun`');
      refuses(guardedJson(phase: {'stopsBlow': 1}), '`stopsBlow`');
      expect(
        () => EnemyTrait.fromJson({'type': 'guarded', 'value': 1}),
        throwsFormatException,
      );
    });

    test('un boss n admet une phase muette que si elle l etourdit', () {
      Map<String, dynamic> boss(Map<String, dynamic> phase) => {
            ...guardedJson(phase: phase),
            'boss': 'lieu',
            'headPath': 'tete.png',
          };
      expect(EnemyData.fromJson(boss({'stun': 1})).phases, hasLength(2));
      expect(() => EnemyData.fromJson(boss({})), throwsFormatException);
    });
  });

  group('W15, le bouclier', () {
    test('rien ne blesse un porteur garde : carte, Feu, Poison, marque', () {
      fight([guardian(), foe('B')]);
      play(30, hits: 2);
      expect(pv(), 100);
      expect(guarded().stats.shelteredHits, 2);

      pose('G', 'burn', blast());
      status('G', 'poison', 6, 3);
      status('G', 'mark', 20, 1);
      runEnemyPhase(combat);
      combat.closeEnemyPhase();
      expect(pv(), 100);
      expect(guarded().stats.shelteredHits, 5);
    });

    test('sans le trait, un voisin ne garde personne', () {
      fight([guardian(guarded: false), foe('B')]);
      play(10);
      expect(pv(), 90);
    });

    test('la garde tombe avec le dernier autre, pas avant', () {
      fight([guardian(), foe('B'), foe('C')]);
      expect(guarded().isSheltered, isTrue);
      kill('B');
      combat.cleanDeadEnemies();
      expect(guarded().isSheltered, isTrue);
      kill('C');
      expect(guarded().isSheltered, isTrue, reason: 'le corps garde encore');
      combat.cleanDeadEnemies();
      expect(guarded().isSheltered, isFalse);
      play(10);
      expect(pv(), 90);
    });

    test('une zone qui tue le dernier autre ne blesse pas le porteur', () {
      fight([foe('B', pv: 5), guardian()]);
      play(10, hits: 2, target: CardTarget.allEnemies);
      expect(combat.currentState.enemies.single.id, 'G');
      expect(pv(), 100);
      expect(guarded().isSheltered, isFalse);
    });

    test('la reserve garde aussi', () {
      fight([guardian()], reserve: [foe('B')]);
      expect(guarded().isSheltered, isTrue);
    });

    test('un ennemi tombe qui va se relever garde encore', () {
      final king = EnemyData.fromJson({
        'id': 'roi_test',
        'maxHp': 40,
        'baseDamage': 1,
        'spritePath': 'roi_test.png',
        'shadowPath': 'roi_test_shadow.png',
        'intents': [blow(1)],
        'collapse': {
          'afterTurns': 2,
          'share': 50,
          'pieces': [
            {
              'enemyId': 'os_test',
              'armor': 1,
              'broken_fr': 'Brisé',
              'broken_en': 'Broken',
            },
          ],
          'rise_fr': 'Debout',
          'rise_en': 'Up',
          'defeat_fr': 'Vaincu',
          'defeat_en': 'Defeated',
        },
      }).withEntrants({
        'os_test': const EnemyData(
          id: 'os_test',
          maxHp: 5,
          baseDamage: 0,
          spritePath: '',
          summonedOnly: true,
        ),
      });
      fight([guardian(), foe('B', data: king)]);
      kill('B');
      combat.cleanDeadEnemies();
      final fallen = combat.currentState;
      expect(fallen.divided, hasLength(1));
      final alone = fallen.copyWith(
        enemies: [guarded().copyWith(isGuarded: false)],
      );
      expect(alone.pendingEnemies, isEmpty);
      expect(GuardRules.settle(alone).enemies.single.isGuarded, isTrue);
      expect(
        GuardRules.settle(alone.copyWith(divided: const []))
            .enemies
            .single
            .isGuarded,
        isFalse,
      );
    });
  });

  group('W15 bis, aucune aide', () {
    EnemyIntent help(Map<String, dynamic> effect) =>
        EnemyIntent.fromJson({'effects': [effect]});

    test('jamais la cible d un soin ni d une Puissance', () {
      for (final effect in [
        {
          'type': 'heal',
          'value': 10,
          'target': 'ally',
          'select': {'rule': 'most_wounded'},
        },
        {
          'type': 'apply_status',
          'statusId': 'might',
          'value': 3,
          'duration': 99,
          'target': 'ally',
          'select': {'rule': 'strongest'},
        },
      ]) {
        final wounded = guardian();
        fight([
          wounded.copyWith(stats: wounded.stats.copyWith(currentPv: 90)),
          foe('S', intents: [help(effect)]),
        ]);
        expect(byId('S').intentTargetId, isNull);
        combat.resolveEnemyIntent('S');
        expect(pv(), 90);
        expect(guarded().stats.statuses, isEmpty);
      }
    });

    test('ni d une Armure de groupe, que son voisin prend', () {
      fight([
        guardian(),
        foe(
          'S',
          intents: [
            help({'type': 'armor', 'value': 8, 'target': 'allies'}),
          ],
        ),
        foe('B'),
      ]);
      combat.resolveEnemyIntent('S');
      expect(guarded().stats.armure, 0);
      expect(byId('B').stats.armure, 8);
    });

    test('ni annoncee : une Armure de groupe ne marque que son voisin', () {
      fight([
        guardian(),
        foe(
          'S',
          intents: [
            help({'type': 'armor', 'value': 8, 'target': 'allies'}),
          ],
        ),
        foe('B'),
      ]);
      final board = combat.currentState.enemies;
      expect(IntentPips.supportMarks(guarded(), board), isEmpty);
      expect(IntentPips.supportMarks(byId('B'), board), hasLength(1));
    });

    test('un has_others seul avec lui n attend plus personne', () {
      fight([
        guardian(),
        foe(
          'S',
          intents: [
            EnemyIntent.fromJson({
              'skipUnless': 'has_others',
              'effects': [
                {'type': 'armor', 'value': 8, 'target': 'allies'},
              ],
            }),
            attackIntent(3),
          ],
        ),
        foe('B'),
      ]);
      expect(byId('S').currentIntent!.lead.effect.type, 'armor');
      kill('B');
      expect(byId('S').currentIntent!.lead.effect.type, 'armor');
      combat.cleanDeadEnemies();
      expect(byId('S').currentIntent!.lead.effect.type, 'damage');
    });
  });

  group('W16, le coup qui s arrete', () {
    test('au seuil, et n en franchit jamais deux', () {
      fight([guardian()]);
      play(500);
      expect((pv(), guarded().phaseIndex), (79, 1));
      play(500);
      expect((pv(), guarded().phaseIndex), (59, 2));
      play(500);
      expect(combat.currentState.isVictory, isTrue,
          reason: 'sous le dernier seuil, plus de plancher');
    });

    test('le surplus ne compte pas dans les degats infliges', () {
      fight([guardian()]);
      play(500);
      expect(combat.currentState.damageDealt, 21);
    });

    test('contre le Feu, le Poison et les marques', () {
      for (final hurt in <void Function()>[
        () {
          change('G', (s) => s.copyWith(currentPv: 81));
          pose('G', 'burn', blast());
        },
        () => status('G', 'poison', 90, 2),
        () => status('G', 'mark', 90, 1),
      ]) {
        fight([guardian()]);
        hurt();
        runEnemyPhase(combat);
        combat.closeEnemyPhase();
        expect((pv(), guarded().phaseIndex), (79, 1));
      }
    });

    test('le second coup d une carte trouve le bouclier', () {
      final caller = guardedJson();
      ((caller['phases'] as List).first as Map<String, dynamic>)['onEnter'] = [
        {'enemyId': slimeTest.id, 'maxHp': 9, 'attack': 2},
      ];
      final bearer = instance(
        EnemyData.fromJson(caller).withEntrants({slimeTest.id: slimeTest}),
        id: 'G',
      );
      fight([bearer]);
      play(30, hits: 3);
      expect(combat.currentState.enemies, hasLength(2));
      expect(pv(), 79);
      expect(guarded().stats.shelteredHits, 2);
    });

    test('sans la cle, un coup traverse', () {
      fight([
        instance(EnemyData.fromJson(guardedJson(phase: const {})), id: 'G'),
      ]);
      play(50);
      expect((pv(), guarded().phaseIndex), (50, 2));
    });
  });

  group('W17, l etourdissement', () {
    test('il passe son tour, le depense, puis annonce le coup coupe', () {
      fight([guardian()]);
      enemyTurn();
      expect(announced(), 5);

      play(30);
      expect(guarded().isStunned, isTrue);
      expect(guarded().losesAction, isTrue);
      expect(announced(), 5);
      final before = heroPv();
      runEnemyPhaseStart(combat);
      final cues = <EnemyActionCue>[];
      for (final action in combat.enemyActions()) {
        cues.add(action.cue);
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(cues, [EnemyActionCue.stunned]);
      expect(cues.single.isSilent, isTrue);
      combat.endEnemyTurn();
      expect(heroPv(), before);
      expect(guarded().isStunned, isFalse);
      expect(announced(), 5);

      enemyTurn();
      expect(heroPv(), before - 5);
      expect(announced(), 6);
    });

    test('le porteur entre etourdi des tours de sa racine', () {
      fight([guardian(stun: 2)]);
      final before = heroPv();
      enemyTurn();
      expect(guarded().stunTurns, 1);
      enemyTurn();
      expect((guarded().stunTurns, heroPv(), announced()), (0, before, 4));
      enemyTurn();
      expect(heroPv(), before - 4);
    });

    test('etourdi et gele : un tour chacun, l etourdissement d abord', () {
      fight([guardian(stun: 1)]);
      pose(
        'G',
        'freeze',
        ChargeTrack.start(charge('freeze'), ChargeBearer.enemy).threshold,
      );
      expect(guarded().skipsAction, isTrue);
      final before = heroPv();
      enemyTurn();
      expect((guarded().isStunned, guarded().skipsAction), (false, true));
      enemyTurn();
      expect((guarded().skipsAction, heroPv()), (false, before));
      enemyTurn();
      expect(heroPv(), lessThan(before));
    });

    test('etourdi par une marque a la fermeture, il a joue et tire la suite',
        () {
      fight([guardian()]);
      status('G', 'mark', 30, 1);
      final before = heroPv();
      enemyTurn();
      expect(heroPv(), before - 4);
      expect((guarded().isStunned, announced()), (true, 5));
    });
  });
}
