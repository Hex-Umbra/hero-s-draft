# 📇 Sommaire thématique de `docs/`

**Rôle** : retrouver, pour un sujet donné, **tous** les documents qui le concernent et dans quel
ordre ils ont été écrits. C'est un index de navigation — il ne contient **aucun fait**, uniquement
des liens. Si tu cherches une réponse plutôt qu'un document, la table de `CLAUDE.md` (§Documentation
Map) t'oriente plus vite.

**Dernière mise à jour** : 2026-10-13

---

## Comment lire ce document

Chaque sujet suit la même chaîne. Tous les documents n'en parcourent pas tous les maillons.

| Maillon | Où il vit | Ce que ça veut dire |
|:---|:---|:---|
| 🔍 **Exploration** | `possible_upgrades/` | Exploré, **pas tranché**. Aucune valeur d'engagement. |
| 📊 **Analyse** | `analysis_reports/` | Diagnostic vérifié contre le code, sans proposition. |
| 📐 **Conception** | `superpowers/specs/` | Design validé, **non implémenté**. |
| 🔨 **Plan** | `superpowers/plans/` · `implementation_plans/` | Découpage TDD prêt à exécuter. |
| ✅ **Livré** | `.obsidian_vault/_adr/` | La décision et ses preuves dans le code. |
| 📝 **Compte rendu** | `superpowers/reports/` | Ce qu'une vague a livré sur sa branche : arbitrages, cahier de test manuel. |
| 📖 **Suivi** | `suivi_vagues_chantier/` | Le récit non technique d'un chantier livré par vagues : un fichier par chantier, une section par vague. |
| 🗄️ **Archive** | `archives/` · `*/_archives/` · `implementation_plans/done/` | **Lecture seule.** Valeur historique uniquement. |

> [!WARNING]
> Un document archivé ou ancien **n'est pas une source fiable sur l'état actuel du code**. La
> ROADMAP impose de re-vérifier toute fiche non re-mesurée depuis plus d'une semaine avant de
> l'ouvrir (`ROADMAP.md` §10.4). Les documents signalés ⚠️ ci-dessous ont des erreurs **connues et
> documentées** — ne pas s'y fier sans re-mesure.

---

## 1. Héros, classes & cartes

*Sujet actif. Programme **P-40 → P-44** de [`ROADMAP.md`](ROADMAP.md) §4.*

| | Document | Date |
|:---:|:---|:---|
| 📊 | [État des lieux — roster de héros & catalogue de cartes](analysis_reports/05082026_etat_des_lieux_heros_et_cartes_Opus5.md) | 05/08/2026 |
| 🔍 | [Brainstorm v3 — héros, cartes et économie de deck, après les décisions du 22/09](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) — **base des specs de P-42, P-43 et P-44** ; remplace le brainstorm du 05/08 ; **source de vérité des décisions du chantier** : 76 décisions acquises au 03/11, chantier E découpé en cinq lots (§11), six passes de cohérence, méthode par vagues (D69, amendée par D70, complétée par D71, D73 et D74) | 22/09/2026 |
| 🔍 | [Revue du brainstorm v3 — cohérence, vérification contre le code, passage en spec](possible_upgrades/29-09-2026_revue_brainstorm_v3_heros_et_cartes_Fable5.md) — 35 références vérifiées, corrections à apporter, idées du game designer ; **verdict : le chantier « Économie unifiée » est prêt pour spec après corrections, les évolutions de signature et le catalogue ne le sont pas** ; §11 : seconde passe du 30/09 après D36-D49, tout appliqué (D50-D55) ; §12 : troisième passe après D56-D64, propagation propre, tout appliqué (D65-D67) ; §13 : quatrième passe après D65-D67 en session neuve, propagation propre, tout appliqué (D68) ; §14 : cinquième passe du 01/10, sur le fichier d'orchestration avant la vague 1 — 26 constats, trois arbitrages, tout appliqué (D70, D71) ; §15 : sixième passe du 01/10, l'orchestration corrigée rejouée avant la vague 1 — porte d'entrée jouée, simulation relancée, 26 constats, trois arbitrages, tout appliqué (D72 à D74) ; §16 : contrôle ciblé du 01/10 sur le texte neuf de la sixième passe — 15 constats, un arbitrage, tout appliqué (D75) | 29/09/2026 |
| 🔍 | [Simulation D26 — l'économie de deck du brainstorm v3, sur 15 actes](possible_upgrades/30-09-2026_simulation_D26_economie_Fable5.md) — 2 700 runs, 16 leviers ; ses contradictions et valeurs sont arbitrées en D56-D64 du brainstorm ; §7 : relance à k = 2 après D59, aucune conclusion ne bouge (D67) | 30/09/2026 |
| 🔍 | [Orchestration — le chantier « Économie unifiée et catalogue », de `0.5.2` à `0.6.0`, vague par vague](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) — **fait foi pour le déroulé** : neuf vagues, dont huit livrent une version (`0.5.3` à `0.6.0`, `0.5.9` ajoutée le 03/11 par D76 pour les charges élémentaires), puis une session de clôture — **chantier clos le 19/11/2026** ; une session et un orchestrateur par vague ; journal d'avancement, cycle d'une vague (spec et plan vérifiés en boucle, implémentation déléguée, skills, arrêt pour le test et le tag du propriétaire), arbre de décision, garde-fous, fiches de vague, **le prompt unique qui lance une vague** et celui d'une session de correction ; corrigé le 01/10 après la cinquième puis la sixième passe de revue, et après un contrôle ciblé | 01/10/2026 |
| 📖 | [Suivi des vagues — Économie unifiée et catalogue](suivi_vagues_chantier/economie_unifiee_et_catalogue.md) — ce que chaque vague apporte au jeu, et pourquoi : le récit non technique du chantier, une section par vague livrée, écrite par la vague elle-même (D71), et le bilan du chantier, écrit à sa clôture le 19/11/2026 | 01/10/2026 |
| 🔍 | [Brainstorm — évolution du roster & du catalogue](analysis_reports/05082026_brainstorm_heros_et_cartes_Opus5.md) *(remplacé par la v3 ; historique)* | 05/08/2026 |
| 🔍 | [Idées améliorations classe et cartes](Idées%20améliorations%20classe%20et%20cartes.md) *(notes du propriétaire)* | 05/08/2026 |
| 📐 | [S2 — Identité de classe *(P-41)*](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md) | 07/08/2026 |
| 📐 | [Réorganisation des données — un fichier par entité *(P-48)*](superpowers/specs/2026-09-04-reorganisation-donnees-un-fichier-par-entite-design.md) | 04/09/2026 |
| 🔨 | [P-48 — Plan des lots 1 et 2](superpowers/plans/2026-09-04-reorganisation-donnees-lots-1-2.md) *(livrés)* | 04/09/2026 |
| 🔨 | [P-48 — Plan du lot 3](superpowers/plans/2026-09-04-reorganisation-donnees-lot-3.md) *(la migration ; livré)* | 04/09/2026 |
| 📐🔨 | [Création guidée & identité de classe en donnée](superpowers/specs/2026-09-08-editeur-de-contenu-creation-guidee-design.md) · [plan](superpowers/plans/2026-09-08-editeur-de-contenu-creation-guidee.md) *(livré ; voir aussi §16)* | 08/09/2026 |
| 🔍 | [Filtre de classe manquant sur deux pools de cartes](possible_upgrades/08-09-2026_filtre_cartes_de_classe_Opus5.md) *(→ P-42)* | 08/09/2026 |
| 📐🔨 | [P-40 bloc 2 — Trois bugs de cartes et de forge](superpowers/specs/2026-09-15-p40-bloc-2-cartes-et-forge-design.md) · [plan](superpowers/plans/2026-09-15-p40-bloc-2-cartes-et-forge.md) | 15/09/2026 |
| 🔨 | [P-41 — Plan du lot A](superpowers/plans/2026-09-16-p41-lot-a-passage-unique-scission-migration.md) *(passage unique, scission des puissances, migration de sauvegarde)* | 16/09/2026 |
| 🔨 | [P-41 — Plan du lot B, partie 1](superpowers/plans/2026-09-17-p41-lot-b-partie-1-puissance.md) *(la Puissance, orientée par la classe, à comportement identique)* | 17/09/2026 |
| 🔨 | [P-41 — Plan du lot B, partie 2](superpowers/plans/2026-09-17-p41-lot-b-partie-2-identite-de-classe.md) *(orientations, conversion d'armure, les neuf passifs, stats de départ)* | 17/09/2026 |
| 🔨 | [P-41 — Plan du lot C, partie 1](superpowers/plans/2026-09-18-p41-lot-c-partie-1-recompenses-data-driven.md) *(les huit récompenses de niveau deviennent de la donnée)* | 18/09/2026 |
| 🔨 | [P-41 — Plan du lot C, partie 2](superpowers/plans/2026-09-18-p41-lot-c-partie-2-filtre-et-ecran-de-selection.md) *(filtre d'Affinité, retrait de `baseDamage`, orientation et règle en clair, choix du passif)* | 18/09/2026 |
| 🔨 | [P-41 — Plan du lot D, partie 1](superpowers/plans/2026-09-20-p41-lot-d-partie-1-tutoriel.md) *(le tutoriel : choix du passif, étape « Armure » sous les règles de la classe)* | 20/09/2026 |
| 🔨 | [P-41 — Plan du lot D, partie 2](superpowers/plans/2026-09-20-p41-lot-d-partie-2-console-de-debug.md) *(validation de `statRules`, passif garanti à la création guidée, récompenses éditables, menu de debug)* | 20/09/2026 |
| 📐🔨 | [P-49 — Passifs partagés](superpowers/specs/2026-09-16-p49-passifs-partages-design.md) · [plan](superpowers/plans/2026-09-16-p49-passifs-partages.md) *(éligibilité déclarée par le passif, point d'accès unique, Maîtrise hybride)* | 16/09/2026 |
| 📐🔨 | [P-43 E0 — Une Puissance par source et le `ratio` de conversion](superpowers/specs/2026-10-01-p43-e0-puissance-par-source-et-ratio-design.md) · [plan](superpowers/plans/2026-10-01-p43-e0-puissance-par-source-et-ratio.md) *(vague 1, `0.5.3` ; D36, D37)* | 01/10/2026 |
| 📐🔨 | [P-43 E1 — Le moteur de runes data-driven](superpowers/specs/2026-10-02-p43-e1-moteur-de-runes-design.md) · [plan](superpowers/plans/2026-10-02-p43-e1-moteur-de-runes.md) *(vague 1, `0.5.3` ; D27, D33, D44, D51, D61, D68, D72, D75, G1, G2)* | 02/10/2026 |
| 📝 | [Compte rendu de la vague 1 — `0.5.3`, E0 et E1](superpowers/reports/2026-10-02-economie-et-catalogue-vague-1-compte-rendu.md) *(arbitrages, décisions d'exécution, cahier de test manuel, simulation, statistiques de la session)* | 02/10/2026 |
| 📐🔨 | [P-43 E2 — Fusion = forge](superpowers/specs/2026-10-02-p43-e2-fusion-forge-design.md) · [plan, partie 1](superpowers/plans/2026-10-02-p43-e2-fusion-forge-partie-1.md) · [plan, partie 2](superpowers/plans/2026-10-02-p43-e2-fusion-forge-partie-2.md) *(vague 2, `0.5.4` ; D3, D5, D6, D13, D14, D20, D22, D28, D39, D46, D48, D63, D65, D68 ; deux parties)* | 02/10/2026 |
| 📝 | [Compte rendu de la vague 2 — `0.5.4`, E2](superpowers/reports/2026-10-02-economie-et-catalogue-vague-2-compte-rendu.md) *(arbitrages de la spec et des plans, décisions d'exécution, cahier de test manuel, simulation, statistiques de la session)* | 02/10/2026 |
| 📐🔨 | [P-43 E3 — Trouvaille et progression](superpowers/specs/2026-10-03-p43-e3-trouvaille-et-progression-design.md) · [plan, partie 1](superpowers/plans/2026-10-03-p43-e3-trouvaille-et-progression-partie-1.md) · [plan, partie 2](superpowers/plans/2026-10-04-p43-e3-trouvaille-et-progression-partie-2.md) *(vague 3, `0.5.5` ; D1, D2, D11, D23, D24, D25, D31, D42, D43, D47, D57, D58, D59, D60, D62, D63, D67 ; deux parties)* | 03/10/2026 |
| 📝 | [Compte rendu de la vague 3 — `0.5.5`, E3](superpowers/reports/2026-10-04-economie-et-catalogue-vague-3-compte-rendu.md) *(arbitrages de la spec et des plans, décisions d'exécution, cahier de test manuel, simulation, statistiques de la session)* | 04/10/2026 |
| 📝 | [Compte rendu de la vague 4 — `0.5.6`, E4](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-compte-rendu.md) *(essai mesuré d'ADR-108 : arbitrages, décisions de SDD, tests manuels en fichier voisin, statistiques)* | 16/10/2026 |
| 📝 | [Tests manuels de la vague 4 — `0.5.6`, E4](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-tests-manuels.md) *(21 tests, du plus risqué au moins risqué ; rempli par le propriétaire)* | 16/10/2026 |
| 📐🔨 | [P-43 E4 — Les signatures en compétences de classe](superpowers/specs/2026-10-15-p43-e4-signatures-design.md) · [vérifications](superpowers/specs/2026-10-15-p43-e4-signatures-design-verifications.md) · [plan, partie 1](superpowers/plans/2026-10-15-p43-e4-signatures-partie-1.md) · [vérifications](superpowers/plans/2026-10-15-p43-e4-signatures-partie-1-verifications.md) · [plan, partie 2](superpowers/plans/2026-10-16-p43-e4-signatures-partie-2.md) · [vérifications](superpowers/plans/2026-10-16-p43-e4-signatures-partie-2-verifications.md) *(vague 4, `0.5.6` ; D7, D28, D41, D49, D53 ; deux parties ; essai mesuré d'ADR-108)* | 15/10/2026 |
| 📝 | [Compte rendu de la vague 5 — `0.5.7`, tranche 1 et P-44 lot 1](superpowers/reports/2026-11-03-economie-et-catalogue-vague-5-compte-rendu.md) *(arbitrages, décisions de SDD des trois parties, D77, tests manuels en fichier, leçons, statistiques ; fermé le 04/11)* | 03/11/2026 |
| 📝 | [Tests manuels de la vague 5 — `0.5.7`, tranche 1 et P-44 lot 1](superpowers/reports/2026-11-04-economie-et-catalogue-vague-5-tests-manuels.md) *(41 points, du plus risqué au moins risqué ; rempli par le propriétaire)* | 04/11/2026 |
| 📝 | [Tri des tests d'écran — D77](superpowers/reports/2026-11-04-vague-5-tri-des-tests-d-ecran.md) *(1916 → 1524 : fichier par fichier, ce qui reste et la règle qu'il garde, cas limites, corrections après vérification)* | 04/11/2026 |
| 📐🔨 | [P-42 tranche 1 et P-44 lot 1 — Trois lots de cartes, la profondeur, les évolutions de signature](superpowers/specs/2026-10-25-p42-tranche-1-p44-lot-1-design.md) · [vérifications](superpowers/specs/2026-10-25-p42-tranche-1-p44-lot-1-design-verifications.md) · [plan, partie 1](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-1.md) · [vérifications](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-1-verifications.md) · [plan, partie 2](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-2.md) · [vérifications](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-2-verifications.md) · [plan, partie 3](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-3.md) · [vérifications](superpowers/plans/2026-11-03-p42-tranche-1-p44-lot-1-partie-3-verifications.md) *(vague 5, `0.5.7` ; forme C, Rempart, Sang, Arcaniste, masquage, `costs`, `scaleWith`, multi-coups, statuts proportionnels, cinq runes, évolutions ; trois parties)* | 25/10/2026 |
| 📊 | [Vague 5 du bestiaire — les prérequis 1 et 3 du tier 2](presentations/2026-12-03_vague_5_prerequis/index.html) *(page HTML et 34 maquettes en 1080p, publiée en privé : <https://claude.ai/artifact/5u26LR8MwWGPKkb7c21mM9> ; seize questions — la liste, les familles, le porteur du choix d'intention, la durée d'un statut, l'armure ennemie, le perce-armure, plusieurs coups, l'intention tirée, la meute en sept questions, les valeurs — options et recommandations, toutes retenues le 03/12 : B164 à B179 ; script des maquettes `maquettes_tier2.py`)* | 03/12/2026 |
| 📊 | [Vague 4 bis du bestiaire — les dix questions P de la spec, sur maquettes](presentations/2026-12-02_vague_4bis_questions_p/index.html) *(publiée en privé : <https://claude.ai/artifact/XMwkx1pvi6CFHzz9Ku8V5o> ; P1 à P10, chacune à ses vraies tailles, avec sa recommandation)* | 02/12/2026 |
| 📊 | [Vague 4 bis du bestiaire — l'écran de sélection du héros, en maquettes](presentations/2026-12-01_vague_4bis_selection/retenue.html) *(l'écran retenu, publié en privé : <https://claude.ai/artifact/SfeJrZ5rdziG8743E9SfAZ> ; et les trois pages qui y ont mené, dans le même dossier : quatre écrans, quatre fiches, quatre présentations des passifs ; B146 à B153)* | 02/12/2026 |
| 📊 | [Vague 4 du bestiaire — les prérequis 4 et 5 du tier 1](presentations/2026-11-30_vague_4_prerequis_4_5/index.html) *(page HTML et six maquettes sur une capture du propriétaire, publiée en privé : <https://claude.ai/artifact/9c2tL6tBf79F1rTbX7jE3a> ; le critique, l'XP et l'or des sept ennemis neufs, les familles du Corbeau et du Kobold, les six questions de la riposte — options et recommandations ; script des maquettes `maquette_riposte.py`)* | 30/11/2026 |
| 📊 | [Vague 3 bis du bestiaire — les dix questions P de la mise en scène, en maquettes](presentations/2026-11-29_vague_3bis_questions_p/index.html) *(page HTML et 67 maquettes en 1080p, publiée en privé : <https://claude.ai/artifact/2nWXsXEVwVq9YHfGqit6t9> ; P1 à P10 de la spec de la mise en scène — options, un cas réaliste et un pire cas chacune, recommandations, appliquées à titre provisoire)* | 29/11/2026 |
| 📊 | [Vague 5 — les trois questions P, présentées](presentations/2026-10-26_vague_5_trois_questions_p.pptx) *(PowerPoint, 17 diapositives : le barème des statuts proportionnels, l'affichage des évolutions de signature, l'Écho et les cartes jouées — options, situations chiffrées, recommandations ; questions P-1 à P-3 de la spec de la tranche 1)* | 26/10/2026 |
| 📊 | [Le choix des évolutions, en maquettes](presentations/2026-11-06_choix_des_evolutions_maquettes.pptx) *(PowerPoint, 7 diapositives : ce que le tirage cachait vraiment, trois lectures de « parmi toutes celles existantes », trois écrans sur les vraies évolutions de *Châtiment*, le pire cas sur téléphone ; D78 retient la règle 1 et l'écran A, D79 réunit ensuite les deux signatures sur un écran, sans maquette)* | 06/11/2026 |
| 📊 | [Les trois rideaux de la carte, en maquettes](presentations/2026-11-07_rideaux_des_evolutions_maquettes.pptx) *(PowerPoint, 17 diapositives : le bandeau et le médaillon des évolutions, la colonne puis la pyramide du level up, D80, puis le bandeau et ses flèches retenus, D81, et leur dégradé, D82)* | 07/11/2026 |
| 📊 | [Les signatures hors combat, en maquettes](presentations/2026-11-06_signatures_hors_combat_maquettes.pptx) *(PowerPoint, 7 diapositives : où afficher une signature évoluée hors combat — « Mon Deck », un bouton, la fenêtre Stats — et quoi y écrire, sur les vraies données du Paladin, avec le pire cas sur téléphone)* | 06/11/2026 |
| 📊 | [Vague 5 — PN12 et PN13 en maquettes](presentations/2026-11-03_vague_5_pn12_pn13_maquettes.pptx) *(PowerPoint, 10 diapositives : la tuile de combat d'une signature évoluée dessinée trois fois par question — la jointure des phrases d'évolution, la couleur du badge de niveau — dans les trois classes et les états de la tuile ; puis l'option (d) du propriétaire, des icônes à la place du texte et la description déroulée par appui long, sa faisabilité et ses questions ; puis P-6, les quatre jeux d'icônes d'effet côte à côte, et P-5 ; questions P du plan de la partie 3)* | 03/11/2026 |
| 📝 | [Compte rendu de la vague 6 — `0.5.8`, tranche 2](superpowers/reports/2026-11-15-economie-et-catalogue-vague-6-compte-rendu.md) *(arbitrages, décisions de SDD, essai de R31, tests manuels en fichier, leçons, statistiques ; fermé le 15/11)* | 15/11/2026 |
| 📝 | [Tests manuels de la vague 6 — `0.5.8`, tranche 2](superpowers/reports/2026-11-15-economie-et-catalogue-vague-6-tests-manuels.md) *(25 tests, du plus risqué au moins risqué ; rempli par le propriétaire)* | 15/11/2026 |
| 🔨 | [P-42 tranche 2 — Croisé, Vampire, Voile, et Canalisation en banque de mana](superpowers/plans/2026-11-15-p42-tranche-2.md) · [vérifications](superpowers/plans/2026-11-15-p42-tranche-2-verifications.md) *(vague 6, `0.5.8` ; sans spec, le plan s'ouvre par ses décisions de conception — R31 à l'essai ; D30, `mana_regen`, quinze cartes, l'affichage C et D)* | 15/11/2026 |
| 📊 | [Vague 6 — la réserve de mana de Canalisation, en maquettes](presentations/2026-11-15_reserve_de_mana_maquettes.pptx) *(PowerPoint, 7 diapositives : ce que le joueur lit pendant son tour sous D30, quatre options sur les vrais widgets du combat — rien de neuf, une ligne dans les effets du joueur, une flèche sur les cristaux, le message de fin de tour réécrit —, le téléphone ; C et D retenues par le propriétaire le 15/11, avant la vague 6)* | 15/11/2026 |
| 📊 | [Vague 7 — les charges élémentaires, en maquettes](presentations/2026-11-15_charges_elementaires_maquettes.pptx) *(PowerPoint, 15 diapositives : les cinq questions P de la spec P-53 sur la vraie carte d'ennemi — P-a, les noms dans les icônes, le panneau du héros et l'infobulle, en français puis en anglais, avec le pire cas du panneau ; P-b, la table des valeurs et deux situations chiffrées, Embrasement 3 contre 4 et Congelant 1 contre 2 ; P-c, les neuf animations en images-clés horodatées, dont la chaîne du Feu vague par vague (48 / 64 / 48), le héros gelé et le héros chargé ; P-d, Défense et Vulnérable sous les trois règles ; P-e, la section « Charges » du menu de debug ; les recommandations et la place d'une option du propriétaire)* | 15/11/2026 |
| 📐 | [P-53 — Les charges élémentaires : le Gel, le Feu et la Foudre](superpowers/specs/2026-11-15-p53-charges-elementaires-design.md) · [vérifications](superpowers/specs/2026-11-15-p53-charges-elementaires-design-verifications.md) *(vague 7, `0.5.9` ; D83 à D86 : le cadre en donnée, la piste par porteur, les trois ruptures, la chaîne du Feu par vagues ; arrêtée au troisième tour le 15/11, levée le même jour : les cinq questions P tranchées, prête au quatrième tour)* | 15/11/2026 |
| 📐 | [P-42 tranche 3 — Sanctifié, Carnage, Marque : neuf passifs jouables](superpowers/specs/2026-11-18-p42-tranche-3-design.md) · [vérifications](superpowers/specs/2026-11-18-p42-tranche-3-design-verifications.md) *(vague 8, `0.6.0` ; D34 la Marque sur la première carte de dégâts, D55 *Prière* et `hp_regen`, seize cartes dont six déplacées ; convergée au premier tour le 18/11, arrêtée sur deux questions P, A3 et A4, tranchées le 18/11 : (c) et (ii))* | 18/11/2026 |
| 🔨 | [P-42 tranche 3 — le plan : le déclencheur, *Marque du Mage*, `hp_regen`, les trois lots](superpowers/plans/2026-11-18-p42-tranche-3.md) · [vérifications](superpowers/plans/2026-11-18-p42-tranche-3-verifications.md) *(vague 8, `0.6.0` : sept tâches, 1776 → 1826 ; prêt au deuxième tour)* | 18/11/2026 |
| 🔨 | [P-53 partie 1 — le cadre, le moteur, les contenus et ce que le joueur lit](superpowers/plans/2026-11-15-p53-charges-elementaires-partie-1.md) · [vérifications](superpowers/plans/2026-11-15-p53-charges-elementaires-partie-1-verifications.md) *(vague 7, `0.5.9` ; douze tâches, 1682 → 1765 tests ; prêt au troisième tour, une question P ouverte, Q-P1 — arrêt du 16/11)* | 16/11/2026 |
| 📝 | [Compte rendu de la vague 7 — `0.5.9`, les charges élémentaires](superpowers/reports/2026-11-16-economie-et-catalogue-vague-7-compte-rendu.md) *(arbitrages, réponses P-a à P-e, Q-P1 et Q-P2, décisions de SDD partie par partie, la file, les statistiques ; ouvert le 16/11 à la fin de la partie 1, fermé le 17/11)* | 16/11/2026 |
| 📝 | [Tests manuels de la vague 7 — `0.5.9`, les charges élémentaires](superpowers/reports/2026-11-16-economie-et-catalogue-vague-7-tests-manuels.md) *(26 tests, du plus risqué au moins risqué, dont M16 et les points S10 ; rempli par le propriétaire)* | 17/11/2026 |
| 📝 | [Compte rendu de la vague 8 — `0.6.0`, la tranche 3 de P-42](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md) *(livrée sur branche le 18/11 : 1776 → 1826 ; arbitrages, décisions de SDD, leçons, statistiques)* | 18/11/2026 |
| 📝 | [Tests manuels de la vague 8 — `0.6.0`, la tranche 3 de P-42](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-tests-manuels.md) *(vingt tests validés par le propriétaire le 19/11, puis C1 à C5, les corrections de fin de vague, à remplir)* | 18/11/2026 |
| 📊 | [Vague 8 — corrections de fin de vague, lot 1, en maquettes](presentations/2026-11-19_corrections_fin_vague_8_lot_1_maquettes.pptx) *(PowerPoint, 13 diapositives : cinq lignes de `upgrade_ideas.md` — le panneau des intentions qui cache « Fin de tour », F5 sur l'écran de mort, le survol d'une main de plus de 5 cartes, les dégâts des signatures, le menu d'affûtage —, la cause trouvée dans le code, deux ou trois options et une recommandation chacune ; puis l'option B enrichie d'une infobulle retenue par le propriétaire pour le point 1, et ses recommandations pour les quatre autres)* | 19/11/2026 |
| 🔨 | [P-53 partie 2 — les animations des charges : la gangue, l'onde, le halo](superpowers/plans/2026-11-16-p53-charges-elementaires-partie-2.md) · [vérifications](superpowers/plans/2026-11-16-p53-charges-elementaires-partie-2-verifications.md) *(vague 7, `0.5.9` : le journal des coups de Foudre par l'état, puis L-b, G-a, F-a ; 1766 → 1772 ; arrêté sur Q-P2)* | 16/11/2026 |
| 📊 | [Vague 7 — Q-P2, le bonus de Foudre sous le seuil, en maquettes](presentations/2026-11-16_charges_elementaires_q-p2_maquettes.pptx) *(PowerPoint, 7 diapositives : *Rafale d'étincelles* coup par coup, 12 puis 27, sous les trois options — deux jaunes, la cible chargée seule, un seul jaune)* | 16/11/2026 |
| 📊 | [Vague 7 — Q-P1, où lire la règle du héros gelé, en maquettes](presentations/2026-11-16_charges_elementaires_q-p1_maquettes.pptx) *(PowerPoint, 6 diapositives : la phrase `heroDescription` du Gel dessinée aux quatre endroits possibles — l'infobulle de combat, la galerie du tutoriel, le panneau du héros, nulle part —, chacun mesuré aux valeurs du code ; puis la synthèse et la place du choix)* | 16/11/2026 |
| 🗄️ | [Documentation des classes](archives/classes_documentation.md) · [Système de passifs](archives/système_de_passifs.md) · [Bilan changement compétences](archives/bilan_changement_competences.md) | — |
| 🗄️ | [Analyse d'équilibrage des cartes](archives/card_balancing_analysis_01-06-2026.md) | 01/06/2026 |
| 🗄️ | [Refactoring & équilibrage unifié des cartes](implementation_plans/done/unified_cards_refactoring_and_balancing.md) · [Refonte des raretés](implementation_plans/done/implementation_plan_cards_rarity_refactoring.md) · [Ajustements d'équilibrage](implementation_plans/done/22_card_balance_adjustments.md) | — |
| 🗄️ | [Profondeur des mécaniques de gameplay](implementation_plans/done/7_gameplay_mechanics_depth.md) · [Forge de fusion](archives/2026-07-01-task-forge-fusion.md) | — |

## 2. Pioche & deckbuilding

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Assainissement du système de pioche](possible_upgrades/_archives/31-07-2026_systeme_pioche_assainissement_Opus5.md) | 31/07/2026 |
| 📐 | [P-02 — Assainissement de la pioche](superpowers/specs/2026-08-04-p02-assainissement-pioche-design.md) | 04/08/2026 |
| 🔨 | [P-02 — Plan d'implémentation](superpowers/plans/2026-08-05-p02-assainissement-pioche.md) | 05/08/2026 |
| ✅ | [ADR-078](../.obsidian_vault/_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md) → [`ROADMAP.md` P-02](ROADMAP.md) | 06/08/2026 |
| 🗄️ | [Système de deckbuilding](implementation_plans/done/2_deckbuilding_system.md) | — |

## 3. Ennemis & combat

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Charges élémentaires — Gel, Feu, Foudre : un seuil plutôt qu'un pourcentage](possible_upgrades/03-11-2026_charges_elementaires_Opus5.md) *(→ P-53, vague 7, `0.5.9`, D76 ; règles décidées le 15/11, D83 à D86)* — un cadre commun en donnée, symétrique héros / ennemis ; Gel à seuil qui monte, Feu en surcharge qui explose sur les voisins, Foudre chargée au seuil ; Faiblesse et Poison inchangés ; orientations du propriétaire, hors de la vague 5 ; ses réponses du 15/11 (héros gelé à −50 % de dégâts, Feu à 50 % sous le seuil, réaction en chaîne, Foudre) | 03/11/2026 |
| 🔍 | [Cadrage du bestiaire — les décisions du chantier](possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) *(→ P-05 ; **source de vérité des décisions B du bestiaire**, remplace les deux documents de juillet là où ils divergent)* — le langage des intentions, les familles, l'affichage des ennemis, la famille du Rat et sa meute invoquée ; la fiche de la vague 1, `0.6.1`, l'interface des ennemis ; le programme, le 22/11 ; sa révision après l'audit, le 23/11 | 21/11/2026 |
| 🔍 | [Les ennemis sans fond ni cadre — présentation](possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_ennemis_sans_fond_ni_cadre_Opus5.html) *(→ P-05 ; **tranchée** : B94 à B113, acceptées le 28/11, sont écrites au cadrage ci-dessus ; les emplacements d'ennemis posés à la main, diapositives 103 à 105, sont abandonnés le 28/11 : les décors d'arène gardent l'arc de B104)* — 112 diapositives HTML et leurs maquettes en 1080p, en seize parties. Les quatre étapes du plateau sans cadre : le fond de fenêtre retiré, puis le cadre, la ronce de tier autour de la barre de PV, les ennemis ×2 en arc autour du héros. **La génération des sprites** : Z-Image Turbo et le LoRA elusarca, la grille fine ×1, essayée sur le Gobelin et le Kobold puis sur les cinq ennemis. Puis, en maquettes, les questions de l'étude : l'interface du combat sur l'arc, le placement, les statuts, la fiche ouverte, le héros sans fond, les traits fins, la perspective des décors, le détail du héros. **Les décors de combat refaits sur le gabarit de perspective** (la forêt, le cimetière, le donjon, par Z-Image), puis **la maquette des emplacements posés à la main**, abandonnée, et **les cinq décors d'arène** (trois forêts, le cimetière, le donjon). Les scripts des maquettes sont à côté | 27/11/2026 |
| 🔍 | [Étude — le plateau de combat sans fond ni cadre : faisabilité, apport, place dans le chantier](possible_upgrades/27-11-2026_plateau_sans_cadre/27-11-2026_etude_plateau_sans_cadre_Opus5.md) *(→ P-05 ; **pas tranché**, aucune décision B écrite)* — sur `main` après la vague 2 (publiée en `v0.6.2`) : faisable sans obstacle technique, mais une vague entière qui remplace du code livré ; la recette ×1 des sprites (quatre fois plus de pixels, une ou deux validations après la graine) ; le HUD, angle mort des maquettes ; les décisions caduques, amendées et intactes ; quatre places dans le programme, recommandée celle que propose le propriétaire : la seconde partie de la vague 3, non taguée, sans changer aucune version ; quinze questions au propriétaire, la recette des sprites d'abord ; rangée avec la présentation, ses maquettes et ses trois rapports (code, art, chantier) dans un répertoire dédié | 27/11/2026 |
| 🔍 | [Chantier du bestiaire, de `0.6.1` à `0.7.0`](chantier_bestiaire/README.md) — **fait foi pour le déroulé** : un tier par vague, les états transitoires, le journal · [catalogue des mécanismes](chantier_bestiaire/catalogue_mecanismes.md) *(ce qu'un ennemi peut faire, et la vague qui le construit)* · [catalogue des ennemis](chantier_bestiaire/catalogue_ennemis.md) *(tous les ennemis, tier par tier, et l'état de leur sprite)* · fiches : [vague 2, le visuel](chantier_bestiaire/vague_2_visuel.md), [vague 3, le socle](chantier_bestiaire/vague_3_socle.md), [vague 3 bis, la mise en scène](chantier_bestiaire/vague_3bis_mise_en_scene.md), [vague 4, le tier 1](chantier_bestiaire/vague_4_tier_1.md), [vague 4 bis, la sélection du héros](chantier_bestiaire/vague_4bis_selection_du_heros.md), [vague 5, le tier 2](chantier_bestiaire/vague_5_tier_2.md), [vague 6, le tier 3](chantier_bestiaire/vague_6_tier_3.md), [vague 7, la difficulté](chantier_bestiaire/vague_7_difficulte.md), [vague 8, le tier 4](chantier_bestiaire/vague_8_tier_4.md), [vague 9, le tier 5](chantier_bestiaire/vague_9_tier_5.md) | 22/11/2026 |
| 📐 | [Spec — P-05 vague 1, l'interface des ennemis en combat](superpowers/specs/2026-11-21-p05-interface-des-ennemis-design.md) · [vérifications](superpowers/specs/2026-11-21-p05-interface-des-ennemis-design-verifications.md) *(`0.6.1` ; le panneau des intentions, la barre de PV et son voile d'armure, la fiche de l'ennemi, les languettes ; quatre tours de vérification, onze réponses du propriétaire, B31 à B41)* | 21/11/2026 |
| 🛠️ | [Plan — P-05 vague 1, l'interface des ennemis](superpowers/plans/2026-11-21-p05-interface-des-ennemis.md) · [vérifications](superpowers/plans/2026-11-21-p05-interface-des-ennemis-verifications.md) *(sept tâches, de 1866 à 1933 tests ; la fiche de l'ennemi, tâche à risque, écrite en entier et rejouée trois fois dans un clone)* | 21/11/2026 |
| 🛠️ | [Plan — P-05 vague 4 bis, la sélection du héros](superpowers/plans/2026-12-02-p05-selection-du-heros.md) · [vérifications](superpowers/plans/2026-12-02-p05-selection-du-heros-verifications.md) *(dix tâches, de 2284 à 2335 tests ; la donnée des passifs, l'état et son contrôleur, la scène mise à l'échelle, l'écran, la disposition étroite, le retrait des deux écrans ; la colonne du deck et le retrait écrits en entier, rejoués dans un clone ; deux tours, « prêt »)* | 02/12/2026 |
| 🛠️ | [Plan — P-05 vague 4, le tier 1, partie 2](superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-2.md) · [vérifications](superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-2-verifications.md) *(cinq tâches, de 2279 à 2284 tests ; les sept ennemis, les neuf sprites exportés, le larcin du Gobelin, la garde des sprites amendée ; aucune tâche à risque, tout rejoué dans un clone ; un tour, « prêt »)* | 01/12/2026 |
| 🛠️ | [Plan — P-05 vague 4, le tier 1, partie 1](superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-1.md) · [vérifications](superpowers/plans/2026-12-01-p05-bestiaire-tier-1-partie-1-verifications.md) *(neuf tâches, de 2165 à 2279 tests ; les mécanismes du tier 1 et le prix d'un effet, sur des ennemis de test, sans donnée neuve ; la demi-place et la riposte écrites en entier, rejouées dans un clone ; deux tours, « prêt »)* | 01/12/2026 |
| 📐 | [Spec — P-05 vague 5, le tier 2](superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md) · [vérifications](superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design-verifications.md) *(`0.6.5` ; les mécanismes du tier 2 — plusieurs coups, le Brise-armure, l'invocation et la meute, le choix d'intention, la durée des statuts, l'armure d'un ennemi qui retombe — et ses sept ennemis ; deux parties ; deux tours, « prête » ; arrêtée le 04/12 sur quatre questions P, tranchées le même jour par le propriétaire — B180 à B183)* | 04/12/2026 |
| 🛠️ | [Plan — P-05 vague 5, le tier 2, partie 1](superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-1.md) · [vérifications](superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-1-verifications.md) *(neuf tâches, de 2337 à 2455 tests ; les mécanismes du tier 2 sur des ennemis de test, sans donnée neuve ; la durée des statuts, l'invocation et l'ordre de l'arc écrits en entier, rejoués dans un clone ; trois tours, « prêt »)* | 04/12/2026 |
| 🛠️ | [Plan — P-05 vague 5, le tier 2, partie 2](superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-2.md) · [vérifications](superpowers/plans/2026-12-04-p05-bestiaire-tier-2-partie-2-verifications.md) *(cinq tâches, de 2455 à 2461 tests ; les sept sprites exportés, les trois points laissés par la partie 1, le Squelette repris et les six ennemis du tier 2 ; rejoué entier dans deux clones ; deux tours, « prêt »)* | 04/12/2026 |
| 📝 | [Compte rendu de la vague 5 du bestiaire — `0.6.5`, le tier 2](superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) *(ouvert le 04/12 à la fin de la partie 1, clos le même jour, la vague livrée sur branche : 2337 → 2455 → 2461 tests ; la table des arbitrages, A1 à A35, O1 à O8, B180 à B183, D1 à D17 et D1 à D10 des deux plans, les décisions de SDD S1 à S12, les leçons, les statistiques)* | 04/12/2026 |
| 🧪 | [Tests manuels de la vague 5 du bestiaire — `0.6.5`, le tier 2](superpowers/reports/2026-12-04-bestiaire-vague-5-tests-manuels.md) *(12 tests, du plus risqué au moins risqué, M1 à M10 de la spec, *Ferveur* et le prix du Squelette ; les résultats et la table des défauts à remplir par le propriétaire)* | 04/12/2026 |
| 📐 | [Spec — P-05 vague 4 bis, la sélection du héros](superpowers/specs/2026-12-02-p05-selection-du-heros-design.md) · [vérifications](superpowers/specs/2026-12-02-p05-selection-du-heros-design-verifications.md) *(`0.6.4`, seconde partie de la vague 4 ; un seul écran pour la classe, le passif et le deck de départ, B146 à B153 ; un plan ; quatre tours, « prête » ; arrêtée le 02/12 sur V3-1, un constat moyen de classe T, et dix questions P, tranchées le même jour par le propriétaire — B154 à B163)* | 02/12/2026 |
| 📐 | [Spec — P-05 vague 4, le tier 1](superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design.md) · [vérifications](superpowers/specs/2026-12-01-p05-bestiaire-tier-1-design-verifications.md) *(`0.6.4` ; les mécanismes du tier 1 — le prix d'un effet, la demi-place, poser un statut ou une charge, le vol de vie, le larcin, l'esquive, les traits, la riposte —, sept ennemis neufs et le Gobelin qui vole ; deux parties ; deux tours, « prête » ; arrêtée le 01/12 sur huit questions P, tranchées le même jour par le propriétaire — B138 à B145)* | 01/12/2026 |
| 📐 | [Spec — P-05 vague 3 bis, la mise en scène](superpowers/specs/2026-11-29-p05-mise-en-scene-design.md) · [vérifications](superpowers/specs/2026-11-29-p05-mise-en-scene-design-verifications.md) *(`0.6.3` ; les ennemis sur le décor, sans fond ni cadre, placés en arc autour du héros ; l'échelle unique ; la barre, ses marques de tier et les statuts sur la silhouette ; les deux fiches qui agrandissent sur place ; l'interface sans panneau, la main au repos ; les sprites neufs ; deux parties ; quatre tours, deux arrêts levés le 29/11 — B118 à B127 —, prête)* | 29/11/2026 |
| 📐 | [Spec — P-05 vague 3, le langage des intentions](superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md) · [vérifications](superpowers/specs/2026-11-27-p05-langage-des-intentions-design-verifications.md) *(`0.6.3` ; une intention écrite avec la liste `effects` des cartes, un interprète côté ennemi sur les couches pures, la séquence du tour ennemi sortie du rendu, les quatre ennemis migrés à valeurs identiques ; deux tours de vérification, « prête » ; un plan)* | 27/11/2026 |
| 📐 | [Spec — P-05 vague 2, les cadres de tier et les décors](superpowers/specs/2026-11-25-p05-cadres-et-decors-design.md) · [vérifications](superpowers/specs/2026-11-25-p05-cadres-et-decors-design-verifications.md) *(`0.6.2` ; le cadre de tier, la règle d'échelle à paliers pairs, le fond de fenêtre, le décor de forêt en 640 × 360, la couture de lieu, la vague 1 recalée sur les cadres ; deux tours de vérification ; arrêtée le 25/11 sur trois questions D et trois P, tranchées le même jour par B83 à B89)* | 25/11/2026 |
| 🛠️ | [Plan — P-05 vague 3 bis, la mise en scène, partie 2](superpowers/plans/2026-11-29-p05-mise-en-scene-partie-2.md) · [vérifications](superpowers/plans/2026-11-29-p05-mise-en-scene-partie-2-verifications.md) *(douze tâches, de 2196 à 2155 tests ; la bascule de l'écran, sans interrupteur ; quatre tâches à risque écrites en entier, rejouées dans un clone ; trois tours, « prêt »)* | 29/11/2026 |
| 🛠️ | [Plan — P-05 vague 3 bis, la mise en scène, partie 1](superpowers/plans/2026-11-29-p05-mise-en-scene-partie-1.md) · [vérifications](superpowers/plans/2026-11-29-p05-mise-en-scene-partie-1-verifications.md) *(six tâches, de 2124 à 2196 tests ; les calculs et la donnée, sans effet visible ; l'arc écrit en entier, algorithme imposé ; deux tours, « prêt »)* | 29/11/2026 |
| 🛠️ | [Plan — P-05 vague 3, le langage des intentions](superpowers/plans/2026-11-27-p05-langage-des-intentions.md) · [vérifications](superpowers/plans/2026-11-27-p05-langage-des-intentions-verifications.md) *(quatre tâches et la vérification finale, de 2051 à 2121 tests ; le filet de non-régression d'abord, la bascule, tâche à risque, écrite en entier et rejouée dans un clone)* | 27/11/2026 |
| 🛠️ | [Plan — P-05 vague 2, les cadres de tier et les décors](superpowers/plans/2026-11-25-p05-cadres-et-decors.md) · [vérifications](superpowers/plans/2026-11-25-p05-cadres-et-decors-verifications.md) *(sept tâches et la vérification finale, de 1939 à 2020 tests ; la vague 1 recalée sur les cadres, tâche à risque, écrite en entier et rejouée deux fois dans un clone)* | 25/11/2026 |
| 📝 | [Compte rendu de la vague 4 bis du bestiaire — `0.6.4`, la sélection du héros](superpowers/reports/2026-12-02-bestiaire-vague-4bis-compte-rendu.md) *(ouvert le 02/12 à la fin du plan, clos le même jour, la vague livrée sur branche : 2284 → 2335 tests ; la table des arbitrages, A1 à A23, O1 à O4, B154 à B163, D1 à D13, PO1 à PO3, les décisions de SDD ; un défaut connu laissé au propriétaire)* | 02/12/2026 |
| 🧪 | [Tests manuels de la vague 4 bis du bestiaire — `0.6.4`, la sélection du héros](superpowers/reports/2026-12-02-bestiaire-vague-4bis-tests-manuels.md) *(24 tests, du plus risqué au moins risqué ; le défaut connu des titres de carte à trancher (T3) ; les résultats et la table des défauts à remplir par le propriétaire)* | 02/12/2026 |
| 📝 | [Compte rendu de la vague 4 du bestiaire — `0.6.4`, le tier 1](superpowers/reports/2026-12-01-bestiaire-vague-4-compte-rendu.md) *(ouvert le 01/12 à la fin de la partie 1, clos le même jour, la vague livrée sur branche : 2165 → 2279 → 2284 tests ; la table des arbitrages, A1 à A22, O1 à O7, B138 à B145, D1 à D15 et D1 à D9 des deux plans, les décisions de SDD)* | 01/12/2026 |
| 🧪 | [Tests manuels de la vague 4 du bestiaire — `0.6.4`, le tier 1](superpowers/reports/2026-12-01-bestiaire-vague-4-tests-manuels.md) *(28 tests, du plus risqué au moins risqué ; les résultats et la table des défauts à remplir par le propriétaire)* | 01/12/2026 |
| 📝 | [Compte rendu de la vague 3 bis du bestiaire — `0.6.3`, la mise en scène](superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md) *(ouvert le 29/11 à la fin de la partie 1, clos le 30/11, la vague livrée sur branche : 2124 → 2196 → 2161 tests ; la table des arbitrages, A1 à A32, B118 à B127, D1 à D26 des deux plans, les décisions de SDD)* | 29/11/2026 |
| 🧪 | [Tests manuels de la vague 3 bis du bestiaire — `0.6.3`, la mise en scène](superpowers/reports/2026-11-29-bestiaire-vague-3bis-tests-manuels.md) *(46 tests, du plus risqué au moins risqué ; les résultats et la table des défauts à remplir par le propriétaire)* | 30/11/2026 |
| 📝 | [Compte rendu de la vague 3 du bestiaire — `0.6.3`, le langage des intentions](superpowers/reports/2026-11-27-bestiaire-vague-3-compte-rendu.md) *(livrée sur branche le 27/11 : 2051 → 2124 ; arbitrages, décisions de SDD, leçons, statistiques)* · [tests manuels](superpowers/reports/2026-11-27-bestiaire-vague-3-tests-manuels.md) *(24 tests)* | 27/11/2026 |
| 📝 | [Compte rendu de la vague 2 du bestiaire — `0.6.2`, les cadres de tier et les décors](superpowers/reports/2026-11-25-bestiaire-vague-2-compte-rendu.md) *(livrée sur branche le 25/11 : 1939 → 2023, puis 2051 après les corrections B90 à B93 et le menu de debug ; arbitrages, décisions de SDD, leçons, statistiques)* · [tests manuels](superpowers/reports/2026-11-25-bestiaire-vague-2-tests-manuels.md) *(25 tests)* | 25/11/2026 |
| 📝 | [Compte rendu de la vague 1 du bestiaire — `0.6.1`, l'interface des ennemis](superpowers/reports/2026-11-22-bestiaire-vague-1-compte-rendu.md) · [tests manuels](superpowers/reports/2026-11-22-bestiaire-vague-1-tests-manuels.md) *(livrée sur branche le 22/11 : 1866 → 1935 ; arbitrages, décisions de SDD, leçons, statistiques ; 25 tests manuels)* | 22/11/2026 |
| 📖 | [Suivi des vagues — Le bestiaire](suivi_vagues_chantier/bestiaire.md) — ce que chaque vague apporte au jeu, et pourquoi : le récit non technique du chantier | 21/11/2026 |
| 🔍 | [Nouveaux ennemis par tier](possible_upgrades/27-07-2026_nouveaux_ennemis_par_tier_Sonnet5.md) | 27/07/2026 |
| 🔍 | [Roster tier-1 & mécaniques `onHitEffect`](possible_upgrades/28-07-2026_roster_tier1_mecaniques_onhit_Sonnet5.md) *(→ P-05)* | 28/07/2026 |
| 🔍 | [Identité visuelle pixel art — canvas, cadres d'ennemi et palette](possible_upgrades/18-09-2026_identite_visuelle_pixel_art_Opus5.md) *(→ P-08, **tranche les deux options de juillet** ; croise P-05, P-12, P-31)* | 18/09/2026 |
| 🔍 | [Cadre d'ennemi — modulaire par tier](possible_upgrades/28-07-2026_cadre_ennemi_modulaire_par_tier_Sonnet5.md) · [procédural](possible_upgrades/28-07-2026_cadre_ennemi_procedural_Sonnet5.md) *(→ P-08, deux options concurrentes — **sections de rendu remplacées** par le document ci-dessus, lisibles comme historique)* | 28/07/2026 |
| 🗄️ | [Logs de maths de combat](archives/combat_maths_logs_03_06_2026.md) · [suite](archives/combat_maths_logs_05_06_2026-1.md) | 06/2026 |

## 4. Difficulté & scaling

| | Document | Date |
|:---:|:---|:---|
| 📐🔨 | [Scaling de difficulté en combat](superpowers/specs/2026-07-24-combat-difficulty-scaling-design.md) · [plan](superpowers/plans/2026-07-24-combat-difficulty-scaling.md) | 24/07/2026 |
| 📐🔨 | [Scaling du nombre d'ennemis](superpowers/specs/2026-07-25-enemy-count-scaling-design.md) · [plan](superpowers/plans/2026-07-25-enemy-count-scaling.md) | 25/07/2026 |
| 📐🔨 | [Accélération du scaling](superpowers/specs/2026-07-26-difficulty-scaling-acceleration-design.md) · [plan](superpowers/plans/2026-07-26-difficulty-scaling-acceleration.md) | 26/07/2026 |
| 🔨 | [Courbe de difficulté](implementation_plans/implementation_plan_difficulty_curve.md) | — |
| 🗄️ | [Ajustement de la courbe d'ennemis](implementation_plans/done/21_enemy_curve_adjustment.md) · [XP & scaling](implementation_plans/done/implementation_plan_xp_progressions_and_enemy_scaling.md) | — |

## 5. Équilibrage & économie

| | Document | Date |
|:---:|:---|:---|
| ⚠️🗄️ | [Analyse d'équilibrage du jeu](possible_upgrades/_archives/6_analyse_game_balance.md) — **source des deux constats faux de P-17** (`Attaque Rapide` gratuite, Paladin à 20 armure) | — |
| 🗄️ | [Système de récompenses & de luck](archives/reward_and_luck_system.md) · [plan](implementation_plans/done/23_reward_rarity_and_luck_system.md) | — |
| 🗄️ | [Refonte du système de mana](implementation_plans/done/19_mana_system_rework.md) · [Rééquilibrage de l'armure de base](implementation_plans/done/20_base_armor_rebalance.md) | — |
| 📊 | [Toutes les probabilités du jeu](tableurs/2026-10-13_probabilites_du_jeu.xlsx) *(classeur Excel, un onglet par système de tirage : carte, niveau, reliques, trouvaille, boutique, runes, critique, rencontres, événements, pioche, boss, Chance ; formules relues dans le code de `0.5.5`)* | 13/10/2026 |
| 📊 | [Les systèmes et leurs calculs](tableurs/2026-10-13_systemes_et_calculs.xlsx) *(classeur Excel : difficulté par acte, ennemis et budget de combat, courbe d'XP, or, cartes et rareté, runes, dégâts et statuts, passifs, héros et récompenses, pioche)* | 13/10/2026 |

## 6. Carte du monde & progression de run

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Structure des nœuds & identité visuelle de la carte](possible_upgrades/11-08-2026_systeme_carte_visuel_et_noeuds_Opus5.md) *(→ P-31, croise P-12 et P-26)* | 11/08/2026 |
| 🔍 | [Biomes, finale de séquence & historique des runs](possible_upgrades/27-07-2026_biomes_finale_sequence_historique_runs_Sonnet5.md) *(→ P-10, P-11, P-12)* | 27/07/2026 |
| 📐🔨 | [Menu pause de l'écran carte](superpowers/specs/2026-07-24-map-screen-pause-menu-design.md) · [plan](superpowers/plans/2026-07-24-map-screen-pause-menu.md) | 24/07/2026 |
| 🗄️ | [Analyse des améliorations de la carte](possible_upgrades/_archives/5_analyse_world_map_improvements.md) · [Système de carte du monde](archives/world_map_system.md) | — |
| 🗄️ | [World map v2](implementation_plans/done/18_world_map_v2.md) · [Solidification](implementation_plans/done/9_world_map_solidification.md) · [Contenu & polish](implementation_plans/done/15_content_and_map_polish.md) | — |

## 7. Sauvegarde & persistance

| | Document | Date |
|:---:|:---|:---|
| 📐 | [Système de sauvegarde](superpowers/specs/2026-07-23-save-system-design.md) | 23/07/2026 |
| 🔨 | [Plan d'implémentation](superpowers/plans/2026-07-24-save-system.md) | 24/07/2026 |
| 🗄️ | [Stratégies de migration](archives/stratégies_migrations.md) | — |

## 8. Animations, juice & interface

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Direction artistique évolutive — les cartes à jouer d'abord](possible_upgrades/07-11-2026_direction_artistique_evolutive_cartes_Opus5.md) *(le style de dessin d'une carte suit sa rareté ; catalogue de 74 styles, styles recommandés, échelles comparées, échelle A retenue le 08/11, série pilote de six cartes ; méthode pixel art retenue le 09/11 (structure par le code, détail par ComfyUI, calques Aseprite), outils dans `art_src/tools/` ; le 10/11, la DA évolutive s'étend aux créatures, dont le détail suit le tier (§16) ; aucun `P-xx` à ce jour ; croise l'identité visuelle pixel art du 18/09)* | 07/11/2026 |
| 📊 | [La direction artistique évolutive, en maquettes](presentations/2026-11-07_da_evolutive_cartes_maquettes.pptx) *(PowerPoint, 19 diapositives : l'échelle recommandée sur la vraie carte, le test du tri, quatre échelles comparées, le catalogue en images, fenêtre ou plein cadre, le pire cas, le support seul, la main à l'échelle d'un écran 1080p ; puis la série pilote de six cartes, sur la vraie carte, en test du tri et en main)* | 07/11/2026 |
| 📊 | [Les sources Aseprite de la série pilote](presentations/2026-11-09_sources_aseprite_serie_pilote/) *(14 fichiers .aseprite à calques nommés et palette indexée : les paliers pixel 16 et pixel 64 des sept cartes, à retoucher à la main)* | 09/11/2026 |
| 🔍 | [L'index des images de la chaîne pixel art](../art_src/INDEX.md) · [Produire un décor d'écran](../art_src/docs/workflow_decor.md) · [Produire un fond de fenêtre](../art_src/docs/workflow_fond.md) · [Produire une créature ou un personnage](../art_src/docs/workflow_creature.md) · les index des tailles des sprites, [hauteurs](../art_src/docs/tailles/hauteurs.md), [largeurs](../art_src/docs/tailles/largeurs.md) et [gabarits](../art_src/docs/tailles/gabarits.md) *(les trois workflows de la chaîne pixel art, pas à pas : décors d'écran par tuiles, méthode écrite le 23/11 et pas encore éprouvée ; fonds de fenêtre par lieu ; créatures générées seules, pose en OpenPose, sprite en calques greffé sur un fond ; méthode encore en itération ; commandes dans `art_src/tools/README.md`)* · exemples détaillés : [la Faucheuse](../art_src/docs/exemples/creature_faucheuse.md) · [les fonds de fenêtre forêt](../art_src/docs/exemples/fonds_fenetre_foret.md) | 10/11/2026 |
| 📊 | [L'ombre au sol des créatures, en maquettes](presentations/2026-11-13_ombre_au_sol_creatures_maquettes.pptx) *(PowerPoint, 10 diapositives : le Squelette et la Faucheuse sur les fonds de forêt sous cinq traitements de l'ombre — peinte, aucune, et trois ombres posées par le code — sur sol sombre et sur sol clair ; quatre règles possibles et une recommandation ; **règle B retenue le 13/11/2026** : toute créature a son calque Ombre, peinte ou posée par le code)* | 13/11/2026 |
| 🔍 | [Les effets visuels pilotés par les données](possible_upgrades/04-12-2026_effets_visuels_pilotes_par_les_donnees_Opus5.md) *(un « graphe d'effets » en JSON : des primitives Dart composées sur une ligne de temps, pour les cartes, les signatures et les intentions ennemies ; croise P-06, P-07 et P-29 ; aucun `P-xx` à ce jour, rien de tranché)* | 04/12/2026 |
| 📊 | [La Frappe du paladin — la carte brûle, l'épée frappe, en maquette animée](presentations/2026-12-04_frappe_epee_paladin/index.html) *(idée du propriétaire : la carte lâchée brûle sur place, l'épée du paladin apparaît et entaille la cible, une animation par héros ; comparée à la Frappe d'aujourd'hui, impact à 1,00 s au lieu de 0,30 s, durées calées sur cet impact à la demande du propriétaire, trois Frappes d'affilée ; esquisse d'une variante de séquence par classe et des primitives `burn` et `weapon` ; vidéo d'une minute `demo_frappe_epee_paladin.mp4`)* | 04/12/2026 |
| 📊 | [La Frappe du berserker — la carte brûle, les haches s'abattent, en maquette animée](presentations/2026-12-04_frappe_haches_berserker/index.html) *(la Frappe du paladin déclinée pour le berserker, aux mêmes temps : seules les armes changent ; ses deux haches à une main apparaissent de part et d'autre de la cible et s'abattent ensemble sur ses épaules, impact à 1,00 s ; comparée à la Frappe d'aujourd'hui et sur trois Frappes d'affilée ; esquisse d'un champ `pair` pour une arme doublée en miroir ; vidéo d'une minute `demo_frappe_haches_berserker.mp4`)* | 04/12/2026 |
| 📊 | [La Frappe du mage — la carte brûle, le bâton tire, en maquette animée](presentations/2026-12-04_frappe_baton_mage/index.html) *(la Frappe du paladin déclinée pour le mage, à la demande du propriétaire : un mage ne frappe pas avec son bâton ; le bâton apparaît en l'air près du mage, sa flamme se charge et un projectile violet part du haut du bâton et touche la cible en arc, impact à 1,00 s ; comparée à la Frappe d'aujourd'hui et sur trois Frappes d'affilée ; le tir reprend la primitive `projectile` du document, partie d'un ancrage `weapon_tip` ; vidéo d'une minute `demo_frappe_baton_mage.mp4`)* | 04/12/2026 |
| 📊 | [Les effets visuels — les questions P1 et P2, en maquettes animées](presentations/2026-12-04_effets_visuels_questions_p/index.html) *(page HTML qui rejoue le coup en boucle sur le décor de la forêt, avec les vrais sprites et les valeurs du code, publiée en privé : <https://claude.ai/artifact/2UdhwkwUwdCgRa89HBopnH> ; P1 le rendu des effets, lisse, pixel fin ou pixel gros ; P2 qui porte le coup d'une carte d'attaque, la carte, le héros, ou la carte qui passe dans le héros ; recommandations b et c, non tranchées ; calques composés par `maquettes_vfx.py` ; vidéo de démonstration d'une minute, `demo_effets_visuels.mp4`, montée par `video.html` et `montage_video.py`)* | 04/12/2026 |
| 🔍 | [Audit animations & juice](possible_upgrades/25-07-2026_animations_juice_analysis_Opus5.md) *(→ P-06, P-07, P-29)* | 25/07/2026 |
| 🔍⚠️ | [Audit responsive — téléphone & tablette](possible_upgrades/05-08-2026_audit_responsive_mobile_tablette_Opus5.md) — **aucun chantier `P-xx` ne le porte à ce jour** : son verdict (portrait téléphone injouable) n'a pas de destination dans `ROADMAP.md`, à trancher | 05/08/2026 |
| ⚠️ | [Système d'animation des cartes](animations/card_animations_system.md) — **faux sur 4 points**, mise en conformité listée en `ROADMAP.md` §7 | — |
| 🔨 | [UI, UX, audio & juice](implementation_plans/8_ui_ux_audio_juice.md) | — |
| 🗄️ | [Analyse de responsivité UI](possible_upgrades/_archives/3_ui_responsiveness_analysis.md) · [Responsivité dynamique](possible_upgrades/_archives/4_dynamic_game_responsiveness_analysis.md) · [Parcours utilisateur](archives/user_flow_report.md) | — |
| 🗄️ | Lots UI livrés : [feedback](implementation_plans/done/3_feedback_ui_ux_system.md) · [refonte layout](implementation_plans/done/4_ui_refactoring_layout.md) · [corrections](implementation_plans/done/5_ui_corrections_post_refacto.md) · [responsivité](implementation_plans/done/6_ui_responsiveness.md) · [dynamique](implementation_plans/done/10_dynamic_game_responsiveness.md) · [ajustements](implementation_plans/done/11_ui_adjustments.md) · [scaling](implementation_plans/done/12_component_scaling_balance.md) · [polissage](implementation_plans/done/14_ui_polishing.md) · [corrections](implementation_plans/done/16_polishing_and_fixes.md) · [juice Balatro](implementation_plans/done/17_visual_juice_balatro.md) · [interaction cartes](implementation_plans/done/24_card_ui_interaction_overhaul.md) | — |

## 9. Tutoriel

| | Document | Date |
|:---:|:---|:---|
| 🗄️ | [Plan d'implémentation du tutoriel](implementation_plans/done/implementation_plan_tutorial_02-06-2026.md) | 02/06/2026 |
| 🗄️ | [Revue de responsivité du tutoriel](archives/tutorial_responsiveness_review.md) | — |
| 📐🔨 | [P-45 — Fidélité du tutoriel](superpowers/specs/2026-08-22-p45-fidelite-du-tutoriel-design.md) · [plan](superpowers/plans/2026-08-23-p45-fidelite-du-tutoriel.md) — **livré en `0.4.9`** : 50 écarts relevés entre `lib/tutorial/` et le jeu réel, parcours étendu de 13 à 15 étapes, règle d'autonomie amendée en « zéro provider d'*état* » | 22/08/2026 |

## 10. Infrastructure & CI/CD

| | Document | Date |
|:---:|:---|:---|
| 🔍⚠️ | [Pipeline CI/CD GitHub Actions](possible_upgrades/_archives/30-07-2026_ci_cd_pipeline_github_actions_Sonnet5.md) *(→ P-04)* — **périmé, ne pas implémenter depuis ce document** : la modification nginx qu'il prescrit casserait le site en production, et son job `build-web` produit une page blanche. Corrigé par la spec ci-dessous (§9). Reste valable pour le *raisonnement*. | 30/07/2026 |
| 📐🔨 | [P-04 — CI/CD GitHub Actions](superpowers/specs/2026-08-17-p04-ci-cd-github-actions-design.md) · [plan](superpowers/plans/2026-08-17-p04-ci-cd-github-actions.md) — **livré, en production depuis le 18/08** | 17/08/2026 |
| 📐🔨 | [P-04 lot 2 — Site vitrine & finalisation du CI/CD](superpowers/specs/2026-08-19-site-vitrine-et-finalisation-ci-cd-design.md) · [plan](superpowers/plans/2026-08-19-site-vitrine-et-finalisation-ci-cd.md) — smoke test, notification Discord, répertoire `site/` piloté par `versions.json` | 19/08/2026 |
| 🗄️ | [Tests manuels — phase 3](tests/phase_3_manual_tests.md) | — |

## 11. Dette technique & refactoring

| | Document | Date |
|:---:|:---|:---|
| ⚠️📊 | [Rapport de dette technique](analysis_reports/technical_debt_report_Opus4.6_13-06-2026.md) · [antérieur](analysis_reports/technical_debt_report_Opus4.6.md) — **six des huit fiches du Tier D qui en dérivent énonçaient des faits périmés** (re-vérification du 04/08) | 13/06/2026 |
| 📊 | Rapports Gemini 3.5 : [1](analysis_reports/dette_technique_rapport_Gemini3.5.md) · [2](analysis_reports/dette_technique_rapport_Gemini3.5_2.md) · [3](analysis_reports/dette_technique_rapport_Gemini3.5_3.md) · [4](analysis_reports/dette_technique_rapport_Gemini3.5_4.md) · [5](analysis_reports/dette_technique_rapport_Gemini3.5_5_07-06-2026.md) | 06/2026 |
| 🔨 | Refactoring par phases : [1](analysis_reports/26-05-2026_Refactoring_Phase1_implementation_plan.md) · [2](analysis_reports/26-05-2026_Refactoring_Phase2_implementation_plan.md) · [3](analysis_reports/26-05-2026_Refactoring_Phase3_implementation_plan.md) · [4](analysis_reports/26-05-2026_Refactoring_Phase4_implementation_plan.md) | 26/05/2026 |
| 🗄️ | [Dette non documentée](possible_upgrades/_archives/dette_technique_non_documentee_24-07-2026.md) · [Rapport technique](archives/technical_report.md) · [Système data-driven](implementation_plans/done/1_data_driven_system.md) | — |

## 12. Documentation & méthode

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Audit — le développement assisté par IA, comparé à ce que font les autres](possible_upgrades/05-10-2026_audit_workflow_ia_et_orchestration_par_vagues.md) — mesures des trois vagues livrées (76 % des jetons en specs et plans), comparaison aux frameworks et à Anthropic, recommandations R1 à R31 et leur statut ; le **pourquoi** ; **R1 à R3, R14 à R16, R22 et R31 adoptées par ADR-108 (13/10)** | 05/10/2026 |
| 🔍 | [Modèle — l'orchestration d'un chantier livré par vagues](possible_upgrades/05-10-2026_modele_orchestration_par_vagues.md) — ce qui s'installe : cinq couches, `docs/chantiers/<chantier>/`, fichiers à copier, gabarits d'agents, hooks, scripts, les deux skills (annexes A et B), migration ; **blueprint figé jusqu'à la clôture du chantier (ADR-108)** | 05/10/2026 |
| 🔍 | [Guide — le workflow par vagues, pas à pas](possible_upgrades/07-10-2026_guide_du_workflow_par_vagues.md) — le **comment** : quatre phases, fichiers, agents, scripts, hooks, boucle de vérification, arbitrage T · P · D, arrêts, sept graphes ; **blueprint figé ; l'étape `oracle` est retirée par ADR-108** | 07/10/2026 |
| 🔍 | [Proposition — `memory-bank-sync`, adapté au workflow par vagues](possible_upgrades/06-10-2026_memory_bank_sync_adapte_aux_vagues.md) — R20 : des fiches qui pointent vers porteurs et tests, des valeurs générées, aucun état de branche ; le `SKILL.md` complet et sa migration ; **proposition, le skill n'est pas modifié** | 06/10/2026 |
| 🔍 | [Proposition — le workflow allégé par vagues, à l'essai en vague 6 du bestiaire](possible_upgrades/04-12-2026_workflow_allege_par_vagues.md) — R31 étendu à tous les lots selon leur poids : un triage en sept signaux, trois voies, un fichier de lot court à la place de la spec et du plan, plus de boucle de vérification sur les documents, une relecture du diff ; le filet qui ramène au cycle actuel, la manière de juger l'essai ; **six questions tranchées par le propriétaire le 04/12 : l'essai se fait en vague 6, le fichier de lot dans `docs/chantier_<chantier>/spec/` ; la méthode fait foi au [README du bestiaire](chantier_bestiaire/README.md) §6** | 04/12/2026 |
| 📖 | [Modèle du suivi des vagues d'un chantier](suivi_vagues_chantier/_modele_suivi.md) — l'en-tête, l'organisation et la manière d'écrire que tout fichier de `suivi_vagues_chantier/` respecte ; squelette à copier à l'ouverture d'un chantier livré par vagues | 01/10/2026 |
| 🔍 | [Revue du répertoire `possible_upgrades/` — état réel au 11/09, croisements, fraîcheur de la roadmap et de l'index, lots proposés](possible_upgrades/10-09-2026_revue_brainstorms_aout_et_lots.md) — 24 documents croisés avec la ROADMAP, l'index et le code ; regroupements P-49 à P-52 proposés | 10/09/2026 |
| 📐🔨 | [Refonte de la documentation](superpowers/specs/2026-08-03-documentation-overhaul-design.md) · [plan](superpowers/plans/2026-08-03-documentation-overhaul.md) | 03/08/2026 |
| 📐 | [Mise à jour du README](superpowers/specs/2026-05-18-readme-update-design.md) | 18/05/2026 |
| ⚠️🗄️ | [Backlog & roadmap du 22/07](archives/backlog_and_roadmap_report_22072026.md) — **remplacé par [`ROADMAP.md`](ROADMAP.md)** | 22/07/2026 |
| 🗄️ | [README v1](old_Readmes/README_1.md) · [v2](old_Readmes/README_2.md) | — |
| 🗄️⚠️ | [Formation complète au projet](formation-heros-draft/index.html) *(21 chapitres)* — **instantané du 2026-08-20, non maintenu** depuis le 2026-09-15 : 13 chapitres décrivent la chaîne de compétences supprimée, 15 les catalogues JSON monolithiques | 20/08/2026 |

## 13. Transverse — leçons techniques

Notes de maîtrise, indépendantes de tout chantier.

- [Concepts](lessons/concept_mastery.md) · [Flame](lessons/flame_mastery.md) · [Riverpod](lessons/riverpod_mastery.md)

## 14. Audio

*Chantier **P-03** de [`ROADMAP.md`](ROADMAP.md) — clos.*

| | Document | Date |
|:---:|:---|:---|
| 🔍 | [Audit animations & juice](possible_upgrades/25-07-2026_animations_juice_analysis_Opus5.md) — recommandation n°1, à l'origine du chantier *(→ P-03)* | 25/07/2026 |
| 📐 | [P-03 — Système audio](superpowers/specs/2026-08-24-p03-systeme-audio-design.md) | 24/08/2026 |
| 🔨 | [P-03 — Plan d'implémentation](superpowers/plans/2026-08-24-p03-systeme-audio.md) | 24/08/2026 |
| ✅ | [ADR-082](../.obsidian_vault/_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md) → [`ROADMAP.md` P-03](ROADMAP.md) | 25/08/2026 |

## 15. Idées non encore rattachées à un sujet

| | Document |
|:---:|:---|
| 🔍 | [Idées d'améliorations](possible_upgrades/upgrade_ideas.md) — vivier courant |
| 🗄️ | [Idées regroupées](possible_upgrades/_archives/idees_regroupees.md) · [10/06](possible_upgrades/_archives/analysis_reports_idee_regroupee_ideas_10-06-2026.md) · [post-implémentations](possible_upgrades/_archives/analysis_reports_idee_regroupee_ideas_after_implementations.md) |
| 🗄️ | Prototypes d'évolutions : [analyse 1](possible_upgrades/_archives/1_analyse_techniques_evols.md) · [proto 1](possible_upgrades/_archives/1_proto_futures_evols.md) · [analyse 2](possible_upgrades/_archives/2_analyse_techniques_evols.md) · [proto 2](possible_upgrades/_archives/2_proto_futures_evols.md) |

## 16. Outils de développement

*Chantier **P-30** de [`ROADMAP.md`](ROADMAP.md) — livré, fusionné dans `main` le 2026-09-15 (PR #36).*

| | Document | Date |
|:---:|:---|:---|
| 📐🔨 | [Menu de debug, lot 1 — manipulateur de run](superpowers/specs/2026-09-05-menu-debug-lot-1-manipulateur-de-run-design.md) · [plan](superpowers/plans/2026-09-05-menu-debug-lot-1.md) | 05/09/2026 |
| 📐🔨 | [Menu de debug, lot 2 — éditeur de contenu](superpowers/specs/2026-09-06-menu-debug-lot-2-editeur-de-contenu-design.md) · [plan](superpowers/plans/2026-09-06-menu-debug-lot-2.md) | 06/09/2026 |
| 📐🔨 | [Éditeur de contenu — création guidée](superpowers/specs/2026-09-08-editeur-de-contenu-creation-guidee-design.md) · [plan](superpowers/plans/2026-09-08-editeur-de-contenu-creation-guidee.md) | 08/09/2026 |
| 📐🔨 | [Éditeur de contenu — formulaire inféré et ressources liées](superpowers/specs/2026-09-14-editeur-de-contenu-formulaire-infere-et-ressources-design.md) · [plan](superpowers/plans/2026-09-14-editeur-de-contenu-formulaire-infere-et-ressources.md) | 14/09/2026 |
| 📐🔨 | [Éditeur de contenu — habillage « éditeur »](superpowers/specs/2026-09-15-editeur-de-contenu-habillage-editeur-design.md) · [plan](superpowers/plans/2026-09-15-editeur-de-contenu-habillage-editeur.md) | 15/09/2026 |

---

## Ce qui n'est pas ici

Ce sommaire ne couvre que `docs/`. Trois autres emplacements portent des réponses, pas des documents :

| Question | Emplacement |
|:---|:---|
| Ce qui existe et ses métriques | `.obsidian_vault/_memory_bank/` |
| Pourquoi une décision a été prise | `.obsidian_vault/_adr/` |
| Une règle de jeu · un pattern d'architecture | `.obsidian_vault/_rules/` · `.obsidian_vault/_patterns/` |

`.obsidian_vault/_archive/` est en **lecture seule définitive**.

---

*Index de navigation. Il ne porte aucun fait et n'a donc jamais à être re-mesuré — seulement
complété quand un document est ajouté à `docs/`.*
