# Vague 6 — `0.6.6` — le tier 3 — compte rendu

**Branche** : `feat/v0.6.6-bestiaire-tier-3` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B185 à B198, §1.18 à §1.20) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S6, S7](../../chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md) · **Fiche** : [vague 6](../../chantier_bestiaire/vague_6_tier_3.md) · **Méthode** : la méthode allégée, à l'essai ([README du chantier](../../chantier_bestiaire/README.md) §6)

*Ce compte rendu a été ouvert le 05/12, à la fin de la partie 1 (les mécanismes). Il se complète à la fin de la partie 2, et se clôt quand la vague est livrée sur branche.*

## 0. Pour le propriétaire

*À écrire à la clôture.*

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

*À écrire à la clôture.*

## 4. Trouvé périmé, et pour la file

- **Le prix de l'Orc à B193** (81,9) est un chiffre dérivé mal mesuré : le code et son test donnent 75,9 (L1). Le cadrage est à corriger par le propriétaire ; aucun fichier n'en dépend.
- `enemy_intents_panel.dart`, que la fiche de la vague donnait à lire, n'existe plus depuis B108.

## 5. Les leçons

*À écrire à la clôture.*

## 6. Les statistiques de la session

*À mesurer à la clôture.*
