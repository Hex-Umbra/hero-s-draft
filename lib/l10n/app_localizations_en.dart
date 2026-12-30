// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hero\'s Draft';

  @override
  String get worldMap => 'World Map';

  @override
  String mapTitle(String place, int act) {
    return '$place — Act $act';
  }

  @override
  String get shop => 'Shop';

  @override
  String get youAreDead => 'YOU ARE DEAD';

  @override
  String get mainMenu => 'Main Menu';

  @override
  String get changeClass => 'Change Class';

  @override
  String get currentLevel => 'Current Level';

  @override
  String get endTurn => 'End Turn';

  @override
  String get drawPileLabel => 'Draw';

  @override
  String get discardPileLabel => 'Discard';

  @override
  String get pause => 'PAUSE';

  @override
  String get resumeCombat => 'Resume Combat';

  @override
  String get playerTurn => 'PLAYER TURN';

  @override
  String get enemyTurn => 'ENEMY TURN';

  @override
  String get deckReshuffled => 'Discard pile reshuffled';

  @override
  String get notEnoughGold => 'Not enough gold!';

  @override
  String purchased(String item) {
    return 'Purchased: $item';
  }

  @override
  String get healApplied => 'Healing applied!';

  @override
  String get fullHp => 'You already have max HP!';

  @override
  String get cardsForSale => 'Cards for Sale';

  @override
  String get services => 'Services';

  @override
  String get healingPotion => 'Healing Potion';

  @override
  String restoresHp(int amount) {
    return 'Restores $amount HP';
  }

  @override
  String get leaveShop => 'Leave Shop';

  @override
  String get combatReward => 'COMBAT REWARD';

  @override
  String rewardCardFound(String cardName) {
    return '🃏 Card found: $cardName';
  }

  @override
  String get chooseUpgrade => 'Choose an upgrade for your hero';

  @override
  String get nextAction => 'Next action';

  @override
  String get myDeck => 'My Deck';

  @override
  String get stats => 'Stats';

  @override
  String get relics => 'Relics';

  @override
  String get chances => 'Chances';

  @override
  String goldCount(int count) {
    return 'Gold: $count';
  }

  @override
  String get heroStatsTitle => 'Hero Statistics';

  @override
  String get classPassive => 'Class Passive';

  @override
  String passiveMasteryCurrent(String effect) {
    return 'Mastery: $effect';
  }

  @override
  String passiveMasteryAtStart(int mastery, String effect) {
    String _temp0 = intl.Intl.pluralLogic(
      mastery,
      locale: localeName,
      other: 'Mastery $mastery: $effect',
      zero: 'Mastery 0 at start: $effect',
    );
    return '$_temp0';
  }

  @override
  String get passivesLabel => 'Passives';

  @override
  String get passiveTriggerStartOfTurn => 'Start of turn';

  @override
  String get passiveTriggerEndOfTurn => 'End of turn';

  @override
  String get passiveTriggerDamageTaken => 'When your Block absorbs damage';

  @override
  String get passiveTriggerAttackPlayed => 'When you play an Attack';

  @override
  String get passiveTriggerSkillPlayed => 'When you play a Skill';

  @override
  String get passiveTriggerDamagingCardPlayed => 'When you play a damage card';

  @override
  String get passiveTriggerEnemyKilled => 'When an enemy is slain';

  @override
  String get passiveTriggerCardPlayed => 'When you play a card';

  @override
  String get passiveTriggerPowerPlayed => 'When you play a Power';

  @override
  String get passiveTriggerStartOfCombat => 'Start of combat';

  @override
  String get passiveTriggerStartOfRun => 'Start of run';

  @override
  String passiveMasteryAt(int mastery) {
    return 'Mastery $mastery:';
  }

  @override
  String get relicInventory => 'Relic Inventory';

  @override
  String get emptyInventory => 'Your inventory is empty';

  @override
  String get luckPercentageTitle => 'Rarity Loot Rates';

  @override
  String currentLuck(int luck) {
    return 'Your Luck: $luck';
  }

  @override
  String luckLevelRewardSubtitle(String mythicNames) {
    return 'Chances of getting each option rarity when leveling up (mythic options, rolled separately: $mythicNames)';
  }

  @override
  String get legendTitle => 'LEGEND';

  @override
  String get legendCombat => 'Normal Combat';

  @override
  String get legendElite => 'Elite Combat';

  @override
  String get legendShop => 'Merchant Shop';

  @override
  String get legendRest => 'Rest Camp';

  @override
  String get legendEvent => 'Unknown Event';

  @override
  String get legendBossCards => 'Boss (Cards Reward)';

  @override
  String get legendBossXp => 'Boss (3x XP)';

  @override
  String get legendBossRelic => 'Boss (Relic Reward)';

  @override
  String get legendBossHead => 'The head: the boss to face';

  @override
  String get legendRewardCards => 'Reward: Cards';

  @override
  String get legendRewardXp => 'Reward: XP & Gold x3';

  @override
  String get legendRewardRelic => 'Reward: Relic';

  @override
  String get bossRewardCards => 'Cards Reward';

  @override
  String get bossRewardXp => '3x XP';

  @override
  String get bossRewardRelic => 'Relic Reward';

  @override
  String tooltipBossNamed(String name, String reward) {
    return '$name ($reward)';
  }

  @override
  String get tooltipCombatTitle => 'Normal Combat';

  @override
  String get tooltipCombatDesc =>
      'Face a standard monster to earn cards and gold.';

  @override
  String get tooltipEliteTitle => 'Elite Combat';

  @override
  String get tooltipEliteDesc =>
      'A much tougher fight: a guaranteed relic, and a card — sometimes two.';

  @override
  String get tooltipShopTitle => 'Merchant Shop';

  @override
  String get tooltipShopDesc =>
      'Spend your hard-earned gold to buy cards and potions.';

  @override
  String get tooltipRestTitle => 'Rest Camp';

  @override
  String get tooltipRestDesc => 'Rest to recover 30% of your max HP.';

  @override
  String get tooltipEventTitle => 'Unknown Event';

  @override
  String get tooltipEventDesc =>
      'Who knows what surprises or dangers await here?';

  @override
  String get tooltipBossTitle => 'Boss Combat';

  @override
  String get tooltipBossDesc =>
      'Defeat the guardian of this floor to complete the act!';

  @override
  String get tooltipBossXpDesc =>
      'Triple XP and gold, and one rune in your deck gains a level, if any still can.';

  @override
  String actLevel(int act, int level) {
    return 'Act $act - Level: $level';
  }

  @override
  String get enemyIntents => 'Enemy Intentions';

  @override
  String get waitingIntents => 'Waiting...';

  @override
  String get manaWarning => 'No mana left.\nEnd your turn?';

  @override
  String get remainingManaWarning => 'Mana remaining.\nEnd your turn?';

  @override
  String manaReserveNextTurn(int count) {
    return '+$count next turn';
  }

  @override
  String manaReserveNextTurnCapped(int count) {
    return '+$count next turn (cap)';
  }

  @override
  String manaReserveWarning(int count) {
    return '$count Mana in reserve.\nEnd your turn?';
  }

  @override
  String manaReserveFullWarning(int count) {
    return 'Reserve full: $count Mana.\nEnd your turn?';
  }

  @override
  String turnCount(int count) {
    return 'Turn $count';
  }

  @override
  String get pauseTitle => 'PAUSE';

  @override
  String get backToMainMenu => 'Back to Main Menu';

  @override
  String get relicTriggerRun => 'Run Start';

  @override
  String get relicTriggerCombat => 'Combat Start';

  @override
  String get relicTriggerTurnStart => 'Turn Start';

  @override
  String get relicTriggerTurnEnd => 'Turn End';

  @override
  String get relicTriggerCardPlayed => 'Card Played';

  @override
  String get relicTriggerEnemyKilled => 'Enemy Killed';

  @override
  String get relicTriggerDamagingCardPlayed => 'Damage Card Played';

  @override
  String get rarityCommon => 'Common';

  @override
  String get rarityUncommon => 'Uncommon';

  @override
  String get rarityRare => 'Rare';

  @override
  String get rarityEpic => 'Epic';

  @override
  String get rarityLegendary => 'Legendary';

  @override
  String get tooltipHpTitle => 'Hit Points (HP)';

  @override
  String get mightTargetAttackShort => 'Attacks';

  @override
  String get mightTargetSkillShort => 'Skills';

  @override
  String get mightTargetAlterationShort => 'Alterations';

  @override
  String get mightTargetAttackLong => 'your Attack damage';

  @override
  String get mightTargetSkillLong => 'your Skill damage';

  @override
  String get mightTargetAlterationLong => 'your alterations';

  @override
  String get listJoinAnd => 'and';

  @override
  String mightTargetsSentence(String targets) {
    return 'Your Might strengthens $targets.';
  }

  @override
  String statRuleConvertArmorToMight(int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Their Armor becomes Might for $duration turns.',
      one: 'Their Armor becomes Might for one turn.',
    );
    return '$_temp0';
  }

  @override
  String statRuleConvertManaToMight(int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'Their Mana becomes Might for $duration turns.',
      one: 'Their Mana becomes Might for one turn.',
    );
    return '$_temp0';
  }

  @override
  String statRuleRatioArmor(int percent, int amount, int converted) {
    return 'Rate: $percent%, rounded up — $amount Armor → $converted Might.';
  }

  @override
  String statRuleRatioMana(int percent, int amount, int converted) {
    return 'Rate: $percent%, rounded up — $amount Mana → $converted Might.';
  }

  @override
  String get statRuleArmorToMightTitle => 'ARMOR → MIGHT';

  @override
  String get statRuleManaToMightTitle => 'MANA → MIGHT';

  @override
  String get tooltipManaTitle => 'Mana';

  @override
  String get cardTypeAttack => 'Attack';

  @override
  String get cardTypeSkill => 'Skill';

  @override
  String get cardTypePower => 'Power';

  @override
  String get cardTypeStatus => 'Status';

  @override
  String get oncePlayed => 'ONCE PLAYED';

  @override
  String get exhaustWarning => '⚠️ ONCE PLAYED (Exhaust)';

  @override
  String intentDevastatingAttack(int value) {
    return 'Devastating Attack: $value';
  }

  @override
  String intentHeavyAttack(int value) {
    return 'Heavy Attack: $value';
  }

  @override
  String intentAttack(int value) {
    return 'Attack: $value';
  }

  @override
  String intentQuickAttack(int value) {
    return 'Quick Attack: $value';
  }

  @override
  String intentDefend(int value) {
    return 'Defend: +$value';
  }

  @override
  String intentBuff(int value) {
    return 'Buff Might: +$value';
  }

  @override
  String intentBreakArmor(int value) {
    return 'Armor Break: $value';
  }

  @override
  String intentPiercingAttack(int value) {
    return 'Piercing Attack: $value';
  }

  @override
  String intentSummon(int value) {
    return 'Summon: +$value';
  }

  @override
  String intentHeal(int value) {
    return 'Heal: +$value';
  }

  @override
  String cardDescDamage(int amount) {
    return 'Deals $amount damage.';
  }

  @override
  String cardDescDamageAll(int amount) {
    return 'Deals $amount damage to all enemies.';
  }

  @override
  String cardDescHeal(int amount) {
    return 'Heals $amount HP.';
  }

  @override
  String cardDescArmor(int amount) {
    return 'Gives $amount Block.';
  }

  @override
  String cardDescGainMana(int amount) {
    return 'Gains $amount Mana.';
  }

  @override
  String cardDescDraw(int amount) {
    return 'Draws $amount cards.';
  }

  @override
  String cardDescStatusMight(int amount, int duration) {
    return 'Gains $amount Might for $duration turns.';
  }

  @override
  String cardDescStatusArmorRegen(int amount, int duration) {
    return 'For $duration turns, gains $amount Block at turn start.';
  }

  @override
  String cardDescStatusPoison(int amount) {
    return 'Applies $amount Poison.';
  }

  @override
  String cardDescStatusPoisonDuration(int amount, int duration) {
    return 'Applies $amount Poison for $duration turns.';
  }

  @override
  String cardDescStatusWeakness(int amount) {
    return 'Applies $amount Weakness.';
  }

  @override
  String cardDescStatusWeaknessDuration(int amount, int duration) {
    return 'Applies $amount Weakness for $duration turns.';
  }

  @override
  String cardDescStatusVulnerable(int amount) {
    return 'Applies $amount Vulnerable.';
  }

  @override
  String cardDescStatusVulnerableDuration(int amount, int duration) {
    return 'Applies $amount Vulnerable for $duration turns.';
  }

  @override
  String cardDescStatusMightRegen(int amount, int duration) {
    return 'Gains $amount Might Awakening for $duration turns.';
  }

  @override
  String cardDescStatusManaRegen(int amount, int duration) {
    return 'For $duration turns, gains $amount Mana at turn start.';
  }

  @override
  String cardDescStatusHpRegen(int amount, int duration) {
    return 'For $duration turns, heals $amount HP at turn start.';
  }

  @override
  String cardDescStatusCharge(int amount, String name) {
    return 'Applies $amount $name.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get continueGame => 'Continue';

  @override
  String get newGameOverwriteTitle => 'New Game';

  @override
  String get newGameOverwriteMessage =>
      'A game is currently in progress. Starting a new one will permanently erase your current progress. Continue?';

  @override
  String get newGameOverwriteConfirm => 'Overwrite and continue';

  @override
  String get missingItemsTitle => 'Save restored';

  @override
  String missingItemsMessage(Object items) {
    return 'Some items are no longer available due to an update and have been removed: $items. Your progress has been kept.';
  }

  @override
  String get newerSaveTitle => 'Game from a newer version';

  @override
  String get newerSaveMessage =>
      'This game was saved by a newer version of the game. It has been kept: open that version to resume it.';

  @override
  String get ok => 'OK';

  @override
  String get shopExpanded => 'Shop expanded permanently!';

  @override
  String get shopRerolled => 'Cards renewed!';

  @override
  String get chooseCardToPurge => 'Choose a card to purge';

  @override
  String get cardPurged => 'Card purged!';

  @override
  String get chooseCardToClone => 'Choose a card to clone';

  @override
  String get runeCapTitle => 'Choose the rune whose cap rises';

  @override
  String runeCapLine(int from, int to) {
    return 'Max level $from → $to';
  }

  @override
  String runeCapRaised(String runeName, int level) {
    return '$runeName can now reach level $level.';
  }

  @override
  String get cardCloned => 'Card cloned!';

  @override
  String get noCardsInStock => 'Out of stock!';

  @override
  String levelLabel(int level) {
    return 'Lvl. $level';
  }

  @override
  String get shopReroll => 'Reroll';

  @override
  String get shopRerollDesc => 'Reroll cards for sale';

  @override
  String get shopPurge => 'Purge';

  @override
  String get shopPurgeDesc => 'Remove a card from your deck';

  @override
  String get shopExpand => 'Expand Shop';

  @override
  String get shopExpandDesc => 'Permanently add 1 more card for sale';

  @override
  String get shopClone => 'Mirror Magic';

  @override
  String get shopCloneDesc => 'Clone a card from your deck';

  @override
  String get shopDeckCopy => 'COPY FROM YOUR DECK';

  @override
  String get shopDeckCopyDesc => 'Same rarity, without its runes.';

  @override
  String get targetSingleEnemy => 'Single enemy';

  @override
  String get targetAllEnemies => 'All enemies';

  @override
  String get targetSelf => 'Self';

  @override
  String get targetNone => 'None';

  @override
  String get restCampTitle => 'REST CAMP';

  @override
  String get restCampSubtitle => 'The crackling fire calms you...';

  @override
  String get restCampRest => 'REST';

  @override
  String restCampRestDesc(int amount) {
    return 'Restores 30% of Max HP ($amount HP)';
  }

  @override
  String get restCampSharpen => 'SHARPEN';

  @override
  String get restCampSharpenDesc =>
      'One rune on one of your cards gains a level, for gold.';

  @override
  String get restCampSharpenNone => 'No rune in your deck can gain a level.';

  @override
  String get restCampRemove => 'REMOVE';

  @override
  String get restCampRemoveDesc => 'Permanently remove a card from your deck.';

  @override
  String get restCampProceed => 'PROCEED ONWARD';

  @override
  String restCampSnackbarHeal(int amount) {
    return 'Rest complete. You recovered $amount HP.';
  }

  @override
  String restCampSnackbarSharpen(String runeName, int level, String cardName) {
    return '$runeName reaches level $level on $cardName!';
  }

  @override
  String restCampSnackbarRemove(String cardName) {
    return '$cardName was removed from your deck.';
  }

  @override
  String get restCampSharpenTitle => 'SHARPEN A RUNE';

  @override
  String get restCampSharpenSubtitle =>
      'Choose a card, then the rune that gains a level.';

  @override
  String get forgeNoEligibleRune => 'No rune can be added to this card.';

  @override
  String get restCardSelectionDeckEmpty => 'Your deck is empty';

  @override
  String sharpenAction(int cost) {
    return 'Sharpen — $cost gold';
  }

  @override
  String sharpenLevel(int from, int to) {
    return 'Level $from → $to';
  }

  @override
  String get runeMaxLevel => 'Max level';

  @override
  String get wellTitle => 'EXCHANGE WELL';

  @override
  String get wellName => 'Exchange Well';

  @override
  String get wellDesc => 'Swap one of a card\'s runes for another, for gold.';

  @override
  String get wellEmpty => 'No card in your deck carries a rune to swap.';

  @override
  String get wellPickCard => 'Choose a card, then the rune to give up.';

  @override
  String get wellNoOption => 'No other rune can replace it.';

  @override
  String wellReceive(int level) {
    return 'Received at level $level';
  }

  @override
  String wellExchange(int cost) {
    return 'Swap — $cost gold';
  }

  @override
  String wellDone(String oldRune, String newRune, int level) {
    return '$oldRune becomes $newRune (level $level).';
  }

  @override
  String get wellLeave => 'Leave the Well';

  @override
  String get restCampRemoveTitle => 'REMOVE A CARD';

  @override
  String get restCampRemoveSubtitle =>
      'Choose a card to permanently remove from your deck.';

  @override
  String draftDeckLotSection(String passive) {
    return '$passive cards';
  }

  @override
  String get draftDeckNeutralSection => 'Neutral cards';

  @override
  String draftDeckQuota(int picked, int quota) {
    return '$picked/$quota';
  }

  @override
  String get draftDeckProceed => 'ENTER THE UMBRA';

  @override
  String draftDeckSnackbarMaxLot(int quota) {
    return 'You already picked your $quota passive cards.';
  }

  @override
  String draftDeckSnackbarMaxNeutral(int quota) {
    return 'You already picked your $quota neutral cards.';
  }

  @override
  String heroSelectPickHint(String word) {
    String _temp0 = intl.Intl.selectLogic(word, {
      'one': 'Pick one.',
      'two': 'Pick two.',
      'three': 'Pick three.',
      'four': 'Pick four.',
      'five': 'Pick five.',
      'other': 'Pick your cards.',
    });
    return '$_temp0';
  }

  @override
  String get heroSelectPassivesLabel => 'Passives — pick one';

  @override
  String heroSelectLotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get heroSelectTitle => 'Choose your hero';

  @override
  String get heroSelectDeckTitle => 'Your starting deck';

  @override
  String get heroSelectSlotNeutral => 'neutral';

  @override
  String get heroSelectSignatureHeader => 'Signature';

  @override
  String get heroSelectCostHeader => 'Cost';

  @override
  String get heroSelectCooldownHeader => 'Cooldown';

  @override
  String get heroSelectEffectHeader => 'Effect';

  @override
  String get heroStatMaxHp => 'Max HP';

  @override
  String get heroStatMana => 'Mana';

  @override
  String get heroStatMastery => 'Mastery';

  @override
  String get heroStatCrit => 'Critical';

  @override
  String get heroStatLuck => 'Luck';

  @override
  String mergeLabel(int count) {
    return 'MERGE ($count)';
  }

  @override
  String get mergePossible => 'Merge possible';

  @override
  String mergeMoreRequired(int count) {
    return '$count more required';
  }

  @override
  String get confirmMerge => 'Confirm Merge';

  @override
  String mergeRunesLabel(String runes) {
    return 'Runes: $runes';
  }

  @override
  String get mergeRunesNone => 'Runes: none';

  @override
  String get fusionRuneTitle => 'MERGE — CHOOSE A RUNE';

  @override
  String get fusionRuneSubtitle =>
      'The card keeps its three copies\' runes and gains one more, at level 1.';

  @override
  String get fusionRuneChoose => 'Choose';

  @override
  String get tooltipRunes => 'Runes:';

  @override
  String statusName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'poison': 'Poison',
      'might': 'Might',
      'weakness': 'Weakness',
      'vulnerable': 'Vulnerable',
      'might_regen': 'Might Awakening',
      'mana_regen': 'Mana Spring',
      'armor_regen': 'Plated Armor',
      'hp_regen': 'Life Spring',
      'lifesteal': 'Lifesteal',
      'crit_chance': 'Critical (Relic)',
      'mastery': 'Mastery (Relic)',
      'kunai_charge': 'Kunai Charge',
      'shuriken_charge': 'Shuriken Charge',
      'pen_nib_charge': 'Pen Nib Charge',
      'incense_charge': 'Incense Burner Charge',
      'mark': 'Mark',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String intentSkipped(String state) {
    return '$state: does nothing this turn';
  }

  @override
  String intentAttackExplanation(String enemy, int value) {
    return 'On its turn, $enemy will attack the hero for $value damage.';
  }

  @override
  String intentDefendExplanation(String enemy, int value) {
    return 'On its turn, $enemy will gain $value Armor.';
  }

  @override
  String intentBuffExplanation(String enemy, int value) {
    return 'On its turn, $enemy will gain $value Might.';
  }

  @override
  String intentBreakArmorExplanation(String enemy, int value) {
    return 'On its turn, $enemy will break up to $value of the hero\'s Armor, without touching their HP.';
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
    return 'On its turn, $enemy will summon a $summoned at its side ($current of $max).';
  }

  @override
  String intentNoAllyExplanation(String enemy) {
    return 'On its turn, $enemy will have no ally left to support.';
  }

  @override
  String intentHealExplanation(String enemy, String target, int value) {
    return 'On its turn, $enemy will heal $target for $value HP.';
  }

  @override
  String intentHealSelfExplanation(String enemy, int value) {
    return 'On its turn, $enemy will heal itself for $value HP.';
  }

  @override
  String intentGiveArmorExplanation(String enemy, String target, int value) {
    return 'On its turn, $enemy will give $target $value Armor.';
  }

  @override
  String get intentAllOthers => 'all the others';

  @override
  String intentGiveMightExplanation(String enemy, String target, int value) {
    return 'On its turn, $enemy will give $target $value Might.';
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
    return 'On its turn, $enemy will attack the hero for $value damage and apply $amount $status and $otherAmount $otherStatus.';
  }

  @override
  String intentLabelHits(String name, int value, int hits) {
    return '$name: $value×$hits';
  }

  @override
  String intentLabelValue(String name, int value) {
    return '$name: $value';
  }

  @override
  String intentWindUpExplanation(String enemy, int value) {
    return 'On its turn, $enemy winds up: it will strike for $value damage the turn after.';
  }

  @override
  String intentMultiWindUpExplanation(String enemy, int value, int hits) {
    return 'On its turn, $enemy winds up: it will strike for $value×$hits damage the turn after.';
  }

  @override
  String intentMarkExplanation(String enemy, int value, String turns) {
    String _temp0 = intl.Intl.selectLogic(turns, {
      '1': 'next',
      '2': 'second',
      '3': 'third',
      'other': '${turns}th',
    });
    return 'On its turn, $enemy will mark the hero: $value damage at the end of their $_temp0 turn.';
  }

  @override
  String intentCountdown(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value turns',
      one: '1 turn',
    );
    return 'Hatching: $_temp0';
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
      other: '$value turns',
      one: '1 turn',
    );
    return 'In $_temp0, a $hatchling will hatch: $hp HP, attack $attack. Each egg destroyed weakens it.';
  }

  @override
  String intentDevour(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '+$value HP',
      zero: '0 HP',
    );
    return 'Feast: $_temp0';
  }

  @override
  String intentDevourSentence(String target) {
    return 'Will devour one of its young ($target) and regain its remaining HP.';
  }

  @override
  String intentNoPreyBlow(String name, String damage, int total) {
    return 'With no young left, $name: $damage damage.';
  }

  @override
  String intentPreyLostBlow(String name, String damage, int total) {
    return 'Loses its turn. Next turn, $name: $damage damage.';
  }

  @override
  String get intentNoPreySentence => 'Will have no young left to devour.';

  @override
  String get intentNeedsArmor =>
      'Cancelled if it has no Armor left at the end of your turn.';

  @override
  String get intentWatching => '… it watches you';

  @override
  String get intentReflectEmpty =>
      'Watches the hero, sending nothing back this turn.';

  @override
  String intentReflectSentence(String gestures) {
    return 'Sends the hero\'s last cards back: $gestures.';
  }

  @override
  String intentReflectBlows(int hits, int value) {
    String _temp0 = intl.Intl.pluralLogic(
      hits,
      locale: localeName,
      other: '$hits hits',
      one: 'one hit',
    );
    return '$_temp0 of $value damage';
  }

  @override
  String intentReflectArmor(int value) {
    return '$value Armor for itself';
  }

  @override
  String intentReflectMight(int value) {
    return '$value Might, lost with no hit to strengthen';
  }

  @override
  String get intentThenBuries => 'Then buries the marked card.';

  @override
  String get intentStealsCard => 'steals a card';

  @override
  String get intentThenStealsCard =>
      'Then steals the last card the hero played.';

  @override
  String get intentPitFull => 'The pit is full: it only strikes.';

  @override
  String get intentNoMarkedCard => 'No marked card.';

  @override
  String intentPerBuried(int value) {
    return 'Includes $value per buried card.';
  }

  @override
  String intentPerFault(int value) {
    return 'Includes $value per fault.';
  }

  @override
  String intentInnocent(int value, String status) {
    return 'No faults: $value $status on it.';
  }

  @override
  String intentFaultCost(String name, int value) {
    return '$name: +$value damage per fault.';
  }

  @override
  String faultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faults',
      one: '1 fault',
    );
    return '$_temp0';
  }

  @override
  String get lawAttacks => 'Forbidden: Attacks';

  @override
  String get lawSkills => 'Forbidden: Skills';

  @override
  String intentFromCoins(int value) {
    return 'Includes $value from the gold in its sack.';
  }

  @override
  String intentThenBursts(int gold) {
    return 'Then its sack bursts: the hero takes back $gold gold.';
  }

  @override
  String get pitTitle => 'The pit';

  @override
  String pitEffort(int value, int threshold) {
    return '$value / $threshold this turn';
  }

  @override
  String get pitShoutBuried => 'Buried!';

  @override
  String get pitShoutUnearthed => 'Unearthed!';

  @override
  String get tollSilent => 'silent';

  @override
  String get tollShout => 'The knell tolls!';

  @override
  String tollShoutHp(int value) {
    return 'The knell tolls! −$value HP';
  }

  @override
  String rageShout(String shout, int value) {
    return '$shout +$value Might';
  }

  @override
  String get intentCancelled => 'Without Armor, this blow will not land.';

  @override
  String intentMultiAttackExplanation(String enemy, int value, int hits) {
    return 'On its turn, $enemy will attack the hero $hits times, for $value damage per hit.';
  }

  @override
  String intentWaitingExplanation(String enemy) {
    return 'The intent of $enemy is not known yet.';
  }

  @override
  String intentPercent(int percent) {
    return '$percent%';
  }

  @override
  String intentAttackAfflictExplanation(
    String enemy,
    int value,
    int amount,
    String status,
  ) {
    return 'On its turn, $enemy will attack the hero for $value damage and apply $amount $status.';
  }

  @override
  String intentAttackDrainExplanation(String enemy, int value, int percent) {
    return 'On its turn, $enemy will attack the hero for $value damage and heal for $percent% of the HP it takes.';
  }

  @override
  String intentAttackCoverExplanation(String enemy, int value, int amount) {
    return 'On its turn, $enemy will attack the hero for $value damage and gain $amount Armor.';
  }

  @override
  String intentAttackStealExplanation(String enemy, int value, int gold) {
    return 'On its turn, $enemy will attack the hero for $value damage and steal $gold gold.';
  }

  @override
  String deckTotalCards(int count) {
    return 'Total: $count cards';
  }

  @override
  String deckMergeConfirm(String cardName, int level, int nextLevel) {
    return 'Do you want to merge 3 copies of \"$cardName\" (Lvl. $level) to obtain a Lvl. $nextLevel copy?';
  }

  @override
  String deckMergeSuccess(String cardName, int level) {
    return 'Merge successful: $cardName is now Level $level!';
  }

  @override
  String rarityLevel(String rarity, int level) {
    return '$rarity - Lvl. $level';
  }

  @override
  String get merge => 'Merge';

  @override
  String get cardDictionary => 'Card Dictionary';

  @override
  String get statusCurses => 'STATUS / CURSES';

  @override
  String eventGainGold(int amount) {
    return '+$amount Gold';
  }

  @override
  String eventSpendGold(int amount) {
    return '-$amount Gold';
  }

  @override
  String eventLoseHp(int amount) {
    return '-$amount HP';
  }

  @override
  String eventGainHp(int amount) {
    return '+$amount HP';
  }

  @override
  String eventGainMaxHp(int amount) {
    return '+$amount Max HP';
  }

  @override
  String eventLoseMaxHp(int amount) {
    return '-$amount Max HP';
  }

  @override
  String eventGainMight(int amount) {
    return '+$amount Might';
  }

  @override
  String get eventGainRelic => '+1 Relic';

  @override
  String eventTradeRelic(String relic, int amount) {
    return 'Give up $relic: +$amount Gold';
  }

  @override
  String eventGiveRelic(String relic) {
    return 'Give up $relic';
  }

  @override
  String get eventNoRelicToGive => 'No relic to give up';

  @override
  String get eventNoRuneToSharpen => 'No rune to sharpen';

  @override
  String eventSharpenRune(int amount) {
    return '+$amount rune level';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get quitGame => 'Quit';

  @override
  String get audioSection => 'Audio';

  @override
  String get volumeMaster => 'Master volume';

  @override
  String get volumeSfx => 'Sound effects';

  @override
  String get volumeMusic => 'Music';

  @override
  String get muteAll => 'Mute all';

  @override
  String get journalSection => 'Run log';

  @override
  String get journalRecordToggle => 'Record my runs to help balance the game';

  @override
  String get journalExportButton => 'Export my run logs';

  @override
  String get journalExportEmpty => 'No run recorded yet';

  @override
  String get journalExportDone => 'Run logs exported';

  @override
  String get journalExportCancelled => 'Export cancelled';

  @override
  String get journalExportFailed => 'The export failed';

  @override
  String signatureCostAndCooldown(int cost, int cooldown) {
    String _temp0 = intl.Intl.pluralLogic(
      cooldown,
      locale: localeName,
      other: '$cooldown turns',
      one: '1 turn',
    );
    return 'Cost: $cost Mana · Cooldown: $_temp0';
  }

  @override
  String signatureNextMinor(int level) {
    return 'Next minor evolution at level $level';
  }

  @override
  String signatureNextMajor(int level) {
    return 'Next major evolution at level $level';
  }

  @override
  String get signatureEvolutionPending => 'Evolution to choose';

  @override
  String get signatureChooseTarget => 'Choose a target';

  @override
  String signatureTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String effectLineDamage(int amount) {
    return 'Deal $amount damage';
  }

  @override
  String effectLineArmor(int amount) {
    return 'Gain $amount Block';
  }

  @override
  String effectLineHeal(int amount) {
    return 'Heal $amount HP';
  }

  @override
  String effectLineDraw(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount cards',
      one: '1 card',
    );
    return 'Draw $_temp0';
  }

  @override
  String effectLineGainMana(int amount) {
    return 'Gain $amount Mana';
  }

  @override
  String effectLineMight(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'for $duration turns',
      one: 'this turn',
    );
    return 'Gain $amount Might $_temp0';
  }

  @override
  String effectLineMightRegen(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'For $duration turns',
      one: 'For 1 turn',
    );
    return '$_temp0, gain $amount Might at the start of your turn';
  }

  @override
  String effectLineArmorRegen(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: 'For $duration turns',
      one: 'For 1 turn',
    );
    return '$_temp0, gain $amount Block at the start of your turn';
  }

  @override
  String effectLineWeakness(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: '$duration turns',
      one: '1 turn',
    );
    return 'Apply $amount Weakness for $_temp0';
  }

  @override
  String effectLineVulnerable(int amount, int duration) {
    String _temp0 = intl.Intl.pluralLogic(
      duration,
      locale: localeName,
      other: '$duration turns',
      one: '1 turn',
    );
    return 'Apply $amount Vulnerable for $_temp0';
  }

  @override
  String effectLineCharge(int amount, String name) {
    return 'Apply $amount $name';
  }

  @override
  String effectLineCrit(int amount) {
    return '+$amount% critical chance';
  }

  @override
  String get effectLineAllEnemies => 'Hits all enemies';

  @override
  String evolutionScreenTitle(String signature) {
    return '$signature evolves';
  }

  @override
  String get evolutionScreenTitleBoth => 'Your signatures evolve';

  @override
  String get levelUpCurtainTitle => 'LEVEL UP!';

  @override
  String get levelUpCurtainSubtitle => 'Your hero has grown stronger!';

  @override
  String get levelUpCurtainAction => 'TAP TO CLAIM YOUR REWARDS';

  @override
  String get evolutionCurtainTitleMinor => 'MINOR EVOLUTION';

  @override
  String get evolutionCurtainTitleMajor => 'MAJOR EVOLUTION';

  @override
  String evolutionCurtainOne(String signature) {
    return '$signature can evolve';
  }

  @override
  String get evolutionCurtainBoth => 'Your signatures can evolve';

  @override
  String get evolutionCurtainAction => 'TAP TO CHOOSE';

  @override
  String evolutionBoardTierMinor(int level) {
    return 'Minor evolution · hero level $level';
  }

  @override
  String evolutionBoardTierMajor(int level) {
    return 'Major evolution · hero level $level';
  }

  @override
  String get evolutionBoardToChoose => 'To choose';

  @override
  String evolutionBoardUpcomingMinors(int level) {
    return 'Minors — at level $level';
  }

  @override
  String evolutionBoardUpcomingMajors(int level) {
    return 'Majors — at level $level';
  }

  @override
  String get evolutionBoardTaken => 'Already taken';

  @override
  String get evolutionBoardExcluded => 'Excluded';

  @override
  String evolutionBoardExcludedBy(String name) {
    return 'Excluded by $name';
  }

  @override
  String evolutionBoardTakenLevel(int level) {
    return 'Taken · Lvl. $level';
  }

  @override
  String evolutionBoardLevelUp(int from, int to, String description) {
    return 'Level $from → $to: $description';
  }

  @override
  String get evolutionBoardToday => 'Today';

  @override
  String get evolutionBoardAfter => 'After this choice';

  @override
  String get evolutionBoardPick => 'Choose an evolution';

  @override
  String get evolutionBoardPickBoth => 'Choose one evolution per signature';

  @override
  String get evolutionBoardTakeBoth => 'Confirm both';

  @override
  String evolutionBoardTake(String name) {
    return 'Take $name';
  }

  @override
  String get signatures => 'Signatures';

  @override
  String statusWeaknessHint(int percent, int max) {
    return '−$percent% damage dealt per point, down to −$max%';
  }

  @override
  String statusVulnerableHint(int percent, int max) {
    return '+$percent% damage taken per point, up to +$max%';
  }

  @override
  String statusPoisonHint(int value) {
    return 'Takes $value damage at the start of its turn';
  }

  @override
  String statusPoisonHeroHint(int value) {
    return 'Takes $value damage at the end of the enemy turn; Armor absorbs it.';
  }

  @override
  String get chargeExplodeHeroHint =>
      'Burns at the end of the enemy turn, without exploding; Armor absorbs it.';

  @override
  String statusMightHint(int value) {
    return '+$value damage on its attacks';
  }

  @override
  String statusMightRegenHint(int value) {
    return 'Gains $value Might at the start of its turn';
  }

  @override
  String statusArmorRegenHint(int value) {
    return 'Gains $value Armor at the start of its turn';
  }

  @override
  String statusManaRegenHint(int value) {
    return 'Gains $value Mana at the start of its turn';
  }

  @override
  String statusHpRegenHint(int value) {
    return 'Recovers $value HP at the start of its turn';
  }

  @override
  String statusMarkHint(int value, String turns) {
    String _temp0 = intl.Intl.selectLogic(turns, {
      '1': 'this turn',
      '2': 'their 2nd turn, this one included',
      '3': 'their 3rd turn, this one included',
      'other': 'their ${turns}th turn, this one included',
    });
    return 'Will strike for $value damage at the end of $_temp0; Armor absorbs it.';
  }

  @override
  String traitDodgeTitle(int percent) {
    return 'Dodge $percent%';
  }

  @override
  String traitDodgeHint(int percent) {
    return 'Dodges $percent% of the hero\'s hits: a dodged hit deals nothing, and applies nothing the card applies to it afterwards.';
  }

  @override
  String traitRiposteTitle(int percent) {
    return 'Riposte $percent%';
  }

  @override
  String traitRiposteHint(int percent, int amount, String status) {
    return 'When the hero hits it: $percent% chance to apply $amount $status to the hero.';
  }

  @override
  String traitPackTitle(int value) {
    return 'Pack +$value';
  }

  @override
  String traitPackLeaderHint(int per, int current, int max) {
    return '+$per Might per living summon ($current of $max). Its summons gain +$per Might while it lives.';
  }

  @override
  String traitPackMemberHint(int per) {
    return '+$per Might while its summoner lives.';
  }

  @override
  String get traitPackOrphanHint =>
      'Its summoner has fallen: the pack no longer grants anything.';

  @override
  String traitUnearthTitle(int value) {
    return 'Unearth: $value';
  }

  @override
  String traitUnearthHint(int value) {
    return 'If it loses $value HP and Armor combined during your turn, it gives back the last buried card, once per turn.';
  }

  @override
  String get traitTollTitle => 'Knell';

  @override
  String traitTollHint(int cards, int damage) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'after $cards cards played',
      one: 'after every card played',
    );
    return 'The knell tolls $_temp0: $damage damage at once. The count carries over between turns; after a knell, the bell stays silent until the end of the turn.';
  }

  @override
  String get traitSackTitle => 'Sack';

  @override
  String get traitSackHint =>
      'It keeps the stolen gold there, which weighs in some of its blows. When it dies, all that gold returns to the hero.';

  @override
  String get traitMirrorTitle => 'Mirror';

  @override
  String traitMirrorHint(int cards, int damage, int armor, int might) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cards',
      one: 'card',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'them',
      one: 'it',
    );
    return 'It remembers the last $_temp0 played during your turn and sends $_temp1 back the turn after. A card that wounds becomes a hit of $damage damage; a card that protects or heals, $armor Armor for itself; any other, $might Might for the hits of the same reflection.';
  }

  @override
  String get traitTheftTitle => 'Card Thief';

  @override
  String traitTheftHint(int damage, int armor, int might) {
    return 'It steals the last card you played during your turn, then plays it against you on its next action. For each Mana of its cost, at least 1, a card that wounds becomes $damage damage in a single hit; a card that protects or heals, $armor Armor for itself; any other, $might Might for its next hit. The card then returns to your discard pile.';
  }

  @override
  String get traitSeductionTitle => 'Seduction';

  @override
  String traitSeductionHint(int chance, int refusal, int share) {
    return 'Each card and each signature that wounds has a $chance% chance of being seduced. In $refusal% of cases, the hero then refuses to attack: nothing is paid, the card goes to the discard pile, the signature on cooldown. Otherwise they strike themselves for $share% of its damage, and it does nothing else. The chance grows at each of its HP thresholds and vanishes when it dies.';
  }

  @override
  String get traitCrossingTitle => 'Crossing';

  @override
  String traitCrossingHint(int turns, String landing, String blow, int fare) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'In $turns turns',
      one: 'At the end of this turn',
    );
    return 'Each of its actions moves its boat one notch forward. $_temp0, if nothing holds it, the crossing ends: \"$landing\", a hit of $blow, replaces its action, then another crossing begins. Ending your turn with at least $fare Mana holds the boat: that Mana is taken before any other end-of-turn effect, and it does not move.';
  }

  @override
  String get mirrorHeldTitle => 'It remembers';

  @override
  String seductionStatusTitle(int chance) {
    return 'Seduction $chance%';
  }

  @override
  String seductionStatusHint(int chance) {
    return 'Each card and each signature that wounds has a $chance% chance of being seduced: the hero refuses to attack, or strikes themselves.';
  }

  @override
  String get seductionRefusedShout => 'The hero refuses to attack!';

  @override
  String get seductionTurnedShout => 'The hero strikes themselves!';

  @override
  String get theftAimedLabel => 'targeted';

  @override
  String get theftStolenLabel => 'Stolen';

  @override
  String intentPlaysCard(String card) {
    return 'plays $card';
  }

  @override
  String crossingShoreIn(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'the far shore in $turns turns',
      one: 'the far shore this turn',
    );
    return '$_temp0';
  }

  @override
  String get crossingHeld => 'the boat is held';

  @override
  String get crossingFareReady => 'the toll is ready';

  @override
  String crossingFarePip(int fare, String blow) {
    return '$fare: $blow';
  }

  @override
  String get crossingFarePaidShout => 'You pay the toll';

  @override
  String crossingLandedShout(String landing) {
    return '$landing!';
  }

  @override
  String get traitContractsTitle => 'Contracts';

  @override
  String traitContractsHint(int debt) {
    return 'It offers Contracts. Each one you sign costs you $debt HP at the end of every enemy turn, through Armor, as long as it lives. It signs the ones you refuse itself, after its action.';
  }

  @override
  String traitContractsOffer(
    String contract,
    String heroGain,
    String bearerGain,
  ) {
    return 'Offered: $contract. Signed by you: $heroGain. Signed by it: $bearerGain.';
  }

  @override
  String traitContractsOwed(String contracts, int debt) {
    return 'You have signed: $contracts. Debt: $debt HP per turn.';
  }

  @override
  String traitContractsHeld(String contracts) {
    return 'It has signed: $contracts.';
  }

  @override
  String contractGainMight(int value) {
    return '+$value Might';
  }

  @override
  String contractGainMana(int value) {
    return '+$value mana per turn';
  }

  @override
  String contractGainHits(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '+$value hits',
      one: '+1 hit',
    );
    return '$_temp0';
  }

  @override
  String contractGainHeal(int percent) {
    return 'Restores $percent% of max HP';
  }

  @override
  String contractHpGain(int value) {
    return '+$value HP';
  }

  @override
  String contractDebt(int debt) {
    return '−$debt HP per turn';
  }

  @override
  String contractSignedByBearer(int count) {
    return 'Signed by it';
  }

  @override
  String get contractCardHint =>
      'Signing it is free, and is not playing a card.';

  @override
  String contractCardSigned(String gain, int debt) {
    return 'Signed: $gain, for $debt HP at the end of every enemy turn, through Armor, as long as it lives.';
  }

  @override
  String contractCardRefused(String gain) {
    return 'Refused: it signs it instead, after its action. It gains $gain.';
  }

  @override
  String get sheetSummonedTitle => 'Summoned';

  @override
  String get sheetSummonedHint =>
      'Grants no XP or gold, and its death triggers no \"on enemy killed\" effect.';

  @override
  String get pieceBroken => 'Broken';

  @override
  String get collapseTitle => 'Falls apart';

  @override
  String collapseHint(String pieces, int turns, int share) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns full turns',
      one: '1 full turn',
    );
    return 'The first time it drops to 0 HP, it breaks apart: $pieces. Break them all and it is defeated; otherwise it rises after $_temp0 with $share% of its HP.';
  }

  @override
  String get risenTitle => 'Risen';

  @override
  String get risenHint => 'Its next fall is its last.';

  @override
  String risenArmorHint(int armor) {
    return 'It regains $armor Armor each turn.';
  }

  @override
  String get pieceTitle => 'Once broken';

  @override
  String pieceShareHint(int broken, int share) {
    return 'It will rise with $broken% of its HP instead of $share%.';
  }

  @override
  String pieceArmorHint(int armor) {
    return 'It will no longer regain $armor Armor each turn.';
  }

  @override
  String pieceAttackHint(int percent) {
    return 'Its blows will be cut to $percent%.';
  }

  @override
  String get sheetIntentNone => 'Does not act.';

  @override
  String lootTitle(int gold) {
    return 'Loot: $gold gold';
  }

  @override
  String get lootHint => 'Stolen gold is lost.';

  @override
  String get lootReturnedHint =>
      'When it dies, all this gold returns to the hero.';

  @override
  String get sheetSectionTraits => 'TRAITS';

  @override
  String get floatDodge => 'Dodge!';

  @override
  String get floatRiposte => 'Riposte!';

  @override
  String get sheltered => 'Sheltered';

  @override
  String get shelteredHint =>
      'No damage can reach it until the end of its turn.';

  @override
  String floatGoldLost(int gold) {
    return '−$gold gold';
  }

  @override
  String floatGoldReturned(int gold) {
    return '+$gold gold';
  }

  @override
  String get intentNameDevastatingAttack => 'Devastating Attack';

  @override
  String get intentNameHeavyAttack => 'Heavy Attack';

  @override
  String get intentNameAttack => 'Attack';

  @override
  String get intentNameQuickAttack => 'Quick Attack';

  @override
  String get intentNameDefend => 'Defend';

  @override
  String get intentNameBuff => 'Buff Might';

  @override
  String get intentNameBreakArmor => 'Armor Break';

  @override
  String get intentNameSummon => 'Summon';

  @override
  String get intentNameHeal => 'Heal';

  @override
  String get intentNameWindUp => 'Wind-up';

  @override
  String get intentNameMark => 'Mark';

  @override
  String get intentNameCountdown => 'Hatching';

  @override
  String get intentNameReflect => 'Reflection';

  @override
  String get intentNameDevour => 'Feast';

  @override
  String get intentNamePiercingAttack => 'Piercing Attack';

  @override
  String intentIgnoringArmor(String sentence) {
    return '$sentence, ignoring their armor.';
  }

  @override
  String sheetIntentAttack(int value) {
    return 'Will attack the hero for $value damage.';
  }

  @override
  String sheetIntentMultiAttack(int value, int hits) {
    return 'Will attack the hero $hits times, for $value damage per hit.';
  }

  @override
  String sheetIntentDefend(int value) {
    return 'Will gain $value Armor.';
  }

  @override
  String sheetIntentBuff(int value) {
    return 'Will gain $value Might.';
  }

  @override
  String sheetIntentBreakArmor(int value) {
    return 'Will break up to $value of the hero\'s Armor, without touching their HP.';
  }

  @override
  String sheetIntentSummon(
    String summoned,
    int current,
    int max,
    String gender,
  ) {
    return 'Will summon a $summoned at its side ($current of $max).';
  }

  @override
  String get sheetIntentNoAlly => 'Will have no ally left to support.';

  @override
  String sheetIntentHeal(String target, int value) {
    return 'Will heal $target for $value HP.';
  }

  @override
  String sheetIntentHealSelf(int value) {
    return 'Will heal itself for $value HP.';
  }

  @override
  String sheetIntentWindUp(int value) {
    return 'Winds up: it will strike for $value damage the turn after.';
  }

  @override
  String sheetIntentMultiWindUp(int value, int hits) {
    return 'Winds up: it will strike for $value×$hits damage the turn after.';
  }

  @override
  String sheetIntentMark(int value, String turns) {
    String _temp0 = intl.Intl.selectLogic(turns, {
      '1': 'next',
      '2': 'second',
      '3': 'third',
      'other': '${turns}th',
    });
    return 'Will mark the hero: $value damage at the end of their $_temp0 turn.';
  }

  @override
  String sheetIntentGiveArmor(String target, int value) {
    return 'Will give $target $value Armor.';
  }

  @override
  String sheetIntentGiveMight(String target, int value) {
    return 'Will give $target $value Might.';
  }

  @override
  String sheetIntentAttackAfflictTwice(
    int value,
    int amount,
    String status,
    int otherAmount,
    String otherStatus,
  ) {
    return 'Will attack the hero for $value damage and apply $amount $status and $otherAmount $otherStatus.';
  }

  @override
  String sheetIntentAttackAfflict(int value, int amount, String status) {
    return 'Will attack the hero for $value damage and apply $amount $status.';
  }

  @override
  String sheetIntentAttackDrain(int value, int percent) {
    return 'Will attack the hero for $value damage and heal for $percent% of the HP it takes.';
  }

  @override
  String sheetIntentAttackCover(int value, int amount) {
    return 'Will attack the hero for $value damage and gain $amount Armor.';
  }

  @override
  String sheetIntentAttackSteal(int value, int gold) {
    return 'Will attack the hero for $value damage and steal $gold gold.';
  }

  @override
  String get sheetIntentWaiting => 'Intent not known yet.';

  @override
  String sheetIntentRuleWeighted(String options) {
    return 'Picks at random: $options.';
  }

  @override
  String intentRuleOptionFirst(String label, int weight, int total) {
    return '$label ($weight in $total)';
  }

  @override
  String intentRuleOption(String label, int weight, int total) {
    return '$label ($weight in $total)';
  }

  @override
  String get intentRuleOr => 'or';

  @override
  String sheetIntentRuleConditional(
    String max,
    String summonedPlural,
    String label,
  ) {
    String _temp0 = intl.Intl.selectLogic(max, {
      '1': 'one',
      '2': 'two',
      '3': 'three',
      'other': '$max',
    });
    return 'Summons while it has fewer than $_temp0 $summonedPlural; otherwise, $label.';
  }

  @override
  String sheetIntentRuleConditionalOne(String summoned, String label) {
    return 'Summons if it has no $summoned; otherwise, $label.';
  }

  @override
  String sheetRuleHeal(String target) {
    return 'Heals $target';
  }

  @override
  String sheetRuleMight(int value, String target) {
    return 'Might +$value to $target';
  }

  @override
  String get sheetRuleTargetMostWounded => 'the most wounded ally';

  @override
  String get sheetRuleTargetStrongest => 'the ally that hits hardest';

  @override
  String sheetRuleTargetMostWoundedMin(int minLost) {
    return 'the most wounded ally, if it has lost at least $minLost% of its HP';
  }

  @override
  String sheetIntentRuleTargetNext(String first, String next) {
    return '$first; otherwise, $next';
  }

  @override
  String sheetIntentRuleTarget(String clauses, String label) {
    return '$clauses; with no ally, $label.';
  }

  @override
  String sheetPhaseNext(int below, String name, String intents) {
    return 'Below $below% of its HP, $name: $intents';
  }

  @override
  String get sheetPhaseCuts => 'Interrupts the announced action.';

  @override
  String sheetPhaseRiposte(int amount, String status) {
    return 'Its riposte will apply $amount $status.';
  }

  @override
  String sheetPhaseSisters(int below, String withMinion, String without) {
    return 'Below $below% of its HP: $withMinion if it has young left, otherwise $without.';
  }

  @override
  String sheetPhaseCurrent(String icon, String state, String intents) {
    return '$icon $state: $intents';
  }

  @override
  String sheetPhaseSequence(String intents) {
    return '$intents.';
  }

  @override
  String get sheetPhaseThen => 'then';

  @override
  String sheetPhaseEveryTurn(String label) {
    return '$label, every turn.';
  }

  @override
  String heroHpBar(int current, int max) {
    return '$current / $max HP';
  }

  @override
  String get signatureReady => 'ready';

  @override
  String signatureRechargeIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '1 turn',
    );
    return 'in $_temp0';
  }

  @override
  String sheetArmor(int value) {
    return 'Armor $value';
  }

  @override
  String sheetMight(int value) {
    return 'Might $value';
  }

  @override
  String get sheetSectionIntent => 'INTENT';

  @override
  String get sheetSectionBonuses => 'BUFFS';

  @override
  String get sheetSectionAlterations => 'DEBUFFS';

  @override
  String sheetTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns left',
      one: '1 turn left',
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
  String get statusPassiveCounter => 'Counter';

  @override
  String cardCostHp(int amount) {
    return 'Costs $amount HP';
  }

  @override
  String cardCostArmor(int amount) {
    return 'Costs $amount Block';
  }

  @override
  String cardDescDamageHits(int amount, int hits) {
    return 'Deal $amount damage $hits times.';
  }

  @override
  String cardScaleArmor(String ratio) {
    return '+$ratio per point of Block';
  }

  @override
  String cardScaleArmorPer(int per) {
    return '+1 per $per Block';
  }

  @override
  String cardScaleMissingHp(String ratio) {
    return '+$ratio per missing HP';
  }

  @override
  String cardScaleMissingHpPer(int per) {
    return '+1 per $per missing HP';
  }

  @override
  String cardScaleCardsPlayed(String ratio) {
    return '+$ratio per card played this turn';
  }

  @override
  String cardScaleCardsPlayedPer(int per) {
    return '+1 per $per cards played this turn';
  }

  @override
  String cardScaleEnemiesAlive(String ratio) {
    return '+$ratio per enemy';
  }

  @override
  String cardScaleEnemiesAlivePer(int per) {
    return '+1 per $per enemies';
  }

  @override
  String cardScaleTargetStatus(String ratio, String status) {
    return '+$ratio per point of $status on the target';
  }

  @override
  String cardScaleTargetStatusPer(int per, String status) {
    return '+1 per $per points of $status on the target';
  }

  @override
  String cardScaleTargetMissingHp(String ratio) {
    return '+$ratio per missing HP on the target';
  }

  @override
  String cardScaleTargetMissingHpPer(int per) {
    return '+1 per $per missing HP on the target';
  }

  @override
  String guarded(String gender) {
    return 'Shielded';
  }

  @override
  String get guardedHint => 'Takes no damage while another enemy stands.';

  @override
  String stunned(String gender) {
    return 'Stunned';
  }

  @override
  String get stunnedHint => 'Does nothing this turn.';

  @override
  String get rewindAgain => 'Again';

  @override
  String get rewindAgainHint =>
      'The attack will be played twice. If frozen, the boss does nothing.';

  @override
  String get rewindDejaVu => 'Déjà vu';

  @override
  String get rewindDejaVuHint =>
      'Next turn, you draw this turn\'s hand again. Exhausted cards are replaced. A stun before then cancels it.';

  @override
  String get tooltipFinalBossDesc =>
      'The last fight. Win it, and you leave the loop.';

  @override
  String get flashesLabel => 'Flashes';

  @override
  String get flashesOff => 'Off';

  @override
  String get flashesReduced => 'Reduced';

  @override
  String get flashesNormal => 'Normal';

  @override
  String get dialogueSkip => 'Skip';

  @override
  String get portalGains => 'Gains';

  @override
  String get portalRisks => 'Risks';

  @override
  String get portalContinue => 'Continue';

  @override
  String portalContinueHint(String place) {
    return 'One more loop, through $place';
  }

  @override
  String portalContinueGains(String places, int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    String _temp0 = intl.Intl.selectLogic(places, {
      '5': 'Five',
      'other': '$places',
    });
    return '$_temp0 places to grow stronger. $pointsString more points if you beat the final boss.';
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

    return 'The final boss will go from $hpString to $nextHpString HP and hit $percent% harder.';
  }

  @override
  String get portalEnter => 'Enter the Void';

  @override
  String get portalEnterHint => 'Face what holds the loop';

  @override
  String get portalEnterGains =>
      'Beat the final boss, and you leave the loop with your score.';

  @override
  String portalEnterRisks(String floors, int hp) {
    final intl.NumberFormat hpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String hpString = hpNumberFormat.format(hp);

    String _temp0 = intl.Intl.selectLogic(floors, {
      '10': 'Ten',
      'other': '$floors',
    });
    return '$_temp0 floors, a $hpString HP boss, no way back. If you die, you get no score.';
  }

  @override
  String get scoresTitle => 'You leave the loop';

  @override
  String scoresFreed(String gender, String boss) {
    return 'The $boss is free.';
  }

  @override
  String scoresHero(String hero) {
    return 'The $hero';
  }

  @override
  String scoresLevel(int level) {
    return 'level $level';
  }

  @override
  String get scoresPlayTime => 'Time';

  @override
  String scoresPlayTimeValue(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String scoresPlayTimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get scoresTurns => 'Turns played';

  @override
  String get scoresCardsPlayed => 'Cards played';

  @override
  String get scoresDamageDealt => 'Damage dealt';

  @override
  String get scoresDamageTaken => 'Damage taken';

  @override
  String get scoresBiggestHit => 'Biggest hit';

  @override
  String get scoresGoldGained => 'Gold earned';

  @override
  String get scoresRelics => 'Relics';

  @override
  String get scoresDeckSize => 'Cards in deck';

  @override
  String get scoresPlaces => 'The places of the last loop';

  @override
  String get scoresFinalBoss => 'Final boss beaten';

  @override
  String get scoresLoops => 'Extra loops dared';

  @override
  String get scoresNoLoop => 'none';

  @override
  String get scoresBosses => 'Bosses beaten';

  @override
  String get scoresElites => 'Elites beaten';

  @override
  String get scoresEnemies => 'Enemies beaten';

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
  String get scoresDebugRun => 'Debug run';

  @override
  String get scoresClose => 'Close the book';

  @override
  String get scoresPrice => 'Nothing escapes the loop.';

  @override
  String scoresNextBoss(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'feminine': 'She will be waiting at the end of the next loop.',
      'other': 'He will be waiting at the end of the next loop.',
    });
    return '$_temp0';
  }

  @override
  String scoresFinal(int score) {
    final intl.NumberFormat scoreNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String scoreString = scoreNumberFormat.format(score);

    return 'Score: $scoreString';
  }

  @override
  String get scoresHome => 'Home';
}
