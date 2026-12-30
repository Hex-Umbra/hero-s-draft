# Vague 7 — `0.7.7` — le héros vainqueur : fichier de lot

> Fichier de lot de la [fiche de la vague 7](../vague_7_heros_vainqueur.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S4, S5, S7.** Écrit le 30/12/2026 sur `feat/v0.7.7-heros-vainqueur` (`e559a431`, 3 276 tests). Décisions acquises : M1 à M170 et A1 à A18 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). **La vague se fait en continu** (P12) : M171 à M179 sont au [fichier des décisions](vague_7_heros_vainqueur_decisions_continu.md).
>
> **L'invariant qui fixe l'ordre** : *tant que T4 n'est pas fusionnée, le Premier Héros reste le boss du Vide et le jeu livré se joue comme en `0.7.6`.* Seules exceptions, dès T1 : la mémoire repart à neuf à chaque victoire, et quelques infobulles sont reformulées.
>
> **Un « héritier »** est le boss qu'est devenu un héros vainqueur : Paladin oublié, Mage oubliée, Berserker oublié.

---

## 1. L'intention

Le héros qui bat le boss final prend sa place. À la run suivante, c'est lui qui attend dans le Vide : il reconnaît le joueur, lui en veut, et se transforme à son tour. L'écran des scores montre ce prix, juste après la victoire. Rien n'est ajouté aux règles du combat : même forme divine, mêmes seuils, une seule signature.

## 2. Les décisions

**T** : technique, tranchée ici, avec le filtre d'orchestration §5 qui la fonde. **P** : visible du joueur ; **D** : elle amende une décision acquise. P et D sont prises en continu, avec leur numéro M.

| # | Question | Cl. | Choix — raison |
|:---|:---|:---:|:---|
| H1 | Où vit un héritier ? | T | **Un dossier d'ennemi par classe** : `paladin_oublie`, `mage_oubliee`, `berserker_oublie`. Chacun est un boss du Vide (`"boss": "void"`) et déclare sa classe par une clé neuve, `heirOf`. Nom, tête, intentions, mots : dans son fichier. Rien ne lit la classe du joueur pour les choisir ; `byHeroClass`, qui la lit, ne sert pas ici — filtres 4 et 5 |
| H2 | Que vérifie le chargement ? | T | `heirOf` n'est admis que sur un boss du lieu de la finale et nomme une classe du jeu ; deux héritiers d'une classe sont une faute ; la finale a **exactement un boss sans `heirOf`**. La règle « un héritier par classe, ni plus ni moins » entre avec les trois fichiers (T4) : avant, elle refuserait le jeu livré — filtre 5 |
| H3 | Comment emprunter les scènes du Premier Héros ? | T | Une clé racine de `scenes.json`, **`"from": "<ennemi>"`** : tout moment absent se prend chez lui. Pas de chaîne ; un emprunt à un inconnu, à un ennemi sans scènes ou à un emprunteur est une faute. Résolu avant `sceneFaults` (`game_data_service.dart:322`). Ouvert à tout ennemi — filtre 4 |
| H4 | La transformation est moitié à l'héritier, moitié au Premier Héros. Comment la partager ? | T | **Deux moments au lieu d'un** : `transform` s'arrête à 6 155 ms, à la fin de l'éclair d'impact, et un moment neuf, **`divine`**, joue la suite. L'héritier possède `seize` et `transform`, il emprunte `divine` comme le reste. `divine` continue `transform` : il en reçoit le voile tenu et le voile blanc en cours (T1). Un seul mécanisme d'emprunt (H3), aucune image d'un dossier nommée depuis un autre — filtres 4 et 8 |
| H5 | Le poids | T | Mesuré le 30/12 en recoupant les fichiers livrés à 6 155 ms : `seize` 0,67 Mo, `transform` avant l'impact 1,90 Mo (version calme comprise), soit **2,6 Mo par classe, 7,7 Mo pour les trois**. Trois copies complètes en feraient 43,7 (14,55 Mo chacune). La partie commune pèse 2,24 Mo et reste chez le Premier Héros — filtre 2 |
| H6 | Le sprite et l'ombre de la forme divine | T | **`sprite.png` et `sprite_shadow.png` du Premier Héros sont copiés dans chaque dossier**, 0,2 Mo en tout. Même forme (M130), mais un ennemi ne nomme que les images de son dossier : `referential_integrity_test.dart:591` le garde, et l'éditeur de contenu recalcule ces chemins depuis l'id — filtre 5 |
| H7 | Qui est le boss de la run ? | D | **M171.** Fixé à la naissance de la run depuis la mémoire, et sauvegardé avec elle. Une partie de la `0.7.6` garde le Premier Héros, exception à M169 |
| H8 | D'où le lit-on ? | T | `RunState` garde la **classe** du boss final, nulle pour le Premier Héros. Une seule fonction du registre en fait un ennemi ; classe inconnue ou sans héritier : le Premier Héros. Carte, combat, plaques du portail, livre des scores et debug passent par elle. Clé absente d'une sauvegarde : nulle, sans changer la version du format — filtre 5 |
| H9 | La mémoire | P | **M172.** Chaque victoire la remet à neuf, pour le nouveau vainqueur, même classe comprise |
| H9 bis | Le boss de la run n'est pas celui que la mémoire désigne | T | Entrer dans son combat et y mourir n'écrivent rien, et il dit son premier dialogue : ce passé n'est pas le sien. **Une victoire écrit toujours** (A18) — filtre 1 |
| H9 ter | Une run lancée avant que la mémoire soit lue | T | Impossible : l'écran de démarrage, qui attend déjà les données du jeu, attend aussi `finalBossMemoryOrchestratorProvider.future`, par un seul provider « jeu prêt ». Attendre au bouton « Entrer dans l'Umbra » ouvrirait la porte à un double appui — filtre 8 |
| H10 | Comment reconnaître une mémoire de la `0.7.6` ? | T | Elle écrit toujours la clé `victories`, que la `0.7.7` n'écrit plus. Présente avec un `lastVictor` : mémoire neuve de ce vainqueur. Présente sans lui : ses défaites sont gardées. Même clé de stockage — filtre 8 |
| H11 | « Les retours suivants » | T | Ils occupent la situation `secret` : après le premier retour entendu, `FinalBossMemory.greeting` la rend déjà (`final_boss_memory.dart:34`). Aucune situation neuve — filtre 1 |
| H12 | Ce qui tombe quand les fils l'arrachent | P | **M173.** L'épée du Paladin ; le bâton et le chapeau de la Mage ; rien pour le Berserker |
| H13 | Le film, de la saisie à l'impact | P | **M174.** Celui du Premier Héros, à ses instants ; cambré dès l'arrachement ; une fissure par décharge ; le visage reste caché à genoux |
| H14 | Après l'impact | P | **M175.** La scène du Premier Héros telle quelle, éclats compris |
| H15 | « Le prix » | P | **M176.** 6,55 s, dans le décor du Vide ; un appui saute à la suite |
| H16 | « La suite » | P | **M177.** La page déchirée, un seul bouton « Accueil » |
| H17 | Où vivent l'image du héros pris et les attaches de ses fils ? | T | Dans le dossier de l'héritier de sa classe, sous un bloc `taken` d'`enemy.json` : `path` (`taken.png`, même taille que le `portrait.png` de la classe) et `threads`, sept points en fractions de l'image. Exigé avec `heirOf`, refusé sans. L'écran des scores ne connaît aucune classe — filtres 4 et 5 |
| H18 | Le déroulé des scores | T | Un calcul pur donne le temps courant (livre, prix, suite, sorti) et ce que fait un appui. L'écran ne fait que le montrer ; bouton, touche et retour du système passent par lui. **Une seule sortie, une fois** (P2) — filtre 5 |
| H19 | Les mots | D | **M178.** Amende M156 et M162 : accords, infobulles sans pronom, textes anglais |
| H20 | Où est écrit l'accord ? | T | `feminine_fr`, qui existe (`enemy_data.dart:92`), sur `mage_oubliee`. Les ARB accordent par `{gender, select, …}`, comme les intentions (`intent_texts.dart:331`) — filtre 5 |
| H21 | Le menu de debug | P | **M179.** Il choisit le boss final et rejoue les scores ; il n'écrit rien |
| H22 | Même combat, sans copier une règle | T | Les fichiers des héritiers répètent PV, seuils, appels et traits du Premier Héros. Un **test de parité** compare les fichiers entre eux, sans citer un chiffre. Un héritage entre fichiers d'ennemis serait un mécanisme neuf pour trois fichiers — filtres 7 et 8 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Test (`test/unit/`) |
|:---|:---|
| « Passer » saute le dialogue, jamais la transformation ; les scores s'ouvrent une fois | 🔒 `finale_script_test` (M137) |
| La victoire s'écrit à la mort du boss ; tombés ensemble, c'est une victoire | 🔒 `run_victory_test`, `final_boss_memory_test` (A18, M142) |
| Partir du combat, c'est l'abandonner ; mourir compte une défaite | 🔒 `final_boss_memory_test` (M138) |
| Une run de debug n'écrit rien | 🔒 `debug_run_test`, `final_boss_memory_test` (M154) |
| Les règles du combat : bouclier, étourdissement, appel, Encore et Déjà-vu | 🔒 `finale_call_test`, `finale_run_test` |
| Le choix de fin de boucle, sa sauvegarde et ses plaques | 🔒 `loop_choice_test` |
| Trois boss au sommet d'un acte de la boucle, un seul dans le Vide | `boss_map_test`, `finale_location_test` |
| Une scène fautive refuse de charger ; un ennemi sans `from` ne change pas | `enemy_scenes_test` |
| La transformation du Premier Héros, recoupée, montre les mêmes images aux mêmes instants | contrôle au pixel de T2 |

## 4. Les risques

1. **Un endroit qui prend encore « le boss du lieu »** (T1). Avec quatre boss dans le Vide, `portal_forecast.dart:40` lève (`singleWhere`), `finaleFaults` refuse le jeu (`game_data_service.dart:545`), `scores_screen.dart:104` nomme le premier venu et `encounter_system.dart:312` tire au sort. Aucun ne se voit avant T4. T1 cherche tous les lecteurs de `bossIdsOf` et les teste sur un registre à quatre boss.
2. **La mémoire lue trop tôt ou trop tard** (T1). Elle se charge au démarrage, la run la lit à sa naissance : une run née avant la fin du chargement garderait le Premier Héros, d'où H9 ter. À l'inverse, la victoire réécrit la mémoire pendant que la run gagnée se montre encore : son écran des scores doit nommer le vaincu, pas le vainqueur.
3. **La couture entre `transform` et `divine`** (T2, puis l'essai). Une image de vide entre les deux se verrait en plein éclair. Flashs réduits ou désactivés, le voile sombre tenu depuis avant l'encre et le voile blanc qui s'éteint débordent tous deux la coupe : `SceneRules` ne lit qu'une scène à la fois (`scene_rules.dart:56` et `:71`). L'enchaînement existe déjà entre `seize` et `transform` (`finale_view.dart:113`) ; les repères d'obscurité et de secousse d'après 6 155 ms passent dans `divine`, le premier à son instant 0.
4. **Les attaches des fils** (T2). Elles sont lues sur les sprites aplatis, à quelques pixels près. Un fil qui finit à côté du corps se voit pendant quatre secondes : planche des deux poses par classe, relue par l'orchestrateur avant l'export.
5. **Deux sorties des scores** (T3). Un appui pendant la bascule d'un temps à l'autre, ou « retour » et bouton ensemble, dépilerait deux écrans.

## 5. Les tâches

**Vérification de chaque tâche de code** : ses tests pendant le travail, puis le script de l'orchestrateur, qui lance `dart analyze` (propre) et la suite entière. Les tests nommés disent la règle gardée ; ni écran, ni position, ni texte, ni valeur livrée. **T1 seule touche aux ARB.** `pubspec.yaml` ne se fusionne jamais à la main : `dart run tool/sync_assets.dart` le refait.

**T1 — La base commune.** *Branche. Dépend de : rien.* **Tâche à risque.** H1 à H4, H7 à H11, H17 (la donnée), H19, H20.

Fichiers :
- la donnée : `enemy_data.dart` (`heirOf`, `taken` ; lus par `fromJson`, gardés par `EnemyData._copy`), `enemy_scenes.dart` (`from`, `divine`), `game_data_service.dart`, `game_data_registry.dart` ;
- la run : `run_controller.dart` (`RunState`, `startNewRun`, l. 475), `run_location_providers.dart`, `map_progression_manager.dart` (`_mapOf`, l. 228), `encounter_system.dart`, `portal_forecast.dart` et son appel (`portal_scene.dart:49`), `loop_choice_test.dart` (l. 555 et 582), `scores_screen.dart` (le nom du vaincu), `debug_run_tab.dart` (ce qu'il lit) ;
- la mémoire : `final_boss_memory.dart`, `final_boss_memory_controller.dart` ; le provider « jeu prêt » et `splash_screen.dart` ;
- le film : `finale_view.dart` joue `seize`, `transform`, puis `divine` si l'ennemi l'a. `scene_rules.dart`, `scene_stage.dart` : `lookAt` reçoit la scène d'avant quand le moment est `divine`, et lit ses repères d'encre et d'obscurité, décalés de sa durée. Les autres enchaînements ne changent pas ;
- les mots : `app_fr.arb`, `app_en.arb` (toutes les clés de M176 à M179) et les appels des infobulles reformulées : `status_readout.dart`, `rewind_pips.dart`, `enemy_sheet_view.dart`, `intent_tooltip.dart`, `intent_texts.dart`, `map_node_widget.dart`, `score_pages.dart`.

Attendu : le jeu livré se charge et se joue comme avant. Sur un registre d'essai à trois héritiers, un vainqueur en mémoire donne sa tête sur la carte du Vide, son combat, ses PV sur la plaque et son nom au livre.

Tests :
- 🔒 *une run née après une victoire affronte l'héritier de ce vainqueur, jusqu'à sa fin* (M112, M171) ;
- *une partie reprise garde son boss, même si la mémoire a changé entre-temps* ;
- *une partie sans boss écrit, ou d'une classe inconnue, affronte le Premier Héros* ;
- *une run lancée dès que le jeu est prêt, la mémoire lente à lire, affronte le bon boss* ;
- *mourir contre un autre boss que celui de la mémoire n'y écrit rien ; le vaincre écrit toujours ; il dit son premier dialogue* ;
- *la carte, le combat, la plaque et les scores nomment le même boss* ;
- *le livre d'une run gagnée nomme le vaincu, la mémoire déjà réécrite* ;
- 🔒 *chaque victoire rend une mémoire neuve, même gagnée par la même classe* (M169, M172) ;
- *une mémoire de la 0.7.6 avec un vainqueur donne son premier dialogue ; sans vainqueur, elle garde ses défaites* ;
- *un héritier hors de la finale, d'une classe inconnue ou en double est refusé ; deux boss sans classe aussi* ;
- *`taken` est exigé avec `heirOf` et refusé sans lui* ;
- *un moment absent se prend chez l'ennemi nommé, un moment présent reste le sien* ; *emprunter à un inconnu, à un ennemi sans scènes ou à un emprunteur est une faute* ;
- *une scène coupée en deux rend le même `lookAt` que d'un seul tenant (encre, voiles, opacité), à chaque instant et aux trois réglages* : sur une scène d'essai aux repères de la transformation livrée ; **ce test meurt avec la vague**, supprimé par T5.

**`final_boss_memory_test` se réécrit.** Les assertions 🔒 qui lisent `victories` passent à `lastVictor` et à `greeting`, la garde de M142 comprise : à égalité, le vainqueur est retenu et aucune défaite n'est comptée. « Une victoire → Le secret » devient « une victoire → premier combat » (M169, M172). La règle du propriétaire reste, seul le champ lu change.

**T2 — Les scènes, les têtes, les héros pris.** *Piste `art`. Dépend de : le format de H3, H4 et H17, écrit ici. Part avec T1, pour les images, les scripts et les planches seulement ; **aucun `scenes.json` avant d'avoir repris la branche, T1 et T4 fusionnées**.* H5, H6, H12, H13, H14.

Fichiers : `art_src/tools/creature_premier_heros_scenes.py` (la coupe), un script neuf pour les trois classes, un autre pour les têtes et les héros pris, `art_src/INDEX.md` refait par `index_art.py` ; en sortie, `assets/data/enemies/premier_heros/scenes/` et, par héritier, `scenes/`, `sprite.png`, `sprite_shadow.png`, `head.png`, `taken.png`.

Dans cet ordre, un commit chacun :
1. **Les images fixes**, que T3 et T4 attendent : `sprite.png` et `sprite_shadow.png`, copiés du Premier Héros (H6), `head.png` et `taken.png`. Première fusion, après T1. Les têtes sont les images `*_fils.png` de la [page des têtes](../../../presentations/2026-12-28_tete_du_heros_vainqueur/index.html) (M168). Les héros pris sont les `*_pris.png` de la [maquette des scores](../../../presentations/2026-12-26_ecran_scores/index.html). Chacun reçoit un script qui le refait depuis `art_src/`. Les trois dossiers neufs se déclarent avec `sync_assets.dart` ; la suite doit passer avec eux, encore sans `enemy.json`.
2. **Les scripts et les planches d'attaches**, deux poses par classe, montrées à l'orchestrateur avant tout export.
3. *Branche reprise.* **La coupe du Premier Héros** à 6 155 ms : `transform_back_3`, `transform_calm_back`, et les repères. Contrôle : chaque image décodée, avant et après, identique au pixel à chaque instant, versions ordinaire et calme.
4. **`seize` et `transform` des trois classes.** `scenes.json` : `"from": "premier_heros"` et ces deux moments ; il l'emporte sur le provisoire de T4 à la fusion.

Points lus sur les sprites, en pixels de leur toile, à confirmer sur les planches. Ordre : épaule, jambe, tête, épaule, jambe, de gauche à droite de l'image.

| Sprite | Attaches des fils | Axe ou cœur |
|:---|:---|:---|
| Paladin à genoux | (80,52) (85,185) (121,16) (163,52) (158,185) | axe 120 |
| Mage à genoux | (88,125) (95,225) (112,62, le chapeau) (142,115) (130,235) | axe 112 |
| Berserker à genoux | (55,65) (45,205) (97,30) (140,65) (145,190) | axe 100 |
| Paladin cambré | (105,64) (130,250) (147,16) (190,64) (172,245) | cœur (147,90) |
| Mage cambrée | (120,55) (146,222) (155,14) (192,55) (168,218) | cœur (155,80) |
| Berserker cambré | (100,66) (130,240) (152,22) (200,66) (178,235) | cœur (152,95) |

Les fissures n'ont **pas de calque** dans ces sprites, à la différence du Premier Héros : le script les trace, cinq brisures parties du cœur, aux couleurs des siennes.

Vérification : aucune image d'un héritier après 6 155 ms ; la version calme existe pour les mêmes instants que chez le Premier Héros ; environ 2,6 Mo par classe (H5), et tout écart de plus d'un cinquième s'explique ; une vidéo du film complet par classe, dans l'arène, au décor du Vide.

**T3 — Le prix et la suite.** *Piste `scores`. Dépend de : T1 ; les images de T2, étape 1.* H15 à H18.

Fichiers : `score_book_rules.dart` ou un calcul voisin, `scores_screen.dart`, deux widgets sous `lib/ui/widgets/scores/`.
Attendu : « Fermer le livre » ferme le livre au lieu de sortir ; le prix se joue, puis la suite ; « Accueil » sort. Toutes les valeurs sont en M176 et M177. L'image du prix est prête avant la chute du livre. Animations réduites : de la fermeture du livre à la suite, sans mouvement ni secousse. **Sans héritier pour la classe du héros** (`taken` absent), le prix ne se joue pas : le livre fermé, on passe droit à la suite ; sa phrase reste au masculin. Aucun passage ne flashe : le réglage des flashs n'a rien à y changer.
Tests : 🔒 *la suite des temps est livre, prix, suite, accueil* (M123) ; *un appui pendant le prix mène à la suite* ; *l'accueil ne s'ouvre qu'une fois, quel que soit le nombre d'appuis* ; *en animations réduites, ou sans héritier pour la classe, le livre fermé donne la suite* ; *le prix montre la classe du héros de la run, pas celle du boss vaincu*.

**T4 — Les trois ennemis et le menu de debug.** *Piste `donnee`. Dépend de : T1 ; les images de T2, étape 1.* **Sa fusion fait entrer les trois héritiers.** H1, H2, H17, H20 à H22.

Fichiers : les trois `enemy.json`, avec un `scenes.json` provisoire qui n'a que `from` ; `debug_actions.dart`, `debug_run_tab.dart` ; `game_data_service.dart` (la règle complète de H2) ; `pubspec.yaml` refait ; les listes de contenu livré : `real_bundle_load_test.dart` (l. 165, 255 et 262), `enemy_intent_test.dart:2279`, `enemy_phase_data_test.dart:767`, et toute autre que la suite signale ; `taken.path` ajouté à `asset_path_convention_test.dart`.
Chaque fichier : nom de M167 ; PV, dégâts de base, critique, traits, appel et quatre phases du Premier Héros ; trois intentions d'une seule signature, aux valeurs du Premier Héros dans son ordre, 6, 5 et 15 (M166) ; `"scene": "spell"` sur chaque intention de la Mage ; dialogues de M169 et M178 ; `feminine_fr` pour la Mage ; `taken`, ses sept points pris dans la maquette (tableau `H`, champ `p`).
Tests : *une classe sans héritier refuse de charger, un héritier sans classe aussi* ; 🔒 *un héritier a le combat du Premier Héros, à ses intentions près* ; 🔒 *un héritier n'annonce qu'une signature, celle de sa classe, aux coups du Premier Héros* (M166) ; *choisir le boss final au menu change la carte et le combat, et n'écrit pas la mémoire*.

**T5 — L'assemblage.** *Branche. Dépend de : T2, T3, T4 fusionnées.*

Fichiers : les `scenes.json` de T2 à la place des provisoires ; `pubspec.yaml` refait ; `real_bundle_load_test.dart` (l. 298, les dossiers `scenes/`) ; le test de coupe de T1, supprimé.
Attendu : les trois transformations se jouent. Entre la fusion de T4 et celle-ci, un héritier n'a pas de saisie à lui : il emprunte celle du Premier Héros.
Test : *chaque héritier livré a sa saisie et sa transformation, et emprunte le reste*.

**T6 — Le cahier, puis l'essai unique.** *Branche. Dépend de : le cahier, T4 ; l'essai, T5 et la revue d'ensemble.* P10, P13, P14.

Le cahier s'écrit avant l'essai : `docs/superpowers/reports/2026-12-30-biomes-vague-7-tests-manuels.md`. Ses chiffres se vérifient dans le code. À y mettre au moins : les trois héritiers par le menu, ouverture, cinq dialogues, combat, défaite ; une vraie succession sans debug, puis la même classe deux fois ; quitter l'app pendant l'agonie du boss ; les flashs aux trois positions et les animations réduites ; le haut du bâton et la pointe du chapeau de la Mage sous la bande d'encre (M174) ; double appui à chaque temps des scores ; fenêtre étroite ; l'anglais ; le poids du build web, avant et après.

### Le plan de délégation (P17)

**Jusqu'à 3 agents en même temps, au moment 2.** Aucune règle de combat ne change.

| Moment | Tâches en même temps | Agents | Ce qu'elles attendent | Pourquoi elles sont indépendantes |
|:---|:---|:---:|:---|:---|
| 0 | Relecture du lot par un vérificateur neuf | 1 | le lot | lecture seule |
| 1 | T1 · T2 (images fixes, scripts, planches) | 2 | la relecture | T1 écrit `lib/` et `test/` ; T2 écrit `art_src/` et des images neuves, dans son worktree, sans aucun `scenes.json` |
| 2 | T3 · T4 · suite des scripts et planches de T2 | 3 | T1 relue et commitée, puis T2, étape 1, fusionnée | T3 n'écrit que l'écran des scores ; T4, trois dossiers, le debug et les listes de contenu ; T2, `art_src/`. Les ARB sont complets depuis T1 |
| 3 | Export des scènes de T2 · cahier de T6 | 2 | T4 fusionnée, puis T3 ; T2 a repris la branche | l'un écrit les dossiers `scenes/`, l'autre un document |
| 3 bis | Fusion des scènes de T2, puis T5 | 1 | l'export de T2 | elle réunit tout |
| 4 | Revue d'ensemble | 1 | T5 | lecture seule |
| 5 | Corrections, puis l'essai unique (T6) | 1 | le moment 4 | le jeu ne se lance qu'une fois |

Trois pistes, `art`, `scores` et `donnee`, chacune dans `.claude/worktrees/vague-7-<piste>`, sur `piste/vague-7-<piste>` (P16). **Ordre des fusions, fixé, une à la fois** : T2 étape 1, T4, T3, puis les scènes de T2, dont les `scenes.json` l'emportent sur les provisoires. Un seul agent à la fois lance la suite entière.

## 6. Les options écartées

- **Un seul ennemi, `byHeroClass` par vainqueur** : ce bloc lit la classe du joueur, pas celle du vainqueur, et ne porte ni nom ni intentions.
- **Nommer dans `scenes.json` une image d'un autre dossier** : une seconde façon d'emprunter, à côté de `from`, que la coupe en deux moments rend inutile.
- **Copier toutes les scènes** : 36 Mo de plus au téléchargement, pour des images identiques.
- **Lire la mémoire à l'entrée du Vide plutôt qu'à la naissance de la run** : le boss annoncé pourrait changer en cours de partie.
- **Un héritage entre fichiers d'ennemis** (`"like": "premier_heros"`) : un mécanisme de plus pour trois fichiers qu'un test de parité tient ensemble.
- **Garder un compteur de victoires** : plus rien ne le lit ; l'historique des runs (vague 8) comptera les siennes.
- **Un calque de fissures ajouté à la main dans six fichiers** : le tracé par le code se corrige en une ligne.
