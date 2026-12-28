import 'dart:math' show max, min;

import 'package:meta/meta.dart';
import 'charge_track.dart';
import 'enemy_trait.dart';
import 'might_target.dart';
import 'status_effect.dart';

@immutable
class EntityStats {
  final int maxPv;
  final int currentPv;
  final int maxMana;
  final int currentMana;
  final int armure;
  final int mastery; // Maîtrise : chaque passif déclare ce qu'un point lui apporte (spec P-49, §6)
  final int might; // Puissance permanente : ce qu'elle renforce, voir mightTargets
  final Set<MightTarget> mightTargets; // Copie de l'orientation de la classe (spec P-41, §7.1)
  final int luck;
  final int level;
  final int xp;
  final int critChance;
  final double critMultiplier;
  final List<StatusEffect> statuses;

  /// La piste de chaque charge posée sur ce porteur, par id (spec P-53, §4.1).
  /// Hors sauvegarde : ni `toJson` ni `fromJson` n'y touchent.
  final Map<String, ChargeTrack> charges;

  /// Un [ChargeHit] par coup reçu qui a eu un bonus de Foudre, dans l'ordre.
  /// Ne sert qu'à l'affichage : il grossit le temps d'un combat, et
  /// [clearCombatEffects] le vide. Hors sauvegarde : ni `toJson` ni `fromJson`.
  final List<ChargeHit> chargeHits;

  /// Un [TraitKind] par trait qui a joué sur ce porteur, dans l'ordre : ce que
  /// le rendu lit pour montrer l'esquive et la riposte. [clearCombatEffects]
  /// le vide. Hors sauvegarde : ni `toJson` ni `fromJson`.
  final List<TraitKind> traitLog;

  /// Les coups que l'abri de ce porteur a arrêtés (biomes, vague 3, M64) : ce
  /// que le rendu lit pour le dire à chacun. [clearCombatEffects] le remet à 0.
  /// Hors sauvegarde : ni `toJson` ni `fromJson`.
  final int shelteredHits;

  /// Ce que les coups ont ôté à ce porteur, PV et Armure ([hitLosses]), et le
  /// plus gros d'entre eux ([biggestHit]) : ce que comptent les statistiques de
  /// la run (biomes, vague 6, M149). [clearCombatEffects] les remet à 0. Hors
  /// sauvegarde : ni `toJson` ni `fromJson`.
  final int hitLosses;
  final int biggestHit;

  /// Les PV sous lesquels aucun dégât ne le fait descendre (biomes, vague 6,
  /// W16), 0 sans plancher : un champ calculé, que `GuardRules.settle` écrit à
  /// chaque écriture de l'état du combat. Hors sauvegarde : ni `toJson` ni
  /// `fromJson`.
  final int hpFloor;
  final bool lastActionWasCrit;

  EntityStats({
    required this.maxPv,
    required this.currentPv,
    this.maxMana = 0,
    this.currentMana = 0,
    required this.armure,
    this.mastery = 0,
    required this.might,
    this.mightTargets = const {MightTarget.attack},
    this.luck = 0,
    this.level = 1,
    this.xp = 0,
    this.critChance = 0,
    this.critMultiplier = 1.5,
    List<StatusEffect> statuses = const [],
    Map<String, ChargeTrack> charges = const {},
    List<ChargeHit> chargeHits = const [],
    List<TraitKind> traitLog = const [],
    this.shelteredHits = 0,
    this.hitLosses = 0,
    this.biggestHit = 0,
    this.hpFloor = 0,
    this.lastActionWasCrit = false,
  })  : statuses = List.unmodifiable(statuses),
        charges = Map.unmodifiable(charges),
        chargeHits = List.unmodifiable(chargeHits),
        traitLog = List.unmodifiable(traitLog);

  EntityStats copyWith({
    int? maxPv,
    int? currentPv,
    int? maxMana,
    int? currentMana,
    int? armure,
    int? mastery,
    int? might,
    Set<MightTarget>? mightTargets,
    int? luck,
    int? level,
    int? xp,
    int? critChance,
    double? critMultiplier,
    List<StatusEffect>? statuses,
    Map<String, ChargeTrack>? charges,
    List<ChargeHit>? chargeHits,
    List<TraitKind>? traitLog,
    int? shelteredHits,
    int? hitLosses,
    int? biggestHit,
    int? hpFloor,
    bool? lastActionWasCrit,
  }) {
    return EntityStats(
      maxPv: maxPv ?? this.maxPv,
      currentPv: currentPv ?? this.currentPv,
      maxMana: maxMana ?? this.maxMana,
      currentMana: currentMana ?? this.currentMana,
      armure: armure ?? this.armure,
      mastery: mastery ?? this.mastery,
      might: might ?? this.might,
      mightTargets: mightTargets ?? this.mightTargets,
      luck: luck ?? this.luck,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      critChance: critChance ?? this.critChance,
      critMultiplier: critMultiplier ?? this.critMultiplier,
      statuses: statuses ?? this.statuses,
      charges: charges ?? this.charges,
      chargeHits: chargeHits ?? this.chargeHits,
      traitLog: traitLog ?? this.traitLog,
      shelteredHits: shelteredHits ?? this.shelteredHits,
      hitLosses: hitLosses ?? this.hitLosses,
      biggestHit: biggestHit ?? this.biggestHit,
      hpFloor: hpFloor ?? this.hpFloor,
      lastActionWasCrit: lastActionWasCrit ?? this.lastActionWasCrit,
    );
  }

  factory EntityStats.fromJson(Map<String, dynamic> json) {
    var statusesJson = json['statuses'] as List?;
    List<StatusEffect> parsedStatuses = [];
    if (statusesJson != null) {
      parsedStatuses = statusesJson
          .map((e) => StatusEffect.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return EntityStats(
      maxPv: json['maxPv'] as int,
      currentPv: json['currentPv'] as int,
      maxMana: json['maxMana'] as int? ?? 0,
      currentMana: json['currentMana'] as int? ?? 0,
      armure: json['armure'] as int,
      mastery: json['mastery'] as int? ?? 0,
      might: json['might'] as int? ?? 0,
      mightTargets: json['mightTargets'] == null
          ? const {MightTarget.attack}
          : MightTarget.parseAll(json['mightTargets']),
      luck: json['luck'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      xp: json['xp'] as int? ?? 0,
      critChance: json['critChance'] as int? ?? 0,
      critMultiplier: (json['critMultiplier'] as num?)?.toDouble() ?? 1.5,
      statuses: parsedStatuses,
      lastActionWasCrit: json['lastActionWasCrit'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'maxPv': maxPv,
    'currentPv': currentPv,
    'maxMana': maxMana,
    'currentMana': currentMana,
    'armure': armure,
    'mastery': mastery,
    'might': might,
    'mightTargets': [
      for (final target in MightTarget.values)
        if (mightTargets.contains(target)) target.name,
    ],
    'luck': luck,
    'level': level,
    'xp': xp,
    'critChance': critChance,
    'critMultiplier': critMultiplier,
    'statuses': statuses.map((s) => s.toJson()).toList(),
    'lastActionWasCrit': lastActionWasCrit,
  };

  /// Ajoute un statut, ou le combine à l'entrée de même statut et même source
  EntityStats addStatus(StatusEffect effect) {
    final index = statuses.indexWhere((s) => s.mergesWith(effect));
    List<StatusEffect> newStatuses = List.from(statuses);

    if (index != -1) {
      newStatuses[index] = newStatuses[index].combine(effect);
    } else {
      newStatuses.add(effect);
    }

    return copyWith(statuses: newStatuses);
  }

  /// Décrémente la durée des statuts de [family] et supprime ceux d'entre eux
  /// qui expirent ; les autres familles passent intactes, une marque à 0 qui
  /// attend de frapper comprise (bestiaire, vague 9, A11). Les entrées des
  /// charges de [chargeIds] passent intactes : leurs points ne vieillissent
  /// pas, ils se règlent par les règles des charges. [where] n'en retient que
  /// certains de la famille.
  EntityStats tickStatuses(
    Set<String> chargeIds, {
    required StatusFamily family,
    bool Function(StatusEffect status)? where,
  }) {
    return copyWith(
      statuses: [
        for (final s in statuses)
          if (chargeIds.contains(s.id) ||
              StatusFamily.of(s.id) != family ||
              !(where?.call(s) ?? true))
            s
          else if (s.duration > 1)
            s.copyWith(duration: s.duration - 1),
      ],
    );
  }

  /// Vide ce que le combat a posé : les statuts, les pistes des charges et les
  /// journaux des coups, des traits, de l'abri et des pertes.
  EntityStats clearCombatEffects() => copyWith(
        statuses: const [],
        charges: const {},
        chargeHits: const [],
        traitLog: const [],
        shelteredHits: 0,
        hitLosses: 0,
        biggestHit: 0,
      );

  int get effectiveMastery {
    int bonus = 0;
    for (var status in statuses) {
      if (status.id == 'mastery') {
        bonus += status.value;
      }
    }
    return mastery + bonus;
  }

  /// La Puissance permanente plus la Puissance temporaire que portent les
  /// statuts.
  int get effectiveMight {
    int bonus = 0;
    for (var status in statuses) {
      if (status.id == 'might') {
        bonus += status.value;
      }
    }
    return might + bonus;
  }

  int get effectiveCritChance {
    int bonus = 0;
    for (var status in statuses) {
      if (status.id == 'crit_chance') {
        bonus += status.value;
      }
    }
    return critChance + bonus;
  }

  /// Inflige [amount] dégâts. [armorPiercePercent] % de l'Armure — au moins
  /// [armorPierceFloor], jamais plus que l'Armure présente — est ignoré : cette
  /// part ne protège pas et n'est pas consommée (spec §4.6, A16). [sheltered],
  /// le porteur est à l'abri : ni Armure ni PV perdus, le coup seul se note
  /// (biomes, vague 3, M64). Ce qui passerait sous [hpFloor] est perdu (vague 6,
  /// W16).
  EntityStats takeDamage(
    int amount, {
    bool isCrit = false,
    int armorPiercePercent = 0,
    int armorPierceFloor = 0,
    bool sheltered = false,
  }) {
    if (amount <= 0) return copyWith(lastActionWasCrit: isCrit);
    if (sheltered) return copyWith(shelteredHits: shelteredHits + 1);

    final percent = min(100, armorPiercePercent);
    final ignored = percent > 0
        ? min(armure, max((percent * armure + 50) ~/ 100, armorPierceFloor))
        : 0;
    final protecting = armure - ignored;

    // 2. Absorption via Armure : seule la part qui protège encaisse
    int damageAfterArmor = amount - protecting;
    int newArmor = armure;
    int newPv = currentPv;

    if (damageAfterArmor > 0) {
      // L'armure qui protège est brisée, le reste va aux PV
      newArmor = ignored;
      newPv -= damageAfterArmor;
    } else {
      // L'armure encaisse tout
      newArmor -= amount;
    }

    newPv = max(newPv, min(hpFloor, currentPv));

    final lost = (armure - newArmor) + (currentPv - newPv);
    return copyWith(
      armure: newArmor,
      currentPv: newPv,
      hitLosses: hitLosses + lost,
      biggestHit: max(biggestHit, lost),
      lastActionWasCrit: isCrit,
    );
  }
}
