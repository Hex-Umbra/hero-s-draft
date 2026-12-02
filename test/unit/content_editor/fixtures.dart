import 'package:roguelike_card_game/models/data/audio_data.dart';
import 'package:roguelike_card_game/models/data/card_data.dart';
import 'package:roguelike_card_game/models/data/forge_upgrade_data.dart';
import 'package:roguelike_card_game/models/data/game_data_registry.dart';
import 'package:roguelike_card_game/models/data/hero_data.dart';
import 'package:roguelike_card_game/models/data/passive_data.dart';
import 'package:roguelike_card_game/models/data/signature_data.dart';
import 'package:roguelike_card_game/services/content_editor/entity_descriptor.dart';
import 'package:roguelike_card_game/services/content_editor/entity_draft.dart';

/// Les entites sont construites par leur **vrai** `fromJson`, jamais par leur
/// constructeur : une fixture ecrite a la main derive du modele sans que rien
/// ne le signale.
CardData fixtureCard(String id) => CardData.fromJson({
      'id': id,
      'name_en': 'x',
      'name_fr': 'x',
      'description_en': 'x',
      'description_fr': 'x',
      'cost': 1,
      'type': 'attack',
      'rarity': 'common',
      'target': 'singleEnemy',
    });

SignatureData fixtureSignature(String id, {String heroClass = 'paladin'}) =>
    SignatureData.fromJson({
      'id': id,
      'heroClass': heroClass,
      'name_en': 'x',
      'name_fr': 'x',
      'description_en': 'x',
      'description_fr': 'x',
      'cost': 1,
      'cooldown': 2,
      'type': 'attack',
      'effects': [
        {'type': 'damage', 'value': 6},
      ],
      'evolutions': [
        {
          'id': 'ardor',
          'tier': 'minor',
          'name_fr': 'Ardeur',
          'name_en': 'Ardor',
          'description_fr': '+{val} % de critique',
          'description_en': '+{val}% critical chance',
          'deltas': [
            {'type': 'critBonus', 'valuePerLevel': 5},
          ],
          'icon': 'flare_rounded',
          'color': 'amber',
        },
      ],
    });

PassiveData fixturePassive(
  String id, {
  String heroClass = 'paladin',
  List<String> feeds = const ['armor'],
}) => PassiveData.fromJson({
      'id': id,
      'name_en': 'x',
      'name_fr': 'x',
      'description_en': 'x',
      'description_fr': 'x',
      'trigger': 'startOfTurn',
      'effectType': 'gain_armor',
      'value': 1,
      'classes': [heroClass],
      'feeds': feeds,
      'icon': 'autorenew_rounded',
    });

HeroData fixtureHero(String id) => HeroData.fromJson({
      'id': id,
      'name_en': 'x',
      'name_fr': 'x',
      'classCard': 'assets/data/classes/$id/$id.png',
      'combatSprite': 'assets/data/classes/$id/combat.png',
      'combatShadow': 'assets/data/classes/$id/combat_shadow.png',
      'maxHp': 80,
      'maxMana': 3,
      'mightTargets': ['attack'],
    });

/// Une classe qui convertit son Armure (A7), comme le berserker livre.
HeroData fixtureConvertingHero(String id) => HeroData.fromJson({
      'id': id,
      'name_en': 'x',
      'name_fr': 'x',
      'classCard': 'assets/data/classes/$id/$id.png',
      'combatSprite': 'assets/data/classes/$id/combat.png',
      'combatShadow': 'assets/data/classes/$id/combat_shadow.png',
      'maxHp': 80,
      'maxMana': 3,
      'mightTargets': ['attack'],
      'statRules': [
        {
          'stat': 'armor',
          'mode': 'convert',
          'to': 'status:might',
          'duration': 1,
          'ratio': 0.5,
        },
      ],
    });

ForgeUpgradeData fixtureRune(String id) => ForgeUpgradeData.fromJson({
      'id': id,
      'name_en': 'x',
      'name_fr': 'x',
      'description_en': 'x',
      'description_fr': 'x',
      'minFusionRank': 1,
      'maxLevel': null,
      'deltas': [
        {'type': 'percentBonus', 'effect': 'damage', 'valuePercentPerLevel': 15},
      ],
    });

GameDataRegistry fixtureRegistry({
  List<CardData> cards = const [],
  List<HeroData> heroes = const [],
  List<PassiveData> passives = const [],
  List<ForgeUpgradeData> forgeUpgrades = const [],
  List<SignatureData> signatures = const [],
}) =>
    GameDataRegistry(
      enemies: const [],
      heroes: heroes,
      cards: cards,
      events: const [],
      passives: passives,
      relics: const [],
      forgeUpgrades: forgeUpgrades,
      signatures: signatures,
      audio: const AudioData.disabled(),
    );

/// Un brouillon de relique valide, dont chaque test ne change que ce qu'il
/// veut casser.
EntityDraft fixtureRelicDraft({
  String id = 'talisman_de_fer',
  String? mechanics,
  Map<String, String>? bilingual,
  bool isModification = false,
}) {
  final descriptor = kEntityDescriptors[EntityCategory.relic]!;
  return EntityDraft(
    descriptor: descriptor,
    id: id,
    isModification: isModification,
    bilingual: bilingual ??
        const {
          'name_fr': 'Talisman de fer',
          'name_en': 'Iron Talisman',
          'description_fr': 'Donne 5 armure au debut du combat.',
          'description_en': 'Gain 5 armor at the start of combat.',
        },
    mechanics: mechanics ?? descriptor.template,
  );
}

/// Un brouillon de signature valide, sous la classe [heroClass] — `null`
/// pour eprouver le refus d'une signature sans proprietaire.
EntityDraft fixtureSignatureDraft({
  String id = 'eclair',
  String? owner = 'mage',
  String? mechanics,
}) {
  final descriptor = kEntityDescriptors[EntityCategory.signature]!;
  return EntityDraft(
    descriptor: descriptor,
    id: id,
    owner: owner,
    bilingual: const {
      'name_fr': 'Eclair',
      'name_en': 'Lightning',
      'description_fr': 'Inflige 6 degats.',
      'description_en': 'Deal 6 damage.',
    },
    mechanics: mechanics ?? descriptor.template,
  );
}
