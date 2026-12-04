# P-05 vague 5 — le tier 2, partie 2 — vérifications du plan

Ce fichier accompagne [le plan](2026-12-04-p05-bestiaire-tier-2-partie-2.md). L'orchestrateur le tient (ADR-108 D4) : les options écartées des arbitrages du plan, et le journal des tours de vérification.

## 1. Les options écartées

| # | Question | Classe | Options écartées | Choix | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| D1 | L'ordre des tâches | T | Les données avant les sprites ; le Squelette dans la même tâche que les six ; S8 en dernier | Les sprites, S8, le Squelette, puis les six et le pluriel du Rat — les vraies données respectent les fautes neuves de S8 | spec §10, 8 |
| D2 | Le contrôle strict des sept sprites | T | Le passer par le registre ; un paramètre du test tolérant | Un test neuf sur les sept ids écrits en clair, rouge tant que les images manquent | spec §4.8, 8 |
| D3 | Où l'export et l'arc écrivent leur travail | T | `art_src/tools/.work/`, le dossier par défaut | `build/art_work` et `build/arc_vague5/` | contraintes (D5 de la vague 4) |
| D4 | La relecture de chaque sprite dans l'arc | T | Le jeu lancé ; l'arc sur les PNG exportés | `creature_arc.py` sur les sources, en deux poses | 7, 8 |
| D5 | L'écriture des acteurs dans `enemyActions` (S8, point 3) | T | Les écrire à la fin de `resolveEnemyStatuses` ; une méthode d'ouverture appelée par Flame | L'écriture reste au premier pas du générateur ; un commentaire le dit, un test le garde | 1 (A21), 7 |
| D6 | Les deux fautes de `pack` (S8, point 2) | T | Les refuser dans `EnemyData.fromJson` ; deux contrôles indépendants, qui nommeraient deux fois un invoqué portant `pack` | Une faute par fautif, dans `resolveSummons` : l'invoqué au `pack` nommé à son invocateur, qui reste sans lien ; le porteur de `pack` que personne n'invoque et qui n'invoque pas, nommé pour lui-même | 5, 6 |
| D7 | Le rappel Flame `onEnemyKilled` (S8, point 1) | T | Le garder | Le retirer : champ, paramètre, câblage de l'écran, cinq constructions de tests | 5 (B178) |
| D8 | Le parcours des ennemis livrés devant l'invocation | T | Sauter les intentions `summon` | `readEverywhere(…, caster: carrier)`, chaque intention lue portée par son propre ennemi — sans lui, le parcours lève sur `rat_alpha` | 6, 8 |
| D9 | Le test de B130 | T | Fusionner les Tasks 3 et 4 | Réécrit deux fois : le Squelette en exception à la Task 3, puis étendu aux dix-sept à la Task 4 | 8 |
| D10 | L'ordre des clés des JSON | T | Tout autre ordre | Celui de l'alpha au §4.1 (`traits` avant `intents`) ; le Rat ajoute `name_plural_en` puis `name_plural_fr` après `name_fr` | spec §4.1, 8 |

### Les arbitrages de l'orchestrateur

| # | Question | Classe | Choix | Options écartées | Filtre |
|:---|:---|:---:|:---|:---|:---:|
| O7 | D'où se lit le contrôle « aucun diff » de la vérification finale (B1) | T | Du parent du commit de la Task 1 | `$BASE`, que les commits de l'orchestrateur touchent sous `docs/` ; exclure `docs/chantier_bestiaire` du seul commit de départ | 8 |
| O8 | Ce qui garde un sprite remplacé lu dans un `build/unit_test_assets` périmé (A2) | T | Le test strict vérifie aussi la taille de chaque image, celle du canevas de la spec §4.8 — le Squelette devient discriminant | Le dire « gardé par une étape » seulement | 8 |

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, deux vérificateurs neufs en parallèle sur `3204b1b2`, chacun rejouant sa moitié dans un clone jetable : A les Tasks 1 et 2 (2456, 2458 mesurés ; quatorze exports conformes ; sept mutations de code), B les Tasks 3 et 4 (2456 et 2459 sans les deux tests de la Task 2, soit 2458 et 2461 ; quinze mutations de données ; le filet du Squelette à 48 lignes, seul le champ `statuts`) — **prêt** (A), **à corriger** (B) | 0 | 1 | 5 | 4 | Par le rédacteur repris avec son contexte. Le moyen : le contrôle « aucun diff » lu depuis `$BASE` sur `docs/chantier_bestiaire`, que touchent les commits de l'orchestrateur (B1). Les mineurs : le test de D5 qui ne garde pas l'invoqué hors de `phaseActorIds` (A1) ; le Squelette ancien qui passe le contrôle strict (A2) ; deux imports non nommés (A3) ; la ré-écriture des traces, désindentée et en deux tours (B2) ; le Rat du test des fautes (B3). La rédaction : la sortie de l'export (A4) ; l'état de `git status` (A5) ; les fichiers du commit de la Task 3 (B4) ; deux plages de lignes (B5) | B1 : deux corrections proposées, le parent du commit de la Task 1 retenu (O7) ; A2 : deux corrections proposées, la taille dans le test strict retenue (O8) |
| 2 | différentiel, vérificateur neuf, sur le plan corrigé (241 lignes) ; trois corrections rejouées dans les clones du tour 1 — A2 (l'ancien Squelette rougit sur sa seule taille), A1 (la mutation vue par l'assertion neuve), B1 (la commande rend vide malgré un commit sous `docs/chantier_bestiaire` avant la Task 1) ; 2458 mesurés après la Task 2 — **prêt** | 0 | 0 | 2 | 1 | Les dix corrections du tour 1 faites et justes. Corrigé au passage par l'orchestrateur : le `--grep` qui retrouve la Task 1 ancré sur `^feat(bestiaire):`, un commit de journal pouvant reprendre ses mots (V2-2) ; « ci-dessous » pour « ci-dessus » (V2-5). La marge sous la moitié de la spec, 10 octets (V2-14), notée | — |
