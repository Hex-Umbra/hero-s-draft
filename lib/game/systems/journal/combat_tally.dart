import 'dart:math' show max;

import '../../../models/enemy_instance.dart';
import '../../../models/entity_stats.dart';
import '../../../models/journal/combat_record.dart';
import 'encounter_record.dart';

/// Les coups d'un acteur pendant un intervalle : [dealt] PV retirés à
/// l'adversaire, [raw] la même chose avant Armure, [taken] PV perdus,
/// [absorbed] Armure consommée par les coups reçus.
class _Hits {
  int dealt = 0;
  int raw = 0;
  int taken = 0;
  int absorbed = 0;
}

/// Le compte d'un combat pour le journal, de la rencontre au bilan : ses
/// références, ses cumuls, et l'intervalle en cours (le tour d'un camp) que
/// chaque `turn_end` clôt. Une classe sans Riverpod : le contrôleur du journal
/// lui passe ce qu'il observe.
class CombatTally {
  CombatTally(
    this.record, {
    required this.playerPower,
    required this.expectedPower,
  });

  /// Les lignes récentes que garde la vue du combat en cours.
  static const recentLength = 5;

  final EncounterRecord record;

  /// La puissance du héros à l'ouverture, et celle qu'on attend à son niveau
  /// et à l'acte (`ActReportRules`, A33).
  final double playerPower;
  final double expectedPower;

  /// Vrai dès que la première écriture du combat a fixé les références.
  bool get started => _started;
  bool _started = false;

  /// Vrai dès que le combat est gagné : il attend la fin de son nœud.
  bool get finished => _finished;
  bool _finished = false;

  int _enemyHpStart = 0;
  int _heroHpStart = 0;
  int _heroMaxHp = 0;

  int _turns = 1;
  int _enemyTurns = 0;
  int _heroDealt = 0;
  int _enemyRaw = 0;
  int _absorbed = 0;
  int _hpLost = 0;
  int _hpPaid = 0;
  int _phaseRaw = 0;
  int _peakRaw = 0;
  int _healed = 0;
  bool _enemyActed = false;

  final Map<String, _Hits> _enemyHits = {};
  final Map<String, EnemyInstance> _departed = {};
  int _heroTaken = 0;
  int _heroAbsorbed = 0;
  final _Hits _other = _Hits();
  int _ownStatusRaw = 0;
  final List<Map<String, Object?>> _cards = [];
  int _manaSpent = 0;
  String? _actingEnemyId;

  final List<String> _recent = [];

  /// Les [recentLength] dernières lignes du combat, la plus récente en
  /// dernier.
  List<String> get recent => List.unmodifiable(_recent);

  /// Fixe les références : PV de tous les tirés (plateau et réserve), PV et
  /// PV max du héros.
  void start({
    required int enemyHpStart,
    required int heroHpStart,
    required int heroMaxHp,
  }) {
    _started = true;
    _enemyHpStart = enemyHpStart;
    _heroHpStart = heroHpStart;
    _heroMaxHp = heroMaxHp;
  }

  /// Compare les ennemis d'une écriture : une baisse de PV est un coup du
  /// héros ; une baisse d'Armure, de l'Armure consommée, sauf dans l'écriture
  /// qui change de phase (la remise à 0 de la phase ennemie). Un ennemi qui
  /// quitte le plateau est gardé tel qu'il était jusqu'au `turn_end`.
  void observeEnemies(
    List<EnemyInstance> before,
    List<EnemyInstance> after, {
    required bool phaseChanged,
  }) {
    final previous = {for (final enemy in before) enemy.id: enemy};
    final present = <String>{};
    for (final enemy in after) {
      present.add(enemy.id);
      final old = previous[enemy.id];
      if (old == null) continue;
      final lost = old.stats.currentPv - enemy.stats.currentPv;
      if (lost > 0) {
        _hitsOf(enemy.id).taken += lost;
        _heroDealt += lost;
      }
      final armor = old.stats.armure - enemy.stats.armure;
      if (!phaseChanged && armor > 0) _hitsOf(enemy.id).absorbed += armor;
    }
    for (final old in before) {
      if (!present.contains(old.id)) _departed[old.id] = old;
    }
  }

  /// Un coup reçu par le héros : à l'ennemi qui agit pendant la phase
  /// ennemie, sinon à `other`. Son Feu, son Poison et la dette de ses Contrats
  /// ([ownStatus]) y vont aussi, et leur brut se note à part : ils n'entrent pas
  /// au pic (biomes, vague 3, M60 ; vague 4, F21).
  void heroHit({
    required int raw,
    required int absorbed,
    required int hpLost,
    required bool enemyPhase,
    bool ownStatus = false,
  }) {
    _enemyRaw += raw;
    if (ownStatus) {
      _ownStatusRaw += raw;
    } else if (enemyPhase) {
      _phaseRaw += raw;
    }
    _absorbed += absorbed;
    _heroAbsorbed += absorbed;
    final acting = _actingEnemyId;
    final target = enemyPhase && !ownStatus && acting != null
        ? _hitsOf(acting)
        : _other;
    target.raw += raw;
    target.dealt += hpLost;
    if (identical(target, _other)) _other.absorbed += absorbed;
    _line('Héros −$hpLost PV (brut $raw)');
  }

  /// Les PV du héros ont bougé de [delta].
  void heroHpChanged(int delta) {
    if (delta < 0) {
      _hpLost -= delta;
      _heroTaken -= delta;
    } else {
      _healed += delta;
    }
  }

  /// Des PV payés pour une carte : ils sont déjà dans [heroHpChanged], ils se
  /// notent à part.
  void payHp(int amount) => _hpPaid += amount;

  void spendMana(int amount) => _manaSpent += amount;

  void cardPlayed(String cardId, {required bool signature}) {
    _cards.add({'id': cardId, 'signature': signature});
    _line(signature ? 'Signature $cardId' : 'Carte $cardId');
  }

  /// L'ennemi [enemyId], nommé [name], résout son intention.
  void enemyActs(String enemyId, String name) {
    _enemyActed = true;
    _actingEnemyId = enemyId;
    _line('$name agit');
  }

  void countEnemyTurn() => _enemyTurns++;

  /// Le combat est gagné au tour [turns].
  void finish({required int turns}) {
    _finished = true;
    _turns = turns;
  }

  /// Clôt l'intervalle : les champs du `turn_end` du camp [side] au tour
  /// [turn], acteurs lus dans l'état d'arrivée ([hero], [enemies]) puis ceux
  /// qui ont quitté le plateau ; les compteurs repartent de zéro.
  Map<String, Object?> closeInterval({
    required String side,
    required int turn,
    required String heroId,
    required EntityStats hero,
    required List<EnemyInstance> enemies,
  }) {
    final onBoard = {for (final enemy in enemies) enemy.id};
    final listed = [
      ...enemies,
      for (final enemy in _departed.values)
        if (!onBoard.contains(enemy.id)) enemy,
    ];
    var dealt = 0;
    var raw = 0;
    for (final hits in _enemyHits.values) {
      dealt += hits.taken;
      raw += hits.taken + hits.absorbed;
    }
    if (side == 'enemies') _closePhase();
    final fields = {
      'side': side,
      'turn': turn,
      'actors': [
        _actor(
          actor: 'hero',
          id: heroId,
          stats: hero,
          dealt: dealt,
          raw: raw,
          taken: _heroTaken,
          absorbed: _heroAbsorbed,
        ),
        for (final enemy in listed)
          _actor(
            actor: enemy.data.id,
            id: enemy.id,
            stats: enemy.stats,
            dealt: _enemyHits[enemy.id]?.dealt ?? 0,
            raw: _enemyHits[enemy.id]?.raw ?? 0,
            taken: _enemyHits[enemy.id]?.taken ?? 0,
            absorbed: _enemyHits[enemy.id]?.absorbed ?? 0,
          ),
      ],
      'other': {
        'raw': _other.raw,
        'dealt': _other.dealt,
        'absorbed': _other.absorbed,
      },
      'ownStatusRaw': _ownStatusRaw,
      'cards': List.of(_cards),
      'manaSpent': _manaSpent,
    };
    _enemyHits.clear();
    _departed.clear();
    _heroTaken = 0;
    _heroAbsorbed = 0;
    _other
      ..raw = 0
      ..dealt = 0
      ..absorbed = 0;
    _ownStatusRaw = 0;
    _cards.clear();
    _manaSpent = 0;
    _actingEnemyId = null;
    _line('Fin du tour $turn (${side == 'hero' ? 'héros' : 'ennemis'})');
    return fields;
  }

  /// Les champs du `combat_end`, PV du héros à la fin [hpEnd].
  Map<String, Object?> endFields({
    required bool victory,
    required int hpEnd,
    required Map<String, Object?>? rewards,
  }) => {
    'outcome': victory ? 'victory' : 'defeat',
    'turns': _turns,
    'heroTurns': _turns,
    'enemyTurns': _enemyTurns,
    'hpStart': _heroHpStart,
    'hpEnd': hpEnd,
    'maxHp': _heroMaxHp,
    'hpLost': _hpLost,
    'hpPaid': _hpPaid,
    'peakRaw': max(_peakRaw, _phaseRaw),
    'healed': _healed,
    'enemyActed': _enemyActed,
    'enemyHpStart': _enemyHpStart,
    'heroDealt': _heroDealt,
    'enemyRaw': _enemyRaw,
    'absorbed': _absorbed,
    'rewards': rewards,
  };

  /// Le bilan du combat, tel que le point d'acte le consomme.
  CombatRecord toRecord({required bool victory}) => CombatRecord(
    nodeType: record.nodeType,
    turns: _turns,
    heroTurns: _turns,
    enemyTurns: _enemyTurns,
    enemyHpStart: _enemyHpStart,
    heroHpStart: _heroHpStart,
    heroMaxHp: _heroMaxHp,
    heroDealt: _heroDealt,
    enemyRaw: _enemyRaw,
    absorbed: _absorbed,
    hpLost: _hpLost,
    hpPaid: _hpPaid,
    peakRaw: max(_peakRaw, _phaseRaw),
    healed: _healed,
    enemyActed: _enemyActed,
    victory: victory,
    playerPower: playerPower,
    expectedPower: expectedPower,
  );

  /// Clôt une phase ennemie : son total brut entre au pic s'il le dépasse.
  void _closePhase() {
    _peakRaw = max(_peakRaw, _phaseRaw);
    _phaseRaw = 0;
  }

  _Hits _hitsOf(String enemyId) => _enemyHits.putIfAbsent(enemyId, _Hits.new);

  void _line(String line) {
    _recent.add(line);
    _recent.removeRange(0, max(0, _recent.length - recentLength));
  }

  static Map<String, Object?> _actor({
    required String actor,
    required String id,
    required EntityStats stats,
    required int dealt,
    required int raw,
    required int taken,
    required int absorbed,
  }) => {
    'actor': actor,
    'id': id,
    'hp': stats.currentPv,
    'maxHp': stats.maxPv,
    'armor': stats.armure,
    'statuses': [
      for (final status in stats.statuses)
        {'id': status.id, 'value': status.value, 'duration': status.duration},
    ],
    'dealt': dealt,
    'raw': raw,
    'taken': taken,
    'absorbed': absorbed,
  };
}
