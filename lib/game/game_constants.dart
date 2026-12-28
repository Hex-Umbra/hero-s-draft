import 'package:flame/components.dart';
import 'package:roguelike_card_game/game/systems/hand_geometry.dart';
import 'package:roguelike_card_game/models/map_node.dart';

/// Une règle de trouvaille : [guaranteed] cartes garanties, puis des jets
/// successifs, en pourcentage — le premier raté arrête.
typedef CardDropRule = ({int guaranteed, List<int> extraChances});

class GameConstants {
  // --- Z-INDEX PRIORITIES ---
  static const int priorityBackground = -100;
  /// Le voile sombre d'une scène en images (biomes, vague 6, W32) : sur le décor
  /// seul.
  static const int prioritySceneDim = -99;
  /// Le givre aux coins de l'ecran : au-dessus du fond, sous les cartes.
  static const int priorityFrostVignette = -50;
  /// Les ennemis, par profondeur (A6) : `priorityEnemyDepthBase + rang`, le
  /// rang 0 au plus loin ; sous le héros, à 0.
  static const int priorityEnemyDepthBase = -40;

  /// La balance des fautes (biomes, vague 4, F26) : devant les ennemis, derrière
  /// le héros et ses ornements.
  static const int priorityFaultScale = -2;

  /// Le sac crevé : au sol devant les ennemis, derrière le héros.
  static const int priorityBurstSack = -1;
  /// Ce qu'une scène en images fait passer devant le héros, à 0.
  static const int prioritySceneFront = 1;
  /// Ce qui efface le lieu autour d'un boss qui parle, héros compris.
  static const int prioritySpeech = 2;
  /// La fosse (biomes, vague 2, C30) : au-dessus des entités, sous la barre du
  /// boss.
  static const int priorityGravePit = 3;
  /// Les Contrats signés (vague 4, F29), de même.
  static const int priorityContracts = 3;
  /// Le compte d'une cloche, de même : sous les cartes et les fiches.
  static const int priorityTollCounter = 3;
  /// Ce qu'un mécanisme montre à côté de son porteur (vague 5), de même.
  static const int priorityMechanismBoard = 3;
  /// Les statuts cachés d'un ennemi survolé (A20) : au-dessus des entités, sous la main.
  static const int priorityStatusDrawer = 5;
  /// Les médaillons des signatures (§5.4) : sous la main ; au-dessus du voile
  /// pendant une fiche ([priorityMedallionUnveiled]).
  static const int priorityMedallion = 9;
  static const int priorityMedallionUnveiled = 185;
  static const int priorityCardBase = 10;
  static const int priorityCardHovered = 100;
  static const int priorityCardFocused = 150;
  static const int priorityCardTrail = 200;
  static const int priorityTargetingLine = 300;
  /// Les textes flottants, les icônes d'effet et les particules d'un coup.
  static const int priorityFloatingText = 200;
  static const int priorityCardDraggingMax = 500;
  /// Le voile qui estompe le plateau pendant une fiche : au-dessus
  /// de la carte focalisée de la main, sous l'entité ouverte.
  static const int priorityInspectionVeil = 180;
  /// L'entité dont la fiche est ouverte, au-dessus du voile.
  static const int priorityInspectedEntity = 190;

  // --- FICHE D'UNE ENTITÉ ---
  /// Agrandissement et fondu du voile, à l'aller comme au retour.
  static const double inspectionSeconds = 0.15;

  // --- PLATEAU D'UN COMBAT DE BOSS ---
  /// La barre du boss, au-dessus du plateau, sous le tiroir des statuts.
  static const int priorityBossBar = 4;
  /// Le glissement d'un ennemi vers sa place neuve sur l'arc.
  static const double arcGlideSeconds = 0.3;

  // --- CARD DIMENSIONS ---
  static const double cardWidth = handCardWidth;
  static const double cardHeight = handCardHeight;
  static final Vector2 cardSize = Vector2(cardWidth, cardHeight);

  // --- MAIN EN ÉVENTAIL ---
  /// L'agrandissement d'une carte survolée, relatif à sa taille en main.
  static const double cardHoverScale = 1.2;
  /// De combien une carte survolée monte, en px réf du HUD (× `u`).
  static const double cardHoverLift = 60.0;
  /// De combien une carte focalisée monte, en px logiques (sans `u`, à la
  /// différence de [cardHoverLift]), et son agrandissement relatif à sa taille
  /// en main.
  static const double cardFocusLift = 60.0;
  static const double cardFocusScale = 1.25;

  // --- BARRE DE PV D'UN ENNEMI (unités de la carte) ---
  static const double enemyHealthBarHeight = 13.0;
  static const double enemyHealthBarRadius = 4.0;
  static const double enemyHealthBarFontSize = 9.0;
  static const double enemyHealthBarShieldSize = 8.0;
  static const double enemyHealthBarShieldGap = 3.0;
  static const double enemyHealthBarArmorGap = 2.0;

  // --- MAP GENERATION QUOTAS ---
  static const Map<MapNodeType, ({int min, int max})> nodeQuotas = {
    MapNodeType.combat: (min: 12, max: 22),
    MapNodeType.elite: (min: 3, max: 6),
    MapNodeType.rest: (min: 3, max: 6),
    MapNodeType.shop: (min: 2, max: 5),
    MapNodeType.event: (min: 4, max: 9),
  };

  // --- TROUVAILLE (D1, D31, D57) ---
  /// Les cartes trouvées après un combat, par type de nœud. Un type absent
  /// n'en donne aucune : le boss garde sa récompense (D1).
  static const Map<MapNodeType, CardDropRule> cardDrops = {
    MapNodeType.combat: (guaranteed: 1, extraChances: []),
    MapNodeType.elite: (guaranteed: 1, extraChances: [25]),
  };

  // --- BOSS « XP » (D42) ---
  /// Les runes que la récompense du boss « XP » monte d'un niveau (D42(a)),
  /// tirées parmi les paires (carte, rune) du deck dont la rune peut encore
  /// monter ; la *Meule* en ajoute une par exemplaire
  /// (`RunState.extraBossRuneSharpens`).
  static const int bossXpRuneSharpens = 1;

  // --- DECK RULES ---
  /// La main maximale au début d'une run (D25) : la stat vit sur
  /// `RunState.maxHandSize`, que lisent les six chemins de pioche — au-delà,
  /// la pioche s'interrompt sans consommer de carte ni déclencher de
  /// remélange (règle « arrêt net »). Aucun chemin de pioche ne lit cette
  /// valeur-ci.
  static const int startingMaxHandSize = 10;

  // --- COMBAT TIMINGS (ms) ---
  /// Délai du dash du héros avant d'appliquer les dégâts d'une compétence.
  static const int combatDelayHeroDashMs = 200;
  /// Délai après l'exécution d'une compétence avant de continuer ou de riposter.
  static const int combatDelayAfterSkillMs = 400;
  /// Délai avant le début du tour des ennemis.
  static const int combatDelayEnemyTurnStartMs = 600;
  /// Délai après la résolution des ticks (poison, buffs, etc.) au début du tour ennemi,
  /// et après le Feu et le Poison du héros, à sa fin.
  static const int combatDelayAfterTicksMs = 400;
  /// Délai entre deux vagues de la chaîne du Feu (spec P-53, §4.10) : 0,6 s
  /// d'animation — l'éclair puis la boule de feu — et 0,2 s de pause (§5.2).
  static const int combatDelayFireWaveMs = 800;
  /// Délai du dash d'un ennemi lors de son attaque.
  static const int combatDelayEnemyDashMs = 200;
  /// Durée du vol d'un sac lancé, à la place de ce dash (biomes, vague 3, M72).
  static const int combatDelaySackFlightMs = 450;
  /// Durée des trois secousses d'un ennemi gelé, qui perd son action.
  static const int combatDelayFrozenShakeMs = 300;
  /// Délai après la résolution d'une intention d'ennemi.
  static const int combatDelayAfterIntentResolveMs = 400;
  /// Délai avant de finaliser le tour des ennemis.
  static const int combatDelayEnemyTurnEndMs = 300;

  // --- FLOATING TEXT CONFIGURATIONS ---
  /// Taille de police pour les textes flottants de type coup critique.
  static const double floatingTextFontSizeCritical = 36.0;
  /// Taille de police pour les textes flottants de type poison.
  static const double floatingTextFontSizePoison = 22.0;
  /// Taille de police pour les textes flottants standards.
  static const double floatingTextFontSizeStandard = 26.0;

  /// Durée de l'effet de rotation initiale à l'apparition.
  static const double floatingTextDurationBirthRotation = 0.15;
  /// Durée de la phase initiale d'agrandissement (pop) pour un coup critique.
  static const double floatingTextDurationCritInitialPop = 0.35;
  /// Durée du retour à l'échelle intermédiaire pour un coup critique.
  static const double floatingTextDurationCritInitialReturn = 0.15;
  /// Durée d'un cycle de pulsation de l'échelle d'un coup critique.
  static const double floatingTextDurationCritPulse = 0.3;
  /// Durée de l'effet de rebond (bounce) initial standard.
  static const double floatingTextDurationStandardBounce = 0.15;
  /// Durée du mouvement de dérive (drift) pour le poison.
  static const double floatingTextDurationDriftPoison = 1.2;
  /// Durée du mouvement de dérive (drift) pour le bouclier.
  static const double floatingTextDurationDriftShield = 1.0;
  /// Durée du mouvement de dérive (drift) standard.
  static const double floatingTextDurationDriftStandard = 1.0;
  /// Durée de l'effet de fondu de sortie (fade out).
  static const double floatingTextDurationFadeOut = 1.2;
  /// Délai avant suppression complète du composant.
  static const double floatingTextDurationRemoveDelay = 1.2;

  /// Facteur multiplicateur pour la rotation initiale aléatoire.
  static const double floatingTextRotationFactor = 0.3;
  /// Dérive horizontale maximale.
  static const double floatingTextDriftXMax = 80.0;
  /// Multiplicateur de dérive horizontale pour le bouclier.
  static const double floatingTextDriftXShieldMultiplier = 0.5;
  /// Dérive verticale de base pour le poison.
  static const double floatingTextDriftYPoisonBase = -90.0;
  /// Plage de dérive verticale aléatoire pour le poison.
  static const double floatingTextDriftYPoisonRandomRange = 30.0;
  /// Dérive verticale de base pour le bouclier.
  static const double floatingTextDriftYShieldBase = -40.0;
  /// Plage de dérive verticale aléatoire pour le bouclier.
  static const double floatingTextDriftYShieldRandomRange = 20.0;
  /// Dérive verticale de base standard.
  static const double floatingTextDriftYStandardBase = 60.0;
  /// Plage de dérive verticale aléatoire standard.
  static const double floatingTextDriftYStandardRandomRange = 40.0;
}

