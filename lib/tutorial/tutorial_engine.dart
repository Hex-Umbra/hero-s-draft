import 'dart:math';

import 'package:flutter/foundation.dart';
import '../models/data/game_data_registry.dart';
import '../models/card_instance.dart';
import '../models/data/card_data.dart';
import '../models/data/forge_upgrade_data.dart';
import '../models/data/hero_data.dart';
import '../models/data/passive_data.dart';
import '../models/entity_stats.dart';
import '../models/enemy_instance.dart';
import '../game/services/damage_pipeline.dart';
import '../game/services/forge_rune_rules.dart';
import '../game/systems/cost_rules.dart';
import '../game/systems/stat_gains.dart';
import '../game/systems/power_rules.dart';
import 'tutorial_data.dart';
import 'tutorial_fixtures.dart';
import 'tutorial_step.dart';

class TutorialMockState {
  // --- Tranche persistante (écrite par les étapes 02 et 03) ---
  HeroData? chosenHero;
  PassiveData? activePassive;
  List<CardInstance> masterDeck = [];

  // --- Tranche scratch (réinitialisée à chaque étape) ---
  EntityStats heroStats = EntityStats(
    maxPv: 80,
    currentPv: 80,
    maxMana: 3,
    currentMana: 3,
    armure: 0,
    might: 0,
  );
  List<CardInstance> hand = [];
  EnemyInstance? enemy;
  int playerXp = 0;
  int playerLevel = 1;
  int pendingDrafts = 0;
  bool hasDrafted = false;

  /// L'offre de runes de la fusion de l'étape Fusion (spec P-43 E2, A18) :
  /// tirée à la fusion, vidée par le choix.
  List<String> mergeOffer = [];

  /// Statistiques de départ dérivées de la classe choisie, ou valeurs de
  /// repli tant que l'étape 02 n'a pas été franchie.
  EntityStats baseStatsForHero() {
    final hero = chosenHero;
    if (hero == null) {
      return EntityStats(
        maxPv: 80,
        currentPv: 80,
        maxMana: 3,
        currentMana: 3,
        armure: 0,
        might: 0,
      );
    }
    // `critChance` est volontairement absent : le tutoriel le force à 0.
    // Ses démonstrations annoncent les dégâts d'une carte avant de la jouer
    // (`DamagePipeline` tire le critique au hasard), et un Berserker à
    // `critChance` > 0 les rendrait faux une fois sur dix. C'est l'unique
    // exception, explicite et testée, à la fidélité au jeu d'ADR-081
    // (spec P-41, §9.1) : tout le reste de l'identité de la classe est copié,
    // orientation de la Puissance et règles de stat comprises.
    return EntityStats(
      maxPv: hero.maxHp,
      currentPv: hero.maxHp,
      maxMana: hero.maxMana,
      currentMana: hero.maxMana,
      armure: 0,
      mastery: hero.mastery,
      might: 0,
      mightTargets: hero.mightTargets,
      luck: hero.luck,
    );
  }

  /// Réinitialise uniquement la tranche scratch.
  void resetScratch() {
    heroStats = baseStatsForHero();
    hand = [];
    enemy = null;
    playerXp = 0;
    playerLevel = 1;
    pendingDrafts = 0;
    hasDrafted = false;
    mergeOffer = [];
  }
}

class TutorialEngine extends ChangeNotifier {
  final GameDataRegistry data;
  late final TutorialFixtures fixtures;

  int _currentStepIndex = 0;
  final TutorialMockState mockState = TutorialMockState();

  /// Le tirage de l'offre de fusion, sans graine, comme au jeu.
  final Random _rng = Random();

  TutorialEngine({required this.data}) {
    fixtures = TutorialFixtures(data);
  }

  int get currentStepIndex => _currentStepIndex;

  bool get isLastStep => _currentStepIndex == kTutorialSteps.length - 1;

  void nextStep() {
    if (_currentStepIndex >= kTutorialSteps.length - 1) return;
    _currentStepIndex++;
    // `>=` et non `>` : atteindre le plancher suffit à verrouiller l'amont.
    if (_currentStepIndex >= _upstreamFloorIndex) _upstreamLocked = true;
    prepareStep(_currentStepIndex);
    notifyListeners();
  }

  void prevStep() {
    if (_currentStepIndex <= minReachableStep) return;
    _currentStepIndex--;
    prepareStep(_currentStepIndex);
    notifyListeners();
  }

  /// Indice plancher du retour en arrière une fois les étapes d'amont
  /// franchies. Dans le parcours cible à 15 étapes, l'indice 3 est « La
  /// Carte du Monde », la première étape qui suit le draft de départ :
  /// revenir en deçà invaliderait la classe et le deck dont dépendent toutes
  /// les étapes suivantes.
  static const int _upstreamFloorIndex = 3;

  bool _upstreamLocked = false;

  int get minReachableStep => _upstreamLocked ? _upstreamFloorIndex : 0;

  void chooseHero(HeroData hero) {
    mockState.chosenHero = hero;
    // Le premier du point d'accès, comme à l'écran de sélection : un choix
    // par défaut, pas une fatalité — `choosePassive` le remplace. La liste
    // est vide si aucun passif ne vise la classe, ce qu'aucune des trois
    // classes livrées ne présente.
    final passives = fixtures.passivesFor(hero);
    mockState.activePassive = passives.isEmpty ? null : passives.first;
    mockState.heroStats = mockState.baseStatsForHero();
    // Régression : revenir choisir une autre classe après avoir drafté un
    // deck laissait `masterDeck` intact. `_isStepActionComplete` ne lit que
    // `masterDeck.isNotEmpty` pour déverrouiller SUIVANT à l'étape 03, donc
    // le bouton restait actif avec les cartes de l'ancienne classe alors que
    // l'écran de draft, remonté à neuf par la `PageView`, affichait 0/5 pour
    // la nouvelle.
    mockState.masterDeck = [];
    notifyListeners();
  }

  /// Retient [passive] parmi ceux que la classe choisie ouvre.
  ///
  /// Le deck n'est pas remis à zéro, contrairement à `chooseHero` : changer
  /// de passif ne change pas le deck, et l'étape 03 reste franchie.
  void choosePassive(PassiveData passive) {
    mockState.activePassive = passive;
    notifyListeners();
  }

  /// Fixe le deck de départ : les cartes choisies, rien d'autre, comme
  /// `StarterDeckDraftScreen._startAdventure` — les signatures de la classe
  /// ne sont pas des cartes. Un draft vide donne un deck vide :
  /// `_isStepActionComplete` lit `masterDeck.isNotEmpty` pour savoir si
  /// l'étape est terminée, et ne doit donc jamais voir un deck non vide tant
  /// que la sélection n'est pas complète.
  void setStarterDeck(List<CardData> chosen) {
    mockState.masterDeck = [
      for (final card in chosen) CardInstance(data: card),
    ];
    notifyListeners();
  }

  /// Prépare l'étape [index] : réinitialise la tranche scratch, puis pose le
  /// décor propre à l'étape. La tranche persistante (classe, deck) survit.
  ///
  /// `seedHand`/`seedEnemy` notifient chacun individuellement ; les appeler
  /// tels quels ici produirait jusqu'à trois notifications par changement
  /// d'étape (une par semis, plus celle de `nextStep`/`prevStep`), soit
  /// autant de reconstructions complètes de l'écran. On passe donc par leurs
  /// variantes privées, sans notification, et une seule notification est
  /// émise à la fin de cette méthode.
  void prepareStep(int index) {
    mockState.resetScratch();
    _armorGainedThisStep = false;
    _manaWarningPending = false;

    switch (kTutorialSteps[index].type) {
      case TutorialStepType.cards:
        _seedHand([
          TutorialFixtureIds.strike,
          TutorialFixtureIds.defend,
          TutorialFixtureIds.fireball,
        ]);
        break;
      case TutorialStepType.playCard:
        _seedEnemy();
        _seedPlayCardHand();
        break;
      case TutorialStepType.armorDamage:
        _seedEnemy();
        break;
      case TutorialStepType.merge:
        _seedMergeHand();
        break;
      case TutorialStepType.draft:
        mockState.playerLevel = 2;
        break;
      default:
        break;
    }

    notifyListeners();
  }

  /// Peuple la main à partir d'ids de cartes du registre.
  void seedHand(List<String> cardIds) {
    _seedHand(cardIds);
    notifyListeners();
  }

  void _seedHand(List<String> cardIds) {
    mockState.hand = cardIds
        .map((id) => CardInstance(data: fixtures.card(id)))
        .toList();
  }

  /// Sème la main de l'étape « Jouer des cartes & finir le tour » : une
  /// attaque du deck du joueur qui cible un ennemi, et une compétence du même
  /// deck qui donne de l'Armure — les deux gestes que la leçon enseigne, et
  /// les deux seuls que `TutorialPlayCardWidget` sait accepter en
  /// glisser-déposer (zone ennemie : `singleEnemy` ; zone Héros : `self`).
  /// Repli sur les fixtures si le deck n'en contient pas un de chaque : le
  /// pool de départ interdit les doublons, rien n'oblige à drafter Frappe ou
  /// Défense, et l'étape 03 a pu être sautée (deck vide).
  ///
  /// Une attaque `singleEnemy` qui donne aussi de l'Armure (elle inflige des
  /// dégâts *et* donne de l'Armure), retenue comme « l'attaque » de la leçon,
  /// ferait gagner de l'Armure en jouant sur l'ennemi : `_isStepActionComplete`
  /// se satisferait d'un seul geste au lieu des deux. `_isEnemyTargetingAttack`
  /// écarte donc toute attaque dont les effets contiennent aussi `armor`.
  void _seedPlayCardHand() {
    final attacks = <CardInstance>[];
    final armorSkills = <CardInstance>[];
    for (final instance in mockState.masterDeck) {
      if (_isEnemyTargetingAttack(instance.data)) attacks.add(instance);
      if (_isArmorGivingSkill(instance.data)) armorSkills.add(instance);
    }

    // Les deux cartes doivent tenir dans le Mana du héros : la leçon dit que
    // la main est défaussée en fin de tour, elle ne doit pas obliger à finir
    // le tour avant d'avoir joué les deux gestes. Le premier couple du deck
    // qui tient l'emporte, donc le choix d'avant quand il tenait déjà ; si
    // aucun ne tient, on garde ce choix d'avant.
    if (attacks.isEmpty || armorSkills.isEmpty) {
      _seedHand([TutorialFixtureIds.strike, TutorialFixtureIds.defend]);
      return;
    }

    final maxMana = mockState.heroStats.maxMana;
    var chosen = (attacks.first, armorSkills.first);
    search:
    for (final attack in attacks) {
      for (final armorSkill in armorSkills) {
        if (attack.currentCost + armorSkill.currentCost <= maxMana) {
          chosen = (attack, armorSkill);
          break search;
        }
      }
    }

    mockState.hand = [
      CardInstance(data: chosen.$1.data),
      CardInstance(data: chosen.$2.data),
    ];
  }

  /// Une carte « à mécanisme » : un coût en PV ou en Armure, des coups
  /// multiples ou une croissance. La leçon n'enseigne que le geste simple, et
  /// `playCard` ne paie que le Mana.
  bool _hasMechanism(CardData data) =>
      data.hpCost > 0 ||
      data.armorCost > 0 ||
      data.effects.any((e) => e.hits >= 2 || e.scaleWith != null);

  bool _isEnemyTargetingAttack(CardData data) =>
      data.type == CardType.attack &&
      data.target == CardTarget.singleEnemy &&
      !data.effects.any((e) => e.type == 'armor') &&
      !_hasMechanism(data);

  bool _isArmorGivingSkill(CardData data) =>
      data.type == CardType.skill &&
      data.target == CardTarget.self &&
      data.effects.any((e) => e.type == 'armor') &&
      !_hasMechanism(data);

  /// Place l'ennemi d'entraînement, intention comprise.
  void seedEnemy() {
    _seedEnemy();
    notifyListeners();
  }

  void _seedEnemy() {
    final data = fixtures.trainingEnemy;
    mockState.enemy = EnemyInstance(
      data: data,
      stats: EntityStats(
        maxPv: data.maxHp,
        currentPv: data.maxHp,
        armure: 0,
        might: data.baseDamage,
      ),
      currentIntent: data.intents.firstOrNull,
    );
  }

  void setMana(int value) {
    mockState.heroStats = mockState.heroStats.copyWith(currentMana: value);
    notifyListeners();
  }

  /// Accorde [amount] points d'Armure de démonstration, **sous les règles de
  /// la classe choisie** — le même appel que `playCard` (ADR-081, spec P-41
  /// §9.1). Une classe qui convertit son Armure la convertit donc aussi dans
  /// une démonstration.
  ///
  /// Il n'existe volontairement **aucun** point d'entrée qui écrive `armure:`
  /// sans passer par ici : c'est par là que l'étape « Armure » en était venue
  /// à montrer 4 Armure à un Berserker qui n'en garde jamais.
  void gainArmorForDemo(int amount) {
    mockState.heroStats = StatGains.apply(
      mockState.heroStats,
      StatGain(GainResource.armor, amount, GainSource.card),
      mockState.chosenHero?.statRules ?? const [],
    );
    // Sur le gain **annoncé**, et non sur l'armure conservée : même règle
    // qu'à `playCard`, faute de quoi une classe qui convertit resterait
    // bloquée à l'étape « Jouer des cartes ».
    if (amount > 0) _armorGainedThisStep = true;
    notifyListeners();
  }

  bool _armorGainedThisStep = false;

  /// Vrai dès qu'un gain d'armure a eu lieu pendant l'étape courante.
  ///
  /// La complétion de l'étape « Jouer des cartes & finir le tour » ne peut
  /// pas lire `heroStats.armure` : finir le tour remet l'armure à 0, ce qui
  /// re-verrouillerait l'étape et bloquerait le joueur. Le drapeau se
  /// verrouille jusqu'au prochain `prepareStep`.
  bool get armorGainedThisStep => _armorGainedThisStep;

  /// Applique des dégâts au héros via la vraie formule d'absorption.
  void applyDamageToHero(int amount) {
    mockState.heroStats = mockState.heroStats.takeDamage(amount);
    notifyListeners();
  }

  /// Remet `heroStats` à un socle neutre pour une démonstration de dégâts :
  /// Armure à 0, statuts vidés, PV courants au plus petit de [desiredPv] et
  /// du `maxPv` réel du héros choisi.
  ///
  /// Contrairement à `gainArmorForDemo`/`applyDamageToHero`, qui ne peuvent
  /// qu'appauvrir l'état ou lui ajouter un gain, ce point d'entrée peut
  /// remonter les PV courants : nécessaire aux démonstrations qui rejouent un
  /// même scénario plusieurs fois sur le `heroStats` partagé du moteur. Le
  /// plafond réel du héros est toujours respecté — jamais de PV courants
  /// supérieurs au maximum, même si [desiredPv] le dépasse (ex. le Mage,
  /// `maxPv: 60`).
  ///
  /// Les **statuts** sont vidés pour la même raison : la conversion d'armure
  /// d'une classe en pose un (`might`), et `addStatus` empile
  /// (`entity_stats.dart:134`). Sans ce nettoyage, rejouer la démonstration
  /// afficherait +2 puis +4 Puissance au Berserker.
  void resetHeroStatsForDemo(int desiredPv) {
    final stats = mockState.heroStats;
    mockState.heroStats = stats.copyWith(
      currentPv: desiredPv < stats.maxPv ? desiredPv : stats.maxPv,
      armure: 0,
      statuses: [],
    );
    notifyListeners();
  }

  /// Joue une carte de la main. Les dégâts passent par le pipeline réel :
  /// avec `critChance: 0`, il est déterministe.
  bool playCard(CardInstance card) {
    if (!mockState.heroStats.canPay(mana: card.currentCost)) return false;

    _manaWarningPending = false;

    mockState.heroStats = mockState.heroStats.copyWith(
      currentMana: mockState.heroStats.currentMana - card.currentCost,
    );
    mockState.hand.remove(card);

    for (final effect in card.effective.effects) {
      final scaled = effect.value;

      if (effect.type == 'damage') {
        final enemy = mockState.enemy;
        if (enemy == null) continue;
        final (dealt, isCrit) = DamagePipeline.calculate(
          initialDamage: scaled +
              effect.mightShare(
                  mockState.heroStats.damageBonusFor(card.data.type)),
          attackerStats: mockState.heroStats,
          defenderStats: enemy.stats,
          charges: data.charges,
        );
        mockState.enemy = enemy.copyWith(
          stats: enemy.stats.takeDamage(
            dealt,
            isCrit: isCrit,
            sheltered: enemy.isSheltered,
          ),
        );
      } else if (effect.type == 'armor') {
        mockState.heroStats = StatGains.apply(
          mockState.heroStats,
          StatGain(GainResource.armor, scaled, GainSource.card),
          // Les règles viennent de la classe choisie, jamais d'une recopie
          // (ADR-081, spec P-41, §9.1). Une classe qui convertit son armure
          // la convertit donc aussi au tutoriel.
          mockState.chosenHero?.statRules ?? const [],
        );
        if (scaled > 0) _armorGainedThisStep = true;
      }
    }

    notifyListeners();
    return true;
  }

  /// Sème la main de l'étape Fusion : trois copies d'une carte du deck du
  /// joueur — la première dont la fusion offre au moins une rune, puisque
  /// l'étape enseigne à en choisir une (spec P-43 E2, A18) ; à défaut, la
  /// première qui fusionne. Repli sur les fixtures si le deck n'en contient
  /// aucune qui fusionne (étape 03 sautée, deck vide).
  void _seedMergeHand() {
    CardData? fusible;
    CardData? offering;
    for (final instance in mockState.masterDeck) {
      final merged = instance.data.rarity.next;
      if (merged == null) continue;
      fusible ??= instance.data;
      final card = CardInstance(data: instance.data, rarity: merged);
      if (data.forgeUpgrades.any(
          (rune) => ForgeRuneRules.isEligible(rune, card, data.forgeUpgrades))) {
        offering = instance.data;
        break;
      }
    }

    final candidate = offering ?? fusible;
    if (candidate == null) {
      _seedHand([
        TutorialFixtureIds.strike,
        TutorialFixtureIds.strike,
        TutorialFixtureIds.strike,
      ]);
      return;
    }
    mockState.hand = List.generate(3, (_) => CardInstance(data: candidate));
  }

  /// Fusionne les 3 exemplaires de la main en une carte de rareté
  /// supérieure, comme `DeckNotifier.mergeCards`, puis tire l'offre de runes
  /// par la fonction du jeu, sur le registre du tutoriel (spec P-43 E2, A18 ;
  /// ADR-081) : trois au plus, aucune si aucune ne s'offre.
  void mergeCards() {
    if (mockState.hand.length != 3) return;
    final base = mockState.hand.first;
    final merged =
        CardInstance(data: base.data, rarity: base.rarity.next ?? base.rarity);
    mockState.hand = [merged];
    mockState.mergeOffer = ForgeRuneRules.drawRunes(
      merged,
      data.forgeUpgrades,
      _rng,
      count: 3,
    );
    notifyListeners();
  }

  /// Pose la rune [runeId], choisie dans l'offre, sur la carte fusionnée, au
  /// niveau 1 — comme le dialogue de fusion du jeu —, et vide l'offre.
  void chooseMergeRune(String runeId) {
    if (mockState.hand.length != 1 ||
        !mockState.mergeOffer.contains(runeId)) {
      return;
    }
    final merged = mockState.hand.single;
    mockState.hand = [
      merged.copyWith(forgeUpgrades: [...merged.forgeUpgrades, '$runeId:1']),
    ];
    mockState.mergeOffer = [];
    notifyListeners();
  }

  /// La rune [id] du registre du tutoriel, jamais de celui du jeu (ADR-081).
  ForgeUpgradeData? runeById(String id) =>
      data.forgeUpgrades.where((rune) => rune.id == id).firstOrNull;

  void draftReward() {
    mockState.hasDrafted = true;
    notifyListeners();
  }

  /// Vit sur `mockState` (tranche scratch) plutôt que sur `TutorialEngine` :
  /// `resetScratch()` le réarme ainsi automatiquement à chaque `prepareStep`,
  /// comme `playerLevel`. Régression (ronde de correction 1/5) : porté par
  /// l'engine, il survivait à un aller-retour Suivant/Précédent et
  /// s'empilait indéfiniment à chaque nouveau passage de niveau.
  int get pendingDrafts => mockState.pendingDrafts;

  /// Le palier d'XP du tutoriel : celui de l'acte 1 — le tutoriel s'y joue —,
  /// lu sur la courbe de son registre (spec P-43 E3, §4.4 ; ADR-081). Le
  /// registre du tutoriel passe toujours par `loadGameDataRegistry`, qui
  /// porte la courbe (A27).
  int get xpThreshold => data.xpCurve!.thresholdFor(1);

  /// Même règle que `PlayerStatsManager.gainXp` : report de l'excédent, et
  /// le palier de l'acte, le même à chaque niveau.
  void gainXp(int amount) {
    if (amount <= 0) return;

    var xp = mockState.playerXp + amount;
    var level = mockState.playerLevel;
    var drafts = mockState.pendingDrafts;

    while (xp >= xpThreshold) {
      xp -= xpThreshold;
      level++;
      drafts++;
    }

    mockState.playerXp = xp;
    mockState.playerLevel = level;
    mockState.pendingDrafts = drafts;
    notifyListeners();
  }

  bool _manaWarningPending = false;

  bool get manaWarningPending => _manaWarningPending;

  /// Reproduit la double confirmation du jeu : terminer le tour avec du mana
  /// restant demande deux clics. Le second tour ouvre avec l'armure remise à
  /// zéro et le mana au maximum, comme `RunController.startTurn()`.
  bool endTurn() {
    if (mockState.heroStats.currentMana > 0 && !_manaWarningPending) {
      _manaWarningPending = true;
      notifyListeners();
      return false;
    }

    _manaWarningPending = false;
    mockState.heroStats = mockState.heroStats.copyWith(
      armure: 0,
      currentMana: mockState.heroStats.maxMana,
    );
    notifyListeners();
    return true;
  }
}
