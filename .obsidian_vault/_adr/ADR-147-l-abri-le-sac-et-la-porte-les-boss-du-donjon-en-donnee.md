---
description: Dungeon boss mechanisms carried by data (biomes wave 3; M56 to M59, M61, M62, M64 to M67, M72) — shelter (an announced intent makes its bearer immune to all damage until the end of its turn), the sack (loot is the single counter - perCoin weighs in blows, burst_sack returns half, death returns all), cutsIntent (a phase whose opening replaces the announced intent, only before enemies act), perPhase riposte dose, fixed effects outside the scale, and pieces (separate art layers shown by phase, shelter or loot)
---

# ADR-147 — L'Abri, le Sac et la Porte : les Boss du Donjon en Donnée

### Statut

✅ Accepté — 2026-12-22 (P-12, les biomes ; décisions du propriétaire **M56 à M59, M61 et M62** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 3 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), le Donjon ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
**M64 à M67 et M72 ont été prises en continu, sur recommandation, et validées par le propriétaire le
2026-12-22** ([décisions](../../docs/chantiers/chantier_biomes/spec/vague_3_donjon_decisions_continu.md)).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_3_donjon_lourd_spec.md), lourd (E1 à E31,
§2 ; options écartées, §6). Livrée avec [ADR-148](ADR-148-la-fin-du-tour-ennemi.md).

**Complète [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md)** (même règle : un
mécanisme est une donnée), **[ADR-124](ADR-124-le-langage-des-intentions.md)** (`shelter`, `perCoin`,
`fixed`, `burst_sack`), **[ADR-127](ADR-127-les-mecanismes-du-tier-1.md)** (le trait `sack`, la riposte
`perPhase`) **et [ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (`cutsIntent`). Les quatre ne changent que
de Statut.

**Complété le 2026-12-28 par [ADR-155](ADR-155-le-boss-final-en-donnee.md)** (vague 6 du chantier des biomes) : l'abri vient aussi d'un trait, `guarded`, tant qu'un autre ennemi vit.

### Contexte

La Bête ne se touche que cage ouverte, le Pillard rend en pleine figure l'or qu'il vole, le Gardien brûle
qui le frappe. Trois règles acquises y résistaient : l'or d'un voleur est perdu à sa mort (B57),
l'intention annoncée se joue toujours (B171, B189), et chaque valeur d'un ennemi grandit avec l'acte.

### Décision

1. **L'abri est une clé d'intention, `shelter`, sans état à retenir.** Un ennemi est à l'abri tant que son
   intention annoncée la porte, donc jusqu'au tirage suivant. **Aucun dégât, d'aucune source**, ne
   l'atteint ; tout le reste se pose. Un coup arrêté compte comme porté : ses statuts et son ricochet
   partent.
2. **Le sac n'a pas de compteur à lui.** L'or volé, `loot`, existait : le trait `sack` dit seulement qu'il
   revient au héros. `perCoin` le lit à chaque instant et n'est jamais mis à l'échelle ; `burst_sack` rend
   la moitié après le coup ; la mort rend tout. Sans le trait, B57 tient.
3. **`cutsIntent`, l'exception à B171 et B189.** Une phase qui le porte remplace l'intention annoncée par
   la première de son `opening`. **Seulement avant que les ennemis agissent** : ensuite, la règle
   ordinaire vaut. L'ouverture s'annonce ainsi toujours une fois, et une seule.
4. **La riposte peut dire sa dose par phase**, `perPhase`. Le coup qui ouvre une phase prend **l'ancienne**,
   celle que l'écran montrait.
5. **`fixed` sort un effet de l'échelle**, à tout acte : le Feu du Gardien, la Puissance des Barreaux.
6. **Les pièces de décor sont une donnée, `pieces`** : une image, devant ou derrière, et ses conditions
   (phase, abri, or). Une règle pure dit lesquelles se montrent. Elles ne comptent ni dans l'arc ni dans le
   contour.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `lib/models/enemy_intent.dart` (`shelter`), `lib/models/enemy_instance.dart` (`isSheltered`), `lib/models/entity_stats.dart` (`shelteredHits`), `lib/game/services/effects/strategies.dart` |
| 2 | `lib/models/enemy_trait.dart` (`SackTrait`), `lib/game/systems/sack_rules.dart`, `lib/game/services/enemy_effects/enemy_effect_strategies.dart` |
| 3 | `lib/models/data/enemy_phase_data.dart` (`cutsIntent`), `lib/game/systems/phase_rules.dart` (`settle`), `lib/game/controllers/combat_controller.dart` |
| 4, 5 | `lib/models/enemy_trait.dart` (`RiposteTrait`), `lib/models/enemy_intent.dart` (`fixed`) |
| 6 | `lib/models/data/enemy_piece.dart`, `lib/game/systems/piece_rules.dart`, `lib/game/components/visual_effects/piece_stack.dart`, `lib/game/components/visual_effects/sack_throw.dart` |

Tests : `test/unit/shelter_test.dart`, `test/unit/sack_test.dart`, `test/unit/phase_cut_test.dart`,
`test/unit/riposte_per_phase_test.dart`, `test/unit/enemy_pieces_test.dart`.

### Conséquences

- **Les boss des Enfers et des Abysses disposent de ces mots**, un ennemi ordinaire aussi. Le chargement
  refuse les combinaisons sans issue : une liste où tout est à l'abri, une coupe sans `opening`.
- **Tout dégât neuf fait à un ennemi doit demander l'abri** : il se passe en paramètre à `takeDamage`, qui
  ne le devine pas.
- **Le Fouet du Gardien part à la dose annoncée** : sur un cran ouvert en plein tour, un point de Feu de
  moins que le script qui a calculé ses valeurs. Il est donc un peu plus doux que mesuré.
- **Ouvert** : aucune valeur des trois boss n'a été jouée pour sa difficulté ; la cage et le puits suivent
  l'élan de leur porteur, à juger en jeu.
- Les règles : [`_rules/02-5-4`](../_rules/02-5-4-les-mecanismes-des-boss-du-donjon.md). L'architecture :
  [`_patterns/05-15`](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md).
