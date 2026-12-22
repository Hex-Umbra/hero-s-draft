# Vague 3 — `0.7.3` — le Donjon : fichier de lot

> Fichier de lot de la [fiche de la vague 3](../vague_3_donjon.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S5, S6, S7.** Écrit le 21/12/2026 sur `feat/v0.7.3-donjon` (`f448f413`, 2 618 tests). Décisions acquises : M1 à M63 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). **La vague se fait en continu** (P12) : M64 à M72 sont prises sur recommandation, avec leurs raisons et leurs options, au [fichier des décisions](vague_3_donjon_decisions_continu.md).
>
> **Deux parties.** Partie 1 : les règles du combat, dans les données et la logique. Partie 2 : le regard des ennemis, l'écran des boss, et l'entrée du Donjon. Les tâches de la partie 2 s'écrivent sur le code de la première.
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change au jeu livré que M60*, dans son propre commit. Le Donjon entre ensuite d'un seul commit (README §6.4).

---

## 1. L'intention

L'acte 3 descend dans un donjon : ses prisonniers, ses gardes, un coffre qui mord. Au bout, un boss parmi trois : la Bête qu'on ne touche que cage ouverte, le Pillard qui rend l'or volé en pleine figure, le Gardien qui brûle qui le frappe trop souvent. Partout dans le jeu, les ennemis des côtés regardent enfin le héros, et l'Armure gardée protège du Feu et du Poison.

## 2. Les décisions

T : tranchée par les huit filtres. P : prise en continu, sous le numéro M cité.

### 2.1. Partie 1 — les règles

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| E1 | La forme en donnée | T | Aucun nom de boss dans le code. **Une clé d'intention**, `shelter` ; **une clé de phase**, `cutsIntent` ; **deux champs d'effet**, `perCoin` (en % d'une pièce : 50, 100) et `fixed` ; **un complément de coup**, `burst_sack` → `self` ; **un trait**, `sack` ; **un champ de la riposte**, `perPhase`. Tout ennemi peut les porter | 4, 5 |
| E2 | Ce que le chargement refuse | T | `shelter` ou `fixed` autre que `true` ; `cutsIntent` sans `opening`, ou devant un `needs` sur `opening[0]` ; une liste dont toutes les intentions, `opening` à part, portent `shelter` ; `perCoin` hors d'un `damage` → `hero`, sous 1, ou chez un ennemi sans trait `sack` ; `burst_sack` sans ce trait ; `sack` sans aucun `steal_gold`, ou avec une autre clé que son `type` et ses deux images (E25) ; `burst_sack` avec une `value` ; `perPhase` qui n'a pas une valeur d'au moins 1 par phase, racine comprise, ou dont la première n'est pas la `value` de l'effet. Chaque clé neuve se relit par `toJson`, et **survit aux copies champ par champ** : `effectiveIntentOf`, `withValue`, `withScaledFields`, `announcing`, `RiposteTrait.withChance`, `EnemyData._copy` | 4 |
| E3 | L'échelle | T | `burst_sack` : `asWritten`, `value` toujours 1, écrite par le code. `perCoin` ne passe pas par la table : M57 le veut « quel que soit l'acte ». `fixed` sort tout l'effet de l'échelle (M59, M67). La table refuse toujours une ligne manquante ou inconnue | 1 |
| **Fin du tour ennemi (M60)** | | | | |
| E4 | L'ordre | **P** M68 | Un pas neuf du contrôleur, `closeEnemyPhase`, **joué dans la phase ennemie**, avant que `turnPhase` ne revienne au joueur : marques des ennemis, fermeture, Feu puis Poison du héros. Rend vrai s'il l'a blessé, Armure comprise : la scène attend alors `combatDelayAfterTicksMs` avant `endEnemyTurn`. Joué après, il ouvrirait une fenêtre où le joueur agit | 1, 8 |
| E5 | Une fois, et une seule | T | L'état du combat retient que le pas est fait ; `endEnemyTurn` le joue s'il ne l'est pas, et l'oublie. Même garde que `strikeNextMark` dans `enemyActions` | 8 |
| E6 | Ce qui part de `startTurn` | T | Le Feu et le Poison du héros, et le tic du **Poison seul**. Restent au début du tour : les autres statuts périodiques et leur tic, l'Éveil, les régénérations, le déclin des charges, `startBearerTurn`. Le déclin garde sa place : il passe après le Feu, une fois par tour | 1 |
| E7 | Mourir là | T | Le combat est perdu : ni relèvement, ni tirage, ni pioche. Un combat gagné par une marque n'inflige rien au héros | 1, 8 |
| E8 | *Ferveur*, *Bénédiction*, journal | T | Hors de `takeDamage`, comme la marque : ni *Ferveur* ni relique (M60). *Bénédiction* lit l'Armure qui reste après. **Le journal** reçoit le coup avant l'écriture qui peut clore le combat, dans `other` et **hors du pic**, comme avant : la comparaison aux cibles tient. L'acteur courant s'oublie donc au début du pas | 1 |
| E8 bis | La couleur | T | Le vert et le texte du Poison se déduisent aujourd'hui du tour en cours (`combat_entity.dart:732`) : le pas dit lui-même que ses dégâts viennent du Feu ou du Poison. Un coup d'ennemi sur un héros empoisonné reste rouge ; c'est aussi le défaut laissé ouvert par la vague 2, repris ici pour le héros | 6 |
| **Phase qui coupe (M58)** | | | | |
| E9 | Où | T | Dans `PhaseRules.settle`, seul endroit où une phase se règle : la première intention de l'`opening` devient l'annonce, le pas passe à 1. Plusieurs seuils d'un coup : la clé de la **dernière** phase atteinte décide. La coupe remet tout ce qu'un tirage remet : coup annulé et cible d'un soutien compris | 4 |
| E10 | Quand non | **P** M66 | Dès que `phaseActorIds` est posé (les actions ont commencé), et pendant tout `closeEnemyPhase`, on suit la règle d'aujourd'hui : l'ouverture est l'annonce suivante. **Gelé**, le porteur perd l'ouverture comme toute action. Le raccourci de debug qui saute la phase ennemie nettoie `phaseActorIds`, mais laisse la garde de E5 : la scène, qui joue encore `endEnemyTurn`, frapperait sinon une deuxième fois | 8 |
| **Abri (M56)** | | | | |
| E11 | Quand il tient | T | Tant que l'intention annoncée porte `shelter`, donc jusqu'au tirage de fin de phase. Rien à retenir d'autre : gelée, la Bête reste à l'abri ce tour-là | 1, 5 |
| E12 | Ce qu'il arrête | **P** M64 | L'instance de l'ennemi dit s'il est à l'abri ; les règles du Feu, du Poison et de la marque, qui ne lisent que ses `EntityStats`, le reçoivent en paramètre. Coup de carte, de signature, Feu, éclaboussure, Poison, marque : 0 PV, 0 Armure. **Un coup arrêté porte quand même** (`dealt: 0`, `landed: true`) : la carte pose ses statuts, et son ricochet part. Ni riposte, ni vol de vie, ni bonus de Foudre affiché. « À l'abri » s'inscrit dans un journal à part de `traitLog`, dont le type sert aussi à lire les traits en donnée | 1, 5 |
| **Sac (M57)** | | | | |
| E13 | Le compte | T | `loot`, qui existe : aucun état neuf. `perCoin` se lit à chaque instant, comme `perBuried`, et s'ajoute avant les ratios de combat | 5 |
| E14 | Crever | **P** M65 | Après le coup : `loot` à 0, `(loot + 1) ~/ 2` au héros. L'or rendu est de l'or qu'il avait : aucun bonus de gain, aucun son de récompense | 1 |
| E15 | La mort | **P** M65 | Au retrait des morts, avant la récompense, une fois. Un voleur sans `sack` garde B57 : son or est perdu | 1 |
| **Riposte par phase (M59)** | | | | |
| E16 | La dose | **P** M67 | Celle de la phase du porteur **avant** le coup | 1 (M61) |
| E17 | Ce que la fiche dit | T | La dose du moment, dans le trait ; à chaque cran elle change. Les ripostes livrées ne bougent pas | 6 |

### 2.2. Partie 2 — le regard, l'écran, le Donjon

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| E18 | `facing` | T | `left`, `right` ou `front` à la racine et dans une phase qui a son `spritePath`, refusé dans une autre ; absent : de face (M63). Orientations : **P**, M71 | 1 |
| E19 | L'ordre du calcul, sans boucle | T | **Côté ← rang dans la liste** (et place du boss) ; **miroir ← côté et `facing`** ; **étendues ← miroir** ; **places ← étendues**. Le côté ne lit jamais une place : rien ne reboucle | 8 |
| E20 | Le miroir | T | `SpriteMetrics` donne ses mesures retournées, calculées une fois : étendues échangées, boîte, masque, zone de toucher, axe des pieds à `largeur − axe` (une largeur impaire décale d'un pixel). `SilhouetteFx` dessine tout dans un canevas retourné : ombre, halos, contour, voile, pièce qui balance suivent sans code propre. Le calque des ornements n'est jamais retourné | 4, 5 |
| E21 | Le centre | T | Celui qui y arrive garde son sens ; celui qui y naît est comme dessiné (M63) | 1 |
| E22 | L'échange du champion | **P** M71 | Chaque disposition, celle du départ et celle de l'arrivée, se calcule avec ses propres miroirs, **figés au début de l'échange** : les places ne sautent pas, et celui qui arrive au centre garde son sens. Le dessin bascule à la moitié du trajet | 6 |
| E23 | Les pièces de décor d'un ennemi | T | Un bloc `pieces` : une image, `behind` ou `front`, ses phases, `when` (`sheltered`, `exposed`), un intervalle de pièces d'or, et la hauteur de son sol. Centrées sur les pieds. Refus : image absente, deux conditions contraires. Préchargées avec les sprites | 4, 5 |
| E24 | Où elles se dessinent | **P** M72 | Derrière : sous l'ombre et les halos. Devant : sur la créature, sous les textes. Elles suivent l'échelle, le miroir et l'effacement de la mort. Hors des étendues et du contour ; celles de devant ajoutent leur rectangle à la zone de toucher | 6 |
| E25 | Le lancer | **P** M72 | Un repère d'action neuf, pour une intention à `burst_sack` et un sac non vide : le vol tient dans la durée de l'élan, les dégâts tombent à l'impact. Les images du sac plein et du sac crevé sont deux champs du trait | 6 |
| E26 | L'énorme | T | **Rien à faire** : la barre d'un boss est en haut de l'écran, et l'arc réduit une créature trop haute (`placeAroundBoss`, garde et `bossHeadClearance`). Le point de la fiche date d'avant cette barre. À vérifier en jeu | 8 |
| E27 | La répartition | T | M52 à la lettre : quatre au Donjon seul, six partagées, quatre neuves : 4, 3, 3, 2, 2 ; Forêt 7, 5, 3, 3, 3 | 1 |
| E28 | Les valeurs des boss | T | M61 et M62. Bête 50 PV, Pillard 55, Gardien 50. **`baseDamage` = le plus petit coup unique** : 4, 6, 3. Aucun `critChance`. Toutes les phases en `keepStep`, sauf celle du Pillard ; `keepStep` exige des listes de même longueur : sous 50 et 25 %, la Bête écrit trois Charges | 1 |
| E29 | Créatures, mots | **P** M69, M70 | Au fichier des décisions. `baseDamage` par la même règle : Coffre 8, Forçat 6, Archer 7, Geôlier 10. Toute Puissance dure 99 tours, comme celle de l'Orc | 6 |
| E30 | L'effet de M60 sur les ennemis à Feu et Poison | T | Mesuré par le banc de la tâche 1, écrit au compte rendu ; aucune valeur ne bouge (M60) | 1 |
| E31 | Le reste de la vague 2 (point 5 de la fiche) | T | Repris : le texte du Poison du héros (E8 bis), et le jeu web joué avant le patch note (T9). Laissés en file : le téléphone en portrait, la musique redemandée par la carte, les deux phrases de `CLAUDE.md` | 7 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Le test qui le garde (`test/unit/`) |
|:---|:---|
| L'intention annoncée se joue après un passage de phase, **sauf `cutsIntent`** | 🔒 `combat_controller_test.dart` (B189, `keepStep`) |
| Un coup mortel ne fait pas passer la phase | 🔒 `combat_controller_test.dart`, `phase_rules_test.dart` (B195) |
| Les marques du héros frappent après le Feu et le Poison des ennemis | 🔒 les tests de M51 |
| Un combat fini n'ouvre plus rien ; un héros mort ne rejoue pas | `combat_controller_test.dart`, `summon_test.dart` |
| Absorber du Feu ou du Poison ne déclenche pas *Ferveur* | à écrire, tâche 1 |
| L'or d'un voleur ordinaire est perdu à sa mort (B57) | le test de B57 ; à écrire s'il manque, tâche 4 |
| Les ripostes des Slimes : chances par rang, dose à l'échelle | `enemy_trait_test.dart` et les tests de riposte |
| Chaque effet a sa famille, et chaque famille son effet | `encounter_rules_data_test.dart` |
| La fosse, le glas, la chute | 🔒 `pit_test.dart`, `toll_test.dart`, `collapse_test.dart` |
| Le journal : le Feu et le Poison du héros hors du pic | `run_journal_combat_test.dart` : seul le moment change |
| L'arc : places, bandes, combat de boss | `arc_layout_test.dart` : ses fonctions ne changent pas |

**Changent, et c'est voulu (M60)** : les tests qui attendent le Feu ou le Poison du héros au début de son tour. La tâche 1 les liste dans son rapport, un par un, avec la phrase de M60 qui l'autorise.

## 4. Les risques

1. **Le Feu ou le Poison du héros joué deux fois, ou jamais** (T1). Garde E5, et un banc jetable de milliers de combats contre la version d'avant : sans Feu ni Poison sur le héros, même issue au PV près ; avec, l'écart est exactement ce que l'Armure restante a pris.
2. **L'ouverture sautée ou jouée deux fois** (T2) : carte, Feu, Poison, marque, plusieurs seuils d'un coup, gel (l'ouverture est perdue, E10). Un cas chacun.
3. **Un dégât qui passe l'abri** (T3) : tout appel à `takeDamage` d'un ennemi est recensé.
4. **Le miroir décale un sprite d'un pixel, ou retourne un texte** (partie 2). Mesures testées, reste jugé en jeu.
5. **Le Donjon fait échouer le chargement** (partie 2) : essai d'abord dans une copie jetable (P8).

## 5. Les tâches

Chacune : ses tests d'abord, `dart analyze` propre, toute la suite verte, un commit. **Tests** : calculs, données, contrôleurs ; jamais un écran ni un chiffre livré (ADR-137).

### Partie 1

**T1 — La fin du tour ennemi** (E4 à E8, E30 ; *à risque*). `turn_phase_manager.dart`, `combat_controller.dart`, `combat_state.dart`, `run_controller.dart`, `status_effect_processor.dart`, `heros_draft_game.dart`, `game_screen.dart`, `state_sync_system.dart`, `combat_entity.dart`, `hero_card.dart`, `run_journal_controller.dart`, `debug_actions.dart`, `tool/run_journal/README.md`. Tests : le Feu puis le Poison entament l'Armure restante avant les PV ; le Poison perd son point une fois ; les régénérations restent au début du tour ; y mourir est une défaite, sans pioche ; une marque qui tue le dernier ennemi donne la victoire sans rien infliger ; *Ferveur* ne répond pas ; *Bénédiction* lit le reste ; le pas joué par la scène ou par `endEnemyTurn` ne se joue qu'une fois. **Banc jetable** (risque 1), hors du dépôt, avec l'écart par ennemi qui pose du Feu ou du Poison, à l'acte 1, 3 et 5. Textes : ce que disent le Feu et le Poison **du héros**, FR et EN. `statusPoisonHint` sert aux deux camps : deux clés.

**T2 — La phase qui coupe** (E9, E10 ; *à risque*). `enemy_phase_data.dart`, `phase_rules.dart`, `combat_controller.dart`. Tests : les six cas du risque 2, l'élan et la marque coupés, l'annonce suivante qui enchaîne sur le cycle, les refus.

**T3 — L'abri** (E11, E12). `enemy_intent.dart`, `enemy_instance.dart`, `strategies.dart`, `charge_rules.dart`, `status_effect_processor.dart`, `mark_rules.dart`, `entity_stats.dart`, `combat_entity.dart`, `status_readout.dart`, `intent_texts.dart`, ARB. Tests : chaque source de dégâts ; une carte « dégâts puis statut » pose son statut ; une carte de zone et un ricochet touchent les voisins ; `shelter` survit à l'échelle ; l'abri finit au tirage ; ni riposte ni vol de vie.

**T4 — Le sac** (E13 à E15, E3 pour `fixed`). `enemy_intent.dart`, `enemy_trait.dart`, `enemy_data.dart`, `enemy_instance.dart`, `enemy_effect_strategies.dart`, `combat_controller.dart`, `encounters.json`, `status_readout.dart` (l'or rendu ou perdu), `intent_texts.dart` et ses pastilles, `IntentFollow`, l'éditeur de contenu, ARB. Tests : le bonus suit le sac et ignore l'acte ; le sac crève après un coup absorbé ; la pièce impaire ; la mort rend tout, une fois ; B57 ; `fixed` hors échelle ; les refus.

**T5 — La riposte par phase** (E16, E17). `enemy_trait.dart`, `enemy_trait_rules.dart`, `enemy_data.dart`, `strategies.dart`, `status_readout.dart`, l'éditeur. Tests : la dose avant le coup ; chaque coup d'un coup multiple ; le coup absorbé riposte ; le Feu, le Poison, l'esquive non ; les refus.

### Partie 2

Écrite le 22/12, sur le code de la partie 1 (`b7098185`).

**T6 — Le regard** (E18 à E22). `enemy_data.dart`, `enemy_phase_data.dart`, `sprite_metrics.dart`, `silhouette_fx.dart`, `combat_entity.dart`, `enemy_card.dart`, `boss_card.dart`, `layout_system.dart`, les dix `enemy.json` orientés. Tests : `facing` lu, réécrit, refusé ; le côté selon le rang, avec et sans boss ; le miroir selon le côté et l'orientation ; les mesures retournées, largeurs paire et impaire. Et `fixed` sur une Puissance de tête : celle des Barreaux reste à +3 (M62), quand la table la ferait grandir.

**T7 — Les pièces et le lancer** (E23 à E25). `enemy_data.dart`, `enemy_trait.dart`, `game_asset_loader.dart`, `enemy_card.dart`, `combat_entity.dart`, `silhouette_fx.dart`, `heros_draft_game.dart`. Tests : `pieces` lu, réécrit, refusé ; quelles pièces se montrent selon la phase, l'abri et l'or ; images présentes et déclarées.

**T8 — L'entrée du Donjon** (E26 à E29), d'un seul commit, selon le README §6.4, après un essai dans une copie jetable (P8). Banc jetable : tirages des actes 3 et 8, tous les niveaux possibles.

**T9 — Le jeu web**, construit puis joué : l'acte 3 et ses trois boss, l'acte 8, un échange de champion, la Forêt et le Cimetière pour le regard.

## 6. Les options écartées

- **Un code par boss** : contre « un mécanisme est une donnée ».
- **Résoudre Feu et Poison dans `endEnemyTurn`** : l'Armure retomberait dans la même image, et le joueur ne verrait pas ce qu'elle a pris.
- **Un état « cage fermée » à retenir** : l'intention annoncée le dit déjà.
- **Un compteur de pièces à part de `loot`** : deux vérités.
- **Le côté lu sur la place en pixels** : la place dépend des étendues, qui dépendent du miroir.
- **Des sprites retournés en fichiers** : le double d'images pour un miroir que le moteur fait.
