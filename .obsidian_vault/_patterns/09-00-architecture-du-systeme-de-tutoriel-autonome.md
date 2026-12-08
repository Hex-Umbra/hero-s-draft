## 9. Architecture du Système de Tutoriel Autonome (Tutorial System Technical Design)

Le tutoriel est un module autonome sous `lib/tutorial/` : il enseigne la boucle de jeu sans
jamais pouvoir toucher une run en cours. Son autonomie porte sur l'**état**, jamais sur la
**donnée** — la distinction est posée par
[ADR-081](../_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md), qui amende
[ADR-019](../_adr/ADR-019-systeme-de-tutoriel-autonome-isolant-la-boucle-pri.md). La règle
tient en une phrase : *le tutoriel n'invente jamais une donnée ni un visuel que le jeu sait
déjà produire.* Règles de parcours et contenu pédagogique :
[`_rules/08-00`](../_rules/08-00-systeme-de-tutoriel-autonome.md).

> [!IMPORTANT]
> **Zéro provider d'état, un seul provider de données.** Les huit providers de run
> (`runProvider`, `deckProvider`, `combatProvider`, `inventoryProvider`,
> `rewardProvider`, `shopProvider`, `eventProvider`, `checkpointProvider`) sont interdits,
> ainsi que `GameDataRegistry.instance`,
> dans tout `lib/tutorial/`. `gameDataLoaderProvider`, qui ne lit que de la donnée
> immuable, est autorisé **en un point unique** : `tutorial_loader.dart`. Ce n'est pas une
> affaire de discipline mais de test : `test/tutorial/tutorial_isolation_test.dart` balaie
> le dossier et échoue sur tout import de Riverpod hors du loader, comme sur toute mention
> des neuf symboles interdits.

```mermaid
graph TD
    subgraph "Frontière Riverpod (1 fichier)"
        Loader["TutorialLoader (ConsumerWidget)"]
        Provider["gameDataLoaderProvider (FutureProvider)"]
        Loader -->|"watch / when(data, loading, error)"| Provider
    end

    subgraph "Couche UI (lib/tutorial/widgets/ — 15 widgets)"
        Screen["TutorialScreen (PageView non-swipeable)"]
        Widgets["Welcome · ClassChoice · StarterDeck · Map · NodeTypes<br/>CombatOverview · Cards · PlayCard · Armor · Elements<br/>EnemyIntents · Merge · Xp · Draft · Relics"]
        Screen --> Widgets
    end

    subgraph "Moteur local (lib/tutorial/)"
        Engine["TutorialEngine (ChangeNotifier)"]
        Mock["TutorialMockState (persistante + scratch)"]
        Fixtures["TutorialFixtures (résout les ids)"]
        Steps["kTutorialSteps (15 TutorialStep bilingues)"]
        Engine -->|"prepareStep(i)"| Mock
        Engine -->|"card / trainingEnemy / heroes"| Fixtures
        Engine -->|"lit"| Steps
    end

    Registry["GameDataRegistry (données du jeu réel)"]

    Loader -->|"GameDataRegistry par constructeur"| Screen
    Screen -->|"crée et possède"| Engine
    Fixtures -->|"firstWhere sur"| Registry
    Widgets <-->|"Listen / Trigger"| Engine
    Home -->|"navigue vers"| Loader
```

### 9.1. Frontière Riverpod — `TutorialLoader`

`TutorialLoader` est un `ConsumerWidget`, et le **seul** fichier du dossier à importer
`flutter_riverpod`. Il résout le `FutureProvider`, rend lui-même les états `loading` et
`error` — l'erreur offre un retour plutôt que d'enfermer le joueur dans le tutoriel — puis
passe le `GameDataRegistry` à `TutorialScreen` **par constructeur**. Tout ce qui est en aval
est du Flutter ordinaire : ni `ref`, ni `ProviderScope`, ni `ConsumerState`.

### 9.2. Moteur — `TutorialEngine` et l'état en deux tranches

`TutorialEngine extends ChangeNotifier` détient l'index courant, les transitions
(`nextStep()`, `prevStep()`) et un `TutorialMockState`. Cet état est coupé en deux, et cette
coupure est ce qui rend le parcours cohérent d'une étape à l'autre :

| Tranche | Champs | Durée de vie |
|:---|:---|:---|
| **Persistante** | `chosenHero`, `activePassive`, `masterDeck` | Écrite par les étapes 02 et 03, conservée jusqu'à la fin |
| **Scratch** | `heroStats`, `hand`, `enemy`, `playerXp`, `playerLevel`, `pendingDrafts`, `hasDrafted`, `mergeOffer` — l'offre de runes de l'étape Fusion, tirée par `ForgeRuneRules.drawRunes` sur le registre du tutoriel et vidée par le choix ([ADR-106](../_adr/ADR-106-fusion-egale-forge.md)) | Remise à zéro par `resetScratch()` à chaque changement d'étape |

`prepareStep(int index)` branche sur le **type** de l'étape, jamais sur son indice : insérer
une étape ne décale pas le câblage. `baseStatsForHero()` dérive les statistiques de départ de
la classe choisie (`maxHp`, `maxMana`, `mastery`, `luck`) et ne retombe sur les valeurs
de repli 80 PV / 3 mana que tant que l'étape 02 n'a pas été franchie.

**Le palier d'XP n'est plus un champ** (vague 3 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md), A8, A27) : `mockState.xpToNextLevel`
et sa formule géométrique ont disparu ; le getter **`TutorialEngine.xpThreshold`** rend
`data.xpCurve!.thresholdFor(1)` — la fonction pure du jeu, sur le registre du tutoriel, qui passe
toujours par `loadGameDataRegistry` et porte donc toujours la courbe. `gainXp` et
`TutorialXpWidget` le lisent. Aucun provider n'entre : la courbe vient du registre reçu par
constructeur, jamais de `xpCurveProvider`.

> [!NOTE]
> **Tout drapeau d'étape vit dans `TutorialMockState`, pas dans le moteur.** Trois fois
> pendant P-45, un drapeau porté par `TutorialEngine` a été oublié à la réinitialisation et
> a bloqué le joueur. Le placer dans la tranche scratch fait que `resetScratch()` le remet à
> zéro par construction, sans qu'on ait à y penser.

### 9.3. Fixtures — seuls les identifiants sont écrits en dur

`TutorialFixtureIds` ne liste que des **identifiants** (`strike_basic`, `defend_basic`,
`fireball`, `slime`, `gobelin`, `iron_talisman`, les trois classes). `TutorialFixtures` les
résout contre le `GameDataRegistry` par `firstWhere` **sans `orElse`** : renommer une carte
dans `assets/data/` fait échouer le tutoriel bruyamment, au lieu de le laisser afficher une
valeur périmée. Le tutoriel manipule ensuite les vrais modèles du jeu — `CardInstance`,
`EnemyInstance`, `EntityStats` — et fait passer ses dégâts par `DamagePipeline`, qui reçoit
`data.charges` depuis la vague 7 ; la galerie des effets élémentaires lit le nom, la description et
les chiffres des charges dans ce même catalogue, rien en dur
([`_rules/08-00`](../_rules/08-00-systeme-de-tutoriel-autonome.md), étape 10).

**L'XP du Gobelin de démonstration se lit sur la règle**, non plus sur son fichier, depuis la vague 7
du bestiaire, sur sa branche ([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), A24) : le
fichier d'ennemi n'a plus de champ `xp` ; `TutorialFixtures.goblinXp` rend
`EncounterSystem.alone(rules, goblin, act: 1).xp` — seul au combat normal de l'acte 1, il prend toute la
récompense du nœud, 28 XP ([ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), C17) —, de même fail-fast : un registre sans règles de rencontre lève une `StateError`.

Depuis la vague 4 ([ADR-109](../_adr/ADR-109-signatures-hors-du-deck.md)), les
signatures ne sont plus des cartes : `TutorialFixtures.signature(id)` les résout, de même
fail-fast, dans `registry.signatures`, pour le bandeau de l'étape « Votre deck de départ » ;
`starterPool` filtre par `CardData.isOfferable`, sans id de classe ; et `setStarterDeck` ne pose
plus que les 5 cartes choisies.

Les POJOs `TutorialCard` et `TutorialEnemy`, qui recopiaient ces données à la main, sont
supprimés : c'est leur dérive silencieuse qui avait produit les 50 écarts corrigés par P-45.

### 9.4. Parcours — 15 étapes et verrou d'amont

`kTutorialSteps` porte 15 `TutorialStep` typés par `TutorialStepType` (`welcome`,
`classChoice`, `starterDeck`, `map`, `nodeTypes`, `combatOverview`, `cards`, `playCard`,
`armorDamage`, `elements`, `enemies`, `merge`, `xp`, `draft`, `relics`). Les deux premières
étapes interactives — choix de classe, draft du deck de départ — alimentent la tranche
persistante dont dépend tout l'aval.

D'où le **verrou d'amont** : une fois l'indice 3 (« La Carte du Monde ») atteint,
`_upstreamLocked` passe à `true` et `minReachableStep` remonte de 0 à 3. Revenir en deçà
invaliderait la classe et le deck déjà consommés en aval. Le test de bord est `>=` et non
`>` : atteindre le plancher suffit à armer le verrou.

### 9.5. Textes et i18n découplée

`TutorialData` porte les 15 étapes en paires bilingues (`titleFr`/`titleEn`,
`bodyFr`/`bodyEn`), traduites à la volée selon la locale active **sans passer par
`AppLocalizations`** — le module reste greffable sans toucher aux ARB. Le corps des étapes
accepte `**gras**`, rendu par `parseBoldSegments` + `Text.rich` dans `TutorialScreen`.
**Les chiffres que la donnée porte passent par des placeholders**, remplis par des fonctions
pures de `tutorial_prose.dart` que `TutorialScreen` enchaîne sur son registre :
`fillRewardPlaceholders` (les récompenses de niveau, ADR-098 D7) puis, depuis la vague 3, `fillXpPlaceholders(body, curve)` — `{xpAct1}`, `{xpAct2}`, le prix d'un niveau aux
actes 1 et 2 (A26). En
revanche les libellés de jeu (raretés, récompenses de draft, types de nœuds) ne sont pas
réécrits : ils sont partagés avec les écrans de production.

### 9.6. Interaction, poli visuel et persistance

- **Ciblage en deux phases** (`TutorialPlayCardWidget`) : le joueur doit enchaîner une action
  offensive puis une action défensive. Chaque phase ne filtre que la carte qu'elle sait
  présente — l'attaque en phase 1, la compétence en phase 2, l'attaque ayant alors quitté la
  main. Une carte à la fois offensive et défensive court-circuiterait la leçon, et est donc
  écartée du filtre.
- **Draft** (`TutorialDraftWidget`) : `MouseRegion` + `AnimatedScale` + `AnimatedContainer`,
  survol à `1.05x`, sélection à `1.12x` avec lueur ambre.
- **Info-bulles** (`TutorialCardsWidget`) : vrais rendus vectoriels sur Canvas, et
  `TutorialTooltip` localisée au survol ou au toucher.
- **Maquettes et panneaux réels** : l'étape 11 monte le vrai `EnemyIntentsPanel`, qui suit
  l'écran de lui-même ; l'étape 6 (`TutorialCombatOverviewWidget`) dessine ses maquettes en
  Flutter et doit être réalignée à chaque changement de l'écran de combat — dernière fois à la
  vague 1 du bestiaire, sur la branche `feat/v0.6.1-interface-des-ennemis` : la barre de l'ennemi à
  la largeur de sa carte, le panneau en trois colonnes
  ([ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md),
  [`_rules/08-00`](../_rules/08-00-systeme-de-tutoriel-autonome.md), étapes 6 et 11).
  *Depuis la mise en scène* (vague 3 bis, [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)),
  **le tutoriel ne monte plus aucun panneau de combat** : `EnemyIntentsPanel` et `StatusEffectsPanel` sont
  supprimés, le tutoriel était leur second lecteur. Quatre visuels redessinés en Flutter (B123) partagent le
  fond et le sol de `tutorial_scene_painters.dart` : le schéma de la scène (étape 6, qui lit `HudLayout` et
  `hand_geometry`), le héros en silhouette du mini-combat, les pastilles au-dessus d'un ennemi schématique
  (`IntentPipChip`, sur `IntentPips`, désormais dans `lib/game/systems/intent_texts.dart`) et le schéma des
  languettes du héros, sur `StatusReadout.of`. Ils sont à réaligner à chaque changement de l'écran de combat.
- **Persistance** : aucune depuis le 2026-09-14. `TutorialProgressService` et le badge « NEW »
  de `HomeScreen`, son seul lecteur, sont supprimés ; `TutorialScreen._handleNext` dépile
  simplement à la dernière étape — [ADR-091](../_adr/ADR-091-menu-d-accueil-quitter-par-plateforme-et-retrait-du.md).
