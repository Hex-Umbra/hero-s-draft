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

    // Le combat normal joue a m = 1 et k = 0, pose ici, comme en 0.6.6 ;
    // l elite de l acte 7 et le boss de l acte 10, seuls, prennent le m et
    // le k de leur noeud, ses tiers lus trois actes en avance (vague 7,
    // lot 2, C3, C6, C9, C17) : m 3,9 et k 1 au tier 1 a l elite, m 7,6 et
    // k 2 au tier 1 au boss.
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
/// A11), aux familles d'effets (A17) — les dégâts à m exact, la durée de la
/// Faiblesse et la Puissance de l'Orc à + k —, puis au m par acte (vague 7,
/// lot 2, C3, C9) : seuls leurs nombres ont bougé, PV, coups, doses et
/// paliers d'attaque qu'ils lisent ; les traces normales inchangées.
const Map<String, String> _measured = {
    'slime normal crit0': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4996/0 statuts  charges  coups  | ennemi 27 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4992/0 statuts  charges  coups  | ennemi 27 arm 0 M 4 might  gel false''',
    'slime elite crit0': r'''
t1 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Slime attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t1 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Slime will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t1 | heros 4984/0 statuts  charges  coups  | ennemi 105 arm 0 M 16 might  gel false
t2 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Slime attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t2 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Slime will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t2 | heros 4968/0 statuts  charges  coups  | ennemi 105 arm 0 M 16 might  gel false''',
    'slime boss crit0': r'''
t1 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Slime attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t1 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Slime will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t1 | heros 4970/0 statuts  charges  coups  | ennemi 205 arm 0 M 30 might  gel false
t2 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Slime attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t2 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Slime will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t2 | heros 4940/0 statuts  charges  coups  | ennemi 205 arm 0 M 30 might  gel false''',
    'gobelin normal crit0': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4995/0 statuts  charges  coups  | ennemi 42 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4990/0 statuts  charges  coups  | ennemi 42 arm 0 M 5 might  gel false''',
    'gobelin elite crit0': r'''
t1 fr | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 19 | À son tour, Gobelin attaquera le héros pour 19 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 19 dégâts et lui volera 5 or.
t1 en | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 19 | On its turn, Goblin will attack the hero for 19 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 19 damage and steal 5 gold.
t1 | heros 4981/0 statuts  charges  coups  | ennemi 164 arm 0 M 19 might  gel false
t2 fr | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 19 | À son tour, Gobelin attaquera le héros pour 19 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 19 dégâts et lui volera 5 or.
t2 en | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 19 | On its turn, Goblin will attack the hero for 19 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 19 damage and steal 5 gold.
t2 | heros 4962/0 statuts  charges  coups  | ennemi 164 arm 0 M 19 might  gel false''',
    'gobelin boss crit0': r'''
t1 fr | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 38 | À son tour, Gobelin attaquera le héros pour 38 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 38 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 38 | On its turn, Goblin will attack the hero for 38 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 38 damage and steal 5 gold.
t1 | heros 4962/0 statuts  charges  coups  | ennemi 319 arm 0 M 38 might  gel false
t2 fr | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 38 | À son tour, Gobelin attaquera le héros pour 38 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 38 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 38 | On its turn, Goblin will attack the hero for 38 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 38 damage and steal 5 gold.
t2 | heros 4924/0 statuts  charges  coups  | ennemi 319 arm 0 M 38 might  gel false''',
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
t1 fr | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 31 | À son tour, Squelette attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 31 | On its turn, Skeleton will attack the hero for 31 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 31 damage and apply 1 Weakness.
t1 | heros 4969/0 statuts weakness:1:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t2 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Squelette attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t2 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Skeleton will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t2 | heros 4930/0 statuts weakness:1:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t3 fr | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 31 | À son tour, Squelette attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 31 | On its turn, Skeleton will attack the hero for 31 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 31 damage and apply 1 Weakness.
t3 | heros 4899/0 statuts weakness:2:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t4 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Squelette attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t4 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Skeleton will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t4 | heros 4860/0 statuts weakness:2:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false''',
    'squelette boss crit0': r'''
t1 fr | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 61 | À son tour, Squelette attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 61 | On its turn, Skeleton will attack the hero for 61 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 61 damage and apply 1 Weakness.
t1 | heros 4939/0 statuts weakness:1:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t2 fr | e2d3/ffc0392b/76/false/false | Attaque Dévastatrice : 76 | À son tour, Squelette attaquera le héros pour 76 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 76 dégâts.
t2 en | e2d3/ffc0392b/76/false/false | Devastating Attack: 76 | On its turn, Skeleton will attack the hero for 76 damage. | Devastating Attack | Will attack the hero for 76 damage.
t2 | heros 4863/0 statuts weakness:1:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t3 fr | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 61 | À son tour, Squelette attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 61 | On its turn, Skeleton will attack the hero for 61 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 61 damage and apply 1 Weakness.
t3 | heros 4802/0 statuts weakness:2:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t4 fr | e2d3/ffc0392b/76/false/false | Attaque Dévastatrice : 76 | À son tour, Squelette attaquera le héros pour 76 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 76 dégâts.
t4 en | e2d3/ffc0392b/76/false/false | Devastating Attack: 76 | On its turn, Skeleton will attack the hero for 76 damage. | Devastating Attack | Will attack the hero for 76 damage.
t4 | heros 4726/0 statuts weakness:2:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false''',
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
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4969/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4969/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4920/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4887/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4887/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4836/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc boss crit0': r'''
t1 fr | e2d3/ffc0392b/61/false/false | Attaque Dévastatrice : 61 | À son tour, Orc Furieux attaquera le héros pour 61 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts.
t1 en | e2d3/ffc0392b/61/false/false | Devastating Attack: 61 | On its turn, Furious Orc will attack the hero for 61 damage. | Devastating Attack | Will attack the hero for 61 damage.
t1 | heros 4939/0 statuts  charges  coups  | ennemi 380 arm 0 M 61 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4939/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/93/false/false | Attaque Dévastatrice : 93 | À son tour, Orc Furieux attaquera le héros pour 93 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 93 dégâts.
t3 en | e2d3/ffc0392b/93/false/false | Devastating Attack: 93 | On its turn, Furious Orc will attack the hero for 93 damage. | Devastating Attack | Will attack the hero for 93 damage.
t3 | heros 4846/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/63/false/false | Attaque Dévastatrice : 63 | À son tour, Orc Furieux attaquera le héros pour 63 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 63 dégâts.
t4 en | e2d3/ffc0392b/63/false/false | Devastating Attack: 63 | On its turn, Furious Orc will attack the hero for 63 damage. | Devastating Attack | Will attack the hero for 63 damage.
t4 | heros 4783/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4783/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/95/false/false | Attaque Dévastatrice : 95 | À son tour, Orc Furieux attaquera le héros pour 95 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 95 dégâts.
t6 en | e2d3/ffc0392b/95/false/false | Devastating Attack: 95 | On its turn, Furious Orc will attack the hero for 95 damage. | Devastating Attack | Will attack the hero for 95 damage.
t6 | heros 4688/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:98:enemy:orc gel false''',
    'orc elite armure 5': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4974/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4974/5 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4930/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4902/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4902/5 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4856/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc elite vulnerable 2': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4953/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4953/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4879/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4829/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4829/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4752/0 statuts vulnerable:2:99 charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc elite foudre 2': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4967/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4967/0 statuts shock:2:1 charges shock:2 coups 2 | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4916/0 statuts shock:2:1 charges shock:2 coups 2,2 | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4881/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4881/0 statuts shock:2:1 charges shock:2 coups 2,2,2 | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4828/0 statuts shock:2:1 charges shock:2 coups 2,2,2,2 | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc elite foudre 3': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4963/0 statuts shock:3:1 charges shock:3 coups 6 | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4963/0 statuts  charges shock:0 coups 6 | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4914/0 statuts  charges shock:0 coups 6 | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4881/0 statuts  charges shock:0 coups 6 | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4881/0 statuts  charges shock:0 coups 6 | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4830/0 statuts  charges shock:0 coups 6 | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc elite faiblesse 1': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4977/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4977/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4940/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4915/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4915/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4877/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc elite puissance -3': r'''
t1 fr | e2d3/ffc0392b/28/false/false | Attaque Dévastatrice : 28 | À son tour, Orc Furieux attaquera le héros pour 28 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 28 dégâts.
t1 en | e2d3/ffc0392b/28/false/false | Devastating Attack: 28 | On its turn, Furious Orc will attack the hero for 28 damage. | Devastating Attack | Will attack the hero for 28 damage.
t1 | heros 4972/0 statuts  charges  coups  | ennemi 195 arm 0 M 28 might -3:99:null gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4972/0 statuts  charges  coups  | ennemi 195 arm 0 M 30 might -3:98:null,2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/46/false/false | Attaque Dévastatrice : 46 | À son tour, Orc Furieux attaquera le héros pour 46 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 46 dégâts.
t3 en | e2d3/ffc0392b/46/false/false | Devastating Attack: 46 | On its turn, Furious Orc will attack the hero for 46 damage. | Devastating Attack | Will attack the hero for 46 damage.
t3 | heros 4926/0 statuts  charges  coups  | ennemi 195 arm 0 M 30 might -3:97:null,2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Orc Furieux attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t4 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Furious Orc will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t4 | heros 4896/0 statuts  charges  coups  | ennemi 195 arm 0 M 30 might -3:96:null,2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4896/0 statuts  charges  coups  | ennemi 195 arm 0 M 32 might -3:95:null,4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/48/false/false | Attaque Dévastatrice : 48 | À son tour, Orc Furieux attaquera le héros pour 48 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 48 dégâts.
t6 en | e2d3/ffc0392b/48/false/false | Devastating Attack: 48 | On its turn, Furious Orc will attack the hero for 48 damage. | Devastating Attack | Will attack the hero for 48 damage.
t6 | heros 4848/0 statuts  charges  coups  | ennemi 195 arm 0 M 32 might -3:94:null,4:98:enemy:orc gel false''',
    'orc elite paladin ferveur': r'''
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4974/0 statuts might:2:2 charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4974/5 statuts might:2:2 charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4930/0 statuts might:4:2 charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4902/0 statuts might:6:2 charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4902/5 statuts might:6:2 charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4856/0 statuts might:8:2 charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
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
t1 fr | e2d3/62ffffff/61/true/false | Attaque Dévastatrice : 61 | Gelé : ne fait rien ce tour | Attaque Dévastatrice | Gelé : ne fait rien ce tour
t1 en | e2d3/62ffffff/61/true/false | Devastating Attack: 61 | Frozen: does nothing this turn | Devastating Attack | Frozen: does nothing this turn
t1 | heros 5000/0 statuts  charges  coups  | ennemi 380 arm 0 M 61 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 5000/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/93/false/false | Attaque Dévastatrice : 93 | À son tour, Orc Furieux attaquera le héros pour 93 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 93 dégâts.
t3 en | e2d3/ffc0392b/93/false/false | Devastating Attack: 93 | On its turn, Furious Orc will attack the hero for 93 damage. | Devastating Attack | Will attack the hero for 93 damage.
t3 | heros 4907/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/63/false/false | Attaque Dévastatrice : 63 | À son tour, Orc Furieux attaquera le héros pour 63 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 63 dégâts.
t4 en | e2d3/ffc0392b/63/false/false | Devastating Attack: 63 | On its turn, Furious Orc will attack the hero for 63 damage. | Devastating Attack | Will attack the hero for 63 damage.
t4 | heros 4844/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4844/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/95/false/false | Attaque Dévastatrice : 95 | À son tour, Orc Furieux attaquera le héros pour 95 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 95 dégâts.
t6 en | e2d3/ffc0392b/95/false/false | Devastating Attack: 95 | On its turn, Furious Orc will attack the hero for 95 damage. | Devastating Attack | Will attack the hero for 95 damage.
t6 | heros 4749/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:98:enemy:orc gel false''',
    'slime normal crit100': r'''
t1 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t1 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t1 | heros 4994/0 statuts  charges  coups  | ennemi 27 arm 0 M 4 might  gel false
t2 fr | e0ee/fff39c12/4/false/false | Attaque Rapide : 4 | À son tour, Slime attaquera le héros pour 4 dégâts. | Attaque Rapide | Attaquera le héros pour 4 dégâts.
t2 en | e0ee/fff39c12/4/false/false | Quick Attack: 4 | On its turn, Slime will attack the hero for 4 damage. | Quick Attack | Will attack the hero for 4 damage.
t2 | heros 4988/0 statuts  charges  coups  | ennemi 27 arm 0 M 4 might  gel false''',
    'slime elite crit100': r'''
t1 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Slime attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t1 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Slime will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t1 | heros 4976/0 statuts  charges  coups  | ennemi 105 arm 0 M 16 might  gel false
t2 fr | e6e3/ffe74c3c/16/false/false | Attaque Lourde : 16 | À son tour, Slime attaquera le héros pour 16 dégâts. | Attaque Lourde | Attaquera le héros pour 16 dégâts.
t2 en | e6e3/ffe74c3c/16/false/false | Heavy Attack: 16 | On its turn, Slime will attack the hero for 16 damage. | Heavy Attack | Will attack the hero for 16 damage.
t2 | heros 4952/0 statuts  charges  coups  | ennemi 105 arm 0 M 16 might  gel false''',
    'slime boss crit100': r'''
t1 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Slime attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t1 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Slime will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t1 | heros 4955/0 statuts  charges  coups  | ennemi 205 arm 0 M 30 might  gel false
t2 fr | e2d3/ffc0392b/30/false/false | Attaque Dévastatrice : 30 | À son tour, Slime attaquera le héros pour 30 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 30 dégâts.
t2 en | e2d3/ffc0392b/30/false/false | Devastating Attack: 30 | On its turn, Slime will attack the hero for 30 damage. | Devastating Attack | Will attack the hero for 30 damage.
t2 | heros 4910/0 statuts  charges  coups  | ennemi 205 arm 0 M 30 might  gel false''',
    'gobelin normal crit100': r'''
t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t1 | heros 4992/0 statuts  charges  coups  | ennemi 42 arm 0 M 5 might  gel false
t2 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.
t2 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.
t2 | heros 4984/0 statuts  charges  coups  | ennemi 42 arm 0 M 5 might  gel false''',
    'gobelin elite crit100': r'''
t1 fr | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 19 | À son tour, Gobelin attaquera le héros pour 19 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 19 dégâts et lui volera 5 or.
t1 en | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 19 | On its turn, Goblin will attack the hero for 19 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 19 damage and steal 5 gold.
t1 | heros 4971/0 statuts  charges  coups  | ennemi 164 arm 0 M 19 might  gel false
t2 fr | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Attaque Lourde : 19 | À son tour, Gobelin attaquera le héros pour 19 dégâts et lui volera 5 or. | Attaque Lourde | Attaquera le héros pour 19 dégâts et lui volera 5 or.
t2 en | e6e3/ffe74c3c/19/false/false;f0040/ffffd54f/5/false/false | Heavy Attack: 19 | On its turn, Goblin will attack the hero for 19 damage and steal 5 gold. | Heavy Attack | Will attack the hero for 19 damage and steal 5 gold.
t2 | heros 4942/0 statuts  charges  coups  | ennemi 164 arm 0 M 19 might  gel false''',
    'gobelin boss crit100': r'''
t1 fr | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 38 | À son tour, Gobelin attaquera le héros pour 38 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 38 dégâts et lui volera 5 or.
t1 en | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 38 | On its turn, Goblin will attack the hero for 38 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 38 damage and steal 5 gold.
t1 | heros 4943/0 statuts  charges  coups  | ennemi 319 arm 0 M 38 might  gel false
t2 fr | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Attaque Dévastatrice : 38 | À son tour, Gobelin attaquera le héros pour 38 dégâts et lui volera 5 or. | Attaque Dévastatrice | Attaquera le héros pour 38 dégâts et lui volera 5 or.
t2 en | e2d3/ffc0392b/38/false/false;f0040/ffffd54f/5/false/false | Devastating Attack: 38 | On its turn, Goblin will attack the hero for 38 damage and steal 5 gold. | Devastating Attack | Will attack the hero for 38 damage and steal 5 gold.
t2 | heros 4886/0 statuts  charges  coups  | ennemi 319 arm 0 M 38 might  gel false''',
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
t1 fr | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 31 | À son tour, Squelette attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 31 | On its turn, Skeleton will attack the hero for 31 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 31 damage and apply 1 Weakness.
t1 | heros 4953/0 statuts weakness:1:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t2 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Squelette attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t2 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Skeleton will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t2 | heros 4894/0 statuts weakness:1:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t3 fr | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 31 | À son tour, Squelette attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/31/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 31 | On its turn, Skeleton will attack the hero for 31 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 31 damage and apply 1 Weakness.
t3 | heros 4847/0 statuts weakness:2:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false
t4 fr | e2d3/ffc0392b/39/false/false | Attaque Dévastatrice : 39 | À son tour, Squelette attaquera le héros pour 39 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 39 dégâts.
t4 en | e2d3/ffc0392b/39/false/false | Devastating Attack: 39 | On its turn, Skeleton will attack the hero for 39 damage. | Devastating Attack | Will attack the hero for 39 damage.
t4 | heros 4788/0 statuts weakness:2:1 charges  coups  | ennemi 86 arm 0 M 31 might  gel false''',
    'squelette boss crit100': r'''
t1 fr | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 61 | À son tour, Squelette attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse.
t1 en | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 61 | On its turn, Skeleton will attack the hero for 61 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 61 damage and apply 1 Weakness.
t1 | heros 4908/0 statuts weakness:1:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t2 fr | e2d3/ffc0392b/76/false/false | Attaque Dévastatrice : 76 | À son tour, Squelette attaquera le héros pour 76 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 76 dégâts.
t2 en | e2d3/ffc0392b/76/false/false | Devastating Attack: 76 | On its turn, Skeleton will attack the hero for 76 damage. | Devastating Attack | Will attack the hero for 76 damage.
t2 | heros 4794/0 statuts weakness:1:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t3 fr | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Attaque Dévastatrice : 61 | À son tour, Squelette attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts et lui posera 1 Faiblesse.
t3 en | e2d3/ffc0392b/61/false/false;f0252/ffe040fb/1/false/false | Devastating Attack: 61 | On its turn, Skeleton will attack the hero for 61 damage and apply 1 Weakness. | Devastating Attack | Will attack the hero for 61 damage and apply 1 Weakness.
t3 | heros 4702/0 statuts weakness:2:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false
t4 fr | e2d3/ffc0392b/76/false/false | Attaque Dévastatrice : 76 | À son tour, Squelette attaquera le héros pour 76 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 76 dégâts.
t4 en | e2d3/ffc0392b/76/false/false | Devastating Attack: 76 | On its turn, Skeleton will attack the hero for 76 damage. | Devastating Attack | Will attack the hero for 76 damage.
t4 | heros 4588/0 statuts weakness:2:2 charges  coups  | ennemi 167 arm 0 M 61 might  gel false''',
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
t1 fr | e2d3/ffc0392b/31/false/false | Attaque Dévastatrice : 31 | À son tour, Orc Furieux attaquera le héros pour 31 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 31 dégâts.
t1 en | e2d3/ffc0392b/31/false/false | Devastating Attack: 31 | On its turn, Furious Orc will attack the hero for 31 damage. | Devastating Attack | Will attack the hero for 31 damage.
t1 | heros 4953/0 statuts  charges  coups  | ennemi 195 arm 0 M 31 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4953/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/49/false/false | Attaque Dévastatrice : 49 | À son tour, Orc Furieux attaquera le héros pour 49 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 49 dégâts.
t3 en | e2d3/ffc0392b/49/false/false | Devastating Attack: 49 | On its turn, Furious Orc will attack the hero for 49 damage. | Devastating Attack | Will attack the hero for 49 damage.
t3 | heros 4879/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/33/false/false | Attaque Dévastatrice : 33 | À son tour, Orc Furieux attaquera le héros pour 33 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 33 dégâts.
t4 en | e2d3/ffc0392b/33/false/false | Devastating Attack: 33 | On its turn, Furious Orc will attack the hero for 33 damage. | Devastating Attack | Will attack the hero for 33 damage.
t4 | heros 4829/0 statuts  charges  coups  | ennemi 195 arm 0 M 33 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4829/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/51/false/false | Attaque Dévastatrice : 51 | À son tour, Orc Furieux attaquera le héros pour 51 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 51 dégâts.
t6 en | e2d3/ffc0392b/51/false/false | Devastating Attack: 51 | On its turn, Furious Orc will attack the hero for 51 damage. | Devastating Attack | Will attack the hero for 51 damage.
t6 | heros 4752/0 statuts  charges  coups  | ennemi 195 arm 0 M 35 might 4:98:enemy:orc gel false''',
    'orc boss crit100': r'''
t1 fr | e2d3/ffc0392b/61/false/false | Attaque Dévastatrice : 61 | À son tour, Orc Furieux attaquera le héros pour 61 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 61 dégâts.
t1 en | e2d3/ffc0392b/61/false/false | Devastating Attack: 61 | On its turn, Furious Orc will attack the hero for 61 damage. | Devastating Attack | Will attack the hero for 61 damage.
t1 | heros 4908/0 statuts  charges  coups  | ennemi 380 arm 0 M 61 might  gel false
t2 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t2 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t2 | heros 4908/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:99:enemy:orc gel false
t3 fr | e2d3/ffc0392b/93/false/false | Attaque Dévastatrice : 93 | À son tour, Orc Furieux attaquera le héros pour 93 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 93 dégâts.
t3 en | e2d3/ffc0392b/93/false/false | Devastating Attack: 93 | On its turn, Furious Orc will attack the hero for 93 damage. | Devastating Attack | Will attack the hero for 93 damage.
t3 | heros 4768/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:98:enemy:orc gel false
t4 fr | e2d3/ffc0392b/63/false/false | Attaque Dévastatrice : 63 | À son tour, Orc Furieux attaquera le héros pour 63 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 63 dégâts.
t4 en | e2d3/ffc0392b/63/false/false | Devastating Attack: 63 | On its turn, Furious Orc will attack the hero for 63 damage. | Devastating Attack | Will attack the hero for 63 damage.
t4 | heros 4673/0 statuts  charges  coups  | ennemi 380 arm 0 M 63 might 2:97:enemy:orc gel false
t5 fr | e67f/ffe040fb/+2/false/false | Buff Puissance : +2 | À son tour, Orc Furieux gagnera 2 de Puissance. | Buff Puissance | Gagnera 2 de Puissance.
t5 en | e67f/ffe040fb/+2/false/false | Buff Might: +2 | On its turn, Furious Orc will gain 2 Might. | Buff Might | Will gain 2 Might.
t5 | heros 4673/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:99:enemy:orc gel false
t6 fr | e2d3/ffc0392b/95/false/false | Attaque Dévastatrice : 95 | À son tour, Orc Furieux attaquera le héros pour 95 dégâts. | Attaque Dévastatrice | Attaquera le héros pour 95 dégâts.
t6 en | e2d3/ffc0392b/95/false/false | Devastating Attack: 95 | On its turn, Furious Orc will attack the hero for 95 damage. | Devastating Attack | Will attack the hero for 95 damage.
t6 | heros 4530/0 statuts  charges  coups  | ennemi 380 arm 0 M 65 might 4:98:enemy:orc gel false''',
};
