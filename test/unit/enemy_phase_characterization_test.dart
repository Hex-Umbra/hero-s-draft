import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/services/effect_resolver.dart';
import 'package:roguelike_card_game/game/systems/charge_rules.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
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

    // Le combat normal joue a m = 1 et k = 0, comme en 0.6.6 ; l elite de
    // l acte 7 et le boss de l acte 10, seuls, prennent tout le budget de
    // leur noeud (spec P-05 vague 7, A11, A14).
    final (act, isBoss, isElite) = switch (combat) {
      'normal' => (1, false, false),
      'elite' => (7, false, true),
      'boss' => (10, true, false),
      _ => throw ArgumentError(combat),
    };
    final data = registry.enemies.singleWhere((e) => e.id == enemyId);
    final alone = combat == 'normal'
        ? null
        : EncounterSystem.alone(
            registry.encounterRules!,
            data,
            act: act,
            isBoss: isBoss,
            isElite: isElite,
          );
    var enemy = CombatController.scaledEnemy(
      data,
      coefficient: alone?.coefficient ?? 1,
      openTierSteps: alone?.openTierSteps ?? 0,
      isBoss: isBoss,
      families: registry.encounterRules!.families,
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

/// Les traces mesurées sur le code de `725421fb`, avant la bascule ; celles
/// d'élite et de boss réenregistrées au partage du budget (spec P-05 vague 7,
/// A11), puis aux familles d'effets (A17) — les dégâts à m exact, la durée
/// de la Faiblesse et la Puissance de l'Orc à + k —, les traces normales
/// inchangées.
const Map<String, String> _measured = {
    'slime normal crit0': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4996/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4992/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false''',
    'slime elite crit0': r'''
t1 fr | e2d3/ffc0392b/87/false/false | Attaque Dévastatrice : 87 | À son tour, Slime attaquera le héros pour 87 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 87 dégâts.
t1 en | e2d3/ffc0392b/87/false/false | Devastating Attack: 87 | On its turn, Slime will attack the hero for 87 damage. | Devastating Attack | Will attack the hero for 87 damage.
t1 | heros 4913/0 statuts  charges  coups  | ennemi 392 arm 0 M 87 might  gel false
t2 fr | e2d3/ffc0392b/87/false/false | Attaque Dévastatrice : 87 | À son tour, Slime attaquera le héros pour 87 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 87 dégâts.
t2 en | e2d3/ffc0392b/87/false/false | Devastating Attack: 87 | On its turn, Slime will attack the hero for 87 damage. | Devastating Attack | Will attack the hero for 87 damage.
t2 | heros 4826/0 statuts  charges  coups  | ennemi 392 arm 0 M 87 might  gel false''',
    'slime boss crit0': r'''
t1 fr | e2d3/ffc0392b/168/false/false | Attaque Dévastatrice : 168 | À son tour, Slime attaquera le héros pour 168 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 168 dégâts.
t1 en | e2d3/ffc0392b/168/false/false | Devastating Attack: 168 | On its turn, Slime will attack the hero for 168 damage. | Devastating Attack | Will attack the hero for 168 damage.
t1 | heros 4832/0 statuts  charges  coups  | ennemi 755 arm 0 M 168 might  gel false
t2 fr | e2d3/ffc0392b/168/false/false | Attaque Dévastatrice : 168 | À son tour, Slime attaquera le héros pour 168 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 168 dégâts.
t2 en | e2d3/ffc0392b/168/false/false | Devastating Attack: 168 | On its turn, Slime will attack the hero for 168 damage. | Devastating Attack | Will attack the hero for 168 damage.
t2 | heros 4664/0 statuts  charges  coups  | ennemi 755 arm 0 M 168 might  gel false''',
    'gobelin normal crit0': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4995/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4990/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false''',
    'gobelin elite crit0': r'''
t1 fr | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 69 | À son tour, Gobelin attaquera le héros pour 69 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 69 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 69 | On its turn, Goblin will attack the hero for 69 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 69 damage and steal 5 gold.
t1 | heros 4931/0 statuts  charges  coups  | ennemi 384 arm 0 M 69 might  gel false
t2 fr | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 69 | À son tour, Gobelin attaquera le héros pour 69 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 69 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 69 | On its turn, Goblin will attack the hero for 69 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 69 damage and steal 5 gold.
t2 | heros 4862/0 statuts  charges  coups  | ennemi 384 arm 0 M 69 might  gel false''',
    'gobelin boss crit0': r'''
t1 fr | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 132 | À son tour, Gobelin attaquera le héros pour 132 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 132 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 132 | On its turn, Goblin will attack the hero for 132 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 132 damage and steal 5 gold.
t1 | heros 4868/0 statuts  charges  coups  | ennemi 740 arm 0 M 132 might  gel false
t2 fr | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 132 | À son tour, Gobelin attaquera le héros pour 132 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 132 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 132 | On its turn, Goblin will attack the hero for 132 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 132 damage and steal 5 gold.
t2 | heros 4736/0 statuts  charges  coups  | ennemi 740 arm 0 M 132 might  gel false''',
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
t1 fr | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 67 | À son tour, Squelette attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 67 | On its turn, Skeleton will attack the hero for 67 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 67 damage and apply 1 Weakness.
t1 | heros 4933/0 statuts weakness:1:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t2 fr | e2d3/ffc0392b/83/false/false | Attaque Dévastatrice : 83 | À son tour, Squelette attaquera le héros pour 83 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 83 dégâts.
t2 en | e2d3/ffc0392b/83/false/false | Devastating Attack: 83 | On its turn, Skeleton will attack the hero for 83 damage. | Devastating Attack | Will attack the hero for 83 damage.
t2 | heros 4850/0 statuts weakness:1:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t3 fr | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 67 | À son tour, Squelette attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 67 | On its turn, Skeleton will attack the hero for 67 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 67 damage and apply 1 Weakness.
t3 | heros 4783/0 statuts weakness:2:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t4 fr | e2d3/ffc0392b/83/false/false | Attaque Dévastatrice : 83 | À son tour, Squelette attaquera le héros pour 83 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 83 dégâts.
t4 en | e2d3/ffc0392b/83/false/false | Devastating Attack: 83 | On its turn, Skeleton will attack the hero for 83 damage. | Devastating Attack | Will attack the hero for 83 damage.
t4 | heros 4700/0 statuts weakness:2:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false''',
    'squelette boss crit0': r'''
t1 fr | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 129 | À son tour, Squelette attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 129 | On its turn, Skeleton will attack the hero for 129 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 129 damage and apply 1 Weakness.
t1 | heros 4871/0 statuts weakness:1:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t2 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Squelette attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t2 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Skeleton will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t2 | heros 4710/0 statuts weakness:1:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t3 fr | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 129 | À son tour, Squelette attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 129 | On its turn, Skeleton will attack the hero for 129 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 129 damage and apply 1 Weakness.
t3 | heros 4581/0 statuts weakness:2:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t4 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Squelette attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t4 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Skeleton will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t4 | heros 4420/0 statuts weakness:2:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false''',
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
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4946/0 statuts  charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4946/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4862/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4806/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4806/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4720/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc boss crit0': r'''
t1 fr | e2d3/ffc0392b/105/false/false | Attaque Dévastatrice : 105 | À son tour, Orc Furieux attaquera le héros pour 105 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 105 dégâts.
t1 en | e2d3/ffc0392b/105/false/false | Devastating Attack: 105 | On its turn, Furious Orc will attack the hero for 105 damage. | Devastating Attack | Will attack the hero for 105 damage.
t1 | heros 4895/0 statuts  charges  coups  | ennemi 656 arm 0 M 105 might  gel false
t2 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t2 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t2 | heros 4895/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Orc Furieux attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t3 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Furious Orc will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t3 | heros 4734/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/108/false/false | Attaque Dévastatrice : 108 | À son tour, Orc Furieux attaquera le héros pour 108 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 108 dégâts.
t4 en | e2d3/ffc0392b/108/false/false | Devastating Attack: 108 | On its turn, Furious Orc will attack the hero for 108 damage. | Devastating Attack | Will attack the hero for 108 damage.
t4 | heros 4626/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t5 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t5 | heros 4626/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/164/false/false | Attaque Dévastatrice : 164 | À son tour, Orc Furieux attaquera le héros pour 164 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 164 dégâts.
t6 en | e2d3/ffc0392b/164/false/false | Devastating Attack: 164 | On its turn, Furious Orc will attack the hero for 164 damage. | Devastating Attack | Will attack the hero for 164 damage.
t6 | heros 4462/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:98:enemy:orc gel false''',
    'orc elite armure 5': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4951/0 statuts  charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4951/5 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4872/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4821/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4821/5 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4740/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc elite vulnerable 2': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4919/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4919/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4793/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4709/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4709/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4580/0 statuts vulnerable:2:99 charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc elite foudre 2': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4944/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4944/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4858/0 statuts shock:2:1 charges shock:2 coups 2,2 | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4800/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4800/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4712/0 statuts shock:2:1 charges shock:2 coups 2,2,2,2 | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc elite foudre 3': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4940/0 statuts shock:3:1 charges shock:3 coups 6 | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4940/0 statuts  charges shock:0 coups 6 | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4856/0 statuts  charges shock:0 coups 6 | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4800/0 statuts  charges shock:0 coups 6 | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4800/0 statuts  charges shock:0 coups 6 | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4714/0 statuts  charges shock:0 coups 6 | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc elite faiblesse 1': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4959/0 statuts  charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4959/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4896/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4854/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4854/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4789/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc elite puissance -3': r'''
t1 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t1 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t1 | heros 4949/0 statuts  charges  coups  | ennemi 340 arm 0 M 51 might -3:99:null gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4949/0 statuts  charges  coups  | ennemi 340 arm 0 M 53 might -3:98:null,2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/81/false/false | Attaque Dévastatrice : 81 | À son tour, Orc Furieux attaquera le héros pour 81 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 81 dégâts.
t3 en | e2d3/ffc0392b/81/false/false | Devastating Attack: 81 | On its turn, Furious Orc will attack the hero for 81 damage. | Devastating Attack | Will attack the hero for 81 damage.
t3 | heros 4868/0 statuts  charges  coups  | ennemi 340 arm 0 M 53 might -3:97:null,2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/53/false/false | Attaque Dévastatrice : 53 | À son tour, Orc Furieux attaquera le héros pour 53 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 53 dégâts.
t4 en | e2d3/ffc0392b/53/false/false | Devastating Attack: 53 | On its turn, Furious Orc will attack the hero for 53 damage. | Devastating Attack | Will attack the hero for 53 damage.
t4 | heros 4815/0 statuts  charges  coups  | ennemi 340 arm 0 M 53 might -3:96:null,2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4815/0 statuts  charges  coups  | ennemi 340 arm 0 M 55 might -3:95:null,4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/83/false/false | Attaque Dévastatrice : 83 | À son tour, Orc Furieux attaquera le héros pour 83 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 83 dégâts.
t6 en | e2d3/ffc0392b/83/false/false | Devastating Attack: 83 | On its turn, Furious Orc will attack the hero for 83 damage. | Devastating Attack | Will attack the hero for 83 damage.
t6 | heros 4732/0 statuts  charges  coups  | ennemi 340 arm 0 M 55 might -3:94:null,4:98:enemy:orc gel false''',
    'orc elite paladin ferveur': r'''
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4951/0 statuts might:2:2 charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4951/5 statuts might:2:2 charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4872/0 statuts might:4:2 charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4821/0 statuts might:6:2 charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4821/5 statuts might:6:2 charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4740/0 statuts might:8:2 charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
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
t1 fr | e2d3/62ffffff/105/true/false | Attaque Dévastatrice : 105 | Gelé : ne fait rien ce tour | Attaque Dévastatrice | Gelé : ne fait rien ce tour
t1 en | e2d3/62ffffff/105/true/false | Devastating Attack: 105 | Frozen: does nothing this turn | Devastating Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 656 arm 0 M 105 might  gel false
t2 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t2 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Orc Furieux attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t3 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Furious Orc will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t3 | heros 4839/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/108/false/false | Attaque Dévastatrice : 108 | À son tour, Orc Furieux attaquera le héros pour 108 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 108 dégâts.
t4 en | e2d3/ffc0392b/108/false/false | Devastating Attack: 108 | On its turn, Furious Orc will attack the hero for 108 damage. | Devastating Attack | Will attack the hero for 108 damage.
t4 | heros 4731/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t5 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t5 | heros 4731/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/164/false/false | Attaque Dévastatrice : 164 | À son tour, Orc Furieux attaquera le héros pour 164 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 164 dégâts.
t6 en | e2d3/ffc0392b/164/false/false | Devastating Attack: 164 | On its turn, Furious Orc will attack the hero for 164 damage. | Devastating Attack | Will attack the hero for 164 damage.
t6 | heros 4567/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:98:enemy:orc gel false''',
    'slime normal crit100': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4994/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 18 arm 0 M 4 might  gel false''',
    'slime elite crit100': r'''
t1 fr | e2d3/ffc0392b/87/false/false | Attaque Dévastatrice : 87 | À son tour, Slime attaquera le héros pour 87 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 87 dégâts.
t1 en | e2d3/ffc0392b/87/false/false | Devastating Attack: 87 | On its turn, Slime will attack the hero for 87 damage. | Devastating Attack | Will attack the hero for 87 damage.
t1 | heros 4869/0 statuts  charges  coups  | ennemi 392 arm 0 M 87 might  gel false
t2 fr | e2d3/ffc0392b/87/false/false | Attaque Dévastatrice : 87 | À son tour, Slime attaquera le héros pour 87 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 87 dégâts.
t2 en | e2d3/ffc0392b/87/false/false | Devastating Attack: 87 | On its turn, Slime will attack the hero for 87 damage. | Devastating Attack | Will attack the hero for 87 damage.
t2 | heros 4738/0 statuts  charges  coups  | ennemi 392 arm 0 M 87 might  gel false''',
    'slime boss crit100': r'''
t1 fr | e2d3/ffc0392b/168/false/false | Attaque Dévastatrice : 168 | À son tour, Slime attaquera le héros pour 168 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 168 dégâts.
t1 en | e2d3/ffc0392b/168/false/false | Devastating Attack: 168 | On its turn, Slime will attack the hero for 168 damage. | Devastating Attack | Will attack the hero for 168 damage.
t1 | heros 4748/0 statuts  charges  coups  | ennemi 755 arm 0 M 168 might  gel false
t2 fr | e2d3/ffc0392b/168/false/false | Attaque Dévastatrice : 168 | À son tour, Slime attaquera le héros pour 168 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 168 dégâts.
t2 en | e2d3/ffc0392b/168/false/false | Devastating Attack: 168 | On its turn, Slime will attack the hero for 168 damage. | Devastating Attack | Will attack the hero for 168 damage.
t2 | heros 4496/0 statuts  charges  coups  | ennemi 755 arm 0 M 168 might  gel false''',
    'gobelin normal crit100': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4992/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4984/0 statuts  charges  coups  | ennemi 28 arm 0 M 5 might  gel false''',
    'gobelin elite crit100': r'''
t1 fr | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 69 | À son tour, Gobelin attaquera le héros pour 69 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 69 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 69 | On its turn, Goblin will attack the hero for 69 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 69 damage and steal 5 gold.
t1 | heros 4896/0 statuts  charges  coups  | ennemi 384 arm 0 M 69 might  gel false
t2 fr | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 69 | À son tour, Gobelin attaquera le héros pour 69 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 69 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/69/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 69 | On its turn, Goblin will attack the hero for 69 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 69 damage and steal 5 gold.
t2 | heros 4792/0 statuts  charges  coups  | ennemi 384 arm 0 M 69 might  gel false''',
    'gobelin boss crit100': r'''
t1 fr | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 132 | À son tour, Gobelin attaquera le héros pour 132 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 132 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 132 | On its turn, Goblin will attack the hero for 132 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 132 damage and steal 5 gold.
t1 | heros 4802/0 statuts  charges  coups  | ennemi 740 arm 0 M 132 might  gel false
t2 fr | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 132 | À son tour, Gobelin attaquera le héros pour 132 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 132 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/132/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 132 | On its turn, Goblin will attack the hero for 132 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 132 damage and steal 5 gold.
t2 | heros 4604/0 statuts  charges  coups  | ennemi 740 arm 0 M 132 might  gel false''',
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
t1 fr | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 67 | À son tour, Squelette attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 67 | On its turn, Skeleton will attack the hero for 67 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 67 damage and apply 1 Weakness.
t1 | heros 4899/0 statuts weakness:1:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t2 fr | e2d3/ffc0392b/83/false/false | Attaque Dévastatrice : 83 | À son tour, Squelette attaquera le héros pour 83 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 83 dégâts.
t2 en | e2d3/ffc0392b/83/false/false | Devastating Attack: 83 | On its turn, Skeleton will attack the hero for 83 damage. | Devastating Attack | Will attack the hero for 83 damage.
t2 | heros 4774/0 statuts weakness:1:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t3 fr | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 67 | À son tour, Squelette attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 67 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/67/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 67 | On its turn, Skeleton will attack the hero for 67 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 67 damage and apply 1 Weakness.
t3 | heros 4673/0 statuts weakness:2:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false
t4 fr | e2d3/ffc0392b/83/false/false | Attaque Dévastatrice : 83 | À son tour, Squelette attaquera le héros pour 83 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 83 dégâts.
t4 en | e2d3/ffc0392b/83/false/false | Devastating Attack: 83 | On its turn, Skeleton will attack the hero for 83 damage. | Devastating Attack | Will attack the hero for 83 damage.
t4 | heros 4548/0 statuts weakness:2:1 charges  coups  | ennemi 184 arm 0 M 67 might  gel false''',
    'squelette boss crit100': r'''
t1 fr | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 129 | À son tour, Squelette attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 129 | On its turn, Skeleton will attack the hero for 129 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 129 damage and apply 1 Weakness.
t1 | heros 4806/0 statuts weakness:1:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t2 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Squelette attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t2 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Skeleton will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t2 | heros 4564/0 statuts weakness:1:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t3 fr | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 129 | À son tour, Squelette attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 129 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/129/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 129 | On its turn, Skeleton will attack the hero for 129 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 129 damage and apply 1 Weakness.
t3 | heros 4370/0 statuts weakness:2:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false
t4 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Squelette attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t4 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Skeleton will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t4 | heros 4128/0 statuts weakness:2:3 charges  coups  | ennemi 354 arm 0 M 129 might  gel false''',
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
t1 fr | e2d3/ffc0392b/54/false/false | Attaque Dévastatrice : 54 | À son tour, Orc Furieux attaquera le héros pour 54 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 54 dégâts.
t1 en | e2d3/ffc0392b/54/false/false | Devastating Attack: 54 | On its turn, Furious Orc will attack the hero for 54 damage. | Devastating Attack | Will attack the hero for 54 damage.
t1 | heros 4919/0 statuts  charges  coups  | ennemi 340 arm 0 M 54 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4919/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/84/false/false | Attaque Dévastatrice : 84 | À son tour, Orc Furieux attaquera le héros pour 84 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 84 dégâts.
t3 en | e2d3/ffc0392b/84/false/false | Devastating Attack: 84 | On its turn, Furious Orc will attack the hero for 84 damage. | Devastating Attack | Will attack the hero for 84 damage.
t3 | heros 4793/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/56/false/false | Attaque Dévastatrice : 56 | À son tour, Orc Furieux attaquera le héros pour 56 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 56 dégâts.
t4 en | e2d3/ffc0392b/56/false/false | Devastating Attack: 56 | On its turn, Furious Orc will attack the hero for 56 damage. | Devastating Attack | Will attack the hero for 56 damage.
t4 | heros 4709/0 statuts  charges  coups  | ennemi 340 arm 0 M 56 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4709/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/86/false/false | Attaque Dévastatrice : 86 | À son tour, Orc Furieux attaquera le héros pour 86 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 86 dégâts.
t6 en | e2d3/ffc0392b/86/false/false | Devastating Attack: 86 | On its turn, Furious Orc will attack the hero for 86 damage. | Devastating Attack | Will attack the hero for 86 damage.
t6 | heros 4580/0 statuts  charges  coups  | ennemi 340 arm 0 M 58 might 4:98:enemy:orc gel false''',
    'orc boss crit100': r'''
t1 fr | e2d3/ffc0392b/105/false/false | Attaque Dévastatrice : 105 | À son tour, Orc Furieux attaquera le héros pour 105 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 105 dégâts.
t1 en | e2d3/ffc0392b/105/false/false | Devastating Attack: 105 | On its turn, Furious Orc will attack the hero for 105 damage. | Devastating Attack | Will attack the hero for 105 damage.
t1 | heros 4842/0 statuts  charges  coups  | ennemi 656 arm 0 M 105 might  gel false
t2 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t2 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t2 | heros 4842/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/161/false/false | Attaque Dévastatrice : 161 | À son tour, Orc Furieux attaquera le héros pour 161 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 161 dégâts.
t3 en | e2d3/ffc0392b/161/false/false | Devastating Attack: 161 | On its turn, Furious Orc will attack the hero for 161 damage. | Devastating Attack | Will attack the hero for 161 damage.
t3 | heros 4600/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/108/false/false | Attaque Dévastatrice : 108 | À son tour, Orc Furieux attaquera le héros pour 108 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 108 dégâts.
t4 en | e2d3/ffc0392b/108/false/false | Devastating Attack: 108 | On its turn, Furious Orc will attack the hero for 108 damage. | Devastating Attack | Will attack the hero for 108 damage.
t4 | heros 4438/0 statuts  charges  coups  | ennemi 656 arm 0 M 108 might 3:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+3/false/false | Buff Puissance : +3 | À son tour, Orc Furieux gagnera 3 de Puissance. | Buff Puissance | Gagnera 3 de Puissance.
t5 en | e67f/ffe040fb/+3/false/false | Buff Might: +3 | On its turn, Furious Orc will gain 3 Might. | Buff Might | Will gain 3 Might.
t5 | heros 4438/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/164/false/false | Attaque Dévastatrice : 164 | À son tour, Orc Furieux attaquera le héros pour 164 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 164 dégâts.
t6 en | e2d3/ffc0392b/164/false/false | Devastating Attack: 164 | On its turn, Furious Orc will attack the hero for 164 damage. | Devastating Attack | Will attack the hero for 164 damage.
t6 | heros 4192/0 statuts  charges  coups  | ennemi 656 arm 0 M 111 might 6:98:enemy:orc gel false''',
};
