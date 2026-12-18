# Vague 8 — `0.6.8` — le tier 4 — compte rendu

**Branche** : `feat/v0.6.8-bestiaire-tier-4` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B237 à B244, B248, §1.25 et §1.26 ; B266 à B268, §1.31) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_8_tier_4_lourd_spec.md) · **Fiche** : [vague 8](../../chantiers/chantier_bestiaire/vague_8_tier_4.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_bestiaire/README.md), §6)

*Ouvert le 12/12 à la fin de la partie 1 (viser un allié et le soutien), complété le même jour à la fin de la partie 2 (les six ennemis), fermé à la fin de la vague.*

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-12-bestiaire-vague-8-tests-manuels.md), 18 tests) :
1. **La cible du Chaman (T1 à T3).** Il soigne l'allié le plus blessé passé 25 % de PV perdus, sinon renforce le plus fort, et ne frappe que seul ; sa cible meurt avant qu'il agisse : il en prend une autre, sa pastille ne change pas. Aucune marque pendant la roulette du champion. Une erreur ici se joue sans rien lever : aucun test ne voit l'écran.
2. **La marque et le « +N » à l'écran (T4 à T7, T12).** **Rien de l'écran n'a été vu dans le jeu lancé** : aucun ennemi livré avant la vague n'était un soutien ni n'avait trois effets. Le médaillon (gris sous le Gel, deux Chamans sur un allié, à côté d'une couronne de champion à cinq ennemis) et le « +1 » gris sont faits d'après les maquettes que tu as retenues.
3. **Les six en combat (T8 à T11, T14).** Repères à l'acte 16 : le Chaman 395 PV, soin 113, +19 de Puissance, Coup de bâton 85 ; la Décharge de l'Élémentaire de foudre 94, et non 132. Deux ombres à juger : celle du Chaman sous un seul pied, celle de l'Élémentaire de foudre décalée parce qu'il flotte.
4. **Le tirage (T13)** : le tier 4 dès l'élite et le boss de l'acte 13, au combat normal dès l'acte 16.

**Les arbitrages que le joueur verra** : ceux que tu as tranchés — le soin en cœur rose, le renfort à la pastille de Puissance (B266), le « +N » gris (B267), les textes « 25 % » et « sans allié » (B268) ; la cible nommée par son nom nu (A27) ; toutes les marques cachées pendant la roulette, pas seulement celles du champion ; la note de patch « dès l'acte 13 chez les élites et les boss ».

**Faits sans toi** : autonomie `strict`. Hors B266 à B268, tous les arbitrages sont de classe T ; aucune décision absente, aucun n'amende une décision B.

**Risques connus** : l'écran jamais vu ; une Puissance de 99 tours passe à 98 au tour suivant (`tickStatuses`, antérieur à la vague, l'Orc l'a déjà : T17, à observer ; à la file de la ROADMAP) ; le Windows non vu.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/support_rules_test.dart test/unit/combat_controller_test.dart test/encounter_system_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — la cible `ally` et son sélecteur en donnée, le soin `heal`, les familles, la cible choisie à l'annonce et redésignée à chaque écriture de l'état, `has_target`, les intentions à trois effets, les phrases avec la cible, la marque du soutien, le « +N », l'éditeur | 5 commits (`43fbf39e..c1d64839`) et la correction de la revue d'ensemble ; revue par tâche pour les tâches 2 (la cible, à risque) et 4 (l'affichage), approuvées sans important ; revue d'ensemble « prête avec corrections », sans critique ni important | 2161 → **2187** | propre |
| Partie 2 — les six sprites et leurs ombres, les six `enemy.json` (trois Élémentaires, le Chevalier spectral, le Chaman orc, le Docteur de la peste), le test des tirages du tier 4 | 3 commits (`9bb2d6df..4476e52e`), après les tâches écrites au fichier `5dcb3641` ; revue par tâche pour la tâche 7 (les six ennemis, à risque), conforme valeur par valeur ; revue d'ensemble « prête avec corrections », aucun constat dans le code, les corrections portant sur le cahier manuel | 2187 → **2188** | propre |

Version `0.6.8` (déjà portée par `pubspec.yaml`, la note et le site : l'export du journal, fiche de la vague, « Porte d'entrée »), base `1da18517` (`main`, `v0.6.7`). Les outils : Superpowers 7.0.0 (`bb92a77`), Claude Code 2.1.340.

## 2. Les arbitrages

Une ligne par arbitrage. Les décisions A1 à A27 et B1 à B10 sont au fichier de lot, §2, avec leur raison ; leurs options écartées, à son §6.

### 2.1. Au fichier de lot et à sa relecture

| Question | Cl. | Choix | Filtre |
|:---|:---:|:---|:---|
| Le poids | T | Lourd — S1, S2, S3, S5, S7 : S3 ajouté à la fiche (la cible se lit à l'annonce et se redésigne avant l'action) | README §6.1 |
| Deux soigneurs (A9) | T | Un soutien ne vise jamais un soutien | 1 (B239, laissée à la spec) |
| Les couleurs du soutien (P1) | P | Le soin en cœur rose, le renfort à la pastille de Puissance d'aujourd'hui | **B266** |
| La pastille « +N » (P2) | P | Grise, sans icône | **B267** |
| Les textes neufs (P3) | P | La règle du Chaman lit son seuil (« 25 % ») et dit « sans allié » | **B268** |
| La cible nommée (A27) | T | Le nom nu, comme le `{enemy}` des phrases d'aujourd'hui | 5, 8 |
| Une tâche qui finit au vert (tour, bloquant) | T | Une valeur d'énumération neuve entre avec tous ses `switch` dans la même tâche ; tâches 1 à 3 redécoupées | orchestration §3.5 |
| Trois effets (tour, moyen) | T | Le deuxième et le troisième sont deux altérations à durée sur le héros, distinctes (A15) | 1 (B243, B244) |
| Le soutien sans cible (A10) | T | Il en cherche une à chaque écriture de l'état, pour une intention `ally` seulement | 1 (B239) |
| `baseDamage` de l'Élémentaire de foudre (B5) | T | 10 et non 14 : un coup unique ne descend jamais sous `baseDamage × m` | 1 (B243) |

### 2.2. À l'implémentation de la partie 1 (SDD)

Aucune décision absente au sens du README §6.5 : les choix ci-dessous sont de forme, laissés à l'implémentation par le fichier de lot (qui ne fixe aucune signature).

| Tâche | Choix | Coût s'il est faux |
|:---|:---|:---|
| 1 | Les deux lignes neuves de `castable` en fin de table | un ordre de liste |
| 1 | `clearIntent` efface aussi la cible (A7, « nulle sinon ») | une cible que la tâche 2 réécrit |
| 1 | La cible se lit en un seul point, `EnemyCast.allyTarget` (absente ou à 0 PV : nulle) | un renommage |
| 1 | Une ligne de famille porte un booléen `ally` ; seul `"target": "ally"` s'y écrit | un champ |
| 1 | `heal` vaut au moins 1, comme `damage`, `armor` et `apply_status` | un refus au chargement |
| 1 | Les clés ARB ; la fiche sans cible : « N'aura plus d'allié à soutenir. » (B268 sans « À son tour ») | un texte |
| 2 | Pour `strongest`, un allié sans effet `damage` compte 0 et reste candidat | un renfort sur un allié qui ne frappe pas |
| 2 | Le refus de `has_target` sans effet `ally` vit dans `EnemyIntent.fromJson`, symétrique de `can_summon` | un déplacement de code |
| 3 | La clause de soin de la règle du Chaman n'affiche pas sa valeur : B268 prime sur A24 | un nombre à ajouter |
| 3 | Une clause de la règle = un verbe et une cible (couvre soin / `strongest`, Puissance / `most_wounded`) | aucun, non livré |
| 3 | Le « +N » d'un ennemi gelé prend le gris des pastilles barrées | une couleur |
| 4 | Toutes les marques cachées pendant la roulette, pas seulement celles du champion (A21) | des marques visibles plus tôt |
| 4 | Le cerne d'encre de 2 du médaillon, repris de la maquette | un trait |
| revue | Le pas des médaillons (36) et la marge du « +N » (10) ramenés à la maquette retenue (B266, B267) | deux constantes |
| revue | Laissés : le Gel posé à 3 dans un test (convention existante), le test d'ouverture non reproductible (risque ≈ 4⁻⁵⁰), le seuil `minLost` sans effet hors `has_target` (fidèle à A10 ; à décider pour un futur soutien non conditionnel), le chevauchement possible à cinq ennemis (au cahier manuel) | — |

### 2.3. À l'écriture et à l'implémentation de la partie 2

Aucune décision absente ; aucune question P ni D.

| Question | Cl. | Choix | Coût s'il est faux |
|:---|:---:|:---|:---|
| La place des tâches faites (fichier à 34,9 Ko, plafond 35) | T | La partie 1 condensée en un paragraphe, comme la vague 7 (`102d71c1`) ; le fichier à 33,0 Ko | aucun |
| Les canevas de B8 | T | Re-mesurés sur les `.aseprite` (8 × 16 de plus que le catalogue, qui donne la boîte de la figure) : une mesure, pas une décision | un export refusé |
| B11 | T | Le test des tirages lit les actes dans `tierOpeningActs` et `nodeActOffsets` (règle 2) | un test qui suit mal un réglage |
| B12 | T | Aucun test n'affirme les valeurs des six : la revue de la tâche 7 les garde, et les calcule à l'acte 16 | une valeur fausse vue au test |
| B13 | T | L'ordre du Miasme : coup, Vulnérable, Faiblesse (B243, B244) | l'ordre des pastilles |
| 7 | T | La garde nominative du test des intentions (les ennemis à deux effets) reçoit les trois Élémentaires, comme un compte | un nom de trop |
| revue | T | Pas de vague de correction : tous les constats portent sur la liste du cahier, écrit à la clôture ; l'ordre non alphabétique d'une liste d'ids laissé | aucun |
| revue | T | Une Puissance de 99 tours vieillit à 98 (`tickStatuses`), défaut antérieur (l'Orc) : laissé hors de la vague, au cahier et à la file | un renfort qui affiche « 98 tours » |

## 3. Les tests manuels

[18 tests](2026-12-12-bestiaire-vague-8-tests-manuels.md), du plus risqué au moins risqué, écrits sur les rapports des tâches et corrigés par la revue d'ensemble de la partie 2 (le point des valeurs de l'acte 13, faux, repris). Résultat : **18 ✅ · 0 ❌**, validés par le propriétaire le 13/12 ; deux défauts mineurs à T14, les ombres, corrigés en `543de063` (« Corrections du 12/12 »).

## 4. Trouvé périmé, et pour la file

- La fiche ne relevait pas que le Miasme, à trois effets, était refusé (`maxEffects` 2), ni que le `baseDamage` 14 du catalogue fausserait la Décharge ; « sauter à l'acte d'ouverture » existait déjà au debug ; le poids du champion est 1,5 dans `encounters.json` (`735518c5`), pas le 2 de B234.
- La maquette des prérequis montrait un « ⊖ » pour le renfort : un mauvais code d'icône ; la flèche montante de B240 est bien celle du jeu.
- `tickStatuses` (`lib/models/entity_stats.dart`) n'épargne pas la durée 99 : une Puissance « permanente » (le renfort du Chaman, la Puissance que l'Orc se donne) passe à 98 et la fiche afficherait « 98 tours ». Antérieur à la vague ; à corriger dans le code, pas dans la donnée.
- Pour un futur soutien qui ne serait pas sous `has_target`, le seuil `minLost` ne déciderait jamais : la donnée devrait le refuser hors `has_target`, à trancher le jour venu.

## 5. Les leçons

1. **Un fichier de lot lourd plein dès la partie 1 (34,9 Ko sur 35) n'a laissé la place à la partie 2 qu'en condensant la partie faite**, comme à la vague 7. Amendement proposé au README §6.3 : écrire que les tâches faites d'une partie se condensent en un paragraphe à l'écriture de la suivante, le plafond s'appliquant au fichier final.
2. **Le rédacteur d'une partie 2 doit lire la règle 2 avant le modèle d'une vague passée** : les tâches 8 et 9 de la vague 6 affirmaient des valeurs livrées. Amendement : au gabarit du rédacteur (§6.3), « un modèle antérieur à ADR-137 ne se reprend pas pour ses tests ».
3. **Un cahier manuel écrit sur le rapport d'une tâche porte des chiffres à recalculer** : le point de l'élite de l'acte 13 avait les valeurs de l'acte 16. La revue d'ensemble l'a vu parce qu'on lui a demandé de vérifier les points ; à garder dans sa consigne. Rien d'autre.
4. **Écrire tout le soutien avant tout ennemi soutien** a laissé l'écran invisible jusqu'au test du propriétaire. Rien : c'est l'ordre de la fiche (le mécanisme d'abord), et le cahier le signale en tête.

## 6. Les statistiques de la session

**Mesuré le 12/12/2026 à 21:47**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (la relecture du propriétaire, 18:58 → 19:32, 34 min) · durée : 3 h 23 de bout en bout (18:25 → 21:47), dont 2 h 49 hors arrêt et 1 h 56 de travail de l'orchestrateur · tours de spec : 1 · tours de plan : 0
Prix lus le 12/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ ; Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0820 $ (BCE, 11/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 57 | — | 1 h 24 | 0 h 13 | 1 h 56 | 4 h 30 |
| Agents — Opus / Sonnet | 4 / 0 | — | 9 / 6 | 1 / 3 | Opus 5.5 | 14 / 9 |
| Appels au modèle | 292 | — | 448 | 95 | 163 | 998 |
| Jetons traités, dont hors cache | 57,30 M, dont 1,81 M | — | 67,61 M, dont 2,13 M | 17,44 M, dont 0,45 M | 39,55 M, dont 0,58 M | 181,90 M, dont 4,96 M |
| Sortie (minimum) | 287 904 | — | 366 123 | 77 684 | 118 672 | 850 383 |
| Coût API — $ / € | 25,86 / 23,90 | — | 28,10 / 25,97 | 6,16 / 5,70 | 14,75 / 13,63 | **74,87 / 69,20** |

Les colonnes : *Spec*, le fichier de lot, la page de maquettes, le vérificateur et le rédacteur des tâches de la partie 2 ; *Implémentation*, les huit implémenteurs (tâches 3, 5, 6 et 8 sur Sonnet), les revues par tâche, les deux revues d'ensemble, le correcteur et la re-revue (Sonnet) ; *Fin de vague*, la note de patch, `memory-bank-sync` et les tests manuels, plus l'agent de mesure (lui-même exclu : la mesure s'arrête à son lancement, 21:47:42). Le temps actif des étapes est cumulé et dépasse la durée réelle ; *hors cache* compte l'entrée hors cache et les écritures en cache.

## Corrections du 12/12/2026

**Le test du propriétaire, le soir même** : les médaillons se voient, et les effets du Chaman vont bien à l'ennemi que son médaillon désigne. Deux défauts d'image, à T14 ([tests manuels](2026-12-12-bestiaire-vague-8-tests-manuels.md), défauts 1 et 2), corrigés en `543de063` : l'ombre du Chaman, posée sous le seul pied d'appui parce que l'autre est levé, est redessinée sur l'empreinte des deux pieds, centrée sous le corps ; l'Élémentaire de foudre flotte, son calque Ombre est vidé, comme celui du Corbeau. Les deux sources `.aseprite` sont corrigées puis réexportées, les créatures restent identiques octet pour octet ; le test strict des tiers 2 à 4 admet l'ombre vide de l'Élémentaire de foudre, nommé comme un contenu livré. Revue : l'orchestrateur a vu les deux images de contrôle. 2188 tests verts, `dart analyze` propre.

**Mesuré le 12/12/2026 à 22:17**, de 21:47:42 à 22:17:23 — sessions : 1 · arrêts : 0 (le propriétaire a testé de 21:47 à 22:10, hors mesure) · durée : 7 min de bout en bout (22:10 → 22:17, depuis son message « Tout est okay… »), dont 14 min de temps actif cumulé · prix et taux de la mesure du même jour (non relus)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | — | — | 3 min | 2 min | 9 min | 14 min |
| Agents — Opus / Sonnet | — | — | 0 / 1 | 0 / 1 | Opus 5.5 | 0 / 2 |
| Appels au modèle | — | — | 15 | 11 | 28 | 54 |
| Jetons traités, dont hors cache | — | — | 1,26 M, dont 0,09 M | 1,10 M, dont 0,12 M | 8,17 M, dont 0,04 M | 10,53 M, dont 0,25 M |
| Sortie (minimum) | — | — | 7 209 | 11 201 | 21 011 | 39 421 |
| Coût API — $ / € | — | — | 0,42 / 0,39 | 0,50 / 0,47 | 2,39 / 2,21 | **3,31 / 3,06** |

*Implémentation* : « Corriger deux ombres du tier 4 » (`543de063`). *Fin de vague* : l'agent de mesure, sa première mesure comprise (elle tombait après la coupure de 21:47:42) ; sa seconde mesure, en cours, est exclue.
