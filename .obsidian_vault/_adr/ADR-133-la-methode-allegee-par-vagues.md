---
description: The light wave method, trialled on the bestiary's wave 6, is kept by the owner on 2026-12-05 and becomes the method of the bestiary programme (P-05) — after the branch the orchestrator triages the wave on seven signals (light, medium, heavy), one lot file per wave replaces the spec, the plans, their verification loops and the verification files, the owner reads it before the code and a heavy lot gets one fresh verifier for one round, per-task review is kept only for the risky task, a safety net sends a lot back to the spec-and-plan cycle; the method's text lives in the bestiary README §6 and is not copied here; amends ADR-108 D1, D2, D4 and the three-round rule of D3 (and through it ADR-102 D2 and D3), gives R31 its verdict (ADR-120 D5) by absorbing it; records the trial's measures and the three amendments proposed by lessons 2 to 4 of the wave-6 report, adopted by the owner the same day and written into the bestiary README §6
---

# ADR-133 — La Méthode Allégée par Vagues : un Fichier de Lot Trié selon son Poids, à la Place de la Spec, des Plans et de leurs Boucles de Vérification

### Statut

✅ Accepté — 2026-12-05, par le propriétaire, sur le jugement de l'essai au
[compte rendu de la vague 6 du bestiaire](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md)
(§5, leçon 1 ; §6) : « on valide le nouveau workflow allégé ». **Décision de méthode, sans code** :
`lib/`, `test/` et `assets/` sont inchangés. **Vaut pour le chantier du bestiaire (P-05), de la
vague 7 à sa clôture** ; la vague 6 en était l'essai, sous la même règle. Le texte de la méthode fait
foi au [README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §6 ; son pourquoi, à la
[proposition du 04/12](../../docs/possible_upgrades/04-12-2026_workflow_allege_par_vagues.md). Cet ADR
ne les recopie pas.

**Amende [ADR-108](ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md)** sur
D1, D2, D4 et la règle des trois tours de D3, et par lui
**[ADR-102](ADR-102-chantier-par-vagues-une-version-par-vague.md)** sur D2 et D3 (le cycle, la
boucle). **Complète [ADR-120](ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md)** :
R31, sans verdict à sa D5, en reçoit un. Les trois ne changent que de Statut. Le
[fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)
reste figé : l'amendement vit au README, comme la proposition le prévoyait (§2).

**Complété le 2026-12-17 par [ADR-141](ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md)**,
à la clôture du chantier : la méthode tenue de la vague 6 à la vague 10, et ce que leurs leçons ont
adopté ou seulement proposé.

### Contexte

ADR-108 a réduit les plans à des décisions et fait converger la vérification ; le coût restait dans
les documents. La vague 5 du bestiaire a produit une spec, deux plans et trois fichiers de
vérifications, environ 270 Ko, relus par des vérificateurs neufs à chaque tour, les plans rejoués dans
des clones, puis relus tâche par tâche par chaque implémenteur et chaque relecteur (proposition, §1).
Le seul allègement essayé, R31 — un plan sans spec, en vague 6 du chantier économie —, avait tenu une
fois, sans verdict ([ADR-120](ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D5).

Le 04/12, le propriétaire tranche les six questions de la proposition (§10, Q1 à Q6) : l'essai se
fait en vague 6, en voie lourde ; l'orchestrateur trie la vague ; le fichier de lot vit sous
`docs/chantiers/chantier_bestiaire/spec/` ; un vérificateur neuf, un tour, après ses réponses ; la fiche nomme
la tâche à risque ; le filet et les seuils du triage tels quels, ceux-ci « recalés après deux
vagues ». Le README §6 est écrit et fusionné le même jour (PR #69, `1657e7a5`).

**L'essai, mesuré** (compte rendu, §5, leçon 1, et §6 ; ses chiffres, non re-mesurés ici) :

| Mesure | Vague 6, méthode allégée | Comparée à |
|:---|:---|:---|
| Coût API de la vague | 79,19 $ | 193,36 $ à la vague 5 (41 %) |
| Document avant le code | fichier de lot, 24,48 $ | spec et plans de la vague 5, 107,38 $ (−77 %) |
| Implémentation | 28,15 $ | 42,38 $ |
| Durée de bout en bout | 3 h 12 | 6 h 52 |
| Taille des documents | 34,7 Ko, un fichier | 272 Ko de spec, plans et vérifications |
| Décisions absentes, bascules du filet | aucune, aucune | — |
| Défauts au test du propriétaire | 0 sur 11 | 0 sur 28 (vague 4), 1 sur 12 (vague 5) |

Triée lourde (S1, S2, S3, S5, S6, S7), la vague a eu un arrêt, à la relecture, sur cinq questions P
levées le même jour (B194 à B198) ; son vérificateur unique a rendu 0/2/5/3, dix constats corrigés,
aucun contesté ; les revues par tâche des tâches 2 et 5 ont approuvé d'emblée. Le contenu diffère de
celui de la vague 5 — le compte rendu le dit : la comparaison porte sur la méthode, sur une vague.
La vague a été fusionnée le 05/12 par la PR #73 (`1ccc4791`) et taguée `v0.6.6`.

### Décision

**D1 — La méthode allégée devient la méthode du chantier du bestiaire.** Elle remplace, dans le
fichier d'orchestration, ce que le README §6 énumère en tête : les étapes §3.3 et §3.4 (la spec, les
plans et leurs boucles), la revue par tâche de §3.5, les gabarits §4.1 à §4.4 et §4.6, les fichiers
de vérifications et l'arrêt après trois tours de son §6. Tout le reste de l'orchestration tient. Les
numéros d'étape restent : 3.3 est le fichier de lot, 3.4 sa relecture.

**D2 — Ses pièces sont celles du README, sans changement depuis l'essai** : le triage sur sept
signaux et ses seuils (§6.1) ; les trois voies (§6.2) ; le fichier de lot, son emplacement, son
plafond, ses six sections et son gabarit de rédacteur (§6.3) ; la relecture du propriétaire, et pour
un lot lourd un vérificateur neuf, un tour, sans rejeu ni tour différentiel (§6.4) ; l'implémentation,
les tests avant le code, la revue par tâche pour la seule tâche à risque et une proposée, la revue
d'ensemble gardée (§6.5) ; le filet et ses trois déclencheurs (§6.6) ; le journal et le compte rendu
(§6.7). « À l'essai » disparaît de son titre.

**D3 — Ce qu'elle amende d'ADR-108.** *D1* : il n'y a plus de plan ; la section « Les tâches » du
fichier de lot en tient lieu, sans signatures exactes, sans total de tests attendu, sans code sauf un
algorithme que la fiche impose ligne à ligne. *D2* : plus de boucle ; la grille de gravité demeure,
pour le seul tour d'un lot lourd. *D3* : les classes T · P · D, l'arbre de décision et l'autonomie
`strict` demeurent ; la règle des trois tours n'a plus d'objet, le filet en tient la place. *D4* :
plus de fichier de vérifications ; les options écartées sont la dernière section du fichier de lot.
D5, D6 et D7 d'ADR-108 tiennent, comme [ADR-113](ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md),
et la règle d'ADR-102 D3 : le vérificateur n'est jamais le rédacteur.

**D4 — R31 reçoit son verdict : absorbé.** Aucun lot n'a plus de spec séparée ; tout lot, quel que
soit son poids, n'a qu'un document, ou aucun pour un lot léger (README §0).

**D5 — Trois amendements, adoptés par le propriétaire le 2026-12-05** (« On valide les trois
amendements, applique-les »). Les leçons 2 à 4 du compte rendu de la vague 6 les proposent ; ils
sont écrits au README du chantier : A1 à la ligne « Les questions du propriétaire » et au gabarit du
rédacteur (§6.3), A2 aux gabarits du rédacteur et du vérificateur (§6.3, §6.4), A3 au §6.5.

| | Amendement adopté | Né de |
|:---|:---|:---|
| A1 | Un prix proposé au propriétaire se calcule par `calculateCombatRating` sur un registre de test, avant la question | leçon 2 — le prix de l'Orc, 81,9 à B193, vaut 75,9 au code (L1) |
| A2 | Le gabarit du rédacteur lui fait vérifier, pour chaque question P, qu'aucune option n'amende une décision B — sinon c'est une question D, qui arrête la vague | leçon 3 — la question P6 du rédacteur, dont une option amendait B180, reclassée T (A21) |
| A3 | Le README §6.5 signale que le script `task-brief` de Superpowers ne lit pas les titres « Tâche N », et dit comment extraire les fiches de tâche | leçon 4 — les fiches de tâche extraites par un script de l'orchestrateur |

### Preuves dans le code

Aucun code : la décision porte sur la manière de travailler.

| Élément | Emplacement |
|:---|:---|
| Le texte de la méthode, ses gabarits | [README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §6 ; son §0 pour le triage à l'ouverture et le suivi |
| Le pourquoi, les six questions tranchées | [proposition du 04/12](../../docs/possible_upgrades/04-12-2026_workflow_allege_par_vagues.md), §1, §10 |
| L'essai et sa mesure ; les trois amendements proposés | [compte rendu de la vague 6](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md), §5, §6 ; [tests manuels](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-tests-manuels.md) |
| Le premier fichier de lot | [`docs/chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md`](../../docs/chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md) |
| Le cycle qu'elle amende, figé | [fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6 |
| Le calcul que vise P1 | `lib/game/systems/encounter_system.dart`, `EncounterSystem.calculateCombatRating` |

### Conséquences

- **La vague 7, la refonte de la difficulté, s'ouvre sous cette méthode** : après la branche,
  l'orchestrateur la trie. Sa fiche attend son cadrage et ne dit pas encore son poids. Les fiches des
  vagues 8 et 9, écrites avant l'essai, parlent encore d'« une spec » et de « la spec et le plan » :
  leur ligne « Poids » n'est qu'une indication (README §6.1), et le fichier de lot prend la place
  qu'elles donnent à la spec.
- **Les seuils du triage restent à recaler après deux vagues** (Q6) : la vague 6 en est la première,
  et la seule où le triage a servi.
- **Le vérificateur unique d'un lot lourd est gardé** : la proposition le disait à retirer si son
  verdict était maigre (Q3) ; il a rendu dix constats, tous corrigés.
- **Le risque reste celui qu'ADR-108 nommait** : un document moins relu peut laisser passer un
  défaut. La mesure ne change pas — les ❌ du test du propriétaire (ADR-108 D6), et les décisions
  absentes rendues par l'implémentation, qui déclenchent le filet. Une vague mesurée est un indice,
  non une preuve.
- **Ce qui ne change pas** : une vague par version, une session par vague, un orchestrateur ; le
  propriétaire garde le test, la PR, la fusion et le tag ; les questions P tranchées avant l'ouverture,
  sur maquettes ; `patch-notes-writer` puis `memory-bank-sync` à la fin ; le compte rendu de 150 lignes
  au plus et le suivi non technique. Le fichier d'orchestration reste figé ; un chantier suivant reprend
  cette méthode s'il le décide à son ouverture.
