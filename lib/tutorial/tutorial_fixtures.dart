import '../game/systems/biome_rules.dart';
import '../game/systems/encounter_system.dart';
import '../game/systems/passive_availability.dart';
import '../game/systems/starter_draft.dart';
import '../models/data/card_data.dart';
import '../models/data/enemy_data.dart';
import '../models/data/game_data_registry.dart';
import '../models/data/hero_data.dart';
import '../models/data/passive_data.dart';
import '../models/data/relic_data.dart';
import '../models/data/signature_data.dart';

/// Ids des entrées de `assets/data/` sur lesquelles le tutoriel s'appuie.
///
/// Le tutoriel ne nomme les données du jeu qu'ici. Toute autre référence en
/// dur à un id de carte, d'ennemi ou de relique dans `lib/tutorial/` est un
/// défaut.
class TutorialFixtureIds {
  const TutorialFixtureIds._();

  static const String strike = 'strike_basic';
  static const String defend = 'defend_basic';
  static const String fireball = 'fireball';
  static const String trainingEnemy = 'slime';
  static const String goblin = 'gobelin';
  static const String sampleRelic = 'iron_talisman';
  static const List<String> heroes = ['paladin', 'berserker', 'mage'];
}

/// Résout les fixtures du tutoriel contre le registre de données du jeu.
///
/// La résolution est délibérément *fail-fast* : `firstWhere` sans `orElse`.
/// Un repli réintroduirait les valeurs en dur que ce module supprime, et le
/// garde-fou `test/tutorial/tutorial_fixtures_test.dart` attrape l'absence
/// en CI avant qu'elle n'atteigne l'exécution.
class TutorialFixtures {
  final GameDataRegistry registry;

  const TutorialFixtures(this.registry);

  CardData card(String id) => registry.cards.firstWhere((c) => c.id == id);

  SignatureData signature(String id) =>
      registry.signatures.firstWhere((s) => s.id == id);

  EnemyData get trainingEnemy =>
      registry.enemies.firstWhere((e) => e.id == TutorialFixtureIds.trainingEnemy);

  /// Le Gobelin de démonstration de l'étape XP.
  EnemyData get goblin =>
      registry.enemies.firstWhere((e) => e.id == TutorialFixtureIds.goblin);

  /// L'XP du Gobelin de démonstration, lue sur la règle : seul au combat
  /// normal de l'acte 1, il prend toute la récompense du nœud (vague 7,
  /// lot 2, C17).
  /// Fail-fast, comme le reste : un registre sans règles de rencontre lève.
  int get goblinXp {
    final rules = registry.encounterRules;
    if (rules == null) {
      throw StateError(
        'TutorialFixtures.goblinXp : le registre ne porte pas les regles des '
        'rencontres (assets/data/encounters.json)',
      );
    }
    return EncounterSystem.alone(
      rules,
      goblin,
      stage: BiomeRules.stageOf(rules, 1, location: null),
    ).xp;
  }

  RelicData get sampleRelic =>
      registry.relics.firstWhere((r) => r.id == TutorialFixtureIds.sampleRelic);

  List<HeroData> get heroes => TutorialFixtureIds.heroes
      .map((id) => registry.heroes.firstWhere((h) => h.id == id))
      .toList();

  /// Les passifs que la classe peut prendre au tutoriel : ceux que rend le
  /// point d'accès unique de P-49, dans son ordre, **sans troncature**
  /// (spec P-41, §8.3). Le premier est le choix par défaut, comme à l'écran
  /// de sélection ; le joueur garde la main pour en retenir un autre
  /// (spec §9.1).
  List<PassiveData> passivesFor(HeroData hero) =>
      availablePassivesFor(hero, registry);

  /// Le draft de départ, celui de `StarterDeckDraftScreen` : le lot du passif
  /// actif et les neutres, chacun à son quota.
  StarterDraft starterDraft(String? activePassiveId) =>
      StarterDraft.of(registry.cards, activePassiveId);
}
