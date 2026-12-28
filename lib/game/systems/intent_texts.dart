import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/data/card_data.dart' show CardType;
import '../../models/data/contract_data.dart';
import '../../models/data/enemy_data.dart';
import '../../models/data/model_extensions.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';
import '../../models/entity_stats.dart';
import 'contract_rules.dart';
import 'phase_rules.dart';
import 'pierce_glyph.dart';
import 'pit_rules.dart';
import 'sack_rules.dart';
import 'spade_glyph.dart';
import 'support_rules.dart';

/// Peint une icône propre au jeu, de côté `size`, centrée en `center`.
typedef GlyphPaint = void Function(
  Canvas canvas,
  Offset center,
  double size,
  Color color,
);

/// Une pastille d'intention : son icône, sa couleur et sa valeur (spec P-05,
/// §4.2).
class IntentPip {
  /// Nulle sur la pastille de compte « +N », qui n'a pas d'icône (B267), et sur
  /// celle que [glyph] seul dessine.
  final IconData? icon;
  final Color color;
  final String value;

  /// La valeur est barrée : l'ennemi ne fait rien ce tour, gelé ou son coup
  /// annulé (bestiaire, vague 10, A38).
  final bool struck;

  /// La pastille d'attente d'une intention pas encore connue.
  final bool waiting;

  /// L'icône propre au jeu, à la place de [icon] : la flèche d'un coup perçant
  /// (A29), la pelle d'un enterrement (biomes, vague 2, C8).
  final GlyphPaint? glyph;

  const IntentPip({
    this.icon,
    required this.color,
    required this.value,
    required this.struck,
    required this.waiting,
    this.glyph,
  });

  /// La pastille de compte des effets que le plateau ne détaille pas (B244).
  bool get isCount => icon == null && glyph == null;
}

/// La marque d'un soutien sur sa cible (A19) : l'icône et la couleur de la
/// pastille du soutien.
typedef SupportMark = ({IconData icon, Color color});

/// Les pastilles d'une intention, que le panneau et la fiche dessinent sans
/// rien savoir de plus.
abstract final class IntentPips {
  /// Le gris du fond sombre, du liseré et du texte de la pastille de compte
  /// (B267).
  static const Color countColor = Color(0xFFBDBDBD);

  /// Le rose du vol de carte et de la Séduction (biomes, vague 5, V29).
  static const Color charmColor = Color(0xFFFF9AD0);

  /// Le nombre de pastilles d'effet montrées avant la pastille de compte.
  static const int shownEffects = 2;

  /// Une pastille par effet montré ([EnemyIntent.shown]), dans leur ordre (B6),
  /// les deux premières seulement ; au-delà, une pastille de compte « +N »,
  /// N = effets − 2 (A22). Sans intention, la pastille d'attente. [burial] : ce
  /// que dit l'annonce d'un enterrement, dont la pastille grise si rien ne
  /// partira (biomes, vague 2, C8). [stunned] : l'ennemi est étourdi, et son
  /// intention, qui attend son réveil, laisse la place à ce seul mot (vague 6,
  /// M148).
  static List<IntentPip> of(
    EnemyIntent? intent, {
    required bool skipped,
    required AppLocalizations l10n,
    Burial burial = Burial.marked,
    bool stunned = false,
  }) {
    if (stunned) {
      return [
        IntentPip(
          icon: Icons.cyclone_rounded,
          color: countColor,
          value: l10n.stunned,
          struck: false,
          waiting: false,
        ),
      ];
    }
    if (intent == null) {
      return [
        IntentPip(
          icon: Icons.hourglass_empty,
          color: Colors.white30,
          value: l10n.waitingIntents,
          struck: false,
          waiting: true,
        ),
      ];
    }
    final effects = intent.shown;
    final extra = effects.length - shownEffects;
    return [
      for (final effect in effects.take(shownEffects))
        _pip(effect, skipped, burial, l10n),
      if (extra > 0)
        IntentPip(
          color: skipped ? Colors.white38 : countColor,
          value: '+$extra',
          struck: false,
          waiting: false,
        ),
    ];
  }

  /// Les marques que porte [target] sur le plateau [board] du rendu (A19,
  /// A20) : une par soutien vivant qui le vise, et par lanceur vivant qui aide
  /// tous les autres (biomes, vague 4, F6), dans l'ordre du plateau, à l'icône
  /// et à la couleur de la pastille de cet effet — grise si le lanceur ne jouera
  /// pas. Aucune sur une cible à 0 PV, ni sur un porteur de `guarded`, que rien
  /// n'aide (vague 6, W15 bis).
  static List<SupportMark> supportMarks(
    EnemyInstance target,
    Iterable<EnemyInstance> board,
  ) {
    if (target.stats.currentPv <= 0 || !SupportRules.canBeHelped(target)) {
      return const [];
    }
    return [
      for (final support in board)
        if (support.id != target.id && support.stats.currentPv > 0)
          if (support.effectiveIntent?.effects
                  .where((e) =>
                      e.target == EnemyEffectTarget.allies ||
                      (e.target == EnemyEffectTarget.ally &&
                          support.intentTargetId == target.id))
                  .firstOrNull
              case final effect?)
            if (_look(effect, support.losesAction)
                case (icon: final icon?, :final color))
              (icon: icon, color: color),
    ];
  }

  /// La couleur du cadre de l'infobulle et du survol des pastilles [pips] de
  /// [enemy] : la leur s'il est étourdi, celle du Gel s'il est gelé, un gris clair si son coup est annulé,
  /// sinon celle de la première pastille.
  static Color frameColorOf(EnemyInstance enemy, List<IntentPip> pips) =>
      switch (enemy) {
        _ when pips.first.waiting || enemy.isStunned => pips.first.color,
        _ when enemy.skipsAction => Colors.lightBlueAccent,
        _ when enemy.isCancelled => countColor,
        _ => pips.first.color,
      };

  static IntentPip _pip(
    EnemyEffect effect,
    bool skipped,
    Burial burial,
    AppLocalizations l10n,
  ) {
    final (:icon, :color) = _look(effect, skipped, burial);
    return IntentPip(
      icon: icon,
      color: color,
      value: IntentTexts.compactValue(effect, l10n),
      struck: skipped,
      waiting: false,
      glyph: effect.isBury
          ? SpadeGlyph.paint
          : _kindOf(effect) == IntentKind.piercingAttack
              ? PierceGlyph.paint
              : null,
    );
  }

  /// Le genre de [effect] ; nul pour un complément.
  static IntentKind? _kindOf(EnemyEffect effect) =>
      effect.line!.role == CastableRole.follow ? null : IntentKind.of(effect);

  /// L'icône et la couleur de la pastille de [effect], grise si l'ennemi ne
  /// jouera pas ([skipped]), pour un Festin sans proie, qui vaut 0 (vague
  /// 10, A38), un enterrement dont rien ne partira ([burial]), ou un reflet sans
  /// geste (biomes, vague 5, V8).
  static ({IconData? icon, Color color}) _look(
    EnemyEffect effect,
    bool skipped, [
    Burial burial = Burial.marked,
  ]) {
    final kind = _kindOf(effect);
    // Un coup perçant prend l'icône et la couleur du palier de son total ;
    // son icône propre remplace la première au dessin (A29).
    final (icon, color) = switch (kind) {
      null => followVisuals(effect),
      IntentKind.piercingAttack => visuals(
          IntentKind.ofDamage(effect.effect.value * effect.effect.hits),
        ),
      _ => visuals(kind),
    };
    final grey = skipped ||
        effect.isReflect ||
        (effect.isDevour && effect.effect.value == 0) ||
        (effect.isBury && burial != Burial.marked);
    return (icon: icon, color: grey ? Colors.white38 : color);
  }

  /// L'icône et la couleur d'un genre d'intention ; les quatre paliers
  /// d'attaque suivent `IntentKind.attackThresholds`. La légende du tutoriel
  /// les lit ici. Une Attaque perçante n'a ni icône Material ni couleur de
  /// genre — `PierceGlyph`, à la couleur du palier de son total, que [of]
  /// lit — : elle lève une [ArgumentError].
  static (IconData, Color) visuals(IntentKind kind) => switch (kind) {
        IntentKind.quickAttack => (Icons.bolt, const Color(0xFFF39C12)),
        IntentKind.attack => (Icons.flash_on, const Color(0xFFFF7675)),
        IntentKind.heavyAttack => (Icons.whatshot, const Color(0xFFE74C3C)),
        IntentKind.devastatingAttack => (Icons.gavel, const Color(0xFFC0392B)),
        IntentKind.piercingAttack => throw ArgumentError.value(
            kind,
            'kind',
            "une Attaque perçante prend la couleur du palier de son total",
          ),
        IntentKind.defend => (Icons.shield, const Color(0xFF448AFF)),
        IntentKind.buff => (Icons.trending_up, const Color(0xFFE040FB)),
        IntentKind.breakArmor =>
          (Icons.remove_moderator, const Color(0xFFFF6E40)),
        IntentKind.summon => (Icons.group_add, const Color(0xFFE040FB)),
        // Le cœur rose du soin des cartes, distinct du cœur vert du vol de
        // vie (B266) ; celui du Festin aussi (vague 10, A38).
        IntentKind.heal ||
        IntentKind.devour =>
          (Icons.favorite_rounded, Colors.pinkAccent),
        // Plein et ambre, quand le sablier de l'attente est blanc à 30 %
        // (B278) ; celui de l'éclosion aussi (vague 10, A38).
        IntentKind.windUp || IntentKind.countdown =>
          (Icons.hourglass_top_rounded, const Color(0xFFFFBF40)),
        IntentKind.mark =>
          (Icons.crisis_alert_rounded, const Color(0xFFFF5252)),
        IntentKind.reflect => (Icons.visibility_rounded, countColor),
      };

  /// L'icône et la couleur du complément d'un coup : celles du statut ou de
  /// la charge qu'il pose, le cœur vert du vol de vie, la pièce du larcin
  /// (A15), la main du vol de carte (biomes, vague 5) ; l'enterrement n'a que sa couleur, son icône est `SpadeGlyph`
  /// (biomes, vague 2).
  static (IconData?, Color) followVisuals(EnemyEffect effect) {
    final key = effect.effect.type == 'apply_status'
        ? effect.effect.statusId
        : effect.effect.type;
    return switch (key) {
      'poison' => (Icons.science_rounded, Colors.greenAccent),
      'freeze' => (Icons.ac_unit_rounded, Colors.lightBlueAccent),
      'burn' => (Icons.local_fire_department_rounded, Colors.orangeAccent),
      'shock' => (Icons.flash_on_rounded, Colors.amberAccent),
      'weakness' => (Icons.trending_down_rounded, Colors.purpleAccent),
      'vulnerable' => (Icons.gps_fixed_rounded, Colors.deepOrangeAccent),
      'lifesteal' => (Icons.favorite_rounded, const Color(0xFF69F0AE)),
      'steal_gold' => (Icons.paid_rounded, const Color(0xFFFFD54F)),
      'bury' => (null, const Color(0xFFE0A85A)),
      'burst_sack' => (Icons.savings_rounded, const Color(0xFFFFD54F)),
      'steal_card' => (Icons.back_hand_rounded, charmColor),
      _ => throw ArgumentError.value(
          key,
          'effect',
          "aucune pastille pour ce complément",
        ),
    };
  }
}

/// Ce qu'une phrase dit d'une invocation : le nom de l'invoqué, le genre qu'un
/// article français en lit, ses vivants et leur plus grand nombre.
typedef SummonLine = ({String name, String gender, int current, int max});

/// Ce qu'une phrase dit de celui qui sortira d'un œuf (bestiaire, vague 10) : à
/// la part et à l'échelle du moment.
typedef HatchlingLine = ({String name, String gender, int hp, int attack});

/// Ce qu'une phrase dit du coup joué faute de proie (bestiaire, vague 10) : son
/// nom, sa valeur telle qu'elle s'écrit et ses dégâts entiers.
typedef NoPreyBlow = ({String name, String damage, int total});

/// Ce qu'une faute coûtera (biomes, vague 4, F12) : le nom du coup qui les pèse
/// et ce que chacune lui ajoute.
typedef FaultCost = ({String name, int value});

/// Les trois textes d'une intention : la valeur de sa pastille, la phrase et le
/// libellé de son infobulle.
abstract final class IntentTexts {
  /// La valeur affichée dans la pastille d'un effet : la valeur nue d'un
  /// complément (un pourcentage pour le vol de vie), les dégâts nus d'un
  /// `damage` ou du coup qu'un élan montre (« 3×2 » à plusieurs coups),
  /// l'Armure nue d'un `break_armor`, le montant nu d'une marque, les tours d'un
  /// compte à rebours, un gain signé pour tout autre effet, l'Armure d'un coup
  /// qui couvre comprise ; le 0 d'un Festin sans proie n'en est pas un. Un sac
  /// qui crève n'en a pas : son icône suffit. Un reflet sans geste dit qu'il
  /// observe, un vol de carte ce qu'il fait (biomes, vague 5, V8, V9).
  static String compactValue(EnemyEffect effect, AppLocalizations l10n) {
    final value = effect.effect.value;
    final hits = effect.effect.hits;
    if (hits > 1) return '$value×$hits';
    if (effect.isSackBurst) return '';
    if (effect.isCardTheft) return l10n.intentStealsCard;
    if (effect.isReflect) return l10n.intentWatching;
    if (effect.line?.role == CastableRole.follow) {
      return effect.effect.type == 'lifesteal'
          ? l10n.intentPercent(value)
          : '$value';
    }
    return effect.isMark ||
            (effect.isDevour && value == 0) ||
            const ['damage', 'break_armor', 'wind_up', 'countdown']
                .contains(effect.effect.type)
        ? '$value'
        : '+$value';
  }

  /// Le genre que lit l'article français devant le nom de [data].
  static String _genderOf(EnemyData data) =>
      data.feminineFr ? 'feminine' : 'other';

  /// L'invocation de [enemy], lue sur l'instance (spec P-05 vague 5, A23) ;
  /// nulle s'il n'invoque pas.
  static SummonLine? summonOf(EnemyInstance enemy, String locale) {
    final link = enemy.data.summon;
    if (link == null) return null;
    return (
      name: link.enemy.getName(locale),
      gender: _genderOf(link.enemy),
      current: enemy.livingSummons,
      max: link.max,
    );
  }

  /// Celui qui sortirait de [enemy] dans l'état où il est ; nul s'il n'éclôt
  /// pas.
  static HatchlingLine? hatchlingOf(EnemyInstance enemy, String locale) {
    final hatchling = enemy.hatchling;
    if (hatchling == null) return null;
    return (
      name: hatchling.species.getName(locale),
      gender: _genderOf(hatchling.species),
      hp: hatchling.maxPv,
      attack: hatchling.attack,
    );
  }

  /// Le coup que [enemy] jouera si son Festin ne trouve plus de petit, à sa
  /// valeur du moment ; nul hors d'une phase à sœur, ou si elle ne s'ouvre pas
  /// par un coup.
  static NoPreyBlow? noPreyBlowOf(EnemyInstance enemy, AppLocalizations l10n) {
    final blow = PhaseRules.blowWithoutPrey(enemy);
    if (blow == null) return null;
    final effect = blow.lead.effect;
    return (
      name: bareName(l10n, blow),
      damage: compactValue(blow.lead, l10n),
      total: effect.value * effect.hits,
    );
  }

  /// Le nom de la cible que [enemy] a annoncée, lu sur le plateau [board] du
  /// rendu (A23, A27) : le nom nu de l'allié, dans la langue de [l10n]. Nul
  /// sans cible, ou si elle est absente du plateau ou à 0 PV — la phrase est
  /// alors celle sans cible. Qui aide tous les autres les nomme ainsi (biomes,
  /// vague 4, F6), tant qu'il en vit un.
  static String? targetNameOf(
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
    AppLocalizations l10n,
  ) {
    if (enemy.currentIntent?.lead.target == EnemyEffectTarget.allies) {
      return SupportRules.othersOf(enemy, board).isEmpty
          ? null
          : l10n.intentAllOthers;
    }
    final id = enemy.intentTargetId;
    if (id == null) return null;
    final target = board.where((e) => e.id == id).firstOrNull;
    if (target == null || target.stats.currentPv <= 0) return null;
    return target.data.getName(l10n.localeName);
  }

  /// Ce qu'une faute coûtera à [enemy] tant que sa loi court, si son intention
  /// annoncée ne pèse pas elle-même les fautes : le premier coup de sa phase qui
  /// les pèse, au prix de la phase et à l'échelle. Nul sans loi, ou si rien ne
  /// les pèse.
  static FaultCost? faultCostOf(EnemyInstance enemy, AppLocalizations l10n) {
    bool weighs(EnemyEffect effect) => effect.perFault != null;
    if (enemy.forbiddenType == null ||
        enemy.effectiveIntent!.effects.any(weighs)) {
      return null;
    }
    for (final intent in enemy.currentIntents) {
      final blow = intent.effects.where(weighs).firstOrNull;
      if (blow == null) continue;
      return (
        name: bareName(l10n, intent),
        value: enemy.effectiveEffect(blow).perFault!.at(enemy.phaseIndex),
      );
    }
    return null;
  }

  /// La phrase de l'infobulle d'une intention, sous son libellé complet,
  /// choisie sur le genre de son premier effet (B10), ou, avec un complément,
  /// sur le genre de celui-ci. [skippedState] est le nom de l'état rompu d'un
  /// ennemi qui ne fera rien ce tour : sa phrase remplace l'explication de
  /// l'intention. [statusName] nomme le statut ou la charge d'un complément ;
  /// `l10n.statusName` par défaut. [summon], lu par [summonOf], est exigé
  /// pour une invocation, [hatchling], lu par [hatchlingOf], pour un compte à
  /// rebours. [targetName], lu par [targetNameOf], nomme la cible d'un soutien,
  /// d'un Festin ou d'une aide à tous les autres ; nul, la phrase est
  /// celle sans cible, et [noPreyBlow], lu par
  /// [noPreyBlowOf], suit le Festin. [cancelled] : le coup ne partira pas, sa
  /// phrase remplacée. Toute autre phrase finit par [finished], qui lit
  /// [burial], [coins], les pièces du lanceur, et [faults], ses fautes comptées.
  /// L'abri, la loi et [faultCost], lu par [faultCostOf], se disent après elles
  /// toutes ([withStanding]).
  static String explanation(
    AppLocalizations l10n, {
    required EnemyIntent? intent,
    required String enemyName,
    String? skippedState,
    bool cancelled = false,
    String Function(String id)? statusName,
    SummonLine? summon,
    HatchlingLine? hatchling,
    String? targetName,
    NoPreyBlow? noPreyBlow,
    Burial burial = Burial.marked,
    int coins = 0,
    int faults = 0,
    FaultCost? faultCost,
  }) {
    if (intent == null) return l10n.intentWaitingExplanation(enemyName);
    final lead = intent.lead;
    return withStanding(
      l10n,
      intent,
      switch (skippedState) {
        final state? => l10n.intentSkipped(state),
        _ when cancelled => l10n.intentCancelled,
        _ when lead.isCountdown => hatchSentence(l10n, lead, hatchling!),
        _ when lead.isDevour => devourSentence(l10n, targetName, noPreyBlow),
        _ when intent.isReflection => reflectSentence(l10n, intent),
        _ => finished(
            l10n,
            intent,
            _explanation(
              l10n,
              intent,
              enemyName,
              statusName,
              summon,
              targetName,
            ),
            burial: burial,
            coins: coins,
            faults: faults,
            statusName: statusName,
          ),
      },
      faultCost: faultCost,
    );
  }

  /// La phrase [sentence] de [intent], puis ce qu'elle fait tant qu'elle est
  /// annoncée, même gelée ou annulée : l'abri où elle met son porteur (biomes,
  /// vague 3, M64), sa loi (vague 4, F10), et ce qu'y coûtera une faute,
  /// [faultCost]. La même dans l'infobulle et la fiche.
  static String withStanding(
    AppLocalizations l10n,
    EnemyIntent intent,
    String sentence, {
    FaultCost? faultCost,
  }) {
    final standing = [
      if (intent.shelter) l10n.shelteredHint,
      if (intent.forbids case final type?) '${law(l10n, type)}.',
      if (faultCost case (:final name, :final value))
        l10n.intentFaultCost(name, value),
    ];
    if (standing.isEmpty) return sentence;
    // Celle d'un tour perdu s'écrit sans point final.
    final closed = sentence.endsWith('.') ? sentence : '$sentence.';
    return [closed, ...standing].join(' ');
  }

  /// La loi qui interdit [type] (biomes, vague 4, F10), sans point final.
  static String law(AppLocalizations l10n, CardType type) => switch (type) {
        CardType.attack => l10n.lawAttacks,
        CardType.skill => l10n.lawSkills,
        CardType.power || CardType.status => throw ArgumentError.value(
            type,
            'type',
            "aucune loi n'interdit ce type",
          ),
      };

  /// Ce que gagne qui signe un Contrat (biomes, vague 4, F15), sans point final.
  static String contractGain(AppLocalizations l10n, ContractGain gain) =>
      switch (gain.kind) {
        ContractGainKind.might => l10n.contractGainMight(gain.value),
        ContractGainKind.mana => l10n.contractGainMana(gain.value),
        ContractGainKind.hits => l10n.contractGainHits(gain.value),
        ContractGainKind.heal => l10n.contractGainHeal(gain.value),
      };

  /// [gain] tel que l'écrit la carte d'un Contrat que signerait [signer] : un
  /// soin y est en PV rendus.
  static String contractCardGain(
    AppLocalizations l10n,
    ContractGain gain,
    EntityStats signer,
  ) =>
      gain.kind == ContractGainKind.heal
          ? l10n.contractHpGain(ContractRules.healOf(signer, gain.value))
          : contractGain(l10n, gain);

  /// [gain] tel que l'écrit la feuille d'un Contrat qu'a signé [signer] : son
  /// chiffre, que l'image dit de quoi.
  static String contractSheetGain(
    AppLocalizations l10n,
    ContractGain gain,
    EntityStats signer,
  ) =>
      switch (gain.kind) {
        ContractGainKind.might || ContractGainKind.mana => '+${gain.value}',
        ContractGainKind.heal =>
          '+${ContractRules.healOf(signer, gain.value)}',
        ContractGainKind.hits => l10n.contractGainHits(gain.value),
      };

  /// La phrase d'un compte à rebours, la même dans l'infobulle et la fiche :
  /// les tours qui restent et celui qui sortira.
  static String hatchSentence(
    AppLocalizations l10n,
    EnemyEffect lead,
    HatchlingLine hatchling,
  ) =>
      l10n.intentHatchSentence(
        lead.effect.value,
        hatchling.gender,
        hatchling.name,
        hatchling.hp,
        hatchling.attack,
      );

  /// La phrase d'un Festin, la même dans l'infobulle et la fiche : qui il
  /// dévorera, puis [noPreyBlow], le coup joué sans petit ; sans proie, le tour
  /// perdu, puis ce coup au suivant.
  static String devourSentence(
    AppLocalizations l10n,
    String? targetName,
    NoPreyBlow? noPreyBlow,
  ) {
    if (targetName != null) {
      return [
        l10n.intentDevourSentence(targetName),
        if (noPreyBlow case (:final name, :final damage, :final total))
          l10n.intentNoPreyBlow(name, damage, total),
      ].join(' ');
    }
    return noPreyBlow == null
        ? l10n.intentNoPreySentence
        : l10n.intentPreyLostBlow(
            noPreyBlow.name,
            noPreyBlow.damage,
            noPreyBlow.total,
          );
  }

  /// La phrase d'un reflet, la même dans l'infobulle et la fiche (biomes, vague
  /// 5, V8) : ce qu'il renvoie, geste par geste, ou qu'il ne fait qu'observer.
  static String reflectSentence(AppLocalizations l10n, EnemyIntent intent) {
    if (intent.lead.isReflect) return l10n.intentReflectEmpty;
    return l10n.intentReflectSentence(
      [
        for (final EnemyEffect(:effect) in intent.shown)
          switch (effect.type) {
            'damage' => l10n.intentReflectBlows(effect.hits, effect.value),
            'armor' => l10n.intentReflectArmor(effect.value),
            _ => l10n.intentReflectMight(effect.value),
          },
      ].join(' ${l10n.listJoinAnd} '),
    );
  }

  /// La phrase d'une intention connue, d'un ennemi qui agit, avant [finished].
  static String _explanation(
    AppLocalizations l10n,
    EnemyIntent intent,
    String enemyName,
    String Function(String id)? statusName,
    SummonLine? summon,
    String? targetName,
  ) {
    final value = intent.lead.effect.value;
    if (intent.effects.length == 3) {
      final second = intent.effects[1].effect;
      final third = intent.effects[2].effect;
      final name = statusName ?? l10n.statusName;
      return l10n.intentAttackAfflictTwiceExplanation(
        enemyName,
        value,
        second.value,
        name(second.statusId!),
        third.value,
        name(third.statusId!),
      );
    }
    if (intent.effects.length == 2) {
      final follow = intent.effects[1];
      final amount = follow.effect.value;
      return switch (IntentFollow.of(follow)) {
        IntentFollow.afflict => l10n.intentAttackAfflictExplanation(
            enemyName,
            value,
            amount,
            (statusName ?? l10n.statusName)(follow.effect.statusId!),
          ),
        IntentFollow.drain =>
          l10n.intentAttackDrainExplanation(enemyName, value, amount),
        IntentFollow.steal =>
          l10n.intentAttackStealExplanation(enemyName, value, amount),
        IntentFollow.cover =>
          l10n.intentAttackCoverExplanation(enemyName, value, amount),
        // [finished] dit l'enterrement, le sac qui crève et le vol de carte, en
        // phrase à part.
        IntentFollow.bury ||
        IntentFollow.burst ||
        IntentFollow.stealCard =>
          l10n.intentAttackExplanation(enemyName, value),
      };
    }
    final hits = intent.lead.effect.hits;
    return switch (IntentKind.of(intent.lead)) {
      IntentKind.quickAttack ||
      IntentKind.attack ||
      IntentKind.heavyAttack ||
      IntentKind.devastatingAttack ||
      IntentKind.piercingAttack =>
        hits > 1
            ? l10n.intentMultiAttackExplanation(enemyName, value, hits)
            : l10n.intentAttackExplanation(enemyName, value),
      IntentKind.defend when intent.lead.target.isOthers => targetName == null
          ? l10n.intentNoAllyExplanation(enemyName)
          : l10n.intentGiveArmorExplanation(enemyName, targetName, value),
      IntentKind.defend => l10n.intentDefendExplanation(enemyName, value),
      IntentKind.buff when intent.lead.target.isOthers =>
        targetName == null
            ? l10n.intentNoAllyExplanation(enemyName)
            : l10n.intentGiveMightExplanation(enemyName, targetName, value),
      IntentKind.buff => l10n.intentBuffExplanation(enemyName, value),
      IntentKind.breakArmor =>
        l10n.intentBreakArmorExplanation(enemyName, value),
      IntentKind.summon => l10n.intentSummonExplanation(
          enemyName,
          summon!.name,
          summon.current,
          summon.max,
          value,
          summon.gender,
        ),
      IntentKind.heal when intent.lead.target == EnemyEffectTarget.self =>
        l10n.intentHealSelfExplanation(enemyName, value),
      // Sans cible, la phrase de B268.
      IntentKind.heal => targetName == null
          ? l10n.intentNoAllyExplanation(enemyName)
          : l10n.intentHealExplanation(enemyName, targetName, value),
      IntentKind.windUp => hits > 1
          ? l10n.intentMultiWindUpExplanation(enemyName, value, hits)
          : l10n.intentWindUpExplanation(enemyName, value),
      IntentKind.mark => l10n.intentMarkExplanation(
          enemyName,
          value,
          '${intent.lead.effect.duration!}',
        ),
      IntentKind.countdown ||
      IntentKind.devour ||
      IntentKind.reflect =>
        throw ArgumentError.value(
          intent,
          'intent',
          'sa phrase est `hatchSentence`, `devourSentence` ou '
              '`reflectSentence`',
        ),
    };
  }

  /// La phrase [sentence] de [intent], finie : ce qu'ignore un coup perçant
  /// ([pierced]), ce que chaque carte enterrée lui ajoute (biomes, vague 2,
  /// C42), chaque faute (vague 4, F12), ce que lui coûtera le héros innocent
  /// tant que [faults] est nul (F14), ce que les [coins] pièces du lanceur y
  /// pèsent (biomes, vague 3, M57), l'enterrement qui le suit, ou ce qui l'empêche, dit par [burial]
  /// (C8), le sac qui crève et l'or qu'il rend, la carte volée (vague 5, V9), puis, sur un coup qui en a
  /// besoin, ce qui l'annulerait (bestiaire, vague 10, A28). Lue par l'infobulle
  /// et la fiche.
  static String finished(
    AppLocalizations l10n,
    EnemyIntent intent,
    String sentence, {
    Burial burial = Burial.marked,
    int coins = 0,
    int faults = 0,
    String Function(String id)? statusName,
  }) =>
      [
        pierced(l10n, intent.lead, sentence),
        if (intent.lead.perBuried case final perBuried?)
          l10n.intentPerBuried(perBuried),
        // Le prix d'un coup effectif : un seul, celui de la phase.
        if (intent.lead.perFault case final price?)
          l10n.intentPerFault(price.at(0)),
        if (intent.innocent case final innocent? when faults == 0)
          l10n.intentInnocent(
            innocent.value,
            (statusName ?? l10n.statusName)(innocent.statusId),
          ),
        if (intent.lead.coinBonus(coins) case final bonus when bonus > 0)
          l10n.intentFromCoins(bonus),
        if (intent.effects.any((effect) => effect.isBury))
          switch (burial) {
            Burial.marked => l10n.intentThenBuries,
            Burial.pitFull => l10n.intentPitFull,
            Burial.noMark => l10n.intentNoMarkedCard,
          },
        if (coins > 0 && intent.effects.any((effect) => effect.isSackBurst))
          l10n.intentThenBursts(SackRules.returnedOnBurst(coins)),
        if (intent.stealsCard) l10n.intentThenStealsCard,
        ?switch (intent.needs) {
          null => null,
          IntentNeed.armor => l10n.intentNeedsArmor,
        },
      ].join(' ');

  /// La phrase [sentence] d'une intention dont [lead] est le premier effet :
  /// celle d'un coup perçant dit « …, en ignorant son armure. » (B197) — son
  /// point final ôté, la suite ajoutée, que le coup soit multiple ou suivi
  /// d'un complément ; toute autre, inchangée.
  static String pierced(
    AppLocalizations l10n,
    EnemyEffect lead,
    String sentence,
  ) {
    if (IntentKind.of(lead) != IntentKind.piercingAttack) return sentence;
    assert(sentence.endsWith('.'), "la phrase d'un coup finit par un point");
    return l10n.intentIgnoringArmor(
      sentence.substring(0, sentence.length - 1),
    );
  }

  /// Le nom de l'intention, sans valeur, titre de la fiche : celui du genre de
  /// son premier effet (B180). L'élan, et lui seul, prend le nom propre de
  /// l'intention, s'il y en a un (B286). Un reflet garde le sien, quoi qu'il
  /// renvoie (biomes, vague 5, V8).
  static String title(AppLocalizations l10n, EnemyIntent intent) =>
      _windUpName(l10n, intent) ??
      (intent.isReflection ? IntentKind.reflect : IntentKind.of(intent.lead))
          .title(l10n);

  /// Le nom propre de l'intention, ou celui de son genre : ce que cite une
  /// phrase qui n'en dit pas la valeur.
  static String bareName(AppLocalizations l10n, EnemyIntent intent) =>
      intent.nameOf(l10n.localeName) ?? title(l10n, intent);

  static String? _windUpName(AppLocalizations l10n, EnemyIntent intent) =>
      intent.lead.isWindUp ? intent.nameOf(l10n.localeName) : null;

  /// Le libellé de l'infobulle : le nom de l'intention ([title]), avec la
  /// valeur de son premier effet, et ses coups quand il en porte plusieurs ; un
  /// reflet, par son seul nom.
  static String label(AppLocalizations l10n, EnemyIntent? intent) {
    if (intent == null) return l10n.waitingIntents;
    if (intent.isReflection) return title(l10n, intent);
    final lead = intent.lead;
    final value = lead.effect.value;
    final hits = lead.effect.hits;
    if (hits > 1) return l10n.intentLabelHits(title(l10n, intent), value, hits);
    final name = _windUpName(l10n, intent);
    return name == null
        ? IntentKind.of(lead).label(l10n, value)
        : l10n.intentLabelValue(name, value);
  }
}
