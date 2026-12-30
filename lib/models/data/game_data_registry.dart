import 'charge_data.dart';
import 'effect_icon_table.dart';
import 'enemy_data.dart';
import 'enemy_piece.dart';
import 'hero_data.dart';
import 'card_data.dart';
import 'event_data.dart';
import 'passive_data.dart';
import 'relic_data.dart';
import 'forge_upgrade_data.dart';
import 'level_up_reward_data.dart';
import 'signature_data.dart';
import 'audio_data.dart';
import 'encounter_rules_data.dart';
import 'xp_curve_data.dart';
import 'location_data.dart';
import 'tier_mark_data.dart';

class GameDataRegistry {
  final List<EnemyData> enemies;
  final List<HeroData> heroes;
  final List<CardData> cards;
  final List<EventData> events;
  final List<PassiveData> passives;
  final List<RelicData> relics;
  final List<ForgeUpgradeData> forgeUpgrades;

  /// Les récompenses de niveau (spec P-41, §8.1). Défaut vide, et non
  /// paramètre requis : de nombreux registres de test construisent
  /// `GameDataRegistry` sans le fournir — ces registres-là ne draftent
  /// simplement jamais.
  final List<LevelUpRewardData> levelUpRewards;

  /// Les signatures de classe (spec P-43 E4, §3.1). Défaut vide, comme
  /// [levelUpRewards], pour ne pas casser les registres de test.
  final List<SignatureData> signatures;

  /// La courbe d'XP (spec P-43 E3, §3.2, A27). Optionnelle, comme
  /// [levelUpRewards], pour ne pas casser les dizaines de registres de test :
  /// `loadGameDataRegistry` la renseigne toujours ; un registre construit à
  /// la main peut ne pas la porter, et tout lecteur du palier lève alors —
  /// `xpCurveProvider` par une `StateError` explicite.
  final XpCurveData? xpCurve;

  /// Les règles des rencontres (spec P-05 vague 7, A1). Optionnelles, comme
  /// [xpCurve] : `loadGameDataRegistry` les renseigne toujours, et un registre
  /// construit à la main peut ne pas les porter — `encounterRulesProvider`
  /// lève alors une `StateError` explicite.
  final EncounterRulesData? encounterRules;

  /// Les icônes d'effet par sorte (spec §3.7, A39). Défaut vide, comme
  /// [levelUpRewards] : `loadGameDataRegistry` la renseigne toujours, et un
  /// registre construit à la main retombe sur l'icône d'aide.
  final EffectIconTable effectIcons;

  /// Les charges élémentaires (spec P-53, §3.3). Défaut vide, comme
  /// [effectIcons] : `loadGameDataRegistry` les renseigne toujours, et un
  /// registre construit à la main n'en porte aucune — rien ne se pose alors
  /// (A4).
  final ChargeCatalog charges;

  /// Les marques des tiers (spec P-05, mise en scène, §4.2). Vide par défaut,
  /// comme [charges] : `loadGameDataRegistry` la renseigne toujours, et la
  /// charge refuse un ennemi dont le tier n'a pas sa marque.
  final TierMarkCatalog tierMarks;

  /// Les lieux du jeu (§4.2). Vide par défaut : `loadGameDataRegistry` en
  /// renseigne au moins un, un registre construit à la main n'en porte aucun.
  final LocationCatalog locations;

  final AudioData audio;

  static GameDataRegistry? _instance;
  static GameDataRegistry? get instance => _instance;

  GameDataRegistry({
    required this.enemies,
    required this.heroes,
    required this.cards,
    required this.events,
    required this.passives,
    required this.relics,
    required this.forgeUpgrades,
    this.levelUpRewards = const [],
    this.signatures = const [],
    this.xpCurve,
    this.encounterRules,
    this.effectIcons = const EffectIconTable.empty(),
    this.charges = const ChargeCatalog.empty(),
    this.tierMarks = const TierMarkCatalog.empty(),
    this.locations = const LocationCatalog.empty(),
    this.audio = const AudioData.disabled(),
  }) {
    _instance = this;
  }

  /// Les ids des boss du lieu [location] : la réserve dont un acte qui s'y
  /// joue tire ses nœuds de boss. Vide sans lieu. La finale n'en a qu'un par run,
  /// celui de [finalBossOf] pour [finalBossClass].
  List<String> bossIdsOf(
    String? location, {
    required String? finalBossClass,
  }) {
    if (location == null) return const [];
    if (location == encounterRules?.finale?.location) {
      return [?finalBossOf(finalBossClass)?.id];
    }
    return [
      for (final enemy in enemies)
        if (enemy.boss == location) enemy.id,
    ];
  }

  /// Le boss de la finale qu'est devenu le héros vainqueur de la classe
  /// [heroClass] ; sans vainqueur, ou d'une classe sans héritier, celui d'avant
  /// toute victoire (biomes, vague 7, H8). Nul sans finale. Le seul endroit qui
  /// fait un ennemi d'une classe : la carte, le portail et les scores passent par
  /// lui, et le combat ouvre le boss que nomme la carte.
  EnemyData? finalBossOf(String? heroClass) {
    final location = encounterRules?.finale?.location;
    if (location == null) return null;
    final bosses = enemies.where((enemy) => enemy.boss == location);
    return bosses
            .where((boss) => boss.heirOf != null && boss.heirOf == heroClass)
            .firstOrNull ??
        bosses.where((boss) => boss.heirOf == null).firstOrNull;
  }

  /// Les chemins d'images référencés par les entités chargées.
  ///
  /// Unique source de la liste de préchargement de Flame : avant, la couche
  /// de rendu relisait elle-même les données d'ennemis et de héros pour la
  /// reconstituer. Le décor d'un lieu n'y est pas : `HerosDraftGame` charge
  /// celui qu'on lui donne (biomes, vague 1, L12).
  /// C'est un getter calculé et non un champ de constructeur, pour ne pas
  /// casser les dizaines de `GameDataRegistry(...)` construits par les tests.
  List<String> get imagesToPreload => <String>{
        for (final hero in heroes) ...[hero.combatSprite, hero.combatShadow],
        for (final enemy in enemies) ...[
          for (final sprite in enemy.allSprites) ...[
            sprite.spritePath,
            sprite.shadowPath,
          ],
          for (final look in enemy.byHeroClass.values) ?look.headPath,
          ?enemy.vortexPath,
          if (enemy.swing case final swing?) ...[
            swing.swingPath,
            swing.stillPath,
          ],
          for (final piece in enemy.pieces) piece.path,
          if (enemy.sack?.images case final sack?) ...[
            sack.thrownPath,
            sack.burstPath,
          ],
          if (enemy.contracts case final contracts?)
            for (final contract in contracts.list) ...contract.images,
        ],
        ...tierMarks.paths,
      }.where((path) => path.isNotEmpty).toList();

  /// Les sprites dont `HerosDraftGame` lit les métriques au chargement (A2) :
  /// les créatures, celles des phases (A12) et de chaque classe comprises, leurs
  /// pièces qui balancent, dont le haut est le point d'attache, et de leurs
  /// pièces de décor, celles qui se touchent et celles du sac, d'où part son vol ; jamais
  /// leurs ombres.
  List<String> get creatureSprites => <String>{
        for (final hero in heroes) hero.combatSprite,
        for (final enemy in enemies) ...[
          for (final sprite in enemy.allSprites) sprite.spritePath,
          ?enemy.swing?.swingPath,
          for (final piece in enemy.pieces)
            if (piece.layer == PieceLayer.front || piece.readsLoot) piece.path,
        ],
      }.where((path) => path.isNotEmpty).toList();
}
