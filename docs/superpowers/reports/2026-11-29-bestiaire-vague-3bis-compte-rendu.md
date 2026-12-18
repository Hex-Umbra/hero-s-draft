# Vague 3 bis — `0.6.3` — la mise en scène — compte rendu

**Branche** : `feat/v0.6.3-langage-des-intentions`, la même que la vague 3 · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B94 à B127, §1.10 et §1.11) · **Spec** : [mise en scène](../specs/2026-11-29-p05-mise-en-scene-design.md) ([vérifications](../specs/2026-11-29-p05-mise-en-scene-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-11-29-p05-mise-en-scene-partie-1.md) ([vérifications](../plans/2026-11-29-p05-mise-en-scene-partie-1-verifications.md)) · partie 2 à écrire · **Questions du propriétaire** : [maquettes](../../presentations/2026-11-29_vague_3bis_questions_p/index.html)

*Ce compte rendu a été ouvert le 29/11, à la fin du plan de la partie 1. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantiers/chantier_bestiaire/README.md). La première partie de la vague, le langage des intentions, a son propre [compte rendu](2026-11-27-bestiaire-vague-3-compte-rendu.md).*

## 0. Pour le propriétaire

**Le principe** : l'écran du combat bascule d'un coup, sans interrupteur — les ennemis sur la clairière de pins, en arc autour du héros, sans cadre ; l'interface sans panneau ; la main au repos ; les deux fiches sur place ; les sprites neufs. Rien ne change à ce que les ennemis font (aucune règle de combat touchée, vérifié par commande).

**À tester d'abord**, par risque (le [cahier des tests manuels](2026-11-29-bestiaire-vague-3bis-tests-manuels.md), T1 à T46, en tient l'ordre) :

1. **L'ouverture d'un combat et l'arc** : le plateau plein dès l'entrée (un défaut trouvé au jeu lancé, corrigé), un à six ennemis, l'appui au bout d'une arme.
2. **La main** : au repos, au survol, au doigt (le premier toucher ne joue rien) ; et au doigt, un glisser lancé depuis la main au repos, qui remonte la main **et** emporte la carte — B119 dit que le premier toucher ne fait rien d'autre : **à trancher à l'œil** (T13).
3. **Les deux fiches** (ennemi, héros) et **les médaillons** : au doigt, l'appui long sur un médaillon montre son détail sans jouer la signature.
4. **L'interface** : rien ne doit voler l'appui au-dessus de l'arc ; l'orbe, le sceau et son avertissement, les piles.

**Vu dans le jeu lancé** (le build web de debug, dans Edge sans tête, 1920 × 1080) : l'arène, le Slime et sa pile, le Paladin neuf et sa barre verte, ses médaillons, l'orbe, le sceau, la main au repos puis remontée, la fiche d'un ennemi ; aucune exception, seulement les musiques absentes du build. **Rien n'a été vu sous Windows**, ni à six ennemis, ni au doigt.

**Les arbitrages que vous verrez** : A23 (la fenêtre maximisée de 1080p à ×1, nette) ; D24 et des **textes neufs du tutoriel** que vous n'avez pas encore lus — les étiquettes de l'illustration 1 (« Mana », « Signatures », « Fin de Tour », « Votre main, rangée », « Votre Héros », « Pioche », « Défausse », « Les ennemis en arc… »), « Bonus » et « Altérations » sur le schéma des languettes, et trois textes réécrits par D24 (T42) ; S7 (un médaillon joue au relâché) ; S9 (la carte focalisée garde le survol). **Faits sans vous** : rien en autonomie `continu`. Les deux arrêts ont été levés par vous (B118 à B127 ; V3-1 et V4-1).

**Risques connus** : le détail d'une signature déborde sous 400 px de haut et les icônes du haut se serrent sous 925 px — sans effet sur bureau, à reprendre avant le mobile (§4) ; le coût des filtres d'image à chaque image n'est pas mesuré.

**Rejouer l'essentiel** : `flutter test test/unit/arc_layout_test.dart test/unit/hand_geometry_test.dart test/unit/heros_draft_game_targeting_test.dart` · `dart analyze` · `bash .github/scripts/verify_version.sh 0.6.3`.

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Partie 1 — les calculs et la donnée, sans effet visible | 5 commits (`782c5b79..856a221e`), écrits après le plan `52da350d` ; la vague 3 bis s'ouvre sur `82844357` | 2124 → **2196** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |
| Partie 2 — la bascule | 17 commits (`77145f73..338fa75d`), écrits après le plan `193ab978` ; quatre tours de correction de tâche (Tasks 5, 7, 9) et une correction d'ensemble | 2196 → **2161** (59 tests de la vague 2 retirés ; 5 tests commités de plus que le plan n'en comptait) | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les options écartées sont dans les fichiers de vérifications de la spec et du plan.

### 2.1. La spec, et les deux arrêts

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 | Les couches du plateau | T | Flame dessine tout le plateau, que le voile estompe ; Flutter garde l'interface ; rappels et setters, sans état Riverpod neuf | 5 |
| A2, A3 | Les métriques ; l'ombre | T | Lues sur l'alpha au chargement, par une analyse pure ; l'ombre dans un PNG à part | 1, 5 |
| A4 à A6 | L'ancre ; l'appui ; l'ordre de dessin | T | L'ancre au sol, sursauts et mort depuis les pieds ; un masque dilaté de 4 px d'art ; la priorité par rang de profondeur | 1, 6, 5 |
| A7, A8 | L'arc ; l'échelle des ornements | T | Une fonction pure en px de référence, la hauteur dans le facteur commun `k` ; une seule échelle `s`, les ornements à 2·s | 1, 6 |
| A9 à A12 | La marque du tier ; les pastilles ; les médaillons ; la barre du héros | T | `assets/data/tier_marks/` sans JSON ; pastilles et médaillons en Flame, sous le voile (B36) ; la barre Flame des ennemis, généralisée | 1, 5, 6 |
| A13 à A16 | La fiche ; les mesures de la main ; le HUD hors 1080p ; les fonctions d'intention | T | Une seule entité ouverte, ×2 plafonné ; les mesures des diapositives 53 et 54 ; px de référence × `u`, `u = h/1080` ; déménagées dans `lib/game/systems/` | 5, 6 |
| A17, A24 à A28 | Un seul peintre de silhouette ; contour et halo ; les couches ; le cumul ; survol contre appui ; `ChargeHalo` | T | `SilhouetteFx`, le sprite de l'entité, dessinant sous et sur la créature, l'ombre comprise ; dilatation carrée par `ImageFilter.dilate` et `compose` ; canaux indépendants ; le dessiné par-dessus, sauf dans le tiroir ouvert | 1, 4, 5, 6 |
| A18, A19 | Les fonctions pures d'abord ; un interrupteur | T | Deux parties, la première sans effet visible ; aucun interrupteur | 5 |
| A20 à A22, A29 à A32 | Les statuts cachés ; l'export ; la donnée du héros ; l'état des médaillons ; deux chemins égaux ; une marque absente ; le point de lancer | T | Un panneau ouvert au survol ; `export_jeu.py` gagne deux options ; `combatSprite` et `combatShadow` obligatoires au chargement ; deux setters ; refus des chemins égaux ; `StateError` ; le point de lancer gardé, la carte couvrant les deux | 4, 5, 6, 8 |
| A23 | L'échelle d'une fenêtre maximisée de 1080p, signalée D par le rédacteur | T, **reclassée par l'orchestrateur** | L'arrondi à 10 % près : ×1 net en 1920 × 1009 — B105 maintient B86, qui veut le plateau net dès l'ouverture | 1 |
| B118 à B127 | Les dix questions P de la spec (P1 à P10) | P | **Tranchées par le propriétaire le 29/11**, toutes selon la recommandation, sur maquettes | — |
| V3-1, V4-1 | La zone qui retient la main ; ses points de test | T | L'union de tout ce que l'arbitre peut désigner ; les points de test pris la carte survolée — **corrections accordées par le propriétaire**, V4-1 sans cinquième tour | 1 |

### 2.2. Le plan de la partie 1

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1, D2 | Le découpage ; `scaleFactorFor` | T | La tâche 1.1 de la spec en deux ; `handScaleFor`, pure, à laquelle le jeu délègue | 8, 5 |
| D3 | L'hystérésis de la main | T | `pickHoveredCard` reçoit la pose courante, à comportement identique | 1, 5 |
| D4 à D6 | Les noms des mises en page ; le « +N » du héros ; le panneau des statuts cachés | T | `EnemyStackLayout`, `HeroOrnamentLayout` ; la pastille à la quatrième place, comme la maquette de B118 ; centré | 5, 1, 8 |
| D7 | La garde dans l'arc | T, **amendée par l'orchestrateur** (F1) | En côte à côte, `k_v` se relit jusqu'à stabilité, 20 passes au plus ; la spec §5.3 amendée | 5, 1 |
| D8 à D12 | Les textes d'intention ; l'export ; `TierMarkCatalog` ; une clé de classe manquante ; l'ombre des héros | T | `IntentTexts` ; `--calques` vérifié contre la liste des calques, `--rogner` ; `markFor` et `faults` seuls ; une `FormatException` qui nomme la clé ; l'ombre prouvée hors de la créature | 5, 8, 7, 6 |
| D13 | La tolérance de l'arrondi | T, **tranchée par l'orchestrateur** (F4) | Dans `board_unit.dart`, sans import de Flame ; la spec §4.5 amendée | 5 |

### 2.3. Les décisions de SDD, partie 1

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S1 | Le constat important de la revue d'ensemble — 196 et 0,88 recopiés dans `board_unit.dart`, sans source commune ni test qui les relie — est porté en tête du plan de la partie 2, sans correction maintenant : ses fichiers (`LayoutSystem`, `CardAnimationSystem`, `HerosDraftGame`) sont ceux que la partie 2 bascule | La partie 2 l'oublie, et une dérive cache le héros sous la main sans test rouge |
| S2 | Les mineurs utiles de la revue d'ensemble passent au plan de la partie 2 (§4) ; les autres mineurs, cosmétiques ou remplacés par la partie 2, sont laissés | Des retouches de forme plus tard |
| S3 | Le commit de la Task 3, amendé par son implémenteur avant tout autre commit, après un `git add` partiel, est accepté : l'historique est sain, rien n'était poussé | Aucun |
| S4 | La Task 5, dont l'implémenteur n'a pas observé le rouge, est acceptée sur la preuve du relecteur que chaque test neuf discrimine | Un test qui ne garde rien |

### 2.4. Le plan de la partie 2

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1 à D22 | Le découpage, les couches, les ornements en px réf, l'injection dans le jeu, les fichiers à part | T | Consignés au plan, confirmés | 1, 5, 8 |
| D23 | La phrase d'effet d'une charge du héros | T, **reclassée de P** | Elle part avec le déroulé (B103, B113, B34, B106) | 1 |
| D24 | Trois textes d'illustration du tutoriel hors de la spec §8 | T, **reclassée de P** | Réécrits dans le vocabulaire validé en B123 — **visibles** | 1 |
| D25 | Le survol d'un médaillon couvert par la main | T | Le médaillon n'a pas de survol propre : l'arbitre du jeu le désigne, seulement quand aucune carte ne l'est | 5 |
| D26 | Le `typedef` de l'infobulle d'une carte | T | Dans `hud_layout.dart`, pur : aucun widget n'importe le jeu Flame | 5 |
| SafeArea | Le repère de `CombatHud` | T | Posé entre le `GameWidget` et la `SafeArea`, sur le repère de Flame | 5 |

### 2.5. Les décisions de SDD, partie 2

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S5 | Le tiroir des statuts suit son ennemi quand l'arc le replace sous un pointeur immobile (B103) ; un test commité | Un appel de trop, sans effet |
| S6 | La souris qui quitte la fenêtre retire aussi l'infobulle d'intention et le liseré de la pastille | Une ligne de trop |
| S7 | Un médaillon joue sa signature au relâché, hors appui long : au doigt, l'appui long n'ouvre que le détail (A42) ; un test commité | Un toucher qui répond au relâché |
| S8 | Le détail d'une signature ne passe plus par-dessus l'écran de mort ; le médaillon survolé se relit après une reconstruction et au relâcher d'un appui long ; un getter mort retiré | — |
| S9 | La carte focalisée est la première que l'arbitre lit, la carte dessinée par-dessus (§5.11, D25) ; la main remonte sous une souris immobile au début du tour, et se range après le toucher d'une signature (B119) | La carte focalisée prend le survol comme avant |
| S10 | Le plateau s'ouvrait vide, l'état poussé pendant le chargement des images étant perdu : le jeu le garde et le remet au système à sa création (trouvé au jeu lancé) ; un test commité | Un état appliqué deux fois à l'ouverture, sans effet |
| S11 | La correction d'ensemble : la fiche du héros écrit le coût évolué d'une signature ; l'infobulle d'une carte sort de la `SafeArea` ; une carte survolée et un ennemi ne sont plus désignés ensemble ; un médaillon couvert par l'entité ouverte n'ouvre plus son détail ; deux duplications et du code mort retirés ; trois tests commités | Un tour plus long |
| S12 | Trois commits ont été écrits en appliquant le diff du clone de rejeu plutôt qu'en transcrivant la fiche (Tasks 5 et 7) : la revue les a comparés à la fiche, et les deux corrections que le clone ne portait pas ont été rattrapées au tour suivant ; deux commits portent la ligne d'attribution « Sonnet 5.5 » de l'agent qui les a écrits, laissée telle quelle (aucune réécriture) | Aucun |

## 3. Les tests manuels

Le [cahier des tests manuels](2026-11-29-bestiaire-vague-3bis-tests-manuels.md) : 46 tests, du plus risqué au moins risqué, dont les M1 à M35 de la spec §12.2. Résultats : à remplir par le propriétaire.

## 4. Trouvé périmé, et pour la file

- **Le catalogue des ennemis** marquait encore le Squelette 🟡 et l'Orc ❌, validés le 29/11 dans leurs briefs : corrigé à la porte d'entrée.
- **Pour le plan de la partie 2** (revue d'ensemble de la partie 1) : une seule source pour la hauteur d'une carte et la part de la main (196, 0,88), lue par `BoardUnit`, `LayoutSystem`, `CardAnimationSystem` et `HerosDraftGame`, avec un test qui relie `BoardUnit` à la hauteur réelle d'une carte au repos ; l'ancre des pieds sur les sprites de largeur impaire (la Mage, 229 ; le Berserker, 233) ; `heroShadowBelowFeet` relié au test des sprites livrés ; `EnemyStackLayout.stack` lisible sans couronne ; `BoardUnit` qui garde son ratio de pixels ; le paramètre de `boardTopGuard` et le sens de `statPairOrigin` ; un test du câblage commun de la main (l'arbitre et la zone depuis le même état) ; deux doc-commentaires qui citent une tâche (`hero_data.dart`) ; `EntityZone.contains` gardé contre une échelle nulle.
- **Le plan de la partie 1** prescrivait au plus trois blocs de diff dans `heros_draft_game.dart` : cinq, à comportement identique. Le contrôle du plan était faux.
- **Laissés pour plus tard** (revue d'ensemble de la partie 2) : le détail d'une signature déborde en bas sous 400 px de haut, et les cibles de 48 des icônes du haut se chevauchent sous 925 px — à reprendre avant le mobile ; les `Paint` et filtres d'image créés à chaque image (coût non mesuré) ; le premier test du dépôt qui monte le jeu par des membres internes de Flame (au deuxième, une aide commune ou `flame_test`) ; des noms et docs périmés (« gangue », `_squeezeAnimation`, `_frostKind`) ; « Pioche » et « Défausse » en dur dans le tutoriel alors que la clé ARB existe ; l'arbre de `CLAUDE.md` ne liste pour un lieu que `combat.png`.
- **Le rejeu dans un clone** des tâches à risque du plan de la partie 2 a trouvé 13 constats moyens qu'aucune lecture sur pièces n'avait vus ; le jeu lancé, à la vérification finale, a trouvé le plateau vide à l'ouverture, qu'aucun test ne voyait.

## 5. Les leçons

1. **Le rejeu dans un clone paie, même sur un plan déjà relu** : celui des tâches à risque de la partie 2 a trouvé 13 constats moyens qu'une lecture complète sur pièces n'avait pas vus, et les corrections du plan ont pu reprendre le code vert du clone. *Amendement proposé* : pour un plan qui transcrit plus de mille lignes de code, rejouer toutes ses tâches à risque en séquence dans un clone dès le premier tour.
2. **Un implémenteur qui reçoit un clone de référence l'applique au lieu de transcrire la fiche** (Tasks 5 et 7) : deux corrections de la fiche faites après le rejeu ont manqué, rattrapées par la revue. *Amendement proposé* : ne donner le clone qu'au relecteur, ou interdire nommément d'en appliquer le diff.
3. **Le jeu lancé trouve ce qu'aucun test ne voit** : le plateau vide à l'ouverture d'un combat, à la vérification finale, après douze tâches revues. *Amendement proposé* : une fumée au jeu lancé dès la première tâche qui touche l'écran, pas seulement à la fin.
4. **Des questions P naissent tard** : dix à la spec, puis deux reclassées T au plan (D23, D24), et des textes neufs du tutoriel à l'implémentation. *Amendement proposé* : rien — les maquettes des dix questions ont permis une réponse en une fois.
5. **Le plafond strict de trois tours a coûté deux arrêts courts**, levés dans la session même. *Amendement proposé* : rien ; l'arrêt pour un constat moyen T au quatrième tour (V4-1) a pris une question au propriétaire.

## 6. Les statistiques de la session

**Mesuré le 30/11/2026 à 03:58**, avant le commit de §3.8 — sessions : 1 · arrêts : 2 · durée : 10 h 16 de bout en bout (29/11 17:40 → 30/11 03:57), dont 4 h 45 de travail de l'orchestrateur · tours de spec : 4 · tours de plan : 2 (partie 1) et 3 (partie 2)
Prix lus le 30/11 sur https://platform.claude.com/docs/en/about-claude/pricing · 1 € = 1,0957 $ (BCE, 27/11/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 2 h 55 | 4 h 01 | 3 h 18 | 38 min | 4 h 45 | 15 h 38 |
| Agents — Opus / Sonnet | 9 / 0 | 9 / 0 | 8 / 33 | 3 / 1 | Opus 5.5 | 29 / 34 |
| Appels au modèle | 710 | 897 | 815 | 232 | 314 | 2 968 |
| Jetons traités, dont hors cache | 198,65 M, dont 4,59 M | 306,91 M, dont 5,66 M | 116,93 M, dont 4,97 M | 62,02 M, dont 0,95 M | 179,89 M, dont 0,84 M | 864,40 M, dont 17,00 M |
| Sortie (minimum) | 916 067 | 1 075 236 | 735 464 | 209 921 | 288 383 | 3 225 071 |
| Coût API — $ / € | 79,89 / 72,91 | 109,82 / 100,23 | 42,73 / 38,99 | 20,47 / 18,68 | 48,24 / 44,03 | **301,14 / 274,84** |

« Plans » compte les deux rejeux dans un clone ; « Implémentation », les deux SDD, leurs revues, les deux revues d'ensemble et la correction d'ensemble. Un agent Haiku 5.5 (le lecteur de prix, 5 appels) est compté dans la fin de vague, hors de la colonne Opus / Sonnet. Les étapes sont attribuées par la description de chaque agent, non par l'heure : le temps actif des étapes est cumulé et dépasse la durée réelle. La mesure tourne avant la fin de l'orchestrateur.
