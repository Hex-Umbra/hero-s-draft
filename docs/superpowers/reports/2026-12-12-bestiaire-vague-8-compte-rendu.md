# Vague 8 — `0.6.8` — le tier 4 — compte rendu

**Branche** : `feat/v0.6.8-bestiaire-tier-4` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B237 à B244, B248, §1.25 et §1.26 ; B266 à B268, §1.31) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantier_bestiaire/spec/vague_8_tier_4_lourd_spec.md) · **Fiche** : [vague 8](../../chantier_bestiaire/vague_8_tier_4.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantier_bestiaire/README.md), §6)

*Ouvert le 12/12 à la fin de la partie 1 (viser un allié et le soutien), complété le même jour à la fin de la partie 2 (les six ennemis). La clôture le finit.*

## 0. Pour le propriétaire

*À écrire à la fin de la vague.*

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

*À écrire à la fin de la vague.*

## 4. Trouvé périmé, et pour la file

- La fiche ne relevait pas que le Miasme, à trois effets, était refusé (`maxEffects` 2), ni que le `baseDamage` 14 du catalogue fausserait la Décharge ; « sauter à l'acte d'ouverture » existait déjà au debug ; le poids du champion est 1,5 dans `encounters.json` (`735518c5`), pas le 2 de B234.
- La maquette des prérequis montrait un « ⊖ » pour le renfort : un mauvais code d'icône ; la flèche montante de B240 est bien celle du jeu.
- `tickStatuses` (`lib/models/entity_stats.dart`) n'épargne pas la durée 99 : une Puissance « permanente » (le renfort du Chaman, la Puissance que l'Orc se donne) passe à 98 et la fiche afficherait « 98 tours ». Antérieur à la vague ; à corriger dans le code, pas dans la donnée.
- Pour un futur soutien qui ne serait pas sous `has_target`, le seuil `minLost` ne déciderait jamais : la donnée devrait le refuser hors `has_target`, à trancher le jour venu.

## 5. Les leçons

*À écrire à la fin de la vague.*

## 6. Les statistiques de la session

*Mesurées juste avant le commit de l'étape 3.8.*
