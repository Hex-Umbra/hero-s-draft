# Vague 10 — `0.7.0` — les boss — compte rendu

**Branche** : `feat/v0.7.0-boss` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B288 à B311, §1.35 et §1.36 ; B312 à B318, §1.37) · **Fichier de lot** : [lourd — S1, S2, S3, S4, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_10_boss_lourd_spec.md) · **Fiche** : [vague 10](../../chantiers/chantier_bestiaire/vague_10_boss.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_bestiaire/README.md), §6)

*Ouvert le 17/12 à la fin de la partie 1 (la réserve, la courbe, les mécanismes, la barre, la carte), complété à la fin de la partie 2 (les trois boss et la Couvée), fermé à la fin de la vague.*

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-17-bestiaire-vague-10-tests-manuels.md), 19 tests) :
1. **La Mère sous 50 % (T1 à T3).** Le Festin, la colère, le Gel : tout dépend des petits encore en vie, tués avant ou après l'annonce.
2. **Le Roi (T4, T5).** Deux seuils d'un coup par une vraie carte n'ont jamais été vus ; tué par la carte qui franchit un seuil, il ne laisse entrer aucun slime.
3. **Le Seigneur (T6, T7).** L'écorce entièrement brisée annule le coup ; entamée, non.
4. **Ce que personne n'a vu ni entendu (T12, T15 à T18).** Une rune qui monte, une défaite contre un boss, le Berserker et le Mage, Windows, le son, les fiches anglaises du Seigneur et de la Couvée.

**À juger (T19)**, onze points ; les plus visibles :
- le Festin soigne la Mère sans nombre flottant ; Ponte, Festin et Couvée montrent les épées croisées d'une attaque ;
- la fiche du Seigneur ne dit pas les 24 d'Armure de sa seconde Écorce, celle du Roi ne dit pas qu'un slime sort à un seuil ;
- « L'écorce cède ! » est traversé par le nombre d'Armure perdue, et les cris passent sur les yeux des créatures.

**Les arbitrages que le joueur verra** : les tiens, B312 à B318, et la tête de la Mère éclaircie. **Trois textes faits sans toi**, à relire : la phrase du coup qui couvre (« … attaquera le héros pour 10 dégâts et gagnera 24 d'Armure. »), la tuile du tutoriel (« Le boss à affronter. La pastille est sa récompense. ») et l'infobulle du Festin sans proie (« Perd son tour. Au suivant, Morsure furieuse : 24 dégâts. »).

**Risques connus** : l'équilibrage est calculé, jamais joué (T16). L'acte 1 est dur pour un héros faible, les boss usent trop peu à l'acte 8, et un héros fort perd moins à foncer sur la Mère qu'à nettoyer ses petits, contre la règle de B298. Le jeu n'a été vu que dans Edge, en build de debug.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/boss_reserve_test.dart test/unit/enemy_phase_data_test.dart test/unit/summon_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — la réserve de boss et leur tirage, leur courbe de force, la phase qui fait entrer un ennemi, l'éclosion, la Ponte sautée, le Festin et la colère, le coup annulé, le boss au centre et sa barre, les têtes sur la carte et les outils | 12 commits (`0f639ff7..6b771d91`), correction de la revue d'ensemble comprise ; revue par tâche pour la 5 (le passage de la Mère, à risque) et la 7 (l'écran), approuvées sans critique ni important ; revue d'ensemble « prête après corrections », un important, 600 combats au hasard sans blocage | 2217 → **2407** | propre |
| Partie 2 — les trois boss et la Couvée (quatre `enemy.json`, quinze images), la fin du repli : un nœud de boss n'ouvre plus que sur un boss, un lieu sans boss est refusé au chargement | 4 commits (`46ebcaf4`, `aa2d6aa2`, `56ae1491`, `00c80bcf`) ; revue de la tâche 9, conforme ; revue d'ensemble « prête », deux mineurs ; 3 600 combats d'élite et ordinaires identiques à la `0.6.9`, 45 parties simulées de quatre actes sans blocage ; les trois boss joués au jeu lancé, actes 1 et 8, sans défaut de règle | 2407 → **2408** | propre |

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

[19 tests](2026-12-17-bestiaire-vague-10-tests-manuels.md), du plus risqué au moins risqué, chaque attendu que personne n'a vu vérifié dans le code. **19 ✅ · 0 ❌ · 0 non testés**, le 17/12, par le propriétaire ; les onze points à juger de T19 sont gardés tels quels, les trois textes faits sans lui compris.

## 4. Trouvé périmé, et pour la file

- **Pour la file** (antérieur à la vague) : sur l'arc ordinaire, les voisins sautent à leur place au lieu de glisser quand un ennemi entre, contre B174. Le glissement écrit pour les boss se généralise en une ligne de `layout_system.dart`.
- **Pour la file** (antérieurs à la vague, vus au jeu lancé) : en anglais, l'accueil garde « JOUER », « TUTORIEL », « DICTIONNAIRE », et la carte titre « World Map - Acte 1 » ; Foudre et Puissance ont la même icône ; « Niveau » en haut du combat compte les nœuds passés ; à 720 pixels de large, le mana et le bouton de fin de tour sortent de l'écran ; à six ennemis, les barres de droite se touchent.

## 5. Les leçons

1. **Le filet a joué sur un détail.** La troisième décision absente était la clarté d'une image ; les deux premières, un texte et un cas qu'aucune carte livrée n'atteint. L'arrêt n'a rien appris sur la méthode. Amendement proposé au README §6.6 : le filet ne compte que les décisions absentes de classe P ou D ; une T se consigne.
2. **« Éclaircie », sans valeur.** B314 décidait d'une image sans dire de combien. Amendement : au fichier de lot, une décision visuelle porte sa valeur, celle de la maquette validée.
3. **Deux décisions justes, un texte faux.** La règle de B298 et la phrase du Festin étaient chacune conformes ; ensemble, elles annonçaient un coup qui ne part pas. Ni les tests ni les revues ne l'ont vu, le jeu lancé si. Amendement : au gabarit du rédacteur, un texte d'annonce s'écrit aussi pour le cas où l'action échoue.
4. **Comparer à la version d'avant, sur des milliers de combats**, a prouvé que la fin du repli ne touchait ni l'élite ni l'ordinaire. À garder pour toute suppression d'un ancien chemin ; le banc reste jetable.
5. **Vérifier dans le code chaque attendu du cahier** (leçon 3 de la vague 9) a corrigé cinq précisions avant l'écriture. Rien à changer.

## 6. Les statistiques de la session

**Mesuré le 17/12/2026 à 03:00**, avant le commit de §3.8 — sessions : 1 · arrêts : 3 (la relecture du fichier de lot et ses questions, 19:05 → 20:00, 56 min ; la question du Roi des slimes, 20:09 → 20:10 ; le filet, 00:38 → 00:39) · durée : 8 h 39 de bout en bout (18:20 → 02:59), dont 7 h 42 hors arrêt et 3 h 05 de travail de l'orchestrateur · tours de spec : 1 · tours de plan : 0
Prix lus le 17/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ ; Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0704 $ (BCE, 16/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 49 | — | 8 h 39 | 0 h 31 | 3 h 05 | 13 h 05 |
| Agents — Opus / Sonnet | 3 / 0 | — | 14 / 5 | 2 / 1 | Opus 5.5 | 19 / 6 |
| Appels au modèle | 81 | — | 813 | 73 | 122 | 1 089 |
| Jetons traités, dont hors cache | 18,06 M, dont 1,64 M | — | 170,13 M, dont 6,50 M | 13,93 M, dont 1,39 M | 29,54 M, dont 1,01 M | 231,66 M, dont 10,54 M |
| Sortie (minimum) | 231 457 | — | 908 100 | 114 794 | 140 792 | 1 395 143 |
| Coût API — $ / € | 16,08 / 15,03 | — | 73,76 / 68,91 | 11,25 / 10,51 | 16,59 / 15,50 | **117,66 / 109,92** |

Les colonnes : *Spec*, le rédacteur du fichier de lot (tâches de la partie 2 comprises), la page de maquettes et le vérificateur ; *Implémentation*, les tâches 1 à 11, les revues des tâches 5, 7 et 9, les deux revues d'ensemble, les trois correcteurs et les trois boss joués au jeu lancé ; *Fin de vague*, la note de version, la mémoire et le cahier des tests manuels. L'agent de mesure est exclu. Le total est un minimum : 17 compactions n'ont pas laissé toute leur consommation dans les transcriptions.
