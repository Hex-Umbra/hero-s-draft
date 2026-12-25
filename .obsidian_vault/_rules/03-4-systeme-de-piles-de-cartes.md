### 3.4. 🃏 Système de Piles de Cartes

Cinq piles logiques gérées par `DeckNotifier` :

```
[Master Deck]  ── Persistant entre combats. Source de vérité.
      │
      ▼ (startCombat: copie + shuffle, puis main d'ouverture)
[Draw Pile]  ──  Pioche: drawCards(amount, maxHandSize:)
      │    ▲               │
      │    │               ▼
      │    │            [Hand]  ──────►  [Discard Pile]  (playCard → si non-Power/non-Exhaust)
      │    │                                   │
      │    └── remélange automatique ◄─────────┘
      │        (uniquement si Draw Pile vide)
      │
      └──────────►  [Exhaust Pile]  (CardInstance.exhaustsOnPlay : Power, rune Spectral,
                                     ou isExhaust sans rune Persistant)
                      Retiré définitivement du combat en cours
```

> [!IMPORTANT]
> **Invariant de conservation.** À tout instant :
> `masterDeck.length == drawPile + hand + discardPile + exhaustPile`.
> Aucune carte ne se perd ni ne se duplique entre les piles. Cet invariant est asserté
> par `expectConservation()` dans chaque test du moteur de pioche.
> **Une exception, le temps d'un combat : la fosse** du Fossoyeur. Une carte enterrée n'est dans aucune
> pile ; `CombatState.pit` s'ajoute alors au compte. Elle revient en main, ou dans la défausse si la main est
> pleine ou si le boss meurt, et le Master Deck la garde toujours
> ([`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md)). **De même une carte volée** par la
> Tentatrice : elle est sur l'ennemi, `EnemyInstance.stolen`, puis revient dans la défausse
> ([`_rules/02-5-6`](02-5-6-les-mecanismes-des-boss-des-abysses.md)).

#### Les deux règles de la pioche

**1. Remélange à sec.** La défausse retourne dans la pioche **uniquement** lorsque
celle-ci est vide, y compris au milieu d'une pioche. Une carte « Piocher 3 » sur une
pioche d'une seule carte tire cette carte, remélange, puis tire les deux suivantes.
Il n'existe **aucun** appel manuel de remélange : la règle n'est pas optionnelle.

**2. Arrêt net sur main pleine.** Quand la main atteint la main maximale (**10** au départ d'une
run), la pioche s'interrompt immédiatement — **sans consommer de carte et sans déclencher de
remélange**. Une main pleine sur pioche vide ne gaspille donc pas un cycle de deck entier
pour ne rien donner au joueur.

L'ordre de ces deux tests d'arrêt compte : main pleine est évaluée **avant** pioche vide.

**La main maximale est une stat de run** depuis le lot E3 de P-43 (vague 3, fusionnée dans `main` le 2026-10-04 — [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md), qui
amende ADR-078 D3) : `RunState.maxHandSize`, sérialisée, vaut
`GameConstants.startingMaxHandSize` (**10**) au départ de chaque run ; seul le champ
« Main max » du menu de debug l'écrit — aucune relique ni récompense ne la modifie encore. Sur
`main`, c'est encore la constante `GameConstants.maxHandSize`.
**Les six chemins qui ajoutent une carte à la main la lisent**, tous par `_drawInto` : la
main d'ouverture et la pioche du tour (`TurnPhaseManager`), l'effet `draw` d'une carte et la
rune `quick` (`DrawEffectStrategy`), *Frénésie* (`FrenzyPassive`) et le menu de debug
(`DebugActions.drawCards`) ; `test/unit/hand_size_bound_test.dart` en garde chacun, sur une
main à 7.

#### Combien de cartes, et quand

| Moment | Nombre | Source |
|:---|:---|:---|
| Main d'ouverture d'un combat | `RunState.cardsPerTurn` | `TurnPhaseManager.startPlayerCombat()` |
| Début de chaque tour joueur | `RunState.cardsPerTurn` | `TurnPhaseManager.startPlayerTurn()` |
| Effet de carte (`draw`) ou rune `quick` | valeur de l'effet ; `quick` : 1 par niveau, plafonnée au niveau 1 — au niveau 2 si *Transcendance* a relevé son plafond (vague 3, [`_rules/03-8`](03-8-systeme-de-forge-forge-de-fusion.md)) | `DrawEffectStrategy`, pour l'une comme pour l'autre : la pioche de `quick` est un effet que la rune ajoute, résolu avant ceux de la carte par la même stratégie — [ADR-105](../_adr/ADR-105-moteur-de-runes-data-driven.md) |

`cardsPerTurn` vaut **5** par défaut et se modifie par relique — voir
[03-5-systeme-de-reliques.md](03-5-systeme-de-reliques.md), `scholars_satchel`.
Le tour 1 et le tour N+1 empruntent le même code : il n'y a plus de chemin d'ouverture
distinct.

#### Observabilité

`DeckState.reshuffleCount` compte les remélanges depuis le début du combat. Il est remis
à 0 par `startCombat()`, sérialisé, et vaut 0 sur toute sauvegarde antérieure au chantier.
L'écran de combat l'observe pour afficher la notification « Défausse remélangée ».

Conception complète — [ADR-078](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md),
dont la D3 est amendée par [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md).
