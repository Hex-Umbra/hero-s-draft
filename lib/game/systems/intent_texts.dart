import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/data/model_extensions.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_intent.dart';

/// Une pastille d'intention : son icône, sa couleur et sa valeur (spec P-05,
/// §4.2).
class IntentPip {
  /// Nulle sur la pastille de compte « +N » : elle n'a pas d'icône (B267).
  final IconData? icon;
  final Color color;
  final String value;

  /// La valeur est barrée : l'ennemi ne fait rien ce tour.
  final bool struck;

  /// La pastille d'attente d'une intention pas encore connue.
  final bool waiting;

  /// Un coup perçant : la pastille porte `PierceGlyph`, son icône propre, à
  /// la place de [icon], celle du palier de son total (A29).
  final bool pierce;

  const IntentPip({
    this.icon,
    required this.color,
    required this.value,
    required this.struck,
    required this.waiting,
    this.pierce = false,
  });

  /// La pastille de compte des effets que le plateau ne détaille pas (B244).
  bool get isCount => icon == null;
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

  /// Le nombre de pastilles d'effet montrées avant la pastille de compte.
  static const int shownEffects = 2;

  /// Une pastille par effet, dans l'ordre des effets (B6), les deux premières
  /// seulement ; au-delà, une pastille de compte « +N », N = effets − 2
  /// (A22). Sans intention, la pastille d'attente.
  static List<IntentPip> of(
    EnemyIntent? intent, {
    required bool skipped,
    required AppLocalizations l10n,
  }) {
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
    final extra = intent.effects.length - shownEffects;
    return [
      for (final effect in intent.effects.take(shownEffects))
        _pip(effect, skipped, l10n),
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
  /// A20) : une par soutien vivant qui le vise, dans l'ordre du plateau, à
  /// l'icône et à la couleur de la pastille de son effet vers un allié — grise
  /// si ce soutien ne jouera pas. Aucune sur une cible à 0 PV.
  static List<SupportMark> supportMarks(
    EnemyInstance target,
    Iterable<EnemyInstance> board,
  ) {
    if (target.stats.currentPv <= 0) return const [];
    return [
      for (final support in board)
        if (support.id != target.id &&
            support.intentTargetId == target.id &&
            support.stats.currentPv > 0)
          if (support.effectiveIntent?.effects
                  .where((e) => e.target == EnemyEffectTarget.ally)
                  .firstOrNull
              case final effect?)
            _look(effect, support.skipsAction),
    ];
  }

  static IntentPip _pip(
    EnemyEffect effect,
    bool skipped,
    AppLocalizations l10n,
  ) {
    final (:icon, :color) = _look(effect, skipped);
    return IntentPip(
      icon: icon,
      color: color,
      value: IntentTexts.compactValue(effect, l10n),
      struck: skipped,
      waiting: false,
      pierce: _kindOf(effect) == IntentKind.piercingAttack,
    );
  }

  /// Le genre de [effect] ; nul pour un complément.
  static IntentKind? _kindOf(EnemyEffect effect) =>
      effect.line!.role == CastableRole.follow ? null : IntentKind.of(effect);

  /// L'icône et la couleur de la pastille de [effect], grise si l'ennemi ne
  /// jouera pas ([skipped]).
  static ({IconData icon, Color color}) _look(
    EnemyEffect effect,
    bool skipped,
  ) {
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
    return (icon: icon, color: skipped ? Colors.white38 : color);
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
      };

  /// L'icône et la couleur du complément d'un coup : celles du statut ou de
  /// la charge qu'il pose, le cœur vert du vol de vie, la pièce du larcin
  /// (A15).
  static (IconData, Color) followVisuals(EnemyEffect effect) {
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
      _ => throw ArgumentError.value(
          key,
          'effect',
          "aucune pastille pour ce complément",
        ),
    };
  }
}

/// Les trois textes d'une intention : la valeur de sa pastille, la phrase et le
/// libellé de son infobulle.
abstract final class IntentTexts {
  /// La valeur affichée dans la pastille d'un effet : la valeur nue d'un
  /// complément (un pourcentage pour le vol de vie), les dégâts nus d'un
  /// `damage` ou du coup qu'un élan montre (« 3×2 » à plusieurs coups),
  /// l'Armure nue d'un `break_armor`, le montant nu d'une marque, les tours d'un
  /// compte à rebours, un gain signé pour tout autre effet.
  static String compactValue(EnemyEffect effect, AppLocalizations l10n) {
    final value = effect.effect.value;
    final hits = effect.effect.hits;
    if (hits > 1) return '$value×$hits';
    if (effect.line?.role == CastableRole.follow) {
      return effect.effect.type == 'lifesteal'
          ? l10n.intentPercent(value)
          : '$value';
    }
    return effect.isMark ||
            const ['damage', 'break_armor', 'wind_up', 'countdown']
                .contains(effect.effect.type)
        ? '$value'
        : '+$value';
  }

  /// L'invocation de [enemy], lue sur l'instance (spec P-05 vague 5, A23) :
  /// le nom de l'invoqué, ses invoqués vivants et leur plus grand nombre ;
  /// nulle s'il n'invoque pas.
  static ({String name, int current, int max})? summonOf(
    EnemyInstance enemy,
    String locale,
  ) {
    final link = enemy.data.summon;
    if (link == null) return null;
    return (
      name: link.enemy.getName(locale),
      current: enemy.livingSummons,
      max: link.max,
    );
  }

  /// Le nom de la cible que [enemy] a annoncée, lu sur le plateau [board] du
  /// rendu (A23, A27) : le nom nu de l'allié, dans [locale]. Nul sans cible,
  /// ou si elle est absente du plateau ou à 0 PV — la phrase est alors celle
  /// sans cible.
  static String? targetNameOf(
    EnemyInstance enemy,
    Iterable<EnemyInstance> board,
    String locale,
  ) {
    final id = enemy.intentTargetId;
    if (id == null) return null;
    final target = board.where((e) => e.id == id).firstOrNull;
    if (target == null || target.stats.currentPv <= 0) return null;
    return target.data.getName(locale);
  }

  /// La phrase de l'infobulle d'une intention, sous son libellé complet,
  /// choisie sur le genre de son premier effet (B10), ou, avec un complément,
  /// sur le genre de celui-ci. [skippedState] est le nom de l'état rompu d'un
  /// ennemi qui ne fera rien ce tour : sa phrase remplace l'explication de
  /// l'intention. [statusName] nomme le statut ou la charge d'un complément ;
  /// `l10n.statusName` par défaut. [summon], lu par [summonOf], est exigé
  /// pour une invocation. [targetName], lu par [targetNameOf], nomme la cible
  /// d'un soutien ; nul, la phrase est celle sans cible. Un coup perçant finit
  /// sa phrase par [pierced].
  static String explanation(
    AppLocalizations l10n, {
    required EnemyIntent? intent,
    required String enemyName,
    String? skippedState,
    String Function(String id)? statusName,
    ({String name, int current, int max})? summon,
    String? targetName,
  }) {
    if (intent == null) return l10n.intentWaitingExplanation(enemyName);
    if (skippedState != null) return l10n.intentSkipped(skippedState);
    return pierced(
      l10n,
      intent.lead,
      _explanation(l10n, intent, enemyName, statusName, summon, targetName),
    );
  }

  /// La phrase d'une intention connue, d'un ennemi qui agit, avant [pierced].
  static String _explanation(
    AppLocalizations l10n,
    EnemyIntent intent,
    String enemyName,
    String Function(String id)? statusName,
    ({String name, int current, int max})? summon,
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
      IntentKind.defend => l10n.intentDefendExplanation(enemyName, value),
      IntentKind.buff when intent.lead.target == EnemyEffectTarget.ally =>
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
      IntentKind.countdown =>
        l10n.intentCountdownExplanation(enemyName, value),
      IntentKind.devour => targetName == null
          ? l10n.intentNoPreyExplanation(enemyName)
          : l10n.intentDevourExplanation(enemyName, targetName, value),
    };
  }

  /// La phrase [sentence] d'une intention dont [lead] est le premier effet :
  /// celle d'un coup perçant dit « …, en ignorant son armure. » (B197) — son
  /// point final ôté, la suite ajoutée, que le coup soit multiple ou suivi
  /// d'un complément ; toute autre, inchangée. Lue par l'infobulle et la
  /// fiche.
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
  /// l'intention, s'il y en a un (B286).
  static String title(AppLocalizations l10n, EnemyIntent intent) =>
      _windUpName(l10n, intent) ?? IntentKind.of(intent.lead).title(l10n);

  static String? _windUpName(AppLocalizations l10n, EnemyIntent intent) =>
      intent.lead.isWindUp ? intent.nameOf(l10n.localeName) : null;

  /// Le libellé de l'infobulle : le nom de l'intention ([title]), avec la
  /// valeur de son premier effet, et ses coups quand il en porte plusieurs.
  static String label(AppLocalizations l10n, EnemyIntent? intent) {
    if (intent == null) return l10n.waitingIntents;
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
