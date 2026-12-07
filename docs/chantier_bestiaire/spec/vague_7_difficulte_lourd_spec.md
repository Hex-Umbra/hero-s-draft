# Vague 7 — `0.6.7` — la difficulté : fichier de lot

> Fichier de lot de la [fiche de la vague 7](../vague_7_difficulte.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 07/12 sur `feat/v0.6.7-difficulte` (`9f8b7a8b`). Décisions acquises : le [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1.21, B199 à B215 (l. 342-358), et B3/B28, B54, B57, B58, B71, B171, B175, B176, B178, B47 ; mesures : le [rapport des trois runs](../../possible_upgrades/06-12-2026_rapport_journal_de_run_trois_runs_Opus5.md) ; séquence : la [vidéo de la sélection](../../presentations/2026-12-06_selection_champion_elite/). Hors du lot : la liste « Ne pas absorber » de la fiche.
>
> **Deux parties.** Partie 1, le moteur et le journal : le budget, le nombre, les tiers, le partage, le champion dans l'état, le boss, les deux familles d'effets, l'XP et l'or, la table d'XP, le journal. Partie 2, le champion à l'écran : la sélection, la place au milieu, la marque. **Ce fichier porte les décisions des deux parties et les tâches de la partie 1** ; celles de la partie 2 s'écrivent après l'implémentation de la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que l'affichage et sa séquence.* À la fin de la partie 1, le moteur a choisi le champion, sa part et sa marque sont dans l'état du combat, ses PV, ses coups, son XP et son or en découlent, et tout cela se teste par le calcul ; la partie 2 n'écrit jamais l'état du combat et n'ajoute aucune règle. Ses durées et sa taille sont une donnée qu'elle ajoute au bloc `champion` de `encounters.json`, lue par l'écran seul. Une faute de la partie 2 se voit, elle ne change pas un combat.

**Toutes les valeurs chiffrées sont des valeurs de départ** (B215) : elles vivent dans `assets/data/encounters.json` (A1) ou dans les fichiers de données qu'elles règlent, jamais en constante Dart, et le propriétaire les calibre en jeu avec le journal.

---

## 1. L'intention

Un combat ne lit plus le héros : son budget ne dépend que de l'acte et du nœud. Il tire un nombre de places, un tier par place selon la courbe de vie des tiers, un ennemi par tier, puis partage le budget ; chaque ennemi garde son caractère, et ses effets suivent sa part ou grandissent en douceur. Les actes 1 et 2 ne durcissent pas ; l'acte 6 cesse d'empiler trois marches ; la fin de run s'adoucit, l'élite menace par son champion. L'XP et l'or suivent le budget. Le journal juge le pic et l'usure brute.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5, l. 379-402 ; « le brainstorm » lu « le cadrage », « D1 à D76 » lu « B1 à B215 »). P : ouverte au propriétaire, la recommandation appliquée et marquée *(provisoire)*. Aucune option d'un P n'amende une décision acquise (vérifié pour chacune, ligne du cadrage citée) : aucune question D, la vague n'est pas arrêtée. Les prix sont calculés sur le vrai registre par le code du projet (`calculateCombatRating`, la formule de B205), dans un script hors du dépôt.

### 2.1. Partie 1 — le moteur

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Où vivent les valeurs | T | Un document plat neuf, `assets/data/encounters.json`, chargé par `loadDocument` comme `xp_curve.json` (`game_data_service.dart:178-181`), lu par un modèle neuf sous `lib/models/data/` et un provider comme `xpCurveProvider` (`:316`) ; les constantes de `encounter_system.dart:21-85` disparaissent — une valeur à calibrer se règle sans recompiler | 4, 5 (**B215**) |
| A2 | La courbe du budget normal | T | Actes 1 à 5 : la menace d'aujourd'hui, mesurée en unités de B205 sur le vrai registre (milieu des niveaux 2a−1 et 2a) : **28, 61, 122, 176, 278** ; à partir de l'acte 6 : **40 + 55 × (acte − 1)** (315, 370… 535 à l'acte 10, 1 140 à l'acte 21). Dérivation de 55 : 25 par acte + 10 par niveau × 2 niveaux par acte (**B201**) + les 10 par acte hors multiplicateur (`encounter_system.dart:92-139`). La formule seule dès l'acte 1 durcirait l'acte 1 de 43 % et l'acte 2 de 56 % ; les actes 3 à 5 sont la référence — **B199** les garde | 1 (**B199**, **B201**), 2 |
| A3 | Le nœud | T | ×1, ×1,5, ×2 sur tout le budget ; le terme `(a − 1) × 10` hors multiplicateur est absorbé par A2 | 1 (**B201**) |
| A4 | Ce qui sort du moteur | T | Le rapport de puissance, le niveau du héros, le niveau d'ennemi (`:144-156`), les facteurs d'acte et les multiplicateurs PV/dégâts, élite ×1,5 et boss ×3 compris (`:42-57`, `:159-184`), les plafonds par nœud (`:66-85`), `getUnlockedTier` (`:61-64`), `bossEnemyId` (`:315`, jamais lu). `CombatScale` (`combat_state.dart:13-24`) garde l'acte et le nœud, perd le niveau | 1 (**B201**, **B202**, **B203**), 8 |
| A5 | Le nombre | T | Compté **en places** : un entier uniforme entre ⌈max/3⌉ et max = 1 + ⌊B_normal / 100⌋ (1, 1, 2, 2, 3, 4 places aux actes 1 à 6) ; un Rat complète sa place d'un Rat (`test/encounter_system_test.dart:885`) ; un ennemi de deux places ne sort que s'il en reste deux ; l'élite tire sur le budget normal de son acte ; le surplus en réserve, par `boardEntrants` (`:241-252`) | 1 (**B202**, **B3/B28**) |
| A6 | Le tier d'une place | T | Tiré selon les poids de la courbe de vie (A7), parmi les tiers qui ont un ennemi qui tient dans les places restantes ; puis un ennemi de ce tier, uniforme | 1 (**B200**) |
| A7 | La forme de la courbe | T | Poids = fondu × max(plancher, 0,9^max(0, âge − 8)) ; fondu = (b/S − 0,8)/0,4 borné à [0, 1], le tier 1 sans fondu ; âge = actes écoulés depuis l'acte du seuil, compté à l'acte dont le budget normal égale celui du nœud (l'élite et le boss vieillissent plus tôt). La perte est **multiplicative** : seule elle redonne exactement 9/16/26/33/16 à l'acte 21 (poids 0,282 / 0,478 / 0,810 / 1 / 0,5) ; seuils 315, 590, 865, 1 140 | 1 (**B203**), 2 |
| A8 | Le plancher | P | Q1, ci-dessous : **0,25** *(provisoire)* | **B203** |
| A9 | Les tiers 4 et 5 | T | Leurs seuils sont en donnée (A7, A19), pas leurs poids de part ; un ennemi d'un tier sans poids est refusé au chargement | 7, 8 |
| A10 | Le prix de base | T | Calculé une fois, sur le fichier : (PV/4 + 5 × plus gros coup × (1 + critique) + 6 si `carriesEffect`, `enemy_data.dart:192-199`) × place, + `max` × prix de base de l'invoqué. Le plus gros coup : la plus grosse valeur d'un seul coup sur toutes les listes, phases comprises. Mesuré : Rat 8,875, Araignée 20,5, Gobelin 40,5, Squelette 66,5, alpha 62,75 meute comprise, Nécromancien 117,5 avec son Squelette, Ogre 136 (le 20 de sa phase) | 1 (**B205**, **B54**, **B58**, **B175**) |
| A11 | Le partage | T | Part = budget × poids / Σ poids, poids = prix de base × poids du tier (1 / 1,25 / 1,5) × 2,5 pour le champion ; m = part / prix de base ; PV et Puissance de frappe = arrondi(valeur du fichier × m), au moins 1 ; m et sa part sont posés sur l'instance | 1 (**B204**) |
| A12 | Le champion | T | À l'élite, un ennemi reçoit le poids ×2,5, choisi à la composition **parmi ceux qui entrent sur le plateau** ; une marque sur l'instance le dit | 1 (**B206**), 5 |
| A13 | Lequel | P | Q2 : uniforme parmi les entrants *(provisoire)* | **B206** |
| A14 | Le boss | T | Un seul ennemi, tout le budget ×2, tiers par la courbe au budget du boss ; un ennemi `boss_` (`isCustomBoss`) garde m = 1 et ses stats écrites | 1 (**B208**) |
| A15 | Le Rat seul au boss | P | Q3 : le boss ne tire que des ennemis d'une place ou plus *(provisoire)* | **B208**, **B3/B28** |
| A16 | Les invoqués et le debug | T | Un invoqué prend le m et le k de son invocateur et ne rapporte rien ; l'ennemi du debug (`debug_actions.dart:260-287`) prend la part d'un ennemi seul au budget du nœud courant | 1 (**B175**, **B178**), 4 |
| A17 | Les deux familles | T | Une table en donnée, par type de `castable` (et `statusId` pour `apply_status`), recopiée en colonne « Famille » du catalogue des mécanismes. **PV** (× m) : dégâts, Armure, Poison par tour, charges de Feu. **Douce** (+ k) : charges de Gel et de Foudre, Puissance, durées de Faiblesse et de Vulnérabilité. **Telle qu'écrite** : le % du vol de vie (le soin suit déjà des dégâts à l'échelle), le larcin (5 or), le nombre d'invoqués, le perce-armure, le nombre de coups, les chances d'esquive et de riposte, la durée du Poison | 1 (**B210**, **B57**), 4 |
| A18 | Le Brise-armure N | P | Q4 : famille PV *(provisoire)* | **B210**, **B169** |
| A19 | « Tier ouvert » | T | k = nombre de tiers dont le budget du nœud atteint le seuil (les cinq seuils comptent) − tier de l'ennemi, au moins 0 ; +1 par cran, le pas en donnée. Premier +1 au tier 1 : combat normal à l'acte 6, élite à l'acte 5, boss à l'acte 4 | 1 (**B203**, **B210**) |
| A20 | La riposte | T | Ses effets passent par la même table : la charge posée prend + k, la chance reste écrite — B71 renvoyait l'échelle des doses à la difficulté | 1 (**B71**, **B210**) |
| A21 | La meute | T | La Puissance de meute reste fixe, hors des familles | 1 (**B176**) |
| A22 | Où les familles s'appliquent | T | En un seul point, `EnemyInstance.effectiveEffect` (`enemy_instance.dart:74-84`), qui lit m et k sur l'instance au lieu de `might / baseDamage` ; ses lecteurs restent (`enemy_card.dart:228`, `turn_phase_manager.dart:213`, `run_journal_controller.dart:613`, `effects/strategies.dart:199`, `enemy_sheet_view.dart:85` et `:203`, `intent_tooltip.dart:43`) | 5 |

### 2.2. Partie 1 — le revenu et le journal

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A23 | L'XP et l'or d'un ennemi | T | arrondi(part × taux), posés sur l'instance à la composition et rendus à sa mort ; l'élite paie 1,5 fois et le boss 2 fois par leur budget ; le multiplicateur de niveau (`reward_controller.dart:111-129`) sort ; le ×3 du boss XP (`:118`, `:128`) reste | 1 (**B211**, **B178**), 7 |
| A24 | Les champs `xp` et `gold` | T | Retirés des 23 fichiers d'ennemis, du modèle (`enemy_data.dart:34`, `:36`, `:313`, `:315`), de `_dataJson` (`enemy_instance.dart:191`) et du gabarit de l'éditeur (`entity_descriptor.dart:735-746`) ; le chargement les refuse ; le tutoriel (`tutorial_xp_widget.dart:64`) lit la règle | 1 (**B211** remplace **B130**), 5 |
| A25 | Le taux d'XP | T | **1 XP par point de budget** : l'XP d'un combat normal vaut aujourd'hui 1,0 à 1,1 fois sa menace aux actes 1 à 5 | 2 |
| A26 | Le taux d'or | P | Q5 : **0,26 or par point** *(provisoire)* | **B211** |
| A27 | La table d'XP | T | Seuil de l'acte a = 115 × B(a) / 28, aux 5 près : **115, 250, 500, 725, 1140, 1295, 1520, 1745, 1970, 2195, 2425, 2650, 2875, 3100, 3325** ; au-delà de l'acte 15, 3 325 × B(a) / B(15) (3 551 à l'acte 16, 4 680 à l'acte 21), au lieu de répéter la dernière (`xp_curve_data.dart:18-19`). Mesuré sur des chemins au hasard (4,16 combats, 1,71 élite, 1 boss par acte, soit 8,72 budgets normaux) : 2,12 niveaux à chaque acte, contre 1,79 à 3,11 aujourd'hui | 1 (**B211**), 2 |
| A28 | Le pic | T | Le plus gros total, sur une phase ennemie, des dégâts bruts (avant l'Armure) que le héros subit, divisé par ses PV max ; un statut du héros compte dans la phase où il tombe ; cibles 10-25 / 20-40 / 25-50 %, marge 0,03 (celle de l'usure) | 1 (**B212**), 4 |
| A29 | L'usure | T | Brute : la somme des PV perdus sous les coups, après l'Armure, sans retirer les soins ; les PV payés pour une carte (`run_controller.dart:669-670`) se notent à part ; l'usure nette d'aujourd'hui (`act_report_rules.dart:118-121`) reste, cellule sans cible | 1 (**B213**) |
| A30 | Les tours d'élite et de boss | T | Une cellule marquée `alert` donne, hors plage, un verdict neuf « alerte » (orange), jamais « hors cible » | 1 (**B209**), 4 |
| A31 | Les classes | T | Bloc `classes`, vide ; une cible se cherche dans la classe et l'acte, puis la classe, puis l'acte, puis la base ; la classe du run s'affiche dans l'onglet du journal | 1 (**B214**), 4 |
| A32 | Les actes 1 et 2 | P | Q6 : seule la borne du « trop dur » juge *(provisoire)* | **B199** |
| A33 | Le rapport de puissance | T | Le critère `power_ratio` reste, sa formule passe du moteur aux règles du journal ; `priceToBudget` (`act_report_rules.dart:133-149`, onglet `:115`) sort : les parts font le budget par construction | 5, 8 |
| A34 | La trace d'une rencontre | T | `EncounterRecord` (`encounter_record.dart:61-97`) et le logger (`combat_debug_logger.dart:101`, `:110-116`) écrivent le budget, les places tirées, le tier, m et k de chaque ennemi, le champion | 5 |

### 2.3. Partie 2 — le champion à l'écran

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| B1 | Ce que la partie 2 lit | T | La marque et la part du champion, dans l'état depuis la partie 1 ; elle n'écrit que l'affichage (l'invariant) | 5 |
| B2 | La garde | T | Un drapeau « sélection en cours », dans un `Notifier` à lui, hors de l'état du combat : la séquence Flame l'écrit, `isPlayerActionable` (`game_screen.dart:637-639`) et le glisser des cartes le lisent ; la séquence est faite d'`Effect`, jamais bloquante ; les intentions sont tirées avant, à la composition | 5, 1 (**B171**) |
| B3 | Ce qui se voit pendant la sélection | P | Q7 : la barre et les pastilles du champion à hauteur d'escorte, le renfort à la croissance *(provisoire)* | **B207** |
| B4 | La place | T | Le champion finit au milieu de l'arc : il échange sa place avec l'ennemi du milieu (`layout_system.dart:51-83`, l'ordre de la liste) ; en nombre pair, le milieu de droite | 1 (**B207** « il y est toujours »), 8 |
| B5 | La marque | T | Barre de PV cerclée d'or, couronne à sa gauche, aura dorée au sol | 1 (**B207**, option c) |
| B6 | Durées et taille | P | Q8 : celles de la vidéo *(provisoire)* | **B207** |
| B7 | L'élite d'un seul ennemi | P | Q9 : la couronne se pose sans roulette *(provisoire)* | **B206**, **B207** |
| B8 | Le champion mort | T | Pas remplacé ; sa marque part avec lui | 7 |
| B9 | Le boss | T | Aucune sélection : il est seul | 1 (**B208**) |
| B10 | Les métriques | T | Barre, pastilles, statuts, masque et contour suivent le sprite grandi, par le chemin du sprite de phase de la vague 6 | 5 |

### 2.4. Les questions ouvertes

- **Q1 — le plancher (A8).** Tout plancher ≤ 0,28 redonne la projection de B203 (cadrage l. 346) ; 0,30 la décale (9,7 / 15,5 %) et l'amenderait, d'où le plafond. Le plancher ne mord qu'à partir de l'acte 23 (le tier 1 y passe sous 0,25). Options : **0,25** — un vieux tier reste au niveau que la projection appelle « rare » ; 0,10 — il tombe vers 3 %. Recommandation : 0,25 *(provisoire)*.
- **Q2 — le champion (A13).** Options : **uniforme parmi les entrants** — la roulette de B207 est un vrai tirage ; le plus haut tier ; le plus gros prix de base. Aucune n'amende B206 (cadrage l. 349), qui dit « un ennemi ». Recommandation : uniforme *(provisoire)* ; un Rat champion porte alors la menace de toute une élite.
- **Q3 — le Rat au boss (A15).** Seul, un Rat porte tout le budget du boss sur une demi-place (×6,3 à l'acte 1). Options : **le boss ne tire que des ennemis d'une place ou plus** — un boss est « un seul ennemi » (B208, l. 351), une place se remplit de deux Rats (B3/B28, l. 60) ; le Rat seul admis. Recommandation : la première *(provisoire)*.
- **Q4 — le Brise-armure (A18).** Il retire N Armure (B169, l. 277), une valeur qui se compte comme l'Armure. Options : **famille PV** (N × m) ; tel qu'écrit. Recommandation : PV *(provisoire)* ; écrit, il s'efface à l'acte 21.
- **Q5 — l'or (A26).** Or par acte sur des chemins au hasard, aujourd'hui / 0,26 / 0,40 : acte 1 80 / 63 / 98 ; acte 3 271 / 276 / 425 ; acte 5 554 / 630 / 969 ; acte 6 708 / 714 / 1 098 ; acte 10 1 121 / 1 212 / 1 865 ; acte 15 1 074 / 1 836 / 2 824 ; acte 21 850 / 2 583 / 3 975. **0,26** garde l'or d'aujourd'hui jusqu'à l'acte 10 et rend la fin de run plus abordable (B199) ; 0,40 enrichit tout le run face à des prix fixes par rareté. Recommandation : 0,26 *(provisoire)*.
- **Q6 — les actes 1 et 2 (A32).** Options : **ne garder, aux actes 1 et 2, que la borne qui signale le trop dur** (le max de l'usure, des tours, du pic ; le min du rapport tuer/mourir ; « jamais agi » sans cible) — l'échauffement facile est voulu ; des plages décalées tirées du rapport (rapport 5 à 7, 1 à 1,4 tour) ; rien — exclu, B199 (l. 342) demande l'assouplissement. Recommandation : la première *(provisoire)*.
- **Q7 — pendant la sélection (B3).** Options : **la barre et les pastilles du champion à hauteur d'escorte, le renfort pris à la croissance**, comme la vidéo ; tout caché ; les vraies valeurs dès l'ouverture. Recommandation : la vidéo *(provisoire)* — le joueur ne peut pas agir avant (B2).
- **Q8 — durées et taille (B6).** Les valeurs de la vidéo (`images_selection.py:25-30`, `:75`, `:78`) : roulette à 0,8 s, neuf sauts de 0,14 à 0,50 s (2,22 s), échange à 3,6 s en 1,0 s, croissance à 4,6 s en 0,7 s, ×1,15. Recommandation : ces valeurs, en donnée *(provisoire)*.
- **Q9 — l'élite d'un seul (B7).** Options : **la couronne se pose, sans roulette** ; une roulette sur un seul. « Pas de champion » est exclu : il amenderait B207 (l. 350). Recommandation : la première *(provisoire)*.

## 3. Ce qui ne doit pas changer

Ces tests gardent leur nom et leur règle. Ceux marqués † changent d'appel ou de fixture (le prix de base au lieu de `calculateCombatRating`, une instance à m = 1 et k = 0 au lieu d'un niveau), jamais d'attendu.

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Le plateau, la réserve, l'empreinte | `test/encounter_system_test.dart` : « fitsOnBoard : cinq places et six ennemis », « boardEntrants : la file avance tant que sa tete tient, aucun ne passe devant », « empreinte : invocateur 2 places et 3 ennemis… », « fitsOnBoard : un invocateur dont les invoques reserves debordent… », « a l acte 1, un Rat tire ne laisse tirer qu un Rat » †, « la somme des places ne depasse jamais maxEnemies » † |
| Le +6 d'un effet, une fois (B58) | `test/encounter_system_test.dart` : « un ennemi qui porte un effet paie 6, une fois » †, « la Puissance et l Armure ne paient rien » †, « carriesEffect : une ligne priced… » |
| L'invocation | `summon_test.dart` : les « invariant 1 » à « invariant 5 » et « invariant 7 » |
| Une intention annoncée ne change plus (B171) | `combat_controller_test.dart` : « B171 : un invoque tue au tour du heros ne retire pas l intention… » |
| La meute | `pack_rules_test.dart` : « effectiveEffect a l acte 1 : orphelin 3, alpha seul 6, membre 4, alpha et deux rats 8 » † |
| Le Brise-armure résolu | `enemy_effect_resolver_test.dart` : « Brise-armure : retire min(N, armure)… », « chaque ligne de castable a sa strategie, et chaque strategie sa ligne » |
| Tout effet et toute intention livrée sont lus | `enemy_intent_test.dart` : « chaque ligne de castable est lue par tous les lecteurs », « chaque intention et chaque trait de chaque ennemi livre sont lus » |
| Le combat normal joue comme en `0.6.6` à m = 1 | `enemy_phase_characterization_test.dart`, le filet : ses traces « normal » sans diff ; ses traces d'élite et de boss réenregistrées une fois, leur diff limité aux valeurs que A11 et A17 changent |
| Le chargement, l'éditeur | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` : « … chaque fichier livre se modifie a l identique » |
| Les récompenses hors XP et or | `reward_controller_test.dart` : « handleVictory rolls a relic on an elite node but not on a plain combat node », « une carte en combat, une ou deux en elite, aucune au boss », « handleVictory triples gold and xp for a doubleXp boss reward node » † |
| Le journal hors des critères touchés | `journal/difficulty_targets_test.dart` : « une surcharge d acte remplace le critere entier », « une borne seule ne borne que d un cote », « une cle inconnue leve en la nommant » ; `journal/act_report_rules_test.dart` : « tours pour mourir sur tours pour tuer d un combat », « part des combats gagnes avant toute action ennemie », « part des degats bruts arretes par l Armure » |
| Le debug | `debug_actions_test.dart` : « spawnEnemy ajoute l ennemi a l echelle de l acte, intention tiree » † |

## 4. Les risques

1. **La tâche à risque de la fiche — un ennemi échappe au partage.** Un invoqué, la réserve, l'ennemi du debug ou un `boss_` garde l'ancienne échelle ; un lecteur lit encore le niveau d'ennemi ; la somme des parts ne fait plus le budget. → **Tâche 2**.
2. **L'échelle lue deux fois, ou pas du tout.** La Puissance de frappe déjà × m, puis `effectiveEffect` qui multiplie encore ; ou une famille oubliée dans la riposte, les pastilles ou la fiche. À m = 1 et k = 0, toute la suite reste verte. → **Tâche 3**, sur des instances à m ≠ 1 et k ≠ 0.
3. **Les actes 1 et 2 durcissent, ou un ennemi seul détonne.** Le partage rend la menace totale égale : une paire de Rats à l'acte 1 vaut ×1,58, un Gobelin ×0,69 ; un boss seul à l'acte 6 frappe vers 82 (68 % d'un héros de 120 PV), au-dessus du pic de B212. → **Tâche 2**, ces cas en tests ; le reste au calibrage.
4. **Le rythme de l'XP et de l'or.** Le boss XP garde son ×3 sur un budget ×2 : environ 1,5 niveau d'un coup à l'acte 5 ; l'or neuf rencontre des prix fixes par rareté. → **Tâche 4** et Q5.
5. **Le journal mesure faux.** Un pic compté après l'Armure ou sur tout le combat, des PV payés comptés en usure, une cellule `alert` jugée rouge. → **Tâche 5**.

## 5. Les tâches — partie 1

Tests écrits avant le code ; chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert. Aucun test d'écran (D77, ADR-113) : un test de calcul par temps du moteur et un par famille. **Revue par tâche** : la tâche 2, tâche à risque de la fiche, et **la tâche 3, que le rédacteur propose** : toute valeur qu'un ennemi montre ou joue passe par elle, la riposte comprise, et une famille fausse échappe à toute la suite tant qu'aucune instance n'a m ≠ 1.

### Tâche 1 — Les données des rencontres

- **Fichiers** : `assets/data/encounters.json` (neuf), un modèle neuf sous `lib/models/data/`, `lib/models/data/game_data_registry.dart`, `lib/services/game_data_service.dart` (`:178-186`, `:316`) ; `assets/data/xp_curve.json`, `lib/models/data/xp_curve_data.dart` ; les 23 `assets/data/enemies/*/enemy.json`, `lib/models/data/enemy_data.dart`, `lib/models/enemy_instance.dart` (`_dataJson`), `lib/services/content_editor/entity_descriptor.dart` ; la colonne « Famille » de `docs/chantier_bestiaire/catalogue_mecanismes.md`.
- **Comportement** : A1, A2, A3, A7 à A9, A17 à A19, A24, A27 en donnée et en lecture. Refusés, nommés : une clé inconnue ; un nombre négatif ou nul là où il faut un positif ; des seuils non croissants ; un tier d'ennemi livré sans poids ; un `castable` sans famille, ou une famille pour un type inconnu ; `xp` ou `gold` dans un fichier d'ennemi.
- **Tests** (`encounter_rules_data_test.dart`, neuf ; `xp_curve_data_test.dart`) : « les règles livrées se lisent : budget 28 à l'acte 1, 315 à l'acte 6, seuils 315, 590, 865, 1 140 » ; « chaque refus, nommé » ; « chaque ligne de castable a sa famille » ; « un ennemi qui écrit xp ou gold est refusé » ; « la table d'XP : 115 à l'acte 1, et au-delà de l'acte 15 elle suit le budget, 3 551 à l'acte 16 ».
- **Vérification** : `flutter test test/unit/encounter_rules_data_test.dart test/unit/xp_curve_data_test.dart test/unit/real_bundle_load_test.dart test/unit/content_editor/shipped_entities_round_trip_test.dart` ; `dart run tool/sync_assets.dart --check`.

### Tâche 2 — Le moteur (à risque, revue)

- **Fichiers** : `lib/game/systems/encounter_system.dart` (réécrit), `lib/game/controllers/combat_controller.dart` (`initializeCombat` `:61-211`, l'invocation `:223-250`, `scaledEnemy` `:273-308`), `lib/models/combat_state.dart` (`CombatScale`), `lib/ui/screens/game_screen.dart:305-317` (l'appel, sans les stats du héros), `lib/game/services/debug_actions.dart:260-287`, `lib/game/services/combat_debug_logger.dart`, `lib/game/systems/journal/encounter_record.dart`.
- **Comportement** : A2 à A16, A34. Le budget, puis les places, puis un tier et un ennemi par place, puis le partage ; le champion à l'élite parmi les entrants ; le boss seul ; m, k, la part et la marque posés sur l'instance.
- **Tests** (`test/encounter_system_test.dart`, ses tests `:68-597` et `:635-871` réécrits ; `summon_test.dart`) : **nombre** — « les places tirées restent entre ⌈max/3⌉ et 1 + ⌊B/100⌋ », « l'élite tire son nombre comme le combat normal de son acte » ; **tiers** — « un tier pèse 0 sous 80 % de son seuil et plein à 120 % », « la projection à l'acte 21 : 9/16/26/33/16 sur cinq tiers », « l'élite et le boss vieillissent à l'acte de leur budget », « un tier sans ennemi qui tienne ne se tire pas » ; **partage** — « la somme des parts vaut le budget », « un Rat reste plus faible qu'un Slime, un Slime qu'un Squelette », « le champion a 2,5 fois la part qu'il aurait eue » ; **prix de base** — « Rat 8,875, Gobelin 40,5, alpha 62,75 avec sa meute, Nécromancien 117,5 avec son Squelette, Ogre 136 sur le coup de sa phase » ; **boss** — « un seul ennemi, tout le budget », « un boss_ garde ses stats écrites » ; **invoqués** — « l'invoqué prend le m de son invocateur » (réécrit « A16 : en elite, l invoque prend les multiplicateurs du combat », `summon_test.dart:401`) ; « l'ennemi du debug prend la part d'un ennemi seul ».
- **Vérification** : `flutter test test/encounter_system_test.dart test/unit/summon_test.dart test/unit/combat_controller_test.dart test/unit/debug_actions_test.dart test/unit/enemy_phase_characterization_test.dart` ; `git diff main -- test/unit/enemy_phase_characterization_test.dart` limité aux attendus d'élite et de boss.

### Tâche 3 — Les familles d'effets (revue)

- **Fichiers** : `lib/models/enemy_instance.dart` (`effectiveEffect` `:74-84`), la table des familles lue de `encounters.json` ; `lib/game/services/effects/strategies.dart:199` (la riposte) si elle ne passe pas déjà par `effectiveEffect`.
- **Comportement** : A17 à A22. Une valeur de la famille PV vaut arrondi(valeur × m), au moins 1 ; une valeur douce, valeur + k ; une valeur telle qu'écrite ne bouge pas ; la Puissance de frappe n'est multipliée qu'une fois.
- **Tests** (neuf `enemy_effect_family_test.dart`, sur des instances à m = 2,5 et k = 2) : « famille PV : dégâts, Armure, Poison par tour et Feu suivent m » ; « famille douce : Gel, Foudre, Puissance, durées de Faiblesse et de Vulnérabilité, + k » ; « telles qu'écrites : vol de vie en %, larcin 5, nombre de coups, chances » ; « le Brise-armure suit sa famille » (Q4) ; « la riposte du Slime de givre pose 1 + k Gel » ; « la Puissance de meute reste fixe » ; « à m = 1 et k = 0, chaque valeur est celle du fichier » ; « les dégâts ne prennent m qu'une fois ».
- **Vérification** : `flutter test test/unit/enemy_effect_family_test.dart test/unit/pack_rules_test.dart test/unit/enemy_intent_test.dart test/unit/enemy_effect_resolver_test.dart test/unit/enemy_sheet_view_test.dart`.

### Tâche 4 — Le revenu

- **Fichiers** : `lib/game/controllers/reward_controller.dart` (`:111-129`), le tutoriel (`lib/tutorial/widgets/tutorial_xp_widget.dart:64` et ses fixtures), `lib/models/data/xp_curve_data.dart`.
- **Comportement** : A23, A25 à A27. L'XP et l'or d'une victoire sont la somme de ceux posés sur les ennemis vaincus ; un invoqué ne rapporte rien ; le boss XP triple ; le seuil d'un niveau suit la table puis la règle.
- **Tests** (`reward_controller_test.dart`, son test « handleVictory sums gold/xp across enemies with per-level scaling… » réécrit) : « l'XP et l'or d'un combat valent son budget × taux, arrondis par ennemi » ; « l'élite rapporte 1,5 fois le combat normal de son acte » ; « le niveau du héros ne change plus le revenu » ; « le seuil d'un niveau suit le budget au-delà de l'acte 15 ».
- **Vérification** : `flutter test test/unit/reward_controller_test.dart test/unit/xp_curve_data_test.dart test/unit/summon_test.dart`.

### Tâche 5 — Le journal

- **Fichiers** : `lib/game/systems/journal/combat_tally.dart` (le pic par phase ennemie, l'usure brute, les PV payés), `lib/models/journal/combat_record.dart`, `act_report.dart`, `difficulty_targets.dart` (le critère `peak`, le verdict « alerte », le bloc `classes`), `lib/game/systems/journal/act_report_rules.dart`, `lib/game/controllers/run_journal_controller.dart` (la classe à l'ouverture), `lib/game/controllers/run_controller.dart` (`consumeResource` signale les PV payés), `lib/ui/widgets/debug/tabs/debug_journal_tab.dart`, `tool/run_journal/difficulty_targets.json` et son README.
- **Comportement** : A28 à A33 ; Q6 écrit dans le bloc `acts`.
- **Tests** (`journal/act_report_rules_test.dart`, `journal/difficulty_targets_test.dart`, `journal/run_journal_combat_test.dart`) : « le pic : le plus gros tour, avant l'Armure, sur les PV max » ; « un statut du héros compte dans la phase où il tombe » ; « usure brute : les soins ne se déduisent pas » (réécrit « usure par type, soins deduits ») ; « une carte qui coûte des PV n'use pas, elle se note à part » ; « tours d'élite hors plage : alerte, jamais hors cible » ; « la classe et l'acte, puis la classe, puis l'acte, puis la base » ; « aux actes 1 et 2, seule la borne du trop dur juge » ; « les cibles livrées se lisent et couvrent les sept critères » (réécrit « …les six criteres ») ; « la rencontre porte le budget, les places, le tier et m de chaque ennemi » (réécrit `run_journal_combat_test.dart:128`).
- **Vérification** : `flutter test test/unit/journal/`.

**Fin de la partie 1** : `dart analyze` sans aucun problème, `flutter test` vert, les traces normales du filet sans diff, `dart run tool/sync_assets.dart --check` à 0, rien de modifié sous `lib/game/components/`.

## 6. Les options écartées

- **A1** : des constantes Dart — à recompiler pour calibrer (B215).
- **A2** : la formule 40 + 55 × (a − 1) dès l'acte 1 — durcit les actes 1 et 2 (B199) ; la table d'aujourd'hui à tous les actes — garde l'empilement de l'acte 6.
- **A5** : compter des ennemis — un Rat seul prendrait la part d'un ennemi entier (B3/B28) ; l'élite sur son propre budget — B202 dit « comme un combat normal ».
- **A7** : une perte de 10 points de poids par acte — ne redonne pas la projection de B203.
- **A10** : le coup le plus fort sur la seule liste racine — l'Ogre serait sous-évalué ; un coup multiple compté en total — B54 dit « coup ».
- **A12** : un champion pris dans la réserve — invisible à la sélection.
- **A17** : une famille déduite du type à l'exécution — B210 la veut en donnée ; le vol de vie × m — le soin prendrait l'échelle deux fois.
- **A19** : k compté sur les seuls tiers écrits — figerait le +k à l'acte 11 jusqu'aux vagues 8 et 9.
- **A23** : garder le multiplicateur de niveau — le revenu relirait le héros, contre B201 ; retirer le ×3 du boss XP — hors du lot.
- **A29** : l'usure nette comme cible — B213 la garde pour information.
- **A30** : retirer la cellule des tours — B209 en fait une alerte, pas un silence.
- **A33** : garder `priceToBudget` — vaut 1 par construction.
- **B2** : la garde dans l'état du combat — la partie 2 l'écrirait (l'invariant) ; une boucle d'attente — bloquerait le jeu.
- **B4** : le champion laissé à sa place — B207 dit « au milieu ».
- **B8** : un nouveau champion à la mort du premier — une règle de plus, que B206 ne demande pas.
