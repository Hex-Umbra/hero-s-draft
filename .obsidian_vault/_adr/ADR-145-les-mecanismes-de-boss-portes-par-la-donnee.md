---
description: Boss mechanisms carried by data (biomes wave 2; M41 to M44, M46, M49; C1 to C47) — three reusable pieces of the enemy vocabulary instead of one class per boss - bury / perBuried / unearth (a marked card leaves the five piles for a pit that lives in CombatState and is never saved), toll (a trait that strikes during the player's turn after N cards), collapse (an enemy at 0 HP leaves the board without being defeated, replaced by intent-less summonedOnly pieces, and rises weaker); keepStep keeps the cycle step across a phase; one order after a card (mark released, passives, relics, deaths and collapses, unearthing, toll) and one at the end of the enemy phase (victory before rising); canPlay refuses a blow at an enemy already gone; a dead hero no longer plays; the screen shows only the shown state and the reward waits for the last blow
---

# ADR-145 — Les Mécanismes de Boss Portés par la Donnée

### Statut

✅ Accepté — 2026-12-20 (P-12, les biomes ; décisions du propriétaire **M41 à M44, M46 et M49** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 2 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), le Cimetière ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md), lourd (C1 à
C47, §2 ; options écartées, §6). Livrée avec [ADR-146](ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md).

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** (l'effet `bury`, le champ `perBuried`),
**[ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (les traits `unearth` et `toll`),
**[ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (`keepStep`) **et [ADR-140](ADR-140-les-boss.md)**
(`collapse`, la récompense retenue). Les quatre ne changent que de Statut.

**Complété le 2026-12-22 par [ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)** (vague 3 du chantier des biomes) : les boss du Donjon ajoutent l'abri, le sac, la phase qui coupe et les pièces de décor, par le même chemin.

**Complété le 2026-12-23 par [ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md)** (vague 4 du chantier des biomes) : l'ennemi tombé en pièces et l'ennemi en parties partagent `CombatState.divided`, dont `fallen` est une vue ; une faute se compte entre les morts et le déterrement ; la récompense retenue vaut aussi pour `parts`.

**Complété le 2026-12-26 par [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md)** (vague 5 du chantier des biomes) : les boss des Abysses suivent le même chemin ; une carte volée vit sur son voleur, non dans la fosse.

### Contexte

Les trois boss de la Forêt se disaient avec des intentions, des phases et des petits. Ceux du Cimetière
touchent à ce que le moteur tenait pour acquis : une carte quitte la main du fait d'un ennemi, un coup
part pendant le tour du joueur, un ennemi à 0 PV n'est pas vaincu. Neuf autres boss suivent (vagues 3 à
5), et la règle du projet est qu'un contenu s'ajoute sans code.

### Décision

1. **Trois mécanismes, aucun boss nommé dans le code.** Chacun est une donnée d'`enemy.json`, ouverte à
   tout ennemi, dite par des mots qui ne supposent pas son porteur (« pièces », pas « os ») :
   - **l'enterrement** — l'effet `bury` (avec sa limite), le champ `perBuried` d'un coup, le trait `unearth` ;
   - **le glas** — le trait `toll`, un seuil par phase et ses effets ;
   - **la chute** — le bloc `collapse`, ses pièces et ce que chacune coûte une fois brisée.
   Une classe par boss n'aurait rien laissé aux neuf suivants.

2. **La fosse est un état du combat, une seule, hors du deck.** Elle vit dans `CombatState`, à côté des cinq
   piles, jamais dans la sauvegarde : le deck complet de la run n'est pas touché, une partie reprise le
   retrouve entier. La marque s'annonce avec l'intention, pour que le joueur ait un tour pour répondre.

3. **Le glas frappe pendant le tour du joueur, et c'est un coup d'ennemi ordinaire.** Il passe par
   `castEffects`, le chemin d'une intention : même calcul, mêmes réactions. Il tombe **une fois la carte
   finie**, au seuil affiché avant elle : ce que le joueur lisait est ce qui vaut.

4. **Tomber n'est pas mourir.** Un ennemi qui tombe quitte `enemies` sans passer par `defeatedEnemies` : ni
   XP, ni or, ni relique, ni passif de mort. Ses pièces prennent sa place. Le combat n'est gagné que si le
   plateau **et** la liste des tombés sont vides. Toutes ses pièces brisées, il est vaincu, une seule fois.

5. **Une pièce ne dit pas ses intentions** : elle n'agit jamais. Le registre n'admet une espèce sans
   `intents` que `summonedOnly` et nommée par un `collapse`.

6. **Un seul ordre après une carte**, pour une carte comme pour une signature : la marque d'une carte partie
   tombe ; les passifs ; les reliques ; les morts et les chutes ; le déterrement ; le glas. Le déterrement
   suit les morts parce qu'un passif peut être le coup qui l'atteint ; le glas est dernier parce qu'il
   répond à la carte entière, Armure comprise.

7. **Un seul ordre à la fin de la phase ennemie** : les coups différés, la fermeture de la phase, puis le
   relèvement, l'éclosion, l'Armure des côtes et le retour des cloches, enfin les intentions. **La victoire
   passe avant le relèvement** : une pièce brisée par un coup différé compte.

8. **Un coup se refuse si sa cible n'est plus là.** `CombatController.canPlay` joint le coût et la cible ;
   l'écran, la carte et la signature le lisent. Une chute retire un ennemi au milieu d'un tour : sans cela,
   la carte se payait dans le vide. Un héros mort pendant son propre tour ne joue plus.

9. **`keepStep`** : une phase peut garder le pas du cycle. Elle change alors la force des coups sans briser
   le rythme que le joueur a appris. Faux par défaut.

10. **L'écran ne montre que l'état montré**, celui que l'impact a atteint, et jamais l'état du contrôleur,
    en avance d'une animation. La récompense d'un ennemi tombé en pièces attend l'impact, puis 1,2 s.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 5 | `lib/models/data/enemy_collapse.dart`, `lib/models/enemy_trait.dart` (`UnearthTrait`, `TollTrait`), `lib/services/game_data_service.dart` (`_withPieces`), `assets/data/enemies/fossoyeur/enemy.json`, `assets/data/enemies/sonneur_glas/enemy.json`, `assets/data/enemies/roi_exhume/enemy.json` |
| 2 | `lib/models/grave_pit.dart`, `lib/game/systems/pit_rules.dart`, `lib/game/controllers/deck_controller.dart` (`takeCard`, `returnCard`) |
| 3, 6, 8 | `lib/models/toll_bell.dart`, `lib/game/controllers/combat_controller.dart` (`canPlay`, `_afterCardPlayed`, `_ringBells`), `lib/game/systems/player_agency.dart` |
| 4, 7 | `lib/models/fallen_enemy.dart`, `lib/game/systems/collapse_rules.dart`, `lib/game/controllers/combat/turn_phase_manager.dart` (`endEnemyTurn`) |
| 9 | `lib/game/systems/phase_rules.dart` (`_stepAfter`) |
| 10 | `lib/game/systems/victory_hold.dart`, `lib/game/components/entities/grave_pit_board.dart`, `lib/game/components/entities/toll_counter.dart`, `lib/game/components/entities/bone_card.dart` |

Tests : `test/unit/pit_test.dart`, `test/unit/toll_test.dart`, `test/unit/collapse_test.dart`,
`test/unit/victory_hold_test.dart`, `test/unit/boss_mechanisms_data_test.dart`.

### Conséquences

- **Un boss des vagues suivantes reprend ces mots sans code**, ou en ajoute un au même endroit : une
  donnée validée au chargement, une règle pure sous `lib/game/systems/`, une place dans l'ordre du point 6
  ou du point 7.
- **Une carte peut être hors des cinq piles pendant un combat.** Tout compte du deck fait en combat doit
  ajouter la fosse.
- **« Plateau vide » ne veut plus dire « combat gagné ».** Le jeu Flame lit la fin du combat dans l'état,
  par `isCombatEnded`, et non plus dans ses propres cartes.
- **Une seule fosse par combat**, celle du premier porteur : deux enterreurs la partageraient.
- **Ouvert** : un héros tué par une riposte au coup même qui gagne le combat garde aujourd'hui sa
  récompense, à 0 PV ; la règle est au propriétaire. Aucune valeur des trois boss n'a encore été jouée.
- Les règles : [`_rules/02-5-3`](../_rules/02-5-3-les-mecanismes-des-boss-du-cimetiere.md). L'architecture :
  [`_patterns/05-14`](../_patterns/05-14-la-fosse-la-cloche-et-la-chute.md).
