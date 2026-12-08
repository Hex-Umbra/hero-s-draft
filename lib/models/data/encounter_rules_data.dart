import 'dart:math' show max, min, pow;

import '../enemy_intent.dart';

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

  /// La valeur grandit d'un cran par tier ouvert (+ k).
  soft,

  /// La valeur reste celle du fichier.
  asWritten;

  static EffectFamily? named(Object? name) =>
      values.where((family) => family.name == name).firstOrNull;
}

/// Une ligne de la table des familles : un type d'effet (et son `statusId`
/// pour un `apply_status`), et la famille de chacun de ses champs.
class EffectFamilyLine {
  final String type;
  final String? statusId;
  final Map<String, EffectFamily> fields;

  const EffectFamilyLine(this.type, this.statusId, this.fields);

  String get label => statusId == null ? type : '$type/$statusId';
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
  /// `apply_status`) ; nulle si la table n'en porte aucune.
  EffectFamily? familyOf(String type, String? statusId, String field) {
    for (final line in lines) {
      if (line.type == type && line.statusId == statusId) {
        return line.fields[field];
      }
    }
    return null;
  }
}

/// Une valeur par type de nœud : les multiplicateurs du budget (A3), les
/// ratios d'attaque (B226).
class NodeMultipliers {
  final double normal;
  final double elite;
  final double boss;

  const NodeMultipliers(this.normal, this.elite, this.boss);
}

/// La courbe du m de l'acte (C1, C2) : m(1) = [start], puis m(a) = m(a - 1)
/// + [slope] × [slopeFactor] élevé au nombre d'actes d'ouverture atteints.
class CoefficientCurve {
  final double start;
  final double slope;

  /// Le facteur de la pente à chaque acte d'ouverture d'un tier ; au moins 1,
  /// la courbe ne recule jamais.
  final double slopeFactor;

  const CoefficientCurve({
    required this.start,
    required this.slope,
    required this.slopeFactor,
  });
}

/// Un décalage d'acte par type de nœud (C6) : l'acte de tier d'un nœud est son
/// acte plus ce décalage.
class NodeActOffsets {
  final int normal;
  final int elite;
  final int boss;

  const NodeActOffsets(this.normal, this.elite, this.boss);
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
  final NodeMultipliers nodeMultipliers;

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

/// La courbe de poids d'un tier (A7, A8) : le fondu à l'ouverture, puis la
/// perte de poids des tiers anciens, qui ne descend pas sous [floor].
class TierWeightCurve {
  /// Le plus petit poids d'un tier ancien, en part du plein poids (A8).
  final double floor;

  /// Le fondu va de `blendFrom` à `blendFrom + blendSpan` fois le budget du
  /// seuil du tier : (b / S - blendFrom) / blendSpan, borné à [0, 1].
  final double blendFrom;
  final double blendSpan;

  /// Le fondu va de l'acte d'ouverture moins [fadeActs] à l'acte d'ouverture
  /// plus [fadeActs] (C7).
  final int fadeActs;

  /// Le facteur de perte par acte écoulé au-delà de [decayAfterActs].
  final double decay;
  final int decayAfterActs;

  const TierWeightCurve({
    required this.floor,
    required this.blendFrom,
    required this.blendSpan,
    required this.fadeActs,
    required this.decay,
    required this.decayAfterActs,
  });
}

/// Le nombre de places d'un combat (A5) : au plus 1 + ⌊budget normal /
/// [budgetPerPlace]⌋, au moins ⌈maximum / [minDivisor]⌉.
class PlaceRules {
  final double budgetPerPlace;
  final int minDivisor;

  /// Un acte de plus par place au maximum, et par place au minimum (C5) :
  /// max(a) = 1 + ⌊(a − 1) / maxEvery⌋, min(a) = 1 + ⌊(a − 1) / minEvery⌋ sous
  /// le maximum.
  final int maxEvery;
  final int minEvery;

  const PlaceRules({
    required this.budgetPerPlace,
    required this.minDivisor,
    required this.maxEvery,
    required this.minEvery,
  });
}

/// Les poids du prix de base d'un ennemi (A10, B205, B58) : PV / [hpDivisor],
/// plus [hitWeight] fois son plus gros coup, plus [effectPrice] s'il porte un
/// effet.
class PriceRules {
  final double hpDivisor;
  final double hitWeight;
  final double effectPrice;

  const PriceRules({
    required this.hpDivisor,
    required this.hitWeight,
    required this.effectPrice,
  });
}

/// Les taux qui convertissent un point de budget en récompense (A25, A26).
class RevenueRates {
  final double xpPerBudget;
  final double goldPerBudget;

  const RevenueRates({required this.xpPerBudget, required this.goldPerBudget});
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

/// Les règles des rencontres (spec P-05 vague 7, A1) : la courbe du budget, le
/// nœud, le prix de base, l'ouverture des tiers, les familles de valeurs, le revenu — lues dans
/// `assets/data/encounters.json`.
///
/// Un document de configuration, pas une entité : ni id, ni dossier, comme
/// `xp_curve.json`. Les valeurs de [families] sont rangées par type d'effet ;
/// la table est la seule source des familles, le catalogue des mécanismes la
/// cite par lien.
class EncounterRulesData {
  /// La courbe du m de l'acte (C1, C2).
  final CoefficientCurve coefficient;

  /// Le budget normal des premiers actes, un par acte (A2).
  final List<double> firstActsBudgets;

  /// Le budget normal à partir de l'acte suivant la liste : base + perAct ×
  /// (acte − 1).
  final double lateBase;
  final double latePerAct;

  /// Le multiplicateur de nœud du m (C3) ; celui de la récompense est
  /// [RewardRules.nodeMultipliers] (C12).
  final NodeMultipliers nodeMultipliers;

  /// Le ratio d'attaque de chaque nœud (B226) : la part de m que prennent les
  /// dégâts et la Puissance de frappe d'un ennemi — PV, Armure et statuts ne
  /// le prennent pas.
  final NodeMultipliers attackRatios;

  /// La part du bonus de PV qu'un ennemi prend de sa part du budget (B228) :
  /// ses PV sont ceux du fichier fois 1 + ratio × (m − 1). À 1, ses PV
  /// suivent m entier.
  final double hpBonusRatio;

  final PlaceRules places;

  /// Le poids de part du champion d'une élite, en plus de celui de son tier
  /// (A11, A12).
  final double championWeight;

  /// Le déroulé de sa sélection à l'écran (B16).
  final ChampionRevealRules championReveal;

  /// La plus petite place d'un ennemi que le boss tire (B218).
  final double bossMinPlace;

  final PriceRules price;

  /// Les actes où s'ouvrent les tiers 2, 3, … (A7) : le premier est celui du
  /// tier 2.
  final List<int> tierOpeningActs;

  /// Le décalage d'acte de tier de chaque nœud (C6).
  final NodeActOffsets nodeActOffsets;

  /// Le poids de part de chaque tier d'ennemi livré (A11) ; un tier sans poids
  /// est refusé au chargement (A9).
  final Map<int, double> tierShareWeights;

  final TierWeightCurve weightCurve;

  /// Le pas de « tier ouvert » : ce que chaque cran ajoute à une valeur douce
  /// (A19).
  final int openTierStep;

  final RevenueRates revenue;

  /// La table de récompense (C11 à C13).
  final RewardRules reward;

  final EffectFamilyTable families;

  const EncounterRulesData({
    required this.coefficient,
    required this.firstActsBudgets,
    required this.lateBase,
    required this.latePerAct,
    required this.nodeMultipliers,
    required this.attackRatios,
    required this.hpBonusRatio,
    required this.places,
    required this.championWeight,
    required this.championReveal,
    required this.bossMinPlace,
    required this.price,
    required this.tierOpeningActs,
    required this.nodeActOffsets,
    required this.tierShareWeights,
    required this.weightCurve,
    required this.openTierStep,
    required this.revenue,
    required this.reward,
    required this.families,
  });

  /// Le m de l'acte [act], avant le nœud (C1) : m(1) = start, puis chaque acte
  /// ajoute slope × slopeFactor^n, n le nombre d'actes d'ouverture atteints.
  /// Un acte sous 1 se lit comme l'acte 1 ; au-delà du dernier acte
  /// d'ouverture, la pente reste la dernière. Jamais arrondi.
  double coefficientAt(int act) {
    var m = coefficient.start;
    for (var a = 2; a <= act; a++) {
      m += coefficient.slope * pow(coefficient.slopeFactor, openTiersAt(a) - 1);
    }
    return m;
  }

  /// La récompense R de l'acte [act] (C11).
  double rewardAt(int act) => reward.at(act);

  /// Le plus grand nombre de places d'un combat de l'acte [act] (C5).
  int maxPlacesAt(int act) => 1 + (max(act, 1) - 1) ~/ places.maxEvery;

  /// Le plus petit nombre de places d'un combat de l'acte [act] (C5).
  int minPlacesAt(int act) => min(
        maxPlacesAt(act),
        1 + (max(act, 1) - 1) ~/ places.minEvery,
      );

  /// Le nombre de tiers ouverts à l'acte de tier [tierAct] : le tier 1 plus
  /// un par acte d'ouverture atteint (C9).
  int openTiersAt(int tierAct) =>
      1 + tierOpeningActs.where((opening) => opening <= tierAct).length;

  /// Le fondu du tier [tier] à l'acte de tier [tierAct] (C7) : 0 un acte
  /// avant son ouverture, 0,5 à l'ouverture, 1 un acte après ; le tier 1 est
  /// sans fondu. 0 pour un tier sans acte d'ouverture.
  double tierFadeAt(int tier, int tierAct) {
    if (tier < 1 || tier > tierOpeningActs.length + 1) return 0;
    if (tier == 1) return 1;
    final fade = weightCurve.fadeActs;
    return ((tierAct - tierOpeningActs[tier - 2] + fade) / (2 * fade))
        .clamp(0.0, 1.0);
  }

  /// Le poids de tirage du tier [tier] à l'acte de tier [tierAct] (C7, C8) :
  /// le fondu, fois le vieillissement — max(floor, decay^max(0, âge −
  /// decayAfterActs)), âge = acte de tier − acte d'ouverture (1 pour le
  /// tier 1). 0 pour un tier sans acte d'ouverture.
  double tierWeightAt(int tier, int tierAct) {
    if (tier < 1 || tier > tierOpeningActs.length + 1) return 0;
    final openAct = tier == 1 ? 1 : tierOpeningActs[tier - 2];
    final age = tierAct - openAct;
    final aged = pow(
      weightCurve.decay,
      max(0, age - weightCurve.decayAfterActs),
    ).toDouble();
    return tierFadeAt(tier, tierAct) * max(weightCurve.floor, aged);
  }

  /// k, les crans de tier ouvert (C9), d'un ennemi du tier [tier] à l'acte de
  /// tier [tierAct] : le nombre de tiers ouverts moins [tier], au moins 0,
  /// fois le pas.
  int openStepsAt(int tier, int tierAct) =>
      max(0, openTiersAt(tierAct) - tier) * openTierStep;

  /// Le budget d'un combat normal à l'acte [act], avant le multiplicateur de
  /// nœud (A2). Un acte sous 1 se lit comme l'acte 1.
  double budgetAt(int act) {
    final index = act < 1 ? 1 : act;
    return index <= firstActsBudgets.length
        ? firstActsBudgets[index - 1]
        : lateBase + latePerAct * (index - 1);
  }

  /// Le budget des seuils d'ouverture, lu sur la courbe : un budget recalibré
  /// déplace le sien (A7).
  List<double> get tierThresholdBudgets => [
        for (final act in tierOpeningActs) budgetAt(act),
      ];

  static const _rootKeys = [
    'coefficient',
    'budget',
    'nodeMultipliers',
    'attackRatios',
    'damping',
    'hpBonus',
    'places',
    'champion',
    'boss',
    'price',
    'tiers',
    'revenue',
    'reward',
    'families',
  ];
  static const _coefficientKeys = ['start', 'slope', 'slopeFactor'];
  static const _rewardKeys = [
    'firstActs',
    'base',
    'perAct',
    'nodeMultipliers',
    'xpRate',
    'goldRate',
  ];
  static const _budgetKeys = ['firstActs', 'base', 'perAct'];
  static const _nodeKeys = ['normal', 'elite', 'boss'];
  static const _dampingKeys = ['exponent'];
  static const _hpBonusKeys = ['ratio'];
  static const _placesKeys = [
    'budgetPerPlace',
    'minDivisor',
    'maxEvery',
    'minEvery',
  ];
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
  static const _bossKeys = ['minPlace'];
  static const _priceKeys = ['hpDivisor', 'hitWeight', 'effectPrice'];
  static const _tiersKeys = [
    'openingActs',
    'nodeActOffsets',
    'shareWeights',
    'weightCurve',
    'openStep',
  ];
  static const _curveKeys = [
    'floor',
    'blendFrom',
    'blendSpan',
    'fadeActs',
    'decay',
    'decayAfterActs',
  ];
  static const _revenueKeys = ['xpPerBudget', 'goldPerBudget'];
  static const _familyFieldKeys = ['value', 'duration', 'hits', 'pierce'];

  /// Lit les règles. Refuse, en nommant la clé : une clé inconnue ou absente,
  /// un nombre négatif ou nul là où il en faut un positif, des actes de seuil
  /// non croissants, un poids pour un tier qui n'a pas d'acte d'ouverture, une
  /// ligne de [EnemyEffect.castable] sans famille, une famille pour un effet
  /// que la table ne connaît pas.
  factory EncounterRulesData.fromJson(Map<String, dynamic> json) {
    _checkKeys(json, _rootKeys, 'encounters');
    final coefficient = _section(json, 'coefficient', _coefficientKeys);
    final budget = _section(json, 'budget', _budgetKeys);
    final nodes = _section(json, 'nodeMultipliers', _nodeKeys);
    final attack = _section(json, 'attackRatios', _nodeKeys);
    final damping = _section(json, 'damping', _dampingKeys);
    final hpBonus = _section(json, 'hpBonus', _hpBonusKeys);
    final places = _section(json, 'places', _placesKeys);
    final champion = _section(json, 'champion', _championKeys);
    final reveal = _section(champion, 'reveal', _revealKeys, 'champion.');
    final boss = _section(json, 'boss', _bossKeys);
    final price = _section(json, 'price', _priceKeys);
    final tiers = _section(json, 'tiers', _tiersKeys);
    final curve = _section(tiers, 'weightCurve', _curveKeys, 'tiers.');
    final revenue = _section(json, 'revenue', _revenueKeys);
    final reward = _section(json, 'reward', _rewardKeys);
    final rewardNodes = _section(reward, 'nodeMultipliers', _nodeKeys, 'reward.');
    final actOffsets = _section(tiers, 'nodeActOffsets', _nodeKeys, 'tiers.');

    final openingActs = _list(tiers, 'openingActs', 'tiers.openingActs');
    final ints = [for (final act in openingActs) _positiveInt(act, 'openingActs')];
    for (var i = 0; i < ints.length; i++) {
      if (ints[i] < 2 || (i > 0 && ints[i] <= ints[i - 1])) {
        throw FormatException(
          'encounters : "openingActs" doit croitre strictement a partir de '
          'l acte 2, trouve ${ints[i]} en position ${i + 1}',
        );
      }
    }

    final weights = tiers['shareWeights'];
    if (weights is! Map<String, dynamic> || weights.isEmpty) {
      throw const FormatException(
        'encounters : "shareWeights" doit etre un objet non vide, un poids '
        'par numero de tier',
      );
    }
    final tierShareWeights = <int, double>{};
    for (final entry in weights.entries) {
      final tier = int.tryParse(entry.key);
      if (tier == null || tier < 1 || tier > ints.length + 1) {
        throw FormatException(
          'encounters : "shareWeights" porte le tier "${entry.key}" ; un tier '
          'va de 1 a ${ints.length + 1}, un par acte d ouverture plus le premier',
        );
      }
      tierShareWeights[tier] = _positive(entry.value, 'shareWeights');
    }

    final floor = _positive(curve['floor'], 'floor');
    if (floor > 1) {
      throw FormatException(
        'encounters : "floor" est une part du plein poids, au plus 1 ; '
        'trouve $floor',
      );
    }
    final decay = _positive(curve['decay'], 'decay');
    if (decay > 1) {
      throw FormatException(
        'encounters : "decay" est un facteur de perte, au plus 1 ; '
        'trouve $decay',
      );
    }

    final firstBudgets = _actsTable(budget, 'budget');
    final lateBase = _positive(budget['base'], 'base');
    final latePerAct = _positive(budget['perAct'], 'perAct');
    _checkLine(firstBudgets, lateBase, latePerAct);
    final rewardActs = _actsTable(reward, 'reward');
    final rewardBase = _positive(reward['base'], 'base');
    final rewardPerAct = _positive(reward['perAct'], 'perAct');
    _checkLine(rewardActs, rewardBase, rewardPerAct);
    final slopeFactor = _positive(coefficient['slopeFactor'], 'slopeFactor');
    if (slopeFactor < 1) {
      throw FormatException(
        'encounters : "slopeFactor" porte "$slopeFactor" ; la courbe du m ne '
        'recule pas, un facteur d au moins 1 est exige',
      );
    }

    return EncounterRulesData(
      coefficient: CoefficientCurve(
        start: _positive(coefficient['start'], 'start'),
        slope: _positive(coefficient['slope'], 'slope'),
        slopeFactor: slopeFactor,
      ),
      firstActsBudgets: List.unmodifiable(firstBudgets),
      lateBase: lateBase,
      latePerAct: latePerAct,
      nodeMultipliers: NodeMultipliers(
        _positive(nodes['normal'], 'normal'),
        _positive(nodes['elite'], 'elite'),
        _positive(nodes['boss'], 'boss'),
      ),
      attackRatios: NodeMultipliers(
        _positive(attack['normal'], 'attackRatios.normal'),
        _positive(attack['elite'], 'attackRatios.elite'),
        _positive(attack['boss'], 'attackRatios.boss'),
      ),
      hpBonusRatio: _positive(hpBonus['ratio'], 'hpBonus.ratio'),
      places: PlaceRules(
        budgetPerPlace: _positive(places['budgetPerPlace'], 'budgetPerPlace'),
        minDivisor: _positiveInt(places['minDivisor'], 'minDivisor'),
        maxEvery: _positiveInt(places['maxEvery'], 'maxEvery'),
        minEvery: _positiveInt(places['minEvery'], 'minEvery'),
      ),
      championWeight: _positive(champion['weight'], 'weight'),
      championReveal: _reveal(reveal),
      bossMinPlace: _positive(boss['minPlace'], 'minPlace'),
      price: PriceRules(
        hpDivisor: _positive(price['hpDivisor'], 'hpDivisor'),
        hitWeight: _positive(price['hitWeight'], 'hitWeight'),
        effectPrice: _positive(price['effectPrice'], 'effectPrice'),
      ),
      tierOpeningActs: List.unmodifiable(ints),
      nodeActOffsets: NodeActOffsets(
        _offset(actOffsets['normal'], 'nodeActOffsets.normal'),
        _offset(actOffsets['elite'], 'nodeActOffsets.elite'),
        _offset(actOffsets['boss'], 'nodeActOffsets.boss'),
      ),
      tierShareWeights: Map.unmodifiable(tierShareWeights),
      weightCurve: TierWeightCurve(
        floor: floor,
        blendFrom: _positive(curve['blendFrom'], 'blendFrom'),
        blendSpan: _positive(curve['blendSpan'], 'blendSpan'),
        fadeActs: _positiveInt(curve['fadeActs'], 'fadeActs'),
        decay: decay,
        decayAfterActs: _positiveInt(curve['decayAfterActs'], 'decayAfterActs'),
      ),
      openTierStep: _positiveInt(tiers['openStep'], 'openStep'),
      revenue: RevenueRates(
        xpPerBudget: _positive(revenue['xpPerBudget'], 'xpPerBudget'),
        goldPerBudget: _positive(revenue['goldPerBudget'], 'goldPerBudget'),
      ),
      reward: RewardRules(
        firstActs: List.unmodifiable(rewardActs),
        base: rewardBase,
        perAct: rewardPerAct,
        nodeMultipliers: NodeMultipliers(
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
    );
  }

  /// Les premiers actes d'une table par acte, ici le budget ou la récompense
  /// ([where]) : au moins un, strictement croissants.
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

  /// La table des familles, confrontée à [EnemyEffect.castable] : une ligne de
  /// la table des effets sans famille, ou une famille sans ligne, est une
  /// faute.
  static List<EffectFamilyLine> _families(Object? raw) {
    if (raw is! List) {
      throw const FormatException('encounters : "families" doit etre une liste');
    }
    final lines = <EffectFamilyLine>[];
    final lineFor = <String, CastableEffect>{
      for (final line in EnemyEffect.castable)
        for (final status in line.statusIds ?? <String?>{null})
          _key(line.type, status): line,
    };

    for (final entry in raw) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException(
          'encounters : chaque ligne de "families" doit etre un objet',
        );
      }
      _checkKeys(
        entry,
        ['type', 'statusId', ..._familyFieldKeys],
        'encounters.families',
      );
      final type = entry['type'];
      final statusId = entry['statusId'];
      final key = _key('$type', statusId as String?);
      final castable = lineFor[key];
      if (castable == null) {
        throw FormatException(
          'encounters : "families" nomme `$key`, un effet que '
          '`EnemyEffect.castable` ne connait pas',
        );
      }
      if (lines.any((line) => line.label == key)) {
        throw FormatException('encounters : "families" porte `$key` deux fois');
      }

      final fields = <String, EffectFamily>{};
      for (final field in _familyFieldKeys) {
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
      if (!fields.containsKey('value')) {
        throw FormatException('encounters : `$key` n a pas de "value"');
      }
      if (fields.containsKey('duration') != (castable.needsDuration == true)) {
        throw FormatException(
          'encounters : `$key` ${castable.needsDuration == true ? 'exige' : 'refuse'} '
          'une "duration"',
        );
      }
      for (final field in const ['hits', 'pierce']) {
        if (fields.containsKey(field) && type != 'damage') {
          throw FormatException(
            'encounters : `$key` ne porte pas "$field", propre a `damage`',
          );
        }
      }
      lines.add(EffectFamilyLine(type as String, statusId, fields));
    }

    for (final key in lineFor.keys) {
      if (!lines.any((line) => line.label == key)) {
        throw FormatException(
          'encounters : "families" n a pas de ligne pour `$key`, qui figure '
          'dans `EnemyEffect.castable`',
        );
      }
    }
    return lines;
  }

  static String _key(String type, String? statusId) =>
      statusId == null ? type : '$type/$statusId';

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
