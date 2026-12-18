# Tri des tests, seconde passe

**Statut** : liste proposée le 09/12/2026, **validée telle quelle par le propriétaire le même jour, avec la suppression du code mort (§5), et appliquée** sur la branche `chore/tri-des-tests-seconde-passe`. Les trois règles du §6 sont adoptées le même jour, et inscrites au README du bestiaire §6.5. Les tests marqués `?` sont gardés.

**Mesuré après application** (09/12, sur la branche) :

| | avant | après |
|:---|---:|---:|
| Tests exécutés par `flutter test` (boucles comprises) | 2 667 | **2 131**, tous verts |
| Déclarations `test(` / `testWidgets(` | 2 495 | **1 986** |
| Fichiers `_test.dart` | 200 | 184 |
| Lignes dans `test/` | 56 051 | 48 685 |
| Lignes dans `lib/` | 76 054 | 75 899 |
| Durée de `flutter test` | 2 min 07 | 2 min 06 |
| `dart analyze` | — | `No issues found!` |

La durée ne bouge presque pas : elle tient à la compilation des fichiers, pas au nombre de tests. Le gain est dans ce qu'une vague doit maintenir : 7 400 lignes de tests en moins à relire et à réécrire quand une règle change.

Premier tri : [D77, 04/11](../superpowers/reports/2026-11-04-vague-5-tri-des-tests-d-ecran.md), 1916 → 1524 tests. Cette passe n'en rouvre aucun arbitrage : les tests que le premier tri a gardés ne sortent ici que s'ils sont devenus des doublons.

## 1. Pourquoi une seconde passe

- **La suite a regrossi de 971 tests en cinq semaines** : 1524 le 04/11, **2495 le 09/12** (déclarations `test(` et `testWidgets(`, mesurées par `grep` ce jour), dans 200 fichiers et 56 000 lignes, pour 76 000 lignes dans `lib/`.
- **La vague 7 a écrit plus de tests que de jeu** : `git diff --shortstat main...HEAD` donne +4 523 lignes dans `test/` contre +2 970 dans `lib/`.
- **D77 n'est pas tenue à l'écriture** : 171 des tests retirés ici sont des tests d'écran, et les neuf fichiers qui en portent le plus ont tous été créés **après** le 04/11 (`intent_pips` le 22/11, `hand_geometry` le 19/11, `ornament_layout`, `arc_layout`, `hud_layout` et `inspection_fit` le 29/11, `hero_selection_layout` le 02/12, `champion_reveal` le 08/12 ; `heros_draft_game_targeting` est passé de 7 tests à 61). Ils ont été écrits dans `test/unit/`, comme des « calculs de position », et la règle ne les a pas arrêtés.

## 2. La règle

La question de D77, test par test : **« si ce test devenait rouge, signalerait-il un vrai bug que ni le propriétaire en jouant, ni un autre test, ne verrait ? »** Non → retiré. Oui → gardé.

| étiquette | ce que le test fait | sort |
|:---|:---|:---|
| **[E] écran** | fige de l'affichage seul : position, taille, ordre de dessin, icône, couleur, durée d'animation, texte, ouverture d'une fiche par un geste | retiré (D77) |
| **[D] doublon** | garde un comportement qu'un autre test garde déjà ; le détail nomme ce test | retiré |
| **[V] valeur figée** | affirme un chiffre d'équilibrage lu tel quel dans un JSON : il rougit à chaque rééquilibrage sans qu'aucun bug n'existe | retiré |
| **[L] lecture triviale** | vérifie qu'un champ JSON est recopié dans le modèle, sans règle (l'aller-retour de la sauvegarde est gardé) | retiré |
| **[O] obsolète** | garde du code mort, un filet de bascule terminé, ou n'a aucune assertion | retiré |
| **[F] famille** | plusieurs tests de même forme, seule une valeur change | fusionnés en un test paramétré |

Sont gardés sans être listés : les gardiens des données (chargement, intégrité référentielle, conventions d'id, `sync_assets`), les règles et les calculs, les contrôleurs, la sauvegarde, et une validation de refus par règle de schéma.

## 3. Le bilan

| | tests |
|:---|---:|
| Avant | 2 495 |
| Retirés | **361** — [E] 170, [D] 80, [V] 56, [L] 33, [O] 22 |
| Fusionnés | 226 → 79, soit **147 de moins** |
| **Après** | **≈ 1 987**, soit **−20 %** (mesuré : 1 986, le test de plus venant du §5) |
| Gardés malgré un doute (`?`), à trancher par le propriétaire | 57 (comptés dans les gardés) |

Les comptes sont des **déclarations** : un test écrit dans une boucle compte pour un. Le compte exécuté est en tête du document.

**Comment elle a été appliquée** : quatre agents, un par lot, aux fichiers disjoints. Chaque fusion est un seul `test(` qui parcourt ses cas dans son corps, chaque `expect` portant un `reason:` qui nomme le cas ; aucune assertion des tests fusionnés n'est perdue. Aucun écart à la liste, à une exception près : `debug_actions_test` n'absorbe pas le test de `debug_run_test` que la liste disait « pouvoir absorber », puisque ce fichier était noté « garder tout ». Un test [L] retiré de `effect_icon_table_test` portait aussi trois `expect(EffectKind.isKind(…))` : le refus d'une sorte inconnue reste gardé par le même fichier, l'acceptation des sortes livrées par le chargement réel du contenu. Aucune aide partagée n'est devenue inutile.

**Fichiers supprimés entiers (16)** : `audio/audio_impact_moments`, `audio/audio_remaining_moments`, `audio/audio_source_models`, `audio/audio_sourcing_report` (aucune assertion), `enemy_phase_characterization` (le filet de la bascule de la vague 3, terminée), `health_trail`, `hero_selection_layout`, `hero_sheet_view`, `hud_layout`, `inspection_fit`, `intent_pips`, `intent_tooltip`, `localization`, `notifier_hydrate` (couvert par `save_service_test`), `ornament_layout`, `silhouette_layers` (tous `test/unit/…_test.dart`).

**92 fichiers sur 200 ne bougent pas.** Les gardiens des données (`referential_integrity`, `real_bundle_load` sauf 4 tests, `entity_id_convention`, `asset_path_convention`, `sync_assets`), `save_service`, le moteur du tutoriel et le cœur de `combat_controller` restent.

## 4. Comment la liste a été faite, et ce qui a été vérifié

Quatre agents ont lu chacun un quart des fichiers, test par test, avec la même grille, et ont cherché chaque doublon dans tout `test/`. L'orchestrateur a ensuite vérifié un échantillon :

- **Huit doublons [D] tirés au hasard** : le test qui les couvre existe à chaque fois, sous le nom donné (par exemple `enemy_effect_resolver_test` : « damage : la Vulnerabilite du heros, 10 font 15 »).
- **`enemy_phase_characterization_test`** : son en-tête le dit lui-même, c'est « le filet de la phase ennemie (vague 3) », mesuré avant une bascule livrée en 0.6.3.
- **Le code mort de `combat_state_test`** : `CombatState.fromJson`, `CombatState.toJson` et `EnemyInstance.fromJson` n'ont aucun appelant dans `lib/` hors de leurs propres fichiers (`grep`, ce jour).
- **Les [E] qui disent « jamais », « rien », « parti » ou « mort »**, parce qu'un cas rare n'est pas un écran.

**Un arbitrage de l'orchestrateur, contre les agents** : `heros_draft_game_targeting_test` : « replacer les ennemis sans fiche, ou fiche d un ennemi parti, ne rappelle rien » est **gardé**. Il couvre une référence à un ennemi qui a quitté le combat, un cas rare qu'on ne voit pas en jouant. Il est retiré des comptes ci-dessus et barré dans le détail.

## 5. Hors des tests : du code mort dans le jeu

`CombatState.toJson`/`fromJson` et `EnemyInstance.fromJson` (`lib/models/combat_state.dart`, `lib/models/enemy_instance.dart`) ne servent à rien : la sauvegarde n'est jamais écrite en plein combat. `CLAUDE.md` interdit le code mort. Retirer les 9 tests sans retirer ce code laisserait du code non testé et inutile.

**Fait** (validé par le propriétaire) : `CombatScale.fromJson`/`toJson`, `CombatState.fromJson`/`toJson`, `EnemyInstance.fromJson`/`toJson` et son aide `_dataJson` sont supprimés. Les commentaires qui disaient « jamais sérialisé » tombent avec eux. Six tests gardés relisaient encore une instance par ce code ; ils perdent cette seule moitié et gardent le reste :

- `combat_state_test` : 'recordCardPlayed compte dans le tour courant' ;
- `encounter_system_test` : 'm, k, le champion, l XP et l or survivent a copyWith' (renommé : il disait aussi « et a l aller-retour JSON »), le ratio de PV (B235) et le ratio d'attaque, lus désormais sur l'instance même ;
- `enemy_phase_data_test` : 'une phase se lit et s ecrit…' et 'sans phases, l ennemi d aujourd hui'.

Un septième, `enemy_trait_test` : 'les traits font l aller-retour par EnemyInstance', ne gardait que ce code ; il est supprimé.

## 6. Pour que la suite ne regrossisse pas

**Adoptées par le propriétaire le 09/12** et inscrites au [README du bestiaire](../chantiers/chantier_bestiaire/README.md) §6.5 (« Ce qu'un test garde »), qui fait foi ; le gabarit du rédacteur (§6.3) et le point 4 du vérificateur (§6.4) y renvoient. Telles que proposées :

1. **D77 vaut aussi dans `test/unit/`** : un calcul de position, de taille ou d'ordre de dessin est de l'écran, même écrit comme une fonction pure. Il devient un point du fichier de tests manuels.
2. **Pas de valeur d'équilibrage dans un test** : un test lit la valeur dans le JSON, ou en pose une dans une fixture. Il n'affirme jamais le chiffre livré.
3. **Un filet de bascule meurt avec sa vague** : un test de caractérisation, écrit pour garder un comportement pendant une refonte, est supprimé par la vague qui termine cette refonte.

## 7. Les fichiers qui changent

Colonnes : tests avant, gardés, retirés, fusionnés (avant → après), puis le nombre de tests en moins. Trié par gain.

| fichier | avant | gardés | retirés | fusionnés | en moins |
|:---|---:|---:|---:|---:|---:|
| `test/unit/heros_draft_game_targeting_test.dart` | 61 | 27 | 34 | — | **34** |
| `test/unit/enemy_intent_test.dart` | 65 | 28 | 9 | 28 → 11 | **26** |
| `test/unit/enemy_sheet_view_test.dart` | 32 | 10 | 22 | — | **22** |
| `test/unit/forge_upgrade_data_test.dart` | 58 | 32 | 11 | 15 → 7 | **19** |
| `test/unit/intent_pips_test.dart` | 16 | 0 | 16 | — | **16** |
| `test/unit/passive_data_test.dart` | 40 | 20 | 9 | 11 → 5 | **15** |
| `test/unit/charge_data_test.dart` | 21 | 4 | 1 | 16 → 3 | **14** |
| `test/unit/arc_layout_test.dart` | 25 | 10 | 12 | 3 → 1 | **14** |
| `test/unit/ornament_layout_test.dart` | 13 | 0 | 13 | — | **13** |
| `test/unit/hand_geometry_test.dart` | 25 | 12 | 13 | — | **13** |
| `test/unit/hero_selection_layout_test.dart` | 9 | 0 | 9 | — | **9** |
| `test/unit/enemy_phase_characterization_test.dart` | 9 | 0 | 9 | — | **9** |
| `test/unit/combat_state_test.dart` | 14 | 5 | 9 | — | **9** |
| `test/unit/class_identity_test.dart` | 12 | 3 | 9 | — | **9** |
| `test/unit/run_controller_test.dart` | 23 | 13 | 3 | 7 → 2 | **8** |
| `test/unit/level_up_reward_data_test.dart` | 20 | 8 | 2 | 10 → 4 | **8** |
| `test/unit/content_editor/entity_validator_test.dart` | 88 | 76 | 3 | 9 → 4 | **8** |
| `test/unit/champion_reveal_test.dart` | 17 | 9 | 8 | — | **8** |
| `test/unit/save_catalog_lookups_test.dart` | 9 | 2 | 1 | 6 → 1 | **6** |
| `test/unit/level_up_reward_apply_test.dart` | 8 | 1 | 0 | 7 → 1 | **6** |
| `test/unit/hud_layout_test.dart` | 6 | 0 | 6 | — | **6** |
| `test/unit/enemy_trait_test.dart` | 13 | 5 | 4 | 4 → 2 | **6** |
| `test/unit/content_editor/entity_descriptor_test.dart` | 39 | 32 | 0 | 7 → 1 | **6** |
| `test/unit/card_costs_test.dart` | 23 | 16 | 0 | 7 → 1 | **6** |
| `test/unit/stat_rule_test.dart` | 19 | 13 | 3 | 3 → 1 | **5** |
| `test/unit/stat_gains_characterization_test.dart` | 17 | 12 | 5 | — | **5** |
| `test/unit/signature_data_test.dart` | 14 | 7 | 1 | 6 → 2 | **5** |
| `test/unit/probabilities_test.dart` | 8 | 1 | 2 | 5 → 2 | **5** |
| `test/unit/passives_mage_test.dart` | 29 | 24 | 5 | — | **5** |
| `test/unit/level_up_reward_requirement_test.dart` | 9 | 3 | 4 | 2 → 1 | **5** |
| `test/unit/inspection_fit_test.dart` | 5 | 0 | 5 | — | **5** |
| `test/unit/hero_sheet_view_test.dart` | 5 | 0 | 5 | — | **5** |
| `test/unit/event_controller_test.dart` | 22 | 15 | 3 | 4 → 2 | **5** |
| `test/unit/encounter_rules_data_test.dart` | 18 | 12 | 3 | 3 → 1 | **5** |
| `test/unit/decor_fit_test.dart` | 6 | 0 | 0 | 6 → 1 | **5** |
| `test/unit/armor_veil_test.dart` | 7 | 2 | 5 | — | **5** |
| `test/unit/tranche_3_cards_test.dart` | 10 | 6 | 4 | — | **4** |
| `test/unit/run_state_persistence_test.dart` | 9 | 4 | 0 | 5 → 1 | **4** |
| `test/unit/referential_integrity_test.dart` | 35 | 30 | 3 | 2 → 1 | **4** |
| `test/unit/real_bundle_load_test.dart` | 8 | 4 | 4 | — | **4** |
| `test/unit/passive_card_texts_test.dart` | 7 | 3 | 4 | — | **4** |
| `test/unit/might_target_test.dart` | 8 | 2 | 1 | 5 → 2 | **4** |
| `test/unit/hero_data_identity_test.dart` | 9 | 4 | 3 | 2 → 1 | **4** |
| `test/unit/effect_line_texts_test.dart` | 5 | 1 | 4 | — | **4** |
| `test/unit/deck_controller_test.dart` | 32 | 26 | 1 | 5 → 2 | **4** |
| `test/unit/debug_actions_test.dart` | 37 | 32 | 1 | 4 → 1 | **4** |
| `test/unit/board_unit_test.dart` | 12 | 8 | 4 | — | **4** |
| `test/unit/audio/audio_source_models_test.dart` | 4 | 0 | 4 | — | **4** |
| `test/unit/silhouette_layers_test.dart` | 3 | 0 | 3 | — | **3** |
| `test/unit/rune_resolution_test.dart` | 34 | 30 | 0 | 4 → 1 | **3** |
| `test/unit/notifier_hydrate_test.dart` | 3 | 0 | 3 | — | **3** |
| `test/unit/location_catalog_test.dart` | 13 | 9 | 0 | 4 → 1 | **3** |
| `test/unit/level_up_rewards_catalog_test.dart` | 5 | 2 | 3 | — | **3** |
| `test/unit/intent_texts_test.dart` | 15 | 11 | 2 | 2 → 1 | **3** |
| `test/unit/forge_rune_rules_test.dart` | 31 | 26 | 0 | 5 → 2 | **3** |
| `test/unit/enemy_phase_sequence_test.dart` | 11 | 8 | 3 | — | **3** |
| `test/unit/enemy_effect_resolver_test.dart` | 36 | 32 | 2 | 2 → 1 | **3** |
| `test/unit/draft_choice_labels_test.dart` | 7 | 4 | 3 | — | **3** |
| `test/unit/card_catalog_test.dart` | 12 | 9 | 3 | — | **3** |
| `test/unit/audio/audio_remaining_moments_test.dart` | 3 | 0 | 3 | — | **3** |
| `test/tutorial/tutorial_fixtures_test.dart` | 16 | 12 | 2 | 2 → 1 | **3** |
| `test/tutorial/tutorial_engine_test.dart` | 53 | 50 | 3 | — | **3** |
| `test/encounter_system_test.dart` | 42 | 39 | 3 | — | **3** |
| `test/unit/tranche_2_cards_test.dart` | 7 | 5 | 2 | — | **2** |
| `test/unit/status_readout_test.dart` | 25 | 23 | 2 | — | **2** |
| `test/unit/signature_instance_test.dart` | 18 | 16 | 2 | — | **2** |
| `test/unit/signature_evolution_data_test.dart` | 18 | 16 | 2 | — | **2** |
| `test/unit/scale_with_test.dart` | 18 | 15 | 1 | 2 → 1 | **2** |
| `test/unit/rune_eligibility_test.dart` | 19 | 16 | 0 | 3 → 1 | **2** |
| `test/unit/reward_controller_test.dart` | 33 | 31 | 2 | — | **2** |
| `test/unit/relic_exchange_test.dart` | 7 | 4 | 0 | 3 → 1 | **2** |
| `test/unit/passives_paladin_test.dart` | 12 | 10 | 2 | — | **2** |
| `test/unit/passives_berserker_test.dart` | 12 | 10 | 2 | — | **2** |
| `test/unit/passive_triggers_test.dart` | 12 | 9 | 0 | 3 → 1 | **2** |
| `test/unit/hero_selection_test.dart` | 15 | 13 | 2 | — | **2** |
| `test/unit/health_trail_test.dart` | 2 | 0 | 2 | — | **2** |
| `test/unit/game_data_loader_test.dart` | 19 | 16 | 1 | 2 → 1 | **2** |
| `test/unit/forge_upgrades_catalog_test.dart` | 5 | 3 | 2 | — | **2** |
| `test/unit/effect_icon_table_test.dart` | 4 | 2 | 2 | — | **2** |
| `test/unit/decoupled_forge_test.dart` | 8 | 6 | 2 | — | **2** |
| `test/unit/card_rule_texts_test.dart` | 8 | 6 | 2 | — | **2** |
| `test/unit/audio/music_conductor_test.dart` | 16 | 14 | 2 | — | **2** |
| `test/tutorial/tutorial_prose_test.dart` | 8 | 6 | 2 | — | **2** |
| `test/widget/content_editor/document_form_test.dart` | 9 | 8 | 1 | — | **1** |
| `test/unit/tier_marks_test.dart` | 5 | 4 | 1 | — | **1** |
| `test/unit/stat_rule_conversion_test.dart` | 13 | 12 | 1 | — | **1** |
| `test/unit/shop_controller_test.dart` | 29 | 28 | 1 | — | **1** |
| `test/unit/might_orientation_test.dart` | 16 | 15 | 1 | — | **1** |
| `test/unit/localization_test.dart` | 1 | 0 | 1 | — | **1** |
| `test/unit/level_up_reward_values_test.dart` | 7 | 6 | 1 | — | **1** |
| `test/unit/journal/difficulty_targets_test.dart` | 10 | 8 | 0 | 2 → 1 | **1** |
| `test/unit/intent_tooltip_test.dart` | 1 | 0 | 1 | — | **1** |
| `test/unit/hp_regen_test.dart` | 7 | 5 | 0 | 2 → 1 | **1** |
| `test/unit/event_max_hp_text_test.dart` | 2 | 1 | 1 | — | **1** |
| `test/unit/entity_id_convention_test.dart` | 3 | 2 | 1 | — | **1** |
| `test/unit/enemy_trait_rules_test.dart` | 34 | 33 | 1 | — | **1** |
| `test/unit/effective_card_test.dart` | 29 | 28 | 1 | — | **1** |
| `test/unit/damage_pipeline_test.dart` | 10 | 9 | 1 | — | **1** |
| `test/unit/content_editor/entity_writer_test.dart` | 32 | 31 | 1 | — | **1** |
| `test/unit/combat_debug_logger_test.dart` | 2 | 1 | 1 | — | **1** |
| `test/unit/charge_rules_test.dart` | 30 | 29 | 1 | — | **1** |
| `test/unit/card_rarity_test.dart` | 5 | 3 | 0 | 2 → 1 | **1** |
| `test/unit/card_offer_filter_test.dart` | 7 | 5 | 0 | 2 → 1 | **1** |
| `test/unit/audio/load_audio_data_test.dart` | 4 | 2 | 0 | 2 → 1 | **1** |
| `test/unit/audio/audio_sourcing_report_test.dart` | 1 | 0 | 1 | — | **1** |
| `test/unit/audio/audio_impact_moments_test.dart` | 1 | 0 | 1 | — | **1** |
| `test/unit/audio/audio_data_test.dart` | 6 | 5 | 1 | — | **1** |
| `test/unit/audio/audio_backend_test.dart` | 3 | 1 | 0 | 2 → 1 | **1** |

## 8. Le détail, test par test

Un bloc par fichier, dans l'ordre des quatre lots, tel que les agents l'ont écrit. L'arbitrage de l'orchestrateur (§4) y est barré. Les lignes `?` sont gardées par défaut.

### `test/encounter_system_test.dart` — 42 tests, garder 39, retirer 3, fusionner 0 -> 0
- RETIRER [D] 'CombatController splits active and pending reserve enemies (wave reserve)' — couvert par `test/unit/combat_controller_test.dart` : 'l ouverture : cinq ennemis d une place, les suivants en reserve' (a l acte 1 il n y a qu une place : ses deux assertions passent par construction)
- RETIRER [D] 'CombatController wave-reserve split still works when the drawn places exceed the board' — couvert par `test/unit/combat_controller_test.dart` : 'l ouverture : cinq ennemis d une place, les suivants en reserve' (meme acte 30, assertion plus stricte : exactement 5, reserve non vide, intentions)
- RETIRER [D] 'un ennemi boss_ garde ses PV ecrits' — couvert par `test/encounter_system_test.dart` : 'un boss_ garde ses stats ecrites' (maxPv 300 par initializeCombat, plus m = 1 et k = 0)
- ? 'la somme des places ne depasse jamais maxEnemies' — le combat est deja couvert par 'les places tirees restent entre 1 + ⌊(a−1)/3⌋ et 1 + ⌊(a−1)/2⌋, acte par acte de 1 a 25', mais l elite et le boss n ont que lui pour la somme des places : garde
- ? 'm, k, le champion, l XP et l or survivent a copyWith et a l aller-retour JSON' — la moitie JSON garde du code mort (`EnemyInstance.toJson`/`fromJson` n est lu que par `CombatState.toJson`/`fromJson`, qu aucun chemin de `lib/` n appelle) ; la moitie copyWith reste utile : garde, a alleger
Garde : la composition des rencontres (m, k, places, tiers et fondu, champion et son siege, boss, recompense XP et or, ratios PV et attaque, invoques, file du plateau) et la reserve de vagues.

### `test/tutorial/tutorial_engine_test.dart` — 53 tests, garder 50, retirer 3, fusionner 0 -> 0
- RETIRER [D] 'les stats du héros sont un EntityStats' — couvert par `test/tutorial/tutorial_engine_test.dart` : 'tout le reste de l identite est copie, jamais recopie' et 'sans classe choisie, le gain reste de l armure' (maxPv > 0 et armure 0 au depart)
- RETIRER [D] 'les stats du héros dérivent de la classe choisie' — couvert par `test/tutorial/tutorial_engine_test.dart` : 'tout le reste de l identite est copie, jamais recopie' (meme copie, sur les trois classes) ; ses 60 PV et 3 Mana sont en plus des valeurs figees du Mage
- RETIRER [D] 'gainXp déclenche un passage de niveau au-delà du palier de l\'acte' — couvert par `test/tutorial/tutorial_engine_test.dart` : 'l\'XP excédentaire est reportée et les drafts s\'empilent' et 'le palier est celui de l\'acte, à chaque niveau'
- ? 'la main est composée de CardInstance issues du registre' — affirme le cout 1 de `strike_basic` lu tel quel ([V]) ; le reste (main semee depuis le registre) n est garde nulle part ailleurs aussi directement : garde, assertion de cout a retirer
Garde : le moteur du tutoriel passe par les vrais calculs (degats, armure, rarete, conversion de classe, critique force a 0), le choix du passif, l XP, la fusion et son offre de runes, le semis des etapes, le verrou d amont, le rearmement des drapeaux, la fin de tour.

### `test/tutorial/tutorial_fixtures_test.dart` — 16 tests, garder 12, retirer 2, fusionner 2 -> 1
- RETIRER [V] 'le premier passif de chaque classe est son choix par defaut' — fige les ids regen_armor / rage / channeling ; la regle « le premier est le defaut » est gardee par `test/tutorial/tutorial_engine_test.dart` : 'choisir une classe retient son premier passif'
- RETIRER [D] 'le Gobelin de l\'étape XP existe' — couvert par `test/tutorial/tutorial_fixtures_test.dart` : 'le Gobelin seul au combat normal de l acte 1 rapporte tout le budget : 28 XP, lus sur la regle' (meme `expect(fixtures.goblin.id, 'gobelin')`)
- FUSIONNER [F] 'un id absent lève au lieu de retomber sur une valeur en dur', 'une signature absente leve' -> 1 — meme refus fail-fast, seul l accesseur change
Garde : les fixtures dont le tutoriel depend existent et ont les proprietes que sa pedagogie suppose ; passifs par le point d acces unique ; pool de depart par le predicat d offre ; echec franc sur id absent.

### `test/tutorial/tutorial_isolation_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde tout : l isolation du tutoriel (Riverpod et providers d etat hors de `lib/tutorial/`).

### `test/tutorial/tutorial_prose_test.dart` — 8 tests, garder 6, retirer 2, fusionner 0 -> 0
- RETIRER [D] 'les noms sont donnés dans l ordre déclaré, pas alphabétique' — couvert par `test/tutorial/tutorial_prose_test.dart` : 'les tirables se joignent par virgules, les mythiques par une conjonction' (egalite de chaine complete, donc ordre compris)
- RETIRER [D] 'l anglais est rendu en anglais' — couvert par `test/tutorial/tutorial_prose_test.dart` : 'les tirables se joignent par virgules, les mythiques par une conjonction' (meme assertion mythicNames en anglais) ; seul `five` n est vu qu ici
- ? 'les placeholders sont remplis depuis le catalogue', 'les tirables se joignent par virgules, les mythiques par une conjonction' — figent les noms livres des recompenses (un renommage les rougit sans bug, [V]) ; mais ce sont les seuls gardiens du remplissage : garde, a passer sur un catalogue jouet
Garde : le remplissage des placeholders de prose depuis le catalogue et la courbe d XP, aucun placeholder survivant dans les etapes draft et XP.

### `test/unit/arc_layout_test.dart` — 25 tests, garder 10, retirer 12, fusionner 3 -> 1
- RETIRER [E] 'une entite au centre' — position a l ecran d une configuration vue a chaque combat
- RETIRER [E] 'trois aux trois places du milieu' — idem
- RETIRER [E] 'cinq Slimes a 32 degres' — idem
- RETIRER [E] 'six a 25,6 degres' — idem
- RETIRER [E] 'un Gobelin au bord resserre l arc a 31 degres' — idem
- RETIRER [E] 'un Orc au bord le resserre a 28 degres' — idem
- RETIRER [E] 'le Rat parmi quatre Orcs, place par sa largeur' — positions en px ; le partage egal est garde par 'deux Orcs voisins se touchent : l arc garde ses bords, ses ecarts s ajustent'
- RETIRER [E] 'une meute rat, alpha, rat sur l arc' — positions d une meute vue en jeu
- RETIRER [E] 'depthRanks : du plus haut au plus bas, les egalites dans l ordre de l arc' — ordre de dessin, visible a l ecran
- RETIRER [E] 'six ennemis du tier 2 : un rat invoque ne range plus le groupe cote a cote' — positions px d une rencontre de tier 2 vue en jeu
- RETIRER [E] 'sept ennemis du tier 2 : la meute pleine sur l arc' — idem
- RETIRER [E] 'un ennemi grandi x1,15 : l arc compte sa largeur grandie, ses voisins s ecartent, ses pieds restent sur l arc' — le champion d elite, vu a chaque elite
- FUSIONNER [F] 'arcOrder : un invoque insere au milieu de l etat l est aussi dans l arc', 'arcOrder : une carte mourante garde son rang, les vivantes suivent l etat', 'arcOrder : un etat inchange rend la liste telle quelle' -> 1 — meme appel, seules les listes changent
- ? 'jamais sous 12 degres', 'deux Orcs voisins se touchent : l arc garde ses bords, ses ecarts s ajustent', 'la reduction : six Orcs a 0,870', 'la hauteur reduit le groupe entier', 'la bande bornee sur 1024 x 768', 'une silhouette vide compte d une largeur nulle, hors de la hauteur', 'cote a cote, le haut des pastilles reste sous la garde, jusqu a stabilite', 'le cote a cote ne vient que si meme l arc ajuste ne tient plus', 'l arc ajuste tient a un pixel pres, puis cede au cote a cote', 'la pile d un ennemi grandi se cale sur sa couronne grandie, a la taille des autres' — de l affichage au sens de D77, mais des cas que le proprietaire ne voit pas en jouant (autre resolution, six Orcs, seuils au pixel, sprite vide) : garde par prudence, a trancher
Garde : les invariants du placement sur l arc (partage egal, garde du haut, bascule cote a cote, bornes) et l ordre arc / etat.

### `test/unit/armor_veil_test.dart` — 7 tests, garder 2, retirer 5, fusionner 0 -> 0
- RETIRER [E] '6 gagnes remplissent le voile' — part du voile d une barre de PV, vue a chaque gain d armure ennemi
- RETIRER [E] 'un coup qui laisse 2 sur 6 couvre un tiers' — idem
- RETIRER [E] 'a 0 le voile disparait et son plein s efface' — idem
- RETIRER [E] 'un boss a 40 : 1, puis 0,625 a 25, puis 0,2 a 8' — idem
- RETIRER [D] 'la part ne lit pas les PV (B15)' — ne peut pas rougir (les fonctions ne prennent pas de PV) ; ses appels sont ceux de '6 gagnes remplissent le voile'
- ? 'de l armure regagnee avant 0 remplit le voile (B16)', 'un plein nul ne couvre rien, et le plein ne passe jamais sous l armure' — affichage seul, mais cas rares que le jeu ne montre pas souvent : garde par prudence
Garde : les deux cas limites de la regle du voile.

### `test/unit/asset_path_convention_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde tout : tout chemin d image des donnees est complet et designe un fichier existant.

### `test/unit/audio/audio_backend_test.dart` — 3 tests, garder 1, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'le backend silencieux ne leve jamais et precharge avec succes', 'le backend silencieux honore setVolume sans lever' -> 1 — meme contrat « ne leve jamais », une methode de plus
Garde : le backend par defaut des tests est silencieux, et ne leve jamais.

### `test/unit/audio/audio_catalogue_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
- ? 'tout champ sfx d un JSON de contenu correspond a un son declare' — contient `expect(contentFiles.length, 115)`, un compte du contenu livre ([V] : rougit a chaque carte ajoutee) ; le reste du test est un gardien : garde, assertion de compte a retirer
Garde : integrite du catalogue audio (sons references declares, sfx des entites declares, chaque GameMoment et MusicScene present).

### `test/unit/audio/audio_data_test.dart` — 6 tests, garder 5, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'un catalogue desactive est vide et jamais nul' — couvert par `test/unit/audio/load_audio_data_test.dart` : 'fichier absent : catalogue desactive et trace en debug, sans lever' (meme `AudioData.disabled()`, memes quatre assertions)
- ? 'parse un catalogue complet' — surtout de la recopie de champs ([L]), mais il garde aussi les defauts volume 1.0 et variants 1 : garde
Garde : les defauts du catalogue audio, un moment sans defaut lisible, la numerotation des variantes.

### `test/unit/audio/audio_director_degraded_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde tout : le mode degrade du directeur (fichier absent, catalogue desactive, jeu avant prechargement, variantes).

### `test/unit/audio/audio_director_resolution_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garde tout : la chaine de repli sfx -> animation -> defaut -> silence, la coupure et le produit des volumes.

### `test/unit/audio/audio_impact_moments_test.dart` — 1 test, garder 0, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'les quatre moments d impact resolvent chacun vers leur son' — la resolution vers le defaut est gardee par `test/unit/audio/audio_director_resolution_test.dart` : 'niveau 3 : un moment systemique sans source prend le defaut', et la correspondance des cles par `test/unit/audio/audio_catalogue_test.dart` : 'tout GameMoment a une entree dans "moments"'
Garde : rien (fichier a supprimer).

### `test/unit/audio/audio_remaining_moments_test.dart` — 3 tests, garder 0, retirer 3, fusionner 0 -> 0
- RETIRER [D] 'chaque moment systemique resout vers son son' — couvert par `test/unit/audio/audio_director_resolution_test.dart` : 'niveau 3 : un moment systemique sans source prend le defaut' et `test/unit/audio/audio_catalogue_test.dart` : 'tout GameMoment a une entree dans "moments"'
- RETIRER [D] 'cardPlay resout par le type d animation de la carte' — couvert par `test/unit/audio/audio_director_resolution_test.dart` : 'niveau 2 : a defaut, le type d animation de la source'
- RETIRER [D] 'cardPlay sans animation connue retombe sur le generique' — couvert par `test/unit/audio/audio_director_resolution_test.dart` : 'niveau 3 : a defaut, le son par defaut du moment'
Garde : rien (fichier a supprimer).

### `test/unit/audio/audio_settings_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garde tout : volumes effectifs, persistance des reglages et ses replis, coupure persistee, debounce et ecriture au dispose.

### `test/unit/audio/audio_source_models_test.dart` — 4 tests, garder 0, retirer 4, fusionner 0 -> 0
- RETIRER [L] 'CardData expose sfx et animation comme AudioSource' — recopie de deux champs JSON
- RETIRER [L] 'le champ sfx est optionnel et vaut null par defaut' — recopie d un champ absent
- RETIRER [L] 'EnemyData expose sfx comme AudioSource et animation vaut null' — recopie d un champ
- RETIRER [L] 'RelicData expose sfx comme AudioSource et animation vaut null' — recopie d un champ
Garde : rien (fichier a supprimer).

### `test/unit/audio/audio_sourcing_report_test.dart` — 1 test, garder 0, retirer 1, fusionner 0 -> 0
- RETIRER [O] 'rapport de sourcing : fichiers declares mais absents du disque' — aucune assertion, ne peut pas rougir par construction : un tableau de bord du chantier P-03, pas un test
Garde : rien (fichier a supprimer).

### `test/unit/audio/audio_ui_and_reel_moments_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde tout : le catalogue livre cable les moments d interface et de rouleau, armure gagnee distincte d armure encaissee, rarete du rouleau par `RewardRarity.name`, repli d une rarete inconnue.

### `test/unit/audio/flame_audio_backend_music_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
Garde tout : le prechargement d une piste lit le manifeste avant tout chargement (regression du 08/12).

### `test/unit/audio/flame_audio_backend_pool_test.dart` — 7 tests, garder 7, retirer 0, fusionner 0 -> 0
Garde tout : le reservoir de lecteurs pre-armes (aucune allocation a la lecture, volume transmis, echecs silencieux).

### `test/unit/audio/load_audio_data_test.dart` — 4 tests, garder 2, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'fichier absent : catalogue desactive et trace en debug, sans lever', 'JSON malforme (syntaxe invalide) : catalogue desactive et trace en debug, sans lever' -> 1 — meme branche `catch`, meme message attendu, seul le contenu simule change
Garde : le mode degrade de `loadAudioData` (branche catch, branche « pas un objet », temoin valide).

### `test/unit/audio/music_conductor_test.dart` — 16 tests, garder 14, retirer 2, fusionner 0 -> 0
- RETIRER [D] 'la coupure arrete la piste en cours' — couvert par `test/unit/audio/music_conductor_test.dart` : 'la musique reprend quand on redemande la meme scene apres une coupure puis un demutage' (meme coupure, meme `currentLoop` nul)
- RETIRER [D] 'verrouille, aucune piste ne demarre' — couvert par `test/unit/audio/music_conductor_test.dart` : 'le deverrouillage demarre la scene en attente' (verifie `currentLoop` nul avant unlock)
Garde : le chef de musique (idempotence, changement de scene, verrou, coupure et reprise, refreshVolume concurrents, ajustement en place, pistes absentes et cache negatif).

### `test/unit/board_unit_test.dart` — 12 tests, garder 8, retirer 4, fusionner 0 -> 0
- RETIRER [E] '1920 x 1080 : x1, net' — echelle du plateau sur l ecran du proprietaire, vue a chaque lancement
- RETIRER [E] '1920 x 1009, la fenetre maximisee : x1, net, et u vaut 0,934' — idem (sa fenetre maximisee)
- RETIRER [E] 'la marge de l ombre du heros : le quart d une carte de la main' — mise en page de la main et de l ombre
- RETIRER [E] 'la main au repos agrandie ne lisse pas le plateau : elle passe devant les pieds du heros' — mise en page vue a chaque combat
- ? '1920 x 985 : 0,912, lisse, car x1 ne tient pas', 'la limite : 998 tient x1, 997 non', 'les ecrans lisses de la table', 'la 4K a dpr 2 : physique 2, net, s = 1', 'de 1996 a 2000 de haut a dpr 1 : x2, net', 'le seuil de 10 % est compris', 'crispAt : net si l echelle physique est entiere a 1e-9', 'toScreen : depuis le haut, cale sur le pixel physique' — affichage seul au sens de D77, mais sur des ecrans que le proprietaire n a pas : garde par prudence, a trancher
Garde : l echelle du plateau et sa nettete sur les autres resolutions, les seuils, le calage au pixel physique.

### `test/unit/card_catalog_test.dart` — 12 tests, garder 9, retirer 3, fusionner 0 -> 0
- RETIRER [V] 'les 49 cartes de lot sont celles des specs des vagues 5, 6 et 8' — recopie tous les chiffres de toutes les cartes de lot (cout, PV, Armure, valeur, duree, ratio) : rougit a chaque reequilibrage
- RETIRER [V] 'les neuf lots : six, six, six, cinq, cinq, cinq, cinq, cinq, six cartes, toutes communes ; seules laceration et meditation s epuisent' — comptes et ids figes du contenu livre
- RETIRER [V] 'D50 : sous Soif de Sang, les cartes gratuites offertes sont concentration et laceration, toutes deux epuisables' — ids figes ; la regle D50 est gardee par 'D50 : par passif pourvu d un lot, au plus deux cartes offertes a cout total nul, toutes isExhaust ; aucun lot n en porte plus d une'
Garde : les proprietes structurelles du catalogue (budget D38 cartes et signatures evoluees, D17, D45, A7, D50, D12, base scaleWith, mightRatio < 1 a plusieurs coups).

### `test/unit/card_costs_test.dart` — 23 tests, garder 16, retirer 0, fusionner 7 -> 1
- FUSIONNER [F] 'cost et costs ensemble sont refuses', 'A8 : un cout en PV ou en Armure sur une neutre est refuse', 'ni cost ni costs : refuse, nomme', 'costs.mana absent ou negatif est refuse', 'costs sans hp ni armor est refuse', 'costs.discard est refusee, nommee', 'costs.hp ou costs.armor a 0 est refuse' -> 1 — sept refus de schema du meme genre (`CardData.fromJson` leve un `FormatException` qui nomme la cle) : une table (json, cle attendue)
Garde : la forme des couts (un refus par regle, en table), l aller-retour de sauvegarde, canAfford, le paiement hors pipeline en une ecriture, Rage et Ferveur face aux couts, Allege, Transfusion.

### `test/unit/card_drops_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
- ? 'un combat normal : une carte garantie', 'une elite : une seconde carte si le jet passe sous 25' — lisent `GameConstants.cardDrops` (1 garantie, 25 %) : un chiffre d equilibrage fige, mais en Dart et non en JSON ; garde
Garde : le tirage de la trouvaille (garanties, bonus du premier jet seulement, arret au premier rate, boss sans regle).

### `test/unit/card_offer_filter_test.dart` — 7 tests, garder 5, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'CardData.fromJson refuse heroClass, en le nommant', 'CardData.fromJson refuse category, en le nommant' -> 1 — meme refus de champ impose par le repertoire, seule la cle change
Garde : le predicat d offre (statut jamais, lot a son seul passif) et l aller-retour de sauvegarde de `passive`.

### `test/unit/card_rarity_test.dart` — 5 tests, garder 3, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'chaque rarete de l echelle mene a la suivante', 'legendaire est le sommet de l echelle' -> 1 — meme accesseur `next`, une case de plus
- ? 'un multiplicateur par palier' — fige 1.0 / 1.2 / 1.4 / 1.6 / 2.0, des chiffres d equilibrage (en Dart) ; mais aucune autre garde de l echelle de multiplicateurs : garde
Garde : l echelle de fusion (suivante, rang, multiplicateur, cinq paliers dans l ordre).

### `test/unit/card_rule_texts_test.dart` — 8 tests, garder 6, retirer 2, fusionner 0 -> 0
- RETIRER [D] 'les lignes d Execution et d Exploitation en toutes lettres' — couvert par `test/unit/card_rule_texts_test.dart` : 'un ratio sous 1 s ecrit en tranches, un ratio d au moins 1 tel quel, pour les six sources' (memes cles targetMissingHp a 0,2 et targetStatus a 1 sur Vulnerable) ; en plus il fige le texte affiche ([E])
- RETIRER [D] 'targetStatus nomme le statut' — couvert par le meme test (forme nue de targetStatus avec « Vulnérable »)
- ? 'statusName nomme le vol de vie et les six statuts de reliques' — fige les noms francais affiches ([E]/[V]) ; garde seulement parce qu il est le seul a prouver qu aucun id ne sort brut en anglais
Garde : le choix de la cle de texte par source et ratio, la coherence `statusName` / `createStatus`, les lignes de degats a coups et de couts, le nom d une charge jamais son id.

### `test/unit/champion_reveal_exit_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde tout : chaque sortie de la selection du champion rend la main exactement une fois (fin, arret, mort du champion, effet retire, selection remplacee).

### `test/unit/champion_reveal_guard_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garde tout : la garde de la selection (quand elle se leve, sa baisse unique, nouveau combat, aucune intention touchee) et le point unique `canPlayerAct`.

### `test/unit/champion_reveal_test.dart` — 17 tests, garder 9, retirer 8, fusionner 0 -> 0
- RETIRER [E] 'le deroule de la video : roulette a 0,8 s, arret a 3,02 s, echange de 3,6 a 4,6 s, croissance de 4,6 a 5,3 s, la main a 5,8 s' — durees d animation, lues telles quelles dans `encounters.json` ([V] aussi)
- RETIRER [E] 'seul (B224), ni roulette ni echange : la main a 2,58 s' — durees d animation
- RETIRER [E] 'deja au milieu, sans echange : la main a 4,8 s' — durees d animation
- RETIRER [E] 'la progression de l echange et de la croissance, bornee a [0, 1]' — courbe d animation (adoucissement de la taille)
- RETIRER [E] 'la marque ne visite que les entrants, de gauche a droite en boucle, et son dernier saut tombe sur X' — deroule de la roulette, vu a chaque elite
- RETIRER [E] 'markAt : rien avant la roulette, un saut par duree, X des l arret' — idem
- RETIRER [E] 'l impulsion de l arret retombe en 0,58 s' — duree d animation
- RETIRER [D] 'seul, l ordre de depart est l etat' — couvert par `test/unit/champion_reveal_test.dart` : 'rejouer l echange depuis l ordre de depart redonne l etat' (sa boucle commence a n = 1)
- ? 'un pas qui se joue est une etape : l echange part du depart, hors du milieu', 'les durees viennent de la donnee : un bloc raccourci raccourcit le deroule' — du deroule d animation, mais l un garde l ordre des etapes (la main apres la croissance) et l autre que le bloc JSON est lu : garde par prudence
Garde : l ordre de depart et son echange reversible, l uniformite du tirage de X, la vue d escorte (PV, Puissance, pastilles a m / 2,5, familles, instance non ecrite).

### `test/unit/charge_data_test.dart` — 21 tests, garder 4, retirer 1, fusionner 16 -> 3
- FUSIONNER [F] 'une cle inconnue est refusee, nommee', 'une sorte de rupture inconnue est refusee', 'un jeton inconnu est refuse', 'skipAction est refuse comme rupture du heros' -> 1 — refus d une valeur inconnue ou interdite, en table
- FUSIONNER [F] 'un seuil inferieur a 1 est refuse', 'une montee ou un declin negatifs sont refuses', 'un parametre hors de ses bornes est refuse', 'belowThresholdPercent hors de [0, 100] est refuse', 'un seuil de Feu de 2 est refuse, de 3 accepte', 'les seuils du boss et du heros d un Feu suivent la meme regle' -> 1 — refus d un nombre hors bornes, en table (cle, valeur)
- FUSIONNER [F] 'un nom ou une description sans sa paire _fr / _en est refuse', 'un parametre d une autre sorte est refuse', 'belowThresholdPercent est exige pour explode et amplifyHits, refuse pour les autres', 'une sorte et un moment incompatibles sont refuses', 'brokenName est exige pour une rupture qui dure, refuse pour explode', 'heroDescription est exigee si et seulement si heroRupture' -> 1 — refus de presence ou de coherence entre cles, en table
- RETIRER [O] 'toJson puis fromJson rend la meme charge' — `ChargeData.toJson` n a aucun appelant dans `lib/` (ni sauvegarde, ni editeur)
- ? 'le seuil de depart par porteur' — lit les seuils livres 3 / 6 / 5 ([V]) ; recouvre `test/unit/charge_rules_test.dart` : 'Gel : un boss a 6, le heros a 5', mais garde seul la Foudre a 3 pour tout porteur : garde
- ? 'les jetons se remplissent, belowValue compris, la demie vers le haut' — fige des phrases livrees ([V]/[E]) mais garde seul `halfUp` et `belowValue` : garde, a passer sur une charge de test
Garde : le schema des charges (un refus par regle, en trois tables), le seuil de depart par porteur, les jetons et l arrondi, le catalogue.

### `test/unit/charge_rules_test.dart` — 30 tests, garder 29, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'deux lignes egales sont egales' — l egalite de `ChargeLine` est deja exercee par `test/unit/charge_rules_test.dart` : 'une ligne par charge : points, seuil, etat et valeur' (cinq comparaisons par `==`)
Garde : les regles des charges (pose, surcharge, ruptures et seuils, Feu et ses vagues, Foudre, declin, fermetures de phase, pistes hors sauvegarde).

### `test/unit/charge_symmetry_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garde tout : la symetrie heros / ennemis des trois charges livrees, jouee par le controleur.

### `test/unit/checkpoint_autosave_test.dart` — 7 tests, garder 7, retirer 0, fusionner 0 -> 0
Garde tout : l autosave au checkpoint, et l effacement de la sauvegarde a la mort (hors run de debug).

### `test/unit/class_identity_test.dart` — 12 tests, garder 3, retirer 9, fusionner 0 -> 0
- RETIRER [V] 'le Paladin renforce tout : c est son identite de generaliste' — `mightTargets` lu tel quel dans `class.json`
- RETIRER [V] 'le Berserker frappe en direct, et seulement ainsi' — idem
- RETIRER [V] 'le Mage frappe par ses Competences et ses alterations' — idem
- RETIRER [V] 'le Berserker convertit son armure en Puissance d un tour' — la regle de stat livree, champ par champ (ratio 0,5 compris)
- RETIRER [V] 'le Paladin et le Mage n en declarent aucune' — contenu livre
- RETIRER [V] 'le Paladin part avec de la Maitrise, qui amplifie son passif' — stats de depart livrees
- RETIRER [V] 'le Berserker part avec du critique, sans toucher a la Puissance' — idem
- RETIRER [V] 'le Mage ne part avec aucune stat : son identite est ailleurs' — idem
- RETIRER [D] 'le tutoriel ne recopie pas le critique de la classe' — couvert par `test/tutorial/tutorial_engine_test.dart` : 'le tutoriel force critChance a 0, y compris pour le Berserker' et 'tout le reste de l identite est copie, jamais recopie'
- ? 'maxMana reste a 3 partout, et luck a 0' — [V] a la lettre, mais il garde volontairement une decision (P-16 : ne pas differencier le mana avant l economie) : a laisser au proprietaire
Garde : `startNewRun` copie le critique et les regles de la classe, et la relecture de sauvegarde retrouve les regles de stat depuis le registre.

### `test/unit/combat_controller_test.dart` — 59 tests, garder 59, retirer 0, fusionner 0 -> 0
Garde tout : le controleur de combat (ouverture et echelle, intentions et Buff, statuts et nettoyage, cartes et reliques, charges au tour ennemi, combat fini sans tour de trop, moitie joueur du tour, plateau a cinq places et file stricte, choix d intention pondere / cycle / condition, passage de phase).

### `test/unit/combat_debug_logger_test.dart` — 2 tests, garder 1, retirer 1, fusionner 0 -> 0
- RETIRER [E] 'logCombatInitialization ecrit le m de l acte, la recompense, les places, et le tier, m, k, XP et or de chaque ennemi' — fige le texte d un journal de debug ; les nombres qu il imprime sont calcules et gardes par `test/encounter_system_test.dart`
Garde : le journal de debug ne leve pas sur un noeud sans type.

### `test/unit/combat_signature_test.dart` — 18 tests, garder 18, retirer 0, fusionner 0 -> 0
Garde tout : le jeu d une signature (cout, resolution, recharge 1 et 2, refus sans trace, hors des piles, passifs et reliques qui l ecoutent, cardsPlayedThisTurn).

### `test/unit/combat_state_test.dart` — 14 tests, garder 5, retirer 9, fusionner 0 -> 0
- RETIRER [O] 'l aller-retour d EnemyInstance garde shadowPath' — `EnemyInstance.toJson`/`fromJson` n est lu que par `CombatState.toJson`/`fromJson`, qu aucun chemin de `lib/` n appelle (la sauvegarde n a jamais lieu en combat)
- RETIRER [O] 'la place fait l aller-retour' — idem
- RETIRER [O] 'le butin fait l aller-retour, 0 par defaut' — idem
- RETIRER [O] 'toJson n ecrit aucune cle de signature' — idem (`CombatState.toJson` sans appelant)
- RETIRER [O] 'l aller-retour : summonerId, livingSummons, l invoque resolu, l echelle, phaseActorIds' — idem
- RETIRER [O] 'l aller-retour d une instance en cycle' — idem
- RETIRER [O] 'l aller-retour d une instance ponderee' — idem (sa ligne `effectiveIntent.weight` est hors JSON, mais le tirage pondere est garde par `test/unit/combat_controller_test.dart` : 'pondere : frequences 2/3 et 1/3 sur 3000 tirages')
- RETIRER [O] 'l aller-retour d une instance conditionnelle' — idem (la condition est gardee par `test/unit/combat_controller_test.dart` : 'condition en fin de phase : deux invoques vivants, il mord')
- RETIRER [O] 'l aller-retour garde les noms et les pluriels' — idem
Garde : la table de recharge des signatures (vide par defaut, tours restants jamais negatifs, portee par copyWith) et le compte des cartes jouees ce tour. Si ces [O] partent, `CombatState.toJson`/`fromJson` et `EnemyInstance.toJson`/`fromJson` deviennent du code mort a retirer de `lib/`.

### `test/unit/combat_tap_forwarding_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
- ? 'la zone par le masque : l anneau de 4 pixels d art recoit l appui, au-dela non' — une geometrie au pixel, proche de l affichage ; mais c est de l appui (ciblage), comme `heros_draft_game_targeting_test` garde au premier tri : garde
Garde : seule la zone de l entite prend l appui (ni barre, ni cretes, ni languettes), le masque elargi, la pile, une silhouette vide, l anneau sous la reduction.

### `test/unit/content_editor/audio_catalog_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garde tout : la lecture des ids de sons et l insertion d un son dans `audio.json` sans toucher aux autres lignes (CRLF, bloc vide, refus).

### `test/unit/content_editor/class_recipe_test.dart` — 14 tests, garder 14, retirer 0, fusionner 0 -> 0
Garde tout : la recette de classe (ordre des brouillons, passif de depart borne a la classe, prose voyante, gabarit, icone, fautes de doublons, bout en bout sur un bac a sable).

### `test/unit/content_editor/editor_document_test.dart` — 12 tests, garder 12, retirer 0, fusionner 0 -> 0
Garde tout : le document de l editeur (copie de la graine, chemins imbriques, clonage du modele, fautes de conversion et leur decalage, omission des chaines optionnelles vides).

### `test/unit/content_editor/entity_catalog_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
Garde tout : l inventaire des entites par proprietaire, tel que le repertoire le porte.

### `test/unit/content_editor/entity_descriptor_test.dart` — 39 tests, garder 32, retirer 0, fusionner 7 -> 1
- FUSIONNER [F] 'une carte neutre va dans cards/', 'une signature va dans skills de sa classe', 'une carte de lot va dans cards/<passif>/', 'une relique va dans relics/', 'une classe est un dossier portant class.json', 'un ennemi est un dossier portant enemy.json', 'une recompense de niveau va dans level_up_rewards/' -> 1 — meme appel `pathOf`, seuls la categorie et le chemin attendu changent
- ? 'les types, cibles et statuts d un effet d intention sont des enumerations imbriquees', 'les types, cibles et statuts d un trait et de sa riposte sont des enumerations imbriquees' — comparent a des listes recopiees a la main (pas au moteur) : rougissent a chaque type ajoute sans bug ; garde, faute d autre garde du vocabulaire de l editeur
Garde : la coherence des descripteurs de l editeur avec les modeles et le chargeur (table complete, sources comptees, enumerations lues sur les modeles, champs interdits, gabarits exacts, images, vocabulaires).

### `test/unit/content_editor/entity_draft_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde tout : la composition du document (ordre des cles, le formulaire fait autorite, chemins d image derives, chemin du fichier).

### `test/unit/content_editor/entity_validator_test.dart` — 88 tests, garder 76, retirer 3, fusionner 9 -> 4
- RETIRER [D] 'la valeur du gabarit passe dans une arborescence vide' — couvert par `test/unit/content_editor/entity_validator_test.dart` : 'tous les gabarits franchissent les sept familles'
- RETIRER [D] 'le gabarit de l ennemi ne change pas' — couvert par `test/unit/content_editor/entity_validator_test.dart` : 'tous les gabarits franchissent les sept familles' ; l'absence de place et de traits n'est qu'un choix figé
- RETIRER [D] 'le gabarit passe' (récompenses de niveau) — couvert par `test/unit/content_editor/entity_validator_test.dart` : 'tous les gabarits franchissent les sept familles'
- FUSIONNER [F] 'un son non declare est refuse', 'un son vide est refuse' -> 1 — la même règle du son, deux valeurs
- FUSIONNER [F] 'un mode mal orthographie est refuse', 'une ressource inconnue est refusee', 'une cible inconnue est refusee' -> 1 — refus d'une valeur hors de sa liste fermée, même forme
- FUSIONNER [F] 'maxLevel 0 est refuse par la famille 7', 'minFusionRank 0 est refuse par la famille 7' -> 1 — même borne de la famille 7 sur deux champs
- FUSIONNER [F] 'un type d intention inconnu est refuse', 'un effet draw est refuse par la liste fermee des types' -> 1 — même liste fermée des types
Garde : chaque règle de validation des sept familles, une fois, sur l'éditeur de contenu vivant.

### `test/unit/content_editor/entity_writer_test.dart` — 32 tests, garder 31, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'ecrit le fichier au chemin calcule' — couvert par `test/unit/content_editor/entity_writer_test.dart` : 'le document porte l identifiant, la prose puis la mecanique'
Garde : le fichier écrit (chemin, ordre des clés, prose, mécanique) et les écritures refusées.

### `test/unit/content_editor/field_kind_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garde : la nature de chaque champ que lit l'éditeur ; garder tout.

### `test/unit/content_editor/field_path_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
Garde : la lecture et l'écriture des chemins de champs imbriqués ; garder tout.

### `test/unit/content_editor/known_values_test.dart` — 10 tests, garder 10, retirer 0, fusionner 0 -> 0
Garde : les valeurs connues que l'éditeur propose, lues dans les données ; garder tout.

### `test/unit/content_editor/placeholder_filler_test.dart` — 7 tests, garder 7, retirer 0, fusionner 0 -> 0
Garde : le remplissage des gabarits sans écraser une valeur ; garder tout.

### `test/unit/content_editor/project_root_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde : la recherche de la racine du projet ; garder tout.

### `test/unit/content_editor/shipped_entities_round_trip_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : chaque entité livrée se relit et se réécrit à l'identique (une déclaration générée en boucle sur tous les fichiers).

### `test/unit/damage_pipeline_test.dart` — 10 tests, garder 9, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'le bareme de P-1 : 25 % par point ; Vulnerable 4, Faiblesse 2 points au plus' — couvert par `test/unit/damage_pipeline_test.dart` : 'Vulnerable : +25 % par point, plafonne a +100 %' et 'Faiblesse : -25 % par point, plafonnee a -50 %'
Garde : le calcul des dégâts (Vulnérable, Faiblesse, plafonds, arrondis, esquive).

### `test/unit/debug_actions_test.dart` — 37 tests, garder 32, retirer 1, fusionner 4 -> 1
- RETIRER [D] 'skipEnemyPhase force la phase joueur' — couvert par `test/unit/debug_actions_test.dart` : 'skipEnemyPhase ne joue aucune fermeture de phase'
- FUSIONNER [F] 'hors d une run debug, poseCharge et clearCharges n ecrivent rien', 'hors d une run debug, spawnEnemy n ajoute rien', 'hors d une run debug, rien', 'hors d une run debug, poseBuff n ecrit rien' -> 1 — la même garde `_allowed`, une méthode par test ; le test fusionné peut aussi absorber `test/unit/debug_run_test.dart` : 'DebugActions refuse d agir hors d une run debug'
- ? 'maxEnemiesOnBoard vaut EncounterSystem.boardEnemies' — l'égalité entre les deux constantes est utile, la valeur 6 écrite en dur est figée
Garde : chaque action de debug sur l'état de combat et de run, et son refus hors d'une run debug.

### `test/unit/debug_run_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garde : ce qui ouvre et marque une run debug ; garder tout.

### `test/unit/deck_controller_test.dart` — 32 tests, garder 26, retirer 1, fusionner 5 -> 2
- RETIRER [D] 'drawCards remélange désormais la défausse quand la pioche est vide' — couvert par `test/unit/deck_controller_test.dart` : 'remélange à sec au milieu d'une pioche'
- FUSIONNER [F] 'mergeCards refuse trois legendaires : aucune rarete au-dela', 'mergeCards refuse trois cartes de raretes differentes', 'mergeCards refuse trois cartes differentes' -> 1 — trois refus de la fusion, même forme
- FUSIONNER [F] 'Persistant au tier 1 envoie la carte en defausse', 'Persistant au tier 2 envoie aussi la carte en defausse' -> 1 — même règle, deux niveaux
Garde : pioche, défausse, épuisement, remélange et fusion de cartes.

### `test/unit/deck_state_persistence_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garde : l'aller-retour du deck par la sauvegarde ; garder tout.

### `test/unit/decor_fit_test.dart` — 6 tests, garder 0, retirer 0, fusionner 6 -> 1
- FUSIONNER [F] '3, 4 et 6 en 1080p, 1440p et 4K, sans decalage', '3 en 1920 x 1009, centre', '2 en 1280 x 720', '1,975 dans la fenetre restauree, 1264 x 681', '2,22 en 1280 x 800, centre, 71 pixels rognes de chaque cote (B88)', 'le rapport de pixels' -> 1 — le même calcul d'échelle et de recadrage, une table de cas
- ? le test fusionné lui-même — le cadrage du décor touche à la mise en page [E] ; gardé parce que c'est un calcul pur dont une erreur de quelques pixels ne se voit pas forcément
Garde : le calcul d'échelle entière et de recadrage du décor, en un test paramétré.

### `test/unit/decoupled_forge_test.dart` — 8 tests, garder 6, retirer 2, fusionner 0 -> 0
- RETIRER [D] 'mergeCards additionne trois sharp:1 en sharp:3' — couvert par `test/unit/deck_controller_test.dart` : 'mergeCards additionne les niveaux d une meme rune : sharp:3, sharp:1 et burning:1 donnent sharp:4 et burning:1'
- RETIRER [D] 'mergeCards garde une rune de plafond 1 au niveau 1' — couvert par `test/unit/deck_controller_test.dart` : 'mergeCards borne trois eco:1 a eco:1 (spec P-43 E1, A9)'
Garde : la forge découplée de la fusion (runes portées, offre, rang atteint).

### `test/unit/displayed_effect_value_test.dart` — 14 tests, garder 14, retirer 0, fusionner 0 -> 0
Garde : la valeur affichée égale la valeur calculée (Puissance, runes, statuts) ; garder tout.

### `test/unit/draft_choice_labels_test.dart` — 7 tests, garder 4, retirer 3, fusionner 0 -> 0
- RETIRER [E] 'le titre vient du nom déclaré, dans les deux langues' — texte affiché seul
- RETIRER [D] 'la description : le passif actif et l effet de la Maitrise tiree' — couvert par `test/unit/draft_choice_labels_test.dart` : 'perPoint multiplie la valeur tiree'
- RETIRER [V] 'une récompense de stat rend sa valeur tirée' — rend la valeur sans calcul
- ? 'sans passif actif, le gabarit de repli est rendu' — un repli qui ne se voit que sans passif, mais c'est du texte affiché
Garde : la valeur tirée multipliée par perPoint et le choix du gabarit selon le passif actif.

### `test/unit/effect_icon_table_test.dart` — 4 tests, garder 2, retirer 2, fusionner 0 -> 0
- RETIRER [L] 'un document complet se lit : chaque sorte, son icon et sa color' — lecture champ par champ
- RETIRER [E] 'une sorte absente retombe sur Icons.help_outline et du gris' — icône et couleur affichées
Garde : les refus du document des icônes d'effet.

### `test/unit/effect_line_texts_test.dart` — 5 tests, garder 1, retirer 4, fusionner 0 -> 0
- RETIRER [E] 'les treize sortes ont leur phrase, en francais et en anglais' — texte affiché ; pourrait se réduire à un contrôle « non nul » si l'on veut garder la complétude
- RETIRER [E] 'les pluriels se lisent sur la valeur et la duree' — texte affiché
- RETIRER [E] 'aucune phrase ne finit par un point' — ponctuation affichée
- RETIRER [E] 'status:freeze et status:shock ont leur phrase, sans duree' — texte affiché
Garde : 'hors des treize sortes, aucune phrase', la frontière des sortes reconnues.

### `test/unit/effect_resolver_test.dart` — 15 tests, garder 15, retirer 0, fusionner 0 -> 0
Garde : la résolution des effets du héros et la durée des statuts ; garder tout.

### `test/unit/effective_card_test.dart` — 29 tests, garder 28, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'sharp et spectral s additionnent, chacun sur la valeur a la rarete' — couvert par `test/unit/effective_card_test.dart` : 'deux pourcentages sur un meme effet ne se composent pas' et 'la base est la valeur de l effet a la rarete de la carte'
Garde : la carte effective (rareté, runes, pourcentages, coût, plafonds).

### `test/unit/encounter_rules_data_test.dart` — 18 tests, garder 12, retirer 3, fusionner 3 -> 1
- RETIRER [V] 'les regles livrees se lisent : ouvertures aux actes 6, 11, 16, 21, noeuds, ratios et courbe des tiers' — valeurs livrées sans calcul
- RETIRER [V] 'le champion et le boss livres : le champion a 2, le boss sur une place au moins (A12, B218)' — valeurs livrées sans calcul
- RETIRER [V] 'le bloc reveal livre se lit : les temps et la taille de la video' — valeurs livrées, de plus d'affichage
- FUSIONNER [F] 'une ligne de castable sans famille est refusee, la ligne nommee', 'une famille pour un type ou un statut inconnu est refusee', 'une famille mal formee est refusee' -> 1 — trois refus du bloc des familles
- ? 'les familles livrees : A17, A18, A35, A36, B226, B227' — garde-fou des familles livrées, mais assertions de valeurs figées
Garde : la lecture et les refus d'`encounters.json` (budget, tiers, revenus, familles, champion).

### `test/unit/enemy_effect_family_test.dart` — 12 tests, garder 12, retirer 0, fusionner 0 -> 0
Garde : l'appartenance de chaque effet ennemi à sa famille et les traits livrés lus par les règles ; garder tout.

### `test/unit/enemy_effect_resolver_test.dart` — 36 tests, garder 32, retirer 2, fusionner 2 -> 1
- RETIRER [D] 'apply_status vers le heros : deux Poisons s additionnent, la duree la plus longue' — couvert par `test/unit/effect_resolver_test.dart` : 'addStatus applies buff and tickStatuses reduces duration'
- RETIRER [E] 'EnemyActionCue : le Brise-armure est un coup' — le repère ne choisit qu'une animation ou un son
- FUSIONNER [F] 'apply_status vers le heros : le Poison et sa duree', 'Faiblesse et Vulnerable poses sur le heros, a leur duree' -> 1 — même pose d'un statut à sa durée
Garde : la résolution de chaque effet ennemi (coups, Armure, statuts, vol, invocation, Brise-armure, Ferveur).

### `test/unit/enemy_intent_test.dart` — 65 tests, garder 28, retirer 9, fusionner 28 -> 11
- RETIRER [V] 'les quatre ennemis livres : leurs intentions telles que la spec 4.4' — valeurs livrées sans calcul
- RETIRER [V] 'les sept ennemis neufs : leurs valeurs, leur place, leurs intentions et leurs traits (spec 4.6)' — valeurs livrées sans calcul
- RETIRER [V] 'les six ennemis neufs du tier 2 : leurs valeurs, leurs intentions et leurs traits (spec 4.1, 4.6)' — valeurs livrées sans calcul
- RETIRER [V] 'les six ennemis neufs du tier 3 : valeurs, intentions, phases (B193, vague 6, B1 a B12)' — valeurs livrées sans calcul
- RETIRER [V] 'la Puissance de l Orc dure 99 tours (A9)' — valeur livrée sans calcul
- RETIRER [D] 'les seuils sont 6, 12 et 20' — couvert par `test/unit/enemy_intent_test.dart` : 'ofDamage : 6, 12 et 20 ouvrent le palier suivant'
- RETIRER [D] 'les lignes neuves et leur role' — couvert par les tests de composition du même fichier et par 'un statut vers le heros exige sa duree, une charge la refuse'
- RETIRER [L] 'un effet admis se lit : damage vers le heros' — lecture champ par champ
- RETIRER [L] 'la Puissance sur soi garde son statut et sa duree' — lecture champ par champ
- FUSIONNER [F] 'statusId et duration sont refuses hors apply_status', 'une cible absente est refusee', 'une cible inconnue est refusee', 'une cle mal ecrite est refusee, nommee', 'mightRatio et scaleWith sont refuses, hits admis' -> 1 — refus de clés et de cibles d'un effet
- FUSIONNER [F] 'draw et gain_mana sont refuses, le message dit la table', 'hors de la table : soin, statut vers le heros, autre statut, charge, coup sur soi, Armure vers le heros' -> 1 — refus hors de la table des effets
- FUSIONNER [F] 'le message nomme l ennemi, l intention et l effet', 'le message nomme l ennemi et l intention d un complement en tete' -> 1 — même message d'erreur
- FUSIONNER [F] 'effects absente ou vide est refusee', 'l ancien format est refuse et nomme', 'une autre cle a la racine est refusee' -> 1 — refus de la forme d'une intention
- FUSIONNER [F] 'un ennemi sans intention est refuse', 'shadowPath absent fait echouer la lecture, nomme' -> 1 — champs exigés d'un ennemi
- FUSIONNER [F] 'place : 1 par defaut, 0.5 admise', 'place : toute autre valeur est refusee, nommee' -> 1 — la règle de place, admise et refusée
- FUSIONNER [F] 'A4 : un complement apres un coup de plusieurs coups est refuse', 'un complement seul ou en tete est refuse', 'un complement apres autre chose qu un coup est refuse', 'deux coups sont refuses' -> 1 — refus de composition A4
- FUSIONNER [F] 'un statut vers le heros exige sa duree, une charge la refuse', 'Faiblesse et Vulnerable vers le heros sont admis, duree exigee' -> 1 — même règle de durée
- FUSIONNER [F] 'break_armor : admis vers le heros, en tete', 'break_armor : refuse vers soi, et sous 1' -> 1 — la règle du Brise-armure, admise et refusée
- FUSIONNER [F] 'une valeur sous 1 est refusee, nommee, sur les champs des familles PV et douce (damage, armor, apply_status) et sur la duree de la Faiblesse et de la Vulnerabilite', 'lifesteal de 1 a 100, steal_gold des 1' -> 1 — bornes de valeur des effets
- FUSIONNER [F] 'summon : enemyId et max hors d un summon, ou absents, refuses', 'summon : max sous 1, value sous 1 ou au-dessus de max, vers le heros, refuses' -> 1 — refus de l'invocation
- ? 'chaque intention et chaque trait de chaque ennemi livre sont lus' — le garde-fou est utile, mais les deux ensembles d'ids figés en fin de test rougiront à chaque nouvel ennemi
Garde : la grammaire des intentions (types, cibles, composition, bornes, invocation, paliers, effectiveIntent), une règle par refus.

### `test/unit/enemy_phase_characterization_test.dart` — 9 tests, garder 0, retirer 9, fusionner 0 -> 0
- RETIRER [O] '$enemyId $combat : deux cycles, critique 0 puis 100' — déclaration en boucle (12 cas), filet de la bascule de la vague 3 (0.6.3), terminée ; fige textes, couleurs et points de code [E] et valeurs livrées [V], à réenregistrer à chaque rééquilibrage
- RETIRER [D] 'orc elite armure 5' — couvert par `test/unit/enemy_effect_resolver_test.dart` : 'la frappe note les PV perdus : l Armure ne compte pas, Ferveur ne s intercale pas'
- RETIRER [D] 'orc elite vulnerable 2' — couvert par `test/unit/enemy_effect_resolver_test.dart` : 'damage : la Vulnerabilite du heros, 10 font 15'
- RETIRER [D] 'orc elite foudre $points' (déclaration en boucle, 2 cas) — couvert par `test/unit/enemy_effect_resolver_test.dart` : 'damage : la Foudre chargee du heros, +6 et le coup note'
- RETIRER [D] 'orc elite faiblesse 1' — couvert par `test/unit/enemy_effect_resolver_test.dart` : 'damage : la Faiblesse du lanceur, 10 font 8'
- RETIRER [D] 'orc elite puissance -3' — couvert par `test/unit/effect_resolver_test.dart` : 'EnemyInstance effectiveIntent scales attack with current stats'
- RETIRER [D] 'orc elite paladin ferveur' — couvert par `test/unit/enemy_effect_resolver_test.dart` : 'Ferveur par coup encaisse par l armure'
- RETIRER [D] 'orc normal gele' — couvert par `test/unit/combat_controller_test.dart` : 'l ennemi gele ne resout rien et consomme son gel'
- RETIRER [D] 'orc boss gele 6' — couvert par `test/unit/charge_rules_test.dart` : 'Gel : un boss a 6, le heros a 5' et `test/unit/combat_controller_test.dart` : 'l ennemi gele ne resout rien et consomme son gel'
Garde : rien ; chaque règle qu'il touchait est gardée ailleurs.

### `test/unit/enemy_phase_data_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
- ? 'sans phases, l ennemi d aujourd hui' — l'ensemble figé {'ogre_bourrin', 'gargouille_animee'} rougira au premier nouvel ennemi à phases
Garde : la lecture et les refus des phases d'un ennemi.

### `test/unit/enemy_phase_sequence_test.dart` — 11 tests, garder 8, retirer 3, fusionner 0 -> 0
- RETIRER [E] 'chaque genre a son indice' — l'indice ne sert qu'à l'affichage
- RETIRER [E] 'l indice lit tous les effets de l intention' — l'indice ne sert qu'à l'affichage
- RETIRER [D] 'runEnemyPhase joue la phase entiere' — teste l'aide de test ; couvert par `test/unit/enemy_phase_sequence_test.dart` : 'l ordre est celui du plateau au premier pas'
Garde : l'ordre et le pas à pas de la phase ennemie.

### `test/unit/enemy_revenue_fields_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde : les champs de revenu de chaque ennemi livré (une déclaration générée en boucle) ; garder tout.

### `test/unit/enemy_sheet_view_test.dart` — 32 tests, garder 10, retirer 22, fusionner 0 -> 0
- RETIRER [E] 'la fiche d un ennemi, en francais' — texte affiché
- RETIRER [E] 'la fiche d un ennemi, en anglais' — texte affiché
- RETIRER [E] 'un ennemi gele dit qu il ne fait rien' — texte affiché ; le gel est gardé par `test/unit/combat_controller_test.dart`
- RETIRER [E] 'sans bonus, pas de section bonus (B34)' — présence d'une section
- RETIRER [E] 'l armure se montre a 0' — présence d'une ligne
- RETIRER [E] '1 degat au singulier' — accord du texte affiché
- RETIRER [E] 'la fiche d une intention a deux effets nomme la charge au catalogue' — texte affiché
- RETIRER [E] 'la fiche : le vol de vie et le larcin' — texte affiché
- RETIRER [E] 'la fiche d un coup percant : Attaque perçante, en ignorant son armure, FR et EN' — texte affiché
- RETIRER [E] 'la fiche : Invoquera un Rat test a ses cotes (il en a 0 sur 2)' — texte affiché
- RETIRER [E] 'une option sans nom retombe sur le libelle de son genre' — libellé affiché
- RETIRER [E] 'regle : le pluriel ICU au milieu de la phrase' — accord du texte affiché
- RETIRER [E] 'avant le seuil : Sous 50 % de ses PV, la rage : Massue 51, puis Frappe énorme 78, au m des maquettes de Q2, FR et EN' — texte affiché
- RETIRER [E] 'dans la phase : 💢 En rage : …' — texte et emoji affichés
- RETIRER [E] 'une liste d une intention : …, a chaque tour' — texte affiché
- RETIRER [E] 'le cadre se pose a droite s il tient' — position du cadre
- RETIRER [E] 'sinon a gauche' — position du cadre
- RETIRER [E] 'sans place des deux cotes, du cote le plus large, borne' — position du cadre
- RETIRER [E] 'le haut ne monte pas au-dessus de la marge' — position du cadre
- RETIRER [E] 'la fiche : la section des traits, le butin parmi les bonus' — présence et ordre des sections
- RETIRER [V] 'les vrais fichiers : la regle du Loup et celle de l alpha, la phrase de l invocation et le Brise-armure, FR et EN (spec 6.2, 6.4)' — texte des ennemis livrés, sans calcul ; les mêmes règles sont gardées sur les fixtures du fichier
- RETIRER [V] 'les vrais fichiers du tier 3 : les phases de l Ogre et de la Gargouille, la regle du Necromancien, la phrase du Chevalier, FR et EN (B9, B10, B12)' — texte des ennemis livrés, sans calcul ; mêmes règles gardées sur les fixtures
- ? 'sans intention' — texte affiché, mais garde aussi qu'un ennemi sans intention ne fait pas tomber la fiche
- ? 'regle ponderee : Morsures 3×2 (2 chances sur 3) ou Croc 9 (1 sur 3), FR et EN' — texte affiché, mais porte le calcul des chances tirées des poids
Garde : les calculs de la fiche (valeurs effectives à l'acte, aura conditionnelle, max d'invocation, phase pondérée, Puissance de meute), l'absence de règle en cycle, la garde contre un écran trop étroit et le compte des traits d'un invoqué.

### `test/unit/enemy_trait_rules_test.dart` — 34 tests, garder 33, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'un porteur gele garde ses traits (B144)' — couvert par `test/unit/enemy_trait_rules_test.dart` : 'un esquiveur gele esquive (B144)' et 'un porteur gele riposte (B144)'
Garde : l'esquive et la riposte dans le coup du héros (un jet par coup, échos, éclaboussure, Marque, signatures, Gel, Foudre, Poison).

### `test/unit/enemy_trait_test.dart` — 13 tests, garder 5, retirer 4, fusionner 4 -> 2
- RETIRER [D] 'une esquive et une riposte font l aller-retour' — couvert par `test/unit/enemy_trait_test.dart` : 'les traits font l aller-retour par EnemyInstance'
- RETIRER [L] 'pack : value entier >= 1, lu' — lecture champ par champ
- RETIRER [L] 'pack : aller-retour JSON' — toJson champ par champ
- RETIRER [D] 'seuls les traits a chance en portent une : ChanceTrait' — la hiérarchie des types est vue par le compilateur ; le refus est couvert par `test/unit/enemy_trait_test.dart` : 'un type inconnu, une chance absente ou hors de 1 a 100 sont refuses'
- FUSIONNER [F] 'un type inconnu, une chance absente ou hors de 1 a 100 sont refuses', 'une cle inconnue sur un trait est refusee, nommee' -> 1 — refus de la forme d'un trait
- FUSIONNER [F] 'effects sur une esquive est refuse ; une riposte sans effets, vide ou de deux effets aussi', 'un damage, un steal_gold, un lifesteal de riposte sont refuses' -> 1 — refus des effets d'une riposte
Garde : les refus des traits, la durée exigée d'une riposte de Poison, l'unicité par genre, withChance et l'aller-retour par EnemyInstance.

### `test/unit/entity_hover_test.dart` — 10 tests, garder 10, retirer 0, fusionner 0 -> 0
Garde : l'arbitre du survol (zone dessinée par-dessus, tiroir de la courante, ordre de dessin stable), fonction pure ; garder tout.

### `test/unit/entity_id_convention_test.dart` — 3 tests, garder 2, retirer 1, fusionner 0 -> 0
- RETIRER [V] 'il y a bien 162 fichiers d entite' — compte figé, rougit à chaque ajout de contenu
Garde : la convention des ids (nom de fichier égal à l'id, snake_case ASCII).

### `test/unit/event_controller_test.dart` — 22 tests, garder 15, retirer 3, fusionner 4 -> 2
- RETIRER [V] 'le Colporteur livre : ses actions, et la moitie des PV pour les remedes' — valeurs livrées sans calcul
- RETIRER [V] 'le Remouleur livre : ses actions' — valeurs livrées sans calcul
- RETIRER [D] 'isSelectable : un choix trade_relic suit le fait hasTradedRelic' — couvert par `test/unit/event_controller_test.dart` : 'isChoiceSelectable : la vente suit la relique visee'
- FUSIONNER [F] 'selectChoice selects relic based on luck and mockRoll (legendary)', 'selectChoice selects relic based on luck and mockRoll (common)' -> 1 — même tirage, deux jets
- FUSIONNER [F] 'les valeurs de trade_relic et heal_percent sont bornees au chargement', 'les valeurs de lose_hp_percent et sharpen_rune sont bornees au chargement' -> 1 — bornes des actions d'événement, même forme
Garde : la résolution des choix d'événement (stats, or, relique, Colporteur, Rémouleur, Transcendance) et leurs conditions de choix.

### `test/unit/event_max_hp_text_test.dart` — 2 tests, garder 1, retirer 1, fusionner 0 -> 0
- RETIRER [E] 'un gain de PV max garde son signe +' — texte affiché
- ? 'une perte de PV max s affiche avec un seul signe -' — régression d'un bogue vu, mais c'est du texte affiché
Garde : le signe d'une perte de PV max.

### `test/unit/flame_image_prefix_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
- ? 'les 60 images se chargent sous des cles distinctes egales a leur chemin' — garder l'égalité des clés ; l'assertion hasLength(60) est une valeur figée [V]
Garde : le chargement des images sous le préfixe vide ; garder tout.

### `test/unit/forge_rune_rules_test.dart` — 31 tests, garder 26, retirer 0, fusionner 5 -> 2
- FUSIONNER [F] 'garde une rune de plafond 1 une seule fois, au niveau 1', 'ramene au niveau 1 une rune de plafond 1 deja montee', 'borne la somme au plafond de la rune : le surplus se perd' -> 1 — la même borne de consolidate au plafond
- FUSIONNER [F] 'wellLevel : borne par le plafond de la rune recue — Tranchant 9 contre Econome 1', 'wellLevel : borne par le plafond effectif — Tranchant 3 contre Econome, 2 sous un bonus de 1' -> 1 — la même borne de wellLevel, avec et sans bonus
Garde : consolidation, exclusions, tirage pondéré de l'offre, affûtage, Transcendance (raisableCaps, saturation) et Puits d'échange.

### `test/unit/forge_upgrade_data_test.dart` — 58 tests, garder 32, retirer 11, fusionner 15 -> 7
- RETIRER [O] 'toJson fait l aller-retour' — `ForgeUpgradeData.toJson` et `CardDelta.toJson` n'ont aucun appelant dans `lib/` ni `tool/` (seul `forge_upgrade_data.dart:285` s'appelle lui-même) : la rune ne se sauvegarde que par sa référence `id:niveau`
- RETIRER [O] 'toJson fait l aller-retour des sortes neuves' — même code mort
- RETIRER [O] 'toJson ecrit maxLevel, meme nul' — même code mort
- RETIRER [O] 'toJson ecrit minFusionRank' — même code mort
- RETIRER [O] 'toJson n ecrit que les cles du modele' — même code mort (le garde utile, « chaque clé d'un fichier est lue », vit dans `forge_upgrades_catalog_test`)
- RETIRER [O] 'toJson fait l aller-retour des champs d eligibilite' — même code mort
- RETIRER [L] 'null : sans plafond ; un entier : le plafond' — recopie du champ ; les refus de maxLevel restent
- RETIRER [L] 'lu dans le fichier ; 1 au constructeur' — recopie du champ ; les refus de minFusionRank restent
- RETIRER [L] 'lit les champs d eligibilite' — recopie champ par champ ; les défauts et les refus restent
- RETIRER [V] 'les cinq runes a effet ajoute disent leur valeur, que l ecran montrait deja' — textes livrés de cinq runes ; la substitution de {val} sur addEffect est gardée par 'sur addEffect : la valeur par niveau fois le niveau, pas le niveau'
- RETIRER [E] 'nameAt ecrit le niveau d une rune a plusieurs niveaux, ou montee au-dela de 1' — nom affiché dans l'infobulle, vu dès la première rune
- FUSIONNER [F] 'lit les trois sortes', 'lit les trois sortes neuves' -> 1 — même schéma (type JSON -> classe de delta), seule la liste change
- FUSIONNER [F] 'armorPierce et lifestealPercent se lisent et s ecrivent ; un pourcentage nul est refuse', 'splashPercent se lit et s ecrit ; {val} Ricochant 3 vaut 75', 'echoChance se lit et s ecrit ; {val} Resonant 2 vaut 30' -> 1 — même schéma (lecture, refus de 0) par type ; au passage, retirer les textes livrés (« 75 % des dégâts », « 30 % de chances ») qui sont du [V]
- FUSIONNER [F] 'refuse une rune sans deltas', 'refuse une liste de deltas vide' -> 1 — même refus
- FUSIONNER [F] 'refuse un apply_status sans statusId', 'refuse un apply_status sans durationPerLevel' -> 1 — même refus, deux clés
- FUSIONNER [F] 'refuse une rune sans maxLevel', 'refuse un maxLevel nul, negatif ou decimal' -> 1 — même champ
- FUSIONNER [F] 'refuse une rune sans minFusionRank', 'refuse un minFusionRank nul, negatif, decimal ou null' -> 1 — même champ (le second couvre déjà null)
- FUSIONNER [F] 'refuse eligibleEffects vide, eligible a rien', 'refuse excludesRunes vide' -> 1 — même refus de liste vide
- ? '{val} : Perforant 1 vaut 25, Perforant 5 borne a 100, Vampirique 2 vaut 40' — textes livrés ([V]), mais seul test de la borne à 100 % dans l'infobulle ; à réécrire sur une rune de test plutôt qu'à retirer
- ? 'requiresCost n admet que hp ; refundHpCost se lit et s ecrit ; {val} Transfusion vaut 50' — à garder pour la règle requiresCost, mais le texte livré « Rend 50 % du coût en PV » y est du [V]
Garde : la lecture par type de delta, chaque refus de schéma (type inconnu, statusId hors apply_status, mightRatio, binaire, requiresMinCost, propre id exclu), les défauts d'éligibilité, le {val} de chaque sorte, tooltipLines (rune absente du registre, Puissance B236), boundLevel et ses plafonds, parseRef/levelsOf.

### `test/unit/forge_upgrades_catalog_test.dart` — 5 tests, garder 3, retirer 2, fusionner 0 -> 0
(deux déclarations sont des boucles : '$id declare…' tourne 16 fois, la matrice 116 fois)
- RETIRER [V] '$id declare ce que la spec fixe' — boucle sur les 16 runes : poids, pourcentages, plafonds et éligibilités livrés recopiés tels quels ; changer un poids dans le JSON le rougit sans bug
- RETIRER [V] 'enduring, cheap et transfusion sont binaires, les treize autres non' — fige le nombre de runes (16) et leurs valeurs `binary` livrées ; la règle binaire est gardée par `forge_upgrade_data_test` : 'refuse une rune binaire de plafond autre que 1, et une valeur non booleenne'
- ? '$cardId ${rarity.name} recoit ${runes.length} rune(s)' — boucle de 116 tests : instantané de l'offre sur les cartes livrées, à mettre à jour à chaque carte ajoutée ; les règles d'éligibilité sont déjà gardées une à une par `rune_eligibility_test`. Candidat sérieux au retrait [V], gardé faute d'être sûr qu'aucune interaction carte réelle × règle n'y soit seule gardée
- ? 'la matrice couvre les 58 cartes livrees' — compagnon de la matrice (force une ligne par carte) : suit le sort de la matrice
Garde : chaque clé d'un fichier de rune est lue par le modèle (une clé mal orthographiée ne passe pas en silence).

### `test/unit/game_data_loader_injection_test.dart` — 13 tests, garder 13, retirer 0, fusionner 0 -> 0
- ? 'le fichier a le droit de confirmer un champ injecte a l identique' — aucune source de production ne passe un `redundantFields` autre que `{'id'}` (`game_data_service.dart:110`) ; la confirmation à l'identique de `id` est exercée par le chargement du vrai bundle. Gardé : c'est le seul test direct de ce chemin
Garde : l'autorité du répertoire (injection, contradiction nommée, entité exclue, champ interdit), la forme C des cartes de lot, l'origine de l'id, l'injection des charges.

### `test/unit/game_data_loader_test.dart` — 19 tests, garder 16, retirer 1, fusionner 2 -> 1
- RETIRER [D] 'sans erreur, throwIfFailed ne leve pas' — couvert par `test/unit/game_data_loader_test.dart` : 'un motif a un segment ne prend que les fichiers de ce repertoire' (et tous ceux qui appellent `throwIfFailed()` sans faute)
- FUSIONNER [F] 'un document illisible rend null et son erreur est accumulee', 'un fromJson qui leve rend null et son erreur est accumulee' -> 1 — même schéma, seul le contenu fautif change
Garde : sélection par motif et comptage des segments, tri par id, doublon entre sources, agrégation et troncature des erreurs, tableau refusé, documents plats (xp_curve, effect_icons) obligatoires, assetsMatching, fault.

### `test/unit/game_data_registry_preload_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garder tout : le calcul de la liste à précharger (sans doublon, chemins vides ignorés, sprites de phase, marques et décor) et de `creatureSprites` (sans ombres), qui alimente la mesure des sprites.

### `test/unit/hand_geometry_test.dart` — 25 tests, garder 12, retirer 13, fusionner 0 -> 0
- RETIRER [E] "1280x720, 10 cartes : l'éventail tient dans la part de l'écran" — écart angulaire de l'éventail, mise en page
- RETIRER [E] "1920x1080, 10 cartes : la même part de l'écran" — mise en page
- RETIRER [E] "une fenêtre étroite : l'échelle de la main plafonnée à 0,85" — mise en page
- RETIRER [E] "7 cartes : la largeur libre, au-dessus de la règle d'origine" — mise en page
- RETIRER [E] "cinq cartes ou moins : l'écart maximal" — mise en page
- RETIRER [E] 'handScaleFor : h / 800 borné à 0,85 et 2,5' — taille
- RETIRER [E] 'la main remontée : la carte du milieu à 0,8815 H, rayon 1,5 H' — positions
- RETIRER [E] 'la main au repos : le même éventail réduit à 0,8 sur le bord bas' — positions et échelle
- RETIRER [E] "l'écart au repos suit la taille : l'éventail remonté à l'échelle" — positions
- RETIRER [E] 'la pose survolée : x1,2, 60 u plus haut, droite' — position et échelle
- RETIRER [E] "dix cartes : l'éventail borné par handHalfWidth" — mise en page
- RETIRER [E] "la zone d'annulation à 0,7915 H" — position d'un seuil, visible au premier glisser
- RETIRER [D] 'tout point désigné ou qui remonte la main la retient, une, cinq et dix cartes' — couvert par `test/unit/hand_geometry_test.dart` : 'tout point que l arbitre designe, la meme lecture le retient' (même invariant, par `HandFrame`, qui appelle ces mêmes fonctions — `hand_frame.dart:79-178`)
Garde : l'arbitre du survol (bande visible, carte la plus haute, hystérésis, carte non survolable, rotation, échelle), l'invariant « désigné implique retenu » par HandFrame, et les deux régressions de coordonnées (1218, 1065) et (890, 1075).

### `test/unit/hand_pose_animation_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
- ? 'la souris quitte la carte survolée : elle rejoint la main rangée' — c'est une pose de carte animée ([E] au sens strict), mais le défaut gardé (deux demandes dans la même image qui s'additionnent) est une course intermittente que le propriétaire peut ne pas voir à chaque partie
- ? 'la souris sur la main au repos : la carte remonte et se lève à sa pose' — même hésitation
Garde : la carte de la main n'a qu'une pose à la fois (pas d'effets cumulés dans une même image).

### `test/unit/hand_size_bound_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garder tout : la borne de la main sur chacun des six chemins de pioche, la conservation des piles, la main déjà au-delà de la borne, la remise à la main de départ par startNewRun.

### `test/unit/health_trail_test.dart` — 2 tests, garder 0, retirer 2, fusionner 0 -> 0
- RETIRER [E] 'un coup : le remplissage tombe, la traine le rejoint en 1,2 s' — durée d'animation de la barre de PV
- RETIRER [E] 'un soin : la traine saute, le remplissage monte en 0,5 s' — durée d'animation
Garde : rien.

### `test/unit/hero_data_identity_test.dart` — 9 tests, garder 4, retirer 3, fusionner 2 -> 1
- RETIRER [L] 'classCard est lu, et iconPath vaut null quand il est absent' — recopie de champ
- RETIRER [L] 'combatSprite et combatShadow sont lus' — recopie de champ
- RETIRER [L] 'iconPath est lu quand il est present' — recopie de champ
- FUSIONNER [F] 'deux chemins d image egaux sont refuses (A30)', 'portraitSprite ne partage pas le fichier du sprite de combat (A30)' -> 1 — même règle A30, une paire de clés de plus
Garde : le refus nommé d'un champ de combat absent ou non textuel, la règle A30, le repli menuSprite sur combatSprite, le décodage de themeColor et son repli à null.

### `test/unit/hero_display_order_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garder tout : displayOrder distinct et non nul pour chaque classe livrée (gardé exprès au premier tri).

### `test/unit/hero_selection_controller_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
Garder tout : le contrôleur de sélection (gestes, startRun refusé incomplet sans effet de bord, run lancée complète, mode debug rendu effectif, vie du fournisseur autoDispose).

### `test/unit/hero_selection_layout_test.dart` — 9 tests, garder 0, retirer 9, fusionner 0 -> 0
- RETIRER [E] 'heroSceneScale : la scene de 1920 x 1024, et les fenetres de spec §4.1' — échelle de mise en page
- RETIRER [E] 'showsThreeColumns : 0,6 trois colonnes, 0,59 etroite (B154)' — choix de disposition
- RETIRER [E] 'le portrait de la fenetre maximisee en 1080p a 100 % : x1 net' — netteté du portrait
- RETIRER [E] 'a 125 %, le corps encadre la limite' — netteté du portrait
- RETIRER [E] 'la tolerance de 10 % : t = 0,9 net, 0,8997 lisse, 1,05 net' — netteté du portrait
- RETIRER [E] 'les echelles et leurs tailles : 1,333 lisse, 2 net, 0,61 lisse' — taille
- RETIRER [E] 'la disposition etroite : 156 au rapport 3 lisse, 160 net a x2, 240 au rapport 1 net' — taille
- RETIRER [E] 'les pieds du portrait : (119, 334) pour 238 x 346' — position
- RETIRER [E] 'la place du portrait : les pieds sur le centre de l ombre, le coin cale sur le pixel physique' — position
Garde : rien.

### `test/unit/hero_selection_test.dart` — 15 tests, garder 13, retirer 2, fusionner 0 -> 0
- RETIRER [V] 'lotCount : 6, 5, 5 pour les passifs du Paladin' — nombre de cartes de lot livrées, rougit à chaque carte ajoutée
- RETIRER [V] 'le Paladin, le Berserker, le Mage' — PV, mana, Maîtrise et critique livrés des trois classes ; l'ordre des cinq statistiques reste gardé par 'les cinq, dans l ordre, la Chance comprise'
Garde : les transitions de la sélection (refus d'une troisième carte du lot, reprise, emplacements lot puis neutres dans l'ordre de l'offre, changement de passif et de classe qui garde les neutres, classe sans passif), l'identité d'une carte par id, et le garde « chaque signature a une icône d'effet ».

### `test/unit/hero_sheet_view_test.dart` — 5 tests, garder 0, retirer 5, fusionner 0 -> 0
- RETIRER [E] 'les alterations puis les bonus, chacun son nom, sa valeur et sa duree' — texte de la fiche du héros
- RETIRER [E] 'les signatures pretes ou en recharge' — texte affiché ; le compte de tours est gardé par `combat_state_test` et `combat_signature_test` (signatureTurnsLeft, isSignatureReady)
- RETIRER [E] 'une signature dont une evolution baisse le cout ecrit le cout reduit' — texte affiché ; le coût réduit est gardé par `signature_instance_test`
- RETIRER [E] 'une section vide est absente' — présence d'une section
- RETIRER [E] 'le haut de la fiche : la classe, puis Niv. N' — texte affiché
Garde : rien.

### `test/unit/hero_skills_link_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garder tout : l'ordre des signatures suit skills, une signature introuvable lève au lieu d'être avalée.

### `test/unit/heros_draft_game_targeting_test.dart` — 61 tests, garder 27, retirer 34, fusionner 0 -> 0
(le premier tri n'a restauré que 7 tests de ciblage ; ils sont tous gardés ici)
- RETIRER [E] 'sans contexte, le rapport de pixels vaut 1' — échelle de rendu
- RETIRER [E] 'l ennemi au repos est a s fois k, un boss aussi' — échelle
- RETIRER [E] 'l ennemi mesure le canevas de son sprite, ancre a ses pieds' — taille et ancre
- RETIRER [E] 'un sprite de largeur impaire : les pieds sur la colonne W ~/ 2' — position
- RETIRER [E] 'les ennemis prennent la priorite de leur profondeur' — ordre de dessin et positions
- RETIRER [E] 'le heros a ses pieds en 940 s' — position
- RETIRER [E] 'le sprite du decor n est jamais lisse et reste au fond (B88)' — filtrage et ordre de dessin
- RETIRER [E] 'toucher un second ennemi remplace la fiche' — ouverture de fiche, vue au premier toucher
- RETIRER [E] 'toucher l ennemi dont la fiche est ouverte la garde, sans second rappel' — fiche
- RETIRER [E] 'hors du tour du joueur, un ennemi mort ou mourant : aucune fiche' — fiche (la règle de cible du mort est gardée par 'un ennemi mort ou mourant n est jamais rapporte')
- RETIRER [E] 'focaliser une carte, armer une signature, toucher le decor, finir le tour ferment la fiche' — fermeture de fiche par geste, vue à l'écran
- RETIRER [E] 'closeInspection sans fiche ouverte ne rappelle rien' — rappel d'écran
- RETIRER [E] 'le pointeur retenu garde la fiche une fois, puis il est oublie' — geste : une fiche qui se refermerait aussitôt se voit au premier toucher
- RETIRER [E] 'un autre pointeur ferme la fiche' — geste
- RETIRER [E] 'garder la meme fiche retient aussi le pointeur' — geste
- RETIRER [E] 'replacer les ennemis reemet le rectangle de la fiche ouverte' — position de la fiche
- ~~RETIRER [E] 'replacer les ennemis sans fiche, ou fiche d un ennemi parti, ne rappelle rien' — rappel d'écran~~ **GARDÉ par l'orchestrateur (§4)**
- RETIRER [E] 'la selection et la surbrillance ne touchent pas la fiche, qui ne touche pas la selection' — état visuel
- RETIRER [E] 'la selection et la surbrillance posees avant le chargement se voient au chargement' — couleur du contour
- RETIRER [E] 'la fiche du heros s ouvre au tour du joueur, son pointeur retenu' — fiche
- RETIRER [E] 'pas de fiche du heros au tour ennemi ni la run morte' — fiche
- RETIRER [E] 'pas de fiche du heros avec une signature armee' — fiche
- RETIRER [E] 'l echelle de la fiche est s fois inspectionFactor, k ne compte pas deux fois' — taille
- RETIRER [E] 'les ornements restent masques de l ouverture a la fin du retour' — visibilité et ordre de dessin
- RETIRER [E] 'le rectangle du rappel est la silhouette agrandie, ancree aux pieds' — position
- RETIRER [E] 'l appui sur les pastilles retient le pointeur, la fiche s ouvre au relache sans appui long' — geste
- RETIRER [E] 'l appui long sur les pastilles annonce l infobulle et n ouvre pas la fiche' — geste
- RETIRER [E] 'le tiroir de l ennemi survole suit sa couronne quand l arc le deplace' — position
- RETIRER [E] 'toucher un medaillon interactif le rapporte ; inactif ou en recharge, rien' — geste (précédent du premier tri : `signature_bar_test`) ; la recharge est refusée par le contrôleur, `combat_controller.dart:334`
- RETIRER [E] 'les medaillons passent au-dessus du voile pendant la fiche, puis dessous' — ordre de dessin
- RETIRER [E] 'le survol d un medaillon que la main couvre n ouvre pas son detail ; decouvert, il l ouvre' — survol, vu à l'écran
- RETIRER [E] 'une carte survolee couvre l ennemi dessous : aucune entite n est survolee' — survol
- RETIRER [E] 'la fiche ouverte couvre un medaillon : aucun detail n est ouvert dessous' — survol
- RETIRER [E] 'sous une fiche ou au tour ennemi, la main reste au repos' — pose de la main
- RETIRER [E] 'le medaillon joue au relache d un appui bref ; un appui long ouvre le detail sans rien jouer' — geste (même précédent)
- ? 'ni la carte focalisee ni la signature ne retiennent le pointeur' — geste, mais le cas (une fiche restée ouverte après avoir joué une carte sur un ennemi) est rare à provoquer en jouant
- ? 'une reconstruction a taille inchangee ne reemet rien, un vrai redimensionnement reemet' — peut garder une boucle de reconstruction invisible à l'écran
Garde : le ciblage (cible vivante seule, jamais hors du tour du joueur, priorité de la carte focalisée, annulation de l'attente, carte sur soi jouée sur le héros), la garde de la sélection B2/B15 sur chaque entrée, la fermeture de fiche par l'état de combat, les échecs francs (tier sans marque, metricsOf, préchargement) et les états poussés avant le chargement.

### `test/unit/hp_regen_test.dart` — 7 tests, garder 5, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'un heros que son Poison tue n est pas releve', 'un ennemi que son Poison tue n est pas releve' -> 1 — même schéma, seul le processeur (héros / ennemi) change
Garde : la Source de Vie (création, trois tours, bornée aux PV max, cumul, sur un ennemi), et le mort qui n'est pas relevé.

### `test/unit/hud_layout_test.dart` — 6 tests, garder 0, retirer 6, fusionner 0 -> 0
- RETIRER [E] "u vaut h / 1080 de 680 à 2000, plafonné au-delà" — unité de mise en page
- RETIRER [E] "l'orbe et le sceau sont symétriques par rapport au centre" — positions
- RETIRER [E] "handHalfWidth vaut 409 : l'orbe, son rayon et 16 de marge" — mesure
- RETIRER [E] 'la garde du haut g = 56 u / s' — mesure
- RETIRER [E] "les piles, le compteur, les icônes et l'acte, en 1080p puis x u" — positions
- RETIRER [E] "l infobulle d une carte se pose a cote du heros, du cote oppose" — position
Garde : rien.

### `test/unit/inspection_fit_test.dart` — 5 tests, garder 0, retirer 5, fusionner 0 -> 0
- RETIRER [E] 'x2 quand il tient' — taille de l'entité agrandie
- RETIRER [E] 'le plafond au centre' — taille
- RETIRER [E] 'le plafond aux places a 32 degres' — taille
- RETIRER [E] 'sous la reduction de l arc, le double de la taille affichee' — taille
- RETIRER [E] 'la garde g = 56 u / s : en 1920 x 1009, l Orc au centre a 1,62' — taille
Garde : rien.

### `test/unit/intent_pips_test.dart` — 16 tests, garder 0, retirer 16, fusionner 0 -> 0
- RETIRER [E] 'chaque palier d attaque a son icone et sa couleur' — icône et couleur
- RETIRER [E] 'coup percant : icone propre, couleur du palier de son total aux trois seuils' — icône et couleur
- RETIRER [E] 'le Chevalier livre : la pastille percante (B197)' — pastille et libellé (avec la valeur livrée 11, [V])
- RETIRER [E] 'titre Attaque percante, FR et EN' — libellé fixe
- RETIRER [E] 'les seuils 6, 12 et 20 ouvrent le palier suivant' — seul effet : l'icône
- RETIRER [E] 'la Defense prend le bouclier bleu, le Buff la fleche violette (B31)' — icône et couleur
- RETIRER [E] 'sans intention : le sablier, En attente... et waiting' — icône et texte
- RETIRER [E] 'un ennemi gele garde icone et valeur, grisees et barrees' — couleur et barré
- RETIRER [E] 'une intention de deux effets rend deux pastilles dans l ordre de ses effets' — pastilles affichées
- RETIRER [E] 'les pastilles d un statut pose : celles de effect_icons.json' — icône et couleur
- RETIRER [E] 'Brise-armure : remove_moderator, 0xFFFF6E40, 8 sans signe' — icône et couleur
- RETIRER [E] 'Invocation : group_add, 0xFFE040FB, +1 ; libelle Invocation : +1 et Summon: +1' — icône, couleur, libellé
- RETIRER [E] 'Faiblesse et Vulnerable en complement : leurs pastilles' — icône et couleur
- RETIRER [E] 'le vol de vie et le larcin : favorite_rounded vert, paid_rounded or' — icône et couleur
- RETIRER [E] 'deux pastilles dans l ordre ; un ennemi gele les barre toutes' — icône, couleur, barré
- RETIRER [E] 'la legende du tutoriel lit ses bornes et ses couleurs' — légende affichée
Garde : rien (les valeurs compactes et les phrases restent gardées par `intent_texts_test`).

### `test/unit/intent_texts_test.dart` — 15 tests, garder 11, retirer 2, fusionner 2 -> 1
- RETIRER [D] 'la défense et le buff montrent un gain signé' — couvert par `test/unit/intent_texts_test.dart` : 'un complement montre sa valeur nue, le vol de vie en pourcentage' (qui réaffirme '+10' et '+2')
- RETIRER [D] 'les quatre paliers d'attaque partagent la même phrase' — couvert par `test/unit/intent_texts_test.dart` : 'chaque type d\'intention a sa phrase, avec le nom et la valeur'
- FUSIONNER [F] 'la phrase d un coup et de son complement, en francais', 'la phrase d un coup et de son complement, en anglais' -> 1 — même schéma, seule la langue change
Garde : les phrases choisies par règle (précédent du premier tri, `stat_rule_label_test`) : singulier d'un dégât, coups multiples, complément, coup perçant avec complément, Brise-armure, le compte « il en a N sur M » qui suit les invocations et les morts, gelé, sans intention.

### `test/unit/intent_tooltip_test.dart` — 1 test, garder 0, retirer 1, fusionner 0 -> 0
- RETIRER [E] 'l infobulle d intention se pose au-dessus si elle tient sous les icones du haut, sinon dessous' — position de l'infobulle
Garde : rien.

### `test/unit/inventory_controller_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garder tout : le contrôleur d'inventaire (or gagné, dépensé ou refusé, perdu et plafonné, relique de début de run appliquée, extension de boutique, reset).

### `test/unit/inventory_state_persistence_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garder tout : sauvegarde (aller-retour, relique disparue retirée et signalée).

### `test/unit/journal/act_report_rules_test.dart` — 16 tests, garder 16, retirer 0, fusionner 0 -> 0
Garder tout : les calculs des critères du journal (ratio tuer/mourir, durée, jamais agi, usure brute et payée, pic et pic max, Armure, puissance et sa formule, économie sans verdict, choix des cibles par classe, acte, base).

### `test/unit/journal/difficulty_targets_test.dart` — 10 tests, garder 8, retirer 0, fusionner 2 -> 1
- FUSIONNER [F] 'une cle inconnue leve en la nommant', 'une cle inconnue dans le bloc d une classe est refusee et nommee, et la faute de frappe ne passe pas pour une cible absente' -> 1 — même refus de clé inconnue, à deux niveaux
- ? 'aux actes 1 et 2, seule la borne du trop dur juge ; armor_absorbed et power_ratio gardent leur cible' — lit le vrai fichier de cibles et fige 0,9 et 1,2 ([V]) ; mais il garde aussi une décision de structure (pas de borne basse aux actes 1-2)
Garde : la lecture des cibles livrées sur les sept critères, les verdicts (plage, borne seule, marge, alerte), la surcharge d'acte, la priorité classe-acte-base.

### `test/unit/journal/journal_output_test.dart` — 7 tests, garder 7, retirer 0, fusionner 0 -> 0
Garder tout : la ligne JSON du journal, la console, le puits fichier (ordre, dossier créé une fois, échec sans arrêt), le dossier et le nom du fichier, appendFile sur disque.

### `test/unit/journal/run_journal_combat_test.dart` — 14 tests, garder 14, retirer 0, fusionner 0 -> 0
Garder tout : ce que le journal attribue en combat (rencontre, dégâts par acteur, Armure, excédent du coup mortel, other, pic hors statuts, PV payés, PV de départ avec réserve, victoire sans action ennemie, vue courante bornée, rien sans run ouverte).

### `test/unit/journal/run_journal_economy_test.dart` — 10 tests, garder 10, retirer 0, fusionner 0 -> 0
Garder tout : les mouvements d'or, de deck et d'XP, les choix (niveau, événement, boutique, repos, relique de boss), le point d'acte et la mort en combat.

### `test/unit/journal/run_journal_run_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garder tout : ouverture, reprise, abandon d'une run ouverte, journal fermé muet.

### `test/unit/level_up_reward_apply_test.dart` — 8 tests, garder 1, retirer 0, fusionner 7 -> 1
- FUSIONNER [F] 'Vitalité monte les PV max et les PV courants', 'Aiguisage monte la Puissance', 'Affinité monte la Maîtrise', 'Sagesse, mythique, monte le mana max de 1', 'Précision monte la chance de critique', 'Férocité est en points de pourcentage, divisés par 100', 'le Trèfle monte la Chance' -> 1 — même schéma stat par stat ; le test fusionné devrait comparer à `choice.amount` (Férocité / 100) plutôt qu'aux +15, +4, +7… livrés écrits en dur, qui rougissent à chaque rééquilibrage ([V])
Garde : la correspondance stat par stat de chaque récompense de niveau, et le Miroir qui ne touche aucune stat.

### `test/unit/level_up_reward_data_test.dart` — 20 tests, garder 8, retirer 2, fusionner 10 -> 4
- RETIRER [L] 'une récompense qui relève un plafond de rune se lit, avec son exigence' — recopie des énumérations
- RETIRER [L] 'une récompense sans stat déclare son effet propre' — recopie des énumérations
- FUSIONNER [F] 'un effet inconnu', 'une stat inconnue', 'un groupe de tirage inconnu' -> 1 — même refus de valeur d'énumération inconnue
- FUSIONNER [F] 'une récompense de stat sans stat', 'une récompense sans stat qui en déclare une' -> 1 — même règle de cohérence effet/stat
- FUSIONNER [F] 'un palier manquant dans une récompense tirable', 'un palier inconnu dans la table' -> 1 — même règle sur la table des paliers
- FUSIONNER [F] 'un nom sans sa variante anglaise', 'une description sans sa variante française', 'un texte optionnel traduit à moitié' -> 1 — même règle bilingue
Garde : la table par rareté et son palier hors d'atteinte à 0, la description ({amount}, {passive} et {effect}, repli, Maîtrise effective, placeholder ignoré), le libellé court et son repli.

### `test/unit/level_up_reward_requirement_test.dart` — 9 tests, garder 3, retirer 4, fusionner 2 -> 1
- RETIRER [D] 'affinity.json déclare son exigence' — couvert par `test/unit/level_up_reward_requirement_test.dart` : 'un passif sans Maitrise retire l Affinite de la table' (tire sur les données livrées)
- RETIRER [V] 'hors d Affinite et de Transcendance, aucune récompense n exige quoi que ce soit' — fige un choix de contenu : une exigence ajoutée à une autre récompense le rougit sans bug
- RETIRER [D] 'transcendence.json declare son exigence' — couvert par `test/unit/level_up_reward_requirement_test.dart` : 'generateChoices sous forceLegendary sort Transcendance avec une rune a relever, jamais sans'
- RETIRER [D] 'un passif avec Maitrise laisse les cinq types tirables' — couvert par `test/unit/level_up_reward_values_test.dart` : 'les cinq récompenses tirables sont toutes atteignables' (même passif à Maîtrise, même ensemble)
- FUSIONNER [F] 'isAvailableWith : Transcendance suit le fait de la rune, Affinite n en depend pas', 'l exigence se lit sans passer par le tirage' -> 1 — même fonction, cas complémentaires
Garde : l'Affinité retirée du tirage sans Maîtrise ou sans passif, Transcendance tirée seulement avec une rune à relever.

### `test/unit/level_up_reward_values_test.dart` — 7 tests, garder 6, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'l\'Affinité légendaire vaut plus que l\'épique' — couvert par `test/unit/level_up_reward_values_test.dart` : 'chaque récompense progresse strictement avec la rareté'
- ? 'la table est respectée sur les 25 combinaisons' — compare le tirage à la table `_attendu` écrite en dur ([V]) ; la propriété utile (« le tirage rend ce que la donnée déclare ») se garderait en comparant à `amountFor` : à réécrire plutôt qu'à retirer
Garde : chaque récompense tirable atteignable, progression stricte par rareté, légendaire forcé, mythiques hors des trois emplacements, jet propre de chaque mythique (~0,5 %).

### `test/unit/level_up_rewards_catalog_test.dart` — 5 tests, garder 2, retirer 3, fusionner 0 -> 0
- RETIRER [V] 'les neuf récompenses se chargent depuis le vrai bundle' — nombre et ids livrés
- RETIRER [V] 'les cinq récompenses tirables portent la table d aujourd hui' — table d'équilibrage recopiée telle quelle du JSON
- RETIRER [V] 'les quatre mythiques sont hors du tirage des trois emplacements' — ids, ordre et valeurs livrés ; la propriété « jamais un mythique dans les trois emplacements » est gardée par `test/unit/level_up_reward_values_test.dart` : 'les trois emplacements ne contiennent jamais un mythique'
Garde : les deux langues traduites de chaque récompense, le rang de tirage déclaré, unique et sans trou.

### `test/unit/localization_test.dart` — 1 test, garder 0, retirer 1, fusionner 0 -> 0
- RETIRER [L] 'CardData parses and returns correct dynamic translations for name and description' — recopie des paires _fr/_en ; le repli sur une locale 'es' ou 'de' vise des langues que le jeu ne propose pas
Garde : rien.

### `test/unit/location_catalog_test.dart` — 13 tests, garder 9, retirer 0, fusionner 4 -> 1
- FUSIONNER [F] 'un window_1.png est un nom de fichier inconnu', 'un nom de fichier inconnu est refuse', 'un combat.jpg est refuse', 'un combat.PNG est refuse' -> 1 — même refus de nom de fichier, seul le nom change
- ? 'le lieu courant livre est la foret, son decor a la taille de B74' — la taille 640 × 360 est un garde des données ; l'id « forest » est du contenu livré ([V]) qui rougira au premier changement de lieu
Garde : le lieu et ses décors, les refus (aucun lieu, deux lieux, sans combat.png, dossier hors snake_case), le décor de repos optionnel, la faute remontée au chargement.

### `test/unit/lot_rules_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garder tout : ce qu'une carte de lot touche de feeds, la carte qui ne touche rien, la règle A7 sur costs.armor.

### `test/unit/mana_regen_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
Garder tout : la Source de Mana (création, deux tours, cumul).

### `test/unit/mana_reserve_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garder tout : le calcul de la banque de mana (bornes du plafond, Mana max, Maîtrise effective, lecture selon la phase).

### `test/unit/map_content_placer_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garder tout : le Puits d'échange aux actes 3, 6, 9 seulement.

### `test/unit/map_generator_test.dart` — 10 tests, garder 10, retirer 0, fusionner 0 -> 0
Garder tout : la génération de carte (étages, boss, goulets, connexité, anti-répétition, quotas).

### `test/unit/might_orientation_test.dart` — 16 tests, garder 15, retirer 1, fusionner 0 -> 0
- RETIRER [O] 'absent du JSON : attack' — `EntityStats.toJson` écrit toujours mightTargets ; la clé ne manque que dans une sauvegarde d'une version ancienne, et les sauvegardes sont jetables avant 1.0
Garde : l'orientation de la Puissance (attack, skill, altération, jamais Pouvoir ni statut sur soi), l'aller-retour de mightTargets dans la sauvegarde, la résolution réelle d'une carte (Puissance temporaire, intensité et non durée, B236, mightRatio 0,5 arrondi bas).

### `test/unit/might_target_test.dart` — 8 tests, garder 2, retirer 1, fusionner 5 -> 2
- RETIRER [L] 'lue dans class.json' — recopie du champ
- FUSIONNER [F] 'lit chaque cible nommee', 'les trois cibles ensemble' -> 1 — même lecture, seule la liste change
- FUSIONNER [F] 'une liste vide est refusee', 'une valeur qui n est pas une liste est refusee', 'une cible inconnue est refusee' -> 1 — même refus de parseAll
Garde : une classe sans mightTargets ne se charge pas, une classe construite en code oriente vers attack.

### `test/unit/multi_hit_test.dart` — 20 tests, garder 20, retirer 0, fusionner 0 -> 0
Garder tout : le chargement de hits et mightRatio (défauts, refus, types permis, toJson de CardEffect qui sert la sauvegarde), la vue jouée par rareté et par rune, la résolution coup par coup (Puissance, Électrocution, critique, cible morte, allEnemies, Ricochant, Armure).

### `test/unit/notification_notifier_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garder tout : le plafond des notifications et le retrait du plus ancien seul (gardé exprès au premier tri).

### `test/unit/notifier_hydrate_test.dart` — 3 tests, garder 0, retirer 3, fusionner 0 -> 0
- RETIRER [D] 'RunController.hydrate replaces the state wholesale' — couvert par `test/unit/save_service_test.dart` : 'save then load round-trips run/inventory state' (`SaveService.load` appelle les trois `hydrate`, `save_service.dart:136-138`)
- RETIRER [D] 'DeckNotifier.hydrate replaces the state wholesale' — couvert par `test/unit/save_service_test.dart` : 'une run d E4 sauvee puis rechargee : le deck sans signature, les…' (relit le masterDeck rechargé)
- RETIRER [D] 'InventoryController.hydrate replaces the state wholesale' — couvert par `test/unit/save_service_test.dart` : 'save then load round-trips run/inventory state'
Garde : rien.

### `test/unit/ornament_layout_test.dart` — 13 tests, garder 0, retirer 13, fusionner 0 -> 0
- RETIRER [E] 'la pile d un ennemi aux cinq tiers' — positions
- RETIRER [E] 'la pile se lit sans couronne' — positions
- RETIRER [E] 'les pastilles cote a cote a 6, centrees, de 57 plus leur texte' — positions
- RETIRER [E] 'les icones, le +N et le panneau des caches' — positions
- RETIRER [E] 'la couronne se pose a gauche de la barre, sans decaler barre ni statuts' — positions
- RETIRER [E] 'statusIcons : les alterations avant les bonus, trois montrees, le reste cache' — ordre et présence d'icônes, vus dès trois statuts
- RETIRER [E] 'statusIcons : les traits d abord, toujours montres, jamais sous +N' — ordre et présence d'icônes
- RETIRER [E] 'l icone de phase apres les traits, avant les alterations, jamais sous +N' — ordre et présence d'icônes
- RETIRER [E] 'statusIcons garde les entrees : 2/3 et Gele relus de StatusReadout' — texte affiché, relu sans transformation
- RETIRER [E] 'statusIcons : trois ou moins, rien de cache' — présence d'icônes
- RETIRER [E] 'la pile du heros' — positions
- RETIRER [E] 'les languettes du heros contre ses flancs, et le +N a la quatrieme place' — positions
- RETIRER [E] 'les medaillons de part et d autre, puis en alternant vers le haut' — positions
Garde : rien.

### `test/unit/pack_rules_test.dart` — 11 tests, garder 11, retirer 0, fusionner 0 -> 0
Garder tout : l'aura de meute et ses dégâts effectifs, le rôle, chaque écrivain qui relance la meute, le second chef de meute.

### `test/unit/passive_absent_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garder tout : un passif absent n'applique rien.

### `test/unit/passive_availability_test.dart` — 11 tests, garder 11, retirer 0, fusionner 0 -> 0
Garder tout : le point d'accès unique aux passifs (classe, partage, tri par rang puis id qui fixe le passif coché d'office, catalogue non réordonné, O5 sans lot) ; le premier tri le cite comme garde de l'accès aux passifs.

### `test/unit/passive_card_texts_test.dart` — 7 tests, garder 3, retirer 4, fusionner 0 -> 0
- RETIRER [E] 'passiveTriggerLabel : les onze declencheurs, en francais (B157)' — table de libellés fixes, visible à l'écran de sélection
- RETIRER [E] 'passiveTriggerLabel : les onze declencheurs, en anglais' — même table en anglais
- RETIRER [E] 'heroSelectPickHint : le mot choisit la phrase' — teste le contenu des ARB
- RETIRER [D] 'la ligne de Maitrise : la Regeneration du Paladin a 1 point, 2 -> 3 Armure' — les nombres sont couverts par `test/unit/passive_data_test.dart` : 'Regeneration d Armure a 1 point : 2 -> 3' ; le reste est du libellé fixe
Garde : le choix de la ligne de Maîtrise par règle (flèche, « au départ » à 0 point, rien sans bloc), pickCountWord.

### `test/unit/passive_data_test.dart` — 40 tests, garder 20, retirer 9, fusionner 11 -> 5
- RETIRER [L] 'icon : lu' — recopie du champ ; le refus reste
- RETIRER [L] 'mastery.unit_en et unit_fr : lues' — recopie ; le refus reste
- RETIRER [L] 'une classe : lue' — recopie ; les refus restent
- RETIRER [D] 'absent : null' — couvert par `test/unit/passive_data_test.dart` : 'a 0 point, base == mastered ; sans mastery, null' et 'sans mastery : le passif tel quel'
- RETIRER [L] 'lu' — recopie champ par champ du bloc mastery
- RETIRER [L] 'lus quand ils sont declares' — recopie de duration, threshold, draw, displayOrder
- RETIRER [L] 'le declencheur onDamagingCardPlayed se lit' — recopie d'une énumération ; le déclencheur est gardé par `passive_triggers_test`
- RETIRER [D] 'les trois parametres que la Maitrise peut viser sont declares' — couvert par `test/unit/passive_data_test.dart` : 'un field inconnu est refuse' (refus de draw) et par les trois tests qui montent value, duration, threshold
- RETIRER [L] 'lu dans le bloc mastery ; absent, aucun plancher' — recopie ; le plancher effectif est gardé par 'withMastery ne descend jamais sous le plancher'
- FUSIONNER [F] 'withMastery garde l icone et l unite', 'la Maitrise garde classes et feeds', 'le reste du passif est conserve' -> 1 — même règle (withMastery conserve le reste du passif), trois listes de champs
- FUSIONNER [F] 'absente : refusee, nommee', 'vide ou de deux classes : refusee' -> 1 — même refus sur classes
- FUSIONNER [F] 'feeds absente, vide ou non textuelle est refusee', 'une entree hors des cinq formes est refusee, nommee' -> 1 — même refus sur feeds
- FUSIONNER [F] 'une description sans {amount} est refusee', 'une description absente est refusee' -> 1 — même refus sur la description de Maîtrise
- FUSIONNER [F] 'refuse un plancher sur un perPoint qui n est pas negatif', 'refuse un plancher au-dessus de la valeur de base du parametre' -> 1 — même refus sur floor
Garde : les refus (icône, unité, field inconnu, perPoint nul), les cinq formes de feeds acceptées, masteryValues sur value, threshold et duration, withMastery (hausse, baisse, 0 point, sans mastery, durée, seuil, plancher), describeMastery et l'écart effectif, les défauts du lot B.

### `test/unit/passive_triggers_test.dart` — 12 tests, garder 9, retirer 0, fusionner 3 -> 1
- FUSIONNER [F] 'onAttackPlayed atteint le passif', 'onSkillPlayed atteint le passif', 'onCardPlayed reste servi, quel que soit le type' -> 1 — même schéma, seul le déclencheur change
Garde : le type qui ne déclenche pas celui d'un autre, onDamagingCardPlayed (simple, de groupe, sans dégâts), onEnemyKilled, onDamageTaken sur l'Armure encaissée, les compteurs de tour et de combat.

### `test/unit/passives_berserker_test.dart` — 12 tests, garder 10, retirer 2, fusionner 0 -> 0
- RETIRER [V] 'le Berserker propose Rage, Soif de Sang puis Frenesie, ses trois passifs pourvus d un lot (O5)' — liste et ordre livrés ; la règle O5 et le tri sont gardés par `passive_availability_test`
- RETIRER [O] 'berserker_armor n existe plus, ni en donnee ni en strategie' — garde l'absence d'une fonctionnalité retirée ; aucun chemin ne la recrée
Garde : Rage (plancher, tranches, temporaire, séparée de la Forme Démoniaque), Soif de Sang (armement, montée, soin borné aux dégâts), Frénésie (Puissance et pioche, deux ennemis abattus).

### `test/unit/passives_mage_test.dart` — 29 tests, garder 24, retirer 5, fusionner 0 -> 0
- RETIRER [V] 'le Mage propose Canalisation, Marque du Mage puis Flux de Mana, ses trois passifs pourvus d un lot (O5)' — liste livree figee ; la regle generale est gardee par `test/unit/referential_integrity_test.dart` : 'un passif est disponible pour sa classe si et seulement si il a un lot'
- RETIRER [V] 'mana_flux.json porte son plancher, 2' — valeur du JSON relue
- RETIRER [V] 'channeling.json : une banque de mana du Mage, plafond 3 + 1 par point de Maitrise' — valeurs du JSON relues
- RETIRER [V] 'mage_mark.json pose 2 Vulnerable pendant 2 tours, sur la carte de degats' — valeurs du JSON relues
- RETIRER [V] 'les neuf passifs sont livres, et spell_armor n y est plus' — inventaire livre fige
Garde : le comportement des trois passifs du Mage en combat (plancher, banque, marque, Maitrise).

### `test/unit/passives_paladin_test.dart` — 12 tests, garder 10, retirer 2, fusionner 0 -> 0
- RETIRER [V] 'le Paladin propose la Regeneration d Armure, Ferveur puis Benediction, ses trois passifs pourvus d un lot (O5)' — liste livree figee, regle gardee par referential_integrity_test
- RETIRER [V] 'blessing.json porte sa tranche, 5, et sa Maitrise sur la valeur' — valeurs du JSON relues
Garde : le comportement des passifs du Paladin en combat.

### `test/unit/phase_rules_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
Garde : les regles de phase des ennemis.

### `test/unit/probabilities_test.dart` — 8 tests, garder 1, retirer 2, fusionner 5 -> 2
- RETIRER [O] 'calculateRelicProbabilities with luck = 0' — teste une copie locale de la formule, pas celle de `lib/` (`probabilities_dialog.dart`, controleurs)
- RETIRER [O] 'calculateRelicProbabilities with luck = 10' — meme copie locale
- FUSIONNER [F] 'LevelUpRewardService.rollRarity matches expected weights for luck = 0 (isLevelReward = false)', 'LevelUpRewardService.rollRarity matches expected weights for luck = 5 (isLevelReward = false)', 'LevelUpRewardService.rollRarity matches expected weights for luck = 0 (isLevelReward = true)' -> 1 — meme calcul, trois points de la table
- FUSIONNER [F] 'a Chance 0 : 2 / 6 / 16 / 24 / 52, de la legendaire a la commune', 'a Chance 5 : 4,5 / 13,5 / 31 / 44 / 7' -> 1 — meme cascade, deux points
Garde : les poids de rarete selon la Chance, et la cascade tronquee a Chance 20.

### `test/unit/real_bundle_load_test.dart` — 8 tests, garder 4, retirer 4, fusionner 0 -> 0
- RETIRER [D] 'les invocations du vrai registre : l alpha invoque le Rat livre, deux au plus, le Necromancien le Squelette livre, un au plus ; un id inconnu et un invoque qui invoque leves ensemble' — couvert par `test/unit/summon_test.dart` : 'resolveSummons : un id inconnu et un invoque qui invoque, leves ensemble' (le reste : valeurs livrees)
- RETIRER [D] 'la courbe d XP livree est celle de A27, prolongee sur la recompense' — couvert par `test/unit/xp_curve_data_test.dart` : 'la table d XP au-dela de l acte 15 suit la recompense : 115 a l acte 1 et 3 551 a l acte 16'
- RETIRER [V] 'le registre reel charge les trois charges aux valeurs de D84 a D86' — valeurs du JSON relues
- RETIRER [V] 'le registre reel charge les dix-huit sortes d effect_icons.json' — compte livre fige
- ? 'le manifeste declare les 162 fichiers d entite, par categorie' — compte fige, mais seul canari du vrai bundle declare
- ? 'le registre se charge entierement depuis le vrai bundle' — comptes et valeurs de signatures figes, mais seul chargement complet du vrai bundle
- ? 'les regles des rencontres se chargent, un acte d ouverture par tier livre' — rewardAt(1) = 28 est une valeur figee
Garde : le vrai bundle se charge, ses entites et images sont declarees.

### `test/unit/referential_integrity_test.dart` — 35 tests, garder 30, retirer 3, fusionner 2 -> 1
- RETIRER [V] 'chaque passif livre porte l icone de B156' — valeur livree figee
- RETIRER [V] 'chaque passif livre porte son unite (spec §7.2)' — valeurs livrees figees
- RETIRER [V] 'les feeds livres sont ceux de spec §3.3' — liste livree figee
- FUSIONNER [F] 'les sept sprites du tier 2 : la regle stricte, sans tolerance (spec 4.8)', 'les huit sprites du tier 3 : la regle stricte et leur canevas' -> 1 — meme regle sur deux tiers
- ? 'les huit sprites du tier 3 : la regle stricte et leur canevas' — la partie canevas fige des tailles
Garde : les references croisees entre entites (passifs, lots, classes, ennemis, runes, sprites).

### `test/unit/relic_exchange_test.dart` — 7 tests, garder 4, retirer 0, fusionner 3 -> 1
- FUSIONNER [F] 'increase_combat_card_drops s applique, s additionne et se retire', 'increase_elite_card_chance s applique, s additionne et se retire', 'increase_boss_rune_sharpens s applique, s additionne et se retire' -> 1 — meme contrat sur trois effets
Garde : les noeuds d echange de relique a l acte 5n et la symetrie appliquer / retirer des effets.

### `test/unit/reward_controller_test.dart` — 33 tests, garder 31, retirer 2, fusionner 0 -> 0
- RETIRER [D] 'le boss XP ne donne plus de carte : sa victoire attend la collecte pour monter une rune, et rien ne monte hors de lui' — couvert par ce fichier : 'une carte en combat, une ou deux en elite, aucune au boss', 'sans rune qui puisse monter, rien ne monte, et la liste vide le dit', 'hors du boss XP, aucune rune ne monte'
- RETIRER [D] 'un invoque ne rapporte rien' — couvert par `test/unit/summon_test.dart` : 'l invoque prend le m de son invocateur' (le 0 vient du fixture)
Garde : or, XP, reliques, cartes et runes de fin de combat selon le noeud.

### `test/unit/run_controller_test.dart` — 23 tests, garder 13, retirer 3, fusionner 7 -> 2
- RETIRER [D] 'RunState constructor sets default bonusShopCards to 0 in inventory' — couvert par `test/unit/inventory_controller_test.dart` : 'Initial gold is 50 from startNewRun'
- RETIRER [D] 'buyShopExpansion increments bonusShopCards correctly in inventory' — couvert par `test/unit/inventory_controller_test.dart` : 'buyShopExpansion increments bonusShopCards correctly'
- RETIRER [D] 'vaut 5 au démarrage d'une run' — couvert par `test/unit/relic_exchange_test.dart` : 'increase_cards_per_turn s'applique et se retire symétriquement'
- FUSIONNER [F] 'refuse une rune a son plafond, sans rien toucher', 'refuse faute d or, sans rien toucher', 'refuse une rune que la carte ne porte pas, sans rien toucher', 'refuse une rune absente du registre, sans rien toucher' -> 1 — quatre refus de sharpenRune
- FUSIONNER [F] 'refuse une rune recue hors wellOptions, sans rien toucher', 'refuse faute d or, sans rien toucher', 'refuse une rune donnee que la carte ne porte pas, sans rien toucher' -> 1 — trois refus de exchangeRune
Garde : reliques, affutage et echange de rune, noeud resolu et sauvegarde, passage d acte.

### `test/unit/run_state_persistence_test.dart` — 9 tests, garder 4, retirer 0, fusionner 5 -> 1
- FUSIONNER [F] 'cardsPerTurn round-trip et vaut 5 sur une sauvegarde antérieure', 'maxHandSize round-trip et vaut la main de depart quand la cle manque', 'extraCombatCards et eliteCardChanceBonus round-trip et valent 0 quand la cle manque', 'extraBossRuneSharpens round-trip et vaut 0 quand la cle manque', 'runeCapBonus round-trip et vaut vide quand la cle manque' -> 1 — meme aller-retour avec defaut, champ par champ
Garde : l aller-retour de RunState, passif absent signale.

### `test/unit/rune_eligibility_test.dart` — 19 tests, garder 16, retirer 0, fusionner 3 -> 1
- FUSIONNER [F] 'une rune portee sous son plafond ne se repropose pas', 'une rune sans plafond portee ne se repropose pas', 'une carte deja au-dela du plafond ne se voit pas reproposer la rune' -> 1 — meme regle, trois cas
Garde : quelles runes une carte peut recevoir selon son type, sa rarete et ses runes.

### `test/unit/rune_ids_in_code_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde : les ids de rune cites par le code existent.

### `test/unit/rune_resolution_test.dart` — 34 tests, garder 30, retirer 0, fusionner 4 -> 1
- FUSIONNER [F] 'Tranchant 1 sur une Frappe commune : +1', 'Tranchant 2 sur une Frappe legendaire : +4', 'Endurci 1 sur une Defense : +1', 'Endurci 1 sur un Mur de Fer : +2' -> 1 — meme bonus de rune par rarete, quatre points
- ? 'Trait de Glace pose 2 Gel : 2/3, non gele' — sans rune, relit une valeur livree
Garde : l effet de chaque rune sur la resolution d une carte.

### `test/unit/save_catalog_lookups_test.dart` — 9 tests, garder 2, retirer 1, fusionner 6 -> 1
- RETIRER [D] 'two items with the same fields are equal' — couvert par `test/unit/run_state_persistence_test.dart` : 'leaves activePassive null and reports a missing passive'
- FUSIONNER [F] 'CardData.getById finds an existing card', 'CardData.getById returns null for an unknown id', 'RelicData.getById finds an existing relic', 'RelicData.getById returns null for an unknown id', 'PassiveData.getById finds an existing passive', 'PassiveData.getById returns null for an unknown id' -> 1 — meme recherche sur trois catalogues
Garde : la relecture d une sauvegarde contre les catalogues.

### `test/unit/save_migrations_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garde : les migrations de schema de sauvegarde.

### `test/unit/save_service_test.dart` — 23 tests, garder 23, retirer 0, fusionner 0 -> 0
Garde : ecriture, lecture, version et refus de la sauvegarde.

### `test/unit/scale_with_test.dart` — 18 tests, garder 15, retirer 1, fusionner 2 -> 1
- RETIRER [D] 'scaleWith se lit : source, ratio, statusId' — couvert par ce fichier : 'toJson ecrit scaleWith, et l aller-retour le garde'
- FUSIONNER [F] 'ratio 0,3 est refuse ; 0,2, 0,1, 1 et 1,5 sont acceptes', 'ratio nul ou negatif est refuse' -> 1 — meme regle de schema sur ratio
Garde : le calcul de scaleWith et ses refus de schema.

### `test/unit/shop_controller_test.dart` — 29 tests, garder 28, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'la boutique ne pose une premiere rune qu eligible a la carte' — couvert par ce fichier : 'une pre-forgee ne porte que des runes eligibles a ses runes deja tirees, jamais au-dela d un plafond (spec P-43 E1, A12)'
- ? 'une Concentration pre-forgee porte au plus une rune, Veloce' — proche du precedent, mais cas de carte particulier
Garde : prix, stock, achats et cartes pre-forgees de la boutique.

### `test/unit/signature_data_test.dart` — 14 tests, garder 7, retirer 1, fusionner 6 -> 2
- RETIRER [L] 'une signature valide se lit entiere' — lecture triviale du JSON
- FUSIONNER [F] 'cooldown absent est refuse', 'cooldown 0 est refuse', 'cooldown negatif est refuse' -> 1 — meme regle de schema
- FUSIONNER [F] 'rarity est refusee, nommee', 'isExhaust est refuse, nomme', 'category est refusee, nommee' -> 1 — meme regle, champs interdits
Garde : les refus de schema d une signature.

### `test/unit/signature_evolution_data_test.dart` — 18 tests, garder 16, retirer 2, fusionner 0 -> 0
- RETIRER [L] 'une evolution complete se lit' — lecture triviale
- RETIRER [V] 'les six pools sont ceux de spec 3.7 : trois mineures, quatre majeures (Q6)' — contenu livre fige
- ? 'haste porte dans ses cinq pools la meme icone, la meme couleur, le meme texte ; les exclusions sont declarees des deux cotes' — coherence utile, mais sur une evolution livree
Garde : les refus de schema des evolutions de signature.

### `test/unit/signature_evolution_rules_test.dart` — 18 tests, garder 18, retirer 0, fusionner 0 -> 0
Garde : les regles d evolution des signatures (tirage, exclusions, application).

### `test/unit/signature_instance_test.dart` — 18 tests, garder 16, retirer 2, fusionner 0 -> 0
- RETIRER [L] 'cost et cooldown rendent la donnee' — lecture triviale
- RETIRER [L] 'asCard reprend id, noms, descriptions, type, cible, cout, animation, sfx et effets' — recopie de champs
Garde : recharge, evolutions et conversion en carte jouable des signatures.

### `test/unit/signature_state_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : l etat des signatures en combat.

### `test/unit/silhouette_layers_test.dart` — 3 tests, garder 0, retirer 3, fusionner 0 -> 0
- RETIRER [E] 'les sept couches dans l ordre de B127' — ordre de rendu
- RETIRER [E] 'sans canal, l ombre puis la creature ; chaque canal a sa place' — ordre de rendu
- RETIRER [E] 'le rayon garde ses px ref a toute echelle (A24)' — taille a l ecran
Garde : rien.

### `test/unit/sprite_metrics_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
- ? 'la boite, les pieds, le haut, les etendues et la hauteur' — mesure d image ou placement a l ecran
- ? 'le sol reste H - 12 meme quand une arme descend plus bas' — idem
Garde : les mesures de sprite et le masque de clic (EntityZone).

### `test/unit/starter_draft_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garde : le draft de depart.

### `test/unit/stat_gain_single_passage_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
Garde : un gain de stat ne passe qu une fois par les regles.

### `test/unit/stat_gains_characterization_test.dart` — 17 tests, garder 12, retirer 5, fusionner 0 -> 0
- RETIRER [D] 'carte' — couvert par `test/unit/scale_with_test.dart` : 'l Armure d un effet precedent compte pour le suivant'
- RETIRER [D] 'relique gain_armor' — couvert par `test/unit/run_controller_test.dart` : 'Relic system: addRelic, startOfRun effect, trigger application and stacking'
- RETIRER [D] 'gain_armor en debut de tour' — couvert par `test/unit/trait_system_test.dart` : 'le declencheur suit la donnee : gain_armor sur une carte jouee'
- RETIRER [D] 'gain_armor en fin de tour' — couvert par `test/unit/trait_system_test.dart` : 'un passif qui declare mastery en tire son parametre augmente'
- RETIRER [D] 'rune eco' — couvert par `test/unit/rune_resolution_test.dart` : 'Econome rend un mana'
Garde : chaque autre source de gain de stat passe par les regles.

### `test/unit/stat_gains_test.dart` — 4 tests, garder 4, retirer 0, fusionner 0 -> 0
Garde : le calcul des gains de stat.

### `test/unit/stat_rule_conversion_test.dart` — 13 tests, garder 12, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'startNewRun porte les regles de la classe' — couvert par ce fichier : 'un gain de carte du heros les traverse'
Garde : les conversions de stat (Armure en Puissance, etc.) en combat.

### `test/unit/stat_rule_label_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde : le texte choisi par la regle (garde intact au premier tri).

### `test/unit/stat_rule_test.dart` — 19 tests, garder 13, retirer 3, fusionner 3 -> 1
- RETIRER [L] 'lit la conversion de l armure en Puissance temporaire' — lecture triviale
- RETIRER [L] 'lu a 0,5' — lecture triviale
- RETIRER [L] 'les deux sont lus quand ils sont declares' — lecture triviale
- FUSIONNER [F] 'a 0,5 : 1 donne 1, 5 donne 3, 6 donne 3', 'a 1 : le montant lui-meme', 'a 0,1 : 30 donne 3, et non 4' -> 1 — meme arrondi, trois ratios
Garde : l arrondi des conversions et les refus de schema.

### `test/unit/stat_rule_vocabulary_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
- ? 'toString rend le vocabulaire du fichier, pas les noms d enum' — texte du menu de debug
- ? 'toString porte le ratio quand il differe de 1' — idem
Garde : le vocabulaire fichier se relit par fromJson.

### `test/unit/status_family_test.dart` — 10 tests, garder 10, retirer 0, fusionner 0 -> 0
Garde : la famille de chaque statut et ses regles.

### `test/unit/status_readout_test.dart` — 25 tests, garder 23, retirer 2, fusionner 0 -> 0
- RETIRER [E] 'les emojis : 💎 pour la Source de Mana, 💖 pour la Source de Vie' — icone affichee
- RETIRER [E] 'toneColor : le vert des bonus pour un trait, l or pour le butin' — couleur
- ? 'toute autre charge et toute alteration sont rouges, tout bonus vert' — regle de ton, mais assertions de couleur
- ? 'les bonus a gauche ; a droite les alterations puis les charges' — ordre visible (precedent C du premier tri)
Garde : ce que la lecture des statuts dit (valeurs, durees, seuils, lignes d aide).

### `test/unit/status_source_test.dart` — 13 tests, garder 13, retirer 0, fusionner 0 -> 0
Garde : la source de chaque statut.

### `test/unit/summon_test.dart` — 22 tests, garder 22, retirer 0, fusionner 0 -> 0
Garde : les invocations et leurs invariants.

### `test/unit/sync_assets_test.dart` — 6 tests, garder 6, retirer 0, fusionner 0 -> 0
Garde : la regeneration de la section assets du pubspec.

### `test/unit/tier_marks_test.dart` — 5 tests, garder 4, retirer 1, fusionner 0 -> 0
- RETIRER [V] 'les cinq marques livrees, aux tailles de la spec' — tailles d image figees ; leur presence est gardee par `test/unit/real_bundle_load_test.dart` : 'les images d entites sont declarees, pas seulement presentes'
Garde : la lecture des marques de tier depuis le manifeste et ses refus.

### `test/unit/trait_log_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
Garde : le journal des traits.

### `test/unit/trait_system_test.dart` — 9 tests, garder 9, retirer 0, fusionner 0 -> 0
Garde : les declencheurs des traits et la Maitrise.

### `test/unit/tranche_2_cards_test.dart` — 7 tests, garder 5, retirer 2, fusionner 0 -> 0
- RETIRER [V] 'Riposte : 3 degats et 5 Armure' — valeurs livrees, aussi figees par card_catalog_test
- RETIRER [V] 'Cataclysme : 8 a chaque ennemi, plus la Puissance du Mage' — idem
- ? 'Jugement : 5 a chaque ennemi, 6 Armure une seule fois' — garde la regle de l Armure une seule fois
Garde : les calculs des cartes (coups multiples, bonus par carte jouee, mana differe).

### `test/unit/tranche_3_cards_test.dart` — 10 tests, garder 6, retirer 4, fusionner 0 -> 0
- RETIRER [V] 'Moulinet : 7 a chaque ennemi vivant, plus la Puissance du Berserker' — valeurs livrees, figees par card_catalog_test
- RETIRER [V] 'Coup de grace : 10 a chaque ennemi vivant, plus la Puissance du Berserker' — idem
- RETIRER [V] 'Edit : 2 Faiblesse pendant 2 tours a chaque ennemi' — idem
- RETIRER [V] 'Priere : Source de Vie 2 pendant 3 tours sur le heros' — idem
Garde : les calculs des cartes (PV manquants, Vulnerable, coups multiples, pioche, invocation).

### `test/unit/xp_curve_data_test.dart` — 5 tests, garder 5, retirer 0, fusionner 0 -> 0
Garde : la table d XP et ses refus.

### `test/unit/xp_scaling_test.dart` — 8 tests, garder 8, retirer 0, fusionner 0 -> 0
Garde : le calcul de l XP par acte.

### `test/widget/content_editor/color_field_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde : les conversions couleur <-> JSON (garde au premier tri).

### `test/widget/content_editor/document_form_test.dart` — 9 tests, garder 8, retirer 1, fusionner 0 -> 0
- RETIRER [D] 'Ajouter clone l element modele d une liste' — couvert par `test/widget/content_editor_screen_test.dart` : 'ajouter un effet a une carte l ecrit'
- ? 'une cle inconnue du gabarit a son champ' — en partie couvert par `test/widget/content_editor_screen_test.dart` : 'une cle inconnue du gabarit a son champ et survit a Ecrire'
Garde : ce que le formulaire fait au document (garde au premier tri).

### `test/widget/content_editor_screen_test.dart` — 27 tests, garder 27, retirer 0, fusionner 0 -> 0
- ? 'une classe creee apres « aucune » n a ni iconPath ni icone deposee' — le calcul est garde par `test/unit/content_editor/class_recipe_test.dart` : 'sans icone, la classe ne porte pas iconPath' et `entity_writer_test.dart` ; reste le cablage du bouton
Garde : ce que l editeur ecrit ou refuse d ecrire sur disque (garde au premier tri).

### `test/widget/debug_drawer_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : la derniere cible de Puissance ne peut pas etre retiree.

### `test/widget/deck_screen_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : le cablage du plafond de rune releve dans la fusion (restaure apres verification).

### `test/widget/draft_screen_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde : Transcendance au draft selon le plafond (restaure apres verification).

### `test/widget/event_screen_test.dart` — 3 tests, garder 3, retirer 0, fusionner 0 -> 0
- ? 'il affute la rune choisie, sans or, contre 10 % des PV max' — le calcul est garde par `test/unit/event_controller_test.dart` : 'confier une rune perd 10 % des PV max, arrondis, et monte la paire choisie, sans or' ; reste le cablage isFree, restaure expres
Garde : le retour systeme resout le noeud une seule fois, et le cablage du Remouleur.

### `test/widget/forge_fusion_screen_test.dart` — 2 tests, garder 2, retirer 0, fusionner 0 -> 0
Garde : le retour systeme du Puits (restaure apres verification).

### `test/widget/home_screen_save_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : une sauvegarde plus recente est expliquee et conservee.

### `test/widget/rest_card_selection_screen_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : une rune plafonnee s ouvre sur Niveau 1 -> 2 sous un plafond releve, avec et sans or.

### `test/widget/rest_screen_test.dart` — 7 tests, garder 7, retirer 0, fusionner 0 -> 0
Garde : le soin de 30 % borne aux PV max (calcul qui vit dans l ecran), AFFUTER sous plafond releve, le retour systeme.

### `test/widget/sharpen_rune_dialog_test.dart` — 1 test, garder 1, retirer 0, fusionner 0 -> 0
Garde : Niveau maximal puis Niveau 1 -> 2 sous un plafond releve.

