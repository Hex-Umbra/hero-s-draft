# Vague 4 — `0.6.4` — le tier 1 — compte rendu

**Branche** : `feat/v0.6.4-bestiaire-tier-1` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B53 à B58, B129 à B145, §1.6, §1.12, §1.13) · **Spec** : [tier 1](../specs/2026-12-01-p05-bestiaire-tier-1-design.md) ([vérifications](../specs/2026-12-01-p05-bestiaire-tier-1-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-12-01-p05-bestiaire-tier-1-partie-1.md) ([vérifications](../plans/2026-12-01-p05-bestiaire-tier-1-partie-1-verifications.md)) · [partie 2](../plans/2026-12-01-p05-bestiaire-tier-1-partie-2.md) ([vérifications](../plans/2026-12-01-p05-bestiaire-tier-1-partie-2-verifications.md)) · **Questions du propriétaire** : [maquettes](../../presentations/2026-12-01_vague_4_questions_p/index.html)

*Ce compte rendu a été ouvert le 01/12, à la fin du plan de la partie 1. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

*À écrire en 3.8, la vague terminée.*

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

*À écrire en 3.8.*

## 4. Trouvé périmé, et pour la file

- **Pour la partie 2** : étendre le parcours `chaque intention de chaque ennemi livre est lue` (`enemy_intent_test.dart`) aux ripostes des ennemis livrés ; la règle de B130 et le +6 du Gobelin sur les vraies données ; la règle stricte des sprites des héros gardée après l'amendement de `_spriteFaults`.
- **Laissés pour plus tard** (revue d'ensemble de la partie 1) : le message de refus de `place` imprime une chaîne sans guillemets ; un trait forcé à 0 % par le debug ne refait pas l'aller-retour JSON (`CombatState.fromJson` sans appelant) ; `morePill` ancré sur la troisième icône (injoignable : deux traits au plus) ; la composition « statuts + butin, traits à part » écrite deux fois ; le repli `Random()` de `StrikeLedger` sans lecteur (imposé par D6) ; quelques cas de test seulement plus serrés (le +6 du vol de vie, l'ordre de deux traits, la garde du debug).
- **La méthode** : aux Tasks 2 à 5, 7 et 8, l'implémenteur a écrit le code avant les tests, sans rouge observé ; les revues ont vérifié que les tests discriminent. La Task 6, à qui le rouge était demandé nommément, l'a montré.
