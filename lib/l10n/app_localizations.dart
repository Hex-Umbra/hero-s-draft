import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Hero\'s Draft'**
  String get appTitle;

  /// No description provided for @worldMap.
  ///
  /// In en, this message translates to:
  /// **'World Map'**
  String get worldMap;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'{place} — Act {act}'**
  String mapTitle(String place, int act);

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @youAreDead.
  ///
  /// In en, this message translates to:
  /// **'YOU ARE DEAD'**
  String get youAreDead;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get mainMenu;

  /// No description provided for @changeClass.
  ///
  /// In en, this message translates to:
  /// **'Change Class'**
  String get changeClass;

  /// No description provided for @currentLevel.
  ///
  /// In en, this message translates to:
  /// **'Current Level'**
  String get currentLevel;

  /// No description provided for @endTurn.
  ///
  /// In en, this message translates to:
  /// **'End Turn'**
  String get endTurn;

  /// No description provided for @drawPileLabel.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawPileLabel;

  /// No description provided for @discardPileLabel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardPileLabel;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'PAUSE'**
  String get pause;

  /// No description provided for @resumeCombat.
  ///
  /// In en, this message translates to:
  /// **'Resume Combat'**
  String get resumeCombat;

  /// No description provided for @playerTurn.
  ///
  /// In en, this message translates to:
  /// **'PLAYER TURN'**
  String get playerTurn;

  /// No description provided for @enemyTurn.
  ///
  /// In en, this message translates to:
  /// **'ENEMY TURN'**
  String get enemyTurn;

  /// No description provided for @deckReshuffled.
  ///
  /// In en, this message translates to:
  /// **'Discard pile reshuffled'**
  String get deckReshuffled;

  /// No description provided for @notEnoughGold.
  ///
  /// In en, this message translates to:
  /// **'Not enough gold!'**
  String get notEnoughGold;

  /// No description provided for @purchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased: {item}'**
  String purchased(String item);

  /// No description provided for @healApplied.
  ///
  /// In en, this message translates to:
  /// **'Healing applied!'**
  String get healApplied;

  /// No description provided for @fullHp.
  ///
  /// In en, this message translates to:
  /// **'You already have max HP!'**
  String get fullHp;

  /// No description provided for @cardsForSale.
  ///
  /// In en, this message translates to:
  /// **'Cards for Sale'**
  String get cardsForSale;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @healingPotion.
  ///
  /// In en, this message translates to:
  /// **'Healing Potion'**
  String get healingPotion;

  /// No description provided for @restoresHp.
  ///
  /// In en, this message translates to:
  /// **'Restores {amount} HP'**
  String restoresHp(int amount);

  /// No description provided for @leaveShop.
  ///
  /// In en, this message translates to:
  /// **'Leave Shop'**
  String get leaveShop;

  /// No description provided for @combatReward.
  ///
  /// In en, this message translates to:
  /// **'COMBAT REWARD'**
  String get combatReward;

  /// No description provided for @rewardCardFound.
  ///
  /// In en, this message translates to:
  /// **'🃏 Card found: {cardName}'**
  String rewardCardFound(String cardName);

  /// No description provided for @chooseUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Choose an upgrade for your hero'**
  String get chooseUpgrade;

  /// No description provided for @nextAction.
  ///
  /// In en, this message translates to:
  /// **'Next action'**
  String get nextAction;

  /// No description provided for @myDeck.
  ///
  /// In en, this message translates to:
  /// **'My Deck'**
  String get myDeck;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @relics.
  ///
  /// In en, this message translates to:
  /// **'Relics'**
  String get relics;

  /// No description provided for @chances.
  ///
  /// In en, this message translates to:
  /// **'Chances'**
  String get chances;

  /// No description provided for @goldCount.
  ///
  /// In en, this message translates to:
  /// **'Gold: {count}'**
  String goldCount(int count);

  /// No description provided for @heroStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero Statistics'**
  String get heroStatsTitle;

  /// No description provided for @classPassive.
  ///
  /// In en, this message translates to:
  /// **'Class Passive'**
  String get classPassive;

  /// No description provided for @passiveMasteryCurrent.
  ///
  /// In en, this message translates to:
  /// **'Mastery: {effect}'**
  String passiveMasteryCurrent(String effect);

  /// Mastery effect of a passive, with the starting Mastery of the class. A class at 0 can still earn Mastery mid-run, so the effect stays visible.
  ///
  /// In en, this message translates to:
  /// **'{mastery, plural, =0{Mastery 0 at start: {effect}} other{Mastery {mastery}: {effect}}}'**
  String passiveMasteryAtStart(int mastery, String effect);

  /// No description provided for @passivesLabel.
  ///
  /// In en, this message translates to:
  /// **'Passives'**
  String get passivesLabel;

  /// No description provided for @passiveTriggerStartOfTurn.
  ///
  /// In en, this message translates to:
  /// **'Start of turn'**
  String get passiveTriggerStartOfTurn;

  /// No description provided for @passiveTriggerEndOfTurn.
  ///
  /// In en, this message translates to:
  /// **'End of turn'**
  String get passiveTriggerEndOfTurn;

  /// No description provided for @passiveTriggerDamageTaken.
  ///
  /// In en, this message translates to:
  /// **'When your Block absorbs damage'**
  String get passiveTriggerDamageTaken;

  /// No description provided for @passiveTriggerAttackPlayed.
  ///
  /// In en, this message translates to:
  /// **'When you play an Attack'**
  String get passiveTriggerAttackPlayed;

  /// No description provided for @passiveTriggerSkillPlayed.
  ///
  /// In en, this message translates to:
  /// **'When you play a Skill'**
  String get passiveTriggerSkillPlayed;

  /// No description provided for @passiveTriggerDamagingCardPlayed.
  ///
  /// In en, this message translates to:
  /// **'When you play a damage card'**
  String get passiveTriggerDamagingCardPlayed;

  /// No description provided for @passiveTriggerEnemyKilled.
  ///
  /// In en, this message translates to:
  /// **'When an enemy is slain'**
  String get passiveTriggerEnemyKilled;

  /// No description provided for @passiveTriggerCardPlayed.
  ///
  /// In en, this message translates to:
  /// **'When you play a card'**
  String get passiveTriggerCardPlayed;

  /// No description provided for @passiveTriggerPowerPlayed.
  ///
  /// In en, this message translates to:
  /// **'When you play a Power'**
  String get passiveTriggerPowerPlayed;

  /// No description provided for @passiveTriggerStartOfCombat.
  ///
  /// In en, this message translates to:
  /// **'Start of combat'**
  String get passiveTriggerStartOfCombat;

  /// No description provided for @passiveTriggerStartOfRun.
  ///
  /// In en, this message translates to:
  /// **'Start of run'**
  String get passiveTriggerStartOfRun;

  /// No description provided for @passiveMasteryAt.
  ///
  /// In en, this message translates to:
  /// **'Mastery {mastery}:'**
  String passiveMasteryAt(int mastery);

  /// No description provided for @relicInventory.
  ///
  /// In en, this message translates to:
  /// **'Relic Inventory'**
  String get relicInventory;

  /// No description provided for @emptyInventory.
  ///
  /// In en, this message translates to:
  /// **'Your inventory is empty'**
  String get emptyInventory;

  /// No description provided for @luckPercentageTitle.
  ///
  /// In en, this message translates to:
  /// **'Rarity Loot Rates'**
  String get luckPercentageTitle;

  /// No description provided for @currentLuck.
  ///
  /// In en, this message translates to:
  /// **'Your Luck: {luck}'**
  String currentLuck(int luck);

  /// No description provided for @luckLevelRewardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chances of getting each option rarity when leveling up (mythic options, rolled separately: {mythicNames})'**
  String luckLevelRewardSubtitle(String mythicNames);

  /// No description provided for @legendTitle.
  ///
  /// In en, this message translates to:
  /// **'LEGEND'**
  String get legendTitle;

  /// No description provided for @legendCombat.
  ///
  /// In en, this message translates to:
  /// **'Normal Combat'**
  String get legendCombat;

  /// No description provided for @legendElite.
  ///
  /// In en, this message translates to:
  /// **'Elite Combat'**
  String get legendElite;

  /// No description provided for @legendShop.
  ///
  /// In en, this message translates to:
  /// **'Merchant Shop'**
  String get legendShop;

  /// No description provided for @legendRest.
  ///
  /// In en, this message translates to:
  /// **'Rest Camp'**
  String get legendRest;

  /// No description provided for @legendEvent.
  ///
  /// In en, this message translates to:
  /// **'Unknown Event'**
  String get legendEvent;

  /// No description provided for @legendBossCards.
  ///
  /// In en, this message translates to:
  /// **'Boss (Cards Reward)'**
  String get legendBossCards;

  /// No description provided for @legendBossXp.
  ///
  /// In en, this message translates to:
  /// **'Boss (3x XP)'**
  String get legendBossXp;

  /// No description provided for @legendBossRelic.
  ///
  /// In en, this message translates to:
  /// **'Boss (Relic Reward)'**
  String get legendBossRelic;

  /// No description provided for @legendBossHead.
  ///
  /// In en, this message translates to:
  /// **'The head: the boss to face'**
  String get legendBossHead;

  /// No description provided for @legendRewardCards.
  ///
  /// In en, this message translates to:
  /// **'Reward: Cards'**
  String get legendRewardCards;

  /// No description provided for @legendRewardXp.
  ///
  /// In en, this message translates to:
  /// **'Reward: XP & Gold x3'**
  String get legendRewardXp;

  /// No description provided for @legendRewardRelic.
  ///
  /// In en, this message translates to:
  /// **'Reward: Relic'**
  String get legendRewardRelic;

  /// No description provided for @bossRewardCards.
  ///
  /// In en, this message translates to:
  /// **'Cards Reward'**
  String get bossRewardCards;

  /// No description provided for @bossRewardXp.
  ///
  /// In en, this message translates to:
  /// **'3x XP'**
  String get bossRewardXp;

  /// No description provided for @bossRewardRelic.
  ///
  /// In en, this message translates to:
  /// **'Relic Reward'**
  String get bossRewardRelic;

  /// No description provided for @tooltipBossNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} ({reward})'**
  String tooltipBossNamed(String name, String reward);

  /// No description provided for @tooltipCombatTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal Combat'**
  String get tooltipCombatTitle;

  /// No description provided for @tooltipCombatDesc.
  ///
  /// In en, this message translates to:
  /// **'Face a standard monster to earn cards and gold.'**
  String get tooltipCombatDesc;

  /// No description provided for @tooltipEliteTitle.
  ///
  /// In en, this message translates to:
  /// **'Elite Combat'**
  String get tooltipEliteTitle;

  /// No description provided for @tooltipEliteDesc.
  ///
  /// In en, this message translates to:
  /// **'A much tougher fight: a guaranteed relic, and a card — sometimes two.'**
  String get tooltipEliteDesc;

  /// No description provided for @tooltipShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Merchant Shop'**
  String get tooltipShopTitle;

  /// No description provided for @tooltipShopDesc.
  ///
  /// In en, this message translates to:
  /// **'Spend your hard-earned gold to buy cards and potions.'**
  String get tooltipShopDesc;

  /// No description provided for @tooltipRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest Camp'**
  String get tooltipRestTitle;

  /// No description provided for @tooltipRestDesc.
  ///
  /// In en, this message translates to:
  /// **'Rest to recover 30% of your max HP.'**
  String get tooltipRestDesc;

  /// No description provided for @tooltipEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Unknown Event'**
  String get tooltipEventTitle;

  /// No description provided for @tooltipEventDesc.
  ///
  /// In en, this message translates to:
  /// **'Who knows what surprises or dangers await here?'**
  String get tooltipEventDesc;

  /// No description provided for @tooltipBossTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss Combat'**
  String get tooltipBossTitle;

  /// No description provided for @tooltipBossDesc.
  ///
  /// In en, this message translates to:
  /// **'Defeat the guardian of this floor to complete the act!'**
  String get tooltipBossDesc;

  /// No description provided for @tooltipBossXpDesc.
  ///
  /// In en, this message translates to:
  /// **'Triple XP and gold, and one rune in your deck gains a level, if any still can.'**
  String get tooltipBossXpDesc;

  /// No description provided for @actLevel.
  ///
  /// In en, this message translates to:
  /// **'Act {act} - Level: {level}'**
  String actLevel(int act, int level);

  /// No description provided for @enemyIntents.
  ///
  /// In en, this message translates to:
  /// **'Enemy Intentions'**
  String get enemyIntents;

  /// No description provided for @waitingIntents.
  ///
  /// In en, this message translates to:
  /// **'Waiting...'**
  String get waitingIntents;

  /// No description provided for @manaWarning.
  ///
  /// In en, this message translates to:
  /// **'No mana left.\nEnd your turn?'**
  String get manaWarning;

  /// No description provided for @remainingManaWarning.
  ///
  /// In en, this message translates to:
  /// **'Mana remaining.\nEnd your turn?'**
  String get remainingManaWarning;

  /// No description provided for @manaReserveNextTurn.
  ///
  /// In en, this message translates to:
  /// **'+{count} next turn'**
  String manaReserveNextTurn(int count);

  /// No description provided for @manaReserveNextTurnCapped.
  ///
  /// In en, this message translates to:
  /// **'+{count} next turn (cap)'**
  String manaReserveNextTurnCapped(int count);

  /// No description provided for @manaReserveWarning.
  ///
  /// In en, this message translates to:
  /// **'{count} Mana in reserve.\nEnd your turn?'**
  String manaReserveWarning(int count);

  /// No description provided for @manaReserveFullWarning.
  ///
  /// In en, this message translates to:
  /// **'Reserve full: {count} Mana.\nEnd your turn?'**
  String manaReserveFullWarning(int count);

  /// No description provided for @turnCount.
  ///
  /// In en, this message translates to:
  /// **'Turn {count}'**
  String turnCount(int count);

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'PAUSE'**
  String get pauseTitle;

  /// No description provided for @backToMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to Main Menu'**
  String get backToMainMenu;

  /// No description provided for @relicTriggerRun.
  ///
  /// In en, this message translates to:
  /// **'Run Start'**
  String get relicTriggerRun;

  /// No description provided for @relicTriggerCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat Start'**
  String get relicTriggerCombat;

  /// No description provided for @relicTriggerTurnStart.
  ///
  /// In en, this message translates to:
  /// **'Turn Start'**
  String get relicTriggerTurnStart;

  /// No description provided for @relicTriggerTurnEnd.
  ///
  /// In en, this message translates to:
  /// **'Turn End'**
  String get relicTriggerTurnEnd;

  /// No description provided for @relicTriggerCardPlayed.
  ///
  /// In en, this message translates to:
  /// **'Card Played'**
  String get relicTriggerCardPlayed;

  /// No description provided for @relicTriggerEnemyKilled.
  ///
  /// In en, this message translates to:
  /// **'Enemy Killed'**
  String get relicTriggerEnemyKilled;

  /// No description provided for @relicTriggerDamagingCardPlayed.
  ///
  /// In en, this message translates to:
  /// **'Damage Card Played'**
  String get relicTriggerDamagingCardPlayed;

  /// No description provided for @rarityCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get rarityCommon;

  /// No description provided for @rarityUncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get rarityUncommon;

  /// No description provided for @rarityRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get rarityRare;

  /// No description provided for @rarityEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get rarityEpic;

  /// No description provided for @rarityLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get rarityLegendary;

  /// No description provided for @tooltipHpTitle.
  ///
  /// In en, this message translates to:
  /// **'Hit Points (HP)'**
  String get tooltipHpTitle;

  /// No description provided for @mightTargetAttackShort.
  ///
  /// In en, this message translates to:
  /// **'Attacks'**
  String get mightTargetAttackShort;

  /// No description provided for @mightTargetSkillShort.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get mightTargetSkillShort;

  /// No description provided for @mightTargetAlterationShort.
  ///
  /// In en, this message translates to:
  /// **'Alterations'**
  String get mightTargetAlterationShort;

  /// No description provided for @mightTargetAttackLong.
  ///
  /// In en, this message translates to:
  /// **'your Attack damage'**
  String get mightTargetAttackLong;

  /// No description provided for @mightTargetSkillLong.
  ///
  /// In en, this message translates to:
  /// **'your Skill damage'**
  String get mightTargetSkillLong;

  /// No description provided for @mightTargetAlterationLong.
  ///
  /// In en, this message translates to:
  /// **'your alterations'**
  String get mightTargetAlterationLong;

  /// Joins the last two items of an enumeration: A, B and C.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get listJoinAnd;

  /// No description provided for @mightTargetsSentence.
  ///
  /// In en, this message translates to:
  /// **'Your Might strengthens {targets}.'**
  String mightTargetsSentence(String targets);

  /// No description provided for @statRuleConvertArmorToMight.
  ///
  /// In en, this message translates to:
  /// **'{duration, plural, =1{Their Armor becomes Might for one turn.} other{Their Armor becomes Might for {duration} turns.}}'**
  String statRuleConvertArmorToMight(int duration);

  /// No description provided for @statRuleConvertManaToMight.
  ///
  /// In en, this message translates to:
  /// **'{duration, plural, =1{Their Mana becomes Might for one turn.} other{Their Mana becomes Might for {duration} turns.}}'**
  String statRuleConvertManaToMight(int duration);

  /// Second sentence of a class rule whose conversion ratio is not 1: the rate as a percentage, and an example amount converted as the engine converts it.
  ///
  /// In en, this message translates to:
  /// **'Rate: {percent}%, rounded up — {amount} Armor → {converted} Might.'**
  String statRuleRatioArmor(int percent, int amount, int converted);

  /// Second sentence of a class rule whose conversion ratio is not 1, for a class that converts its Mana.
  ///
  /// In en, this message translates to:
  /// **'Rate: {percent}%, rounded up — {amount} Mana → {converted} Might.'**
  String statRuleRatioMana(int percent, int amount, int converted);

  /// Short title of the tutorial demo panel for a class that converts its Armor into temporary Might. Upper case, like the panel titles beside it.
  ///
  /// In en, this message translates to:
  /// **'ARMOR → MIGHT'**
  String get statRuleArmorToMightTitle;

  /// Short title of the tutorial demo panel for a class that converts its Mana into temporary Might.
  ///
  /// In en, this message translates to:
  /// **'MANA → MIGHT'**
  String get statRuleManaToMightTitle;

  /// No description provided for @tooltipManaTitle.
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get tooltipManaTitle;

  /// No description provided for @cardTypeAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get cardTypeAttack;

  /// No description provided for @cardTypeSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get cardTypeSkill;

  /// No description provided for @cardTypePower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get cardTypePower;

  /// No description provided for @cardTypeStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get cardTypeStatus;

  /// No description provided for @oncePlayed.
  ///
  /// In en, this message translates to:
  /// **'ONCE PLAYED'**
  String get oncePlayed;

  /// No description provided for @exhaustWarning.
  ///
  /// In en, this message translates to:
  /// **'⚠️ ONCE PLAYED (Exhaust)'**
  String get exhaustWarning;

  /// No description provided for @intentDevastatingAttack.
  ///
  /// In en, this message translates to:
  /// **'Devastating Attack: {value}'**
  String intentDevastatingAttack(int value);

  /// No description provided for @intentHeavyAttack.
  ///
  /// In en, this message translates to:
  /// **'Heavy Attack: {value}'**
  String intentHeavyAttack(int value);

  /// No description provided for @intentAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack: {value}'**
  String intentAttack(int value);

  /// No description provided for @intentQuickAttack.
  ///
  /// In en, this message translates to:
  /// **'Quick Attack: {value}'**
  String intentQuickAttack(int value);

  /// No description provided for @intentDefend.
  ///
  /// In en, this message translates to:
  /// **'Defend: +{value}'**
  String intentDefend(int value);

  /// No description provided for @intentBuff.
  ///
  /// In en, this message translates to:
  /// **'Buff Might: +{value}'**
  String intentBuff(int value);

  /// No description provided for @intentBreakArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor Break: {value}'**
  String intentBreakArmor(int value);

  /// No description provided for @intentPiercingAttack.
  ///
  /// In en, this message translates to:
  /// **'Piercing Attack: {value}'**
  String intentPiercingAttack(int value);

  /// No description provided for @intentSummon.
  ///
  /// In en, this message translates to:
  /// **'Summon: +{value}'**
  String intentSummon(int value);

  /// Label of an enemy's heal intent, given to an ally, with the hit points it restores.
  ///
  /// In en, this message translates to:
  /// **'Heal: +{value}'**
  String intentHeal(int value);

  /// No description provided for @cardDescDamage.
  ///
  /// In en, this message translates to:
  /// **'Deals {amount} damage.'**
  String cardDescDamage(int amount);

  /// No description provided for @cardDescDamageAll.
  ///
  /// In en, this message translates to:
  /// **'Deals {amount} damage to all enemies.'**
  String cardDescDamageAll(int amount);

  /// No description provided for @cardDescHeal.
  ///
  /// In en, this message translates to:
  /// **'Heals {amount} HP.'**
  String cardDescHeal(int amount);

  /// No description provided for @cardDescArmor.
  ///
  /// In en, this message translates to:
  /// **'Gives {amount} Block.'**
  String cardDescArmor(int amount);

  /// No description provided for @cardDescGainMana.
  ///
  /// In en, this message translates to:
  /// **'Gains {amount} Mana.'**
  String cardDescGainMana(int amount);

  /// No description provided for @cardDescDraw.
  ///
  /// In en, this message translates to:
  /// **'Draws {amount} cards.'**
  String cardDescDraw(int amount);

  /// No description provided for @cardDescStatusMight.
  ///
  /// In en, this message translates to:
  /// **'Gains {amount} Might for {duration} turns.'**
  String cardDescStatusMight(int amount, int duration);

  /// No description provided for @cardDescStatusArmorRegen.
  ///
  /// In en, this message translates to:
  /// **'For {duration} turns, gains {amount} Block at turn start.'**
  String cardDescStatusArmorRegen(int amount, int duration);

  /// No description provided for @cardDescStatusPoison.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Poison.'**
  String cardDescStatusPoison(int amount);

  /// No description provided for @cardDescStatusPoisonDuration.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Poison for {duration} turns.'**
  String cardDescStatusPoisonDuration(int amount, int duration);

  /// No description provided for @cardDescStatusWeakness.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Weakness.'**
  String cardDescStatusWeakness(int amount);

  /// No description provided for @cardDescStatusWeaknessDuration.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Weakness for {duration} turns.'**
  String cardDescStatusWeaknessDuration(int amount, int duration);

  /// No description provided for @cardDescStatusVulnerable.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Vulnerable.'**
  String cardDescStatusVulnerable(int amount);

  /// No description provided for @cardDescStatusVulnerableDuration.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} Vulnerable for {duration} turns.'**
  String cardDescStatusVulnerableDuration(int amount, int duration);

  /// No description provided for @cardDescStatusMightRegen.
  ///
  /// In en, this message translates to:
  /// **'Gains {amount} Might Awakening for {duration} turns.'**
  String cardDescStatusMightRegen(int amount, int duration);

  /// No description provided for @cardDescStatusManaRegen.
  ///
  /// In en, this message translates to:
  /// **'For {duration} turns, gains {amount} Mana at turn start.'**
  String cardDescStatusManaRegen(int amount, int duration);

  /// No description provided for @cardDescStatusHpRegen.
  ///
  /// In en, this message translates to:
  /// **'For {duration} turns, heals {amount} HP at turn start.'**
  String cardDescStatusHpRegen(int amount, int duration);

  /// No description provided for @cardDescStatusCharge.
  ///
  /// In en, this message translates to:
  /// **'Applies {amount} {name}.'**
  String cardDescStatusCharge(int amount, String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @newGameOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGameOverwriteTitle;

  /// No description provided for @newGameOverwriteMessage.
  ///
  /// In en, this message translates to:
  /// **'A game is currently in progress. Starting a new one will permanently erase your current progress. Continue?'**
  String get newGameOverwriteMessage;

  /// No description provided for @newGameOverwriteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Overwrite and continue'**
  String get newGameOverwriteConfirm;

  /// No description provided for @missingItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Save restored'**
  String get missingItemsTitle;

  /// No description provided for @missingItemsMessage.
  ///
  /// In en, this message translates to:
  /// **'Some items are no longer available due to an update and have been removed: {items}. Your progress has been kept.'**
  String missingItemsMessage(Object items);

  /// No description provided for @newerSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Game from a newer version'**
  String get newerSaveTitle;

  /// No description provided for @newerSaveMessage.
  ///
  /// In en, this message translates to:
  /// **'This game was saved by a newer version of the game. It has been kept: open that version to resume it.'**
  String get newerSaveMessage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @shopExpanded.
  ///
  /// In en, this message translates to:
  /// **'Shop expanded permanently!'**
  String get shopExpanded;

  /// No description provided for @shopRerolled.
  ///
  /// In en, this message translates to:
  /// **'Cards renewed!'**
  String get shopRerolled;

  /// No description provided for @chooseCardToPurge.
  ///
  /// In en, this message translates to:
  /// **'Choose a card to purge'**
  String get chooseCardToPurge;

  /// No description provided for @cardPurged.
  ///
  /// In en, this message translates to:
  /// **'Card purged!'**
  String get cardPurged;

  /// No description provided for @chooseCardToClone.
  ///
  /// In en, this message translates to:
  /// **'Choose a card to clone'**
  String get chooseCardToClone;

  /// No description provided for @runeCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the rune whose cap rises'**
  String get runeCapTitle;

  /// No description provided for @runeCapLine.
  ///
  /// In en, this message translates to:
  /// **'Max level {from} → {to}'**
  String runeCapLine(int from, int to);

  /// No description provided for @runeCapRaised.
  ///
  /// In en, this message translates to:
  /// **'{runeName} can now reach level {level}.'**
  String runeCapRaised(String runeName, int level);

  /// No description provided for @cardCloned.
  ///
  /// In en, this message translates to:
  /// **'Card cloned!'**
  String get cardCloned;

  /// No description provided for @noCardsInStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock!'**
  String get noCardsInStock;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Lvl. {level}'**
  String levelLabel(int level);

  /// No description provided for @shopReroll.
  ///
  /// In en, this message translates to:
  /// **'Reroll'**
  String get shopReroll;

  /// No description provided for @shopRerollDesc.
  ///
  /// In en, this message translates to:
  /// **'Reroll cards for sale'**
  String get shopRerollDesc;

  /// No description provided for @shopPurge.
  ///
  /// In en, this message translates to:
  /// **'Purge'**
  String get shopPurge;

  /// No description provided for @shopPurgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Remove a card from your deck'**
  String get shopPurgeDesc;

  /// No description provided for @shopExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand Shop'**
  String get shopExpand;

  /// No description provided for @shopExpandDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently add 1 more card for sale'**
  String get shopExpandDesc;

  /// No description provided for @shopClone.
  ///
  /// In en, this message translates to:
  /// **'Mirror Magic'**
  String get shopClone;

  /// No description provided for @shopCloneDesc.
  ///
  /// In en, this message translates to:
  /// **'Clone a card from your deck'**
  String get shopCloneDesc;

  /// No description provided for @shopDeckCopy.
  ///
  /// In en, this message translates to:
  /// **'COPY FROM YOUR DECK'**
  String get shopDeckCopy;

  /// No description provided for @shopDeckCopyDesc.
  ///
  /// In en, this message translates to:
  /// **'Same rarity, without its runes.'**
  String get shopDeckCopyDesc;

  /// No description provided for @targetSingleEnemy.
  ///
  /// In en, this message translates to:
  /// **'Single enemy'**
  String get targetSingleEnemy;

  /// No description provided for @targetAllEnemies.
  ///
  /// In en, this message translates to:
  /// **'All enemies'**
  String get targetAllEnemies;

  /// No description provided for @targetSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get targetSelf;

  /// No description provided for @targetNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get targetNone;

  /// No description provided for @restCampTitle.
  ///
  /// In en, this message translates to:
  /// **'REST CAMP'**
  String get restCampTitle;

  /// No description provided for @restCampSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The crackling fire calms you...'**
  String get restCampSubtitle;

  /// No description provided for @restCampRest.
  ///
  /// In en, this message translates to:
  /// **'REST'**
  String get restCampRest;

  /// No description provided for @restCampRestDesc.
  ///
  /// In en, this message translates to:
  /// **'Restores 30% of Max HP ({amount} HP)'**
  String restCampRestDesc(int amount);

  /// No description provided for @restCampSharpen.
  ///
  /// In en, this message translates to:
  /// **'SHARPEN'**
  String get restCampSharpen;

  /// No description provided for @restCampSharpenDesc.
  ///
  /// In en, this message translates to:
  /// **'One rune on one of your cards gains a level, for gold.'**
  String get restCampSharpenDesc;

  /// No description provided for @restCampSharpenNone.
  ///
  /// In en, this message translates to:
  /// **'No rune in your deck can gain a level.'**
  String get restCampSharpenNone;

  /// No description provided for @restCampRemove.
  ///
  /// In en, this message translates to:
  /// **'REMOVE'**
  String get restCampRemove;

  /// No description provided for @restCampRemoveDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove a card from your deck.'**
  String get restCampRemoveDesc;

  /// No description provided for @restCampProceed.
  ///
  /// In en, this message translates to:
  /// **'PROCEED ONWARD'**
  String get restCampProceed;

  /// No description provided for @restCampSnackbarHeal.
  ///
  /// In en, this message translates to:
  /// **'Rest complete. You recovered {amount} HP.'**
  String restCampSnackbarHeal(int amount);

  /// No description provided for @restCampSnackbarSharpen.
  ///
  /// In en, this message translates to:
  /// **'{runeName} reaches level {level} on {cardName}!'**
  String restCampSnackbarSharpen(String runeName, int level, String cardName);

  /// No description provided for @restCampSnackbarRemove.
  ///
  /// In en, this message translates to:
  /// **'{cardName} was removed from your deck.'**
  String restCampSnackbarRemove(String cardName);

  /// No description provided for @restCampSharpenTitle.
  ///
  /// In en, this message translates to:
  /// **'SHARPEN A RUNE'**
  String get restCampSharpenTitle;

  /// No description provided for @restCampSharpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a card, then the rune that gains a level.'**
  String get restCampSharpenSubtitle;

  /// No description provided for @forgeNoEligibleRune.
  ///
  /// In en, this message translates to:
  /// **'No rune can be added to this card.'**
  String get forgeNoEligibleRune;

  /// No description provided for @restCardSelectionDeckEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your deck is empty'**
  String get restCardSelectionDeckEmpty;

  /// No description provided for @sharpenAction.
  ///
  /// In en, this message translates to:
  /// **'Sharpen — {cost} gold'**
  String sharpenAction(int cost);

  /// No description provided for @sharpenLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {from} → {to}'**
  String sharpenLevel(int from, int to);

  /// No description provided for @runeMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'Max level'**
  String get runeMaxLevel;

  /// No description provided for @wellTitle.
  ///
  /// In en, this message translates to:
  /// **'EXCHANGE WELL'**
  String get wellTitle;

  /// No description provided for @wellName.
  ///
  /// In en, this message translates to:
  /// **'Exchange Well'**
  String get wellName;

  /// No description provided for @wellDesc.
  ///
  /// In en, this message translates to:
  /// **'Swap one of a card\'s runes for another, for gold.'**
  String get wellDesc;

  /// No description provided for @wellEmpty.
  ///
  /// In en, this message translates to:
  /// **'No card in your deck carries a rune to swap.'**
  String get wellEmpty;

  /// No description provided for @wellPickCard.
  ///
  /// In en, this message translates to:
  /// **'Choose a card, then the rune to give up.'**
  String get wellPickCard;

  /// No description provided for @wellNoOption.
  ///
  /// In en, this message translates to:
  /// **'No other rune can replace it.'**
  String get wellNoOption;

  /// No description provided for @wellReceive.
  ///
  /// In en, this message translates to:
  /// **'Received at level {level}'**
  String wellReceive(int level);

  /// No description provided for @wellExchange.
  ///
  /// In en, this message translates to:
  /// **'Swap — {cost} gold'**
  String wellExchange(int cost);

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'{oldRune} becomes {newRune} (level {level}).'**
  String wellDone(String oldRune, String newRune, int level);

  /// No description provided for @wellLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the Well'**
  String get wellLeave;

  /// No description provided for @restCampRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'REMOVE A CARD'**
  String get restCampRemoveTitle;

  /// No description provided for @restCampRemoveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a card to permanently remove from your deck.'**
  String get restCampRemoveSubtitle;

  /// No description provided for @draftDeckLotSection.
  ///
  /// In en, this message translates to:
  /// **'{passive} cards'**
  String draftDeckLotSection(String passive);

  /// No description provided for @draftDeckNeutralSection.
  ///
  /// In en, this message translates to:
  /// **'Neutral cards'**
  String get draftDeckNeutralSection;

  /// No description provided for @draftDeckQuota.
  ///
  /// In en, this message translates to:
  /// **'{picked}/{quota}'**
  String draftDeckQuota(int picked, int quota);

  /// No description provided for @draftDeckProceed.
  ///
  /// In en, this message translates to:
  /// **'ENTER THE UMBRA'**
  String get draftDeckProceed;

  /// No description provided for @draftDeckSnackbarMaxLot.
  ///
  /// In en, this message translates to:
  /// **'You already picked your {quota} passive cards.'**
  String draftDeckSnackbarMaxLot(int quota);

  /// No description provided for @draftDeckSnackbarMaxNeutral.
  ///
  /// In en, this message translates to:
  /// **'You already picked your {quota} neutral cards.'**
  String draftDeckSnackbarMaxNeutral(int quota);

  /// No description provided for @heroSelectPickHint.
  ///
  /// In en, this message translates to:
  /// **'{word, select, one{Pick one.} two{Pick two.} three{Pick three.} four{Pick four.} five{Pick five.} other{Pick your cards.}}'**
  String heroSelectPickHint(String word);

  /// No description provided for @heroSelectPassivesLabel.
  ///
  /// In en, this message translates to:
  /// **'Passives — pick one'**
  String get heroSelectPassivesLabel;

  /// No description provided for @heroSelectLotCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}}'**
  String heroSelectLotCount(int count);

  /// No description provided for @heroSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your hero'**
  String get heroSelectTitle;

  /// No description provided for @heroSelectDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Your starting deck'**
  String get heroSelectDeckTitle;

  /// No description provided for @heroSelectSlotNeutral.
  ///
  /// In en, this message translates to:
  /// **'neutral'**
  String get heroSelectSlotNeutral;

  /// No description provided for @heroSelectSignatureHeader.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get heroSelectSignatureHeader;

  /// No description provided for @heroSelectCostHeader.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get heroSelectCostHeader;

  /// No description provided for @heroSelectCooldownHeader.
  ///
  /// In en, this message translates to:
  /// **'Cooldown'**
  String get heroSelectCooldownHeader;

  /// No description provided for @heroSelectEffectHeader.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get heroSelectEffectHeader;

  /// No description provided for @heroStatMaxHp.
  ///
  /// In en, this message translates to:
  /// **'Max HP'**
  String get heroStatMaxHp;

  /// No description provided for @heroStatMana.
  ///
  /// In en, this message translates to:
  /// **'Mana'**
  String get heroStatMana;

  /// No description provided for @heroStatMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get heroStatMastery;

  /// No description provided for @heroStatCrit.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get heroStatCrit;

  /// No description provided for @heroStatLuck.
  ///
  /// In en, this message translates to:
  /// **'Luck'**
  String get heroStatLuck;

  /// No description provided for @mergeLabel.
  ///
  /// In en, this message translates to:
  /// **'MERGE ({count})'**
  String mergeLabel(int count);

  /// No description provided for @mergePossible.
  ///
  /// In en, this message translates to:
  /// **'Merge possible'**
  String get mergePossible;

  /// No description provided for @mergeMoreRequired.
  ///
  /// In en, this message translates to:
  /// **'{count} more required'**
  String mergeMoreRequired(int count);

  /// No description provided for @confirmMerge.
  ///
  /// In en, this message translates to:
  /// **'Confirm Merge'**
  String get confirmMerge;

  /// No description provided for @mergeRunesLabel.
  ///
  /// In en, this message translates to:
  /// **'Runes: {runes}'**
  String mergeRunesLabel(String runes);

  /// No description provided for @mergeRunesNone.
  ///
  /// In en, this message translates to:
  /// **'Runes: none'**
  String get mergeRunesNone;

  /// No description provided for @fusionRuneTitle.
  ///
  /// In en, this message translates to:
  /// **'MERGE — CHOOSE A RUNE'**
  String get fusionRuneTitle;

  /// No description provided for @fusionRuneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The card keeps its three copies\' runes and gains one more, at level 1.'**
  String get fusionRuneSubtitle;

  /// No description provided for @fusionRuneChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get fusionRuneChoose;

  /// No description provided for @tooltipRunes.
  ///
  /// In en, this message translates to:
  /// **'Runes:'**
  String get tooltipRunes;

  /// No description provided for @statusName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, poison{Poison} might{Might} weakness{Weakness} vulnerable{Vulnerable} might_regen{Might Awakening} mana_regen{Mana Spring} armor_regen{Plated Armor} hp_regen{Life Spring} lifesteal{Lifesteal} crit_chance{Critical (Relic)} mastery{Mastery (Relic)} kunai_charge{Kunai Charge} shuriken_charge{Shuriken Charge} pen_nib_charge{Pen Nib Charge} incense_charge{Incense Burner Charge} mark{Mark} other{{id}}}'**
  String statusName(String id);

  /// No description provided for @intentSkipped.
  ///
  /// In en, this message translates to:
  /// **'{state}: does nothing this turn'**
  String intentSkipped(String state);

  /// Sentence of the tooltip on an enemy's attack intent, in the combat intents panel. {enemy} is the localized enemy name.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage.'**
  String intentAttackExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's defend intent, in the combat intents panel.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will gain {value} Armor.'**
  String intentDefendExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's buff intent, in the combat intents panel.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will gain {value} Might.'**
  String intentBuffExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's armor break intent, in the combat intents panel.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will break up to {value} of the hero\'s Armor, without touching their HP.'**
  String intentBreakArmorExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's summon intent, in the combat intents panel: the summoned enemy's name, then how many of its summons are alive out of the most it may have. The French text says the count of summons when it is more than one, and reads {gender}, feminine or other, for its article.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will summon a {summoned} at its side ({current} of {max}).'**
  String intentSummonExplanation(
    String enemy,
    String summoned,
    int current,
    int max,
    int value,
    String gender,
  );

  /// Sentence of the tooltip on an enemy's support intent (a heal or Might given to an ally) when no ally is targeted.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will have no ally left to support.'**
  String intentNoAllyExplanation(String enemy);

  /// Sentence of the tooltip on an enemy's heal intent; {target} is the bare name of the ally it will heal.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will heal {target} for {value} HP.'**
  String intentHealExplanation(String enemy, String target, int value);

  /// Sentence of the tooltip on an enemy's heal intent aimed at itself.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will heal itself for {value} HP.'**
  String intentHealSelfExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's Armor given to others; {target} is intentAllOthers.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will give {target} {value} Armor.'**
  String intentGiveArmorExplanation(String enemy, String target, int value);

  /// The {target} of a sentence about an enemy that helps every other living enemy.
  ///
  /// In en, this message translates to:
  /// **'all the others'**
  String get intentAllOthers;

  /// Sentence of the tooltip on an enemy's Might given to an ally; {target} is the bare name of that ally.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will give {target} {value} Might.'**
  String intentGiveMightExplanation(String enemy, String target, int value);

  /// Sentence of the tooltip on an attack that also applies two different statuses to the hero.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage and apply {amount} {status} and {otherAmount} {otherStatus}.'**
  String intentAttackAfflictTwiceExplanation(
    String enemy,
    int value,
    int amount,
    String status,
    int otherAmount,
    String otherStatus,
  );

  /// Tooltip label of a multi-hit attack intent: the kind name, then damage per hit times the number of hits.
  ///
  /// In en, this message translates to:
  /// **'{name}: {value}×{hits}'**
  String intentLabelHits(String name, int value, int hits);

  /// Tooltip label of a wind-up or a mark intent: its own name, or the kind name, then the damage of the blow that follows.
  ///
  /// In en, this message translates to:
  /// **'{name}: {value}'**
  String intentLabelValue(String name, int value);

  /// Sentence of the tooltip on an enemy's wind-up intent: it does nothing this turn, {value} is the damage of the blow that follows.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} winds up: it will strike for {value} damage the turn after.'**
  String intentWindUpExplanation(String enemy, int value);

  /// Sentence of the tooltip on an enemy's wind-up intent when the blow that follows has several hits.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} winds up: it will strike for {value}×{hits} damage the turn after.'**
  String intentMultiWindUpExplanation(String enemy, int value, int hits);

  /// Sentence of the tooltip on an enemy's mark intent: {value} is the damage the mark will deal, {turns} the number of hero turns at the end of which it strikes.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will mark the hero: {value} damage at the end of their {turns, select, 1{next} 2{second} 3{third} other{{turns}th}} turn.'**
  String intentMarkExplanation(String enemy, int value, String turns);

  /// Label of an egg's countdown intent, with the number of its turns left before it hatches.
  ///
  /// In en, this message translates to:
  /// **'Hatching: {value, plural, =1{1 turn} other{{value} turns}}'**
  String intentCountdown(int value);

  /// Sentence of an egg's countdown intent, in its tooltip and in the enemy sheet: the enemy that would come out of it as it stands; {gender}, feminine or other, is read by the French article.
  ///
  /// In en, this message translates to:
  /// **'In {value, plural, =1{1 turn} other{{value} turns}}, a {hatchling} will hatch: {hp} HP, attack {attack}. Each egg destroyed weakens it.'**
  String intentHatchSentence(
    int value,
    String gender,
    String hatchling,
    int hp,
    int attack,
  );

  /// Label of an enemy's feast intent, with the hit points it would regain.
  ///
  /// In en, this message translates to:
  /// **'Feast: {value, plural, =0{0 HP} other{+{value} HP}}'**
  String intentDevour(int value);

  /// Sentence of an enemy's feast intent, in its tooltip and in the enemy sheet; {target} is the bare name of the young it eats.
  ///
  /// In en, this message translates to:
  /// **'Will devour one of its young ({target}) and regain its remaining HP.'**
  String intentDevourSentence(String target);

  /// Follows the feast sentence: the blow the enemy plays instead once none of its young is left. {damage} is its value, times its hits when there are several, {total} its whole damage, read by the French plural.
  ///
  /// In en, this message translates to:
  /// **'With no young left, {name}: {damage} damage.'**
  String intentNoPreyBlow(String name, String damage, int total);

  /// Replaces the feast sentence when none of its young is left: the enemy does nothing this turn, then plays this blow on the next one. {damage} is its value, times its hits when there are several, {total} its whole damage, read by the French plural.
  ///
  /// In en, this message translates to:
  /// **'Loses its turn. Next turn, {name}: {damage} damage.'**
  String intentPreyLostBlow(String name, String damage, int total);

  /// Sentence of a feast intent when none of its young is left and no blow replaces it.
  ///
  /// In en, this message translates to:
  /// **'Will have no young left to devour.'**
  String get intentNoPreySentence;

  /// Follows the sentence of an enemy's blow that only lands while the enemy has Armor, in its tooltip and in the enemy sheet.
  ///
  /// In en, this message translates to:
  /// **'Cancelled if it has no Armor left at the end of your turn.'**
  String get intentNeedsArmor;

  /// Text of the pip of an enemy that mirrors the hero, when it has no card to send back.
  ///
  /// In en, this message translates to:
  /// **'… it watches you'**
  String get intentWatching;

  /// Sentence of a reflection with no card to send back, in the tooltip and in the enemy sheet.
  ///
  /// In en, this message translates to:
  /// **'Watches the hero, sending nothing back this turn.'**
  String get intentReflectEmpty;

  /// Sentence of a reflection, in the tooltip and in the enemy sheet: {gestures} is what it sends back, joined by the word and.
  ///
  /// In en, this message translates to:
  /// **'Sends the hero\'s last cards back: {gestures}.'**
  String intentReflectSentence(String gestures);

  /// No description provided for @intentReflectBlows.
  ///
  /// In en, this message translates to:
  /// **'{hits, plural, =1{one hit} other{{hits} hits}} of {value} damage'**
  String intentReflectBlows(int hits, int value);

  /// No description provided for @intentReflectArmor.
  ///
  /// In en, this message translates to:
  /// **'{value} Armor for itself'**
  String intentReflectArmor(int value);

  /// No description provided for @intentReflectMight.
  ///
  /// In en, this message translates to:
  /// **'{value} Might, lost with no hit to strengthen'**
  String intentReflectMight(int value);

  /// Follows the sentence of an enemy's blow that also buries the marked card of the hero's hand, in its tooltip and in the enemy sheet.
  ///
  /// In en, this message translates to:
  /// **'Then buries the marked card.'**
  String get intentThenBuries;

  /// Text of the pip that follows a hit stealing the hero's last played card.
  ///
  /// In en, this message translates to:
  /// **'steals a card'**
  String get intentStealsCard;

  /// Added after the sentence of a hit that steals a card, in the tooltip and in the enemy sheet.
  ///
  /// In en, this message translates to:
  /// **'Then steals the last card the hero played.'**
  String get intentThenStealsCard;

  /// Replaces intentThenBuries when the pit holds no more cards.
  ///
  /// In en, this message translates to:
  /// **'The pit is full: it only strikes.'**
  String get intentPitFull;

  /// Replaces intentThenBuries once the marked card has left the hero's hand.
  ///
  /// In en, this message translates to:
  /// **'No marked card.'**
  String get intentNoMarkedCard;

  /// Follows the sentence of an enemy's blow that grows with each card in its pit. The announced damage already counts them.
  ///
  /// In en, this message translates to:
  /// **'Includes {value} per buried card.'**
  String intentPerBuried(int value);

  /// Follows the sentence of an enemy's blow that grows with each fault, a forbidden card or skill the player played. The announced damage already counts them.
  ///
  /// In en, this message translates to:
  /// **'Includes {value} per fault.'**
  String intentPerFault(int value);

  /// Follows the sentence of an enemy's blow that weighs the faults, while none is counted: the status the enemy takes if it lands without any. status is a status name.
  ///
  /// In en, this message translates to:
  /// **'No faults: {value} {status} on it.'**
  String intentInnocent(int value, String status);

  /// Follows the law of an enemy whose announced intent does not weigh the faults: what each one will add to the blow, name, that does.
  ///
  /// In en, this message translates to:
  /// **'{name}: +{value} damage per fault.'**
  String intentFaultCost(String name, int value);

  /// Next to the scale around the hero: the faults counted, forbidden cards or skills the player played. Never shown at 0.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 fault} other{{count} faults}}'**
  String faultCount(int count);

  /// The law of an enemy whose announced intent makes every Attack card or signature the player plays a fault. Also a sentence of its tooltip and of the enemy sheet, where a final period is added.
  ///
  /// In en, this message translates to:
  /// **'Forbidden: Attacks'**
  String get lawAttacks;

  /// Same as lawAttacks, for Skill cards and signatures.
  ///
  /// In en, this message translates to:
  /// **'Forbidden: Skills'**
  String get lawSkills;

  /// Follows the sentence of an enemy's blow that grows with the gold it stole. The announced damage already counts it.
  ///
  /// In en, this message translates to:
  /// **'Includes {value} from the gold in its sack.'**
  String intentFromCoins(int value);

  /// Follows the sentence of the blow an enemy deals with its sack of stolen gold.
  ///
  /// In en, this message translates to:
  /// **'Then its sack bursts: the hero takes back {gold} gold.'**
  String intentThenBursts(int gold);

  /// Above the holes where an enemy buries the hero's cards, on the combat board.
  ///
  /// In en, this message translates to:
  /// **'The pit'**
  String get pitTitle;

  /// The gauge under the pit: the HP and Armor its bearer lost during the hero's turn, over what it takes to unearth a card.
  ///
  /// In en, this message translates to:
  /// **'{value} / {threshold} this turn'**
  String pitEffort(int value, int threshold);

  /// Shouted on the combat board when a card falls into the pit.
  ///
  /// In en, this message translates to:
  /// **'Buried!'**
  String get pitShoutBuried;

  /// Shouted on the combat board when a card comes back from the pit.
  ///
  /// In en, this message translates to:
  /// **'Unearthed!'**
  String get pitShoutUnearthed;

  /// On an enemy's bell, instead of its count of played cards, from its knell to the end of the hero's turn.
  ///
  /// In en, this message translates to:
  /// **'silent'**
  String get tollSilent;

  /// Shouted on the combat board when an enemy's knell falls and Armor absorbs all of it.
  ///
  /// In en, this message translates to:
  /// **'The knell tolls!'**
  String get tollShout;

  /// Shouted on the combat board when an enemy's knell falls: the HP the hero really lost.
  ///
  /// In en, this message translates to:
  /// **'The knell tolls! −{value} HP'**
  String tollShoutHp(int value);

  /// Shouted on the combat board when a many-part enemy loses a part: its own cry, then the Might each remaining part gains.
  ///
  /// In en, this message translates to:
  /// **'{shout} +{value} Might'**
  String rageShout(String shout, int value);

  /// Replaces the sentence of an enemy's blow that needs Armor, once its Armor is gone.
  ///
  /// In en, this message translates to:
  /// **'Without Armor, this blow will not land.'**
  String get intentCancelled;

  /// Sentence of the tooltip on an enemy's multi-hit attack intent, in the combat intents panel.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero {hits} times, for {value} damage per hit.'**
  String intentMultiAttackExplanation(String enemy, int value, int hits);

  /// Sentence of the tooltip on an enemy whose intent is not chosen yet, in the combat intents panel.
  ///
  /// In en, this message translates to:
  /// **'The intent of {enemy} is not known yet.'**
  String intentWaitingExplanation(String enemy);

  /// A percentage, as the combat intent pip of a lifesteal shows it.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String intentPercent(int percent);

  /// Sentence of the tooltip on an enemy's attack that also applies a status or charge to the hero. {status} is the localized status or charge name.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage and apply {amount} {status}.'**
  String intentAttackAfflictExplanation(
    String enemy,
    int value,
    int amount,
    String status,
  );

  /// Sentence of the tooltip on an enemy's attack that also heals the enemy from the HP it takes.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage and heal for {percent}% of the HP it takes.'**
  String intentAttackDrainExplanation(String enemy, int value, int percent);

  /// Sentence of the tooltip on an enemy's attack that also gives it Armor.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage and gain {amount} Armor.'**
  String intentAttackCoverExplanation(String enemy, int value, int amount);

  /// Sentence of the tooltip on an enemy's attack that also steals gold from the hero.
  ///
  /// In en, this message translates to:
  /// **'On its turn, {enemy} will attack the hero for {value} damage and steal {gold} gold.'**
  String intentAttackStealExplanation(String enemy, int value, int gold);

  /// No description provided for @deckTotalCards.
  ///
  /// In en, this message translates to:
  /// **'Total: {count} cards'**
  String deckTotalCards(int count);

  /// No description provided for @deckMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to merge 3 copies of \"{cardName}\" (Lvl. {level}) to obtain a Lvl. {nextLevel} copy?'**
  String deckMergeConfirm(String cardName, int level, int nextLevel);

  /// No description provided for @deckMergeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Merge successful: {cardName} is now Level {level}!'**
  String deckMergeSuccess(String cardName, int level);

  /// No description provided for @rarityLevel.
  ///
  /// In en, this message translates to:
  /// **'{rarity} - Lvl. {level}'**
  String rarityLevel(String rarity, int level);

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @cardDictionary.
  ///
  /// In en, this message translates to:
  /// **'Card Dictionary'**
  String get cardDictionary;

  /// No description provided for @statusCurses.
  ///
  /// In en, this message translates to:
  /// **'STATUS / CURSES'**
  String get statusCurses;

  /// No description provided for @eventGainGold.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Gold'**
  String eventGainGold(int amount);

  /// No description provided for @eventSpendGold.
  ///
  /// In en, this message translates to:
  /// **'-{amount} Gold'**
  String eventSpendGold(int amount);

  /// No description provided for @eventLoseHp.
  ///
  /// In en, this message translates to:
  /// **'-{amount} HP'**
  String eventLoseHp(int amount);

  /// No description provided for @eventGainHp.
  ///
  /// In en, this message translates to:
  /// **'+{amount} HP'**
  String eventGainHp(int amount);

  /// No description provided for @eventGainMaxHp.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Max HP'**
  String eventGainMaxHp(int amount);

  /// No description provided for @eventLoseMaxHp.
  ///
  /// In en, this message translates to:
  /// **'-{amount} Max HP'**
  String eventLoseMaxHp(int amount);

  /// No description provided for @eventGainMight.
  ///
  /// In en, this message translates to:
  /// **'+{amount} Might'**
  String eventGainMight(int amount);

  /// No description provided for @eventGainRelic.
  ///
  /// In en, this message translates to:
  /// **'+1 Relic'**
  String get eventGainRelic;

  /// No description provided for @eventTradeRelic.
  ///
  /// In en, this message translates to:
  /// **'Give up {relic}: +{amount} Gold'**
  String eventTradeRelic(String relic, int amount);

  /// No description provided for @eventGiveRelic.
  ///
  /// In en, this message translates to:
  /// **'Give up {relic}'**
  String eventGiveRelic(String relic);

  /// No description provided for @eventNoRelicToGive.
  ///
  /// In en, this message translates to:
  /// **'No relic to give up'**
  String get eventNoRelicToGive;

  /// No description provided for @eventNoRuneToSharpen.
  ///
  /// In en, this message translates to:
  /// **'No rune to sharpen'**
  String get eventNoRuneToSharpen;

  /// No description provided for @eventSharpenRune.
  ///
  /// In en, this message translates to:
  /// **'+{amount} rune level'**
  String eventSharpenRune(int amount);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @quitGame.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quitGame;

  /// No description provided for @audioSection.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audioSection;

  /// No description provided for @volumeMaster.
  ///
  /// In en, this message translates to:
  /// **'Master volume'**
  String get volumeMaster;

  /// No description provided for @volumeSfx.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get volumeSfx;

  /// No description provided for @volumeMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get volumeMusic;

  /// No description provided for @muteAll.
  ///
  /// In en, this message translates to:
  /// **'Mute all'**
  String get muteAll;

  /// No description provided for @journalSection.
  ///
  /// In en, this message translates to:
  /// **'Run log'**
  String get journalSection;

  /// No description provided for @journalRecordToggle.
  ///
  /// In en, this message translates to:
  /// **'Record my runs to help balance the game'**
  String get journalRecordToggle;

  /// No description provided for @journalExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export my run logs'**
  String get journalExportButton;

  /// No description provided for @journalExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No run recorded yet'**
  String get journalExportEmpty;

  /// No description provided for @journalExportDone.
  ///
  /// In en, this message translates to:
  /// **'Run logs exported'**
  String get journalExportDone;

  /// No description provided for @journalExportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Export cancelled'**
  String get journalExportCancelled;

  /// No description provided for @journalExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The export failed'**
  String get journalExportFailed;

  /// Cost and cooldown line of a class signature.
  ///
  /// In en, this message translates to:
  /// **'Cost: {cost} Mana · Cooldown: {cooldown, plural, =1{1 turn} other{{cooldown} turns}}'**
  String signatureCostAndCooldown(int cost, int cooldown);

  /// No description provided for @signatureNextMinor.
  ///
  /// In en, this message translates to:
  /// **'Next minor evolution at level {level}'**
  String signatureNextMinor(int level);

  /// No description provided for @signatureNextMajor.
  ///
  /// In en, this message translates to:
  /// **'Next major evolution at level {level}'**
  String signatureNextMajor(int level);

  /// No description provided for @signatureEvolutionPending.
  ///
  /// In en, this message translates to:
  /// **'Evolution to choose'**
  String get signatureEvolutionPending;

  /// Prompt under the signature bar while a signature waits for an enemy target.
  ///
  /// In en, this message translates to:
  /// **'Choose a target'**
  String get signatureChooseTarget;

  /// Turns left before a signature can be played again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 turn} other{{count} turns}}'**
  String signatureTurnsLeft(int count);

  /// A line of a signature's long-press effect list: a damage effect.
  ///
  /// In en, this message translates to:
  /// **'Deal {amount} damage'**
  String effectLineDamage(int amount);

  /// A line of a signature's long-press effect list: an armor effect.
  ///
  /// In en, this message translates to:
  /// **'Gain {amount} Block'**
  String effectLineArmor(int amount);

  /// A line of a signature's long-press effect list: a heal effect.
  ///
  /// In en, this message translates to:
  /// **'Heal {amount} HP'**
  String effectLineHeal(int amount);

  /// A line of a signature's long-press effect list: a draw effect.
  ///
  /// In en, this message translates to:
  /// **'Draw {amount, plural, =1{1 card} other{{amount} cards}}'**
  String effectLineDraw(int amount);

  /// A line of a signature's long-press effect list: a mana gain effect.
  ///
  /// In en, this message translates to:
  /// **'Gain {amount} Mana'**
  String effectLineGainMana(int amount);

  /// A line of a signature's long-press effect list: the Might status.
  ///
  /// In en, this message translates to:
  /// **'Gain {amount} Might {duration, plural, =1{this turn} other{for {duration} turns}}'**
  String effectLineMight(int amount, int duration);

  /// A line of a signature's long-press effect list: the Might regeneration status.
  ///
  /// In en, this message translates to:
  /// **'{duration, plural, =1{For 1 turn} other{For {duration} turns}}, gain {amount} Might at the start of your turn'**
  String effectLineMightRegen(int amount, int duration);

  /// A line of a signature's long-press effect list: the armor regeneration status.
  ///
  /// In en, this message translates to:
  /// **'{duration, plural, =1{For 1 turn} other{For {duration} turns}}, gain {amount} Block at the start of your turn'**
  String effectLineArmorRegen(int amount, int duration);

  /// A line of a signature's long-press effect list: the Weakness status.
  ///
  /// In en, this message translates to:
  /// **'Apply {amount} Weakness for {duration, plural, =1{1 turn} other{{duration} turns}}'**
  String effectLineWeakness(int amount, int duration);

  /// A line of a signature's long-press effect list: the Vulnerable status.
  ///
  /// In en, this message translates to:
  /// **'Apply {amount} Vulnerable for {duration, plural, =1{1 turn} other{{duration} turns}}'**
  String effectLineVulnerable(int amount, int duration);

  /// A line of a signature's long-press effect list: an elemental charge (Burn, Freeze, Shock), by its name.
  ///
  /// In en, this message translates to:
  /// **'Apply {amount} {name}'**
  String effectLineCharge(int amount, String name);

  /// A line of a signature's long-press effect list: a critical-chance bonus.
  ///
  /// In en, this message translates to:
  /// **'+{amount}% critical chance'**
  String effectLineCrit(int amount);

  /// A line of a signature's long-press effect list: the signature now targets all enemies.
  ///
  /// In en, this message translates to:
  /// **'Hits all enemies'**
  String get effectLineAllEnemies;

  /// Title of the signature evolution screen.
  ///
  /// In en, this message translates to:
  /// **'{signature} evolves'**
  String evolutionScreenTitle(String signature);

  /// Title of the signature evolution screen, when two signatures evolve together.
  ///
  /// In en, this message translates to:
  /// **'Your signatures evolve'**
  String get evolutionScreenTitleBoth;

  /// Title of the map curtain when the next pending choice is a level draft.
  ///
  /// In en, this message translates to:
  /// **'LEVEL UP!'**
  String get levelUpCurtainTitle;

  /// Text of the map curtain when the next pending choice is a level draft.
  ///
  /// In en, this message translates to:
  /// **'Your hero has grown stronger!'**
  String get levelUpCurtainSubtitle;

  /// Call to action of the map curtain when a level draft waits.
  ///
  /// In en, this message translates to:
  /// **'TAP TO CLAIM YOUR REWARDS'**
  String get levelUpCurtainAction;

  /// Title of the map curtain when the next pending choice is a minor signature evolution.
  ///
  /// In en, this message translates to:
  /// **'MINOR EVOLUTION'**
  String get evolutionCurtainTitleMinor;

  /// Title of the map curtain when the next pending choice is a major signature evolution.
  ///
  /// In en, this message translates to:
  /// **'MAJOR EVOLUTION'**
  String get evolutionCurtainTitleMajor;

  /// Map curtain text when one signature waits for its evolution.
  ///
  /// In en, this message translates to:
  /// **'{signature} can evolve'**
  String evolutionCurtainOne(String signature);

  /// Map curtain text when two signatures wait for their evolution.
  ///
  /// In en, this message translates to:
  /// **'Your signatures can evolve'**
  String get evolutionCurtainBoth;

  /// Call to action of the map curtain when a signature evolution waits.
  ///
  /// In en, this message translates to:
  /// **'TAP TO CHOOSE'**
  String get evolutionCurtainAction;

  /// Subtitle of the signature evolution screen, on a minor tier.
  ///
  /// In en, this message translates to:
  /// **'Minor evolution · hero level {level}'**
  String evolutionBoardTierMinor(int level);

  /// Subtitle of the signature evolution screen, on a major tier.
  ///
  /// In en, this message translates to:
  /// **'Major evolution · hero level {level}'**
  String evolutionBoardTierMajor(int level);

  /// Section of the evolution screen: what the current choice can take.
  ///
  /// In en, this message translates to:
  /// **'To choose'**
  String get evolutionBoardToChoose;

  /// Section of the evolution screen: the minor evolutions of the next tier.
  ///
  /// In en, this message translates to:
  /// **'Minors — at level {level}'**
  String evolutionBoardUpcomingMinors(int level);

  /// Section of the evolution screen: the major evolutions of the next tier.
  ///
  /// In en, this message translates to:
  /// **'Majors — at level {level}'**
  String evolutionBoardUpcomingMajors(int level);

  /// Section of the evolution screen: the major evolutions already taken.
  ///
  /// In en, this message translates to:
  /// **'Already taken'**
  String get evolutionBoardTaken;

  /// Section of the evolution screen: the major evolutions a taken major rules out.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get evolutionBoardExcluded;

  /// Tag of a major evolution ruled out by the taken major {name}.
  ///
  /// In en, this message translates to:
  /// **'Excluded by {name}'**
  String evolutionBoardExcludedBy(String name);

  /// Tag of a minor evolution already taken, on a tier where it cannot be raised.
  ///
  /// In en, this message translates to:
  /// **'Taken · Lvl. {level}'**
  String evolutionBoardTakenLevel(int level);

  /// Text of a minor evolution already taken: its level before and after the choice, then what it gives at that level.
  ///
  /// In en, this message translates to:
  /// **'Level {from} → {to}: {description}'**
  String evolutionBoardLevelUp(int from, int to, String description);

  /// Heading of the signature sheet on the evolution screen, before any selection.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get evolutionBoardToday;

  /// Heading of the signature sheet on the evolution screen, once an evolution is selected.
  ///
  /// In en, this message translates to:
  /// **'After this choice'**
  String get evolutionBoardAfter;

  /// Disabled confirm button of the evolution screen, before any selection.
  ///
  /// In en, this message translates to:
  /// **'Choose an evolution'**
  String get evolutionBoardPick;

  /// Disabled confirm button of the evolution screen, while a choice is missing on two signatures.
  ///
  /// In en, this message translates to:
  /// **'Choose one evolution per signature'**
  String get evolutionBoardPickBoth;

  /// Confirm button of the evolution screen, when two signatures evolve together.
  ///
  /// In en, this message translates to:
  /// **'Confirm both'**
  String get evolutionBoardTakeBoth;

  /// Confirm button of the evolution screen.
  ///
  /// In en, this message translates to:
  /// **'Take {name}'**
  String evolutionBoardTake(String name);

  /// Title of the class signatures block and of the dictionary tab.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get signatures;

  /// No description provided for @statusWeaknessHint.
  ///
  /// In en, this message translates to:
  /// **'−{percent}% damage dealt per point, down to −{max}%'**
  String statusWeaknessHint(int percent, int max);

  /// No description provided for @statusVulnerableHint.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% damage taken per point, up to +{max}%'**
  String statusVulnerableHint(int percent, int max);

  /// No description provided for @statusPoisonHint.
  ///
  /// In en, this message translates to:
  /// **'Takes {value} damage at the start of its turn'**
  String statusPoisonHint(int value);

  /// Help line of the hero's Poison, which strikes before their Armor resets; statusPoisonHint is the enemies' one.
  ///
  /// In en, this message translates to:
  /// **'Takes {value} damage at the end of the enemy turn; Armor absorbs it.'**
  String statusPoisonHeroHint(int value);

  /// Help line of an exploding charge (Burn) on the hero: it hurts them alone, before their Armor resets.
  ///
  /// In en, this message translates to:
  /// **'Burns at the end of the enemy turn, without exploding; Armor absorbs it.'**
  String get chargeExplodeHeroHint;

  /// No description provided for @statusMightHint.
  ///
  /// In en, this message translates to:
  /// **'+{value} damage on its attacks'**
  String statusMightHint(int value);

  /// No description provided for @statusMightRegenHint.
  ///
  /// In en, this message translates to:
  /// **'Gains {value} Might at the start of its turn'**
  String statusMightRegenHint(int value);

  /// No description provided for @statusArmorRegenHint.
  ///
  /// In en, this message translates to:
  /// **'Gains {value} Armor at the start of its turn'**
  String statusArmorRegenHint(int value);

  /// No description provided for @statusManaRegenHint.
  ///
  /// In en, this message translates to:
  /// **'Gains {value} Mana at the start of its turn'**
  String statusManaRegenHint(int value);

  /// No description provided for @statusHpRegenHint.
  ///
  /// In en, this message translates to:
  /// **'Recovers {value} HP at the start of its turn'**
  String statusHpRegenHint(int value);

  /// Help line of a mark on its bearer's sheet: {value} is the damage it will deal, {turns} the number of the bearer's turns at the end of which it strikes, the current one included.
  ///
  /// In en, this message translates to:
  /// **'Will strike for {value} damage at the end of {turns, select, 1{this turn} 2{their 2nd turn, this one included} 3{their 3rd turn, this one included} other{their {turns}th turn, this one included}}; Armor absorbs it.'**
  String statusMarkHint(int value, String turns);

  /// No description provided for @traitDodgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dodge {percent}%'**
  String traitDodgeTitle(int percent);

  /// No description provided for @traitDodgeHint.
  ///
  /// In en, this message translates to:
  /// **'Dodges {percent}% of the hero\'s hits: a dodged hit deals nothing, and applies nothing the card applies to it afterwards.'**
  String traitDodgeHint(int percent);

  /// No description provided for @traitRiposteTitle.
  ///
  /// In en, this message translates to:
  /// **'Riposte {percent}%'**
  String traitRiposteTitle(int percent);

  /// No description provided for @traitRiposteHint.
  ///
  /// In en, this message translates to:
  /// **'When the hero hits it: {percent}% chance to apply {amount} {status} to the hero.'**
  String traitRiposteHint(int percent, int amount, String status);

  /// No description provided for @traitPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Pack +{value}'**
  String traitPackTitle(int value);

  /// No description provided for @traitPackLeaderHint.
  ///
  /// In en, this message translates to:
  /// **'+{per} Might per living summon ({current} of {max}). Its summons gain +{per} Might while it lives.'**
  String traitPackLeaderHint(int per, int current, int max);

  /// No description provided for @traitPackMemberHint.
  ///
  /// In en, this message translates to:
  /// **'+{per} Might while its summoner lives.'**
  String traitPackMemberHint(int per);

  /// No description provided for @traitPackOrphanHint.
  ///
  /// In en, this message translates to:
  /// **'Its summoner has fallen: the pack no longer grants anything.'**
  String get traitPackOrphanHint;

  /// No description provided for @traitUnearthTitle.
  ///
  /// In en, this message translates to:
  /// **'Unearth: {value}'**
  String traitUnearthTitle(int value);

  /// No description provided for @traitUnearthHint.
  ///
  /// In en, this message translates to:
  /// **'If it loses {value} HP and Armor combined during your turn, it gives back the last buried card, once per turn.'**
  String traitUnearthHint(int value);

  /// No description provided for @traitTollTitle.
  ///
  /// In en, this message translates to:
  /// **'Knell'**
  String get traitTollTitle;

  /// No description provided for @traitTollHint.
  ///
  /// In en, this message translates to:
  /// **'The knell tolls {cards, plural, =1{after every card played} other{after {cards} cards played}}: {damage} damage at once. The count carries over between turns; after a knell, the bell stays silent until the end of the turn.'**
  String traitTollHint(int cards, int damage);

  /// No description provided for @traitSackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sack'**
  String get traitSackTitle;

  /// No description provided for @traitSackHint.
  ///
  /// In en, this message translates to:
  /// **'It keeps the stolen gold there, which weighs in some of its blows. When it dies, all that gold returns to the hero.'**
  String get traitSackHint;

  /// No description provided for @traitMirrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get traitMirrorTitle;

  /// No description provided for @traitMirrorHint.
  ///
  /// In en, this message translates to:
  /// **'It remembers the last {cards, plural, =1{card} other{{cards} cards}} played during your turn and sends {cards, plural, =1{it} other{them}} back the turn after. A card that wounds becomes a hit of {damage} damage; a card that protects or heals, {armor} Armor for itself; any other, {might} Might for the hits of the same reflection.'**
  String traitMirrorHint(int cards, int damage, int armor, int might);

  /// No description provided for @traitTheftTitle.
  ///
  /// In en, this message translates to:
  /// **'Card Thief'**
  String get traitTheftTitle;

  /// No description provided for @traitTheftHint.
  ///
  /// In en, this message translates to:
  /// **'It steals the last card you played during your turn, then plays it against you on its next action. For each Mana of its cost, at least 1, a card that wounds becomes {damage} damage in a single hit; a card that protects or heals, {armor} Armor for itself; any other, {might} Might for its next hit. The card then returns to your discard pile.'**
  String traitTheftHint(int damage, int armor, int might);

  /// No description provided for @traitSeductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Seduction'**
  String get traitSeductionTitle;

  /// No description provided for @traitSeductionHint.
  ///
  /// In en, this message translates to:
  /// **'Each card and each signature that wounds has a {chance}% chance of being seduced. In {refusal}% of cases, the hero then refuses to attack: nothing is paid, the card goes to the discard pile, the signature on cooldown. Otherwise they strike themselves for {share}% of its damage, and it does nothing else. The chance grows at each of its HP thresholds and vanishes when it dies.'**
  String traitSeductionHint(int chance, int refusal, int share);

  /// No description provided for @traitCrossingTitle.
  ///
  /// In en, this message translates to:
  /// **'Crossing'**
  String get traitCrossingTitle;

  /// No description provided for @traitCrossingHint.
  ///
  /// In en, this message translates to:
  /// **'Each of its actions moves its boat one notch forward. {turns, plural, =1{At the end of this turn} other{In {turns} turns}}, if nothing holds it, the crossing ends: \"{landing}\", a hit of {blow}, replaces its action, then another crossing begins. Ending your turn with at least {fare} Mana holds the boat: that Mana is taken before any other end-of-turn effect, and it does not move.'**
  String traitCrossingHint(int turns, String landing, String blow, int fare);

  /// Title of the box beside a mirror enemy: the gestures of the hero's last cards, that it will send back.
  ///
  /// In en, this message translates to:
  /// **'It remembers'**
  String get mirrorHeldTitle;

  /// Title of the Seduction among the hero's afflictions: the chance that each card or signature that wounds is seduced.
  ///
  /// In en, this message translates to:
  /// **'Seduction {chance}%'**
  String seductionStatusTitle(int chance);

  /// Line under the Seduction in the hero's sheet.
  ///
  /// In en, this message translates to:
  /// **'Each card and each signature that wounds has a {chance}% chance of being seduced: the hero refuses to attack, or strikes themselves.'**
  String seductionStatusHint(int chance);

  /// Shout of a seduced card or signature that the hero refuses to play.
  ///
  /// In en, this message translates to:
  /// **'The hero refuses to attack!'**
  String get seductionRefusedShout;

  /// Shout of a seduced card or signature that the hero turns against themselves.
  ///
  /// In en, this message translates to:
  /// **'The hero strikes themselves!'**
  String get seductionTurnedShout;

  /// Under the card that an announced theft would take, above the discard pile.
  ///
  /// In en, this message translates to:
  /// **'targeted'**
  String get theftAimedLabel;

  /// Title of the card a thief holds, shown beside it.
  ///
  /// In en, this message translates to:
  /// **'Stolen'**
  String get theftStolenLabel;

  /// Text of the pip that follows a betrayal: the stolen card the enemy is about to play.
  ///
  /// In en, this message translates to:
  /// **'plays {card}'**
  String intentPlaysCard(String card);

  /// Under the boat of a crossing: the turns left before the far shore, 1 when it strikes at the end of this turn.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{the far shore this turn} other{the far shore in {turns} turns}}'**
  String crossingShoreIn(int turns);

  /// Under the boat of a crossing, once the toll is paid: it does not move this turn.
  ///
  /// In en, this message translates to:
  /// **'the boat is held'**
  String get crossingHeld;

  /// At the mana orb, when ending the turn now would pay the toll.
  ///
  /// In en, this message translates to:
  /// **'the toll is ready'**
  String get crossingFareReady;

  /// Value of the second pip of an announced far shore: the Mana to keep, then the blow it leaves instead.
  ///
  /// In en, this message translates to:
  /// **'{fare}: {blow}'**
  String crossingFarePip(int fare, String blow);

  /// Shout when ending the turn pays the toll and holds the boat.
  ///
  /// In en, this message translates to:
  /// **'You pay the toll'**
  String get crossingFarePaidShout;

  /// Shout when the crossing ends and its blow falls: the name of that blow.
  ///
  /// In en, this message translates to:
  /// **'{landing}!'**
  String crossingLandedShout(String landing);

  /// No description provided for @traitContractsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get traitContractsTitle;

  /// No description provided for @traitContractsHint.
  ///
  /// In en, this message translates to:
  /// **'It offers Contracts. Each one you sign costs you {debt} HP at the end of every enemy turn, through Armor, as long as it lives. It signs the ones you refuse itself, after its action.'**
  String traitContractsHint(int debt);

  /// No description provided for @traitContractsOffer.
  ///
  /// In en, this message translates to:
  /// **'Offered: {contract}. Signed by you: {heroGain}. Signed by it: {bearerGain}.'**
  String traitContractsOffer(
    String contract,
    String heroGain,
    String bearerGain,
  );

  /// No description provided for @traitContractsOwed.
  ///
  /// In en, this message translates to:
  /// **'You have signed: {contracts}. Debt: {debt} HP per turn.'**
  String traitContractsOwed(String contracts, int debt);

  /// No description provided for @traitContractsHeld.
  ///
  /// In en, this message translates to:
  /// **'It has signed: {contracts}.'**
  String traitContractsHeld(String contracts);

  /// What signing a Contract grants, for the rest of the combat.
  ///
  /// In en, this message translates to:
  /// **'+{value} Might'**
  String contractGainMight(int value);

  /// No description provided for @contractGainMana.
  ///
  /// In en, this message translates to:
  /// **'+{value} mana per turn'**
  String contractGainMana(int value);

  /// What signing a Contract grants its bearer: more hits on its multiplying blow.
  ///
  /// In en, this message translates to:
  /// **'{value, plural, =1{+1 hit} other{+{value} hits}}'**
  String contractGainHits(int value);

  /// No description provided for @contractGainHeal.
  ///
  /// In en, this message translates to:
  /// **'Restores {percent}% of max HP'**
  String contractGainHeal(int percent);

  /// No description provided for @contractHpGain.
  ///
  /// In en, this message translates to:
  /// **'+{value} HP'**
  String contractHpGain(int value);

  /// What signed Contracts cost the hero, on their card and under the hanging sheets.
  ///
  /// In en, this message translates to:
  /// **'−{debt} HP per turn'**
  String contractDebt(int debt);

  /// Title under the hanging sheets of the Contracts the enemy signed itself.
  ///
  /// In en, this message translates to:
  /// **'Signed by it'**
  String contractSignedByBearer(int count);

  /// No description provided for @contractCardHint.
  ///
  /// In en, this message translates to:
  /// **'Signing it is free, and is not playing a card.'**
  String get contractCardHint;

  /// No description provided for @contractCardSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed: {gain}, for {debt} HP at the end of every enemy turn, through Armor, as long as it lives.'**
  String contractCardSigned(String gain, int debt);

  /// No description provided for @contractCardRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused: it signs it instead, after its action. It gains {gain}.'**
  String contractCardRefused(String gain);

  /// No description provided for @sheetSummonedTitle.
  ///
  /// In en, this message translates to:
  /// **'Summoned'**
  String get sheetSummonedTitle;

  /// No description provided for @sheetSummonedHint.
  ///
  /// In en, this message translates to:
  /// **'Grants no XP or gold, and its death triggers no \"on enemy killed\" effect.'**
  String get sheetSummonedHint;

  /// Label above a broken piece of a fallen boss.
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get pieceBroken;

  /// Sheet entry of an enemy that breaks apart instead of dying the first time.
  ///
  /// In en, this message translates to:
  /// **'Falls apart'**
  String get collapseTitle;

  /// Help line of collapseTitle; pieces lists the piece names.
  ///
  /// In en, this message translates to:
  /// **'The first time it drops to 0 HP, it breaks apart: {pieces}. Break them all and it is defeated; otherwise it rises after {turns, plural, =1{1 full turn} other{{turns} full turns}} with {share}% of its HP.'**
  String collapseHint(String pieces, int turns, int share);

  /// Sheet entry of an enemy that rose after breaking apart.
  ///
  /// In en, this message translates to:
  /// **'Risen'**
  String get risenTitle;

  /// Help line of risenTitle.
  ///
  /// In en, this message translates to:
  /// **'Its next fall is its last.'**
  String get risenHint;

  /// Follows risenHint while the armor piece was not broken.
  ///
  /// In en, this message translates to:
  /// **'It regains {armor} Armor each turn.'**
  String risenArmorHint(int armor);

  /// Sheet entry of a piece: what breaking it costs its owner.
  ///
  /// In en, this message translates to:
  /// **'Once broken'**
  String get pieceTitle;

  /// Help line of pieceTitle: share of HP the owner rises with.
  ///
  /// In en, this message translates to:
  /// **'It will rise with {broken}% of its HP instead of {share}%.'**
  String pieceShareHint(int broken, int share);

  /// Help line of pieceTitle: armor the owner loses.
  ///
  /// In en, this message translates to:
  /// **'It will no longer regain {armor} Armor each turn.'**
  String pieceArmorHint(int armor);

  /// Help line of pieceTitle: share of its blows the owner keeps.
  ///
  /// In en, this message translates to:
  /// **'Its blows will be cut to {percent}%.'**
  String pieceAttackHint(int percent);

  /// Intent section of a piece, which never acts.
  ///
  /// In en, this message translates to:
  /// **'Does not act.'**
  String get sheetIntentNone;

  /// No description provided for @lootTitle.
  ///
  /// In en, this message translates to:
  /// **'Loot: {gold} gold'**
  String lootTitle(int gold);

  /// No description provided for @lootHint.
  ///
  /// In en, this message translates to:
  /// **'Stolen gold is lost.'**
  String get lootHint;

  /// No description provided for @lootReturnedHint.
  ///
  /// In en, this message translates to:
  /// **'When it dies, all this gold returns to the hero.'**
  String get lootReturnedHint;

  /// No description provided for @sheetSectionTraits.
  ///
  /// In en, this message translates to:
  /// **'TRAITS'**
  String get sheetSectionTraits;

  /// No description provided for @floatDodge.
  ///
  /// In en, this message translates to:
  /// **'Dodge!'**
  String get floatDodge;

  /// No description provided for @floatRiposte.
  ///
  /// In en, this message translates to:
  /// **'Riposte!'**
  String get floatRiposte;

  /// Floats over an enemy no damage can reach, once per hit stopped; also the name of that status.
  ///
  /// In en, this message translates to:
  /// **'Sheltered'**
  String get sheltered;

  /// Help line of the sheltered status; also follows the sentence of the intent that shelters its bearer.
  ///
  /// In en, this message translates to:
  /// **'No damage can reach it until the end of its turn.'**
  String get shelteredHint;

  /// No description provided for @floatGoldLost.
  ///
  /// In en, this message translates to:
  /// **'−{gold} gold'**
  String floatGoldLost(int gold);

  /// No description provided for @floatGoldReturned.
  ///
  /// In en, this message translates to:
  /// **'+{gold} gold'**
  String floatGoldReturned(int gold);

  /// No description provided for @intentNameDevastatingAttack.
  ///
  /// In en, this message translates to:
  /// **'Devastating Attack'**
  String get intentNameDevastatingAttack;

  /// No description provided for @intentNameHeavyAttack.
  ///
  /// In en, this message translates to:
  /// **'Heavy Attack'**
  String get intentNameHeavyAttack;

  /// No description provided for @intentNameAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get intentNameAttack;

  /// No description provided for @intentNameQuickAttack.
  ///
  /// In en, this message translates to:
  /// **'Quick Attack'**
  String get intentNameQuickAttack;

  /// No description provided for @intentNameDefend.
  ///
  /// In en, this message translates to:
  /// **'Defend'**
  String get intentNameDefend;

  /// No description provided for @intentNameBuff.
  ///
  /// In en, this message translates to:
  /// **'Buff Might'**
  String get intentNameBuff;

  /// No description provided for @intentNameBreakArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor Break'**
  String get intentNameBreakArmor;

  /// No description provided for @intentNameSummon.
  ///
  /// In en, this message translates to:
  /// **'Summon'**
  String get intentNameSummon;

  /// No description provided for @intentNameHeal.
  ///
  /// In en, this message translates to:
  /// **'Heal'**
  String get intentNameHeal;

  /// No description provided for @intentNameWindUp.
  ///
  /// In en, this message translates to:
  /// **'Wind-up'**
  String get intentNameWindUp;

  /// No description provided for @intentNameMark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get intentNameMark;

  /// No description provided for @intentNameCountdown.
  ///
  /// In en, this message translates to:
  /// **'Hatching'**
  String get intentNameCountdown;

  /// No description provided for @intentNameReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get intentNameReflect;

  /// No description provided for @intentNameDevour.
  ///
  /// In en, this message translates to:
  /// **'Feast'**
  String get intentNameDevour;

  /// No description provided for @intentNamePiercingAttack.
  ///
  /// In en, this message translates to:
  /// **'Piercing Attack'**
  String get intentNamePiercingAttack;

  /// The sentence of a piercing enemy attack, in its tooltip and in the enemy sheet: the attack sentence without its final period, then what the hit ignores.
  ///
  /// In en, this message translates to:
  /// **'{sentence}, ignoring their armor.'**
  String intentIgnoringArmor(String sentence);

  /// No description provided for @sheetIntentAttack.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage.'**
  String sheetIntentAttack(int value);

  /// No description provided for @sheetIntentMultiAttack.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero {hits} times, for {value} damage per hit.'**
  String sheetIntentMultiAttack(int value, int hits);

  /// No description provided for @sheetIntentDefend.
  ///
  /// In en, this message translates to:
  /// **'Will gain {value} Armor.'**
  String sheetIntentDefend(int value);

  /// No description provided for @sheetIntentBuff.
  ///
  /// In en, this message translates to:
  /// **'Will gain {value} Might.'**
  String sheetIntentBuff(int value);

  /// No description provided for @sheetIntentBreakArmor.
  ///
  /// In en, this message translates to:
  /// **'Will break up to {value} of the hero\'s Armor, without touching their HP.'**
  String sheetIntentBreakArmor(int value);

  /// Sheet sentence of an enemy's summon intent; {gender}, feminine or other, is read by the French article.
  ///
  /// In en, this message translates to:
  /// **'Will summon a {summoned} at its side ({current} of {max}).'**
  String sheetIntentSummon(
    String summoned,
    int current,
    int max,
    String gender,
  );

  /// No description provided for @sheetIntentNoAlly.
  ///
  /// In en, this message translates to:
  /// **'Will have no ally left to support.'**
  String get sheetIntentNoAlly;

  /// Sheet sentence of an enemy's heal intent; {target} is the bare name of the ally.
  ///
  /// In en, this message translates to:
  /// **'Will heal {target} for {value} HP.'**
  String sheetIntentHeal(String target, int value);

  /// Sheet sentence of an enemy's heal intent aimed at itself.
  ///
  /// In en, this message translates to:
  /// **'Will heal itself for {value} HP.'**
  String sheetIntentHealSelf(int value);

  /// Sheet sentence of an enemy's wind-up intent: {value} is the damage of the blow that follows.
  ///
  /// In en, this message translates to:
  /// **'Winds up: it will strike for {value} damage the turn after.'**
  String sheetIntentWindUp(int value);

  /// Sheet sentence of an enemy's wind-up intent when the blow that follows has several hits.
  ///
  /// In en, this message translates to:
  /// **'Winds up: it will strike for {value}×{hits} damage the turn after.'**
  String sheetIntentMultiWindUp(int value, int hits);

  /// Sheet sentence of an enemy's mark intent: {value} is the damage the mark will deal, {turns} the number of hero turns at the end of which it strikes.
  ///
  /// In en, this message translates to:
  /// **'Will mark the hero: {value} damage at the end of their {turns, select, 1{next} 2{second} 3{third} other{{turns}th}} turn.'**
  String sheetIntentMark(int value, String turns);

  /// Sheet sentence of an enemy's Armor given to others; {target} is intentAllOthers.
  ///
  /// In en, this message translates to:
  /// **'Will give {target} {value} Armor.'**
  String sheetIntentGiveArmor(String target, int value);

  /// Sheet sentence of an enemy's Might given to an ally.
  ///
  /// In en, this message translates to:
  /// **'Will give {target} {value} Might.'**
  String sheetIntentGiveMight(String target, int value);

  /// Sheet sentence of an attack that also applies two different statuses to the hero.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage and apply {amount} {status} and {otherAmount} {otherStatus}.'**
  String sheetIntentAttackAfflictTwice(
    int value,
    int amount,
    String status,
    int otherAmount,
    String otherStatus,
  );

  /// No description provided for @sheetIntentAttackAfflict.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage and apply {amount} {status}.'**
  String sheetIntentAttackAfflict(int value, int amount, String status);

  /// No description provided for @sheetIntentAttackDrain.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage and heal for {percent}% of the HP it takes.'**
  String sheetIntentAttackDrain(int value, int percent);

  /// Sheet sentence of an enemy's attack that also gives it Armor.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage and gain {amount} Armor.'**
  String sheetIntentAttackCover(int value, int amount);

  /// No description provided for @sheetIntentAttackSteal.
  ///
  /// In en, this message translates to:
  /// **'Will attack the hero for {value} damage and steal {gold} gold.'**
  String sheetIntentAttackSteal(int value, int gold);

  /// No description provided for @sheetIntentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Intent not known yet.'**
  String get sheetIntentWaiting;

  /// No description provided for @sheetIntentRuleWeighted.
  ///
  /// In en, this message translates to:
  /// **'Picks at random: {options}.'**
  String sheetIntentRuleWeighted(String options);

  /// No description provided for @intentRuleOptionFirst.
  ///
  /// In en, this message translates to:
  /// **'{label} ({weight} in {total})'**
  String intentRuleOptionFirst(String label, int weight, int total);

  /// No description provided for @intentRuleOption.
  ///
  /// In en, this message translates to:
  /// **'{label} ({weight} in {total})'**
  String intentRuleOption(String label, int weight, int total);

  /// No description provided for @intentRuleOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get intentRuleOr;

  /// No description provided for @sheetIntentRuleConditional.
  ///
  /// In en, this message translates to:
  /// **'Summons while it has fewer than {max, select, 1{one} 2{two} 3{three} other{{max}}} {summonedPlural}; otherwise, {label}.'**
  String sheetIntentRuleConditional(
    String max,
    String summonedPlural,
    String label,
  );

  /// No description provided for @sheetIntentRuleConditionalOne.
  ///
  /// In en, this message translates to:
  /// **'Summons if it has no {summoned}; otherwise, {label}.'**
  String sheetIntentRuleConditionalOne(String summoned, String label);

  /// A clause of the sheet rule of a support: its heal and who it targets.
  ///
  /// In en, this message translates to:
  /// **'Heals {target}'**
  String sheetRuleHeal(String target);

  /// A clause of the sheet rule of a support: the Might it gives and who it targets.
  ///
  /// In en, this message translates to:
  /// **'Might +{value} to {target}'**
  String sheetRuleMight(int value, String target);

  /// No description provided for @sheetRuleTargetMostWounded.
  ///
  /// In en, this message translates to:
  /// **'the most wounded ally'**
  String get sheetRuleTargetMostWounded;

  /// No description provided for @sheetRuleTargetStrongest.
  ///
  /// In en, this message translates to:
  /// **'the ally that hits hardest'**
  String get sheetRuleTargetStrongest;

  /// The most wounded ally, when the rule has a threshold in percent of HP lost.
  ///
  /// In en, this message translates to:
  /// **'the most wounded ally, if it has lost at least {minLost}% of its HP'**
  String sheetRuleTargetMostWoundedMin(int minLost);

  /// Joins the clauses of a support's rule, in order.
  ///
  /// In en, this message translates to:
  /// **'{first}; otherwise, {next}'**
  String sheetIntentRuleTargetNext(String first, String next);

  /// Sheet rule of a support: its clauses, then what it does with no ally to target.
  ///
  /// In en, this message translates to:
  /// **'{clauses}; with no ally, {label}.'**
  String sheetIntentRuleTarget(String clauses, String label);

  /// No description provided for @sheetPhaseNext.
  ///
  /// In en, this message translates to:
  /// **'Below {below}% of its HP, {name}: {intents}'**
  String sheetPhaseNext(int below, String name, String intents);

  /// Follows the line of an enemy's next phase, in its sheet, when entering that phase replaces the intent it has announced.
  ///
  /// In en, this message translates to:
  /// **'Interrupts the announced action.'**
  String get sheetPhaseCuts;

  /// Follows the line of an enemy's next phase, in its sheet, when that phase changes the dose of its riposte.
  ///
  /// In en, this message translates to:
  /// **'Its riposte will apply {amount} {status}.'**
  String sheetPhaseRiposte(int amount, String status);

  /// Sheet line of two phases at the same threshold: the bare names of what each one opens with.
  ///
  /// In en, this message translates to:
  /// **'Below {below}% of its HP: {withMinion} if it has young left, otherwise {without}.'**
  String sheetPhaseSisters(int below, String withMinion, String without);

  /// No description provided for @sheetPhaseCurrent.
  ///
  /// In en, this message translates to:
  /// **'{icon} {state}: {intents}'**
  String sheetPhaseCurrent(String icon, String state, String intents);

  /// No description provided for @sheetPhaseSequence.
  ///
  /// In en, this message translates to:
  /// **'{intents}.'**
  String sheetPhaseSequence(String intents);

  /// No description provided for @sheetPhaseThen.
  ///
  /// In en, this message translates to:
  /// **'then'**
  String get sheetPhaseThen;

  /// No description provided for @sheetPhaseEveryTurn.
  ///
  /// In en, this message translates to:
  /// **'{label}, every turn.'**
  String sheetPhaseEveryTurn(String label);

  /// No description provided for @heroHpBar.
  ///
  /// In en, this message translates to:
  /// **'{current} / {max} HP'**
  String heroHpBar(int current, int max);

  /// No description provided for @signatureReady.
  ///
  /// In en, this message translates to:
  /// **'ready'**
  String get signatureReady;

  /// No description provided for @signatureRechargeIn.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, =1{1 turn} other{{count} turns}}'**
  String signatureRechargeIn(int count);

  /// No description provided for @sheetArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor {value}'**
  String sheetArmor(int value);

  /// No description provided for @sheetMight.
  ///
  /// In en, this message translates to:
  /// **'Might {value}'**
  String sheetMight(int value);

  /// No description provided for @sheetSectionIntent.
  ///
  /// In en, this message translates to:
  /// **'INTENT'**
  String get sheetSectionIntent;

  /// No description provided for @sheetSectionBonuses.
  ///
  /// In en, this message translates to:
  /// **'BUFFS'**
  String get sheetSectionBonuses;

  /// No description provided for @sheetSectionAlterations.
  ///
  /// In en, this message translates to:
  /// **'DEBUFFS'**
  String get sheetSectionAlterations;

  /// No description provided for @sheetTurnsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 turn left} other{{count} turns left}}'**
  String sheetTurnsLeft(int count);

  /// No description provided for @tabBuff.
  ///
  /// In en, this message translates to:
  /// **'{name} +{value}'**
  String tabBuff(String name, int value);

  /// No description provided for @tabDebuff.
  ///
  /// In en, this message translates to:
  /// **'{name} {value}'**
  String tabDebuff(String name, int value);

  /// No description provided for @tabChargePoints.
  ///
  /// In en, this message translates to:
  /// **'{name} {points}/{threshold}'**
  String tabChargePoints(String name, int points, int threshold);

  /// No description provided for @tabChargeOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} {points}'**
  String tabChargeOpen(String name, int points);

  /// No description provided for @statusPassiveCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get statusPassiveCounter;

  /// No description provided for @cardCostHp.
  ///
  /// In en, this message translates to:
  /// **'Costs {amount} HP'**
  String cardCostHp(int amount);

  /// No description provided for @cardCostArmor.
  ///
  /// In en, this message translates to:
  /// **'Costs {amount} Block'**
  String cardCostArmor(int amount);

  /// No description provided for @cardDescDamageHits.
  ///
  /// In en, this message translates to:
  /// **'Deal {amount} damage {hits} times.'**
  String cardDescDamageHits(int amount, int hits);

  /// No description provided for @cardScaleArmor.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per point of Block'**
  String cardScaleArmor(String ratio);

  /// No description provided for @cardScaleArmorPer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} Block'**
  String cardScaleArmorPer(int per);

  /// No description provided for @cardScaleMissingHp.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per missing HP'**
  String cardScaleMissingHp(String ratio);

  /// No description provided for @cardScaleMissingHpPer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} missing HP'**
  String cardScaleMissingHpPer(int per);

  /// No description provided for @cardScaleCardsPlayed.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per card played this turn'**
  String cardScaleCardsPlayed(String ratio);

  /// No description provided for @cardScaleCardsPlayedPer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} cards played this turn'**
  String cardScaleCardsPlayedPer(int per);

  /// No description provided for @cardScaleEnemiesAlive.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per enemy'**
  String cardScaleEnemiesAlive(String ratio);

  /// No description provided for @cardScaleEnemiesAlivePer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} enemies'**
  String cardScaleEnemiesAlivePer(int per);

  /// No description provided for @cardScaleTargetStatus.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per point of {status} on the target'**
  String cardScaleTargetStatus(String ratio, String status);

  /// No description provided for @cardScaleTargetStatusPer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} points of {status} on the target'**
  String cardScaleTargetStatusPer(int per, String status);

  /// No description provided for @cardScaleTargetMissingHp.
  ///
  /// In en, this message translates to:
  /// **'+{ratio} per missing HP on the target'**
  String cardScaleTargetMissingHp(String ratio);

  /// No description provided for @cardScaleTargetMissingHpPer.
  ///
  /// In en, this message translates to:
  /// **'+1 per {per} missing HP on the target'**
  String cardScaleTargetMissingHpPer(int per);

  /// No description provided for @guarded.
  ///
  /// In en, this message translates to:
  /// **'Shielded'**
  String guarded(String gender);

  /// No description provided for @guardedHint.
  ///
  /// In en, this message translates to:
  /// **'Takes no damage while another enemy stands.'**
  String get guardedHint;

  /// No description provided for @stunned.
  ///
  /// In en, this message translates to:
  /// **'Stunned'**
  String stunned(String gender);

  /// No description provided for @stunnedHint.
  ///
  /// In en, this message translates to:
  /// **'Does nothing this turn.'**
  String get stunnedHint;

  /// No description provided for @rewindAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get rewindAgain;

  /// No description provided for @rewindAgainHint.
  ///
  /// In en, this message translates to:
  /// **'The attack will be played twice. If frozen, the boss does nothing.'**
  String get rewindAgainHint;

  /// No description provided for @rewindDejaVu.
  ///
  /// In en, this message translates to:
  /// **'Déjà vu'**
  String get rewindDejaVu;

  /// No description provided for @rewindDejaVuHint.
  ///
  /// In en, this message translates to:
  /// **'Next turn, you draw this turn\'s hand again. Exhausted cards are replaced. A stun before then cancels it.'**
  String get rewindDejaVuHint;

  /// No description provided for @tooltipFinalBossDesc.
  ///
  /// In en, this message translates to:
  /// **'The last fight. Win it, and you leave the loop.'**
  String get tooltipFinalBossDesc;

  /// No description provided for @flashesLabel.
  ///
  /// In en, this message translates to:
  /// **'Flashes'**
  String get flashesLabel;

  /// No description provided for @flashesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get flashesOff;

  /// No description provided for @flashesReduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced'**
  String get flashesReduced;

  /// No description provided for @flashesNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get flashesNormal;

  /// No description provided for @dialogueSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get dialogueSkip;

  /// No description provided for @portalGains.
  ///
  /// In en, this message translates to:
  /// **'Gains'**
  String get portalGains;

  /// No description provided for @portalRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get portalRisks;

  /// No description provided for @portalContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get portalContinue;

  /// No description provided for @portalContinueHint.
  ///
  /// In en, this message translates to:
  /// **'One more loop, through {place}'**
  String portalContinueHint(String place);

  /// No description provided for @portalContinueGains.
  ///
  /// In en, this message translates to:
  /// **'{places, select, 5{Five} other{{places}}} places to grow stronger. {points} more points if you beat the final boss.'**
  String portalContinueGains(String places, int points);

  /// No description provided for @portalContinueRisks.
  ///
  /// In en, this message translates to:
  /// **'The final boss will go from {hp} to {nextHp} HP and hit {percent}% harder.'**
  String portalContinueRisks(int hp, int nextHp, int percent);

  /// No description provided for @portalEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter the Void'**
  String get portalEnter;

  /// No description provided for @portalEnterHint.
  ///
  /// In en, this message translates to:
  /// **'Face what holds the loop'**
  String get portalEnterHint;

  /// No description provided for @portalEnterGains.
  ///
  /// In en, this message translates to:
  /// **'Beat the final boss, and you leave the loop with your score.'**
  String get portalEnterGains;

  /// No description provided for @portalEnterRisks.
  ///
  /// In en, this message translates to:
  /// **'{floors, select, 10{Ten} other{{floors}}} floors, a {hp} HP boss, no way back. If you die, you get no score.'**
  String portalEnterRisks(String floors, int hp);

  /// No description provided for @scoresTitle.
  ///
  /// In en, this message translates to:
  /// **'You leave the loop'**
  String get scoresTitle;

  /// No description provided for @scoresFreed.
  ///
  /// In en, this message translates to:
  /// **'The {boss} is free.'**
  String scoresFreed(String gender, String boss);

  /// No description provided for @scoresHero.
  ///
  /// In en, this message translates to:
  /// **'The {hero}'**
  String scoresHero(String hero);

  /// No description provided for @scoresLevel.
  ///
  /// In en, this message translates to:
  /// **'level {level}'**
  String scoresLevel(int level);

  /// No description provided for @scoresPlayTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get scoresPlayTime;

  /// No description provided for @scoresPlayTimeValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes}'**
  String scoresPlayTimeValue(int hours, String minutes);

  /// No description provided for @scoresPlayTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String scoresPlayTimeMinutes(int minutes);

  /// No description provided for @scoresTurns.
  ///
  /// In en, this message translates to:
  /// **'Turns played'**
  String get scoresTurns;

  /// No description provided for @scoresCardsPlayed.
  ///
  /// In en, this message translates to:
  /// **'Cards played'**
  String get scoresCardsPlayed;

  /// No description provided for @scoresDamageDealt.
  ///
  /// In en, this message translates to:
  /// **'Damage dealt'**
  String get scoresDamageDealt;

  /// No description provided for @scoresDamageTaken.
  ///
  /// In en, this message translates to:
  /// **'Damage taken'**
  String get scoresDamageTaken;

  /// No description provided for @scoresBiggestHit.
  ///
  /// In en, this message translates to:
  /// **'Biggest hit'**
  String get scoresBiggestHit;

  /// No description provided for @scoresGoldGained.
  ///
  /// In en, this message translates to:
  /// **'Gold earned'**
  String get scoresGoldGained;

  /// No description provided for @scoresRelics.
  ///
  /// In en, this message translates to:
  /// **'Relics'**
  String get scoresRelics;

  /// No description provided for @scoresDeckSize.
  ///
  /// In en, this message translates to:
  /// **'Cards in deck'**
  String get scoresDeckSize;

  /// No description provided for @scoresPlaces.
  ///
  /// In en, this message translates to:
  /// **'The places of the last loop'**
  String get scoresPlaces;

  /// No description provided for @scoresFinalBoss.
  ///
  /// In en, this message translates to:
  /// **'Final boss beaten'**
  String get scoresFinalBoss;

  /// No description provided for @scoresLoops.
  ///
  /// In en, this message translates to:
  /// **'Extra loops dared'**
  String get scoresLoops;

  /// No description provided for @scoresNoLoop.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get scoresNoLoop;

  /// No description provided for @scoresBosses.
  ///
  /// In en, this message translates to:
  /// **'Bosses beaten'**
  String get scoresBosses;

  /// No description provided for @scoresElites.
  ///
  /// In en, this message translates to:
  /// **'Elites beaten'**
  String get scoresElites;

  /// No description provided for @scoresEnemies.
  ///
  /// In en, this message translates to:
  /// **'Enemies beaten'**
  String get scoresEnemies;

  /// No description provided for @scoresCount.
  ///
  /// In en, this message translates to:
  /// **'{count} × {points}'**
  String scoresCount(int count, int points);

  /// No description provided for @scoresNumber.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String scoresNumber(int value);

  /// No description provided for @scoresTotal.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoresTotal;

  /// No description provided for @scoresDebugRun.
  ///
  /// In en, this message translates to:
  /// **'Debug run'**
  String get scoresDebugRun;

  /// No description provided for @scoresClose.
  ///
  /// In en, this message translates to:
  /// **'Close the book'**
  String get scoresClose;

  /// No description provided for @scoresPrice.
  ///
  /// In en, this message translates to:
  /// **'Nothing escapes the loop.'**
  String get scoresPrice;

  /// No description provided for @scoresNextBoss.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, feminine{She will be waiting at the end of the next loop.} other{He will be waiting at the end of the next loop.}}'**
  String scoresNextBoss(String gender);

  /// No description provided for @scoresFinal.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String scoresFinal(int score);

  /// No description provided for @scoresHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get scoresHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
