# Vague 3 des biomes — `0.7.3` — le Donjon — compte rendu

**Branche** : `feat/v0.7.3-donjon` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M52 à M63 ; M64 à M72, nées de cette vague) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S6, S7](../../chantiers/chantier_biomes/spec/vague_3_donjon_lourd_spec.md) · **Fiche** : [vague 3](../../chantiers/chantier_biomes/vague_3_donjon.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6), **en continu** (P12) : aucun arrêt avant la porte de sortie

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-22-biomes-vague-3-tests-manuels.md), le parcours court en premier) :
1. **Les neuf décisions prises sans toi**, M64 à M72 (§2.1). La plus lourde à renverser est M68, l'ordre de la fin du tour ennemi, qui vaut pour tout le jeu.
2. **La difficulté des trois boss, jouée pour de vrai.** Leurs valeurs sont calculées pour un héros moyen ; les essais trichaient par le menu de debug.
3. **Le son et Windows** : seul le build web a été lancé, sans l'écouter.

**À juger, vu au jeu lancé** : les dix points de la partie « À juger » du cahier. La vague s'est faite sans maquette.

**À savoir** : pendant que la cage est fermée, le Feu posé sur la Bête ne la blesse pas, mais il explose quand même sur ses voisins. C'est la règle ordinaire du Feu ; M64 ne le disait pas.

**Où se règlent les combats**, sans toucher au code : `assets/data/enemies/<boss>/enemy.json`.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/shelter_test.dart test/unit/sack_test.dart test/unit/phase_cut_test.dart test/unit/riposte_per_phase_test.dart test/unit/enemy_phase_closing_test.dart test/unit/enemy_gaze_test.dart test/unit/enemy_pieces_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| 1 — la fin du tour ennemi et les règles des trois boss, sans écran | `94e4080a..164d13d5` | 2 618 → 2 699 | combats comparés à la `0.7.2` : 6 059 sans Feu ni Poison sur le héros, tous identiques ; 14 376 avec, l'écart est exactement ce que l'Armure a pris |
| 2 — le regard, les pièces de décor, le lancer du sac, l'entrée du Donjon | `b4ce7a0a..8f9b5c22` | 2 699 → 2 727 | les trois boss et trois des quatre créatures joués à l'acte 3 sur un build web, chiffres relevés un par un ; écran large et 1000 × 460 |

Version visée `0.7.3`, base `34573051` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.353.

Le jeu compte 54 ennemis et 3 lieux. Créatures par tier, du 1 au 5 : Forêt 7, 5, 3, 3, 3 ; Cimetière 5, 3, 3, 2, 2 ; Donjon 4, 3, 3, 2, 2.

**L'effet de M60 sur les ennemis à Feu et à Poison** (E30), en PV perdus par le héros aux actes 1, 3 et 5 : Araignée venimeuse − 63, − 37 et − 2,5 % ; Slime de braise − 50, − 14 et − 0,5 % ; Mère des araignées − 7 % à l'acte 1 ; les autres, moins de 3 %. Aucune valeur n'a bougé, comme M60 le demande.

## 2. Les arbitrages

ADR nés de la vague : [ADR-147](../../../.obsidian_vault/_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md), l'abri, le sac et la porte portés par la donnée, et [ADR-148](../../../.obsidian_vault/_adr/ADR-148-la-fin-du-tour-ennemi.md), la fin du tour ennemi. Les choix E1 à E31 sont au fichier de lot.

### 2.1. Pris en continu, sur recommandation : à juger par le propriétaire

Chacun est expliqué, avec ses autres options et ce qu'il coûte à renverser, au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_3_donjon_decisions_continu.md).

| Décision | En une ligne |
|:---|:---|
| **M64** — l'abri | Cage fermée, aucun dégât d'aucune source ; ce que la carte pose d'autre se pose |
| **M65** — le sac | 0,5 dégât par pièce au Larcin, 1 au lancer ; il crève même si l'Armure a tout pris, et la moitié revient |
| **M66** — la phase qui coupe | L'annonce coupée est perdue ; gelé au moment du lancer, le Pillard garde son sac |
| **M67** — la riposte du Gardien | Le coup qui ouvre un cran prend l'ancienne dose, celle que l'écran montrait |
| **M68** — la fin du tour ennemi | Actions, marques, Feu puis Poison du héros, et seulement alors l'Armure retombe |
| **M69** — les quatre créatures | Leurs valeurs ; un seul Forçat à la fois près du Geôlier, qui ne sort pas à l'acte 3 |
| **M70** — les mots | Noms, coups, états et cris, en français et en anglais |
| **M71** — les orientations | Dix sprites de côté ; de face, le Bourreau et l'Ogre compris, on ne se retourne pas |
| **M72** — les pièces à l'écran | Cage, sac et puits : leurs places, leurs seuils, le vol du sac |

### 2.2. À l'implémentation

**Aucune décision de classe P ou D n'a manqué au lot.** Choix de détail, de classe T :

| Tâche | Choix | Coût s'il est faux |
|:---|:---|:---|
| 1 | Feu et Poison reçus ensemble s'affichent en un seul nombre rouge | un affichage à séparer |
| 2 | Un enterrement coupé par une phase libère la carte marquée. Aucun boss livré n'a les deux | une ligne |
| 3 | Une esquive se tire avant l'abri ; le 🔒 est toujours la première pastille | une condition |
| 3 | Refus au chargement : un cycle fait seulement d'intentions à l'abri, et une ouverture sous condition | un refus à retirer |
| 4 | Un porteur de sac dévoré ou invoqué rend l'or aussi. Aucun cas livré | une condition |
| 4 | Le total annoncé ne descend jamais sous le coup de base | une borne |
| 6 | Un ennemi qui arrive au centre garde son dernier regard | une ligne |
| 7 | Le sac vole en 450 ms et crève à côté du héros ; une pièce qui tombe descend de 46 px en 0,4 s. *À juger* | des constantes |
| 7 | Les pièces ne prennent ni la teinte du coup, ni le givre. *À juger* | un filtre à étendre |
| 7 | Le puits et la cage avancent avec le boss et rapetissent avec lui à sa mort. *À juger* | un parent à changer |
| 7 | « Gagner le combat », au menu de debug, ne rend pas l'or du sac | un appel |
| Revue d'ensemble | 0 bloquant, 0 moyen, 5 mineurs. Deux corrigés (`8f9b5c22`), dont la fiche, qui montrait la riposte de la phase en cours pour la suivante ; les trois autres sont ici ou en §4 | aucun |

## 3. Les tests manuels

[Le cahier](2026-12-22-biomes-vague-3-tests-manuels.md) : un parcours court de dix étapes, 25 étapes par sujet, dix points à juger. Validé en bloc par le propriétaire le 22/12 (mécaniques, boss, créatures) ; reste le nouveau décor du Donjon, à voir en jeu. **Jamais essayés par un agent** (🆕) : le Pillard sans or à voler, l'Armure contre le Poison à l'acte 1, le Geôlier et son coup, le regard au Cimetière, l'élite de l'acte 8, un boss sans tricher, le son, Windows, l'acte 3 en anglais.

## 4. Trouvé périmé, et pour la file

- **`CLAUDE.md`** : l'arbre des données ne citait ni les images de phase, ni les pièces de décor, ni le sac ; complété le 22/12 avec l'accord du propriétaire. Restent à valider les deux phrases que la vague 2 avait signalées (compte rendu, §4).
- **Le journal du chantier disait la CI verte à la fusion de la vague 2** : elle était rouge, par un test au critique non neutralisé (`collapse_test`), corrigé par `c3f20c8f` ; `main` est verte depuis. Le fait exact est dans `progress.md`.
- **Pour la file, antérieur à la vague** : quitter un combat pendant le tour ennemi n'arrête pas la phase en cours (`heros_draft_game.dart:1390`).
- **Toujours en file depuis la vague 2** : le téléphone tenu debout, et la carte qui redemande sa musique.
- **Pour les vagues 4 et 5** : la Forêt est au minimum de M39 aux tiers 3 à 5 ; les Enfers ne peuvent plus que partager ses créatures.

## 5. Les leçons

1. **Le continu a tenu parce que les boss étaient cadrés.** M52 à M63 répondaient déjà au fond ; les neuf décisions prises seul portent sur des bords et des mots.
2. **Un banc de comparaison vaut mieux qu'une relecture pour une règle de tour.** M60 touche tous les combats ; 20 435 combats rejoués ont montré l'écart exact.
3. **L'amendement à P10 a payé.** Jouer les étapes enchaînées a corrigé plusieurs étapes du cahier que la lecture du code laissait passer, dont le Feu qui explose sur les voisins de la Bête.
4. **Le continu sans maquette déplace le jugement, il ne le supprime pas** : dix points visuels attendent le propriétaire, au lieu d'un arrêt.

## 6. Les statistiques de la session

**Mesuré le 22/12/2026 à 02:16**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (les deux questions d'ouverture) · durée : 3 h 05 de bout en bout (23:11 → 02:16) · tours de spec : 1 · tours de plan : 0
Prix lus le 22/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.6 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0707 $ (BCE, 21/12/2026) · suppléments : aucun

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 06 | — | 2 h 22 | — | 1 h 42 | 4 h 10 |
| Agents — Opus / Sonnet | 1 / 0 | — | 9 / 0 | — | Opus 5.6 | 11 / 0 |
| Appels au modèle | 14 | — | 201 | — | 197 | 412 |
| Jetons traités, dont hors cache | 2,76 M, dont 0,54 M | — | 46,96 M, dont 3,45 M | — | 52,86 M, dont 2,24 M | 102,58 M, dont 6,23 M |
| Sortie (minimum) | 36 504 | — | 367 180 | — | 216 742 | 620 426 |
| Coût API — $ / € | 3,68 / 3,44 | — | 31,47 / 29,39 | — | 30,64 / 28,62 | **65,79 / 61,45** |

Les colonnes : *Spec*, le vérificateur du fichier de lot ; *Implémentation*, les tâches 1 à 7 et les revues ; *Orchestrateur*, tout le reste : le fichier de lot, l'entrée du Donjon, les essais au jeu lancé, la note de version, la mémoire et ce compte rendu. Le total compte l'orchestrateur parmi les agents. La vague 2 avait coûté 130,62 $.
