# P-05 vague 4 bis — la sélection du héros — Plan d'implémentation

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development (méthode fixée par l'orchestrateur). Steps use checkbox (`- [ ]`) syntax for tracking. **Pas de worktree** : le checkout principal, sur la branche existante ; l'étape `finishing-a-development-branch` du sous-skill est sautée.

**Goal :** `HeroSelectionScreen` remplace `ClassSelectionScreen` et `StarterDeckDraftScreen` — trois colonnes (la liste des classes, la fiche de la classe choisie, le deck composé sur place) tenues par un état pur, `HeroSelection`, que porte un `Notifier` `autoDispose` ; chaque passif gagne une icône et l'unité de sa valeur avec la Maîtrise, en donnée ; les deux écrans remplacés et ce qu'eux seuls lisaient partent.

**Architecture :** la donnée d'abord (`PassiveData.icon`, `PassiveMastery.unitFr` / `unitEn`, `masteryValues`), puis trois calculs purs sous `lib/game/systems/` — les textes de la carte de passif (`passive_card_texts.dart`), l'état et ses transitions (`hero_selection.dart`, à côté de `StarterDraft` qu'il applique), la scène mise à l'échelle et la règle du portrait (`hero_selection_layout.dart`, à côté de `board_unit.dart` dont il reprend la règle) — et le contrôleur (`hero_selection_controller.dart`). L'interface vient ensuite, sous `lib/ui/widgets/hero_selection/` : la liste et la fiche, puis la colonne du deck et la scène de 1920 × 1024 posée dans un `FittedBox` au facteur `k`, puis la disposition étroite (`k < 0,6`). Le retrait des deux écrans ferme le lot. Aucun champ neuf sur `RunState`, `DeckState` ni `HeroData` ; rien sous `assets/data/` hors des neuf passifs.

**Tech Stack :** Flutter 3.41.6, Riverpod 2.6.1 (`NotifierProvider.autoDispose`, `AutoDisposeNotifier`), `flutter_test`.

**Spec :** `docs/superpowers/specs/2026-12-02-p05-selection-du-heros-design.md`, en entier — décisions §1.1 (**B146 à B163**, cadrage §1.14 et §1.15, qui font foi), arbitrages A1 à A23 (§1.2), état mesuré §2.1, contenu §3 à §14, tests §15 et tests manuels §15.1 (M1 à M17), livraison §16, « Pour le Review Focus du plan ». La disposition fait foi dans l'écran retenu, `docs/presentations/2026-12-01_vague_4bis_selection/retenue.html`. **Ne rouvrir aucun de ces arbitrages.**

Branche : `feat/v0.6.4-bestiaire-tier-1`, sans en créer, un commit par tâche. Base de tests : **2284**, re-mesurée le 02/12 sur `93c1f72a` (`flutter test` → `+2284: All tests passed!`). Total attendu à la fin : **2335**. Toute référence `fichier:ligne` est lue le 02/12 sur `93c1f72a` ; `lib/`, `test/` et `assets/` y sont identiques à `fdc23a3b`, le commit que la spec mesure (`git diff --stat fdc23a3b 93c1f72a -- lib test assets` est vide) : **`BASE=fdc23a3b`** pour toute commande qui compare à l'état de départ, quel que soit le commit d'où l'exécution part.

**Ordre d'exécution : 1 → 2 → … → 10**, strictement : chaque tâche s'écrit sur le code que la précédente a laissé.

| Après la tâche | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Tests ajoutés | 14 | 7 | 15 | 6 | 9 | 0 | 0 | 0 | 0 | 0 |
| `flutter test` | 2298 | 2305 | 2320 | 2326 | 2335 | 2335 | 2335 | 2335 | 2335 | 2335 |

Aucun test n'est retiré. Sont modifiés sans changer le compte : les fixtures JSON de `passive_data_test.dart` et `fixturePassive` (Task 1) ; deux tests de `referential_integrity_test.dart` et trois de `entity_descriptor_test.dart` (Task 1) ; le nom d'un test de `debug_run_test.dart` (Task 9). Aucun test d'écran (`testWidgets`) n'est ajouté (ADR-113, D77).

---

## Contraintes globales

Elles valent pour chaque tâche :

- `dart analyze` doit rendre `No issues found!` et `flutter test` être entièrement vert **à la fin de chaque tâche**.
- Ne rien pousser, n'ouvrir aucune PR, n'invoquer aucun skill de livraison — ni `finishing-a-development-branch`, ni `patch-notes-writer`, ni `memory-bank-sync`.
- Jamais `dart format` ; Write / Edit plutôt que heredoc.
- Les fichiers que `flutter` régénère sont suivis par git — `macos/Flutter/GeneratedPluginRegistrant.swift`, et sous `linux/flutter/` et `windows/flutter/` les `generated_plugin_registrant.*` et `generated_plugins.cmake` : ne jamais indexer leur modification (`git add` par chemin, jamais `git add -A` ni `git commit -a`), **ne pas les restaurer non plus** (ils portent une modification du propriétaire, hors vague, à laisser en place) ; de même `docs/.obsidian/workspace.json` et `docs/possible_upgrades/upgrade_ideas.md`, modifiés par le propriétaire : ni indexés, ni restaurés.
- Après toute retouche d'un fichier ARB : `flutter gen-l10n`, et les trois `lib/l10n/app_localizations*.dart` régénérés entrent dans le commit (ils ne portent aujourd'hui, dans l'arbre, qu'une différence de fins de ligne : la régénération l'absorbe). Tasks 2, 6, 7, 9. « À la suite de la clé `X` » veut dire, dans `app_en.arb`, après le bloc `@X` s'il existe (`@draftDeckSnackbarMaxNeutral` : `app_en.arb:555-559` ; `@heroSelectPickHint` et `@heroSelectLotCount`, que les Tasks 2 et 6 écrivent) ; `passivesLabel` n'en a pas.
- Après une suppression ou un déplacement sous `assets/` : supprimer `build/unit_test_assets` avant de croire un `real_bundle_load_test` rouge (aucun n'est prévu : la Task 1 ne fait que modifier neuf fichiers).
- Tout texte joueur d'un JSON porte `_fr` et `_en` ; un id est le nom de son fichier, en `snake_case` ; un dossier neuf sous `assets/` demande `dart run tool/sync_assets.dart` (aucun n'est prévu).
- Les trois couches de `CLAUDE.md` ne se mélangent pas ; pas de code sans lecteur au dernier commit du lot — entre les Tasks 6 et 9, l'exception D8 (les widgets des Tasks 6 et 7 attendent leurs lecteurs des Tasks 7 à 9 ; les branches `slotWidth == null` et `width == null` de la Task 7 ne servent qu'à la Task 8) —, pas de code mort ; aucun test de widget (D77 : calculs, données, contrôleurs).
- Aucun fichier de `lib/tutorial/` n'est touché (O1, B153), commentaires compris.
- Commits en français, `type(portee): message`, sans accents ni apostrophes, terminés par la ligne `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Ne toucher ni à `assets/data/patch_notes.json`, ni au champ `version:` de `pubspec.yaml`, ni à `site/`.

## Review Focus

Les cinq modes d'échec les plus probables que la spec implique et qu'aucun test du dépôt ne garde encore ; chacun a son test dans la tâche nommée. Les autres trous de « Pour le Review Focus du plan » (spec, fin) sont confiés un à un à leur tâche, ligne « Trous confiés » ; ceux qui ne se voient qu'à l'écran vont aux tests manuels (spec §15.1, et les lignes M18 à M22 que ce plan ajoute, fin du document).

1. **Le premier `autoDispose` du dépôt** : un écran qui lit le fournisseur par `read` dans un geste, sans l'observer, le recrée vide à chaque frame ; un fournisseur qui ne se vide pas ferait repartir une nouvelle partie sur la classe et les cartes de la précédente. → **Task 4** : `le fournisseur vit tant qu on l ecoute et se vide ensuite` (`container.listen`, `sub.close()`, `await container.pump()`) ; **Task 7** : l'écran l'observe (`ref.watch`), code écrit.
2. **`startRun` rejoue les trois appels d'aujourd'hui, dans leur ordre** (`starter_deck_draft_screen.dart:97-105`) : un `initializeStarterDeck` avant `clearDeck` vide le deck ; un `startNewRun` sauté perd le mode debug posé à l'accueil (`run_controller.dart:388-394`). → **Task 4** : `startRun complet : la classe, le passif, les signatures, les cinq cartes`, `startRun d une run de debug : le mode pose a l accueil devient effectif`, `startRun incomplet leve et ne touche ni la run ni le deck`.
3. **Une carte se reconnaît à son `id`, et le quota des neutres qui baisse garde les premières prises** (A5) : `CardData` n'a pas d'`operator ==` (`card_data.dart`, aucun) — un `contains` sur l'instance rate une carte d'un autre registre ; une coupe par ordre d'offre au lieu de l'ordre de prise garderait d'autres neutres. → **Task 3** : `une carte se reconnait a son id`, `de la classe sans passif vers une classe a lot, les trois premieres neutres prises restent`.
4. **`icon` et `unit_*` exigés** : une fixture qui n'écrit pas `icon` (`fixturePassive`, `test/unit/content_editor/fixtures.dart:57-72`) fait lever `entity_validator_test.dart:249`, `:250`, `:565`, `:573`, `:795` ; un `_copyWith` qui oublie `icon` (`passive_data.dart:201-218`) le perd à chaque `withMastery`, donc en combat. → **Task 1** : `withMastery garde l icone et l unite`, `icon absent, vide ou non textuel : refuse, nomme`, `une unite absente ou vide est refusee, nommee`, et toute la suite verte.
5. **La règle du portrait (B158) à ses limites** : `t = k × dpr` arrondi à 10 % près comme `BoardUnit.of` (`board_unit.dart:48-65`), avec `boardSnapEpsilon` ; un corps de 737 de haut à 125 % est lissé, de 738 net ; en disposition étroite, un ×2 physique qui déborderait de sa zone est refusé. → **Task 5** : `a 125 %, le corps encadre la limite`, `la tolerance de 10 % : t = 0,9 net, 0,8997 lisse, 1,05 net`, `la disposition etroite : 156 au rapport 3 lisse, 160 net a x2, 240 au rapport 1 net`.

## Décisions du plan

Classe T, tranchées par l'arbre du fichier d'orchestration §5 (« le brainstorm » s'y lit « le cadrage ») ; aucune n'est visible du joueur au-delà de ce que la spec fixe. Aucune question P ni D n'est née en écrivant.

| # | Question | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---:|
| D1 | Comment le contrôleur sait qu'un geste est refusé (§6.2 : « le contrôleur dit le refus ») | Le contrôleur recalcule `accepts` avant d'appeler `toggle` | `HeroSelection.toggle(card)` rend `({HeroSelection selection, CardToggle outcome})` : la règle dit elle-même ce qu'elle a fait ; `CardToggle` vit dans `hero_selection.dart` | 5 |
| D2 | Où se calcule la sorte de l'icône d'une signature (A12, B163) | Dans le widget du tableau, non testé | `signatureKind(SignatureData) → String?` dans `hero_selection.dart`, pur, testé sur Posture de Rage | 5, puis 8 |
| D3 | D'où les tests lisent un passif livré | Un registre chargé par fichier de test | `shippedPassive(id)` dans `test/unit/shipped_data.dart`, à côté de `shippedCard` | 6 |
| D4 | L'ordre des refus de `fromJson` | — | `icon` se vérifie après `feeds` ; les unités après le contrôle de `{amount}` et avant le plancher : chaque test existant garde son message. Textes exacts aux Tasks 1 | 5 |
| D5 | Comment la scène se pose (A1) et reste au pixel physique (B158) | Le `FittedBox` seul, centré (son décalage peut tomber entre deux pixels physiques) | Un `Positioned` de `1920k × 1024k` dont le coin est calé par `snapToPhysical`, et dedans le `FittedBox` de mode `contain` : la règle d'A1, sans demi-pixel | 1 (A1, B158), puis 8 |
| D6 | Qui dessine le portrait | La fiche | La scène, en coordonnées de scène (les pieds en (473, 623) : la fiche en (298, 20), ses pieds en (175, 603) de la fiche), seul repère où se cale le pixel physique | 8 |
| D7 | Comment toutes les cartes de passif prennent la hauteur de la plus haute, toutes rangées confondues (A3) | Une `IntrinsicHeight` par rangée (chaque rangée aurait sa hauteur, contre A3) ; des copies invisibles des cartes pour mesurer | Un objet de rendu à soi, `PassiveCardsGrid` (Task 6) : chaque carte mesurée par `getMaxIntrinsicHeight` à la largeur d'un tiers, la hauteur commune `max(400, la plus haute)`, puis chaque carte posée en contraintes serrées | 1 (A3), puis 8 |
| D8 | Les widgets des Tasks 6 à 8 et l'écran sans lecteur entre les Tasks 6 et 9 | Brancher les entrées dès la Task 7 | Les trois entrées sont de la Task 9 (la tâche à risque du retrait) : `HeroSelectionScreen` n'a pas de lecteur entre-temps ; le dernier commit n'en garde rien | 8 |
| D9 | Le cadre en pointillés d'un emplacement vide (bordure 2) | Un second peintre | `DashedBorder` (`lib/ui/widgets/content_editor/dashed_border.dart`, « ce qui reste à remplir ») gagne `strokeWidth`, 1 par défaut ; ses deux lecteurs ne changent pas | 6 |
| D10 | Le cadrage du médaillon (A17 : 220 %, centré, « calé à 4 % du haut », `background-position: 50% 4%`) | — | `OverflowBox` de largeur `2,2 × taille`, `Alignment(0, -0.92)` : `−1 + 2 × 0,04`, exactement la règle CSS | 1 (A17) |
| D11 | Quand chaque clé ARB entre | Toutes à la Task 2 | Dans la tâche qui la lit (Tasks 2, 6, 7) ; les retraits à la Task 9 | 5 |
| D12 | `@heroSelectPickHint` dans `app_fr.arb`, qui ne porte aujourd'hui aucune entrée `@` | Le seul gabarit anglais | Dans les deux, comme la spec le demande (« Pour le Review Focus du plan ») : c'est la seule entrée `@` du fichier français | 1 |
| D13 | La table des icônes de pastille (A11) | Une `Map` | `passiveTriggerIcon(RelicTrigger) → IconData`, un `switch` exhaustif : le compilateur nomme un déclencheur ajouté | 5 |

## Ce que la re-mesure ajoute à la spec

Re-mesuré le 02/12 sur `93c1f72a` : 2284 tests ; toutes les références `fichier:ligne` que le plan cite. Aucune prémisse fausse ; quatre précisions :

- **`CardData` n'a pas d'`operator ==`** : la règle « une carte se reconnaît à son `id` » (A5) n'est pas une prudence, c'est la seule comparaison juste.
- **Le fichier français des ARB n'a aucune entrée `@`** (`grep -c '"@' lib/l10n/app_fr.arb` → 0) : D12.
- **Hors de `passive_data_test.dart` et de `fixturePassive`, aucun test n'écrit le JSON d'un passif** ; `class_recipe_test.dart` et `entity_validator_test.dart:1291-1308` passent par le gabarit, qui gagne `icon` et les unités.
- **Le `switch` des icônes de pastille (D13) est un cinquième lecteur exhaustif de `RelicTrigger`** : le commentaire de `relic_data.dart:17-19` et `:24` les nomme tous (Task 9).

## Carte des fichiers

| Fichier | Tâche | Rôle |
|:---|:---:|:---|
| `lib/models/data/passive_data.dart` | 1 | `icon`, `PassiveMastery.unitFr` / `unitEn`, leurs refus, `masteryValues`, `_copyWith` |
| `assets/data/passives/*.json` (neuf) | 1 | `icon` et `mastery.unit_*` (spec §7.1, §7.2) |
| `lib/ui/widgets/effect_style.dart` | 1 | Sept icônes de passif dans `effectIcons`, son commentaire |
| `lib/services/content_editor/entity_descriptor.dart` | 1 | Le passif : `requiredKeys`, `vocabularyKeys`, gabarit |
| `lib/game/systems/passive_card_texts.dart` *(neuf)* | 2 | `passiveTriggerLabel`, `MasteryLine`, `passiveMasteryLine`, `pickCountWord` |
| `lib/l10n/app_fr.arb`, `app_en.arb`, `app_localizations*.dart` | 2, 6, 7, 9 | Les clés neuves (2, 6, 7), les retirées (9) |
| `lib/game/systems/hero_selection.dart` *(neuf)* | 3 | `HeroSelection`, `CardToggle`, `SlotGroup`, `DeckSlot`, `HeroStat`, `heroStats`, `signatureKind` |
| `lib/game/controllers/hero_selection_controller.dart` *(neuf)* | 4 | `heroSelectionProvider`, `HeroSelectionNotifier` |
| `lib/game/systems/hero_selection_layout.dart` *(neuf)* | 5 | La scène, `k`, le seuil, la règle du portrait, ses pieds, sa place |
| `lib/ui/widgets/hero_selection/class_medal.dart`, `class_rail.dart`, `hero_portrait.dart`, `hero_sheet.dart`, `passive_card.dart`, `signature_table.dart` *(neufs)* | 6, 8 | La liste, le médaillon, le portrait, la fiche, la carte de passif, le tableau (6) ; leurs variantes étroites (8) |
| `lib/ui/widgets/hero_selection/hero_deck_column.dart`, `hero_selection_scene.dart` *(neufs)* | 7 | La colonne du deck et ses pièces ; la scène |
| `lib/ui/widgets/content_editor/dashed_border.dart` | 7 | `strokeWidth` (D9) — hors de la carte de spec §3 : la bordure de 2 d'un emplacement vide (§10) ; ses deux lecteurs (`asset_field.dart:218`, `form_blocks.dart:166`) inchangés ; au compte rendu |
| `lib/ui/widgets/game_button.dart:41-42`, `lib/services/audio/game_moment.dart:36-37` | 7 | Leurs commentaires « point unique » de `uiTap` nomment aussi `enterUmbra`, qui joue le son lui-même (S1) |
| `lib/game/systems/board_unit.dart:48-65` | 5 | `nearestCrispScale`, la règle d'arrondi de `BoardUnit.of` extraite sans changer son comportement, partagée avec le portrait (R4) |
| `lib/ui/screens/hero_selection_screen.dart` *(neuf)* | 7, 8 | L'écran (7) ; sa branche étroite (8) |
| `lib/ui/widgets/hero_selection/hero_selection_narrow.dart` *(neuf)* | 8 | La disposition étroite (§5) |
| `lib/ui/screens/home_screen.dart`, `lib/ui/widgets/hud/death_overlay.dart` | 9 | Les trois entrées |
| `lib/ui/screens/class_selection_screen.dart`, `starter_deck_draft_screen.dart` | 9 | **Supprimés** |
| `lib/ui/widgets/signature_tile.dart`, `lib/ui/screens/card_dictionary_screen.dart` | 9 | `SignatureTile` sans `detailed` (A16) |
| `lib/ui/widgets/draft/card_draft_layout.dart` | 9 | `onBack`, son `Stack` et son `Padding` partent |
| Les commentaires de spec §11.3, `turn_phase_manager.dart:40-41` | 9 | Réécrits |
| `test/unit/passive_data_test.dart`, `shipped_data.dart`, `referential_integrity_test.dart`, `content_editor/fixtures.dart`, `content_editor/entity_descriptor_test.dart`, `content_editor/entity_validator_test.dart` | 1 | La donnée du passif et l'éditeur |
| `test/unit/passive_card_texts_test.dart`, `hero_selection_test.dart`, `hero_selection_controller_test.dart`, `hero_selection_layout_test.dart` *(neufs)* | 2, 3, 4, 5 | Les calculs et le contrôleur |
| `test/unit/debug_run_test.dart` | 9 | Le nom d'un test (spec §11.3) |

---

### Task 1: L'icône et l'unité d'un passif, sa valeur avec la Maîtrise

Le champ `icon` et les deux unités sont exigés au chargement : les neuf fichiers, les fixtures, le gabarit de l'éditeur et les deux tests d'`effectIcons` changent donc dans la même tâche, sans quoi la suite rougit.

**Files :**
- Modify : `lib/models/data/passive_data.dart:12-84` (`PassiveMastery`), `:86-148` (champ et constructeur), `:201-218` (`_copyWith`), `:220-287` (`fromJson`) ; `assets/data/passives/` (les neuf) ; `lib/ui/widgets/effect_style.dart:5-28` ; `lib/services/content_editor/entity_descriptor.dart:386-423`
- Test : `test/unit/passive_data_test.dart`, `test/unit/shipped_data.dart`, `test/unit/referential_integrity_test.dart:140-161`, `:163-186`, `test/unit/content_editor/fixtures.dart:57-72`, `test/unit/content_editor/entity_descriptor_test.dart:350-361`, `:434-439`, `:478-494`, `test/unit/content_editor/entity_validator_test.dart` (groupe `famille 6 — listes de references`, `:579`, son helper `passiveDraft` `:582-599`)

**Interfaces :**
- Produces :
  - `PassiveData.icon` (`String`, `''` par défaut en code) ; `PassiveData.fromJson` l'exige, texte non vide, sinon `FormatException('PassiveData "$id": "icon" doit être un nom d\'icône non vide — reçu : $icon')`, vérifié après `feeds` (D4).
  - `PassiveMastery.unitEn`, `PassiveMastery.unitFr` (`String`, `''` par défaut) ; `PassiveMastery.fromJson` exige `unit_en` puis `unit_fr`, textes non vides, sinon `FormatException('mastery.$key doit être un texte non vide')` (`$key` : `unit_en` ou `unit_fr`), après le contrôle de `{amount}` et avant celui du plancher (D4).
  - `({int base, int mastered})? PassiveData.masteryValues(int points)` — `null` sans `mastery` ; `base` : le paramètre que `mastery.field` désigne (`_parameterOf(this, field)`), `mastered` : le même sur `withMastery(points)`, plancher compris (A6).
  - `_copyWith` recopie `icon` ; `mastery` (donc ses unités) l'était déjà.
  - `test/unit/shipped_data.dart` : `PassiveData shippedPassive(String id)`, sur le modèle de `shippedCard` (`assets/data/passives/$id.json`, l'id injecté).
- Les neuf fichiers (spec §7.1, §7.2, **B156**) — `icon` après `displayOrder`, `unit_en` puis `unit_fr` à la fin du bloc `mastery`, comme l'exemple de spec §7.3 :

| Fichier | `icon` | `unit_en` | `unit_fr` |
|:---|:---|:---|:---|
| `regen_armor` | `autorenew_rounded` | Block | Armure |
| `fervor` | `trending_up_rounded` | Might | Puissance |
| `blessing` | `favorite_rounded` | HP / tranche | PV / tranche |
| `rage` | `heart_broken_rounded` | Might / tranche | Puissance / tranche |
| `bloodthirst` | `water_drop_rounded` | HP drained | PV drainés |
| `frenzy` | `military_tech_rounded` | Might / enemy slain | Puissance / ennemi abattu |
| `channeling` | `battery_charging_full_rounded` | extra reserve Mana | Mana de réserve en plus |
| `mage_mark` | `my_location_rounded` | turns of Vulnerable | tours de Vulnérable |
| `mana_flux` | `waves_rounded` | Skills to gather | Compétences à réunir |

- `effectIcons` gagne sept entrées, chacune `'<nom>': Icons.<nom>` : `trending_up_rounded`, `heart_broken_rounded`, `water_drop_rounded`, `military_tech_rounded`, `battery_charging_full_rounded`, `my_location_rounded`, `waves_rounded` (`autorenew_rounded` et `favorite_rounded` y sont déjà). Son commentaire (`:5-8`) nomme aussi « le champ `icon` d'un passif ».
- Le descripteur du passif (spec §13) : `requiredKeys` `{'trigger', 'effectType', 'value', 'classes', 'feeds', 'icon'}` ; `vocabularyKeys` `{'effectType', 'icon'}`, avec un commentaire qui renvoie à celui des évolutions (`:327-331`) ; le gabarit gagne `"icon": "autorenew_rounded",` après `"displayOrder": 0,` et, dans `mastery`, `"unit_fr": "Armure", "unit_en": "Block"` après ses descriptions.

**Trous confiés à cette tâche :** `icon` et `unit_*` exigés, `fixturePassive`, `_copyWith` (Review Focus 4) ; les deux tests d'`effectIcons` changent ensemble (`referential_integrity_test.dart:140-161`, `:163-186`) ; les ensembles exacts de `entity_descriptor_test.dart:350-361` et `:490-491` ; l'aller-retour des fichiers livrés couvre `icon` et `mastery.unit_*` (`shipped_entities_round_trip_test.dart`, vert sans retouche, Step 4) ; M16 (l'éditeur refuse un passif sans icône) a ici son test automatique.

- [ ] **Step 0 : constater l'arbre.** `git status --short` montre, hors de la vague, les trois `lib/l10n/app_localizations*.dart` (fins de ligne), les quatre fichiers régénérés de `linux/flutter/` et `windows/flutter/`, `docs/.obsidian/workspace.json` et `docs/possible_upgrades/upgrade_ideas.md` ; `git diff -w --stat -- lib/l10n` est vide. Rien d'autre : le plan lui-même est commité par l'orchestrateur avant l'exécution.

- [ ] **Step 1 : les fixtures existantes.** Dans `test/unit/passive_data_test.dart`, `passiveJson()` gagne `'icon': 'autorenew_rounded'` ; `masteryJson()` gagne `'unit_en': 'Block', 'unit_fr': 'Armure'` ; chaque bloc `mastery` écrit en ligne dans le fichier (les tests `la Maitrise sait allonger une duree`, `la Maitrise sait faire baisser un seuil`, `fluxJson` du groupe `le plancher`, et tout autre) gagne `'unit_en': 'x', 'unit_fr': 'x'`. `fixturePassive` (`fixtures.dart:61-72`) gagne `'icon': 'autorenew_rounded'` (elle n'écrit pas de bloc `mastery`). Les attentes existantes ne changent pas.

- [ ] **Step 2 : les tests rouges.** `test/unit/passive_data_test.dart`, groupe `l icone et l unite (P-05 vague 4 bis)` (5) :
  1. `icon : lu` — `regen().icon == 'autorenew_rounded'`.
  2. `icon absent, vide ou non textuel : refuse, nomme` — sans clé, `''`, `3` : chacun une `FormatException` dont le message contient `regen_armor` et `"icon"`.
  3. `mastery.unit_en et unit_fr : lues` — `regen().mastery!.unitEn == 'Block'`, `.unitFr == 'Armure'`.
  4. `une unite absente ou vide est refusee, nommee` — pour `unit_en` puis `unit_fr`, absente et `''` : `FormatException` dont le message contient la clé (`mastery.unit_en`, `mastery.unit_fr`).
  5. `withMastery garde l icone et l unite` — `regen().withMastery(2)` : `icon == 'autorenew_rounded'`, `mastery!.unitFr == 'Armure'`.

  Groupe `masteryValues (A6)` (4), sur les fichiers livrés (`shippedPassive`) :
  6. `Regeneration d Armure a 1 point : 2 -> 3` — `(base: 2, mastered: 3)`.
  7. `Flux de Mana a 1 et a 5 points : 3 -> 2, son plancher` — `masteryValues(1)` et `masteryValues(5)` valent `(base: 3, mastered: 2)`.
  8. `Marque du Mage a 1 point : sa duree 2 -> 3` — `(base: 2, mastered: 3)`.
  9. `a 0 point, base == mastered ; sans mastery, null` — `shippedPassive('regen_armor').masteryValues(0)` → `(base: 2, mastered: 2)` ; `PassiveData.fromJson(passiveJson()).masteryValues(1)` → `null`.

  `test/unit/referential_integrity_test.dart` — les deux tests d'`effectIcons` changent sans changer le compte : le premier (`:140-161`) ajoute aux fautifs `'${p.id} → icone "${p.icon}"'` pour tout passif de `registry.passives` dont l'icône manque à `effectIcons`, et son nom devient `chaque icone et chaque couleur d evolution livree, d effect_icons.json et de chaque passif est connue d effectIcons et effectColors` ; le second (`:163-186`) compte `registry.passives.map((p) => p.icon)` parmi `usedIcons`, nom `chaque entree d effectIcons et d effectColors sert au moins une evolution, une sorte ou un passif`. Groupe `les passifs livres (P-05 vague 4 bis)` (2) :
  10. `chaque passif livre porte l icone de B156` — la table `id → icon` des neuf, égale à celle de l'Interface.
  11. `chaque passif livre porte son unite (spec §7.2)` — la table `id → (unitFr, unitEn)` des neuf.

  `test/unit/content_editor/entity_descriptor_test.dart` — sans changer le compte : `chaque gabarit porte exactement les cles attendues` (`:350-361`) gagne `'icon'` dans l'ensemble du passif ; `classes et feeds sont exiges, et au gabarit (A5, A6)` (`:434-439`) devient `classes, feeds et icon sont exiges, et au gabarit` et ajoute `'icon'` aux deux `containsAll` ; `les vocabulaires fermes cote moteur sont declares` (`:490-491`) attend `{'effectType', 'icon'}`. Ajouté (1) :
  12. `le gabarit du passif porte l icone et les unites de sa Maitrise` — `decodeTemplate()['icon'] == 'autorenew_rounded'` ; son `mastery` : `unit_fr` `'Armure'`, `unit_en` `'Block'` ; `PassiveData.fromJson({...template, 'id': 'garde', 'name_fr': 'x', 'name_en': 'x', 'description_fr': 'x', 'description_en': 'x'})` ne lève pas.

  `test/unit/content_editor/entity_validator_test.dart`, groupe `famille 6 — listes de references` (2). L'helper `passiveDraft(Object? classes)` (`:582-599`) ne fait varier que `classes` : il gagne un paramètre nommé facultatif `void Function(Map<String, dynamic> mechanics)? edit`, appliqué au gabarit décodé juste avant `jsonEncode` ; ses appels existants ne changent pas. Les deux tests partent de `passiveDraft(['paladin'], edit: …)` :
  13. `sans icone, le passif est refuse` — `edit: (m) => m.remove('icon')`, validé par `withClasses()` → une faute de champ `icon` (`faults.any((f) => f.field == 'icon')`).
  14. `une Maitrise sans unite est refusee par le modele` — `edit: (m) => (m['mastery'] as Map<String, dynamic>).remove('unit_fr')`, validé par `withClasses()` → une faute dont le message contient `mastery.unit_fr`.

- [ ] **Step 3 : faire rougir.** `flutter test test/unit/passive_data_test.dart test/unit/referential_integrity_test.dart test/unit/content_editor/entity_descriptor_test.dart test/unit/content_editor/entity_validator_test.dart` → échecs (compilation : `icon`, `unitFr`, `masteryValues`, `shippedPassive`).

- [ ] **Step 4 : implémenter** le modèle, les neuf fichiers, `effectIcons`, le descripteur, aux valeurs ci-dessus.

- [ ] **Step 5 : vérifier.** Les quatre fichiers du Step 3, `test/unit/real_bundle_load_test.dart` (inchangé : neuf passifs, `:42` et `:127`) et `test/unit/content_editor/` (dont `shipped_entities_round_trip_test.dart`) → verts ; `git diff --stat -- assets` → les neuf fichiers de `assets/data/passives/`, rien d'autre ; `dart run tool/sync_assets.dart --check` → passe ; `dart analyze` → `No issues found!` ; `flutter test` → **2298** (2284 + 14).

- [ ] **Step 6 : commit.** `feat(bestiaire): l icone et l unite d un passif, sa valeur avec la Maitrise`.

### Task 2: Les textes de la carte de passif

**Files :**
- Create : `lib/game/systems/passive_card_texts.dart`
- Modify : `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` (puis `flutter gen-l10n`)
- Test : `test/unit/passive_card_texts_test.dart` *(neuf)*

**Interfaces :**
- Consumes : `PassiveData.masteryValues`, `PassiveMastery.unitFr` / `unitEn`, `shippedPassive` (Task 1) ; `PassiveData.describeMastery` (`passive_data.dart:181-190`) ; `l10n.passiveMasteryAtStart` (`app_fr.arb:41`).
- Produces — `lib/game/systems/passive_card_texts.dart`, pur, comme `intent_texts.dart` (import de `../../l10n/app_localizations.dart`) :
  - `String passiveTriggerLabel(AppLocalizations l10n, RelicTrigger trigger)` — un `switch` exhaustif sur les onze valeurs vers les onze clés `passiveTrigger*` (A9).
  - `sealed class MasteryLine` ; `final class MasteryArrow extends MasteryLine` (`final String label; final int base; final int mastered; final String unit;`, constructeur `const` à paramètres nommés requis) ; `final class MasteryAtStart extends MasteryLine` (`final String text;`, constructeur `const` positionnel).
  - `MasteryLine? passiveMasteryLine(PassiveData passive, int points, AppLocalizations l10n)` — la règle de spec §8.2, la langue lue sur `l10n.localeName` : `MasteryArrow(label: l10n.passiveMasteryAt(points), base, mastered, unit: unitFr | unitEn)` quand `masteryValues(points)` existe et que `base != mastered` ; sinon `MasteryAtStart(l10n.passiveMasteryAtStart(points, effet))` quand `describeMastery(locale, from: 0, to: 1)` rend un `effet` ; sinon `null` (A8, **B161**).
  - `String pickCountWord(int count)` — `one`, `two`, `three`, `four`, `five` de 1 à 5, `other` sinon.
- Les clés ARB (13, en français et en anglais, textes exacts de spec §12) : `passiveTriggerStartOfTurn`, `passiveTriggerEndOfTurn`, `passiveTriggerDamageTaken`, `passiveTriggerAttackPlayed`, `passiveTriggerSkillPlayed`, `passiveTriggerDamagingCardPlayed`, `passiveTriggerEnemyKilled`, `passiveTriggerCardPlayed`, `passiveTriggerPowerPlayed`, `passiveTriggerStartOfCombat`, `passiveTriggerStartOfRun`, à la suite de `passivesLabel` ; `passiveMasteryAt` (« Maîtrise {mastery} : » · « Mastery {mastery}: », `mastery` de type `int` dans `@passiveMasteryAt` de `app_en.arb`) ; `heroSelectPickHint`, le `select` de spec §12, à la suite de `draftDeckSnackbarMaxNeutral`, son `@heroSelectPickHint` déclarant `word` de type `String` **dans les deux fichiers** (D12).

**Trous confiés à cette tâche :** `passive_card_texts` se teste sur un `AppLocalizations` réel par langue (`lookupAppLocalizations`, comme `effect_line_texts_test.dart:12-13`) ; `heroSelectPickHint` est un `select` (`flutter gen-l10n` refuse `=3` à `=5` dans un `plural`), `pickCountWord` testé de 1 à 5 ; `flutter gen-l10n` après la retouche des ARB.

- [ ] **Step 1 : les tests rouges.** `test/unit/passive_card_texts_test.dart` (7) — `fr = lookupAppLocalizations(const Locale('fr'))`, `en` de même :
  1. `passiveTriggerLabel : les onze declencheurs, en francais (B157)` — la colonne « Libellé (fr) » de spec §8.1, déclencheur par déclencheur (`startOfTurn` → `Début du tour` … `startOfRun` → `Début de la partie`).
  2. `passiveTriggerLabel : les onze declencheurs, en anglais` — la colonne « English » de spec §12.
  3. `la ligne de Maitrise : la Regeneration du Paladin a 1 point, 2 -> 3 Armure` — `passiveMasteryLine(shippedPassive('regen_armor'), 1, fr)` est un `MasteryArrow` : `label` `'Maîtrise 1 :'`, `base` 2, `mastered` 3, `unit` `'Armure'` ; en anglais `'Mastery 1:'` et `'Block'`.
  4. `la ligne de Maitrise : la Rage a 0 point garde la phrase d aujourd hui (B161)` — `MasteryAtStart` de texte `'Maîtrise 0 au départ : +1 Puissance par tranche'` ; en anglais `'Mastery 0 at start: +1 Might per tranche'`.
  5. `la ligne de Maitrise : rien sans bloc mastery` — `PassiveData(id: 'nu', trigger: RelicTrigger.startOfTurn, effectType: 'gain_armor', value: 1)` → `null`.
  6. `pickCountWord : one a five de 1 a 5, other sinon` — 1 → `one`, 2 → `two`, 3 → `three`, 4 → `four`, 5 → `five` ; 0 et 6 → `other`.
  7. `heroSelectPickHint : le mot choisit la phrase` — `fr.heroSelectPickHint(pickCountWord(2)) == 'Choisissez-en deux.'`, `(3)` → `'Choisissez-en trois.'`, `(6)` → `'Choisissez vos cartes.'` ; `en.heroSelectPickHint(pickCountWord(2)) == 'Pick two.'`.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/passive_card_texts_test.dart` → compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus ; les vingt-six entrées ARB ; `flutter gen-l10n` (sans erreur).
- [ ] **Step 4 : vérifier.** Le fichier → vert ; `dart analyze` → `No issues found!` ; `flutter test` → **2305** (2298 + 7).
- [ ] **Step 5 : commit.** `feat(bestiaire): les textes de la carte de passif` (les trois `app_localizations*.dart` compris).

### Task 3: L'état de la sélection du héros

**Files :**
- Create : `lib/game/systems/hero_selection.dart`
- Test : `test/unit/hero_selection_test.dart` *(neuf)*

**Interfaces :**
- Consumes : `StarterDraft` (`starter_draft.dart:10-50`), `availablePassivesFor` (`passive_availability.dart:24-38`), `HeroSkillsLink.getSignatures`, `EffectKind.of` (`effect_kind.dart:19`).
- Produces — `lib/game/systems/hero_selection.dart`, pur (aucun import de Flutter hormis `foundation.dart` pour `@immutable`) :
  - `enum CardToggle { taken, returned, refused }` (D1) ; `enum SlotGroup { lot, neutral }` ; `typedef DeckSlot = ({SlotGroup group, CardData? card})` ; `enum HeroStat { maxHp, mana, mastery, crit, luck }`.
  - `@immutable class HeroSelection` — champs `registry`, `classes` (les héros triés par `displayOrder`), `hero`, `passives`, `passive` (`PassiveData?`), `draft` (`StarterDraft`), `chosen` (`List<CardData>`, dans l'ordre de prise) : spec §6.1.
  - `factory HeroSelection.initial(GameDataRegistry registry)` — la première classe, son premier passif (`null` sans passif), aucune carte.
  - `HeroSelection withHero(HeroData hero)` et `HeroSelection withPassive(PassiveData passive)` — rendent `this` quand rien ne change (même `id`) ; sinon refont `passives` (pour `withHero`), `passive` (le premier pour `withHero`, B155) et `draft`, et gardent de `chosen` les seules neutres, **dans l'ordre de prise**, jusqu'au nouveau `neutralQuota` ; les cartes de lot partent (A5, B152, B155).
  - `({HeroSelection selection, CardToggle outcome}) toggle(CardData card)` — prise : rendue (`returned`) ; sinon acceptée : prise, ajoutée en fin de `chosen` (`taken`) ; sinon, ou carte absente de `draft.pool`, `this` et `refused`. **Toute comparaison de cartes se fait par `id`** (A5).
  - `bool isChosen(CardData card)`, `bool accepts(CardData card)` (`draft.accepts(chosen, card)`), `bool get isComplete` (`draft.isComplete(chosen)`).
  - `List<DeckSlot> get slots` — `draft.lotQuota` emplacements `lot` puis `draft.neutralQuota` emplacements `neutral` ; dans chaque groupe, les cartes prises triées par leur rang dans `draft.lot` ou `draft.neutrals` (l'ordre de l'offre, A13), puis des `card: null`.
  - `List<CardData> get deck` — les cartes des emplacements, dans leur ordre.
  - `int lotCount(PassiveData passive)` — `StarterDraft.of(registry.cards, passive.id).lot.length` (A19).
- Fonctions du même fichier : `List<({HeroStat stat, int value})> heroStats(HeroData hero)` — `maxHp` et `mana` toujours, puis `mastery`, `crit` (`critChance`), `luck` quand ils ne sont pas nuls, dans cet ordre (A21, B149) ; `String? signatureKind(SignatureData signature)` — `EffectKind.of(signature.effects.first)`, `null` sans effet (D2, B163).

**Trous confiés à cette tâche :** une carte se reconnaît à son `id` et le quota des neutres qui baisse (Review Focus 3) ; l'icône d'une signature se lit par `EffectKind.of(effects.first)`, jamais par `effect.type` (Posture de Rage).

- [ ] **Step 1 : les tests rouges.** `test/unit/hero_selection_test.dart` (15) — `TestWidgetsFlutterBinding.ensureInitialized()` en tête de `main` ; `registry = await loadGameDataRegistry(rootBundle)` en `setUpAll`, comme `referential_integrity_test.dart:59-67`. Un registre de test pour la classe sans passif : `apprenti = HeroData.fromJson({...jsonDecode(File('assets/data/classes/paladin/class.json').readAsStringSync()), 'id': 'apprenti', 'displayOrder': 0})`, puis `GameDataRegistry(enemies: const [], heroes: [apprenti, ...registry.heroes], cards: registry.cards, events: const [], passives: registry.passives, relics: const [], forgeUpgrades: const [], signatures: registry.signatures, effectIcons: registry.effectIcons)` — aucun passif ne nomme `apprenti`. `lot(i)` et `neutral(i)` désignent `s.draft.lot[i]` et `s.draft.neutrals[i]` de la sélection en cours ; les cartes se comparent par `id`.
  1. `initial : le Paladin, Regeneration d Armure, cinq emplacements vides, incomplet` — `classes` : `paladin`, `berserker`, `mage` ; `passives` : `regen_armor`, `fervor`, `blessing` ; `chosen` vide ; `slots` : groupes `[lot, lot, neutral, neutral, neutral]`, toutes les cartes `null` ; `isComplete` faux.
  2. `une troisieme carte du lot est refusee, chosen inchange` — `lot(0)`, `lot(1)` pris ; `toggle(lot(2))` → `refused`, `identical(selection, avant)`.
  3. `reprendre une carte la rend` — `lot(0)` pris puis repris → `returned`, `chosen` vide.
  4. `deux du lot et trois neutres : complet, les emplacements lot puis neutres, dans l ordre de l offre` — pris dans l'ordre `lot(3)`, `lot(0)`, `neutral(5)`, `neutral(1)`, `neutral(2)` → `isComplete` ; `slots` par ids `[lot(0), lot(3), neutral(1), neutral(2), neutral(5)]` ; `deck` les mêmes, dans cet ordre.
  5. `withPassive(Ferveur) : les cartes de Regeneration partent, les neutres restent` — `lot(0)`, `lot(1)`, `neutral(0)` pris → `passive.id == 'fervor'`, `chosen` `[neutral(0)]`, chaque carte de `draft.lot` de passif `fervor`, au nombre de 5.
  6. `withPassive du coche et withHero du choisi ne changent rien` — `identical(s.withPassive(s.passive!), s)`, `identical(s.withHero(s.hero), s)`.
  7. `withHero(Berserker) : Rage cochee, le lot du Paladin parti, les neutres restees (B155)` — `lot(0)`, `neutral(0)`, `neutral(1)` pris → `passive.id == 'rage'`, `chosen` `[neutral(0), neutral(1)]`, `draft.lot` de passif `rage`.
  8. `revenir a une classe recoche son premier passif` — `withPassive(fervor).withHero(berserker).withHero(paladin).passive!.id == 'regen_armor'`.
  9. `une classe sans passif : cinq neutres exigees` — `initial` du registre de test : `hero.id == 'apprenti'`, `passive` nul, `draft.lot` vide, `slots` cinq `neutral` ; cinq neutres prises → `isComplete`.
  10. `de la classe sans passif vers une classe a lot, les trois premieres neutres prises restent` — prises dans l'ordre `neutral(4)`, `neutral(0)`, `neutral(2)`, `neutral(1)`, `neutral(3)` → `withHero(paladin)` : `chosen` `[neutral(4), neutral(0), neutral(2)]` ; les trois emplacements `neutral` portent `[neutral(0), neutral(2), neutral(4)]`.
  11. `une carte se reconnait a son id` — `defend_basic` prise sur l'instance du registre ; `shippedCard('defend_basic')`, instance distincte : `isChosen` vrai, et `toggle` → `returned`.
  12. `lotCount : 6, 5, 5 pour les passifs du Paladin` — `regen_armor` 6, `fervor` 5, `blessing` 5.
  13. `heroStats : le Paladin, le Berserker, le Mage` — `[(maxHp, 100), (mana, 3), (mastery, 1)]` ; `[(maxHp, 80), (mana, 3), (crit, 10)]` ; `[(maxHp, 60), (mana, 3)]`.
  14. `heroStats : les cinq, dans l ordre, la Chance comprise` — le `class.json` du Paladin à `critChance` 5 et `luck` 2 → `[maxHp 100, mana 3, mastery 1, crit 5, luck 2]`.
  15. `l icone d une signature : la sorte de son premier effet (B163)` — `signatureKind(rage_form) == 'status:might'` ; pour chaque signature de chaque classe livrée, `registry.effectIcons.entryOf(signatureKind(s)!)` n'est pas nul.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/hero_selection_test.dart` → compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus.
- [ ] **Step 4 : vérifier.** Le fichier et `test/unit/starter_draft_test.dart` → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2320** (2305 + 15).
- [ ] **Step 5 : commit.** `feat(bestiaire): l etat de la selection du heros`.

### Task 4: Le contrôleur de la sélection du héros

**Files :**
- Create : `lib/game/controllers/hero_selection_controller.dart`
- Test : `test/unit/hero_selection_controller_test.dart` *(neuf)*

**Interfaces :**
- Consumes : `HeroSelection`, `CardToggle` (Task 3) ; `gameDataLoaderProvider` (`game_data_service.dart:244`) ; `deckProvider.notifier.clearDeck()` / `initializeStarterDeck(List<CardInstance>)` (`deck_controller.dart:142`, `:152`) ; `runProvider.notifier.startNewRun(HeroData, [PassiveData?, List<SignatureData>])` (`run_controller.dart:349-353`).
- Produces :
  - `final heroSelectionProvider = NotifierProvider.autoDispose<HeroSelectionNotifier, HeroSelection>(HeroSelectionNotifier.new);` — **le premier `autoDispose` du dépôt** (A4).
  - `class HeroSelectionNotifier extends AutoDisposeNotifier<HeroSelection>` : `build()` → `HeroSelection.initial(ref.watch(gameDataLoaderProvider).requireValue)` ; `void chooseHero(HeroData hero)` (`withHero`) ; `void choosePassive(PassiveData passive)` (`withPassive`) ; `CardToggle toggleCard(CardData card)` (rend l'issue de `toggle`, garde la sélection) ; `void startRun()` — `StateError` si `!state.isComplete`, avant tout appel ; sinon, dans l'ordre d'aujourd'hui (`starter_deck_draft_screen.dart:97-105`) et sans rien entre eux : `clearDeck()`, `startNewRun(state.hero, state.passive, state.hero.getSignatures(state.registry))`, `initializeStarterDeck([for (final card in state.deck) CardInstance(data: card)])`. La navigation reste à l'écran.

**Trous confiés à cette tâche :** `autoDispose`, le test qui `pump` et l'écouteur des tests qui enchaînent des gestes (Review Focus 1) ; `startRun` dans l'ordre et le mode debug (Review Focus 2) ; `HeroSelectionNotifier` est le premier contrôleur à lire `gameDataLoaderProvider` : ses tests le surchargent d'un registre chargé.

- [ ] **Step 1 : les tests rouges.** `test/unit/hero_selection_controller_test.dart` (6) — `TestWidgetsFlutterBinding.ensureInitialized()` ; `registry` chargé en `setUpAll` comme à la Task 3 ; chaque test : `ProviderContainer(overrides: [gameDataLoaderProvider.overrideWith((ref) async => registry)])`, `addTearDown(container.dispose)`, puis `await container.read(gameDataLoaderProvider.future)` (comme `debug_actions_test.dart:398-418`). **Les tests 2 à 5, qui enchaînent des gestes, ouvrent d'abord `final sub = container.listen(heroSelectionProvider, (_, _) {})`, fermé par `addTearDown(sub.close)`** : sans écouteur, le fournisseur `autoDispose` se libère par une tâche différée (`riverpod-2.6.1/lib/src/framework/scheduler.dart:9`) et un geste pourrait tomber sur un état neuf ; le test 6, qui constate cette libération, gère son écouteur lui-même. Un `deckComplet(notifier)` prend `lot(0)`, `lot(1)`, `neutral(0)` à `neutral(2)` :
  1. `build rend la selection initiale` — `hero.id == 'paladin'`, `passive!.id == 'regen_armor'`, `chosen` vide.
  2. `toggleCard rend taken, returned, refused` — `lot(0)` → `taken` ; `lot(1)` → `taken` ; `lot(2)` → `refused` ; `lot(0)` → `returned` ; l'état suit.
  3. `startRun incomplet leve et ne touche ni la run ni le deck` — `final run = container.read(runProvider)` ; `startRun()` → `throwsStateError` ; `identical(container.read(runProvider), run)` ; `container.read(deckProvider).masterDeck` vide.
  4. `startRun complet : la classe, le passif, les signatures, les cinq cartes` — après `chooseHero(berserker)` et `deckComplet` : `heroClassId == 'berserker'`, `activePassive!.id == 'rage'`, `signatures.map((s) => s.data.id)` `['reckless_strike', 'rage_form']`, l'ordre de `skills` (`classes/berserker/class.json`), `masterDeck.map((c) => c.data.id)` égale `selection.deck` par ids.
  5. `startRun d une run de debug : le mode pose a l accueil devient effectif` — `debugRunProvider.notifier.requestDebugRun()`, `deckComplet`, `startRun()` → `container.read(debugRunProvider).isDebugRun` vrai.
  6. `le fournisseur vit tant qu on l ecoute et se vide ensuite` — `final sub = container.listen(heroSelectionProvider, (_, _) {})` ; `chooseHero(mage)` ; `await container.pump()` → `hero.id == 'mage'` ; `sub.close()` ; `await container.pump()` → `container.exists(heroSelectionProvider)` faux ; relu, `hero.id == 'paladin'`.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/hero_selection_controller_test.dart` → compilation.
- [ ] **Step 3 : implémenter** aux signatures ci-dessus.
- [ ] **Step 4 : vérifier.** Le fichier, `test/unit/debug_run_test.dart` et `test/unit/run_controller_test.dart` → verts ; `dart analyze` → `No issues found!` ; `flutter test` → **2326** (2320 + 6).
- [ ] **Step 5 : commit.** `feat(bestiaire): le controleur de la selection du heros`.

### Task 5: La scène mise à l'échelle et la règle du portrait

**Files :**
- Create : `lib/game/systems/hero_selection_layout.dart`
- Modify : `lib/game/systems/board_unit.dart:48-65` (la règle d'arrondi extraite, R4)
- Test : `test/unit/hero_selection_layout_test.dart` *(neuf)* ; `test/unit/board_unit_test.dart` (inchangé, garde)

**Interfaces :**
- Produces, dans `board_unit.dart`, avant `BoardUnit` : `int? nearestCrispScale(double t)` — doc : « L'entier `n ≥ 1` le plus proche de [t] quand il en est à 10 % près (B90), `null` sinon. » ; `n = t.round()`, rendu si `n >= 1 && (t - n).abs() <= boardSnapTolerance * n + boardSnapEpsilon`, la condition de `:50-51` déplacée telle quelle. `BoardUnit.of` (`:49-51`) devient `final n = nearestCrispScale(t); if (n != null) {` … le reste (le contrôle de l'ombre, les deux `return`) inchangé : le combat garde exactement son comportement, et la règle n'a plus qu'une écriture, que le portrait partage. Le défaire : réécrire les deux lignes de `BoardUnit.of` et recopier la condition dans `portraitScaleAt`.
- Consumes : `nearestCrispScale` (ci-dessus) ; `spriteGroundMargin` (`sprite_metrics.dart:10` ; le fichier n'importe que `dart:typed_data` et `dart:ui`).
- Produces : `heroSceneWidth` (1920), `heroSceneHeight` (1024), `threeColumnsMinScale` (0,6, **B154**), `heroPortraitFeet` (`Offset(473, 623)`, D6) ; `heroSceneScale`, `showsThreeColumns`, `PortraitScale`, `portraitScaleAt`, `widePortraitScale`, `narrowPortraitScale`, `portraitFeet`, `snapToPhysical`, `portraitRect`.

Les règles d'échelle sont imposées par la spec ligne à ligne (A1, A2, §4.2, §5, **B158**) : `heroSceneScale`, `showsThreeColumns`, `portraitScaleAt`, `widePortraitScale`, `narrowPortraitScale`, `portraitFeet`. **`snapToPhysical` et `portraitRect` ne le sont pas** : elles viennent des décisions D5 et D6 du plan (le coin calé sur le pixel physique, le portrait placé en coordonnées de scène), et sont écrites ici parce que la règle du portrait net n'a pas de sens sans elles et que le test 9 les fixe.

```dart
import 'dart:math' show min;
import 'dart:ui';

import 'board_unit.dart' show nearestCrispScale;
import 'sprite_metrics.dart' show spriteGroundMargin;

// La sélection du héros en règles pures : la scène de référence, son facteur,
// le seuil des trois colonnes, l'échelle et la place du portrait (spec P-05
// vague 4 bis, A1, A2, §4.2, §5 ; B154, B158).

/// La scène de référence, sous l'en-tête (A1).
const double heroSceneWidth = 1920;
const double heroSceneHeight = 1024;

/// Le facteur sous lequel la scène cède la place à la disposition étroite (B154).
const double threeColumnsMinScale = 0.6;

/// Les pieds du héros dans la scène : la fiche en (298, 20), le centre de son
/// ombre en (175, 603) de la fiche (B158).
const Offset heroPortraitFeet = Offset(473, 623);

/// `k`, le facteur unique de la scène dans un corps de taille logique [body] (A1).
double heroSceneScale(Size body) =>
    min(body.width / heroSceneWidth, body.height / heroSceneHeight);

/// Trois colonnes tant que `k ≥ 0,6` (A2, B154).
bool showsThreeColumns(double k) => k >= threeColumnsMinScale;

/// L'échelle du portrait : [physical] pixels physiques par pixel d'art, nette
/// (dessinée sans lissage) quand [crisp].
class PortraitScale {
  final double physical;
  final bool crisp;

  const PortraitScale({required this.physical, required this.crisp});
}

/// La règle de B105, que B158 étend au portrait : l'entier `n ≥ 1` le plus
/// proche de [t] quand il en est à 10 % près, net ; [t], lissé, sinon.
PortraitScale portraitScaleAt(double t) {
  final n = nearestCrispScale(t);
  return n == null
      ? PortraitScale(physical: t, crisp: false)
      : PortraitScale(physical: n.toDouble(), crisp: true);
}

/// Dans la scène : un pixel d'art par pixel de scène, `t = k × dpr` (§4.2).
PortraitScale widePortraitScale(double k, double dpr) => portraitScaleAt(k * dpr);

/// En disposition étroite, sans `k` (§5) : `s = min(1, zone / largeur)`,
/// `t = s × dpr` ; net seulement si le sprite à `n` tient dans [zone].
PortraitScale narrowPortraitScale({
  required double zone,
  required int spriteWidth,
  required double dpr,
}) {
  final t = min(1.0, zone / spriteWidth) * dpr;
  final snapped = portraitScaleAt(t);
  if (snapped.crisp && snapped.physical / dpr * spriteWidth <= zone) {
    return snapped;
  }
  return PortraitScale(physical: t, crisp: false);
}

/// Les pieds d'un sprite de [width] × [height], depuis ses seules dimensions :
/// la convention du combat (`SpriteMetrics.fromRgba`, B94).
({int x, int y}) portraitFeet(int width, int height) =>
    (x: width ~/ 2, y: height - spriteGroundMargin);

/// [v] calé sur le pixel physique, [toPhysical] pixels physiques par unité.
double snapToPhysical(double v, double toPhysical) =>
    (v * toPhysical).roundToDouble() / toPhysical;

/// La place du portrait dans la scène : ses pieds sur [feetAt], son coin calé
/// sur le pixel physique, à l'échelle [scale] (B158).
Rect portraitRect({
  required int spriteWidth,
  required int spriteHeight,
  required PortraitScale scale,
  required double k,
  required double dpr,
  Offset feetAt = heroPortraitFeet,
}) {
  final toPhysical = k * dpr;
  final unit = scale.physical / toPhysical;
  final feet = portraitFeet(spriteWidth, spriteHeight);
  return Rect.fromLTWH(
    snapToPhysical(feetAt.dx - feet.x * unit, toPhysical),
    snapToPhysical(feetAt.dy - feet.y * unit, toPhysical),
    spriteWidth * unit,
    spriteHeight * unit,
  );
}
```

**Trous confiés à cette tâche :** la règle du portrait à ses limites (Review Focus 5) ; le test d'échelle sur la fenêtre maximisée (1920 × 953, 1536 × 737 et × 738, `k` = 0,72 au rapport 1,25 net par `boardSnapEpsilon`) ; la variante étroite (156 et 160 au rapport 3) ; les pieds lus par `spriteGroundMargin`, sans décoder de pixel, (119, 334) pour le Paladin.

- [ ] **Step 1 : les tests rouges.** `test/unit/hero_selection_layout_test.dart` (9) — le Paladin : 238 × 346 :
  1. `heroSceneScale : la scene de 1920 x 1024, et les fenetres de spec §4.1` — 1920 × 1024 → 1 ; 1920 × 953 → `closeTo(0.9307, 1e-4)` ; 1536 × 737 → `closeTo(0.7197, 1e-4)` ; 1264 × 625 → `closeTo(0.6104, 1e-4)` ; 3840 × 2104 → 2.
  2. `showsThreeColumns : 0,6 trois colonnes, 0,59 etroite (B154)`.
  3. `le portrait de la fenetre maximisee en 1080p a 100 % : x1 net` — `widePortraitScale(heroSceneScale(Size(1920, 953)), 1)` : `crisp`, `physical` 1.
  4. `a 125 %, le corps encadre la limite` — 1536 × 737 au rapport 1,25 → lissé, `physical` `closeTo(0.8997, 1e-4)` ; 1536 × 738 → net, 1 ; `widePortraitScale(0.72, 1.25)` → net, 1 (`boardSnapEpsilon`).
  5. `la tolerance de 10 % : t = 0,9 net, 0,8997 lisse, 1,05 net` — `portraitScaleAt`.
  6. `les echelles et leurs tailles : 1,333 lisse, 2 net, 0,61 lisse` — `portraitScaleAt(1.333)` lissé, `(238 * physical).round()` × `(346 * physical).round()` = 317 × 461 ; `(2)` net, 476 × 692 ; `(0.61)` lissé, 145 × 211.
  7. `la disposition etroite : 156 au rapport 3 lisse, 160 net a x2, 240 au rapport 1 net` — zone 156, dpr 3 → lissé, `physical` `closeTo(156 / 238 * 3, 1e-9)` (×2 physique ferait 158,7 > 156) ; zone 160, dpr 3 → net, 2 ; zone 240, dpr 1 → net, 1.
  8. `les pieds du portrait : (119, 334) pour 238 x 346`.
  9. `la place du portrait : les pieds sur le centre de l ombre, le coin cale sur le pixel physique` — `k` 1, dpr 1, ×1 net → `Rect.fromLTWH(354, 289, 238, 346)` ; `k = heroSceneScale(Size(1920, 953))`, dpr 1, ×1 net : `rect.left * k` et `rect.top * k` à `1e-6` d'un entier, `rect.left + 119 * rect.width / 238` à moins de `1 / k` de 473.
- [ ] **Step 2 : faire rougir.** `flutter test test/unit/hero_selection_layout_test.dart` → compilation.
- [ ] **Step 3 : implémenter** `nearestCrispScale` et la retouche de `BoardUnit.of`, puis le fichier ci-dessus.
- [ ] **Step 4 : vérifier.** Le fichier et `test/unit/board_unit_test.dart` → verts, ce dernier sans retouche (`git diff --stat HEAD -- test/unit/board_unit_test.dart` vide) ; `git diff HEAD -- lib/game/systems/board_unit.dart` ne touche que `nearestCrispScale` et les deux lignes de `BoardUnit.of` ; `dart analyze` → `No issues found!` ; `flutter test` → **2335** (2326 + 9).
- [ ] **Step 5 : commit.** `feat(bestiaire): la scene mise a l echelle et la regle du portrait`.

### Task 6: La liste des classes et la fiche du héros

Aucun test (ADR-113) : ce qui se voit va aux tests manuels M1 à M4, M19, M20. Les mesures sont celles de spec §4.2, §8 et §9 en px de scène ; les couleurs, celles de la maquette (`retenue.html:5-13`, `:37-135`). Aucun effet de survol (§5).

**Files :**
- Create : `lib/ui/widgets/hero_selection/class_medal.dart`, `class_rail.dart`, `hero_portrait.dart`, `hero_sheet.dart`, `passive_card.dart`, `signature_table.dart`
- Modify : `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` (puis `flutter gen-l10n`)

**Interfaces :**
- Consumes : `heroSelectionProvider` (Task 4) ; `HeroSelection.lotCount`, `heroStats`, `HeroStat`, `signatureKind` (Task 3) ; `passiveTriggerLabel`, `passiveMasteryLine`, `MasteryArrow`, `MasteryAtStart` (Task 2) ; `widePortraitScale`, `portraitRect` (Task 5) ; `effectIcons`, `effectVisualsOf` (`effect_style.dart:9`, `:104-115`) ; `ClassIdentity.colorOf` ; `mightTargets.sentence(l10n)` (`model_extensions.dart:145-149`), `StatRule.describe(l10n)` (`model_extensions.dart:168`).
- Produces (chaque widget lit `heroSelectionProvider` par `ref.watch` ; un geste passe par `ref.read(heroSelectionProvider.notifier)`). Les fichiers : `class_medal.dart` — `ClassMedal` ; `class_rail.dart` — `ClassRail` ; `hero_portrait.dart` — `SpriteImage`, `ScenePortrait` ; `hero_sheet.dart` — `HeroSheet`, `MightBlock`, `StatCard` ; `passive_card.dart` — `passiveTriggerIcon`, `TriggerPill`, `MasteryLineView`, `PassiveCard`, `PassiveCardsGrid`, `EqualHeightGrid` ; `signature_table.dart` — `SignatureTable` :
  - `ClassMedal({required HeroData hero, required double size})` — un disque `size` : fond radial de la couleur de la classe à 35 % vers `#0D0F18`, bordure 2 à la couleur de la classe, halo 12 ; dedans, `combatSprite` en `Image.asset` de largeur `2,2 × size`, `FilterQuality.medium` (lissé, A17), dans un `OverflowBox` d'alignement `Alignment(0, -0.92)` (D10), sous `ClipOval`.
  - `ClassRail()` — la liste de §4.2 : un élément par classe de `classes`, écart 12, défilant (`ListView.separated`) ; un élément : marge 10 × 12, coins 14, bordure 2, `ClassMedal` de 60, à 12 de lui le nom (19, `w500`, couleur de la classe) et l'orientation (`getDescription`, 13, italique, blanc à 69 %) ; choisie : bordure à sa couleur, fond de sa couleur à 22 % ; les autres : bordure blanche à 12 %, fond noir à 40 %. Taper → `chooseHero`.
  - `SpriteImage({required String asset, required Widget Function(BuildContext, ui.Image) builder})` — résout `AssetImage(asset)` par son `ImageStream` (écouteur retiré au `dispose` et au changement d'`asset`), `SizedBox.shrink()` tant que l'image n'est pas là.
  - `ScenePortrait({required HeroData hero, required double k, required double dpr})` — un `Stack` dont l'unique enfant est `Positioned.fromRect(rect: portraitRect(spriteWidth: image.width, spriteHeight: image.height, scale: widePortraitScale(k, dpr), k: k, dpr: dpr))` portant `RawImage(image:, fit: BoxFit.fill, filterQuality: crisp ? FilterQuality.none : FilterQuality.medium)` (B158) ; placé par la scène (Task 7, D6).
  - `HeroSheet()` — 910 × 988 : fond `#262A38`, bordure 2 et halo 22 à la couleur de la classe, coins 16 ; dans un `Stack` aux coordonnées de la fiche : le halo radial du tiers gauche (0 à 350) ; l'ombre, ellipse de 260 × 26 en (46, 590), `radial-gradient(#000a, #0000 70%)` ; sous le portrait, en (24, 640), largeur 310, écart 12 : le nom (42, `w500`, couleur de la classe, ombre portée), l'orientation (16, italique), puis `MightBlock` ; la zone de droite en (350, 22), 536 × 944, `SingleChildScrollView`, en colonne, écart 12 : `StatCard` en rangée d'`Expanded` (écart 12), `heroSelectPassivesLabel` (13,5, `w500`, couleur de la classe, 8 au-dessus), `PassiveCardsGrid`, `l10n.signatures` (même style, 14 au-dessus, 8 dessous), `SignatureTable`. Le portrait n'en est pas.
  - `MightBlock({required HeroData hero})` — 12,5, `#FFB74D`, fond blanc à 5 %, coins 8, marge 7 × 10 : `mightTargets.sentence(l10n)`, puis chaque `statRules[i].describe(l10n)` en italique (A22, **B162**).
  - `StatCard({required HeroStat stat, required int value})` — hauteur 118, coins 12, bordure 1,5 blanche à 19 % ; l'icône (28) et sa couleur, celles d'aujourd'hui (`class_selection_screen.dart:392-436`) : `maxHp` `Icons.favorite` `redAccent`, `mana` `Icons.diamond_rounded` `cyanAccent`, `mastery` `Icons.shield_outlined` `lightBlueAccent`, `crit` `Icons.bolt_outlined` `redAccent`, `luck` `Icons.casino_outlined` `amberAccent` ; la valeur (26, gras), `l10n.intentPercent(value)` pour `crit` ; le nom (`heroStat*`, 12, capitales, espacement 0,06 em) (A21).
  - `IconData passiveTriggerIcon(RelicTrigger trigger)` — le `switch` exhaustif de spec §8.1 (D13) : `wb_twilight_rounded`, `hourglass_bottom_rounded`, `shield_rounded`, `style_rounded` (les cinq « on joue une carte »), `dangerous_rounded`, `flag_rounded` (les deux débuts).
  - `TriggerPill({required RelicTrigger trigger})` — §8.1 : 12,5, `w500`, `#FFE082`, fond blanc à 8 %, bordure blanche à 19 %, marge 3 / 10 / 3 / 7, l'icône (16) puis `passiveTriggerLabel` ; passe à la ligne.
  - `MasteryLineView({required MasteryLine line})` — `MasteryArrow` : `label` (blanc à 63 %), `base` barré (14, blanc à 75 %), « → », `mastered` (15, gras, `#40E0FF`), `unit` ; `MasteryAtStart` : son texte, en italique, `#40E0FF` à 75 %.
  - `PassiveCard({required PassiveData passive})` — §8 : coins 14, marge 12 / 12 / 10, contenu centré en colonne, écart 8 ; non cochée : bordure 1,5 blanche à 19 %, fond `#0D1020` à 80 % ; cochée (B150) : bordure 2 à la couleur de la classe, dégradé de cette couleur à 30 % vers `#0D1020`, levée de 10 (`Transform.translate`), halo 18 ; de haut en bas `TriggerPill`, l'icône (`effectIcons[passive.icon] ?? Icons.help_outline`, 52, couleur de la classe si cochée, blanc à 69 % sinon, 6 au-dessus), le nom (16, gras), la description (12,5, blanc à 85 %), puis en bas — un `Spacer`, la carte recevant de la grille sa hauteur commune ; aucun `LayoutBuilder` dans la carte, que la grille mesure par sa hauteur intrinsèque —, sous un filet blanc à 12 %, `MasteryLineView` de `passiveMasteryLine(passive, hero.mastery, l10n)` s'il y en a une, et la rangée du bouton radio (22, `radio_button_checked` / `_unchecked`, couleur de la classe) et de `heroSelectLotCount(lotCount(passive))` (12,5, blanc à 63 %). Taper → `choosePassive`.
  - `PassiveCardsGrid()` — un `ConsumerWidget` qui rend, pour les `passives`, une `PassiveCard` chacune dans `EqualHeightGrid(columns: 3, spacing: 12, minCellHeight: 400)` ; rien sans passif (A5).
  - `EqualHeightGrid({required List<Widget> children, required int columns, required double spacing, required double minCellHeight})` — un `MultiChildRenderObjectWidget` et son `RenderBox` (`ContainerRenderObjectMixin`, `RenderBoxContainerDefaultsMixin`, `ContainerBoxParentData<RenderBox>` posée par `setupParentData`), **toutes les cellules à la hauteur de la plus haute, toutes rangées confondues** (A3, D7) : la largeur d'une cellule `w = (constraints.maxWidth − (columns − 1) × spacing) / columns` ; sa hauteur `h = max(minCellHeight, max des child.getMaxIntrinsicHeight(w))` ; chaque enfant posé en `BoxConstraints.tight(Size(w, h))`, par rangées de `columns`, rangée `i` en `y = i × (h + spacing)` (une rangée incomplète garde des cellules de `w`) ; sa taille, `constraints.maxWidth` (la zone de droite lui donne des contraintes lâches, 0 à 536 : jamais `minWidth`) et `rangées × h + (rangées − 1) × spacing` ; `getMinIntrinsicHeight` et `getMaxIntrinsicHeight` rendent cette même hauteur (la zone de droite défile, A3) ; `paint` et `hitTestChildren` par `defaultPaint` et `defaultHitTestChildren`. Au-delà de trois passifs, les rangées passent à la ligne sans rétrécir.
  - `SignatureTable()` — §9 : un `Table` (colonnes `IntrinsicColumnWidth` ×3 puis `FlexColumnWidth`), fond noir à 35 %, coins 12 ; l'en-tête `heroSelectSignatureHeader`, `…CostHeader`, `…CooldownHeader`, `…EffectHeader` en capitales (12, espacement 0,08 em, couleur de la classe, marge 7 × 10, filet 1,5 à la couleur à 50 %) ; une ligne par `hero.getSignatures(registry)` (13,5, marge 9 × 10, filet blanc à 9 %) : l'icône et la couleur de `effectVisualsOf(registry.effectIcons, signatureKind(s) ?? '')` (19) puis le nom en gras sur une ligne (**B163**) ; `Icons.diamond_rounded` (17, `#18FFFF`) et `cost`, centrés, 0 écrit ; `Icons.schedule_rounded` (17, `#FFD54F`) et `signatureTurnsLeft(cooldown)`, centrés ; `getDescription(locale)`, blanc à 85 %. Rien au survol. `HeroSheet` ne montre ni titre ni tableau sans signature.
- Les clés ARB (11, en français et en anglais, textes de spec §12, à la suite de `heroSelectPickHint`) : `heroSelectPassivesLabel`, `heroSelectLotCount` (`plural`, `count` de type `int`), `heroSelectSignatureHeader`, `heroSelectCostHeader`, `heroSelectCooldownHeader`, `heroSelectEffectHeader`, `heroStatMaxHp`, `heroStatMana`, `heroStatMastery`, `heroStatCrit`, `heroStatLuck`.

**Trous confiés à cette tâche :** les cartes de passif à hauteur commune, une description longue (Canalisation, 178 signes) dans une carte de 170 de large, la hauteur des cartes du Mage avec la ligne de Maîtrise 0 → M4 et **M19** ; ces widgets n'ont de lecteur qu'à la Task 7 (la scène) et à la Task 8 (la page étroite).

- [ ] **Step 1 : implémenter** les widgets aux signatures ci-dessus ; les vingt-deux entrées ARB ; `flutter gen-l10n`.
- [ ] **Step 2 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → **2335** ; `git grep -n "FilterQuality.none" -- lib/ui/widgets/hero_selection` → seulement `hero_portrait.dart` (le médaillon est lissé, A17).
- [ ] **Step 3 : commit.** `feat(bestiaire): la liste des classes et la fiche du heros` (les trois `app_localizations*.dart` compris).

### Task 7: La colonne du deck et l'écran — *tâche à risque*

La colonne reprend en 612 de large ce que l'écran de constitution faisait sur toute la largeur ; dans la scène réduite (`k ≈ 0,61`, la fenêtre restaurée), c'est elle qui casse d'abord. Ses emplacements et son bouton restent en place, la zone du lot et des neutres défile entre eux (A3). La somme verticale de spec §4.2 (le bas à ≈ 927, à ≈ 81 du bord du panneau) se vérifie à l'écran (Task 10).

**Files :**
- Create : `lib/ui/widgets/hero_selection/hero_deck_column.dart`, `lib/ui/widgets/hero_selection/hero_selection_scene.dart`, `lib/ui/screens/hero_selection_screen.dart`
- Modify : `lib/ui/widgets/content_editor/dashed_border.dart` (D9) ; `lib/ui/widgets/game_button.dart:41-42` et `lib/services/audio/game_moment.dart:36-37` (deux commentaires, S1) ; `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` (puis `flutter gen-l10n`)

**Interfaces :**
- Consumes : `heroSelectionProvider` (Task 4) ; `CardToggle`, `SlotGroup`, `DeckSlot` (Task 3) ; `pickCountWord` (Task 2) ; `heroSceneWidth`, `heroSceneHeight`, `heroSceneScale`, `snapToPhysical` (Task 5) ; `ClassRail`, `HeroSheet`, `ScenePortrait` (Task 6) ; `UiCard.fromData` (`ui_card.dart:80-87`) ; `context.showNotification` (`notification_overlay.dart:87-91`).
- Produces : `HeroSelectionScreen()` ; `HeroSelectionScene({required Size body, required double k})` ; `HeroDeckColumn()` et les pièces que la Task 8 réemploie : `tapDeckCard(BuildContext, WidgetRef, CardData)`, `enterUmbra(BuildContext, WidgetRef)`, `DeckCounter`, `DeckSlotsRow({double? slotWidth, required double spacing})`, `DeckSlotView`, `DeckOfferSection`, `OfferCard`, `EnterUmbraButton({double? width, required double height})`.
- Les clés ARB (3, textes de spec §12) : `heroSelectTitle`, `heroSelectDeckTitle`, `heroSelectSlotNeutral`.

**Trous confiés à cette tâche :** l'écran observe le fournisseur (Review Focus 1, code ci-dessous) ; l'infobulle de `UiCard` s'ouvre dans l'`Overlay`, hors du `FittedBox`, à sa taille d'aujourd'hui → M8, M13 ; `UiCard` à 94 et 100 de large → **M20** ; la colonne à l'écran, maximisée et restaurée → Task 10, Step 5 ; le son de validation d'« Entrer dans l'Umbra », `GameMoment.uiTap` comme aujourd'hui par le `GameButton` de `CardDraftLayout` (`card_draft_layout.dart:103-111`, `game_button.dart:41-45`), joué par `enterUmbra` (S1) → **M22**.

- [ ] **Step 1 : le cadre en pointillés (D9).** Dans `dashed_border.dart`, `DashedBorder` gagne `this.strokeWidth = 1,` (champ `final double strokeWidth;`, doc : « L'épaisseur du trait. ») et le passe au peintre ; `_DashedOutlinePainter` gagne `required this.strokeWidth`, `..strokeWidth = strokeWidth`, `.deflate(strokeWidth / 2)` au lieu de `.deflate(0.5)`, et `shouldRepaint` compare aussi `strokeWidth`. Ses deux lecteurs (`asset_field.dart:218`, `form_blocks.dart:166`) ne changent pas.

- [ ] **Step 2 : la colonne du deck.** `lib/ui/widgets/hero_selection/hero_deck_column.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection.dart';
import '../../../game/systems/passive_card_texts.dart';
import '../../../game/systems/starter_draft.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/data/card_data.dart';
import '../../../services/audio/audio_providers.dart';
import '../../../services/audio/game_moment.dart';
import '../../screens/map_screen.dart';
import '../class_identity.dart';
import '../content_editor/dashed_border.dart';
import '../notification_overlay.dart';
import '../ui_card.dart';

/// Prend ou rend [card] (spec P-05 vague 4 bis, §10, A13) : le son à chaque
/// geste ; sur un refus, l'avertissement d'aujourd'hui, celui du groupe plein.
void tapDeckCard(BuildContext context, WidgetRef ref, CardData card) {
  ref.read(audioDirectorProvider).onMoment(GameMoment.draftCardPick);
  final outcome = ref.read(heroSelectionProvider.notifier).toggleCard(card);
  if (outcome != CardToggle.refused) return;
  final l10n = AppLocalizations.of(context)!;
  final draft = ref.read(heroSelectionProvider).draft;
  context.showNotification(
    card.passive != null
        ? l10n.draftDeckSnackbarMaxLot(draft.lotQuota)
        : l10n.draftDeckSnackbarMaxNeutral(draft.neutralQuota),
    type: NotificationType.warning,
  );
}

/// Lance la run et ouvre la carte (§11.1) : rien n'est engagé avant ce geste.
/// Le bouton n'est pas un `GameButton` : le son de validation d'aujourd'hui,
/// `uiTap`, se joue donc ici.
void enterUmbra(BuildContext context, WidgetRef ref) {
  ref.read(audioDirectorProvider).onMoment(GameMoment.uiTap);
  ref.read(heroSelectionProvider.notifier).startRun();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const MapScreen()),
    (route) => route.isFirst,
  );
}

/// La colonne du deck (B152, §10), dans la scène : le panneau de 664 × 988 en
/// (1232, 20), son contenu en (1258, 38), 612 de large. Les emplacements et le
/// bouton restent en place ; le lot et les neutres, entre eux, défilent s'ils
/// débordent (A3).
class HeroDeckColumn extends ConsumerWidget {
  const HeroDeckColumn({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final color = ClassIdentity.colorOf(selection.hero);
    final passive = selection.passive;
    final draft = selection.draft;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xCC10121A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
      ),
      // `Container` ajoute la bordure (1,5) à la marge : 24,5 + 1,5 met le
      // contenu en (1258, 38) de la scène, sur 664 − 2 × 26 = 612 de large.
      padding: const EdgeInsets.fromLTRB(24.5, 16.5, 24.5, 16.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.heroSelectDeckTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              DeckCounter(picked: selection.chosen.length, color: color),
            ],
          ),
          const SizedBox(height: 20),
          const DeckSlotsRow(slotWidth: 100, spacing: 12),
          const SizedBox(height: 20),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 14),
          // La seule zone qui défile (A3). `Flexible` la laisse à sa hauteur
          // tant qu'elle tient : le bouton suit les neutres de 22, comme la
          // maquette, au lieu de tomber au bas du panneau.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sans passif, ni lot ni section (A5).
                  if (passive != null && draft.lot.isNotEmpty) ...[
                    DeckOfferSection(
                      title: l10n.draftDeckLotSection(
                        passive.getName(l10n.localeName),
                      ),
                      titleColor: color,
                      cards: draft.lot,
                      quota: draft.lotQuota,
                      cardWidth: 94,
                      runSpacing: 8,
                    ),
                    const SizedBox(height: 20),
                  ],
                  DeckOfferSection(
                    title: l10n.draftDeckNeutralSection,
                    titleColor: Colors.white,
                    cards: draft.neutrals,
                    quota: draft.neutralQuota,
                    cardWidth: 94,
                    runSpacing: 16,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Center(child: EnterUmbraButton(width: 440, height: 56)),
        ],
      ),
    );
  }
}

/// Le compteur `n/5` (`draftDeckQuota`), dans sa pastille.
class DeckCounter extends StatelessWidget {
  const DeckCounter({super.key, required this.picked, required this.color});

  final int picked;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
      ),
      child: Text(
        l10n.draftDeckQuota(picked, StarterDraft.deckSize),
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }
}

/// Les cinq emplacements, dans l'ordre de `slots` (A13) : de [slotWidth] de
/// large, ou d'un cinquième de la rangée chacun quand il est nul (§5).
class DeckSlotsRow extends ConsumerWidget {
  const DeckSlotsRow({super.key, this.slotWidth, required this.spacing});

  final double? slotWidth;
  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(heroSelectionProvider).slots;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < slots.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          if (slotWidth == null)
            Expanded(child: DeckSlotView(slot: slots[i]))
          else
            SizedBox(width: slotWidth, child: DeckSlotView(slot: slots[i])),
        ],
      ],
    );
  }
}

/// Un emplacement : sa carte, que taper rend ; vide, un cadre en pointillés
/// qui porte le nom du passif coché pour le lot (B160), « neutre » sinon.
class DeckSlotView extends ConsumerWidget {
  const DeckSlotView({super.key, required this.slot});

  final DeckSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final card = slot.card;
    if (card != null) {
      return UiCard.fromData(
        card: card,
        locale: l10n.localeName,
        l10n: l10n,
        onTap: () => tapDeckCard(context, ref, card),
      );
    }
    final color = ClassIdentity.colorOf(selection.hero);
    final isLot = slot.group == SlotGroup.lot;
    return AspectRatio(
      aspectRatio: 70 / 110,
      child: DashedBorder(
        color: isLot
            ? color.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.25),
        radius: 8,
        strokeWidth: 2,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              // Un emplacement du lot n'existe qu'avec un passif coché.
              isLot
                  ? selection.passive!.getName(l10n.localeName)
                  : l10n.heroSelectSlotNeutral,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isLot
                    ? Color.lerp(color, Colors.white, 0.15)
                    : Colors.white.withValues(alpha: 0.33),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une section de l'offre (§10, points 4 et 5) : le titre et son quota,
/// l'invite à droite ; 18 dessous, les cartes de [cardWidth], écart 8.
class DeckOfferSection extends ConsumerWidget {
  const DeckOfferSection({
    super.key,
    required this.title,
    required this.titleColor,
    required this.cards,
    required this.quota,
    required this.cardWidth,
    required this.runSpacing,
  });

  final String title;
  final Color titleColor;
  final List<CardData> cards;
  final int quota;
  final double cardWidth;
  final double runSpacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final picked = cards.where(selection.isChosen).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.draftDeckQuota(picked, quota),
                    style: const TextStyle(color: Colors.white, fontSize: 17),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.heroSelectPickHint(pickCountWord(quota)),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.63),
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: runSpacing,
          children: [
            for (final card in cards)
              SizedBox(width: cardWidth, child: OfferCard(card: card)),
          ],
        ),
      ],
    );
  }
}

/// Une carte de l'offre : prise, l'aspect et la pastille cochée d'aujourd'hui ;
/// d'un groupe plein, estompée à 0,4 (A13).
class OfferCard extends ConsumerWidget {
  const OfferCard({super.key, required this.card});

  final CardData card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final taken = selection.isChosen(card);
    // Le plafond se lit par groupe : une carte du lot reste claire tant que
    // le lot n'est pas plein, même si les neutres le sont.
    final groupFull = !taken && !selection.accepts(card);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: groupFull ? 0.4 : 1.0,
      child: Stack(
        children: [
          UiCard.fromData(
            card: card,
            locale: l10n.localeName,
            l10n: l10n,
            isSelected: taken,
            onTap: () => tapDeckCard(context, ref, card),
          ),
          if (taken)
            Positioned(
              top: 8,
              right: 8,
              child: IgnorePointer(
                child: _TakenBadge(
                  color: ClassIdentity.colorOf(selection.hero),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TakenBadge extends StatelessWidget {
  const _TakenBadge({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 4),
        ],
      ),
      child: const Icon(Icons.check, color: Colors.white, size: 16),
    );
  }
}

/// « Entrer dans l'Umbra » (§10, point 6) : sur le dégradé de la classe quand
/// le deck est complet ; éteint et sans geste sinon.
class EnterUmbraButton extends ConsumerWidget {
  const EnterUmbraButton({super.key, this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;
    final enabled = selection.isComplete;
    return GestureDetector(
      onTap: enabled ? () => enterUmbra(context, ref) : null,
      child: Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: enabled
              ? ClassIdentity.gradientOf(ClassIdentity.colorOf(selection.hero))
              : null,
          color: enabled ? null : const Color(0xFF2A2B33),
          borderRadius: BorderRadius.circular(12),
          border: enabled
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.19)),
        ),
        child: Text(
          l10n.draftDeckProceed,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
            color: enabled
                ? Colors.white
                : Colors.white.withValues(alpha: 0.44),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3 : la scène.** `lib/ui/widgets/hero_selection/hero_selection_scene.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../game/controllers/hero_selection_controller.dart';
import '../../../game/systems/hero_selection_layout.dart';
import 'class_rail.dart';
import 'hero_deck_column.dart';
import 'hero_portrait.dart';
import 'hero_sheet.dart';

/// La scène de la sélection du héros (A1) : 1920 × 1024 sous l'en-tête, mise
/// à l'échelle d'un seul facteur [k] par un `FittedBox`, centrée dans [body],
/// son coin calé sur le pixel physique pour qu'un portrait net le reste (B158).
class HeroSelectionScene extends ConsumerWidget {
  const HeroSelectionScene({super.key, required this.body, required this.k});

  final Size body;
  final double k;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final hero = ref.watch(heroSelectionProvider).hero;
    final width = heroSceneWidth * k;
    final height = heroSceneHeight * k;
    return Stack(
      children: [
        Positioned(
          left: snapToPhysical((body.width - width) / 2, dpr),
          top: snapToPhysical((body.height - height) / 2, dpr),
          width: width,
          height: height,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: heroSceneWidth,
              height: heroSceneHeight,
              child: Stack(
                children: [
                  const Positioned(
                    left: 24,
                    top: 20,
                    width: 250,
                    height: 988,
                    child: ClassRail(),
                  ),
                  const Positioned(
                    left: 298,
                    top: 20,
                    width: 910,
                    height: 988,
                    child: HeroSheet(),
                  ),
                  // Le portrait se place en coordonnées de scène, au-dessus de
                  // la fiche : c'est là que son coin se cale sur le pixel
                  // physique. Il ne prend aucun geste.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ScenePortrait(hero: hero, k: k, dpr: dpr),
                    ),
                  ),
                  const Positioned(
                    left: 1232,
                    top: 20,
                    width: 664,
                    height: 988,
                    child: HeroDeckColumn(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4 : l'écran.** `lib/ui/screens/hero_selection_screen.dart` (A18, §11.1, **B159**) :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelike_card_game/l10n/app_localizations.dart';

import '../../game/controllers/hero_selection_controller.dart';
import '../../game/systems/hero_selection_layout.dart';
import '../../services/audio/audio_providers.dart';
import '../../services/audio/music_scene.dart';
import '../widgets/hero_selection/hero_selection_scene.dart';
import '../widgets/page_header.dart';
import '../widgets/screen_scaffold.dart';
import 'card_dictionary_screen.dart';

/// La sélection du héros (B147) : la classe, son passif et le deck de départ
/// sur un seul écran. La run ne naît qu'à « Entrer dans l'Umbra ».
class HeroSelectionScreen extends ConsumerWidget {
  const HeroSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(musicConductorProvider).onScene(MusicScene.menu);
    // Observé, et non lu : le fournisseur `autoDispose` vit tant que l'écran
    // l'observe ; lu dans un geste sans observateur, il renaîtrait vide (A4).
    ref.watch(heroSelectionProvider);
    final l10n = AppLocalizations.of(context)!;

    return ScreenScaffold(
      backgroundType: ScreenBackgroundType.dark,
      appBar: PageHeader(
        title: l10n.heroSelectTitle,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: l10n.cardDictionary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CardDictionaryScreen(),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final body = constraints.biggest;
          return HeroSelectionScene(body: body, k: heroSceneScale(body));
        },
      ),
    );
  }
}
```

- [ ] **Step 5 : les textes et les deux commentaires du son.** Les six entrées ARB des trois clés, à la suite de `heroSelectLotCount` ; `flutter gen-l10n`. Les commentaires « point unique » de `uiTap`, sans changer une ligne de code : `game_button.dart:41-42` → « Le son de validation d'interface : tout menu passe par ce bouton, donc aucun ecran n'a besoin de cabler `uiTap` lui-meme — sauf « Entrer dans l'Umbra », que `enterUmbra` joue (son bouton n'est pas un `GameButton`). » ; `game_moment.dart:36-37` → « Validation d'un bouton d'interface. Emis par `GameButton`, donc par tout menu sans cablage ecran par ecran, et par `enterUmbra` (la selection du heros), dont le bouton n'en est pas un. »
- [ ] **Step 6 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → **2335** ; `flutter test test/unit/hero_selection_controller_test.dart` → vert ; `git diff HEAD -- lib/ui/widgets/game_button.dart lib/services/audio/game_moment.dart` ne change que des lignes de commentaire.
- [ ] **Step 7 : commit.** `feat(bestiaire): la colonne du deck et l ecran de selection du heros` (les trois `app_localizations*.dart` compris).

### Task 8: La sélection du héros sur fenêtre étroite (B154)

Sous `k < 0,6`, une seule colonne qui défile, aux tailles en px logiques, sans facteur `k` (spec §5). Aucun test (ADR-113) : M14.

**Files :**
- Create : `lib/ui/widgets/hero_selection/hero_selection_narrow.dart`
- Modify : `lib/ui/screens/hero_selection_screen.dart` (le `builder` du `LayoutBuilder`) ; `class_rail.dart`, `hero_portrait.dart`, `passive_card.dart`, `signature_table.dart` (leurs variantes étroites)

**Interfaces :**
- Consumes : `showsThreeColumns`, `narrowPortraitScale` (Task 5) ; `SpriteImage`, `ClassMedal`, `MightBlock`, `StatCard`, `TriggerPill`, `MasteryLineView`, `passiveTriggerIcon` (Task 6) ; `DeckCounter`, `DeckSlotsRow`, `DeckOfferSection`, `EnterUmbraButton` (Task 7).
- Produces :
  - `ClassStrip()` (`class_rail.dart`) — le bandeau horizontal défilant : `ClassMedal` de 48 et le nom, la classe choisie encadrée à sa couleur ; taper → `chooseHero`.
  - `NarrowPortrait({required HeroData hero, required double zone})` (`hero_portrait.dart`) — `SpriteImage` puis `RawImage` de `image.width × scale.physical / dpr` sur `image.height × scale.physical / dpr`, `scale = narrowPortraitScale(zone: zone, spriteWidth: image.width, dpr: dpr)`, `FilterQuality.none` quand net, `medium` sinon ; aligné en bas au centre de sa zone.
  - `PassiveRow({required PassiveData passive})` (`passive_card.dart`) — une carte par rangée, pleine largeur, le coché de `PassiveCard` : à gauche `TriggerPill` et l'icône (36) ; au milieu le nom, la description, `MasteryLineView` ; à droite le bouton radio et `heroSelectLotCount`. Taper → `choosePassive`.
  - `SignatureBlocks()` (`signature_table.dart`) — un bloc par signature, empilés : l'icône (B163) et le nom ; le coût et la recharge (mêmes icônes que le tableau) ; l'effet.
  - `HeroSelectionNarrow()` — une `Column` : un `Expanded(SingleChildScrollView)` portant, marge 12, écart 16 : `ClassStrip` ; une `Row` de `NarrowPortrait(zone: 0,4 × largeur)` et, à côté, le nom, l'orientation, `MightBlock` ; les `StatCard` en `Wrap` (largeur 96 chacune) ; `heroSelectPassivesLabel` et les `PassiveRow` ; `l10n.signatures` et `SignatureBlocks` (rien sans signature) ; `heroSelectDeckTitle` ; `DeckSlotsRow(spacing: 8)` (un cinquième de la largeur chacun) ; le lot puis les neutres en `DeckOfferSection` (cartes de 94, `runSpacing` 8 et 16 ; le lot absent sans passif). Puis, **hors du défilement**, fixée en bas, marge 12 : une `Row` de `DeckCounter` et d'`Expanded(EnterUmbraButton(height: 48))`, écart 12.
- L'écran : `final k = heroSceneScale(body); return showsThreeColumns(k) ? HeroSelectionScene(body: body, k: k) : const HeroSelectionNarrow();`.

**Trous confiés à cette tâche :** le bouton et le compteur fixés en bas, l'appui long ouvre l'infobulle (le geste par défaut de `Tooltip` au toucher) → M14 ; le portrait étroit au pixel près → testé à la Task 5 (test 7) ; **M13 et M14 sur le web** (Edge maximisé en 1080p à 100 % puis à 125 % : `k` à mesurer, ≈ 0,87 et ≈ 0,66 la barre du navigateur en moins, donc trois colonnes ; à 125 %, les faces de carte jugées sur les valeurs des effets, non sur le titre ; le héros lissé sur le web à 100 % comme à 125 %, `t` ≈ 0,87 et ≈ 0,83, sa netteté jugée dans l'application Windows) → **M21**.

- [ ] **Step 1 : implémenter** aux signatures ci-dessus.
- [ ] **Step 2 : vérifier.** `dart analyze` → `No issues found!` ; `flutter test` → **2335**.
- [ ] **Step 3 : commit.** `feat(bestiaire): la selection du heros sur fenetre etroite`.

### Task 9: Les deux écrans remplacés partent — *tâche à risque*

La liste de spec §11.2, rien de plus, rien de moins : les trois entrées passent au nouvel écran ; `ClassSelectionScreen`, `StarterDeckDraftScreen`, ce qu'eux seuls lisaient et les commentaires devenus faux partent ou sont réécrits. **`lib/tutorial/` n'est pas touché** (O1, B153) : `ClassPassiveList` (`isMobile` compris, A15), `StarterDraft`, `UiCard.fromData`, `StatRule.describe` et les clés `draftDeckLotSection`, `draftDeckNeutralSection`, `draftDeckQuota` qu'il lit restent tels quels.

**Files :**
- Modify : `lib/ui/screens/home_screen.dart:9`, `:100`, `:137` ; `lib/ui/widgets/hud/death_overlay.dart:3`, `:52` ; `lib/ui/widgets/signature_tile.dart` ; `lib/ui/screens/card_dictionary_screen.dart:239` ; `lib/ui/widgets/draft/card_draft_layout.dart:15-17`, `:29`, `:64-94` ; `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` ; les commentaires de spec §11.3 ; `lib/game/controllers/combat/turn_phase_manager.dart:40-41` ; `test/unit/debug_run_test.dart:41`
- Delete : `lib/ui/screens/class_selection_screen.dart`, `lib/ui/screens/starter_deck_draft_screen.dart`

**Interfaces :**
- Consumes : `HeroSelectionScreen` (Task 7) ; `passiveTriggerLabel` (Task 2) et `passiveTriggerIcon` (Task 6), que le commentaire de `relic_data.dart` nomme.

**Trous confiés à cette tâche :** l'en-tête de l'écran du boss inchangé après le retrait d'`onBack`, du `Stack` et du `Padding` → M17 ; `SignatureTile` garde au dictionnaire l'aspect d'aujourd'hui → **M18** ; `ClassPassiveList` et `StarterDraft` gardent leur API, `lib/tutorial` intact → les tests du tutoriel verts (Step 7) et Task 10, Step 3.

- [ ] **Step 1 : les trois entrées.** `home_screen.dart:9` : `import 'hero_selection_screen.dart';` remplace `import 'class_selection_screen.dart';`. `:100` (la run de debug, le mode posé avant à `:98`, inchangé) et `:137` (« Nouvelle partie ») :

```dart
      MaterialPageRoute(builder: (context) => const HeroSelectionScreen()),
```

  `death_overlay.dart:3` : `import '../../screens/hero_selection_screen.dart';` ; `:52` (« Changer de classe », toujours un `pushReplacement`) :

```dart
                        builder: (context) => const HeroSelectionScreen(),
```

- [ ] **Step 2 : les deux écrans.** `git rm lib/ui/screens/class_selection_screen.dart lib/ui/screens/starter_deck_draft_screen.dart` — `_InteractiveClassCard` (inclinaison, halo, flottement, dépliage) et `_PremiumSelectionButton` partent avec le premier.

- [ ] **Step 3 : `SignatureTile` sans `detailed` (A16).** `card_dictionary_screen.dart:239` : la ligne `detailed: true,` part. `lib/ui/widgets/signature_tile.dart` devient :

```dart
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/data/signature_data.dart';
import 'ui_card/ui_card_helpers.dart';

/// La signature d'une classe au dictionnaire des cartes : une tuile
/// rectangulaire qui lit la donnée, jamais une `SignatureInstance` (hors
/// combat, il n'y a pas de run) — le nom, le libellé du type, le coût et la
/// recharge, l'effet.
class SignatureTile extends StatelessWidget {
  final SignatureData signature;
  final Color classColor;

  const SignatureTile({
    super.key,
    required this.signature,
    required this.classColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = l10n.localeName;
    const bodySize = 14.0;

    return Container(
      decoration: BoxDecoration(
        color: neutralCardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: classColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              signature.getName(locale),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              getCardTypeLabel(context, signature.type),
              style: TextStyle(
                color: getCardTypeColor(signature.type),
                fontSize: bodySize,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.signatureCostAndCooldown(signature.cost, signature.cooldown),
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: bodySize,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              signature.getDescription(locale),
              style: const TextStyle(color: Colors.white70, fontSize: bodySize),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4 : `CardDraftLayout` sans `onBack`.** Dans `card_draft_layout.dart`, le champ et sa doc (`:15-17`) et le paramètre `this.onBack,` (`:29`) partent ; l'en-tête n'a plus qu'un enfant, si bien que le `Stack` (`:64-94`, `StackFit.passthrough` et son commentaire compris) et le `Padding` à marge conditionnelle partent avec le bouton retour : le `Container` de l'en-tête (`:44-95`) porte directement son contenu, l'écran du boss inchangé.

```dart
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 20,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2C).withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: themeColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: themeColor.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _buildHeaderContent(isMobile),
            ),
```

- [ ] **Step 5 : les clés ARB qui partent.** `app_fr.arb` : `selectClass` (`:5`), `select` (`:30`), `draftDeckTitle`, `draftDeckSubtitle`, `draftDeckSelectedCount` (`:213-215`). `app_en.arb` : `selectClass` (`:8`), `select` (`:48`), `draftDeckTitle`, `draftDeckSubtitle`, `draftDeckSelectedCount` et `@draftDeckSelectedCount` (`:525-532`). Aucune clé gardée ne change de texte. `flutter gen-l10n`.

- [ ] **Step 6 : les commentaires et le message (A20, spec §11.3).** Réécrits sans changer une ligne de code :
  - `passive_availability.dart:8-9` → « Tout lecteur qui choisit un passif passe par ici : la sélection du héros, le tutoriel. Aucun ne lit `PassiveData.classes` ni les lots lui-même. »
  - `hero_data.dart:14-16` → « L'illustration de la classe — 1696 x 2528 pour les trois classes livrées : les stats et l'éditeur la montrent ; la sélection du héros et le combat dessinent [combatSprite]. » ; `:54` → « Rang d'affichage à la sélection du héros. Donnée de présentation : »
  - `model_extensions.dart:145` → « La phrase que lit le joueur à la sélection du héros (spec P-41, §8.3). »
  - `music_scene.dart:3-4` → « Accueil, Deck, Reglages (heritee), Notes de version, Dictionnaire, Selection du heros. » ; `:7-9` → « Carte du monde, Boutique, Evenement, Repos, Selection de carte au repos, Forge, Echange de reliques, Draft de recompense, Draft de carte de boss. »
  - `run_controller.dart:388` → « La run naît ici, à l'entrée dans l'Umbra, un écran après le bouton qui a déclaré son mode : »
  - `debug_run_controller.dart:14-16` → « Vrai quand la *prochaine* run doit etre une run debug. Pose par le bouton de l'accueil, consomme par `startNewRun` — qui n'intervient qu'un ecran plus loin, a l'entree dans l'Umbra. »
  - `relic_data.dart:17-19` → « … aucune relique ne l'emploie. Les `switch` de l'énumération étant exhaustifs, le compilateur désigne ses lecteurs d'affichage : les trois des reliques, et les deux de la carte de passif (`passiveTriggerLabel`, `passiveTriggerIcon`). » ; `:24` → « aucune relique ne l'emploie. Les `switch` d'affichage le nomment. »
  - `card_data.dart:473-476` → « Partagé par `CardDictionaryScreen`, la sélection du héros et le tutoriel (tous deux par `StarterDraft`) pour que les trois pools s'affichent dans un ordre choisi, … »
  - `deck_screen.dart:173-175` → « Les signatures de la run : côte à côte, empilées sous 600 px. Chacune garde la hauteur de son contenu, pour qu'une fiche longue n'étire pas sa voisine. »
  - `turn_phase_manager.dart:40-41` → `'startPlayerCombat: masterDeck vide — '` `'HeroSelectionScreen a-t-il été court-circuité ?'`.
  - `debug_run_test.dart:41` : le nom devient `le bouton Run Debug marque la run nee a l entree dans l Umbra` (le compte ne change pas).

- [ ] **Step 7 : vérifier.** `git grep -n "ClassSelectionScreen\|StarterDeckDraftScreen\|class_selection_screen\|starter_deck_draft_screen" -- lib test ':!lib/tutorial'` → rien ; `git grep -n "detailed" -- lib/ui/widgets/signature_tile.dart lib/ui/screens/card_dictionary_screen.dart` → rien ; `git grep -n "onBack" -- lib/ui/widgets/draft` → rien ; `flutter test test/tutorial test/unit/starter_draft_test.dart test/unit/stat_rule_label_test.dart test/unit/debug_run_test.dart` → verts ; `git diff --stat HEAD -- lib/tutorial` → vide ; `dart analyze` → `No issues found!` ; `flutter test` → **2335**.
- [ ] **Step 8 : commit.** `feat(bestiaire): les deux ecrans remplaces par la selection du heros partent` (les trois `app_localizations*.dart` et `test/unit/debug_run_test.dart` compris ; les deux suppressions par `git rm`).

### Task 10: La vérification finale

Aucun code ; un correctif éventuel retourne à la tâche qui possède le fichier, puis ces contrôles se rejouent. **Chaque commande qui lit `$BASE` commence, dans le même appel de shell, par `BASE=fdc23a3b;`** : une variable ne passe pas d'un appel ni d'un sous-agent à l'autre.

- [ ] **Step 1 : l'analyse et la suite.** `dart analyze` → `No issues found!` ; `flutter test` → `+2335: All tests passed!`.
- [ ] **Step 2 : le retrait (spec §16).** `git grep -n "ClassSelectionScreen\|StarterDeckDraftScreen" -- lib test ':!lib/tutorial'` → rien ; `git grep -n "ClassSelectionScreen\|StarterDeckDraftScreen" -- lib/tutorial` → les seuls commentaires de spec §11.3 (`tutorial_engine.dart:168`, `tutorial_fixtures.dart:67`, `tutorial_starter_deck_widget.dart:12`) ; `git grep -n '"selectClass"\|"select"\|"draftDeckTitle"\|"draftDeckSubtitle"\|"draftDeckSelectedCount"' -- lib/l10n/*.arb` → rien.
- [ ] **Step 3 : les invariants.** `git diff main...HEAD -- lib/tutorial` → vide (O1, B153) ; `BASE=fdc23a3b; git diff $BASE -- test | grep -c '^+.*testWidgets(' || true` → `0` ; `BASE=fdc23a3b; git diff --stat $BASE -- assets/data` → exactement les neuf fichiers de `assets/data/passives/` ; `BASE=fdc23a3b; git diff --stat $BASE -- pubspec.yaml site assets/data/patch_notes.json` → vide ; `dart run tool/sync_assets.dart --check` → passe ; `git grep -c '"icon"' -- assets/data/passives` → neuf fichiers à 1, `git grep -c '"unit_fr"' -- assets/data/passives` et `"unit_en"` de même.
- [ ] **Step 4 : l'arbre.** `git status --short` ne montre que les fichiers du propriétaire, non indexés et non restaurés : les quatre de `linux/flutter/` et `windows/flutter/`, `docs/.obsidian/workspace.json`, `docs/possible_upgrades/upgrade_ideas.md` (et `macos/Flutter/GeneratedPluginRegistrant.swift` s'il paraît). Rien à commiter : la tâche ne fait pas de commit.
- [ ] **Step 5 : à l'écran, la colonne du deck (spec §16, les tâches à risque).** Par l'orchestrateur, avant de rendre la vague, dans l'application Windows (`flutter run -d windows`) : la fenêtre au lancement (maximisée) puis restaurée (`k ≈ 0,61`) — trois colonnes, aucune bande de débordement, les cinq emplacements et le bouton visibles, le bouton à ≈ 22 sous les neutres, la zone du lot et des neutres qui défile seule si elle déborde ; une fenêtre réduite sous `k < 0,6` donne la page étroite. Ce que l'orchestrateur y voit va au compte rendu ; le reste est aux tests manuels du propriétaire.
- [ ] **Step 6 : rendre** le total de tests (2335), la sortie de chaque contrôle des Steps 2 à 5, et les tests manuels M1 à M17 de la spec (§15.1) avec M18 à M22 ci-dessous, à reprendre dans le fichier de tests manuels de la vague (`bestiaire-vague-4bis`). Et la file du compte rendu : `isMobile` de `ClassPassiveList`, dont la branche `false` n'a plus d'appelant (A15) ; les commentaires du tutoriel qui nomment encore les écrans retirés (A20, spec §11.3 : `tutorial_engine.dart:141`, `:168`, `tutorial_fixtures.dart:67`, `tutorial_starter_deck_widget.dart:12`, `tutorial_class_choice_widget.dart:16-20`, `:148-152`, `tutorial_armor_widget.dart:435`) ; la reprise du tutoriel sur le nouvel écran, ses étapes 02 et 03 (spec §1.3, B153) ; `dashed_border.dart` modifié hors de la carte de spec §3 (D9) ; `board_unit.dart` retouché pour partager la règle d'arrondi (R4, sans changement du combat).

---

## Lignes de tests manuels ajoutées par le plan

Les trous de la spec qui ne relèvent pas d'un test automatique (ADR-113), à reprendre à la suite de spec §15.1 :

| # | Ce que fait le propriétaire | Ce qu'il doit voir |
|:---:|:---|:---|
| M18 | Ouvre le dictionnaire des cartes, la section des signatures | Les tuiles des signatures comme avant la vague : nom, libellé du type, coût et recharge, effet (A16) |
| M19 | Regarde les cartes de passif du Mage, puis du Paladin | Les trois cartes d'une classe à la même hauteur, jamais moins de 400 ; la description de Canalisation entière dans sa carte ; la ligne « Maîtrise 0 au départ : … » du Mage sans rien couper (A3, B161) |
| M20 | Regarde les cartes du deck, emplacements (100 de large) et offre (94), puis en survole une | Le titre, le type et les effets lisibles, la description sur quatre lignes au plus ; l'infobulle hors de la scène, à sa taille d'aujourd'hui |
| M21 | Le web dans Edge maximisé, en 1080p à 100 % puis à 125 % : mesure `k` (≈ 0,87 et ≈ 0,66, la barre du navigateur en moins) | Trois colonnes aux deux tailles ; à 125 %, les valeurs des effets lisibles sur les faces de carte (le titre peut être petit) ; le héros lissé aux deux tailles (`t` ≈ 0,87 et ≈ 0,83) : sa netteté se juge dans l'application Windows (M13) |
| M22 | Complète le deck et clique « Entrer dans l'Umbra » | Le son de validation d'aujourd'hui (`uiTap`), puis la carte du monde ; le bouton éteint ne joue rien |
