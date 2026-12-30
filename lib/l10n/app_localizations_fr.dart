// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Hero\'s Draft';

  @override
  String get worldMap => 'Carte du Monde';

  @override
  String mapTitle(String place, int act) {
    return '$place — Acte $act';
  }

  @override
  String get shop => 'Boutique';

  @override
  String get youAreDead => 'VOUS ÊTES MORT';

  @override
  String get mainMenu => 'Menu Principal';

  @override
  String get changeClass => 'Changer de Classe';

  @override
  String get currentLevel => 'Niveau actuel';

  @override
  String get endTurn => 'Fin de Tour';

  @override
  String get drawPileLabel => 'Pioche';

  @override
  String get discardPileLabel => 'Défausse';

  @override
  String get pause => 'PAUSE';

  @override
  String get resumeCombat => 'Reprendre le Combat';

  @override
  String get playerTurn => 'TOUR JOUEUR';

  @override
  String get enemyTurn => 'TOUR ENNEMI';

  @override
  String get deckReshuffled => 'Défausse remélangée';

  @override
  String get notEnoughGold => 'Pas assez d\'or !';

  @override
  String purchased(String item) {
    return 'Acheté : $item';
  }

  @override
  String get healApplied => 'Soin appliqué !';

  @override
  String get fullHp => 'Vous avez déjà tous vos PV !';

  @override
  String get cardsForSale => 'Cartes à vendre';

  @override
  String get services => 'Services';

  @override
  String get healingPotion => 'Potion de Soin';

  @override
  String restoresHp(int amount) {
    return 'Restaure $amount PV';
  }

  @override
  String get leaveShop => 'Quitter la boutique';

  @override
  String get combatReward => 'RÉCOMPENSE DE COMBAT';

  @override
  String rewardCardFound(String cardName) {
    return '🃏 Carte trouvée : $cardName';
  }

  @override
  String get chooseUpgrade => 'Choisissez une amélioration pour votre héros';

  @override
  String get nextAction => 'Prochaine action';

  @override
  String get myDeck => 'Mon Deck';

  @override
  String get stats => 'Stats';

  @override
  String get relics => 'Reliques';

  @override
  String get chances => 'Chances';

  @override
  String goldCount(int count) {
    return 'Or : $count';
  }

  @override
  String get heroStatsTitle => 'Statistiques du Héros';

  @override
  String get classPassive => 'Effet Passif';

  @override
  String passiveMasteryCurrent(String effect) {
    return 'Maîtrise : $effect';
  }

  @override
  String passiveMasteryAtStart(int mastery, String effect) {
    String _temp0 = intl.Intl.pluralLogic(
      mastery,
      locale: localeName,
      other: 'Maîtrise $mastery : $effect',
      zero: 'Maîtrise 0 au départ : $effect',
    );
    return '$_temp0';
  }

  @override
  String get passivesLabel => 'Passifs';

  @override
  String get passiveTriggerStartOfTurn => 'Début du tour';

  @override
  String get passiveTriggerEndOfTurn => 'Fin du tour';

  @override
  String get passiveTriggerDamageTaken => 'Quand votre Armure encaisse';

  @override
  String get passiveTriggerAttackPlayed => 'Quand vous jouez une Attaque';

  @override
  String get passiveTriggerSkillPlayed => 'Quand vous jouez une Compétence';

  @override
  String get passiveTriggerDamagingCardPlayed =>
      'Quand vous jouez une carte de dégâts';

  @override
  String get passiveTriggerEnemyKilled => 'Quand un ennemi est abattu';

  @override
  String get passiveTriggerCardPlayed => 'Quand vous jouez une carte';

  @override
  String get passiveTriggerPowerPlayed => 'Quand vous jouez un Pouvoir';

  @override
  String get passiveTriggerStartOfCombat => 'Début du combat';

  @override
  String get passiveTriggerStartOfRun => 'Début de la partie';

  @override
  String passiveMasteryAt(int mastery) {
    return 'Maîtrise $mastery :';
  }

  @override
  String get relicInventory => 'Inventaire des Reliques';

  @override
  String get emptyInventory => 'Votre inventaire est vide';

  @override
  String get luckPercentageTitle => 'Taux d\'obtention des Raretés';

  @override
  String currentLuck(int luck) {
    return 'Votre Chance : $luck';
  }

  @override
  String luckLevelRewardSubtitle(String mythicNames) {
    return 'Chances d\'obtenir chaque rareté d\'option lors de la montée de niveau (options mythiques, tirées à part : $mythicNames)';
  }

  @override
  String get legendTitle => 'LÉGENDE';

  @override
  String get legendCombat => 'Combat Normal';

  @override
  String get legendElite => 'Combat Élite';

  @override
  String get legendShop => 'Boutique Marchand';

  @override
  String get legendRest => 'Camp de Repos';

  @override
  String get legendEvent => 'Événement Inconnu';

  @override
  String get legendBossCards => 'Boss (Récompense Cartes)';

  @override
  String get legendBossXp => 'Boss (XP x3)';

  @override
  String get legendBossRelic => 'Boss (Récompense Relique)';

  @override
  String get legendBossHead => 'La tête : le boss à affronter';

  @override
  String get legendRewardCards => 'Récompense : Cartes';

  @override
  String get legendRewardXp => 'Récompense : XP & Or x3';

  @override
  String get legendRewardRelic => 'Récompense : Relique';

  @override
  String get bossRewardCards => 'Récompense Cartes';

  @override
  String get bossRewardXp => 'XP x3';

  @override
  String get bossRewardRelic => 'Récompense Relique';

  @override
  String tooltipBossNamed(String name, String reward) {
    return '$name ($reward)';
  }

  @override
  String get tooltipCombatTitle => 'Combat Normal';

  @override
  String get tooltipCombatDesc =>
      'Affrontez un monstre standard pour gagner des cartes et de l\'or.';

  @override
  String get tooltipEliteTitle => 'Combat Élite';

  @override
  String get tooltipEliteDesc =>
      'Un combat bien plus rude : une relique garantie, et une carte — parfois deux.';

  @override
  String get tooltipShopTitle => 'Boutique du Marchand';

  @override
  String get tooltipShopDesc =>
      'Dépensez votre or durement gagné pour acheter des cartes et potions.';

  @override
  String get tooltipRestTitle => 'Camp de Repos';

  @override
  String get tooltipRestDesc =>
      'Reposez-vous pour récupérer 30% de vos PV max.';

  @override
  String get tooltipEventTitle => 'Événement Inconnu';

  @override
  String get tooltipEventDesc =>
      'Qui sait quelles surprises ou dangers vous attendent ici ?';

  @override
  String get tooltipBossTitle => 'Combat de Boss';

  @override
  String get tooltipBossDesc =>
      'Battez le gardien de cet étage pour compléter l\'acte !';

  @override
  String get tooltipBossXpDesc =>
      'Le triple d\'XP et d\'or, et une rune de votre deck, si l\'une peut encore monter, gagne un niveau.';

  @override
  String actLevel(int act, int level) {
    return 'Acte $act - Niveau : $level';
  }

  @override
  String get enemyIntents => 'Intentions Ennemies';

  @override
  String get waitingIntents => 'En attente...';

  @override
  String get manaWarning => 'Plus de mana.\nTerminer le tour ?';

  @override
  String get remainingManaWarning => 'Mana restant.\nTerminer le tour ?';

  @override
  String manaReserveNextTurn(int count) {
    return '+$count au prochain tour';
  }

  @override
  String manaReserveNextTurnCapped(int count) {
    return '+$count au prochain tour (plafond)';
  }

  @override
  String manaReserveWarning(int count) {
    return '$count Mana en réserve.\nTerminer le tour ?';
  }

  @override
  String manaReserveFullWarning(int count) {
    return 'Réserve pleine : $count Mana.\nTerminer le tour ?';
  }

  @override
  String turnCount(int count) {
    return 'Tour $count';
  }

  @override
  String get pauseTitle => 'PAUSE';

  @override
  String get backToMainMenu => 'Retour au Menu Principal';

  @override
  String get relicTriggerRun => 'Début Run';

  @override
  String get relicTriggerCombat => 'Début Combat';

  @override
  String get relicTriggerTurnStart => 'Début Tour';

  @override
  String get relicTriggerTurnEnd => 'Fin Tour';

  @override
  String get relicTriggerCardPlayed => 'Carte Jouée';

  @override
  String get relicTriggerEnemyKilled => 'Ennemi Tué';

  @override
  String get relicTriggerDamagingCardPlayed => 'Carte de dégâts jouée';

  @override
  String get rarityCommon => 'Commun';

  @override
  String get rarityUncommon => 'Peu Commun';

  @override
  String get rarityRare => 'Rare';

  @override
  String get rarityEpic => 'Épique';

  @override
  String get rarityLegendary => 'Légendaire';

  @override
  String get tooltipHpTitle => 'Points de Vie (PV)';

  @override
  String get mightTargetAttackShort => 'Attaques';

  @override
  String get mightTargetSkillShort => 'Compétences';

  @override
  String get mightTargetAlterationShort => 'Altérations';

  @override
  String get mightTargetAttackLong => 'les dégâts de vos Attaques';

  @override
  String get mightTargetSkillLong => 'les dégâts de vos Compétences';

  @override
  String get mightTargetAlterationLong => 'vos altérations';

  @override
  String get listJoinAnd => 'et';

  @override
  String mightTargetsSentence(String targets) {
    return 'Votre Puissance renforce $targets.';
  }

  @override
  String statRuleConvertArmorToMight(int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Son Armure devient de la Puissance pour $duration tours.',
      one: 'Son Armure devient de la Puissance pour un tour.',
    );
    return '$_temp0';
  }

  @override
  String statRuleConvertManaToMight(int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Son Mana devient de la Puissance pour $duration tours.',
      one: 'Son Mana devient de la Puissance pour un tour.',
    );
    return '$_temp0';
  }

  @override
  String statRuleRatioArmor(int percent, int amount, int converted) {
    return 'Taux : $percent%, arrondi à l\'entier supérieur — $amount Armure → $converted Puissance.';
  }

  @override
  String statRuleRatioMana(int percent, int amount, int converted) {
    return 'Taux : $percent%, arrondi à l\'entier supérieur — $amount Mana → $converted Puissance.';
  }

  @override
  String get statRuleArmorToMightTitle => 'ARMURE → PUISSANCE';

  @override
  String get statRuleManaToMightTitle => 'MANA → PUISSANCE';

  @override
  String get tooltipManaTitle => 'Mana';

  @override
  String get cardTypeAttack => 'Attaque';

  @override
  String get cardTypeSkill => 'Compétence';

  @override
  String get cardTypePower => 'Pouvoir';

  @override
  String get cardTypeStatus => 'Statut';

  @override
  String get oncePlayed => 'USAGE UNIQUE';

  @override
  String get exhaustWarning => '⚠️ USAGE UNIQUE (Épuisement)';

  @override
  String intentDevastatingAttack(int value) {
    return 'Attaque Dévastatrice : $value';
  }

  @override
  String intentHeavyAttack(int value) {
    return 'Attaque Lourde : $value';
  }

  @override
  String intentAttack(int value) {
    return 'Attaque : $value';
  }

  @override
  String intentQuickAttack(int value) {
    return 'Attaque Rapide : $value';
  }

  @override
  String intentDefend(int value) {
    return 'Défense : +$value';
  }

  @override
  String intentBuff(int value) {
    return 'Buff Puissance : +$value';
  }

  @override
  String intentBreakArmor(int value) {
    return 'Brise-armure : $value';
  }

  @override
  String intentPiercingAttack(int value) {
    return 'Attaque perçante : $value';
  }

  @override
  String intentSummon(int value) {
    return 'Invocation : +$value';
  }

  @override
  String intentHeal(int value) {
    return 'Soin : +$value';
  }

  @override
  String cardDescDamage(int amount) {
    return 'Inflige $amount dégâts.';
  }

  @override
  String cardDescDamageAll(int amount) {
    return 'Inflige $amount dégâts à tous les ennemis.';
  }

  @override
  String cardDescHeal(int amount) {
    return 'Soigne $amount PV.';
  }

  @override
  String cardDescArmor(int amount) {
    return 'Donne $amount Armure.';
  }

  @override
  String cardDescGainMana(int amount) {
    return 'Gagne $amount Mana.';
  }

  @override
  String cardDescDraw(int amount) {
    return 'Pioche $amount cartes.';
  }

  @override
  String cardDescStatusMight(int amount, int duration) {
    return 'Gagne $amount Puissance pendant $duration tours.';
  }

  @override
  String cardDescStatusArmorRegen(int amount, int duration) {
    return 'Pendant $duration tours, gagne $amount Armure au début du tour.';
  }

  @override
  String cardDescStatusPoison(int amount) {
    return 'Applique $amount Poison.';
  }

  @override
  String cardDescStatusPoisonDuration(int amount, int duration) {
    return 'Applique $amount Poison pendant $duration tours.';
  }

  @override
  String cardDescStatusWeakness(int amount) {
    return 'Applique $amount Faiblesse.';
  }

  @override
  String cardDescStatusWeaknessDuration(int amount, int duration) {
    return 'Applique $amount Faiblesse pendant $duration tours.';
  }

  @override
  String cardDescStatusVulnerable(int amount) {
    return 'Applique $amount Vulnérable.';
  }

  @override
  String cardDescStatusVulnerableDuration(int amount, int duration) {
    return 'Applique $amount Vulnérable pendant $duration tours.';
  }

  @override
  String cardDescStatusMightRegen(int amount, int duration) {
    return 'Gagne $amount Éveil de Puissance pendant $duration tours.';
  }

  @override
  String cardDescStatusManaRegen(int amount, int duration) {
    return 'Pendant $duration tours, gagne $amount Mana au début du tour.';
  }

  @override
  String cardDescStatusHpRegen(int amount, int duration) {
    return 'Pendant $duration tours, récupère $amount PV au début du tour.';
  }

  @override
  String cardDescStatusCharge(int amount, String name) {
    return 'Applique $amount $name.';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get continueGame => 'Continuer';

  @override
  String get newGameOverwriteTitle => 'Nouvelle Partie';

  @override
  String get newGameOverwriteMessage =>
      'Une partie est en cours. La démarrer effacera définitivement votre progression actuelle. Continuer ?';

  @override
  String get newGameOverwriteConfirm => 'Écraser et continuer';

  @override
  String get missingItemsTitle => 'Sauvegarde restaurée';

  @override
  String missingItemsMessage(Object items) {
    return 'Certains éléments ne sont plus disponibles suite à une mise à jour et ont été retirés : $items. Votre progression a été conservée.';
  }

  @override
  String get newerSaveTitle => 'Partie d\'une version plus récente';

  @override
  String get newerSaveMessage =>
      'Cette partie a été sauvegardée par une version plus récente du jeu. Elle est conservée : ouvrez cette version pour la reprendre.';

  @override
  String get ok => 'OK';

  @override
  String get shopExpanded => 'Boutique agrandie définitivement !';

  @override
  String get shopRerolled => 'Cartes renouvelées !';

  @override
  String get chooseCardToPurge => 'Choisissez une carte à purger';

  @override
  String get cardPurged => 'Carte purgée !';

  @override
  String get chooseCardToClone => 'Choisissez une carte à cloner';

  @override
  String get runeCapTitle => 'Choisissez la rune dont le plafond monte';

  @override
  String runeCapLine(int from, int to) {
    return 'Niveau maximal $from → $to';
  }

  @override
  String runeCapRaised(String runeName, int level) {
    return '$runeName peut désormais monter jusqu\'au niveau $level.';
  }

  @override
  String get cardCloned => 'Carte clonée !';

  @override
  String get noCardsInStock => 'Plus de cartes en stock !';

  @override
  String levelLabel(int level) {
    return 'Niv. $level';
  }

  @override
  String get shopReroll => 'Renouveler';

  @override
  String get shopRerollDesc => 'Renouvelle les cartes en vente';

  @override
  String get shopPurge => 'Purger';

  @override
  String get shopPurgeDesc => 'Retire une carte de votre deck';

  @override
  String get shopExpand => 'Étal étendu';

  @override
  String get shopExpandDesc => 'Ajoute 1 carte de plus en vente définitivement';

  @override
  String get shopClone => 'Miroir Magique';

  @override
  String get shopCloneDesc => 'Clone une carte de votre deck';

  @override
  String get shopDeckCopy => 'COPIE DE VOTRE DECK';

  @override
  String get shopDeckCopyDesc => 'Même rareté, sans ses runes.';

  @override
  String get targetSingleEnemy => 'Cible unique';

  @override
  String get targetAllEnemies => 'Tous les ennemis';

  @override
  String get targetSelf => 'Soi-même';

  @override
  String get targetNone => 'Aucune';

  @override
  String get restCampTitle => 'ZONE DE REPOS';

  @override
  String get restCampSubtitle => 'Le crépitement du feu vous apaise...';

  @override
  String get restCampRest => 'SE REPOSER';

  @override
  String restCampRestDesc(int amount) {
    return 'Restaure 30% des PV Max ($amount PV)';
  }

  @override
  String get restCampSharpen => 'AFFÛTER';

  @override
  String get restCampSharpenDesc =>
      'Une rune d\'une de vos cartes gagne un niveau, contre de l\'or.';

  @override
  String get restCampSharpenNone =>
      'Aucune rune de votre deck ne peut gagner de niveau.';

  @override
  String get restCampRemove => 'OUBLIER';

  @override
  String get restCampRemoveDesc =>
      'Retire définitivement une carte de votre deck.';

  @override
  String get restCampProceed => 'CONTINUER LA ROUTE';

  @override
  String restCampSnackbarHeal(int amount) {
    return 'Repos terminé. Vous avez récupéré $amount PV.';
  }

  @override
  String restCampSnackbarSharpen(String runeName, int level, String cardName) {
    return '$runeName passe au niveau $level sur $cardName !';
  }

  @override
  String restCampSnackbarRemove(String cardName) {
    return '$cardName a été retirée du deck.';
  }

  @override
  String get restCampSharpenTitle => 'AFFÛTER UNE RUNE';

  @override
  String get restCampSharpenSubtitle =>
      'Choisissez une carte, puis la rune qui gagne un niveau.';

  @override
  String get forgeNoEligibleRune =>
      'Aucune rune ne peut être ajoutée à cette carte.';

  @override
  String get restCardSelectionDeckEmpty => 'Votre deck est vide';

  @override
  String sharpenAction(int cost) {
    return 'Affûter — $cost or';
  }

  @override
  String sharpenLevel(int from, int to) {
    return 'Niveau $from → $to';
  }

  @override
  String get runeMaxLevel => 'Niveau maximal';

  @override
  String get wellTitle => 'PUITS D\'ÉCHANGE';

  @override
  String get wellName => 'Puits d\'échange';

  @override
  String get wellDesc =>
      'Échangez une rune d\'une carte contre une autre, contre de l\'or.';

  @override
  String get wellEmpty =>
      'Aucune carte de votre deck ne porte de rune à échanger.';

  @override
  String get wellPickCard => 'Choisissez une carte, puis la rune à donner.';

  @override
  String get wellNoOption => 'Aucune autre rune ne peut la remplacer.';

  @override
  String wellReceive(int level) {
    return 'Reçue au niveau $level';
  }

  @override
  String wellExchange(int cost) {
    return 'Échanger — $cost or';
  }

  @override
  String wellDone(String oldRune, String newRune, int level) {
    return '$oldRune devient $newRune (niveau $level).';
  }

  @override
  String get wellLeave => 'Quitter le Puits';

  @override
  String get restCampRemoveTitle => 'OUBLIER UNE CARTE';

  @override
  String get restCampRemoveSubtitle =>
      'Choisissez une carte à retirer définitivement de votre deck.';

  @override
  String draftDeckLotSection(String passive) {
    return 'Cartes de $passive';
  }

  @override
  String get draftDeckNeutralSection => 'Cartes neutres';

  @override
  String draftDeckQuota(int picked, int quota) {
    return '$picked/$quota';
  }

  @override
  String get draftDeckProceed => 'ENTRER DANS L\'UMBRA';

  @override
  String draftDeckSnackbarMaxLot(int quota) {
    return 'Vous avez déjà choisi vos $quota cartes de passif.';
  }

  @override
  String draftDeckSnackbarMaxNeutral(int quota) {
    return 'Vous avez déjà choisi vos $quota cartes neutres.';
  }

  @override
  String heroSelectPickHint(String word) {
    String _temp0 = intl.Intl.selectLogic(word, {
      'one': 'Choisissez-en une.',
      'two': 'Choisissez-en deux.',
      'three': 'Choisissez-en trois.',
      'four': 'Choisissez-en quatre.',
      'five': 'Choisissez-en cinq.',
      'other': 'Choisissez vos cartes.',
    });
    return '$_temp0';
  }

  @override
  String get heroSelectPassivesLabel => 'Passifs — cochez-en un';

  @override
  String heroSelectLotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartes',
      one: '$count carte',
    );
    return '$_temp0';
  }

  @override
  String get heroSelectTitle => 'Choisissez votre héros';

  @override
  String get heroSelectDeckTitle => 'Votre deck de départ';

  @override
  String get heroSelectSlotNeutral => 'neutre';

  @override
  String get heroSelectSignatureHeader => 'Signature';

  @override
  String get heroSelectCostHeader => 'Coût';

  @override
  String get heroSelectCooldownHeader => 'Recharge';

  @override
  String get heroSelectEffectHeader => 'Effet';

  @override
  String get heroStatMaxHp => 'PV max';

  @override
  String get heroStatMana => 'Mana';

  @override
  String get heroStatMastery => 'Maîtrise';

  @override
  String get heroStatCrit => 'Critique';

  @override
  String get heroStatLuck => 'Chance';

  @override
  String mergeLabel(int count) {
    return 'FUSIONNER ($count)';
  }

  @override
  String get mergePossible => 'Fusion possible';

  @override
  String mergeMoreRequired(int count) {
    return '$count de plus requis';
  }

  @override
  String get confirmMerge => 'Confirmer la fusion';

  @override
  String mergeRunesLabel(String runes) {
    return 'Runes : $runes';
  }

  @override
  String get mergeRunesNone => 'Runes : aucune';

  @override
  String get fusionRuneTitle => 'FUSION — CHOISISSEZ UNE RUNE';

  @override
  String get fusionRuneSubtitle =>
      'La carte garde les runes de ses trois exemplaires et en reçoit une de plus, au niveau 1.';

  @override
  String get fusionRuneChoose => 'Choisir';

  @override
  String get tooltipRunes => 'Runes :';

  @override
  String statusName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'poison': 'Poison',
      'might': 'Puissance',
      'weakness': 'Faiblesse',
      'vulnerable': 'Vulnérable',
      'might_regen': 'Éveil de Puissance',
      'mana_regen': 'Source de Mana',
      'armor_regen': 'Métallisation',
      'hp_regen': 'Source de Vie',
      'lifesteal': 'Vol de Vie',
      'crit_chance': 'Critique (Relique)',
      'mastery': 'Maîtrise (Relique)',
      'kunai_charge': 'Charge Kunaï',
      'shuriken_charge': 'Charge Shuriken',
      'pen_nib_charge': 'Charge Plume',
      'incense_charge': 'Charge Encensoir',
      'mark': 'Marque',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String intentSkipped(String state) {
    return '$state : ne fait rien ce tour';
  }

  @override
  String intentAttackExplanation(String enemy, int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'À son tour, $enemy attaquera le héros pour $value dégâts.',
      one: 'À son tour, $enemy attaquera le héros pour 1 dégât.',
    );
    return '$_temp0';
  }

  @override
  String intentDefendExplanation(String enemy, int value) {
    return 'À son tour, $enemy gagnera $value d\'Armure.';
  }

  @override
  String intentBuffExplanation(String enemy, int value) {
    return 'À son tour, $enemy gagnera $value de Puissance.';
  }

  @override
  String intentBreakArmorExplanation(String enemy, int value) {
    return 'À son tour, $enemy brisera jusqu\'à $value d\'Armure du héros, sans toucher ses PV.';
  }

  @override
  String intentSummonExplanation(
    String enemy,
    String summoned,
    int current,
    int max,
    int value,
    String gender,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'une',
      'other': 'un',
    });
    String _temp1 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value $summoned',
      one: '$_temp0 $summoned',
    );
    return 'À son tour, $enemy invoquera $_temp1 à ses côtés ($current sur $max).';
  }

  @override
  String intentNoAllyExplanation(String enemy) {
    return 'À son tour, $enemy n\'aura plus d\'allié à soutenir.';
  }

  @override
  String intentHealExplanation(String enemy, String target, int value) {
    return 'À son tour, $enemy soignera $target de $value PV.';
  }

  @override
  String intentHealSelfExplanation(String enemy, int value) {
    return 'À son tour, $enemy se soignera de $value PV.';
  }

  @override
  String intentGiveArmorExplanation(String enemy, String target, int value) {
    return 'À son tour, $enemy donnera $value d\'Armure à $target.';
  }

  @override
  String get intentAllOthers => 'tous les autres';

  @override
  String intentGiveMightExplanation(String enemy, String target, int value) {
    return 'À son tour, $enemy donnera $value de Puissance à $target.';
  }

  @override
  String intentAttackAfflictTwiceExplanation(
    String enemy,
    int value,
    int amount,
    String status,
    int otherAmount,
    String otherStatus,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'À son tour, $enemy attaquera le héros pour $value dégâts et lui posera $amount $status et $otherAmount $otherStatus.',
      one:
          'À son tour, $enemy attaquera le héros pour 1 dégât et lui posera $amount $status et $otherAmount $otherStatus.',
    );
    return '$_temp0';
  }

  @override
  String intentLabelHits(String name, int value, int hits) {
    return '$name : $value×$hits';
  }

  @override
  String intentLabelValue(String name, int value) {
    return '$name : $value';
  }

  @override
  String intentWindUpExplanation(String enemy, int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return 'À son tour, $enemy prépare son coup : il frappera pour $_temp0 au tour d\'après.';
  }

  @override
  String intentMultiWindUpExplanation(String enemy, int value, int hits) {
    return 'À son tour, $enemy prépare son coup : il frappera pour $value×$hits dégâts au tour d\'après.';
  }

  @override
  String intentMarkExplanation(String enemy, int value, String turns) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    String _temp1 = intl.Intl.selectLogic(turns, {
      '1': 'du prochain tour',
      '2': 'du deuxième tour',
      'other': 'du ${turns}e tour',
    });
    return 'À son tour, $enemy marquera le héros : $_temp0 à la fin $_temp1 du héros.';
  }

  @override
  String intentCountdown(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value tours',
      one: '1 tour',
      zero: '0 tour',
    );
    return 'Éclosion : $_temp0';
  }

  @override
  String intentHatchSentence(
    int value,
    String gender,
    String hatchling,
    int hp,
    int attack,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value tours',
      one: '1 tour',
      zero: '0 tour',
    );
    String _temp1 = intl.Intl.selectLogic(gender, {
      'feminine': 'une',
      'other': 'un',
    });
    return 'Dans $_temp0, $_temp1 $hatchling en sortira : $hp PV, attaque $attack. Chaque œuf détruit l\'affaiblit.';
  }

  @override
  String intentDevour(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '+$value PV',
      zero: '0 PV',
    );
    return 'Festin : $_temp0';
  }

  @override
  String intentDevourSentence(String target) {
    return 'Dévorera un petit ($target) et regagnera ses PV restants.';
  }

  @override
  String intentNoPreyBlow(String name, String damage, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Sans petit, $name : $damage dégâts.',
      one: 'Sans petit, $name : 1 dégât.',
    );
    return '$_temp0';
  }

  @override
  String intentPreyLostBlow(String name, String damage, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Perd son tour. Au suivant, $name : $damage dégâts.',
      one: 'Perd son tour. Au suivant, $name : 1 dégât.',
    );
    return '$_temp0';
  }

  @override
  String get intentNoPreySentence => 'N\'aura plus de petit à dévorer.';

  @override
  String get intentNeedsArmor =>
      'Annulé s\'il ne lui reste plus d\'Armure à la fin de votre tour.';

  @override
  String get intentWatching => '… il t\'observe';

  @override
  String get intentReflectEmpty =>
      'Observe le héros, sans rien lui renvoyer ce tour.';

  @override
  String intentReflectSentence(String gestures) {
    return 'Renvoie les dernières cartes du héros : $gestures.';
  }

  @override
  String intentReflectBlows(int hits, int value) {
    String _temp0 = intl.Intl.pluralLogic(
      hits,
      locale: localeName,
      other: '$hits coups',
      one: 'un coup',
    );
    String _temp1 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return '$_temp0 de $_temp1';
  }

  @override
  String intentReflectArmor(int value) {
    return '$value d\'Armure pour lui';
  }

  @override
  String intentReflectMight(int value) {
    return '$value de Puissance, perdue sans coup à renforcer';
  }

  @override
  String get intentThenBuries => 'Puis enterre la carte marquée.';

  @override
  String get intentStealsCard => 'vole une carte';

  @override
  String get intentThenStealsCard =>
      'Puis vole au héros la dernière carte qu\'il a jouée.';

  @override
  String get intentPitFull => 'La fosse est pleine : il ne fait que frapper.';

  @override
  String get intentNoMarkedCard => 'Aucune carte marquée.';

  @override
  String intentPerBuried(int value) {
    return 'Dont $value par carte enterrée.';
  }

  @override
  String intentPerFault(int value) {
    return 'Dont $value par faute.';
  }

  @override
  String intentInnocent(int value, String status) {
    return 'Sans faute : $value $status sur lui.';
  }

  @override
  String intentFaultCost(String name, int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return '$name : +$_temp0 par faute.';
  }

  @override
  String faultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fautes',
      one: '1 faute',
    );
    return '$_temp0';
  }

  @override
  String get lawAttacks => 'Interdit : Attaques';

  @override
  String get lawSkills => 'Interdit : Compétences';

  @override
  String intentFromCoins(int value) {
    return 'Dont $value grâce à l\'or de son sac.';
  }

  @override
  String intentThenBursts(int gold) {
    return 'Puis son sac crève : le héros reprend $gold or.';
  }

  @override
  String get pitTitle => 'La fosse';

  @override
  String pitEffort(int value, int threshold) {
    return '$value / $threshold ce tour';
  }

  @override
  String get pitShoutBuried => 'Enterrée !';

  @override
  String get pitShoutUnearthed => 'Déterrée !';

  @override
  String get tollSilent => 'se tait';

  @override
  String get tollShout => 'Le glas sonne !';

  @override
  String tollShoutHp(int value) {
    return 'Le glas sonne ! −$value PV';
  }

  @override
  String rageShout(String shout, int value) {
    return '$shout +$value Puissance';
  }

  @override
  String get intentCancelled => 'Sans Armure, ce coup ne partira pas.';

  @override
  String intentMultiAttackExplanation(String enemy, int value, int hits) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return 'À son tour, $enemy attaquera le héros $hits fois, pour $_temp0 par coup.';
  }

  @override
  String intentWaitingExplanation(String enemy) {
    return 'L\'intention de $enemy n\'est pas encore connue.';
  }

  @override
  String intentPercent(int percent) {
    return '$percent %';
  }

  @override
  String intentAttackAfflictExplanation(
    String enemy,
    int value,
    int amount,
    String status,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'À son tour, $enemy attaquera le héros pour $value dégâts et lui posera $amount $status.',
      one:
          'À son tour, $enemy attaquera le héros pour 1 dégât et lui posera $amount $status.',
    );
    return '$_temp0';
  }

  @override
  String intentAttackDrainExplanation(String enemy, int value, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'À son tour, $enemy attaquera le héros pour $value dégâts et se soignera de $percent % des PV qu\'il lui fera perdre.',
      one:
          'À son tour, $enemy attaquera le héros pour 1 dégât et se soignera de $percent % des PV qu\'il lui fera perdre.',
    );
    return '$_temp0';
  }

  @override
  String intentAttackCoverExplanation(String enemy, int value, int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'À son tour, $enemy attaquera le héros pour $value dégâts et gagnera $amount d\'Armure.',
      one:
          'À son tour, $enemy attaquera le héros pour 1 dégât et gagnera $amount d\'Armure.',
    );
    return '$_temp0';
  }

  @override
  String intentAttackStealExplanation(String enemy, int value, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'À son tour, $enemy attaquera le héros pour $value dégâts et lui volera $gold or.',
      one:
          'À son tour, $enemy attaquera le héros pour 1 dégât et lui volera $gold or.',
    );
    return '$_temp0';
  }

  @override
  String deckTotalCards(int count) {
    return 'Total : $count cartes';
  }

  @override
  String deckMergeConfirm(String cardName, int level, int nextLevel) {
    return 'Voulez-vous fusionner 3 exemplaires de \"$cardName\" (Niv. $level) pour obtenir un exemplaire de Niveau $nextLevel ?';
  }

  @override
  String deckMergeSuccess(String cardName, int level) {
    return 'Fusion réussie : $cardName est maintenant Niveau $level !';
  }

  @override
  String rarityLevel(String rarity, int level) {
    return '$rarity - Niv. $level';
  }

  @override
  String get merge => 'Fusionner';

  @override
  String get cardDictionary => 'Dictionnaire des Cartes';

  @override
  String get statusCurses => 'STATUTS / MALÉDICTIONS';

  @override
  String eventGainGold(int amount) {
    return '+$amount Or';
  }

  @override
  String eventSpendGold(int amount) {
    return '-$amount Or';
  }

  @override
  String eventLoseHp(int amount) {
    return '-$amount PV';
  }

  @override
  String eventGainHp(int amount) {
    return '+$amount PV';
  }

  @override
  String eventGainMaxHp(int amount) {
    return '+$amount PV Max';
  }

  @override
  String eventLoseMaxHp(int amount) {
    return '-$amount PV Max';
  }

  @override
  String eventGainMight(int amount) {
    return '+$amount Puissance';
  }

  @override
  String get eventGainRelic => '+1 Relique';

  @override
  String eventTradeRelic(String relic, int amount) {
    return 'Cède $relic : +$amount Or';
  }

  @override
  String eventGiveRelic(String relic) {
    return 'Cède $relic';
  }

  @override
  String get eventNoRelicToGive => 'Aucune relique à céder';

  @override
  String get eventNoRuneToSharpen => 'Aucune rune à affûter';

  @override
  String eventSharpenRune(int amount) {
    return '+$amount niveau de rune';
  }

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get quitGame => 'Quitter';

  @override
  String get audioSection => 'Audio';

  @override
  String get volumeMaster => 'Volume général';

  @override
  String get volumeSfx => 'Bruitages';

  @override
  String get volumeMusic => 'Musique';

  @override
  String get muteAll => 'Couper le son';

  @override
  String get journalSection => 'Journal de partie';

  @override
  String get journalRecordToggle =>
      'Enregistrer mes parties pour aider à équilibrer le jeu';

  @override
  String get journalExportButton => 'Exporter mes journaux de partie';

  @override
  String get journalExportEmpty => 'Aucune partie enregistrée';

  @override
  String get journalExportDone => 'Journaux exportés';

  @override
  String get journalExportCancelled => 'Export annulé';

  @override
  String get journalExportFailed => 'L\'export a échoué';

  @override
  String signatureCostAndCooldown(int cost, int cooldown) {
    String _temp0 = intl.Intl.pluralLogic(
      cooldown,
      locale: localeName,
      other: '$cooldown tours',
      one: '1 tour',
    );
    return 'Coût : $cost Mana · Recharge : $_temp0';
  }

  @override
  String signatureNextMinor(int level) {
    return 'Prochaine évolution mineure au niveau $level';
  }

  @override
  String signatureNextMajor(int level) {
    return 'Prochaine évolution majeure au niveau $level';
  }

  @override
  String get signatureEvolutionPending => 'Évolution à choisir';

  @override
  String get signatureChooseTarget => 'Choisissez une cible';

  @override
  String signatureTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return '$_temp0';
  }

  @override
  String effectLineDamage(int amount) {
    return 'Inflige $amount dégâts';
  }

  @override
  String effectLineArmor(int amount) {
    return 'Donne $amount d\'Armure';
  }

  @override
  String effectLineHeal(int amount) {
    return 'Soigne $amount PV';
  }

  @override
  String effectLineDraw(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount cartes',
      one: '1 carte',
    );
    return 'Pioche $_temp0';
  }

  @override
  String effectLineGainMana(int amount) {
    return 'Gagne $amount Mana';
  }

  @override
  String effectLineMight(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'pendant $duration tours',
      one: 'ce tour-ci',
    );
    return 'Gagne $amount Puissance $_temp0';
  }

  @override
  String effectLineMightRegen(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Pendant $duration tours',
      one: 'Pendant 1 tour',
    );
    return '$_temp0, gagne $amount Puissance au début du tour';
  }

  @override
  String effectLineArmorRegen(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Pendant $duration tours',
      one: 'Pendant 1 tour',
    );
    return '$_temp0, gagne $amount Armure au début du tour';
  }

  @override
  String effectLineWeakness(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: '$duration tours',
      one: '1 tour',
    );
    return 'Applique $amount Faiblesse pendant $_temp0';
  }

  @override
  String effectLineVulnerable(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: '$duration tours',
      one: '1 tour',
    );
    return 'Applique $amount Vulnérable pendant $_temp0';
  }

  @override
  String effectLineCharge(int amount, String name) {
    return 'Applique $amount $name';
  }

  @override
  String effectLineCrit(int amount) {
    return '+$amount % de critique';
  }

  @override
  String get effectLineAllEnemies => 'Touche tous les ennemis';

  @override
  String evolutionScreenTitle(String signature) {
    return 'Évolution de $signature';
  }

  @override
  String get evolutionScreenTitleBoth => 'Vos signatures évoluent';

  @override
  String get levelUpCurtainTitle => 'LEVEL UP !';

  @override
  String get levelUpCurtainSubtitle => 'Votre héros a gagné en puissance !';

  @override
  String get levelUpCurtainAction => 'TOUCHEZ POUR OBTENIR VOS RÉCOMPENSES';

  @override
  String get evolutionCurtainTitleMinor => 'ÉVOLUTION MINEURE';

  @override
  String get evolutionCurtainTitleMajor => 'ÉVOLUTION MAJEURE';

  @override
  String evolutionCurtainOne(String signature) {
    return '$signature peut évoluer';
  }

  @override
  String get evolutionCurtainBoth => 'Vos signatures peuvent évoluer';

  @override
  String get evolutionCurtainAction => 'TOUCHEZ POUR CHOISIR';

  @override
  String evolutionBoardTierMinor(int level) {
    return 'Évolution mineure · niveau $level du héros';
  }

  @override
  String evolutionBoardTierMajor(int level) {
    return 'Évolution majeure · niveau $level du héros';
  }

  @override
  String get evolutionBoardToChoose => 'À choisir';

  @override
  String evolutionBoardUpcomingMinors(int level) {
    return 'Mineures — au niveau $level';
  }

  @override
  String evolutionBoardUpcomingMajors(int level) {
    return 'Majeures — au niveau $level';
  }

  @override
  String get evolutionBoardTaken => 'Déjà prises';

  @override
  String get evolutionBoardExcluded => 'Exclues';

  @override
  String evolutionBoardExcludedBy(String name) {
    return 'Exclue par $name';
  }

  @override
  String evolutionBoardTakenLevel(int level) {
    return 'Prise · Niv. $level';
  }

  @override
  String evolutionBoardLevelUp(int from, int to, String description) {
    return 'Niveau $from → $to : $description';
  }

  @override
  String get evolutionBoardToday => 'Aujourd\'hui';

  @override
  String get evolutionBoardAfter => 'Après ce choix';

  @override
  String get evolutionBoardPick => 'Choisissez une évolution';

  @override
  String get evolutionBoardPickBoth => 'Choisissez une évolution par signature';

  @override
  String get evolutionBoardTakeBoth => 'Valider les deux';

  @override
  String evolutionBoardTake(String name) {
    return 'Prendre $name';
  }

  @override
  String get signatures => 'Signatures';

  @override
  String statusWeaknessHint(int percent, int max) {
    return '−$percent % de dégâts infligés par point, jusqu\'à −$max %';
  }

  @override
  String statusVulnerableHint(int percent, int max) {
    return '+$percent % de dégâts subis par point, jusqu\'à +$max %';
  }

  @override
  String statusPoisonHint(int value) {
    return 'Subit $value dégâts au début de son tour';
  }

  @override
  String statusPoisonHeroHint(int value) {
    return 'Subit $value dégâts à la fin du tour ennemi ; l\'Armure les absorbe.';
  }

  @override
  String get chargeExplodeHeroHint =>
      'Brûle à la fin du tour ennemi, sans exploser ; l\'Armure l\'absorbe.';

  @override
  String statusMightHint(int value) {
    return '+$value aux dégâts de ses attaques';
  }

  @override
  String statusMightRegenHint(int value) {
    return 'Gagne $value Puissance au début de son tour';
  }

  @override
  String statusArmorRegenHint(int value) {
    return 'Gagne $value Armure au début de son tour';
  }

  @override
  String statusManaRegenHint(int value) {
    return 'Gagne $value Mana au début de son tour';
  }

  @override
  String statusHpRegenHint(int value) {
    return 'Récupère $value PV au début de son tour';
  }

  @override
  String statusMarkHint(int value, String turns) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    String _temp1 = intl.Intl.selectLogic(turns, {
      '1': 'de ce tour',
      'other': 'de son ${turns}e tour, celui-ci compris',
    });
    return 'Frappera pour $_temp0 à la fin $_temp1 ; l\'Armure l\'absorbe.';
  }

  @override
  String traitDodgeTitle(int percent) {
    return 'Esquive $percent %';
  }

  @override
  String traitDodgeHint(int percent) {
    return 'Esquive $percent % des coups du héros : un coup esquivé n\'inflige rien, et ne pose rien de ce que la carte pose ensuite sur lui.';
  }

  @override
  String traitRiposteTitle(int percent) {
    return 'Riposte $percent %';
  }

  @override
  String traitRiposteHint(int percent, int amount, String status) {
    return 'Quand le héros le frappe : $percent % de chances de lui poser $amount $status.';
  }

  @override
  String traitPackTitle(int value) {
    return 'Meute +$value';
  }

  @override
  String traitPackLeaderHint(int per, int current, int max) {
    return '+$per Puissance par invoqué vivant ($current sur $max). Ses invoqués gagnent +$per Puissance tant qu\'il vit.';
  }

  @override
  String traitPackMemberHint(int per) {
    return '+$per Puissance tant que son invocateur vit.';
  }

  @override
  String get traitPackOrphanHint =>
      'Son invocateur est tombé : la meute ne lui donne plus rien.';

  @override
  String traitUnearthTitle(int value) {
    return 'Déterrer : $value';
  }

  @override
  String traitUnearthHint(int value) {
    return 'S\'il perd $value PV et Armure réunis pendant votre tour, il rend la dernière carte enterrée, une fois par tour.';
  }

  @override
  String get traitTollTitle => 'Glas';

  @override
  String traitTollHint(int cards, int damage) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'Le glas tombe à la ${cards}e carte jouée',
      one: 'Le glas tombe à chaque carte jouée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      damage,
      locale: localeName,
      other: '$damage dégâts',
      one: '1 dégât',
    );
    return '$_temp0 : $_temp1 aussitôt. Le compte se garde d\'un tour à l\'autre ; après un glas, la cloche se tait jusqu\'à la fin du tour.';
  }

  @override
  String get traitSackTitle => 'Sac';

  @override
  String get traitSackHint =>
      'Il y garde l\'or volé, qui pèse dans certains de ses coups. À sa mort, tout cet or revient au héros.';

  @override
  String get traitMirrorTitle => 'Miroir';

  @override
  String traitMirrorHint(int cards, int damage, int armor, int might) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'les $cards dernières cartes jouées',
      one: 'la dernière carte jouée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'les',
      one: 'la',
    );
    String _temp2 = intl.Intl.pluralLogic(
      damage,
      locale: localeName,
      other: '$damage dégâts',
      one: '1 dégât',
    );
    return 'Il retient $_temp0 pendant votre tour et vous $_temp1 renvoie au tour suivant. Une carte qui blesse devient un coup de $_temp2 ; une carte qui protège ou soigne, $armor d\'Armure pour lui ; toute autre, $might de Puissance pour les coups du même reflet.';
  }

  @override
  String get traitTheftTitle => 'Voleur de cartes';

  @override
  String traitTheftHint(int damage, int armor, int might) {
    String _temp0 = intl.Intl.pluralLogic(
      damage,
      locale: localeName,
      other: '$damage dégâts',
      one: '1 dégât',
    );
    return 'Vole la dernière carte que vous avez jouée pendant votre tour, puis la joue contre vous à son action suivante. Par Mana de son coût, au moins 1, une carte qui blesse devient $_temp0 d\'un seul coup ; une carte qui protège ou soigne, $armor d\'Armure à son profit ; toute autre, $might de Puissance pour son coup suivant. La carte revient ensuite dans votre défausse.';
  }

  @override
  String get traitSeductionTitle => 'Séduction';

  @override
  String traitSeductionHint(int chance, int refusal, int share) {
    return 'Chaque carte et chaque signature qui blesse a $chance % de chances d\'être séduite. Dans $refusal % des cas, le héros refuse alors d\'attaquer : rien n\'est payé, la carte part à la défausse, la signature en recharge. Sinon, il se frappe de $share % de ses dégâts, et elle ne fait rien d\'autre. La chance grandit à chaque palier de ses PV et disparaît à sa mort.';
  }

  @override
  String get traitCrossingTitle => 'Traversée';

  @override
  String traitCrossingHint(int turns, String landing, String blow, int fare) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Dans $turns tours',
      one: 'À la fin de ce tour',
    );
    return 'À chaque action, sa barque avance d\'un cran. $_temp0, si rien ne la retient, elle touche au but : « $landing », un coup de $blow, remplace son action, puis une autre traversée commence. Finir votre tour avec au moins $fare Mana la retient : ce Mana est pris avant tout autre effet de fin de tour, et elle n\'avance pas.';
  }

  @override
  String get mirrorHeldTitle => 'Il retient';

  @override
  String seductionStatusTitle(int chance) {
    return 'Séduction $chance %';
  }

  @override
  String seductionStatusHint(int chance) {
    return 'Chaque carte et chaque signature qui blesse a $chance % de chances d\'être séduite : le héros refuse d\'attaquer, ou se frappe.';
  }

  @override
  String get seductionRefusedShout => 'Le héros refuse d\'attaquer !';

  @override
  String get seductionTurnedShout => 'Le héros se frappe !';

  @override
  String get theftAimedLabel => 'visée';

  @override
  String get theftStolenLabel => 'Volée';

  @override
  String intentPlaysCard(String card) {
    return 'joue $card';
  }

  @override
  String crossingShoreIn(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'l\'autre rive dans $turns tours',
      one: 'l\'autre rive à ce tour',
    );
    return '$_temp0';
  }

  @override
  String get crossingHeld => 'la barque est retenue';

  @override
  String get crossingFareReady => 'l\'obole est prête';

  @override
  String crossingFarePip(int fare, String blow) {
    return '$fare : $blow';
  }

  @override
  String get crossingFarePaidShout => 'Tu paies l\'obole';

  @override
  String crossingLandedShout(String landing) {
    return '$landing !';
  }

  @override
  String get traitContractsTitle => 'Contrats';

  @override
  String traitContractsHint(int debt) {
    return 'Il tend des Contrats. Chacun de ceux que vous signez vous coûte $debt PV à la fin de chaque tour ennemi, à travers l\'Armure, tant qu\'il vit. Celui que vous refusez, il le signe à votre place après son action.';
  }

  @override
  String traitContractsOffer(
    String contract,
    String heroGain,
    String bearerGain,
  ) {
    return 'Tendu : $contract. Signé par vous : $heroGain. Signé par lui : $bearerGain.';
  }

  @override
  String traitContractsOwed(String contracts, int debt) {
    return 'Vous avez signé : $contracts. Dette : $debt PV par tour.';
  }

  @override
  String traitContractsHeld(String contracts) {
    return 'Il a signé : $contracts.';
  }

  @override
  String contractGainMight(int value) {
    return '+$value Puissance';
  }

  @override
  String contractGainMana(int value) {
    return '+$value mana par tour';
  }

  @override
  String contractGainHits(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '+$value coups',
      one: '+1 coup',
    );
    return '$_temp0';
  }

  @override
  String contractGainHeal(int percent) {
    return 'Rend $percent % des PV max';
  }

  @override
  String contractHpGain(int value) {
    return '+$value PV';
  }

  @override
  String contractDebt(int debt) {
    return '−$debt PV par tour';
  }

  @override
  String contractSignedByBearer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Signés par lui',
      one: 'Signé par lui',
    );
    return '$_temp0';
  }

  @override
  String get contractCardHint =>
      'Le signer est gratuit, et ce n\'est pas jouer une carte.';

  @override
  String contractCardSigned(String gain, int debt) {
    return 'Signé : $gain, contre $debt PV à la fin de chaque tour ennemi, à travers l\'Armure, tant qu\'il vit.';
  }

  @override
  String contractCardRefused(String gain) {
    return 'Refusé : il le signe à votre place après son action. Il y gagne $gain.';
  }

  @override
  String get sheetSummonedTitle => 'Invoqué';

  @override
  String get sheetSummonedHint =>
      'Ne rapporte ni XP ni or, et sa mort ne déclenche aucun effet « à chaque ennemi abattu ».';

  @override
  String get pieceBroken => 'Brisé';

  @override
  String get collapseTitle => 'Tombe en morceaux';

  @override
  String collapseHint(String pieces, int turns, int share) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns tours entiers',
      one: '1 tour entier',
    );
    return 'À 0 PV la première fois, il se brise : $pieces. Tous brisés, il est vaincu ; sinon il se relève après $_temp0, à $share % de ses PV.';
  }

  @override
  String get risenTitle => 'Relevé';

  @override
  String get risenHint => 'Sa prochaine chute est la dernière.';

  @override
  String risenArmorHint(int armor) {
    return 'Il reprend $armor d\'Armure à chaque tour.';
  }

  @override
  String get pieceTitle => 'Une fois brisé';

  @override
  String pieceShareHint(int broken, int share) {
    return 'Il se relèvera à $broken % de ses PV au lieu de $share %.';
  }

  @override
  String pieceArmorHint(int armor) {
    return 'Il n\'aura plus $armor d\'Armure à chaque tour.';
  }

  @override
  String pieceAttackHint(int percent) {
    return 'Ses coups seront réduits à $percent %.';
  }

  @override
  String get sheetIntentNone => 'N\'agit pas.';

  @override
  String lootTitle(int gold) {
    return 'Butin : $gold or';
  }

  @override
  String get lootHint => 'L\'or volé est perdu.';

  @override
  String get lootReturnedHint => 'À sa mort, tout cet or revient au héros.';

  @override
  String get sheetSectionTraits => 'TRAITS';

  @override
  String get floatDodge => 'Esquive !';

  @override
  String get floatRiposte => 'Riposte !';

  @override
  String get sheltered => 'À l\'abri';

  @override
  String get shelteredHint =>
      'Aucun dégât ne l\'atteint jusqu\'à la fin de son tour.';

  @override
  String floatGoldLost(int gold) {
    return '−$gold or';
  }

  @override
  String floatGoldReturned(int gold) {
    return '+$gold or';
  }

  @override
  String get intentNameDevastatingAttack => 'Attaque Dévastatrice';

  @override
  String get intentNameHeavyAttack => 'Attaque Lourde';

  @override
  String get intentNameAttack => 'Attaque';

  @override
  String get intentNameQuickAttack => 'Attaque Rapide';

  @override
  String get intentNameDefend => 'Défense';

  @override
  String get intentNameBuff => 'Buff Puissance';

  @override
  String get intentNameBreakArmor => 'Brise-armure';

  @override
  String get intentNameSummon => 'Invocation';

  @override
  String get intentNameHeal => 'Soin';

  @override
  String get intentNameWindUp => 'Élan';

  @override
  String get intentNameMark => 'Marque';

  @override
  String get intentNameCountdown => 'Éclosion';

  @override
  String get intentNameReflect => 'Reflet';

  @override
  String get intentNameDevour => 'Festin';

  @override
  String get intentNamePiercingAttack => 'Attaque perçante';

  @override
  String intentIgnoringArmor(String sentence) {
    return '$sentence, en ignorant son armure.';
  }

  @override
  String sheetIntentAttack(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'Attaquera le héros pour $value dégâts.',
      one: 'Attaquera le héros pour 1 dégât.',
    );
    return '$_temp0';
  }

  @override
  String sheetIntentMultiAttack(int value, int hits) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return 'Attaquera le héros $hits fois, pour $_temp0 par coup.';
  }

  @override
  String sheetIntentDefend(int value) {
    return 'Gagnera $value d\'Armure.';
  }

  @override
  String sheetIntentBuff(int value) {
    return 'Gagnera $value de Puissance.';
  }

  @override
  String sheetIntentBreakArmor(int value) {
    return 'Brisera jusqu\'à $value d\'Armure du héros, sans toucher ses PV.';
  }

  @override
  String sheetIntentSummon(
    String summoned,
    int current,
    int max,
    String gender,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'une',
      'other': 'un',
    });
    return 'Invoquera $_temp0 $summoned à ses côtés ($current sur $max).';
  }

  @override
  String get sheetIntentNoAlly => 'N\'aura plus d\'allié à soutenir.';

  @override
  String sheetIntentHeal(String target, int value) {
    return 'Soignera $target de $value PV.';
  }

  @override
  String sheetIntentHealSelf(int value) {
    return 'Se soignera de $value PV.';
  }

  @override
  String sheetIntentWindUp(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    return 'Prépare son coup : il frappera pour $_temp0 au tour d\'après.';
  }

  @override
  String sheetIntentMultiWindUp(int value, int hits) {
    return 'Prépare son coup : il frappera pour $value×$hits dégâts au tour d\'après.';
  }

  @override
  String sheetIntentMark(int value, String turns) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value dégâts',
      one: '1 dégât',
    );
    String _temp1 = intl.Intl.selectLogic(turns, {
      '1': 'du prochain tour',
      '2': 'du deuxième tour',
      'other': 'du ${turns}e tour',
    });
    return 'Marquera le héros : $_temp0 à la fin $_temp1 du héros.';
  }

  @override
  String sheetIntentGiveArmor(String target, int value) {
    return 'Donnera $value d\'Armure à $target.';
  }

  @override
  String sheetIntentGiveMight(String target, int value) {
    return 'Donnera $value de Puissance à $target.';
  }

  @override
  String sheetIntentAttackAfflictTwice(
    int value,
    int amount,
    String status,
    int otherAmount,
    String otherStatus,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'Attaquera le héros pour $value dégâts et lui posera $amount $status et $otherAmount $otherStatus.',
      one:
          'Attaquera le héros pour 1 dégât et lui posera $amount $status et $otherAmount $otherStatus.',
    );
    return '$_temp0';
  }

  @override
  String sheetIntentAttackAfflict(int value, int amount, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'Attaquera le héros pour $value dégâts et lui posera $amount $status.',
      one: 'Attaquera le héros pour 1 dégât et lui posera $amount $status.',
    );
    return '$_temp0';
  }

  @override
  String sheetIntentAttackDrain(int value, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'Attaquera le héros pour $value dégâts et se soignera de $percent % des PV qu\'il lui fera perdre.',
      one:
          'Attaquera le héros pour 1 dégât et se soignera de $percent % des PV qu\'il lui fera perdre.',
    );
    return '$_temp0';
  }

  @override
  String sheetIntentAttackCover(int value, int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other:
          'Attaquera le héros pour $value dégâts et gagnera $amount d\'Armure.',
      one: 'Attaquera le héros pour 1 dégât et gagnera $amount d\'Armure.',
    );
    return '$_temp0';
  }

  @override
  String sheetIntentAttackSteal(int value, int gold) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: 'Attaquera le héros pour $value dégâts et lui volera $gold or.',
      one: 'Attaquera le héros pour 1 dégât et lui volera $gold or.',
    );
    return '$_temp0';
  }

  @override
  String get sheetIntentWaiting => 'Intention pas encore connue.';

  @override
  String sheetIntentRuleWeighted(String options) {
    return 'Choisit au hasard : $options.';
  }

  @override
  String intentRuleOptionFirst(String label, int weight, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      weight,
      locale: localeName,
      other: '$weight chances',
      one: '1 chance',
    );
    return '$label ($_temp0 sur $total)';
  }

  @override
  String intentRuleOption(String label, int weight, int total) {
    return '$label ($weight sur $total)';
  }

  @override
  String get intentRuleOr => 'ou';

  @override
  String sheetIntentRuleConditional(
    String max,
    String summonedPlural,
    String label,
  ) {
    String _temp0 = intl.Intl.selectLogic(max, {
      '1': 'un',
      '2': 'deux',
      '3': 'trois',
      'other': '$max',
    });
    return 'Invoque tant qu\'il a moins de $_temp0 $summonedPlural ; sinon, $label.';
  }

  @override
  String sheetIntentRuleConditionalOne(String summoned, String label) {
    return 'Invoque s\'il n\'a pas de $summoned ; sinon, $label.';
  }

  @override
  String sheetRuleHeal(String target) {
    return 'Soigne $target';
  }

  @override
  String sheetRuleMight(int value, String target) {
    return 'Puissance +$value à $target';
  }

  @override
  String get sheetRuleTargetMostWounded => 'l\'allié le plus blessé';

  @override
  String get sheetRuleTargetStrongest => 'l\'allié qui frappe le plus fort';

  @override
  String sheetRuleTargetMostWoundedMin(int minLost) {
    return 'l\'allié le plus blessé, s\'il a perdu au moins $minLost % de ses PV';
  }

  @override
  String sheetIntentRuleTargetNext(String first, String next) {
    return '$first ; sinon, $next';
  }

  @override
  String sheetIntentRuleTarget(String clauses, String label) {
    return '$clauses ; sans allié, $label.';
  }

  @override
  String sheetPhaseNext(int below, String name, String intents) {
    return 'Sous $below % de ses PV, $name : $intents';
  }

  @override
  String get sheetPhaseCuts => 'Interrompt l\'action annoncée.';

  @override
  String sheetPhaseRiposte(int amount, String status) {
    return 'Sa riposte posera $amount $status.';
  }

  @override
  String sheetPhaseSisters(int below, String withMinion, String without) {
    return 'Sous $below % de ses PV : $withMinion s\'il lui reste un petit, sinon $without.';
  }

  @override
  String sheetPhaseCurrent(String icon, String state, String intents) {
    return '$icon $state : $intents';
  }

  @override
  String sheetPhaseSequence(String intents) {
    return '$intents.';
  }

  @override
  String get sheetPhaseThen => 'puis';

  @override
  String sheetPhaseEveryTurn(String label) {
    return '$label, à chaque tour.';
  }

  @override
  String heroHpBar(int current, int max) {
    return '$current / $max PV';
  }

  @override
  String get signatureReady => 'prête';

  @override
  String signatureRechargeIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tours',
      one: '1 tour',
    );
    return 'dans $_temp0';
  }

  @override
  String sheetArmor(int value) {
    return 'Armure $value';
  }

  @override
  String sheetMight(int value) {
    return 'Puissance $value';
  }

  @override
  String get sheetSectionIntent => 'INTENTION';

  @override
  String get sheetSectionBonuses => 'BONUS';

  @override
  String get sheetSectionAlterations => 'ALTÉRATIONS';

  @override
  String sheetTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'encore $count tours',
      one: 'encore 1 tour',
    );
    return '$_temp0';
  }

  @override
  String tabBuff(String name, int value) {
    return '$name +$value';
  }

  @override
  String tabDebuff(String name, int value) {
    return '$name $value';
  }

  @override
  String tabChargePoints(String name, int points, int threshold) {
    return '$name $points/$threshold';
  }

  @override
  String tabChargeOpen(String name, int points) {
    return '$name $points';
  }

  @override
  String get statusPassiveCounter => 'Compteur';

  @override
  String cardCostHp(int amount) {
    return 'Coûte $amount PV';
  }

  @override
  String cardCostArmor(int amount) {
    return 'Coûte $amount Armure';
  }

  @override
  String cardDescDamageHits(int amount, int hits) {
    return 'Inflige $amount dégâts $hits fois.';
  }

  @override
  String cardScaleArmor(String ratio) {
    return '+$ratio par point d\'Armure';
  }

  @override
  String cardScaleArmorPer(int per) {
    return '+1 par tranche de $per d\'Armure';
  }

  @override
  String cardScaleMissingHp(String ratio) {
    return '+$ratio par PV manquant';
  }

  @override
  String cardScaleMissingHpPer(int per) {
    return '+1 par tranche de $per PV manquants';
  }

  @override
  String cardScaleCardsPlayed(String ratio) {
    return '+$ratio par carte jouée ce tour';
  }

  @override
  String cardScaleCardsPlayedPer(int per) {
    return '+1 par tranche de $per cartes jouées ce tour';
  }

  @override
  String cardScaleEnemiesAlive(String ratio) {
    return '+$ratio par ennemi';
  }

  @override
  String cardScaleEnemiesAlivePer(int per) {
    return '+1 par tranche de $per ennemis';
  }

  @override
  String cardScaleTargetStatus(String ratio, String status) {
    return '+$ratio par point de $status de la cible';
  }

  @override
  String cardScaleTargetStatusPer(int per, String status) {
    return '+1 par tranche de $per points de $status de la cible';
  }

  @override
  String cardScaleTargetMissingHp(String ratio) {
    return '+$ratio par PV manquant de la cible';
  }

  @override
  String cardScaleTargetMissingHpPer(int per) {
    return '+1 par tranche de $per PV manquants de la cible';
  }

  @override
  String guarded(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'Protégée',
      'other': 'Protégé',
    });
    return '$_temp0';
  }

  @override
  String get guardedHint => 'Aucun dégât tant qu\'un autre ennemi est debout.';

  @override
  String stunned(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'Étourdie',
      'other': 'Étourdi',
    });
    return '$_temp0';
  }

  @override
  String get stunnedHint => 'Ne fait rien ce tour-ci.';

  @override
  String get rewindAgain => 'Encore';

  @override
  String get rewindAgainHint =>
      'Son attaque sera jouée deux fois. Gelé, le boss ne joue rien.';

  @override
  String get rewindDejaVu => 'Déjà-vu';

  @override
  String get rewindDejaVuHint =>
      'Au prochain tour, tu reprends la main de ce tour. Les cartes épuisées sont remplacées. Un étourdissement d\'ici là l\'annule.';

  @override
  String get tooltipFinalBossDesc =>
      'Le dernier combat. Gagne-le, et tu sors de la boucle.';

  @override
  String get flashesLabel => 'Flashs';

  @override
  String get flashesOff => 'Désactivés';

  @override
  String get flashesReduced => 'Réduits';

  @override
  String get flashesNormal => 'Normaux';

  @override
  String get dialogueSkip => 'Passer';

  @override
  String get portalGains => 'Gains';

  @override
  String get portalRisks => 'Risques';

  @override
  String get portalContinue => 'Continuer';

  @override
  String portalContinueHint(String place) {
    return 'Une boucle de plus, par $place';
  }

  @override
  String portalContinueGains(String places, int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    String _temp0 = intl.Intl.selectLogic(places, {
      '5': 'Cinq',
      'other': '$places',
    });
    return '$_temp0 lieux pour te renforcer. $pointsString points de plus si tu bats le boss final.';
  }

  @override
  String portalContinueRisks(int hp, int nextHp, int percent) {
    final intl.NumberFormat hpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String hpString = hpNumberFormat.format(hp);
    final intl.NumberFormat nextHpNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String nextHpString = nextHpNumberFormat.format(nextHp);

    return 'Le boss final passera de $hpString à $nextHpString PV et frappera $percent % plus fort.';
  }

  @override
  String get portalEnter => 'Entrer dans le Vide';

  @override
  String get portalEnterHint => 'Affronter ce qui tient la boucle';

  @override
  String get portalEnterGains =>
      'Bats le boss final, et tu sors de la boucle avec ton score.';

  @override
  String portalEnterRisks(String floors, int hp) {
    final intl.NumberFormat hpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String hpString = hpNumberFormat.format(hp);

    String _temp0 = intl.Intl.selectLogic(floors, {
      '10': 'Dix',
      'other': '$floors',
    });
    return '$_temp0 étages, un boss de $hpString PV, aucun retour. Si tu meurs, tu n\'auras pas de score.';
  }

  @override
  String get scoresTitle => 'Tu sors de la boucle';

  @override
  String scoresFreed(String gender, String boss) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'La $boss est libre.',
      'other': 'Le $boss est libre.',
    });
    return '$_temp0';
  }

  @override
  String scoresHero(String hero) {
    return '$hero';
  }

  @override
  String scoresLevel(int level) {
    return 'niveau $level';
  }

  @override
  String get scoresPlayTime => 'Durée';

  @override
  String scoresPlayTimeValue(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String scoresPlayTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get scoresTurns => 'Tours joués';

  @override
  String get scoresCardsPlayed => 'Cartes jouées';

  @override
  String get scoresDamageDealt => 'Dégâts infligés';

  @override
  String get scoresDamageTaken => 'Dégâts subis';

  @override
  String get scoresBiggestHit => 'Plus gros coup';

  @override
  String get scoresGoldGained => 'Or gagné';

  @override
  String get scoresRelics => 'Reliques';

  @override
  String get scoresDeckSize => 'Cartes du deck';

  @override
  String get scoresPlaces => 'Les lieux de la dernière boucle';

  @override
  String get scoresFinalBoss => 'Boss final vaincu';

  @override
  String get scoresLoops => 'Boucles osées en plus';

  @override
  String get scoresNoLoop => 'aucune';

  @override
  String get scoresBosses => 'Boss vaincus';

  @override
  String get scoresElites => 'Élites vaincues';

  @override
  String get scoresEnemies => 'Ennemis vaincus';

  @override
  String scoresCount(int count, int points) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '$countString × $pointsString';
  }

  @override
  String scoresNumber(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get scoresTotal => 'Score';

  @override
  String get scoresDebugRun => 'Run de debug';

  @override
  String get scoresClose => 'Fermer le livre';

  @override
  String get scoresPrice => 'Rien n\'échappe au Recommencement.';

  @override
  String scoresNextBoss(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'Elle t\'attendra au bout de la prochaine boucle.',
      'other': 'Il t\'attendra au bout de la prochaine boucle.',
    });
    return '$_temp0';
  }

  @override
  String scoresFinal(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'Score : $scoreString';
  }

  @override
  String get scoresHome => 'Accueil';
}
