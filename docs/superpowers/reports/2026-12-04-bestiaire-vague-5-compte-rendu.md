# Vague 5 — `0.6.5` — le tier 2 — compte rendu

**Branche** : `feat/v0.6.5-bestiaire-tier-2` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B164 à B183, §1.16, §1.17) · **Spec** : [tier 2](../specs/2026-12-03-p05-bestiaire-tier-2-design.md) ([vérifications](../specs/2026-12-03-p05-bestiaire-tier-2-design-verifications.md)) · **Plans** : [partie 1](../plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md) ([vérifications](../plans/2026-12-04-p05-bestiaire-tier-2-partie-1-verifications.md)), [partie 2](../plans/2026-12-04-p05-bestiaire-tier-2-partie-2.md) ([vérifications](../plans/2026-12-04-p05-bestiaire-tier-2-partie-2-verifications.md)) · **Questions du propriétaire** : [maquettes](../../presentations/2026-12-04_vague_5_questions_p/index.html)

*Ce compte rendu a été ouvert le 04/12, à la fin du plan de la partie 1, et clos le même jour, la vague livrée sur branche. La méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6, lue pour ce chantier par son [README](../../chantiers/chantier_bestiaire/README.md).*

## 0. Pour le propriétaire

**Le principe** : le deuxième rang des ennemis, à partir de l'acte 6 — six neufs (le Rat alpha et sa meute, le Zombie enragé, le Loup des ombres, le Voleur des cryptes, le Golem d'argile, la Harpie) et le Squelette, redessiné, qui pose la Faiblesse. Chacun apporte son mécanisme : l'invocation et la meute, plusieurs coups, le Brise-armure, l'Armure d'un ennemi qui retombe à son tour, Faiblesse et Vulnérable posés sur le héros, le choix d'intention (au tirage, ou sous condition). Une règle change pour tout le monde : un statut vieillit à la fin du tour de son porteur (B167).

**À tester d'abord**, par risque (le [cahier des tests manuels](2026-12-04-bestiaire-vague-5-tests-manuels.md), T1 à T12, en tient l'ordre ; le menu de debug y mène, acte 6 puis « Faire apparaître ») :

1. **Le Loup et le Golem** (T1, T2) : le texte agrégé de deux coups et le critique du seul dernier coup (B183) ; l'Armure du Golem qui retombe sans un mot, branche différée comprise.
2. **L'alpha et sa meute** (T3 à T5) : les rats à droite puis à gauche, l'alpha qui réinvoque, un rat mort qui ne déclenche ni *Frénésie* ni le *Croc*, les orphelins.
3. **Deux points à voir de vos yeux** :
   - **Ferveur gagne un tour** (O2, T9) : sa Puissance « pendant 2 tours », gagnée en phase ennemie, sert désormais deux tours du héros au lieu d'un — B167 appliquée à la lettre ; la garder à un tour amenderait B167.
   - **Le Squelette garde son prix** hors de la règle de B130 (A34, T10) : 50 XP et 15 or, là où la formule des dix-sept donnerait 55 et 16, comme l'Orc.

**Vu dans le jeu lancé** (le build web de debug, dans Edge sans tête, 1920 × 1080) : le registre se charge sans faute ; le Rat alpha (« +1 » violet) et le Loup (« 3×2 ») sur l'arc d'un combat de l'acte 1, par le debug ; l'alpha invoque un Rat à son tour, le Rat paraît à côté de lui, 🐾 « +1 » sur l'un et l'autre, l'attaque du Rat à 4 par la meute ; aucune exception. Les seules erreurs de la console sont la musique absente de la copie de travail. **Rien n'a été vu sous Windows, ni au doigt, ni à l'acte 6, ni les cinq autres ennemis en jeu.**

**Les arbitrages que vous verrez** : vos quatre réponses B180 à B183 ; la pastille « 3×2 » (A5), le Brise-armure en `remove_moderator` orange (A7), Faiblesse et Vulnérable aux couleurs de B6 (A10), la retombée muette de l'Armure (A13), 🐾 « Meute » (A25), la ligne de la règle sous la phrase de la fiche (A29), l'invocation en `group_add` violet (A30), les noms anglais (A31). **Faits sans vous** : tout le reste, en autonomie `strict` ; un arrêt, levé par vous (P1 à P4, B180 à B183).

**Risques connus** : un Brise-armure contre un héros sans Armure garde sa ruée et son son d'attaque — seul le « −8 » manque (T7) ; un ennemi qui porterait *Métallisation* (le debug seul) perdrait l'affichage de son « +N » le tour où son Armure retombe (T2) ; à l'acte 6, plusieurs libellés changent de palier par l'échelle (« Attaque Lourde : 13 » pour le Squelette) ; les doses et les prix restent ceux de l'acte 1, la difficulté se reprend en vague 7 (B64).

**Rejouer l'essentiel** : `flutter test test/unit/summon_test.dart test/unit/pack_rules_test.dart test/unit/status_family_test.dart test/unit/enemy_intent_test.dart test/encounter_system_test.dart` · `dart analyze` · `bash .github/scripts/verify_version.sh 0.6.5`.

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

Le [cahier des tests manuels](2026-12-04-bestiaire-vague-5-tests-manuels.md) : 12 tests, du plus risqué au moins risqué, qui couvrent les M1 à M10 de la spec §9.2, *Ferveur* (O2) et le prix du Squelette (A34). Ses valeurs sont tirées des données et du code, à l'acte 6, aucune vue à l'écran. Résultats : **testés et validés par le propriétaire le 04/12**, 12 sur 12 ; un défaut trouvé en T3 (les ennemis tassés au centre), corrigé par B184 (§7), puis T3 et T12 rejoués.

## 4. Trouvé périmé, et pour la file

- **Pour la partie 2** : la liste « Pour le plan de la partie 2 » du plan de la partie 1 (fin du fichier), plus S8.
- **Laissés pour plus tard** (revue d'ensemble de la partie 1, triés « peuvent attendre ») : `temporaryMight()` en quatre copies dans les tests ; l'ensemble `{damage, break_armor}` écrit deux fois (`enemy_action.dart`, `intent_texts.dart`) ; des `!` (`summon!`, `weight!`, `firstWhere` sans repli) qui reposent sur le seul invariant du chargement ; un porteur de `pack` libre lu « orphelin » ; l'import circulaire `encounter_system` ↔ `pack_rules` ; le test de la règle conditionnelle qui fige « fewer than one rats » (aucun invocateur à `max` 1) ; des lignes longues et deux commentaires détachés ; quelques tests verts avant le code, gardes de non-régression (Tasks 4, 6, 7).
- **Pour un nettoyage** : `rollIntentForEnemy` (`combat_controller.dart`) n'a plus aucun appelant, ni dans `lib/` ni dans les tests (S7) — code mort antérieur à la vague, à supprimer.
- **Trouvé par la mémoire** (`f1a5e78d`) : `_patterns/03-6` cite encore `lib/ui/widgets/hud/intent_pips.dart`, un fichier déménagé avant la vague ; `_rules/04-00` dit l'ordre de la phase des charges inchangé, sans relecture contre le code ; `_patterns/04-00` (la synchronisation Flame) n'a pas été relue — à la prochaine synchronisation.
- **Le catalogue des mécanismes** n'est pas touché : la vague 4 n'y avait marqué aucun de ses mécanismes livrés ; le catalogue des ennemis, lui, renvoie les sept lignes du tier 2 à leurs données.
- **Trouvé en écrivant les tests manuels** : quatre textes de la spec que le code rend autrement, sans défaut — la règle conditionnelle par un `select` (S6), la section « Traits » de la fiche sur deux lignes, le signe moins des textes flottants en trait d'union ASCII (antérieur), et les libellés de §6.2 donnés à l'acte 1.
- **La méthode** : le rouge avant le code, demandé dans la consigne commune de chaque implémenteur, a été montré aux treize tâches des deux parties.

## 5. Les leçons

1. **Un plan de données se rejoue entier** : sans tâche à risque, les deux vérificateurs du tour 1 ont rejoué le plan de la partie 2 dans deux clones, quatorze exports et vingt-deux mutations ; il a convergé en deux tours, et ses quatre tâches de code ont été approuvées d'emblée. *Amendement proposé* : quand une partie n'a pas de tâche à risque, demander au tour 1 le rejeu de toutes ses tâches — c'est bon marché et c'est ce qui a rendu l'exécution sans correction.
2. **La revue par tâche, mesurée comme la vague 4 le demandait** (sa leçon 4) : treize tâches, deux tours de correction, tous deux à la partie 1, sur des tâches à risque (un test qui n'assurait rien ; le tirage d'un entrant) ; zéro à la partie 2. *Amendement proposé* : garder la revue par tâche pour les tâches à risque ; pour une partie de données rejouée au plan, une seule revue d'ensemble suffirait — au propriétaire de trancher.
3. **Le rouge avant le code, écrit comme une contrainte dans la consigne commune** (l'amendement de la leçon 3 de la vague 4), a été montré aux treize tâches, contre sept sur quatorze à la vague 4. *Amendement proposé* : rien — le garder.
4. **Les comptes en dur d'une spec sont incomplets** : la spec §9 en nommait un, le rédacteur du plan en a trouvé cinq de plus (fichiers d'entité, sons, images) en relançant les tests. *Amendement proposé* : à l'écriture d'une spec qui ajoute des données, chercher les comptes par un `grep` des nombres d'aujourd'hui dans `test/`, non de mémoire.
5. **Le plafond « la moitié de la spec » a gêné la correction** : le plan de la partie 2 a fini à dix octets de la limite, et chaque correction devait en retirer autant ailleurs. *Amendement proposé* : compter ce plafond en lignes, ou le laisser à l'orchestrateur quand le plan n'a aucun bloc de code.

## 6. Les statistiques de la session

**Mesuré le 04/12/2026 à 06:23**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (les questions P de la spec) · durée : 6 h 52 de bout en bout (03/12 23:29 → 04/12 06:22), dont 3 h 00 de travail de l'orchestrateur · tours de spec : 2 · tours de plan : 3 (partie 1) et 2 (partie 2)
Prix lus le 04/12 sur https://platform.claude.com/docs/en/about-claude/pricing · 1 € = 1,0827 $ (BCE, 03/12/2026, dernier cours publié à l'heure de la mesure) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 1 h 51 | 2 h 53 | 2 h 26 | 31 min | 3 h 00 | 10 h 42 |
| Agents — Opus / Sonnet | 7 / 0 | 9 / 0 | 10 / 22 | 3 / 0 | Opus 5.5 | 29 / 22 |
| Appels au modèle | 575 | 623 | 716 | 197 | 303 | 2 414 |
| Jetons traités, dont hors cache | 123,45 M, dont 3,33 M | 131,22 M, dont 4,35 M | 106,53 M, dont 4,33 M | 45,81 M, dont 0,93 M | 76,13 M, dont 1,16 M | 483,14 M, dont 14,10 M |
| Sortie (minimum) | 615 460 | 692 845 | 609 275 | 185 601 | 241 594 | 2 344 775 |
| Coût API — $ / € | 49,88 / 46,07 | 57,50 / 53,11 | 42,38 / 39,14 | 16,40 / 15,15 | 27,19 / 25,11 | **193,36 / 178,59** |

« Spec » compte l'écriture, les deux tours de vérification (dont un lancement doublé du tour 2, arrêté après un appel) et les maquettes des questions P ; « Plans », l'écriture des deux plans et leurs tours de vérification ; « Implémentation », les deux SDD, leurs revues et re-revues, la vérification finale de la partie 1, les deux revues d'ensemble, la correction de la première et l'essai au jeu lancé ; « Fin de vague », `memory-bank-sync`, les tests manuels et la mesure elle-même, comptée en partie. Les patch notes, écrites sans agent, sont dans la colonne de l'orchestrateur. Les étapes sont attribuées par la description de chaque agent ; le temps actif des étapes est cumulé (écarts de moins de 10 min entre deux messages) et dépasse la durée réelle.

## 7. Corrections du 04/12/2026

**Trouvé au test par le propriétaire** (T3, défaut 1 du cahier) : après l'invocation d'un rat par l'alpha, tous les ennemis se rapprochaient au centre. **La cause** est la règle de l'arc (B104, `0.6.3`), que la vague déclenche pour la première fois en jeu, et non le code de la vague : à six, il manquait 7 px entre le Zombie et le Voleur, et tout le groupe passait côte à côte, centré, ses bords rentrés de 200 px. Rejoué au calcul sur les silhouettes des sprites livrés : les positions des captures.

**La décision** : B184, qui amende B104, tranchée par le propriétaire sur schéma — l'arc garde ses bords, chaque paire reçoit son écart plus une part égale du reste ; le côte à côte ne vient que si même l'arc ajusté ne tient plus (cadrage §1.17, spec §1.1, `f7581ecc`).

**La correction** : un implémenteur, sur des valeurs attendues calculées à part par l'orchestrateur ; une revue indépendante, approuvée (douze mutations, dix tuées), dont les deux mineurs sont ajoutés — le partage égal prouvé là où les besoins diffèrent, la limite où l'arc ajusté cède (`8cbecc8f`, `46a06eea`). Quatre tests réécrits : cinq Orcs et le Rat parmi les Orcs tiennent désormais sur l'arc ; le test de stabilité passe à six entités pour rester côte à côte. **2461 → 2465** tests verts, `dart analyze` propre. La note `0.6.5` gagne une amélioration (`e012969c`, `verify_version.sh 0.6.5` cohérent) ; la mémoire complète ADR-129 et renvoie ADR-125 à lui (`a8890591`).

**Non vu dans le jeu lancé** : la correction n'est prouvée que par le calcul ; T3 et T12 sont à rejouer. **Trouvé périmé par la mémoire, laissé** : `_patterns/03-6`, ligne 20, dit `repositionEnemies` « de 1 à 5 » ennemis ; la description d'ADR-125 dit encore le côte à côte ; `activeContext.md` est à 237 lignes sur 240, la prochaine passe archivera.

**Mesuré le 04/12/2026 à 14:35**, avant le commit de cette section — durée : 25 min de bout en bout (14:09 → 14:35), sans arrêt · prix et cours ceux de §6 (1 € = 1,0827 $, BCE, 03/12/2026, dernier cours publié à l'heure de la mesure) · suppléments : aucun

| | Correction et revue | Mémoire | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|
| Temps actif | 17 min | 3 min | 25 min | 45 min |
| Agents — Opus / Sonnet | 1 / 1 | 1 / 0 | Opus 5.5 | 2 / 1 |
| Appels au modèle | 38 | 24 | 76 | 138 |
| Jetons traités, dont hors cache | 3,81 M, dont 0,33 M | 3,13 M, dont 0,15 M | 16,84 M, dont 0,30 M | 23,77 M, dont 0,79 M |
| Sortie (minimum) | 29 785 | 19 127 | 56 282 | 105 194 |
| Coût API — $ / € | 2,22 / 2,05 | 1,64 / 1,52 | 6,39 / 5,90 | **10,26 / 9,47** |

La note de version, écrite sans agent, est dans la colonne de l'orchestrateur ; le temps actif des colonnes est cumulé et dépasse la durée réelle.
