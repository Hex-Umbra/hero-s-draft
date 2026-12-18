# Vague 4 — `0.6.4` — le tier 1 — compte rendu

**Branche** : `feat/v0.6.4-bestiaire-tier-1` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B53 à B58, B129 à B145, §1.6, §1.12, §1.13) · **Spec** : [tier 1](../specs/2026-12-01-p05-bestiaire-tier-1-design.md) ([vérifications](../specs/2026-12-01-p05-bestiaire-tier-1-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-12-01-p05-bestiaire-tier-1-partie-1.md) ([vérifications](../plans/2026-12-01-p05-bestiaire-tier-1-partie-1-verifications.md)) · [partie 2](../plans/2026-12-01-p05-bestiaire-tier-1-partie-2.md) ([vérifications](../plans/2026-12-01-p05-bestiaire-tier-1-partie-2-verifications.md)) · **Questions du propriétaire** : [maquettes](../../presentations/2026-12-01_vague_4_questions_p/index.html)

*Ce compte rendu a été ouvert le 01/12, à la fin du plan de la partie 1. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantiers/chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

**Le principe** : sept ennemis neufs au premier rang, chacun avec le mécanisme qui le distingue — la demi-place (le Rat), la pose d'une charge et la riposte (les trois slimes), le Poison (l'Araignée), le vol de vie (le Corbeau), l'esquive (le Kobold) ; le Gobelin vole 5 or par coup ; le Slime et le Gobelin redessinés. Les ennemis d'aujourd'hui ne changent pas, hors du larcin du Gobelin.

**À tester d'abord**, par risque (le [cahier des tests manuels](2026-12-01-bestiaire-vague-4-tests-manuels.md), T1 à T28, en tient l'ordre) :

1. **Le plateau en places** (T1, T2) : deux Rats pour une place, la réserve en file stricte.
2. **L'esquive et la riposte dans vos coups** (T3 à T8) : ce qu'un coup esquivé ne pose pas (B138), *Ricochant* et la Marque du Mage (B143, B145), la riposte coup par coup, le gel du héros au tour suivant (B137), les porteurs gelés qui gardent leurs traits (B144).
3. **Le larcin, le vol de vie, le Poison** (T9 à T11).

**Vu dans le jeu lancé** (le build web de debug, dans Edge sans tête, 1920 × 1080) : les sept ennemis et le Gobelin sur l'arc ; l'esquive du Kobold ; la riposte du Slime de givre et le Gel sur le héros ; le vol et le butin ; le Poison ; le soin du Corbeau ; la section « TRAITS » de la fiche ; les phrases à deux effets ; aucune exception. **Rien n'a été vu sous Windows, ni au doigt, ni la riposte des Slimes de braise et d'orage** (T6, T12).

**Les arbitrages que vous verrez** : les huit réponses B138 à B145 ; le prix du Rat, 10 XP et 7 or (A3) ; les icônes et les textes des traits et du butin (💨, ↩️, 💰, « Esquive ! », « Riposte ! », « −5 or », « −3 or » quand l'or manque, A17) ; les noms anglais (A18) ; la Foudre du Slime d'orage, deux éclairs voisins, B6 appliquée (O3, T14) ; **le titre « TRAITS » en capitales**, comme ses voisins (S3, T17). **Faits sans vous** : rien en autonomie `continu` ; un arrêt, levé par vous (B138 à B145).

**Risques connus** : la Foudre qu'une riposte charge pendant votre tour retombe à 0 avant le tour ennemi — la règle des charges, appliquée telle quelle (O2, T28) ; une élite ou un boss de l'acte 1 peut sortir en deux Rats, la composition comptant des places (T21) ; le Gobelin, à 39, ne sort plus à l'acte 1 pour la Mage et le Berserker (B58, T22) ; l'ombre du Slime neuf est à peine visible et le Corbeau peu contrasté sur le donjon et le cimetière (T19) ; le halo ambre de l'ennemi choisi reste sur lui d'un tour à l'autre — un comportement de la mise en scène, que la vague ne touche pas.

**Rejouer l'essentiel** : `flutter test test/unit/enemy_trait_rules_test.dart test/encounter_system_test.dart test/unit/enemy_intent_test.dart` · `dart analyze` · `bash .github/scripts/verify_version.sh 0.6.4`.

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Partie 1 — les mécanismes du tier 1 et le prix d'un effet, sur des ennemis de test, sans donnée neuve | 9 commits (`21a862bf..f0be2792`), écrits après le plan `1c77b1b6` ; une revue par tâche, toutes approuvées sans tour de correction ; revue d'ensemble « prête avec corrections » et sa correction (`f0be2792`) ; la vague s'ouvre sur `1eabd370` | 2165 → **2279** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |
| Partie 2 — les ennemis : sept dossiers, neuf sprites exportés, le larcin du Gobelin | 4 commits (`4d07e4e3..bf95aa56`), écrits après le plan `99e06130` ; une revue par tâche, toutes approuvées sans tour de correction ; revue d'ensemble « prête à fusionner » | 2279 → **2284** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les options écartées sont dans les fichiers de vérifications de la spec et du plan.

### 2.1. La spec, et l'arrêt

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1, A2 | La place ; la composition | T | `"place"` vaut 1 ou 0,5, 1 par défaut ; la composition compte des places | 1, 7 |
| A3 | Le prix du Rat | T **visible** | `(prix + effet) × place` : 11,65, soit 10 XP et 7 or | 1 |
| A4 | Ce que « porter un effet » veut dire | T | Une ligne `priced` de la table, ou un trait, comptés une fois ; la Puissance de l'Orc ne paie rien | 1, 4, 7 |
| A5 | Le plateau | T | Cinq places, six ennemis, une seule règle `fitsOnBoard`, la réserve en file stricte | 1, 5 |
| A6, A7 | Une intention à deux effets ; poser un statut ou une charge | T | `[coup, complément]`, `maxEffects` à 2, un rôle par ligne ; deux lignes, Poison à durée, charges sans | 1, 4, 5 |
| A8, A9 | Le vol de vie ; le larcin | T (pastille **visible**) | Sur les PV perdus (`EnemyStrike`) ; `loseGold`, le butin sur l'instance | 1, 5, 6 |
| A10, A11 | Le nom des traits ; l'esquive dans le calcul | T | `EnemyTrait`, `EnemyTraitRules` ; `DamagePipeline.dodges`, avant le calcul | 5, 1, 8 |
| A12, A13 | La riposte ; le journal | T | Dans `_strike`, après le coup, porteur vivant, une ligne `apply_status → hero` ; `EntityStats.traitLog`, hors sauvegarde | 1, 7, 5 |
| A14 à A18 | Le genre des compléments ; leurs pastilles ; la phrase ; les icônes et textes ; les ids et noms anglais | T **visibles** (A15 à A18) | `IntentFollow` ; icônes de `effect_icons.json` ; une clé par paire FR/EN ; 💨, ↩️, 💰, « Esquive ! », « Riposte ! », « −5 or » ; `rat`, `slime_givre`… | 5, 1, 6 |
| A19 à A22 | Le Corbeau sans ombre ; les traits dans la ligne ; le debug ; le découpage | T | Une ombre vide exportée ; les traits parmi les trois icônes, en tête ; `setTraitChance` ; deux parties | 7, 1, 5 |
| O1 | La classe de ce que la fiche confie à la spec | T | Tranché dans la spec, marqué « visible » | 1 |
| O2 | La Foudre d'une riposte remise à 0 en fin de tour, signalée D | T, **reclassée de D** | Lecture tenue : la règle d'ADR-117 s'applique telle quelle | 1 |
| O3 à O7 | Les deux éclairs du Slime d'orage ; la ROADMAP ; les catalogues ; la tolérance des sprites ; le canal des manqués | T | B6 appliquée ; ROADMAP non touchée ; catalogues en 3.8 ; tolérances pour les ennemis seuls ; un collecteur à côté du `bool` | 1, 4, 5, 8 |
| B138 à B145 | Les huit questions P de la spec (P1 à P8) | P | **Tranchées par le propriétaire le 01/12**, « Tout recommandé », sur maquettes | — |

### 2.2. Le plan de la partie 1

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1, D2 | L'ouverture et la réserve ; le test à deux sur le plateau | T | `boardEntrants`, appelé par les deux ; la donnée du test passe à un plateau plein — **confirmée par le rejeu** (68 427 états atteignables, mêmes entrants qu'en `0.6.3`) | 5, 1 |
| D3 à D15 | Les messages de refus ; le rôle d'un effet ; le découpage de la table ; le registre des coups et ses jets ; ce que rend `_strike` ; le jet d'un trait ; les manqués vers les passifs ; le nom d'un statut ; le butin ; les traits lus ; le debug ; la hausse du butin | T | Consignés au plan, confirmés | 5, 7, 8 |

### 2.3. Les décisions de SDD, partie 1

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S1 | La doc fausse du drapeau `priced` (« la valeur se montre dans sa pastille ») est corrigée par l'implémenteur de la Task 4, qui lit ce champ, et non par un tour de la Task 3 | Une ligne de doc touchée hors de sa tâche |
| S2 | L'aide de test `clearHero()`, ajoutée à la fixture de la Task 6, est acceptée : sans elle, le second scénario des tests 18 et 28 ne tient pas ses valeurs (le Gel du héros cumulé jusqu'à son seuil de 5), et le plan fixe le compte à 31 tests | Une aide de test de plus |
| S3 | **Le titre de la section des traits passe en capitales**, « TRAITS », comme ses voisins « INTENTION », « BONUS », « ALTÉRATIONS » : B142 nomme la section, la casse suit la convention de la fiche — **visible** | Une clé ARB à retoucher |
| S4 | La correction d'ensemble prend trois docs (le butin perdu, B57 ; les PV perdus, *Ferveur* qui donne de la Puissance ; ce qu'exige une ligne `follow` de la table) et la casse de S3 ; les autres mineurs restent, triés par la revue d'ensemble (§4) | Des retouches de forme plus tard |
| S5 | Le « perdu » de B57 : `loseGold` retire l'or de l'inventaire et aucun chemin ne le rend (la fuite du voleur est hors périmètre) — rien à faire | Aucun |

### 2.4. Le plan de la partie 2

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1 | L'ordre | T | Les tolérances, puis les sprites et `sync_assets`, puis le Gobelin, puis les sept : chaque tâche finit verte | 8 |
| D2, D3 | La garde des sprites ; sa rangée exacte | T | `_spriteFaultsOf`, pure, et trois tests sur images de synthèse ; faute dès `h − 12 + 11` | 5, 1 |
| D4, D5 | Relire les sprites dans l'arc ; où l'outillage écrit | T | `creature_arc.py` sur les sources (le mode PNG remonterait l'Araignée) ; `ART_WORK` sous `build/` | 7, 8 |
| D6, D7 | La règle de B130 ; le parcours des ripostes | T | Dans `encounter_system_test.dart` ; le test du parcours étendu, avec deux gardes contre un parcours vide | 5, 8 |
| D8 | `registry.enemies.first` devient l'Araignée (douze lectures de test) | T | Laissé : elle n'a pas de trait — à épingler à la prochaine vague d'ennemis | 7 |
| D9 | L'ordre des clés d'un `enemy.json` | T | `place` après `gold`, `traits` après `intents` | 5 |

### 2.5. Les décisions de SDD, partie 2

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S6 | Aucune règle neuve : cinq tâches, chacune revue et approuvée sans tour de correction ; revue d'ensemble « prête à fusionner », sans vague de correction | — |
| S7 | Les observations du contrôle dans l'arc (l'ombre du Slime neuf à peine visible ; le Corbeau peu contrasté sur le donjon et le cimetière) passent aux tests manuels, sans retouche : ce sont des remarques de dessin, pas des écarts au brief | Une retouche de sprite plus tard |

## 3. Les tests manuels

Le [cahier des tests manuels](2026-12-01-bestiaire-vague-4-tests-manuels.md) : 28 tests, du plus risqué au moins risqué, dont les M1 à M13 de la spec §9.2. Résultats : à remplir par le propriétaire.

## 4. Trouvé périmé, et pour la file

- **Pour la partie 2** : étendre le parcours `chaque intention de chaque ennemi livre est lue` (`enemy_intent_test.dart`) aux ripostes des ennemis livrés ; la règle de B130 et le +6 du Gobelin sur les vraies données ; la règle stricte des sprites des héros gardée après l'amendement de `_spriteFaults`.
- **Laissés pour plus tard** (revue d'ensemble de la partie 1) : le message de refus de `place` imprime une chaîne sans guillemets ; un trait forcé à 0 % par le debug ne refait pas l'aller-retour JSON (`CombatState.fromJson` sans appelant) ; `morePill` ancré sur la troisième icône (injoignable : deux traits au plus) ; la composition « statuts + butin, traits à part » écrite deux fois ; le repli `Random()` de `StrikeLedger` sans lecteur (imposé par D6) ; quelques cas de test seulement plus serrés (le +6 du vol de vie, l'ordre de deux traits, la garde du debug).
- **Trouvé par la mémoire** : la règle du Gel sur le héros (`heroDescription` des charges) n'est lue par aucun code d'affichage, alors que des ennemis posent désormais des charges sur lui — antérieur à la vague, noté dans `_rules/04-00`.
- **Pour la prochaine vague d'ennemis** : douze tests lisent `registry.enemies.first`, l'Araignée aujourd'hui (D8) — à épingler sur un ennemi nommé.
- **Les doses** : une charge de Feu ou de Foudre posée par coup ne se voit plus sur le héros après la phase ennemie (le Feu brûle à son tour, la Foudre décline) ; seul le Gel s'accumule. C'est la règle des charges ; l'échelle des doses reste au cadrage de la difficulté (B64, B71).
- **La méthode** : aux Tasks 2 à 5, 7 et 8, l'implémenteur a écrit le code avant les tests, sans rouge observé ; les revues ont vérifié que les tests discriminent. La Task 6, à qui le rouge était demandé nommément, l'a montré.

## 5. Les leçons

1. **Les questions P naissent à la vérification autant qu'à l'écriture** : cinq à l'écriture de la spec, trois au tour 1 (la Marque du Mage, le gel des porteurs, *Ricochant*), toutes réglées en un seul arrêt sur maquettes. *Amendement proposé* : rien — l'arrêt groupé après le tour qui converge a coûté une seule question au propriétaire.
2. **Le rejeu par mutation trouve ce que la lecture ne voit pas** : au plan de la partie 1, trois cas de test de la riposte qui ne gardaient pas ce qu'ils disaient (le registre de l'écho, le collecteur des manqués, la garde d'une charge). *Amendement proposé* : pour une tâche à risque, demander au vérificateur du plan une mutation par règle que la tâche impose, et un test qui la voit.
3. **Les implémenteurs écrivent le code avant les tests** quand le gabarit dit seulement « TDD si la tâche le demande » : sept tâches sur quatorze sans rouge observé ; demandé nommément, le rouge a été montré à chaque fois. *Amendement proposé* : écrire dans le gabarit d'implémenteur du projet « montrer le rouge avant le code, dans le rapport », comme une contrainte et non une option.
4. **Une revue par tâche sur un plan vérifié et rejoué rend peu** : quatorze tâches, quatorze approbations sans tour de correction ; les deux revues d'ensemble ont trouvé l'essentiel (une doc qui contredisait B57). *Amendement proposé* : rien pour l'instant — à mesurer sur la vague 5 avant d'alléger.
5. **Le jeu lancé, en fin de partie 2, confirme ce que les tests ne voient pas** (les textes flottants, la fiche, l'arc) : rien de cassé cette fois. *Amendement proposé* : rien — le garder en fin de chaque vague qui touche l'écran.

## 6. Les statistiques de la session

**Mesuré le 01/12/2026 à 21:37**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 · durée : 5 h 17 de bout en bout (01/12 16:19 → 21:36), dont 3 h 20 de travail de l'orchestrateur · tours de spec : 2 · tours de plan : 2 (partie 1) et 1 (partie 2)
Prix lus le 01/12 sur https://platform.claude.com/docs/en/about-claude/pricing · 1 € = 1,0907 $ (BCE, 01/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 1 h 43 | 1 h 47 | 1 h 32 | 34 min | 3 h 20 | 8 h 56 |
| Agents — Opus / Sonnet | 6 / 0 | 6 / 0 | 9 / 20 | 3 / 1 | Opus 5.5 | 24 / 21 |
| Appels au modèle | 529 | 474 | 424 | 173 | 205 | 1 805 |
| Jetons traités, dont hors cache | 136,25 M, dont 3,21 M | 111,50 M, dont 2,67 M | 52,45 M, dont 2,89 M | 43,48 M, dont 0,79 M | 90,41 M, dont 0,60 M | 434,09 M, dont 10,16 M |
| Sortie (minimum) | 533 123 | 525 616 | 362 139 | 165 264 | 178 409 | 1 764 551 |
| Coût API — $ / € | 53,30 / 48,87 | 45,64 / 41,84 | 22,34 / 20,48 | 15,43 / 14,15 | 26,34 / 24,15 | **163,05 / 149,49** |

« Spec » compte les maquettes des questions P ; « Implémentation », les deux SDD, leurs revues, les deux revues d'ensemble, la correction de la première et l'essai au jeu lancé ; « Fin de vague », les deux skills, les tests manuels et la mesure elle-même, comptée en partie. Les étapes sont attribuées par la description de chaque agent ; le temps actif des étapes est cumulé et dépasse la durée réelle.
