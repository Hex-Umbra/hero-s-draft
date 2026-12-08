# Vague 7 — `0.6.7` — la difficulté — compte rendu

**Branche** : `feat/v0.6.7-difficulte` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B199 à B224, §1.21 et §1.22) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md) · **Fiche** : [vague 7](../../chantier_bestiaire/vague_7_difficulte.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantier_bestiaire/README.md), §6)

*Ouvert le 08/12 à la fin de la partie 1 (le moteur, le revenu et le journal), complété le même jour à la fin de la partie 2 (le champion à l'écran). La clôture le finit.*

## 0. Pour le propriétaire

*À écrire à la clôture (3.8).*

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — les règles des rencontres en donnée, le moteur qui partage le budget, les familles d'effets, le revenu sur le budget, le journal (pic, usure brute, PV payés, alerte, `classes`) | 11 commits (`9829aa46..88b2acfd`), après la relecture `8f4ee382` ; revue par tâche pour les tâches 2 (le moteur, à risque) et 3 (les familles) ; revue d'ensemble « prête avec corrections », sans critique ni important, et sa vague de correction (`f5ea34a2..88b2acfd`) | 2568 → **2615** | propre |
| Partie 2 — le champion au milieu dans l'état, le déroulé en calculs, la garde et le point unique « le joueur peut agir », la sélection à l'écran (la roulette, l'échange, la croissance, la marque dorée, les valeurs d'escorte) | 6 commits (`48fa5688..335f1b80`), après les tâches écrites au fichier `102d71c1` ; revue par tâche pour les tâches 7 (la garde, à risque) et 8 (l'écran), approuvées sans important ; la tâche 6 renvoyée une fois par l'orchestrateur (le test d'uniformité de B217) ; revue d'ensemble « prête avec corrections », un important — la sortie unique de la séquence sans test —, et sa vague de correction (`7ee4db01..dac83c0d`) | 2615 → **2661** | propre |

## 2. Les arbitrages

Une ligne par arbitrage. Les décisions A1 à A38 et B1 à B19 sont au fichier de lot, §2, avec leur raison ; leurs options écartées, à son §6.

### 2.1. Le fichier de lot et sa relecture

| # | Question | Classe | Choix | Filtre |
|:---|:---|:---:|:---|:---:|
| A1 à A16 | Où vivent les valeurs ; la courbe du budget ; le nœud ; ce qui sort du moteur ; le nombre, le tier, la courbe de vie ; le prix de base ; le partage ; le champion ; le boss ; les invoqués et le debug | T, P | `assets/data/encounters.json` ; 28, 61, 122, 176, 278 puis 40 + 55 × (acte − 1) (les actes 1 à 5 gardent la menace d'aujourd'hui, B199) ; le partage de B204 ; B216, B217, B218 | 1, 2, 4, 5, 8 |
| A17 à A22, A35, A36 | Les deux familles ; le Brise-armure ; « tier ouvert » ; la riposte ; la meute ; le point d'application ; le Feu ; la durée du Poison | T, P | La table des familles dans `encounters.json` ; B219 ; k compté sur le tier 1 et les quatre seuils ; la charge posée suit sa famille ; `effectiveEffect` seul ; le Feu en famille PV (B210 le nomme) ; la durée du Poison telle qu'écrite | 1, 5, 8 |
| A23 à A27 | L'XP et l'or ; les champs `xp` et `gold` ; les taux ; la table d'XP | T, P | Arrondi(part × taux) ; retirés des 23 fichiers et refusés ; **1 XP par point (A25, valeur de départ, T : B211 fixe le rythme, l'unité n'en est que l'échelle)** ; B220 ; 115 à 3 325 puis la règle | 1, 2 |
| A28 à A34 | Le pic ; l'usure ; les tours d'élite et de boss ; les classes ; les actes 1 et 2 ; le rapport de puissance ; la trace d'une rencontre | T, P | B212, B213, B209 (verdict « alerte »), B214, B221 ; la formule aux règles du journal | 1, 4, 5 |
| A37 | Le niveau sur la fiche ennemie | T (**visible**) | La ligne « Niv. N » sort : le niveau d'ennemi n'existe plus (B201) ; la fiche du héros garde le sien. **Né du tour du vérificateur** | 1, 7, 8 |
| B216 à B224 | Les neuf questions P du fichier (Q1 à Q9) | P | **Tranchées par le propriétaire le 08/12**, sur maquettes : huit sur la recommandation de la page ; **Q2 renversée** vers le choix du fichier — le champion tiré au hasard parmi les entrants, « le côté roulette russe » (B217) | — |
| R1 | Q2 sur la page : la recommandation passée de a à c au calcul des maquettes | T | La page recommandait c (le plus gros prix de base), le propriétaire a gardé a : la page n'amende pas le fichier sans réponse | — |
| V1 à V20 | Le tour du vérificateur : 1/6/11/2 | T | Tous corrigés, aucun contesté, filet non déclenché ; le bloquant : deux tests marqués « jamais d'attendu » changent de valeur (A16, B205) ; trois lectures tranchées par l'orchestrateur (A35, A36, A37) | 1, 7, 8 |

### 2.2. Les décisions de SDD, partie 1

| # | Décision | Coût si faux |
|:---|:---|:---|
| S1 | A24 (le retrait de `xp` et `gold`) passe de la tâche 1 à la tâche 4, la première où plus rien ne les lit | un ordre de commits |
| S2 | Les taux du revenu (1 XP et 0,26 or par point) entrent dans `encounters.json` à la tâche 1 : le moteur en a besoin | une clé à déplacer |
| S3 | A27 entier à la tâche 1 ; la tâche 4 ne vérifie que la montée de niveau | un test en moins |
| S4 | La tâche 2 répare ce que sa réécriture casse dans le journal et possède A34 ; la tâche 5 fait le reste | du travail qui glisse d'une tâche à l'autre |
| S5 | Une composition vide (aucun tier pesant n'a d'ennemi qui tienne) n'a pas de repli : le tier 1 pèse toujours au moins 0,25 et porte des ennemis d'une place. **Décision absente n° 1** | un combat vide sur des données futures |
| S6 | Un `boss_` garde k = 0 : « ses stats écrites » (A14) couvre ses effets | un `boss_` un peu plus doux |
| S7 | Le prix de base (4, 5, 6) en donnée, au bloc `price` : A1 et B205 (« ses poids se calibrent ») | un bloc de trop |
| S8 | Le drapeau `isBoss` reprend son sens d'avant : un invoqué hérite celui du combat, l'ennemi du debug ne l'est pas (`charge_rules.dart:62` en dépend) | un porteur de charge à revoir |
| S9 | La part d'un ennemi seul est une fonction du moteur, `EncounterSystem.alone`, lue par le debug, le filet et le tutoriel (28 XP) | — |
| S10 | La table des familles est posée par référence sur l'instance, à la composition, à l'invocation et au debug ; requise par `scaledEnemy` ; une table vide par défaut pour une instance bâtie à la main | un futur constructeur direct qui l'oublie |
| S11 | Le lecteur de la riposte dans `status_readout.dart` passe aussi par `effectiveEffect` ; le test de la vague 3 « une Armure et une Puissance gardent leur valeur ecrite… » sort : A17 remplace la règle qu'il gardait | — |
| S12 | L'usure brute compte les ticks de Poison et de Feu posés par l'ennemi (B213) | une usure un peu forte, au calibrage |
| S13 | Le pic d'un acte est jugé sur la moyenne des pics de ses combats, comme l'usure ; une cellule « pic max », sans cible, montre le tour isolé qui tue (B212) | une cellule d'agrégat à changer |
| S14 | L'alerte, orange comme « à la limite », porte une pastille d'avertissement | — |
| S15 | De la revue d'ensemble, posés avant la partie 2 : une valeur sous 1 refusée au chargement pour les familles PV et douce ; une clé inconnue du bloc `classes` refusée ; la courbe du budget refusée si elle recule ou dépasse la droite ; `XpCurveData` exige son budget | — |
| S16 | Gardés tels quels : le chargement de `xp_curve.json` prend un budget plat si `encounters.json` est illisible — inatteignable, le démarrage échoue avant ; le paragraphe-lien du catalogue au lieu d'une colonne « Famille » | — |

**Décisions absentes** rendues par l'implémentation, partie 1 : une (S5). **Filet** (§6.6) : non déclenché.

### 2.3. Les décisions de SDD, partie 2

| # | Décision | Coût si faux |
|:---|:---|:---|
| S17 | B11 à B19 confirmés T avant la partie 2. B18 reprend la maquette acceptée (`maquettes_champion.py:56`, `images_selection.py:115`). B19 lit dans le « il y est toujours » de B207 « au milieu à l'ouverture de chaque élite » ; **au cahier des tests manuels** | replacer le champion au milieu après chaque mort : une règle de moteur en plus |
| S18 | Une revue par tâche pour les tâches 7 (à risque) et 8 (proposée par le rédacteur) ; la tâche 6 est revérifiée par l'orchestrateur | — |
| S19 | Le filet « sans diff » s'entend hors de l'ordre des ennemis d'élite que B11 change. Le réenregistrement prévu pour ce cas n'a pas servi : le filet est resté sans diff | un réenregistrement limité à l'ordre |
| S20 | La vue d'escorte d'un `boss_` champion n'est pas traitée : aucun `boss_` n'est dans les données, et le boss n'a pas de champion (B9). **Décision absente n° 2** | une vue d'escorte fausse sur un cas futur |
| S21 | B217 est gardé par un test : « chacun peut l'être », qui échoue si le tirage est constant. Rétabli par l'orchestrateur après la tâche 6 (`f7630881`) | — |
| S22 | **La garde se lève dans `initializeCombat`**, au moment où l'état s'écrit, quand `ChampionReveal.applies` le dit ; la séquence Flame ne fait que la baisser, à chaque sortie. Cela ferme la fenêtre entre l'ouverture et le premier geste de la séquence. La forme de B2 est amendée (« la séquence l'écrit ») | une garde levée sans séquence bloquerait le combat : d'où la sortie unique, testée sur un jeu monté |
| S23 | Le glisser d'une carte et le focus au toucher lisent `playerCanAct`. **Visible** : le glisser est aussi refusé au tour ennemi | un geste refusé que le joueur remarque ; au cahier et à la note de version |
| S24 | La main se range au passage à `isCombatEnded` ; après une victoire, le sceau de fin de tour n'est plus touchable (il relançait la victoire) | — |
| S25 | Au démontage de l'écran, la garde peut rester levée jusqu'à l'ouverture suivante, qui la baisse ; c'est sans effet, puisque seul `game_screen` la lit. Le code le dit en commentaire | — |
| S26 | De la revue d'ensemble : un test de logique monte un `HerosDraftGame` sans rendu, comme `heros_draft_game_targeting_test` (ce n'est pas un test d'écran au sens de D77), et compte une sortie pour chaque cas. `scaleAt` porte l'adoucissement, et l'écran l'appelle. Les lectures sans lecteur sont retirées. Le miroir Flame de la garde part de la valeur du provider. Les pinceaux de la marque sont mis en cache, et l'or est une seule constante | — |
| S27 | Gardés tels quels : les imports croisés de `combat_controller` et du contrôleur de la garde (`ref.read` à l'appel, sans cycle de providers) ; `_ended` dans l'effet, doublé par le contrôle `identical` du jeu : le test garde les deux ensemble, non chacun seul | — |

**Décisions absentes** rendues par l'implémentation, partie 2 : une (S20) ; sur la vague, deux. **Filet** (§6.6) : non déclenché.

**Pour le calibrage** (B215), relevés à l'implémentation : un ennemi seul prend tout le budget — un Slime d'élite à l'acte 7 monte à 392 PV et frappe 87 ; le boss seul de l'acte 6 frappe au-dessus de 80 ; le ×3 de la récompense « XP » sur un budget ×2 ; un Feu × m qui franchit une tranche de 3.
