## 18. Menu de Debug — Run Déclarée et Tiroir Ancré (P-30, lot 1)

> [!IMPORTANT]
> **Une run debug ne persiste rien, et le verrou est dans `SaveService`.** Ni `save()` ni
> `clear()` n'agissent pendant une run debug : l'effacement est aussi destructeur que l'écriture.
> Voir [ADR-087](../_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md).

Le lot 1 manipule l'**état vivant** d'une run (providers Riverpod), jamais le disque. L'outil
d'écriture est le lot 2 — [`_patterns/19-00`](19-00-editeur-de-contenu-seam-disque-validation-ecriture.md).

### 18.1. Le mode, déclaré au lancement

| Élément | Emplacement | Rôle |
|:---|:---|:---|
| `DebugRunState {isDebugRun, requested}` | `lib/game/controllers/debug_run_controller.dart` | `requested` = la prochaine run ; `isDebugRun` = la run en cours |
| `requestDebugRun()` / `requestNormalRun()` | `DebugRunNotifier` | Posés par « RUN DEBUG » et « JOUER » : **chaque départ déclare son mode** |
| `applyRequestedMode()` | appelé par `RunController.startNewRun`, sous `kDebugMode` | La run ne naît qu'après le choix de classe et le draft de départ |
| `clearForLoadedRun()` | 1ʳᵉ ligne de `SaveService.load` | Une partie chargée n'est jamais une run debug |

```mermaid
graph LR
    Home["HomeScreen"] -->|"RUN DEBUG : requestDebugRun"| DR["debugRunProvider"]
    Home -->|"JOUER : requestNormalRun"| DR
    Start["RunController.startNewRun"] -->|"applyRequestedMode"| DR
    Save["SaveService.save / clear"] -->|"_isDebugRun ? return"| DR
    Load["SaveService.load"] -->|"clearForLoadedRun"| DR
    Actions["DebugActions._allowed"] -->|"kDebugMode && isDebugRun"| DR
```

« RUN DEBUG » ne passe **ni** par la confirmation d'écrasement **ni** par `clear()` : une run qui
ne persiste rien n'a rien à écraser.

### 18.2. `DebugActions` — composer, ne rien ajouter

`lib/game/services/debug_actions.dart` : classe **statique** prenant un `RefReader`, qui compose
les méthodes **déjà publiques** des contrôleurs (`hydrate`, `gainXp`, `advanceToNextWorld`,
`cleanDeadEnemies`…). **Aucune méthode n'a été ajoutée à un contrôleur** : `SaveService.load()`
avait déjà rendu cette surface publique. Chaque méthode sort d'emblée si `_allowed` est faux.

**Ce que le lot E3 y change** (vague 3, fusionnée dans `main` le 2026-10-04 —
[ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)) : « Gagner un niveau »
(`DebugActions.gainLevel`) et le libellé « XP (seuil N) » de l'onglet Héros lisent le palier de
l'acte courant sur `xpCurveProvider`, `xpToNextLevel` ayant disparu — ⚠️ `gainLevel` peut donner
deux niveaux quand le champ « XP » porte déjà plus de deux paliers moins un, un défaut antérieur
porté à la file ; « Piocher » (`DebugActions.drawCards`) borne la main par `RunState.maxHandSize`,
l'un des six chemins de pioche ; l'onglet Run gagne le champ « Main max », son seul écrivain en
cours de run. Le libellé reste en ligne, en français, comme les autres.

### 18.3. Le tiroir — aucune route poussée

> [!IMPORTANT]
> **Rien ne s'empile au-dessus du combat.** Une route de dialogue se fait fermer à la place de
> l'écran quand une action navigue. Et le combat sort par **sa propre route**
> (`popUntil(route == combatRoute)` puis `pop()`), jamais par le sommet de pile — voir
> [ADR-088](../_adr/ADR-088-tiroir-de-debug-ancre-et-sortie-de-combat-par-sa-pr.md).

`DebugDrawer` (`lib/ui/widgets/debug/debug_drawer.dart`) est un enfant du `Stack` de l'écran : une
poignée « DEBUG » au bord gauche ouvre un panneau.

| Contexte | Insertion | Onglets (`lib/ui/widgets/debug/tabs/`) |
|:---|:---|:---|
| Carte | `map_screen.dart` — `DebugDrawer(inCombat: false, debugRun:)` | Héros, Run, Deck, Reliques, puis Journal |
| Combat | `game_screen.dart` — `DebugDrawer(inCombat: true, debugRun:)`, masqué à la mort ou pendant le draft | Combat, puis Journal |
| Run normale, build de debug | les deux écrans, `debugRun: false` | **Journal seul**, la poignée dit `JOURNAL` |

L'onglet **Journal** (`DebugJournalTab`, journal de run de la PR #76, fusionnée dans `main` le 2026-12-07, `932081df`) s'ajoute aux deux jeux et reste seul hors d'une run de debug : le point du dernier acte, le combat en cours, le fichier — [`_patterns/18-1`](18-1-journal-de-run.md).

Contenu des onglets : **Héros** — PV/mana max, Puissance **et ses cibles**, chance, critique,
niveau, XP, « Gagner un niveau », plus l'**identité de la run en lecture seule** (voir 18.3 bis) ;
**Run** — or, acte (sans régénérer la carte, ni changer l'ordre et le biome), « Aller a l'acte » (`DebugActions.goToAct`, qui ouvre l'acte, son biome et sa carte, et clôt le précédent au journal), **le biome** (`DebugActions.chooseBiome` l'échange avec celui de l'acte dans l'ordre et régénère la carte ; la ligne « Boucle n, place n — biome X, joue a Y » dit le lieu joué, le même — [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)), **la finale** ([ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md)) — « Portail », « Vide », « Devant le boss final », le boss final de la run (`DebugActions.chooseFinalBoss`, avant son combat, sans toucher à la mémoire — [ADR-156](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md)), les scores d'une victoire de chaque classe et le dialogue du boss à jouer (`DebugRunState.dialogue`) —, niveau, drafts en attente, cartes par
tour, « Main max » (`RunState.maxHandSize`, vague 3), « Acte suivant » — la ligne des
forges bonus est partie avec `bonusForgeSlots`
([ADR-106](../_adr/ADR-106-fusion-egale-forge.md)) ; **Deck** — piocher 1, défausser la main, ajouter/retirer
une carte ; **Reliques** — ajouter/retirer ; **Combat** — PV/mana/armure du héros, soin et mana
complets, PV par ennemi ou « 0 PV », tous les ennemis à 0, gagner/perdre, sauter la phase ennemie ;
depuis la vague 7 (sur la branche, réponse P-e (a) — [ADR-117](../_adr/ADR-117-les-charges-elementaires.md)),
une section **« Charges »** : pour le héros et pour chaque ennemi, un bouton par charge du catalogue
(« +1 Gel », « +1 Feu », « +1 Foudre »), et « Retirer les charges ». `DebugActions.poseCharge` pose
un point **par la règle du jeu**, `ChargeRules.pose` — plafond, refus sur un porteur rompu,
rupture —, sans bonus de Puissance ; `DebugActions.clearCharges` vide statuts et pistes ; tous deux
gardés par `_allowed`. Sans elle, rien de ce qui touche le héros porteur ne se vérifierait à la
main : aucun ennemi ne posait de charge avant la vague 4 du bestiaire. **La marque** (vague 9 du
bestiaire, [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) a la
sienne, un bouton par porteur : `DebugActions.poseMark` pose 20 à 2 tours. « Sauter la phase ennemie »
entre deux marques les décompte deux fois — un défaut de l'outil seul.
« Faire apparaître » (`DebugActions.spawnEnemy`, vague 2 du bestiaire) fait entrer un ennemi au choix, à son tier effectif, donc promu s'il est sous le plancher de l'acte, au m d'un ennemi seul au nœud courant et avec toute sa récompense (`EncounterSystem.alone`, puis `scaledShare` — [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)),
jusqu'à `maxEnemiesOnBoard` — **depuis la vague 4** (sur la branche `feat/v0.6.4-bestiaire-tier-1`,
[ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)), lu sur `EncounterSystem.boardEnemies`, six,
qui compte les ennemis et dépasse exprès les cinq places d'un combat pour montrer l'arc plein. Pour
chaque ennemi qui porte un trait, « Trait à 0 % · normal · 100 % » : `DebugActions.setTraitChance`
remplace la donnée de l'instance par une copie aux chances forcées (`EnemyData.withTraits`,
`EnemyTrait.withChance`), `null` rend la donnée du registre chargé ; à 0 %, le trait reste et son
icône lit « 0 % », la borne de 1 à 100 ne se vérifiant qu'au chargement. Il écrit par
`CombatController.updateEnemy`, comme les autres actions.
**Depuis la vague 6 du bestiaire, sur sa branche** ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)),
pour chaque ennemi qui a une phase devant lui, « Passer le seuil (N PV) » : `DebugActions.passThreshold`
met ses PV au plus haut entier sous le seuil (`thresholdHp`, `PV × 100 < below × PV max`) par
`setEnemyHp`, donc par le réglage des phases du contrôleur, l'intention annoncée gardée ; le bouton
n'apparaît pas si aucun PV ne tient sous le seuil, et rien ne se fait hors d'une run debug (`_allowed`).
**Depuis la vague 10** ([ADR-140](../_adr/ADR-140-les-boss.md)) : l'onglet Run choisit le boss de la carte
(`DebugActions.chooseBoss` l'écrit sur les trois nœuds et pose le héros au repos d'avant) ; l'onglet Combat
propose « Éclore » pour un œuf (`DebugActions.hatch`), et sa liste d'ajout (`spawnable`) montre tout le
bestiaire, la Couvée comprise, sauf les boss. « Tous les ennemis à 0 » brise aussi les pièces d'un ennemi
qui tombe, et « gagner » vide les tombés ([ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)).

### 18.3 bis. L'identité de la run dans l'onglet Héros

Trois lectures et un réglage, posés par
[ADR-100](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md) (D6) :

- **Réglable** — les cibles de la Puissance, une puce par valeur de `MightTarget`, **générée** et
  non écrite à la main. **La dernière ne peut pas être retirée** : `HeroData.fromJson` refuse une
  liste vide comme une faute de donnée, et un outil de debug ne doit pas produire un état que la
  couche de données refuse de relire. Pour une Puissance qui ne renforce rien, le réglage prévu
  est le champ « Puissance » à 0.
- **En lecture seule** — la classe, ses règles de stat, son passif actif. Ils viennent du
  `class.json` et du choix de passif ; les écraser produirait une run qu'aucune sauvegarde ne
  saurait relire, `RunState.statRules` étant relu de la classe et non sérialisé.
- **Les évolutions de signature** (vague 5, fusionnée dans `main` le 2026-11-09, réponse P-7 (a) —
  [ADR-114](../_adr/ADR-114-les-evolutions-de-signature.md)) : par signature de la run, ses
  références prises, **un bouton par évolution admissible** et « Retirer les évolutions ».
  `DebugActions.takeSignatureEvolution` pose par la règle du jeu, `SignatureEvolutionRules.take`
  ([`_patterns/03-8`](03-8-signatureevolutionrules-regles-pures-des-evolutions.md)) ; seule
  l'attente n'est pas lue, pour préparer un test manuel sans monter le héros.
  `clearSignatureEvolutions` rend l'état de départ. Ni sauvegarde ni checkpoint : une run debug ne
  persiste rien.

> [!NOTE]
> **Les règles de stat s'affichent dans le vocabulaire du fichier**, pas dans la phrase du joueur :
> `armor convert status:might, 1 tour(s)` par `StatRule.toString()`, suivi de `, ratio 0.5` quand
> la règle déclare un `ratio` autre que 1 — la ligne du Berserker
> ([ADR-104](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md)). Le ratio ne se règle
> pas dans le tiroir : la règle est relue de la classe. Le développeur édite la
> donnée, il doit la lire telle qu'il l'écrira. `StatRuleLabel.describe` reste la phrase du joueur
> (écran de sélection, tutoriel), et passe par les ARB — **aucun libellé du tiroir n'y passe**.

### 18.4. Exclusion du build release

Tous les points d'entrée sont gardés par `kDebugMode`, constante de compilation élaguée au
tree-shaking : `home_screen.dart`, `map_screen.dart`, `game_screen.dart`, `run_controller.dart`.
Le seul signe visible hors tiroir : le sous-titre « RUN DEBUG — aucune sauvegarde » du menu de
pause.

> [!NOTE]
> **Vérifié à la main le 2026-09-14** sur un build release, après la réécriture en tiroir : aucun
> menu de debug n'y est atteignable. La preuve reste manuelle, sans script ni test ; la procédure
> `grep -a` sur l'instantané AOT (spec lot 1 §7.1) est antérieure au tiroir.

### 18.5. Conventions propres au dossier

- **Libellés français en dur, sans clé ARB** — exception bornée à `lib/ui/widgets/debug/` et à
  l'éditeur de contenu : aucun joueur ne les verra.
- **Ciblage dans le tiroir, pas sur les sprites** : la logique reste hors de Flame.
- Pas de génération d'ennemis choisis : exposer le scaling d'`EncounterSystem` serait requis.

### 18.6. Tests

| Fichier | Couvre |
|:---|:---|
| `test/unit/debug_run_test.dart` | Verrou de `save`/`clear`, intention qui traîne, mode rabaissé au chargement |
| `test/unit/debug_actions_test.dart` | Chaque action, et le refus hors run debug |
| `test/widget/debug_drawer_test.dart` | Une seule règle depuis le tri de D77 : la dernière cible de Puissance ne se retire pas |

Depuis la vague 5, `debug_actions_test.dart` couvre aussi `takeSignatureEvolution` et
`clearSignatureEvolutions` ; depuis la vague 7, `poseCharge` et `clearCharges`. Le tiroir lui-même — poignée, onglets, ouverture — et la correction de
sortie de combat se vérifient au test manuel
([ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)) ; `GameScreen` exige
Flame.
