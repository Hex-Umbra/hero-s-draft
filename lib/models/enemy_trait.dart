import 'dart:math' show min;

import 'package:meta/meta.dart';

import 'data/bilingual_pair.dart';
import 'data/contract_data.dart';
import 'data/gesture_table.dart';
import 'enemy_intent.dart';
import 'rewind_state.dart';

/// Les genres de trait : un effet permanent que l'ennemi porte dès le début du
/// combat (spec P-05 vague 4, §4.3 ; la meute, vague 5, §4.4 ; le déterrement
/// et le glas, biomes, vague 2, C1 ; le sac, vague 3, E1 ; les Contrats, vague
/// 4, F1 ; le miroir, le vol, la Séduction et la traversée, vague 5, V1, V9,
/// V14, V18 ; la garde et le Recommencement, vague 6, W14).
enum TraitKind {
  dodge,
  riposte,
  pack,
  unearth,
  toll,
  sack,
  contracts,
  mirror,
  theft,
  seduction,
  crossing,
  guarded,
  rewind,
}

/// Le rang d'un ennemi dans son combat, d'où se lit la chance de ses traits :
/// le champion d'une élite, un ennemi d'un nœud d'élite ou un boss, ou tout
/// autre ennemi.
enum EnemyRank { normal, elite, champion }

/// La chance d'un trait, en pourcentage, par rang : écrite en JSON par un
/// entier, la même à tout rang, ou par une table qui nomme les trois rangs,
/// `{"normal": 10, "elite": 20, "champion": 33}`.
@immutable
final class TraitChance {
  final int normal;
  final int elite;
  final int champion;

  const TraitChance({
    required this.normal,
    required this.elite,
    required this.champion,
  })  : assert(normal >= 0 && normal <= 100),
        assert(elite >= 0 && elite <= 100),
        assert(champion >= 0 && champion <= 100);

  /// La même chance à tout rang.
  const TraitChance.flat(int chance)
      : this(normal: chance, elite: chance, champion: chance);

  /// La chance au rang [rank].
  int at(EnemyRank rank) => switch (rank) {
        EnemyRank.normal => normal,
        EnemyRank.elite => elite,
        EnemyRank.champion => champion,
      };

  /// Lit une chance : un entier de 1 à 100, ou une table qui porte les trois
  /// rangs, chacun de 1 à 100, et aucune autre clé.
  factory TraitChance.fromJson(Object? raw) {
    if (raw is Map) {
      for (final key in raw.keys) {
        if (!EnemyRank.values.any((rank) => rank.name == key)) {
          throw FormatException(
            'rang `$key` refusé dans une chance — admis : '
            '${EnemyRank.values.map((r) => '`${r.name}`').join(', ')}',
          );
        }
      }
      int rate(EnemyRank rank) {
        final chance = raw[rank.name];
        if (chance is! int || chance < 1 || chance > 100) {
          throw FormatException(
            'chance `$chance` au rang `${rank.name}` — admise : de 1 à 100',
          );
        }
        return chance;
      }

      return TraitChance(
        normal: rate(EnemyRank.normal),
        elite: rate(EnemyRank.elite),
        champion: rate(EnemyRank.champion),
      );
    }
    if (raw is! int || raw < 1 || raw > 100) {
      throw FormatException('chance `$raw` — admise : de 1 à 100');
    }
    return TraitChance.flat(raw);
  }

  /// Un entier si la chance est la même à tout rang, sinon la table.
  Object toJson() => normal == elite && elite == champion
      ? normal
      : {
          for (final rank in EnemyRank.values) rank.name: at(rank),
        };

  @override
  bool operator ==(Object other) =>
      other is TraitChance &&
      other.normal == normal &&
      other.elite == elite &&
      other.champion == champion;

  @override
  int get hashCode => Object.hash(normal, elite, champion);

  @override
  String toString() => 'TraitChance(${toJson()})';
}

/// Le rôle d'un porteur de meute sur le plateau (spec P-05 vague 5, §5.5) :
/// l'invocateur, un invoqué dont l'invocateur vit, ou un invoqué orphelin.
enum PackRole { leader, member, orphan }

/// Un trait d'ennemi. Les constructeurs des traits à chance admettent 0 % (le
/// débogage le force) ; le chargement exige de 1 à 100.
@immutable
sealed class EnemyTrait {
  const EnemyTrait();

  TraitKind get kind;

  Map<String, dynamic> toJson();

  /// Les traits chiffrés : ceux dont le nombre suit la difficulté, chacun à sa
  /// ligne dans la table des familles de `encounters.json`, qui la refuse
  /// manquante ou de trop (biomes, vague 2, C3). La meute n'en est pas : son
  /// aura ne suit aucune famille. Le glas et la traversée non plus : leur coup
  /// est un `damage`.
  /// Le miroir et le vol non plus : leurs gestes ont la leur, celle de tout
  /// porteur d'une [GestureTable].
  static const List<TraitKind> scaled = [
    TraitKind.unearth,
    TraitKind.contracts,
  ];

  static const List<String> _admittedKeys = [
    'type',
    'chance',
    'effects',
    'value',
    'every',
    'perPhase',
    ..._sackImageKeys,
    ..._contractKeys,
    ..._mirrorKeys,
    'refusal',
    'selfShare',
    ..._crossingKeys,
    ..._rewindKeys,
  ];

  /// Les deux images d'un sac qui se lance.
  static const List<String> _sackImageKeys = ['thrownPath', 'burstPath'];

  /// Les clés des Contrats, `type` à part.
  static const List<String> _contractKeys = [
    'debt',
    'shout_fr',
    'shout_en',
    'list',
  ];

  /// Les clés du miroir, `type` à part.
  static const List<String> _mirrorKeys = ['memory', 'gestures'];

  /// Les clés du vol, `type` à part.
  static const List<String> _theftKeys = ['gestures'];

  /// Les clés de la Séduction, `type` à part.
  static const List<String> _seductionKeys = [
    'perPhase',
    'chance',
    'refusal',
    'selfShare',
  ];

  /// Les clés de la traversée, `type` à part.
  static const List<String> _crossingKeys = ['turns', 'fare', 'landing'];

  /// Les clés du Recommencement, `type` à part.
  static const List<String> _rewindKeys = ['acts'];

  /// Celles d'entre elles que d'autres traits lisent aussi, chacune jugée à sa
  /// place.
  static const List<String> _sharedKeys = ['perPhase', 'chance'];

  /// Les traits qui n'admettent que leurs propres clés, que nul autre n'admet,
  /// [_sharedKeys] à part.
  static const Map<TraitKind, List<String>> _ownKeys = {
    TraitKind.contracts: _contractKeys,
    TraitKind.mirror: _mirrorKeys,
    TraitKind.theft: _theftKeys,
    TraitKind.seduction: _seductionKeys,
    TraitKind.crossing: _crossingKeys,
    TraitKind.guarded: [],
    TraitKind.rewind: _rewindKeys,
  };

  /// Lit un trait. Refuse, dans l'ordre : une clé hors des clés admises, un
  /// type absent ou inconnu, toute autre clé que `type` et ses deux images sur
  /// `sack`, qui vont ensemble et n'ont de sens que là, `value` hors de `pack` et d'`unearth`, `every` hors
  /// de `toll` ; sur `pack` et `unearth`, `chance` ou `effects`, puis `value`
  /// absente ou sous 1 ; sur `toll`, `chance`, un `every` qui n'est pas une liste
  /// non vide d'entiers d'au moins 1, des `effects` qui ne sont pas un unique
  /// coup vers le héros ; ailleurs une chance absente ou hors de 1 à
  /// 100 ([TraitChance.fromJson]), `effects` sur une esquive, puis sur une
  /// riposte `effects` absente, vide ou de plus d'un effet, tout effet hors
  /// de [RiposteTrait.castable], et un `perPhase`, refusé hors d'elle et de la Séduction, qui n'est
  /// pas une liste non vide d'entiers d'au moins 1 ou dont la première n'est pas
  /// la `value` de l'effet (biomes, vague 3, E2). Les clés de `contracts`, de
  /// `mirror`, de `theft`, de `seduction` et de `crossing` ne se lisent que sur
  /// eux, [_sharedKeys] à part, et ils n'en admettent aucune autre :
  /// [_readContracts], [_readMirror], [GestureTable.fromJson], [_readSeduction]
  /// et [_readCrossing] les jugent (vague 4, F15 ; vague 5, V6, V9, V14, V18).
  factory EnemyTrait.fromJson(Map<String, dynamic> json) {
    for (final key in json.keys) {
      if (!_admittedKeys.contains(key)) {
        throw FormatException(
          'clé `$key` refusée sur un trait — admises : '
          '${_admittedKeys.map((k) => '`$k`').join(', ')}',
        );
      }
    }
    final type = json['type'];
    final kind = TraitKind.values.where((k) => k.name == type).firstOrNull;
    if (kind == null) {
      throw FormatException(
        'type de trait `$type` inconnu — admis : '
        '${TraitKind.values.map((k) => '`${k.name}`').join(', ')}',
      );
    }
    if (kind == TraitKind.sack) {
      for (final key in json.keys) {
        if (key == 'type' || _sackImageKeys.contains(key)) continue;
        throw FormatException(
          'clé `$key` refusée sur `sack` — admises : `type`, `thrownPath`, '
          '`burstPath`',
        );
      }
    } else if (_sackImageKeys.any(json.containsKey)) {
      throw const FormatException(
        '`thrownPath` et `burstPath` ne se lisent que sur `sack`',
      );
    }
    for (final key in json.keys) {
      if (key == 'type') continue;
      final own = _ownKeys[kind];
      if (own != null) {
        if (own.contains(key)) continue;
        throw FormatException(
          'clé `$key` refusée sur `${kind.name}` — admises : '
          '${['type', ...own].map((k) => '`$k`').join(', ')}',
        );
      }
      final owners = [
        for (final MapEntry(key: owner, value: keys) in _ownKeys.entries)
          if (keys.contains(key)) '`${owner.name}`',
      ];
      if (owners.isEmpty || _sharedKeys.contains(key)) continue;
      throw FormatException('`$key` ne se lit que sur ${owners.join(' et ')}');
    }
    if (kind != TraitKind.pack &&
        kind != TraitKind.unearth &&
        json.containsKey('value')) {
      throw const FormatException(
        '`value` ne se lit que sur `pack` et `unearth`',
      );
    }
    if (kind != TraitKind.toll && json.containsKey('every')) {
      throw const FormatException('`every` ne se lit que sur `toll`');
    }
    if (kind != TraitKind.riposte &&
        kind != TraitKind.seduction &&
        json.containsKey('perPhase')) {
      throw const FormatException(
        '`perPhase` ne se lit que sur `riposte` et `seduction`',
      );
    }
    switch (kind) {
      case TraitKind.pack:
        return PackTrait(_readValue(json, kind));
      case TraitKind.unearth:
        return UnearthTrait(_readValue(json, kind));
      case TraitKind.toll:
        return _readToll(json);
      case TraitKind.sack:
        return _readSack(json);
      case TraitKind.contracts:
        return _readContracts(json);
      case TraitKind.mirror:
        return _readMirror(json);
      case TraitKind.theft:
        return TheftTrait(GestureTable.fromJson(json['gestures']));
      case TraitKind.seduction:
        return _readSeduction(json);
      case TraitKind.crossing:
        return _readCrossing(json);
      case TraitKind.guarded:
        return const GuardedTrait();
      case TraitKind.rewind:
        return _readRewind(json);
      case TraitKind.dodge:
        final chance = TraitChance.fromJson(json['chance']);
        if (json.containsKey('effects')) {
          throw const FormatException('`effects` refusée sur une esquive');
        }
        return DodgeTrait.ranked(chance);
      case TraitKind.riposte:
        final chance = TraitChance.fromJson(json['chance']);
        final raw = json['effects'];
        if (raw is! List || raw.isEmpty) {
          throw const FormatException(
            '`effects` est exigée sur une riposte, et non vide',
          );
        }
        if (raw.length > 1) {
          throw FormatException(
            '${raw.length} effets : une riposte en porte 1 en 0.6.4',
          );
        }
        final effect = EnemyEffect.fromJson(raw.first as Map<String, dynamic>);
        if (!RiposteTrait.castable.any((line) => line.admits(effect))) {
          final status = effect.effect.statusId;
          throw FormatException(
            "`${effect.effect.type}`${status == null ? '' : ' (`$status`)'} "
            "vers `${effect.target.name}` n'est pas un effet de riposte — "
            'admis : '
            '${RiposteTrait.castable.map((line) => line.label).join(', ')}',
          );
        }
        return RiposteTrait.ranked(
          chance,
          [effect],
          perPhase: _readPerPhase(json, effect),
        );
    }
  }

  /// Les doses par phase d'une riposte de [effect] ; nulles sans la clé.
  static List<int>? _readPerPhase(
    Map<String, dynamic> json,
    EnemyEffect effect,
  ) {
    if (!json.containsKey('perPhase')) return null;
    final doses = json['perPhase'];
    if (doses is! List ||
        doses.isEmpty ||
        doses.any((dose) => dose is! int || dose < 1)) {
      throw FormatException(
        '`perPhase` est une liste non vide de doses, au moins 1, une par phase '
        '— reçu `$doses`',
      );
    }
    if (doses.first != effect.effect.value) {
      throw FormatException(
        "`perPhase` s'ouvre par la `value` de l'effet, "
        '${effect.effect.value} — reçu ${doses.first}',
      );
    }
    return doses.cast<int>();
  }

  static SackTrait _readSack(Map<String, dynamic> json) {
    if (!_sackImageKeys.any(json.containsKey)) return const SackTrait();
    final thrown = json['thrownPath'];
    final burst = json['burstPath'];
    if (thrown is! String ||
        thrown.isEmpty ||
        burst is! String ||
        burst.isEmpty) {
      throw const FormatException(
        '`thrownPath` et `burstPath` vont ensemble, non vides',
      );
    }
    return SackTrait(images: (thrownPath: thrown, burstPath: burst));
  }

  /// Les Contrats de [json] : une dette d'au moins 1, le cri du refus en deux
  /// langues, et une liste non vide d'ids distincts, dont chaque faute remonte
  /// nommée `list[i]`, compté depuis 0.
  static ContractsTrait _readContracts(Map<String, dynamic> json) {
    final debt = json['debt'];
    if (debt is! int || debt < 1) {
      throw FormatException(
        '`debt` est ce que chaque Contrat signé coûte au héros à la fin de '
        'chaque phase ennemie, au moins 1 — reçu `$debt`',
      );
    }
    final (shoutFr, shoutEn) = bilingualPair(json, 'shout');
    final raw = json['list'];
    if (raw is! List || raw.isEmpty) {
      throw const FormatException('`list` est une liste de Contrats, non vide');
    }
    final list = <ContractData>[];
    for (final (i, entry) in raw.indexed) {
      try {
        final contract = ContractData.fromJson(entry);
        if (list.any((other) => other.id == contract.id)) {
          throw FormatException('deux Contrats `${contract.id}`');
        }
        list.add(contract);
      } on FormatException catch (e) {
        throw FormatException('`list[$i]` : ${e.message}');
      }
    }
    return ContractsTrait(
      debt: debt,
      shoutFr: shoutFr,
      shoutEn: shoutEn,
      list: List.unmodifiable(list),
    );
  }

  /// Le Recommencement de [json] : une liste non vide d'actes connus, distincts.
  static RewindTrait _readRewind(Map<String, dynamic> json) {
    final raw = json['acts'];
    final acts = [
      if (raw is List)
        for (final key in raw) ?RewindAct.ofKey(key),
    ];
    if (raw is! List ||
        acts.isEmpty ||
        acts.length != raw.length ||
        acts.toSet().length != acts.length) {
      throw FormatException(
        "`acts` est une liste non vide d'actes distincts — admis : "
        '${RewindAct.values.map((act) => '`${act.key}`').join(', ')} — reçu '
        '`$raw`',
      );
    }
    return RewindTrait(List.unmodifiable(acts));
  }

  static MirrorTrait _readMirror(Map<String, dynamic> json) {
    final memory = json['memory'];
    if (memory is! List ||
        memory.isEmpty ||
        memory.any((cards) => cards is! int || cards < 1)) {
      throw FormatException(
        '`memory` est une liste non vide de nombres de cartes, au moins 1, un '
        'par phase — reçu `$memory`',
      );
    }
    return MirrorTrait(
      memory.cast<int>(),
      GestureTable.fromJson(json['gestures']),
    );
  }

  static SeductionTrait _readSeduction(Map<String, dynamic> json) {
    final charges = json['perPhase'];
    if (charges is! List ||
        charges.isEmpty ||
        charges.any((count) => count is! int || count < 1)) {
      throw FormatException(
        '`perPhase` est une liste non vide de charges, au moins 1, une valeur '
        'par phase — reçu `$charges`',
      );
    }
    int percent(String key) {
      final value = json[key];
      if (value is int && value >= 1 && value <= 100) return value;
      throw FormatException(
        '`$key` est un pourcentage sur `seduction`, de 1 à 100 — reçu `$value`',
      );
    }

    return SeductionTrait(
      charges.cast<int>(),
      chance: percent('chance'),
      refusal: percent('refusal'),
      selfShare: percent('selfShare'),
    );
  }

  /// La traversée de [json] : une longueur d'au moins 2 par phase, une rame
  /// puis la rive ; un prix d'au moins 1 ; et une rive, une intention nommée,
  /// sans autre clé que ses noms et ses effets, qui ouvre par un coup.
  static CrossingTrait _readCrossing(Map<String, dynamic> json) {
    final turns = json['turns'];
    if (turns is! List ||
        turns.isEmpty ||
        turns.any((count) => count is! int || count < 2)) {
      throw FormatException(
        '`turns` est une liste non vide de nombres de tours, au moins 2, un par '
        'phase — reçu `$turns`',
      );
    }
    final fare = json['fare'];
    if (fare is! int || fare < 1) {
      throw FormatException(
        '`fare` est le mana que coûte de retenir la barque un tour, au moins 1 '
        '— reçu `$fare`',
      );
    }
    final raw = json['landing'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('`landing` est une intention, un objet');
    }
    const admitted = ['name_fr', 'name_en', 'effects'];
    final EnemyIntent landing;
    try {
      for (final key in raw.keys) {
        if (admitted.contains(key)) continue;
        throw FormatException(
          'clé `$key` refusée — admises : '
          '${admitted.map((k) => '`$k`').join(', ')}',
        );
      }
      bilingualPair(raw, 'name');
      landing = EnemyIntent.fromJson(raw);
      if (landing.lead.effect.type != 'damage' ||
          landing.lead.target != EnemyEffectTarget.hero) {
        throw const FormatException('elle ouvre par un `damage` → `hero`');
      }
    } on FormatException catch (e) {
      throw FormatException('`landing` : ${e.message}');
    }
    return CrossingTrait(turns.cast<int>(), fare: fare, landing: landing);
  }

  /// La `value` d'un trait [kind] sans chance ni effets.
  static int _readValue(Map<String, dynamic> json, TraitKind kind) {
    if (json.containsKey('chance') || json.containsKey('effects')) {
      throw FormatException('`${kind.name}` refuse `chance` et `effects`');
    }
    final value = json['value'];
    if (value is! int || value < 1) {
      throw FormatException('`${kind.name}` exige `value`, au moins 1');
    }
    return value;
  }

  static TollTrait _readToll(Map<String, dynamic> json) {
    if (json.containsKey('chance')) {
      throw const FormatException('`toll` refuse `chance`');
    }
    final every = json['every'];
    if (every is! List ||
        every.isEmpty ||
        every.any((cards) => cards is! int || cards < 1)) {
      throw FormatException(
        '`every` est une liste non vide de nombres de cartes, au moins 1, un '
        'par phase — reçu `$every`',
      );
    }
    final raw = json['effects'];
    final effect = raw is List && raw.length == 1
        ? EnemyEffect.fromJson(raw.single as Map<String, dynamic>)
        : null;
    if (effect == null ||
        !TollTrait.castable.any((line) => line.admits(effect)) ||
        effect.effect.hits > 1) {
      throw const FormatException(
        '`toll` exige dans `effects` un unique coup vers le héros : un seul '
        '`damage` → `hero`, sans `hits`',
      );
    }
    if (effect.fixed) {
      throw const FormatException(EnemyEffect.fixedPlaces);
    }
    return TollTrait(every.cast<int>(), [effect]);
  }
}

/// Un trait qui se déclenche au hasard : sa chance par rang, en pourcentage,
/// que le débogage peut forcer.
sealed class ChanceTrait extends EnemyTrait {
  /// [chance] % à tout rang.
  const ChanceTrait.flat(int chance)
      : _flat = chance,
        _ranked = null,
        assert(chance >= 0 && chance <= 100);

  const ChanceTrait.ranked(TraitChance chances)
      : _flat = 0,
        _ranked = chances;

  final int _flat;
  final TraitChance? _ranked;

  /// La chance, par rang.
  TraitChance get chances => _ranked ?? TraitChance.flat(_flat);

  /// La chance, en pourcentage, au rang [rank].
  int chanceAt(EnemyRank rank) => chances.at(rank);

  /// Le même trait, à [chance] % à tout rang.
  ChanceTrait withChance(int chance);
}

/// La meute : [value] de Puissance par lien (spec P-05 vague 5, §4.4) — sur
/// l'invocateur, par invoqué vivant ; sur l'invoqué, tant que son invocateur
/// vit. Sans chance.
final class PackTrait extends EnemyTrait {
  final int value;

  const PackTrait(this.value) : assert(value >= 1);

  @override
  TraitKind get kind => TraitKind.pack;

  @override
  Map<String, dynamic> toJson() => {'type': 'pack', 'value': value};
}

/// Le déterrement (biomes, vague 2, C1, C10) : le porteur qui perd, pendant un
/// tour du joueur, ce nombre de PV et d'Armure rend la dernière carte enterrée.
/// [value] est le seuil écrit ; `EnemyInstance.unearthThreshold` le met à
/// l'échelle.
final class UnearthTrait extends EnemyTrait {
  final int value;

  const UnearthTrait(this.value) : assert(value >= 1);

  @override
  TraitKind get kind => TraitKind.unearth;

  @override
  Map<String, dynamic> toJson() => {'type': 'unearth', 'value': value};
}

/// Le glas (biomes, vague 2, C1, C12 à C16) : au bout d'un nombre de cartes
/// jouées, [effects], un unique coup vers le héros, tombe aussitôt.
final class TollTrait extends EnemyTrait {
  /// Les cartes à jouer avant le glas, une valeur par phase : la racine
  /// d'abord. `EnemyData.fromJson` en vérifie le compte.
  final List<int> every;

  final List<EnemyEffect> effects;

  const TollTrait(this.every, this.effects);

  /// Les lignes de [EnemyEffect.castable] qu'un glas admet : un coup vers le
  /// héros.
  static Iterable<CastableEffect> get castable => EnemyEffect.castable.where(
        (line) =>
            line.type == 'damage' && line.target == EnemyEffectTarget.hero,
      );

  /// Les cartes à jouer avant le glas dans la phase [phase].
  int cardsAt(int phase) => every[phase];

  @override
  TraitKind get kind => TraitKind.toll;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'toll',
        'every': every,
        'effects': [for (final effect in effects) effect.toJson()],
      };
}

/// Le sac (biomes, vague 3, M57, M65) : l'or que le porteur a volé, son
/// `EnemyInstance.loot`, pèse dans les coups qui portent `perCoin`, se perd à
/// moitié quand le sac crève, et revient tout entier au héros à sa mort.
final class SackTrait extends EnemyTrait {
  const SackTrait({this.images});

  /// Le sac qui vole au lancer et le sac crevé au sol (M72), ensemble ; nulles,
  /// son lancer est un élan ordinaire.
  final ({String thrownPath, String burstPath})? images;

  @override
  TraitKind get kind => TraitKind.sack;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'sack',
        'thrownPath': ?images?.thrownPath,
        'burstPath': ?images?.burstPath,
      };
}

/// Les Contrats (biomes, vague 4, F15 à F22) : quand il annonce une intention
/// qui porte `offers`, le porteur en tend un au héros, dans l'ordre de [list],
/// puis de nouveau depuis le premier. Le héros le signe et doit [debt] à chaque
/// fin de phase ennemie, ou le porteur le signe à sa place une fois joué.
final class ContractsTrait extends EnemyTrait {
  /// Les PV que coûte chaque Contrat signé par le héros, tels qu'écrits ;
  /// `EnemyInstance.contractDebt` les met à l'échelle.
  final int debt;

  /// Son cri quand il signe à la place du héros.
  final String shoutFr;
  final String shoutEn;

  final List<ContractData> list;

  const ContractsTrait({
    required this.debt,
    required this.shoutFr,
    required this.shoutEn,
    required this.list,
  });

  String shoutOf(String locale) => locale == 'fr' ? shoutFr : shoutEn;

  @override
  TraitKind get kind => TraitKind.contracts;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'contracts',
        'debt': debt,
        'shout_fr': shoutFr,
        'shout_en': shoutEn,
        'list': [for (final contract in list) contract.toJson()],
      };
}

/// Le miroir (biomes, vague 5, V6 à V8) : le porteur retient le geste des
/// dernières cartes et signatures jouées à chaque tour du héros, et son
/// `reflect` les lui renvoie au tour suivant.
final class MirrorTrait extends EnemyTrait {
  /// Les gestes qu'il retient, une valeur par phase : la racine d'abord.
  /// `EnemyData.fromJson` en vérifie le compte.
  final List<int> memory;

  /// Ce que vaut chacun quand il le renvoie.
  final GestureTable gestures;

  const MirrorTrait(this.memory, this.gestures);

  /// Les gestes qu'il retient dans la phase [phase].
  int memoryAt(int phase) => memory[phase];

  @override
  TraitKind get kind => TraitKind.mirror;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'mirror',
        'memory': memory,
        'gestures': gestures.toJson(),
      };
}

/// Le vol (biomes, vague 5, V9 à V13) : le coup du porteur qui porte
/// `steal_card` prend au héros la dernière carte qu'il a jouée, et son `betray`
/// la joue contre lui, puis la lui rend.
final class TheftTrait extends EnemyTrait {
  /// Ce que vaut le geste de la carte volée, par mana de son coût.
  final GestureTable gestures;

  const TheftTrait(this.gestures);

  @override
  TraitKind get kind => TraitKind.theft;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'theft',
        'gestures': gestures.toJson(),
      };
}

/// La Séduction (biomes, vague 5, V14 à V17) : tant que le porteur vit, chaque
/// carte et chaque signature du héros qui blesse peut être refusée, ou se
/// retourner contre lui.
final class SeductionTrait extends EnemyTrait {
  /// Les charges que pose chaque phase en s'ouvrant, la racine d'abord ; celles
  /// d'avant restent. `EnemyData.fromJson` en vérifie le compte.
  final List<int> perPhase;

  /// Ce que chaque charge ajoute à la chance d'être séduite, en %.
  final int chance;

  /// La part des cartes séduites que le héros refuse, en % ; il retourne les
  /// autres contre lui.
  final int refusal;

  /// La part de ses dégâts qu'une carte retournée inflige au héros, en %.
  final int selfShare;

  const SeductionTrait(
    this.perPhase, {
    required this.chance,
    required this.refusal,
    required this.selfShare,
  });

  /// La chance d'être séduite dans la phase [phase], en % : toutes les charges
  /// posées jusqu'à elle, deux paliers franchis d'un coup compris ; jamais plus
  /// de 100.
  int chanceAt(int phase) => min(
        100,
        chance * perPhase.take(phase + 1).fold(0, (sum, count) => sum + count),
      );

  @override
  TraitKind get kind => TraitKind.seduction;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'seduction',
        'perPhase': perPhase,
        'chance': chance,
        'refusal': refusal,
        'selfShare': selfShare,
      };
}

/// La traversée (biomes, vague 5, V18 à V20) : chaque action du porteur, sa
/// rame, fait avancer sa barque d'un cran ; au dernier, [landing] en prend la
/// place, puis une autre traversée commence. Le héros qui finit son tour avec
/// [fare] de mana le paie, et la barque n'avance pas.
final class CrossingTrait extends EnemyTrait {
  /// Les tours que dure une traversée, la rive comprise, une valeur par phase :
  /// la racine d'abord. `EnemyData.fromJson` en vérifie le compte.
  final List<int> turns;

  /// Le mana de l'obole.
  final int fare;

  /// L'intention de l'autre rive.
  final EnemyIntent landing;

  const CrossingTrait(this.turns, {required this.fare, required this.landing});

  /// Les lignes de [EnemyEffect.castable] que [landing] admet : un coup vers le
  /// héros, puis ce qui suit un coup.
  static Iterable<CastableEffect> get castable => EnemyEffect.castable.where(
        (line) =>
            line.type == 'damage' ||
            line.role == CastableRole.follow ||
            line.alsoFollows,
      );

  /// Les tours que dure une traversée commencée dans la phase [phase].
  int turnsAt(int phase) => turns[phase];

  @override
  TraitKind get kind => TraitKind.crossing;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'crossing',
        'turns': turns,
        'fare': fare,
        'landing': landing.toJson(),
      };
}

/// La garde (biomes, vague 6, W15) : rien ne blesse le porteur tant qu'un autre
/// ennemi est au combat, et aucun autre ennemi ne l'aide (W15 bis).
final class GuardedTrait extends EnemyTrait {
  const GuardedTrait();

  @override
  TraitKind get kind => TraitKind.guarded;

  @override
  Map<String, dynamic> toJson() => {'type': 'guarded'};
}

/// Le Recommencement (biomes, vague 6, W21) : à côté de chaque intention, le
/// porteur annonce un acte de [acts], l'un après l'autre depuis son réveil.
final class RewindTrait extends EnemyTrait {
  final List<RewindAct> acts;

  const RewindTrait(this.acts);

  @override
  TraitKind get kind => TraitKind.rewind;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'rewind',
        'acts': [for (final act in acts) act.key],
      };
}

/// L'esquive : chaque coup du héros a [chance] % de manquer (spec P-05 vague
/// 4, B4).
final class DodgeTrait extends ChanceTrait {
  /// [chance] % à tout rang.
  const DodgeTrait(super.chance) : super.flat();

  const DodgeTrait.ranked(super.chances) : super.ranked();

  @override
  TraitKind get kind => TraitKind.dodge;

  @override
  DodgeTrait withChance(int chance) => DodgeTrait(chance);

  @override
  Map<String, dynamic> toJson() =>
      {'type': 'dodge', 'chance': chances.toJson()};
}

/// La riposte : le héros qui frappe le porteur subit [effects] avec la chance
/// du rang du porteur (spec P-05 vague 4, B71).
final class RiposteTrait extends ChanceTrait {
  /// Ce qu'elle pose dans la première phase, et dans toutes sans [perPhase].
  final List<EnemyEffect> effects;

  /// Sa dose dans chaque phase du porteur, la racine d'abord (biomes, vague 3,
  /// M59) ; nulle pour une dose qui ne change pas. `EnemyData.fromJson` en
  /// vérifie le compte.
  final List<int>? perPhase;

  /// [chance] % à tout rang.
  const RiposteTrait(super.chance, this.effects, {this.perPhase})
      : super.flat();

  const RiposteTrait.ranked(super.chances, this.effects, {this.perPhase})
      : super.ranked();

  /// Ce qu'elle pose dans la phase [phase], avant toute échelle.
  List<EnemyEffect> effectsAt(int phase) {
    final doses = perPhase;
    return doses == null
        ? effects
        : [for (final effect in effects) effect.withValue(doses[phase])];
  }

  /// Les lignes de [EnemyEffect.castable] qu'une riposte admet : un statut
  /// posé sur le héros, de ceux qui suivent un coup — la marque, seule dans
  /// son intention, n'en est pas (bestiaire, vague 9, A37).
  static Iterable<CastableEffect> get castable => EnemyEffect.castable.where(
        (line) =>
            line.type == 'apply_status' &&
            line.target == EnemyEffectTarget.hero &&
            line.role == CastableRole.follow,
      );

  @override
  TraitKind get kind => TraitKind.riposte;

  @override
  RiposteTrait withChance(int chance) =>
      RiposteTrait(chance, effects, perPhase: perPhase);

  @override
  Map<String, dynamic> toJson() => {
        'type': 'riposte',
        'chance': chances.toJson(),
        'effects': [for (final effect in effects) effect.toJson()],
        'perPhase': ?perPhase,
      };
}
