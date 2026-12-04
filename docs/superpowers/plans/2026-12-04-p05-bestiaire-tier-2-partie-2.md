# P-05 vague 5, partie 2 — les ennemis du tier 2 — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** les sept ennemis du tier 2 entrent en jeu sur le moteur que la partie 1 a laissé — leurs sept sprites exportés (le Squelette redessiné remplaçant le sien), les six dossiers neufs, le Squelette qui pose la Faiblesse, les deux clés de pluriel du Rat — et les trois fragilités que la partie 1 a renvoyées ici (compte rendu, S8) se ferment.

**Architecture :** la partie 2 n'écrit que des données, des images et ce qui en dépend (spec §10). Les sept sprites s'exportent par `art_src/tools/export_jeu.py` et se relisent dans l'arc par `art_src/tools/creature_arc.py`, gardés par un contrôle strict neuf ; puis `resolveSummons` gagne les deux fautes de meute que les vraies données devront respecter, le rappel Flame mort disparaît, l'écriture des acteurs de la phase est tranchée et gardée ; puis le Squelette, puis les six neufs et le pluriel du Rat, avec les tests des vrais assets : comptes en dur, prix de §4.7, règle de B130 et ses deux exceptions, filet du Squelette, parcours des lecteurs, règle de la fiche lue sur les vrais fichiers.

**Tech Stack :** Flutter 3.41.6, Flame 1.38.2, Riverpod 2.x, `flutter_test` ; Python 3.14 et Aseprite (batch) pour l'export, Pillow pour les contrôles.

**Spec :** `docs/superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md` — **découpage §10 (partie 2)**, données §4.1 à §4.8, ce que le joueur lit §6, outils §7, tests §9, livraison §11, arbitrages A31 à A35, « Pour le Review Focus du plan » ; les décisions **B164 à B183** du cadrage (`docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md`, §1.16 et §1.17). Le code est celui de la partie 1 : `docs/superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md`, commits `492ef761..5e1fb99a` ; sa section finale « Pour le plan de la partie 2 » et le point S8 du compte rendu (`docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md`, §2.3) sont confiés point par point aux tâches ci-dessous. **Ne rouvrir aucun arbitrage.**

Branche : `feat/v0.6.5-bestiaire-tier-2`, sans en créer, un commit par tâche. Base de tests : **2455** (mesurée par l'orchestrateur sur `3204b1b2`). Toute référence `fichier:ligne` est lue le 04/12 sur `3204b1b2`. **Le commit de départ** : `BASE=3204b1b2` ; les commits de documentation de l'orchestrateur entre lui et la Task 1 ne touchent ni `assets`, ni `lib`, ni `test`, ni `pubspec.yaml`, ni `site`, ni `art_src` ; ils touchent `docs/`, que seul le contrôle de la Task 5, Step 3 lit — il part du parent du commit de la Task 1, non de `$BASE`. S'il en allait autrement, `BASE=$(git log --format=%H -1 --grep '^feat(bestiaire): les sept sprites du tier 2')^`. Une variable ne passe pas d'un appel de shell à l'autre : chaque commande qui lit `$BASE` commence par `BASE=3204b1b2;`.

**Ordre d'exécution : 1 → 2 → 3 → 4 → 5**, strictement.

| Après la tâche | 1 | 2 | 3 | 4 | 5 |
|:---|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 1 | 2 | 0 | 3 | 0 |
| `flutter test` | 2456 | 2458 | 2458 | 2461 | 2461 |

Aucun test n'est retiré. Réécrits sans changer le compte : 8 à la Task 3, 8 à la Task 4 (nommés) ; à la Task 2, cinq appels de construction du jeu perdent un argument, sans qu'une assertion bouge.

---

## Contraintes globales

Elles valent pour chaque tâche :

- `dart analyze` doit rendre `No issues found!` et `flutter test` être entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- Jamais `dart format` ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (`git add` par chemin, jamais `git add -A`), les restaurer par `git restore` ; ni `pubspec.lock`, ni `docs/.obsidian/workspace.json`, ni `docs/possible_upgrades/upgrade_ideas.md` (modifiés par le propriétaire) ne s'indexent.
- Après toute retouche d'un ARB : `flutter gen-l10n`, les trois `lib/l10n/app_localizations*.dart` dans le commit (aucune n'est prévue en partie 2).
- Après une suppression ou un déplacement sous `assets/` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge. En partie 2, le remplacement du sprite du Squelette compte aussi : `rm -rf build/unit_test_assets` avant de croire un test des vrais assets, rouge ou vert (Tasks 1, 3, 4, 5).
- Tout texte joueur d'un JSON porte `_fr` et `_en` ; un id est le nom de son fichier ou dossier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart`.
- Les trois couches de `CLAUDE.md` ne se mélangent pas ; pas de code sans lecteur, pas de code mort.
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/`.
- **(propre à la partie 2)** Tests : calculs, données, contrôleurs seulement (ADR-113, D77), aucun test de widget. **Pour chaque tâche qui change un comportement ou une donnée, l'implémenteur montre le rouge avant le changement** : le test écrit, lancé, rouge pour la bonne raison (une assertion, ou un asset absent quand c'est lui que la tâche pose), puis le changement. Tout test qui lit des PV après le coup d'un ennemi à critique non nul met ce critique à 0 (`DamagePipeline.calculate` tire un `Random()` neuf) ; `EnemyIntent` et `EnemyTrait` n'ont pas d'`==` : une intention ou un trait se compare par `toJson()` ou par `same`.
- **(propre à la partie 2)** Aucun fichier sous `art_src/` n'est modifié ni créé : l'export et le contrôle dans l'arc ne font que lire les sept `.aseprite` de `art_src/sprites/*/tier_2/`, leur dossier de travail déplacé par `ART_WORK` sous `build/` (D3). Aucun `.aseprite` n'est retouché ; un sprite qui ne va pas remonte au propriétaire.
- **(propre à la partie 2)** `lib/` ne change qu'aux quatre fichiers de la Task 2 (S8). Un rouge, sur les vrais fichiers, d'un test que ce plan ne nomme pas (l'éditeur, l'intégrité, un lecteur de `registry.enemies.first`) : arrêt, rapport à l'orchestrateur, aucune assertion ni ligne de `lib/` touchée. Le catalogue des ennemis et `docs/ROADMAP.md` ne se touchent pas (spec §11).

## Review Focus

Les cinq modes d'échec que la spec implique pour la partie 2 et qu'aucun test ne garde encore ; chacun a son test dans la tâche nommée.

1. **Le filet de la vague 3 bouge ailleurs que par la Faiblesse du Squelette** : une ligne d'état dont les PV changent cacherait un écart de jeu sous A35 (spec §9, B179). → **Task 3** : les trois tests `squelette <normal|elite|boss> : deux cycles, critique 0 puis 100` réécrits sur 48 lignes exactement, et la commande de normalisation du Step 4.
2. **Un prix ou une récompense recopié à la main** : l'alpha payé 55,2 (son invocation non résolue) ou 157 (le prix × l'empreinte), un `xp` ou un `gold` qui ne suit pas B130, le Squelette payé 55 XP. → **Task 4** : `B130 sur les dix-sept ennemis livres : …, l Orc et le Squelette exceptes` (l'alpha à 78,5 par l'invocation que le registre résout).
3. **Un vrai fichier qui se lit autrement que la spec** : un Loup qui annonce « 6×2 » (A2), une clé de nom ou de pluriel mal écrite, une règle de fiche que seuls des ennemis de test ont prouvée. → **Task 4** : `les vrais fichiers : la regle du Loup et celle de l alpha, la phrase de l invocation et le Brise-armure, FR et EN`.
4. **Un trait de meute mal placé** : un porteur de `pack` qui n'invoque pas serait lu « orphelin » ; un invoqué qui porte son propre `pack` en recevrait un second par `withTraits`. Rien ne le refuse au chargement (S8). → **Task 2** : `resolveSummons : un porteur de pack qui n invoque pas, un invoque qui en porte un, leves ensemble`.
5. **Un sprite qui passe la règle tolérante et non la stricte** (spec §4.8) — et le sprite remplacé du Squelette lu dans un `build/unit_test_assets` périmé : l'ancien (166 × 286) passe la règle stricte, seule sa taille le trahit. → **Task 1** : `les sept sprites du tier 2 : la regle stricte, sans tolerance`, qui vérifie aussi la taille de chaque image contre le canevas de §4.8, après `rm -rf build/unit_test_assets`.

Gardés par une étape et non par un test : chaque sprite relu dans l'arc (Task 1, Step 5) ; `build/unit_test_assets` vidé avant de croire un test des vrais assets.

## Décisions du plan

Classe T, tranchées par l'arbre du fichier d'orchestration §5 (`docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md` ; « le brainstorm » s'y lit « le cadrage »). Aucune n'est visible du joueur. Aucune question P ni D n'est née en écrivant.

| # | Question | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---:|
| D1 | L'ordre et le découpage | Les données avant les sprites (le contrôle d'intégrité veut les deux images de chaque ennemi chargé) ; le Squelette avec les six (un relecteur ne pourrait refuser le filet et garder les six) ; S8 en fin (les vraies données entreraient avant les fautes qu'elles doivent respecter) | Sprites et `sync_assets` (1), S8 (2), le Squelette (3), les six et le pluriel du Rat (4), la vérification (5). À la fin de la Task 1, six dossiers n'ont que leurs images, que le chargeur ignore (`enemies/*/enemy.json`) ; le pluriel du Rat entre avec l'alpha, sans quoi le registre lève sa faute (B180) | Spec §10, puis 8 |
| D2 | Le contrôle strict des sept sprites | Le passer par le registre (aucune donnée avant la Task 4 : le test ne pourrait rougir à la tâche qui pose les images) ; un paramètre du test tolérant (deux règles dans un test) | Un test neuf sur les sept ids écrits en clair, chemins `assets/data/enemies/<id>/sprite.png` et `sprite_shadow.png`, par `_spriteFaults` à ses défauts stricts, et la taille de chaque image égale au canevas de §4.8 ; le test tolérant des dix-sept ne change pas | Spec §4.8, puis 8 |
| D3 | Où l'export et l'arc écrivent leur travail | `art_src/tools/.work/`, le défaut d'`aseprite_io.py:13` | `ART_WORK` vers `build/art_work` (ignoré, `.gitignore:33`) ; l'arc vers `build/arc_vague5/` | Contraintes (D5 de la vague 4) |
| D4 | Comment relire chaque sprite dans l'arc | Le jeu lancé (le test M1 du propriétaire) ; `creature_arc.py` sur les PNG exportés (son mode PNG pose les pieds au dernier pixel opaque) | `creature_arc.py` sur les sept sources, deux poses, le Rat alpha dans les deux (place 0 au bord, place 3) | 7, puis 8 (D4 de la vague 4) |
| D5 | **S8, l'écriture des acteurs dans `enemyActions`** (`turn_phase_manager.dart:227-248`) | (b) l'écrire à la fin de `resolveEnemyStatuses` : le gel quitterait « le premier pas » d'A21, et les tests qui itèrent `enemyActions` sans `resolveEnemyStatuses` perdraient leurs acteurs ; (c) une méthode d'ouverture appelée par Flame : un rappel neuf dans `HerosDraftGame` et `GameScreen` | **Garder l'écriture au premier pas du `sync*`** (un appel sans itération n'écrit rien ; un invoqué entré pendant la passe n'entre pas dans `phaseActorIds`) ; le commentaire de la méthode le dit, un test le garde. Une seconde itération dans une même phase n'a aucun chemin aujourd'hui (Flame itère une fois, `heros_draft_game.dart`, `_playEnemyPhase`) | 1 (A21 : « fige au premier pas », « la liste figée s'écrit dans `CombatState` »), puis 7 |
| D6 | **S8, les deux fautes de `pack`** | Les refuser dans `EnemyData.fromJson` (il ne sait pas qui est invoqué) ; deux contrôles indépendants (un invoqué qui porte `pack` n'invoque pas : il serait nommé deux fois) | Dans `resolveSummons`, levées avec les autres par `loader.fault`, une faute par fautif, la plus précise : l'invoqué au `pack` est nommé par son invocateur, qui reste sans lien comme pour les fautes d'aujourd'hui ; le porteur de `pack` qui n'invoque pas et que personne n'invoque, par lui-même | 5 (A15 : les fautes croisées au registre), puis 6 |
| D7 | **S8, le rappel Flame `onEnemyKilled`** | Le garder (il n'est jamais appelé : un chemin mort qui contournerait l'exclusion de l'invoqué s'il l'était) | Le retirer : le champ et le paramètre de `HerosDraftGame` (`heros_draft_game.dart:296`, `:411`), le câblage de `GameScreen` (`game_screen.dart:336-338`), les cinq `onEnemyKilled: () {},` des tests qui construisent le jeu | 5 (pas de code mort ; B178 : une seule exclusion, dans `cleanDeadEnemies`) |
| D8 | Le parcours des ennemis livrés devant l'invocation | Sauter les intentions `summon` | `readEverywhere(…, caster: carrier)` : chaque intention se lit portée par son propre ennemi, comme au jeu ; sans lanceur, la phrase d'une invocation lève (`summon!`, `intent_texts.dart:195-199`) | 6, puis 8 |
| D9 | Le test de B130 réécrit deux fois (Tasks 3 et 4) | Une seule tâche pour le Squelette et les six (D1) | La Task 3 y fait du Squelette une exception à onze ; la Task 4 l'étend à dix-sept | 8 |
| D10 | L'ordre des clés d'un fichier neuf | Un autre | Celui de l'alpha de spec §4.1, `traits` avant `intents` ; dans une intention, `when` ou `weight`, puis `name_fr`, `name_en`, puis `effects` ; le Squelette ne change que son `intents` ; le Rat gagne `name_plural_en` puis `name_plural_fr` après `name_fr` | Spec §4.1, puis 8 |

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 04/12 sur `3204b1b2`, l'export et l'arc lancés à blanc vers le dossier temporaire de la session (`ART_WORK` compris : rien n'a été écrit sous `assets/` ni sous `art_src/`) :

- **Les sept sources existent, deux calques chacune, `Ombre` et `Créature`** ; leurs canevas sont ceux de §4.8. Les quatorze exports passent `--taille` ; aucun alpha hors de 0 et 255 ; **chaque créature finit exactement en `h − 13`**, chaque ombre touche les 12 dernières rangées : le contrôle strict passe, sans marge. Le Squelette d'aujourd'hui (166 × 286) le passe aussi : d'où la taille au test strict (Task 1, Step 2).
- **L'arc** (`creature_arc.py`) : aucune barre de PV sous la barre du haut ; le Squelette au centre laisse 139 pixels, le moins de tous.
- **Les références de spec §9 ont bougé** : le test tolérant des ennemis est `referential_integrity_test.dart:687-702`, `_spriteFaults` `:766-780`, `_spriteFaultsOf` `:783-822` ; le cycle du Squelette `enemy_intent_test.dart:452-459` (spec : `:381-388`) ; le parcours et ses `hasLength(enemy.traits.length)` `:1232-1267`, ses deux ensembles de garde `:1279-1300` (spec : `:794-815`, `:829-849`) ; `test/encounter_system_test.dart:649-658`, `:660-686`, `:811-823` (spec : `:648-657`, `:659-685`, `:767`).
- **Les comptes en dur de §9 sont incomplets** : outre `real_bundle_load_test.dart:129`, le même fichier compte 150 fichiers d'entité (titre `:26`) et 11 `enemy.json` (`:57-66`), et liste les ids des images (`:91-103`) ; `entity_id_convention_test.dart:72-81` (150), `audio/audio_catalogue_test.dart:53-55` (103), `flame_image_prefix_test.dart:57`, `:65-69` (34 images : quatorze sprites, quatorze ombres, cinq marques, le décor). À dix-sept ennemis : 156, 17, 156, 109, **46**.
- **Le parcours des ennemis livrés lèverait sur l'alpha** (D8) : `readEverywhere` lit l'intention portée par la Sonde, sans invocation résolue.
- **Le filet du Squelette bouge de 48 lignes** : son `play()` n'appelle ni `startTurn` ni `startEnemyTurn`, si bien que la Faiblesse posée sur le héros ne vieillit jamais dans la trace. Par trace (six : trois combats, critique 0 et 100) : les deux lignes de lecture de t1 et de t3 (la pastille `f0252/ffe040fb/1/false/false` après la première, la phrase du complément), et les quatre lignes d'état (le seul champ `statuts` du héros) ; aucun PV ne change, la Faiblesse du héros ne touchant que ses coups.
- **`registry.enemies.first` reste `araignee_venimeuse`** (A33) : les dix-sept ids triés sont `araignee_venimeuse`, `corbeau_charognard`, `gobelin`, `golem_argile`, `harpie`, `kobold_eclaireur`, `loup_ombres`, `orc`, `rat`, `rat_alpha`, `slime`, `slime_braise`, `slime_givre`, `slime_orage`, `squelette`, `voleur_cryptes`, `zombie_enrage`.

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `assets/data/enemies/{rat_alpha,zombie_enrage,loup_ombres,voleur_cryptes,golem_argile,harpie}/sprite.png`, `sprite_shadow.png` *(neufs)* | 1 | Les six sprites neufs et leurs ombres |
| `assets/data/enemies/squelette/sprite.png`, `sprite_shadow.png` | 1 | Remplacés par le sprite du tier 2 |
| `pubspec.yaml` (`assets:`) | 1 | Six lignes `- assets/data/enemies/<id>/`, par `sync_assets` |
| `test/unit/referential_integrity_test.dart` | 1 | Le contrôle strict des sept |
| `lib/services/game_data_service.dart` (`resolveSummons`, `:247-285`) | 2 | Les deux fautes de `pack` |
| `lib/game/heros_draft_game.dart`, `lib/ui/screens/game_screen.dart` | 2 | Le rappel mort retiré |
| `lib/game/controllers/combat/turn_phase_manager.dart` (commentaire d'`enemyActions`, `:227-233`) | 2 | La décision D5, dite |
| `test/unit/summon_test.dart` | 2 | Les fautes de `pack` ; les acteurs au premier pas |
| `test/unit/{combat_tap_forwarding,flame_image_prefix,hand_pose_animation,heros_draft_game_targeting}_test.dart` | 2 (et 4 pour `flame_image_prefix`) | L'argument retiré (2) ; le compte des images (4) |
| `assets/data/enemies/squelette/enemy.json` | 3 | La Faiblesse (A35) |
| `test/unit/enemy_phase_characterization_test.dart` | 3 | Les six traces du Squelette |
| `test/encounter_system_test.dart`, `test/unit/enemy_intent_test.dart` | 3, 4 | Prix, B130, `carriesEffect`, cycle, parcours (3) ; B130 à dix-sept, les six, le parcours (4) |
| `assets/data/enemies/<id>/enemy.json` *(six, neufs)* ; `assets/data/enemies/rat/enemy.json` | 4 | Les six ennemis de §4.6 ; le pluriel du Rat |
| `test/unit/enemy_sheet_view_test.dart`, `real_bundle_load_test.dart`, `entity_id_convention_test.dart`, `audio/audio_catalogue_test.dart` | 4 | La règle sur les vrais fichiers ; l'invocation du vrai registre ; les comptes en dur |

---

### Task 1: Les sept sprites du tier 2 et les six dossiers

**Files :**
- Create : `assets/data/enemies/<id>/sprite.png` et `sprite_shadow.png` pour `rat_alpha`, `zombie_enrage`, `loup_ombres`, `voleur_cryptes`, `golem_argile`, `harpie`
- Modify : `assets/data/enemies/squelette/sprite.png`, `sprite_shadow.png` (remplacés) ; `pubspec.yaml` (`assets:`)
- Test : `test/unit/referential_integrity_test.dart` (un test, après le test tolérant `:687-702`)

**Interfaces :**
- Consumes : `_spriteFaults(String id, String sprite, String shadow, {bool allowEmptyShadow = false, int maxBelowFloor = 0})` (`:766`), à ses défauts ; `_decode(String path) → (int, int, ByteData)` (`:750`), pour la taille.
- Produces : les quatorze images sous `assets/data/enemies/` ; les six dossiers déclarés au `pubspec.yaml`. Aucun ennemi neuf n'est encore chargé.

Les commandes d'export se lancent depuis `art_src/tools/`, dans un shell bash, chacune précédée de `export ART_WORK="$(cd ../.. && pwd -W)/build/art_work";` (D3). Aseprite se trouve seul (`aseprite_io.py:14-17`) ou par `ASEPRITE_PATH`.

| Source (`../sprites/`) | Id (`../../assets/data/enemies/<id>/`) | `--taille` |
|:---|:---|:---:|
| `rat/tier_2/rat_alpha.aseprite` | `rat_alpha` | `162x196` |
| `squelette/tier_2/squelette.aseprite` | `squelette` (remplace) | `183x316` |
| `zombie/tier_2/zombie.aseprite` | `zombie_enrage` | `188x286` |
| `loup/tier_2/loup.aseprite` | `loup_ombres` | `103x256` |
| `voleur/tier_2/voleur.aseprite` | `voleur_cryptes` | `217x286` |
| `golem/tier_2/golem.aseprite` | `golem_argile` | `200x286` |
| `harpie/tier_2/harpie.aseprite` | `harpie` | `184x226` |

- [ ] **Step 1 : l'arbre avant.** `git status --short` → hors les deux fichiers du propriétaire (`docs/.obsidian/workspace.json`, `docs/possible_upgrades/upgrade_ideas.md`), rien d'autre modifié (un fichier régénéré se restaure) ; `ls assets/data/enemies` → les onze d'aujourd'hui.
- [ ] **Step 2 : le test rouge.** `les sept sprites du tier 2 : la regle stricte, sans tolerance (spec 4.8)` — pour chaque id de `golem_argile`, `harpie`, `loup_ombres`, `rat_alpha`, `squelette`, `voleur_cryptes`, `zombie_enrage`, `_spriteFaults(id, 'assets/data/enemies/$id/sprite.png', 'assets/data/enemies/$id/sprite_shadow.png')` sans tolérance, et pour chacune des deux images, `_decode` → `(w, h)` égal au canevas de spec §4.8 — la colonne `--taille` du tableau ci-dessus, écrite en clair dans le test (`squelette` 183 × 316 : l'ancien, 166 × 286, passe la règle stricte : seule la taille le voit) ; les fautes réunies, taille comprise (`'<id> → <fichier> : <w>x<h> au lieu de <W>x<H>'`), `isEmpty` (`reason` : leur liste). Un commentaire : la règle stricte des héros et la taille du canevas, appliquées aux seuls sprites du tier 2 ; les dix-sept restent sous la règle tolérante. `flutter test test/unit/referential_integrity_test.dart` → ce seul test rouge, sur un asset introuvable des six ids neufs.
- [ ] **Step 3 : l'export.** Pour chaque ligne du tableau, `python export_jeu.py ../sprites/<source> ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <LxH>`, puis la même avec `--calques Ombre` vers `sprite_shadow.png`. Chacune affiche « exportés : <calque demandé>, laissés : <l'autre> », puis `<cible> : <LxH>` ; une « taille refusée » arrête la tâche (rapport, aucune retouche).
- [ ] **Step 4 : `sync_assets`.** Depuis la racine : `dart run tool/sync_assets.dart`, puis `dart run tool/sync_assets.dart --check` → sortie 0. `git diff -- pubspec.yaml` → six lignes ajoutées, rien d'autre : `- assets/data/enemies/golem_argile/`, `harpie/`, `loup_ombres/`, `rat_alpha/`, `voleur_cryptes/`, `zombie_enrage/`, rangées parmi les onze ; le champ `version:` intact.
- [ ] **Step 5 : chaque sprite relu dans l'arc (D4).** Ni un test automatique, ni le test M1 du propriétaire. Depuis `art_src/tools/`, avec le même `ART_WORK`, `mkdir -p ../../build/arc_vague5`, puis :
  - `python creature_arc.py ../../build/arc_vague5/a 0=../sprites/rat/tier_2/rat_alpha.aseprite 1=../sprites/zombie/tier_2/zombie.aseprite 2=../sprites/squelette/tier_2/squelette.aseprite 3=../sprites/loup/tier_2/loup.aseprite 4=../sprites/voleur/tier_2/voleur.aseprite`
  - `python creature_arc.py ../../build/arc_vague5/b 1=../sprites/golem/tier_2/golem.aseprite 2=../sprites/harpie/tier_2/harpie.aseprite 3=../sprites/rat/tier_2/rat_alpha.aseprite`

  **Aucune ligne ne porte** « la barre de PV passerait sous la barre du haut » (mesuré le 04/12 : 139 pixels pour le Squelette au centre, plus pour les autres). L'implémenteur ouvre les huit images (`build/arc_vague5/{a,b}_{forest,dungeon,graveyard,gros_plans}.png`) et écrit dans son rapport, sprite par sprite, ce qu'il a vu ; le relecteur rouvre les mêmes. **Ce qu'il doit voir**, pour chacun des sept : la créature entière, posée sur l'arc à sa place, les pieds sur le sol, l'ombre sous les pieds ; ni fond, ni rectangle, ni liseré ; le Squelette le plus haut ; le Squelette sous son dessin neuf, celui de `art_src/sprites/squelette/tier_2/squelette_brief.md` (l'outil lit les sources : le remplacement en jeu se lit au Step 6). Un écart n'est pas corrigé ici : il devient une question P, posée au propriétaire par l'orchestrateur.
- [ ] **Step 6 : vérifier.** `rm -rf build/unit_test_assets` ; `flutter test test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/real_bundle_load_test.dart test/unit/sync_assets_test.dart` → verts ; `git status --short -- art_src` → vide ; `git status --short -uall -- assets` → deux ` M` (les images du Squelette) et douze `??`, rien d'autre ; `dart analyze` → `No issues found!` ; `flutter test` → **2456** (2455 + 1).
- [ ] **Step 7 : commit.** `git add assets/data/enemies pubspec.yaml test/unit/referential_integrity_test.dart` ; `feat(bestiaire): les sept sprites du tier 2 exportes, six dossiers d ennemis declares`.

### Task 2: Les trois fragilités de la partie 1 (S8)

**Files :**
- Modify : `lib/services/game_data_service.dart:247-285` (`resolveSummons` et son commentaire) ; `lib/game/heros_draft_game.dart:296`, `:411` ; `lib/ui/screens/game_screen.dart:336-338` ; `lib/game/controllers/combat/turn_phase_manager.dart:227-233` (commentaire seul)
- Imports neufs : `import '../models/enemy_trait.dart';` dans `game_data_service.dart` (imports relatifs) et `import 'package:roguelike_card_game/models/enemy_trait.dart';` dans `summon_test.dart` (`PackTrait` ; sans lui, le Step 2 rougit au chargement, non à l'assertion)
- Test : `test/unit/summon_test.dart` (deux tests) ; `test/unit/combat_tap_forwarding_test.dart:108`, `flame_image_prefix_test.dart:26`, `hand_pose_animation_test.dart:40`, `heros_draft_game_targeting_test.dart:126`, `:178` (l'argument retiré)

**Interfaces :**
- Consumes : `resolveSummons(List<EnemyData>) → ({List<EnemyData> enemies, List<String> faults})` ; `PackTrait(int value)` ; `EnemyData.withTraits`, `summonSpec` ; les fixtures `summonerSansLien`, `ratTest`, `slimeTest`, `leader()`, `pose(…)`, `ids()` de `summon_test.dart` / `summon_fixtures.dart` ; `CombatController.enemyActions()`, `resolveEnemyIntent`, `CombatState.phaseActorIds`.
- Produces : deux fautes de plus dans `resolveSummons`, aux textes exacts ``'`<id>` porte `pack` sans invoquer'`` et ``'`<invoqué>`, invoqué par `<id>`, porte `pack`'`` ; `HerosDraftGame` sans `onEnemyKilled`.

- [ ] **Step 1 : les deux tests**, dans `summon_test.dart` :
  1. groupe `La resolution au registre (A15)` : `resolveSummons : un porteur de pack qui n invoque pas, un invoque qui en porte un, leves ensemble (S8)` — `resolveSummons([slimeTest.withTraits(const [PackTrait(1)]), summonerSansLien, ratTest.withTraits(const [PackTrait(1)])])` → `faults` vaut exactement ``['`slime_test` porte `pack` sans invoquer', '`rat_test`, invoqué par `meneur_test`, porte `pack`']`` (ordre de la liste d'entrée) ; l'invocateur fautif reste sans lien (`summon` nul).
  2. groupe `L echelle, la strategie et les acteurs de la phase` : `enemyActions : les acteurs s ecrivent au premier pas, non a l appel, et l invoque n y entre pas (S8)` — `pose([leader()], phase: TurnPhase.enemy)` ; `final actions = combat.enemyActions()` → `phaseActorIds` `isNull` ; `final it = actions.iterator`, `it.moveNext()` `isTrue` → `phaseActorIds` `['S']` ; `combat.resolveEnemyIntent('S')` → `ids()` `hasLength(2)`, `phaseActorIds` toujours `['S']` ; `it.moveNext()` `isFalse` → `phaseActorIds` toujours `['S']` (la liste figée au premier pas : l'invoqué n'y entre pas, même la passe finie).
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/summon_test.dart` → le test 1 rouge (`faults` vide), rien d'autre ; le test 2 est **vert dès l'écriture** : il garde la décision D5, qui ne change aucun comportement.
- [ ] **Step 3 : les fautes (D6).** Dans `resolveSummons`, les ids invoqués se relèvent d'abord (le `summonSpec` de chaque ennemi) ; puis un ennemi sans `summonSpec` qui porte un `PackTrait` et dont l'id n'est pas invoqué lève la première faute ; un invoqué résolu qui porte un `PackTrait` lève la seconde, à son invocateur, qui reste sans lien. Le commentaire de la fonction (`:247-251`) nomme les cinq fautes.
- [ ] **Step 4 : le rappel mort (D7).** Retirer le champ `onEnemyKilled` de `HerosDraftGame` et son paramètre, le câblage de `GameScreen`, et l'argument `onEnemyKilled: () {},` des cinq constructions de tests.
- [ ] **Step 5 : la décision D5, dite.** Le commentaire d'`enemyActions` précise : les acteurs s'écrivent au premier pas — le corps d'un `sync*` ne court qu'au premier `moveNext` —, un appel sans itération n'écrit rien, et un ennemi entré pendant la passe n'y entre pas (A21). Aucune ligne de code ne change.
- [ ] **Step 6 : vérifier.** `flutter test test/unit/summon_test.dart` → vert ; `git grep -n "onEnemyKilled" -- lib/game/heros_draft_game.dart lib/ui/screens/game_screen.dart test/unit/combat_tap_forwarding_test.dart test/unit/flame_image_prefix_test.dart test/unit/hand_pose_animation_test.dart test/unit/heros_draft_game_targeting_test.dart` → vide ; `git grep -n "runController.onEnemyKilled()" -- lib` → une ligne, dans `cleanDeadEnemies` (`combat_controller.dart`) ; `git diff -U0 -- lib/game/controllers/combat/turn_phase_manager.dart | grep '^[-+]' | grep -v '^[-+]\s*///' | grep -v '^\(---\|+++\)'` → vide (le commentaire seul) ; `dart analyze` → `No issues found!` ; `flutter test` → **2458** (2456 + 2).
- [ ] **Step 7 : commit.** `git add` des neuf fichiers par chemin ; `fix(bestiaire): les fautes de meute au registre, le rappel mort retire, les acteurs de la phase gardes`.

### Task 3: Le Squelette pose la Faiblesse

Le Squelette garde son id, son dossier, ses PV, ses dégâts, son critique, son XP et son or (A35, A34) ; sa première intention devient « Attaque 8 + Faiblesse 1 (1 tour) », sa seconde reste « Attaque 10 » (B179) ; son prix passe de 53,1 à 59,1 et son `carriesEffect` à vrai (spec §4.7).

**Files :**
- Modify : `assets/data/enemies/squelette/enemy.json` (`intents` seul)
- Test : `test/unit/enemy_intent_test.dart:452-459`, `:1279-1300` ; `test/encounter_system_test.dart:649-658`, `:660-686`, `:811-823` ; `test/unit/enemy_phase_characterization_test.dart:355-393`, `:664-702`

**Interfaces :**
- Consumes : la ligne étendue `apply_status` `weakness` → `hero`, durée exigée, payante, et `ApplyStatusStrategy` (partie 1, Task 2) ; la pastille `trending_down_rounded` (`0xf0252`) en `purpleAccent` (`0xFFE040FB`) ; `intentAttackAfflictExplanation`, `sheetIntentAttackAfflict`.
- Produces : la première intention du Squelette, `{ "effects": [ { "type": "damage", "value": 8, "target": "hero" }, { "type": "apply_status", "statusId": "weakness", "value": 1, "duration": 1, "target": "hero" } ] }` ; le reste du fichier mot pour mot.

**Réécrits sans changer le compte (8)** :
- `les quatre ennemis livres : leurs intentions telles que la spec 4.4` (`enemy_intent_test.dart:430`) : seule l'attente du Squelette (`:452-459`) change — sa première intention porte `damage(8)` puis le complément ci-dessus, en `Map`.
- `chaque intention et chaque trait de chaque ennemi livre sont lus` (`:1232`) : l'ensemble des ids à deux effets (`:1292-1299`) gagne `squelette`.
- `les quatre ennemis d aujourd hui : leur prix, le Gobelin a 39 avec son larcin` (`encounter_system_test.dart:649`) devient `…, le Gobelin a 39 avec son larcin, le Squelette a 59,1 avec sa Faiblesse` — `squelette` → `closeTo(59.1, 0.01)` ; les trois autres inchangés.
- `B130 sur les onze ennemis livres : … l Orc excepte` (`:660`) devient `… l Orc et le Squelette exceptes` — `squelette` → 59,1 ; l'XP et l'or ne se vérifient que hors de `orc` et `squelette` ; `(squelette.xp, squelette.gold)` → `(50, 15)` (A34), à côté de l'Orc.
- `carriesEffect : … des quatre ennemis d aujourd hui, le Gobelin seul` (`:811`) devient `… le Gobelin et le Squelette` — `gobelin` et `squelette` `isTrue`, `slime` et `orc` `isFalse`.
- Les trois tests `squelette <normal|elite|boss> : deux cycles, critique 0 puis 100` du filet : leurs six traces dans `_measured`, ré-enregistrées par le message `reason` du test (le littéral prêt à recopier, `:175-181`). **Seules 48 lignes changent**, par la seule Faiblesse : (a) les lignes de lecture de t1 et de t3 (FR et EN), où `;f0252/ffe040fb/1/false/false` suit la première pastille, et où les deux phrases gagnent le complément — `:356` devient `t1 fr | e293/ffff7675/8/false/false;f0252/ffe040fb/1/false/false | Attaque : 8 | À son tour, Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse. | Attaque | Attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse.`, et en anglais `damage.` devient `damage and apply 1 Weakness.` ; à l'élite et au boss, les valeurs et les libellés d'aujourd'hui, la pastille de Faiblesse à 1 (une valeur hors dégâts ne suit pas l'échelle) ; (b) les quatre lignes d'état, dont **seul le champ `statuts` du héros** change. `cycleLengths` (`:38`) ne change pas.

- [ ] **Step 1 : les attentes d'abord.** Réécrire les cinq tests hors du filet comme ci-dessus.
- [ ] **Step 2 : faire rougir.** `rm -rf build/unit_test_assets` ; `flutter test test/encounter_system_test.dart test/unit/enemy_intent_test.dart` → les cinq rouges, rien d'autre.
- [ ] **Step 3 : la donnée**, puis le filet. L'intention du Squelette, à la valeur ci-dessus ; `flutter test test/unit/enemy_phase_characterization_test.dart` → les trois tests du Squelette rouges, eux seuls ; recopier chaque trace du message `reason` dans `_measured`, en retirant les deux espaces dont la sortie de `flutter test` indente chacune de ses lignes. Chaque test s'arrête au premier écart, `crit0` : la ré-écriture se fait en deux tours — les trois `crit0` recopiés, le fichier relancé, puis les trois `crit100` que ce second passage montre.
- [ ] **Step 4 : vérifier.** Les trois fichiers → verts. Le diff du filet, ligne à ligne : `git diff --numstat -- test/unit/enemy_phase_characterization_test.dart` → `48	48` ; `git diff -U0 -- test/unit/enemy_phase_characterization_test.dart | grep -c '^-t[13] \(fr\|en\) |'` → `24`, la même avec `'^-t[24] \(fr\|en\) |'` → `0`, avec `'^-t[1-4] |'` → `24` et `'^+t[1-4] |'` → `24` ; `git diff -U0 -- test/unit/enemy_phase_characterization_test.dart | grep '^[-+]t[1-4] |' | sed -E 's/statuts [^|]*charges/statuts charges/' | sed 's/^[-+]//' | sort | uniq -u` → vide (chaque ligne d'état ne change que par `statuts`) ; `git diff -U0 -- test/unit/enemy_phase_characterization_test.dart | grep '^+t[13] \(fr\|en\) |' | grep -vc ';f0252/ffe040fb/1/false/false |'` → `0` ; `grep -c 'Squelette attaquera le héros pour 8 dégâts et lui posera 1 Faiblesse\.' test/unit/enemy_phase_characterization_test.dart` → `4` (spec §6.2) ; `git diff --stat -- assets` → `squelette/enemy.json` seul ; `dart analyze` → `No issues found!` ; `flutter test` → **2458**.
- [ ] **Step 5 : commit.** `git add assets/data/enemies/squelette/enemy.json test/unit/enemy_intent_test.dart test/encounter_system_test.dart test/unit/enemy_phase_characterization_test.dart` ; `feat(bestiaire): le Squelette pose la Faiblesse`.

### Task 4: Les six ennemis neufs du tier 2 et le pluriel du Rat

**Files :**
- Create : `assets/data/enemies/{rat_alpha,zombie_enrage,loup_ombres,voleur_cryptes,golem_argile,harpie}/enemy.json`
- Modify : `assets/data/enemies/rat/enemy.json` (deux clés)
- Test : `test/unit/enemy_intent_test.dart` (un test ; `:1232-1300`), `test/unit/enemy_sheet_view_test.dart` (un test), `test/unit/real_bundle_load_test.dart` (un test ; `:26`, `:57-66`, `:91-103`, `:129`), `test/encounter_system_test.dart:660-686`, `test/unit/entity_id_convention_test.dart:72-81`, `test/unit/audio/audio_catalogue_test.dart:53-55`, `test/unit/flame_image_prefix_test.dart:57`, `:65-69`

**Interfaces :**
- Consumes : de la partie 1, `EnemyData.summon` (`SummonLink` : `.enemy`, `.max`), `pluralName(String locale)`, `EnemyIntent.toJson` (`name_fr`, `name_en`, `weight`, `when`, `effects`), `EnemyTrait.toJson`, `EnemySheetView.of(enemy, charges:, l10n:, locale:).intentRule`, `IntentTexts.summonOf(EnemyInstance, String)`, `IntentTexts.explanation(l10n, intent:, enemyName:, summon:)`, `IntentTexts.label(l10n, intent)`, `resolveSummons`, la fixture `instance(EnemyData, {String? id, int act = 1})` ; les images (Task 1), les fautes de `pack` (Task 2), le Squelette (Task 3).
- Produces : dix-sept ennemis au registre, triés par id (la liste de la re-mesure).

**Les six fichiers** — la forme de l'alpha de spec §4.1, clés dans l'ordre de D10 ; pour tous : `"tier": 2`, `spritePath` et `shadowPath` sur leur id, aucun `place`, aucune clé `sfx`. Valeurs de §4.6 et B179, XP et or de §4.7 (B130) :

| Id | `name_fr` · `name_en` | `maxHp` · `baseDamage` · `critChance` | `xp` · `gold` | `intents`, dans l'ordre | `traits` |
|:---|:---|:---:|:---:|:---|:---|
| `rat_alpha` | Rat alpha · Alpha Rat | 24 · 6 · 10 | 75 · 20 | `when: can_summon`, `summon` `enemyId` `rat`, `value` 1, `max` 2, `self` ; puis `name_fr` Morsure, `name_en` Bite, `damage` 6 | `[{ "type": "pack", "value": 1 }]` |
| `zombie_enrage` | Zombie enragé · Raging Zombie | 26 · 5 · 10 | 50 · 15 | `damage` 5 + `apply_status` `poison` 2, `duration` 3 ; `damage` 7 + `poison` 1, `duration` 3 | — |
| `loup_ombres` | Loup des ombres · Shadow Wolf | 18 · 6 · 20 | 45 · 14 | `weight` 2, Morsures · Bites, `damage` 3, `hits` 2 ; `weight` 1, Croc · Fang, `damage` 9 | — |
| `voleur_cryptes` | Voleur des cryptes · Crypt Thief | 20 · 6 · 10 | 50 · 15 | `break_armor` 8 ; `damage` 6 | — |
| `golem_argile` | Golem d'argile · Clay Golem | 30 · 12 · 10 | 60 · 17 | `armor` 10, `self` ; `damage` 12 | — |
| `harpie` | Harpie · Harpy | 20 · 6 · 10 | 50 · 15 | `damage` 6 + `apply_status` `vulnerable` 1, `duration` 2 ; `damage` 7 | — |

Tout `damage`, `break_armor` et statut posé vise `hero` ; un complément suit son coup dans le même `effects` ; une ligne « — » n'écrit pas la clé. Le Rat gagne `"name_plural_en": "rats"` et `"name_plural_fr": "rats"` (§4.1, B180), rien d'autre.

**Les tests ajoutés (3)** :
1. `enemy_intent_test.dart`, groupe `EnemyIntent et EnemyData`, après le test des sept ennemis du tier 1 (`:481-613`) : `les six ennemis neufs du tier 2 : leurs valeurs, leurs intentions et leurs traits (spec 4.1, 4.6)` — sur `loadGameDataRegistry(rootBundle)`, pour chacun des six, `(nameFr, nameEn, maxHp, baseDamage, critChance, tier, place, xp, gold)` égale la ligne du tableau (`tier` 2, `place` 1.0) ; `[for (final i in e.intents) i.toJson()]` et `[for (final t in e.traits) t.toJson()]` égalent ses intentions et ses traits, en `Map` ; l'alpha : `summon!.enemy.id` `'rat'`, `summon!.max` 2 ; le Rat : `pluralName('fr')` et `pluralName('en')` valent `'rats'`.
2. `enemy_sheet_view_test.dart` : `les vrais fichiers : la regle du Loup et celle de l alpha, la phrase de l invocation et le Brise-armure, FR et EN (spec 6.2, 6.4)` — sur le registre réel, `instance(…)` à l'acte 1 : le Loup, `intentRule` → `Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3).` / `Picks at random: Bites 3×2 (2 in 3) or Fang 9 (1 in 3).` ; l'alpha seul, `intentRule` → `Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6.` / `Summons while it has fewer than two rats; otherwise, Bite 6.`, et `IntentTexts.explanation` de sa première intention, `summon: IntentTexts.summonOf(alpha, locale)` → `À son tour, Rat alpha invoquera un Rat à ses côtés (il en a 0 sur 2).` / `On its turn, Alpha Rat will summon a Rat at its side (it has 0 of 2).` ; le Voleur, `IntentTexts.label` de sa première intention → `Brise-armure : 8` / `Armor Break: 8`.
3. `real_bundle_load_test.dart` : `les invocations du vrai registre : l alpha invoque le Rat livre, deux au plus ; un id inconnu et un invoque qui invoque leves ensemble` — `rat_alpha` : `summon!.enemy.id` `'rat'`, `summon!.max` 2 ; puis `resolveSummons` sur les ennemis du registre où `rat` est remplacé par un Rat lu par `EnemyData.fromJson` qui invoque `slime` (`max` 1 ; un `shadowPath` non vide, exigé par `fromJson` ; l'invocation en cycle, sa seule intention sans `when`, qu'une intention unique refuse), plus un `perdu` qui invoque `inconnu` → `faults` `hasLength(2)`, l'une contenant `` `inconnu` ``, l'autre ``'`rat`, invoqué par `rat_alpha`, invoque à son tour'`` (aucune faute de `pack` : l'alpha porte la meute et invoque, le Rat n'en porte pas).

**Réécrits sans changer le compte (8)** :
- `chaque intention et chaque trait de chaque ennemi livre sont lus` (`enemy_intent_test.dart:1232`) : `carrier` se construit avant la boucle des intentions, et chaque intention se lit par `readEverywhere(intent, registry.charges, caster: carrier)` (D8) ; les gardes — traits : `{'kobold_eclaireur', 'rat_alpha', 'slime_braise', 'slime_givre', 'slime_orage'}` ; deux effets : `+ 'harpie', 'zombie_enrage'` à l'ensemble de la Task 3. L'entrée 🐾 de l'alpha livré tient `hasLength(enemy.traits.length)` par le rôle par défaut (D12 de la partie 1), sans `PackRules.refresh`.
- `B130 sur les onze ennemis livres : …` (`encounter_system_test.dart:660`) devient `B130 sur les dix-sept ennemis livres : le prix de la spec 4.7, l XP aux 5 du dessous, l or a 5 + XP / 5, l Orc et le Squelette exceptes` — `hasLength(17)` ; prix en plus : `rat_alpha` 78,5, `zombie_enrage` 53,5, `loup_ombres` 48,9, `voleur_cryptes` 54,2, `golem_argile` 63,9, `harpie` 54,2.
- `real_bundle_load_test.dart` : le titre `:26` → `le manifeste declare les 156 fichiers d entite, par categorie` ; le compte des `enemy.json` (`:65`) → `17` ; `les images d entites sont declarees, pas seulement presentes` (`:82`) parcourt les dix-sept ids ; `le registre se charge entierement depuis le vrai bundle` : `hasLength(17)` (`:129`).
- `il y a bien 150 fichiers d entite` (`entity_id_convention_test.dart:72`) → `il y a bien 156 fichiers d entite` : `156`, « 17 enemy.json » dans son commentaire et sa raison.
- `tout champ sfx d un JSON de contenu correspond a un son declare` (`audio_catalogue_test.dart:53-55`) : `109`, « 17 ennemis ».
- `les 34 images se chargent sous des cles distinctes egales a leur chemin` (`flame_image_prefix_test.dart:57`) → `les 46 images …` : `hasLength(46)`, « 46 » dans le commentaire `:65`, et « Vingt sprites, vingt ombres, cinq marques, le decor. » en `:67`.

- [ ] **Step 1 : les tests rouges.** Les trois tests ajoutés et les huit réécrits.
- [ ] **Step 2 : faire rougir.** `rm -rf build/unit_test_assets` ; `flutter test test/unit/enemy_intent_test.dart test/unit/enemy_sheet_view_test.dart test/unit/real_bundle_load_test.dart test/encounter_system_test.dart test/unit/entity_id_convention_test.dart test/unit/audio/audio_catalogue_test.dart test/unit/flame_image_prefix_test.dart` → rouges sur les ennemis absents (registre de onze, comptes d'aujourd'hui, gardes du parcours), rien d'autre ; `les images d entites sont declarees, pas seulement presentes` reste vert dès ce step, les images et leurs lignes de `pubspec.yaml` étant posées depuis la Task 1.
- [ ] **Step 3 : les six fichiers et le Rat**, aux valeurs ci-dessus.
- [ ] **Step 4 : vérifier.** `rm -rf build/unit_test_assets` ; les sept fichiers du Step 2 → verts ; sans être touchés, `flutter test test/unit/content_editor/shipped_entities_round_trip_test.dart test/unit/content_editor/entity_descriptor_test.dart test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/enemy_phase_characterization_test.dart test/unit/sync_assets_test.dart test/unit/tier_marks_test.dart` → verts (l'éditeur réécrit les sept fichiers et le Rat à l'identique, clés neuves comprises ; les dix-sept passent la règle tolérante) ; un rouge ailleurs sur les vrais fichiers → arrêt (contraintes) ; `dart run tool/sync_assets.dart --check` → sortie 0 ; `git status --short -uall -- assets` → `rat/enemy.json` en ` M` et six `enemy.json` en `??` ; `dart analyze` → `No issues found!` ; `flutter test` → **2461** (2458 + 3).
- [ ] **Step 5 : commit.** `git add` des sept `enemy.json` et des sept fichiers de tests, par chemin ; `feat(bestiaire): les six ennemis neufs du tier 2 et le pluriel du Rat`.

### Task 5: La vérification finale

Aucun code ; un correctif éventuel retourne à la tâche qui possède le fichier, puis ces contrôles se rejouent. Chaque commande qui lit `$BASE` commence par `BASE=3204b1b2;` ; celle qui lit `docs/` part de `$T1^` (Step 3).

- [ ] **Step 1 : l'analyse et la suite.** `rm -rf build/unit_test_assets` ; `dart analyze` → `No issues found!` ; `flutter test` → `+2461: All tests passed!` ; `dart run tool/sync_assets.dart --check` → sortie 0.
- [ ] **Step 2 : ce qui change sous `assets/data/` (spec §11).** `git diff --name-status $BASE -- assets/data` → exactement 18 `A` (les six dossiers neufs : `enemy.json`, `sprite.png`, `sprite_shadow.png`) et 4 `M` (`squelette/` : `enemy.json`, `sprite.png`, `sprite_shadow.png` ; `rat/enemy.json`) ; `git diff $BASE -- pubspec.yaml | grep '^[-+] '` → les six lignes `+    - assets/data/enemies/<id>/`, rien d'autre.
- [ ] **Step 3 : ce qui ne change pas.** Ce contrôle lit `docs/`, que les commits de l'orchestrateur touchent entre `$BASE` et la Task 1 (ce plan, ses journaux) : il part du parent du commit de la Task 1 — `T1=$(git log --format=%H -1 --grep '^feat(bestiaire): les sept sprites du tier 2 exportes'); git diff --stat $T1^ -- art_src site assets/data/patch_notes.json docs/ROADMAP.md docs/chantier_bestiaire` → vide ; `git status --short -- art_src` → vide ; `git diff --name-only $BASE -- lib` → exactement `lib/game/controllers/combat/turn_phase_manager.dart`, `lib/game/heros_draft_game.dart`, `lib/services/game_data_service.dart`, `lib/ui/screens/game_screen.dart`.
- [ ] **Step 4 : une seule exclusion, aucun écran.** `git grep -n "runController.onEnemyKilled()" -- lib` → une ligne, dans `cleanDeadEnemies` ; aucun test d'écran neuf : `git diff e6c06af2 -- test | grep -c '^+.*testWidgets(' || true` → `0`.
- [ ] **Step 5 : le filet et les assertions.** `git diff --numstat $BASE -- test/unit/enemy_phase_characterization_test.dart` → `48	48`, et la commande de normalisation de la Task 3, Step 4, rejouée sur `$BASE` → vide ; `for f in $(git diff --name-only $BASE -- test); do git diff $BASE -- "$f" | grep -q '^-.*expect(' && echo "$f"; done` → au plus `test/encounter_system_test.dart`, `test/unit/enemy_intent_test.dart`, `test/unit/real_bundle_load_test.dart`, `test/unit/entity_id_convention_test.dart`, `test/unit/audio/audio_catalogue_test.dart`, `test/unit/flame_image_prefix_test.dart` (Tasks 3 et 4).
- [ ] **Step 6 : les tests manuels, rendus à l'orchestrateur.** Aucun ne se joue ici (D77) : le rapport de la tâche rend M1 à M10 (spec §9.2) au rédacteur des tests manuels (orchestration §3.8), M5 (le texte agrégé, le critique du dernier coup, B183) et M7 (la retombée muette, branche différée comprise) en tête, avec le chemin du debug qui y mène (§9.1 : `advanceToNextAct` jusqu'à l'acte 6, puis `spawnEnemy`, qui liste les dix-sept).
- [ ] **Step 7 : l'arbre propre.** `git status --short` ne montre ni `pubspec.lock`, ni les fichiers régénérés de `macos/`, `linux/`, `windows/` (restaurés par `git restore` s'ils paraissent), hors `docs/.obsidian/workspace.json` et `docs/possible_upgrades/upgrade_ideas.md`, laissés au propriétaire. Rien à commiter : la tâche ne fait pas de commit.
