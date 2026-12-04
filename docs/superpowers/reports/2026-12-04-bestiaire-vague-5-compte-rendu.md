# Vague 5 — `0.6.5` — le tier 2 — compte rendu

**Branche** : `feat/v0.6.5-bestiaire-tier-2` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B164 à B183, §1.16, §1.17) · **Spec** : [tier 2](../specs/2026-12-03-p05-bestiaire-tier-2-design.md) ([vérifications](../specs/2026-12-03-p05-bestiaire-tier-2-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md) ([vérifications](../plans/2026-12-04-p05-bestiaire-tier-2-partie-1-verifications.md)), [partie 2](../plans/2026-12-04-p05-bestiaire-tier-2-partie-2.md) ([vérifications](../plans/2026-12-04-p05-bestiaire-tier-2-partie-2-verifications.md)) · **Questions du propriétaire** : [maquettes](../../presentations/2026-12-04_vague_5_questions_p/index.html)

*Ce compte rendu a été ouvert le 04/12, à la fin du plan de la partie 1. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

*À compléter à la fin de la vague (3.8).* Deux points déjà acquis, à porter ici :

- **Ferveur gagne un tour** (O2) : sa Puissance « pendant 2 tours », gagnée en phase ennemie, sert désormais deux tours du héros au lieu d'un — B167 appliquée à la lettre ; la garder à un tour amenderait B167. Un test manuel la montrera.
- **Le Squelette garde son prix** hors de la règle de B130 (A34) : son XP et son or ne suivent pas la formule des dix-sept, comme l'Orc.

## 1. La branche et ses chiffres

| Plan | Commits de code | Tests | `dart analyze` | Superpowers | Claude Code |
|:---|:---|:---|:---|:---|:---|
| Partie 1 — les mécanismes du tier 2, sur des ennemis de test, sans donnée neuve | 11 commits (`492ef761..5e1fb99a`), écrits après le plan `cc83fa6f` ; une revue par tâche — six approuvées d'emblée, deux après un tour de correction (Tasks 4 et 7) ; revue d'ensemble « prête avec corrections » et sa correction (`5e1fb99a`) ; la vague s'ouvre sur `a8d1468c` | 2337 → **2455** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |
| Partie 2 — les sept sprites, les trois points de S8, le Squelette et les six ennemis du tier 2 | 5 commits (`d0d68b5a..b9750cf4`), écrits après le plan `0e3a0d94` ; une revue par tâche — les quatre approuvées d'emblée ; la vérification finale (Task 5) jouée par l'orchestrateur, contrôles seuls ; revue d'ensemble « prête », deux commentaires corrigés (`b9750cf4`) | 2455 → **2461** | `No issues found!` | 7.0.0, `bb92a77` | 2.1.319 |

## 2. Les arbitrages

Une ligne par arbitrage. Les options écartées sont dans les fichiers de vérifications de la spec et du plan.

### 2.1. La spec, et l'arrêt

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 à A5 | Plusieurs coups : écriture, plancher, résolution, complément, pastille | T (A5 **visible**) | `hits` sur `damage` ; aucun plancher par coup ; la boucle dans `StrikeHeroStrategy` ; aucun complément ; « 3×2 » | 1, 4, 5, 7 |
| A6 à A8 | Le Brise-armure ; sa pastille ; le perce-armure | T (A7 **visible**) | Retire l'armure, sans dégâts ni calcul ; `remove_moderator` orange ; la rune `piercing` laissée | 1, 4, 6, 7 |
| A9, A10 | Faiblesse et Vulnérable sur le héros ; leurs couleurs | T (A10 **visible**) | La ligne de suivi étendue ; les couleurs de B6 | 1, 4, 5 |
| A11 à A13 | Où vieillit un statut ; quand retombe l'armure ennemie ; ce qu'on en voit | T (A13 **visible**) | Les périodiques où ils agissent, les durables en fin de tour du porteur ; l'armure au début du tour de l'ennemi ; une retombée muette | 1, 5 |
| A14 à A22 | L'invocation : effet, donnée, échelle, marqueur, place, prix, entrée, pas, gardes | T | `summon` (`enemyId`, `value`, `max`) résolu au registre ; l'échelle du combat ; `summonerId` ; l'empreinte ; le prix de l'invoqué ajouté ; à côté de l'invocateur ; `phaseActorIds` ; ADR-122 | 1, 4, 5 |
| A23 à A25 | Le lien de meute ; `chance` des traits ; sa lecture | T (A25 **visible**) | Une aura sur l'instance ; `ChanceTrait` à part ; 🐾 « Meute » | 1, 5 |
| A26 à A29 | Le choix d'intention ; la condition ; le dé ; la règle de la fiche | T (A29 **visible**) | `weight` ou `when` ; `can_summon` ; `intentRandomProvider` ; une ligne sous la phrase | 1, 4, 5 |
| A30 à A35 | La pastille d'invocation ; ids et noms anglais ; l'export des sprites ; les tests sur `enemies.first` ; le Squelette | T (A30, A31 **visibles**) | `group_add` violet ; ids sans article ; laissés ; le Squelette repris, hors de B130 | 1, 5, 7, 8 |
| O1 à O5 | La classe de ce que B confie à la spec ; *Ferveur* ; la ROADMAP et les catalogues ; la mise en scène des coups neufs ; la règle de la fiche | T, P | Tranché et marqué visible ; lecture tenue ; ROADMAP non touchée, catalogues en 3.8 ; P4 ouverte ; P1 reprise | 1, 5, 6, 7 |
| B180 à B183 | Les quatre questions P de la spec (P1 à P4) | P | **Tranchées par le propriétaire le 04/12**, « Tout recommandé », sur maquettes | — |

### 2.2. Le plan de la partie 1

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1 à D17 | Les familles de statuts ; leur lieu ; l'ordre de la retombée ; « combat fini » ; l'échelle ; `PackRules` ; l'empreinte des instances ; l'aller-retour de l'invoqué ; `resolveSummons` ; `arcOrder` ; `ChanceTrait` ; le rôle par défaut ; le plateau du tirage ; le tirage pondéré ; le dé ; le compte de l'infobulle ; la retombée muette | T | Consignés au plan, confirmés ; **D13 reformulé à l'exécution** (S3) | 1, 5, 6, 8 |
| O6 | L'anglais de l'invocation pour `value` > 1 ; la règle à trois options | T | Invisibles en `0.6.5`, écrits comme la spec les donne | 7 |

### 2.3. Les décisions de SDD, partie 1

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S1 | Pas de worktree et l'étape `finishing-a-development-branch` sautée — consigne du propriétaire et garde-fou du chantier (orchestration §6), le plan le dit en tête | Rien : la branche est déjà isolée |
| S2 | Le scan d'avant l'exécution ne relève aucun conflit neuf — les trois tours de vérification du plan avaient couvert les paires de tâches | La boucle de revue par tâche l'aurait rattrapé |
| S3 | L'entrant de la réserve tire sur `[...restants, ...entrants]`, lui compris, et non sur le seul plateau restant (D13) : c'est le plateau où il arrive, comme à l'ouverture, et la garde des six ennemis de `can_summon` doit le compter — confirmé par la revue d'ensemble (§5.6 de la spec : `state.enemies` au moment du tirage) | Un alpha entré sur un plateau de six annoncerait une invocation sans effet |
| S4 | Le test 8 de la Task 7, imposé par le plan et qui ne gardait rien, est rendu discriminant (un état périmé de six ennemis avant l'ouverture) : seul garde du tirage à l'ouverture, que la spec nomme | Un test plus long, rien d'autre |
| S5 | `spawnEnemy` (debug) tire sur le plateau d'arrivée, corrigé dans la Task 7 bien que hors de sa fiche : A27 exclut l'annonce d'une invocation sans effet et nomme le debug ; une assertion le garde | Une ligne hors fiche |
| S6 | La phrase de la règle conditionnelle écrit son nombre par un `select` ICU sur une chaîne (« un », « deux », « trois », sinon le chiffre) : `flutter gen-l10n` refuse `=3` dans un `plural` ; les textes rendus sont ceux de la spec | Un paramètre `String` là où un entier était attendu, à reprendre si un second lecteur apparaît |
| S7 | La correction d'ensemble prend trois textes (le nom d'un test qui documentait la mauvaise règle de S3 ; la doc de `setTraitChance` ; un test qui enracinait `rollIntentForEnemy`, méthode sans lecteur, réécrit sur `rollIntent`) ; la méthode elle-même, antérieure, reste | Une méthode morte de plus survit jusqu'à un nettoyage |
| S8 | Trois fragilités inatteignables en `0.6.5` vont au plan de la partie 2 : supprimer le rappel Flame `onEnemyKilled` mort ; deux fautes de `pack` dans `resolveSummons` (un porteur qui n'invoque pas, un invoqué qui en porte un) ; décider de l'écriture des acteurs dans `enemyActions` | La partie 2 en hérite |

### 2.4. Le plan de la partie 2

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| D1 à D4 | L'ordre des tâches ; le contrôle strict des sprites ; où l'export et l'arc écrivent ; la relecture dans l'arc | T | Sprites, S8, Squelette, puis les six ; un test strict neuf sur les sept ids ; `build/` ; `creature_arc.py` sur les sources | spec §10, §4.8, 7, 8 |
| D5 à D7 | Les trois points de S8 : l'écriture des acteurs ; les fautes de `pack` ; le rappel Flame `onEnemyKilled` | T | Au premier pas du générateur, gardé par un test ; une faute par fautif dans `resolveSummons` ; le rappel retiré | 1 (A21), 5, 6 |
| D8 à D10 | Le parcours des ennemis devant l'invocation ; le test de B130 ; l'ordre des clés | T | Chaque intention lue portée par son ennemi ; réécrit deux fois ; celui de l'alpha au §4.1 | spec §4.1, 6, 8 |
| O7, O8 | D'où se lit le contrôle « aucun diff » ; ce qui garde un sprite remplacé lu périmé | T | Du parent du commit de la Task 1 ; la taille de chaque image dans le test strict | 8 |

### 2.5. Les décisions de SDD, partie 2

| # | Décision | Si c'est faux |
|:---|:---|:---|
| S9 | S1 reconduite : pas de worktree, l'étape `finishing-a-development-branch` sautée | Rien : la branche est déjà isolée |
| S10 | Le scan d'avant l'exécution ne relève aucun conflit ; une note portée au dispatch de la Task 4 (les lignes de `flame_image_prefix_test.dart` glissent d'une ligne après la Task 2 : chercher par contenu) | Un implémenteur cherche une ligne une minute |
| S11 | La Task 5, faite de contrôles seuls, est jouée par l'orchestrateur et non par un implémenteur : chaque commande du plan rejouée, toutes conformes, 2461 verts | Rien : aucun code n'y est écrit |
| S12 | Les deux mineurs de la revue d'ensemble (deux commentaires inexacts) corrigés directement par l'orchestrateur, sans re-revue : aucune ligne de code ne change | Un commentaire à reprendre |

## 3. Les tests manuels

*À écrire à la fin de la vague (3.8).*

## 4. Trouvé périmé, et pour la file

- **Pour la partie 2** : la liste « Pour le plan de la partie 2 » du plan de la partie 1 (fin du fichier), plus S8.
- **Laissés pour plus tard** (revue d'ensemble de la partie 1, triés « peuvent attendre ») : `temporaryMight()` en quatre copies dans les tests ; l'ensemble `{damage, break_armor}` écrit deux fois (`enemy_action.dart`, `intent_texts.dart`) ; des `!` (`summon!`, `weight!`, `firstWhere` sans repli) qui reposent sur le seul invariant du chargement ; un porteur de `pack` libre lu « orphelin » ; l'import circulaire `encounter_system` ↔ `pack_rules` ; le test de la règle conditionnelle qui fige « fewer than one rats » (aucun invocateur à `max` 1) ; des lignes longues et deux commentaires détachés ; quelques tests verts avant le code, gardes de non-régression (Tasks 4, 6, 7).
- **Pour un nettoyage** : `rollIntentForEnemy` (`combat_controller.dart`) n'a plus aucun appelant, ni dans `lib/` ni dans les tests (S7) — code mort antérieur à la vague, à supprimer.
- **La méthode** : le rouge avant le code, demandé dans la consigne commune de chaque implémenteur, a été montré aux neuf tâches.

## 5. Les leçons

*À écrire à la fin de la vague (3.8).*

## 6. Les statistiques de la session

*À mesurer à la fin de la vague (3.8).*
