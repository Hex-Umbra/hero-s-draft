import 'dart:math' show max, min;

import '../enemy_intent.dart';
import '../enemy_trait.dart';
import 'gesture_table.dart';

/// Comment une valeur d'effet d'ennemi suit la difficulté (spec P-05 vague 7,
/// A17) : avec les PV de l'ennemi, en douceur, ou telle qu'écrite.
enum EffectFamily {
  /// La valeur est multipliée par le coefficient de l'ennemi (× m).
  hp,

  /// La valeur est multipliée par son coefficient d'attaque : m fois le
  /// ratio d'attaque du nœud (B226).
  attack,

  /// La valeur est multipliée par m élevé à l'exposant d'amortissement de la
  /// table : √m à 0,5 (B227). Le Poison et le Feu d'un ennemi y sont.
  damped,

  /// La valeur grandit des crans de l'ennemi (+ k), ceux de [SoftSteps].
  soft,

  /// La valeur reste celle du fichier.
  asWritten;

  static EffectFamily? named(Object? name) =>
      values.where((family) => family.name == name).firstOrNull;
}

/// Une ligne de la table des familles : un type d'effet (et son `statusId`
/// pour un `apply_status`) ou un trait chiffré ([EnemyTrait.scaled]), sa cible
/// quand il vise un allié ou tous les autres, et la famille de
/// chacun de ses champs. Type, statut
/// et cible font sa clé (bestiaire, vague 8, A6) : la Puissance qu'un ennemi se
/// donne et celle qu'il donne à un allié sont deux lignes.
class EffectFamilyLine {
  final String type;
  final String? statusId;

  /// La cible d'un effet vers un allié ou vers tous les autres, écrite sous
  /// `target` ; nulle pour tout autre, qui n'en écrit pas.
  final EnemyEffectTarget? target;
  final Map<String, EffectFamily> fields;

  const EffectFamilyLine(
    this.type,
    this.statusId,
    this.fields, {
    this.target,
  });

  /// [target] telle que la clé d'une ligne la porte : nulle vers le héros ou
  /// vers soi.
  static EnemyEffectTarget? keyed(EnemyEffectTarget? target) =>
      target != null && target.isOthers ? target : null;

  /// Le type de la ligne des gestes (biomes, vague 5, V5), la même pour tout
  /// trait qui porte une `GestureTable` : une famille par geste, sous son nom.
  static const String gestures = 'gestures';

  String get label => EncounterRulesData._key(type, statusId, target);
}

/// La table des familles de `encounters.json` (A17), la seule : l'instance
/// d'un ennemi composé la porte par référence, et `effectiveEffect` y lit la
/// famille de chaque champ.
class EffectFamilyTable {
  final List<EffectFamilyLine> lines;

  /// L'exposant de la famille amortie (B227) : la valeur y suit m élevé à
  /// cette puissance. Sans effet sur une table sans ligne amortie ; à 1, la
  /// famille amortie vaut la famille PV.
  final double dampingExponent;

  const EffectFamilyTable(this.lines, {this.dampingExponent = 1});

  /// La famille du champ [field] de l'effet [type] (et de [statusId] pour un
  /// `apply_status`) vers [target] ; nulle si la table n'en porte aucune.
  EffectFamily? familyOf(
    String type,
    String? statusId,
    String field, {
    EnemyEffectTarget? target,
  }) {
    final keyed = EffectFamilyLine.keyed(target);
    for (final line in lines) {
      if (line.type == type &&
          line.statusId == statusId &&
          line.target == keyed) {
        return line.fields[field];
      }
    }
    return null;
  }
}

/// Ce qu'un nœud fait à ses ennemis : les multiplicateurs du m (C3), les
/// ratios d'attaque (B226). Le nœud de boss n'y est pas : un boss suit sa
/// propre courbe, [BossCurve].
class NodeMultipliers {
  final double normal;
  final double elite;

  const NodeMultipliers(this.normal, this.elite);
}

/// Le multiplicateur de la récompense de chaque type de nœud (C12).
class RewardMultipliers {
  final double normal;
  final double elite;
  final double boss;

  const RewardMultipliers(this.normal, this.elite, this.boss);
}

/// La courbe d'un boss (bestiaire, vague 10, B307) : sa force (M29) est la
/// somme du niveau et de l'acte, chacun fois son poids, sur [divisor], jamais
/// arrondie : un boss n'a pas de tier. Ses PV et son Armure la suivent élevée à
/// [hpExponent], ses coups à [attackExponent] ; un ennemi ordinaire a 1 aux
/// deux.
class BossCurve {
  final double levelWeight;
  final double actWeight;
  final double divisor;
  final double hpExponent;
  final double attackExponent;

  const BossCurve({
    required this.levelWeight,
    required this.actWeight,
    required this.divisor,
    required this.hpExponent,
    required this.attackExponent,
  });
}

/// La table de récompense (C11 à C13) : la récompense R d'un acte, le
/// multiplicateur de nœud de la récompense (C12) et les taux d'XP et d'or.
class RewardRules {
  /// R des premiers actes, un par acte.
  final List<double> firstActs;

  /// R à partir de l'acte suivant la liste : base + perAct × (acte − 1).
  final double base;
  final double perAct;

  /// Le multiplicateur de nœud de la récompense, distinct de celui du m (C12).
  final RewardMultipliers nodeMultipliers;

  final double xpRate;
  final double goldRate;

  const RewardRules({
    required this.firstActs,
    required this.base,
    required this.perAct,
    required this.nodeMultipliers,
    required this.xpRate,
    required this.goldRate,
  });

  /// R à l'acte [act]. Un acte sous 1 se lit comme l'acte 1.
  double at(int act) {
    final index = act < 1 ? 1 : act;
    return index <= firstActs.length
        ? firstActs[index - 1]
        : base + perAct * (index - 1);
  }
}

/// La boucle des biomes (biomes, vague 1, L4) : le bloc `loop`.
class BiomeLoop {
  /// Les biomes d'une boucle, un par acte, dans l'ordre de la première (M1) :
  /// au moins deux, distincts, chacun avec son lieu.
  final List<String> order;

  const BiomeLoop({required this.order});
}

/// Le niveau d'un acte (biomes, vague 1, L16) : le bloc `levels`.
class LevelRules {
  /// Le niveau de chaque place de la première boucle, un par biome de
  /// [BiomeLoop.order] ; il ne baisse pas d'une place à la suivante.
  final List<int> places;

  /// Ce que chaque boucle accomplie ajoute au niveau.
  final int perLoop;

  const LevelRules({required this.places, required this.perLoop});
}

/// La part des ennemis tirée dans tous les biomes plutôt que dans celui de
/// l'acte (M18) : le bloc `everywhere`. [start] en première boucle, puis
/// [perLoop] de plus par boucle accomplie ; chacune va de 0 à 1.
class EverywhereShare {
  final double start;
  final double perLoop;

  const EverywhereShare({required this.start, required this.perLoop});
}

/// La force M d'un ennemi (M22, M26) : la somme du niveau, du tier tiré et de
/// l'acte, chacun fois son poids, sur [divisor] ; jamais arrondie.
class StrengthRules {
  final double levelWeight;
  final double tierWeight;
  final double actWeight;
  final double divisor;

  const StrengthRules({
    required this.levelWeight,
    required this.tierWeight,
    required this.actWeight,
    required this.divisor,
  });
}

/// La hausse d'un ennemi promu (M26) : le facteur de ses PV et de son Armure,
/// et celui de ses coups, par tier gravi. Au moins 1 : une promotion
/// n'affaiblit pas.
class PromotionRules {
  final double hp;
  final double attack;

  const PromotionRules({required this.hp, required this.attack});
}

/// Les crans des familles douces (K2) : chaque acte de [acts] atteint en ouvre
/// un, qui ajoute [step] à leurs valeurs ; un ennemi en a un de moins par tier
/// naturel au-dessus du premier (K3).
class SoftSteps {
  final List<int> acts;
  final int step;

  const SoftSteps({required this.acts, required this.step});
}

/// Le nombre de places d'un combat (C5).
class PlaceRules {
  /// Un acte de plus par place au maximum, et par place au minimum (C5) :
  /// max(a) = 1 + ⌊(a − 1) / maxEvery⌋, min(a) = 1 + ⌊(a − 1) / minEvery⌋ sous
  /// le maximum.
  final int maxEvery;
  final int minEvery;

  const PlaceRules({
    required this.maxEvery,
    required this.minEvery,
  });
}

/// Le déroulé de la sélection du champion et de sa croissance (spec P-05
/// vague 7, B16, B17), en secondes : le bloc `champion.reveal`, lu par l'écran
/// seul — aucune durée n'y change un combat.
class ChampionRevealRules {
  /// Le temps avant le premier saut de la marque.
  final double startDelay;

  /// La durée de chaque saut de la roulette, dans l'ordre ; le dernier tombe
  /// sur le champion.
  final List<double> hops;

  /// Le temps entre l'arrêt de la marque et le début de l'échange.
  final double stopHold;

  /// La durée de l'échange de place avec l'ennemi du milieu.
  final double swapDuration;

  /// La durée de la croissance du champion.
  final double growDuration;

  /// La taille finale du champion, au moins 1.
  final double growScale;

  /// Le temps entre la fin de la croissance et la main rendue au joueur.
  final double handDelay;

  const ChampionRevealRules({
    required this.startDelay,
    required this.hops,
    required this.stopHold,
    required this.swapDuration,
    required this.growDuration,
    required this.growScale,
    required this.handDelay,
  });
}

/// Ce que vaut un score (biomes, vague 6, W28, A18) : les points du boss de la
/// finale, d'une boucle osée, et de chaque boss, élite et ennemi vaincus.
class FinaleScore {
  final int finalBoss;
  final int loop;
  final int boss;
  final int elite;
  final int enemy;

  const FinaleScore({
    required this.finalBoss,
    required this.loop,
    required this.boss,
    required this.elite,
    required this.enemy,
  });
}

/// La finale (biomes, vague 6, W1) : un lieu hors de la boucle, qui s'ouvre une
/// fois celle-ci accomplie.
class FinaleRules {
  /// Le lieu où elle se joue, absent de l'ordre de la boucle.
  final String location;

  /// Ce que son niveau ajoute à celui de la dernière place de la boucle
  /// accomplie (A12).
  final int levelBonus;

  /// Les nœuds de boss au sommet de sa carte (M136).
  final int summitNodes;

  /// Le tier où s'arrête la hausse de promotion de ses ennemis (M145).
  final int promotionCap;

  final FinaleScore score;

  const FinaleRules({
    required this.location,
    required this.levelBonus,
    required this.summitNodes,
    required this.promotionCap,
    required this.score,
  });
}

/// Les règles des rencontres (spec P-05 vague 7, A1 ; lot 2, C3 à C5, C11 à
/// C19) : la boucle des biomes, le niveau, le tirage des tiers, la force et les
/// crans des familles douces (biomes, vague 1, L15), le nœud, les places, la
/// table de récompense, les familles de valeurs — lues dans
/// `assets/data/encounters.json`.
///
/// Un document de configuration, pas une entité : ni id, ni dossier, comme
/// `xp_curve.json`. Les valeurs de [families] sont rangées par type d'effet ;
/// la table est la seule source des familles, le catalogue des mécanismes la
/// cite par lien.
class EncounterRulesData {
  /// La boucle des biomes (biomes, vague 1, L4).
  final BiomeLoop loop;

  /// Le niveau de chaque acte (L16).
  final LevelRules levels;

  /// La table des tiers (M11), une ligne par boucle : la part de chaque tier,
  /// rangée par son décalage au niveau de l'acte. Les parts d'une ligne font 1.
  final List<Map<int, double>> tierTable;

  /// Ce que l'élite ajoute au tier tiré (M14).
  final int eliteTierOffset;

  /// La part tirée dans tous les biomes (M18).
  final EverywhereShare everywhere;

  /// La force d'un ennemi ordinaire ou d'élite (M22) ; celle d'un boss est
  /// [boss].
  final StrengthRules strength;

  /// La hausse d'un ennemi promu (M26).
  final PromotionRules promotion;

  /// Les crans des familles douces (K2).
  final SoftSteps softSteps;

  /// Le multiplicateur de nœud du m (C3) ; celui de la récompense est
  /// [RewardRules.nodeMultipliers] (C12).
  final NodeMultipliers nodeMultipliers;

  /// Le ratio d'attaque de chaque nœud (B226) : la part de m que prennent les
  /// dégâts et la Puissance de frappe d'un ennemi — PV, Armure et statuts ne
  /// le prennent pas.
  final NodeMultipliers attackRatios;

  /// La part du bonus de PV qu'un ennemi prend de son m (B228) :
  /// ses PV sont ceux du fichier fois 1 + ratio × (m − 1). À 1, ses PV
  /// suivent m entier.
  final double hpBonusRatio;

  final PlaceRules places;

  /// Le poids du champion d'une élite : son m est celui du nœud fois ce
  /// poids (A12, C3).
  final double championWeight;

  /// Le déroulé de sa sélection à l'écran (B16).
  final ChampionRevealRules championReveal;

  /// La courbe d'un boss (B307, M29) : sa propre force, sans multiplicateur de
  /// nœud, élevée à ces exposants.
  final BossCurve boss;

  /// La table de récompense (C11 à C13).
  final RewardRules reward;

  final EffectFamilyTable families;

  /// La finale ; nulle sans le bloc `finale` : la boucle suivante s'ouvre alors
  /// d'elle-même.
  final FinaleRules? finale;

  const EncounterRulesData({
    required this.loop,
    required this.levels,
    required this.tierTable,
    required this.eliteTierOffset,
    required this.everywhere,
    required this.strength,
    required this.promotion,
    required this.softSteps,
    required this.nodeMultipliers,
    required this.attackRatios,
    required this.hpBonusRatio,
    required this.places,
    required this.championWeight,
    required this.championReveal,
    required this.boss,
    required this.reward,
    required this.families,
    this.finale,
  });

  /// La récompense R de l'acte [act] (C11).
  double rewardAt(int act) => reward.at(act);

  /// Le plus grand nombre de places d'un combat de l'acte [act] (C5).
  int maxPlacesAt(int act) => 1 + (max(act, 1) - 1) ~/ places.maxEvery;

  /// Le plus petit nombre de places d'un combat de l'acte [act] (C5).
  int minPlacesAt(int act) => min(
        maxPlacesAt(act),
        1 + (max(act, 1) - 1) ~/ places.minEvery,
      );

  static const _rootKeys = [
    'loop',
    'levels',
    'tierTable',
    'elite',
    'everywhere',
    'strength',
    'promotion',
    'softSteps',
    'nodeMultipliers',
    'attackRatios',
    'damping',
    'hpBonus',
    'places',
    'champion',
    'boss',
    'reward',
    'families',
    'finale',
  ];
  static const _loopKeys = ['order'];
  static const _levelsKeys = ['places', 'perLoop'];
  static const _eliteKeys = ['tierOffset'];
  static const _everywhereKeys = ['start', 'perLoop'];
  static const _strengthKeys = ['level', 'tier', 'act', 'divisor'];
  static const _promotionKeys = ['hp', 'attack'];
  static const _softStepsKeys = ['acts', 'step'];
  static const _rewardKeys = [
    'firstActs',
    'base',
    'perAct',
    'nodeMultipliers',
    'xpRate',
    'goldRate',
  ];
  static const _nodeKeys = ['normal', 'elite'];
  static const _rewardNodeKeys = ['normal', 'elite', 'boss'];
  static const _dampingKeys = ['exponent'];
  static const _hpBonusKeys = ['ratio'];
  static const _placesKeys = ['maxEvery', 'minEvery'];
  static const _championKeys = ['weight', 'reveal'];
  static const _revealKeys = [
    'startDelay',
    'hops',
    'stopHold',
    'swapDuration',
    'growDuration',
    'growScale',
    'handDelay',
  ];
  static const _bossKeys = [
    'level',
    'act',
    'divisor',
    'hpExponent',
    'attackExponent',
  ];
  static const _finaleKeys = [
    'location',
    'levelBonus',
    'summitNodes',
    'promotionCap',
    'score',
  ];
  static const _scoreKeys = ['finalBoss', 'loop', 'boss', 'elite', 'enemy'];
  static const _familyFieldKeys = [
    'value',
    'duration',
    'hits',
    'pierce',
    'perBuried',
    'perFault',
  ];
  static final _gestureNames = [
    for (final gesture in CardGesture.values) gesture.name,
  ];

  /// L'écart à 1 admis sur la somme des parts d'une ligne de la table des
  /// tiers : l'erreur de flottant, pas une part oubliée.
  static const _shareTolerance = 1e-9;

  /// Lit les règles. Refuse, en nommant la clé : une clé inconnue ou absente,
  /// un nombre négatif ou nul là où il en faut un positif, un entier attendu
  /// qui n'en est pas un, un ordre de moins de deux biomes, un biome en double,
  /// des niveaux qui baissent ou qui ne sont pas un par biome, une table des
  /// tiers vide ou une ligne dont les parts ne font pas 1, une part tirée
  /// partout hors de 0 à 1, une promotion sous 1, des actes de crans non
  /// croissants, une table de récompense vide, non croissante ou au-dessus de
  /// sa droite, une ligne de [EnemyEffect.castable] ou un trait chiffré sans
  /// famille, une famille pour un effet ou un trait que la table ne connaît
  /// pas, une finale dont le lieu est dans l'ordre. La finale seule est
  /// facultative.
  factory EncounterRulesData.fromJson(Map<String, dynamic> json) {
    _checkKeys(json, _rootKeys, 'encounters');
    final loop = _loop(_section(json, 'loop', _loopKeys));
    final levels = _levels(_section(json, 'levels', _levelsKeys), loop);
    final elite = _section(json, 'elite', _eliteKeys);
    final everywhere = _section(json, 'everywhere', _everywhereKeys);
    final strength = _section(json, 'strength', _strengthKeys);
    final promotion = _section(json, 'promotion', _promotionKeys);
    final nodes = _section(json, 'nodeMultipliers', _nodeKeys);
    final attack = _section(json, 'attackRatios', _nodeKeys);
    final damping = _section(json, 'damping', _dampingKeys);
    final hpBonus = _section(json, 'hpBonus', _hpBonusKeys);
    final places = _section(json, 'places', _placesKeys);
    final champion = _section(json, 'champion', _championKeys);
    final reveal = _section(champion, 'reveal', _revealKeys, 'champion.');
    final bossSection = _section(json, 'boss', _bossKeys);
    final reward = _section(json, 'reward', _rewardKeys);
    final rewardNodes =
        _section(reward, 'nodeMultipliers', _rewardNodeKeys, 'reward.');

    final rewardActs = _actsTable(reward, 'reward');
    final rewardBase = _positive(reward['base'], 'base');
    final rewardPerAct = _positive(reward['perAct'], 'perAct');
    _checkLine(rewardActs, rewardBase, rewardPerAct);

    return EncounterRulesData(
      loop: loop,
      levels: levels,
      tierTable: _tierTable(json),
      eliteTierOffset: _offset(elite['tierOffset'], 'elite.tierOffset'),
      everywhere: EverywhereShare(
        start: _share(everywhere['start'], 'everywhere.start'),
        perLoop: _share(everywhere['perLoop'], 'everywhere.perLoop'),
      ),
      strength: StrengthRules(
        levelWeight: _positive(strength['level'], 'strength.level'),
        tierWeight: _positive(strength['tier'], 'strength.tier'),
        actWeight: _positive(strength['act'], 'strength.act'),
        divisor: _positive(strength['divisor'], 'strength.divisor'),
      ),
      promotion: PromotionRules(
        hp: _promotionFactor(promotion['hp'], 'promotion.hp'),
        attack: _promotionFactor(promotion['attack'], 'promotion.attack'),
      ),
      softSteps: _softSteps(_section(json, 'softSteps', _softStepsKeys)),
      nodeMultipliers: NodeMultipliers(
        _positive(nodes['normal'], 'normal'),
        _positive(nodes['elite'], 'elite'),
      ),
      attackRatios: NodeMultipliers(
        _positive(attack['normal'], 'attackRatios.normal'),
        _positive(attack['elite'], 'attackRatios.elite'),
      ),
      hpBonusRatio: _positive(hpBonus['ratio'], 'hpBonus.ratio'),
      places: PlaceRules(
        maxEvery: _positiveInt(places['maxEvery'], 'maxEvery'),
        minEvery: _positiveInt(places['minEvery'], 'minEvery'),
      ),
      championWeight: _positive(champion['weight'], 'weight'),
      championReveal: _reveal(reveal),
      boss: BossCurve(
        levelWeight: _positive(bossSection['level'], 'boss.level'),
        actWeight: _positive(bossSection['act'], 'boss.act'),
        divisor: _positive(bossSection['divisor'], 'boss.divisor'),
        hpExponent: _positive(bossSection['hpExponent'], 'boss.hpExponent'),
        attackExponent:
            _positive(bossSection['attackExponent'], 'boss.attackExponent'),
      ),
      reward: RewardRules(
        firstActs: List.unmodifiable(rewardActs),
        base: rewardBase,
        perAct: rewardPerAct,
        nodeMultipliers: RewardMultipliers(
          _positive(rewardNodes['normal'], 'reward.normal'),
          _positive(rewardNodes['elite'], 'reward.elite'),
          _positive(rewardNodes['boss'], 'reward.boss'),
        ),
        xpRate: _positive(reward['xpRate'], 'xpRate'),
        goldRate: _positive(reward['goldRate'], 'goldRate'),
      ),
      families: EffectFamilyTable(
        List.unmodifiable(_families(json['families'])),
        dampingExponent: _positive(damping['exponent'], 'damping.exponent'),
      ),
      finale: json.containsKey('finale')
          ? _finale(_section(json, 'finale', _finaleKeys), loop)
          : null,
    );
  }

  /// La finale, dont le lieu reste hors de [loop]. Ce qui la confronte aux
  /// dossiers et aux ennemis est au registre, `finaleFaults`.
  static FinaleRules _finale(Map<String, dynamic> section, BiomeLoop loop) {
    final location = section['location'];
    if (location is! String || location.isEmpty) {
      throw FormatException(
        'encounters : "finale.location" porte "$location" ; un id est exige',
      );
    }
    if (loop.order.contains(location)) {
      throw FormatException(
        'encounters : "finale.location" porte `$location`, un biome de '
        '"loop.order" ; la finale se joue hors de la boucle',
      );
    }
    final score = _section(section, 'score', _scoreKeys, 'finale.');
    int points(String key) => _positiveInt(score[key], 'finale.score.$key');
    return FinaleRules(
      location: location,
      levelBonus: _offset(section['levelBonus'], 'finale.levelBonus'),
      summitNodes: _positiveInt(section['summitNodes'], 'finale.summitNodes'),
      promotionCap:
          _positiveInt(section['promotionCap'], 'finale.promotionCap'),
      score: FinaleScore(
        finalBoss: points('finalBoss'),
        loop: points('loop'),
        boss: points('boss'),
        elite: points('elite'),
        enemy: points('enemy'),
      ),
    );
  }

  /// La boucle des biomes. Ce qui la confronte aux dossiers des lieux est au
  /// registre, `biomeLoopFaults`.
  static BiomeLoop _loop(Map<String, dynamic> section) {
    final order = _ids(section, 'order', 'loop.order');
    if (order.length < 2) {
      throw FormatException(
        'encounters : "loop.order" doit porter au moins deux biomes, trouve '
        '${order.length}',
      );
    }
    return BiomeLoop(order: order);
  }

  /// Le niveau de chaque place : un par biome de l'ordre de [loop], et jamais
  /// plus bas que celui de la place d'avant.
  static LevelRules _levels(Map<String, dynamic> section, BiomeLoop loop) {
    final places = [
      for (final level in _list(section, 'places', 'levels.places'))
        _positiveInt(level, 'levels.places'),
    ];
    if (places.length != loop.order.length) {
      throw FormatException(
        'encounters : "levels.places" doit porter un niveau par biome de '
        '"loop.order", soit ${loop.order.length}, trouve ${places.length}',
      );
    }
    for (var i = 1; i < places.length; i++) {
      if (places[i] < places[i - 1]) {
        throw FormatException(
          'encounters : "levels.places" ne doit pas baisser, trouve '
          '${places[i]} apres ${places[i - 1]} en position ${i + 1}',
        );
      }
    }
    return LevelRules(
      places: List.unmodifiable(places),
      perLoop: _offset(section['perLoop'], 'levels.perLoop'),
    );
  }

  /// La table des tiers : au moins une ligne, la première nommée
  /// `tierTable[1]`.
  static List<Map<int, double>> _tierTable(Map<String, dynamic> json) {
    final lines = _list(json, 'tierTable', 'tierTable');
    if (lines.isEmpty) {
      throw const FormatException(
        'encounters : "tierTable" doit porter au moins une ligne',
      );
    }
    return List.unmodifiable([
      for (final (i, line) in lines.indexed)
        _tierLine(line, 'tierTable[${i + 1}]'),
    ]);
  }

  /// Une ligne de la table des tiers : des décalages entiers, écrits sous leur
  /// seule forme (`"1"`, jamais `"+1"`, qui en ferait un doublon), et des parts
  /// positives de somme 1.
  static Map<int, double> _tierLine(Object? line, String name) {
    if (line is! Map<String, dynamic>) {
      throw FormatException('encounters : "$name" doit etre un objet');
    }
    final shares = <int, double>{};
    var total = 0.0;
    for (final MapEntry(:key, :value) in line.entries) {
      final offset = int.tryParse(key);
      if (offset == null || '$offset' != key) {
        throw FormatException(
          'encounters : "$name" porte la cle "$key" ; un decalage de tier '
          'entier est exige',
        );
      }
      final share = _positive(value, '$name.$key');
      shares[offset] = share;
      total += share;
    }
    if ((total - 1).abs() > _shareTolerance) {
      throw FormatException(
        'encounters : les parts de "$name" doivent faire 1, trouve $total',
      );
    }
    return Map.unmodifiable(shares);
  }

  /// Les crans des familles douces : leurs actes croissent strictement, à
  /// partir de l'acte 2.
  static SoftSteps _softSteps(Map<String, dynamic> section) {
    final acts = [
      for (final act in _list(section, 'acts', 'softSteps.acts'))
        _positiveInt(act, 'softSteps.acts'),
    ];
    for (var i = 0; i < acts.length; i++) {
      if (acts[i] < 2 || (i > 0 && acts[i] <= acts[i - 1])) {
        throw FormatException(
          'encounters : "softSteps.acts" doit croitre strictement a partir '
          'de l acte 2, trouve ${acts[i]} en position ${i + 1}',
        );
      }
    }
    return SoftSteps(
      acts: List.unmodifiable(acts),
      step: _positiveInt(section['step'], 'softSteps.step'),
    );
  }

  /// Une liste d'ids distincts.
  static List<String> _ids(
    Map<String, dynamic> section,
    String key,
    String name,
  ) {
    final ids = <String>[];
    for (final value in _list(section, key, name)) {
      if (value is! String || value.isEmpty) {
        throw FormatException(
          'encounters : "$name" porte "$value" ; un id est exige',
        );
      }
      if (ids.contains(value)) {
        throw FormatException('encounters : "$name" porte `$value` deux fois');
      }
      ids.add(value);
    }
    return List.unmodifiable(ids);
  }

  /// Les premiers actes de la table de récompense ([where]) : au moins un,
  /// strictement croissants.
  static List<double> _actsTable(Map<String, dynamic> section, String where) {
    final firstActs = _list(section, 'firstActs', '$where.firstActs');
    if (firstActs.isEmpty) {
      throw const FormatException(
        'encounters : "firstActs" doit porter au moins une valeur',
      );
    }
    final values = [
      for (final value in firstActs) _positive(value, 'firstActs'),
    ];
    for (var i = 1; i < values.length; i++) {
      if (values[i] <= values[i - 1]) {
        throw FormatException(
          'encounters : "firstActs" doit croitre strictement, trouve '
          '${values[i]} apres ${values[i - 1]} en position ${i + 1}',
        );
      }
    }
    return values;
  }

  /// La dernière valeur de [firstActs] reste sous celle de la droite à l'acte
  /// suivant.
  static void _checkLine(List<double> firstActs, double base, double perAct) {
    final lineStart = base + perAct * firstActs.length;
    if (firstActs.last >= lineStart) {
      throw FormatException(
        'encounters : la derniere valeur de "firstActs" (${firstActs.last}) '
        'doit rester sous celle de la droite a l acte suivant ($lineStart)',
      );
    }
  }

  /// Le déroulé du champion : des durées d'au moins 0, au moins un saut, une
  /// taille d'au moins 1.
  static ChampionRevealRules _reveal(Map<String, dynamic> reveal) {
    final hops = _list(reveal, 'hops', 'champion.reveal.hops');
    if (hops.isEmpty) {
      throw const FormatException(
        'encounters : "hops" doit porter au moins un saut',
      );
    }
    final scale = _number(reveal['growScale'], 'growScale');
    if (scale < 1) {
      throw FormatException(
        'encounters : "growScale" porte "$scale" ; une taille d au moins 1 '
        'est exigee',
      );
    }
    return ChampionRevealRules(
      startDelay: _duration(reveal['startDelay'], 'startDelay'),
      hops: List.unmodifiable([for (final hop in hops) _duration(hop, 'hops')]),
      stopHold: _duration(reveal['stopHold'], 'stopHold'),
      swapDuration: _duration(reveal['swapDuration'], 'swapDuration'),
      growDuration: _duration(reveal['growDuration'], 'growDuration'),
      growScale: scale,
      handDelay: _duration(reveal['handDelay'], 'handDelay'),
    );
  }

  /// La table des familles, confrontée à [EnemyEffect.castable] et aux traits
  /// chiffrés, [EnemyTrait.scaled] : une ligne de la table des effets ou un trait
  /// chiffré sans famille, ou une famille sans l'un ni l'autre, est une faute. La
  /// cible compte dans la clé : une ligne écrit `"target": "ally"` pour un effet
  /// vers un allié (vague 8, A6), `"target": "allies"` vers tous les autres
  /// (biomes, vague 4, F6), et rien sinon. La ligne des gestes (vague 5, V5) est
  /// exigée elle aussi, une famille à chacun.
  static List<EffectFamilyLine> _families(Object? raw) {
    if (raw is! List) {
      throw const FormatException('encounters : "families" doit etre une liste');
    }
    final lines = <EffectFamilyLine>[];
    final lineFor = <String, CastableEffect>{
      for (final line in EnemyEffect.castable)
        for (final status in line.statusIds ?? <String?>{null})
          _key(line.type, status, EffectFamilyLine.keyed(line.target)): line,
    };

    final scaledTraits = {for (final kind in EnemyTrait.scaled) kind.name};

    for (final entry in raw) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException(
          'encounters : chaque ligne de "families" doit etre un objet',
        );
      }
      final type = entry['type'];
      final isOfGestures = type == EffectFamilyLine.gestures;
      _checkKeys(
        entry,
        isOfGestures
            ? ['type', ..._gestureNames]
            : ['type', 'statusId', 'target', ..._familyFieldKeys],
        'encounters.families',
      );
      final statusId = entry['statusId'];
      final rawTarget = entry['target'];
      final target = EnemyEffectTarget.values
          .where((t) => t.isOthers && t.name == rawTarget)
          .firstOrNull;
      if (rawTarget != null && target == null) {
        throw FormatException(
          'encounters.families : "target" porte "$rawTarget" ; seules `ally` et '
          '`allies` s ecrivent, une ligne sans cible vaut pour les autres',
        );
      }
      final key = _key('$type', statusId as String?, target);
      final castable = lineFor[key];
      if (castable == null && !scaledTraits.contains(key) && !isOfGestures) {
        throw FormatException(
          'encounters : "families" nomme `$key`, un effet que '
          '`EnemyEffect.castable` ne connait pas, ni un trait chiffre',
        );
      }
      if (lines.any((line) => line.label == key)) {
        throw FormatException('encounters : "families" porte `$key` deux fois');
      }

      final fields = <String, EffectFamily>{};
      for (final field in isOfGestures ? _gestureNames : _familyFieldKeys) {
        if (!entry.containsKey(field)) continue;
        final family = EffectFamily.named(entry[field]);
        if (family == null) {
          throw FormatException(
            'encounters : `$key`, "$field" porte "${entry[field]}" ; admises : '
            '${EffectFamily.values.map((f) => f.name).join(', ')}',
          );
        }
        fields[field] = family;
      }
      for (final field in isOfGestures ? _gestureNames : const ['value']) {
        if (fields.containsKey(field)) continue;
        throw FormatException('encounters : `$key` n a pas de "$field"');
      }
      final needsDuration = castable?.needsDuration == true;
      if (fields.containsKey('duration') != needsDuration) {
        throw FormatException(
          'encounters : `$key` ${needsDuration ? 'exige' : 'refuse'} '
          'une "duration"',
        );
      }
      for (final field in const ['hits', 'pierce', 'perBuried', 'perFault']) {
        if (fields.containsKey(field) && type != 'damage') {
          throw FormatException(
            'encounters : `$key` ne porte pas "$field", propre a `damage`',
          );
        }
      }
      lines.add(EffectFamilyLine(type as String, statusId, fields, target: target));
    }

    for (final key in lineFor.keys) {
      if (!lines.any((line) => line.label == key)) {
        throw FormatException(
          'encounters : "families" n a pas de ligne pour `$key`, qui figure '
          'dans `EnemyEffect.castable`',
        );
      }
    }
    for (final key in scaledTraits) {
      if (!lines.any((line) => line.label == key)) {
        throw FormatException(
          'encounters : "families" n a pas de ligne pour `$key`, un trait '
          'chiffre',
        );
      }
    }
    if (!lines.any((line) => line.type == EffectFamilyLine.gestures)) {
      throw const FormatException(
        'encounters : "families" n a pas de ligne pour '
        '`${EffectFamilyLine.gestures}`, ce que valent les gestes',
      );
    }
    return lines;
  }

  static String _key(
    String type,
    String? statusId,
    EnemyEffectTarget? target,
  ) =>
      '${statusId == null ? type : '$type/$statusId'}'
      '${target == null ? '' : ' → ${target.name}'}';

  static void _checkKeys(
    Map<String, dynamic> json,
    List<String> admitted,
    String where,
  ) {
    for (final key in json.keys) {
      if (!admitted.contains(key)) {
        throw FormatException(
          '$where : cle "$key" refusee ; admises : ${admitted.join(', ')}',
        );
      }
    }
  }

  static Map<String, dynamic> _section(
    Map<String, dynamic> json,
    String key,
    List<String> admitted, [
    String prefix = '',
  ]) {
    final section = json[key];
    if (section is! Map<String, dynamic>) {
      throw FormatException('encounters : "$prefix$key" doit etre un objet');
    }
    _checkKeys(section, admitted, 'encounters.$prefix$key');
    return section;
  }

  static List<Object?> _list(
    Map<String, dynamic> json,
    String key,
    String name,
  ) {
    final list = json[key];
    if (list is! List) {
      throw FormatException('encounters : "$name" doit etre une liste');
    }
    return list;
  }

  static double _number(Object? value, String name) {
    if (value is! num) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; un nombre est exige',
      );
    }
    return value.toDouble();
  }

  static double _duration(Object? value, String name) {
    if (value is! num || value < 0) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; une duree d au moins 0 est '
        'exigee',
      );
    }
    return value.toDouble();
  }

  static double _positive(Object? value, String name) {
    if (value is! num || value <= 0) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; un nombre strictement positif '
        'est exige',
      );
    }
    return value.toDouble();
  }

  static double _share(Object? value, String name) {
    if (value is! num || value < 0 || value > 1) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; une part de 0 a 1 est exigee',
      );
    }
    return value.toDouble();
  }

  static double _promotionFactor(Object? value, String name) {
    if (value is! num || value < 1) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; une promotion n affaiblit pas, '
        'un facteur d au moins 1 est exige',
      );
    }
    return value.toDouble();
  }

  static int _offset(Object? value, String name) {
    if (value is! int || value < 0) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; un entier d au moins 0 est '
        'exige',
      );
    }
    return value;
  }

  static int _positiveInt(Object? value, String name) {
    if (value is! int || value < 1) {
      throw FormatException(
        'encounters : "$name" porte "$value" ; un entier d au moins 1 est exige',
      );
    }
    return value;
  }
}
