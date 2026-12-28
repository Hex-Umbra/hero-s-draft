## 7. Flux Complet d'un Tour de Combat

```
0. OUVERTURE DU COMBAT (une seule fois, depuis initState de GameScreen)
   └→ CombatController.startPlayerCombat()   [TurnPhaseManager]
       ├→ RunController.startCombat()
       │   ├→ Purge des statuts du combat précédent, mana = maxMana, manaReserve = 0
       │   ├→ applyRelics(startOfCombat)
       │   └→ TraitSystem.onTurnStart(runController)   (ex: Berserker)
       └→ DeckNotifier.startCombat(handSize: cardsPerTurn, maxHandSize: RunState.maxHandSize)
   La marque d'un enterrement se pose sur cette main, à la fin d'initializeCombat (ADR-145).
   [ADR-149] Avant : un porteur de `parts` cède sa place à ses membres (opened). Après : offerContracts().

1. DÉBUT TOUR JOUEUR
   └→ CombatController.startPlayerTurn()   [TurnPhaseManager]
       ├→ RunController.startTurn()
       │   ├→ Armure remise à 0, mana = maxMana + manaReserve, puis manaReserve = 0
       │   ├→ applyRelics(startOfTurn)
       │   ├→ Process statuts: might_regen (→might), armor_regen (→armure), mana_regen (→mana) ; le Feu et
       │   │   le poison ont frappé à la fin de l'étape 4 (ADR-148)
       │   ├→ tickStatuses(charges.ids, family: periodic) (les régénérations ; le poison a déjà vieilli ;
       │   │   vague 5 : les durables vieillissent à la fin du tour, étape 4 ; charges exemptes)
       │   ├→ hp_regen (→PV, vague 8) : la Source de Vie, sommée avant le tic, rendue après lui,
       │   │   bornée aux PV max, rien sur un porteur à 0 PV
       │   ├→ ChargeRules.decay, puis startBearerTurn : un gel du héros « en attente » passe « actif »
       │   └→ TraitSystem.onTurnStart(runController)
       ├→ [ADR-149] le mana des Contrats signés (GainSource.contract)
       ├→ DeckNotifier.drawCards(cardsPerTurn, maxHandSize: RunState.maxHandSize)
       │   └→ remélange à sec si la pioche se vide en cours de route
       └→ [ADR-145] markCard() : la pioche finie, une carte au hasard si l'annonce enterre ; puis unearthCard() ;
           [ADR-149] enfin offerContracts(). Signer, signContract(), est un geste à part : aucun pas de l'étape 2

2. JOUEUR JOUE UNE CARTE
   └→ CombatController.applyPlayerCardPlay(card, runCtrl, deckNotif)
       ├→ [ADR-151] la Séduction se tire avant toute écriture, si la carte blesse. Refusée : discardRefused(), et
       │   l'étape s'arrête là ; retournée : le coût payé, un coup sur le héros à la place de resolveCard
       ├→ EffectResolver.resolveCard() → consomme mana, applique effets (dégâts par DamagePipeline : Foudre et
       │   vulnerable du défenseur, gel du héros, jet de coup critique) ; une charge posée passe par
       │   ChargeRules.pose — le Gel et la Foudre peuvent rompre aussitôt ; chaque coup note son bonus de Foudre
       │   [vague 4 du bestiaire — ADR-127] dans chaque coup (_strike), par résolution
       │   (StrikeLedger, l'écho en est une seconde) :
       │   ├→ esquive : DamagePipeline.dodges(chance du défenseur) → esquivé : traitLog += dodge, rien d'autre
       │   ├→ porté : DamagePipeline.calculate, écriture du coup
       │   └→ riposte : ≥ 1 dégât et porteur vivant → jet → traitLog += riposte,
       │       EnemyEffectResolver.resolve(porteur, son effet) — un statut ou une charge sur le héros,
       │       avant l'effet suivant de la carte ; un statut de la carte ne se pose pas sur un ennemi
       │       que le dernier effet de dégâts a entièrement manqué ; dodgedEnemyIds rempli
       ├→ DeckNotifier.playCard() → main → défausse (ou exhaust)
       └→ _afterCardPlayed(card, enemyId:, dodgedEnemyIds:, shownTolls:) — la suite commune :
           ├→ [ADR-145] releaseLostMark() : la marque d'une carte sortie de la main tombe
           ├→ [ADR-151] MirrorRules.watching : le Reflet retient la carte
           ├→ TraitSystem : onCardPlayed, puis l'événement du type, puis onDamagingCardPlayed si
           │   card.effective.dealsDamage (vague 8 — Marque du Mage, son seul lecteur, qui saute
           │   depuis la vague 4 un ennemi de dodgedEnemyIds)
           ├→ applyRelics(onCardPlayed), puis l'événement du type (jamais onDamagingCardPlayed)
           ├→ cleanDeadEnemies() → onEnemyKilled() → la réserve avance tant que sa tête tient sur le plateau
           │   (EncounterSystem.boardEntrants : cinq places, six ennemis ; l'empreinte d'un invocateur, un
           │   seul chef de meute, un invoqué ni vaincu ni onEnemyKilled), chaque entrant avec son
           │   intention, puis PackRules.refresh ; [ADR-145] une chute : l'ennemi part sans mourir, ses
           │   pièces à sa place ; [ADR-149] un membre perdu enrage les autres
           ├→ [ADR-149] la faute, si la loi lue avant la carte interdit son type (FaultRules.counted)
           ├→ [ADR-145] unearthCard() : le compte du tour au seuil, la dernière enterrée revient
           └→ [ADR-145] _ringBells(shownTolls) : chaque cloche compte la carte, et sonne au seuil affiché avant
               elle — castEffects, un coup d'ennemi, pendant le tour du joueur

2 bis. JOUEUR JOUE UNE SIGNATURE (vague 4 — ADR-109)
   └→ SignatureBar → GameScreen._playSignature(signature, enemyId:) — une signature à cible
      unique s'arme d'abord, et l'ennemi arrive par onSelectEnemy (_patterns/04-00) ;
      depuis la mise en scène (ADR-125) : SignatureMedallion → HerosDraftGame.tapSignature
      → onSignatureTap → GameScreen, la suite inchangée
       └→ CombatController.playSignature(signature, enemyId:)
           ├→ refus sans effet : tour ennemi, combat fini, pas prête, pas de cible, cible partie, mana
           ├→ [ADR-151] la Séduction, comme une carte ; refusée, elle part en recharge
           ├→ EffectResolver.resolveCard(signature.asCard) → consomme mana, applique effets
           ├→ signaturesReadyOn[id] = turnCount + cooldown — aucune pile touchée
           └→ _afterCardPlayed(card, enemyId:) — la même suite que la carte

3. FIN DE TOUR JOUEUR
   └→ Clic sur le bouton de fin de tour (GameScreen)
       ├→ Validation de confirmation (s'il reste du mana et que `_showRemainingManaWarning` est à false, l'avertissement de mana restant est affiché et le clic est intercepté)
       └→ Validation finale (si le mana est égal à 0 ou qu'il s'agit du second clic consécutif confirmant la fin de tour) :
           ├→ CombatController.endPlayerTurn()   [TurnPhaseManager, ADR-151 : l'écran n'enchaîne plus rien]
           │   ├→ l'obole : CrossingRules.fareDue, prise au mana, la barque retenue
           │   ├→ RunController.endTurn() : TraitSystem.onTurnEnd — sous Canalisation, setManaReserve(banked) —,
           │   │   puis applyRelics(endOfTurn)
           │   └→ DeckNotifier.discardHand()
           └→ HerosDraftGame.executeTurn()
               └→ _playEnemyPhase()   (_enemyRipostePhase avant la vague 3 du bestiaire)

4. PHASE ENNEMIE   [vague 9 — ADR-139 : chaque pas ci-dessous ne fait rien sur un combat fini (isCombatOver)]
   ├→ CombatController.startEnemyTurn() → bool   [vague 7 : la phase ennemie s'ouvre en trois temps]
   │   ├→ l'ouverture de la phase ; [vague 9] le décompte des marques du héros
   │   ├→ [vague 5 — ADR-129] l'armure des ennemis à 0, dans l'écriture qui ouvre la phase (B168) ;
   │   │   muette : _playEnemyPhase arme suppressArmorChangeAnimation sur chaque EnemyCard qui en a,
   │   │   avant la première écriture de la phase (B183)
   │   ├→ fermeture du tour du joueur : toute Foudre chargée à 0, le gel actif du héros prend fin ;
   │   │   [vague 5] les statuts durables du héros vieillissent (B167 — tickStatuses, family: lasting)
   │   └→ vague 1 de la chaîne du Feu : tous les porteurs vivants se résolvent ensemble,
   │       compte rendu dans CombatState.fireWaveReport ; vrai si une vague s'est jouée
   ├→ tant que vrai : délai combatDelayFireWaveMs (800 ms), l'onde animée par StateSyncSystem →
   │   CombatVisualSystem.playFireWave, puis CombatController.resolveNextFireWave() — la vague
   │   suivante, formée du seul Feu que la précédente a posé ; faux et compte rendu effacé à la fin
   ├→ CombatController.resolveEnemyStatuses()
   │   ├→ Pour chaque ennemi : poison/regen, tick des périodiques (charges exemptes), Source de Vie
   │   │   (symétrique, vague 8 — aucun ennemi n'en pose), déclins des charges
   │   └→ _cleanDeadEnemies() — une seule fois, les morts de la chaîne compris
   ├→ tant que CombatController.strikeNextMark() est vrai : délai combatDelayAfterTicksMs   [vague 9 : les
   │   marques dues du héros, une à une, l'Armure puis les PV ; après le Feu et le Poison (M51) ;
   │   enemyActions() frappe au premier pas celles qu'aucun pas n'a jouées]
   ├→ Pour chaque action de CombatController.enemyActions()   [vague 3 du bestiaire : la séquence au contrôleur]
   │   │   (ordre du plateau au premier pas, écrit dans CombatState.phaseActorIds [vague 5] ; arrêt sur
   │   │   combat fini ou héros mort ; rien pour un ennemi parti, entré après le premier pas — un invoqué —,
   │   │   ou sans intention ni gel)
   │   ├→ indice frozen (EnemyInstance.skipsAction) → frozenTurnAnimation, puis resolveEnemyIntent()
   │   │   consomme le gel sans rien résoudre
   │   ├→ sinon l'animation de l'indice : strike (dash + enemyAttack ; break_armor compris), guard /
   │   │   empower (buffAnimation ; summon compris)
   │   └→ resolveEnemyIntent() → EnemyEffectResolver, effet par effet : damage → héros (DamagePipeline :
   │       Foudre du héros, vulnerable, jet de coup critique) / armor → soi / apply_status might → soi ;
   │       vague 4 : puis le complément du coup — statut ou charge → héros,
   │       lifesteal → soi (sur les PV perdus, EnemyStrike), steal_gold → héros (InventoryController.loseGold) ;
   │       vague 5 — ADR-129 : damage à hits N, N coups un à un tant que le héros vit
   │       (pipeline, noteHit, takeDamage par coup) ; break_armor → l'armure du héros, rien d'autre ;
   │       summon → CombatController.summon(lanceur), l'invoqué contre son invocateur, PackRules.refresh ;
   │       Faiblesse et Vulnérable → héros comme le Poison ;
   │       vague 9 — ADR-139 : heal → soi ; apply_status mark → héros, montant figé ; wind_up → soi, rien ;
   │       vague 10 — ADR-140 : devour → la proie rend ses PV et part ; countdown → soi, rien ;
   │       un coup annulé (isCancelled, figé à l'ouverture de la phase) ne résout rien, l'indice cancelled ;
   │       un ennemi qui éclôt compte le tour joué (turnsPlayed), pas un tour gelé ;
   │       ADR-151 : steal_card → la carte visée passe sur le voleur ; betray → son geste, puis la carte rendue,
   │       même gelé ou annulé ; la barque avance d'un cran, sauf gelée ou retenue
   ├→ CombatController.closeEnemyPhase() → bool   [ADR-148 : une fois par phase, CombatState.phaseClosing]
   │   ├→ [vague 9] les marques des ennemis (MarkRules.endTurn), puis leurs morts — aucun contenu n'en pose encore
   │   ├→ fermeture de la phase ennemie : toute Foudre chargée à 0 (un gel du héros « en attente » reste) ;
   │   │   [vague 5] les statuts durables des ennemis vieillissent (B167)
   │   └→ RunController.strikeOwnStatuses() : le Feu du héros (ChargeRules.resolveOwnFire — sa part seule,
   │       sans explosion), puis son poison, sur l'Armure puis les PV, hors de takeDamage ; puis
   │       [ADR-149] strikeDebt(owedDebt) : la dette des Contrats, sur les PV seuls ; vrai si l'un a
   │       frappé : délai combatDelayAfterTicksMs
   └→ CombatController.endEnemyTurn()   (joue closeEnemyPhase si la scène ne l'a pas fait)
       ├→ [ADR-145] le relèvement des ennemis tombés dont c'est le tour (CollapseRules.withRisen)
       ├→ [vague 10, ADR-140] l'éclosion (CombatController.hatched), après toutes les actions ;
       │   [ADR-145] l'Armure des côtes (CollapseRules.covered), les cloches reprennent (TollBell.resumed)
       ├→ Re-roll des intentions (l'intention perdue d'un gelé est consommée) — [vague 5, ADR-130] des seuls
       │   acteurs de phaseActorIds, puis effacé (nul : tous) ; rollIntent selon le mode : cycle, poids, condition
       │   — [vague 6, ADR-131] dans la liste de la phase courante ; le passage de phase, lui, se règle à
       │   chaque écriture de l'état (setter de CombatController, PhaseRules.settle), l'intention annoncée gardée ;
       │   [vague 10, ADR-140] un ennemi entré par une phase pendant la phase ennemie ne tire ni n'agit ;
       │   [biomes, vague 6, ADR-155] un étourdi passe son tour (`TurnPhaseManager`) et garde son attaque pour le
       │   réveil ; Encore rejoue l'attaque aussitôt ; Déjà-vu remplace la pioche du tour suivant par la main notée
       ├→ Phase → player
       └→ turnCount++

5. FIN DE COMBAT & TRANSITION DE VICTOIRE
   └→ cleanDeadEnemies() ne trouve plus ni ennemi, ni réserve, ni ennemi tombé
       ├→ [biomes, vague 6, ADR-154] rien ne se juge pendant une carte, une signature ou une action : à la fin de la
       │   résolution, `winCombat` → `RunController.combatWon` ; héros mort avec le dernier ennemi = mort, sauf
       │   contre le boss final, où la run est gagnée (`RunState.score`) et la suite est la scène de fin, puis
       │   ScoresScreen, sans récompense
       ├→ isCombatEnded = true, isVictory = true ; si un vaincu porte `collapse` ou `parts`, VictoryHold retient
       │   la récompense : l'impact, puis 1,2 s (_patterns/05-14)
       └→ onEnemiesDead callback → UI (GameScreen) délègue la gestion des récompenses à RewardController :
           ├→ RewardController.handleVictory() : calcule l'XP et l'or de façon unifiée (scaling par niveau de monstre de +10% par niveau), et résout les tirages de reliques ou de cartes selon bossRewardType — et, vague 3, la trouvaille (foundCards) d'un combat normal ou d'une élite.
           ├→ Le joueur clique pour récupérer l'XP et l'or : RewardController.collectGoldAndXp()
           │   └→ vague 3 : cartes trouvées ajoutées au deck ; boss « XP » : runes montées (sharpenedRunes) ;
           │      une notification par carte et par rune, NotificationNotifier.maxVisible = 5 (4 avant)
           ├→ SI LEVEL UP : Déclenche l'affichage en plein écran de la bannière festive « LEVEL UP ! »
           │   └→ Redirection du joueur vers l'écran DraftScreen amélioré (sélection de récompense de niveau)
           ├→ SI BOSS/ELITE : Affichage séquentiel du carrousel de relique (collecte/skip gérés par RewardController)
           ├→ SI BOSS (type cards) : Affichage séquentiel du dialogue de draft de cartes (choix/skip gérés par RewardController)
           └→ Une fois isResolved = true : Déblocage du voyage et retour sur la carte du monde
```

> [!NOTE]
> **La réserve de mana traverse la phase ennemie sans bouger** (vague 6, fusionnée
> dans `main` le 2026-11-15 — [ADR-116](../_adr/ADR-116-canalisation-une-banque-de-mana.md)).
> Écrite à l'étape 3 par la seule stratégie de *Canalisation*, l'obole déjà prise, elle est lue une fois à l'étape 1
> suivante, avant les reliques et les statuts, sans passer par `StatGains`. Un mana gagné pendant la
> phase 4 (*Essence spirituelle* sur un ennemi tué par le poison) n'y entre pas ; l'écran, dès la
> bannière « Tour ennemi », lit la réserve écrite (`ManaReserve.shown`). Un combat qui finit en
> phase 4 la laisse à `startCombat`, qui la vide.

> [!NOTE]
> **La phase ennemie lit l'état avant d'animer** (vague 7, fusionnée dans `main` le 2026-11-18 par la PR #55 —
> [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)). Le contrôleur joue la chaîne du Feu
> une vague à la fois et Flame l'appelle (`HerosDraftGame._playEnemyPhase` : `onStartEnemyTurn`,
> `onResolveFireWave`, `onResolveEnemyStatuses`) ; l'ennemi gelé se lit sur `skipsAction` **avant**
> que Flame lance son action, si bien qu'il ne fonce jamais. Aucune règle ne se calcule dans Flame.
> **Un combat fini ne rouvre aucun tour** (S9, vague 1 du bestiaire —
> [ADR-122](../_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md)) : `endEnemyTurn` (étape 4) et
> `startPlayerTurn` (étape 1) ne font rien dès qu'un camp a perdu — `isCombatEnded`, ou le héros mort
> (`RunState.isDead`) : ni intentions, ni statuts, ni pioche, ni `turnCount`. **Depuis la vague 3 du
> bestiaire** (fusionnée dans `main` le 2026-11-30 par la PR #64 —
> [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)),
> l'ordre et l'arrêt des actions ennemies sont aussi au contrôleur : `enemyActions()` relit l'état à
> chaque pas et ne rend plus rien sur un combat fini, et Flame ne fait qu'animer puis résoudre ce
> qu'il rend.

> [!IMPORTANT]
> **Les étapes 0 et 1 appartiennent à `TurnPhaseManager`, pas à `GameScreen`.** Le widget
> ne fait qu'appeler les deux façades et animer le résultat. À l'intérieur de chacune,
> l'ordre `RunController` **puis** `DeckNotifier` est un invariant : l'inverser décalerait
> toute relique `startOfTurn` d'un tour entier. Voir
> [ADR-078](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md). La borne de
> main passée aux deux pioches est `RunState.maxHandSize` depuis la vague 3, et non
> plus la constante 10 ([ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)).
