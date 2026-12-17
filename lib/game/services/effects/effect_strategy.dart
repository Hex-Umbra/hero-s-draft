import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/card_instance.dart';
import '../../../models/data/card_data.dart';
import '../../../models/enemy_instance.dart';
import '../../controllers/run_controller.dart';
import '../../controllers/deck_controller.dart';
import '../../controllers/combat_controller.dart';
import 'strategies.dart';

/// Le registre des coups d'une résolution de carte (spec P-05 vague 4, §5.4) :
/// pour chaque ennemi qu'un effet de dégâts a visé, si un de ses coups au
/// moins l'a touché. L'écho est une seconde résolution, avec un registre neuf.
class StrikeLedger {
  StrikeLedger({required this.reach, Random? random})
      : random = random ?? Random();

  /// Les ids des ennemis que la carte peut viser, figés à son lancement et
  /// communs à toutes ses résolutions (bestiaire, vague 10, B316) : un ennemi
  /// entré pendant la carte n'en reçoit rien.
  final Set<String> reach;

  /// Ceux de [board] que la carte peut viser : le seul plateau qu'une stratégie
  /// parcourt.
  Iterable<EnemyInstance> reachable(Iterable<EnemyInstance> board) =>
      board.where((enemy) => reach.contains(enemy.id));

  /// La source des jets des traits — esquive et riposte — de la résolution.
  final Random random;

  final Map<String, bool> _lastDamage = {};
  final Set<String> _struck = {};
  final Set<String> _landed = {};

  /// Note un effet de dégâts : [landedOn] dit, pour chaque ennemi qu'il a
  /// visé, si un de ses coups au moins a porté.
  void noteDamageEffect(Map<String, bool> landedOn) {
    for (final MapEntry(key: id, value: landed) in landedOn.entries) {
      _lastDamage[id] = landed;
      _struck.add(id);
      if (landed) _landed.add(id);
    }
  }

  /// Vrai si le dernier effet de dégâts qui a visé [enemyId] l'a entièrement
  /// manqué : ce que la carte pose ensuite sur lui ne se pose pas (B138).
  bool missedByLastDamage(String enemyId) => _lastDamage[enemyId] == false;

  /// Les ennemis qu'un effet de dégâts de la résolution a visés.
  Set<String> get struck => Set.unmodifiable(_struck);

  /// Ceux qu'un coup au moins a touchés.
  Set<String> get landed => Set.unmodifiable(_landed);
}

abstract class EffectStrategy {
  void resolve({
    required CardInstance card,
    required CardEffect effect,
    required int scaledValue,
    required RunController runController,
    required DeckNotifier deckController,
    required CombatController combatController,
    required String? selectedEnemyId,
    required StrikeLedger ledger,
  });
}

class EffectRegistry {
  final Map<String, EffectStrategy> _strategies = {};

  void register(String type, EffectStrategy strategy) {
    _strategies[type] = strategy;
  }

  EffectStrategy? get(String type) {
    return _strategies[type];
  }
}

final effectRegistryProvider = Provider<EffectRegistry>((ref) {
  final registry = EffectRegistry();
  registry.register('damage', DamageEffectStrategy());
  registry.register('heal', HealEffectStrategy());
  registry.register('armor', ArmorEffectStrategy());
  registry.register('gain_mana', GainManaEffectStrategy());
  registry.register('draw', DrawEffectStrategy());
  registry.register('apply_status', ApplyStatusEffectStrategy());
  return registry;
});

