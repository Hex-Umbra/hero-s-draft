import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/journal/combat_tally.dart';
import 'package:roguelike_card_game/game/systems/journal/encounter_record.dart';
import 'package:roguelike_card_game/game/systems/pack_rules.dart';
import 'package:roguelike_card_game/game/systems/phase_rules.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/map_node.dart';

import 'enemy_phase_helper.dart';
import 'phase_fixtures.dart';
import 'shipped_data.dart';
import 'summon_fixtures.dart';

/// Le passage de la Mère des araignées (bestiaire, vague 10, A16, A17, A22 à
/// A27, B293, B297, B298, B311, B312), sur la Mère de test, jouée par le
/// contrôleur : la Ponte sautée, le Festin, la colère. Chaque nom de test
/// porte le numéro de son cas dans la table du lot.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const berserker = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );

  /// Compte les morts que le combat fête : 2 de Puissance chacune.
  const frenzy = PassiveData(
    id: 'frenzy',
    trigger: RelicTrigger.onEnemyKilled,
    effectType: 'frenzy',
    value: 2,
    duration: 1,
    draw: 1,
  );

  late ProviderContainer container;
  late RunController run;
  late CombatController combat;

  setUp(() {
    container = ProviderContainer(
      overrides: [shippedChargeOverride(), shippedEncounterRulesOverride()],
    );
    run = container.read(runProvider.notifier);
    combat = container.read(combatProvider.notifier);
    run.startNewRun(berserker, frenzy);
  });

  tearDown(() => container.dispose());

  /// La Mère, sa [step]e intention annoncée : 0 la Ponte, 1 la Toile.
  EnemyInstance mother({int step = 1}) {
    final entered = instance(mereTest, id: 'M');
    return entered.copyWith(
      currentIntent: mereTest.intents[step],
      intentStep: step + 1,
    );
  }

  EnemyInstance minion(
    String id, {
    EnemyData? data,
    int? pv,
    String? of = 'M',
  }) {
    final entered = combat.rollIntent(
      instance(data ?? ecloseTest, id: id, summonerId: of),
    );
    return pv == null
        ? entered
        : entered.copyWith(stats: entered.stats.copyWith(currentPv: pv));
  }

  void pose(List<EnemyInstance> enemies) =>
      combat.state = CombatState(enemies: PackRules.refresh(enemies));

  List<EnemyInstance> board() => combat.currentState.enemies;
  List<String> ids() => [for (final e in board()) e.id];
  EnemyInstance byId(String id) => board().singleWhere((e) => e.id == id);
  EnemyInstance m() => byId('M');
  String? announced() => m().currentIntent?.nameFr;
  int heroPv() => run.currentState.heroStats.currentPv;

  void setPv(String id, int pv) =>
      combat.updateEnemyStats(id, byId(id).stats.copyWith(currentPv: pv));

  /// Le héros tue [id] : ses PV tombent, le nettoyage passe.
  void kill(String id) {
    setPv(id, 0);
    combat.cleanDeadEnemies();
  }

  void charge(String id, String chargeId, int points) =>
      combat.updateEnemyStats(
        id,
        ChargeRules.pose(
          byId(id).stats,
          shippedChargeCatalog()[chargeId]!,
          points,
          ChargeRules.bearerOf(byId(id)),
        ),
      );

  void freeze(String id) {
    charge(id, 'freeze', 6);
    expect(byId(id).skipsAction, isTrue, reason: id);
  }

  /// Une phase ennemie entière, puis l'annonce du tour d'après ; rend les ids
  /// de ceux qui y ont agi.
  List<String> playTurn() {
    final acted = <String>[];
    runEnemyPhaseStart(combat);
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
      acted.add(action.enemyId);
    }
    combat.endEnemyTurn();
    return acted;
  }

  /// La Mère sous 50 % à côté de [minions], l'ouverture du Festin annoncée.
  void feastAnnounced(List<EnemyInstance> minions, {int pv = 90}) {
    pose([mother(), ...minions]);
    setPv('M', pv);
    playTurn();
    expect(announced(), 'Festin');
    expect(m().phaseIndex, 1);
  }

  void playZone(int damage) {
    final zone = CardInstance(
      data: CardData(
        id: 'zone_test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target: CardTarget.allEnemies,
        effects: [CardEffect(type: 'damage', value: damage)],
      ),
    );
    container.read(deckProvider.notifier).state =
        container.read(deckProvider).copyWith(hand: [zone]);
    combat.applyPlayerCardPlay(zone);
  }

  group('1. Le passage', () {
    test('1a un petit vivant : l annoncee se joue, Festin, puis Ponte', () {
      pose([mother(), minion('a')]);
      setPv('M', 90);

      expect(m().phaseIndex, 1);
      expect(announced(), 'Toile');
      final before = heroPv();

      playTurn();
      expect(heroPv(), lessThan(before));
      expect(announced(), 'Festin');
      expect(m().intentTargetId, 'a');
      expect(m().effectiveIntent!.lead.effect.value, 24);

      expect(playTurn(), ['M']);
      expect(ids(), ['M']);
      expect(m().stats.currentPv, 90 + 24);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');
    });

    test('1b aucun : l annoncee, Morsure furieuse, puis Ponte', () {
      pose([mother()]);
      setPv('M', 90);

      expect(m().phaseIndex, 2);
      expect(announced(), 'Toile');
      playTurn();
      expect(announced(), 'Morsure furieuse');
      final before = heroPv();
      playTurn();
      expect(before - heroPv(), 24);
      expect(announced(), 'Ponte');
    });

    test('1c a 50 % pile, rien ne passe', () {
      pose([mother(), minion('a')]);
      setPv('M', 100);
      expect(m().phaseIndex, 0);
      playTurn();
      expect(announced(), 'Morsure');
    });
  });

  group('2. Entre le passage et l annonce', () {
    test('2a le dernier petit meurt : la colere', () {
      pose([mother(), minion('a')]);
      setPv('M', 90);
      kill('a');

      expect(m().phaseIndex, 2);
      expect(announced(), 'Toile');
      playTurn();
      expect(announced(), 'Morsure furieuse');
    });

    test('2b il en reste un : la faim', () {
      pose([mother(), minion('a'), minion('b')]);
      setPv('M', 90);
      kill('a');

      expect(m().phaseIndex, 1);
      playTurn();
      expect(announced(), 'Festin');
      expect(m().intentTargetId, 'b');
    });

    test('2c le dernier petit meurt par le Feu de la phase : la colere', () {
      pose([mother(), minion('a', pv: 1)]);
      setPv('M', 90);
      charge('a', 'burn', 3);
      playTurn();
      expect(ids(), ['M']);
      expect(m().phaseIndex, 2);
      expect(announced(), 'Morsure furieuse');
    });

    test('2d la Ponte annoncee au passage pond en pleine colere, qui reste',
        () {
      pose([mother(step: 0)]);
      setPv('M', 90);
      expect(m().phaseIndex, 2);

      playTurn();
      expect(board(), hasLength(2));
      expect(m().phaseIndex, 2);
      expect(announced(), 'Morsure furieuse');
    });

    test('2e la faim cede, puis la Ponte annoncee pond : la colere reste', () {
      pose([mother(step: 0), minion('a')]);
      setPv('M', 90);
      kill('a');

      playTurn();
      expect(board(), hasLength(2));
      expect(m().phaseIndex, 2);
      expect(announced(), 'Morsure furieuse');
    });
  });

  test('2f remontee au-dessus du seuil entre les deux, elle cede quand meme',
      () {
    pose([mother(), minion('a')]);
    setPv('M', 90);
    setPv('M', 150);
    kill('a');
    expect(m().phaseIndex, 2);
  });

  group('3. Le Festin annonce', () {
    test('3a la proie meurt, un autre vit : mange, aux PV qu il a', () {
      feastAnnounced([
        minion('b', data: oeufTest, pv: 40),
        minion('a'),
      ]);
      expect(m().intentTargetId, 'a');
      kill('a');

      expect(m().intentTargetId, 'b');
      setPv('b', 35);
      expect(m().effectiveIntent!.lead.effect.value, 35);
      playTurn();
      expect(ids(), ['M']);
      expect(m().stats.currentPv, 90 + 35);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');
    });

    test('3b tous meurent par une carte : tour perdu, colere', () {
      feastAnnounced([minion('a'), minion('b')]);
      kill('a');
      kill('b');

      // La colere attend qu elle agisse (A26, B312).
      expect(m().phaseIndex, 1);
      expect(m().intentTargetId, isNull);
      expect(m().effectiveIntent!.lead.effect.value, 0);

      final before = heroPv();
      runEnemyPhaseStart(combat);
      expect(m().phaseIndex, 1);
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
      }
      expect(m().phaseIndex, 2);
      combat.endEnemyTurn();

      expect(heroPv(), before);
      expect(m().stats.currentPv, 90);
      expect(announced(), 'Morsure furieuse');
      playTurn();
      expect(before - heroPv(), 24);
      expect(announced(), 'Ponte');
    });

    test('3c tous meurent par le Feu de la phase : tour perdu, colere', () {
      feastAnnounced([minion('a', pv: 1)]);
      charge('a', 'burn', 3);
      final before = heroPv();
      expect(playTurn(), ['M']);
      expect(heroPv(), before);
      expect(m().phaseIndex, 2);
      expect(announced(), 'Morsure furieuse');
    });

    test('3d tous meurent par le Poison de la phase : tour perdu, colere', () {
      feastAnnounced([minion('a', pv: 1)]);
      combat.updateEnemyStats(
        'a',
        byId('a').stats.addStatus(EffectResolver.createStatus('poison', 5, 3)!),
      );
      playTurn();
      expect(m().stats.currentPv, 90);
      expect(m().phaseIndex, 2);
      expect(announced(), 'Morsure furieuse');
    });

    test('3e la proie annoncee reste, meme si un autre frappe plus fort', () {
      feastAnnounced([
        minion('a'),
        minion('b', data: oeufTest),
      ]);
      combat.updateEnemy(byId('b').copyWith(data: ogreTest, phaseIndex: 0));
      playTurn();
      expect(ids(), ['M', 'b']);
    });

    test('3f la Mere meurt avant son repas : la proie vit, et agit', () {
      feastAnnounced([minion('a')]);
      kill('M');
      expect(ids(), ['a']);
      expect(combat.currentState.isCombatEnded, isFalse);

      expect(playTurn(), ['a']);
      expect(ids(), ['a']);
    });
  });

  group('4. Gelee au tour du Festin', () {
    test('4a petit vivant : ni repas ni colere, puis Ponte', () {
      feastAnnounced([minion('a')]);
      freeze('M');
      playTurn();
      expect(ids(), ['M', 'a']);
      expect(m().stats.currentPv, 90);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');
    });

    test('4b ses derniers petits morts : ni repas ni colere, puis Ponte', () {
      feastAnnounced([minion('a')]);
      freeze('M');
      kill('a');
      playTurn();
      expect(m().stats.currentPv, 90);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');

      // Elle ne s est pas mise en colere : elle ne s y met plus.
      playTurn();
      for (final id in ids()..remove('M')) {
        kill(id);
      }
      playTurn();
      expect(m().phaseIndex, 1);
    });

    test('4c morts par le Feu de la phase : le Gel l emporte aussi', () {
      feastAnnounced([minion('a', pv: 1)]);
      freeze('M');
      charge('a', 'burn', 3);
      playTurn();
      expect(ids(), ['M']);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');
    });

    test('4d gelee au tour d avant : l annoncee est perdue, le Festin vient',
        () {
      pose([mother(), minion('a')]);
      setPv('M', 90);
      freeze('M');
      playTurn();
      expect(announced(), 'Festin');
    });
  });

  group('5. Une carte de zone franchit le seuil et tue le dernier petit', () {
    for (final (label, order) in [
      ('la Mere d abord', ['M', 'a']),
      ('le petit d abord', ['a', 'M']),
    ]) {
      for (final (step, named) in [(0, 'la Ponte'), (1, 'la Toile')]) {
        test('5 $label, $named annoncee : la colere, un seul passage', () {
          final enemies = {
            'M': mother(step: step),
            'a': minion('a', pv: 10),
          };
          pose([for (final id in order) enemies[id]!]);
          setPv('M', 105);

          playZone(10);

          expect(ids(), ['M']);
          expect(m().phaseIndex, 2);
          // L ecran, qui retient l etat jusqu a l impact, passe de la racine a
          // la colere : un seul cri.
          expect(PhaseRules.shownPhase(shown: 0, applied: m()), 2);
          playTurn();
          expect(announced(), 'Morsure furieuse');
        });
      }
    }

    test('5 un petit a 0 PV, pas encore nettoye, ne compte plus : la colere '
        'd emblee, sans passer par la faim', () {
      pose([mother(), minion('a')]);
      setPv('a', 0);
      setPv('M', 90);
      expect(m().phaseIndex, 2);

      // Le Feu de la Mere : la meme vague la fait passer et tue le petit.
      pose([mother(), minion('a', pv: 1)]);
      setPv('M', 101);
      charge('M', 'burn', 3);
      combat.startEnemyTurn();
      expect(byId('a').stats.currentPv, 0);
      expect(m().phaseIndex, 2);
    });

    test('5 le petit survit : la faim, dans les deux ordres', () {
      for (final order in [
        ['M', 'a'],
        ['a', 'M'],
      ]) {
        final enemies = {'M': mother(), 'a': minion('a')};
        pose([for (final id in order) enemies[id]!]);
        setPv('M', 105);
        playZone(10);
        expect(m().phaseIndex, 1, reason: '$order');
        playTurn();
        expect(announced(), 'Festin', reason: '$order');
      }
    });
  });

  group('6. Qui se mange', () {
    for (final (label, order) in [
      ('apres la Mere', ['M', 'E']),
      ('avant la Mere', ['E', 'M']),
    ]) {
      for (final frozen in [false, true]) {
        test(
            '6a l oeuf a son dernier tour, $label'
            '${frozen ? ', gele' : ''} : mange avant d eclore', () {
          final egg = minion('E', data: oeufTest);
          final enemies = {'M': mother(), 'E': egg};
          pose([for (final id in order) enemies[id]!]);
          setPv('M', 90);
          playTurn();
          expect(byId('E').turnsToHatch, 1);
          expect(m().intentTargetId, 'E');
          if (frozen) freeze('E');

          playTurn();
          expect(ids(), ['M']);
          expect(m().stats.currentPv, 190);
        });
      }
    }

    test('6b un petit gele se mange', () {
      feastAnnounced([minion('a')]);
      freeze('a');
      playTurn();
      expect(ids(), ['M']);
      expect(m().stats.currentPv, 114);
    });

    test('6c ni une orpheline, ni le petit d un autre, ni un voisin : '
        'sans petit a elle, la colere', () {
      pose([
        mother(),
        minion('orpheline', of: 'partie'),
        minion('autre', of: 'S'),
        minion('voisin', of: null),
        instance(summonerTest, id: 'S'),
      ]);
      setPv('M', 90);
      expect(m().phaseIndex, 2);
    });

    test('6d a cote d eux, son petit seul est vise ; lui mort, aucun', () {
      feastAnnounced([
        minion('orpheline', data: ogreTest, of: 'partie'),
        minion('autre', data: ogreTest, of: 'S'),
        minion('voisin', data: ogreTest, of: null),
        instance(summonerTest, id: 'S'),
        minion('a', data: oeufTest),
      ]);
      expect(m().intentTargetId, 'a');
      kill('a');
      expect(m().intentTargetId, isNull);
      playTurn();
      expect(ids(), containsAll(['orpheline', 'autre', 'voisin']));
      expect(m().phaseIndex, 2);
    });

    test('6e le plus fort ; a force egale, le plus a gauche', () {
      feastAnnounced([
        minion('E', data: oeufTest),
        minion('F', data: oeufTest),
      ]);
      expect(m().intentTargetId, 'E');

      feastAnnounced([
        minion('E', data: oeufTest),
        minion('a'),
      ]);
      expect(m().intentTargetId, 'a');
    });
  });

  test('6f l oeuf qui eclot au tour de l annonce reste son petit : eclos, il '
      'est vise et mange', () {
    final egg = minion('E', data: oeufTest).copyWith(turnsPlayed: 1);
    feastAnnounced([egg]);
    expect(byId('E').data.id, ecloseTest.id);
    expect(m().intentTargetId, 'E');
    expect(m().effectiveIntent!.lead.effect.value, eclosion.maxHp);
    playTurn();
    expect(ids(), ['M']);
    expect(m().stats.currentPv, 90 + eclosion.maxHp);
  });

  group('7. Le repas', () {
    test('7a borne aux PV max, il ne ramene pas la phase', () {
      feastAnnounced([minion('a', data: oeufTest, pv: 100)]);
      setPv('M', 150);
      playTurn();
      expect(m().stats.currentPv, 200);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');

      // Retombee sous le seuil, elle ne repasse rien : le cycle continue.
      setPv('M', 90);
      expect(m().phaseIndex, 1);
      expect(announced(), 'Ponte');
      playTurn();
      expect(announced(), 'Toile');
    });

    test('7b la proie ne rapporte rien, et la meute se recompte', () {
      feastAnnounced([minion('a'), minion('b')]);
      expect(m().livingSummons, 2);
      combat.selectEnemy('a');
      runEnemyPhaseStart(combat);
      combat.resolveEnemyIntent('M');

      expect(ids(), ['M', 'b']);
      expect(m().livingSummons, 1);
      expect(combat.currentState.defeatedEnemies, isEmpty);
      expect(combat.currentState.isCombatEnded, isFalse);
      expect(combat.currentState.selectedEnemyId, isNull);
      expect(run.currentState.heroStats.statuses, isEmpty);
      // Repue, elle ne montre plus de proie jusqu a son annonce suivante.
      expect(m().intentTargetId, isNull);
    });

    test('7c la proie qui suit la Mere n agit pas', () {
      feastAnnounced([minion('a')]);
      final before = heroPv();
      expect(playTurn(), ['M']);
      expect(heroPv(), before);
    });

    test('7d un petit avant elle agit, puis se fait manger', () {
      pose([minion('a'), mother()]);
      setPv('M', 90);
      playTurn();
      expect(playTurn(), ['a', 'M']);
      expect(ids(), ['M']);
    });

    test('7e au journal, la proie n est pas un degat du heros', () {
      feastAnnounced([minion('a')]);
      setPv('a', 20);
      final tally = CombatTally(
        const EncounterRecord(
          nodeType: MapNodeType.boss,
          coefficient: 1,
          reward: 0,
          places: 1,
          enemies: [],
        ),
        playerPower: 1,
        expectedPower: 1,
      )..start(enemyHpStart: 224, heroHpStart: 500, heroMaxHp: 500);
      final subscription = container.listen(combatProvider, (before, after) {
        tally.observeEnemies(
          before!.enemies,
          after.enemies,
          phaseChanged: before.turnPhase != after.turnPhase,
        );
      });
      addTearDown(subscription.close);

      playTurn();

      expect(ids(), ['M']);
      final fields = tally.endFields(victory: false, hpEnd: 1, rewards: null);
      expect(fields['heroDealt'], 0);
    });

    test('7f une seule fois par combat', () {
      feastAnnounced([minion('a')]);
      playTurn();
      final names = <String?>[];
      for (var turn = 0; turn < 8; turn++) {
        names.add(announced());
        playTurn();
      }
      expect(names, isNot(contains('Festin')));
      expect(names, isNot(contains('Morsure furieuse')));
      expect(names.take(3), ['Ponte', 'Toile', 'Morsure']);
    });

    test('7g la colere non plus ne s ouvre qu une fois', () {
      pose([mother()]);
      setPv('M', 90);
      playTurn();
      playTurn();
      final names = <String?>[];
      for (var turn = 0; turn < 8; turn++) {
        names.add(announced());
        playTurn();
      }
      expect(names, isNot(contains('Morsure furieuse')));
    });
  });

  group('8. La Ponte sautee', () {
    /// La Mère, sa Morsure annoncée : la Ponte vient ensuite.
    EnemyInstance beforeLaying() =>
        mother(step: 2).copyWith(intentStep: 0);

    test('8a deux petits : elle passe a la Toile', () {
      pose([
        beforeLaying(),
        minion('a'),
        minion('E', data: oeufTest),
      ]);
      playTurn();
      expect(announced(), 'Toile');
      playTurn();
      expect(announced(), 'Morsure');
    });

    test('8b un seul : la Ponte part', () {
      pose([beforeLaying(), minion('a')]);
      playTurn();
      expect(announced(), 'Ponte');
      playTurn();
      expect(board(), hasLength(3));
      expect(announced(), 'Toile');
    });

    test('8c de deux petits, un Festin en laisse un : la Ponte part', () {
      feastAnnounced([minion('a'), minion('b')]);
      playTurn();
      expect(ids(), ['M', 'b']);
      expect(announced(), 'Ponte');
      playTurn();
      expect(board(), hasLength(3));
    });

    test('8d annoncee, puis plus possible : elle se joue a vide', () {
      pose([mother(step: 0), minion('a'), minion('b')]);
      playTurn();
      expect(board(), hasLength(3));
      expect(announced(), 'Toile');
    });

    test('8e gelee au Festin avec deux petits : la Ponte est sautee', () {
      feastAnnounced([minion('a'), minion('b')]);
      freeze('M');
      playTurn();
      expect(announced(), 'Toile');
    });
  });
}
