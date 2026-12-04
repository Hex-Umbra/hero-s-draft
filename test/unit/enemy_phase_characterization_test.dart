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
import 'package:roguelike_card_game/ui/widgets/hud/enemy_sheet_view.dart';
import 'package:roguelike_card_game/game/systems/intent_texts.dart';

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
    final label = IntentTexts.label(l10n, intent);
    final explanation = IntentTexts.explanation(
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

    final (enemyLevel, act, isBoss, isElite) = switch (combat) {
      'normal' => (1, 1, false, false),
      'elite' => (6, 7, false, true),
      'boss' => (8, 10, true, false),
      _ => throw ArgumentError(combat),
    };
    var enemy = CombatController.scaledEnemy(
      registry.enemies.singleWhere((e) => e.id == enemyId),
      enemyLevel: enemyLevel,
      act: act,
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
t1 | heros 4996/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4992/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false''',
    'slime elite crit0': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4986/0 statuts  charges  coups  | ennemi 86 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t2 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t2 | heros 4972/0 statuts  charges  coups  | ennemi 86 arm 0 M 14 might  gel false''',
    'slime boss crit0': r'''
t1 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Slime attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t1 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Slime will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t1 | heros 4961/0 statuts  charges  coups  | ennemi 267 arm 0 M 39 might  gel false
t2 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Slime attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t2 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Slime will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t2 | heros 4922/0 statuts  charges  coups  | ennemi 267 arm 0 M 39 might  gel false''',
    'gobelin normal crit0': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4995/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4990/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false''',
    'gobelin elite crit0': r'''
t1 fr | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 18 dégâts et lui volera 5 or.
t1 en | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 18 damage and steal 5 gold.
t1 | heros 4982/0 statuts  charges  coups  | ennemi 134 arm 0 M 18 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 18 dégâts et lui volera 5 or.
t2 en | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 18 damage and steal 5 gold.
t2 | heros 4964/0 statuts  charges  coups  | ennemi 134 arm 0 M 18 might  gel false''',
    'gobelin boss crit0': r'''
t1 fr | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 48 | À son tour, Gobelin attaquera le héros pour 48 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 48 | On its turn, Goblin will attack the hero for 48 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 48 damage and steal 5 gold.
t1 | heros 4952/0 statuts  charges  coups  | ennemi 416 arm 0 M 48 might  gel false
t2 fr | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 48 | À son tour, Gobelin attaquera le héros pour 48 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 48 | On its turn, Goblin will attack the hero for 48 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 48 damage and steal 5 gold.
t2 | heros 4904/0 statuts  charges  coups  | ennemi 416 arm 0 M 48 might  gel false''',
    'squelette normal crit0': r'''
t1 fr | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. | Attaque | Attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse.
t1 en | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attack: 8 | On its turn, Skeleton will attack the hero for 8 damage and apply 1 Weakness. | Attack | Will attack the hero for 8 damage and apply 1 Weakness.
t1 | heros 4992/0 statuts weakness:1:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t2 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Squelette attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t2 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Skeleton will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t2 | heros 4982/0 statuts weakness:1:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t3 fr | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. | Attaque | Attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse.
t3 en | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attack: 8 | On its turn, Skeleton will attack the hero for 8 damage and apply 1 Weakness. | Attack | Will attack the hero for 8 damage and apply 1 Weakness.
t3 | heros 4974/0 statuts weakness:2:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t4 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Squelette attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t4 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Skeleton will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t4 | heros 4964/0 statuts weakness:2:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false''',
    'squelette elite crit0': r'''
t1 fr | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 28 | À son tour, Squelette attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 28 | On its turn, Skeleton will attack the hero for 28 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 28 damage and apply 1 Weakness.
t1 | heros 4972/0 statuts weakness:1:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t2 fr | e2d3/ffc0392b/35/false/false | Attaque Dévastatrice : 35 | À son tour, Squelette attaquera le héros pour 35 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 35 dégâts.
t2 en | e2d3/ffc0392b/35/false/false | Devastating Attack: 35 | On its turn, Skeleton will attack the hero for 35 damage. | Devastating Attack | Will attack the hero for 35 damage.
t2 | heros 4937/0 statuts weakness:1:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t3 fr | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 28 | À son tour, Squelette attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 28 | On its turn, Skeleton will attack the hero for 28 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 28 damage and apply 1 Weakness.
t3 | heros 4909/0 statuts weakness:2:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t4 fr | e2d3/ffc0392b/35/false/false | Attaque Dévastatrice : 35 | À son tour, Squelette attaquera le héros pour 35 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 35 dégâts.
t4 en | e2d3/ffc0392b/35/false/false | Devastating Attack: 35 | On its turn, Skeleton will attack the hero for 35 damage. | Devastating Attack | Will attack the hero for 35 damage.
t4 | heros 4874/0 statuts weakness:2:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false''',
    'squelette boss crit0': r'''
t1 fr | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 77 | À son tour, Squelette attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 77 | On its turn, Skeleton will attack the hero for 77 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 77 damage and apply 1 Weakness.
t1 | heros 4923/0 statuts weakness:1:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t2 fr | e2d3/ffc0392b/96/false/false | Attaque Dévastatrice : 96 | À son tour, Squelette attaquera le héros pour 96 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 96 dégâts.
t2 en | e2d3/ffc0392b/96/false/false | Devastating Attack: 96 | On its turn, Skeleton will attack the hero for 96 damage. | Devastating Attack | Will attack the hero for 96 damage.
t2 | heros 4827/0 statuts weakness:1:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t3 fr | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 77 | À son tour, Squelette attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 77 | On its turn, Skeleton will attack the hero for 77 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 77 damage and apply 1 Weakness.
t3 | heros 4750/0 statuts weakness:2:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t4 fr | e2d3/ffc0392b/96/false/false | Attaque Dévastatrice : 96 | À son tour, Squelette attaquera le héros pour 96 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 96 dégâts.
t4 en | e2d3/ffc0392b/96/false/false | Devastating Attack: 96 | On its turn, Skeleton will attack the hero for 96 damage. | Devastating Attack | Will attack the hero for 96 damage.
t4 | heros 4654/0 statuts weakness:2:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false''',
    'orc normal crit0': r'''
t1 fr | e293/ffff7675/8/false/false | Attaque : 8 | À son tour, Orc Furieux attaquera le héros pour 8 dégâts. | Attaque | Attaquera le héros pour 8 dégâts.
t1 en | e293/ffff7675/8/false/false | Attack: 8 | On its turn, Furious Orc will attack the hero for 8 damage. | Attack | Will attack the hero for 8 damage.
t1 | heros 4992/0 statuts  charges  coups  | ennemi 50 arm 0 M 8 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4992/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t3 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t3 | heros 4978/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:98:enemy:orc gel false
t4 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Orc Furieux attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t4 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Furious Orc will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t4 | heros 4968/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4968/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t6 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t6 | heros 4952/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:98:enemy:orc gel false''',
    'orc elite crit0': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4972/0 statuts  charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4972/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4928/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4898/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4898/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4852/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc boss crit0': r'''
t1 fr | e2d3/ffc0392b/77/false/false | Attaque Dévastatrice : 77 | À son tour, Orc Furieux attaquera le héros pour 77 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts.
t1 en | e2d3/ffc0392b/77/false/false | Devastating Attack: 77 | On its turn, Furious Orc will attack the hero for 77 damage. | Devastating Attack | Will attack the hero for 77 damage.
t1 | heros 4923/0 statuts  charges  coups  | ennemi 743 arm 0 M 77 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4923/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/118/false/false | Attaque Dévastatrice : 118 | À son tour, Orc Furieux attaquera le héros pour 118 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 118 dégâts.
t3 en | e2d3/ffc0392b/118/false/false | Devastating Attack: 118 | On its turn, Furious Orc will attack the hero for 118 damage. | Devastating Attack | Will attack the hero for 118 damage.
t3 | heros 4805/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/79/false/false | Attaque Dévastatrice : 79 | À son tour, Orc Furieux attaquera le héros pour 79 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 79 dégâts.
t4 en | e2d3/ffc0392b/79/false/false | Devastating Attack: 79 | On its turn, Furious Orc will attack the hero for 79 damage. | Devastating Attack | Will attack the hero for 79 damage.
t4 | heros 4726/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4726/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/120/false/false | Attaque Dévastatrice : 120 | À son tour, Orc Furieux attaquera le héros pour 120 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 120 dégâts.
t6 en | e2d3/ffc0392b/120/false/false | Devastating Attack: 120 | On its turn, Furious Orc will attack the hero for 120 damage. | Devastating Attack | Will attack the hero for 120 damage.
t6 | heros 4606/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:98:enemy:orc gel false''',
    'orc elite armure 5': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4977/0 statuts  charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4977/5 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4938/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4913/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4913/5 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4872/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc elite vulnerable 2': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4958/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4958/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4892/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4847/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4847/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4778/0 statuts vulnerable:2:99 charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc elite foudre 2': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4970/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4970/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4924/0 statuts shock:2:1 charges shock:2 coups 2,2 | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4892/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4892/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4844/0 statuts shock:2:1 charges shock:2 coups 2,2,2,2 | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc elite foudre 3': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4966/0 statuts shock:3:1 charges shock:3 coups 6 | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4966/0 statuts  charges shock:0 coups 6 | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4922/0 statuts  charges shock:0 coups 6 | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4892/0 statuts  charges shock:0 coups 6 | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4892/0 statuts  charges shock:0 coups 6 | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4846/0 statuts  charges shock:0 coups 6 | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc elite faiblesse 1': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4979/0 statuts  charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4979/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4946/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4923/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4923/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4888/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc elite puissance -3': r'''
t1 fr | e2d3/ffc0392b/25/false/false | Attaque Dévastatrice : 25 | À son tour, Orc Furieux attaquera le héros pour 25 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 25 dégâts.
t1 en | e2d3/ffc0392b/25/false/false | Devastating Attack: 25 | On its turn, Furious Orc will attack the hero for 25 damage. | Devastating Attack | Will attack the hero for 25 damage.
t1 | heros 4975/0 statuts  charges  coups  | ennemi 240 arm 0 M 25 might -3:99:null gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4975/0 statuts  charges  coups  | ennemi 240 arm 0 M 27 might -3:98:null,2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/41/false/false | Attaque Dévastatrice : 41 | À son tour, Orc Furieux attaquera le héros pour 41 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 41 dégâts.
t3 en | e2d3/ffc0392b/41/false/false | Devastating Attack: 41 | On its turn, Furious Orc will attack the hero for 41 damage. | Devastating Attack | Will attack the hero for 41 damage.
t3 | heros 4934/0 statuts  charges  coups  | ennemi 240 arm 0 M 27 might -3:97:null,2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/27/false/false | Attaque Dévastatrice : 27 | À son tour, Orc Furieux attaquera le héros pour 27 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 27 dégâts.
t4 en | e2d3/ffc0392b/27/false/false | Devastating Attack: 27 | On its turn, Furious Orc will attack the hero for 27 damage. | Devastating Attack | Will attack the hero for 27 damage.
t4 | heros 4907/0 statuts  charges  coups  | ennemi 240 arm 0 M 27 might -3:96:null,2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4907/0 statuts  charges  coups  | ennemi 240 arm 0 M 29 might -3:95:null,4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/43/false/false | Attaque Dévastatrice : 43 | À son tour, Orc Furieux attaquera le héros pour 43 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 43 dégâts.
t6 en | e2d3/ffc0392b/43/false/false | Devastating Attack: 43 | On its turn, Furious Orc will attack the hero for 43 damage. | Devastating Attack | Will attack the hero for 43 damage.
t6 | heros 4864/0 statuts  charges  coups  | ennemi 240 arm 0 M 29 might -3:94:null,4:98:enemy:orc gel false''',
    'orc elite paladin ferveur': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4977/0 statuts might:2:2 charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4977/5 statuts might:2:2 charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4938/0 statuts might:4:2 charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4913/0 statuts might:6:2 charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4913/5 statuts might:6:2 charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4872/0 statuts might:8:2 charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc normal gele': r'''
t1 fr | e293/62ffffff/8/true/false | Attaque : 8 | Gelé : ne fait rien ce tour | Attaque | Gelé : ne fait rien ce tour
t1 en | e293/62ffffff/8/true/false | Attack: 8 | Frozen: does nothing this turn | Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 50 arm 0 M 8 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t3 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t3 | heros 4986/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:98:enemy:orc gel false
t4 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Orc Furieux attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t4 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Furious Orc will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t4 | heros 4976/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4976/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t6 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t6 | heros 4960/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:98:enemy:orc gel false''',
    'orc boss gele 6': r'''
t1 fr | e2d3/62ffffff/77/true/false | Attaque Dévastatrice : 77 | Gelé : ne fait rien ce tour | Attaque Dévastatrice | Gelé : ne fait rien ce tour
t1 en | e2d3/62ffffff/77/true/false | Devastating Attack: 77 | Frozen: does nothing this turn | Devastating Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 743 arm 0 M 77 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/118/false/false | Attaque Dévastatrice : 118 | À son tour, Orc Furieux attaquera le héros pour 118 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 118 dégâts.
t3 en | e2d3/ffc0392b/118/false/false | Devastating Attack: 118 | On its turn, Furious Orc will attack the hero for 118 damage. | Devastating Attack | Will attack the hero for 118 damage.
t3 | heros 4882/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/79/false/false | Attaque Dévastatrice : 79 | À son tour, Orc Furieux attaquera le héros pour 79 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 79 dégâts.
t4 en | e2d3/ffc0392b/79/false/false | Devastating Attack: 79 | On its turn, Furious Orc will attack the hero for 79 damage. | Devastating Attack | Will attack the hero for 79 damage.
t4 | heros 4803/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4803/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/120/false/false | Attaque Dévastatrice : 120 | À son tour, Orc Furieux attaquera le héros pour 120 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 120 dégâts.
t6 en | e2d3/ffc0392b/120/false/false | Devastating Attack: 120 | On its turn, Furious Orc will attack the hero for 120 damage. | Devastating Attack | Will attack the hero for 120 damage.
t6 | heros 4683/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:98:enemy:orc gel false''',
    'slime normal crit100': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4994/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false''',
    'slime elite crit100': r'''
t1 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t1 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t1 | heros 4979/0 statuts  charges  coups  | ennemi 86 arm 0 M 14 might  gel false
t2 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Slime attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t2 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Slime will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t2 | heros 4958/0 statuts  charges  coups  | ennemi 86 arm 0 M 14 might  gel false''',
    'slime boss crit100': r'''
t1 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Slime attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t1 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Slime will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t1 | heros 4941/0 statuts  charges  coups  | ennemi 267 arm 0 M 39 might  gel false
t2 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Slime attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t2 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Slime will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t2 | heros 4882/0 statuts  charges  coups  | ennemi 267 arm 0 M 39 might  gel false''',
    'gobelin normal crit100': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4992/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4984/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false''',
    'gobelin elite crit100': r'''
t1 fr | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 18 dégâts et lui volera 5 or.
t1 en | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 18 damage and steal 5 gold.
t1 | heros 4973/0 statuts  charges  coups  | ennemi 134 arm 0 M 18 might  gel false
t2 fr | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 18 | À son tour, Gobelin attaquera le héros pour 18 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 18 dégâts et lui volera 5 or.
t2 en | e6e3/ffe74c3c/18/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 18 | On its turn, Goblin will attack the hero for 18 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 18 damage and steal 5 gold.
t2 | heros 4946/0 statuts  charges  coups  | ennemi 134 arm 0 M 18 might  gel false''',
    'gobelin boss crit100': r'''
t1 fr | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 48 | À son tour, Gobelin attaquera le héros pour 48 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 48 | On its turn, Goblin will attack the hero for 48 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 48 damage and steal 5 gold.
t1 | heros 4928/0 statuts  charges  coups  | ennemi 416 arm 0 M 48 might  gel false
t2 fr | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 48 | À son tour, Gobelin attaquera le héros pour 48 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/48/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 48 | On its turn, Goblin will attack the hero for 48 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 48 damage and steal 5 gold.
t2 | heros 4856/0 statuts  charges  coups  | ennemi 416 arm 0 M 48 might  gel false''',
    'squelette normal crit100': r'''
t1 fr | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. | Attaque | Attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse.
t1 en | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attack: 8 | On its turn, Skeleton will attack the hero for 8 damage and apply 1 Weakness. | Attack | Will attack the hero for 8 damage and apply 1 Weakness.
t1 | heros 4988/0 statuts weakness:1:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t2 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Squelette attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t2 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Skeleton will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t2 | heros 4973/0 statuts weakness:1:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t3 fr | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. | Attaque | Attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse.
t3 en | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attack: 8 | On its turn, Skeleton will attack the hero for 8 damage and apply 1 Weakness. | Attack | Will attack the hero for 8 damage and apply 1 Weakness.
t3 | heros 4961/0 statuts weakness:2:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false
t4 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Squelette attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t4 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Skeleton will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t4 | heros 4946/0 statuts weakness:2:1 charges  coups  | ennemi 22 arm 0 M 8 might  gel false''',
    'squelette elite crit100': r'''
t1 fr | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 28 | À son tour, Squelette attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 28 | On its turn, Skeleton will attack the hero for 28 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 28 damage and apply 1 Weakness.
t1 | heros 4958/0 statuts weakness:1:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t2 fr | e2d3/ffc0392b/35/false/false | Attaque Dévastatrice : 35 | À son tour, Squelette attaquera le héros pour 35 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 35 dégâts.
t2 en | e2d3/ffc0392b/35/false/false | Devastating Attack: 35 | On its turn, Skeleton will attack the hero for 35 damage. | Devastating Attack | Will attack the hero for 35 damage.
t2 | heros 4905/0 statuts weakness:1:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t3 fr | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 28 | À son tour, Squelette attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/28/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 28 | On its turn, Skeleton will attack the hero for 28 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 28 damage and apply 1 Weakness.
t3 | heros 4863/0 statuts weakness:2:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false
t4 fr | e2d3/ffc0392b/35/false/false | Attaque Dévastatrice : 35 | À son tour, Squelette attaquera le héros pour 35 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 35 dégâts.
t4 en | e2d3/ffc0392b/35/false/false | Devastating Attack: 35 | On its turn, Skeleton will attack the hero for 35 damage. | Devastating Attack | Will attack the hero for 35 damage.
t4 | heros 4810/0 statuts weakness:2:1 charges  coups  | ennemi 106 arm 0 M 28 might  gel false''',
    'squelette boss crit100': r'''
t1 fr | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 77 | À son tour, Squelette attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 77 | On its turn, Skeleton will attack the hero for 77 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 77 damage and apply 1 Weakness.
t1 | heros 4884/0 statuts weakness:1:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t2 fr | e2d3/ffc0392b/96/false/false | Attaque Dévastatrice : 96 | À son tour, Squelette attaquera le héros pour 96 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 96 dégâts.
t2 en | e2d3/ffc0392b/96/false/false | Devastating Attack: 96 | On its turn, Skeleton will attack the hero for 96 damage. | Devastating Attack | Will attack the hero for 96 damage.
t2 | heros 4740/0 statuts weakness:1:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t3 fr | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 77 | À son tour, Squelette attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/77/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 77 | On its turn, Skeleton will attack the hero for 77 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 77 damage and apply 1 Weakness.
t3 | heros 4624/0 statuts weakness:2:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false
t4 fr | e2d3/ffc0392b/96/false/false | Attaque Dévastatrice : 96 | À son tour, Squelette attaquera le héros pour 96 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 96 dégâts.
t4 en | e2d3/ffc0392b/96/false/false | Devastating Attack: 96 | On its turn, Skeleton will attack the hero for 96 damage. | Devastating Attack | Will attack the hero for 96 damage.
t4 | heros 4480/0 statuts weakness:2:1 charges  coups  | ennemi 327 arm 0 M 77 might  gel false''',
    'orc normal crit100': r'''
t1 fr | e293/ffff7675/8/false/false | Attaque : 8 | À son tour, Orc Furieux attaquera le héros pour 8 dégâts. | Attaque | Attaquera le héros pour 8 dégâts.
t1 en | e293/ffff7675/8/false/false | Attack: 8 | On its turn, Furious Orc will attack the hero for 8 damage. | Attack | Will attack the hero for 8 damage.
t1 | heros 4988/0 statuts  charges  coups  | ennemi 50 arm 0 M 8 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:99:enemy:orc gel false
t3 fr | e6e3/ffe74c3c/14/false/false | Attaque Lourde : 14 | À son tour, Orc Furieux attaquera le héros pour 14 dégâts. | Attaque Lourde | Attaquera le héros pour 14 dégâts.
t3 en | e6e3/ffe74c3c/14/false/false | Heavy Attack: 14 | On its turn, Furious Orc will attack the hero for 14 damage. | Heavy Attack | Will attack the hero for 14 damage.
t3 | heros 4967/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:98:enemy:orc gel false
t4 fr | e293/ffff7675/10/false/false | Attaque : 10 | À son tour, Orc Furieux attaquera le héros pour 10 dégâts. | Attaque | Attaquera le héros pour 10 dégâts.
t4 en | e293/ffff7675/10/false/false | Attack: 10 | On its turn, Furious Orc will attack the hero for 10 damage. | Attack | Will attack the hero for 10 damage.
t4 | heros 4952/0 statuts  charges  coups  | ennemi 50 arm 0 M 10 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4952/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:99:enemy:orc gel false
t6 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Orc Furieux attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t6 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Furious Orc will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t6 | heros 4928/0 statuts  charges  coups  | ennemi 50 arm 0 M 12 might 4:98:enemy:orc gel false''',
    'orc elite crit100': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4958/0 statuts  charges  coups  | ennemi 240 arm 0 M 28 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4958/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/44/false/false | Attaque Dévastatrice : 44 | À son tour, Orc Furieux attaquera le héros pour 44 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 44 dégâts.
t3 en | e2d3/ffc0392b/44/false/false | Devastating Attack: 44 | On its turn, Furious Orc will attack the hero for 44 damage. | Devastating Attack | Will attack the hero for 44 damage.
t3 | heros 4892/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4847/0 statuts  charges  coups  | ennemi 240 arm 0 M 30 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4847/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t6 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t6 | heros 4778/0 statuts  charges  coups  | ennemi 240 arm 0 M 32 might 4:98:enemy:orc gel false''',
    'orc boss crit100': r'''
t1 fr | e2d3/ffc0392b/77/false/false | Attaque Dévastatrice : 77 | À son tour, Orc Furieux attaquera le héros pour 77 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 77 dégâts.
t1 en | e2d3/ffc0392b/77/false/false | Devastating Attack: 77 | On its turn, Furious Orc will attack the hero for 77 damage. | Devastating Attack | Will attack the hero for 77 damage.
t1 | heros 4884/0 statuts  charges  coups  | ennemi 743 arm 0 M 77 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4884/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/118/false/false | Attaque Dévastatrice : 118 | À son tour, Orc Furieux attaquera le héros pour 118 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 118 dégâts.
t3 en | e2d3/ffc0392b/118/false/false | Devastating Attack: 118 | On its turn, Furious Orc will attack the hero for 118 damage. | Devastating Attack | Will attack the hero for 118 damage.
t3 | heros 4707/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/79/false/false | Attaque Dévastatrice : 79 | À son tour, Orc Furieux attaquera le héros pour 79 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 79 dégâts.
t4 en | e2d3/ffc0392b/79/false/false | Devastating Attack: 79 | On its turn, Furious Orc will attack the hero for 79 damage. | Devastating Attack | Will attack the hero for 79 damage.
t4 | heros 4588/0 statuts  charges  coups  | ennemi 743 arm 0 M 79 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4588/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/120/false/false | Attaque Dévastatrice : 120 | À son tour, Orc Furieux attaquera le héros pour 120 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 120 dégâts.
t6 en | e2d3/ffc0392b/120/false/false | Devastating Attack: 120 | On its turn, Furious Orc will attack the hero for 120 damage. | Devastating Attack | Will attack the hero for 120 damage.
t6 | heros 4408/0 statuts  charges  coups  | ennemi 743 arm 0 M 81 might 4:98:enemy:orc gel false''',
};
