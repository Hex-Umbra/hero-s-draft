# P-05 vague 4, partie 2 — les ennemis du tier 1 — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** les sept ennemis neufs du tier 1 et le Gobelin voleur entrent en jeu sur le moteur que la partie 1 a laissé — leurs dossiers, leurs données, leurs neuf sprites exportés (le Slime et le Gobelin redessinés remplaçant les leurs) — sans une ligne de `lib/`.

**Architecture :** la partie 2 n'écrit que des données et ce qui en dépend (spec §10). Le contrôle des sprites livrés s'amende d'abord (A19), puis les neuf sprites s'exportent par `art_src/tools/export_jeu.py` et se relisent dans l'arc par `art_src/tools/creature_arc.py` ; le Gobelin gagne son larcin, puis les sept `enemy.json` entrent, et les tests des vrais assets suivent : comptes en dur, valeurs de §4.6, règle de B130, filet du Gobelin, parcours des ripostes livrées.

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test` ; Python 3.14 et Aseprite (batch) pour l'export, Pillow pour les contrôles.

**Spec :** `docs/superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design.md`, en entier — **découpage §10 (partie 2)**, données §4.6 et §4.7, tests §9, livraison §11, arbitrages A1 à A22 (A3, A18, A19 surtout), « Pour le Review Focus du plan » ; ses vérifications (arbitrages O1 à O7, O6 pour `_spriteFaults`). Le code est celui de la partie 1 : `docs/superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-1.md`, commits `21a862bf..f0be2792`. **Ne rouvrir aucun arbitrage.**

Branche : `feat/v0.6.4-bestiaire-tier-1`, sans en créer, un commit par tâche. Base de tests : **2279** à `db1c034c` (chiffre de l'orchestrateur et du compte rendu §1, non relancé à l'écriture). Toute référence `fichier:ligne` est lue le 01/12 sur `db1c034c`. **Le commit de départ** : `BASE=db1c034c` ; les commits de documentation de l'orchestrateur entre lui et la Task 1 ne touchent aucun des chemins que les contrôles lisent (`assets`, `lib`, `test`, `pubspec.yaml`, `site`, `art_src`). S'il en allait autrement, `BASE=$(git log --format=%H -1 --grep 'les tolerances des sprites d ennemis')^`. Une variable ne passe pas d'un appel de shell à l'autre : chaque commande qui lit `$BASE` commence par `BASE=db1c034c;`.

**Ordre d'exécution : 1 → 2 → 3 → 4 → 5**, strictement.

| Après la tâche | 1 | 2 | 3 | 4 | 5 |
|:---|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 3 | 0 | 0 | 2 | 0 |
| `flutter test` | 2282 | 2282 | 2282 | 2284 | 2284 |

Aucun test n'est retiré. Réécrits sans changer le compte : 1 à la Task 1, 6 à la Task 3, 7 à la Task 4 (nommés).

---

## Contraintes globales

Elles valent pour chaque tâche :

- `dart analyze` doit rendre `No issues found!` et `flutter test` être entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- Jamais `dart format` ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (`git add` par chemin, jamais `git add -A`), les restaurer par `git restore` s'ils apparaissent modifiés ; `pubspec.lock` ne s'indexe pas non plus.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit (aucune n'est prévue en partie 2).
- Après une suppression, un remplacement ou un ajout sous `assets/` : supprimer `build/unit_test_assets` avant de croire un test des vrais assets, rouge ou vert (Tasks 2 et 4).
- Tout texte joueur d'un JSON porte `_fr` et `_en` ; un id est le nom de son fichier — pour un ennemi, de son dossier —, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart`.
- Les trois couches de `CLAUDE.md` ne se mélangent pas ; pas de code sans lecteur, pas de code mort.
- Tests : calculs, données, contrôleurs seulement (ADR-113), aucun test de widget.
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/`.
- **(propre à la partie 2)** Aucun fichier sous `art_src/` n'est modifié ni créé : l'export et le contrôle dans l'arc ne font que lire les neuf `.aseprite` de `art_src/sprites/*/tier_1/`, et leur dossier de travail est déplacé hors d'`art_src/` par `ART_WORK` (Task 2). Aucun `.aseprite` n'est retouché ; un sprite qui ne va pas remonte au propriétaire.
- **(propre à la partie 2)** Aucun fichier de `lib/` ne change. `test/unit/enemy_phase_characterization_test.dart` ne change que sur les lignes de lecture du Gobelin (Task 3). Le catalogue des ennemis et `docs/ROADMAP.md` ne se touchent pas (l'orchestrateur, en 3.8 ; arbitrage O5).

## Review Focus

Les cinq modes d'échec que la spec implique pour la partie 2 et qu'aucun test ne garde encore — ceux que la partie 1 a renvoyés ici (compte rendu §4 ; spec, « Pour le Review Focus du plan ») ; chacun a son test dans la tâche nommée.

1. **Les héros perdent leur règle stricte** : `_spriteFaults` gagne deux tolérances ; un défaut changé, ou l'appel des héros (`referential_integrity_test.dart:601`) qui les reçoit, laisserait passer une ombre vide ou un pied sous le sol d'un héros. → **Task 1** : `_spriteFaultsOf : par defaut, la regle stricte d aujourd hui` ; Task 5, Step 4 : l'appel des héros absent du diff.
2. **La borne de la tolérance glisse** : la créature d'un ennemi peut descendre de 11 pixels sous son sol (rangée `h − 2`), pas de 12 (`h − 1`) ; une ombre non vide doit toujours toucher les 12 dernières rangées, même quand une ombre vide est admise. L'Araignée est exactement à 11 ; un pas de trop la ferait passer pour une faute, ou laisserait passer pire. → **Task 1** : `_spriteFaultsOf : une ombre vide admise sur demande, une ombre non vide toujours au sol` et `_spriteFaultsOf : la creature jusqu a maxBelowFloor pixels sous son sol, pas un de plus`.
3. **Le filet de la vague 3 bouge ailleurs que sur les lectures du Gobelin** : une ligne d'état (PV, Armure, statuts) qui changerait serait un écart de jeu caché sous le larcin. → **Task 3** : les trois tests `gobelin <normal|elite|boss> : deux cycles, critique 0 puis 100`, réécrits sur 24 lignes de lecture exactement, et le contrôle du diff ligne à ligne.
4. **B130 et le +6 du Gobelin sur les vraies données** : un `xp` ou un `gold` recopié à la main, un Rat sans `"place": 0.5` (23,3 au lieu de 11,65), un Gobelin sans son larcin (33,0) ne se voient pas sur des ennemis de test. → **Task 3** : `les quatre ennemis d aujourd hui : leur prix, le Gobelin a 39 avec son larcin` ; **Task 4** : `B130 sur les onze ennemis livres : le prix de la spec 4.6, l XP aux 5 du dessous, l or a 5 + XP / 5, l Orc excepte`.
5. **Une riposte livrée qu'un lecteur ne lit pas** : aucun ennemi livré ne portait de trait en partie 1 ; une riposte que `StatusReadout.ofTraits` ou la fiche ne savent pas nommer lèverait au premier survol. → **Task 4** : `chaque intention et chaque trait de chaque ennemi livre sont lus` (le parcours de `enemy_intent_test.dart:651`, étendu).

Gardés par une étape et non par un test : le calque Ombre du Corbeau vide avant l'export (Task 2, Step 2) ; `build/unit_test_assets` vidé avant de croire un test des vrais assets (Tasks 2 et 4).

## Décisions du plan

Classe T, tranchées par l'arbre du fichier d'orchestration §5 (« le brainstorm » s'y lit « le cadrage »). Aucune n'est visible du joueur. Aucune question P ni D n'est née en écrivant.

| # | Question | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---:|
| D1 | L'ordre et le découpage | Les données avant les sprites (le contrôle d'intégrité veut les deux fichiers de chaque ennemi chargé : rouge à la fin de la tâche) ; une seule tâche pour tout (un relecteur ne peut refuser les sprites et garder les données) | Les tolérances (1), les sprites et `sync_assets` (2), le Gobelin (3), les sept (4) : à la fin de la Task 2, sept dossiers n'ont que leurs images, que le chargeur ignore (`enemies/*/enemy.json`) ; le Gobelin avant les sept, la règle de B130 n'étant vraie pour lui qu'avec son larcin | Contraintes, puis 8 |
| D2 | Comment se garde la borne de `_spriteFaults` | Aucun test de la tolérance (la rangée `h − 1` et la règle stricte des héros ne seraient gardées que par une relecture) ; deux listes d'ids (refusé par O6) | Le calcul sort en une fonction pure, `_spriteFaultsOf`, sur des images déjà décodées ; `_spriteFaults` décode et lui passe ses deux paramètres nommés ; trois tests sur des images de synthèse | 5 (ADR-113 : un calcul a son test), puis 8 |
| D3 | La rangée exacte (A19 : « se mesure au plan ») | — | Une créature opaque en `y` est une faute si `y >= h − 12 + maxBelowFloor` : à 0, la règle d'aujourd'hui ; à 11, seule la dernière rangée (`h − 1`) est refusée. Mesuré : `creature_grille.py:163-172` pose les pieds en `h − 13` et refuse 12 pixels dessous ; l'Araignée exportée descend jusqu'à `h − 2`, 11 pixels | 1 (A19) |
| D4 | Comment relire chaque sprite dans l'arc | Le jeu lancé (le build web de debug dans Edge sans tête : une chaîne lourde pour un sous-agent, et c'est le test M1 du propriétaire) ; `creature_arc.py` sur les PNG exportés (son mode PNG pose les pieds au dernier pixel opaque : l'Araignée y serait remontée de 11 pixels, quand le jeu lit le sol à `h − 12`, `sprite_metrics.dart:9-10`) | `creature_arc.py` sur les neuf `.aseprite` sources, deux poses de l'arc, sorties sous `build/arc_vague4/` ; le sol y est celui du jeu, `MARGE` du bas du canevas. L'export, lui, est gardé par `--taille` et par `_spriteFaults` | 7, puis 8 |
| D5 | Où l'export et le contrôle écrivent leur travail | Le dossier par défaut, `art_src/tools/.work/` (ignoré par git, mais sous `art_src/`) | `ART_WORK` vers `build/art_work` (ignoré par git, `.gitignore:33`) : rien n'est écrit sous `art_src/` | Contraintes |
| D6 | Où vit la règle de B130 | `enemy_intent_test.dart`, à côté des valeurs (spec §9 l'y range avec les ennemis livrés) | `test/encounter_system_test.dart`, groupe `La place, le prix et le plateau (P-05 vague 4)` : le prix s'y calcule déjà par son aide `price`, à l'acte 1, niveau 1 ; les valeurs de §4.6 restent dans `enemy_intent_test.dart` | 5, puis 8 |
| D7 | Le parcours des ripostes livrées | Un test neuf | Le test `chaque intention de chaque ennemi livre est lue` (`enemy_intent_test.dart:651-662`), étendu et renommé, avec deux gardes contre un parcours vide | 8 |
| D8 | Les douze lectures de `registry.enemies.first` dans huit fichiers de tests (`card_costs_test.dart:139`, `effect_resolver_test.dart:357`, `multi_hit_test.dart:175`, `:283`, `:307`, `rune_resolution_test.dart:55`, `:317`, `:493`, `scale_with_test.dart:185`, `tranche_2_cards_test.dart:35`, `tranche_3_cards_test.dart:39`, `:231`) : le registre est trié par id (`game_data_loader.dart:123`), le premier passe de `gobelin` à `araignee_venimeuse` | Les épingler sur `gobelin` (huit fichiers du chemin du héros, hors du lot) | Les laisser : l'Araignée ne porte aucun trait (ni jet d'esquive, ni riposte), chaque test pose ses propres stats, et la *Sommation* (`tranche_3_cards_test.dart:231`) prend `baseDamage` pour Puissance, ce qui garde l'échelle à 1. Si l'un rougit à la Task 4 : arrêt, rapport à l'orchestrateur, aucune assertion touchée | 7 |
| D9 | La place de `"place"` dans `rat/enemy.json` | Ailleurs | Après `gold`, l'ordre des champs d'`EnemyData` et de `EnemyInstance.toJson` (partie 1, Task 1) ; `"traits"` après `"intents"` | 5, puis 8 |

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 01/12 sur `db1c034c`, l'export lancé à blanc vers le dossier temporaire de la session (rien n'a été écrit sous `assets/` ni sous `art_src/`) :

- **Les tailles de §4.7 sont exactes** : les neuf exports passent `--taille` ; deux calques chacun, Ombre et Créature ; aucun alpha hors de 0 et 255. **Le Corbeau** : calque Ombre vide, image transparente de 196 × 196, créature au plus bas en `h − 13`. **L'Araignée** : créature jusqu'en `h − 2` (151 sur 153), 11 pixels sous son sol, ombre de 136 à 144, dans les 12 dernières rangées. Les sept autres : créature au plus bas en `h − 13`, ombre dans les 12 dernières rangées. En jeu aujourd'hui, le Slime fait 162 × 152, le Gobelin 198 × 278.
- **La liste des comptes en dur de §9 est incomplète** : `test/unit/flame_image_prefix_test.dart:57`, `:65`, `:67`, `:69` compte les images préchargées, **20** (sept sprites, sept ombres, cinq marques, le décor) ; à onze ennemis, **34**. Réécrit à la Task 4.
- **Deux tests de la partie 1 lisent les vraies données et rougissent au larcin** : `les quatre ennemis livres gardent leur prix` (`test/encounter_system_test.dart:648-657`, le Gobelin à 33,0) et `carriesEffect : … aucun des quatre ennemis livres en partie 1` (`:739-751`). Réécrits à la Task 3. Les références de spec §9 à `enemy_intent_test.dart:309` et `:402` sont aujourd'hui `:357` et `:651`.
- **Trois tests que la spec ne nomme pas lisent les sept fichiers neufs** et doivent rester verts sans être touchés : `Ennemi : chaque fichier livre se modifie a l identique` (`test/unit/content_editor/shipped_entities_round_trip_test.dart:71` — l'éditeur valide et réécrit chaque `enemy.json` livré, `place` et `traits` compris), `tout chemin d image des donnees est complet et designe un fichier existant` (`asset_path_convention_test.dart:11`, `:49-50`) et `chaque ennemi : …` de `referential_integrity_test.dart:638`.
- **Le premier ennemi du registre change** (D8).

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `test/unit/referential_integrity_test.dart` | 1 | `_spriteFaultsOf`, les deux tolérances de `_spriteFaults`, l'appel des ennemis, trois tests de synthèse |
| `assets/data/enemies/{rat,slime_givre,slime_braise,slime_orage,araignee_venimeuse,corbeau_charognard,kobold_eclaireur}/sprite.png`, `sprite_shadow.png` *(neufs)* | 2 | Les sept sprites et leurs ombres |
| `assets/data/enemies/{slime,gobelin}/sprite.png`, `sprite_shadow.png` | 2 | Remplacés par les sprites redessinés |
| `pubspec.yaml` (`assets:`, `:53-56`) | 2 | Sept lignes `- assets/data/enemies/<id>/`, par `sync_assets` |
| `assets/data/enemies/gobelin/enemy.json` | 3 | Le larcin |
| `test/encounter_system_test.dart` | 3, 4 | Le prix des quatre, le +6 du Gobelin (3) ; B130 sur les onze (4) |
| `test/unit/enemy_intent_test.dart` | 3, 4 | Le cycle du Gobelin (3) ; les valeurs des sept, le parcours des ripostes (4) |
| `test/unit/enemy_phase_characterization_test.dart` | 3 | Les 24 lignes de lecture du Gobelin |
| `assets/data/enemies/<id>/enemy.json` *(sept, neufs)* | 4 | Les sept ennemis de §4.6 |
| `test/unit/real_bundle_load_test.dart`, `entity_id_convention_test.dart`, `audio/audio_catalogue_test.dart`, `flame_image_prefix_test.dart` | 4 | Les comptes en dur |

---

### Task 1: Les tolérances du contrôle des sprites d'ennemis

**Files :**
- Modify : `test/unit/referential_integrity_test.dart:638-647` (le test des ennemis), `:661-696` (`_spriteFaults`) ; le test des héros (`:594-617`, appel `:601`) **ne change pas**.

**Interfaces :**
- Produces :
  - `List<String> _spriteFaultsOf(String id, (int, int, ByteData) creature, (int, int, ByteData) shadow, {bool allowEmptyShadow = false, int maxBelowFloor = 0})` — le calcul d'aujourd'hui, sur deux images décodées (le triplet de `_decode`, `:651`) : tailles différentes → `['$id → ${w}x$h contre ${shadowW}x$shadowH']` ; alpha ni 0 ni 255 → une faute par pixel, comme aujourd'hui ; une créature opaque en `(x, y)` avec `y >= h - 12 + maxBelowFloor` → `'$id → creature opaque sous son sol en ($x, $y)'` (D3) ; aucune ombre dans les 12 dernières rangées → `'$id → aucune ombre dans les 12 dernieres rangees'`, **sauf** si `allowEmptyShadow` et que l'ombre n'a aucun pixel d'alpha non nul.
  - `Future<List<String>> _spriteFaults(String id, String sprite, String shadow, {bool allowEmptyShadow = false, int maxBelowFloor = 0})` — décode les deux images par `_decode` et rend `_spriteFaultsOf(…)` à ses deux paramètres. Son commentaire (`:661-664`) dit les deux tolérances et leurs défauts.
  - Le test des ennemis appelle `_spriteFaults(enemy.id, enemy.spritePath, enemy.shadowPath, allowEmptyShadow: true, maxBelowFloor: 11)`, avec un commentaire : A19, le Corbeau sans ombre, l'Araignée remontée à `--pieds 136`, la borne de `creature_grille.py` (`MARGE − 1`) — une règle pour tous les ennemis, non pour deux ids. Son titre devient `chaque ennemi : sprite et ombre de meme taille, la creature au plus 11 pixels sous son sol, une ombre vide admise` (réécrit sans changer le compte).

- [ ] **Step 1 : les tests rouges** (3), à la fin de `main` — une aide `(int, int, ByteData) image(List<(int, int)> opaque)` rend une image de 4 × 20, alpha 255 aux points donnés, 0 ailleurs (`h − 13` = 7 ; le sol commence en 8) ; chaque appel est `_spriteFaultsOf('t', creature, shadow, …)` :
  1. `_spriteFaultsOf : par defaut, la regle stricte d aujourd hui` — créature en `(1, 7)`, ombre en `(1, 15)` → `isEmpty` ; créature en `(1, 8)` → `['t → creature opaque sous son sol en (1, 8)']` ; ombre vide → `['t → aucune ombre dans les 12 dernieres rangees']`.
  2. `_spriteFaultsOf : une ombre vide admise sur demande, une ombre non vide toujours au sol` — ombre vide, `allowEmptyShadow: true` → `isEmpty` ; ombre en `(1, 2)` seulement, `allowEmptyShadow: true` → `['t → aucune ombre dans les 12 dernieres rangees']`.
  3. `_spriteFaultsOf : la creature jusqu a maxBelowFloor pixels sous son sol, pas un de plus` — ombre en `(1, 15)` ; créature en `(1, 18)`, `maxBelowFloor: 11` → `isEmpty` ; en `(1, 19)`, `maxBelowFloor: 11` → `['t → creature opaque sous son sol en (1, 19)']` ; en `(1, 18)` sans tolérance → `['t → creature opaque sous son sol en (1, 18)']`.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/referential_integrity_test.dart` → échec de compilation (`_spriteFaultsOf`).
- [ ] **Step 3 : implémenter** aux signatures ci-dessus ; le corps de la boucle de `_spriteFaults` d'aujourd'hui passe dans `_spriteFaultsOf`, sa seule borne `h - 12` des créatures devenant `h - 12 + maxBelowFloor`.
- [ ] **Step 4 : vérifier.** `flutter test test/unit/referential_integrity_test.dart` → vert, les tests des héros et des ennemis compris ; `git diff -- test/unit/referential_integrity_test.dart | grep -c 'hero.combatSprite'` → `0` ; `dart analyze` → `No issues found!` ; `flutter test` → **2282** (2279 + 3).
- [ ] **Step 5 : commit.** `test(bestiaire): les tolerances des sprites d ennemis, une ombre vide et 11 pixels sous le sol`.

### Task 2: L'export des neuf sprites et les sept dossiers

**Pas à risque** : l'export écrit à un chemin donné en clair, affiche ce qu'il écrit et sa taille, et n'écrit rien quand la taille n'est pas `--taille` (`export_jeu.py:72-80`) ; tout ce qu'il pose se lit dans `git status`. Il ne convertit aucune couleur.

**Files :**
- Create : `assets/data/enemies/<id>/sprite.png` et `sprite_shadow.png` pour les sept ids neufs
- Modify : `assets/data/enemies/slime/` et `gobelin/` — `sprite.png`, `sprite_shadow.png` (remplacés) ; `pubspec.yaml` (`assets:`)

**Interfaces :**
- Consumes : `_spriteFaults(…, allowEmptyShadow: true, maxBelowFloor: 11)` sur les ennemis (Task 1).
- Produces : les 18 images sous `assets/data/enemies/` ; les sept dossiers déclarés au `pubspec.yaml`. Aucun ennemi neuf n'est encore chargé : sans `enemy.json`, le chargeur ne lit pas ces dossiers.

Toutes les commandes se lancent depuis `art_src/tools/`, dans un shell bash, chacune précédée de `export ART_WORK="$(cd ../.. && pwd -W)/build/art_work";` (D5 ; `pwd -W` donne le chemin Windows que Python lit). Aseprite se trouve seul (`aseprite_io.py:14-17`) ou par `ASEPRITE_PATH`.

| Source (`../sprites/`) | Id (`../../assets/data/enemies/<id>/`) | `--taille` |
|:---|:---|:---:|
| `rat/tier_1/rat.aseprite` | `rat` | `97x136` |
| `slimes/tier_1/slime_givre.aseprite` | `slime_givre` | `127x129` |
| `slimes/tier_1/slime_braise.aseprite` | `slime_braise` | `128x124` |
| `slimes/tier_1/slime_orage.aseprite` | `slime_orage` | `113x136` |
| `araignee/tier_1/araignee.aseprite` | `araignee_venimeuse` | `188x153` |
| `corbeau/tier_1/corbeau.aseprite` | `corbeau_charognard` | `196x196` |
| `kobold/tier_1/kobold.aseprite` | `kobold_eclaireur` | `227x286` |
| `slimes/tier_1/slime.aseprite` | `slime` (remplace) | `128x122` |
| `gobelin/tier_1/gobelin.aseprite` | `gobelin` (remplace) | `138x196` |

- [ ] **Step 1 : l'arbre avant.** `git status --short` → vide, hors les fichiers régénérés de `linux/flutter/` et `windows/flutter/` (à restaurer par `git restore`) et `docs/.obsidian/workspace.json` ; `ls ../../assets/data/enemies` → `gobelin orc slime squelette`.
- [ ] **Step 2 : le calque Ombre du Corbeau est vide (A19).** `python export_jeu.py ../sprites/corbeau/tier_1/corbeau.aseprite ../../build/art_work/controle/corbeau_ombre.png --calques Ombre --taille 196x196`, puis `python -c "from PIL import Image; print(Image.open('../../build/art_work/controle/corbeau_ombre.png').convert('RGBA').getchannel('A').getbbox())"` → `None`. **Autre chose que `None`** : l'export s'arrête là, rien n'est écrit sous `assets/`, et la question remonte au propriétaire par l'orchestrateur (spec §4.7).
- [ ] **Step 3 : l'export.** Pour chaque ligne du tableau, deux commandes : `python export_jeu.py ../sprites/<source> ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <LxH>`, puis la même avec `--calques Ombre` vers `sprite_shadow.png`. Chacune doit afficher « exportés : » suivi du seul calque demandé, l'autre sous « laissés : », puis `<cible> : <LxH>` ; une « taille refusée » arrête la tâche (rapport, aucune retouche).
- [ ] **Step 4 : `sync_assets`.** Depuis la racine : `dart run tool/sync_assets.dart`, puis `dart run tool/sync_assets.dart --check` → sortie 0. `git diff -- pubspec.yaml` → sept lignes ajoutées, rien d'autre : `- assets/data/enemies/araignee_venimeuse/`, `corbeau_charognard/`, `kobold_eclaireur/`, `rat/`, `slime_braise/`, `slime_givre/`, `slime_orage/`, rangées parmi les quatre d'aujourd'hui ; le champ `version:` intact.
- [ ] **Step 5 : chaque sprite relu dans l'arc (D4).** Ce contrôle n'est pas un test automatique et ne remplace pas les tests manuels du propriétaire (M1, M2). Depuis `art_src/tools/`, `mkdir -p ../../build/arc_vague4` (l'outil ne crée pas le dossier de sa sortie), puis deux poses de l'arc :
  - `python creature_arc.py ../../build/arc_vague4/a 0=../sprites/rat/tier_1/rat.aseprite 1=../sprites/slimes/tier_1/slime_givre.aseprite 2=../sprites/kobold/tier_1/kobold.aseprite 3=../sprites/araignee/tier_1/araignee.aseprite 4=../sprites/corbeau/tier_1/corbeau.aseprite`
  - `python creature_arc.py ../../build/arc_vague4/b 0=../sprites/slimes/tier_1/slime.aseprite 1=../sprites/slimes/tier_1/slime_braise.aseprite 2=../sprites/gobelin/tier_1/gobelin.aseprite 3=../sprites/slimes/tier_1/slime_orage.aseprite`

  Chacune affiche, par place, la place qui reste sous la barre du haut : **aucune ligne ne porte** « la barre de PV passerait sous la barre du haut » (mesuré le 01/12 : 169 pixels pour le Kobold au centre, 259 pour le Gobelin, plus pour les autres). **Qui** : l'implémenteur de la tâche ouvre les huit images (`build/arc_vague4/{a,b}_{forest,dungeon,graveyard,gros_plans}.png`, l'outil Read les montre) et écrit dans son rapport, sprite par sprite, ce qu'il a vu ; le relecteur de la tâche rouvre les mêmes images. **Ce qu'il doit voir**, pour chacun des neuf : la créature entière, posée sur l'arc à sa place, ses pieds sur le sol du décor et son ombre sous ses pieds — le Corbeau seul, en vol bas, sans ombre ; ni fond, ni rectangle, ni liseré autour ; le Rat le plus petit, le Kobold le plus grand ; le Slime et le Gobelin sous leur dessin neuf (celui de leur brief, `art_src/sprites/slimes/tier_1/slime_brief.md` et `art_src/sprites/gobelin/tier_1/gobelin_brief.md`) — l'outil lit les sources, jamais les PNG de `assets/` : le remplacement en jeu se lit au Step 6 (`git status` : les quatre ` M`). Un écart n'est pas corrigé ici : il devient une question P, posée au propriétaire par l'orchestrateur.
- [ ] **Step 6 : vérifier.** `rm -rf build/unit_test_assets` ; `flutter test test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/real_bundle_load_test.dart test/unit/sync_assets_test.dart` → verts (le Slime et le Gobelin redessinés passent le contrôle des sprites) ; `git status --short -- art_src` → vide ; `git status --short -uall -- assets` → quatre ` M` (les images du Slime et du Gobelin) et quatorze `??` (les deux images de chacun des sept dossiers neufs), rien d'autre ; `dart analyze` → `No issues found!` ; `flutter test` → **2282**.
- [ ] **Step 7 : commit.** `git add assets/data/enemies pubspec.yaml` ; `feat(bestiaire): les neuf sprites du tier 1 exportes, sept dossiers d ennemis declares`.

### Task 3: Le Gobelin vole 5 or par coup

Le Gobelin ne change que d'intention (B49, B57 ; spec §4.6) : ses PV, ses dégâts, son critique, son XP et son or restent ; son prix passe de 33,0 à 39,0 (B58), et B130 retrouve ses 35 XP et 12 or.

**Files :**
- Modify : `assets/data/enemies/gobelin/enemy.json` (`intents`)
- Test : `test/encounter_system_test.dart:648-657`, `:739-751` ; `test/unit/enemy_intent_test.dart:371-375` ; `test/unit/enemy_phase_characterization_test.dart:334-354`, `:643-663`

**Interfaces :**
- Consumes : la ligne `steal_gold` → `hero` de `EnemyEffect.castable`, `StealGoldStrategy`, la phrase `intentAttackStealExplanation` / `sheetIntentAttackSteal`, la pastille `Icons.paid_rounded` (`0xf0040`) en `0xFFFFD54F` (partie 1, Task 3).
- Produces : `"intents": [ { "effects": [ { "type": "damage", "value": 5, "target": "hero" }, { "type": "steal_gold", "value": 5, "target": "hero" } ] } ]` dans `gobelin/enemy.json` ; le reste du fichier mot pour mot.

**Réécrits sans changer le compte (6)** :
- `les quatre ennemis livres gardent leur prix` (`test/encounter_system_test.dart:648`) devient `les quatre ennemis d aujourd hui : leur prix, le Gobelin a 39 avec son larcin` — `gobelin` → `closeTo(39.0, 0.01)` ; `slime` 27,9, `squelette` 53,1, `orc` 75,9 inchangés.
- `carriesEffect : une ligne priced ; aucun des quatre ennemis livres en partie 1` (`:739`) devient `carriesEffect : une ligne priced ; des quatre ennemis d aujourd hui, le Gobelin seul` — `gobelin` → `isTrue` ; `slime`, `squelette`, `orc` → `isFalse` ; les deux premières attentes inchangées.
- `les quatre ennemis livres : leurs intentions telles que la spec 4.4` (`test/unit/enemy_intent_test.dart:357`) : seule l'attente du Gobelin (`:371-375`) change, `[{'effects': [damage(5), {'type': 'steal_gold', 'value': 5, 'target': 'hero'}]}]`.
- Les trois tests `gobelin normal`, `gobelin elite`, `gobelin boss : deux cycles, critique 0 puis 100` du filet : leurs traces attendues dans `_measured`. **Seules les 24 lignes de lecture changent** — `:335-336`, `:338-339`, `:342-343`, `:345-346`, `:349-350`, `:352-353`, `:644-645`, `:647-648`, `:651-652`, `:654-655`, `:658-659`, `:661-662` — et chacune de deux façons : (a) après la première pastille, `;f0040/ffffd54f/5/false/false` (la pastille du larcin : 5 or à toute échelle, A9) ; (b) dans les deux phrases de la ligne, `dégâts.` devient `dégâts et lui volera 5 or.` (français) et `damage.` devient `damage and steal 5 gold.` (anglais). Ainsi `:335` devient `t1 fr | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Attaque Rapide : 5 | À son tour, Gobelin attaquera le héros pour 5 dégâts et lui volera 5 or. | Attaque Rapide | Attaquera le héros pour 5 dégâts et lui volera 5 or.`, et `:336` `t1 en | e0ee/fff39c12/5/false/false;f0040/ffffd54f/5/false/false | Quick Attack: 5 | On its turn, Goblin will attack the hero for 5 damage and steal 5 gold. | Quick Attack | Will attack the hero for 5 damage and steal 5 gold.` ; à l'élite, 18 et « Attaque Lourde » / « Heavy Attack », au boss, 48 et « Attaque Dévastatrice » / « Devastating Attack », comme aujourd'hui. **Les lignes d'état** (`t1 | heros …`, `t2 | heros …`) **restent mot pour mot** : le héros du filet n'a pas d'or, le larcin n'en retire rien, et ni l'or ni le butin ne sont dans la trace. `cycleLengths` (`:38`) ne change pas.

- [ ] **Step 1 : les attentes d'abord.** Réécrire les six tests ci-dessus.
- [ ] **Step 2 : faire rougir.** `flutter test test/encounter_system_test.dart test/unit/enemy_intent_test.dart test/unit/enemy_phase_characterization_test.dart` → les six rouges, rien d'autre.
- [ ] **Step 3 : la donnée.** L'intention du Gobelin, à la valeur ci-dessus.
- [ ] **Step 4 : vérifier.** Les trois fichiers → verts (le filet : `+21`) ; le diff du filet ligne à ligne : `git diff -U0 -- test/unit/enemy_phase_characterization_test.dart | grep -c '^-t[12] \(fr\|en\) |'` → `24`, la même avec `^+` → `24`, `git diff -U0 -- test/unit/enemy_phase_characterization_test.dart | grep -c '^[-+]t[12] |'` → `0`, et `git diff --numstat -- test/unit/enemy_phase_characterization_test.dart` → `24	24` ; `git diff --stat -- assets` → `gobelin/enemy.json` seul ; `dart analyze` → `No issues found!` ; `flutter test` → **2282**.
- [ ] **Step 5 : commit.** `feat(bestiaire): le Gobelin vole 5 or par coup`.

### Task 4: Les sept ennemis du tier 1

**Files :**
- Create : `assets/data/enemies/{rat,slime_givre,slime_braise,slime_orage,araignee_venimeuse,corbeau_charognard,kobold_eclaireur}/enemy.json`
- Test : `test/unit/enemy_intent_test.dart` (un test ; `:651-662` étendu), `test/encounter_system_test.dart` (un test), `test/unit/real_bundle_load_test.dart:26`, `:57-66`, `:91-94`, `:117`, `test/unit/entity_id_convention_test.dart:72-82`, `test/unit/audio/audio_catalogue_test.dart:53-55`, `test/unit/flame_image_prefix_test.dart:57`, `:65`, `:67`, `:69`

**Interfaces :**
- Consumes : les images et les lignes du `pubspec.yaml` (Task 2) ; le Gobelin voleur (Task 3) ; de la partie 1 : `EnemyData.place`, `.traits`, `.carriesEffect`, `EnemyTrait.toJson`, `RiposteTrait.castable`, `StatusReadout.ofTraits(traits, charges, l10n, locale)`, `EnemySheetView.of(…).traits`, `EncounterSystem.calculateCombatRating`.
- Produces : onze ennemis au registre, triés par id : `araignee_venimeuse`, `corbeau_charognard`, `gobelin`, `kobold_eclaireur`, `orc`, `rat`, `slime`, `slime_braise`, `slime_givre`, `slime_orage`, `squelette`.

**Les sept fichiers** — tous sur la forme de `assets/data/enemies/slime_givre/enemy.json` de spec §4.1, recopiée ici, dans cet ordre de clés (D9) :

```json
{
  "id": "slime_givre",
  "name_en": "Frost Slime",
  "name_fr": "Slime de givre",
  "maxHp": 18,
  "baseDamage": 3,
  "spritePath": "assets/data/enemies/slime_givre/sprite.png",
  "shadowPath": "assets/data/enemies/slime_givre/sprite_shadow.png",
  "tier": 1,
  "xp": 30,
  "critChance": 5,
  "gold": 11,
  "intents": [
    { "effects": [
      { "type": "damage", "value": 3, "target": "hero" },
      { "type": "apply_status", "statusId": "freeze", "value": 2, "target": "hero" }
    ] }
  ],
  "traits": [
    { "type": "riposte", "chance": 50, "effects": [
      { "type": "apply_status", "statusId": "freeze", "value": 1, "target": "hero" }
    ] }
  ]
}
```

Pour tous : `"tier": 1`, `"critChance": 5` (B129), `spritePath` et `shadowPath` sur leur id ; l'intention unique commence par `{ "type": "damage", "value": <baseDamage>, "target": "hero" }`. Le reste, de spec §4.6, l'XP et l'or de B130 :

| Id | `name_en` · `name_fr` | `maxHp` · `baseDamage` | `xp` · `gold` | Après `gold` | Complément du coup | `traits` |
|:---|:---|:---:|:---:|:---|:---|:---|
| `rat` | Rat · Rat | 8 · 3 | 10 · 7 | `"place": 0.5` | — | — |
| `slime_givre` | Frost Slime · Slime de givre | 18 · 3 | 30 · 11 | — | `{ "type": "apply_status", "statusId": "freeze", "value": 2, "target": "hero" }` | riposte 50, `freeze` 1 (ci-dessus) |
| `slime_braise` | Ember Slime · Slime de braise | 18 · 3 | 30 · 11 | — | `{ "type": "apply_status", "statusId": "burn", "value": 1, "target": "hero" }` | riposte 50, `burn` 1 |
| `slime_orage` | Storm Slime · Slime d'orage | 18 · 4 | 30 · 11 | — | `{ "type": "apply_status", "statusId": "shock", "value": 1, "target": "hero" }` | riposte 50, `shock` 1 |
| `araignee_venimeuse` | Venomous Spider · Araignée venimeuse | 16 · 2 | 25 · 10 | — | `{ "type": "apply_status", "statusId": "poison", "value": 1, "duration": 3, "target": "hero" }` (B139) | — |
| `corbeau_charognard` | Carrion Crow · Corbeau charognard | 16 · 4 | 30 · 11 | — | `{ "type": "lifesteal", "value": 50, "target": "self" }` | — |
| `kobold_eclaireur` | Kobold Scout · Kobold éclaireur | 14 · 4 | 30 · 11 | — | — | `[ { "type": "dodge", "chance": 20 } ]` |

Une ligne « — » n'écrit pas la clé : ni `place`, ni `traits` vide, ni complément.

**Les tests ajoutés (2)** :
1. `test/unit/enemy_intent_test.dart`, groupe `EnemyIntent et EnemyData`, après `:357` : `les sept ennemis neufs : leurs valeurs, leur place, leurs intentions et leurs traits (spec 4.6)` — `loadGameDataRegistry(rootBundle)` ; pour chacun des sept, `(e.nameFr, e.nameEn, e.maxHp, e.baseDamage, e.critChance, e.tier, e.place, e.xp, e.gold)` égale la ligne du tableau (`place` `0.5` pour le Rat, `1.0` sinon) ; `[for (final i in e.intents) i.toJson()]` et `[for (final t in e.traits) t.toJson()]` égalent les intentions et les traits du tableau, en `Map`.
2. `test/encounter_system_test.dart`, groupe `La place, le prix et le plateau (P-05 vague 4)` (D6) : `B130 sur les onze ennemis livres : le prix de la spec 4.6, l XP aux 5 du dessous, l or a 5 + XP / 5, l Orc excepte` — `registry.enemies` en a 11 ; `price(e)` (l'aide du groupe, acte 1, niveau 1) `closeTo(…, 0.01)` : `rat` 11,65, `slime_givre` 31,8, `slime_braise` 31,8, `slime_orage` 33,9, `araignee_venimeuse` 29,2, `corbeau_charognard` 33,4, `kobold_eclaireur` 32,9, `gobelin` 39,0, `slime` 27,9, `squelette` 53,1, `orc` 75,9 ; pour chacun sauf `orc` : `e.xp == (price(e) / 5).floor() * 5` et `e.gold == 5 + e.xp ~/ 5` (`reason: e.id`) ; l'Orc, l'exception de B130, garde `xp` 100 et `gold` 25.

**Réécrits sans changer le compte (7)** :
- `chaque intention de chaque ennemi livre est lue` (`enemy_intent_test.dart:651`) devient `chaque intention et chaque trait de chaque ennemi livre sont lus` (D7) : en plus des intentions, pour chaque ennemi et chaque locale, `StatusReadout.ofTraits(enemy.traits, registry.charges, l10n, l10n.localeName)` rend `enemy.traits.length` entrées, et `EnemySheetView.of(EnemyInstance(data: enemy, stats: EntityStats(maxPv: 10, currentPv: 10, armure: 0, might: 0), currentIntent: enemy.intents.first), …)` rend `traits` de la même longueur, sans lever (`reason: enemy.id`) ; chaque effet d'une `RiposteTrait` est admis par une ligne de `RiposteTrait.castable`. Deux gardes contre un parcours vide : les ids des ennemis à trait valent `{'kobold_eclaireur', 'slime_braise', 'slime_givre', 'slime_orage'}`, ceux dont une intention porte deux effets `{'araignee_venimeuse', 'corbeau_charognard', 'gobelin', 'slime_braise', 'slime_givre', 'slime_orage'}`.
- `real_bundle_load_test.dart` : le titre `:26` devient `le manifeste declare les 150 fichiers d entite, par categorie`, et le compte des `enemy.json` (`:57-66`) `11` ; `les images d entites sont declarees, pas seulement presentes` (`:91`) parcourt les onze ids ; `le registre se charge entierement depuis le vrai bundle` : `registry.enemies` `hasLength(11)` (`:117`).
- `il y a bien 143 fichiers d entite` (`entity_id_convention_test.dart:72`) devient `il y a bien 150 fichiers d entite` : `150`, « 11 enemy.json » dans son commentaire et sa raison.
- `tout champ sfx d un JSON de contenu correspond a un son declare` (`audio_catalogue_test.dart:53-55`) : `103`, « 11 ennemis ».
- `les 20 images se chargent sous des cles distinctes egales a leur chemin` (`flame_image_prefix_test.dart:57`) devient `les 34 images …` : `hasLength(34)`, « 34 » à la place de « 20 » dans le commentaire `:65` (« … s ecraseraient. 20 », que `:66` prolonge), et le commentaire `:67` « Quatorze sprites, quatorze ombres, cinq marques, le decor. »

- [ ] **Step 1 : les tests rouges.** Les deux tests ajoutés et les sept réécrits.
- [ ] **Step 2 : faire rougir.** `rm -rf build/unit_test_assets` ; `flutter test test/unit/enemy_intent_test.dart test/encounter_system_test.dart test/unit/real_bundle_load_test.dart test/unit/entity_id_convention_test.dart test/unit/audio/audio_catalogue_test.dart test/unit/flame_image_prefix_test.dart` → rouges (registre de quatre ennemis), rien d'autre ; `les images d entites sont declarees, pas seulement presentes` (`real_bundle_load_test.dart:91`, étendu aux onze ids) reste vert dès ce step, les images et leurs lignes de `pubspec.yaml` étant posées depuis la Task 2.
- [ ] **Step 3 : les sept fichiers**, à la forme et aux valeurs ci-dessus.
- [ ] **Step 4 : vérifier.** `rm -rf build/unit_test_assets` ; les six fichiers du Step 2 → verts ; sans être touchés, `flutter test test/unit/content_editor/shipped_entities_round_trip_test.dart test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/enemy_phase_characterization_test.dart test/unit/sync_assets_test.dart` → verts (l'Araignée à 11 pixels sous son sol et l'ombre vide du Corbeau passent ; l'éditeur réécrit chaque fichier à l'identique) ; un rouge parmi les douze lecteurs de `registry.enemies.first` → D8 ; `dart run tool/sync_assets.dart --check` → sortie 0 ; `dart analyze` → `No issues found!` ; `flutter test` → **2284** (2282 + 2).
- [ ] **Step 5 : commit.** `git add` des sept `enemy.json` et des six fichiers de tests ; `feat(bestiaire): les sept ennemis du tier 1`.

### Task 5: La vérification finale

Aucun code ; un correctif éventuel retourne à la tâche qui possède le fichier, puis ces contrôles se rejouent. Chaque commande qui lit `$BASE` commence par `BASE=db1c034c;`.

- [ ] **Step 1 : l'analyse et la suite.** `rm -rf build/unit_test_assets` ; `dart analyze` → `No issues found!` ; `flutter test` → `+2284: All tests passed!` ; `dart run tool/sync_assets.dart --check` → sortie 0.
- [ ] **Step 2 : ce qui change sous `assets/data/` (spec §11, « Ce que le vérificateur contrôle »).** `git diff --name-status $BASE -- assets/data` → exactement 21 `A` (les sept dossiers neufs, `enemy.json`, `sprite.png`, `sprite_shadow.png` chacun) et 5 `M` (`gobelin/enemy.json`, `slime/` et `gobelin/` : `sprite.png`, `sprite_shadow.png`) ; `git diff $BASE -- pubspec.yaml | grep '^[-+] '` → les sept lignes `+    - assets/data/enemies/<id>/`, rien d'autre.
- [ ] **Step 3 : ce qui ne change pas.** `git diff --stat $BASE -- lib art_src site assets/data/patch_notes.json docs/ROADMAP.md docs/chantier_bestiaire` → vide (le chemin des cartes n'a pas bougé depuis la preuve de la partie 1) ; `git status --short -- art_src` → vide ; `git grep -n "< 5" -- lib/game/controllers/combat_controller.dart` → rien.
- [ ] **Step 4 : les tests.** `git diff 331bdfcc -- test | grep -c '^+.*testWidgets(' || true` → `0` ; `git diff $BASE -- test/unit/referential_integrity_test.dart | grep -c 'hero.combatSprite'` → `0` (l'appel des héros intact) ; `git diff --numstat $BASE -- test/unit/enemy_phase_characterization_test.dart` → `24	24`, et `git diff -U0 $BASE -- test/unit/enemy_phase_characterization_test.dart | grep -c '^[-+]t[12] |'` → `0` (les lignes d'état intactes) ; `for f in $(git diff --name-only $BASE -- test); do git diff $BASE -- "$f" | grep -q '^-.*expect(' && echo "$f"; done` → au plus `test/encounter_system_test.dart`, `test/unit/enemy_intent_test.dart`, `test/unit/real_bundle_load_test.dart`, `test/unit/entity_id_convention_test.dart`, `test/unit/audio/audio_catalogue_test.dart`, `test/unit/flame_image_prefix_test.dart`, `test/unit/referential_integrity_test.dart` (Tasks 1, 3, 4).
- [ ] **Step 5 : l'arbre propre.** `git status --short` ne montre ni `pubspec.lock`, ni les fichiers régénérés de `macos/`, `linux/`, `windows/` (restaurés par `git restore` s'ils paraissent), ni `docs/.obsidian/workspace.json`. Rien à commiter : la tâche ne fait pas de commit.
