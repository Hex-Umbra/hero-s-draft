import 'package:material_ui/material_ui.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';
import 'package:roguelike_card_game/ui/theme/app_colors.dart';
import 'card_data.dart';
import 'relic_data.dart';
import 'stat_rule.dart';
import '../enemy_intent.dart';
import '../might_target.dart';

extension CardRarityExtension on CardRarity {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case CardRarity.common:
        return l10n.rarityCommon;
      case CardRarity.uncommon:
        return l10n.rarityUncommon;
      case CardRarity.rare:
        return l10n.rarityRare;
      case CardRarity.epic:
        return l10n.rarityEpic;
      case CardRarity.legendary:
        return l10n.rarityLegendary;
    }
  }

  Color get color {
    switch (this) {
      case CardRarity.common:
        return AppColors.rarityCommon;
      case CardRarity.uncommon:
        return AppColors.rarityUncommon;
      case CardRarity.rare:
        return AppColors.rarityRare;
      case CardRarity.epic:
        return AppColors.rarityEpic;
      case CardRarity.legendary:
        return AppColors.rarityLegendary;
    }
  }
}

extension CardTargetExtension on CardTarget {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case CardTarget.singleEnemy:
        return l10n.targetSingleEnemy;
      case CardTarget.allEnemies:
        return l10n.targetAllEnemies;
      case CardTarget.self:
        return l10n.targetSelf;
      case CardTarget.none:
        return l10n.targetNone;
    }
  }
}

extension RelicRarityExtension on RelicRarity {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case RelicRarity.common:
        return l10n.rarityCommon;
      case RelicRarity.uncommon:
        return l10n.rarityUncommon;
      case RelicRarity.rare:
        return l10n.rarityRare;
      case RelicRarity.epic:
        return l10n.rarityEpic;
      case RelicRarity.legendary:
        return l10n.rarityLegendary;
    }
  }

  Color get color {
    switch (this) {
      case RelicRarity.common:
        return AppColors.rarityCommon;
      case RelicRarity.uncommon:
        return AppColors.rarityUncommon;
      case RelicRarity.rare:
        return AppColors.rarityRare;
      case RelicRarity.epic:
        return AppColors.rarityEpic;
      case RelicRarity.legendary:
        return AppColors.rarityLegendary;
    }
  }
}

extension IntentKindLabels on IntentKind {
  /// Le libellé avec sa valeur : « Attaque Lourde : 15 », « Défense : +6 »,
  /// « Buff Puissance : +2 » (spec P-05 vague 3, §6.2).
  String label(AppLocalizations l10n, int value) => switch (this) {
        IntentKind.quickAttack => l10n.intentQuickAttack(value),
        IntentKind.attack => l10n.intentAttack(value),
        IntentKind.heavyAttack => l10n.intentHeavyAttack(value),
        IntentKind.devastatingAttack => l10n.intentDevastatingAttack(value),
        IntentKind.piercingAttack => l10n.intentPiercingAttack(value),
        IntentKind.defend => l10n.intentDefend(value),
        IntentKind.buff => l10n.intentBuff(value),
        IntentKind.breakArmor => l10n.intentBreakArmor(value),
        IntentKind.summon => l10n.intentSummon(value),
        IntentKind.heal => l10n.intentHeal(value),
        IntentKind.countdown => l10n.intentCountdown(value),
        IntentKind.devour => l10n.intentDevour(value),
        IntentKind.windUp || IntentKind.mark =>
          l10n.intentLabelValue(title(l10n), value),
        IntentKind.reflect => title(l10n),
      };

  /// Le nom sans valeur, celui de la fiche.
  String title(AppLocalizations l10n) => switch (this) {
        IntentKind.quickAttack => l10n.intentNameQuickAttack,
        IntentKind.attack => l10n.intentNameAttack,
        IntentKind.heavyAttack => l10n.intentNameHeavyAttack,
        IntentKind.devastatingAttack => l10n.intentNameDevastatingAttack,
        IntentKind.piercingAttack => l10n.intentNamePiercingAttack,
        IntentKind.defend => l10n.intentNameDefend,
        IntentKind.buff => l10n.intentNameBuff,
        IntentKind.breakArmor => l10n.intentNameBreakArmor,
        IntentKind.summon => l10n.intentNameSummon,
        IntentKind.heal => l10n.intentNameHeal,
        IntentKind.windUp => l10n.intentNameWindUp,
        IntentKind.mark => l10n.intentNameMark,
        IntentKind.countdown => l10n.intentNameCountdown,
        IntentKind.devour => l10n.intentNameDevour,
        IntentKind.reflect => l10n.intentNameReflect,
      };
}

extension MightTargetsLabels on Set<MightTarget> {
  /// Ce que renforce la Puissance, en abrégé et dans l'ordre de [MightTarget],
  /// quel que soit l'ordre du `Set` : « Compétences · Altérations » (spec P-41,
  /// §7.4).
  String shortLabel(AppLocalizations l10n) => [
        for (final target in MightTarget.values)
          if (contains(target))
            switch (target) {
              MightTarget.attack => l10n.mightTargetAttackShort,
              MightTarget.skill => l10n.mightTargetSkillShort,
              MightTarget.alteration => l10n.mightTargetAlterationShort,
            },
      ].join(' · ');

  /// Ce que renforce la Puissance, en toutes lettres et dans l'ordre de
  /// [MightTarget] : « les dégâts de vos Compétences et vos altérations »
  /// (spec P-41, §7.4). Deux cibles jointes par « et », trois par une virgule
  /// puis « et ».
  String longLabel(AppLocalizations l10n) {
    final parts = [
      for (final target in MightTarget.values)
        if (contains(target))
          switch (target) {
            MightTarget.attack => l10n.mightTargetAttackLong,
            MightTarget.skill => l10n.mightTargetSkillLong,
            MightTarget.alteration => l10n.mightTargetAlterationLong,
          },
    ];
    if (parts.length < 2) return parts.join();
    final debut = parts.sublist(0, parts.length - 1).join(', ');
    return '$debut ${l10n.listJoinAnd} ${parts.last}';
  }

  /// La phrase que lit le joueur à la sélection du héros (spec P-41, §8.3).
  /// Générée depuis l'orientation, jamais écrite classe par classe : c'est la
  /// règle d'ADR-090.
  String sentence(AppLocalizations l10n) =>
      l10n.mightTargetsSentence(longLabel(l10n));
}

extension StatRuleLabel on StatRule {
  /// Le montant de l'exemple que la seconde phrase convertit : les
  /// « 6 Armure → 3 Puissance » de D37.
  static const int _ratioExampleAmount = 6;

  /// La règle en clair : « Son Armure devient de la Puissance pour un tour. »
  ///
  /// Quand son `ratio` diffère de 1, une seconde phrase dit le taux et un
  /// exemple : « Taux : 50%, arrondi à l'entier supérieur — 6 Armure →
  /// 3 Puissance. » L'exemple sort de [StatRule.convertedAmount], l'arithmétique
  /// même du moteur : il ne peut pas mentir sur elle (spec P-43 E0, A7, §5.1).
  ///
  /// Générée à partir de la règle, jamais écrite classe par classe
  /// (spec P-41, §8.3). Le `switch` est **exhaustif** sur le triplet
  /// (ressource, mode, cible) : ajouter une valeur à l'une des trois
  /// énumérations sans ses deux libellés ne compile plus.
  String describe(AppLocalizations l10n) {
    final percent = (ratio * 100).round();
    final converted = convertedAmount(_ratioExampleAmount);
    final (sentence, rate) = switch ((stat, mode, to)) {
      (RuleStat.armor, RuleMode.convert, RuleTarget.statusMight) => (
          l10n.statRuleConvertArmorToMight(duration),
          l10n.statRuleRatioArmor(percent, _ratioExampleAmount, converted),
        ),
      (RuleStat.mana, RuleMode.convert, RuleTarget.statusMight) => (
          l10n.statRuleConvertManaToMight(duration),
          l10n.statRuleRatioMana(percent, _ratioExampleAmount, converted),
        ),
    };
    return ratio == 1 ? sentence : '$sentence $rate';
  }

  /// Le titre court du panneau de démonstration du tutoriel : ce que la
  /// ressource devient, en majuscules comme les titres voisins.
  ///
  /// Même `switch` **exhaustif** sur le triplet (ressource, mode, cible) que
  /// [describe] : ajouter une valeur à l'une des trois énumérations sans son
  /// libellé ne compile plus.
  ///
  /// Seule la branche Armure est atteignable depuis l'unique appelant
  /// (`tutorial_armor_widget.dart`, sur `armorRules.first`, une liste déjà
  /// filtrée à `RuleStat.armor`) — pas aujourd'hui, et pas non plus le jour
  /// où une classe convertissant le Mana sera livrée, puisque ce filtre
  /// reste correct. La branche Mana existe quand même : le switch est
  /// exhaustif sur le triplet, pas seulement sur ce que ce panneau affiche.
  String shortTitle(AppLocalizations l10n) => switch ((stat, mode, to)) {
        (RuleStat.armor, RuleMode.convert, RuleTarget.statusMight) =>
          l10n.statRuleArmorToMightTitle,
        (RuleStat.mana, RuleMode.convert, RuleTarget.statusMight) =>
          l10n.statRuleManaToMightTitle,
      };
}
