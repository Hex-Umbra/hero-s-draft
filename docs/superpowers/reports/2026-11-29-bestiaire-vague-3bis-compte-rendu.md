# Vague 3 bis — `0.6.3` — la mise en scène — compte rendu

**Branche** : `feat/v0.6.3-langage-des-intentions`, la même que la vague 3 · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B94 à B127, §1.10 et §1.11) · **Spec** : [mise en scène](../specs/2026-11-29-p05-mise-en-scene-design.md) ([vérifications](../specs/2026-11-29-p05-mise-en-scene-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-11-29-p05-mise-en-scene-partie-1.md) ([vérifications](../plans/2026-11-29-p05-mise-en-scene-partie-1-verifications.md)) · partie 2 à écrire · **Questions du propriétaire** : [maquettes](../../presentations/2026-11-29_vague_3bis_questions_p/index.html)

*Ce compte rendu a été ouvert le 29/11, à la fin du plan de la partie 1. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantier_bestiaire/README.md). La première partie de la vague, le langage des intentions, a son propre [compte rendu](2026-11-27-bestiaire-vague-3-compte-rendu.md).*

## 0. Pour le propriétaire

*À écrire à la fin de la vague (§3.8).*

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Partie 1 — les calculs et la donnée, sans effet visible | 5 commits (`782c5b79..856a221e`), écrits après le plan `52da350d` ; la vague 3 bis s'ouvre sur `82844357` | 2124 → **2196** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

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

## 3. Les tests manuels

*Le fichier de tests manuels s'écrit à la fin de la vague (§3.8).*

## 4. Trouvé périmé, et pour la file

- **Le catalogue des ennemis** marquait encore le Squelette 🟡 et l'Orc ❌, validés le 29/11 dans leurs briefs : corrigé à la porte d'entrée.
- **Pour le plan de la partie 2** (revue d'ensemble de la partie 1) : une seule source pour la hauteur d'une carte et la part de la main (196, 0,88), lue par `BoardUnit`, `LayoutSystem`, `CardAnimationSystem` et `HerosDraftGame`, avec un test qui relie `BoardUnit` à la hauteur réelle d'une carte au repos ; l'ancre des pieds sur les sprites de largeur impaire (la Mage, 229 ; le Berserker, 233) ; `heroShadowBelowFeet` relié au test des sprites livrés ; `EnemyStackLayout.stack` lisible sans couronne ; `BoardUnit` qui garde son ratio de pixels ; le paramètre de `boardTopGuard` et le sens de `statPairOrigin` ; un test du câblage commun de la main (l'arbitre et la zone depuis le même état) ; deux doc-commentaires qui citent une tâche (`hero_data.dart`) ; `EntityZone.contains` gardé contre une échelle nulle.
- **Le plan de la partie 1** prescrivait au plus trois blocs de diff dans `heros_draft_game.dart` : cinq, à comportement identique. Le contrôle du plan était faux.

## 5. Les leçons

*À écrire à la fin de la vague.*

## 6. Les statistiques de la session

*Mesurées à la fin de la vague, juste avant le commit de §3.8.*
