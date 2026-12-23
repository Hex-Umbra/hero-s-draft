### 5.16. Le Corps en Parties, la Balance et les Contrats Suspendus

*Vague 4 du chantier des biomes —
[ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md). Les règles de
jeu : [`_rules/02-5-5`](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md).* Le même chemin qu'au
Cimetière ([`_patterns/05-14`](05-14-la-fosse-la-cloche-et-la-chute.md)) : une donnée, un état, une règle pure,
un appel, un composant qui ne lit que l'état **montré**.

| | Les têtes | La loi | Les Contrats |
|:---|:---|:---|:---|
| Donnée | `EnemyParts` (`lib/models/data/enemy_parts.dart`) | `forbids`, `innocent` (`EnemyInnocence`), `FaultPrice` | `ContractData` (`lib/models/data/contract_data.dart`), le trait `contracts` |
| État | `CombatState.divided` → `PartedEnemy` | `EnemyInstance.faults`, `acquittals` | `EnemyInstance.ledger` → `ContractLedger` ; `CombatState.owedDebt` |
| Règle pure | `PartsRules` | `FaultRules` | `ContractRules` |
| Appel | `opened`, `cleanDeadEnemies` | `_afterCardPlayed`, `resolveEnemyIntent` | `offerContracts`, `signContract`, `closeEnemyPhase` |
| Écran | `PartedBody`, `PartCard` | `ForbiddenSeal`, `FaultScaleBoard` | `ContractCard`, `ContractBoard`, `DebtStrike` |

#### Le corps en parties

- **`PartedBody`** (`lib/game/components/entities/parted_body.dart`) : l'arc place **une** bête, ses membres
  sur ses pieds, à son échelle. Il n'est pas dans `enemyCards`, donc rien ne le vise ; il montre le nom, dessine
  les ombres, pose les piles, et s'efface avec le dernier membre. Il vit dans `HerosDraftGame.partedBodies`.
- **`PartCard`** (`part_card.dart`) : un ennemi ordinaire pour les règles, hors de l'arc (`isOnArc`). Il se vise
  par son masque ou par sa pile. Ses élans emportent la bête entière (`swayed`) ; lui seul grandit, autour de son
  cou. Perdu, il se détache, tombe et s'efface (`die`). Sa fiche ouverte ne l'agrandit pas.
- **Les images des membres partagent le cadre du corps** : aucune position n'est écrite.
- **Les piles** : `placePartStacks` (`lib/game/systems/part_layout.dart`), pur. Chacune sur sa tête ; deux
  piles trop proches s'écartent d'autant ; toutes se réduisent sur un écran étroit. `SlimStackLayout` est ce
  que partagent la pile d'un membre et celle d'un os.
- **La rage** se crie par `StateSyncSystem.showRages`, une fois les membres perdus partis du plateau, au-dessus du
  bandeau de tour.

#### La loi

- **Dans la pile** : « Interdit : … », au-dessus des pastilles, ou sous la barre d'un boss (`Crest.law`).
- **Le sceau**, `ForbiddenSeal`, sur chaque carte et chaque signature interdite. Il lit la loi montrée,
  `HerosDraftGame.showsForbidden`, et n'assombrit rien : la carte se joue.
- **La balance**, `FaultScaleBoard`, autour du héros, derrière lui. Ses mesures sont dans
  `lib/game/systems/fault_scale.dart` : droite à 0 faute, penchée à 1, au plus bas dès 2. Plusieurs porteurs :
  le compte le plus lourd.

#### Les Contrats

- **`ContractCard`** est une `CardComponent` d'aucune pile : `StateSyncSystem` la fait naître de l'offre, au
  bout de l'éventail. Elle se signe comme une carte sur soi et suit `ContractRules.fateOf`. Le bouton de fin de
  tour ferme la signature aussitôt.
- **`ContractBoard`** : une feuille par sorte, celles du héros à gauche du porteur avec leur dette, les siennes à
  droite ; « ×2 » si elle revient. Une signature ne s'y montre qu'à l'arrivée de son parchemin.
- **`DebtStrike`** : le chiffre part du total et tombe sur le héros ; la barre ne baisse qu'à l'arrivée.
- **`PixelImage`** (`lib/game/components/widgets/pixel_image.dart`) : du pixel art net à toute échelle et
  sous tout angle. Les images viennent de la donnée, sans texte, exportées par
  `art_src/tools/contrats_jeu.py`.

> [!NOTE]
> **Fait pour un boss seul.** `placePartStacks` et `ContractBoard` ignorent les piles des voisins, et la
> révélation du champion refuse un plateau qui bouge : Conséquences
> d'[ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md).
