# Vague 7 — `0.6.7` — la difficulté — compte rendu

**Branche** : `feat/v0.6.7-difficulte` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B199 à B224, §1.21 et §1.22) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md) · **Fiche** : [vague 7](../../chantiers/chantier_bestiaire/vague_7_difficulte.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_bestiaire/README.md), §6)

*Ouvert le 08/12 à la fin de la partie 1 (le moteur, le revenu et le journal), complété le même jour à la fin de la partie 2 (le champion à l'écran). La clôture le finit.*

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-08-bestiaire-vague-7-tests-manuels.md), 29 tests) :
1. **La garde de la sélection (T1 à T5).** Pendant la roulette, rien ne répond, et la main revient toujours à la fin : par une victoire du debug en pleine roulette, en quittant l'écran, ou à la mort du champion. Une garde restée levée bloquerait le combat. Chaque sortie est gardée par un test sur un jeu monté, mais le jeu n'a été vu que dans le build web de debug, pas sous Windows (Smart App Control y bloque l'exécutable).
2. **Le moteur aux actes 1 et 2, puis au fil des actes (T6 à T8, T22, T23)** : le nombre d'ennemis, l'XP et l'or, deux niveaux par acte environ.
3. **Le champion à l'écran (T9 à T14, T19 à T21).** Deux rendus sont à juger : l'échange traverse un voisin en ligne droite quand le champion part d'un bord, avec 4 ou 5 ennemis ; la couronne pourrait recouvrir un voisin étroit. Le champion grandi ×1,15 est aussi filtré, puisque son pixel art n'est plus à l'échelle entière.
4. **Le calibrage (T27)**, à juger et non à corriger ici (B215) : un Slime d'élite seul à l'acte 7 monte à 392 PV et frappe 87 ; le boss de l'acte 6 frappe au-dessus de 80.

**Les arbitrages que le joueur verra** : le champion tiré au hasard parmi les entrants, la roulette russe que tu as voulue (B217) ; l'élite d'un seul ennemi couronnée d'emblée (B224) ; la fiche ennemie sans « Niv. N » (A37) ; le glisser d'une carte refusé au tour ennemi (S23) ; le sceau inactif après une victoire (S24) ; le champion au milieu à l'ouverture seulement, il suit ensuite l'arc (B19) ; 1 XP par point de budget (A25, l'échelle du rythme que B211 fixe).

**Faits sans toi** : autonomie `strict`. Tous les arbitrages ci-dessus sont de classe T, sauf B217 et B224 que tu as tranchés ; aucun n'amende une décision B.

**Risques connus** : le Windows non vu ; les émojis de statut du héros, qui s'affichent en carrés dans le build web (T28) ; le calibrage, à reprendre sur un run du journal.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/champion_reveal_exit_test.dart test/unit/champion_reveal_test.dart test/encounter_system_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — les règles des rencontres en donnée, le moteur qui partage le budget, les familles d'effets, le revenu sur le budget, le journal (pic, usure brute, PV payés, alerte, `classes`) | 11 commits (`9829aa46..88b2acfd`), après la relecture `8f4ee382` ; revue par tâche pour les tâches 2 (le moteur, à risque) et 3 (les familles) ; revue d'ensemble « prête avec corrections », sans critique ni important, et sa vague de correction (`f5ea34a2..88b2acfd`) | 2568 → **2615** | propre |
| Partie 2 — le champion au milieu dans l'état, le déroulé en calculs, la garde et le point unique « le joueur peut agir », la sélection à l'écran (la roulette, l'échange, la croissance, la marque dorée, les valeurs d'escorte) | 6 commits (`48fa5688..335f1b80`), après les tâches écrites au fichier `102d71c1` ; revue par tâche pour les tâches 7 (la garde, à risque) et 8 (l'écran), approuvées sans important ; la tâche 6 renvoyée une fois par l'orchestrateur (le test d'uniformité de B217) ; revue d'ensemble « prête avec corrections », un important — la sortie unique de la séquence sans test —, et sa vague de correction (`7ee4db01..dac83c0d`) | 2615 → **2661** | propre |

Version `0.6.7`, base `9d4fd554` (`main`, `v0.6.6`). La fin de vague compte la note (`fcf9fd01`, corrigée en `48a74855`) et `memory-bank-sync`. Les outils : Superpowers 7.0.0 (`bb92a77`), Claude Code 2.1.337.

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

## 3. Les tests manuels

Le [cahier](2026-12-08-bestiaire-vague-7-tests-manuels.md) : **29 ✅ · 0 ❌ · 0 non testés**, validés par le propriétaire le 09/12 en playtests Paladin. Deux défauts hors cahier, corrigés (sa table). Les chiffres calculés du cahier décrivent le lot 1, remplacé par le lot 2.

## 4. Trouvé périmé, et pour la file

- `CLAUDE.md` ne nommait ni `encounter_rules_data.dart` ni `encounters.json` : c'est corrigé à la clôture.
- La note de version, écrite par un agent, disait « Force » au lieu de « Puissance », et « un élite seul » : c'est corrigé par le skill (`48a74855`).
- Les implémenteurs sur Sonnet signent leurs commits « Claude Sonnet 5.5 » : c'est laissé tel quel, sans réécriture de l'historique.
- **Périmés par le moteur** (hors du lot, pour la porte d'entrée de la vague 8) : `maxTierAuthored` et la cadence d'un tier tous les cinq actes (B60, que B203 remplace) sont encore nommés aux fiches des vagues 8 et 9, au catalogue (#17), au README du chantier (l. 89), à `tool/run_journal/README.md` et dans `docs/ROADMAP.md` (l. 202 « restent à cadrer : la difficulté », l. 314).
- **Pour la file** : la traversée de l'échange et le chevauchement de la couronne, selon le test du propriétaire ; le calibrage (B215), sur un run du journal ; les pouvoirs du champion (P-14) et les vrais boss (vague 10), hors de cette vague.

## 5. Les leçons

1. **Un test qui garde une décision du propriétaire a été affaibli par son implémenteur** (B217, à la tâche 6) ; la suite restait verte. *Amendement* : le fichier de lot marque « garde une décision P » les tests qui en gardent une, et la dépêche interdit de les réécrire sans le dire.
2. **La sortie unique d'une séquence d'écran n'avait pas de test** : il manquait à la tâche à risque, et seule la revue d'ensemble l'a vu. *Amendement* : une tâche qui lève une garde que l'écran baisse porte, dès le fichier de lot, un test « chaque sortie, une fois », sur un jeu monté sans rendu.
3. **La place de la garde se lisait mal dans B2** (« la séquence l'écrit ») : une fenêtre restait ouverte entre l'ouverture et le premier geste. Elle a été arbitrée avant la tâche 8 (S22). *Amendement* : rien ; la lecture des risques de la fiche a suffi.
4. **Une revue d'ensemble longue (135 Ko de diff) s'est arrêtée sur un délai technique**, puis a repris par message, sans rien relire. *Amendement* : rien, sinon garder les paquets de revue en fichier.
5. **Une note de version écrite par un agent a pris un terme hors du vocabulaire du jeu.** *Amendement* : la dépêche de `patch-notes-writer` donne les noms affichés des effets cités.

## 6. Les statistiques de la session

**Mesuré le 08/12/2026 à 13:47**, avant le commit de §3.8. Sessions : 1, reprise après deux compactages (à 08:44 et à 12:15), dans le même fichier. Arrêts : 1, les neuf questions P du fichier de lot, de 00:21 à 08:44 (« Ok pour tes recommandations »), soit 8 h 22. Durée : 14 h 26 de bout en bout (07/12 23:20 → 08/12 13:46), dont 6 h 04 hors arrêt et 2 h 50 de travail de l'orchestrateur. Tours de spec : 1. Tours de plan : 0.

Prix lus le 08/12 sur https://platform.claude.com/docs/en/about-claude/pricing. Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ ; Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie). 1 € = 1,0865 $ (BCE, 07/12/2026, dernier cours publié à l'heure de la mesure). Suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés).

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 1 h 13 | — | 3 h 04 | 37 min | 2 h 50 | 7 h 44 |
| Agents — Opus / Sonnet | 3 / 0 | — | 10 / 8 | 1 / 3 | Opus 5.5 | 14 / 11 |
| Appels au modèle | 277 | — | 775 | 192 | 243 | 1 487 |
| Jetons traités, dont hors cache | 59,46 M, dont 1,77 M | — | 143,31 M, dont 3,80 M | 39,70 M, dont 0,88 M | 53,10 M, dont 0,81 M | 295,57 M, dont 7,25 M |
| Sortie (minimum) | 400 541 | — | 677 920 | 195 563 | 186 518 | 1 460 542 |
| Coût API — $ / € | 28,30 / 26,05 | — | 53,70 / 49,43 | 13,50 / 12,43 | 20,59 / 18,95 | **116,10 / 106,86** |

Les colonnes : *Spec*, le fichier de lot, ses maquettes et le vérificateur ; *Implémentation*, les huit implémenteurs (tâches 1, 4, 5 et 6 sur Sonnet), les revues et leurs corrections ; *Fin de vague*, la note, `memory-bank-sync`, les tests manuels et la mesure (un `web-fetch` sur Haiku exclu).

Les étapes sont attribuées par le `.meta.json` de chaque agent ; *hors cache* compte l'entrée hors cache et les écritures en cache. Le temps actif des étapes est cumulé et dépasse la durée réelle. La vague 6 coûtait 79 $ pour un lot de même poids : la partie 2 de celle-ci porte une séquence d'écran à risque, revue deux fois, et une revue d'ensemble relancée.

## Corrections du 08/12 et du 09/12

**Après la livraison, quatre playtests Paladin le 08/12**, chacun corrigé sur la branche : la ligne d'une rune de statut (`8463d2f7`) ; B225, le Rat sur une place entière (`55b03eca`) ; la musique absente sur le web (`4e9b33f3`) ; B226, l'élite à 0,8 de m (`f9696115`) ; B227, le Poison et le Feu à √m (`31ba09c8`) ; B228, les PV à 0,7 du bonus de m (`8aafd482`). **Le lot 2, la difficulté sans budget** (B229 à B233, [ADR-136](../../../.obsidian_vault/_adr/ADR-136-la-difficulte-sans-budget.md)) : un [fichier de lot](../../chantiers/chantier_bestiaire/spec/vague_7_difficulte_lot_2_moyen_spec.md) moyen en session fraîche (`374f1f35`), relu (`3688f27a`) et corrigé (`18baf8f1`, 2/3/5/4) ; quatre tâches (`2aa13aa4..526c8667`), revue par tâche à la tâche 2, à risque, puis revue d'ensemble ; aucune question P ni D. **Le 09/12, le test des actes 1 à 7** : élites réglées, combats normaux sans usure ; B234, les PV de base du tier 1 à +50 % et le champion à ×2 (`7d73ace2`) ; B235, les PV à m entier (`3e01c868`) ; B236, la part de Puissance d'un effet en donnée, `mightRatio` à 0 par défaut, si bien que les runes *Brûlant*, *Congelant* et *Surchargé* ne la reçoivent plus (`f1102ff6`). La Puissance en pourcentage et un ratio par classe restent ouverts. Note complétée (`7b9d2cfb`, `c29abad3`), `memory-bank-sync` (`8377059d`, `94aa6c48`). Tests 2661 → 2674 → 2663 → **2667**, `dart analyze` propre.

**Mesuré le 09/12/2026 à 19:55**, de la fin du §6 (08/12 13:47) — sessions : 4 (l'orchestrateur, deux pour le fichier de lot 2, une pour son implémentation) · arrêts : les playtests du propriétaire · durée : 30 h de bout en bout · tours de spec : 1 · tours de plan : 0. Prix et taux du §6 (08/12), non relus.

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 31 min | — | 53 min | 15 min | 5 h 49 | 7 h 28 |
| Agents — Opus / Sonnet | 2 / 0 | — | 4 / 1 | 1 / 1 | Opus 5.5 | 8 / 2 |
| Appels au modèle | 98 | — | 240 | 109 | 570 | 1 017 |
| Jetons traités, dont hors cache | 18,43 M, dont 0,50 M | — | 49,18 M, dont 1,04 M | 22,40 M, dont 0,28 M | 137,73 M, dont 2,37 M | 227,74 M, dont 4,19 M |
| Sortie (minimum) | 103 204 | — | 207 126 | 97 223 | 463 253 | 870 806 |
| Coût API — $ / € | 9,66 / 8,89 | — | 18,50 / 17,03 | 7,61 / 7,00 | 55,16 / 50,77 | **90,93 / 83,69** |
