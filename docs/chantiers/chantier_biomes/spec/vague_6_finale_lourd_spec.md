# Vague 6 — `0.7.6` — la finale : fichier de lot

> Fichier de lot de la [fiche de la vague 6](../vague_6_finale.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S4, S5, S6, S7.** Écrit le 28/12/2026 sur `feat/v0.7.6-finale` (`c339ef3a`, 3 036 tests). Décisions acquises : M1 à M146 et A1 à A18 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). **La vague se fait en continu** (P12) : M147 à M164 sont au [fichier des décisions](vague_6_finale_decisions_continu.md).
>
> **Deux parties**, écrites ici toutes les deux, parce que la délégation en dépend. Partie 1 : le choix et le Vide. Partie 2 : le boss final et les scores.
>
> **L'invariant qui fixe l'ordre** : *tant que T13 n'a pas fait entrer le Vide, rien ne change au jeu livré.* Sans bloc `finale` dans `encounters.json`, le boss de l'acte 5 ouvre l'acte 6 comme aujourd'hui.

---

## 1. L'intention

Au bout de la boucle, le décor se déchire en deux : repartir, plus fort et mieux payé, ou entrer dans le Vide. Là, un lieu blanc peuplé d'ombres, puis le Premier Héros, que le Recommencement relève quatre fois. Le battre finit la run, pour la première fois, et ouvre le livre des scores.

## 2. Les décisions

T : tranchée par les huit filtres. P : prise en continu, sous le numéro M cité.

### 2.1. Partie 1 — le choix et le Vide

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| **Le lieu** | | | | |
| W1 | Un lieu hors de la boucle | T | Bloc facultatif `finale` dans `encounters.json` : `location`, `levelBonus` (2), `summitNodes` (1), `promotionCap` (5), `score`. Le chargeur admet un dossier que nomme `loop.order` **ou** `finale.location` ; tout autre reste une faute, comme un lieu de finale présent dans l'ordre ou qui n'a pas exactement un boss | 4, 5 |
| W2 | L'acte et le niveau | T | Le Vide est l'acte `5 × boucle + 1` (A6) et lit la ligne de table de cet acte. Son niveau est celui de la place 5 de la boucle accomplie, plus `levelBonus` (A12) : 5, puis 6. **Le niveau ne se déduit plus de l'acte seul** : il se calcule une fois, de l'acte et du biome, et se passe à tout ce qui appelle aujourd'hui `TierRules.levelAt` (`tier_rules.dart:15` ; `tierSharesAt`, `:35` ; `encounter_system.dart:129`, `138` ; `run_journal_controller.dart:293` ; `combat_debug_logger.dart:51`). `CombatScale` (`combat_state.dart:18`), qui ne porte que l'acte, porte aussi le niveau : l'ennemi ajouté au debug le lit par `EncounterSystem.alone` (`debug_actions.dart:370`). Un oubli donnerait un Vide de niveau 2 | 1, 4 |
| W3 | Le tirage | T | Dans la finale, seules ses créatures sortent, « partout » exclu (A11), et **toutes répondent à chaque tier voulu** (M121). La hausse de promotion s'arrête à `promotionCap`, là seulement (M145) ; ailleurs `_promotionOf` ne bouge pas. Une créature du Vide ne sort jamais hors du Vide : `void` n'est pas dans l'ordre | 1 |
| W4 | L'échelle des tiers | T | `tierLadderFaults` (`game_data_service.dart:314`) se lit sans les créatures de la finale : elles ne doivent pas masquer un trou des cinq lieux | 4 |
| W5 | La carte | T | Celle de tout acte (M136), avec `summitNodes` au dernier étage, où `map_node_generator.dart:35` écrit trois. Le nœud garde le type `boss`, **sans type de récompense** : sa tête et son nom se montrent, aucune récompense ne s'annonce. **Aucun type de nœud neuf** : le portail n'est pas sur la carte (M122) | 1, 8 |
| W6 | Le décor par calques | T | `combat.png` est le fond. `location.json` gagne `layers`, d'après `places.json` : pour chaque lieu et chaque place, une ombre et une statue, avec `at` et `size` ; les 50 PNG vont dans `locations/void/pieces/`. Ordre de pose : fond, cinq ombres de la place 1 à la 5, cinq statues de la 1 à la 5. **Composé une fois en une seule image**, par une fonction que partagent Flame (`heros_draft_game.dart:895`) et le portail. Une pièce absente ou de trop est une faute de chargement | 4, 5 |
| W7 | L'ordre des statues | T | `biomeOrder`, qui garde dans le Vide la dernière boucle accomplie. C'est aussi « les lieux visités » de M135. Le livre des scores en montre six : ceux-là, puis celui de la finale | 1 |
| **Le choix** | | | | |
| W8 | Quand il naît | T | Le boss de la dernière place abattu et sa récompense prise, `completeCurrentNode` (`map_progression_manager.dart:24`) écrit **le choix en attente** au lieu d'appeler `advanceToNextWorld` : l'ordre de la boucle suivante, tiré à cet instant. Il se sauvegarde au même checkpoint. Le tirage sert ensuite tel quel, jamais refait (A17) | 1, 4 |
| W9 | Ce que fait chaque ouverture | T | Continuer : l'acte suivant, avec l'ordre déjà tiré. Entrer : l'acte suivant aussi, biome `void`, `biomeOrder` inchangé. Une seule écriture chacune, qui efface le choix, puis un checkpoint. Un second appui ne fait rien | 1 |
| W10 | L'écran et la reprise | **P** M153 | Un écran Flutter au décor du boss vaincu. Une partie reprise avec un choix en attente l'ouvre par-dessus la carte ; la carte ne s'utilise pas tant qu'il attend. Un niveau gagné contre ce boss ouvre son choix après le portail, sur la carte neuve | 1 |
| W11 | Les chiffres des plaques | T | Calculés, jamais écrits : PV du boss final maintenant et après une boucle de plus, hausse de ses coups, nombre d'étages. Attendus avec 50 PV : 645, 1 239, 24 %, dix (M146). Le boss n'y est pas nommé | 1, 2 |
| W12 | L'aspect | T | Les valeurs des maquettes. Ouvertures : toile 640 × 360, haut 26, pied 192, centres 205 et 435, amplitude 8, une image toutes les 60 ms, onde et table de naissance de [la maquette](../../../presentations/2026-12-27_portails_des_lieux/index.html). Le vide naît 1 s après l'autre. **Le héros est au centre, à sa place de combat**, entre les deux : 870 à 1050 sur 1920, pieds à x = 960. Plaques, survol (× 1,12, l'autre à × 0,62) et passage (1,1 s) de [celle du portail](../../../presentations/2026-12-26_portail/index.html). La couleur, les bruits et les éclats de chaque lieu vont dans son `location.json`, bloc `portal` ; un biome neuf l'écrit, sinon il ne se charge pas | 2, 4 |
| W13 | Au doigt | T | Premier appui : la plaque ; second sur la même : entrer ; sur l'autre : sa plaque (A17). À la souris : survol, puis clic. Clavier : les deux ouvertures prennent le focus | 1 |

### 2.2. Partie 2 — le boss final et les scores

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| **Le combat** | | | | |
| W14 | La forme en donnée | T | Aucun nom de boss dans le code. Tout ennemi peut porter : le trait `guarded` (bouclier) ; le trait `rewind`, sa liste d'actes `["deja_vu", "again"]` ; sur une phase, `stopsBlow` (le coup s'arrête au seuil), `stun` (tours) et `call` ; **`stun` et `call` aussi à la racine**, joués à l'entrée ; les blocs `scenes` et `dialogues`. Chaque clé se relit par `toJson` et survit aux copies champ par champ | 4, 5 |
| W15 | `guarded` | T | Le porteur est à l'abri tant qu'un autre ennemi est au plateau **ou attend d'y revenir** (`divided`, `pendingEnemies`). `isSheltered` (`enemy_instance.dart:310`) ne lit que l'intention : la garde s'écrit sur l'instance, **au réglage de l'état** (`combat_controller.dart:82`), après les entrants. Tous les lecteurs de l'abri en héritent, sans condition neuve. **Un mort garde jusqu'à `cleanDeadEnemies`** ; la garde tombe à ce nettoyage. Une zone qui tue le dernier autre ne blesse donc pas le porteur, et un seuil ne se franchit que sur un plateau sans corps : ses deux invoqués ont toujours leur place | 1, 4 |
| W15 bis | L'aide | **P** M157 | Un porteur de `guarded` ne reçoit ni soin, ni Puissance, ni Armure d'un autre ennemi. **Un seul endroit** : `SupportRules.othersOf` (`support_rules.dart:32`), que lisent les cibles d'un soutien, l'effet vers `allies` et `has_others`. La règle lit le trait, pas l'abri écrit : un entrant tire son intention avant le réglage | 1, 4 |
| W16 | Le coup qui s'arrête | T | Un plancher de PV, écrit au même réglage, que `takeDamage` (`entity_stats.dart:250`) respecte : le plus grand PV qui franchit le prochain seuil (`phase_rules.dart:37`, comparaison stricte). Le surplus est perdu. Le plancher tient aussi contre le Feu, le Poison et les marques. Sous le dernier seuil, plus de plancher | 1 |
| W17 | L'étourdissement | **P** M148 | Un compteur sur l'instance. L'ennemi étourdi ne résout rien à sa phase et le dépense ; l'intention coupée est celle de son réveil. Vu avant le gel dans `_playIntent` (`turn_phase_manager.dart:393`) | 1 |
| W18 | L'invocation tirée | T | `call` : `{"tier": 2, "count": 2, "share": 25}`. Espèces **ordinaires** du tier naturel nommé, dont un biome est dans `biomeOrder`, tirées à parts égales ; de deux lieux différents (une espèce de deux lieux compte pour l'un ou l'autre) ; jamais une espèce déjà tirée dans ce combat (M135). La mémoire est dans l'état du combat et ne compte pas les petits. Force : celle d'un ennemi de ce tier, de cet acte et de ce niveau, PV et coups × `share`, avant le seul arrondi ; statuts et k intacts, comme dans la simulation | 1, 2 |
| W19 | Leurs petits | T | Un invoqué qui invoque le fait par son lien ordinaire, sa part transmise. Ses petits comptent pour le bouclier. Un invoqué par `call` qui a une meute en reste **le chef** : `PackRules` lit aujourd'hui membre ou orphelin dès qu'il y a un `summonerId` (`pack_rules.dart:62`, `82`). Six ennemis au plus. Ni or, ni XP, ni point : ils portent un `summonerId` | 1, 5 |
| W20 | Quand ils entrent | T | Au départ, avant la première action du joueur, boss éveillé (M165 ; étourdi à la livraison). À un seuil, dans l'écriture qui le franchit : pendant le tour du joueur ils agissent à la phase ennemie qui suit ; pendant la phase ennemie, au tour d'après (A20 du bestiaire) | 1 |
| W21 | Le Recommencement | **P** M147, M162 | L'acte se choisit au tirage de l'intention du porteur et s'affiche à côté d'elle. `again` : l'attaque effectivement jouée se rejoue aussitôt ; gelée ou annulée, rien. Il ne se choisit que si une attaque est partie depuis le réveil ; sinon, `deja_vu` de nouveau. `deja_vu` : la main du début du tour se note par `uniqueId` et se repioche au suivant, sous la main maximale | 1, 4 |
| W22 | Les attaques | T | Trois intentions `damage` au héros, 6, 5 et 15, sans Armure ni autre effet (M144). PV 50 ; seuils 80, 60, 40, 20 | 1, 2 |
| W23 | Les cinq ombres | T | Les valeurs de M145, en `locations: ["void"]`. Aucun effet neuf. Le Heaume protège « ses alliés » : seul, il ne fait que frapper, par la condition `has_others` | 1 |
| **La fin de la run** | | | | |
| W24 | Où la victoire s'écrit | T | Dans l'écriture qui finit le combat du boss de la finale (`combat_controller.dart:1140`), **par une seule fonction**, que « Gagner le combat » du debug (`debug_actions.dart:333`) appelle aussi : la run porte `isWon` et ses statistiques figées, le score calculé. Aucun écran n'en décide. Une fois écrite, elle ne se réécrit pas | 1, 5 |
| W25 | La sauvegarde | T | `autosaveOrchestratorProvider` (`checkpoint_controller.dart:33`) efface quand `isWon` devient vrai, **avant toute scène** ; `SaveService.save` refuse une run gagnée, comme un héros mort (`save_service.dart:61`) | 1 |
| W26 | L'égalité (M142) | T | `isWon` l'emporte partout où `isDead` se lit pour finir la run : écran de mort (`game_screen.dart:756`), mémoire du boss, journal. Le combat est jugé **la résolution en cours finie**, morts comprises des deux côtés ; le journal, qui clôt aujourd'hui dès que les PV du héros tombent (`run_journal_controller.dart:605`), attend ce jugement | 1 |
| W27 | Pas de récompense | T | Une victoire de la finale ne passe ni par `_handleCombatVictory` (`game_screen.dart:127`), ni par `completeCurrentNode` : dernière scène, dialogue, poussière, scores, accueil (M23, M143) | 1 |
| W28 | Les statistiques et le score | **P** M149, M161 | Un bloc de compteurs dans `RunState`, sérialisé avec lui, absent d'une vieille partie : zéro. Le calcul du score est une fonction pure de ce bloc et de `finale.score` : `finalBoss` 1 000, `loop` 1 000, `boss` 100, `elite` 25, `enemy` 5. Le boss final ne compte pas parmi les boss (A18) | 1, 5 |
| W29 | Le journal, le debug | **P** M154 | Fin `won`, choix `loop` ; une run de debug voit tout, n'écrit rien | 1 |
| W30 | La mémoire du boss | **P** M151 | Une clé `shared_preferences` à part, sur le modèle de `SettingsService` : elle ne meurt pas avec la run. Combat ouvert noté **à l'entrée**, avant la scène (M138) ; refermé à la mort, à la victoire et au départ d'une nouvelle run. Illisible : mémoire vide, sans erreur | 1 |
| **L'écran** | | | | |
| W31 | Les scènes en images | T | Les rendus Python validés s'exportent, **jamais redessinés en Dart**. **Format éprouvé le 28/12** : WebP animés sans perte, transparents, une couche derrière les personnages, une devant, lus en flux ; 22 scènes, 62 fichiers, 14,5 Mo avec les versions sans éclat ; écart nul ou d'un niveau avec le rendu validé. Un pixel d'image vaut un pixel de 1920 × 1080. Durées et repères se lisent au JSON, en ms. L'encre et l'éclair sont deux filtres de couleur que le jeu applique. Qui réduit les animations voit la première image de chaque boucle, sans les scènes d'action | 2, 8 |
| W32 | `scenes` | T | Un `scenes/scenes.json` par ennemi, une entrée par nom de moment : durée, boucle, morceaux de chaque couche posés depuis les pieds de l'ennemi, coup (`hit`), plages sans éclat (`calm`) et **repères** datés (`shake`, `dim`, `ink`). Ni ancre `hero`, ni échelle de l'arc : la scène se dessine à celle de l'arène. Un repère n'est jamais cuit dans l'image : le réglage des flashs doit pouvoir l'ôter. Un ennemi sans `scenes` garde ses gestes d'aujourd'hui | 4 |
| W33 | Les moments du boss | T | Repos, montée, attaque (Châtiment et Frappe Téméraire), sort (Projectile Magique), étourdi (chute, boucle), réveil à découvert et sous cocon, bouclier (fermer, boucle, ouvrir, coup reçu), saisie, transformation, à genoux, poussière. Durées et images : celles des scripts `creature_premier_heros_*.py`. Le coup de la règle tombe à l'image d'impact. Encore rejoue la scène entière, son coup sur le second impact | 2 |
| W34 | La scène d'entrée | T | L'état du combat est composé d'abord, invoqués et bouclier compris ; l'écran ne montre que le vieil homme assis, main et compteurs cachés, joueur sans prise. Dialogue, saisie, transformation, puis les invoqués paraissent. « Passer » saute le dialogue seul (M137). Reprise : toute la scène, avec le dialogue de l'abandon | 1 |
| W35 | Les dialogues | T | `dialogues` : par situation, des lignes `_fr` et `_en`, une variante par classe quand l'accord change (« tombée »). Le texte vient du brief, à la lettre. Aspect de la version H : vue `translateY(-80px) scale(2.1)` assis, `translateY(-135px) scale(1.9)` à genoux ; mots sous le visage à 715 et 735 ; 42 ms par lettre, 300 à la ponctuation, 520 aux points de suspension, 230 par lettre à la fin de « Umb… » | 2 |
| W36 | Les flashs | **P** M152, M160 | Un réglage `flashes` à trois positions, dans les réglages du jeu, clé à part de l'audio. Une seule fonction traduit un repère et une position en ce qui se joue ; scènes et portail passent par elle | 4 |
| W37 | Les scores | **P** M150 | Le premier temps de [la maquette](../../../presentations/2026-12-26_ecran_scores/index.html) : couverture de 0,45 à 1,55 s, lignes dès 1,75 s, une toutes les 0,55 s. Un appui montre tout. Le héros est le `portrait.png` de sa classe, comme sur la maquette | 2 |
| W38 | Les lettres, les mots | **P** M155, M156 | La police du jeu, sans famille embarquée (propriétaire, 28/12) ; les textes aux ARB et aux JSON | 1 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Test (`test/unit/`) |
|:---|:---|
| Hors du Vide, niveaux, tiers, promotions, force : au tirage près, comme en `0.7.5` | `tier_rules_test`, `test/encounter_system_test.dart`, `boss_curve_test`, et le banc T8 |
| Aucun ordre de boucle ne s'ouvre sur le dernier biome de la précédente | 🔒 `biome_rules_test` (M21) |
| Trois boss au sommet d'un acte de la boucle, trois récompenses | `boss_map_test`, `map_generator_test` |
| L'intention annoncée se joue après un passage de phase, sauf `cutsIntent` ou `stun` | 🔒 `combat_controller_test`, `phase_cut_test` |
| Un ennemi sans `stopsBlow` prend tout le coup, deux seuils compris | `phase_rules_test`, `phase_entrance_test` |
| L'abri d'une intention : ce qui passe, ce qui ne passe pas | 🔒 `shelter_test`, `sack_test` |
| La fosse, le glas, les Contrats, la loi, les parties, la chute | 🔒 `pit_test`, `toll_test`, `contracts_test`, `faults_test`, `parts_test`, `collapse_test` |
| Un invoqué ordinaire n'invoque pas, et ne rapporte rien | `summon_test`, `allies_test` |
| Les piles font toujours le deck complet | `deck_controller_test`, `theft_test` |
| La mort efface la partie ; un mort ne se sauvegarde pas ; le debug n'écrit rien | `checkpoint_autosave_test`, `save_service_test`, `debug_run_test` |
| Un lieu sans boss, inconnu ou au fichier étranger refuse de charger | `location_catalog_test`, `real_bundle_load_test` |

## 4. Les risques

1. **Le choix de fin de boucle** (T3). Une partie fermée entre la récompense et l'ouverture perdrait la récompense, ou rejouerait le boss. Le choix et la récompense vont dans la même sauvegarde ; chaque instant de fermeture a son test.
2. **La fin gagnante** (T4). Six chemins finissent un combat : carte, signature, Feu, Poison, marque, bouton de debug. Un seul oublié et la run renaît, ou finit deux fois. Le test les parcourt tous, héros mort au même instant compris.
3. **Bouclier, plancher, entrants et étourdissement dans une même écriture** (T5, T6). Une carte à plusieurs coups franchit le seuil au premier : les suivants doivent trouver le bouclier. L'ordre du réglage est écrit en tête de T5.
4. **La lecture des scènes** (T11). En plein écran, une image se décode en 16 à 38 ms, plus à froid : préouvrir la scène suivante, garder deux ou trois images prêtes, caler sur l'horloge et libérer chaque image. Firefox, Safari et Android ne sont pas essayés.
5. **Ce qui lit l'acte pour en déduire la boucle** (T2). `BiomeRules.positionAt` dit « boucle 2, place 1 » pour l'acte 6, faux dans le Vide : journal, trace de combat, menu de debug (`debug_actions.dart:100`, `debug_run_tab.dart:27`).

## 5. Les tâches

Vérification de chaque tâche de code : `dart analyze` propre, ses tests, puis `flutter test`. Celle des tâches d'art et de mesure est écrite chez elles. Les tests nommés disent la règle gardée ; ni écran, ni position, ni texte, ni valeur livrée. **Une seule tâche touche aux ARB : T7.**

### Partie 1

**T1 — La donnée de la finale, le chargeur, le décor.** *Branche. Dépend de : rien.* W1, W4, W6, W12 (bloc `portal`).
Fichiers : `encounter_rules_data.dart`, `location_data.dart`, le bloc `portal` des cinq `location.json` livrés, `game_data_service.dart`, une fonction de composition du décor, `tool/sync_assets.dart` si le sous-dossier `pieces/` lui échappe.
Attendu : le registre d'aujourd'hui se charge à l'identique, sans bloc `finale`. Les 120 ordres donnent chacun leur liste de calques.
Tests : *un lieu de la finale se charge hors de l'ordre* ; *un dossier que rien ne nomme reste une faute* ; *la finale a exactement un boss* ; *une pièce du décor manquante ou de trop est une faute* ; *les statues suivent l'ordre des lieux visités*.

**T2 — Le Vide au tirage et sur la carte.** *Branche. Dépend de : T1.* W2, W3, W5, W7.
Fichiers : `biome_rules.dart`, `tier_rules.dart`, `encounter_system.dart`, `map_node_generator.dart`, `map_generator_service.dart`, `combat_state.dart`, `map_node_widget.dart` (nom et tête sans récompense ; le texte neuf attend T7), `run_journal_controller.dart`, `combat_debug_logger.dart`, `debug_actions.dart`, `debug_run_tab.dart`.
Tests : *le niveau du Vide est celui de la place 5 plus deux, à chaque boucle* ; *rien d'ailleurs ne sort dans le Vide, rien du Vide n'en sort* ; *toutes ses créatures répondent à tout tier voulu* ; *la hausse s'arrête au plafond, la force continue* ; *le sommet de la finale a un nœud, relié à tout l'étage d'avant*.

**T3 — Le choix et sa sauvegarde.** *Branche. Dépend de : T2.* **Tâche à risque.** W8, W9, W11.
Fichiers : `map_progression_manager.dart`, `run_controller.dart` (le choix en attente dans `RunState`), un calcul des chiffres des plaques.
Tests : *le boss de la dernière place ouvre un choix, pas un acte* ; *sans finale, il ouvre l'acte suivant* ; *une partie reprise devant le choix retrouve le même lieu* ; *la récompense et le choix sont dans la même sauvegarde* ; *continuer suit l'ordre annoncé* ; *entrer garde l'ordre de la boucle accomplie* ; *choisir deux fois n'ouvre qu'un acte* ; *les chiffres annoncés sont ceux du combat qui suit*.

**T10 — Le portail.** *Piste `portail`. Dépend de : T3, T7.* W10, W12, W13, W36.
Fichiers : un écran et ses peintres sous `lib/ui/`, `map_screen.dart` et `game_screen.dart` (le seul passage vers lui, `_completeAndExitCombat:298`).
Attendu : aucune image intermédiaire entre l'arène et l'écran. L'ouverture grandit jusqu'à remplir l'écran, puis la carte neuve paraît. Bruit et graine changent à chaque ouverture. Une fenêtre étroite garde les deux plaques lisibles.
Pas de test d'écran : le double appui est au cahier (T15).

### Partie 2

**T4 — La fin gagnante, les statistiques, le score.** *Branche. Dépend de : T3.* **Tâche à risque.** W24 à W29.
Fichiers : `combat_controller.dart`, `run_controller.dart`, `checkpoint_controller.dart`, `save_service.dart`, `run_journal_controller.dart`, `inventory_controller.dart` (`gainGold`, l'or gagné), `debug_actions.dart`, `game_screen.dart` (l'aiguillage seul, vers l'accueil en attendant T12), un modèle de statistiques et ses règles pures, `tool/run_journal/analyse_journal.py` et son test pour la fin `won`.
Tests : *la mort du boss final gagne la run, par chacun des six chemins* ; *la partie est effacée à cet instant, et aucun checkpoint ne la récrit* ; *le héros et le boss tombés ensemble : victoire, une seule fin, une seule ligne au journal* ; *une run gagnée ne donne ni récompense ni acte* ; *une run de debug gagnée n'efface rien* ; *un combat quitté puis rejoué ne compte qu'une fois* ; *un invoqué ne rapporte aucun point* ; *la première boucle ne paie pas de boucle osée* ; *le boss final n'est pas compté parmi les boss* ; *les PV payés pour une carte ne sont pas des dégâts subis*.

**T5 — Bouclier, coup arrêté, étourdissement.** *Branche. Dépend de : T4. Règle de combat.* W14 à W17, W15 bis.
Ordre du réglage d'un état : phases franchies, étourdissement posé, entrants, garde, plancher du prochain seuil, puis le reste comme aujourd'hui.
Fichiers : `enemy_trait.dart`, `enemy_phase_data.dart`, `enemy_data.dart`, `enemy_instance.dart`, `entity_stats.dart`, `phase_rules.dart`, `support_rules.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `enemy_action.dart` (un geste « étourdi » d'`EnemyActionCue`, lu avant `frozen` : sans lui, l'étourdi sans intention n'est plus un acteur et ne dépense rien), `heros_draft_game.dart:1615` (il ne fonce ni ne tremble).
Tests, sur des ennemis d'essai : *rien ne blesse un porteur gardé, ni carte, ni Feu, ni Poison, ni marque* ; *la garde tombe avec le dernier autre, pas avant* ; *une zone qui tue le dernier autre ne blesse pas le porteur* ; *un porteur n'est jamais la cible d'un soutien, ni d'une Armure de groupe* ; *un ennemi tombé qui va se relever garde encore* ; *un coup s'arrête au seuil et n'en franchit jamais deux* ; *le second coup d'une carte trouve le bouclier* ; *un étourdi passe son tour et le dépense* (par `enemyActions()`) ; *il annonce ensuite le coup coupé* ; *le porteur entre étourdi* ; *étourdi et gelé : un tour chacun*.

**T6 — L'invocation tirée, puis Encore et Déjà-vu.** *Branche. Dépend de : T5. Règle de combat.* W18 à W22.
Fichiers : ceux de T5, `pack_rules.dart`, `deck_controller.dart`, `combat_state.dart`, une règle pure pour chaque mécanisme, et **l'`enemy.json` du boss en donnée d'essai**, `test/fixtures/finale/premier_heros/enemy.json`, hors d'`assets/` : T8 le reprend, T13 le déplace.
Tests : *les deux invoqués viennent de deux lieux visités, du tier du seuil* ; *aucune espèce ne revient dans le combat* ; *un tirage reste possible à chaque seuil, pour tout ordre et tout premier tiré* (sur la donnée livrée) ; *un seuil fait toujours entrer ses deux invoqués* ; *un soutien invoqué ne rend jamais de PV au porteur* ; *un chef de meute invoqué compte ses petits, et n'est pas membre du boss* ; *un invoqué qui invoque transmet sa part, et ses petits tiennent le bouclier* ; *le plateau ne dépasse jamais six* ; *Encore rejoue le coup joué, et rien s'il ne l'a pas été* ; *sans attaque depuis le réveil, Déjà-vu revient* ; *Déjà-vu rend la main du début du tour, sans les cartes épuisées, comblée par la pioche* ; *un seuil franchi annule Déjà-vu* ; *les piles font toujours le deck complet*.

**T7 — La base commune des écrans.** *Branche. Dépend de : T4, T6.* W30, W32, W35, W36, W38.
Fichiers : les ARB et le généré, `scenes` et `dialogues` dans `enemy_data.dart` (modèles seuls), la mémoire du boss, le réglage des flashs et sa section de `settings_screen.dart`, les familles de lettres dans `pubspec.yaml`, la pastille de l'acte du Recommencement et l'état « étourdi » dans `intent_texts.dart` et `status_readout.dart` (qui distingue la garde de l'abri : `shelteredHint`, « jusqu'à la fin de son tour », est faux pour elle), l'infobulle du boss final sur la carte, les entrées du menu de debug (portail, Vide, boss final, chaque dialogue, scores), et, dans `game_screen.dart`, **le point d'entrée** des scènes d'ouverture et de fin et la route vers l'écran des scores, posé vide.
Tests : *quel dialogue pour quel passé* (table des situations) ; *le combat ouvert se note à l'entrée, se ferme à la mort, à la victoire et à une nouvelle run* ; *à égalité, aucune défaite n'est comptée* ; *une run de debug n'écrit rien* ; *une mémoire illisible est une mémoire vide* ; *un repère et une position donnent un seul effet* ; *une scène au fichier absent, ou une langue manquante, refuse de charger*.

**T8 — Le banc jetable (P11).** *Lecture seule, un checkout de `v0.7.5` hors du dépôt. Dépend de : T6, T9 bis.*
Mêmes graines, trois classes, actes 1 à 15, au moins 5 000 combats ordinaires, d'élite et de boss joués par la même politique. Attendu : aucun écart de composition, d'intention, de PV ni de main. Puis la finale composée seule, avec le boss d'essai de T6 et les dossiers de la piste `creatures` : actes 6 et 11, comparée à la simulation de M144, sans objectif de victoire. Le banc ne se commite pas ; ses chiffres vont au compte rendu.

**T9 — L'export des scènes.** *Piste `art`. Dépend de : le banc du format.* W31, W33.
Fichiers : un mode d'export dans les scripts `creature_premier_heros_*.py` (sans décor, sans repère, sans héros du joueur), les poses fixes et la tête par `export_jeu.py`, le tout sous `assets/data/enemies/premier_heros/` **dans la seule piste**. Les dessins ne changent pas.
Attendu : superposée au décor, chaque scène est identique au rendu validé, repères remis. **Commence par l'attaque et la poussière**, la plus dense et la plus longue : leur poids décide du repli.
Vérification : comparaison au pixel, taille par scène et totale, temps de décodage par image.

**T9 bis — Les cinq ombres et les pièces du décor.** *Piste `creatures`. Dépend de : rien ; son `location.json`, de T1, dont elle reprend le commit.* W6, W23.
Fichiers : cinq dossiers sous `assets/data/enemies/` (`ronce`, `pleureuse`, `heaume_vide`, `cornu`, `noye` : `enemy.json`, sprite, ombre), `assets/data/locations/void/` (`decor_vide.py --decoupe`). **La piste ne se fusionne qu'avec T13** : seuls, ces dossiers refusent le chargement.
Vérification : `export_jeu.py --taille`, puis les tests de référence à T13.

**T11 — Le lecteur de scènes et le combat du boss.** *Piste `scenes`. Dépend de : T7, et des deux premières scènes de T9.* W31 à W33.
Fichiers : un composant Flame et son décodeur, `enemy_card.dart`, `heros_draft_game.dart`, `screen_shake.dart`.
Attendu : lit n'importe quel ennemi qui déclare `scenes`. Une scène remplacée libère ses images. Une scène illisible laisse le sprite fixe et le combat continue. Les lames tombent sur le héros à toute taille de fenêtre. Secousse calée sur l'image d'impact.
Encore rejoue la scène entière.
Test : *une scène interrompue joue son impact une fois*.

**T12 — Le livre des scores.** *Piste `scores`. Dépend de : T7.* W37.
Fichiers : un écran et ses pièces sous `lib/ui/`, celui que T7 a posé vide ; `game_screen.dart` n'est pas touché. Une run très longue tient dans la page : grands nombres, six lieux. Pas de test d'écran.

**T14 — L'ouverture, les dialogues, la fin.** *Branche. Dépend de : T10, T11, T12.* W34, W35.
Fichiers : un calque de dialogue sous `lib/ui/`, le point d'entrée de `game_screen.dart`, `victory_hold.dart` si la fin longue y passe.
Attendu : la poussière part au milieu du nom et l'écran des scores ne s'ouvre qu'après. Quitter pendant la scène d'ouverture compte comme un abandon ; pendant celle de fin, la victoire est acquise.
Tests : *« Passer » saute le dialogue et jamais la transformation* ; *la fin ouvre les scores une seule fois*.

**T13 — Le Vide en jeu.** *Branche. Dépend de : T8, T9, T9 bis, T14.* W1, W22, W23.
Fusion des deux pistes d'art ; l'`enemy.json` d'essai déplacé sous `assets/`, avec ses scènes et ses dialogues ; le bloc `finale`, et le `portal` du Vide seul ; `sync_assets`. **Un seul commit** : c'est lui qui change le jeu.
Tests : ceux de la donnée (`real_bundle_load_test`, `referential_integrity_test`, `entity_id_convention_test`, `flame_image_prefix_test`) ; *du premier acte aux scores, une run traverse le choix, le Vide et le boss, et s'efface une fois* ; *deux boucles, puis la finale*.

**T15 — Le cahier, puis l'essai.** *Dépend de : T13 et de la revue d'ensemble.* P10, P13, P14.
Le cahier s'écrit **avant** l'essai, sous `docs/superpowers/reports/`, chaque attendu chiffré vérifié dans le code. Il couvre : les deux choix, au premier et au second appui, et en changeant d'ouverture ; un niveau gagné contre le dernier boss, choisi sur la carte neuve ; un appui qui finit la phrase, le suivant qui avance ; les ombres sous les statues ; les boucles des scènes ; la fermeture du jeu devant le portail, pendant l'ouverture, en plein combat et pendant la fin ; les quatre dialogues ; les trois positions des flashs ; chaque classe ; l'égalité par le menu de debug ; la durée du combat contre la cible de 12 à 15 tours ; l'anglais ; une fenêtre étroite ; le build web.

### Le plan de délégation (P17)

**Jusqu'à 3 agents en même temps, aux moments 1, 2 et 5.** Les règles de combat restent sur la branche, l'une après l'autre.

| Moment | Tâches en même temps | Agents | Ce qu'elles attendent | Pourquoi elles sont indépendantes |
|:---|:---|:---:|:---|:---|
| 0 | Relecture du lot par un vérificateur neuf | 1 | le lot | lecture seule ; le banc du format finit à côté |
| 1 | T1 puis T2 · T9 · T9 bis | 3 | la relecture ; T9, le banc du format ; T9 bis finit par son `location.json`, une fois T1 commitée | l'une écrit `lib/`, les autres `art_src/` et des dossiers neufs, dans leurs worktrees |
| 2 | T3 puis T4 · suite de T9 · relecture neuve de T3, puis de T4 | 3 | T2 | les relectures n'écrivent rien |
| 3 | T5 puis T6 · suite de T9 | 2 | T4 | règles de combat : un seul agent, à la suite |
| 4 | T7 · T8 | 2 | T6 ; T8, aussi T9 bis | T8 n'écrit rien au dépôt |
| 5 | T10 · T11 · T12 | 3 | T7 ; T11, deux scènes de T9 | trois écrans ; `game_screen.dart` n'est touché que par T10, sur `_completeAndExitCombat` |
| 6 | Fusions, une à la fois, puis T14 | 1 | T10, T11, T12 | elle réunit les trois |
| 7 | T13 | 1 | T8, T9, T9 bis, T14 | elle fait entrer le Vide |
| 8 | Revue d'ensemble · écriture du cahier (T15) | 2 | T13 | l'une lit, l'autre écrit un document |
| 9 | Corrections, puis l'essai unique (T15) | 1 | le moment 8 | le jeu ne se lance qu'une fois |

Au moment 5, un seul agent à la fois lance la suite complète ; chacun joue sinon ses propres tests. Si T9 n'a pas fini, il garde sa place et T12 attend.

## 6. Les options écartées

- **`void` dans `loop.order`**, avec une exception au tirage : chaque calcul de place et de boucle devrait l'écarter.
- **Un type de nœud « portail »** : le choix n'est pas sur la carte (M122).
- **Générer l'acte suivant, puis revenir en arrière si le joueur entre** : la sauvegarde porterait un acte jamais choisi.
- **Un décor du Vide par ordre de boucle** : 120 images au lieu de 51.
- **Redessiner les scènes en Dart** : trois mille lignes de Python validées image par image à refaire, et à revalider.
- **Cuire secousses et flashs dans les images** : le réglage de M139 ne pourrait plus les ôter.
- **Le bouclier en effet de l'intention**, comme l'abri du voleur : il tomberait à chaque changement d'intention et pendant l'étourdissement.
- **`onEnter` étendu à un tirage** : ses espèces sont nommées, à valeurs fixes, et se relient au chargement.
- **Les statistiques tirées du journal** : tous les joueurs ne l'ont pas.
- **La victoire décidée par l'écran**, après la dernière scène : fermer le jeu pendant la poussière ferait renaître la run.
- **Des sprites de calcul pour « le prix » et « la suite »** : ils vont à la vague 7 (M150).
