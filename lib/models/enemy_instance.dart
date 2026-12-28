import 'dart:math' show max, pow;

import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';
import 'contract_ledger.dart';
import 'entity_stats.dart';
import 'data/card_data.dart' show CardEffect, CardType;
import 'data/contract_data.dart';
import 'data/enemy_data.dart';
import 'data/enemy_innocence.dart';
import 'charge_track.dart';
import 'data/charge_data.dart';
import 'data/encounter_rules_data.dart';
import 'data/gesture_table.dart';
import 'enemy_intent.dart';
import 'enemy_trait.dart';
import 'ferry_boat.dart';
import 'rewind_state.dart';
import 'stolen_card.dart';
import 'toll_bell.dart';

/// La promotion d'un ennemi (biomes, M16, M26) : les tiers qu'il a gravis
/// au-dessus du sien, et ce que cette montée ajoute à sa force, ou la part de ses
/// valeurs qu'un `call` lui laisse (vague 6, W18). Un invoqué, un entrant de
/// phase ou un éclos prend celle d'où il vient (M35).
@immutable
class EnemyPromotion {
  /// Les tiers gravis : son tier naturel plus eux, le tier sous lequel il
  /// combat.
  final int tiers;

  /// La hausse de ses PV et de la famille `hp`, déjà élevée à [tiers].
  final double hp;

  /// Celle de sa frappe et de la famille `attack`, déjà élevée à [tiers].
  final double attack;

  const EnemyPromotion({
    required this.tiers,
    required this.hp,
    required this.attack,
  });

  /// Elle, à [share] % : ses PV et ses coups, avant leur seul arrondi.
  EnemyPromotion at(int share) => EnemyPromotion(
        tiers: tiers,
        hp: hp * share / 100,
        attack: attack * share / 100,
      );

  /// Celle d'un ennemi tiré à son tier : elle ne change rien.
  static const none = EnemyPromotion(tiers: 0, hp: 1, attack: 1);
}

@immutable
class EnemyInstance {
  final String id;
  final EnemyData data;
  final EntityStats stats;
  final EnemyIntent? currentIntent;
  final int intentStep;

  /// La part que son intention annoncée a prise à son tirage, en % (biomes,
  /// vague 5, V4) : un palier franchi depuis ne la change pas. Nulle sans
  /// tirage ; celle de sa phase vaut alors.
  final int? intentShare;

  /// Les gestes que son `reflect` annoncé renvoie, dans l'ordre des cartes,
  /// figés à son tirage (biomes, vague 5, V7).
  final List<CardGesture> reflected;

  /// Les gestes des cartes et signatures jouées depuis son dernier tirage, dans
  /// leur ordre (biomes, vague 5, V7) ; vide sans trait `mirror`.
  final List<CardGesture> watched;

  /// La carte qu'il a volée au héros, qui n'est plus dans aucune pile, jusqu'à ce
  /// qu'il la rende (biomes, vague 5, V11) ; nulle sans vol.
  final StolenCard? stolen;

  /// Sa barque (biomes, vague 5, V18) : où elle en est de la traversée ; au
  /// départ à jamais sans trait `crossing`.
  final FerryBoat boat;

  /// La rame dont la rive annoncée tient la place, tirée avec elle : ce qu'il
  /// jouera si l'obole est payée (biomes, vague 5, V20) ; nulle hors d'elle.
  final EnemyIntent? oar;

  /// L'id de l'allié que vise son intention annoncée, quand elle porte un
  /// effet vers un allié (bestiaire, vague 8, A7) ; nul sinon, ou sans cible.
  /// Le soin et le renfort se résolvent sur lui (A11). Jamais sauvegardé : un
  /// combat ne l'est pas (A16).
  final String? intentTargetId;

  /// Les PV de la proie que vise son Festin annoncé, ce que montre sa pastille
  /// (bestiaire, vague 10, A24) : un champ calculé, écrit par
  /// `SupportRules.settle` ; 0 hors d'un Festin, ou sans proie.
  final int preyPv;

  /// Les cartes de la fosse du combat, s'il la porte, que lit le `perBuried` de
  /// ses coups (biomes, vague 2, C9) : un champ calculé, écrit par
  /// `PitRules.settle` ; 0 pour tout autre.
  final int buriedCards;

  /// Les fautes que sa loi a comptées depuis le dernier coup qui les a pesées,
  /// que lit le `perFault` de ses coups (biomes, vague 4, F11, F13).
  final int faults;

  /// Les innocences prononcées, dans l'ordre (biomes, vague 4, F14) : ce que le
  /// rendu lit pour crier chaque neuve.
  final List<EnemyInnocence> acquittals;

  /// La cloche de son glas (biomes, vague 2, C12 à C16) : son compte, son
  /// silence et ce qu'elle a sonné ; muette à jamais sans trait `toll`. Elle vit
  /// avec lui.
  final TollBell bell;

  /// Ses Contrats (biomes, vague 4, F16) : celui qu'il tend, ceux qui sont
  /// signés et par qui ; vide à jamais sans trait `contracts`. Ils vivent avec
  /// lui.
  final ContractLedger ledger;

  /// Vrai si le coup qu'il annonce ne partira pas, faute de ce que son intention
  /// exige (bestiaire, vague 10, A28) : un champ calculé, que
  /// `CancelRules.settle` écrit à chaque écriture du tour du joueur, figé dès
  /// que la phase ennemie s'ouvre ; faux à chaque tirage.
  final bool isCancelled;

  /// Vrai si un autre ennemi le garde (biomes, vague 6, W15) : un champ calculé,
  /// que `GuardRules.settle` écrit à chaque écriture de l'état ; faux à jamais
  /// sans trait `guarded`.
  final bool isGuarded;

  /// Les tours qu'il lui reste à passer étourdi (biomes, vague 6, W17) : il n'y
  /// résout rien, chacun se dépense à sa phase, et l'intention annoncée attend
  /// son réveil.
  final int stunTurns;

  bool get isStunned => stunTurns > 0;

  /// Son Recommencement (biomes, vague 6, W21) ; à neuf à jamais sans trait
  /// `rewind`.
  final RewindState rewind;

  /// Lui, un tour étourdi de moins : au dernier, il s'éveille, son intention
  /// restée annoncée, et le premier acte de son Recommencement à côté.
  EnemyInstance withStunSpent() {
    final awake = copyWith(stunTurns: stunTurns - 1);
    return awake.copyWith(rewind: awake._nextRewind);
  }

  /// Son Recommencement, l'acte suivant annoncé ; à neuf étourdi ou sans trait.
  RewindState get _nextRewind {
    final trait = data.rewind;
    return trait == null || isStunned
        ? const RewindState()
        : rewind.announced(trait.acts);
  }

  /// L'indice de sa phase (bestiaire, vague 6, A4) : 0 pour la racine
  /// `intents`, `i` pour `data.phases[i - 1]`.
  final int phaseIndex;

  /// Les tours qu'il a joués, que compte le seul ennemi qui éclôt (bestiaire,
  /// vague 10, A12) : gelé, il n'en joue pas.
  final int turnsPlayed;
  final bool isBoss;

  /// L'or que cet ennemi a volé au héros : il est perdu, il ne revient pas à
  /// la mort du voleur (B57).
  final int loot;

  /// L'id de l'instance qui l'a invoqué ; nul pour un ennemi libre (spec P-05
  /// vague 5, A17). Un invoqué, orphelin compris, ne rapporte rien.
  final String? summonerId;

  /// Ses invoqués vivants, lus par `summonerId` : un champ calculé, écrit par
  /// `PackRules.refresh` à chaque écriture de la liste des ennemis (A23).
  final int livingSummons;

  /// La Puissance de meute, un champ calculé que `PackRules.refresh` pose
  /// (spec P-05 vague 5, §5.5) : 0 sans trait `pack`.
  final int auraMight;

  /// Son rôle dans la meute, posé par `PackRules.refresh` ; nul sans trait
  /// `pack`, ou avant le premier recalcul — `PackRules.roleOf` lit alors le
  /// rôle par défaut.
  final PackRole? packRole;

  /// m : la force de son tier fois le multiplicateur du nœud, fois le poids du
  /// champion s'il l'est (C3 ; biomes, M22) ; ses PV et sa Puissance de
  /// frappe en suivent, à leurs ratios. Un invoqué
  /// prend celui de son invocateur (A16) ; 1 hors d'une rencontre composée.
  final double coefficient;

  /// Le ratio d'attaque de son nœud (B226), 1 par défaut ; un invoqué prend
  /// celui de son invocateur.
  final double attackRatio;

  /// L'exposant de m sur ses PV et la famille `hp` (B307) : 1, sauf un boss et
  /// ses petits ; un invoqué prend celui de son invocateur.
  final double hpExponent;

  /// L'exposant de m sur sa frappe et la famille `attack` (B307) : 1, sauf un
  /// boss et ses petits ; un invoqué prend celui de son invocateur.
  final double attackExponent;

  /// Sa promotion, posée à la composition comme m et k ; neutre par défaut.
  final EnemyPromotion promotion;

  /// Les espèces des pièces qu'il a perdues en tombant, dans l'ordre où elles
  /// se sont brisées (biomes, vague 2, C22) ; vide si toutes ont tenu, nulle
  /// s'il ne s'est jamais relevé.
  final List<String>? brokenPieces;

  /// Vrai s'il est tombé et s'est relevé : sa prochaine chute est une mort.
  bool get hasRisen => brokenPieces != null;

  /// La part de ses coups qu'il garde, en % : 100, sauf relevé sans une pièce
  /// qui en coûte (C22). Sa Puissance de frappe, dans [stats], la porte déjà.
  final int attackShare;

  /// L'Armure dont une pièce restée entière le couvre, relevé, à la fin de
  /// chaque phase ennemie (C22), déjà à son échelle ; 0 pour tout autre.
  final int standingArmor;

  /// Son coup propre (bestiaire, vague 10, A8), déjà à l'échelle : il remplace
  /// la valeur d'un `damage` du fichier, que le debug réécrit sans l'effacer.
  /// Nul pour un ennemi qui joue ses coups tels qu'écrits.
  final int? ownAttack;

  /// m^[attackExponent] fois [attackRatio], fois la hausse de [promotion] : sa
  /// Puissance de frappe est celle du fichier fois ce coefficient, et la
  /// famille `attack` le lit.
  double get attackCoefficient => attackCoefficientOf(
        coefficient,
        attackRatio,
        attackExponent,
        promotion,
      );

  /// Le coefficient d'attaque d'un m, d'un ratio, d'un exposant et d'une
  /// promotion.
  static double attackCoefficientOf(
    double coefficient,
    double attackRatio,
    double attackExponent,
    EnemyPromotion promotion,
  ) =>
      pow(coefficient, attackExponent) * attackRatio * promotion.attack;

  /// La Puissance de frappe d'une espèce de [baseDamage] au coefficient
  /// d'attaque [attack] : au moins 1, sauf une espèce qui ne frappe jamais
  /// (`baseDamage` 0), dont la Puissance reste 0.
  static int mightOf(int baseDamage, double attack) =>
      baseDamage <= 0 ? 0 : max(1, (baseDamage * attack).round());

  /// Les PV d'une espèce de [maxHp] au coefficient de PV [vitality] : arrondis,
  /// au moins 1.
  static int maxPvOf(int maxHp, double vitality) =>
      max(1, (maxHp * vitality).round());

  /// La part du bonus de PV qu'il prend de m (B228), 1 par défaut ; un invoqué prend celle de son invocateur.
  final double hpBonusRatio;

  /// (1 + [hpBonusRatio] × (m − 1))^[hpExponent], fois la hausse de
  /// [promotion] : ses PV sont ceux du fichier fois ce coefficient.
  double get hpCoefficient =>
      hpCoefficientOf(coefficient, hpBonusRatio, hpExponent, promotion);

  /// Le coefficient de PV d'un m, d'un ratio de PV bonus (B228), d'un exposant
  /// et d'une promotion : le fichier, plus [hpBonusRatio] du bonus que m lui
  /// donne, le tout élevé à [hpExponent], puis haussé de [promotion].
  static double hpCoefficientOf(
    double coefficient,
    double hpBonusRatio,
    double hpExponent,
    EnemyPromotion promotion,
  ) =>
      pow(1 + hpBonusRatio * (coefficient - 1), hpExponent) * promotion.hp;

  /// k : les crans ouverts au-dessus de son tier naturel, à l'acte même (biomes,
  /// K2, K3) ; ce qu'ajoute une valeur douce.
  final int softSteps;

  /// Le champion d'une élite (A12) : la marque que la partie 2 affiche.
  final bool isChampion;

  /// Vrai s'il combat à un nœud d'élite, champion compris ; un invoqué prend
  /// celui de son invocateur.
  final bool isElite;

  /// Son rang, d'où se lit la chance de ses traits : champion, puis élite à
  /// un nœud d'élite ou s'il est un boss, sinon normal.
  EnemyRank get rank => isChampion
      ? EnemyRank.champion
      : isElite || isBoss
          ? EnemyRank.elite
          : EnemyRank.normal;

  /// L'XP et l'or qu'il rapporte à sa mort, sa part de la récompense du nœud
  /// au prorata de m (C13) ; 0 pour un invoqué.
  final int xpReward;
  final int goldReward;

  /// La table des familles de `encounters.json`, par référence, posée à la
  /// composition comme m et k (A17, A22) ; un invoqué prend celle de son
  /// invocateur. Vide par défaut — les fixtures, le tutoriel : aucune ligne,
  /// donc chaque valeur telle qu'écrite.
  final EffectFamilyTable families;

  /// La part de ses valeurs dans sa phase, en % (biomes, vague 5, V3).
  int get _phaseShare => data.shareAt(phaseIndex);

  /// Sa Puissance de frappe dans sa phase : ce que [stats] porte, à la part de
  /// cette phase.
  int get strikeMight => _strikeMightAt(_phaseShare);

  /// Sa Puissance de frappe à [share] %, d'un seul arrondi depuis `baseDamage`
  /// (V3), jamais depuis celle de [stats], déjà arrondie.
  int _strikeMightAt(int share) => share == 100
      ? stats.might
      : shareOfBlow(
          mightOf(data.baseDamage, attackCoefficient * (share / 100)),
          attackShare,
        );

  /// La Puissance gagnée en combat, meute comprise.
  int get _mightGained => stats.effectiveMight - stats.might + auraMight;

  /// Sa Puissance effective, meute comprise : ce que la fiche écrit.
  int get effectiveMight => strikeMight + _mightGained;

  /// L'id de la charge qui lui ôte sa prochaine action : sa piste `skipAction`
  /// rompue et en attente ; `null` sans elle. Sans catalogue, la piste porte
  /// tout ce qu'il faut (spec P-53, A5).
  String? get skippingCharge {
    for (final MapEntry(key: id, value: track) in stats.charges.entries) {
      if (track.rupture.kind == RuptureKind.skipAction &&
          track.state == ChargeState.brokenPending) {
        return id;
      }
    }
    return null;
  }

  bool get skipsAction => skippingCharge != null;

  /// Vrai s'il ne fera rien ce tour, quelle qu'en soit la raison : étourdi, gelé,
  /// ou son coup annulé. Sa pastille en prend le gris et la barre.
  bool get losesAction => isStunned || skipsAction || isCancelled;

  /// Vrai si rien ne peut le blesser : un autre le garde, ou son intention
  /// annoncée le met à l'abri (biomes, vague 3, M56). Gelée ou annulée, elle l'y
  /// met encore ; c'est le tirage suivant qui l'en sort.
  bool get isSheltered => isGuarded || (currentIntent?.shelter ?? false);

  /// Sa loi : le type de cartes et de signatures que son intention annoncée
  /// interdit (biomes, vague 4, F10), gelé ou annulé compris ; nul s'il
  /// n'interdit rien, ou à 0 PV.
  CardType? get forbiddenType =>
      stats.currentPv > 0 ? currentIntent?.forbids : null;

  /// Les tours qu'il lui reste à jouer avant d'éclore (A12), 0 quand il éclôt à
  /// la fin de la phase ; nul s'il n'éclôt pas.
  int? get turnsToHatch {
    final hatching = data.hatching;
    return hatching == null ? null : max(0, hatching.afterTurns - turnsPlayed);
  }

  /// Celui qui sortirait de lui dans l'état où il est (A14) : son espèce, ses
  /// PV et son coup, à la part de sa phase et à son échelle ; nul s'il n'éclôt
  /// pas, ou sans espèce résolue.
  ({EnemyData species, int maxPv, int attack})? get hatchling {
    final hatching = data.hatching;
    final species = data.entrants[hatching?.values.enemyId];
    if (hatching == null || species == null) return null;
    final share = hatching.shares[phaseIndex] / 100;
    return (
      species: species,
      maxPv: hatching.values.hpAt(share, hpCoefficient),
      attack: hatching.values.attackAt(share, attackCoefficient),
    );
  }

  /// La liste d'intentions de sa phase, que le tirage lit une fois l'ouverture
  /// jouée (A9) : [intentStep] compte l'ouverture d'abord, puis cette liste.
  List<EnemyIntent> get currentIntents => data.intentsAt(phaseIndex);

  /// Comment il choisit son intention dans sa phase (A9).
  IntentMode get currentIntentMode => data.intentModeAt(phaseIndex);

  /// La valeur jouée et affichée de [effect], le seul point où un effet
  /// d'ennemi prend sa difficulté (spec P-05 vague 7, A22) : intentions,
  /// pastilles, fiche et riposte y passent. Chaque champ suit sa famille dans
  /// [families] (A17) ; sur un `damage`, la Puissance gagnée en combat, meute
  /// comprise, s'y ajoute — la Puissance de frappe, déjà fois m, n'est pas
  /// comptée deux fois. Chaque coup d'un coup multiple vaut sa valeur plus la
  /// Puissance gagnée, sans plancher ; un coup unique ne tombe pas sous la
  /// Puissance effective. L'aura tient dans les deux termes (A2) et ne suit
  /// aucune famille (A21). Une marque prend la Puissance gagnée comme un coup,
  /// sans plancher (bestiaire, vague 9, A17). Un compte à rebours vaut les
  /// tours qui restent, [turnsToHatch] (vague 10, A15) ; un Festin, les PV de sa
  /// proie, [preyPv], hors de toute famille (A24). Un coup qui porte
  /// `perBuried` le compte, arrondi, une fois par carte de sa fosse
  /// (biomes, vague 2, C9) ; un coup qui porte `perCoin`, les pièces de [loot],
  /// une fois sa valeur à l'échelle (vague 3, M57) ; un coup qui porte
  /// `perFault`, le prix de sa phase actuelle, arrondi, une fois par faute de
  /// [faults], celles d'avant le passage comprises (vague 4, F12). Un coup qui
  /// porte `perContract` frappe une fois de plus par coup qu'ont donné les
  /// Contrats que l'ennemi a signés, chacun au dégât du coup écrit, plancher
  /// compris (vague 4, F20). [share] % de ce que donnent les familles `hp` et
  /// `attack`, le plancher compris (vague 5, V3) : la part de sa phase par
  /// défaut. Une Trahison devient ce que fait la carte volée, [_betrayal]
  /// (vague 5, V12).
  EnemyEffect effectiveEffect(EnemyEffect effect, {int? share}) {
    final part = share ?? _phaseShare;
    if (effect.isCountdown) return effect.withValue(turnsToHatch ?? 0);
    if (effect.isDevour) return effect.withValue(preyPv);
    if (effect.isBetrayal) return _betrayal(effect, part);
    final scaled = _byFamily(effect.atPhase(phaseIndex), part);
    if (effect.effect.type != 'damage' && !effect.isMark) return scaled;
    final int perHit = scaled.effect.value +
        _mightGained +
        buriedCards * (scaled.perBuried ?? 0) +
        faults * (scaled.perFault?.at(phaseIndex) ?? 0) +
        scaled.coinBonus(loot);
    final hits = scaled.effect.hits;
    final blow = scaled.withValue(
      effect.isMark || hits > 1
          ? perHit
          : max(_strikeMightAt(part) + _mightGained, perHit),
    );
    if (!effect.perContract) return blow;
    return blow.withHits(
      hits + ledger.gained(ContractParty.bearer, ContractGainKind.hits),
    );
  }

  /// [effect], chaque champ à la famille de sa ligne — type, statut et cible
  /// (A17 ; vague 8, A6) : la famille PV vaut
  /// arrondi(valeur × m^[hpExponent] × hausse de PV), au moins 1 ; l'attaque,
  /// arrondi(valeur × m^[attackExponent] × ratio × hausse d'attaque) (B226) ;
  /// l'amortie, arrondi(valeur × m^exposant) (B227), et la douce, valeur + k,
  /// ne prennent rien de [promotion] (biomes, M26) ; telle
  /// qu'écrite, ou sans famille, ou sans table, la valeur du fichier. Un coup
  /// propre ([ownAttack]) tient lieu de la valeur d'un `damage`. Ce qui frappe,
  /// coup ou marque, se réduit ensuite à [attackShare] (biomes, vague 2, C22).
  /// Un effet [EnemyEffect.fixed] n'en suit aucune (vague 3, M59, M67). Les
  /// familles PV et attaque prennent [share] % avant leur arrondi (vague 5, V3).
  EnemyEffect _byFamily(EnemyEffect effect, int share) {
    if (effect.fixed) return effect;
    final table = families;
    final type = effect.effect.type;
    final statusId = effect.effect.statusId;
    final target = effect.target;
    final own = ownAttack;
    final strikes = type == 'damage' || effect.isMark || effect.isBetrayal;
    return effect.withScaledFields((field, value) {
      final scaled = own != null && type == 'damage' && field == 'value'
          ? own
          : _scaled(
              table.familyOf(type, statusId, field, target: target),
              value,
              share: share,
            );
      return strikes && const ['value', 'perBuried', 'perFault'].contains(field)
          ? shareOfBlow(scaled, attackShare)
          : scaled;
    });
  }

  /// [share] % d'un coup ou d'une Puissance de frappe de [value], déjà à
  /// l'échelle (biomes, vague 2, C22) : arrondi, au moins 1, 0 pour qui ne
  /// frappe pas.
  static int shareOfBlow(int value, int share) =>
      value <= 0 ? value : max(1, (value * share / 100).round());

  /// [value] à l'échelle de la famille [family], à [share] % pour les PV et
  /// l'attaque ; telle qu'écrite sans famille.
  int _scaled(EffectFamily? family, int value, {int share = 100}) =>
      switch (family) {
        EffectFamily.hp => max(
            1,
            (value * pow(coefficient, hpExponent) * promotion.hp * (share / 100))
                .round(),
          ),
        EffectFamily.attack =>
          max(1, (value * (attackCoefficient * (share / 100))).round()),
        EffectFamily.damped =>
          max(1, (value * pow(coefficient, families.dampingExponent)).round()),
        EffectFamily.soft => value + softSteps,
        EffectFamily.asWritten || null => value,
      };

  /// Le seuil de son trait `unearth`, à son échelle (biomes, vague 2, C3) : les
  /// PV et l'Armure à lui faire perdre en un tour du joueur pour déterrer une
  /// carte ; nul sans ce trait.
  int? get unearthThreshold {
    final trait = data.traits.whereType<UnearthTrait>().firstOrNull;
    if (trait == null) return null;
    return _scaled(families.familyOf(trait.kind.name, null, 'value'), trait.value);
  }

  /// Ce que chaque Contrat signé par le héros lui coûte à la fin d'une phase
  /// ennemie, à l'échelle du porteur (biomes, vague 4, F21) ; 0 sans trait
  /// `contracts`.
  int get contractDebt {
    final trait = data.contracts;
    if (trait == null) return 0;
    return _scaled(families.familyOf(trait.kind.name, null, 'value'), trait.debt);
  }

  /// La dette que le héros lui doit à la fin de la phase : [contractDebt], une
  /// fois par Contrat qu'il a signé ; 0 si le porteur n'a plus de PV.
  int get owedDebt => stats.currentPv <= 0
      ? 0
      : contractDebt * ledger.countOf(ContractParty.hero);

  /// Son glas ; nul sans trait `toll`.
  TollTrait? get toll => data.traits.whereType<TollTrait>().firstOrNull;

  /// Les cartes que sa cloche demande dans sa phase (biomes, vague 2, C13) : ce
  /// qu'elle montre à côté de son compte ; nul sans trait `toll`.
  int? get cardsToToll => toll?.cardsAt(phaseIndex);

  /// Les tours que dure sa traversée en cours, la rive comprise (biomes, vague
  /// 5, V18) ; nuls sans trait `crossing`.
  int? get crossingLength => boat.length ?? data.crossing?.turnsAt(0);

  /// Les tours avant que l'autre rive frappe, si rien ne retient sa barque : 1
  /// quand elle frappe à la fin de celui-ci ; nuls sans trait `crossing`.
  int? get turnsToShore => switch (crossingLength) {
        null => null,
        final length => length - boat.covered,
      };

  /// Vrai si l'intention qu'il annonce est celle de l'autre rive.
  bool get isLanding => oar != null;

  /// Le coup de l'accostage à venir, à ses valeurs effectives : annoncé, il
  /// garde la part de son tirage ; en chemin, celle de sa phase. Nul sans trait
  /// `crossing`.
  EnemyIntent? get effectiveLanding => switch (data.crossing) {
        null => null,
        final crossing => effectiveIntentOf(
            crossing.landing,
            share: isLanding ? intentShare : null,
          ),
      };

  /// Ce que la rive annoncée deviendra si l'obole est payée, à la part de son
  /// tirage ; nul hors d'elle.
  EnemyIntent? get effectiveOar => switch (oar) {
        null => null,
        final oar => effectiveIntentOf(oar, share: intentShare),
      };

  /// Lui, l'obole payée (biomes, vague 5, V20) : sa barque est retenue, et la
  /// rive annoncée laisse sa place à la rame, à la part de l'annonce.
  EnemyInstance heldBack() => copyWith(
        currentIntent: oar,
        clearOar: true,
        boat: boat.held(),
      );

  /// Les gestes qu'il renverrait s'il tirait à cet instant : les derniers de
  /// [watched], autant que la mémoire de sa phase (biomes, vague 5, V7).
  List<CardGesture> get heldGestures {
    final memory = data.mirror?.memoryAt(phaseIndex) ?? 0;
    return List.unmodifiable(watched.skip(max(0, watched.length - memory)));
  }

  /// Ce que vaut [gesture] dans [table], à l'échelle de sa famille et à
  /// [share] %, la part de sa phase par défaut (biomes, vague 5, V5) ; un coup
  /// se réduit à [attackShare], comme tout ce qui frappe.
  int gestureValue(CardGesture gesture, GestureTable table, {int? share}) {
    final scaled = _scaled(
      families.familyOf(EffectFamilyLine.gestures, null, gesture.name),
      table.of(gesture),
      share: share ?? _phaseShare,
    );
    return gesture == CardGesture.damage
        ? shareOfBlow(scaled, attackShare)
        : scaled;
  }

  /// Ce que vaut [gesture] seul quand son miroir le renvoie (biomes, vague 5,
  /// V8) : un coup y a le plancher et la Puissance gagnée de tout coup unique.
  /// Nul sans trait `mirror`.
  int? reflectedValue(CardGesture gesture, {int? share}) {
    final table = data.mirror?.gestures;
    if (table == null) return null;
    final value = gestureValue(gesture, table, share: share);
    return gesture == CardGesture.damage
        ? max(_strikeMightAt(share ?? _phaseShare), value) + _mightGained
        : value;
  }

  /// Ce que [effect], une Trahison, fait à [share] % (biomes, vague 5, V12) : le
  /// geste de la carte volée, arrondi, fois son coût ; sans carte, le coup que
  /// son fichier écrit. Un coup, toujours un seul, a le plancher et la Puissance
  /// gagnée de tout coup unique. La Puissance dure 2 : elle vieillit à la fin de
  /// la phase où elle naît, et couvre l'action suivante.
  EnemyEffect _betrayal(EnemyEffect effect, int share) {
    final card = stolen;
    final gestures = data.theft?.gestures;
    final (gesture, value) = card == null || gestures == null
        ? (CardGesture.damage, _byFamily(effect, share).effect.value)
        : (
            card.gesture,
            card.cost * gestureValue(card.gesture, gestures, share: share),
          );
    return switch (gesture) {
      CardGesture.damage => EnemyEffect(
          CardEffect(
            type: 'damage',
            value: max(_strikeMightAt(share), value) + _mightGained,
          ),
          EnemyEffectTarget.hero,
        ),
      CardGesture.armor => EnemyEffect(
          CardEffect(type: 'armor', value: value),
          EnemyEffectTarget.self,
        ),
      CardGesture.might => EnemyEffect(
          CardEffect(
            type: 'apply_status',
            statusId: 'might',
            value: value,
            duration: 2,
          ),
          EnemyEffectTarget.self,
        ),
    };
  }

  /// Le reflet de [reflected], à [share] % : un effet par geste, dans l'ordre
  /// des cartes, chaque coup portant déjà la Puissance de tous les autres
  /// (biomes, vague 5, V8). Vide sans geste.
  List<EnemyEffect> _reflection(int? share) {
    int valueOf(CardGesture gesture) => reflectedValue(gesture, share: share)!;
    final might = reflected.where((g) => g == CardGesture.might).length;
    return [
      for (final gesture in reflected)
        switch (gesture) {
          CardGesture.damage => EnemyEffect(
              CardEffect(
                type: 'damage',
                value: valueOf(gesture) +
                    (might == 0 ? 0 : might * valueOf(CardGesture.might)),
              ),
              EnemyEffectTarget.hero,
            ),
          CardGesture.armor => EnemyEffect(
              CardEffect(type: 'armor', value: valueOf(gesture)),
              EnemyEffectTarget.self,
            ),
          CardGesture.might => EnemyEffect(
              CardEffect(
                type: 'apply_status',
                statusId: 'might',
                value: valueOf(gesture),
              ),
              EnemyEffectTarget.self,
            ),
        },
    ];
  }

  /// L'intention courante à ses valeurs effectives. L'annonce a déjà avancé
  /// le pas, et un passage de phase le remet à 0 sur la liste neuve : en
  /// cycle, l'intention du pas est celle qui viendra, celle que montre un élan
  /// (bestiaire, vague 9, A5, A7). Elle garde la part de son tirage,
  /// [intentShare] (biomes, vague 5, V4). Un `reflect` s'y déploie en ses gestes,
  /// [reflected] (V8).
  EnemyIntent? get effectiveIntent {
    final intent = currentIntent;
    if (intent == null) return null;
    return effectiveIntentOf(
      intent,
      share: intentShare,
      deploys: intent.isReflection,
      next: [...data.openingAt(phaseIndex), ...currentIntents]
          .elementAtOrNull(intentStep),
    );
  }

  /// [intent], chaque effet à sa valeur effective, son poids, ses conditions,
  /// son besoin, ses textes, son abri, sa loi, son innocence, son offre et sa
  /// scène gardés. Un élan prend la valeur effective et les coups du premier effet de
  /// [next], l'intention qui le suit dans sa liste (vague 9, A5) : recalculé à
  /// chaque lecture, jamais figé. Le chargement garantit à tout élan un
  /// coup derrière lui ; sans [next], il reste tel quel. [share] est la part
  /// des effets, celle de la phase par défaut ; le coup que montre un élan,
  /// encore à tirer, prend toujours celle de la phase (biomes, vague 5, V4).
  /// [deploys] : le `reflect` de l'annonce, déployé en [reflected] (V8) ; hors
  /// d'elle, il reste tel quel.
  EnemyIntent effectiveIntentOf(
    EnemyIntent intent, {
    EnemyIntent? next,
    int? share,
    bool deploys = false,
  }) =>
      EnemyIntent(
        [
          if (deploys && reflected.isNotEmpty)
            ..._reflection(share)
          else
            for (final effect in intent.effects)
              effect.isWindUp && next != null
                  ? effect.announcing(effectiveEffect(next.lead))
                  : effectiveEffect(effect, share: share),
        ],
        weight: intent.weight,
        when: intent.when,
        skipUnless: intent.skipUnless,
        needs: intent.needs,
        brokenFr: intent.brokenFr,
        brokenEn: intent.brokenEn,
        nameFr: intent.nameFr,
        nameEn: intent.nameEn,
        shelter: intent.shelter,
        forbids: intent.forbids,
        innocent: intent.innocent,
        offers: intent.offers,
        scene: intent.scene,
        isDeployed: deploys,
      );

  /// Lui, [intent] annoncée, le pas à [step] et [targetId] pour cible : le seul
  /// point où une annonce se fige, un tirage comme le passage d'un palier qui
  /// coupe. Elle prend la part de sa phase (biomes, vague 5, V4) et les gestes
  /// qu'il retient, dont le compte repart à vide (V7) ; sa barque, à un cran de
  /// l'autre rive, l'annonce à la place d'[intent], sa rame, et n'est plus
  /// retenue (V18, V20) ; l'acte de son Recommencement s'y choisit (vague 6, W21).
  /// Rien ne reste de l'annonce d'avant.
  EnemyInstance announcing(
    EnemyIntent intent, {
    required int step,
    String? targetId,
  }) {
    final landing = turnsToShore == 1 ? data.crossing?.landing : null;
    return copyWith(
      currentIntent: landing ?? intent,
      oar: landing == null ? null : intent,
      clearOar: landing == null,
      boat: boat.released(),
      intentStep: step,
      intentShare: _phaseShare,
      reflected: heldGestures,
      watched: const [],
      intentTargetId: targetId,
      clearIntentTarget: targetId == null,
      isCancelled: false,
      rewind: _nextRewind,
    );
  }

  EnemyInstance({
    String? id,
    required this.data,
    required this.stats,
    this.currentIntent,
    this.intentStep = 0,
    this.intentShare,
    this.reflected = const [],
    this.watched = const [],
    this.stolen,
    this.boat = const FerryBoat(),
    this.oar,
    this.intentTargetId,
    this.preyPv = 0,
    this.buriedCards = 0,
    this.faults = 0,
    this.acquittals = const [],
    this.bell = const TollBell(),
    this.ledger = const ContractLedger(),
    this.isCancelled = false,
    this.isGuarded = false,
    this.stunTurns = 0,
    this.rewind = const RewindState(),
    this.phaseIndex = 0,
    this.turnsPlayed = 0,
    this.isBoss = false,
    this.loot = 0,
    this.summonerId,
    this.livingSummons = 0,
    this.auraMight = 0,
    this.packRole,
    this.coefficient = 1,
    this.attackRatio = 1,
    this.hpBonusRatio = 1,
    this.hpExponent = 1,
    this.attackExponent = 1,
    this.promotion = EnemyPromotion.none,
    this.ownAttack,
    this.brokenPieces,
    this.attackShare = 100,
    this.standingArmor = 0,
    this.softSteps = 0,
    this.isChampion = false,
    this.isElite = false,
    this.xpReward = 0,
    this.goldReward = 0,
    this.families = const EffectFamilyTable([]),
  }) : id = id ?? const Uuid().v4();

  EnemyInstance copyWith({
    String? id,
    EnemyData? data,
    EntityStats? stats,
    EnemyIntent? currentIntent,
    int? intentStep,
    int? intentShare,
    List<CardGesture>? reflected,
    List<CardGesture>? watched,
    StolenCard? stolen,
    FerryBoat? boat,
    EnemyIntent? oar,
    String? intentTargetId,
    int? preyPv,
    int? buriedCards,
    int? faults,
    List<EnemyInnocence>? acquittals,
    TollBell? bell,
    ContractLedger? ledger,
    bool? isCancelled,
    bool? isGuarded,
    int? stunTurns,
    RewindState? rewind,
    int? phaseIndex,
    int? turnsPlayed,
    bool? isBoss,
    int? loot,
    String? summonerId,
    int? livingSummons,
    int? auraMight,
    PackRole? packRole,
    double? coefficient,
    double? attackRatio,
    double? hpBonusRatio,
    double? hpExponent,
    double? attackExponent,
    int? ownAttack,
    List<String>? brokenPieces,
    int? attackShare,
    int? standingArmor,
    int? softSteps,
    bool? isChampion,
    bool? isElite,
    int? xpReward,
    int? goldReward,
    bool clearIntent = false,
    bool clearIntentTarget = false,
    bool clearStolen = false,
    bool clearOar = false,
    bool clearPackRole = false,
  }) {
    return EnemyInstance(
      id: id ?? this.id,
      data: data ?? this.data,
      stats: stats ?? this.stats,
      currentIntent: clearIntent ? null : (currentIntent ?? this.currentIntent),
      intentStep: intentStep ?? this.intentStep,
      // Une intention effacée emporte sa part, ses gestes, sa rame et sa cible.
      intentShare: clearIntent ? null : (intentShare ?? this.intentShare),
      reflected: clearIntent ? const [] : (reflected ?? this.reflected),
      watched: watched ?? this.watched,
      stolen: clearStolen ? null : (stolen ?? this.stolen),
      boat: boat ?? this.boat,
      oar: clearIntent || clearOar ? null : (oar ?? this.oar),
      intentTargetId: clearIntent || clearIntentTarget
          ? null
          : (intentTargetId ?? this.intentTargetId),
      preyPv: preyPv ?? this.preyPv,
      buriedCards: buriedCards ?? this.buriedCards,
      faults: faults ?? this.faults,
      acquittals: acquittals ?? this.acquittals,
      bell: bell ?? this.bell,
      ledger: ledger ?? this.ledger,
      isCancelled: isCancelled ?? this.isCancelled,
      isGuarded: isGuarded ?? this.isGuarded,
      stunTurns: stunTurns ?? this.stunTurns,
      rewind: rewind ?? this.rewind,
      phaseIndex: phaseIndex ?? this.phaseIndex,
      turnsPlayed: turnsPlayed ?? this.turnsPlayed,
      isBoss: isBoss ?? this.isBoss,
      loot: loot ?? this.loot,
      summonerId: summonerId ?? this.summonerId,
      livingSummons: livingSummons ?? this.livingSummons,
      auraMight: auraMight ?? this.auraMight,
      packRole: clearPackRole ? null : (packRole ?? this.packRole),
      coefficient: coefficient ?? this.coefficient,
      attackRatio: attackRatio ?? this.attackRatio,
      hpBonusRatio: hpBonusRatio ?? this.hpBonusRatio,
      hpExponent: hpExponent ?? this.hpExponent,
      attackExponent: attackExponent ?? this.attackExponent,
      promotion: promotion,
      ownAttack: ownAttack ?? this.ownAttack,
      brokenPieces: brokenPieces ?? this.brokenPieces,
      attackShare: attackShare ?? this.attackShare,
      standingArmor: standingArmor ?? this.standingArmor,
      softSteps: softSteps ?? this.softSteps,
      isChampion: isChampion ?? this.isChampion,
      isElite: isElite ?? this.isElite,
      xpReward: xpReward ?? this.xpReward,
      goldReward: goldReward ?? this.goldReward,
      families: families,
    );
  }
}
