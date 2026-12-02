import 'package:flutter/foundation.dart';
import '../../services/audio/audio_source.dart';
import 'game_data_registry.dart';

enum RelicTrigger {
  startOfRun,
  startOfCombat,
  startOfTurn,
  endOfTurn,
  onCardPlayed,
  onEnemyKilled,
  onAttackPlayed,
  onSkillPlayed,
  onPowerPlayed,

  /// Le héros vient de subir des dégâts. Posé par le lot B de P-41 (spec §6.4)
  /// pour le passif *Ferveur* ; aucune relique ne l'emploie. Les `switch` de
  /// l'énumération étant exhaustifs, le compilateur désigne ses lecteurs
  /// d'affichage : les trois des reliques, et les deux de la carte de passif
  /// (`passiveTriggerLabel`, `passiveTriggerIcon`).
  onDamageTaken,

  /// Le héros vient de jouer une carte qui a un effet `damage`. Posé par la
  /// tranche 3 de P-42 pour le passif *Marque du Mage*, son seul lecteur ;
  /// aucune relique ne l'emploie. Les `switch` d'affichage le nomment.
  onDamagingCardPlayed,
}

enum RelicRarity { common, uncommon, rare, epic, legendary }

class RelicData implements AudioSource {
  final String id;
  final String nameEn;
  final String nameFr;
  final String descriptionEn;
  final String descriptionFr;
  final RelicTrigger trigger;
  final String effectType; // ex: 'gain_energy', 'gain_might', 'heal_on_kill'
  final int value;
  final RelicRarity rarity;
  final String emoji;
  @override
  final String? sfx; // Identifiant de son propre a la relique (voir audio.json)

  @override
  String? get animation => null;

  const RelicData({
    required this.id,
    this.nameEn = '',
    this.nameFr = '',
    this.descriptionEn = '',
    this.descriptionFr = '',
    required this.trigger,
    required this.effectType,
    required this.value,
    required this.rarity,
    required this.emoji,
    this.sfx,
  });

  String getName(String locale) => locale == 'fr' ? nameFr : nameEn;
  String getDescription(String locale) =>
      locale == 'fr' ? descriptionFr : descriptionEn;

  factory RelicData.fromJson(Map<String, dynamic> json) {
    final nEn = json['name_en'] as String? ?? json['name'] as String? ?? '';
    final nFr = json['name_fr'] as String? ?? json['name'] as String? ?? '';
    final dEn =
        json['description_en'] as String? ??
        json['description'] as String? ??
        '';
    final dFr =
        json['description_fr'] as String? ??
        json['description'] as String? ??
        '';

    return RelicData(
      id: json['id'] as String,
      nameEn: nEn,
      nameFr: nFr,
      descriptionEn: dEn,
      descriptionFr: dFr,
      trigger: RelicTrigger.values.firstWhere((e) => e.name == json['trigger']),
      effectType: json['effectType'] as String,
      value: json['value'] as int,
      rarity: RelicRarity.values.firstWhere((e) => e.name == json['rarity']),
      emoji: json['emoji'] as String? ?? '🪙',
      sfx: json['sfx'] as String?,
    );
  }

  static RelicData? getById(String id) {
    final registry = GameDataRegistry.instance;
    if (registry == null) return null;
    try {
      return registry.relics.firstWhere((r) => r.id == id);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('RelicData.getById: no relic found for id "$id" ($e)');
      }
      return null;
    }
  }
}
