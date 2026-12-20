import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/combat_controller.dart';
import 'package:roguelike_card_game/game/systems/encounter_system.dart';
import 'package:roguelike_card_game/models/data/encounter_rules_data.dart';
import 'package:roguelike_card_game/models/data/enemy_data.dart';
import 'package:roguelike_card_game/models/enemy_intent.dart';
import 'package:roguelike_card_game/models/enemy_trait.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// FILET TEMPORAIRE de la vague 2 des biomes : la partie 1 ne change rien au
/// jeu livré. Chaque ennemi livré, ses données lues et ses intentions à
/// l'échelle de trois actes, comparé à `filet_vague_2_photo.json`, pris avant
/// la tâche 1. La tâche 5 supprime ce fichier et sa photo.
///
/// Reprendre la photo : `FILET_PHOTO=1 flutter test
/// test/unit/filet_vague_2_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const acts = [1, 6, 15];
  final photo = File('test/unit/filet_vague_2_photo.json');

  List<Object?> written(Iterable<EnemyIntent> intents) =>
      [for (final intent in intents) intent.toJson()];

  Map<String, Object?> read(EnemyData enemy) => {
        'name_fr': enemy.nameFr,
        'name_en': enemy.nameEn,
        'name_plural_fr': enemy.namePluralFr,
        'name_plural_en': enemy.namePluralEn,
        'maxHp': enemy.maxHp,
        'baseDamage': enemy.baseDamage,
        'spritePath': enemy.spritePath,
        'shadowPath': enemy.shadowPath,
        'headPath': enemy.headPath,
        'sfx': enemy.sfx,
        'tier': enemy.tier,
        'critChance': enemy.critChance,
        'boss': enemy.boss,
        'locations': enemy.locations,
        'summonedOnly': enemy.summonedOnly,
        'feminine_fr': enemy.feminineFr,
        'place': enemy.place,
        'intents': written(enemy.intents),
        'phases': [for (final phase in enemy.phases) phase.toJson()],
        'traits': [for (final trait in enemy.traits) trait.toJson()],
        'hatching': switch (enemy.hatching) {
          null => null,
          final hatching => {
              'afterTurns': hatching.afterTurns,
              'values': hatching.values.toJson(),
              'shares': hatching.shares,
            },
        },
        'summon': switch (enemy.summon) {
          null => null,
          final link => {'enemy': link.enemy.id, 'max': link.max},
        },
        'entrants': enemy.entrants.keys.toList(),
      };

  Map<String, Object?> scaled(
    EncounterRulesData rules,
    EnemyData enemy,
    int act,
  ) {
    final instance = CombatController.scaledShare(
      EncounterSystem.alone(rules, enemy, act: act, isBoss: enemy.boss != null),
      families: rules.families,
    );
    return {
      'maxPv': instance.stats.maxPv,
      'might': instance.stats.might,
      'xp': instance.xpReward,
      'gold': instance.goldReward,
      'intents': written(enemy.allIntents.map(instance.effectiveIntentOf)),
      'riposte': [
        for (final trait in enemy.traits.whereType<RiposteTrait>())
          for (final effect in trait.effects)
            instance.effectiveEffect(effect).toJson(),
      ],
    };
  }

  test('filet de la vague 2 : les ennemis livres se lisent et se mettent a '
      'l echelle comme avant la partie 1', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final now = {
      for (final enemy in registry.enemies)
        enemy.id: {
          'lu': read(enemy),
          for (final act in acts)
            'acte $act': scaled(registry.encounterRules!, enemy, act),
        },
    };
    if (Platform.environment['FILET_PHOTO'] == '1') {
      photo.writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert(now)}\n',
      );
    }
    final before =
        jsonDecode(photo.readAsStringSync()) as Map<String, dynamic>;
    final after = jsonDecode(jsonEncode(now)) as Map<String, dynamic>;

    expect(after.keys.toSet(), before.keys.toSet());
    for (final id in before.keys) {
      expect(after[id], before[id], reason: id);
    }
  });
}
