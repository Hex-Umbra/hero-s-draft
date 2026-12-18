# Vague 6 — `0.6.6` — le tier 3 — compte rendu

**Branche** : `feat/v0.6.6-bestiaire-tier-3` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B185 à B198, §1.18 à §1.20) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S6, S7](../../chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md) · **Fiche** : [vague 6](../../chantiers/chantier_bestiaire/vague_6_tier_3.md) · **Méthode** : la méthode allégée, à l'essai ([README du chantier](../../chantiers/chantier_bestiaire/README.md) §6)

*Ouvert le 05/12 à la fin de la partie 1 (les mécanismes), clos le même jour, la vague livrée sur branche.*

## 0. Pour le propriétaire

**La vague est livrée sur la branche** `feat/v0.6.6-bestiaire-tier-3` : sept ennemis de tier 3 jouables à partir de l'acte 11, les phases (l'Ogre enrage, la Gargouille s'éveille), le coup perçant du Chevalier, le Nécromancien qui relève un Squelette à la fois. 2465 → 2521 tests verts, `dart analyze` propre, la note `0.6.6` « La Rage et l'Éveil ». Ni PR, ni fusion, ni tag : à toi.

**À tester d'abord**, par risque ([cahier](2026-12-05-bestiaire-vague-6-tests-manuels.md), onze tests) :
1. **T1** — l'intention annoncée se joue quand un coup fait passer l'Ogre en rage (la tâche à risque, B189) ;
2. **T2** — la Gargouille qui se dresse dans l'arc : mêmes pieds, barre, ombre, contour, voisins (aucun test d'écran ne le garde) ;
3. **T3** — un coup qui franchit le seuil puis tue : ni cri, ni icône, ni sprite (B195) ;
4. **T4** — la Frappe perçante contre l'Armure et la *Ferveur* du Paladin.

**Ce que tu verras, tranché sans toi** (classe T) : « Attaque perçante », son second mot en minuscule, et *Piercing Attack* en anglais (O1, O2) ; aucun nom d'intention sur la première liste de l'Ogre, seule la rage nomme Massue et Frappe énorme (L2) ; la fiche ouverte sur un ennemi tué au passage peut dire « En rage » quelques images (S7, T3).

**À corriger au cadrage, par toi** : le prix de l'Orc, 81,9 à B193, vaut 75,9 au code (L1). Rien n'en dépend.

**Risques connus** : la pointe de l'encoche à la fiche dépasse d'un demi-pixel (T7) ; si l'arc change au réveil de la Gargouille, ses voisins sautent au lieu de glisser (T2) ; l'Orc redessiné est plus grand, 318 × 346 (T9).

**L'essai de la méthode allégée** se juge au §5, leçon 1 : le verdict est à toi (README du chantier, §6.8).

**Rejouer l'essentiel** : `dart analyze` · `rm -rf build/unit_test_assets && flutter test` · `bash .github/scripts/verify_version.sh 0.6.6`.

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Partie 1 — les phases, leur lecture, la règle du Nécromancien, le perce-armure, les outils ; sur des ennemis de test, sans donnée neuve | 7 commits (`af633dcb..efb9e1cc`), écrits après le fichier de lot `dfefadba` ; revue par tâche pour les tâches 2 (à risque) et 5 (l'affichage), toutes deux approuvées d'emblée ; les autres, `dart analyze` et `flutter test` verts, revérifiés par l'orchestrateur ; revue d'ensemble « prête avec corrections » et sa correction (`efb9e1cc`), relue par l'orchestrateur | 2465 → **2516** | `No issues found!` | 7.0.0 `bb92a77` | 2.1.319 |
| Partie 2 — les sept ennemis : huit sprites exportés (l'Orc réexporté), six `enemy.json`, le pluriel du Squelette ; données, images et tests seulement, `lib/` et `art_src/` sans diff | 4 commits (`26cb9df0..67d664f7`), après les tâches au fichier de lot `e949767b` ; aucune revue par tâche (aucune à risque ni dans `lib/`), chaque tâche revérifiée par l'orchestrateur ; revue d'ensemble « prête », ses deux mineurs de test corrigés (`67d664f7`) | 2516 → **2521** | `No issues found!` | 7.0.0 `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les décisions A1 à A32 et B1 à B12 sont au fichier de lot, §2, avec leur raison ; leurs options écartées, à son §6.

### 2.1. Le fichier de lot et sa relecture

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 à A5 | Où s'écrivent les phases ; ce qu'elles portent ; le seuil ; une fois ; où le passage se décide | T | Une clé `phases` à côté de la racine ; `below`, `intents`, `icon`, trois paires de textes, un sprite optionnel ; `PV × 100 < below × PV max` ; un indice qui ne recule jamais ; le setter de `state` | 1, 4, 5, 7, 8 |
| A6 à A11 | L'intention annoncée au passage ; le coup mortel ; le Feu ; une liste de phase tirée ; les lecteurs ; le prix | P, T | B189 ; B195 ; même règle ; admise, sans ennemi ; toutes les listes ; +6 (B193) | 1, 4, 5, 7 |
| A12 à A20 | Le sprite d'une phase, à l'écran, au passage ; l'encoche ; le cri ; l'icône ; la fiche | P, T (**visibles**) | Préchargé et mesuré ; remplacé sur place ; dans `_applyInstance`, sur un état vivant ; B188, B194, B196 ; le cri orange `#FF6E40` | 1, 5, 6, 8 |
| A21 | Le nom d'une intention dans la fiche | T | B180 tient : le titre et la phrase au libellé du genre. **Proposée P6 par le rédacteur, reclassée T par l'orchestrateur** : l'autre option amendait B180 | 1 |
| A22 | Ce que les boss en supposent | T | Supposé, non construit : un seuil, une liste et un sprite par phase | 7 |
| A23 à A26 | La règle du Nécromancien ; sa phrase ; le pluriel de l'invoqué ; un second Nécromancien | P, T | `can_summon` à `max` 1 (B190) ; une clé à `max` 1 ; le Squelette reçoit ses pluriels en partie 2 ; admis sans règle neuve | 1, 7, 8 |
| A27 à A29 | Ignorer l'armure ; son prix ; sa lecture | T, P (**visible**) | `pierce` en pourcentage, sur un coup vers le héros ; +6 ; une pastille « Attaque perçante » (B197). **Prémisse de la fiche re-mesurée** : la vague 5 ne l'avait pas construit | 4, 5 |
| A30, A31 | Le debug ; l'éditeur | T | « Passer le seuil » par `setEnemyHp`, s'il tient au moins 1 PV ; les listes fermées sous `phases[]` | 4, 5, 7 |
| B194 à B198 | Les cinq questions P du fichier (P1 à P5) | P | **Tranchées par le propriétaire le 05/12**, « Tout recommandé », sur maquettes | — |
| O1 | « Attaque perçante », minuscule, quand les libellés de genre prennent la capitale | T | Écrit comme B197 et la maquette acceptée : lecture tenue | 1 |
| O2 | L'anglais du libellé, que B198 ne donne pas | T | *Piercing Attack*, selon les libellés de genre existants : lecture tenue, **visible** | 6, 8 |
| L1 | Le prix de l'Orc : 81,9 à B193, 75,9 au code (`encounter_system_test.dart:675`) | T | 75,9, le code : la Puissance sur soi n'est pas une ligne payée ; rien n'écrit ce prix, données, XP et or de l'Orc inchangés (B4, B130). **Rendue par le rédacteur des tâches de la partie 2** ; au §4 pour le cadrage | 1, 4 |
| L2 | Un nom sur la première liste de l'Ogre | T | Aucun : seule une intention qu'une ligne de la fiche cite porte un nom (B180, A21) — la rage, Griffes, Trait d'ombre ; précisé à la tâche 8 | 1 |
| L3 | Le nom de l'ombre éveillée | T | `sprite_eveil_shadow.png`, sur `sprite_shadow.png` | 5 |
| V1 à V10 | Le tour du vérificateur : 0/2/5/3 | T | Tous corrigés, aucun contesté ; les deux moyens : le coup multiple qui franchit puis tue ne montre rien (B195) ; la pastille perçante gardée par des tests (B197) | 1, 6 |

### 2.2. Les décisions de SDD, partie 1

| # | Décision | Coût si faux |
|:---|:---|:---|
| S1 | Les fractions de l'encoche naissent en tâche 2, avec leur test ; la tâche 4 les lit | un test en double |
| S2 | Fautes de phase nommées « `id`, `phases[i]` », `i` depuis 0 ; `icon` et les trois paires obligatoires | — |
| S3 | `IntentPips.visuals(piercingAttack)` lève, la couleur suivant le total ; un parcours de test le saute | une légende des genres à adapter |
| S4 | La phrase finit par « …, en ignorant son armure. », après un complément éventuel ; *Ferveur* reçoit l'armure avant moins l'armure après | aucun ennemi ne combine les deux |
| S5 | `EnemyData.intentMode`, sans lecteur, retiré ; les tests lisent `intentModeAt(0)` | un raccourci perdu |
| S6 | La règle à `max` 1 écrit « pas de {invoqué} », sans élision | une faute le jour d'un invoqué en voyelle |
| S7 | La fiche lit l'état, non la phase montrée : quelques images de « En rage » possibles sur un ennemi tué au passage, fiche ouverte (signature ou debug) ; au cahier manuel | quelques images de texte |
| S8 | `DebugActions.thresholdHp` public ; le bouton « Passer le seuil (N PV) » | — |
| S9 | Gardés tels quels, de la revue d'ensemble : A4 tenu par convention (un maximum par id casserait les réécritures légitimes) ; la règle du seuil écrite aussi dans le debug, reliée par un test ; l'icône d'une pastille perçante portée sans être dessinée ; la ligne de phase sous règle qui répète la règle | une reprise le jour d'un boss à phase tirée |

### 2.3. Les décisions de SDD, partie 2

| # | Décision | Coût si faux |
|:---|:---|:---|
| S10 | Le Gel de la Sorcière s'écrit `freeze` 2 sans durée — une charge refuse la durée —, comme le Slime de givre | — |
| S11 | Deux tests de la partie 1 suivent les données : « sans phases » devient l'ensemble exact {Ogre, Gargouille}, leurs `allIntents` contrôlés ; le canari des intentions à deux effets gagne la Sorcière et la Faucheuse | — |
| S12 | Le canevas de l'Orc passe de 280 × 306 à 318 × 346 (sa créature, 310 × 330, B4) ; au cahier manuel | l'arc à revoir |

**Décisions absentes** rendues par l'implémentation : aucune, dans les deux parties (README §6.5). **Filet** (§6.6) : non déclenché.

## 3. Les tests manuels

[Le cahier](2026-12-05-bestiaire-vague-6-tests-manuels.md) : onze tests, du plus risqué au moins risqué. **Testée et validée par le propriétaire le 05/12 : 11 ✅ · 0 ❌, aucun défaut.** Écartés, faute d'un ennemi livré qui les porte : deux seuils sur un ennemi, une phase sous un trait, un coup perçant suivi d'un complément.

## 4. Trouvé périmé, et pour la file

- **Le prix de l'Orc à B193** (81,9) est un chiffre dérivé mal mesuré : le code et son test donnent 75,9 (L1). Aucun fichier n'en dépend. **B193 corrigée au cadrage le 05/12, sur l'accord du propriétaire.**
- La ligne P-09 de la ROADMAP disait le changement de comportement aux PV « à créer » : corrigée par `memory-bank-sync`, sans la clore.
- `enemy_sheet_view_test.dart:346` fige encore « fewer than one rats », une phrase qu'aucun invocateur livré ne dit plus depuis la clé à `max` 1 : à reprendre si la clé générale est revue.
- `enemy_intents_panel.dart`, que la fiche de la vague donnait à lire, n'existe plus depuis B108.

## 5. Les leçons

1. **L'essai de la méthode allégée (README du chantier, §6.8), mesuré.**
   - **Le coût** : 79,19 $ contre 193,36 $ pour la vague 5 (41 %). Le fichier de lot coûte 24,48 $, contre 107,38 $ pour la spec et les plans de la vague 5 (−77 %). L'implémentation coûte 28,15 $ contre 42,38 $.
   - **La durée de bout en bout** : 3 h 12 contre 6 h 52.
   - **La taille** : 34,7 Ko pour le fichier de lot, contre 272 Ko de spec, plans et vérifications à la vague 5.
   - **Les décisions absentes et le filet** : aucune décision absente rendue par l'implémentation, aucune bascule du filet. Les trois questions de la partie 2 (L1 à L3) sont venues du rédacteur, avant le code.
   - **Les revues par tâche** : celles des tâches 2 et 5 ont été approuvées d'emblée, et les deux revues d'ensemble n'ont relevé que des mineurs.
   - **Les défauts du test du propriétaire** : aucun sur 11, contre 0 sur 28 à la vague 4 et 1 sur 12 à la vague 5.
   - **Le contenu diffère** (le mécanisme des phases et six ennemis, en neuf tâches) : la comparaison porte sur la méthode.
   - **Amendement proposé** : garder la méthode, avec son ADR par `memory-bank-sync` ; le test la confirme. **Le verdict est au propriétaire.**
2. **Un prix écrit dans une décision s'était calculé à la main** : le 81,9 de l'Orc (B193) n'a pas résisté au code (L1). Amendement : les prix proposés au propriétaire se calculent par `calculateCombatRating` sur un registre de test, avant la question.
3. **Le rédacteur a proposé en P une option qui amendait une décision acquise** (P6, contre B180), reclassée T. Amendement : le gabarit du rédacteur lui fait vérifier, pour chaque question P, qu'aucune option n'amende une décision B — sinon c'est une question D, qui arrête la vague.
4. **Le script `task-brief` de Superpowers ne trouve pas les titres « Tâche N »** : les fiches ont été extraites par un script de l'orchestrateur. Amendement : rien au chantier ; le README §6 peut le signaler à la prochaine vague.

## 6. Les statistiques de la session

**Mesuré le 05/12/2026 à 06:43**, avant le commit de §3.8. Sessions : 1, reprise après un compactage à 05:54, dans le même fichier. Arrêts : 1, les questions P du fichier de lot, de 04:03 à 04:09 (« Tout recommandé »). Durée : 3 h 12 de bout en bout (05/12 03:30 → 06:42), dont 2 h 21 de travail de l'orchestrateur. Tours de spec : 1. Tours de plan : 0.

Prix lus le 05/12 sur https://platform.claude.com/docs/en/about-claude/pricing. Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ ; Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie). 1 € = 1,0801 $ (BCE, 04/12/2026, dernier cours publié à l'heure de la mesure). Suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés).

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 56 min | — | 1 h 30 | 29 min | 2 h 21 | 5 h 16 |
| Agents — Opus / Sonnet | 3 / 0 | — | 10 / 4 | 4 / 0 | Opus 5.5 | 17 / 4 |
| Appels au modèle | 292 | — | 440 | 172 | 138 | 1 042 |
| Jetons traités, dont hors cache | 57,72 M, dont 1,57 M | — | 64,71 M, dont 1,98 M | 34,62 M, dont 0,72 M | 31,15 M, dont 0,55 M | 188,21 M, dont 4,82 M |
| Sortie (minimum) | 272 914 | — | 374 702 | 171 255 | 115 658 | 934 529 |
| Coût API — $ / € | 24,48 / 22,66 | — | 28,15 / 26,07 | 13,79 / 12,77 | 12,77 / 11,83 | **79,19 / 73,32** |

Ce que compte chaque colonne :
- **« Spec »** : le fichier de lot, c'est-à-dire sa rédaction, la reprise du rédacteur pour la partie 2, les maquettes des questions P et le tour unique du vérificateur. La méthode allégée n'a pas de plans.
- **« Implémentation »** : les neuf implémenteurs (les tâches 6, 7 et 9 sur Sonnet), les deux revues par tâche, les deux revues d'ensemble et la correction de la partie 1, sur Sonnet.
- **« Fin de vague »** : la note de version, écrite cette fois par un agent, `memory-bank-sync`, les tests manuels et la mesure, comptée en partie.

Les étapes sont attribuées par le `.meta.json` de chaque agent. *Hors cache* compte l'entrée hors cache et les écritures en cache, comme les comptes rendus de l'économie. La vague 5 du bestiaire y comptait aussi la sortie : ses chiffres ne se comparent pas directement. Le temps actif des étapes est cumulé et dépasse la durée réelle.
