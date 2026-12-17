# Vague 10 — `0.7.0` — les boss — compte rendu

**Branche** : `feat/v0.7.0-boss` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B288 à B311, §1.35 et §1.36 ; B312 à B318, §1.37) · **Fichier de lot** : [lourd — S1, S2, S3, S4, S5, S7](../../chantier_bestiaire/spec/vague_10_boss_lourd_spec.md) · **Fiche** : [vague 10](../../chantier_bestiaire/vague_10_boss.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantier_bestiaire/README.md), §6)

*Ouvert le 17/12 à la fin de la partie 1 (la réserve, la courbe, les mécanismes, la barre, la carte), complété à la fin de la partie 2 (les trois boss et la Couvée), fermé à la fin de la vague.*

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — la réserve de boss et leur tirage, leur courbe de force, la phase qui fait entrer un ennemi, l'éclosion, la Ponte sautée, le Festin et la colère, le coup annulé, le boss au centre et sa barre, les têtes sur la carte et les outils | 12 commits (`0f639ff7..6b771d91`), correction de la revue d'ensemble comprise ; revue par tâche pour la 5 (le passage de la Mère, à risque) et la 7 (l'écran), approuvées sans critique ni important ; revue d'ensemble « prête après corrections », un important, 600 combats au hasard sans blocage | 2217 → **2407** | propre |
| Partie 2 — les trois boss et la Couvée (quatre `enemy.json`, treize images), la fin du repli : un nœud de boss n'ouvre plus que sur un boss, un lieu sans boss est refusé au chargement | 4 commits (`46ebcaf4`, `aa2d6aa2`, `56ae1491`, `00c80bcf`) ; revue de la tâche 9, conforme ; revue d'ensemble « prête », deux mineurs ; 3 600 combats d'élite et ordinaires identiques à la `0.6.9`, 45 parties simulées de quatre actes sans blocage ; les trois boss joués au jeu lancé, actes 1 et 8, sans défaut de règle | 2407 → **2408** | propre |

Version visée `0.7.0`, base `447fc616` (`main`). Les outils : Superpowers 7.0.0 (`bb92a77`), Claude Code 2.1.340.

## 2. Les arbitrages

Une ligne par arbitrage. Les décisions A1 à A44 et C1 à C8 sont au fichier de lot, §2, avec leur raison ; leurs options écartées, à son §6.

### 2.1. Au fichier de lot et à sa relecture

| Question | Cl. | Choix | Filtre |
|:---|:---:|:---|:---|
| Le poids | T | Lourd — S1, S2, S3, S4, S5, S7 | README §6.1 |
| La Mère gelée au Festin, ses derniers petits morts ce tour (D1) | D | Le Gel l'emporte | **B312** |
| Les icônes et les textes (P2), les têtes (P3), l'écorce qui casse (P4) | P | Les recommandations, sur maquettes | **B313** à **B315** |
| Un slime né pendant une carte (tour, moyen) | P | Il n'en subit pas la suite | **B316** |
| Le rang des petits (tour, mineur) | P | Ordinaire : riposte à 10 % | **B317** |
| Les statuts d'une Couvée qui éclôt (tour, mineur) | P | Gardés | **B318** |
| La proie du Festin (tour, moyen) | T | Elle quitte le plateau dans l'écriture du repas, sans récompense ni dégât au journal | 1 (B297), 5 |

### 2.2. À l'implémentation de la partie 1 (SDD)

Deux décisions absentes du fichier, de classe T, rendues par les implémenteurs (tâches 3 et 6) ; une autre, un texte, trouvée par la revue d'ensemble.

| Tâche | Choix | Coût s'il est faux |
|:---|:---|:---|
| 2 | Un petit invoqué par un ennemi du repli perd le rang de boss, qu'il avait en `0.6.9` : A10 ; le repli disparaît en partie 2 | aucun |
| 3 | **Absente** : une carte dont l'effet grandit par ennemi vivant compte le slime dès qu'il est là ; B316 ne protège que ce qu'il reçoit. Aucune carte livrée n'a cette échelle | aucun aujourd'hui |
| 4 | Refusés au chargement, hors du fichier : une éclosion sur un boss, un nombre de parts différent des phases à quitter, un éclos qui éclôt à son tour | aucun |
| 5 | La faim cède à la colère à chaque écriture tant que le Festin n'est pas annoncé : seule lecture qui donne la même issue dans les deux ordres du plateau | un cri un peu plus tôt |
| 5 | Le repas efface l'intention de la Mère jusqu'à la fin de la phase : sa pastille aurait visé un petit qu'elle ne mangera pas | aucun |
| 5 | Un Festin qui ne vise pas le plus fort, ou une faim sans ouverture : refusés | aucun |
| 6 | **Absente** : la phrase du coup qui couvre, « … attaquera le héros pour 10 dégâts et gagnera 24 d'Armure. », faite de deux phrases du jeu | un texte |
| 7 | Le voile d'Armure d'un boss suit B15 (l'Armure seule, « 40 celle d'un boss »), et non la part que dessine `barre.png` : la barre du Seigneur est toute bleue derrière son écorce pleine. Dit au propriétaire | une ligne |
| 7 | « L'écorce cède ! » reste un cran sous le cri de phase, comme la page l'annonçait ; il croise un instant le nombre d'Armure perdue | un décalage |
| 7 | C7 donnait la créature sans ses marges ; les canevas sont ceux de l'outil | aucun |
| 8 | Le tutoriel perd « une récompense chacun », que la phrase neuve répétait | un texte |
| revue | L'alpha partiel admis sur une ombre seule : celles de la Mère et de la Couvée, translucides, ont été validées par le propriétaire | une règle de test |
| revue | **Absente** : la tuile du tutoriel, « Le boss à affronter. La pastille est sa récompense. » | un texte |
| revue | Corrigés : un boss `summonedOnly` refusé, « boss » au journal de console, l'anneau entier autour des têtes. Laissés : un coup qui exige une Armure que sa liste ne donne jamais se charge ; la fiche ne dit ni les 24 d'Armure de l'Écorce de la phase 2, ni le slime qui entre à un seuil (A39 ne le demande pas), au cahier manuel | un Seigneur mal écrit serait muet ; une fiche plus courte que le combat |

### 2.3. À l'écriture et à l'implémentation de la partie 2

**Le filet (README §6.6) a joué le 17/12** : à la tâche 9, l'implémentation rendait sa troisième décision absente. La vague s'est arrêtée ; **le propriétaire a poursuivi à la méthode allégée**.

| Question | Cl. | Choix | Coût s'il est faux |
|:---|:---:|:---|:---|
| **Absente** : de combien éclaircir la tête de la Mère (tâche 9 ; B314 ne le disait pas) | P | × 1,6, **vu et gardé par le propriétaire** sur planche, contre × 1 et × 2 | une image à réexporter |
| **Absente** (10) : un ennemi ordinaire ajouté au menu de debug sur un nœud de boss | T | Les valeurs du combat ordinaire de l'acte | aucun, debug seul |
| **Absente** (10) : le boss tiré à l'entrée, faute de nom sur le nœud | T | Il n'est pas écrit sur le nœud : seules les sauvegardes d'avant la `0.7.0` y passent, et elles sont jetables | un autre boss à la reprise |
| **Absente** (11) : l'infobulle du Festin sans proie annonçait la Morsure furieuse pour ce tour, alors que la Mère le perd (B298) | T | « Perd son tour. Au suivant, Morsure furieuse : 24 dégâts. » ; la phrase avec proie ne change pas | un texte |
| Le tirage d'un combat entier (10) | T | Par la source de hasard du contrôleur, une seule | aucun |
| La fiche (revue 9) | T | Une Couvée n'a plus « Puissance 1 » mais 0 ; l'élan sans nom du Roi s'écrit « Élan 26, puis Écrasement royal 26 » | un texte |
| Revue d'ensemble | T | Corrigés : un test garde que le boss nommé par le nœud est celui du combat, un commentaire périmé | aucun |
| Jeu lancé (11) | T | Corrigé : le tiroir de debug débordait sur la ligne d'une Couvée. Les seize gênes relevées vont au cahier manuel, à juger par le propriétaire | un affichage |

## 3. Les tests manuels

À écrire à la fin de la vague.

## 4. Trouvé périmé, et pour la file

- **Pour la file** (antérieur à la vague) : sur l'arc ordinaire, les voisins sautent à leur place au lieu de glisser quand un ennemi entre, contre B174. Le glissement écrit pour les boss se généralise en une ligne de `layout_system.dart`.
