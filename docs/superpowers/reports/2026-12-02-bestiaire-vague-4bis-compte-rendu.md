# Vague 4 bis — `0.6.4` — la sélection du héros — compte rendu

**Branche** : `feat/v0.6.4-bestiaire-tier-1` (la même que la vague 4) · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B146 à B163, §1.14, §1.15) · **Spec** : [sélection du héros](../specs/2026-12-02-p05-selection-du-heros-design.md) ([vérifications](../specs/2026-12-02-p05-selection-du-heros-design-verifications.md)) · **Plan** : [un seul](../plans/2026-12-02-p05-selection-du-heros.md) ([vérifications](../plans/2026-12-02-p05-selection-du-heros-verifications.md)) · **Questions du propriétaire** : [maquettes](../../presentations/2026-12-02_vague_4bis_questions_p/index.html)

*Ce compte rendu a été ouvert le 02/12, à la fin de l'implémentation du plan. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantiers/chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

**Le principe** : un seul écran pour commencer une partie. À gauche la liste des classes, au centre la fiche du héros, à droite le deck. La fiche montre le sprite de combat en pied, les statistiques en petites cartes, les passifs en trois cartes côte à côte et les signatures en tableau. Le deck se compose sur place. L'écran du choix de la classe et celui de la constitution du deck sont retirés. Le tutoriel garde ses écrans (B153).

**À tester d'abord**, par risque ([tests manuels](2026-12-02-bestiaire-vague-4bis-tests-manuels.md)) :

1. **La colonne du deck** : prendre et rendre des cartes, les quotas et leurs avertissements, le bouton qui s'allume, l'entrée dans la partie (et une partie de debug lancée depuis l'accueil).
2. **Les fenêtres** : la fenêtre au lancement (maximisée), restaurée, puis réduite sous `k` = 0,6, où vient la page étroite.
3. **Le changement de passif et de classe** : les cartes de l'ancien lot partent, les neutres restent (B152, B155).
4. **Ce qui a été retiré** : « Changer de classe » sur l'écran de mort, le dictionnaire des cartes (ses signatures), l'écran de choix des cartes du boss (son en-tête).

**Vu dans le jeu lancé** (build web de debug, dans Edge sans tête), à cinq tailles : 1920 × 1009, 1536 × 793, 1264 × 681, 1100 × 600, et 400 × 860 au rapport 3.
- Partout : trois colonnes ou page étroite selon le seuil, aucune exception ni bande de débordement, les cinq emplacements et le bouton visibles, le sprite net.
- Le deck complet allume le bouton.
- **Rien n'a été vu sous Windows ni au doigt.** La netteté du héros se juge dans l'application Windows.

**Un défaut connu, laissé à votre décision.** Dans la colonne du deck, une carte fait 94 ou 100 px de large. Son titre, en 9 px gras, déborde donc sous le médaillon de coût à gauche et sous la coche à droite : « ORTIFICATION », « EMPART BRISÉ », « PERCÉ✓ ». Le titre le plus long, « FRÉNÉSIE SANGLANTE », mesure 108 px. L'ancien écran posait ses cartes à 140 ou 180 px.
- **Essayée puis retirée** : mettre la carte en page à 180 px, puis la réduire. Les titres tenaient, mais les valeurs des effets tombaient à environ 6 px, 4 px dans la fenêtre restaurée. Or c'est sur leur lisibilité que B154 a été choisie.
- **Les options restantes** :
  - (a) laisser ainsi : le titre est coupé, l'infobulle le donne entier ;
  - (b) réduire uniformément la carte, de la valeur que vous choisirez ;
  - (c) faire rétrécir le titre seul dans `UiCard`, un widget que le tutoriel partage (B153).

  Elles se tranchent au test, puis dans une session de correction. **Tranché au test du 02/12** : validé tel quel, option (a).

**Les arbitrages que vous verrez** :
- les dix réponses B154 à B163 ;
- les libellés neufs, « PV MAX »… (A21) ;
- l'icône d'une signature tirée de son premier effet (B163) ;
- la page étroite **sans largeur maximale**. Sur un 1080p à 150 % (`k` ≈ 0,58), elle s'étend sur 1280 px. Ses emplacements ne grandissent plus au-delà de leur taille (M14).

**Faits sans vous** : rien en autonomie `continu`. Il y a eu un arrêt, que vous avez levé (B154 à B163, et la correction de V3-1).

**Risques connus** :
- la fenêtre maximisée d'un 1080p à 125 % lisse le héros à ×0,90, à un pixel de la limite (V3-1, B158) ;
- dans la fenêtre restaurée, les titres de carte font environ 5,5 px (l'infobulle les porte) ;
- les titres ont été mesurés en Segoe UI seulement, pas en Roboto (web, Android) ;
- l'infobulle d'une carte reste ouverte tant que le pointeur ne bouge pas, et la molette ne fait pas défiler au-dessus d'une carte (vu dans Edge).

**Rejouer l'essentiel** : `flutter test test/unit/hero_selection_test.dart test/unit/hero_selection_controller_test.dart test/unit/hero_selection_layout_test.dart test/unit/passive_card_texts_test.dart` · `dart analyze` · `bash .github/scripts/verify_version.sh 0.6.4`.

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Un seul : la donnée des passifs, l'état et son contrôleur, la scène mise à l'échelle, l'écran, la page étroite, le retrait des deux écrans | 11 commits (`8d4ee8bb..8ff66c02`), écrits après le plan `95f13180` : 9 tâches, une revue par tâche, toutes approuvées sans tour de correction ; revue d'ensemble « prête avec corrections » et sa correction (`2a966ba4`, `8ff66c02`) ; la vague reprend la branche à `6c8a2657` | 2284 → **2335** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les options écartées sont dans les fichiers de vérifications de la spec et du plan.

### 2.1. La spec, et l'arrêt

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | La règle sur les fenêtres | T **visible** | Une scène de 1920 × 1024 sous l'en-tête, d'un seul facteur `k`, centrée, calée au pixel physique | 1, 8 |
| A2 | Le seuil des trois colonnes | P → **B154** | `k ≥ 0,6` (O2) | — |
| A3 | Les mesures que la maquette ne donne pas | T | Les cartes de passif à la hauteur de la plus haute, au moins 400 ; la zone de droite, la liste et l'offre du deck défilent | 1, 7 |
| A4, A5 | L'état et sa place ; ses transitions | T | `HeroSelection` pur, un `AutoDisposeNotifier` (le premier du dépôt) ; une carte se reconnaît à son `id`, les neutres gardent leur ordre de prise | 5, 1 |
| A6, A7 | La valeur avec la Maîtrise ; son unité | T (unité **visible**) | `PassiveData.masteryValues` ; `mastery.unit_fr` / `unit_en` en donnée | 5, 4, 6 |
| A8, A22 | La carte à Maîtrise 0 ; la règle de stat du Berserker | P → **B161**, **B162** | La phrase d'aujourd'hui ; la règle reprise | — |
| A9, A11 | Les libellés et les icônes des pastilles « quand » | T, puis **B157**, **B156** | Des clés `passiveTrigger*` neuves, les libellés des reliques intacts ; une table du code | 1, 6, 5 |
| A10 | L'icône d'un passif | T, icônes **B156** | Un champ `icon` exigé, un nom d'`effectIcons` | 4, 6 |
| A12 | Le tableau des signatures | T, l'icône **B163** | Le premier effet par `EffectKind.of` ; rien au survol | 6, 8 |
| A13 à A16 | Le deck ; ce qui part ; `isMobile` ; la tuile compacte | T | L'ordre de l'offre, le comportement d'aujourd'hui ; la liste mesurée par `grep` ; `isMobile` reste (tutoriel) ; la tuile compacte part | 1, 5 |
| A17 à A21 | Le médaillon ; l'en-tête ; le nombre de cartes d'un lot ; les commentaires ; les statistiques | T (A17, A21 **visibles**) | Lissé (×0,55) ; `PageHeader` ; `StarterDraft…lot.length` ; réécrits hors tutoriel (O1) ; de nouveaux noms | 1, 5, 6 |
| A23 | Le découpage | T | Un seul plan | 7 |
| O1 | Les commentaires du tutoriel, signalés D | T, **reclassée de D** | La vague ne touche aucun fichier de `lib/tutorial/` | 1 |
| O2 à O4 | Le seuil ; la taille du héros ; A8, A12, A22 | P | Passés en questions P (P1, P5, P8 à P10) | §5 |
| V3-1 | Le héros à 125 % | T, **arrêt** (`strict`) | ×0,90 lissé, non « ×1 net » ; corrigé sur votre accord | — |
| B154 à B163 | Les dix questions P (P1 à P10) | P | **Tranchées par vous le 02/12**, « Tout recommandé », sur maquettes | — |

### 2.2. Le plan

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1 à D4 | Le refus d'un geste ; la sorte d'une signature ; les passifs livrés en test ; l'ordre des refus | T | `toggle` rend `(selection, outcome)` ; `signatureKind` pur ; `shippedPassive` ; `icon` après `feeds` | 5, 6 |
| D5, D6 | La scène au pixel physique ; qui dessine le portrait | T | Un `Positioned` calé par `snapToPhysical`, un `FittedBox` dedans ; la scène | 1, 8 |
| D7 | La hauteur des cartes de passif | T | `EqualHeightGrid`, un objet de rendu : la plus haute, toutes rangées (A3, PO2) | 1 |
| D8 | Les widgets sans lecteur entre les Tasks 6 et 9 | T | Admis ; le dernier commit n'en garde rien | 8 |
| D9 à D13 | Le cadre pointillé ; le médaillon ; les clés ARB ; `@` en français ; la table des pastilles | T | `DashedBorder.strokeWidth` ; `Alignment(0, −0,92)` ; dans la tâche qui les lit ; dans les deux ARB ; un `switch` exhaustif | 6, 1, 5 |
| PO1 à PO3 | Le son du bouton ; A3 ; la règle d'arrondi | T | `uiTap` repris ; A3 tient ; `nearestCrispScale` partagée, le combat inchangé | reprise, 1, 5 |

### 2.3. Les décisions de SDD

| Décision | Ce qu'elle coûte si elle est fausse |
|:---|:---|
| La page étroite **sans largeur maximale**, comme §5 l'écrit (aucune) : visible, laissée à votre jugement (M14) | Une session de correction ajoute une largeur maximale centrée |
| Les emplacements de la page étroite **ne grandissent plus** (`BoxFit.scaleDown`) : un cinquième du rang, jamais plus que leur taille de scène | Vous vouliez de grands emplacements : un mot à remettre |
| Les cartes du deck mises en page à 180 et réduites, pour dégager les titres — **retirée** : les valeurs des effets tombaient à ≈ 6 px | Vous choisissez une autre option du défaut connu (§0) |

Les 26 constats mineurs reportés par les revues de tâche ont été triés par la revue d'ensemble. Six ont été corrigés : les emplacements étroits, le titre des passifs sans passif, un commentaire périmé, le curseur du bouton, le compte « 0 carte » en français et les points de suspension d'une signature. Les autres ne demandent rien avant la fusion.

## 3. Les tests manuels

Le [fichier voisin](2026-12-02-bestiaire-vague-4bis-tests-manuels.md) : 24 tests, T1 à T24, du plus risqué au moins risqué ; ils reprennent M1 à M22 et ajoutent le défaut connu (T3), la page étroite sur une fenêtre large et basse (T7) et l'interface en anglais (T22). Résultats : **24 ✅ · 0 ❌ · 0 non testé**, le 02/12, validés par le propriétaire ; le défaut connu de T3 accepté tel quel (option a : le titre coupé, l'infobulle le donne entier).

## 4. Trouvé périmé, et pour la file

- **Le tutoriel ne ressemble plus au jeu** (B153). Ses étapes 02 et 03 gardent les cartes de classe et la grille d'aujourd'hui. Une reprise sur ce nouvel écran est à mettre à la file.
- **`ClassPassiveList.isMobile`** : sa branche `false` n'a plus d'appelant (A15).
- **Les commentaires du tutoriel** nomment encore les écrans retirés (`tutorial_engine.dart:141`, `:168` ; `tutorial_fixtures.dart:67` ; `tutorial_starter_deck_widget.dart:12` ; `tutorial_class_choice_widget.dart:16-20`, `:148-152` ; `tutorial_armor_widget.dart:435`).
- **Deux fichiers retouchés hors de la carte de la spec** : `dashed_border.dart` (`strokeWidth`, D9 ; ses deux lecteurs sont inchangés) et `board_unit.dart` (`nearestCrispScale`, PO3, sans changement du combat).
- **Le titre des cartes étroites** (§0) : la question est ouverte dans `UiCard`, partagé par le tutoriel.

## 5. Les leçons

1. **Une maquette de mini-cartes ne dit pas où vont les médaillons d'une vraie carte.** La spec a repris les cartes de 94 px de la maquette, et le défaut ne s'est vu qu'au jeu lancé. Amendement proposé : quand une spec réduit un widget partagé sous sa plus petite taille d'aujourd'hui, elle le mesure sur les vraies données (le titre le plus long) avant d'être « prête ».
2. **La fenêtre Windows s'ouvre maximisée** (B86). Les trois premiers tours de la spec l'ont oublié, et la prémisse de P1 a dû être réécrite. Amendement proposé : la fiche d'un écran cite la fenêtre de lancement réelle.

## 6. Les statistiques de la session

**Mesuré le 02/12/2026 à 03:53**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (à la spec, levé le même jour par le propriétaire) · durée : 3 h 44 de bout en bout (02/12 00:09 → 03:53), dont 2 h 33 de travail de l'orchestrateur · tours de spec : 4 · tours de plan : 2
Prix lus le 02/12 sur https://platform.claude.com/docs/en/about-claude/pricing · 1 € = 1,0907 $ (BCE, 01/12/2026 ; celui du 02/12 pas encore publié) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 2 h 21 | 1 h 00 | 1 h 28 | 4 min | 2 h 33 | 7 h 26 |
| Agents — Opus / Sonnet | 8 / 0 | 4 / 0 | 8 / 14 | 1 / 3 | Opus 5.5 | 21 / 17 |
| Appels au modèle | 600 | 287 | 362 | 40 | 184 | 1 473 |
| Jetons traités, dont hors cache | 158,80 M, dont 4,47 M | 69,93 M, dont 2,06 M | 48,15 M, dont 2,61 M | 4,88 M, dont 0,39 M | 73,38 M, dont 0,73 M | 355,14 M, dont 10,26 M |
| Sortie (minimum) | 686 538 | 345 380 | 346 784 | 20 907 | 163 412 | 1 563 021 |
| Coût API — $ / € | 63,49 / 58,21 | 29,07 / 26,66 | 22,37 / 20,51 | 2,28 / 2,09 | 22,30 / 20,45 | **139,52 / 127,92** |

« Spec » compte les quatre tours, l'arrêt et les maquettes des questions P. « Implémentation » compte les neuf tâches, leurs revues, la revue d'ensemble, la vague de correction, sa revue ciblée et le contrôle à l'écran. « Fin de vague » compte la note de version, la mémoire, les tests manuels et la mesure ; celle-ci n'y entre qu'en partie, ce qui fait de la sortie un minimum. Le temps actif des étapes est cumulé : il dépasse la durée réelle.
