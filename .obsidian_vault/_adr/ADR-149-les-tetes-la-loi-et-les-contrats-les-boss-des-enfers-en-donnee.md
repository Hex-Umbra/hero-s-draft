---
description: Hell boss mechanisms carried by data (biomes wave 4; M75 to M83, M85 to M88, M90) — parts (a bearer replaced on the board by its members, waiting in CombatState.divided, each loss enraging the others), forbids / perFault / innocent (a law that prevents nothing but counts faults, priced by the bearer's current phase), contracts / offers / perContract (a signature that is not a card, a debt after Fire and Poison, everything ending with the bearer), and status sources that name their origin
---

# ADR-149 — Les Têtes, la Loi et les Contrats : les Boss des Enfers en Donnée

### Statut

✅ Accepté — 2026-12-23 (P-12, les biomes ; décisions du propriétaire **M75 à M83** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 4 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), les Enfers ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
**M84 à M90 ont été prises en continu, sur recommandation, et validées par le propriétaire le 2026-12-23**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_decisions_continu.md)).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_lourd_spec.md), lourd (F1 à F34,
§2). Livrée avec [ADR-150](ADR-150-aider-tous-les-autres.md).

**Complète [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (l'ennemi hors du plateau
devient un type commun), **[ADR-124](ADR-124-le-langage-des-intentions.md)** (`forbids`, `perFault`,
`innocent`, `offers`, `perContract`), **[ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (le trait
`contracts`), **[ADR-140](ADR-140-les-boss.md)** (un boss en plusieurs cibles) **et
[ADR-148](ADR-148-la-fin-du-tour-ennemi.md)** (la dette après le Poison). **Amende
[ADR-104](ADR-104-un-statut-par-source-et-ratio-de-conversion.md)** : la Puissance n'est plus seule à porter
une source. Les six ne changent que de Statut.

### Contexte

Le Cerbère a trois têtes à abattre dans l'ordre du joueur ; le Juge interdit un type de cartes ; le
Marchand vend un avantage contre une dette. Le moteur ne connaissait qu'un ennemi, une barre, une
intention ; aucune règle ne lisait le type des cartes jouées contre un ennemi ; rien n'entrait dans la main
qui ne fût une carte du deck.

### Décision

1. **`parts` : un porteur sans combat à lui.** Il ne dit que ses membres, sa rage et son cri. À
   l'ouverture, ses membres prennent sa place, à son échelle ; chacun est un ennemi ordinaire pour toutes
   les règles, sauf le Gel, au seuil d'un boss. Le porteur attend dans `CombatState.divided`, avec
   l'ennemi tombé en pièces du Cimetière, sous un type commun ; il est vaincu une fois, au dernier membre.
2. **La rage** : chaque membre perdu donne `rage` de Puissance à ceux qui restent, sans échelle, à la
   seconde où il tombe.
3. **La loi n'empêche rien.** `forbids` est une clé d'intention : la loi est celle de l'intention
   annoncée, même gelée ou annulée. Une carte interdite fait son effet et compte une faute, une fois la
   carte résolue. `perFault` les lit à chaque instant, au prix de la **phase actuelle** du porteur, non de
   l'intention retenue. Le coup résolu les efface ; perdu, il les garde.
4. **L'innocence** : un coup à `perFault` résolu sans faute pose un statut au porteur lui-même. Une
   nouvelle remplace la précédente.
5. **Signer un Contrat n'est pas jouer une carte.** Il n'est ni dans le deck, ni dans la main, ni dans la
   sauvegarde : il vit dans le registre du porteur, `ledger`, et l'écran le montre au bout de la main. Aucune
   relique, aucun passif, aucun compte ne répond. Refusé, c'est le porteur qui le signe, à la résolution
   de son intention.
6. **La dette est une perte de PV**, après le Feu et le Poison du héros, à travers l'Armure, dès le tour de
   la signature. **Tout finit avec le porteur** : sa Puissance vendue part par sa source.
7. **Une source peut nommer autre chose qu'une carte ou un passif** : `rage:`, `innocence:` et
   `contract:` suivis de leur origine. C'est elle qui permet de retirer ou de remplacer le bon statut.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2 | `lib/models/data/enemy_parts.dart`, `lib/models/fallen_enemy.dart` (`DividedEnemy`, `PartedEnemy`), `lib/models/combat_state.dart` (`divided`), `lib/game/systems/parts_rules.dart`, `lib/game/controllers/combat_controller.dart` (`opened`, `cleanDeadEnemies`) |
| 3, 4 | `lib/models/enemy_intent.dart`, `lib/models/data/fault_price.dart`, `lib/models/data/enemy_innocence.dart`, `lib/game/systems/fault_rules.dart` |
| 5, 6 | `lib/models/data/contract_data.dart`, `lib/models/contract_ledger.dart`, `lib/game/systems/contract_rules.dart`, `lib/game/controllers/combat_controller.dart` (`signContract`, `closeEnemyPhase`), `lib/game/controllers/run_controller.dart` (`strikeDebt`) |

Tests : `test/unit/parts_test.dart`, `test/unit/parts_data_test.dart`, `test/unit/faults_test.dart`,
`test/unit/faults_data_test.dart`, `test/unit/contracts_test.dart`, `test/unit/contracts_data_test.dart`.

### Conséquences

- **`CombatState.fallen` n'est plus qu'une vue de `divided`** : une règle qui vaut pour tout ennemi hors du
  plateau lit `divided`.
- **Tout ennemi peut porter ces mots, mais l'écran n'a été fait que pour un boss seul.** Un porteur de
  `parts` à côté d'un champion décale le plateau, que la révélation du champion interdit ; deux porteurs de
  Contrats, ou un porteur accompagné, posent leurs feuilles sur la barre d'un voisin. À traiter avant de
  donner ces clés à un ennemi ordinaire.
- **À juger par le propriétaire** : M84 à M90, dont M85, l'exception d'[ADR-150](ADR-150-aider-tous-les-autres.md).
- **Rien n'est réglé pour les actes 6 et suivants** (M90). Au banc, un combat ordinaire de l'acte 9 coûte
  26 % de PV de plus dans les Enfers que dans le Donjon.
- **Les valeurs des trois boss sont calculées**, jouées par un programme seulement. Tout signer coûte un peu
  plus de PV que tout refuser, à l'inverse du calcul de M79, contre environ un tour gagné ; un deck très
  défensif vide le Cerbère et le Marchand de leur danger
  ([compte rendu](../../docs/superpowers/reports/2026-12-23-biomes-vague-4-compte-rendu.md) §1).
- **Mourir de la dette se voit mal** : l'écran de défaite couvre le chiffre.
- Les règles : [`_rules/02-5-5`](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md). L'architecture :
  [`_patterns/05-16`](../_patterns/05-16-le-corps-la-balance-et-les-contrats.md).
