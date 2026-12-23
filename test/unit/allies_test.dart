import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/deck_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';
import 'package:roguelike_card_game/game/systems/support_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/card_instance.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

import 'enemy_phase_helper.dart';
import 'shipped_data.dart';

/// Aider tous les autres (biomes, vague 4, F6, F7) : la cible `allies`, et
/// `has_others`, qui saute l'intention de qui est seul. Le Veilleur de test
/// couvre les autres de 8, puis frappe de 5, puis de 7.
void main() {
  const hero = HeroData(
    id: 'berserker',
    classCard: 'berserker.png',
    maxHp: 500,
    maxMana: 3,
  );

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

  Map<String, dynamic> blow(int value) =>
      {'type': 'damage', 'value': value, 'target': 'hero'};
  Map<String, dynamic> cover(int value) =>
      {'type': 'armor', 'value': value, 'target': 'allies'};
  Map<String, dynamic> rouse(int value, {bool fixed = false}) => {
        'type': 'apply_status',
        'value': value,
        'statusId': 'might',
        'duration': 99,
        if (fixed) 'fixed': true,
        'target': 'allies',
      };
  Map<String, dynamic> intent(
    Map<String, dynamic> effect, {
    String? skipUnless,
    String? when,
  }) =>
      {
        'when': ?when,
        'skipUnless': ?skipUnless,
        'effects': [effect],
      };
  final coverIfOthers = intent(cover(8), skipUnless: 'has_others');

  Map<String, dynamic> enemyJson(
    String id,
    List<Map<String, dynamic>> intents, {
    int maxHp = 100,
    Map<String, dynamic> more = const {},
  }) =>
      {
        'id': id,
        'name_fr': id,
        'name_en': id,
        'maxHp': maxHp,
        'baseDamage': 1,
        'spritePath': '$id.png',
        'shadowPath': '${id}_shadow.png',
        'intents': intents,
        ...more,
      };
  EnemyData enemy(
    String id,
    List<Map<String, dynamic>> intents, {
    int maxHp = 100,
  }) =>
      EnemyData.fromJson(enemyJson(id, intents, maxHp: maxHp));

  EnemyData watcher() =>
      enemy('veilleur', [coverIfOthers, intent(blow(5)), intent(blow(7))]);
  EnemyData brute() => enemy('brute', [intent(blow(6))], maxHp: 20);
  EnemyData healer() => enemy('soigneur', [
        intent({
          'type': 'heal',
          'value': 4,
          'target': 'ally',
          'select': {'rule': 'most_wounded'},
        }),
      ]);

  EnemyInstance at(
    EnemyData data,
    String id, {
    double m = 1,
    int? pv,
    EntityStats Function(EntityStats stats)? stats,
  }) {
    final scaled = CombatController.scaledEnemy(
      data,
      families: shippedEncounterRules().families,
      coefficient: m,
    ).copyWith(id: id);
    final wounded = scaled.stats.copyWith(currentPv: pv);
    return scaled.copyWith(stats: stats == null ? wounded : stats(wounded));
  }

  /// Pose [board], chacun son intention tirée ; [reserve] attend.
  void pose(
    List<EnemyInstance> board, {
    List<EnemyInstance> reserve = const [],
  }) {
    combat.updateState(
      CombatState(
        enemies: [for (final e in board) combat.rollIntent(e, board: board)],
        pendingEnemies: reserve,
      ),
    );
  }

  EnemyInstance foe(String id) =>
      combat.currentState.enemies.singleWhere((e) => e.id == id);
  int heroPv() => run.currentState.heroStats.currentPv;
  int mightGivenTo(String id) => foe(id)
      .stats
      .statuses
      .where((status) => status.id == 'might')
      .fold(0, (sum, status) => sum + status.value);

  void announces(String id, EnemyData data, int index, {String? reason}) =>
      expect(foe(id).currentIntent, same(data.intents[index]), reason: reason);

  void enemiesAct() {
    for (final action in combat.enemyActions()) {
      combat.resolveEnemyIntent(action.enemyId);
    }
  }

  /// La phase ennemie et sa fin ; rend les PV que le héros y perd.
  int enemyTurn() {
    final before = heroPv();
    runEnemyPhase(combat);
    combat.endEnemyTurn();
    return before - heroPv();
  }

  const lethal = [CardEffect(type: 'damage', value: 50)];

  /// Joue une carte de 50 dégâts sur [targetId], ou sur tous sans lui.
  void strike(String? targetId) {
    final card = CardInstance(
      data: CardData(
        id: 'coup_test',
        cost: 0,
        type: CardType.attack,
        rarity: CardRarity.common,
        target:
            targetId == null ? CardTarget.allEnemies : CardTarget.singleEnemy,
        effects: lethal,
      ),
    );
    final deck = container.read(deckProvider.notifier);
    deck.initializeStarterDeck([card]);
    deck.startCombat(
      handSize: 0,
      maxHandSize: GameConstants.startingMaxHandSize,
    );
    deck.state = deck.state.copyWith(hand: [card]);
    if (targetId != null) combat.selectEnemy(targetId);
    combat.applyPlayerCardPlay(card);
  }

  group('`allies` : tous les autres ennemis vivants', () {
    test('l Armure va a tous les autres, un soutien compris, jamais au lanceur '
        'ni a un mort', () {
      final data = watcher();
      pose([
        at(brute(), 'B'),
        at(data, 'V'),
        at(healer(), 'S'),
        at(brute(), 'M', pv: 0),
      ]);
      announces('V', data, 0);

      combat.resolveEnemyIntent('V');

      expect(foe('B').stats.armure, 8);
      expect(foe('S').stats.armure, 8);
      expect(foe('V').stats.armure, 0);
      expect(foe('M').stats.armure, 0);
    });

    test('la Puissance de meme, au nom du lanceur', () {
      pose([
        at(brute(), 'B'),
        at(enemy('hurleur', [intent(rouse(2))]), 'H'),
        at(healer(), 'S'),
      ]);

      combat.resolveEnemyIntent('H');

      expect(mightGivenTo('B'), 2);
      expect(mightGivenTo('S'), 2);
      expect(mightGivenTo('H'), 0);
      expect(foe('B').stats.statuses.single.sourceId, 'enemy:hurleur');
      expect(foe('B').stats.statuses.single.duration, 99);
    });

    test('il ne fait pas de son lanceur un soutien : un autre le couvre et le '
        'soigne', () {
      expect(watcher().isSupport, isFalse);
      expect(healer().isSupport, isTrue);
      final watching = at(watcher(), 'V', pv: 50);
      final healing = at(healer(), 'S');
      expect(SupportRules.alliesOf(healing, [watching, healing]), [watching]);

      pose([
        watching,
        at(enemy('autre_veilleur', [intent(cover(3))]), 'W'),
        healing,
      ]);
      runEnemyPhase(combat);
      expect(foe('V').stats.armure, 3);
      expect(foe('W').stats.armure, 8);
      expect(foe('V').stats.currentPv, 54);
    });

    test('l Armure suit les PV du lanceur, la Puissance son attaque ; `fixed` '
        'ne grandit pas', () {
      int announced(Map<String, dynamic> effect) =>
          at(enemy('lanceur', [intent(effect)]), 'L', m: 3)
              .effectiveEffect(EnemyEffect.fromJson(effect))
              .effect
              .value;

      expect(announced(cover(8)), 24);
      expect(announced(rouse(2)), 6);
      expect(announced(rouse(2, fixed: true)), 2);
    });

    test('le JSON et l intention effective gardent la cible, `fixed` et '
        '`skipUnless`', () {
      final json = intent(rouse(2, fixed: true), skipUnless: 'has_others');
      final data = enemy('lanceur', [json, intent(blow(5))]);
      expect(data.intents.first.toJson(), json);

      final effective =
          at(data, 'L', m: 3).effectiveIntentOf(data.intents.first);
      expect(effective.toJson(), json);
      expect(effective.skipUnless, IntentCondition.hasOthers);
      expect(effective.lead.withValue(4).toJson(), {
        ...rouse(4, fixed: true),
      });
    });
  });

  group('`has_others` : seul, l intention est sautee au tirage', () {
    test('le cycle passe a la suivante ; accompagne, il la joue', () {
      final data = watcher();
      pose([at(data, 'V')]);
      announces('V', data, 1);
      expect([for (var i = 0; i < 4; i++) enemyTurn()], [5, 7, 5, 7]);

      pose([at(data, 'V'), at(brute(), 'B', pv: 1)]);
      announces('V', data, 0);
    });

    test('un mort n est pas un autre', () {
      final data = watcher();
      final board = [at(data, 'V'), at(brute(), 'M', pv: 0)];
      expect(
        combat.rollIntent(board.first, board: board).currentIntent,
        same(data.intents[1]),
      );
    });
  });

  group('🔒 M85, annoncee puis prive d allies avant les actions : remplacee',
      () {
    late EnemyData data;
    setUp(() => data = watcher());

    /// Le Veilleur annonce le coup de 5, comme si le tirage avait sauté la
    /// couverture : le pas suit.
    void isReplaced() {
      announces('V', data, 1);
      expect(foe('V').intentStep, 2);
    }

    test('par une carte', () {
      pose([at(data, 'V'), at(brute(), 'B')]);
      announces('V', data, 0);

      strike('B');

      isReplaced();
      expect([for (var i = 0; i < 3; i++) enemyTurn()], [5, 7, 5]);
    });

    test('par une carte de zone', () {
      pose([at(data, 'V'), at(brute(), 'B'), at(brute(), 'C')]);
      strike(null);
      expect(combat.currentState.enemies, hasLength(1));
      isReplaced();
    });

    test('par une signature', () {
      pose([at(data, 'V'), at(brute(), 'B')]);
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
          effects: lethal,
        ),
      );
      run.updateState(run.currentState.copyWith(signatures: [signature]));

      expect(combat.playSignature(signature, enemyId: 'B'), isTrue);

      isReplaced();
    });

    test('par le Feu, puis par le Poison, du debut de la phase ennemie', () {
      final ends = <String, EntityStats Function(EntityStats)>{
        'burn': (stats) => ChargeRules.pose(
              stats,
              shippedChargeCatalog()['burn']!,
              3,
              ChargeBearer.enemy,
            ),
        'poison': (stats) =>
            stats.addStatus(EffectResolver.createStatus('poison', 5, 1)!),
      };
      for (final MapEntry(key: cause, value: stats) in ends.entries) {
        pose([at(data, 'V'), at(brute(), 'B', pv: 1, stats: stats)]);
        announces('V', data, 0, reason: cause);

        runEnemyPhaseStart(combat);

        expect(combat.currentState.enemies, hasLength(1), reason: cause);
        isReplaced();
        final before = heroPv();
        enemiesAct();
        expect(before - heroPv(), 5, reason: cause);
        combat.endEnemyTurn();
        announces('V', data, 2, reason: cause);
      }
    });

    test('un autre vit encore : elle reste', () {
      pose([at(data, 'V'), at(brute(), 'B'), at(brute(), 'C')]);
      strike('B');
      announces('V', data, 0);
      expect(foe('V').intentStep, 1);
    });

    test('la reserve prend la place du mort : elle reste', () {
      pose([at(data, 'V'), at(brute(), 'B')], reserve: [at(brute(), 'R')]);
      strike('B');
      expect(combat.currentState.enemies.map((e) => e.id), ['V', 'R']);
      announces('V', data, 0);
    });

    test('le dernier autre tombe en pieces : elle reste, jusqu a la derniere '
        'brisee', () {
      Map<String, dynamic> cry(String key) =>
          {'${key}_fr': 'Crac', '${key}_en': 'Crack'};
      final linked = resolveSummons([
        EnemyData.fromJson(
          enemyJson('os', const [], maxHp: 5, more: {
            'baseDamage': 0,
            'summonedOnly': true,
          })
            ..remove('intents'),
        ),
        EnemyData.fromJson(
          enemyJson('squelette', [intent(blow(6))], maxHp: 20, more: {
            'collapse': {
              'afterTurns': 2,
              'share': 50,
              'pieces': [
                {'enemyId': 'os', 'armor': 1, ...cry('broken')},
              ],
              ...cry('rise'),
              ...cry('defeat'),
            },
          }),
        ),
      ]);
      expect(linked.faults, isEmpty);
      pose([at(data, 'V'), at(linked.enemies.last, 'K')]);

      strike('K');

      expect(combat.currentState.fallen, hasLength(1));
      announces('V', data, 0);

      strike(combat.currentState.enemies.last.id);

      expect(combat.currentState.fallen, isEmpty);
      isReplaced();
    });

    test('une intention sans la condition ne bouge pas', () {
      final plain = enemy('lanceur', [intent(cover(8)), intent(blow(5))]);
      pose([at(plain, 'V'), at(brute(), 'B')]);
      strike('B');
      announces('V', plain, 0);
      expect(enemyTurn(), 0);
    });
  });

  group('🔒 M85, les ennemis ont commence a agir : elle ne fait rien', () {
    test('le dernier autre meurt pendant les actions', () {
      final data = watcher();
      pose([at(brute(), 'B'), at(data, 'V')]);
      runEnemyPhaseStart(combat);
      for (final action in combat.enemyActions()) {
        combat.resolveEnemyIntent(action.enemyId);
        if (action.enemyId == 'B') {
          combat.updateEnemyStats('B', foe('B').stats.copyWith(currentPv: 0));
          combat.cleanDeadEnemies();
          announces('V', data, 0);
        }
      }
      expect(foe('V').stats.armure, 0);
      announces('V', data, 0);

      combat.endEnemyTurn();

      announces('V', data, 1);
      expect(foe('V').intentStep, 2);
    });

    test('une marque a la fermeture : le tirage de fin de phase, un seul pas',
        () {
      for (final acted in [true, false]) {
        final data = watcher();
        pose([
          at(data, 'V'),
          at(
            brute(),
            'B',
            stats: (stats) =>
                stats.addStatus(EffectResolver.createStatus('mark', 50, 1)!),
          ),
        ]);
        acted ? runEnemyPhase(combat) : runEnemyPhaseStart(combat);

        combat.closeEnemyPhase();

        expect(combat.currentState.enemies, hasLength(1), reason: '$acted');
        announces('V', data, 0, reason: '$acted');
        combat.endEnemyTurn();
        announces('V', data, 1, reason: '$acted');
      }
    });
  });

  test('les refus de `allies` et de `has_others`', () {
    final cases = <(String, Map<String, dynamic>, String)>[
      (
        'un selecteur',
        intent({
          ...cover(8),
          'select': {'rule': 'strongest'},
        }),
        '`select` ne se lit que sur un effet vers `ally`',
      ),
      (
        'un soin',
        intent({'type': 'heal', 'value': 4, 'target': 'allies'}),
        "vers `allies` n'est pas un effet d'ennemi",
      ),
      (
        'un Poison',
        intent({...rouse(2), 'statusId': 'poison'}),
        "vers `allies` n'est pas un effet d'ennemi",
      ),
      ('une valeur sous 1', intent(cover(0)), 'au moins 1'),
      ('une Armure fixe', intent({...cover(8), 'fixed': true}), '`fixed` ne se'),
      (
        'le complement d un coup',
        {
          'effects': [blow(5), cover(8)],
        },
        "un second effet est un complément d'un coup",
      ),
      (
        'has_others sous when',
        intent(cover(8), when: 'has_others'),
        'condition `has_others` inconnue — admises : `can_summon`, '
            '`has_target`',
      ),
      (
        'has_others sur un coup',
        intent(blow(5), skipUnless: 'has_others'),
        '`has_others` ne se lit que sur une intention qui aide tous les autres',
      ),
      (
        'une condition inconnue',
        intent(cover(8), skipUnless: 'has_target'),
        '`skipUnless` ne lit que `can_summon`, `has_others`',
      ),
    ];
    Matcher refusal(String text) => throwsA(
          isA<FormatException>()
              .having((e) => e.message, 'message', contains(text)),
        );
    for (final (label, json, why) in cases) {
      expect(() => EnemyIntent.fromJson(json), refusal(why), reason: label);
    }
    expect(
      () => enemy('seul', [
        coverIfOthers,
        intent(rouse(2), skipUnless: 'has_others'),
      ]),
      refusal('une intention sans `skipUnless` au moins'),
    );
  });

  group('ce que l intention en dit', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    final en = lookupAppLocalizations(const Locale('en'));

    String told(EnemyInstance caster, List<EnemyInstance> board,
            AppLocalizations l10n) =>
        IntentTexts.explanation(
          l10n,
          intent: caster.effectiveIntent,
          enemyName: 'X',
          targetName: IntentTexts.targetNameOf(caster, board, l10n),
        );

    test('« a tous les autres », en deux langues ; seul, plus d allie', () {
      final other = at(brute(), 'B');
      for (final (effect, french, english) in [
        (
          cover(8),
          "À son tour, X donnera 8 d'Armure à tous les autres.",
          'On its turn, X will give all the others 8 Armor.',
        ),
        (
          rouse(2),
          'À son tour, X donnera 2 de Puissance à tous les autres.',
          'On its turn, X will give all the others 2 Might.',
        ),
      ]) {
        final data = enemy('lanceur', [intent(effect)]);
        final caster = at(data, 'L').copyWith(currentIntent: data.intents.first);
        expect(told(caster, [caster, other], fr), french);
        expect(told(caster, [caster, other], en), english);
        expect(told(caster, [caster], fr), fr.intentNoAllyExplanation('X'));
      }
    });

    test('chaque autre vivant porte la marque du lanceur, lui jamais', () {
      final data = watcher();
      final caster = at(data, 'V').copyWith(currentIntent: data.intents.first);
      final other = at(brute(), 'B');
      final dead = at(brute(), 'M', pv: 0);
      final board = [caster, other, dead];

      final (icon, color) = IntentPips.visuals(IntentKind.defend);
      expect(IntentPips.supportMarks(other, board),
          [(icon: icon, color: color)]);
      expect(IntentPips.supportMarks(caster, board), isEmpty);
      expect(IntentPips.supportMarks(dead, board), isEmpty);
    });
  });
}
