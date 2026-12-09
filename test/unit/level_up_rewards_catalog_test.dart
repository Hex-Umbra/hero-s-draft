import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// Le catalogue des récompenses de niveau, lu depuis le vrai bundle
/// (spec P-41, §8.1) : ses deux langues et son rang de tirage.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('les neuf récompenses portent leurs deux langues', () async {
    // La règle de `CLAUDE.md`, vérifiée sur les vrais fichiers : les libellés
    // quittent les ARB, les traductions les suivent. `fromJson` refuse déjà un
    // `_fr` sans son `_en` ; ce test-ci vérifie que le catalogue livré n'a pas
    // de texte français recopié tel quel côté anglais.
    final registry = await loadGameDataRegistry(rootBundle);

    for (final reward in registry.levelUpRewards) {
      expect(reward.nameFr, isNotEmpty, reason: reward.id);
      expect(reward.nameEn, isNotEmpty, reason: reward.id);
      expect(
        reward.describe('fr', amount: 1, currentMastery: 0),
        isNot(reward.describe('en', amount: 1, currentMastery: 0)),
        reason: '${reward.id} : la description anglaise n\'est pas traduite',
      );
    }
  });

  test('le rang de tirage est déclaré, unique et sans trou', () async {
    final registry = await loadGameDataRegistry(rootBundle);
    final rangs = registry.levelUpRewards.map((r) => r.displayOrder).toList()
      ..sort();

    // L'ancien `rng.nextInt(6)` tirait un index : l'ordre des valeurs de
    // l'enum EN ETAIT la sémantique. En donnée, ce rang doit être déclaré,
    // pas hérité de l'ordre de lecture du disque.
    expect(rangs, [1, 2, 3, 4, 5, 6, 7, 8, 9]);
  });
}
