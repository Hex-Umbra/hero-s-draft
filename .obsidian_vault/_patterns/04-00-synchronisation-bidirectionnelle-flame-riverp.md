## 4. Synchronisation Bidirectionnelle Flame ⇄ Riverpod

Le mécanisme de synchronisation repose sur un **pattern de double-buffering** :

### 4.1. Descente d'État (Riverpod → Flame)

Les widgets Flutter (via `WidgetRef`) appellent trois setters :
- `game.syncState(RunState)` → écrit dans `_nextState`
- `game.syncDeck(DeckState)` → écrit dans `_nextDeckState`
- `game.syncCombat(CombatState)` → écrit dans `_nextCombatState`

Dans `HerosDraftGame.update(dt)`, si `hasLayout == true` et qu'un buffer est non-null (depuis la vague 3 bis, les buffers vivent dans `StateSyncSystem`, ajouté après le chargement des images et des métriques des sprites ; un état poussé avant est gardé par le jeu et remis au système à sa création, S10 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) :
1. `_applyState(_nextState!)` → crée/met à jour `HeroCard`, rafraîchit les visuels de cartes en main.
2. `_applyDeckState(_nextDeckState!)` → diff les cartes en main (ajout/suppression), recalcule le layout en arc.
3. `_applyCombatState(_nextCombatState!)` → diff les ennemis (ajout avec fade/scale, suppression), repositionne, synchronise la sélection visuelle, met à jour la phase.

### 4.2. Remontée d'Événements (Flame → Riverpod)

**22 callbacks fortement typés** injectés via le constructeur de `HerosDraftGame` — re-compté le 2026-12-20 : `grep -cE "^\s+final (void Function|bool Function|Iterable<EnemyAction> Function|VoidCallback)" lib/game/heros_draft_game.dart` rend 23, dont `isCombatEnded`, une **lecture** et non un événement : la fin du combat, demandée à l'état ([`_patterns/05-14`](05-14-la-fosse-la-cloche-et-la-chute.md)). Le constructeur reçoit aussi `effectVisuals` (voir la note en fin de fiche) :

| Callback | Déclencheur |
|:---|:---|
| `onPlayCard` | Carte jouée (drop sur ennemi valide) |
| `onSelectEnemy` / `onUpdateEnemyStats` | Clic/tap sur ennemi — `onSelectEnemy` n'était appelé par aucun code Flame avant le lot E4 de P-43 ; il rapporte désormais l'ennemi vivant touché pendant qu'une signature attend sa cible (ci-dessous) |
| `onEnemyTargetCancelled` | *Branche de la vague 4.* Le jeu abandonne l'attente d'une cible — carte focalisée ou saisie, toucher du décor —, jamais quand l'écran la lève |
| `onPhaseChanged` | Changement de phase |
| `onStartEnemyTurn` / `onEndEnemyTurn` | Début/fin de phase ennemie |
| `onStrikeNextMark` | *Vague 9 du bestiaire.* La prochaine marque due du héros, après `onResolveEnemyStatuses` (M51) ; rend vrai s'il y en avait une — `bool Function()` (§4.3) |
| `onResolveFireWave` / `onResolveEnemyStatuses` | Vague 7 : la vague suivante de la chaîne du Feu, puis les autres statuts des ennemis |
| `onEnemyActions` | *Vague 3 du bestiaire.* Les actions de la phase ennemie, une à une, tirées de `CombatController.enemyActions()` — `Iterable<EnemyAction> Function()` (§4.3) |
| `onResolveEnemyIntent` | Résolution d'une action de la phase ennemie |
| `onEnemiesDead` / `onEnemyKilled` | Nettoyage d'ennemis |
| `onEnemiesSpawned` | Spawn initial |
| `onAnimationStateChanged` | Changement d'état d'animation Flame (force un rebuild HUD) |
| `onShowTooltip` / `onHideTooltip` | Infobulle d'une carte de la main — `CardType` non nul depuis que la jauge d'un ennemi n'en ouvre plus ; *Vague 3 bis du bestiaire.* elle porte un `CardTooltipAnchor` (le côté opposé à la carte, le bord du médaillon de ce côté, B125) |
| `onInspectionChanged` | Ouverture, remplacement, fermeture de la fiche, et tout rectangle neuf d'une fiche ouverte dont l'entité se replace. *Vague 3 bis du bestiaire.* `EntityInspection?` : l'id de l'ennemi, ou nul pour **le héros**, la silhouette agrandie, la part du voile d'armure |
| `onIntentTooltip` | *Vague 3 bis du bestiaire.* L'infobulle d'une intention à montrer (`IntentTooltipRequest` : l'ennemi, le rectangle de ses pastilles), ou nulle pour la retirer |
| `onSignatureTap` | *Vague 3 bis du bestiaire.* Le toucher d'un médaillon jouable : `GameScreen` arme, joue ou désarme la signature, comme la tuile de la barre avant lui |
| `onSignatureDetail` | *Vague 3 bis du bestiaire.* Le détail d'une signature à poser à côté de son médaillon (`SignatureDetailRequest`), ou nul |

> [!IMPORTANT]
> **La fiche d'une entité — un état d'affichage que Flame possède et que l'écran reflète** (P-05
> vague 1 — [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md) ; étendue au héros par la
> vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) : `inspect(CombatEntity)`, une seule entité ouverte ; le héros
> s'ouvre par `handleHeroTap`, aux mêmes conditions, une carte focalisée sur soi s'y jouant).
> `_handlePlayerTargeting(target, pointerId)` suit un ordre fixe : run vivante et tour du joueur,
> sinon rien ; **une carte focalisée garde le toucher** ; un ennemi mort ou mourant n'ouvre rien ;
> **une signature armée reçoit l'ennemi** ; sinon l'ennemi ouvre sa fiche (`inspectEnemy`), la garde
> ou remplace celle d'un autre, et **le pointeur de l'appui est retenu**. Le `Listener` translucide
> de `GameScreen`, servi après Flame dans le même appui, appelle `closeInspectionUnlessOn(pointer)`
> à chaque appui du bouton principal : la fiche reste si et seulement si ce pointeur est celui que
> Flame vient de retenir, qui est aussitôt oublié. Flame ferme aussi par garde — `setFocusedCard`,
> le mutateur de `awaitingEnemyTarget`, le décor, `executeTurn` — et par l'état :
> `StateSyncSystem._applyCombatState` appelle `closeInspectionIfStale` (ennemi parti, phase
> quittée, combat fini). `repositionEnemies` (qui passe par `placeOnArc` depuis la vague 3 bis, `placeRow` avant) réémet le rectangle **s'il a changé** (chaque
> reconstruction de `GameScreen` rappelle `onGameResize`). **`GameScreen` diffère tout reflet** par
> `addPostFrameCallback`, comme `onEnemiesSpawned`. Fiche ouverte, ni la main ni les entités ne
> réagissent au survol ; seul un médaillon hors de l'entité ouverte se désigne encore. La fiche du
> héros ferme sur la fin du combat, la phase quittée ou la run morte, jamais sur l'absence d'un ennemi.

> [!IMPORTANT]
> **Le ciblage d'une signature — le contrat entre la barre et Flame** (lot E4 de P-43, branche de
> la vague 4, [ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)). `GameScreen` arme une
> signature à cible unique en posant `awaitingEnemyTarget = true` (accesseur et mutateur de
> `HerosDraftGame` ; `false` éteint l'illumination sans rappel). Dans `_handlePlayerTargeting`,
> **une carte focalisée garde la priorité** ; sinon, un ennemi **vivant** touché est rapporté par
> `onSelectEnemy` et l'attente cesse — un ennemi mort ou mourant est ignoré, l'attente demeure.
> Pendant l'attente, l'ennemi survolé s'illumine (`onPointerMove`). Le glisser depuis la
> barre, écarté, aurait demandé à Flutter de lire les positions des composants Flame.
> **Depuis la vague 3 bis** ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)), la barre a disparu : **les médaillons sont des
> composants Flame**, qui lisent `RunState.signatures` et l'état du combat appliqués par
> `StateSyncSystem` ; `GameScreen` leur pose la signature armée et leur jouabilité par deux setters,
> `armedSignatureId` et `signaturesInteractive` (A29), et reçoit leur toucher par `onSignatureTap`.
> Flutter ne lit toujours aucun composant Flame : le détail d'une signature se pose sur le rectangle que
> le rappel lui porte.

> [!NOTE]
> **Six callbacks ont été supprimés depuis la rédaction initiale**, en trois vagues.
> `onPlayerTakeDamage` / `onPlayerHeal` / `onPlayerGainArmor` d'abord — voir §6.2
> point 7. Puis `onTurnEnded` et `onEnemyDebuffDeck`, tous deux dans le commit
> `295ec93` du 2026-08-06, la passe de suppression de code mort de **P-02**
> ([ADR-078](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md)).
> Ces deux-là sont restés listés ici pendant dix-neuf jours, et le total annoncé
> était donc resté à 16 — un décompte qui décrivait le tableau, non le code.

### 4.2 bis. La Garde de la Sélection du Champion — un Miroir, un Seul Point

*Vague 7 du bestiaire, partie 2, dans `main` depuis le 2026-12-09 —
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md).*

- **Riverpod tient la garde** : `championRevealGuardProvider`, levé par `initializeCombat` à l'ouverture
  d'une élite à champion ([`_patterns/02-2`](02-2-combatcontroller-pilote-de-combat.md)).
- **Flame en tient un miroir** : `GameScreen` pose `HerosDraftGame.revealGuarded` à la création du jeu,
  depuis la valeur du provider, puis à chaque changement (`ref.listen`) ; le jeu ne l'écrit jamais
  lui-même vers Riverpod.
- **La descente lance la séquence** : `StateSyncSystem`, quand le champion naît avec les autres entrants
  du plateau, appelle `HerosDraftGame.beginChampionReveal`, qui ajoute un `ChampionRevealEffect` — un
  `Effect`, rien ne bloque la boucle ; un état de combat fini l'arrête (`endChampionReveal`).
- **La remontée baisse la garde** : chaque sortie de la séquence (fin, arrêt, retrait du composant) appelle
  une fois le callback `onChampionRevealEnd`, que `GameScreen` traduit, dans une microtâche, en
  `championRevealGuardProvider.notifier.lower()`. Une séquence remplacée par une neuve ne rend pas la main.
- **Un seul point lit les deux**, et la mort du héros : `canPlayerAct` (`lib/game/systems/player_agency.dart`) — l'écran sur
  l'état du combat et le provider (`isPlayerActionable`), le jeu sur sa phase et son miroir
  (`playerCanAct`) ; la main, la visée, le glisser, la fin du tour, la fiche et l'infobulle de survol s'y
  plient.

### 4.3. Phase Ennemie (`_playEnemyPhase`)

**Le contrôleur ordonne, le rendu anime** — vague 3 du bestiaire, fusionnée dans `main` le 2026-11-30 par la PR #64 ([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)) ; la méthode s'appelait
`_enemyRipostePhase`, la riposte désignant désormais un mécanisme du héros attaqué (B71). Flux
asynchrone séquentiel :
1. `onPhaseChanged(TurnPhase.enemy)` + délai `combatDelayEnemyTurnStartMs`
2. `onStartEnemyTurn()`, puis tant qu'il rend vrai `onResolveFireWave()` (la chaîne du Feu, vague par
   vague), puis `onResolveEnemyStatuses()`
3. Délai `combatDelayAfterTicksMs`, puis, tant que `onStrikeNextMark()` rend vrai, le même délai :
   **une marque à la fois**, parce que `StateSyncSystem` ne montre que le dernier état d'une image
   (vague 9 du bestiaire, [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)),
   après le Feu et le Poison des ennemis (M51, biomes, vague 2)
4. **Pour chaque action de `onEnemyActions()`** : la carte de l'ennemi est cherchée par son id ; selon
   l'indice — `frozen` : `frozenTurnAnimation()` et le délai des secousses ; `strike` : le moment
   `enemyAttack` et `dashAnimation()` ; `guard` ou `empower` : `buffAnimation(cue)` (icône `defend` ou
   `buff`) ; `cancelled` (vague 10) : rien ne s'anime —, puis `onResolveEnemyIntent(enemyId)` et le délai d'après résolution. **Une carte
   introuvable n'anime rien, et l'action se résout quand même** (D10 du plan).
5. `onEndEnemyTurn()` → re-roll intentions, retour phase joueur

**Le rendu ne décide plus rien** : ni l'ordre, ni l'arrêt, ni l'animation. L'itérable relit l'état à
chaque pas et s'arrête de lui-même sur un combat fini ou un héros mort (`isCombatOver`) — le
`currentRunState.isDead` que la boucle testait part avec elle ; l'indice se lit sur les effets de
l'intention par `EnemyActionCue.of`, une fonction pure du modèle. Sur un combat fini, aucun
pas de la phase n'écrit plus, ni `startPlayerTurn` ([ADR-122](../_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md), complété par
ADR-139).
Un ennemi tué par le menu de debug pendant la phase ne s'élance plus (S7 du compte rendu de la vague).

### 4.4. Système de Mort et de Stats Différé Z-Sync (Delayed Entity Destruction & Visual Stats Synchronization)

Pour éliminer la condition de concurrence visuelle (race condition) où l'état logique de Riverpod met à jour les statistiques (points de vie, armure, statuts) ou supprime instantanément un ennemi alors que l'animation de la carte Flame est encore en route, le jeu implémente le patron Z-Sync étendu aux attributs visuels :

1. **Drapeaux et Buffers de Verrouillage** :
   - `game.isCardAnimating` : vrai tant qu'**au moins une** carte vole. Le jeu tient l'ensemble des cartes en vol (`_cardsInFlight`), de `_launchCard` à `landCard` ; une carte retirée du jeu en sort d'elle-même (`CardComponent.onRemove`). Un booléen se levait à la première carte posée, l'autre encore en route (biomes, vague 4).
   - `enemyCard.isPendingDeath` (booléen local) : Flag indiquant que l'ennemi a été tué logiquement mais que sa suppression visuelle est mise en attente.
   - `enemyCard._pendingVisualInstance` (modèle `EnemyInstance?` local) : Buffer stockant l'état des statistiques logiques reçues durant le trajet de la carte afin d'en différer l'affichage HUD.

2. **Diffèrement des Statistiques HUD & Effets d'Impact (`updateStats`)** :
   - Lors de la réception de nouvelles statistiques dans `EnemyCard.updateStats(newInstance)` :
     - Si `game.isCardAnimating == true`, la mise à jour de la barre de vie et de son voile d'armure (`EnemyHealthBar`, `CombatHealthBar` dans `EnemyCrest` depuis la vague 3 bis, et le plein du voile, `ArmorVeil.nextPeak`), des languettes de statuts (`StatusTabs`, la ligne des statuts de la pile depuis la vague 3 bis) — `StatBadge` et `StatusIndicator` avant la vague 1 du bestiaire ([ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md)) — ainsi que **l'intégralité des effets visuels d'impact** (secousses `Curves.elasticOut`, flashes sprite `ColorEffect`, `FloatingText` de dégâts, et éjection de particules `spawnDamageParticles`) sont **différés** et stockés dans `_pendingVisualInstance`.
     - Si `game.isCardAnimating == false` (dégâts passifs comme le poison ou le Feu), les indicateurs et effets d'impact physiques sont appliqués et déclenchés immédiatement.

3. **Interception du Nettoyage Visuel (`_applyCombatState`)** :
   Dans `_applyCombatState`, lors de l'application du delta des ennemis :
   - Si un ennemi visuel Flame n'est plus présent dans la liste des ennemis logiques (Riverpod) :
     - Si `game.isCardAnimating == true`, le composant n'est **PAS** supprimé immédiatement. Il est marqué `isPendingDeath = true` et reste pleinement dessiné sur le board.
     - Si faux, il est supprimé ou anime sa disparition immédiatement (mort passive de début de tour, ex: poison).

4. **Libération et Résolution Synchrone à l'Impact (`resolvePendingDeaths`)** :
   - Lorsque l'effet visuel de la carte se termine et impacte sa cible (physiquement ou magiquement) :
     - Le callback d'impact est déclenché sur la cible.
     - Il appelle `card.resolvePendingVisualStats()` : cela applique le `_pendingVisualInstance` mis en réserve, actualise de façon synchrone les barres de vie, l'armure, les icônes de statuts, **ET** déclenche à cet instant précis les effets visuels physiques d'impact (secousses, flashes, particules, et damage numbers).
     - Le callback de fin de mouvement de la carte appelle `game.landCard`, qui joue `game.resolvePendingDeaths()`.
     - Cette méthode ne montre les coups restés en attente (`resolvePendingHits`) que si plus rien ne vole.
     - Elle lance l'animation de mort (`EnemyCard.die`) de chaque ennemi en `isPendingDeath` **dont le coup s'est vu** : celui que frappe une autre carte encore en vol attend la sienne (`awaitsImpact`). Puis vient le cri de rage (`showRages`, [`_patterns/05-16`](05-16-le-corps-la-balance-et-les-contrats.md)).
     - Les réactions dupliquées ont été nettoyées de `CardAnimator` pour prévenir tout double déclenchement visuel.

5. **La fosse, la cloche et les os suivent la même règle** : ils ne montrent que l'état montré
   ([`_patterns/05-14`](05-14-la-fosse-la-cloche-et-la-chute.md)). L'écran de mort attend lui aussi la fin de la carte en vol.

> [!NOTE]
> **Ce que `GameScreen` passe au jeu** : le lieu courant (`currentLocationProvider`, celui qui joue le biome de l'acte — [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)), lu une fois à l'entrée du combat et reçu par le constructeur de `HerosDraftGame`, qui en charge le décor ; Flame n'en lit aucun provider.
>
> **Depuis la vague 3 bis** ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) : les marques de tier (`registry.tierMarks`) au lieu des cadres, les sprites dont le jeu lit l'alpha au chargement (`registry.creatureSprites`), le lieu, la couleur de la classe (`classColor`, bordure des médaillons) et **`effectVisuals`**, une fonction close par `GameScreen` sur sa table d'icônes, qui rend l'icône et la couleur d'une sorte d'effet : la couche Flame ne lit rien de `lib/ui/`. Un ennemi naît avec la marque de son tier, plus les tiers qu'il a gravis (`TierMarkCatalog.shownFor`) ; un tier sans marque lève une `StateError`.
