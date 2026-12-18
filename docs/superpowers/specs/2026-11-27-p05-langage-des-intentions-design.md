# P-05 vague 3 — le socle : le langage des intentions — Conception

Date : 2026-11-27
Statut : **Conception** — vague 3 du chantier du bestiaire (`0.6.3`), branche `feat/v0.6.3-langage-des-intentions`

Chantier ROADMAP : **P-05** « Bestiaire ». Les décisions font foi dans le
[cadrage du bestiaire](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1 ; la fiche de la vague
est [`docs/chantiers/chantier_bestiaire/vague_3_socle.md`](../../chantiers/chantier_bestiaire/vague_3_socle.md) ; la méthode est celle du
[fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md),
§3 à §6, lu pour ce chantier ([README du chantier](../../chantiers/chantier_bestiaire/README.md), en tête).

> **Ce que le lot livre, en une phrase.** Une intention ennemie devient une liste d'effets écrite avec les clés des
> effets de cartes, chaque effet portant sa cible vue de son lanceur ; un interprète côté ennemi la résout sur les
> couches pures que le héros et les ennemis partagent déjà, sans qu'une ligne du chemin des cartes du héros ne
> change ; l'ordre des actions de la phase ennemie quitte le rendu pour le contrôleur ; les quatre ennemis migrent à
> valeurs identiques, et **le jeu ne change pas** : mêmes dégâts, même Armure, même Puissance, mêmes pastilles, mêmes
> phrases.

Toute référence `fichier:ligne` de ce document a été lue le 2026-11-27 sur la branche à `725421fb`.

**Les huit points de la fiche** (« La spec doit fixer ») :

| # | Point | Où |
|:---:|:---|:---|
| 1 | Le format d'une intention, ce qu'elle garde à côté, le cycle ; ce qu'il suppose des suites | §4, §7 |
| 2 | L'échelle d'apparition | §5.1 |
| 3 | La résolution symétrique, les effets qu'un ennemi ne porte pas, ce que le chemin du héros garde | §4.3, §5.2 |
| 4 | La séquence du tour ennemi, sortie du rendu | §5.3 |
| 5 | La migration des quatre ennemis et sa preuve | §4.4, §10 |
| 6 | Ce que le joueur lit | §6 |
| 7 | L'éditeur de contenu | §8 |
| 8 | Les tests | §10 |

---

## 1. Décisions

### 1.1. Les décisions acquises que le lot livre

| # | Ce que le lot en livre | Où |
|:---|:---|:---|
| **B1** | Une intention s'écrit avec la liste `effects` des cartes ; les intentions d'aujourd'hui deviennent des écritures de cette liste ; les quatre ennemis migrent | §4, §5.2 |
| **B6**, la part qui dépend de B1 | Une pastille par effet de l'intention, à la couleur de son statut | §6.1 |
| **B42, B62** | La vague seule, avant tout ennemi neuf ; aucun ennemi ajouté, aucun sprite ; le jeu identique | §2 |
| **B31** *(réserve)* | La pastille de la Puissance garde la flèche montante violette | §6.1 |
| **B56** *(réserve)* | Le « +1 » de B6 n'est pas construit ; le format garde l'ordre des effets, que la règle lira | §6.1, §7 |
| **B10** *(réserve)* | Une seule infobulle par intention, une phrase | §6.3 |
| **B13** *(réserve)* | La fiche dit l'intention en une phrase | §6.4 |

Lues et tenues sans être construites : **B4** (l'esquive, dans le calcul partagé), **B53** (les intentions du tier 1),
**B57** (le larcin), **B70** (le choix d'intention), **B71** (la riposte) — le format les reçoit (§7), les vagues 4
et 5 les posent.

### 1.2. Les arbitrages

Tous de classe T : invisibles du joueur, ou visibles à l'identique.

**A1 — Un interprète côté ennemi, posé sur les couches pures ; le chemin des cartes du héros ne change pas d'une
ligne** *(T, filtre 7)*. B1 fixe un langage, pas un résolveur : une liste d'effets aux clés des cartes, que deux
lanceurs écrivent. La symétrie se tient là où elle existe déjà — `DamagePipeline.calculate` prend un attaquant et un
défenseur et sert déjà au tour ennemi (`turn_phase_manager.dart:201-206`), `ChargeRules.pose` prend un porteur
(`strategies.dart:296`), `StatGains.apply` des stats et leurs règles (`turn_phase_manager.dart:213-217`). Un
interprète neuf, `EnemyEffectResolver`, et son registre de stratégies, sur le modèle d'ADR-061 et de P-49 (N7),
résolvent un effet d'ennemi de son lanceur vers sa cible en n'appelant que ces couches et les deux contrôleurs. Le
résolveur des cartes et ses six stratégies lisent `RunController`, la cible de la carte, ses runes, la Puissance
orientée, l'écho et le vol de vie (`effect_resolver.dart:132-214`, `strategies.dart:22-149`) : c'est la tâche à
risque de la fiche, et ce lot n'y entre pas — la preuve en est un diff vide sur ses fichiers (§10). Le détail, et ce
que le chemin du héros garde : §5.2.

**A2 — Une intention est un objet, `{ "effects": [...] }`, et la liste `intents` reste le cycle** *(T, filtre 1 :
B42)*. B42 veut que rien ne migre deux fois. Le choix d'intention (#16, vague 5) demandera un poids ou une condition
par intention, la vague 4 peut-être un nom (§7) : posés sur un objet, ce sont des clés de plus, sans reprendre les
fichiers. L'ordre du cycle ne change pas : `intents[intentStep]`, puis le pas suivant modulo la longueur
(`combat_controller.dart:464-466`).

**A3 — Chaque effet d'intention porte sa cible, `"target"`, exigée, vue de son lanceur : `hero` ou `self`** *(T,
filtre 4)*. Dans une carte, la cible est un champ de la carte, lu par `damage` et `apply_status` seulement — `armor`,
`heal`, `gain_mana` et `draw` vont toujours au héros (`strategies.dart:151-227`, `:243`). Une intention n'a pas de
joueur qui choisit sa cible, et les intentions qui arrivent mêlent les cibles dans un même `apply_status` : la
Puissance sur soi (l'Orc), le Poison sur le héros (l'Araignée, vague 4). La cible est donc une donnée de l'effet,
exigée pour qu'aucune règle cachée ne la devine. Elle vit dans un enveloppant, `EnemyEffect`, autour d'un
`CardEffect` intact : `CardEffect` et `CardData` sont du chemin du héros (A1). Les valeurs disent la cible telle
qu'un auteur la lit dans le fichier d'un ennemi — `hero`, `self` ; `ally` viendra avec le Chaman orc (#13). Schéma :
§4.2.

**A4 — Ce qu'un ennemi sait porter est une table, déclarée une fois dans le modèle, que le chargement, l'éditeur et
un test d'intégrité lisent** *(T, filtres 5 puis 7)*. `EnemyEffect.castable` dit, pour chaque type d'effet, sa cible
et, pour `apply_status`, les statuts admis. En `0.6.3`, elle a trois lignes, exactement les intentions d'aujourd'hui :
`damage` vers le héros, `armor` sur soi, `apply_status` de `might` sur soi. Tout le reste est **refusé au
chargement**, faute accumulée par `GameDataLoader` comme les autres : `draw` et `gain_mana`, qu'un ennemi ne portera
jamais — il n'a ni main ni Mana —, et ce qu'aucune vague n'a encore construit (`heal`, un statut sur le héros, une
charge). La pose d'un statut par un ennemi est dans « Ne pas absorber » : la vague 4 ajoute ses lignes à la table, et
la stratégie qui les résout. Refus : §4.3.

**A5 — En `0.6.3`, une intention a un effet, et un seul** *(T, filtre 6)*. Le format est une liste ; le
chargement la borne à un élément. Une intention à deux effets demande sa phrase dans l'infobulle et dans la fiche,
que la fiche de la vague 4 range parmi ses questions (point 4) ; sans elle, aucune phrase juste ne s'écrit. Le code
des pastilles et de l'interprète est écrit pour une liste, et ses tests en construisent de deux effets. La vague 4
porte la borne à deux (B56) ; elle ne tombe qu'avec le « +1 » (B6).

**A6 — `hits`, `mightRatio` et `scaleWith` sont refusés sur un effet d'ennemi, et toute clé inconnue aussi** *(T,
filtre 7)*. Plusieurs coups (#4) sont de la vague 5 (B54) ; la part de Puissance par coup et la croissance n'ont pas
de sens défini pour un ennemi. `CardEffect.fromJson` ignore une clé qu'il ne connaît pas : sur un fichier d'ennemi,
une faute de frappe — `"targte"` — ne doit pas se perdre en silence. Les clés admises : `type`, `value`, `statusId`,
`duration`, `target`.

**A7 — L'échelle d'apparition porte sur les effets `damage`, et sur eux seuls, par la formule d'aujourd'hui** *(T,
filtre 1 : B62)*. Le jeu reste identique : la valeur d'une attaque suit l'échelle et la Puissance
(`enemy_instance.dart:33-51`), l'Armure et la Puissance d'une intention se posent telles qu'écrites
(`turn_phase_manager.dart:211-237`). La formule passe dans une fonction par effet, `EnemyInstance.effectiveEffect`,
que `effectiveIntent` applique à chaque effet : la riposte (vague 4), qui n'est pas une intention, s'en servira.
**L'échelle des doses d'un statut ou d'une charge posés par un ennemi n'est pas tranchée** : elle est au propriétaire
(fiche, point 2 ; B71, B64). Le format la laisse ouverte : elle serait une branche de plus de `effectiveEffect`, sur
les effets qu'elle viserait. §5.1.

**A8 — Le nom affiché d'une intention ne s'écrit pas dans la donnée : il se lit sur ses effets, par une seule règle,
`IntentKind`, où les seuils 6, 12 et 20 sont écrits une fois** *(T, filtre 1 : B62)*. Le nom d'une attaque suit sa
valeur **après** l'échelle — l'attaque de 12 de l'Orc, « Attaque Lourde » telle qu'écrite, passe le seuil de 20 dès que
l'échelle d'apparition la multiplie par 1,7 : un nom écrit dans le fichier ne la suivrait pas, et le jeu changerait. Les seuils sont aujourd'hui écrits **quatre** fois, non trois
(§2.1) : `model_extensions.dart:89-107`, `intent_pips.dart:64-80`, `enemy_sheet_view.dart:97-106` et la légende du
tutoriel (`tutorial_enemy_intents_widget.dart:41-70`, en texte et en icônes recopiées). Les quatre lisent désormais
`IntentKind`. Une intention qui porterait son propre nom (la « Morsure » de l'Araignée) est une question de la vague 4
(§7). §6.2.

**A9 — La Puissance d'une intention écrit sa durée, `"duration": 99`** *(T, filtre 5)*. Un seul langage, donc une
seule valeur par défaut : celle des cartes, un tour (`strategies.dart:258`). La Puissance d'aujourd'hui dure 99 tours
(`turn_phase_manager.dart:229`), le seuil que la fiche lit comme « tout le combat » (`status_readout.dart:57`, B34).
L'écrire dans le fichier garde la règle visible ; un test de données verrouille les 99 de l'Orc (§10).

**A10 — Un ennemi sans intention est refusé au chargement ; le tirage au hasard de `rollIntent` disparaît** *(T,
filtre 4)*. Quand `intents` est absent ou vide, `rollIntent` tire aujourd'hui une attaque à 60 %, une Défense de 5 à
10 à 25 %, une Puissance de 2 à 15 % (`combat_controller.dart:467-484`) : du contenu écrit en Dart, qu'aucun ennemi
livré n'atteint — les quatre ont leurs intentions. Il part ; `EnemyData.fromJson` exige au moins une intention.
`EnemyData.intents` devient une `List<EnemyIntent>` **non nulle** (aujourd'hui `List<EnemyIntent>?`,
`enemy_data.dart:15`), `const []` par défaut au constructeur pour les registres des tests ; `rollIntent` laisse alors
l'ennemi sans intention : il ne fait rien, comme un ennemi qui attend. Les `?.` et `!` qui la lisent deviennent
inutiles et partent avec elle (`combat_controller.dart:464-466`, `enemy_instance.dart:106`, `tutorial_engine.dart:320`,
`test/unit/combat_controller_test.dart:840`, `test/tutorial/tutorial_fixtures_test.dart:114-115`).

**A11 — La séquence des actions ennemies est un itérable paresseux du contrôleur, relu après chaque action** *(T,
filtres 5 puis 8)*. `CombatController.enemyActions()` rend les actions de la phase dans l'ordre où elles se jouent ;
le rendu anime chacune, puis la fait résoudre. Le générateur relit l'état à chaque pas — un héros mort arrête la
phase, un ennemi parti ne joue pas — sans qu'aucun curseur n'entre dans `CombatState`. Le rendu ne décide plus rien :
ni l'ordre, ni l'arrêt, ni l'animation. §5.3.

**A12 — L'animation d'une action se lit sur ses effets, par une fonction pure du modèle, `EnemyActionCue.of`** *(T,
filtre 5)*. Le rendu choisit aujourd'hui l'élan sur `intent.type` (`heros_draft_game.dart:769-774`) : la règle passe
au modèle, et se teste. Un effet `damage` donne l'élan et le bruitage d'attaque ; sinon de l'Armure, l'icône de
défense ; sinon, celle du renfort ; un ennemi gelé, ses secousses. C'est écrit sur le modèle de la règle du héros
(`game_screen.dart:356-361`), qui s'élance, lui, sur le type de sa carte (`:356-357`) et que ce lot ne touche pas.

**A13 — Le modèle reste dans `lib/models/enemy_intent.dart`** *(T, filtre 7)*. `EnemyIntent` y vit aujourd'hui et y
gagne `EnemyEffect`, `EnemyEffectTarget` et `IntentKind`. Le déplacer sous `lib/models/data/` toucherait les
imports de 26 fichiers de `lib/` et de `test/` (`grep -rl "enemy_intent.dart" lib test`) pour rien que le joueur voie.

**A14 — L'éditeur lit la table de A4 : le type, la cible et le statut d'un effet d'intention sont des listes
fermées** *(T, filtre 5)*. Un seul prédicat dit ce qu'un ennemi porte ; l'éditeur ne propose que lui, comme il lit
`SignatureData.playableTypes` pour une signature (`entity_descriptor.dart:316`). §8.

**A15 — L'ancien format est refusé au chargement, par un message qui le nomme** *(T, filtre 5)*. Une intention qui
porte encore `type` ou `value` à sa racine fait échouer le chargement — « format d'avant `0.6.3` : écrire
`effects` ». Aujourd'hui, un type d'intention inconnu devient en silence une attaque (`enemy_intent.dart:11-14`) ; le
chargeur du dépôt ne laisse rien se perdre en silence.

**A16 — `_enemyRipostePhase` devient `_playEnemyPhase`** *(T, filtre 5)*. Le nom (`heros_draft_game.dart:734`) date
d'avant B71 ; la riposte désigne désormais un mécanisme du héros attaqué (#20), et la vague 4 la construira sur ce
chemin même.

**A17 — Un seul plan, quatre tâches et la vérification** *(T, filtre 7)*. §11.

### 1.3. Les questions laissées ouvertes

- **L'échelle des doses d'un statut ou d'une charge posés par un ennemi** : réservée au propriétaire par la fiche
  (point 2) — sa première réponse est la riposte (B71, vague 4), le reste se traite au cadrage de la difficulté
  (B64). Le lot ne la tranche pas ; le format la laisse ouverte (A7).
- **Aucune question neuve de classe P** : rien de ce que le joueur lit ne change (§6), et chaque refus neuf du
  chargement porte sur des données qu'aucun fichier livré n'écrit.
- **Aucune question de classe D.**

---

## 2. Périmètre

**Dans le lot** : le format d'une intention et de ses effets ; la table de ce qu'un ennemi porte et les refus du
chargement ; la migration des quatre `enemy.json` ; l'échelle d'apparition sur les effets ; l'interprète côté ennemi
et ses trois stratégies ; la séquence de la phase ennemie dans le contrôleur, et le rendu qui la joue ; les lecteurs
d'une intention — pastilles, nom, infobulle, fiche, tutoriel — sur `IntentKind` ; l'éditeur de contenu.

| Hors du lot | Où |
|:---|:---|
| La pose d'un statut ou d'une charge sur le héros, le vol de vie, le larcin, l'esquive, les traits, la riposte (#5 à #9, #20) ; le prix d'un effet (#2) ; la demi-place (#3) | Vague 4 |
| Une intention à plusieurs effets, sa phrase, son nom ; le « +1 » (B56) | Vague 4, puis la première intention à trois effets |
| Plusieurs coups (#4), l'invocation et l'aura (#11, #12), le perce-armure (#14), le choix d'intention (#16) | Vague 5 |
| Les phases (#15, P-09) ; viser un allié (#13) ; le soin de soi (#10) ; les dégâts différés (#18) | Vagues 6, 8, 9 |
| L'échelle des doses posées par un ennemi | Le propriétaire (A7) |
| Tout ennemi neuf, tout sprite, tout équilibrage | — |
| Les cadres, les fonds, le placement de la vague 2 | — |
| L'instrument de mesure des combats tirés, proposé à l'audit (cadrage §2) | Non décidé ; pas dans la fiche |
| Le chemin des cartes du héros | Inchangé (§5.2) |

### 2.1. L'état mesuré

Les pièges de la fiche, relevés le 23/11 sans exécution, re-mesurés le 27/11 :

| Prémisse de la fiche | Mesure | Où |
|:---|:---|:---|
| Le tour ennemi est orchestré dans le rendu | **Vrai** : `_enemyRipostePhase` enchaîne la chaîne du Feu, les statuts, puis chaque ennemi de `enemyCards`, arrête sur un héros mort, choisit l'élan sur `intent.type`. Les tests reconstituent le début de phase à la main (`test/unit/enemy_phase_helper.dart:7-11`) et ne jouent pas la suite | `heros_draft_game.dart:734-786`, `:752-781`, `:769-774` |
| La cible se lit sur la carte, pas sur l'effet | **Vrai, et plus précis** : seuls `damage` et `apply_status` lisent la cible de la carte ; `armor`, `heal`, `gain_mana`, `draw` vont toujours au héros | `strategies.dart:42-47`, `:243`, `:151-227` |
| Les couches pures sont déjà symétriques | **Vrai pour les dégâts, les charges et les gains**. **Faux pour la Puissance** : celle du héros s'ajoute par coup dans la stratégie, orientée par le type de la carte ; celle d'un ennemi est déjà dans la valeur de son intention, par le multiplicateur d'apparition. `DamagePipeline` n'ajoute aucune Puissance, au contraire de l'étape 1 de [`_rules/03-3`](../../../.obsidian_vault/_rules/03-3-pipeline-de-degats-centralise.md), périmée sur ce point | `damage_pipeline.dart:19-26` ; `strategies.dart:54-56` ; `enemy_instance.dart:33-51` |
| L'API d'intention se lit dans une quinzaine de fichiers de `lib/` et autant de tests | **20 fichiers de `lib/` et 21 de `test/`** nomment l'API, par la commande ci-dessous sans ses deux derniers motifs ; dans `lib/`, **16 la lisent**, dont **15 changent** (`debug_actions.dart:248` n'appelle que `rollIntent`, inchangé) ; les 4 autres n'y touchent que par un nom (§2.2) | commande ci-dessous |
| Les paliers 6, 12 et 20, écrits trois fois | **Quatre** : la légende du tutoriel recopie les seuils en texte (« < 6 », « 6–11 »…) et les icônes et couleurs des pastilles | `tutorial_enemy_intents_widget.dart:41-70` |
| `status_readout.dart` lit une intention (fiche, « À lire ») | **Faux** : il ne lit que les statuts | `grep -n -i intent lib/game/systems/status_readout.dart` (vide) |
| Trois intentions d'aujourd'hui, attaque, Armure, Puissance | **L'Armure n'est portée par aucun ennemi livré** : elle n'existe que dans le tirage au hasard de `rollIntent`, qu'aucun ennemi n'atteint (A10), et dans les tests. Migrent : l'attaque (Slime, Gobelin, Squelette, Orc) et la Puissance (Orc) | `assets/data/enemies/*/enemy.json` ; `combat_controller.dart:467-484` |

Et ce que la re-mesure ajoute :

| Sujet | Mesure | Où |
|:---|:---|:---|
| Un type d'intention inconnu | Devient en silence une attaque | `enemy_intent.dart:11-14` |
| `EnemyCard.currentIntent` | Aucun lecteur, déjà aujourd'hui ; `effectiveIntent` et `skipsAction` n'ont que la boucle de la phase | `enemy_card.dart:41-43` ; `heros_draft_game.dart:758`, `:766` |
| La sauvegarde | Ne contient aucune intention : `SaveService` écrit la run, le deck et l'inventaire, jamais en combat. `CombatState.toJson` et `EnemyInstance.toJson` existent sans lecteur de persistance | `save_service.dart:65-67` ; `combat_state.dart:153-156` ; `enemy_instance.dart:94-112` |
| Le crit d'un ennemi | Tiré par `Random()` dans le pipeline, sans graine : un test le fixe par la chance de l'attaquant, 0 ou 100 | `damage_pipeline.dart:37-44` |
| Un test qui dépend du tirage de A10 | `encounter_system_test.dart:391` attend une intention sur un ennemi construit sans liste | `test/encounter_system_test.dart:17-45`, `:391` |
| Le garde du point de passage des gains | Parcourt tout `lib/` : les stratégies neuves passent par `StatGains.apply` | `test/unit/stat_gain_single_passage_test.dart:54-57` |
| Numéro d'ADR | Le dernier est ADR-123 : le suivant est **ADR-124** | `.obsidian_vault/_adr/` |

### 2.2. La surface de la migration

Mesurée par :

```sh
P="EnemyIntent|IntentType|effectiveIntent|currentIntent|intentStep|\.intents\b|intents:|rollIntent|resolveEnemyIntent|'intents'|\"intents\"|buffAnimation|EnemyData.fromJson|enemy.json"
grep -rlE "$P" lib | wc -l    # 21
grep -rlE "$P" test | wc -l   # 29
```

Les deux derniers motifs ajoutent à `lib/` `services/game_data_service.dart` (la source des ennemis, inchangée), et à
`test/` huit fichiers qui lisent ou écrivent un `enemy.json`.

| Fichiers de `lib/` | Rôle |
|:---|:---|
| `models/enemy_intent.dart`, `models/enemy_instance.dart`, `models/data/enemy_data.dart` | Le modèle, l'échelle, le chargement |
| `game/controllers/combat_controller.dart`, `game/controllers/combat/turn_phase_manager.dart` | Le cycle, la résolution, la séquence |
| `game/heros_draft_game.dart`, `game/components/entities/enemy_card.dart`, `ui/screens/game_screen.dart` | Le rendu de la phase et son câblage |
| `models/data/model_extensions.dart`, `ui/widgets/hud/intent_pips.dart`, `enemy_intents_panel.dart`, `enemy_sheet_view.dart` | Les lecteurs : nom, pastilles, infobulle, fiche |
| `tutorial/tutorial_engine.dart`, `tutorial/widgets/tutorial_enemy_intents_widget.dart` | Le tutoriel |
| `services/content_editor/entity_descriptor.dart` | L'éditeur |
| `game/services/debug_actions.dart` | Appelle `rollIntent` : inchangé |
| `services/game_data_service.dart` | La source des ennemis : inchangée |
| `game/components/entities/hero_card.dart`, `ui/widgets/hud/combat_side_panels.dart`, `ui/widgets/hud/status_effects_panel.dart`, `tutorial/tutorial_screen.dart` | Un nom seulement (le `buffAnimation` du héros, l'instanciation du panneau ou du widget, un commentaire) : inchangés |

Les 21 fichiers de `test/` : `encounter_system_test`, `tutorial/tutorial_fixtures_test`, et sous `test/unit/` :
`charge_symmetry_test`, `combat_controller_test`, `content_editor/entity_descriptor_test`,
`content_editor/entity_validator_test`, `content_editor/field_kind_test`, `debug_actions_test`, `effect_resolver_test`,
`enemy_intents_panel_texts_test`, `enemy_sheet_view_test`, `flame_image_prefix_test`,
`heros_draft_game_targeting_test`, `intent_pips_test`, `might_orientation_test`, `passive_triggers_test`,
`passives_berserker_test`, `passives_mage_test`, `tranche_3_cards_test` ; sous `test/widget/` :
`content_editor_screen_test`, `debug_drawer_test`. Presque tous ne font que **construire** une intention : ils passent
par un aide de test (§10), sans changer ce qu'ils vérifient.

Les huit fichiers que les motifs `EnemyData.fromJson|enemy.json` ajoutent :

| Fichier | Avec A10 |
|:---|:---|
| `test/unit/tier_frames_test.dart:29-38` | **Passe au rouge** : son rat (`{"maxHp":10,"baseDamage":1,"spritePath":"rat.png","tier":2}`) n'a pas d'`intents` et serait refusé avant que la faute « tier 2 » ne se calcule, sur les seuls ennemis chargés (`game_data_service.dart:248-253`). Il reçoit une intention au nouveau format |
| `test/unit/audio/audio_source_models_test.dart:47-54` | **Passe au rouge** : `EnemyData.fromJson` sans `intents`. Il reçoit une intention au nouveau format |
| `test/unit/content_editor/entity_writer_test.dart` | Écrit le gabarit du descripteur, qui suit le format (§8) |
| `test/unit/audio/audio_catalogue_test.dart`, `content_editor/known_values_test.dart`, `entity_id_convention_test.dart`, `game_data_loader_injection_test.dart`, `real_bundle_load_test.dart` | Lisent un chemin, un `sfx`, un compte de fichiers, ou les données livrées : inchangés |

`baseDamage`, que lisent aussi `encounter_system.dart:207` et `combat_debug_logger.dart:117`, ne change pas (§5.1).

---

## 3. Où vit chaque chose

| Élément | Couche | Fichier | Pourquoi |
|:---|:---|:---|:---|
| `EnemyIntent`, `EnemyEffect`, `EnemyEffectTarget`, la table `castable`, `IntentKind` | Modèle | `lib/models/enemy_intent.dart` | A13 ; pur, sans l10n |
| `EnemyData.intents`, ses refus | Données | `lib/models/data/enemy_data.dart` | 1:1 avec `enemy.json` |
| `effectiveEffect`, `effectiveIntent` | Modèle | `lib/models/enemy_instance.dart` | A7 |
| `EnemyAction`, `EnemyActionCue` | Modèle | `lib/models/enemy_action.dart` *(nouveau)* | A12 ; lu par le contrôleur et par Flame |
| L'interprète et son contexte | Service | `lib/game/services/enemy_effects/enemy_effect_resolver.dart` *(nouveau)* | A1 |
| Les stratégies et leur registre | Service | `lib/game/services/enemy_effects/enemy_effect_strategies.dart` *(nouveau)* | A1 ; table constante, comme `passive_strategies.dart` |
| La résolution d'une intention, la séquence | Contrôleur | `turn_phase_manager.dart` (`resolveEnemyIntent`, `enemyActions`), `combat_controller.dart` (délégations, `rollIntent`) | A11 |
| Le rendu de la phase | Flame | `heros_draft_game.dart` (`_playEnemyPhase`), `enemy_card.dart` (`buffAnimation`) | Il anime, ne décide pas |
| Le nom et la phrase d'une intention | Flutter / l10n | `model_extensions.dart` (`IntentKindLabels`), `enemy_intents_panel.dart`, `enemy_sheet_view.dart` | A8 |
| Les pastilles | Flutter | `intent_pips.dart` | B6 |
| La légende du tutoriel | Flutter | `tutorial_enemy_intents_widget.dart` | A8 |
| L'onglet Ennemi | Outil | `entity_descriptor.dart` | A14 |

**Aucun champ neuf** sur `EntityStats`, `CombatState` ni `RunState`. **Aucune clé ARB ne change** : les seize clés
d'intention gardent leurs textes (§6). Le dossier neuf `lib/game/services/enemy_effects/` se tient à côté de
`lib/game/services/effects/`, qui ne bouge pas.

---

## 4. Données

### 4.1. Le fichier d'un ennemi

`assets/data/enemies/orc/enemy.json` :

```json
{
  "id": "orc",
  "name_en": "Furious Orc",
  "name_fr": "Orc Furieux",
  "maxHp": 50,
  "baseDamage": 8,
  "spritePath": "assets/data/enemies/orc/sprite.png",
  "tier": 3,
  "xp": 100,
  "critChance": 15,
  "gold": 25,
  "intents": [
    { "effects": [{ "type": "damage", "value": 8, "target": "hero" }] },
    { "effects": [{ "type": "apply_status", "statusId": "might", "value": 2, "duration": 99, "target": "self" }] },
    { "effects": [{ "type": "damage", "value": 12, "target": "hero" }] }
  ]
}
```

`intents` est exigée, non vide (A10) : le cycle, dans l'ordre. Une intention est un objet (A2) dont la seule clé, en
`0.6.3`, est `effects` : une liste d'**un** effet (A5). Hors des intentions, le fichier ne change pas.

### 4.2. Un effet d'ennemi

```dart
/// Vers qui part un effet d'ennemi, vu de son lanceur (A3).
enum EnemyEffectTarget { hero, self }

/// Un effet d'ennemi : un effet de carte, intact, et sa cible.
@immutable
class EnemyEffect {
  final CardEffect effect;
  final EnemyEffectTarget target;

  const EnemyEffect(this.effect, this.target);

  /// Refuse une clé hors de `type`, `value`, `statusId`, `duration`,
  /// `target` (A6) ; `target` absente ou inconnue ; ce que [castable] ne
  /// porte pas (A4). Passe le reste à `CardEffect.fromJson`.
  factory EnemyEffect.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();

  /// Cet effet à la valeur [value] : `CardEffect.copyWithValue`, cible gardée.
  EnemyEffect withValue(int value);

  /// Ce qu'un ennemi sait porter : la seule déclaration, lue par le
  /// chargement, l'éditeur et le test d'intégrité (A4).
  static const List<CastableEffect> castable = [
    CastableEffect('damage', EnemyEffectTarget.hero),
    CastableEffect('armor', EnemyEffectTarget.self),
    CastableEffect('apply_status', EnemyEffectTarget.self, statusIds: {'might'}),
  ];
}

/// Une ligne de [EnemyEffect.castable] : un type, sa cible et, pour un
/// statut, les ids admis.
class CastableEffect {
  final String type;
  final EnemyEffectTarget target;
  final Set<String>? statusIds;
  const CastableEffect(this.type, this.target, {this.statusIds});
}

/// Une intention : ses effets, dans l'ordre où ils se résolvent.
@immutable
class EnemyIntent {
  final List<EnemyEffect> effects;
  const EnemyIntent(this.effects);

  /// Refuse `effects` absente, vide ou de plus d'un effet (A5), et les clés
  /// `type` ou `value` à la racine, l'ancien format (A15).
  factory EnemyIntent.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();

  /// L'effet qui nomme l'intention et dit sa phrase : le premier (§6.2).
  EnemyEffect get lead => effects.first;
}
```

`CardEffect.fromJson` lève déjà sur ses propres fautes (`card_data.dart:173-215`) ; `EnemyEffect.fromJson` ajoute les
siennes, et `EnemyData.fromJson` les laisse remonter : le chargeur les accumule avec les autres, et l'éditeur les voit
par le `construct` du descripteur (§8).

### 4.3. Les refus du chargement

| Écrit dans `enemy.json` | Refusé parce que |
|:---|:---|
| `intents` absente ou vide | Un ennemi sans intention ne fait rien (A10) |
| Une intention sans `effects`, ou `effects` vide | Une intention qui ne fait rien |
| Une intention de deux effets ou plus | La phrase d'une intention à plusieurs effets n'existe pas encore (A5) |
| `type` ou `value` à la racine d'une intention | L'ancien format (A15) |
| Un effet sans `target`, ou une cible inconnue | La cible n'est jamais devinée (A3) |
| `draw`, `gain_mana` | Un ennemi n'a ni main ni Mana |
| `heal`, `apply_status` vers le héros, un statut autre que `might`, une charge, `damage` sur soi, `armor` vers le héros | Hors de la table (A4) : aucune vague ne l'a construit |
| `hits`, `mightRatio`, `scaleWith`, toute autre clé | A6 |

Le message nomme l'ennemi, l'intention (son indice), l'effet et la table : « `orc`, intention 1 : `draw` vers `hero`
n'est pas un effet d'ennemi — admis : `damage` → `hero`, `armor` → `self`, `apply_status` (`might`) → `self` ».

### 4.4. La migration des quatre ennemis

| Ennemi | Aujourd'hui | En `0.6.3` |
|:---|:---|:---|
| `slime` | `[attack 4]` | `[{damage 4 → hero}]` |
| `gobelin` | `[attack 5]` | `[{damage 5 → hero}]` |
| `squelette` | `[attack 8, attack 10]` | `[{damage 8 → hero}, {damage 10 → hero}]` |
| `orc` | `[attack 8, buff 2, attack 12]` | `[{damage 8 → hero}, {apply_status might 2, 99 tours → self}, {damage 12 → hero}]` |

`id`, `maxHp`, `baseDamage`, `tier`, `xp`, `critChance`, `gold`, `spritePath` ne changent pas. Aucun dossier ne
s'ajoute : `pubspec.yaml` ne bouge pas, et `dart run tool/sync_assets.dart --check` le confirme. La preuve que la
phase ennemie ne change pas : le filet de §10, écrit avant la bascule.

### 4.5. Ce qui disparaît

`IntentType` et son extension `IntentTypeExtension` (`model_extensions.dart:89-107`), remplacée par
`IntentKindLabels` ; `EnemyIntent.type` et `.value` ; le tirage au hasard de `rollIntent`
(`combat_controller.dart:467-484`) ; `EnemyCard.currentIntent`, `.effectiveIntent` et `.skipsAction`
(`enemy_card.dart:41-43`), sans lecteur une fois la séquence au contrôleur ; le `switch` de `resolveEnemyIntent`
(`turn_phase_manager.dart:198-238`).

---

## 5. Le moteur

### 5.1. L'échelle d'apparition

`baseDamage` reste un champ de l'ennemi, avec ses trois rôles d'aujourd'hui : il sème la Puissance de l'instance à
l'apparition, `might = round(baseDamage × multiplicateur de dégâts)` (`combat_controller.dart:202`) ; il est le
dénominateur du multiplicateur d'apparition ; il entre dans le prix d'un ennemi (`encounter_system.dart:207`).

```dart
/// La valeur jouée et affichée de [effect] : sur un `damage`, l'échelle
/// d'apparition et la Puissance de combat ; tout autre effet tel qu'écrit
/// (A7). La riposte s'en servira hors des intentions (§7).
EnemyEffect effectiveEffect(EnemyEffect effect);

/// L'intention courante, chaque effet à sa valeur effective.
EnemyIntent? get effectiveIntent;
```

Pour un effet `damage` de valeur `v`, avec `M = stats.might` et `M' = stats.effectiveMight` — la formule de
`enemy_instance.dart:36-44`, recopiée sans changement, arrondi de Dart compris :

```
multiplicateur = baseDamage > 0 ? M / baseDamage : 1
valeur         = max(M', round(v × multiplicateur) + (M' − M))
```

Elle porte sur **la valeur d'un coup** : `hits` vaut toujours 1 en `0.6.3` (A6). `armor` et `apply_status` gardent
leur valeur écrite, comme aujourd'hui la Défense et le Buff (`turn_phase_manager.dart:215`, `:228`). Le Gel garde sa
règle : un ennemi gelé montre ses pastilles barrées (`enemy_sheet_view.dart:73`), `effectiveIntent` n'en sait rien.

### 5.2. La résolution symétrique

**Le lanceur.** Un effet d'ennemi part d'un ennemi, nommé par son id, vers une cible vue de lui : le héros, ou
lui-même. Un effet de carte part du héros vers la cible de sa carte, par `EffectResolver`, inchangé (A1). Les deux
n'ont en commun que le langage — les clés de `CardEffect` — et les couches pures qu'ils appellent.

```dart
// lib/game/services/enemy_effects/enemy_effect_resolver.dart

/// Ce qu'une stratégie d'ennemi reçoit : son lanceur et les deux
/// contrôleurs, relus à chaque effet.
class EnemyCast {
  final String casterId;
  final CombatController combat;
  final RunController run;
  final ChargeCatalog charges;
  const EnemyCast(this.casterId, {required this.combat, required this.run, required this.charges});

  /// Le lanceur tel qu'il est maintenant ; `null` s'il a quitté le plateau.
  EnemyInstance? get caster;
}

abstract final class EnemyEffectResolver {
  /// Résout [effects], déjà à leur valeur effective, du lanceur vers leurs
  /// cibles, dans l'ordre, jusqu'au dernier. Rien si le lanceur est absent.
  /// Appelable hors de la phase ennemie : la riposte en aura besoin (§7).
  static void resolve(EnemyCast cast, List<EnemyEffect> effects);
}

// lib/game/services/enemy_effects/enemy_effect_strategies.dart
abstract class EnemyEffectStrategy {
  const EnemyEffectStrategy();
  void resolve(EnemyCast cast, EnemyEffect effect);
}

const Map<String, EnemyEffectStrategy> enemyEffectStrategies = {
  'damage': StrikeHeroStrategy(),
  'armor': GainArmorStrategy(),
  'apply_status': ApplyStatusStrategy(),
};
```

**Les trois stratégies refont, à l'opération près, les trois branches d'aujourd'hui** (`turn_phase_manager.dart:198-238`) :

| Stratégie | Ce qu'elle fait | Couches appelées |
|:---|:---|:---|
| `StrikeHeroStrategy` | Le pipeline, le lanceur attaquant et le héros défenseur, avec le catalogue des charges ; note le coup sur le héros ; inflige | `DamagePipeline.calculate`, `ChargeRules.noteHit`, `RunController.updateHeroStats`, `RunController.takeDamage` |
| `GainArmorStrategy` | L'Armure du lanceur, étiquetée `GainSource.enemyIntent`, sans règle de classe | `StatGains.apply(…, const [])`, `CombatController.updateEnemy` |
| `ApplyStatusStrategy` | Le statut sur le lanceur, à sa durée, au nom de la donnée de l'ennemi | `EffectResolver.createStatus(statusId, value, duration, sourceId: StatusSource.enemy(data.id))`, `EntityStats.addStatus`, `CombatController.updateEnemy` |

`EffectResolver.createStatus` (`effect_resolver.dart:24-99`) fabrique pour `might` le statut que
`turn_phase_manager.dart:224-233` écrit en ligne aujourd'hui — même id, même nom, même type, même valeur, même
durée, même source : deux Puissances de l'Orc fusionnent toujours en une entrée (`status_effect.dart:105-106`). La
stratégie l'appelle, sans le changer. Chaque stratégie lit la cible de l'effet ; en `0.6.3`, une seule cible est
admise par type, et la table l'a vérifié au chargement.

**`resolveEnemyIntent`** garde son nom, sa signature et son ordre : un ennemi absent, rien ; gelé, il dépense son gel
(`ChargeRules.consumeSkip`) et ne résout rien ; sans intention, rien ; sinon
`EnemyEffectResolver.resolve(cast, enemy.effectiveIntent!.effects)`.

**Ce que le chemin du héros garde à l'identique — sans un octet de diff.** Plutôt qu'une liste de fichiers
interdits, toujours incomplète, la règle est une **liste fermée de fichiers permis** : sous `lib/`, ne changent que
les 15 fichiers de §2.2 qui changent, et les trois fichiers neufs de §3 (`lib/models/enemy_action.dart`,
`lib/game/services/enemy_effects/enemy_effect_resolver.dart`, `enemy_effect_strategies.dart`). Tout le reste de
`lib/` est donc intact, et avec lui le chemin des cartes : entre autres `effect_resolver.dart` et `effects/` — les six
stratégies, la Puissance par coup, l'éclaboussure, la perforation, le vol de vie —, `damage_pipeline.dart`,
`proportional_status.dart`, `power_rules.dart` (`damageBonusFor` et `statusBonusFor`, `:17`, `:27`, lus par
`strategies.dart:55` et `effect_resolver.dart:202`), `cost_rules.dart`, `charge_rules.dart`, `stat_gains.dart`,
`trait_system.dart`, `passives/`, `signature_evolution_rules.dart`, `combat/status_effect_processor.dart`,
`card_data.dart`, `charge_data.dart`, `effective_card.dart`, `card_instance.dart` (`EffectiveCard.withRunes`,
`:34-35`), `entity_stats.dart`, `status_effect.dart`, `charge_track.dart`, `might_target.dart`,
`signature_instance.dart`, `run_controller.dart`, `run/`, `deck_controller.dart`. Les reliques, les passifs, l'écho et
*Transfusion* y passent : ils ne changent pas non plus.

**Dans les quatre fichiers permis qui portent aussi le chemin du héros**, la part du héros ne bouge pas :

- `combat_controller.dart` : rien entre `:229` et `:356` (`applyPlayerCardPlay`, `playSignature`,
  `_afterCardPlayed`) ; seuls changent ses imports (`:1-21` — `dart:math` devient inutile, `Random` n'étant lu qu'en
  `:468`, dans le tirage qui part ; la délégation `enemyActions()` en demande un), `rollIntent` (`:458-486`) et les
  délégations de la séquence ;
- `turn_phase_manager.dart` : rien entre `:31` et `:178` (l'ouverture du combat et du tour du joueur, la fermeture
  de phase, la chaîne du Feu, les statuts, la fin de phase) ; seuls changent ses imports, `resolveEnemyIntent`
  (`:180-239`) et `enemyActions`, ajoutée après ;
- `game_screen.dart` : rien dans `onPlayCard` (`:343-374`), dont l'élan du héros (`:356-361`), ni dans
  `_playSignature` (`:470-491`) ; seul s'ajoute le rappel `onEnemyActions`, à côté de `:375-386` ;
- `heros_draft_game.dart` : seuls changent l'import `:27`, les rappels (`:143-152`, le constructeur `:195-218`),
  l'appel `:731` et `_enemyRipostePhase` (`:734-786`).

Le contrôle : §10.

### 5.3. La séquence du tour ennemi

```dart
// lib/models/enemy_action.dart

/// Ce que le rendu montre d'une action ennemie (A12).
enum EnemyActionCue {
  strike, guard, empower, frozen;

  /// `frozen` pour un ennemi gelé ; sinon `strike` si l'intention porte un
  /// `damage`, `guard` si elle porte de l'Armure, `empower` sinon ; `null`
  /// sans intention ni gel : l'ennemi n'agit pas.
  static EnemyActionCue? of(EnemyInstance enemy);
}

class EnemyAction {
  final String enemyId;
  final EnemyActionCue cue;
  const EnemyAction(this.enemyId, this.cue);
}

// TurnPhaseManager, délégué par CombatController
/// Les actions de la phase, dans l'ordre du plateau au premier pas ;
/// chaque pas relit l'état : rien après la fin du combat ou la mort du
/// héros, rien pour un ennemi parti, ni pour un ennemi entré après le
/// premier pas (une invocation, un ajout du menu de debug). Le consommateur
/// résout chaque action par [resolveEnemyIntent] avant de demander la
/// suivante.
Iterable<EnemyAction> enemyActions() sync* { … }
```

L'ordre est celui de `CombatState.enemies` au premier pas, après les statuts : c'est l'ordre de `enemyCards` que
parcourt le rendu aujourd'hui, copié après les statuts (`heros_draft_game.dart:748-752`). Un renfort tiré de la
réserve par le nettoyage des statuts (`combat_controller.dart:418-426`) est donc déjà sur le plateau au premier pas,
et **agit, comme aujourd'hui** (`test/encounter_system_test.dart:373-391`) — `StateSyncSystem` ajoute les cartes dans l'ordre de
l'état et retire tout de suite celles des morts hors d'une animation de carte, ce qu'est la phase ennemie
(`state_sync_system.dart:105-130`). L'arrêt est `_isCombatOver` (`turn_phase_manager.dart:28-29`), qui couvre la mort
du héros que le rendu teste aujourd'hui (`heros_draft_game.dart:754`).

**Le rendu** (`_playEnemyPhase`, A16) garde son ouverture — la chaîne du Feu, les statuts, leurs délais
(`heros_draft_game.dart:734-750`) — puis joue la séquence :

| Indice | Le rendu fait | Puis |
|:---|:---|:---|
| `frozen` | `frozenTurnAnimation()`, délai des secousses | `onResolveEnemyIntent(id)`, délai d'après résolution |
| `strike` | Le bruitage `enemyAttack` de l'ennemi, `dashAnimation()`, délai de l'élan | idem |
| `guard`, `empower` | `buffAnimation(cue)` — l'icône `defend`, ou `buff` —, délai de l'élan | idem |

Une carte introuvable — pas encore synchronisée — n'anime rien, et l'action se résout quand même. Les délais sont
ceux d'aujourd'hui. La séquence finie, le délai de fin de tour puis `onEndEnemyTurn`, inchangés
(`heros_draft_game.dart:783-785`). `HerosDraftGame` reçoit `onEnemyActions`, un `Iterable<EnemyAction> Function()`, que `GameScreen`
câble sur `combatProvider.notifier`, comme les autres rappels de la phase (`game_screen.dart:375-386`).

`test/unit/enemy_phase_helper.dart` gagne `runEnemyPhase(combat)` : le début de phase d'aujourd'hui, puis chaque
action de `enemyActions()` résolue. Les tests jouent ainsi la phase entière, dans l'ordre même que le jeu.

### 5.4. Le cycle

Inchangé : `rollIntent` pose `intents[intentStep]` et avance le pas modulo la longueur, à l'entrée sur le plateau et
à la fin de chaque phase ennemie (`combat_controller.dart:151`, `:423`, `turn_phase_manager.dart:167-169`). Seul le
tirage au hasard part (A10).

---

## 6. Ce que le joueur lit

**Rien ne change pour le joueur** : chaque texte, icône et couleur se calcule désormais sur les effets, et rend ce
qu'il rend aujourd'hui. Aucune clé ARB n'est touchée.

### 6.1. Les pastilles — une par effet (B6)

`IntentPips.of(intent, skipped:, l10n:)` garde sa signature et rend **une pastille par effet, dans l'ordre des
effets** ; sans intention, la pastille d'attente. Pour un effet :

| Effet | Icône, couleur | Valeur |
|:---|:---|:---|
| `damage` | Le palier de `IntentKind` sur sa valeur effective : `bolt` orange sous 6, `flash_on` de 6 à 11, `whatshot` de 12 à 19, `gavel` dès 20 — les couleurs de `intent_pips.dart:66-74` | `8` |
| `armor` → soi | `shield`, bleu `0xFF448AFF` | `+6` |
| `apply_status` `might` → soi | `trending_up`, violet `0xFFE040FB` (**B31**) | `+2` |

La valeur passe par `EnemyIntentsPanel.compactValue(EnemyEffect effect)` — aujourd'hui sur l'intention
(`enemy_intents_panel.dart:28-31`), lue par `intent_pips.dart:55` et par
`test/unit/enemy_intents_panel_texts_test.dart:47-54` : la valeur nue d'un `damage`, signée pour tout autre effet.

Barrée et grisée pour un ennemi gelé (B10), comme aujourd'hui. Le « +1 » n'est pas construit (**B56**) : la liste
garde l'ordre des effets, sur lequel sa règle se posera.

### 6.2. Le nom — `IntentKind`

```dart
enum IntentKind {
  quickAttack, attack, heavyAttack, devastatingAttack, defend, buff;

  /// Les seuils des paliers d'attaque : écrits ici, et nulle part ailleurs.
  static const List<int> attackThresholds = [6, 12, 20];

  /// Le palier d'une attaque de [damage].
  static IntentKind ofDamage(int damage);

  /// Le genre d'un effet, à sa valeur effective : `damage` → son palier,
  /// `armor` → `defend`, `apply_status` `might` → `buff`.
  static IntentKind of(EnemyEffect effect);
}
```

Le nom d'une intention est celui de son premier effet (`EnemyIntent.lead`) : en `0.6.3`, le seul. `IntentKindLabels`,
dans `model_extensions.dart`, rend le libellé avec sa valeur — « Attaque Lourde : 15 », « Défense : +6 », « Buff
Puissance : +2 » — et sans elle pour la fiche ; les clés `intentDevastatingAttack` à `intentBuff` et
`intentNameDevastatingAttack` à `intentNameBuff` ne changent pas.

### 6.3. L'infobulle (B10)

Une seule par intention, sur toute la rangée, comme aujourd'hui (`enemy_intents_panel.dart:256-303`) : le libellé de
l'intention, puis sa phrase. `EnemyIntentsPanel.explanation` choisit la phrase sur le genre de son premier effet et
lui passe sa valeur : `intentAttackExplanation`, `intentDefendExplanation`, `intentBuffExplanation`, inchangées ; un
ennemi gelé, `intentSkipped` ; sans intention, `intentWaitingExplanation`. Le liseré prend la couleur de la première
pastille. Le libellé passe dans une fonction pure, `EnemyIntentsPanel.label(l10n, intent)`, extraite de la ligne
`:257-259` dès la première tâche, pour que le filet le couvre (§10).

### 6.4. La fiche (B13)

`EnemySheetView.of` garde sa signature : `intentName` par `IntentKindLabels`, sans valeur ; `intentSentence` par le
genre du premier effet — `sheetIntentAttack`, `sheetIntentDefend`, `sheetIntentBuff` —, `intentSkipped` pour un
ennemi gelé, `sheetIntentWaiting` sans intention (`enemy_sheet_view.dart:74-85`). Une phrase.

### 6.5. Le tutoriel

L'étape des intentions garde ses quatre ennemis d'entraînement (4, 8, 15, 22), construits en une intention d'un effet
`damage` (`tutorial_enemy_intents_widget.dart:77-89`) ; sa légende lit ses bornes dans `IntentKind.attackThresholds` et
ses icônes et couleurs dans `IntentPips`, au lieu de les recopier (`:41-70`) : elle écrit toujours « < 6 », « 6–11 »,
« 12–19 », « ≥ 20 ». L'ennemi du tutoriel prend la première intention de sa donnée (`tutorial_engine.dart:320`) : le
Slime, son attaque de 4.

---

## 7. Ce que le format suppose des suites

Les mécanismes #2 à #20, hors #3, #17 et #19, du [catalogue](../../chantiers/chantier_bestiaire/catalogue_mecanismes.md), P-09, P-14 et P-44 lot 2
s'écriront dans ce format. **Rien de ce tableau n'est construit.** Ce qu'il attend des vagues suivantes — la
borne de A5 portée à deux, des lignes de `castable`, une branche d'`ApplyStatusStrategy`, un contexte de résolution
(#6, #8), une clé de nom — sont des **extensions prévues par le format**, et non une « reprise du format des
intentions » au sens de la fiche de la vague 4 (`vague_4_tier_1.md:99`). **La demi-place (#3), l'ouverture d'un tier
(#17) et le tier boss (#19)** sont hors du format des intentions : il n'en suppose rien. Il dit, pour la vague qui le construira, ce que le
format tient, et ce qui se reprendra si une réponse du propriétaire va autrement.

| Suite | Comment elle s'écrit | Ce qui tient | Ce qui se reprend |
|:---|:---|:---|:---|
| **#5** Poser un statut ou une charge (vague 4) | `apply_status` vers `hero`, l'id du statut ou de la charge : une ligne de plus dans `castable`, une branche de `ApplyStatusStrategy` (`addStatus`, ou `ChargeRules.pose` sur le héros pour une charge du catalogue) | Le format, la cible, la table | Chaque nouvelle ligne de `castable` exige son genre dans `IntentKind` et ses lecteurs (visuel, valeur de pastille, phrase de l'infobulle, phrase de la fiche), gardés par le test de parcours de `castable` ; **la dose** est au propriétaire (A7) |
| Une intention à deux effets (B53, vague 4) | Deux éléments dans `effects`, résolus dans l'ordre | L'interprète, les pastilles | La borne de A5 passe à deux ; **la phrase et le nom** sont les questions de la vague 4 — ici, le premier effet nomme l'intention |
| Un nom propre d'intention (« Morsure ») | Une clé bilingue facultative sur l'objet intention (A2) | L'objet | `IntentKind` cède son nom à la donnée quand elle en porte un |
| **#6** Vol de vie (Corbeau) | Une clé sur l'effet `damage`, ou un effet `heal` → `self` qui lit le coup qui précède | L'ordre des effets | **« Portés aux PV »** (B53) demande que l'interprète garde, d'un effet au suivant, le résultat du coup : un contexte de résolution, à construire |
| **#7** Larcin (Gobelin) | Un effet `steal_gold` → `hero` | Le format | L'interprète gagne l'inventaire dans `EnemyCast` |
| **#8** Esquive, **#9** Traits | Hors des intentions : une liste `traits` de l'ennemi ; l'esquive prend place dans `DamagePipeline` (B4) | — | **« Un coup esquivé ne pose ni charge ni statut »** : le même contexte de résolution que #6 ; la vague 4 touche le pipeline, partagé avec le héros |
| **#20** Riposte (B71) | Un trait qui porte une chance et une liste d'`EnemyEffect`, résolue par `EnemyEffectResolver` **pendant le tour du héros**, le lanceur étant l'ennemi attaqué ; ses valeurs par `effectiveEffect` | L'interprète, appelable hors de la phase ; `effectiveEffect`, hors des intentions | Son branchement entre dans le chemin des cartes du héros (fiche de la vague 4, « Pièges ») ; jet par coup ou par carte, déclencheur : ses questions P |
| **#4** Plusieurs coups (vague 5) | `hits` sur un `damage` d'ennemi, que A6 refuse aujourd'hui | — | L'échelle de §5.1 s'applique par coup ; le plancher `max(M', …)` par coup est à revoir avec ses valeurs |
| **#10** Se renforcer ; le soin de soi (vague 9) | `armor` → `self` existe ; `heal` → `self`, une ligne de la table | Le format | — |
| **#11** Invocation (vague 5) | Un effet `summon`, l'id d'un ennemi du bestiaire ; l'intention entière est l'action du tour (B23) | L'objet intention, le cycle | **« Annoncée un tour avant »** (cadrage §2) : si elle s'annonce comme toute intention, rien ne change — `rollIntent` la tire et le panneau la montre ; « un rat invoqué n'agit qu'au tour suivant » : `enemyActions` ne fait déjà pas agir un ennemi entré après le premier pas de la phase — un renfort tiré par les statuts, avant ce pas, agit comme aujourd'hui |
| **#12** Aura, lien de meute | Hors des intentions : un trait | — | — |
| **#13** Viser un allié (vague 8) | `target: ally` | L'énumération s'étend | **Quel allié** : une règle à écrire avec le Chaman |
| **#14** Perce-armure | Une clé sur `damage`, ou un effet qui détruit l'Armure | Le format | — |
| **#15** Phases, **P-09** | Une liste d'intentions par phase, sous un seuil de PV, à côté de `intents` | L'objet intention ; `rollIntent`, seul point du tirage | **Ce qu'une phase annonce** (cadrage §2) : ici, l'intention tirée à la fin de la phase ennemie reste celle qui se joue, même si un seuil passe pendant le tour du héros ; si le propriétaire veut qu'elle change aussitôt, le tirage se refait au passage du seuil |
| **#16** Choix d'intention (vague 5, B70) | Un poids ou une condition par intention (A2) | L'objet, `rollIntent` | **Ce qu'une intention tirée au hasard annonce** : ici, l'intention tirée, pas la liste ; si le propriétaire veut montrer les possibles, le panneau se reprend |
| **#18** Dégâts différés, la marque | `apply_status` → `hero` d'un statut neuf, ou d'une charge à rupture | Le format (#5) | **La forme de la marque** (cadrage §2) : statut ou charge, c'est le même effet ; la résolution différée est à construire |
| **#2** Prix d'un effet (vague 4) | `encounter_system` lit les effets des intentions de l'ennemi | Les effets sont lisibles sur `EnemyData.intents` | La règle de B58 : « un effet » à définir parmi les types |
| **P-14** Affixes d'élite | Une liste d'`EnemyEffect` ajoutée aux intentions d'une instance à son apparition, ou un trait | Le format | La phrase et les pastilles de plusieurs effets (vague 4) ; le « +1 » (B56) |
| **P-44 lot 2** Épines, étourdissement, malédictions | Les épines, une riposte sûre en dégâts ; l'étourdissement, une charge `skipAction` comme le Gel ; une malédiction, un effet qui pose une carte dans le deck du héros | L'interprète, la table | Une malédiction demande le deck dans `EnemyCast` |
| Le « +1 » (B56) | — | L'ordre des pastilles | Sa lecture (cadrage §2), à la première intention à trois effets |

**Une supposition commune** : un effet d'ennemi se résout jusqu'au dernier de sa liste, même si l'un d'eux tue le
héros, comme une carte payée se résout jusqu'au bout (`effect_resolver.dart:128-131`) ; c'est la séquence (§5.3) qui
arrête la phase avant l'ennemi suivant. Une riposte qui tuerait le héros au milieu de sa carte posera la question de
la suite de son tour : elle est déjà dans les questions de la vague 4.

---

## 8. L'éditeur de contenu

L'onglet Ennemi (`entity_descriptor.dart:668-693`) :

| Élément | `0.6.3` |
|:---|:---|
| `requiredKeys` | `maxHp`, `baseDamage`, **`intents`** (A10) |
| `enumKeys` | `intents[].effects[].type` : les types de `EnemyEffect.castable` ; `intents[].effects[].target` : `hero`, `self` ; `intents[].effects[].statusId` : les statuts de la table — la clé `intents[].type` part |
| `construct` | `EnemyData.fromJson`, qui refuse ce que la table ne porte pas (§4.3) : l'éditeur voit la faute avant d'écrire |
| Gabarit | `"intents": [ { "effects": [ { "type": "damage", "value": 5, "target": "hero" } ] } ]` |

Les motifs à deux niveaux de liste sont déjà lus par l'éditeur (`evolutions[].deltas[].type`,
`entity_descriptor.dart:321`). Un effet `armor` ou la Puissance s'ajoute au formulaire ; un `draw` y est refusé, par
la liste fermée puis par `construct`. L'éditeur écrit donc le nouveau format, et lui seul.

---

## 9. La sauvegarde

**La sauvegarde ne contient aucune intention** : `SaveService` écrit la run, le deck et l'inventaire, jamais en combat
(`save_service.dart:65-67`). `EnemyInstance.toJson` et `CombatState.toJson`, qui écrivent une intention et le cycle
d'un ennemi, n'ont aucun lecteur de persistance : ils suivent le format neuf, `EnemyIntent.toJson`, sans plus.

---

## 10. Tests

**Sous [ADR-113](../../../.obsidian_vault/_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) et D77** : les
calculs, les données, les contrôleurs ; aucun test d'écran, aucun widget test neuf. Base : 2051 (journal du chantier),
re-mesurée au début du plan.

**Le filet se tisse avant la bascule.** Le premier test du plan s'écrit sur le code d'aujourd'hui, ses valeurs
attendues en littéraux mesurés à `725421fb`, et **ne change plus** : il ne lit que des données livrées et des API dont
la signature survit à la bascule.

| Sujet | Fichier | Ce qu'il verrouille |
|:---|:---|:---|
| **Le filet de la phase ennemie** | `test/unit/enemy_phase_characterization_test.dart` *(nouveau, tâche 1)* | Sur les vraies données (`loadGameDataRegistry(rootBundle)`), pour chacun des quatre ennemis, apparu par `CombatController.scaledEnemy` en combat normal (niveau 1, acte 1), en élite (niveau 6, acte 7) et en boss (niveau 8, acte 10), à une chance de critique forcée à 0 puis à 100 : **deux cycles entiers**, `rollIntent` → `resolveEnemyIntent` → `endEnemyTurn`. À chaque tour : les PV et l'Armure du héros, l'Armure de l'ennemi, sa `effectiveMight`, ses entrées `might` (valeur, durée, source). Variantes : le héros à 5 d'Armure, à 2 Vulnérable, à 2 points de Foudre ; l'ennemi à 1 Faiblesse ; l'ennemi gelé, qui ne fait rien et dépense son gel. **Le filet ne couvre pas la Défense** : aucun ennemi livré n'en porte, et sa colonne d'Armure d'ennemi vaut toujours 0 ; avant la bascule, la Défense n'est gardée que par `combat_controller_test.dart:150-201`. Ses assertions d'effet restent mot pour mot : PV −5 (`:183-186`), `armure` 0 puis 6 (`:194`, `:200`) ; celles sur le type (`:175-176`, `:192-193`) se réécrivent sur `lead` (ligne « Le cycle ») |
| **Le filet de ce que le joueur lit** | même fichier | À chaque tour de ces cycles, en français et en anglais : les pastilles (`IntentPips.of` : nombre, icône, couleur, valeur), le libellé (`EnemyIntentsPanel.label`, extrait en tâche 1, §6.3), la phrase de l'infobulle (`EnemyIntentsPanel.explanation`), le nom et la phrase de la fiche (`EnemySheetView.of`) |
| **Le format** | `test/unit/enemy_intent_test.dart` *(nouveau)* | Chaque refus de §4.3, le message nommant l'ennemi et l'effet ; l'ancien format nommé ; l'aller-retour `toJson` ; `EnemyData.fromJson` sans `intents` refusé |
| **Les quatre ennemis livrés** | même fichier | Leurs intentions telles que §4.4, la Puissance de l'Orc à 99 tours (A9) |
| **L'échelle** | `test/unit/effect_resolver_test.dart:119-281` | Les tests de `effectiveIntent` réécrits sur des effets, **mêmes valeurs attendues** (8 → 10 → 15, 14, 10, 18, 20, 25, 29, et 10 sous le Gel, `:279`) ; en plus : une Armure et une Puissance gardent leur valeur écrite sous un multiplicateur de 2,25 |
| **`IntentKind` et les pastilles** | `test/unit/intent_pips_test.dart` | Les seuils (5/6, 11/12, 19/20) et les quatre paliers, inchangés ; la Défense en bouclier bleu, la Puissance en flèche violette (B31) ; **une intention de deux effets, construite dans le test, rend deux pastilles dans l'ordre de ses effets** (B6) |
| **Les textes** | `enemy_intents_panel_texts_test.dart`, `enemy_sheet_view_test.dart` | Leurs chaînes attendues ne changent pas ; seules leurs constructions passent par l'aide de test |
| **L'interprète** | `test/unit/enemy_effect_resolver_test.dart` *(nouveau)* | `damage` : le pipeline contre le héros — Vulnérable, Foudre notée, Faiblesse de l'ennemi, critique forcé ; `armor` : `StatGains`, étiquette `enemyIntent` ; `apply_status` : la Puissance au nom de la donnée, deux qui fusionnent ; deux effets résolus dans l'ordre ; un lanceur absent, rien ; **chaque ligne de `castable` a sa stratégie, et chaque stratégie sa ligne** |
| **La séquence** | `test/unit/enemy_phase_sequence_test.dart` *(nouveau)* | L'ordre du plateau ; l'indice de chaque genre (`strike`, `guard`, `empower`) ; un ennemi gelé rend `frozen`, et sa résolution dépense le gel ; un ennemi sans intention ne rend rien ; le héros tué par le premier, plus rien ; un ennemi entré pendant la phase n'agit pas ; `runEnemyPhase` joue la phase entière |
| **Le cycle** | `test/unit/combat_controller_test.dart:150-226` | Attaque, Défense, Buff, réécrits sur des effets, mêmes attendus ; `rollIntent` sans intention laisse l'ennemi sans intention (A10) |
| Le tirage retiré | `test/encounter_system_test.dart:17-45` | Les trois ennemis construits reçoivent une intention : `:391` attend toujours qu'un renfort entre avec la sienne |
| Les ennemis chargés sans intention | `test/unit/tier_frames_test.dart:29-38`, `test/unit/audio/audio_source_models_test.dart:47-54` | Chacun reçoit une intention au nouveau format : le premier attend toujours la faute « tier 2 », le second le `sfx` de l'ennemi (§2.2) |
| **L'éditeur** | `test/unit/content_editor/entity_descriptor_test.dart:490`, `entity_validator_test.dart:879-881`, `field_kind_test.dart:53`, `test/widget/content_editor_screen_test.dart:714` | Les motifs `intents[].effects[]` ; le type `fly` refusé sur son nouveau chemin ; un `draw` refusé ; le gabarit construit ; le test d'écran existant reçoit le nouveau format, sans test neuf |
| Les gardes | `stat_gain_single_passage_test.dart`, `real_bundle_load_test.dart`, `tutorial/tutorial_fixtures_test.dart:112-115` | Aucune addition en ligne dans les stratégies neuves ; les quatre ennemis se chargent ; le Slime a une intention |

**L'aide de test.** `test/unit/intent_fixtures.dart` *(nouveau)* : `attackIntent(int)`, `guardIntent(int)`,
`mightIntent(int)` construisent une intention d'un effet. Les fichiers de §2.2 qui construisent une intention — 32
constructions dans 13 fichiers — y passent ; les autres suivent le format (une liste `intents` d'`EnemyData`, le
rappel `onEnemyActions`). **Seules les lignes qui construisent une intention ou un ennemi changent.**

**La preuve que le chemin du héros ne bouge pas** :

1. **La liste fermée** (§5.2) : `git diff --name-only 725421fb -- lib` ne nomme que les 15 fichiers de §2.2 qui
   changent et les trois fichiers neufs de §3 ;
2. **La part du héros des quatre fichiers permis qui la portent** (§5.2) : dans
   `git diff -U0 725421fb -- lib/game/controllers/combat_controller.dart`, aucun bloc ne touche `:229-356` — seuls ses
   imports (`:1-21`), `rollIntent` (`:458-486`) et les délégations ; dans
   `git diff -U0 725421fb -- lib/game/controllers/combat/turn_phase_manager.dart`, aucun bloc ne touche `:31-178` —
   seuls les imports, `resolveEnemyIntent` et `enemyActions` ; dans `lib/ui/screens/game_screen.dart`, aucun bloc ne
   touche `:343-374` ni `:470-491` ; dans `lib/game/heros_draft_game.dart`, aucun bloc hors de `:27`, `:143-152`,
   `:195-218`, `:731` et `:734-786` ;
3. **Les tests** : sur **tout** `git diff 725421fb -- test`, et non sur un échantillon, aucune assertion du chemin du
   héros ne change — un `expect` sur les PV, l'Armure, le Mana, la Puissance, les statuts ou les charges que pose une
   carte ou une signature, ou sur la main et les piles. Des 17 fichiers qui jouent une carte
   (`grep -rln "resolveCard\|applyPlayerCardPlay\|playSignature" test`), les 9 hors de §2.2 — `card_costs`,
   `combat_signature`, `displayed_effect_value`, `hand_size_bound`, `multi_hit`, `rune_resolution`, `scale_with`,
   `stat_gains_characterization`, `tranche_2_cards` — ont un diff vide. Dans les 8 autres — `charge_symmetry`,
   `combat_controller`, `effect_resolver`, `might_orientation`, `passive_triggers`, `passives_berserker`,
   `passives_mage`, `tranche_3_cards` —, ne changent que les constructions et les tests d'intention que nomme ce §10,
   ce que le vérificateur relit ligne à ligne.

### 10.1. Ce qui s'atteint en jeu, et comment

| Élément | Comment l'atteindre |
|:---|:---|
| L'attaque du Slime et du Gobelin | Tout combat de l'acte 1 |
| Les deux attaques du Squelette | Onglet Run : acte 6, puis un combat |
| Le cycle de l'Orc, sa Puissance | Onglet Run : acte 11, puis un combat |
| Les paliers par l'échelle | Une élite ou le boss de l'acte |
| Un ennemi gelé | Onglet Combat : trois « +1 Gel » sur un ennemi |
| **Une intention d'Armure** | **Pas en jeu** : aucun ennemi livré n'en porte (§2.1). Le filet ne la couvre pas ; `combat_controller_test.dart:150-201`, ses assertions d'effet mot pour mot (`:194`, `:200`), puis le test de l'interprète et celui de la séquence la gardent ; l'éditeur l'écrit |
| **Une intention de deux effets** | **Pas en jeu** : refusée au chargement (A5). Le test des pastilles et celui de l'interprète |

### 10.2. Les tests manuels

Le fichier de tests manuels de la vague (`bestiaire-vague-3`) les reprend :

| # | Ce que fait le propriétaire | Ce qu'il doit voir |
|:---:|:---|:---|
| M1 | Un combat de l'acte 1 ; survole les pastilles, touche un ennemi | Les pastilles, l'infobulle et la fiche comme en `0.6.2` : « Attaque Rapide : 4 », « À son tour, Slime attaquera le héros pour 4 dégâts. » |
| M2 | Laisse frapper, sans Armure | Le héros perd ce que la pastille annonçait (hors critique) |
| M3 | Acte 11, un Orc sur un cycle entier | Attaque, puis la flèche violette « +2 » et « Buff Puissance : +2 », l'icône de renfort, la Puissance dans la languette de l'Orc ; puis une attaque qui la compte |
| M4 | Une élite, puis le boss | Les valeurs agrandies et leurs paliers, comme avant |
| M5 | Gèle un ennemi (Onglet Combat) | Ses pastilles grisées et barrées ; à son tour, les secousses, et il ne fait rien |
| M6 | Plusieurs ennemis ; une phase ennemie entière | Ils agissent de gauche à droite, chacun son élan, aux délais d'avant |
| M7 | Baisse les PV du héros (Onglet Run) et laisse le premier ennemi le tuer | La phase s'arrête : aucun autre ennemi n'agit |
| M8 | Le tutoriel, l'étape des intentions | Les quatre lignes et la légende comme avant |
| M9 | L'éditeur, onglet Ennemi : un nouvel ennemi ; ajoute une intention d'Armure ; essaie un effet `draw` | Le gabarit au nouveau format ; l'Armure s'écrit ; `draw` est refusé |

---

## 11. Le découpage

**Un seul plan, quatre tâches et une cinquième, la vérification finale.** L'invariant : **chaque tâche laisse un jeu
qui se lance et une suite verte, et le filet de la tâche 1 passe à chaque tâche sans être retouché.** Les pièces
neuves s'écrivent d'abord à côté de l'ancien modèle, testées seules ; la bascule les branche en une fois, sous le
filet ; la séquence se déplace ensuite sur un modèle définitif.

| # | Tâche | Dépend de | Contenu |
|:---:|:---|:---|:---|
| 1 | **Le filet** | — | `enemy_phase_characterization_test.dart`, valeurs mesurées sur le code d'aujourd'hui ; l'extraction de `EnemyIntentsPanel.label` (§6.3), sans changement de rendu |
| 2 | Les pièces neuves | — | `EnemyEffect`, `EnemyEffectTarget`, `CastableEffect`, `IntentKind` dans le modèle, à côté de l'ancien ; l'interprète, `EnemyCast`, les trois stratégies et leur registre ; leurs tests. Rien ne les appelle encore que leurs tests |
| 3 | **La bascule** — *tâche à risque* | 1, 2 | `EnemyIntent` sur ses effets ; `EnemyData` et ses refus ; les quatre fichiers ; `effectiveEffect` ; `resolveEnemyIntent` sur l'interprète ; `rollIntent` sans tirage ; les lecteurs — pastilles, nom, infobulle, fiche, tutoriel et sa légende — sur `IntentKind` ; l'onglet Ennemi ; `IntentType` part — le rendu, qui le nomme encore (`heros_draft_game.dart:769`, `:773` ; `enemy_card.dart:453-455`), choisit provisoirement l'élan sur `IntentKind.of(intent.lead)` et `buffAnimation(IntentKind)`, que la tâche 4 remplace par l'indice ; l'aide de test et les fichiers de test de §2.2. Le filet passe, inchangé |
| 4 | La séquence du tour ennemi | 3 | `EnemyAction` et `EnemyActionCue` — sa règle lit les effets de l'intention courante, qui n'existent qu'après la bascule —, `enemyActions()` et ses délégations ; `onEnemyActions` dans `HerosDraftGame` et `GameScreen` ; `_playEnemyPhase` ; `buffAnimation` sur l'indice ; les getters d'`EnemyCard` partent ; `runEnemyPhase` ; le test de la séquence |

**Pourquoi la tâche 3 est à risque** : elle change la donnée et le chemin de la phase ennemie en même temps que les
lecteurs, et c'est là qu'un écart de valeur ou de texte se glisserait. Le filet de la tâche 1 la garde, et la preuve
du chemin du héros (§10) se contrôle à sa sortie, puis à la vérification finale.

---

## 12. Documentation et livraison

| Quoi | Où, par qui |
|:---|:---|
| **ADR-124 « le langage des intentions »**, qui **complète [ADR-061](../../../.obsidian_vault/_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md)** : l'intention en liste d'effets, la cible par effet (A3), la table de ce qu'un ennemi porte (A4), l'interprète côté ennemi et son registre à côté de celui des cartes (A1), l'échelle par effet (A7), `IntentKind` (A8), la séquence au contrôleur (A11, A12). **Complète [ADR-121](../../../.obsidian_vault/_adr/ADR-121-l-interface-des-ennemis-en-combat.md)** sur ses « Conséquences » : les pastilles par effet et les seuils réunis, que la vague de B1 devait fixer | `memory-bank-sync` |
| Fiches : [`_rules/02-5`](../../../.obsidian_vault/_rules/02-5-bestiaire.md) (la colonne des intentions) ; [`_rules/03-3`](../../../.obsidian_vault/_rules/03-3-pipeline-de-degats-centralise.md) (l'intention effective, et l'étape 1, fausse sur la Puissance, §2.1) ; [`_patterns/03-4`](../../../.obsidian_vault/_patterns/03-4-effectresolver-resolution-d-effets-de-cartes.md) (l'interprète d'ennemi, à côté). Et celles que la re-mesure trouve en plus : `_patterns/02-2` (`resolveEnemyIntent`, le tirage retiré), `_patterns/04-00` §4.3 et `_patterns/07-00` (`_enemyRipostePhase` devenu `_playEnemyPhase`, la séquence du contrôleur), `_patterns/08-00` (la ligne `IntentType`), `_patterns/19-00` (l'onglet Ennemi), `_rules/03-11` (le critique d'un ennemi, « case 'attack' ») et `_rules/09-1` (la place du moment `enemyAttack`) | `memory-bank-sync` |
| `docs/ROADMAP.md` : la ligne **P-05** ; les mentions d'`onHitEffect` que B1 remplace — le schéma (`ROADMAP.md:63`), P-14 (`:311`), P-15 (`:314`) — et la ligne du Gantt (`:807`) | `memory-bank-sync`, à la fin de la vague — hors de cette spec |
| `CLAUDE.md` : « `lib/game/services/` (incl. `effects/`) » gagne `enemy_effects/` | Le plan le met à jour |
| La note de version | Écrite à la fin, par `patch-notes-writer` — hors de cette spec |

**Ce que le joueur voit en `0.6.3`** : rien de neuf. Les ennemis frappent, se renforcent et s'annoncent comme en
`0.6.2`. La vague prépare le terrain du tier 1.

**Ce que le vérificateur contrôle** :

- le chemin du héros : les trois contrôles de §10 ;
- aucun texte ne change : `git diff 725421fb -- lib/l10n` ne rend rien ;
- plus aucun lecteur de l'ancien modèle : `git grep -n -e IntentType -e _enemyRipostePhase -- lib test` ne rend
  rien ;
- les seuils écrits une fois : `git grep -n -E '>= ?(6|12|20)\b' -- lib/ui/widgets/hud lib/models/data/model_extensions.dart lib/tutorial`
  ne rend rien d'une intention ;
- aucun test d'écran neuf : `git diff 725421fb -- test | grep -c '^+.*testWidgets(' || true` affiche `0` ;
- sous `assets/data`, seuls les quatre `enemies/*/enemy.json` et la note de version changent ;
  `dart run tool/sync_assets.dart --check` passe ;
- `dart analyze` propre ; `flutter test` vert.

---

## Pour le Review Focus du plan

- **Le filet d'abord, et figé** : la tâche 1 mesure ses littéraux sur le code d'aujourd'hui, puis aucune tâche ne le
  retouche. Un écart à la tâche 3 est un écart de jeu, pas un test à corriger.
- **Le critique** : la chance de l'ennemi forcée à 0 ou à 100 rend le jet de `DamagePipeline` déterministe
  (`damage_pipeline.dart:39-40`) ; aucune graine n'est à injecter, et le pipeline ne bouge pas.
- **L'arrondi de l'échelle** : la formule de §5.1 se recopie, `round()` de Dart compris ; le filet couvre une élite et
  un boss, où le multiplicateur n'est pas entier.
- **`createStatus` pour la Puissance** : la stratégie produit le statut qu'écrit `turn_phase_manager.dart:224-233`,
  nom français compris ; le test de fusion de deux Puissances le garde.
- **Les constructions d'intention** : 32 dans 13 fichiers de `test/` (`grep -rn "EnemyIntent(type" test`), et en
  `lib/` celles du tutoriel (`tutorial_enemy_intents_widget.dart:87`) et de l'échelle (`enemy_instance.dart:45`) —
  celles du tirage partent (A10) ; l'aide de test pour les tests, une construction explicite en `lib/` ; aucun
  constructeur de commodité dans `lib/` qui ne servirait qu'aux tests.
- **Le générateur** : `enemyActions()` relit l'état entre deux pas ; le rendu attend entre l'animation et la
  résolution ; un `GameScreen` reconstruit pendant la phase ne doit pas relancer la séquence.
- **`flame_image_prefix_test.dart:27` et `heros_draft_game_targeting_test.dart:92`** construisent `HerosDraftGame` :
  ils reçoivent `onEnemyActions`.
- **`build/unit_test_assets`** ne se purge pas : un `enemy.json` resté à l'ancien format y ferait échouer le chargement
  réel des tests ; vider le dossier si besoin.
- **Le formulaire de l'éditeur à deux niveaux de liste** (`intents[].effects[]`) : un effet s'ajoute, se retire, son
  type se choisit dans la liste fermée — à relire au test manuel M9, sans test d'écran neuf.
