---
description: Abyss boss mechanisms carried by data (biomes wave 5; M95 to M99, M104 to M106) — share (each phase's percentage of a boss's written values, frozen when the intent is announced), one shared table turning a hero card into a gesture (blow, armor, might), the mirror trait (reflect, last cards of the turn), the theft trait (steal_card, betray, the card kept out of the piles), the seduction trait (a chance derived from phase charges, a play refused or turned on the hero), the crossing trait (a boat, a landing, a mana fare), and a single function ending the hero's turn so that the fare is taken before the mana reserve and the relics
---

# ADR-151 — Les Cartes du Héros Retournées : les Boss des Abysses en Donnée

### Statut

✅ Accepté — 2026-12-26 (P-12, les biomes ; décisions du propriétaire **M95 à M99** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 5 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), les Abysses ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
**M104 à M106 ont été prises en continu, sur recommandation, et validées par le propriétaire le 2026-12-26**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md)).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_lourd_spec.md), lourd (V1 à V32).
Livrée avec [ADR-152](ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md) et
[ADR-153](ADR-153-chaque-biome-a-son-lieu.md).

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** (`reflect`, `steal_card`, `betray`),
**[ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (quatre traits), **[ADR-131](ADR-131-les-phases-d-un-ennemi.md)**
(`share`), **[ADR-140](ADR-140-les-boss.md)** (les paliers), **[ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)**
(le même chemin) **et [ADR-116](ADR-116-canalisation-une-banque-de-mana.md)** (l'obole passe avant la
réserve). Les six ne changent que de Statut.

### Contexte

Le Reflet rejoue les cartes du héros, la Tentatrice en vole une et retourne ses attaques, le Passeur lui
prend du mana. Tous trois durcissent en trois paliers. Le moteur ne savait ni traduire une carte en coup
d'ennemi, ni refuser une carte légale, ni toucher au mana en fin de tour. La fin du tour du héros était
enchaînée par l'écran, dans un ordre qu'aucune règle ne garantissait.

### Décision

1. **`share`, la part d'un palier.** Un pourcentage à la racine et par phase, 100 par défaut. Il multiplie
   les effets des familles PV et attaque avant leur seul arrondi ; ni une durée, ni une valeur `fixed`,
   ni les PV max. **La part est figée à l'annonce** : un palier franchi ne vaut qu'au tirage suivant.
2. **Un seul point fige une annonce**, `EnemyInstance.announcing` : part, gestes, barque et cible.
3. **Une carte devient un geste par une seule table**, lue par le Reflet et la Tentatrice : elle blesse, un
   coup ; elle protège ou soigne, de l'Armure ; toute autre, de la Puissance.
4. **Le reflet n'est pas écrit, il se déduit.** L'intention `reflect` ne porte aucune valeur : l'intention
   effective se calcule des cartes retenues, et tout l'écran la lit comme une intention ordinaire.
5. **Une carte volée quitte les piles sans quitter le deck.** Elle vit sur son voleur. Une seule fonction la
   rend, après la Trahison, à sa mort ou à son départ. La carte visée est la dernière jouée ce tour qui
   soit dans la défausse au moment du vol (M104).
6. **La Séduction n'est pas un statut stocké** : la chance se déduit de la phase de son porteur. Le tirage
   passe **avant toute écriture**. Refusée, la carte n'a pas été jouée ; retournée, elle l'a été, et
   chaque ennemi compte comme manqué (M105).
7. **La traversée a deux intentions** : la rame, écrite, et la rive, portée par le trait. L'obole payée remplace la rive
   annoncée par la rame.
8. **Le tour du héros finit en une fonction**, `TurnPhaseManager.endPlayerTurn` : l'obole, puis passifs et
   reliques, puis la défausse. L'écran l'appelle, il n'enchaîne plus rien (M106).

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2 | `lib/models/data/enemy_data.dart` (`shareAt`), `lib/models/data/enemy_phase_data.dart` (`readShare`), `lib/models/enemy_instance.dart` (`intentShare`, `announcing`) |
| 3, 4 | `lib/models/data/gesture_table.dart`, `lib/game/systems/mirror_rules.dart`, `lib/models/enemy_instance.dart` (`effectiveIntent`) |
| 5 | `lib/models/stolen_card.dart`, `lib/game/systems/theft_rules.dart`, `lib/game/controllers/combat_controller.dart` (`stealCard`, `returnStolenCards`) |
| 6 | `lib/models/seduced_play.dart`, `lib/game/systems/seduction_rules.dart`, `lib/game/controllers/combat_controller.dart` (`_drawSeduction`, `_turnOnHero`), `lib/game/controllers/deck_controller.dart` (`discardRefused`) |
| 7, 8 | `lib/models/ferry_boat.dart`, `lib/game/systems/crossing_rules.dart`, `lib/game/controllers/combat/turn_phase_manager.dart` (`endPlayerTurn`), `lib/game/systems/mana_reserve.dart` |

Tests : `test/unit/phase_share_test.dart`, `test/unit/mirror_test.dart`, `test/unit/theft_test.dart`,
`test/unit/seduction_test.dart`, `test/unit/crossing_test.dart`.

### Conséquences

- **Le Reflet et le Passeur sont plus doux que les autres boss** face à un joueur automatique : 9 et 5 % des
  PV perdus à l'acte 5, contre 16 à 51 % ailleurs ; 1 et 3 % à l'acte 10. Il lit
  parfaitement les intentions, une personne perdra sans doute plus : les valeurs restent celles de M99, au
  propriétaire de trancher
  ([mesures](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md)).
- **À juger par le propriétaire** : M104 à M106.
- **Toute fin de tour du héros passe par `endPlayerTurn`** : un effet neuf y prend sa place, jamais dans
  l'écran.
- **Un effet neuf de carte doit dire son geste** : sans rien écrire, il tombe dans la Puissance.
- **Une annonce qui retient quelque chose le fige dans `announcing`**, et nulle part ailleurs.
- Les règles : [`_rules/02-5-6`](../_rules/02-5-6-les-mecanismes-des-boss-des-abysses.md). L'architecture :
  [`_patterns/05-17`](../_patterns/05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md).
