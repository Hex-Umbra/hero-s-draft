import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/models/combat_state.dart';
import 'package:roguelike_card_game/models/data/charge_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/enemy_instance.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_intents_panel.dart';
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';
import 'package:roguelike_card_game/ui/widgets/hud/intent_pips.dart';

/// Le filet de la phase ennemie (spec P-05, vague 3, §10) : la trace de deux
/// cycles complets d'un ennemi, mesurée sur le code d'avant la bascule des
/// intentions en listes d'effets, figée ici. Elle ne lit que des API dont la
/// signature survit à la bascule : tout écart est un écart de jeu.
///
/// Une trace est une suite de lignes. Par tour, deux lignes de lecture (ce que
/// le panneau et la fiche écrivent, en français puis en anglais) avant la
/// résolution, puis une ligne d'état après elle.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  /// La longueur du cycle d'intentions de chaque ennemi livré, écrite ici et
  /// non lue sur la donnée : le filet ne dépend pas de la forme de celle-ci.
  const cycleLengths = {'slime': 1, 'gobelin': 1, 'squelette': 2, 'orc': 3};

  final l10nByLocale = {
    'fr': lookupAppLocalizations(const Locale('fr')),
    'en': lookupAppLocalizations(const Locale('en')),
  };

  String hex(int n) => n.toRadixString(16);

  String statuses(EntityStats stats) =>
      stats.statuses.map((s) => '${s.id}:${s.value}:${s.duration}').join(',');

  String charges(EntityStats stats) {
    final ids = stats.charges.keys.toList()..sort();
    return ids.map((id) => '$id:${ChargeRules.points(stats, id)}').join(',');
  }

  /// Les deux lignes de lecture de l'ennemi courant, avant sa résolution.
  String readLine(int turn, String locale, EnemyInstance enemy) {
    final l10n = l10nByLocale[locale]!;
    final skippingCharge = enemy.skippingCharge;
    final skippedState = skippingCharge == null
        ? null
        : registry.charges[skippingCharge]?.brokenName(locale) ?? '';
    final intent = enemy.effectiveIntent;
    final skipped = intent != null && skippedState != null;
    final pips = IntentPips.of(intent, skipped: skipped, l10n: l10n)
        .map((p) => '${hex(p.icon.codePoint)}/${hex(p.color.toARGB32())}'
            '/${p.value}/${p.struck}/${p.waiting}')
        .join(';');
    final label = EnemyIntentsPanel.label(l10n, intent);
    final explanation = EnemyIntentsPanel.explanation(
      l10n,
      intent: intent,
      enemyName: enemy.data.getName(locale),
      skippedState: skippedState,
    );
    final sheet = EnemySheetView.of(
      enemy,
      charges: registry.charges,
      l10n: l10n,
      locale: locale,
    );
    return 't$turn $locale | $pips | $label | $explanation'
        ' | ${sheet.intentName} | ${sheet.intentSentence}';
  }

  /// La ligne d'état, après la résolution de l'ennemi.
  String stateLine(int turn, EntityStats hero, EnemyInstance enemy) {
    final stats = enemy.stats;
    final mights = stats.statuses
        .where((s) => s.id == 'might')
        .map((s) => '${s.value}:${s.duration}:${s.sourceId}')
        .join(',');
    final hits = hero.chargeHits.map((h) => '${h.bonus}').join(',');
    return 't$turn | heros ${hero.currentPv}/${hero.armure}'
        ' statuts ${statuses(hero)} charges ${charges(hero)} coups $hits'
        ' | ennemi ${stats.currentPv} arm ${stats.armure}'
        ' M ${stats.effectiveMight} might $mights gel ${enemy.skipsAction}';
  }

  /// Joue deux cycles de [enemyId] et rend la trace. [combat] : `normal`,
  /// `elite` ou `boss`. [enemyChance] : sa chance de critique, 0 ou 100.
  /// [armor5] remet l'Armure du héros à 5 avant chaque résolution.
  String play(
    String enemyId,
    String combat,
    int enemyChance, {
    bool armor5 = false,
    bool paladin = false,
    void Function(RunController run)? onHero,
    EntityStats Function(EntityStats stats)? onEnemy,
  }) {
    final container = ProviderContainer(
      overrides: [chargeCatalogProvider.overrideWithValue(registry.charges)],
    );
    addTearDown(container.dispose);
    final run = container.read(runProvider.notifier);
    final fight = container.read(combatProvider.notifier);

    if (paladin) {
      run.startNewRun(
        registry.heroes.singleWhere((h) => h.id == 'paladin'),
        registry.passives.singleWhere((p) => p.id == 'fervor'),
      );
    } else {
      run.startNewRun(
        HeroData(id: 'filet', classCard: '', maxHp: 5000, maxMana: 3),
      );
    }
    run.updateHeroStats((s) => s.copyWith(maxPv: 5000, currentPv: 5000));
    onHero?.call(run);

    final (enemyLevel, isBoss, isElite) = switch (combat) {
      'normal' => (3, false, false),
      'elite' => (4, false, true),
      'boss' => (5, true, false),
      _ => throw ArgumentError(combat),
    };
    var enemy = CombatController.scaledEnemy(
      registry.enemies.singleWhere((e) => e.id == enemyId),
      enemyLevel: enemyLevel,
      act: 2,
      isBoss: isBoss,
      isElite: isElite,
    );
    var stats = enemy.stats.copyWith(critChance: enemyChance);
    if (onEnemy != null) stats = onEnemy(stats);
    enemy = fight.rollIntent(enemy.copyWith(stats: stats));
    fight.updateState(
      CombatState(enemies: [enemy], turnPhase: TurnPhase.enemy),
    );

    final lines = <String>[];
    for (var turn = 1; turn <= 2 * cycleLengths[enemyId]!; turn++) {
      if (armor5) run.updateHeroStats((s) => s.copyWith(armure: 5));
      final current = fight.currentState.enemies.single;
      lines
        ..add(readLine(turn, 'fr', current))
        ..add(readLine(turn, 'en', current));
      fight.resolveEnemyIntent(current.id);
      expect(
        run.currentState.isDead,
        isFalse,
        reason: '$enemyId $combat crit$enemyChance t$turn',
      );
      lines.add(stateLine(
        turn,
        run.currentState.heroStats,
        fight.currentState.enemies.single,
      ));
      fight.endEnemyTurn();
    }
    return lines.join('\n');
  }

  /// La trace attendue, ou son littéral Dart prêt à recopier dans [_measured].
  void expectTrace(String key, String trace) {
    expect(
      trace,
      _measured[key],
      reason: "\n    '$key': r'''\n$trace''',",
    );
  }

  group('deux cycles, critique 0 puis 100', () {
    for (final enemyId in cycleLengths.keys) {
      for (final combat in ['normal', 'elite', 'boss']) {
        test('$enemyId $combat : deux cycles, critique 0 puis 100', () {
          for (final chance in [0, 100]) {
            expectTrace(
              '$enemyId $combat crit$chance',
              play(enemyId, combat, chance),
            );
          }
        });
      }
    }
  });

  group('variantes sur l\'Orc élite', () {
    ChargeData charge(String id) => registry.charges[id]!;

    test('orc elite armure 5', () {
      expectTrace(
        'orc elite armure 5',
        play('orc', 'elite', 0, armor5: true),
      );
    });

    test('orc elite vulnerable 2', () {
      expectTrace(
        'orc elite vulnerable 2',
        play(
          'orc',
          'elite',
          0,
          onHero: (run) =>
              run.addStatus(EffectResolver.createStatus('vulnerable', 2, 99)!),
        ),
      );
    });

    for (final points in [2, 3]) {
      test('orc elite foudre $points', () {
        expectTrace(
          'orc elite foudre $points',
          play(
            'orc',
            'elite',
            0,
            onHero: (run) => run.updateHeroStats(
              (s) => ChargeRules.pose(
                s,
                charge('shock'),
                points,
                ChargeBearer.hero,
              ),
            ),
          ),
        );
      });
    }

    test('orc elite faiblesse 1', () {
      expectTrace(
        'orc elite faiblesse 1',
        play(
          'orc',
          'elite',
          0,
          onEnemy: (stats) => stats
              .addStatus(EffectResolver.createStatus('weakness', 1, 99)!),
        ),
      );
    });

    test('orc elite puissance -3', () {
      expectTrace(
        'orc elite puissance -3',
        play(
          'orc',
          'elite',
          0,
          onEnemy: (stats) =>
              stats.addStatus(EffectResolver.createStatus('might', -3, 99)!),
        ),
      );
    });

    test('orc elite paladin ferveur', () {
      expectTrace(
        'orc elite paladin ferveur',
        play('orc', 'elite', 0, paladin: true, armor5: true),
      );
    });

    test('orc normal gele', () {
      expectTrace(
        'orc normal gele',
        play(
          'orc',
          'normal',
          0,
          onEnemy: (stats) => ChargeRules.pose(
            stats,
            charge('freeze'),
            3,
            ChargeBearer.enemy,
          ),
        ),
      );
    });

    test('orc boss gele 6', () {
      expectTrace(
        'orc boss gele 6',
        play(
          'orc',
          'boss',
          0,
          onEnemy: (stats) => ChargeRules.pose(
            stats,
            charge('freeze'),
            6,
            ChargeBearer.boss,
          ),
        ),
      );
    });
  });
}

/// Les traces mesurées sur le code de `725421fb`, avant la bascule.
const Map<String, String> _measured = {
    'slime normal crit0': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4996/0 statuts  charges  coups  | ennemi 21 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4992/0 statuts  charges  coups  | ennemi 21 arm 0 M 4 might  gel false''',
    'slime elite crit0': r'''
t1 fr | e293/ffff7675/7/false/false | Attaque : 7 | À son tour, Slime attaquera le héros pour 7 dégâts. | Attaque | Attaquera le héros pour 7 dégâts.
t1 en | e293/ffff7675/7/false/false | Attack: 7 | On its turn, Slime will attack the hero for 7 damage. | Attack | Will attack the hero for 7 damage.
t1 | heros 4993/0 statuts  charges  coups  | ennemi 33 arm 0 M 7 might  gel false
t2 fr | e293/ffff7675/7/false/false | Attaque : 7 | À son tour, Slime attaquera le héros pour 7 dégâts. | Attaque | Attaquera le héros pour 7 dégâts.
t2 en | e293/ffff7675/7/false/false | Attack: 7 | On its turn, Slime will attack the hero for 7 damage. | Attack | Will attack the hero for 7 damage.
t2 | heros 4986/0 statuts  charges  coups  | ennemi 33 arm 0 M 7 might  gel false''',
    'slime boss crit0': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 70 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t2 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t2 | heros 4972/0 statuts  charges  coups  | ennemi 70 arm 0 M 14 might  gel false''',
    'gobelin normal crit0': r'''
t1 fr | e293/ffff7675/6/false/false | Attaque : 6 | À son tour, Gobelin attaquera le héros pour 6 dégâts. | Attaque | Attaquera le héros pour 6 dégâts.
t1 en | e293/ffff7675/6/false/false | Attack: 6 | On its turn, Goblin will attack the hero for 6 damage. | Attack | Will attack the hero for 6 damage.
t1 | heros 4994/0 statuts  charges  coups  | ennemi 33 arm 0 M 6 might  gel false
t2 fr | e293/ffff7675/6/false/false | Attaque : 6 | À son tour, Gobelin attaquera le héros pour 6 dégâts. | Attaque | Attaquera le héros pour 6 dégâts.
t2 en | e293/ffff7675/6/false/false | Attack: 6 | On its turn, Goblin will attack the hero for 6 damage. | Attack | Will attack the hero for 6 damage.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 33 arm 0 M 6 might  gel false''',
    'gobelin elite crit0': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Gobelin attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Goblin will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4991/0 statuts  charges  coups  | ennemi 52 arm 0 M 9 might  gel false
t2 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Gobelin attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t2 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Goblin will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t2 | heros 4982/0 statuts  charges  coups  | ennemi 52 arm 0 M 9 might  gel false''',
    'gobelin boss crit0': r'''
t1 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t1 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t1 | heros 4982/0 statuts  charges  coups  | ennemi 109 arm 0 M 18 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t2 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t2 | heros 4964/0 statuts  charges  coups  | ennemi 109 arm 0 M 18 might  gel false''',
    'squelette normal crit0': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Squelette attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Skeleton will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4991/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t2 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Squelette attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t2 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Skeleton will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t2 | heros 4980/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t3 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Squelette attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t3 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Skeleton will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t3 | heros 4971/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t4 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Squelette attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t4 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Skeleton will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t4 | heros 4960/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false''',
    'squelette elite crit0': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Squelette attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Skeleton will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Squelette attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t2 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Skeleton will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t2 | heros 4968/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t3 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Squelette attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t3 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Skeleton will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t3 | heros 4954/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t4 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Squelette attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t4 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Skeleton will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t4 | heros 4936/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false''',
    'squelette boss crit0': r'''
t1 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Squelette attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t1 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Skeleton will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t1 | heros 4971/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t2 fr | e2d3/ffc0392b/36/false/false | Attaque Dévastatrice : 36 | À son tour, Squelette attaquera le héros pour 36 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 36 dégâts.
t2 en | e2d3/ffc0392b/36/false/false | Devastating Attack: 36 | On its turn, Skeleton will attack the hero for 36 damage. | Devastating Attack | Will attack the hero for 36 damage.
t2 | heros 4935/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t3 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Squelette attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t3 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Skeleton will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t3 | heros 4906/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t4 fr | e2d3/ffc0392b/36/false/false | Attaque Dévastatrice : 36 | À son tour, Squelette attaquera le héros pour 36 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 36 dégâts.
t4 en | e2d3/ffc0392b/36/false/false | Devastating Attack: 36 | On its turn, Skeleton will attack the hero for 36 damage. | Devastating Attack | Will attack the hero for 36 damage.
t4 | heros 4870/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false''',
    'orc normal crit0': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Orc Furieux attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Furious Orc will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4991/0 statuts  charges  coups  | ennemi 59 arm 0 M 9 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4991/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t3 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t3 | heros 4975/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t4 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Orc Furieux attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t4 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Furious Orc will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t4 | heros 4964/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4964/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Orc Furieux attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t6 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Furious Orc will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t6 | heros 4946/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false''',
    'orc elite crit0': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4986/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4963/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4947/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4947/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4922/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc boss crit0': r'''
t1 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Orc Furieux attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t1 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Furious Orc will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t1 | heros 4971/0 statuts  charges  coups  | ennemi 195 arm 0 M 29 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4971/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t3 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t3 | heros 4925/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t4 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t4 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t4 | heros 4894/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4894/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/48/false/false | Attaque Dévastatrice : 48 | À son tour, Orc Furieux attaquera le héros pour 48 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts.
t6 en | e2d3/ffc0392b/48/false/false | Devastating Attack: 48 | On its turn, Furious Orc will attack the hero for 48 damage. | Devastating Attack | Will attack the hero for 48 damage.
t6 | heros 4846/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false''',
    'orc elite armure 5': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4991/0 statuts  charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4991/5 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4973/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4962/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4962/5 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4942/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc elite vulnerable 2': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4979/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4979/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4944/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4920/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4920/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4882/0 statuts vulnerable:2:99 charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc elite foudre 2': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4984/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4984/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4959/0 statuts shock:2:1 charges shock:2 coups 2,2 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4941/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4941/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4914/0 statuts shock:2:1 charges shock:2 coups 2,2,2,2 | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc elite foudre 3': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4980/0 statuts shock:3:1 charges shock:3 coups 6 | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4980/0 statuts  charges shock:0 coups 6 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4957/0 statuts  charges shock:0 coups 6 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4941/0 statuts  charges shock:0 coups 6 | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4941/0 statuts  charges shock:0 coups 6 | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4916/0 statuts  charges shock:0 coups 6 | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc elite faiblesse 1': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4989/0 statuts  charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4989/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4972/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4960/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4960/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4941/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc elite puissance -3': r'''
t1 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Orc Furieux attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t1 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Furious Orc will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t1 | heros 4989/0 statuts  charges  coups  | ennemi 93 arm 0 M 11 might -3:99:null gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4989/0 statuts  charges  coups  | ennemi 93 arm 0 M 13 might -3:99:null,2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/20/false/false | Attaque Dévastatrice : 20 | À son tour, Orc Furieux attaquera le héros pour 20 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 20 dégâts.
t3 en | e2d3/ffc0392b/20/false/false | Devastating Attack: 20 | On its turn, Furious Orc will attack the hero for 20 damage. | Devastating Attack | Will attack the hero for 20 damage.
t3 | heros 4969/0 statuts  charges  coups  | ennemi 93 arm 0 M 13 might -3:99:null,2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/13/false/false | Attaque Lourde : 13 | À son tour, Orc Furieux attaquera le héros pour 13 dégâts. | Attaque Lourde | Attaquera le héros pour 13 dégâts.
t4 en | e6e3/ffe74c3c/13/false/false | Heavy Attack: 13 | On its turn, Furious Orc will attack the hero for 13 damage. | Heavy Attack | Will attack the hero for 13 damage.
t4 | heros 4956/0 statuts  charges  coups  | ennemi 93 arm 0 M 13 might -3:99:null,2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4956/0 statuts  charges  coups  | ennemi 93 arm 0 M 15 might -3:99:null,4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/22/false/false | Attaque Dévastatrice : 22 | À son tour, Orc Furieux attaquera le héros pour 22 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 22 dégâts.
t6 en | e2d3/ffc0392b/22/false/false | Devastating Attack: 22 | On its turn, Furious Orc will attack the hero for 22 damage. | Devastating Attack | Will attack the hero for 22 damage.
t6 | heros 4934/0 statuts  charges  coups  | ennemi 93 arm 0 M 15 might -3:99:null,4:99:enemy:orc gel false''',
    'orc elite paladin ferveur': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4991/0 statuts might:2:2 charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4991/5 statuts might:2:2 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4973/0 statuts might:4:2 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4962/0 statuts might:6:2 charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4962/5 statuts might:6:2 charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4942/0 statuts might:8:2 charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc normal gele': r'''
t1 fr | e293/62ffffff/9/true/false | Attaque : 9 | Gelé : ne fait rien ce tour | Attaque | Gelé : ne fait rien ce tour
t1 en | e293/62ffffff/9/true/false | Attack: 9 | Frozen: does nothing this turn | Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 59 arm 0 M 9 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t3 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t3 | heros 4984/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t4 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Orc Furieux attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t4 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Furious Orc will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t4 | heros 4973/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4973/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Orc Furieux attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t6 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Furious Orc will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t6 | heros 4955/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false''',
    'orc boss gele 6': r'''
t1 fr | e2d3/62ffffff/29/true/false | Attaque Dévastatrice : 29 | Gelé : ne fait rien ce tour | Attaque Dévastatrice | Gelé : ne fait rien ce tour
t1 en | e2d3/62ffffff/29/true/false | Devastating Attack: 29 | Frozen: does nothing this turn | Devastating Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 195 arm 0 M 29 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t3 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t3 | heros 4954/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t4 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t4 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t4 | heros 4923/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4923/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/48/false/false | Attaque Dévastatrice : 48 | À son tour, Orc Furieux attaquera le héros pour 48 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts.
t6 en | e2d3/ffc0392b/48/false/false | Devastating Attack: 48 | On its turn, Furious Orc will attack the hero for 48 damage. | Devastating Attack | Will attack the hero for 48 damage.
t6 | heros 4875/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false''',
    'slime normal crit100': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4994/0 statuts  charges  coups  | ennemi 21 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 21 arm 0 M 4 might  gel false''',
    'slime elite crit100': r'''
t1 fr | e293/ffff7675/7/false/false | Attaque : 7 | À son tour, Slime attaquera le héros pour 7 dégâts. | Attaque | Attaquera le héros pour 7 dégâts.
t1 en | e293/ffff7675/7/false/false | Attack: 7 | On its turn, Slime will attack the hero for 7 damage. | Attack | Will attack the hero for 7 damage.
t1 | heros 4989/0 statuts  charges  coups  | ennemi 33 arm 0 M 7 might  gel false
t2 fr | e293/ffff7675/7/false/false | Attaque : 7 | À son tour, Slime attaquera le héros pour 7 dégâts. | Attaque | Attaquera le héros pour 7 dégâts.
t2 en | e293/ffff7675/7/false/false | Attack: 7 | On its turn, Slime will attack the hero for 7 damage. | Attack | Will attack the hero for 7 damage.
t2 | heros 4978/0 statuts  charges  coups  | ennemi 33 arm 0 M 7 might  gel false''',
    'slime boss crit100': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4979/0 statuts  charges  coups  | ennemi 70 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t2 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t2 | heros 4958/0 statuts  charges  coups  | ennemi 70 arm 0 M 14 might  gel false''',
    'gobelin normal crit100': r'''
t1 fr | e293/ffff7675/6/false/false | Attaque : 6 | À son tour, Gobelin attaquera le héros pour 6 dégâts. | Attaque | Attaquera le héros pour 6 dégâts.
t1 en | e293/ffff7675/6/false/false | Attack: 6 | On its turn, Goblin will attack the hero for 6 damage. | Attack | Will attack the hero for 6 damage.
t1 | heros 4991/0 statuts  charges  coups  | ennemi 33 arm 0 M 6 might  gel false
t2 fr | e293/ffff7675/6/false/false | Attaque : 6 | À son tour, Gobelin attaquera le héros pour 6 dégâts. | Attaque | Attaquera le héros pour 6 dégâts.
t2 en | e293/ffff7675/6/false/false | Attack: 6 | On its turn, Goblin will attack the hero for 6 damage. | Attack | Will attack the hero for 6 damage.
t2 | heros 4982/0 statuts  charges  coups  | ennemi 33 arm 0 M 6 might  gel false''',
    'gobelin elite crit100': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Gobelin attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Goblin will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 52 arm 0 M 9 might  gel false
t2 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Gobelin attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t2 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Goblin will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t2 | heros 4972/0 statuts  charges  coups  | ennemi 52 arm 0 M 9 might  gel false''',
    'gobelin boss crit100': r'''
t1 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t1 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t1 | heros 4973/0 statuts  charges  coups  | ennemi 109 arm 0 M 18 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t2 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t2 | heros 4946/0 statuts  charges  coups  | ennemi 109 arm 0 M 18 might  gel false''',
    'squelette normal crit100': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Squelette attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Skeleton will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t2 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Squelette attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t2 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Skeleton will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t2 | heros 4969/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t3 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Squelette attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t3 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Skeleton will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t3 | heros 4955/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false
t4 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Squelette attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t4 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Skeleton will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t4 | heros 4938/0 statuts  charges  coups  | ennemi 26 arm 0 M 9 might  gel false''',
    'squelette elite crit100': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Squelette attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Skeleton will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4979/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Squelette attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t2 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Skeleton will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t2 | heros 4952/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t3 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Squelette attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t3 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Skeleton will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t3 | heros 4931/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false
t4 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Squelette attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t4 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Skeleton will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t4 | heros 4904/0 statuts  charges  coups  | ennemi 41 arm 0 M 14 might  gel false''',
    'squelette boss crit100': r'''
t1 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Squelette attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t1 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Skeleton will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t1 | heros 4956/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t2 fr | e2d3/ffc0392b/36/false/false | Attaque Dévastatrice : 36 | À son tour, Squelette attaquera le héros pour 36 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 36 dégâts.
t2 en | e2d3/ffc0392b/36/false/false | Devastating Attack: 36 | On its turn, Skeleton will attack the hero for 36 damage. | Devastating Attack | Will attack the hero for 36 damage.
t2 | heros 4902/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t3 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Squelette attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t3 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Skeleton will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t3 | heros 4858/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false
t4 fr | e2d3/ffc0392b/36/false/false | Attaque Dévastatrice : 36 | À son tour, Squelette attaquera le héros pour 36 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 36 dégâts.
t4 en | e2d3/ffc0392b/36/false/false | Devastating Attack: 36 | On its turn, Skeleton will attack the hero for 36 damage. | Devastating Attack | Will attack the hero for 36 damage.
t4 | heros 4804/0 statuts  charges  coups  | ennemi 86 arm 0 M 29 might  gel false''',
    'orc normal crit100': r'''
t1 fr | e293/ffff7675/9/false/false | Attaque : 9 | À son tour, Orc Furieux attaquera le héros pour 9 dégâts. | Attaque | Attaquera le héros pour 9 dégâts.
t1 en | e293/ffff7675/9/false/false | Attack: 9 | On its turn, Furious Orc will attack the hero for 9 damage. | Attack | Will attack the hero for 9 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 59 arm 0 M 9 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4986/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t3 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t3 | heros 4962/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t4 fr | e293/ffff7675/11/false/false | Attaque : 11 | À son tour, Orc Furieux attaquera le héros pour 11 dégâts. | Attaque | Attaquera le héros pour 11 dégâts.
t4 en | e293/ffff7675/11/false/false | Attack: 11 | On its turn, Furious Orc will attack the hero for 11 damage. | Attack | Will attack the hero for 11 damage.
t4 | heros 4945/0 statuts  charges  coups  | ennemi 59 arm 0 M 11 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4945/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/18/false/false | Attaque Lourde : 18 | À son tour, Orc Furieux attaquera le héros pour 18 dégâts. | Attaque Lourde | Attaquera le héros pour 18 dégâts.
t6 en | e6e3/ffe74c3c/18/false/false | Heavy Attack: 18 | On its turn, Furious Orc will attack the hero for 18 damage. | Heavy Attack | Will attack the hero for 18 damage.
t6 | heros 4918/0 statuts  charges  coups  | ennemi 59 arm 0 M 13 might 4:99:enemy:orc gel false''',
    'orc elite crit100': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4979/0 statuts  charges  coups  | ennemi 93 arm 0 M 14 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4979/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/23/false/false | Attaque Dévastatrice : 23 | À son tour, Orc Furieux attaquera le héros pour 23 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 23 dégâts.
t3 en | e2d3/ffc0392b/23/false/false | Devastating Attack: 23 | On its turn, Furious Orc will attack the hero for 23 damage. | Devastating Attack | Will attack the hero for 23 damage.
t3 | heros 4944/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t4 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t4 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t4 | heros 4920/0 statuts  charges  coups  | ennemi 93 arm 0 M 16 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4920/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t6 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t6 | heros 4882/0 statuts  charges  coups  | ennemi 93 arm 0 M 18 might 4:99:enemy:orc gel false''',
    'orc boss crit100': r'''
t1 fr | e2d3/ffc0392b/29/false/false | Attaque Dévastatrice : 29 | À son tour, Orc Furieux attaquera le héros pour 29 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 29 dégâts.
t1 en | e2d3/ffc0392b/29/false/false | Devastating Attack: 29 | On its turn, Furious Orc will attack the hero for 29 damage. | Devastating Attack | Will attack the hero for 29 damage.
t1 | heros 4956/0 statuts  charges  coups  | ennemi 195 arm 0 M 29 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4956/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t3 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t3 | heros 4887/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t4 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t4 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t4 | heros 4840/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might 2:99:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4840/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/48/false/false | Attaque Dévastatrice : 48 | À son tour, Orc Furieux attaquera le héros pour 48 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts.
t6 en | e2d3/ffc0392b/48/false/false | Devastating Attack: 48 | On its turn, Furious Orc will attack the hero for 48 damage. | Devastating Attack | Will attack the hero for 48 damage.
t6 | heros 4768/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 4:99:enemy:orc gel false''',
};
