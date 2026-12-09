import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelike_card_game/game/controllers/run_controller.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/stat_rule.dart';
import 'package:roguelike_card_game/services/game_data_service.dart';

/// L'identité des trois classes, lue sur les vrais `class.json`
/// (spec P-41, §7.1 et §7.3).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GameDataRegistry registry;

  // `setUpAll` : `GameDataRegistry` écrit un singleton statique dans son
  // constructeur, donc un seul registre par fichier de test.
  setUpAll(() async {
    registry = await loadGameDataRegistry(rootBundle);
  });

  HeroData hero(String id) => registry.heroes.firstWhere((h) => h.id == id);

  group('les stats de depart', () {
    // P-16 : un point de mana vaut environ +33 % d'actions par tour, le
    // levier le plus explosif du jeu. Differencier le mana avant
    // l'assainissement de son economie coulerait le defaut dans le beton des
    // classes (spec §7.3).
    test('maxMana reste a 3 partout, et luck a 0', () {
      for (final h in registry.heroes) {
        expect(h.maxMana, 3, reason: h.id);
        expect(h.luck, 0, reason: h.id);
      }
    });
  });

  group('ce que la run et le tutoriel en font', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('startNewRun copie le critique de la classe', () {
      final run = container.read(runProvider.notifier);
      run.startNewRun(hero('berserker'));

      final stats = run.currentState.heroStats;
      expect(stats.critChance, hero('berserker').critChance);
      expect(stats.mastery, 0);
      expect(run.currentState.statRules, hero('berserker').statRules);
    });

    // Decision 1 du plan : `statRules` n'est jamais serialise, et
    // `fromJsonWithReport` le relit de la classe via le vrai registre. Ce
    // test couvre ce demi-chemin de chargement, non teste ailleurs : sans
    // lui, une reconstruction cassee (par exemple qui retournerait toujours
    // une liste vide) passerait inapercue, puisqu'un Berserker qui reprend sa
    // run retrouverait alors silencieusement son armure pour le reste de la
    // run.
    test('fromJsonWithReport relit les regles de stat de la classe', () {
      final run = container.read(runProvider.notifier);
      run.startNewRun(hero('berserker'));

      final json = run.currentState.toJson();
      final (rebuilt, missing) = RunState.fromJsonWithReport(json);

      expect(missing, isEmpty);
      expect(rebuilt.statRules, hasLength(1));
      expect(rebuilt.statRules.single.to, RuleTarget.statusMight);
      expect(
        rebuilt.statRules,
        hero('berserker').statRules,
        reason: 'egalite par valeur, pas par identite d instance',
      );
    });
  });
}
