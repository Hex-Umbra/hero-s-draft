---
description: End of the enemy turn (biomes wave 3; M60, M68) — the hero's Fire then Poison strike at the end of the enemy phase, before armor resets, so leftover armor absorbs them; a single controller step (closeEnemyPhase) guarded by CombatState.phaseClosing, called by the scene and replayed by endEnemyTurn only if missed; regenerations, charge decay and relics stay at the start of the hero's turn
---

# ADR-148 — La Fin du Tour Ennemi : le Feu et le Poison du Héros avant que son Armure Retombe

### Statut

✅ Accepté — 2026-12-22 (P-12, les biomes ; décision du propriétaire **M60** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). **M68, l'ordre
exact, a été prise en continu, sur recommandation, et validée par le propriétaire le 2026-12-22**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_3_donjon_decisions_continu.md)). Vague 3 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), livrée avec
[ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md).

**Amende [ADR-117](ADR-117-les-charges-elementaires.md)** : le Feu du héros ne se résout plus au début de
son tour. **Complète [ADR-122](ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md)** : y mourir est une défaite,
sans pioche ni relèvement. Les deux ne changent que de Statut.

**Complété le 2026-12-23 par [ADR-149](ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md)** (vague 4 du chantier des biomes) : la dette des Contrats frappe juste après le Poison, à travers l'Armure.

### Contexte

Le Feu et le Poison du héros frappaient au début de son tour, juste après que son Armure était retombée à
0 : rien ne pouvait les arrêter. Le Gardien du gouffre pose du Feu à chaque coup reçu ; sans défense
possible, le frapper n'aurait été qu'une punition.

### Décision

1. **L'ordre** : actions des ennemis ; marques posées sur eux ; fermeture de la phase ; **Feu du héros, puis
   Poison** ; relèvement, éclosion et intentions ; puis le tour du héros, où l'Armure retombe, avec ses
   reliques et ses soins. Les marques passent avant, parce que les dégâts du joueur passent avant les siens
   (M51).
2. **L'Armure les absorbe**, hors de `takeDamage` : ni *Ferveur*, ni relique. *Bénédiction* ne convertit
   que l'Armure qui reste après eux.
3. **Un pas du contrôleur, joué une fois et une seule**, `closeEnemyPhase`, dans la phase ennemie. L'état
   retient qu'il est fait (`CombatState.phaseClosing`) : `endEnemyTurn` ne le joue que si la scène ne l'a
   pas fait. Il rend vrai s'il a frappé, pour que la scène marque un temps.
4. **Restent au début du tour** : les régénérations, le déclin des charges, un gel qui passe actif, les
   passifs et les reliques. Seul le Poison perd son point à la fin du tour ennemi.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 3 | `lib/game/controllers/combat/turn_phase_manager.dart` (`closeEnemyPhase`, `endEnemyTurn`), `lib/models/combat_state.dart` (`PhaseClosing`), `lib/game/heros_draft_game.dart` |
| 2, 4 | `lib/game/controllers/run_controller.dart` (`strikeOwnStatuses`, `startTurn`), `lib/game/controllers/combat/status_effect_processor.dart` |

Tests : `test/unit/enemy_phase_closing_test.dart`. Un banc jetable a comparé l'ancienne règle et la
neuve : sans Feu ni Poison, 6 059 combats sur 6 059 identiques ; avec, l'écart est exactement ce que
l'Armure a pris, 14 376 fois sur 14 376.

### Conséquences

- **Garder de l'Armure protège du Feu et du Poison.** Mesuré avec un deck de départ : l'Araignée venimeuse
  fait perdre 63 % de PV en moins à l'acte 1, le Slime de braise 50 % ; l'effet s'efface vers l'acte 5
  (2,5 % et 0,5 %). Aucune valeur n'a bougé.
- **Une relique qui donne de l'Armure au début du tour ne protège plus** du Feu ni du Poison de ce tour.
- **Un effet neuf qui frappe le héros sans venir d'un coup** se place dans ce pas, pas dans `startTurn`.
