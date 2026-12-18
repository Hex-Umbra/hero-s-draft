# Vague 6 — `0.6.6` — le tier 3 : fichier de lot

> Fichier de lot de la [fiche de la vague 6](../vague_6_tier_3.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S6, S7.** Écrit le 05/12 sur `feat/v0.6.6-bestiaire-tier-3` (`061f935e`). Décisions acquises : le [cadrage](../../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, B185 à B198 ; maquettes sur la [page des questions](../../../presentations/2026-12-05_vague_6_questions_p/index.html). Hors du lot : la liste « Ne pas absorber » de la fiche.
>
> **Deux parties.** Partie 1, les mécanismes : les phases et leur lecture, le choix d'intention du Nécromancien, le perce-armure du Chevalier, les outils. Partie 2, les ennemis : les sept du tier 3 en données, leurs sprites exportés de `art_src/sprites/<famille>/tier_3/`, l'Orc repris, leurs textes. **Ce fichier porte les décisions et les tâches des deux parties** ; celles de la partie 2, en §5 bis, écrites après l'implémentation de la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que des données, des images et leurs textes.* Chaque clé qu'elle écrit est, à la fin de la partie 1, lue par le jeu, refusée hors format au chargement, éditable et testée sur des registres de test ; et les dix-sept ennemis livrés jouent comme avant (le filet de la vague 3 ne bouge pas). Une faute de la partie 2 est alors une faute de données, qu'un test de chargement nomme.

---

## 1. L'intention

À partir de l'acte 11, sept ennemis de tier 3. Deux changent quand ils faiblissent : une encoche marque sur leur barre le seuil de 50 %, la fiche dit ce qui vient ; au passage, « 💢 Rage ! » ou « 👁️ Éveil ! », une icône sous la barre, et la Gargouille se dresse. L'intention annoncée se joue toujours ; la liste nouvelle commence à l'annonce suivante (B189). Le Nécromancien relève un Squelette à la fois, le Chevalier frappe au travers de l'armure. Rien ne change chez les dix-sept ennemis d'aujourd'hui.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5, « D1 à D76 » lu « B1 à B198 »). P : la décision B reprise.

### 2.1. Partie 1 — les phases

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Où s'écrivent les phases | T | La racine `intents` reste la première phase ; une clé neuve `phases`, liste ordonnée, porte les suivantes ; sans `phases`, l'ennemi est celui d'aujourd'hui — aucun des dix-sept fichiers ne migre | 7, 8 |
| A2 | Ce que porte une phase | T | `below` (le seuil), `intents` (format inchangé), `icon` (un émoji), trois paires bilingues — `name_fr`/`name_en` (« la rage », avant le passage), `state_fr`/`state_en` (« En rage », après), `shout_fr`/`shout_en` (« Rage ! », le texte flottant) — et, ensemble ou pas du tout, `spritePath`/`shadowPath` — l'article et l'accord (« l'éveil », « Éveillée ») ne se déduisent pas | 4 (B188) |
| A3 | Le seuil | T | `below`, entier de 1 à 99, en % des PV max de l'instance, strictement décroissant d'une phase à la suivante ; il tombe quand `PV × 100 < below × PV max` : à 50 % pile, rien — B188 et B193 disent « sous », et le pourcentage suit l'acte et l'élite | 1 (B188, B193) |
| A4 | Une fois ou plusieurs | T | Un indice de phase sur l'instance, qui n'avance que vers le bas et ne recule jamais, même si les PV remontent ; deux seuils franchis d'un coup mènent à la plus profonde — la fiche dit « une seule fois », un soin d'allié (tier 4) ne doit pas faire osciller l'ennemi | 1 (fiche, point 1), 8 |
| A5 | Où le passage se décide | T | En un seul point : toute écriture de l'état par `CombatController` passe par un réglage pur des phases (`PhaseRules`, neuf, `lib/game/systems/`), posé dans le setter de `state`, surchargé ; si la surcharge s'avère impossible, l'implémenteur rend la décision (README §6.5) — l'état a plusieurs écrivains (`combat_controller.dart:39`, `:285`, `:537`, `:550`), un oubli laisserait l'ennemi dans l'ancienne phase | 5 |
| A6 | L'intention annoncée au passage | P | `currentIntent` ne change pas ; seul le pas revient à 0 sur la liste neuve. Le tirage reste en fin de phase ennemie (`turn_phase_manager.dart:175-194`) et `resolveEnemyIntent` résout l'intention montrée (`:212`) | **B189**, B171 |
| A7 | Le coup mortel qui franchit le seuil | P | Pas de passage : seul un ennemi aux PV > 0 change de phase. Une carte écrit l'ennemi coup par coup (`effects/strategies.dart:45`, `updateEnemyStats` `:148`), l'éclaboussure comprise, et le Feu vague par vague (`turn_phase_manager.dart:100`) : un premier coup peut faire passer, un second tuer ; l'état garde le passage, l'écran ne le montre pas (A14) | **B195** |
| A8 | Le passage en phase ennemie (Feu, Poison) | T | Même règle, même point : l'intention annoncée se joue, la liste neuve sert au tirage de `endEnemyTurn` — B189 vaut pour tout franchissement | 1 (B189), 4 |
| A9 | Une liste de phase tirée ou sous condition (fiche, point 2) | T | Oui : le mode se déduit **par liste** (racine et phases) par les règles d'ADR-130, et `rollIntent` lit mode et liste de la phase courante ; aucun ennemi de la vague ne s'en sert, le chargement l'admet, les tests le gardent — un boss tirera sans format neuf | 4, 7 |
| A10 | Les lecteurs de `data.intents` | T | Le tirage et la règle de fiche lisent la liste courante ; `summonSpec`, `carriesEffect`, `resolveSummons` et les parcours de tests lisent toutes les listes ; tous les `summon` nomment le même invoqué et le même `max` — sinon une invocation de phase échappe à l'empreinte et au prix | 5 |
| A11 | Le prix d'un ennemi à phases | P | Une phase compte comme un effet : +6, une fois (`carriesEffect`) | **B193** |
| A12 | Le sprite d'une phase | T | Chemin écrit dans la phase ; absent, celui de la phase d'avant. Le registre le précharge et le mesure (`game_data_registry.dart:95-108`), le contrôle des sprites l'inclut — `metricsOf` lève sur un sprite non mesuré (`heros_draft_game.dart:265-269`) | 5 |
| A13 | Le sprite à l'écran | T | `EnemyCard` remplace sur place créature, ombre et métriques, pieds fixes, puis l'arc se replace (B104, B184) ; les métriques, `final` et lues au constructeur (`combat_entity.dart:36-60`), deviennent remplaçables — recréer le composant perdrait survol, fiche et animations | 5, 8 |
| A14 | Quand le passage se montre | T | Dans `EnemyCard._applyInstance` (`enemy_card.dart:320`), par la différence d'indice, comme le butin (`:337`) : avec l'impact, après l'animation qui retient l'état (`:276`), et sur un état appliqué vivant seulement (PV > 0) : pendant l'animation, seul le dernier état attend (`:280`), un passage puis une mort arriveraient ensemble — il se lit comme l'effet du coup, et B195 tient | 6, 1 (B195) |
| A15 | L'encoche | P | Deux traits courts et une pointe à la fraction du seuil, sur `CombatHealthBar` (plateau) et `SheetHealthBar` (fiche) ; les fractions par un calcul pur (`PhaseRules`) | **B188** |
| A16 | L'encoche après le passage | P | Elle disparaît : seuls les seuils devant sont marqués | **B194** |
| A17 | Le passage à l'écran | P | Le cri (`shout`, précédé de l'icône), en orange `#FF6E40` (255, 110, 64), celui du Brise-armure, pour les deux cris (`RAGE_C`, `maquettes_tier3.py:43`) ; l'icône dans la ligne des statuts ; le sprite de la phase s'il en a un | **B188** |
| A18 | L'icône de phase dans la ligne | P | Après les traits, avant les altérations, sans valeur, comptée dans les trois, jamais sous « +N » ; pas d'entrée de section dans la fiche | **B196** |
| A19 | La fiche d'un ennemi à phases | P | Sous la phrase de l'intention (et sa règle) : « Sous 50 % de ses PV, la rage : Massue 51, puis Frappe énorme 78. », puis dans la phase « 💢 En rage : … ». Options à la valeur effective, nommées ou au libellé de leur genre comme la règle de B180, jointes par « , puis » ; une liste d'une intention finit par « , à chaque tour » (maquette Q2 a) ; seule la phase suivante s'annonce | **B188**, B180 |
| A20 | La ligne d'une phase tirée ou sous condition | T | La phrase de règle de B180 de cette liste remplace l'énumération ; sans maquette, aucun ennemi ne s'en servant — le lecteur ne doit pas lever sur ce que le format admet | 7, 8 |
| A21 | Le nom des intentions | T | B180 tient : pastille, infobulle, titre et phrase au libellé du genre ; un nom pour les seules intentions qu'une règle cite, dont la ligne de phase de B188. Les maquettes de Q2 titrent « Massue » : approximations, le texte des décisions fait foi (cadrage, en-tête) — reclassée T par l'orchestrateur, l'autre option amendant B180 | 1 (B180, B188) |
| A22 | Ce que les boss en supposent | T | Supposé, non construit : un seuil de PV par phase, deux ou trois phases, un sprite et une liste par phase, tirée au besoin ; plus tard, par une clé de phase optionnelle, un effet au passage ou des traits de phase. Le Dragon juvénile : une phase, comme l'Ogre — aucun concept de boss (cadrage §2), le format ne ferme aucune porte | 7 |

### 2.2. Partie 1 — le Nécromancien, le perce-armure, les outils

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A23 | Le choix d'intention du Nécromancien | P | `can_summon` sur son invocation (`max` 1), puis Trait d'ombre 7 : la condition de l'alpha, sans code neuf (`combat_controller.dart:602-609`) | **B190**, B191 |
| A24 | Sa règle dans la fiche | P | « Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7. » : une clé ARB pour `max` 1, au nom singulier ; aujourd'hui elle se lirait « moins de un squelettes » (`app_fr.arb:396`) | **B190** |
| A25 | Le pluriel exigé de l'invoqué `can_summon` (`game_data_service.dart:288-294`) | T | La règle ne change pas ; la partie 2 donne ses pluriels au Squelette — aucun test ni règle d'ADR-130 ne bouge | 7, 8 |
| A26 | Un second Nécromancien | T | Admis, sans règle neuve : B21 ne borne que les chefs de meute, l'empreinte (`encounter_system.dart:193-201`) donne déjà ses deux places — le « borné » d'ADR-129 se clôt sans code | 1 (B21, B191), 7 |
| A27 | Ignorer l'armure | T | Une clé `pierce` sur un `damage` → `hero` seulement, de 1 à 100 %, que `StrikeHeroStrategy` passe au `takeDamage` du héros ; `EntityStats.takeDamage` ignore déjà une part de l'armure sans la consommer (`entity_stats.dart:233-245`) ; le Chevalier écrit 100 ; *Ferveur*, nourrie de l'armure qui absorbe, ne reçoit rien — ADR-129 §2 ne l'a pas construit, la rune `piercing` a la même mesure | 4, 5 |
| A28 | Le prix d'un coup perçant | P | Un effet : +6 (Chevalier 81,7 = 75,7 + 6, l'Armure ne payant rien) | **B193** |
| A29 | La lecture d'un coup perçant | P | Une pastille à icône propre — une flèche qui traverse un bouclier —, couleur du palier de son total, au libellé « Attaque perçante » (*Piercing Attack*, T : B198 ne le nomme pas, le modèle de `intentName*`) ; infobulle et fiche : « Attaquera le héros pour 11 dégâts, en ignorant son armure. » ; à l'impact, rien de neuf. L'icône (T) : aucune icône Material ne la donne, aucun outil de police n'est sur le poste ; un chemin pur (`PierceGlyph`, neuf, `lib/game/systems/`), dessiné comme `pierce_icon` de la maquette (`maquettes_lot.py:84-103` : contour de bouclier, flèche de gauche à droite), que peignent `Glyph` au plateau (`ornament_paint.dart:78`) et un `CustomPaint` dans la pastille (`intent_pip_chip.dart:35`) ; `IntentPip` le désigne par un champ neuf | **B197** |
| A30 | Le menu de debug | T | « Passer le seuil », par ennemi qui a une phase devant lui : les PV au plus haut entier sous le seuil — il vaut 0 quand `below × PV max ≤ 100` : le bouton n'apparaît que si au moins 1 PV tient sous le seuil —, par `setEnemyHp` (`debug_actions.dart:178-191`), donc par A5 — la fiche demande « forcer un seuil », le chemin existe | 4, 5 |
| A31 | L'éditeur de contenu | T | Les listes fermées valent sous `phases[].intents[]` comme sous `intents[]` (`entity_descriptor.dart:703-715`) ; le sprite de phase est un chemin écrit, sans emplacement d'import (ceux-ci sont à la racine, `:698-702`) ; le chargement vérifie tout — un import par phase élargirait l'éditeur | 5, 7 |
| A32 | Les anglais neufs de la partie 1 | P | Ceux de B198 | **B198** |

### 2.3. Partie 2 — les ennemis

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| B1 | La liste | P | L'Orc Furieux repris, la Squelette faucheuse, le Nécromancien novice, le Chevalier déchu, la Sorcière des marais, l'Ogre bourrin, la Gargouille animée ; tier 3 | **B185**, B186 |
| B2 | Les dossiers | T | `squelette_faucheuse`, `necromancien_novice`, `chevalier_dechu`, `sorciere_marais`, `ogre_bourrin`, `gargouille_animee` ; `orc` reste — la convention d'aujourd'hui (`loup_ombres`) | 5 |
| B3 | Les valeurs | P | Celles de B193, XP et or écrits dans chaque fichier. Ogre : Massue 10, Massue 10, Frappe énorme 16 ; phase sous 50 : Massue 13, Frappe énorme 20. Gargouille : Armure +12, Coup de pierre 9 ; phase sous 50 : Griffes 6 × 2 coups | **B193**, B130 |
| B4 | L'Orc | P | Données inchangées ; sprite réexporté de `art_src/sprites/orc/tier_3/` à `H8` (310 × 330), le jeu montrant encore celui de 290 px | **B192**, B114 |
| B5 | La Faucheuse | P | Un ennemi à part, qui croise le Squelette ; Fauche 10 + Faiblesse 1 (2 tours), puis Fauche 14 | **B187**, B193 |
| B6 | Le Nécromancien | P | Invocation `squelette`, `value` 1, `max` 1, sous `can_summon`, puis Trait d'ombre 7 nommé ; ni trait ni meute ; 2 places, prix 132 (130 XP, 31 or) par les règles d'aujourd'hui | **B190**, B191, B178 |
| B7 | Le Chevalier | P | Taille 9, Armure +12, Frappe perçante 11 (`pierce` 100) | **B193**, B169 |
| B8 | La Sorcière | P | Maléfice 6 + Poison 3 (3 tours), puis Maléfice 6 + Gel 2 | **B193** |
| B9 | Les noms d'intention | P | Massue et Frappe énorme (la rage), Griffes (l'éveil), Trait d'ombre ; les autres au libellé de leur genre | **B180** |
| B10 | Les phases écrites | P | Ogre : 💢, « la rage » · « En rage » · « Rage ! ». Gargouille : 👁️, « l'éveil » · « Éveillée » · « Éveil ! », sprite éveillé | **B188**, maquettes Q2 a |
| B11 | Les sprites | T | Par `art_src/tools/export_jeu.py`, depuis les `.aseprite` du tier 3, sans retouche, comme à la vague 5 ; la Gargouille : `sprite.png` (pierre) et `sprite_eveil.png`, chacun avec son ombre ; puis `dart run tool/sync_assets.dart` — la recette de la vague 5 | 5, 8 |
| B12 | Les textes | P | Chaque nom en `_fr` et `_en`, les anglais de B198 ; le Squelette reçoit « squelettes » · *skeletons* (A25) | **B198** |

## 3. Ce qui ne doit pas changer

Aucun de ces tests ne se réécrit ; seul le parcours des lecteurs s'étend aux listes de phase, sans perdre un cas.

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Les dix-sept ennemis livrés jouent et se lisent comme en `0.6.5` | `enemy_phase_characterization_test.dart`, le filet, pour les quatre ennemis qu'il trace (slime, gobelin, squelette, orc, `:38`) : aucun diff à la fin de la partie 1 ; les treize autres, `enemy_intent_test.dart` (ci-dessous) et la suite |
| Le cycle, le tirage et la condition | `combat_controller_test.dart` : « cycle inchange : le pas suivant, modulo », « pondere : frequences 2/3 et 1/3 sur 3000 tirages », « condition en fin de phase… », « la condition ne lit ni l armure ni les statuts du heros » |
| Une intention annoncée ne change plus (B171) | `combat_controller_test.dart` : « B171 : un invoque tue au tour du heros ne retire pas l intention… » |
| L'invocation | `summon_test.dart` : les « invariant 1 » à « invariant 5 » et « invariant 7 », « l invoque d une intention can_summon sans pluriel : faute du registre » |
| L'empreinte et le prix | `test/encounter_system_test.dart` : « empreinte : invocateur 2 places et 3 ennemis… », « prix : 55,2 propre, 78,5 avec ses deux invoques… » |
| Tout effet et toute intention livrée sont lus | `enemy_intent_test.dart` : « chaque ligne de castable est lue par tous les lecteurs », « chaque intention et chaque trait de chaque ennemi livre sont lus » |
| La règle de l'alpha | `enemy_sheet_view_test.dart` : « regle conditionnelle : Morsure 6 seul, Morsure 8 avec deux rats… » |
| Les traits en tête | `ornament_layout_test.dart` : « statusIcons : les traits d abord, toujours montres, jamais sous +N » |
| La rune Perforant, le Brise-armure | `rune_resolution_test.dart` : « Perforant 4 : toute l Armure ignoree, et gardee » ; `enemy_effect_resolver_test.dart` : « Brise-armure : retire min(N, armure), sans toucher PV ni Ferveur » |
| Le chargement, l'éditeur, les sprites | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` : « … chaque fichier livre se modifie a l identique » ; `referential_integrity_test.dart` : « chaque ennemi : sprite et ombre de meme taille… » |
| Le debug | `debug_actions_test.dart` : « setEnemyHp a 0 tue la cible… », « spawnEnemy ajoute l ennemi a l echelle de l acte, intention tiree » |

## 4. Les risques

1. **La tâche à risque de la fiche — l'intention annoncée n'est pas celle qui se résout.** Un passage qui relance le tirage au moment du coup ferait jouer la première de la rage au lieu de l'intention montrée ; un écrivain qui contourne A5 laisserait l'ennemi dans l'ancienne phase. → **Tâche 2**.
2. **Un lecteur reste sur `data.intents`** : la règle, le prix ou l'empreinte liraient la première liste pendant la rage ; suite verte, aucun ennemi livré n'ayant de phase. → **Tâches 1 et 4**, sur des registres de test à phases.
3. **Le sprite éveillé change les métriques** : barre, encoche, statuts, masque et contour se calent sur la créature ; un remplacement partiel laisse la barre à la hauteur de la pierre ou un masque périmé ; un ennemi agrandi par sa fiche peut recevoir le passage. Aucun test d'écran (ADR-113). → **Tâche 5**, revue.
4. **Le coup perçant passe par le mauvais chemin** : armure consommée, *Ferveur* nourrie, rune du héros touchée. → **Tâche 3**.
5. **L'éditeur réécrit mal un fichier à phases** : une clé perdue ou réordonnée. → **Tâche 6**.

## 5. Les tâches — partie 1

Tests écrits avant le code ; chaque tâche finit sur `dart analyze` propre et `flutter test` vert. **Revue par tâche** : la tâche 2, tâche à risque de la fiche, et **la tâche 5, que le rédacteur propose** : elle rend remplaçables les métriques d'une entité que le héros partage, ne s'éprouve qu'au test du propriétaire, et un défaut y échappe à toute la suite.

### Tâche 1 — Le format des phases

- **Fichiers** : `lib/models/data/enemy_data.dart` (les phases, `_copy`, `summonSpec`, `carriesEffect`, `_checkIntentMode` par liste), un modèle de phase neuf sous `lib/models/data/`, `lib/models/enemy_instance.dart` (l'indice, `copyWith`, `toJson`/`fromJson`, `_dataJson` `:165-181`), `lib/services/game_data_service.dart` (`resolveSummons`).
- **Comportement** : A1 à A3, A9 à A12. Refusés, nommés par l'ennemi et la phase : `phases` vide ou qui n'est pas une liste ; `below` hors de 1 à 99 ou non strictement décroissant ; une phase sans `intents` ou aux intentions refusées aujourd'hui ; un mélange de modes dans une liste ; `icon` vide ; une paire de textes incomplète ou vide ; un seul de `spritePath`/`shadowPath` ; une clé inconnue ; deux `summon` qui diffèrent d'invoqué ou de `max`.
- **Tests** (`enemy_phase_data_test.dart`, neuf) : « une phase se lit et s'écrit, l'instance et son indice compris » ; « chaque refus, nommé » ; « chaque liste a son mode : une phase pondérée sous une racine en cycle est admise » ; « une invocation de phase est vue par summonSpec et resolveSummons » ; « une phase paie le prix d'un effet, une fois : un Ogre de test à 89 » (B193) ; « sans phases, l'ennemi d'aujourd'hui » ; « withSummon et withTraits gardent les phases » (`_copy`, `enemy_data.dart:85-106`). Le parcours de `enemy_intent_test.dart` s'étend à toutes les listes.
- **Vérification** : `flutter test test/unit/enemy_phase_data_test.dart test/unit/enemy_intent_test.dart test/unit/summon_test.dart test/encounter_system_test.dart`.

### Tâche 2 — Le passage et l'annonce (à risque, revue)

- **Fichiers** : `lib/game/systems/phase_rules.dart` (neuf, pur : la phase atteinte, le réglage d'une liste d'ennemis, les fractions de l'encoche), `lib/game/controllers/combat_controller.dart` (le setter de `state`, A5 ; `rollIntent` `:563-586` sur la liste et le mode de la phase).
- **Comportement** : A3 à A9. Tout ennemi vivant sous un seuil encore devant lui passe à la plus profonde des phases franchies, son pas à 0, `currentIntent` intact ; rien ne recule ; le tirage reste où il est aujourd'hui.
- **Tests** (`phase_rules_test.dart`, neuf ; `combat_controller_test.dart`) : « à 50 % pile rien ne passe, un PV de moins la phase passe » ; « B189 : un coup de carte qui franchit le seuil laisse l'intention annoncée, et la phase ennemie résout celle-là » ; « B189 : l'annonce suivante est la première de la liste neuve, puis son cycle » ; « le Feu en début de phase ennemie fait passer, l'annoncée se joue, la liste neuve tire » ; « des PV rendus au-dessus du seuil ne ramènent pas la phase » ; « deux seuils d'un coup mènent à la plus profonde » ; « un coup mortel ne fait pas passer » ; « une liste de phase pondérée tire sur le dé, une liste sous condition lit le plateau » ; « updateEnemy, updateEnemyStats et updateState règlent les phases ».
- **Vérification** : `flutter test test/unit/phase_rules_test.dart test/unit/combat_controller_test.dart test/unit/enemy_phase_characterization_test.dart test/unit/summon_test.dart` ; `git diff --stat main -- test/unit/enemy_phase_characterization_test.dart` vide.

### Tâche 3 — Le perce-armure

- **Fichiers** : `lib/models/enemy_intent.dart` (`pierce`, le genre du coup perçant), `lib/models/data/enemy_data.dart` (`carriesEffect`), `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`StrikeHeroStrategy` `:21-42`), `lib/game/controllers/run_controller.dart` (`takeDamage` `:474`) et `run/player_stats_manager.dart` (`:207`) — une part ignorée, nulle par défaut ; l'absorbé de *Ferveur* (`run_controller.dart:483-485`) —, les lecteurs du genre (`intent_texts.dart`, `model_extensions.dart`, `enemy_sheet_view.dart`), l'icône (A29 : `PierceGlyph`, `ornament_paint.dart`, `intent_pip_chip.dart`), les ARB.
- **Comportement** : A27 à A29. À 100, toute l'armure du héros est ignorée et gardée, *Ferveur* ne reçoit rien ; à une part moindre, *Ferveur* reçoit la seule part d'armure qui protège ; chaque coup d'un coup multiple perce ; un complément peut suivre ; tout appel d'aujourd'hui garde une part nulle.
- **Tests** : `enemy_intent_test.dart` — « pierce refusé hors d'un damage vers le héros et hors de 1 à 100 », le parcours de `castable` sur le genre neuf ; `enemy_effect_resolver_test.dart` — « coup perçant à 100 : 11 contre 12 d'armure, 11 PV perdus, l'armure gardée, Ferveur sans rien », « à 50 : la moitié ignorée, comme la rune, Ferveur nourrie de la seule part d'armure qui protège » ; `test/encounter_system_test.dart` — « un coup perçant paie un effet : un Chevalier de test à 81,7 » ; `intent_pips_test.dart` (comme `:34`) — « coup perçant : icône propre, couleur du palier de son total aux trois seuils », « titre Attaque perçante, FR et EN » ; `intent_texts_test.dart`, `enemy_sheet_view_test.dart` — la phrase, FR et EN.
- **Vérification** : `flutter test test/unit/enemy_intent_test.dart test/unit/enemy_effect_resolver_test.dart test/unit/rune_resolution_test.dart test/encounter_system_test.dart test/unit/intent_pips_test.dart test/unit/intent_texts_test.dart test/unit/enemy_sheet_view_test.dart`.

### Tâche 4 — Ce que le joueur lit, en calculs

- **Fichiers** : `lib/ui/widgets/hud/enemy_sheet_view.dart` (`_rule` `:122-162` sur la liste courante, la ligne de phase, la clé de `max` 1), `lib/game/systems/status_readout.dart` (l'entrée de phase), `lib/game/systems/ornament_layout.dart` (`statusIcons` `:178-188`), les ARB.
- **Comportement** : A16, A18 à A21, A24. La fiche écrit la ligne de la phase en cours s'il y en a une, puis celle de la suivante ; la règle lit la liste courante ; les fractions de l'encoche ne comptent que les seuils devant.
- **Tests** : `enemy_sheet_view_test.dart` — « avant le seuil : Sous 50 % de ses PV, la rage : Massue 51, puis Frappe énorme 78, à l'acte 11, FR et EN », « dans la phase : 💢 En rage : … », « une liste d'une intention : …, à chaque tour », « une phase pondérée se lit par la règle de B180 », « max 1 : Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7 » ; `phase_rules_test.dart` — « l'encoche : 0,5 avant, aucune après ; deux seuils, deux fractions puis une » ; `status_readout_test.dart`, `ornament_layout_test.dart` — « l'icône de phase après les traits, avant les altérations, jamais sous +N ».
- **Vérification** : `flutter test test/unit/enemy_sheet_view_test.dart test/unit/status_readout_test.dart test/unit/ornament_layout_test.dart test/unit/phase_rules_test.dart`.

### Tâche 5 — L'affichage : l'encoche, le cri, le sprite (revue)

- **Fichiers** : `lib/game/components/entities/combat_health_bar.dart`, `lib/ui/widgets/hud/sheet_health_bar.dart` et `enemy_sheet_panel.dart` (l'encoche, la ligne de phase), `lib/game/components/entities/combat_entity.dart` et `enemy_card.dart` (A13, A14 : le cri par `spawnFloatingText`, l'icône par `_refreshStatuses`, sprite et métriques remplacés, puis `repositionEnemies`), `lib/models/data/game_data_registry.dart` (préchargement et mesure des sprites de phase), `lib/game/systems/phase_rules.dart` (si un passage se montre, d'après l'état appliqué).
- **Comportement** : A12 à A17. L'encoche laisse lire les PV ; le cri part une fois, avec l'impact, sur un état appliqué vivant seulement ; la Gargouille se dresse sur les mêmes pieds, la barre suit le pixel opaque le plus haut, masque et contour suivent, l'arc se replace ; un ennemi agrandi par sa fiche reçoit le passage sans saut.
- **Tests** : `game_data_registry_preload_test.dart` — « les sprites de phase et leurs ombres sont préchargés, les sprites mesurés » ; `referential_integrity_test.dart` — le contrôle des sprites parcourt aussi ceux des phases ; `phase_rules_test.dart` — « un passage ne se montre que sur un état vivant : indice avancé à 0 PV, rien ; à 1 PV, le passage ». Le reste au cahier des tests manuels : l'encoche au plateau et à la fiche, le cri, l'icône, le sprite éveillé dans l'arc, la fiche ouverte au passage, « une carte à deux coups, le premier franchit, le second tue : ni cri ni sprite ».
- **Vérification** : `flutter test test/unit/phase_rules_test.dart test/unit/game_data_registry_preload_test.dart test/unit/referential_integrity_test.dart test/unit/sprite_metrics_test.dart test/unit/arc_layout_test.dart`.

### Tâche 6 — Les outils

- **Fichiers** : `lib/services/content_editor/entity_descriptor.dart` (A31), `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` (A30).
- **Comportement** : l'éditeur crée, valide et réécrit à l'identique un ennemi à phases ; le bouton « Passer le seuil » n'apparaît que pour un ennemi qui a une phase devant lui, et ne fait rien hors d'une run debug.
- **Tests** : `content_editor/entity_descriptor_test.dart` — « les clés énumérées des intentions valent sous phases[] » ; `content_editor/entity_validator_test.dart` — « un ennemi à phases fautif est refusé, nommé » ; `content_editor/entity_writer_test.dart` — « un ennemi à phases se réécrit à l'identique » ; `debug_actions_test.dart` — « passer le seuil : PV juste sous le seuil, phase passée, intention annoncée gardée », « hors d'une run debug, rien ».
- **Vérification** : `flutter test test/unit/content_editor test/unit/debug_actions_test.dart`.

**Fin de la partie 1** : `dart analyze` sans aucun problème, `flutter test` vert, le filet sans diff, rien de modifié sous `assets/data/enemies/`.

## 5 bis. Les tâches — partie 2

Écrites sur `e63cbc0f`, la partie 1 faite (`af633dcb..efb9e1cc`). Tests avant les données ; chaque tâche finit sur `dart analyze` propre et `flutter test` vert, après `rm -rf build/unit_test_assets`. **Aucune revue par tâche** : aucune n'est à risque, aucune ne touche `lib/` ; l'orchestrateur revérifie analyse et suite.

### Tâche 7 — Les huit sprites

- **Fichiers** : `sprite.png` et `sprite_shadow.png` des six dossiers de B2 et d'`orc/`, sous `assets/data/enemies/` ; `gargouille_animee/sprite_eveil.png` et `sprite_eveil_shadow.png` ; `pubspec.yaml` ; `test/unit/referential_integrity_test.dart`.
- **Comportement** : B4, B11. Depuis `art_src/tools/`, par source : `python export_jeu.py ../sprites/<source>.aseprite ../../assets/data/enemies/<id>/<image>.png --calques Créature --taille <LxH>`, puis `--calques Ombre` vers l'ombre (vague 5). Sources sous `<famille>/tier_3/`, calques `Ombre` et `Créature`, canevas relevés : `squelette_faucheuse` 224 × 376, `necromancien` 194 × 316, `chevalier_dechu` 149 × 346, `sorciere` 227 × 346, `ogre` 265 × 346, `gargouille_pierre` 209 × 316, `gargouille_eveillee` 222 × 316, `orc` 318 × 346 (l'actuel : 280 × 306). Une taille refusée arrête la tâche, sans retouche. Puis `dart run tool/sync_assets.dart` : six lignes. Sans `enemy.json`, le chargeur ignore les six dossiers.
- **Tests** : `referential_integrity_test.dart` — « les huit sprites du tier 3 : la règle stricte et leur canevas », comme celui du tier 2 (`:711`). À blanc le 05/12, les huit passent.
- **Vérification** : `flutter test test/unit/referential_integrity_test.dart test/unit/asset_path_convention_test.dart test/unit/sync_assets_test.dart` ; `dart run tool/sync_assets.dart --check` → 0 ; `git status --short -- art_src` vide.

### Tâche 8 — Les six ennemis, le pluriel du Squelette

- **Fichiers** : les six `enemy.json` de B2 ; `squelette/enemy.json` (`name_plural_fr`/`_en`) ; les tests ci-dessous.
- **Comportement** : B1 à B3, B5 à B10, B12. Sur le modèle de `rat_alpha/enemy.json` : `tier` 3, PV, dégâts, critique, XP et or de B193 ; les intentions de B3, B5 à B8 ; ne portent un nom (B9) que celles qu'une ligne de la fiche cite — la liste de la rage, Griffes, Trait d'ombre —, non la première liste de l'Ogre (B180) ; l'Ogre et la Gargouille avec une phase (B10), la Gargouille avec son sprite éveillé ; l'invocation du Nécromancien (B6), `pierce` 100 au Chevalier (B7). Le pluriel du Squelette entre avec le Nécromancien, sinon le registre lève (A25). L'Orc n'est pas touché (B4).
- **Tests** : `enemy_intent_test.dart` — « les six ennemis neufs du tier 3 : valeurs, intentions, phases » (comme `:615`) ; `test/encounter_system_test.dart` — le test de B130 (`:660`) sur vingt-trois ennemis, les six prix de B193 (82,5 · 132 · 81,7 · 71,2 · 89 · 81,8), « le Nécromancien livré : deux places, 132 avec son Squelette » ; `real_bundle_load_test.dart` — `:120`, le Nécromancien invoque le Squelette livré, `max` 1. Les comptes : 156 → 162 (`real_bundle_load_test.dart:27`, `entity_id_convention_test.dart:72`, `:78`), 17 → 23 (`real_bundle_load_test.dart:66`, `:181`, `encounter_system_test.dart:664`), les images (`real_bundle_load_test.dart:83`), 109 → 115 (`audio/audio_catalogue_test.dart:53`), 46 → 60 (`flame_image_prefix_test.dart:68`, sept paires de plus).
- **Vérification** : ces fichiers, puis `enemy_phase_characterization_test.dart`, `summon_test.dart`, `content_editor/shipped_entities_round_trip_test.dart`, `referential_integrity_test.dart` ; `git diff --stat main -- test/unit/enemy_phase_characterization_test.dart` vide.

### Tâche 9 — La lecture, sur les vrais fichiers

- **Fichiers** : `test/unit/enemy_sheet_view_test.dart`, `test/unit/intent_pips_test.dart`.
- **Comportement** : B9, B10, B12, lus par la partie 1, sans code neuf.
- **Tests** : `enemy_sheet_view_test.dart` — « les vrais fichiers du tier 3 » (comme `:527`) : les lignes de l'Ogre et de la Gargouille avant et dans la phase, la règle du Nécromancien, la phrase du Chevalier, FR et EN ; `intent_pips_test.dart` — « le Chevalier livré : la pastille perçante ». Au cahier des tests manuels : les sept à l'acte 11 (`spawnEnemy`), la rage, l'éveil dans l'arc, l'Orc à `H8`, un Squelette abattu relevé.
- **Vérification** : `flutter test test/unit/enemy_sheet_view_test.dart test/unit/intent_pips_test.dart`.

**Fin de la partie 2** : `dart analyze` sans aucun problème, `flutter test` vert, le filet sans diff, `dart run tool/sync_assets.dart --check` à 0, rien de modifié sous `lib/` ni `art_src/`.

## 6. Les options écartées

- **A1** : toutes les phases sous `phases`, la racine vidée — dix-sept fichiers migrés pour rien.
- **A2** : un nom unique dont le jeu déduirait article, état et cri — faux en français.
- **A3** : un seuil en PV absolus — ne suit ni l'acte ni l'élite ; « à 50 % ou sous » — B188 dit « sous ».
- **A4** : la phase recalculée des PV à chaque lecture — un soin la ferait reculer ; la première phase franchie seulement — le second seuil attendrait un coup.
- **A5** : régler dans chaque écrivain — on en oublie un ; à la fin de chaque carte — Feu, Poison et debug y échappent.
- **A13** : recréer l'`EnemyCard` — perte du survol, de la fiche, des animations.
- **A20** : refuser une liste de phase tirée — la fiche (point 2) veut que le format la reçoive.
- **A21** : le nom partout où l'intention en porte un, comme les maquettes de Q2 — amenderait B180 ; proposée P6 par le rédacteur, reclassée T par l'orchestrateur (filtre 1).
- **A25** : ne plus exiger le pluriel à `max` 1 — change une règle d'ADR-130 et son test.
- **A27** : `pierce` booléen — la règle du héros mesure déjà une part ; une ligne neuve de `castable` — le coup perçant reste un coup.
- **A30** : un champ libre de PV — `setEnemyHp` le fait déjà, sans viser le seuil.
- **A31** : un emplacement d'import par phase — les emplacements sont à la racine.
- **B2** : `sorciere_des_marais` — hors de la convention.

**Questions P** : celles nées de ce fichier sont tranchées par B194 à B198 (cadrage §1.20).
