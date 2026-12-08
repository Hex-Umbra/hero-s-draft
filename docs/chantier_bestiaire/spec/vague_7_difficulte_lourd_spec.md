# Vague 7 — `0.6.7` — la difficulté : fichier de lot

> Fichier de lot de la [fiche de la vague 7](../vague_7_difficulte.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 07/12 sur `feat/v0.6.7-difficulte` (`9f8b7a8b`). Décisions acquises : le [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1.21, B199 à B215 (l. 342-358), §1.22, B216 à B224 (l. 366-374), et B3/B28, B54, B57, B58, B71, B171, B175, B176, B178, B47 ; mesures : le [rapport des trois runs](../../possible_upgrades/06-12-2026_rapport_journal_de_run_trois_runs_Opus5.md) ; séquence : la [vidéo de la sélection](../../presentations/2026-12-06_selection_champion_elite/). Hors du lot : la liste « Ne pas absorber » de la fiche.
>
> **Deux parties.** Partie 1, le moteur et le journal : le budget, le nombre, les tiers, le partage, le champion dans l'état, le boss, les deux familles d'effets, l'XP et l'or, la table d'XP, le journal. Partie 2, le champion à l'écran : la sélection, la place au milieu, la marque. **Ce fichier porte les décisions et les tâches des deux parties** ; celles de la partie 2, au §5 bis, écrites après l'implémentation de la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que l'affichage et sa séquence.* À la fin de la partie 1, le moteur a choisi le champion, sa part et sa marque sont dans l'état du combat, ses PV, ses coups, son XP et son or en découlent, et tout cela se teste par le calcul ; la partie 2 n'écrit jamais l'état d'un combat ouvert. Elle n'ajoute qu'une règle, à la composition : la place du champion au milieu des entrants (B11), parce que les voisins d'une explosion se lisent dans l'ordre de l'état. Ses durées et sa taille sont une donnée qu'elle ajoute au bloc `champion` de `encounters.json`, lue par l'écran seul. Hors de B11, une faute de la partie 2 se voit, elle ne change pas un combat.

**Toutes les valeurs chiffrées sont des valeurs de départ** (B215) : elles vivent dans `assets/data/encounters.json` (A1) ou dans les fichiers de données qu'elles règlent, jamais en constante Dart, et le propriétaire les calibre en jeu avec le journal.

---

## 1. L'intention

Un combat ne lit plus le héros : son budget ne dépend que de l'acte et du nœud. Il tire un nombre de places, un tier par place selon la courbe de vie des tiers, un ennemi par tier, puis partage le budget ; chaque ennemi garde son caractère, et ses effets suivent sa part ou grandissent en douceur. Les actes 1 et 2 ne durcissent pas ; l'acte 6 cesse d'empiler trois marches ; la fin de run s'adoucit, l'élite menace par son champion. L'XP et l'or suivent le budget. Le journal juge le pic et l'usure brute.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5, l. 379-402 ; « le brainstorm » lu « le cadrage », « D1 à D76 » lu « B1 à B215 »). P : posée au propriétaire, tranchée le 08/12 par la décision B citée (cadrage §1.22, B216 à B224). Aucune option d'un P n'amendait une décision acquise : aucune question D. Les prix sont calculés sur le vrai registre par le code du projet (`calculateCombatRating`, la formule de B205), dans un script hors du dépôt.

### 2.1. Partie 1 — le moteur

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Où vivent les valeurs | T | Un document plat neuf, `assets/data/encounters.json`, chargé par `loadDocument` comme `xp_curve.json` (`game_data_service.dart:178-181`), lu par un modèle neuf sous `lib/models/data/` et un provider comme `xpCurveProvider` (`:316`) ; les constantes de `encounter_system.dart:21-85` disparaissent | 4, 5 (**B215**) |
| A2 | La courbe du budget normal | T | Actes 1 à 5 : la menace d'aujourd'hui, mesurée en unités de B205 sur le vrai registre (milieu des niveaux 2a−1 et 2a) : **28, 61, 122, 176, 278** ; à partir de l'acte 6 : **40 + 55 × (acte − 1)** (315, 370… 535 à l'acte 10, 1 140 à l'acte 21). Dérivation de 55 : 25 par acte + 10 par niveau × 2 niveaux par acte (**B201**) + les 10 par acte hors multiplicateur (`encounter_system.dart:92-139`). La formule seule dès l'acte 1 durcirait l'acte 1 de 43 % et l'acte 2 de 56 % ; les actes 3 à 5 sont la référence — **B199** les garde | 1 (**B199**, **B201**), 2 |
| A3 | Le nœud | T | ×1, ×1,5, ×2 sur tout le budget ; le terme `(a − 1) × 10` hors multiplicateur est absorbé par A2 | 1 (**B201**) |
| A4 | Ce qui sort du moteur | T | Le rapport de puissance, le niveau du héros, le niveau d'ennemi (`:144-156`), les facteurs d'acte et les multiplicateurs PV/dégâts, élite ×1,5 et boss ×3 compris (`:42-57`, `:159-184`), les plafonds par nœud (`:66-85`), `getUnlockedTier` (`:61-64`), `bossEnemyId` (`:315`, jamais lu). `CombatScale` (`combat_state.dart:13-24`) garde l'acte et le nœud, perd le niveau | 1 (**B201**, **B202**, **B203**), 8 |
| A5 | Le nombre | T | Compté **en places** : un entier uniforme entre ⌈max/3⌉ et max = 1 + ⌊B_normal / 100⌋ (1, 1, 2, 2, 3, 4 places aux actes 1 à 6) ; un Rat complète sa place d'un Rat (`test/encounter_system_test.dart:885`) ; un ennemi de deux places ne sort que s'il en reste deux ; l'élite tire sur le budget normal de son acte ; le surplus en réserve, par `boardEntrants` (`:241-252`) | 1 (**B202**, **B3/B28**) |
| A6 | Le tier d'une place | T | Tiré selon les poids de la courbe de vie (A7), parmi les tiers qui ont un ennemi qui tient dans les places restantes ; puis un ennemi de ce tier, uniforme | 1 (**B200**) |
| A7 | La forme de la courbe | T | Poids = fondu × max(plancher, 0,9^max(0, âge − 8)) ; fondu = (b/S − 0,8)/0,4 borné à [0, 1], le tier 1 sans fondu ; âge = actes écoulés depuis l'ouverture du tier (le tier 1 depuis l'acte 1, les autres depuis l'acte de leur seuil), lu à l'acte équivalent du nœud, celui où le budget normal égale le sien, **fractionnaire, sans arrondi** — l'élite de l'acte 10 (802,5) vieillit à l'acte 14,86 ; la perte ne joue qu'après huit actes, donc toujours sur la droite d'A2, et le combat normal tombe sur un acte entier : la projection est redonnée. La perte est **multiplicative** : seule elle redonne exactement 9/16/26/33/16 à l'acte 21 (poids 0,282 / 0,478 / 0,810 / 1 / 0,5). Les seuils s'écrivent en actes, 6, 11, 16, 21 ; leur budget se lit sur A2 (315, 590, 865, 1 140) | 1 (**B203**), 2 |
| A8 | Le plancher | P | **0,25** du plein poids (Q1) | **B216** |
| A9 | Les tiers 4 et 5 | T | Leurs seuils sont en donnée (A7, A19), pas leurs poids de part ; un ennemi d'un tier sans poids est refusé au chargement | 7, 8 |
| A10 | Le prix de base | T | Calculé une fois, sur le fichier : (PV/4 + 5 × plus gros coup × (1 + critique) + 6 si `carriesEffect`, `enemy_data.dart:192-199`) × place, + `max` × prix de base de l'invoqué. Le plus gros coup : la plus grosse valeur d'un seul coup sur toutes les listes, phases comprises. Mesuré : Rat 8,875, Gobelin 40,5, alpha 62,75 meute comprise, Nécromancien 117,5 avec son Squelette, Ogre 136 (le 20 de sa phase) | 1 (**B205**, **B54**, **B58**, **B175**) |
| A11 | Le partage | T | Part = budget × poids / Σ poids, poids = prix de base × poids du tier (1 / 1,25 / 1,5) × 2,5 pour le champion ; m = part / prix de base ; PV et Puissance de frappe = arrondi(valeur du fichier × m), au moins 1 ; m et sa part sont posés sur l'instance | 1 (**B204**) |
| A12 | Le champion | T | À l'élite, un ennemi reçoit le poids ×2,5, choisi à la composition **parmi ceux qui entrent sur le plateau** ; une marque sur l'instance le dit | 1 (**B206**), 5 |
| A13 | Lequel | P | Uniforme parmi les entrants, 2,5 fois sa propre part (Q2) | **B217** |
| A14 | Le boss | T | Un seul ennemi, tout le budget ×2, tiers par la courbe au budget du boss ; un ennemi `boss_` (`isCustomBoss`) garde m = 1 et ses stats écrites | 1 (**B208**) |
| A15 | Le Rat seul au boss | P | Le boss ne tire que des ennemis d'une place ou plus (Q3) | **B218** |
| A16 | Les invoqués et le debug | T | Un invoqué prend le m et le k de son invocateur et ne rapporte rien ; l'ennemi du debug (`debug_actions.dart:260-287`) prend la part d'un ennemi seul au budget du nœud courant | 1 (**B175**, **B178**), 4 |
| A17 | Les deux familles | T | Une table dans `encounters.json`, seule source, par type de `castable` (et `statusId` pour `apply_status`) et par champ ; le catalogue des mécanismes la cite par lien, sans copie. **PV** (× m) : `value` de `damage`, `armor`, `break_armor` (A18), du Poison et du Feu. **Douce** (+ k) : `value` du Gel, de la Foudre et de la Puissance ; `duration` de la Faiblesse et de la Vulnérabilité. **Telle qu'écrite** : `value` du vol de vie (un %, le soin suit déjà des dégâts à l'échelle), de `steal_gold` (5 or), de `summon`, de la Faiblesse et de la Vulnérabilité ; `duration` du Poison (A36) ; `hits`, `pierce`, les chances d'esquive et de riposte | 1 (**B210**, **B57**), 4 |
| A18 | Le Brise-armure N | P | Famille PV (Q4) | **B219** |
| A19 | « Tier ouvert » | T | k = (le tier 1, plus les quatre seuils atteints par le budget du nœud) − tier de l'ennemi, au moins 0 ; +1 par cran, le pas en donnée. Premier +1 au tier 1 : combat normal à l'acte 6, élite à l'acte 5, boss à l'acte 4 | 1 (**B203**, **B210**) |
| A20 | La riposte | T | Ses effets passent par la même table : la charge posée suit sa famille (le Feu du Slime de braise × m, le Gel et la Foudre + k), la chance reste écrite — B71 renvoyait l'échelle des doses à la difficulté | 1 (**B71**, **B210**) |
| A21 | La meute | T | La Puissance de meute reste fixe, hors des familles | 1 (**B176**) |
| A22 | Où les familles s'appliquent | T | En un seul point, `EnemyInstance.effectiveEffect` (`enemy_instance.dart:74-84`), qui lit m et k sur l'instance au lieu de `might / baseDamage` ; ses lecteurs restent (`enemy_card.dart:228`, `turn_phase_manager.dart:213`, `run_journal_controller.dart:613`, `effects/strategies.dart:199`, `enemy_sheet_view.dart:85` et `:203`, `intent_tooltip.dart:43`) | 5 |
| A35 | Le Feu, une charge à seuil | T | Famille PV : B210 (l. 353) range « la Brûlure par tour » dans ce qui suit la part et ne cite que le Gel et la Foudre parmi les charges en douceur. Un Feu × m peut franchir une tranche de 3 (`charges/burn.json`) : l'écart reste au plus ×2 au-dessus de l'échelle linéaire, une valeur de départ que le calibrage juge | 1 (**B210**), 8 (**B215**) |
| A36 | La durée du Poison | T | Telle qu'écrite : B210 met « le Poison par tour » en famille PV et ne cite parmi les durées en douceur que la Faiblesse et la Vulnérabilité ; une durée qui grandirait aussi mettrait le Poison à double échelle | 1 (**B210**) |
| A37 | Le niveau sur la fiche ennemie | T | La ligne « Niv. N » de la fiche ennemie (`enemy_sheet_view.dart:91`, rendue par `enemy_sheet_panel.dart:144`) sort : le niveau d'ennemi n'existe plus, tout ennemi lirait « Niv. 1 » ; la fiche du héros garde le sien | 1 (**B201**), 7, 8 |
| A38 | La composition vide | T | Pas de repli : le tier 1 pèse toujours au moins 0,25 (B216) et porte des ennemis d'une place. Née à l'implémentation (compte rendu, §2.2, S5) | 7, 8 |

### 2.2. Partie 1 — le revenu et le journal

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A23 | L'XP et l'or d'un ennemi | T | arrondi(part × taux), posés sur l'instance à la composition et rendus à sa mort ; l'élite paie 1,5 fois et le boss 2 fois par leur budget ; le multiplicateur de niveau (`reward_controller.dart:111-129`) sort ; le ×3 de la récompense doubleXp, sur l'XP (`:118`) et l'or (`:128`), reste | 1 (**B211**, **B178**), 7 |
| A24 | Les champs `xp` et `gold` | T | Retirés des 23 fichiers d'ennemis, du modèle (`enemy_data.dart:34`, `:36`, `:313`, `:315`), de `_dataJson` (`enemy_instance.dart:191`) et du gabarit de l'éditeur (`entity_descriptor.dart:735-746`) ; le chargement les refuse ; le tutoriel (`tutorial_xp_widget.dart:64`) lit la règle : un Gobelin seul au combat normal de l'acte 1 prend tout le budget, 28 × 1 = **28 XP** | 1 (**B211** remplace **B130**), 5 |
| A25 | Le taux d'XP | T | **1 XP par point de budget** : B211 fixe le rythme (environ deux niveaux par acte), l'unité n'en est que l'échelle ; l'XP d'un combat normal vaut aujourd'hui 1,0 à 1,1 fois sa menace aux actes 1 à 5. Valeur de départ, signalée au propriétaire au compte rendu | 1 (**B211**), 2 |
| A26 | Le taux d'or | P | **0,26 or par point** (Q5) | **B220** |
| A27 | La table d'XP | T | Seuil de l'acte a = 115 × B(a) / 28, aux 5 près : **115, 250, 500, 725, 1140, 1295, 1520, 1745, 1970, 2195, 2425, 2650, 2875, 3100, 3325** ; au-delà de l'acte 15, 3 325 × B(a) / B(15) (3 551 à l'acte 16, 4 680 à l'acte 21), au lieu de répéter la dernière (`xp_curve_data.dart:18-19`). Mesuré sur des chemins au hasard (4,16 combats, 1,71 élite, 1 boss par acte, soit 8,72 budgets normaux) : 2,12 niveaux à chaque acte, contre 1,79 à 3,11 aujourd'hui | 1 (**B211**), 2 |
| A28 | Le pic | T | Le plus gros total, sur une phase ennemie, des dégâts bruts (avant l'Armure) que le héros subit, divisé par ses PV max ; le Feu et le Poison qui tombent au tour du héros comptent dans sa phase, hors du pic ; cibles 10-25 / 20-40 / 25-50 %, marge 0,03 (celle de l'usure) | 1 (**B212**), 4 |
| A29 | L'usure | T | Brute : la somme des PV perdus sous les coups, après l'Armure, sans retirer les soins ; les PV payés pour une carte (`run_controller.dart:669-670`) se notent à part ; l'usure nette d'aujourd'hui (`act_report_rules.dart:118-121`) reste, cellule sans cible | 1 (**B213**) |
| A30 | Les tours d'élite et de boss | T | Une cellule marquée `alert` donne, hors plage, un verdict neuf « alerte » (orange), jamais « hors cible » | 1 (**B209**), 4 |
| A31 | Les classes | T | Bloc `classes`, vide ; une cible se cherche dans la classe et l'acte, puis la classe, puis l'acte, puis la base ; la classe du run s'affiche dans l'onglet du journal | 1 (**B214**), 4 |
| A32 | Les actes 1 et 2 | P | Seule la borne du « trop dur » juge (Q6). Une surcharge d'acte remplace l'entrée entière d'un critère (`difficulty_targets.dart:54-56`) : les actes 1 et 2 ne surchargent que les cinq critères de B221 ; `armor_absorbed` et `power_ratio` y gardent leur cible de base | **B221** |
| A33 | Le rapport de puissance | T | Le critère `power_ratio` reste, sa formule passe du moteur aux règles du journal ; `priceToBudget` (`act_report_rules.dart:133-149`, onglet `:115`) sort : les parts font le budget par construction | 5, 8 |
| A34 | La trace d'une rencontre | T | `EncounterRecord` (`encounter_record.dart:61-97`) et le logger (`combat_debug_logger.dart:101`, `:110-116`) écrivent le budget, les places tirées, le tier, m et k de chaque ennemi, le champion | 5 |

### 2.3. Partie 2 — le champion à l'écran

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| B1 | Ce que la partie 2 lit | T | La marque et la part du champion, dans l'état depuis la partie 1 ; elle n'écrit que l'affichage (l'invariant) | 5 |
| B2 | La garde | T | Un drapeau « sélection en cours », dans un `Notifier` à lui, hors de l'état du combat : la séquence Flame l'écrit, `isPlayerActionable` (`game_screen.dart:624`) et le glisser des cartes le lisent ; la séquence est faite d'`Effect`, jamais bloquante ; les intentions sont tirées avant, à la composition | 5, 1 (**B171**) |
| B3 | Ce qui se voit pendant la sélection | P | La barre et les pastilles du champion à hauteur d'escorte, le renfort à la croissance (Q7) | **B222** |
| B4 | La place | T | Le champion finit au milieu de l'arc : il échange sa place avec l'ennemi du milieu, dans l'ordre de l'état (B11) que l'arc suit (`layout_system.dart:51-83`) ; en nombre pair, le milieu de droite | 1 (**B207** « il y est toujours »), 8 |
| B5 | La marque | T | Barre de PV cerclée d'or, couronne à sa gauche, aura dorée au sol | 1 (**B207**, option c) |
| B6 | Durées et taille | P | Celles de la vidéo, en donnée (Q8) | **B223** |
| B7 | L'élite d'un seul ennemi | P | La couronne se pose sans roulette (Q9) | **B224** |
| B8 | Le champion mort | T | Pas remplacé ; sa marque part avec lui | 7 |
| B9 | Le boss | T | Aucune sélection : il est seul | 1 (**B208**) |
| B10 | Les métriques | T | Barre, pastilles, statuts, masque et contour suivent le sprite grandi, par le chemin du sprite de phase de la vague 6 | 5 |
| B11 | La place dans l'état | T | À la composition, le champion échange sa place avec l'entrant d'indice ⌊n/2⌋ (n entrants) ; le reste de l'ordre et la réserve ne bougent pas. Les voisins d'une explosion se lisent dans l'ordre de l'état (`charge_rules.dart:220-223`) : un échange seulement affiché mentirait sur eux | 5, 1 (**B207**) |
| B12 | Le départ affiché | T | La séquence part d'un ordre affiché où le champion est à une place X, tirée uniformément parmi les entrants, l'ennemi de X au milieu ; X au milieu, pas d'échange. Le moteur tire uniformément (B217) : la loi vue est la même, et l'état ne garde aucun indice d'affichage | 5, 6 (**B217**) |
| B13 | La roulette | T | La marque entière — anneau, couronne, aura, comme la vidéo — visite les entrants de gauche à droite, en boucle, un saut par durée ; le dernier tombe sur X | 1 (**B207**, **B223**), 8 |
| B14 | Les valeurs d'escorte | T | L'état porte `isChampion`, `coefficient` (m) et `share` (`enemy_instance.dart`), `encounters.json` le poids 2,5. Jusqu'à la croissance, l'affichage lit la même instance à m / 2,5 — le m exact d'un ennemi d'escorte du même tier (A11) — pour ses PV, sa Puissance et ses pastilles (`effectiveEffect`), sans l'écrire ; la croissance le mène aux vraies valeurs | 1 (**B222**), 5 |
| B15 | Ce que la garde ferme | T | La main, la visée, la fin du tour, la fiche et l'infobulle de survol, qui montreraient les vraies valeurs | 1 (**B222**), 5 |
| B16 | Le déroulé | T | Enchaîné, au bloc `champion.reveal` : départ 0,8 s, les neuf sauts, 0,58 s après l'arrêt, l'échange 1,0 s, la croissance 0,7 s jusqu'à ×1,15, la main 0,5 s après — les temps de la vidéo (`images_selection.py:25-30`, `:73-81`) ; un pas qui ne se joue pas (seul, B224 ; déjà au milieu) se retire et le déroulé raccourcit | 1 (**B223**, **B224**), 8 |
| B17 | La taille | T | Le ×1,15 grandit la créature et son emprise sur l'arc ; barre, couronne et statuts gardent leur taille à l'écran et suivent la couronne | 4, 6 |
| B18 | La couronne et l'aura | T | La couronne est l'émoji 👑, comme les icônes de phase ; l'aura, une ellipse dorée dessinée au sol, comme la maquette c : aucun art neuf | 4, 7 |
| B19 | Après l'ouverture | T | Le champion suit l'arc comme tout ennemi : aucune règle ne le replace au milieu en combat, l'ordre ne change qu'aux morts et aux invocations | 7, 8 (B4) |

### 2.4. Les questions tranchées

Les neuf questions P, tranchées le 08/12 ; les options écartées sont au §6.

- **Q1 — le plancher (A8).** Tranchée par B216 : 0,25. Tout plancher ≤ 0,28 redonnait la projection de B203 (l. 346) ; il ne mord qu'à partir de l'acte 23, où le tier 1 touche son minimum, 8,2 % ; à 0,10, il serait tombé à 5,4 % (actes 29 à 31).
- **Q2 — le champion (A13).** Tranchée par B217 : uniforme parmi les entrants, cent pour cent de hasard, 2,5 fois sa propre part. Le tirage est le pari voulu : un Rat couronné peut rester plus faible qu'un Squelette d'escorte.
- **Q3 — le Rat au boss (A15).** Tranchée par B218 : le boss ne tire que des ennemis d'une place ou plus.
- **Q4 — le Brise-armure (A18).** Tranchée par B219 : famille PV, N × m, comme l'Armure qu'un ennemi se donne.
- **Q5 — l'or (A26).** Tranchée par B220 : 0,26 or par point de budget. Or par acte, chemins au hasard, aujourd'hui / 0,26 : acte 1 80 / 63 ; acte 5 554 / 630 ; acte 10 1 121 / 1 212 ; acte 21 850 / 2 583.
- **Q6 — les actes 1 et 2 (A32).** Tranchée par B221 : seules les bornes du trop dur jugent (A32).
- **Q7 — pendant la sélection (B3).** Tranchée par B222 : les valeurs d'escorte, puis le renfort à la croissance ; le joueur ne peut pas agir avant (B2).
- **Q8 — durées et taille (B6).** Tranchée par B223 : les valeurs de la vidéo (`images_selection.py:25-30`, `:75`, `:78`), en donnée.
- **Q9 — l'élite d'un seul (B7).** Tranchée par B224 : la couronne se pose, sans roulette.

## 3. Ce qui ne doit pas changer

Ces tests gardent leur nom et leur règle. Ceux marqués † changent d'appel ou de fixture (le prix de base au lieu de `calculateCombatRating`, une instance à m = 1 et k = 0 au lieu d'un niveau), jamais d'attendu.

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Le plateau, la réserve, l'empreinte | `test/encounter_system_test.dart` : « fitsOnBoard : cinq places et six ennemis », « boardEntrants : la file avance tant que sa tete tient, aucun ne passe devant », « empreinte : invocateur 2 places et 3 ennemis… », « fitsOnBoard : un invocateur dont les invoques reserves debordent… », « a l acte 1, un Rat tire ne laisse tirer qu un Rat » †, « la somme des places ne depasse jamais maxEnemies » †, « composition : un invocateur decompte place + max x place de l invoque » † (`:1040`, le plafond lu sur le maximum neuf, `getMaxEnemiesForNormalCombat` partant) |
| Le +6 d'un effet, une fois (B58) | `test/encounter_system_test.dart` : « la Puissance et l Armure ne paient rien » †, « le prix d un effet ne suit pas l acte, la place le divise » †, « carriesEffect : une ligne priced… » |
| L'invocation | `summon_test.dart` : les « invariant 1 » à « invariant 5 » et « invariant 7 » |
| Une intention annoncée ne change plus (B171) | `combat_controller_test.dart` : « B171 : un invoque tue au tour du heros ne retire pas l intention… » |
| La meute | `pack_rules_test.dart` : « effectiveEffect a l acte 1 : orphelin 3, alpha seul 6, membre 4, alpha et deux rats 8 » † |
| Le Brise-armure résolu | `enemy_effect_resolver_test.dart` : « Brise-armure : retire min(N, armure)… », « chaque ligne de castable a sa strategie, et chaque strategie sa ligne » |
| Tout effet et toute intention livrée sont lus | `enemy_intent_test.dart` : « chaque ligne de castable est lue par tous les lecteurs », « chaque intention et chaque trait de chaque ennemi livre sont lus » |
| Le combat normal joue comme en `0.6.6` à m = 1 | `enemy_phase_characterization_test.dart`, le filet : ses traces « normal » sans diff ; ses traces d'élite et de boss réenregistrées une fois, leur diff limité aux valeurs que A11 et A17 changent |
| Le chargement, l'éditeur | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` : « … chaque fichier livre se modifie a l identique » |
| Les récompenses hors XP et or | `reward_controller_test.dart` : « handleVictory rolls a relic on an elite node but not on a plain combat node », « une carte en combat, une ou deux en elite, aucune au boss », « handleVictory triples gold and xp for a doubleXp boss reward node » † |
| Le journal hors des critères touchés | `journal/difficulty_targets_test.dart` : « une surcharge d acte remplace le critere entier », « une borne seule ne borne que d un cote », « une cle inconnue leve en la nommant » ; `journal/act_report_rules_test.dart` : « tours pour mourir sur tours pour tuer d un combat », « part des combats gagnes avant toute action ennemie », « part des degats bruts arretes par l Armure » |
| La fiche du héros garde son niveau (A37) | `hero_sheet_view_test.dart` : « le haut de la fiche : la classe, puis Niv. N » |

## 4. Les risques

1. **La tâche à risque de la fiche — un ennemi échappe au partage.** Un invoqué, la réserve, l'ennemi du debug ou un `boss_` garde l'ancienne échelle ; un lecteur lit encore le niveau d'ennemi ; la somme des parts ne fait plus le budget. → **Tâche 2**.
2. **Les familles jouent faux.** La Puissance de frappe déjà × m, puis `effectiveEffect` qui multiplie encore ; une famille oubliée dans la riposte, les pastilles ou la fiche — à m = 1 et k = 0, toute la suite reste verte ; le Feu × m qui franchit une tranche de 3 et perd la remise de 50 % (A35), jusqu'à ×2 au-dessus de l'échelle linéaire. → **Tâche 3**, sur des instances à m ≠ 1 et k ≠ 0 ; l'écart du Feu au calibrage.
3. **Les actes 1 et 2 durcissent, ou un ennemi seul détonne.** Le partage rend la menace totale égale : une paire de Rats à l'acte 1 vaut ×1,58, un Gobelin ×0,69 ; un boss seul à l'acte 6 frappe vers 82 (68 % d'un héros de 120 PV), au-dessus du pic de B212. → **Tâche 2** pour la paire de Rats et le Gobelin, en tests ; le coup du boss seul au calibrage (B215) : c'est une valeur à juger, pas une règle.
4. **Le rythme de l'XP et de l'or.** Le boss XP garde son ×3 sur un budget ×2 : environ 1,5 niveau d'un coup à l'acte 5 ; l'or neuf rencontre des prix fixes par rareté. → **Tâche 4** ; le taux de B220 au calibrage.
5. **Le journal mesure faux.** Un pic compté après l'Armure ou sur tout le combat, des PV payés comptés en usure, une cellule `alert` jugée rouge. → **Tâche 5**.

## 5. Les tâches — partie 1, faites

Les tâches 1 à 5 — les données des rencontres, le moteur (à risque, revue), les familles d'effets (revue), le revenu, le journal — sont faites : onze commits (`9829aa46..88b2acfd`), 2 568 → 2 615 tests, `dart analyze` propre, revue d'ensemble « prête avec corrections » et sa correction. Leurs fichiers, leurs tests et les décisions de l'implémentation (S1 à S16, dont A38) sont au [compte rendu](../../superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md), §2.2.

## 5 bis. Les tâches — partie 2

Tests écrits avant le code ; chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert. Aucun test d'écran (D77, ADR-113) : les tests portent sur les calculs, l'état et la garde ; le rythme de la roulette, l'échange, la croissance, les marques et la boucle jamais bloquée vont au cahier des tests manuels de la vague (`docs/superpowers/reports/<date>-bestiaire-vague-7-tests-manuels.md`), écrit à la clôture. **Revue par tâche** : la tâche 7, la garde, tâche à risque de la fiche (« ni bloquer la boucle de jeu, ni laisser le joueur agir avant que le champion soit choisi, ni décaler l'intention annoncée ») ; et **la tâche 8, que le rédacteur propose** : elle rend remplaçables les métriques d'un ennemi grandi, ne s'éprouve qu'au test du propriétaire, et un défaut y échappe à toute la suite.

### Tâche 6 — La place et le déroulé, en calculs

- **Fichiers** : `lib/game/systems/encounter_system.dart` (`compose`, `:241-293`) ; `assets/data/encounters.json` et `lib/models/data/encounter_rules_data.dart` (le bloc `champion`, `:137-139`, `:209`, `:238`, `:332`) ; un module pur neuf sous `lib/game/systems/` : le déroulé, l'ordre de départ, la vue d'escorte.
- **Comportement** : B11 à B14, B16. Le bloc `reveal` se refuse, nommé, sur une clé inconnue, une durée négative, une liste de sauts vide, une taille sous 1.
- **Tests** (`test/encounter_system_test.dart` ; `encounter_rules_data_test.dart` ; neuf `champion_reveal_test.dart`) : « le champion est assis à l'indice ⌊n/2⌋ des entrants ; le reste de l'ordre et la réserve ne bougent pas » ; « le bloc reveal livré se lit, chaque refus nommé » ; « le déroulé de la vidéo : roulette à 0,8 s, arrêt à 3,02 s, échange de 3,6 à 4,6 s, croissance de 4,6 à 5,3 s, la main à 5,8 s » ; « seul (B224), ni roulette ni échange : la main à 2,58 s ; déjà au milieu, sans échange : à 4,8 s » ; « la marque ne visite que les entrants, et son dernier saut tombe sur X » ; « l'ordre de départ ne diffère de l'état que par l'échange de X et du milieu ; X uniforme sur N tirages » ; « la vue d'escorte : PV, Puissance et pastilles à m / 2,5, ceux d'un ennemi d'escorte du même tier ; l'instance n'est pas écrite ».
- **Vérification** : `flutter test test/encounter_system_test.dart test/unit/encounter_rules_data_test.dart test/unit/champion_reveal_test.dart`.

### Tâche 7 — La garde (à risque, revue)

- **Fichiers** : un `Notifier` neuf sous `lib/game/controllers/` ; `lib/ui/screens/game_screen.dart:624` (`isPlayerActionable`) ; `lib/game/heros_draft_game.dart` (la main `:179` et `:572`, la visée `:866`, la fiche `:929`, le survol `:507`).
- **Comportement** : B2, B15. La garde se lève à l'ouverture d'une élite qui a un champion, tombe une fois à la fin du déroulé ; « le joueur peut agir » se lit en un seul point, pur — tour du joueur, combat en cours, garde baissée —, que l'écran et le jeu lisent. Aucune intention n'est tirée ni changée.
- **Tests** (neuf `champion_reveal_guard_test.dart`) : « la garde se lève à l'élite à champion, jamais au combat normal ni au boss » ; « elle tombe une fois, à la fin du déroulé » ; « le joueur peut agir au tour du joueur, combat en cours, garde baissée, et seulement alors » ; « la sélection ne tire ni ne change aucune intention, l'annoncée reste (B171) ».
- **Vérification** : `flutter test test/unit/champion_reveal_guard_test.dart test/unit/combat_controller_test.dart`.

### Tâche 8 — La sélection à l'écran (revue)

- **Fichiers** : `lib/game/components/entities/enemy_card.dart` (la marque, la vue d'escorte, la croissance par le chemin de `_wearPhaseSprite`, `:388-393`), `combat_health_bar.dart` (l'anneau d'or), `combat_entity.dart` (`wearSprite`, `:107`) ; un composant neuf sous `lib/game/components/visual_effects/` (l'aura, les sauts, l'échange, la croissance, en `Effect`) ; `lib/game/systems/arc_layout.dart` (`ArcEntity`, `:23-35`, sa taille), `layout_system.dart:51-83`, `ornament_layout.dart` (`EnemyStackLayout`, `:80`) ; `lib/game/systems/state_sync_system.dart:169` (le départ de la séquence).
- **Comportement** : B3 à B5, B8 à B10, B12, B13, B17 à B19.
- **Tests** (`arc_layout_test.dart`, `ornament_layout_test.dart`) : « un ennemi grandi ×1,15 : l'arc compte sa largeur grandie, ses voisins s'écartent, ses pieds restent sur l'arc » ; « la couronne se pose à gauche de la barre, sans décaler barre ni statuts » ; « la pile d'un ennemi grandi se cale sur sa couronne grandie, à la taille des autres ». Au cahier : la séquence entière dans le jeu lancé, les valeurs d'escorte puis le renfort, la fiche et l'infobulle fermées, le champion mort qui emporte sa marque.
- **Vérification** : `flutter test test/unit/arc_layout_test.dart test/unit/ornament_layout_test.dart` ; une élite vue dans le jeu lancé.

**Fin de la partie 2** : `dart analyze` sans aucun problème, `flutter test` vert, le filet sans diff, rien de modifié sous `assets/data/enemies/`.

## 6. Les options écartées

- **A1** : des constantes Dart — à recompiler pour calibrer (B215).
- **A2** : la formule 40 + 55 × (a − 1) dès l'acte 1 — durcit les actes 1 et 2 (B199) ; la table d'aujourd'hui à tous les actes — garde l'empilement de l'acte 6.
- **A5** : compter des ennemis — un Rat seul prendrait la part d'un ennemi entier (B3/B28) ; l'élite sur son propre budget — B202 dit « comme un combat normal ».
- **A7** : une perte de 10 points de poids par acte — ne redonne pas la projection de B203.
- **A10** : le coup le plus fort sur la seule liste racine — l'Ogre serait sous-évalué ; un coup multiple compté en total — B54 dit « coup ».
- **A8** (B216) : un plancher de 0,10 — le tier 1 tomberait à 5,4 % ; 0,30 — décale la projection de B203.
- **A12** : un champion pris dans la réserve — invisible à la sélection.
- **A13** (B217) : la couronne au plus gros prix de base — trop prévisible ; au plus haut tier — de même ; la part du champion mesurée à l'escorte, C = 2,5 × B / (E + 2,5) — écartée par le propriétaire, le pari du tirage est voulu.
- **A15** (B218) : le Rat seul au boss — tout le budget sur une demi-place (×6,3 à l'acte 1).
- **A18** (B219) : le Brise-armure tel qu'écrit — il s'effacerait à l'acte 21.
- **A26** (B220) : 0,40 or par point — enrichit tout le run face à des prix fixes par rareté.
- **A32** (B221) : des plages décalées tirées du rapport — l'échauffement facile donnerait encore des alertes ; rien — B199 demande l'assouplissement.
- **A17** : une famille déduite du type à l'exécution — B210 la veut en donnée ; le vol de vie × m — le soin prendrait l'échelle deux fois.
- **A19** : k compté sur les seuls tiers écrits — figerait le +k à l'acte 11 jusqu'aux vagues 8 et 9.
- **A23** : garder le multiplicateur de niveau — le revenu relirait le héros, contre B201 ; retirer le ×3 du boss XP — hors du lot.
- **A35** : le Feu en douceur, + k — B210 nomme la Brûlure dans la famille PV.
- **A36** : la durée du Poison + k — double échelle.
- **A37** : le tier affiché à la place du niveau — un affichage neuf, hors du lot.
- **A29** : l'usure nette comme cible — B213 la garde pour information.
- **A30** : retirer la cellule des tours — B209 en fait une alerte, pas un silence.
- **A33** : garder `priceToBudget` — vaut 1 par construction.
- **B2** : la garde dans l'état du combat — la partie 2 l'écrirait (l'invariant) ; une boucle d'attente — bloquerait le jeu.
- **B3** (B222) : tout caché pendant la sélection ; les vraies valeurs dès l'ouverture — le renfort ne se verrait plus arriver.
- **B4** : le champion laissé à sa place — B207 dit « au milieu ».
- **B11** : l'échange seulement affiché — les voisins d'une explosion ne seraient pas ceux de l'écran ; l'échange écrit par la séquence — l'écran écrirait l'état, et un combat sans écran (tests, debug) garderait l'ordre tiré.
- **B12** : la place tirée gardée dans l'état — un indice d'affichage dans l'état, pour une loi identique.
- **B16** : des temps absolus — une élite d'un seul ennemi attendrait trois secondes sans rien voir.
- **B7** (B224) : une roulette sur un seul ennemi — un tirage sans choix ; pas de champion — amenderait B207.
- **B8** : un nouveau champion à la mort du premier — une règle de plus, que B206 ne demande pas.
