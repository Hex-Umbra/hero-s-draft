---
description: Closing record of the bestiary programme (P-05, waves 1 to 10, 0.6.1 to 0.7.0) — records that the light wave method of ADR-133 held from wave 6 to wave 10 and that its safety net fired once, in wave 10; separates by proof the method amendments the owner adopted (the three of ADR-133 D5, written in the bestiary README §5 and §6, and the three test rules of ADR-137) from those the wave reports of waves 7 to 9 only proposed, which live nowhere but in their §5; records the three amendments of the wave-10 report, adopted by the owner on 2026-12-17 and written in the bestiary README §6.3 and §6.6; decides nothing new; completes ADR-133
---

# ADR-141 — Ce que le Chantier du Bestiaire Lègue à la Méthode par Vagues

### Statut

✅ Accepté — 2026-12-17, session de clôture du chantier du bestiaire
([README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §4, ligne « la clôture » ;
[fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)
§8.9, point 3, adapté). **Décision de méthode, sans code.** Ne décide rien de neuf : il rassemble ce
que les §5 « Les leçons » des comptes rendus des vagues 6 à 10 établissent, et sépare, par la preuve
écrite, ce que le propriétaire a adopté de ce qui n'est que proposé. **Complète
[ADR-133](ADR-133-la-methode-allegee-par-vagues.md)**, qui ne change que de Statut. Sur le modèle
d'[ADR-120](ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md), qui fit le même
bilan pour le chantier précédent.

**D3 tranché le 2026-12-18 par [ADR-142](ADR-142-dix-retouches-et-des-versions-sans-trou.md)** : tous
adoptés, sauf P3.

### Contexte

Le chantier est clos : dix vagues, de `0.6.1` à `0.7.0`, la dernière fusionnée par la PR #91 et
taguée `v0.7.0` le 2026-12-17 ([ADR-140](ADR-140-les-boss.md) ; clôture à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières)).
Les vagues 1 à 5 ont suivi la méthode d'ADR-102, 103, 108, 113 et d'ADR-120 D1 ; **à partir de la
vague 6, la méthode allégée** ([ADR-133](ADR-133-la-methode-allegee-par-vagues.md)), dont le texte
fait foi au README du chantier, §6. Cet ADR part de la vague 6.

Chaque compte rendu finit par ses leçons, chacune avec l'amendement qu'elle propose, ou « rien ».
**Un amendement est tenu pour adopté s'il est écrit au README du chantier (§0, §5, §6 et ses
gabarits) ou dans un ADR accepté.** Recherche par `grep` le 2026-12-17 sur ces textes : seuls les
amendements de la vague 6 y sont, et les règles des tests d'ADR-137 ; aucun de ceux des vagues 7 à 9,
qui ne vivent que dans les §5 des comptes rendus, comme ceux du chantier précédent avant ADR-120.
Les trois de la vague 10, posés au propriétaire le même jour, sont adoptés et écrits au README
pendant la session de clôture (D4).

### Décision

**D1 — La méthode allégée a tenu de la vague 6 à la vague 10.** Chaque vague a eu un fichier de lot
à la place de la spec et du plan (journal du README, §4, colonnes « Spec » et « Plan »), la relecture
du propriétaire, un vérificateur neuf pour un tour, et la revue d'ensemble. Mesures des comptes
rendus (§5 et §6) et du journal, non re-mesurées ici :

| Vague | Triage | Tour du vérificateur | Décisions absentes · filet | Coût, première mesure du §6 | Test du propriétaire |
|:---|:---|:---|:---|:---|:---|
| 6 | lourd | 0/2/5/3 | aucune · non déclenché | 79,19 $ | 11 sur 11 |
| 7 | lourd ; lot 2 moyen | 1/6/11/2 | deux · non déclenché | 116,10 $ | 29 sur 29 |
| 8 | lourd | 1/1/6/3 | aucune · non déclenché | 74,87 $ | 18 sur 18 |
| 9 | lourd | 0/2/3/1 | aucune · non déclenché | 72,76 $ | cahier de 17, non rempli |
| 10 | lourd | 0/3/10/2 | trois à la tâche 9 · **joué**, levé le jour même | 117,66 $ | 19 sur 19 |

Chaque première mesure reste sous celle de la vague 5, la dernière d'avant la méthode (193,36 $, ADR-133). **Le
filet de §6.6 n'a joué qu'une fois, en vague 10** (README §4, ligne « Arrêts ») — et, selon la leçon 1
de son compte rendu, sur un détail qui n'a rien appris de la méthode.

**D2 — Ce qui est adopté, avec sa preuve écrite :**

| | Amendement | Né de | Écrit à |
|:---|:---|:---|:---|
| A1 | Garder la méthode allégée | vague 6, leçon 1 | ADR-133 D1 ; README §6.8, « Jugé le 05/12 : gardée » |
| A2 | Une valeur proposée au propriétaire se calcule sur les formules du jeu, avant la question (le prix par `calculateCombatRating` d'ADR-133 D5, reformulé depuis B229) | vague 6, leçon 2 | README §5, « Les questions du propriétaire » ; gabarit du rédacteur, §6.3 |
| A3 | Le rédacteur vérifie qu'aucune option d'une question P n'amende une décision B, sinon elle est D | vague 6, leçon 3 | gabarit du rédacteur, §6.3 ; vérificateur, §6.4, point 1 |
| A4 | Le script `task-brief` ne lit pas « Tâche N » : les fiches de tâche s'extraient par un script | vague 6, leçon 4 | README §6.5, « Les fiches de tâche » |
| A5 | Ce qu'un test garde : pas d'écran même en fonction pure, pas de valeur livrée, le filet de bascule supprimé avec sa vague | tri du 09/12, hors des leçons | [ADR-137](ADR-137-ce-qu-un-test-garde.md) ; README §6.5, « Ce qu'un test garde » |

**D3 — Ce qui n'est que proposé, non adopté** — absent du README §0, §5, §6 et des ADR acceptés au
`grep` du 2026-12-17 :

| | Amendement proposé | Né de |
|:---|:---|:---|
| P1 | Le fichier de lot marque « garde une décision P » les tests qui en gardent une ; la dépêche interdit de les réécrire sans le dire | vague 7, leçon 1 |
| P2 | Une tâche qui lève une garde que l'écran baisse porte un test « chaque sortie, une fois », sur un jeu monté sans rendu | vague 7, leçon 2 |
| P3 | Garder en fichier les paquets d'une revue longue | vague 7, leçon 4 |
| P4 | La dépêche de `patch-notes-writer` donne les noms affichés des effets cités | vague 7, leçon 5 |
| P5 | Les tâches faites d'une partie se condensent à l'écriture de la suivante, le plafond valant pour le fichier final — fait aux vagues 7 et 8 (journal), jamais écrit au §6.3 | vague 8, leçon 1 |
| P6 | Au gabarit du rédacteur : un modèle antérieur à ADR-137 ne se reprend pas pour ses tests | vague 8, leçon 2 |
| P7 | La consigne de la revue d'ensemble garde la vérification des points du cahier manuel | vague 8, leçon 3 |
| P8 | L'essai à blanc des données devient une étape du rédacteur quand la partie ne livre que des données | vague 9, leçon 1 |
| P9 | Toute exception à une décision B se pose en D, même si une autre décision B la suggère — le §6.3 ne dit que le cas d'une option qui en amende une | vague 9, leçon 2 |
| P10 | Au gabarit du cahier manuel, chaque attendu chiffré se vérifie dans le code — appliqué en vague 10 (leçon 5 : cinq précisions corrigées), jamais écrit | vague 9, leçon 3 |
| P11 | Comparer à la version d'avant, sur des milliers de combats, toute suppression d'un ancien chemin, le banc restant jetable | vague 10, leçon 4 |

**D4 — Les trois retouches de la vague 10 sont adoptées par le propriétaire le 2026-12-17** (« Les
trois », dans la session de clôture), sur les leçons 1 à 3 de son compte rendu, et écrites au README
du chantier (commit `426a9398`) :

| | Amendement adopté | Écrit à |
|:---|:---|:---|
| R1 | Le filet ne compte que les décisions absentes de classe P ou D ; une T se tranche et se consigne | §6.6, l. 261 : « trois décisions absentes de classe P ou D, ou plus, sur un même lot » |
| R2 | Au fichier de lot, une décision visuelle porte sa valeur, celle de la maquette validée | §6.3, l. 195 : « une décision visuelle porte sa valeur », jamais « éclaircie » seul |
| R3 | Au gabarit du rédacteur, un texte d'annonce s'écrit aussi pour le cas où l'action échoue | §6.3, l. 208 : « s'écrit aussi pour le cas où l'action annoncée échoue ou ne part pas » |

### Preuves dans le code

Aucun code : la décision porte sur la manière de travailler.

| Élément | Emplacement |
|:---|:---|
| Les leçons et leurs amendements | §5 de `docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md`, `docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md`, `docs/superpowers/reports/2026-12-12-bestiaire-vague-8-compte-rendu.md`, `docs/superpowers/reports/2026-12-15-bestiaire-vague-9-compte-rendu.md`, `docs/superpowers/reports/2026-12-17-bestiaire-vague-10-compte-rendu.md` ; coûts à leur §6 |
| Le texte qui porte l'adopté | [README du chantier](../../docs/chantiers/chantier_bestiaire/README.md), §5 et §6 ; R1 à R3, commit `426a9398` |
| Le triage, les tours, les décisions absentes, le filet | même README, §4 : le journal et la ligne « Arrêts » |

### Conséquences

- **Le prochain chantier, s'il se livre par vagues, part d'ADR-102, 103, 108, 113 (amendé par
  ADR-137), d'ADR-120 D1, d'ADR-133, de D2 et de D4** ; D3 est à trancher par le propriétaire, au
  plus tard à son ouverture. Choisir ce chantier et sa méthode lui revient (`docs/ROADMAP.md`).
- **Les seuils du triage n'ont jamais été recalés** (ADR-133, Conséquences) : toutes les vagues 6 à
  10 sont sorties lourdes, seul le lot 2 de la vague 7 moyen, et le §6.1 est inchangé.
- **Ce qui ne change pas** : le README du chantier reste le texte de ce chantier, clos, et ne se
  déplace pas ; le fichier d'orchestration reste figé ; les comptes rendus gardent leur forme.
