### 5.14. La Fosse, la Cloche et la Chute — de la Donnée à l'Écran

*Vague 2 du chantier des biomes — [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md).
Les règles de jeu : [`_rules/02-5-3`](../_rules/02-5-3-les-mecanismes-des-boss-du-cimetiere.md).*

Chaque mécanisme suit le même chemin, et un boss futur en ajoute un de la même façon : **une donnée**
validée au chargement, **un état** immuable du combat, **une règle pure**, **un appel** placé dans l'ordre du
contrôleur, **un composant** qui ne montre que l'état montré.

| | L'enterrement | Le glas | La chute |
|:---|:---|:---|:---|
| Donnée | `bury` et `perBuried` (`lib/models/enemy_intent.dart`), `UnearthTrait` | `TollTrait` (`lib/models/enemy_trait.dart`) | `EnemyCollapse`, `CollapsePiece` (`lib/models/data/enemy_collapse.dart`) |
| État | `CombatState.pit` → `GravePit` (cartes, marque, compte du tour) ; `EnemyInstance.buriedCards` | `EnemyInstance.bell` → `TollBell` (compte, silence, glas sonnés, derniers PV perdus) | `CombatState.divided` (vue : `fallen`) → `FallenEnemy` (l'ennemi, ses pièces, les brisées, son tour) |
| Règle pure | `PitRules` (`lib/game/systems/pit_rules.dart`) | `TollBell.counted`, `tolled`, `resumed` | `CollapseRules` (`lib/game/systems/collapse_rules.dart`) |
| Appel | `markCard`, `releaseLostMark`, `buryMarkedCard`, `unearthCard` ; `PitRules.settle` dans le setter de `state` | `_ringBells`, dernier pas de `_afterCardPlayed` | `cleanDeadEnemies`, puis `endEnemyTurn` |
| Composant | `GravePitBoard`, `bury_mark.dart` | `TollCounter` | `BoneCard`, `BoneCrest` |

- **La fosse prend et rend ses cartes par deux méthodes** de `DeckNotifier`, `takeCard` et `returnCard` :
  rien d'autre ne sort une carte des cinq piles.
- **Le glas passe par `TurnPhaseManager.castEffects`**, le chemin d'une intention, qui rend l'`EnemyStrike` :
  les PV perdus que le cri affiche.
- **Les pièces sont des `EnemyInstance`** liées à leur porteur par `summonerId`, comme un invoqué : elles
  héritent de sa force, ne rapportent rien et ne libèrent pas de place. `CombatState.fallenOf(id)` dit de
  qui un ennemi est la pièce.

#### L'état montré

Le contrôleur a fini quand la carte est encore en vol. **Aucun composant de cette fiche ne lit l'état du
contrôleur** : `StateSyncSystem` lui donne celui que son porteur vient de montrer, à l'impact
([`_patterns/04-00`](04-00-synchronisation-bidirectionnelle-flame-riverp.md) §4.4).

- `showPit` suit le porteur de la fosse ; une carte déterrée entre en main **depuis son trou**
  (`enterHandFromPit`, `CardComponent.fromBoard`).
- `_showFalls` fait tomber le Roi et naître ses os ensemble, à l'impact de la carte. **Un os brisé avant
  d'avoir paru** — par une riposte, une relique — tombe avec les autres, hors des cibles, puis se brise
  (`_showBonesBrokenUnseen`). Un os brisé quitte `enemyCards` pour `brokenBones`.
- **La fin du combat se lit dans l'état**, par `isCombatEnded`, une lecture passée au constructeur du jeu, et
  non plus sur `enemyCards.isEmpty` : un plateau vide peut attendre un relèvement.

#### Les gestes et les cris

| Pièce | Rôle |
|:---|:---|
| `BoardShout` (`visual_effects/board_shout.dart`) | Le cri d'un boss, au milieu du plateau, à `priorityFloatingText` : claque, tient 1,2 s, s'efface ; réduit s'il est trop long, au-dessus de la pile du héros en écran étroit. `bossTop` est sa hauteur commune |
| `DebrisBurst` (`visual_effects/debris_burst.dart`) | Une gerbe d'éclats, dont les couleurs disent la matière : terre, pierre, os |
| `ScreenShake` (`visual_effects/screen_shake.dart`) | `jolt(force)` : le décalage du **dessin** de tout le plateau, dans `renderTree`, le décor repeint dessous ; aucun appui ni survol ne bouge |
| `SilhouetteFx.swing(SwingingPart)` | Une pièce de la créature balance, le corps dessiné sans elle ; contour, teinte et voile ne voient qu'une silhouette |
| `SilhouetteFx.isGrey` | Un os brisé, en gris |

- **`swingPath` et `stillPath`** : la pièce seule et le corps sans elle, au même cadre que le sprite. Le
  pivot n'est pas écrit : c'est `SpriteMetrics.hangPoint`, le milieu de la plus haute rangée de la pièce.
  Les deux images sont préchargées, la pièce est mesurée ; l'ennemi au repos garde son sprite entier.
- **Les os sont hors de l'arc** : `LayoutSystem._placeBones`, sur les mesures de `bone_layout.dart`, réduites
  ensemble en écran étroit.
- **`hudCqw`** (`hud_layout.dart`) : un centième de la largeur d'un écran 16:9, l'unité des maquettes ; une
  mesure s'en recopie telle quelle.

#### La récompense retenue

`VictoryHold` (`lib/game/systems/victory_hold.dart`), sans widget, donc testé seul. `GameScreen._onCombatWon` :
si un vaincu du combat porte un `collapse` ou des `parts`, la récompense attend la fin de la carte en vol puis 1,2 s, le
temps du cri ; sinon elle s'ouvre aussitôt. Elle part une fois, jamais après `cancel()`, ni une fois l'écran
quitté.
