import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/game/game_constants.dart';
import 'package:roguelike_card_game/models/entity_stats.dart';
import 'package:roguelike_card_game/models/missing_save_item.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/relic_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/models/signature_instance.dart';

void main() {
  group('RunState persistence', () {
    const regenArmor = PassiveData(
      id: 'regen_armor',
      nameFr: "Régénération d'Armure",
      nameEn: 'Armor Regeneration',
      trigger: RelicTrigger.endOfTurn,
      effectType: 'gain_armor',
      value: 2,
    );

    setUp(() {
      GameDataRegistry(
        enemies: [],
        heroes: [],
        cards: [],
        events: [],
        passives: [regenArmor],
        relics: [],
        forgeUpgrades: [],
      );
    });

    test('copyWith garde les signatures de la run', () {
      const signature = SignatureInstance(SignatureData(
        id: 'smite',
        heroClass: 'paladin',
        cost: 1,
        cooldown: 2,
        type: CardType.attack,
        effects: [CardEffect(type: 'damage', value: 6)],
      ));
      final run = RunState(
        currentLevel: 1,
        heroStats: EntityStats(maxPv: 100, currentPv: 100, armure: 0, might: 0),
        heroClassId: 'paladin',
        signatures: const [signature],
      );

      expect(run.copyWith(currentLevel: 2).signatures, [signature]);
      expect(run.toJson().containsKey('signatures'), isFalse);
    });

    RunState buildRunState() => RunState(
          currentLevel: 5,
          act: 2,
          heroClassId: 'paladin',
          activePassive: regenArmor,
          heroStats: EntityStats(
            maxPv: 80,
            currentPv: 60,
            maxMana: 4,
            currentMana: 4,
            armure: 0,
            might: 0,
          ),
          mapNodes: const [],
          currentNodeId: 'floor_3_node_1',
          pendingDrafts: 2,
          cardsPerTurn: 7,
        );

    test('toJson/fromJsonWithReport round-trips every field', () {
      final json = buildRunState().toJson();
      final (restored, missing) = RunState.fromJsonWithReport(json);

      expect(restored.currentLevel, 5);
      expect(restored.act, 2);
      expect(restored.heroClassId, 'paladin');
      expect(restored.activePassive?.id, 'regen_armor');
      expect(restored.heroStats.currentPv, 60);
      expect(restored.currentNodeId, 'floor_3_node_1');
      expect(restored.pendingDrafts, 2);
      expect(missing, isEmpty);
    });

    // Les stats de run : la main par tour, la main maximale (spec P-43 E3,
    // §4.3, §8), les deux règles de trouvaille des reliques, celle de la
    // *Meule* et le bonus de plafond de Transcendance (spec P-43 E3, §3.8,
    // §8), et l'annonce de l'acte (biomes, vague 2, C35). Chacune revient
    // telle quelle, et prend son défaut sur une sauvegarde antérieure, sans
    // la clé.
    test('chaque stat de run round-trip et prend son defaut quand la cle '
        'manque', () {
      final cases = <({
        RunState state,
        Map<String, (Object, Object? Function(RunState), Object)> fields,
      })>[
        (
          state: buildRunState(),
          fields: {'cardsPerTurn': (7, (s) => s.cardsPerTurn, 5)},
        ),
        (
          state: buildRunState().copyWith(maxHandSize: 7),
          fields: {
            'maxHandSize': (
              7,
              (s) => s.maxHandSize,
              GameConstants.startingMaxHandSize,
            ),
          },
        ),
        (
          state: buildRunState()
              .copyWith(extraCombatCards: 2, eliteCardChanceBonus: 50),
          fields: {
            'extraCombatCards': (2, (s) => s.extraCombatCards, 0),
            'eliteCardChanceBonus': (50, (s) => s.eliteCardChanceBonus, 0),
          },
        ),
        (
          state: buildRunState().copyWith(extraBossRuneSharpens: 2),
          fields: {
            'extraBossRuneSharpens': (2, (s) => s.extraBossRuneSharpens, 0),
          },
        ),
        (
          state: buildRunState().copyWith(runeCapBonus: {'eco': 1, 'quick': 2}),
          fields: {
            'runeCapBonus': (
              {'eco': 1, 'quick': 2},
              (s) => s.runeCapBonus,
              isEmpty,
            ),
          },
        ),
        (
          state: buildRunState().copyWith(actAnnounced: true),
          fields: {'actAnnounced': (true, (s) => s.actAnnounced, false)},
        ),
      ];
      for (final c in cases) {
        final json = c.state.toJson();
        final (restored, _) =
            RunState.fromJsonWithReport(jsonDecode(jsonEncode(json)));
        final legacy = Map<String, dynamic>.from(json)
          ..removeWhere((key, _) => c.fields.containsKey(key));
        final (restoredLegacy, _) = RunState.fromJsonWithReport(legacy);

        for (final MapEntry(key: key, value: (value, read, fallback))
            in c.fields.entries) {
          expect(json[key], value, reason: '$key ecrit');
          expect(read(restored), value, reason: '$key relu');
          expect(read(restoredLegacy), fallback, reason: '$key sans la cle');
        }
      }
    });

    test('manaReserve ne se sauvegarde pas : la sauvegarde n a jamais lieu '
        'en combat', () {
      final json = buildRunState().copyWith(manaReserve: 2).toJson();
      expect(json.containsKey('manaReserve'), isFalse);

      final (restored, _) = RunState.fromJsonWithReport(json);
      expect(restored.manaReserve, 0);
    });

    test('leaves activePassive null and reports a missing passive', () {
      final json = buildRunState().toJson();
      json['activePassiveId'] = 'removed_passive';
      json['activePassiveNameFr'] = 'Passif Retiré';
      json['activePassiveNameEn'] = 'Removed Passive';

      final (restored, missing) = RunState.fromJsonWithReport(json);

      expect(restored.activePassive, isNull);
      expect(missing, [
        const MissingSaveItem(
          id: 'removed_passive',
          nameFr: 'Passif Retiré',
          nameEn: 'Removed Passive',
          category: 'passive',
        ),
      ]);
    });
  });
}
