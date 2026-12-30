import 'dart:math' as math;
import 'dart:ui';

import '../../../game/systems/enemy_trait_rules.dart';
import '../../../game/systems/intent_texts.dart';
import '../../../game/systems/mechanism_pips.dart';
import '../../../game/systems/phase_rules.dart';
import '../../../game/systems/pit_rules.dart';
import '../../../game/systems/sack_rules.dart';
import '../../../game/systems/status_readout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/charge_data.dart';
import '../../../models/data/enemy_phase_data.dart';
import '../../../models/data/target_selector.dart';
import '../../../models/enemy_instance.dart';
import '../../../models/enemy_intent.dart';
import '../../../models/fallen_enemy.dart';

/// Une ligne d'une section de la fiche : « {émoji} {titre} », suivi des tours
/// restants, et sa ligne d'aide dessous (spec P-05, §4.4).
class SheetEntry {
  final String text;
  final String? hint;

  const SheetEntry({required this.text, this.hint});

  factory SheetEntry.of(StatusReadout readout, AppLocalizations l10n) {
    final turns = readout.turnsLeft;
    return SheetEntry(
      text: '${readout.emoji} ${readout.title}'
          '${turns == null ? '' : ' · ${l10n.sheetTurnsLeft(turns)}'}',
      hint: readout.hint,
    );
  }
}

/// Ce que la fiche d'un ennemi écrit, calculé sans écran : le widget n'a plus
/// qu'à le dessiner.
class EnemySheetView {
  final String title;
  final int currentPv;
  final int maxPv;
  final String armor;
  final String might;
  final List<IntentPip> pips;
  final String intentName;
  final String intentSentence;

  /// La règle d'un ennemi qui choisit son intention, sous sa phrase (A29,
  /// B180), sur la liste de sa phase ; nulle en cycle.
  final String? intentRule;

  /// Les lignes de phase, sous la règle (bestiaire, vague 6, B188, A19) :
  /// celle de la phase en cours s'il y en a une, puis celle de la suivante ;
  /// vide pour un ennemi sans phase.
  final List<String> phaseLines;

  /// Les fractions de PV max où l'encoche se marque sur la barre de la
  /// fiche : les seuils encore devant l'ennemi (B194).
  final List<double> notches;
  final List<SheetEntry> traits;
  final List<SheetEntry> bonuses;
  final List<SheetEntry> alterations;

  const EnemySheetView({
    required this.title,
    required this.currentPv,
    required this.maxPv,
    required this.armor,
    required this.might,
    required this.pips,
    required this.intentName,
    required this.intentSentence,
    this.intentRule,
    this.phaseLines = const [],
    this.notches = const [],
    required this.traits,
    required this.bonuses,
    required this.alterations,
  });

  /// La fiche de [enemy] ; [board] est le plateau que le rendu lit, où le nom
  /// de la cible d'un soutien se cherche (A23) ; [burial], ce que dit l'annonce
  /// d'un enterrement (biomes, vague 2, C8) ; [owner], celui dont [enemy] tient
  /// la place : la pièce d'un ennemi tombé n'agit pas (C44), le membre d'un
  /// ennemi fait de parties se lit comme tout autre ennemi (vague 4, F4).
  static EnemySheetView of(
    EnemyInstance enemy, {
    required Iterable<EnemyInstance> board,
    required ChargeCatalog charges,
    required AppLocalizations l10n,
    required String locale,
    Burial burial = Burial.marked,
    DividedEnemy? owner,
  }) {
    final stats = enemy.stats;
    final intent = enemy.effectiveIntent;
    final skippingCharge = enemy.skippingCharge;
    final readouts = StatusReadout.of(stats, charges, l10n, locale);
    final sentence = switch (intent) {
      _ when owner is FallenEnemy => l10n.sheetIntentNone,
      _ when enemy.isStunned => l10n.stunnedHint,
      null => l10n.sheetIntentWaiting,
      _ when skippingCharge != null => l10n.intentSkipped(
          charges[skippingCharge]?.brokenName(locale) ?? ''),
      _ when enemy.isCancelled => l10n.intentCancelled,
      _ when intent.lead.isCountdown => IntentTexts.hatchSentence(
          l10n,
          intent.lead,
          IntentTexts.hatchlingOf(enemy, locale)!,
        ),
      _ when intent.lead.isDevour => IntentTexts.devourSentence(
          l10n,
          IntentTexts.targetNameOf(enemy, board, l10n),
          IntentTexts.noPreyBlowOf(enemy, l10n),
        ),
      _ when intent.isReflection => IntentTexts.reflectSentence(l10n, intent),
      _ => IntentTexts.finished(
          l10n,
          intent,
          _sentence(
            intent,
            l10n,
            (id) => statusOrChargeName(id, charges, l10n, locale),
            IntentTexts.summonOf(enemy, locale),
            IntentTexts.targetNameOf(enemy, board, l10n),
          ),
          burial: burial,
          coins: enemy.loot,
          faults: enemy.faults,
          statusName: (id) => statusOrChargeName(id, charges, l10n, locale),
        ),
    };

    return EnemySheetView(
      title: enemy.data.getName(locale).toUpperCase(),
      currentPv: stats.currentPv,
      maxPv: stats.maxPv,
      armor: l10n.sheetArmor(stats.armure),
      might: l10n.sheetMight(enemy.effectiveMight),
      pips: owner is FallenEnemy
          ? const []
          : [
              ...IntentPips.of(
                intent,
                skipped: enemy.losesAction,
                l10n: l10n,
                burial: burial,
                stunned: enemy.isStunned ? enemy.data : null,
              ),
              ...MechanismPips.of(enemy, l10n),
            ],
      intentName: enemy.isStunned
          ? l10n.stunned(enemy.data.genderFr)
          : intent == null
              ? ''
              : IntentTexts.title(l10n, intent),
      intentSentence: intent == null || enemy.isStunned
          ? sentence
          : IntentTexts.withStanding(
              l10n,
              intent,
              sentence,
              faultCost: IntentTexts.faultCostOf(enemy, l10n),
            ),
      intentRule: _rule(
        enemy,
        enemy.currentIntents,
        enemy.currentIntentMode,
        l10n,
        locale,
      ),
      phaseLines: _phaseLines(enemy, charges, l10n, locale),
      notches: PhaseRules.notchFractions(enemy),
      traits: [
        for (final entry in [
          ...StatusReadout.ofTraits(enemy, charges, l10n, locale),
          ...StatusReadout.ofCollapse(enemy, l10n, locale),
          if (owner is FallenEnemy)
            StatusReadout.ofPiece(enemy.id, owner, l10n)
          else if (owner == null)
            ...StatusReadout.ofSummoned(enemy, l10n),
        ])
          SheetEntry.of(entry, l10n),
      ],
      bonuses: [
        for (final entry in [
          ?StatusReadout.ofRewind(enemy, l10n),
          ?StatusReadout.ofShelter(enemy, l10n),
          ...readouts.left,
          ...StatusReadout.ofLoot(
            enemy.loot,
            l10n,
            returned: SackRules.bears(enemy),
          ),
        ])
          SheetEntry.of(entry, l10n),
      ],
      alterations: [
        for (final entry in readouts.right) SheetEntry.of(entry, l10n),
      ],
    );
  }

  /// La règle du choix d'intention de [enemy] dans la liste [intents], de
  /// mode [mode] (A29, B180, A20), chaque option à la valeur effective de
  /// l'instance : le tirage et ses chances, ou la condition d'invocation et
  /// son repli — à `max` 1, l'invoqué au singulier (B190, A24). Nulle en
  /// cycle, et sans pluriel de l'invoqué au-delà de 1, que le registre exige.
  static String? _rule(
    EnemyInstance enemy,
    List<EnemyIntent> intents,
    IntentMode mode,
    AppLocalizations l10n,
    String locale,
  ) {
    final data = enemy.data;
    switch (mode) {
      case IntentMode.cycle:
        return null;
      case IntentMode.weighted:
        final total = intents.fold(0, (sum, i) => sum + i.weight!);
        final options = [
          for (final (index, intent) in intents.indexed)
            index == 0
                ? l10n.intentRuleOptionFirst(
                    _label(enemy, intent, l10n, locale),
                    intent.weight!,
                    total,
                  )
                : l10n.intentRuleOption(
                    _label(enemy, intent, l10n, locale),
                    intent.weight!,
                    total,
                  ),
        ];
        return l10n.sheetIntentRuleWeighted(
          options.join(' ${l10n.intentRuleOr} '),
        );
      case IntentMode.conditional:
        if (intents.any((i) => i.when == IntentCondition.hasTarget)) {
          return _targetRule(enemy, intents, l10n, locale);
        }
        final summoned = data.summon?.enemy;
        final spec = data.summonSpec;
        if (summoned == null || spec == null) return null;
        final fallback = _label(enemy, intents.last, l10n, locale);
        if (spec.max == 1) {
          return l10n.sheetIntentRuleConditionalOne(
            summoned.getName(locale),
            fallback,
          );
        }
        final plural = summoned.pluralName(locale);
        if (plural == null) return null;
        return l10n.sheetIntentRuleConditional('${spec.max}', plural, fallback);
    }
  }

  /// La règle d'un soutien (A24) : une clause par intention sous `has_target`,
  /// tirée de son sélecteur, valeur effective et seuil de la donnée, jointes
  /// par « ; sinon, », puis le repli nommé (B180).
  static String _targetRule(
    EnemyInstance enemy,
    List<EnemyIntent> intents,
    AppLocalizations l10n,
    String locale,
  ) {
    final clauses = [
      for (final intent in intents)
        if (intent.when == IntentCondition.hasTarget)
          _clause(enemy, intent, l10n),
    ];
    return l10n.sheetIntentRuleTarget(
      clauses.reduce(
        (first, next) => l10n.sheetIntentRuleTargetNext(first, next),
      ),
      _label(enemy, intents.last, l10n, locale),
    );
  }

  /// La clause d'une intention vers un allié : ce qu'elle donne, à la valeur
  /// effective de [enemy], et qui elle vise d'après son sélecteur.
  static String _clause(
    EnemyInstance enemy,
    EnemyIntent intent,
    AppLocalizations l10n,
  ) {
    final effect = intent.effects.firstWhere(
      (e) => e.target == EnemyEffectTarget.ally,
    );
    final select = effect.select!;
    final target = switch (select.rule) {
      TargetRule.mostWounded => select.minLost == null
          ? l10n.sheetRuleTargetMostWounded
          : l10n.sheetRuleTargetMostWoundedMin(select.minLost!),
      TargetRule.strongest => l10n.sheetRuleTargetStrongest,
    };
    final value = enemy.effectiveEffect(effect).effect.value;
    return IntentKind.of(effect) == IntentKind.heal
        ? l10n.sheetRuleHeal(target)
        : l10n.sheetRuleMight(value, target);
  }

  /// Une option, à la valeur effective de [enemy] : son nom et sa valeur
  /// compacte si elle en porte un, sinon le libellé de son genre (B180) ; un
  /// Festin, dont le montant est celui de sa proie, et un reflet, celui des
  /// cartes du héros, se citent par leur seul nom.
  /// [next] est l'intention qui la suit dans sa liste, que lit un élan (vague
  /// 9, A5).
  static String _label(
    EnemyInstance enemy,
    EnemyIntent intent,
    AppLocalizations l10n,
    String locale, {
    EnemyIntent? next,
  }) {
    if (intent.lead.isDevour || intent.isReflection) {
      return IntentTexts.bareName(l10n, intent);
    }
    final effective = enemy.effectiveIntentOf(intent, next: next);
    final name = intent.nameOf(locale) ??
        (intent.lead.isWindUp ? IntentTexts.title(l10n, intent) : null);
    return name == null
        ? IntentTexts.label(l10n, effective)
        : '$name ${IntentTexts.compactValue(effective.lead, l10n)}';
  }

  /// Les lignes de phase de [enemy] (B188, A19 à A21) : dans une phase, « 💢
  /// En rage : … » ; puis, s'il en a une devant lui, la suivante seule,
  /// « Sous 50 % de ses PV, la rage : … » — une ligne par seuil : de deux phases
  /// sœurs, ce qui ouvre chacune, « Sous 50 % de ses PV : Festin s'il lui reste un
  /// petit, sinon Morsure furieuse. » (vague 10, A16, A39). Si elle coupe
  /// l'intention annoncée, ou change la dose de sa riposte, la ligne le dit
  /// (biomes, vague 3, M58, M59). Une phase muette n'en écrit pas (A37).
  static List<String> _phaseLines(
    EnemyInstance enemy,
    ChargeCatalog charges,
    AppLocalizations l10n,
    String locale,
  ) {
    final phases = enemy.data.phases;
    final index = enemy.phaseIndex;
    final next = PhaseRules.ahead(enemy).firstOrNull;
    final hasSister =
        next != null && phases[next - 1].when == PhaseCondition.hasMinion;
    final cuts = next != null &&
        phases[next - 1].cutsIntent &&
        (!hasSister || phases[next].cutsIntent);
    return [
      if (index > 0 && !phases[index - 1].isMute)
        l10n.sheetPhaseCurrent(
          phases[index - 1].icon!,
          phases[index - 1].stateOf(locale),
          _phaseIntents(enemy, index, l10n, locale),
        ),
      if (next != null && !phases[next - 1].isMute)
        [
          hasSister
              ? l10n.sheetPhaseSisters(
                  phases[next - 1].below,
                  _openingName(enemy, next, l10n),
                  _openingName(enemy, next + 1, l10n),
                )
              : l10n.sheetPhaseNext(
                  phases[next - 1].below,
                  phases[next - 1].nameOf(locale),
                  _phaseIntents(enemy, next, l10n, locale),
                ),
          if (cuts) l10n.sheetPhaseCuts,
          ?_nextRiposte(enemy, next, charges, l10n, locale),
        ].join(' '),
    ];
  }

  /// La dose de la riposte de [enemy] dans la phase [next] ; nulle si cette
  /// phase ne la change pas.
  static String? _nextRiposte(
    EnemyInstance enemy,
    int next,
    ChargeCatalog charges,
    AppLocalizations l10n,
    String locale,
  ) {
    final riposte = EnemyTraitRules.riposteOf(enemy);
    if (riposte == null) return null;
    int doseAt(int phase) => enemy
        .effectiveEffect(
          riposte.effectsAt(phase).single,
          share: enemy.data.shareAt(phase),
        )
        .effect
        .value;
    final dose = doseAt(next);
    if (dose == doseAt(enemy.phaseIndex)) return null;
    return l10n.sheetPhaseRiposte(
      dose,
      statusOrChargeName(
        riposte.effects.single.effect.statusId!,
        charges,
        l10n,
        locale,
      ),
    );
  }

  /// Le nom de ce que [enemy] joue en entrant dans la phase [phase].
  static String _openingName(
    EnemyInstance enemy,
    int phase,
    AppLocalizations l10n,
  ) =>
      IntentTexts.bareName(
        l10n,
        [...enemy.data.openingAt(phase), ...enemy.data.intentsAt(phase)].first,
      );

  /// La liste de la phase [phase] de [enemy], à la valeur effective qu'elle y
  /// aura, le prix des fautes compris (biomes, vague 4, F12) : son
  /// ouverture d'abord, tant qu'elle n'est pas jouée (vague 10, A39), puis le
  /// cycle, joint par « , puis », où une seule intention finit par « , à chaque
  /// tour » (A19) ; une liste tirée ou sous condition se lit par sa règle (A20),
  /// énumérée si elle n'en a pas, l'ouverture en phrase à part.
  static String _phaseIntents(
    EnemyInstance enemy,
    int phase,
    AppLocalizations l10n,
    String locale,
  ) {
    final written = enemy.data.openingAt(phase);
    final isPlayed = phase == enemy.phaseIndex &&
        enemy.intentStep >= written.length &&
        !written.contains(enemy.currentIntent);
    final opening = isPlayed ? const <EnemyIntent>[] : written;
    final intents = enemy.data.intentsAt(phase);
    final there = enemy.copyWith(phaseIndex: phase);
    final rule = _rule(
      there,
      intents,
      enemy.data.intentModeAt(phase),
      l10n,
      locale,
    );
    final inOrder = [...opening, ...intents];
    final labels = [
      for (final (index, intent) in inOrder.indexed)
        _label(
          there,
          intent,
          l10n,
          locale,
          next: inOrder.elementAtOrNull(index + 1),
        ),
    ];
    String joined(Iterable<String> labels) =>
        labels.join(', ${l10n.sheetPhaseThen} ');
    if (rule != null) {
      return [
        if (opening.isNotEmpty)
          l10n.sheetPhaseSequence(joined(labels.take(opening.length))),
        rule,
      ].join(' ');
    }
    return intents.length == 1
        ? l10n.sheetPhaseEveryTurn(joined(labels))
        : l10n.sheetPhaseSequence(joined(labels));
  }

  /// La phrase de la fiche, sur le genre du premier effet (B13), ou, avec un
  /// complément, sur le genre de celui-ci ; une invocation dit son compte,
  /// [summon], lu sur l'instance ; un soutien nomme sa cible, [targetName],
  /// ou dit la phrase sans cible. `IntentTexts.finished` la finit.
  static String _sentence(
    EnemyIntent intent,
    AppLocalizations l10n,
    String Function(String id) statusName,
    SummonLine? summon,
    String? targetName,
  ) {
    final value = intent.lead.effect.value;
    if (intent.effects.length == 3) {
      final second = intent.effects[1].effect;
      final third = intent.effects[2].effect;
      return l10n.sheetIntentAttackAfflictTwice(
        value,
        second.value,
        statusName(second.statusId!),
        third.value,
        statusName(third.statusId!),
      );
    }
    if (intent.effects.length == 2) {
      final follow = intent.effects[1];
      final amount = follow.effect.value;
      return switch (IntentFollow.of(follow)) {
        IntentFollow.afflict => l10n.sheetIntentAttackAfflict(
            value,
            amount,
            statusName(follow.effect.statusId!),
          ),
        IntentFollow.drain => l10n.sheetIntentAttackDrain(value, amount),
        IntentFollow.steal => l10n.sheetIntentAttackSteal(value, amount),
        IntentFollow.cover => l10n.sheetIntentAttackCover(value, amount),
        // `IntentTexts.finished` dit l'enterrement, le sac qui crève et le vol de
        // carte, en phrase à part.
        IntentFollow.bury ||
        IntentFollow.burst ||
        IntentFollow.stealCard =>
          l10n.sheetIntentAttack(value),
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
            ? l10n.sheetIntentMultiAttack(value, hits)
            : l10n.sheetIntentAttack(value),
      IntentKind.defend when intent.lead.target.isOthers => targetName == null
          ? l10n.sheetIntentNoAlly
          : l10n.sheetIntentGiveArmor(targetName, value),
      IntentKind.defend => l10n.sheetIntentDefend(value),
      IntentKind.buff when intent.lead.target.isOthers =>
        targetName == null
            ? l10n.sheetIntentNoAlly
            : l10n.sheetIntentGiveMight(targetName, value),
      IntentKind.buff => l10n.sheetIntentBuff(value),
      IntentKind.breakArmor => l10n.sheetIntentBreakArmor(value),
      IntentKind.summon =>
        l10n.sheetIntentSummon(
          summon!.name,
          summon.current,
          summon.max,
          summon.gender,
        ),
      IntentKind.heal when intent.lead.target == EnemyEffectTarget.self =>
        l10n.sheetIntentHealSelf(value),
      // Sans cible, la phrase de B268.
      IntentKind.heal => targetName == null
          ? l10n.sheetIntentNoAlly
          : l10n.sheetIntentHeal(targetName, value),
      IntentKind.windUp => hits > 1
          ? l10n.sheetIntentMultiWindUp(value, hits)
          : l10n.sheetIntentWindUp(value),
      IntentKind.mark =>
        l10n.sheetIntentMark(value, '${intent.lead.effect.duration!}'),
      IntentKind.countdown ||
      IntentKind.devour ||
      IntentKind.reflect =>
        throw ArgumentError.value(
          intent,
          'intent',
          'sa phrase est celle de `IntentTexts`',
        ),
    };
  }
}

/// L'endroit où la fiche se pose à côté de la carte agrandie (spec P-05, §4.6).
abstract final class SheetPlacement {
  /// Le coin haut gauche du cadre : à droite de [card] si le cadre tient, sinon
  /// à gauche, sinon du côté le plus large, borné à l'écran ; sur un écran plus
  /// étroit que le cadre et ses marges, à [margin]. Le haut est celui de
  /// [card], sans passer sous [margin].
  static Offset topLeftFor({
    required Rect card,
    required Size screen,
    double width = 310,
    double gap = 24,
    double margin = 16,
  }) {
    final rightEdge = screen.width - margin - width;
    final double left;
    if (card.right + gap + width <= screen.width - margin) {
      left = card.right + gap;
    } else if (card.left - gap - width >= margin) {
      left = card.left - gap - width;
    } else {
      final onLeft = card.left > screen.width - card.right;
      // `clamp` lèverait si le bord droit passait sous la marge.
      left = math.max(
        margin,
        math.min(onLeft ? card.left - gap - width : card.right + gap, rightEdge),
      );
    }
    return Offset(left, math.max(card.top, margin));
  }
}
