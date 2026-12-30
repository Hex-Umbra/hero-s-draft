import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/charge_track.dart';
import '../../models/contract_ledger.dart';
import '../../models/data/charge_data.dart';
import '../../models/data/gesture_table.dart';
import '../../models/enemy_instance.dart';
import '../../models/enemy_trait.dart';
import '../../models/entity_stats.dart';
import '../../models/fallen_enemy.dart';
import '../../models/status_effect.dart';
import '../services/proportional_status.dart';
import 'charge_rules.dart';
import 'intent_texts.dart';
import 'mark_rules.dart';
import 'pack_rules.dart';
import 'rewind_pips.dart';

/// Le côté d'une carte où se tient une languette : les bonus à gauche, les
/// altérations et les charges à droite.
enum StatusSide { left, right }

/// Le ton d'une entrée : vert d'un bonus, rouge d'une altération, jaune de la
/// seule Foudre chargée (spec P-05, B14, B32) ; vert d'un trait, or du butin
/// (vague 4, B103) ; bleu de l'Armure d'un boss (vague 10, B309).
enum ReadoutTone { buff, debuff, charged, trait, loot, armor }

/// Une entrée de languette, écrite : ce que la languette montre au repos, ce
/// qu'elle déroule et ce que la fiche en dit (spec P-05, §4.3). Le côté n'est
/// pas un champ : [of] le dit par la liste qui porte l'entrée.
class StatusReadout {
  /// L'identité de l'entrée : le statut et sa source, ou la charge. Deux
  /// marques, qui ne fusionnent pas, portent la même.
  final String key;
  final String emoji;

  /// Ce que la languette montre au repos.
  final String restValue;
  final ReadoutTone tone;

  /// Le nom et la valeur de l'entrée, que la fiche écrit.
  final String title;

  /// Les tours restants, que la fiche écrit ; nul sans durée (99 ou charge).
  final int? turnsLeft;

  /// La ligne d'aide que la fiche écrit sous l'entrée : ce que fait le
  /// statut, ou la phrase courte de la charge ; nulle pour un statut sans
  /// phrase (le compteur d'un passif, un statut de relique) et pour une charge
  /// sur le héros.
  final String? hint;

  const StatusReadout({
    required this.key,
    required this.emoji,
    required this.restValue,
    required this.tone,
    required this.title,
    this.turnsLeft,
    this.hint,
  });

  /// Une durée de 99 est un statut qui ne s'use pas : ni durée, ni tours
  /// restants (B34).
  static const int _permanent = 99;

  /// Les entrées de [stats], rangées par côté : à gauche les statuts `buff` ;
  /// à droite les marques, la plus proche d'abord (bestiaire, vague 9, A29),
  /// les autres statuts `debuff` qui ne sont pas des charges, puis les lignes
  /// de charge. [counterId] est l'id du compteur du passif actif, nul pour un
  /// ennemi. [isHero] dit que le porteur est le héros : son Feu et son Poison
  /// frappent à la fin du tour ennemi (biomes, vague 3, M60).
  static ({List<StatusReadout> left, List<StatusReadout> right}) of(
    EntityStats stats,
    ChargeCatalog charges,
    AppLocalizations l10n,
    String locale, {
    String? counterId,
    bool isHero = false,
  }) {
    StatusReadout ofStatus(StatusEffect status) {
      final isBuff = status.type == StatusType.buff;
      final name = _nameOf(status, l10n, counterId);
      final turnsLeft = MarkRules.isMark(status)
          ? MarkRules.shownTurns(status)
          : status.duration;
      return StatusReadout(
        key: '${status.id}:${status.sourceId ?? ''}',
        emoji: statusEmoji(status.id),
        restValue: '${status.value}',
        tone: isBuff ? ReadoutTone.buff : ReadoutTone.debuff,
        title: isBuff
            ? l10n.tabBuff(name, status.value)
            : l10n.tabDebuff(name, status.value),
        turnsLeft: turnsLeft < _permanent ? turnsLeft : null,
        hint: switch (status.id) {
          'weakness' => l10n.statusWeaknessHint(
              ProportionalStatus.weakness.percentPerPoint,
              ProportionalStatus.weakness.maxPercent,
            ),
          'vulnerable' => l10n.statusVulnerableHint(
              ProportionalStatus.vulnerable.percentPerPoint,
              ProportionalStatus.vulnerable.maxPercent,
            ),
          'poison' => isHero
              ? l10n.statusPoisonHeroHint(status.value)
              : l10n.statusPoisonHint(status.value),
          'might' => l10n.statusMightHint(status.value),
          'might_regen' => l10n.statusMightRegenHint(status.value),
          'armor_regen' => l10n.statusArmorRegenHint(status.value),
          'mana_regen' => l10n.statusManaRegenHint(status.value),
          'hp_regen' => l10n.statusHpRegenHint(status.value),
          'mark' => l10n.statusMarkHint(status.value, '$turnsLeft'),
          _ => null,
        },
      );
    }

    return (
      left: [
        for (final status in stats.statuses)
          if (status.type == StatusType.buff) ofStatus(status),
      ],
      right: [
        for (final mark in MarkRules.byDeadline(stats)) ofStatus(mark),
        for (final status in stats.statuses)
          if (status.type == StatusType.debuff &&
              !MarkRules.isMark(status) &&
              !charges.isCharge(status.id))
            ofStatus(status),
        for (final line in ChargeRules.linesFor(stats))
          _ofCharge(
            line,
            stats.charges[line.chargeId],
            charges,
            l10n,
            locale,
            isHero: isHero,
          ),
      ],
    );
  }

  /// Le nom d'un statut : le compteur d'un passif, puis `statusName` pour les
  /// ids qu'il couvre, sinon le `name` de l'entrée.
  static String _nameOf(
    StatusEffect status,
    AppLocalizations l10n,
    String? counterId,
  ) {
    if (status.id == counterId) return l10n.statusPassiveCounter;
    final localized = l10n.statusName(status.id);
    return localized == status.id ? status.name : localized;
  }

  /// Une ligne de charge : « Gel 2/3 » sous le seuil, « Feu 5 », l'état rompu
  /// (« Gelé ») et, pour la Foudre chargée, ses points en jaune. Sa ligne
  /// d'aide est la phrase courte de la charge, selon la rupture en vigueur de
  /// [track] ; celle qui explose n'a pas de voisin à atteindre sur le héros.
  static StatusReadout _ofCharge(
    ChargeLine line,
    ChargeTrack? track,
    ChargeCatalog charges,
    AppLocalizations l10n,
    String locale, {
    required bool isHero,
  }) {
    final data = charges[line.chargeId];
    final name = data?.name(locale) ?? line.chargeId;
    final state = data?.brokenName(locale) ?? name;
    final key = 'charge:${line.chargeId}';
    final emoji = statusEmoji(line.chargeId);
    final hint = data?.summaryFor(locale, track?.rupture);

    if (line.kind == RuptureKind.explode) {
      return StatusReadout(
        key: key,
        emoji: emoji,
        hint: isHero ? l10n.chargeExplodeHeroHint : hint,
        restValue: '${line.points}',
        tone: ReadoutTone.debuff,
        title: l10n.tabChargeOpen(name, line.points),
      );
    }
    if (line.state == ChargeState.none) {
      return StatusReadout(
        key: key,
        emoji: emoji,
        hint: hint,
        restValue: '${line.points}/${line.threshold}',
        tone: ReadoutTone.debuff,
        title: l10n.tabChargePoints(name, line.points, line.threshold),
      );
    }
    return switch (line.kind) {
      RuptureKind.amplifyHits => StatusReadout(
          key: key,
          emoji: emoji,
          hint: hint,
          restValue: '${line.points}',
          tone: ReadoutTone.charged,
          title: l10n.tabChargeOpen(state, line.points),
        ),
      RuptureKind.weakenDealt => StatusReadout(
          key: key,
          emoji: emoji,
          hint: hint,
          restValue: state,
          tone: ReadoutTone.debuff,
          title: state,
        ),
      _ => StatusReadout(
          key: key,
          emoji: emoji,
          hint: hint,
          restValue: state,
          tone: ReadoutTone.debuff,
          title: state,
        ),
    };
  }

  /// Les entrées des traits de [enemy], dans l'ordre : une icône, sa chance
  /// à son rang ([EnemyInstance.rank]) en vert, et pour la riposte la dose
  /// qu'elle pose dans la phase où il est, à la valeur effective de l'instance (spec P-05 vague 7,
  /// A20), et son statut, nommé au catalogue ;
  /// pour la meute, la Puissance qu'elle lui donne et la phrase de son rôle,
  /// lues sur l'instance (spec P-05 vague 5, §6.3, §6.4, A23) ; pour le
  /// déterrement, son seuil à l'échelle ; pour le glas, les cartes de sa phase
  /// et les dégâts du coup (biomes, vague 2, C1) ; pour le sac, sa seule règle,
  /// son or étant au butin ([ofLoot]).
  static List<StatusReadout> ofTraits(
    EnemyInstance enemy,
    ChargeCatalog charges,
    AppLocalizations l10n,
    String locale,
  ) =>
      [
        for (final trait in enemy.data.traits)
          ?switch (trait) {
            // Son bouclier se dit quand il tient ([ofShelter]).
            GuardedTrait() => null,
            // Son acte se dit à côté de son intention ([ofRewind]).
            RewindTrait() => null,
            DodgeTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '💨',
                restValue: l10n.intentPercent(trait.chanceAt(enemy.rank)),
                tone: ReadoutTone.trait,
                title: l10n.traitDodgeTitle(trait.chanceAt(enemy.rank)),
                hint: l10n.traitDodgeHint(trait.chanceAt(enemy.rank)),
              ),
            RiposteTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '↩️',
                restValue: l10n.intentPercent(trait.chanceAt(enemy.rank)),
                tone: ReadoutTone.trait,
                title: l10n.traitRiposteTitle(trait.chanceAt(enemy.rank)),
                hint: l10n.traitRiposteHint(
                  trait.chanceAt(enemy.rank),
                  enemy
                      .effectiveEffect(
                        trait.effectsAt(enemy.phaseIndex).single,
                      )
                      .effect
                      .value,
                  statusOrChargeName(
                    trait.effects.single.effect.statusId!,
                    charges,
                    l10n,
                    locale,
                  ),
                ),
              ),
            PackTrait(:final value) => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '🐾',
                restValue: '+${enemy.auraMight}',
                tone: ReadoutTone.trait,
                title: l10n.traitPackTitle(enemy.auraMight),
                hint: switch (PackRules.roleOf(enemy)!) {
                  PackRole.leader => l10n.traitPackLeaderHint(
                      value,
                      enemy.livingSummons,
                      enemy.data.summon!.max,
                    ),
                  PackRole.member => l10n.traitPackMemberHint(value),
                  PackRole.orphan => l10n.traitPackOrphanHint,
                },
              ),
            UnearthTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '⛏️',
                restValue: '${enemy.unearthThreshold!}',
                tone: ReadoutTone.trait,
                title: l10n.traitUnearthTitle(enemy.unearthThreshold!),
                hint: l10n.traitUnearthHint(enemy.unearthThreshold!),
              ),
            TollTrait(:final effects) => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '🔔',
                restValue: '${trait.cardsAt(enemy.phaseIndex)}',
                tone: ReadoutTone.trait,
                title: l10n.traitTollTitle,
                hint: l10n.traitTollHint(
                  trait.cardsAt(enemy.phaseIndex),
                  enemy.effectiveEffect(effects.single).effect.value,
                ),
              ),
            SackTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '👝',
                restValue: '',
                tone: ReadoutTone.trait,
                title: l10n.traitSackTitle,
                hint: l10n.traitSackHint,
              ),
            ContractsTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '📜',
                restValue: '${enemy.contractDebt}',
                tone: ReadoutTone.trait,
                title: l10n.traitContractsTitle,
                hint: _contractsHint(enemy, l10n, locale),
              ),
            MirrorTrait() => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '🪞',
                restValue: '${trait.memoryAt(enemy.phaseIndex)}',
                tone: ReadoutTone.trait,
                title: l10n.traitMirrorTitle,
                hint: l10n.traitMirrorHint(
                  trait.memoryAt(enemy.phaseIndex),
                  enemy.reflectedValue(CardGesture.damage)!,
                  enemy.reflectedValue(CardGesture.armor)!,
                  enemy.reflectedValue(CardGesture.might)!,
                ),
              ),
            SeductionTrait(:final refusal, :final selfShare) => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '💕',
                restValue:
                    l10n.intentPercent(trait.chanceAt(enemy.phaseIndex)),
                tone: ReadoutTone.trait,
                title: l10n.traitSeductionTitle,
                hint: l10n.traitSeductionHint(
                  trait.chanceAt(enemy.phaseIndex),
                  refusal,
                  selfShare,
                ),
              ),
            CrossingTrait(:final fare) => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '🛶',
                restValue: '${enemy.turnsToShore!}',
                tone: ReadoutTone.trait,
                title: l10n.traitCrossingTitle,
                hint: l10n.traitCrossingHint(
                  enemy.turnsToShore!,
                  IntentTexts.bareName(l10n, enemy.effectiveLanding!),
                  IntentTexts.compactValue(enemy.effectiveLanding!.lead, l10n),
                  fare,
                ),
              ),
            TheftTrait(:final gestures) => StatusReadout(
                key: 'trait:${trait.kind.name}',
                emoji: '✋',
                restValue: '',
                tone: ReadoutTone.trait,
                title: l10n.traitTheftTitle,
                hint: l10n.traitTheftHint(
                  enemy.gestureValue(CardGesture.damage, gestures),
                  enemy.gestureValue(CardGesture.armor, gestures),
                  enemy.gestureValue(CardGesture.might, gestures),
                ),
              ),
          },
      ];

  /// La règle des Contrats, puis où ils en sont (biomes, vague 4, F27) : celui
  /// qui est tendu, ceux du héros et sa dette, ceux du porteur.
  static String _contractsHint(
    EnemyInstance enemy,
    AppLocalizations l10n,
    String locale,
  ) {
    final ledger = enemy.ledger;
    String names(ContractParty party) => [
          for (final (:contract, :count) in ledger.groupsOf(party))
            '${contract.nameOf(locale)}${count > 1 ? ' ×$count' : ''}',
        ].join(', ');
    return [
      l10n.traitContractsHint(enemy.contractDebt),
      if (ledger.offer case final offer?)
        l10n.traitContractsOffer(
          offer.nameOf(locale),
          IntentTexts.contractGain(l10n, offer.hero),
          IntentTexts.contractGain(l10n, offer.bearer),
        ),
      if (ledger.countOf(ContractParty.hero) > 0)
        l10n.traitContractsOwed(names(ContractParty.hero), enemy.owedDebt),
      if (ledger.countOf(ContractParty.bearer) > 0)
        l10n.traitContractsHeld(names(ContractParty.bearer)),
    ].join(' ');
  }

  /// L'entrée d'un invoqué, orphelin compris, que la fiche seule écrit après
  /// ses traits (spec §6.4, A25) : vide pour un ennemi libre.
  static List<StatusReadout> ofSummoned(
    EnemyInstance enemy,
    AppLocalizations l10n,
  ) =>
      [
        if (enemy.summonerId != null)
          StatusReadout(
            key: 'summoned',
            emoji: '🔗',
            restValue: '',
            tone: ReadoutTone.trait,
            title: l10n.sheetSummonedTitle,
            hint: l10n.sheetSummonedHint,
          ),
      ];

  /// Ce que la fiche seule dit d'un ennemi qui tombe en pièces (biomes, vague 2,
  /// C43) : sa chute et ses pièces, puis, relevé, que la prochaine est la
  /// dernière et l'Armure qu'il reprend ; vide pour tout autre.
  static List<StatusReadout> ofCollapse(
    EnemyInstance enemy,
    AppLocalizations l10n,
    String locale,
  ) {
    final collapse = enemy.data.collapse;
    if (collapse == null) return const [];
    return [
      StatusReadout(
        key: 'collapse',
        emoji: _boneEmoji,
        restValue: '',
        tone: ReadoutTone.trait,
        title: enemy.hasRisen ? l10n.risenTitle : l10n.collapseTitle,
        hint: enemy.hasRisen
            ? [
                l10n.risenHint,
                if (enemy.standingArmor > 0)
                  l10n.risenArmorHint(enemy.standingArmor),
              ].join(' ')
            : l10n.collapseHint(
                [
                  for (final piece in collapse.pieces)
                    enemy.data.entrants[piece.enemyId]!.getName(locale),
                ].join(', '),
                collapse.afterTurns,
                collapse.share,
              ),
      ),
    ];
  }

  /// Ce que briser la pièce [pieceId] coûte à [fallen], que sa fiche écrit à la
  /// place d'« Invoqué » (C44).
  static StatusReadout ofPiece(
    String pieceId,
    FallenEnemy fallen,
    AppLocalizations l10n,
  ) {
    final piece = fallen.pieces[pieceId]!;
    final enemy = fallen.enemy;
    return StatusReadout(
      key: 'piece',
      emoji: _boneEmoji,
      restValue: '',
      tone: ReadoutTone.trait,
      title: l10n.pieceTitle,
      hint: [
        if (piece.brokenShare case final share?)
          l10n.pieceShareHint(share, enemy.data.collapse!.share),
        if (piece.armor != null)
          l10n.pieceArmorHint(piece.armorAt(enemy.hpCoefficient)),
        if (piece.brokenAttack case final percent?)
          l10n.pieceAttackHint(percent),
      ].join(' '),
    );
  }

  static const String _boneEmoji = '🦴';

  /// L'icône de la phase où [enemy] est passé (bestiaire, vague 6, B188,
  /// B196) : son émoji, sans valeur, titré de son état (« En rage ») ; nulle
  /// dans sa première phase, ou dans une phase muette (vague 10, A37).
  /// `statusIcons` la range après les traits.
  static StatusReadout? ofPhase(EnemyInstance enemy, String locale) {
    if (enemy.phaseIndex == 0) return null;
    final phase = enemy.data.phases[enemy.phaseIndex - 1];
    final icon = phase.icon;
    if (icon == null) return null;
    return StatusReadout(
      key: 'phase',
      emoji: icon,
      restValue: '',
      tone: ReadoutTone.trait,
      title: phase.stateOf(locale),
    );
  }

  /// Le butin d'un ennemi, l'or qu'il a volé : vide à 0. [returned] : il porte
  /// un sac, et sa mort le rend au héros (biomes, vague 3, M57).
  static List<StatusReadout> ofLoot(
    int loot,
    AppLocalizations l10n, {
    bool returned = false,
  }) =>
      [
        if (loot > 0)
          StatusReadout(
            key: 'loot',
            emoji: '💰',
            restValue: '$loot',
            tone: ReadoutTone.loot,
            title: l10n.lootTitle(loot),
            hint: returned ? l10n.lootReturnedHint : l10n.lootHint,
          ),
      ];

  /// L'abri où est [enemy], par son intention annoncée ou par ceux qui le gardent
  /// (biomes, vague 3, M64 ; vague 6, W15), chacun ses mots : la garde ne tombe
  /// pas à la fin de son tour. Nul hors de l'abri.
  static StatusReadout? ofShelter(EnemyInstance enemy, AppLocalizations l10n) =>
      enemy.isSheltered
          ? StatusReadout(
              key: 'shelter',
              emoji: '🔒',
              restValue: '',
              tone: ReadoutTone.buff,
              title: enemy.isGuarded
                  ? l10n.guarded(enemy.data.genderFr)
                  : l10n.sheltered,
              hint: enemy.isGuarded ? l10n.guardedHint : l10n.shelteredHint,
            )
          : null;

  /// L'acte annoncé du Recommencement de [enemy] (biomes, vague 6, W21) ; nul
  /// sans acte.
  static StatusReadout? ofRewind(EnemyInstance enemy, AppLocalizations l10n) {
    final act = enemy.rewind.act;
    if (act == null) return null;
    final (:title, :hint) = RewindPips.textsOf(act, l10n);
    return StatusReadout(
      key: 'rewind',
      emoji: '⏪',
      restValue: '',
      tone: ReadoutTone.buff,
      title: title,
      hint: hint,
    );
  }

  /// L'Armure d'un boss, que sa barre range parmi ses statuts (vague 10, A33,
  /// B309) ; nulle à 0.
  static StatusReadout? ofArmor(int armor, AppLocalizations l10n) => armor <= 0
      ? null
      : StatusReadout(
          key: 'armor',
          emoji: '🛡️',
          restValue: '$armor',
          tone: ReadoutTone.armor,
          title: l10n.sheetArmor(armor),
        );

  static Color toneColor(ReadoutTone tone) => switch (tone) {
        ReadoutTone.buff || ReadoutTone.trait => const Color(0xFF69F0AE),
        ReadoutTone.debuff => const Color(0xFFFF5252),
        ReadoutTone.charged => Colors.yellowAccent,
        ReadoutTone.loot => const Color(0xFFFFD54F),
        ReadoutTone.armor => Colors.lightBlueAccent,
      };
}

/// Le nom d'un statut ou d'une charge : celui du catalogue des charges, sinon
/// `statusName`.
String statusOrChargeName(
  String id,
  ChargeCatalog charges,
  AppLocalizations l10n,
  String locale,
) =>
    charges[id]?.name(locale) ?? l10n.statusName(id);

/// L'emoji d'un statut ou d'une charge, par son id.
String statusEmoji(String id) {
  switch (id) {
    case 'poison':
      return '🧪';
    case 'might':
      return '⚡';
    case 'weakness':
      return '🥀';
    case 'vulnerable':
      return '🎯';
    case 'might_regen':
      return '✊';
    case 'armor_regen':
      return '🛡️';
    case 'mana_regen':
      return '💎';
    case 'hp_regen':
      return '💖';
    case 'lifesteal':
      return '🧛';
    case 'mark':
      return '💀';
    case 'burn':
      return '🔥';
    case 'freeze':
      return '❄️';
    case 'shock':
      return '⚡';
    default:
      return '✨';
  }
}
