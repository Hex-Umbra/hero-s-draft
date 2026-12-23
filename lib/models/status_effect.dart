enum StatusType { buff, debuff }

/// Les familles d'un statut (spec P-05 vague 5, A11, B167) : un périodique
/// agit au début du tour de son porteur et y vieillit, sauf le Poison du héros,
/// à la fin du tour ennemi (biomes, vague 3, M60) ; un durable vieillit à
/// la fin du tour de son porteur ; un statut à échéance (bestiaire, vague 9,
/// A11) compte les tours de son porteur au bout desquels il frappe, et chaque
/// pose garde son montant et sa date. Les charges ne vieillissent pas.
enum StatusFamily {
  periodic,
  lasting,
  deadline;

  static const Set<String> periodicIds = {
    'poison',
    'might_regen',
    'armor_regen',
    'mana_regen',
    'hp_regen',
  };

  static const Set<String> deadlineIds = {'mark'};

  static StatusFamily of(String id) => periodicIds.contains(id)
      ? periodic
      : deadlineIds.contains(id)
          ? deadline
          : lasting;
}

/// L'identité de ce qui pose un statut, `<nature>:<id>` (spec P-43 E0, §4.2).
///
/// Le seul endroit qui écrive ces formes. La source est l'identifiant du
/// **contenu** qui pose, jamais celui d'un exemplaire : deux exemplaires d'une
/// même carte sont une même source, et la même source rejouée s'additionne
/// comme avant (D36). Le préfixe de nature empêche une carte et un passif de
/// même identifiant de se confondre.
abstract final class StatusSource {
  /// Une carte, par l'id de sa donnée : `card:demon_form`.
  static String card(String cardId) => 'card:$cardId';

  /// Une règle de classe, par la ressource qu'elle convertit, dans le
  /// vocabulaire du fichier (`StatRule.statName`) : `rule:armor`.
  static String rule(String resource) => 'rule:$resource';

  /// Un passif, par son id : `passive:rage`.
  static String passive(String passiveId) => 'passive:$passiveId';

  /// Une relique, par son id : `relic:pen_nib`.
  static String relic(String relicId) => 'relic:$relicId';

  /// Un statut qui en pose un autre, par l'id du statut qui pose :
  /// `status:might_regen`.
  static String status(String statusId) => 'status:$statusId';

  /// La rage des membres d'un ennemi fait de parties (biomes, vague 4, F8), par
  /// l'id de la donnée de ce dernier : `rage:hydra`.
  static String rage(String enemyId) => 'rage:$enemyId';

  /// L'innocence du héros devant un ennemi (biomes, vague 4, F14), par l'id de
  /// la donnée de ce dernier : `innocence:judge`.
  static String innocence(String enemyId) => 'innocence:$enemyId';

  /// Un Contrat (biomes, vague 4, F18, F22), par l'id de l'instance qui le
  /// tendait : à sa mort, sa seule Puissance part, même face à un autre porteur
  /// de la même espèce. La seule source qui nomme un exemplaire.
  static String contract(String bearerId) => 'contract:$bearerId';

  /// Un ennemi, par l'id de sa donnée, jamais celui de l'instance :
  /// `enemy:orc`.
  static String enemy(String enemyId) => 'enemy:$enemyId';
}

class StatusEffect {
  final String id;
  final String name;
  final StatusType type;
  final int value;
  final int duration;
  final bool isStackable;

  /// Ce qui a posé le statut ([StatusSource]), ou `null` : « sans source ».
  /// La Puissance en reçoit une (spec P-43 E0, A1), et l'altération d'une
  /// innocence (biomes, vague 4, F14) ; tout autre statut est posé sans source.
  final String? sourceId;

  const StatusEffect({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.duration,
    this.isStackable = true,
    this.sourceId,
  });

  StatusEffect copyWith({
    String? id,
    String? name,
    StatusType? type,
    int? value,
    int? duration,
    bool? isStackable,
    String? sourceId,
  }) {
    return StatusEffect(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      duration: duration ?? this.duration,
      isStackable: isStackable ?? this.isStackable,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  factory StatusEffect.fromJson(Map<String, dynamic> json) {
    return StatusEffect(
      id: json['id'] as String,
      name: json['name'] as String,
      type: StatusType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => StatusType.buff,
      ),
      value: json['value'] as int,
      duration: json['duration'] as int,
      isStackable: json['isStackable'] as bool? ?? true,
      // Absente d'une sauvegarde écrite avant P-43 E0 : sans source.
      sourceId: json['sourceId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.toString().split('.').last,
    'value': value,
    'duration': duration,
    'isStackable': isStackable,
    if (sourceId != null) 'sourceId': sourceId,
  };

  /// Vrai si [other] rejoint cet effet plutôt que d'ouvrir une autre entrée :
  /// même statut **et** même source, `null` compris (spec P-43 E0, §4.1) ;
  /// jamais pour un statut à échéance (bestiaire, vague 9, A11). La seule
  /// règle de fusion, que lisent [combine] et `EntityStats.addStatus`.
  bool mergesWith(StatusEffect other) =>
      id == other.id &&
      sourceId == other.sourceId &&
      StatusFamily.of(id) != StatusFamily.deadline;

  /// Retourne un nouvel effet combiné si stackable, sinon rafraîchit la durée.
  /// Rendu tel quel si [other] ne le rejoint pas ([mergesWith]).
  StatusEffect combine(StatusEffect other) {
    if (!mergesWith(other)) return this;
    if (isStackable) {
      return copyWith(
        value: value + other.value,
        duration: duration > other.duration
            ? duration
            : other.duration, // Ne pas additionner les durées
      );
    } else {
      // Rafraîchit la durée si elle est plus grande
      return copyWith(
        duration: other.duration > duration ? other.duration : duration,
        value: other.value > value ? other.value : value,
      );
    }
  }
}
