# Vague 8 — `0.6.8` — le tier 4 : fichier de lot

> Fichier de lot de la [fiche de la vague 8](../vague_8_tier_4.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 12/12 sur `feat/v0.6.8-bestiaire-tier-4` (`f1d9333a`). Décisions acquises : le [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, B237 à B244 et B248 ; maquettes sur la [page des prérequis](../../presentations/2026-12-10_vague_8_prerequis/index.html). Hors du lot : la liste « Ne pas absorber » de la fiche, B245 à B247, B249 et suivantes ; les porteurs de version, déjà à `0.6.8` (exception de la fiche).
>
> **Deux parties.** Partie 1, viser un allié et le soutien : le mécanisme, sa lecture à l'écran, la pastille « +N », les outils. Partie 2, les six ennemis : fichiers, sprites, textes, et le contrôle des tirages aux actes 13 (élite), 16 et 17. **Ce fichier porte les décisions des deux parties et les tâches de la partie 1** ; celles de la partie 2 s'écrivent en §5 bis après l'implémentation de la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que des données, des images et leurs textes.* Chaque clé qu'elle écrit est, à la fin de la partie 1, lue par le jeu, refusée hors format au chargement, éditable, et éprouvée sur des registres de test ; les vingt-trois ennemis livrés jouent comme avant.

---

## 1. L'intention

À partir de l'acte 16 (13 en élite), six ennemis de tier 4. Le Chaman orc soigne l'allié le plus blessé ou renforce celui qui frappe le plus fort : sa pastille le dit, un médaillon à droite de la barre de sa cible la désigne, la fiche nomme la cible et dit la règle. Si la cible meurt avant qu'il agisse, le médaillon passe aussitôt à une autre. Le Docteur de la peste montre deux pastilles puis « +1 ». Aucun effet animé : le soutien se joue avec le geste, le son et les icônes d'aujourd'hui (B248). Rien ne change chez les vingt-trois ennemis d'aujourd'hui.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5, « D1 à D76 » lu « B1 à B265 »). P : la décision B reprise, ou une question ouverte de §2.4. Les valeurs d'exemple sont calculées le 12/12 par `EncounterSystem.scale` et `EnemyInstance.effectiveEffect` sur `assets/data/encounters.json` (combat de l'acte 16 : m 9,4 ; élite : m 14,1, ratio d'attaque 0,8 ; champion : poids 1,5 lu dans le fichier).

### 2.1. Partie 1 — viser un allié

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Où s'écrit la cible | T | Une troisième cible, `"target": "ally"` (`EnemyEffectTarget`, `enemy_intent.dart:182`), qui exige une clé `select` sur l'effet, refusée partout ailleurs : `{"rule": …, "minLost": n}`. Le sélecteur est un modèle neutre (`lib/models/data/target_selector.dart`, neuf) qui classe des candidats `EnemyInstance` : les alliés d'un soutien aujourd'hui, les ennemis du héros un jour | 4, 7 (**B239**) |
| A2 | Les règles du sélecteur | T | `most_wounded` : la plus grande part de PV perdue ; `minLost`, facultatif, de 1 à 99, en % des PV max perdus au moins. `strongest` : le plus gros total effectif (valeur × coups, par `effectiveEffect`, Puissance comprise) des `damage` de sa liste courante. À égalité, le plus à gauche. `minLost` refusé sur `strongest` ; `random` n'est pas construit | 1 (B239, B46) |
| A3 | Qui est un allié | T | Un autre ennemi du plateau (`state.enemies`, jamais la réserve), à PV > 0, qui n'est pas un soutien — un ennemi dont une liste, phases comprises, porte un effet `ally` | 1 (B239), 4 |
| A4 | Ce qu'un effet vers un allié peut être | T | Deux lignes de `castable` (`enemy_intent.dart:254-297`), `lead` : `heal` → `ally` et `apply_status` (`might`) → `ally`. Un complément ne suivant qu'un `damage` → `hero` (`:96-102`), elles sont seules dans leur intention : une cible par intention. Ni soin de soi (la Liche, vague 9, B68), ni Armure à un allié | 1 (B46, B68) |
| A5 | Les familles | P | Le soin, famille `hp` (12 → 113 à l'acte 16) ; la Puissance donnée à un allié, famille `attack` (2 → +19 ; élite +23 ; champion +34) ; celle qu'un ennemi se donne reste `soft` (2) | **B241**, B210 |
| A6 | La clé d'une ligne de famille | T | Type, `statusId` et cible : une ligne écrit `"target": "ally"` pour un effet vers un allié, et rien sinon ; la bijection avec `castable` (`encounter_rules_data.dart:573-650`) compte la cible. Deux lignes s'ajoutent à `encounters.json` (`:61-75`) en partie 1 — sans elles le chargement refuse les lignes neuves | 5, 8 |
| A7 | Quand la cible se lit | P | À l'annonce : `rollIntent` (`combat_controller.dart:564-586`) écrit `intentTargetId` sur l'instance pour une intention qui porte un effet `ally`, nul sinon, sur le plateau qu'il reçoit, jamais sur le héros. Tous les chemins y passent : ouverture (`:115`), invocation (`:165`), entrée de la réserve (`:525`), fin de phase ennemie (`turn_phase_manager.dart:186`), debug (`debug_actions.dart:287`) | **B239**, B166 |
| A8 | La condition du Chaman | T | Une seconde clé de `when`, `has_target` : tient si le sélecteur de l'effet `ally` de l'intention trouve une cible sur le plateau du tirage, seuil compris ; refusée sur une intention sans effet `ally` ; une liste qui mêle `can_summon` et `has_target`, refusée — aucun ennemi n'en veut | 1 (B239, B166), 8 |
| A9 | Deux soigneurs | T | A3 : un soutien ne vise jamais un soutien. Les PV d'un soutien ne remontent donc par aucun soin : ce que le héros lui ôte est acquis, et un combat ne peut durer que si le héros ne frappe plus. Deux Chamans seuls n'ont pas de cible : chacun donne son Coup de bâton | 1 (B239 : « reste à la spec, classe T »), 4, 8 |
| A10 | La cible qui meurt | T | Au seul point d'écriture, le setter de `state` (`combat_controller.dart:50-55`), après les phases : un soutien dont la cible est absente ou à 0 PV en reçoit une autre par la même règle **sans son seuil** — l'intention annoncée se joue même si son motif a disparu (B171) —, ou n'en a plus. Carte, Feu, Poison, nettoyage des morts et debug sont couverts ; la marque suit dans la même écriture | 1 (B239, B171, B240), 5 |
| A11 | La résolution | T | `heal` : une stratégie neuve, PV + valeur, bornés aux PV max comme le vol de vie (`enemy_effect_strategies.dart:114-132`), sur la cible lue sur l'instance du lanceur ; rien sans cible ni sur une cible à 0 PV. La Puissance : `ApplyStatusStrategy` (`:70-110`) gagne le cas `ally`, `addStatus` sur la cible, source = le lanceur comme pour soi (`:84`), durée écrite. Un soin ne fait reculer aucune phase (A4 de la vague 6) | 1 (B239, B241), 5 |
| A12 | La valeur d'un effet vers un allié | T | Celle du lanceur : son `effectiveEffect`, son m, son ratio de nœud, champion compris ; le m de la cible n'y entre pas | 1 (B241 : « × le m d'attaque »), 5 |
| A13 | Le Chaman seul | P | L'effet se perd : l'action est dépensée, la pastille reste (B171), rien ne lève | **B239** |
| A14 | Le geste du soutien | P | Le signal `empower` (`enemy_action.dart:15-23`), le son de soin sur l'allié (`combat_entity.dart:773-782`), l'icône de Puissance dans sa ligne de statuts — une entrée à part de la sienne, la ligne lisant statut et source (`status_readout.dart:77`) ; ni animation, ni ancre, ni « +113 » au-dessus de l'allié | **B248** |
| A15 | Trois effets | T | `maxEffects` passe de 2 à 3 (`enemy_intent.dart:11`) : le troisième n'est admis que second `apply_status` → `hero` à durée, d'un statut autre que le deuxième ; le reste est refusé. L'interprète boucle déjà (`enemy_effect_resolver.dart:45-57`) | 1 (B243, B244), 7 |
| A16 | La sauvegarde | T | `intentTargetId` ne s'écrit pas : un combat ne se sauvegarde jamais (`SaveService`) — S4 absent | 5 |

### 2.2. Partie 1 — ce que le joueur lit, les outils

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A17 | La pastille du soin | P | Un genre neuf, `IntentKind.heal` : le cœur, la couleur de P1, la valeur « +113 », le libellé « Soin : +113 » | **B240**, P1 |
| A18 | La pastille du renfort | P | Le genre `buff` d'aujourd'hui (`intent_texts.dart:103`), « +19 », la couleur de P1 | **B240**, P1 |
| A19 | La marque | P | Un médaillon à droite de la barre de la cible, symétrique de la couronne du champion (`ornament_layout.dart:154-161`, écart `championCrownGap`, `:83`), à mi-hauteur de la barre : disque sombre, anneau et icône à la couleur de la pastille (maquette : rayon 15, anneau 3, icône 20). Il compte dans `zoneRects` (`enemy_crest.dart:95-103`). Un médaillon par soutien qui la vise, vers la droite, dans l'ordre du plateau. Pas de fil | **B240** |
| A20 | La marque d'un soutien qui ne jouera pas | T | Gelé, sa pastille est barrée et grise (`intent_texts.dart:79`) : la marque prend ce gris. Sans cible, pas de marque | 1 (B240 : « à l'icône et à la couleur de cette pastille ») |
| A21 | La marque pendant la sélection du champion | T | Cachée jusqu'à l'arrêt de la couronne : le champion, souvent le plus fort, serait désigné avant la fin de la roulette | 1 (B217, B222) |
| A22 | Le « +N » | P | `IntentPips.of` (`intent_texts.dart:40-57`) rend les deux premières pastilles, puis une pastille de compte, « +N » (N = effets − 2), sans icône, à l'aspect de P2 ; même constructeur pour le plateau et la fiche ; son survol ouvre l'infobulle de l'intention | **B244**, B6, P2 |
| A23 | L'infobulle et la fiche | P | Elles nomment la cible, lue sur l'état courant (« Soignera l'Ogre bourrin de 113 PV. ») ; à trois effets, une phrase dit les deux statuts ; sans cible, ou une cible partie que le rendu retient encore, la phrase sans cible de P3, jamais une erreur | **B240**, B244, P3 |
| A24 | La règle du Chaman dans la fiche | P | Une clause par intention sous `has_target`, tirée de son sélecteur, valeur effective et seuil de la donnée, jointes par « ; sinon, », puis le repli nommé (Coup de bâton, B180) ; la règle de `can_summon` (`enemy_sheet_view.dart:174-190`) ne change pas | **B240**, B180, P3 |
| A25 | L'éditeur de contenu | T | `enumKeys` (`entity_descriptor.dart:706-721`) gagne `intents[].effects[].select.rule`, sous la racine et sous `phases[]` ; `target` et `when` suivent déjà leurs énumérations ; le reste, `fromJson` le refuse | 5 |
| A26 | Le menu de debug | T | Rien de neuf : le champ « Acte » de l'onglet Run (`debug_run_tab.dart:29-33`) pose l'acte, le combat suivant se compose à cet acte ; `spawnEnemy` (`debug_actions.dart:261-291`) ajoute un ennemi, cible tirée ; `setEnemyHp` blesse un allié sous le seuil | 7 |

### 2.3. Partie 2 — les six ennemis

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| B1 | La liste | P | Élémentaires de feu, de givre et de foudre, Chevalier spectral, Chaman orc, Docteur de la peste ; tier 4, une place chacun | **B237** |
| B2 | Les dossiers | T | `elementaire_feu`, `elementaire_givre`, `elementaire_foudre`, `chevalier_spectral`, `chaman_orc`, `docteur_peste` — la convention de `loup_ombres`, `sorciere_marais` | 5 |
| B3 | Les familles | P | Celles de B238 ; aucun champ en donnée : le dossier de `art_src/sprites/<famille>/tier_4/` et le catalogue les portent | **B238** |
| B4 | Les valeurs | P | Celles de B243 à m = 1, PV, critique, intentions ; les doses de B242 (Feu 2, Gel 5, Foudre 4, sans durée) ; Miasme : Vulnérable 1 et Faiblesse 1, deux tours chacun ; `pierce` 100 sur les deux coups du Chevalier ; ni `xp` ni `gold` (refusés, B232) | **B243**, B242 |
| B5 | `baseDamage` | T | Le plus petit coup unique de ses listes, la convention des vingt-trois : feu 12, givre 10, foudre **10**, Chevalier 12, Chaman 9, Docteur 10. Le catalogue écrit 14 pour la foudre : un coup unique ne descend jamais sous la Puissance de frappe (`enemy_instance.dart:143`, posée de `baseDamage`, `combat_controller.dart:231`), et la Décharge se jouerait à 14 × m au lieu de 10 × m | 1 (B243) |
| B6 | Le Chaman | P | Liste sous condition : Soin 12 → allié, `most_wounded`, `minLost` 25, `has_target` ; Puissance 2 (99 tours, comme l'Orc) → allié, `strongest`, `has_target` ; Coup de bâton 9 → héros, le repli. À l'acte 16 : 395 PV, Soin 113, +19, Coup de bâton 85 | **B239**, B241, B243 |
| B7 | Les noms d'intention | P | Coup de bâton seul, que la règle cite ; les autres au libellé de leur genre | **B180** |
| B8 | Les sprites | T | `art_src/tools/export_jeu.py` depuis les six `.aseprite` de `tier_4/`, calques `Créature` et `Ombre`, aux canevas du catalogue (198 × 330, 239 × 330, 228 × 330, 185 × 330, 214 × 330, 144 × 300), sans retouche ; le Chevalier sans flamme du col (B248) ; puis `dart run tool/sync_assets.dart` — la recette des vagues 5 et 6 | 5, 8 |
| B9 | Les textes | P | Ceux de P3 | P3 (B198) |
| B10 | Le contrôle des tirages | T | Sur le pool et les règles livrés : à l'élite de l'acte 13 et aux combats des actes 16 et 17, le tier 4 a un poids non nul et des candidats, chaque place tirée est remplie ; au combat de l'acte 15, jamais. Une propriété de structure, sans pourcentage livré (§6.5, règle 2). Mesuré le 12/12 : 17,9 % des tirages à l'acte 16, 31,7 % à l'acte 17, 17,9 % à l'élite de l'acte 13 | 7 |

### 2.4. Les questions P ouvertes

Aucune option ci-dessous n'amende une décision B : B240 et B244 laissent les icônes, les couleurs et l'aspect « à la spec » (« une proposition, que la spec fixe »), B243 laisse les anglais « à la spec (B198) ». Les recommandations sont appliquées, marquées « (provisoire) ».

**P1 — Les couleurs du soutien.** B240 fixe les icônes : le cœur du soin, la flèche montante du renfort. La maquette du renfort (`q2_b_puissance_zoom.png`) montre un « ⊖ », un défaut de police de la maquette et non la flèche : le texte de B240 prévaut.
- **a** (recommandée, **provisoire**) — Soin : `favorite_rounded`, `pinkAccent`, le soin des cartes (`effect_icons.json:4`) et la maquette, distinct du cœur vert du vol de vie. Renfort : la pastille de Puissance d'aujourd'hui, `trending_up`, `#E040FB` : la Puissance de l'Orc et le renfort du Chaman se lisent pareil, la marque seule dit l'allié.
- **b** — Le même soin ; le renfort en `orangeAccent`, la couleur du statut Puissance (`effect_icons.json:6`) : il se distingue de la Puissance qu'un ennemi se donne et du violet de la Faiblesse (`intent_texts.dart:121`), au prix d'un second aspect pour un même genre.

**P2 — La pastille « +N ».**
- **a** (recommandée, **provisoire**) — La maquette : le fond sombre des pastilles, liseré et texte gris `#BDBDBD`, sans icône, de leur hauteur ; elle ne rivalise avec aucune couleur d'effet.
- **b** — L'aspect du « +N » des statuts (`ornament_paint.dart:129-142`) : texte ambre, liseré d'or — un seul « +N » dans le jeu, mais il se confond avec la ligne des statuts.

**P3 — Les textes neufs.** Ceux que les maquettes ne montrent pas, et tous les anglais.
- **a** (recommandés, **provisoires**) — Noms : *Fire Elemental*, *Frost Elemental*, *Lightning Elemental*, *Spectral Knight*, *Orc Shaman*, *Plague Doctor* ; Coup de bâton · *Staff Strike* ; Soin · *Heal*, « Soin : +113 » · *Heal: +113*. Infobulle : « À son tour, {ennemi} soignera {cible} de 113 PV. » · *On its turn, {enemy} will heal {target} for 113 HP.* ; « À son tour, {ennemi} donnera 19 de Puissance à {cible}. » · *…will give {target} 19 Might.* ; sans cible : « À son tour, {ennemi} n'aura plus d'allié à soutenir. » · *…will have no ally left to support.* ; trois effets : « …et lui posera 1 Vulnérable et 1 Faiblesse. » · *…and apply 1 Vulnerable and 1 Weakness.* La fiche, de même sans « À son tour » (« Soignera l'Ogre bourrin de 113 PV. », maquette). Règle : « Soigne l'allié le plus blessé, s'il a perdu au moins 25 % de ses PV ; sinon, Puissance +19 à l'allié qui frappe le plus fort ; sans allié, Coup de bâton 85. » · *Heals the most wounded ally, if it has lost at least 25% of its HP; otherwise, Might +19 to the ally that hits hardest; with no ally, Staff Strike 85.*
- **b** — La règle de la maquette, « un quart » et « seul » : mais le seuil est une donnée (B239, il se recalibre) et « seul » est faux quand l'allié restant est un soutien (A9).

## 3. Ce qui ne doit pas changer

Aucun de ces tests ne se réécrit ; trois parcours (`:507`, `:378`, `:1137`) s'étendent aux lignes neuves sans perdre un cas. Seul « trois effets sont refuses ; maxEffects vaut 2 » (`enemy_intent_test.dart:322`) se remplace (tâche 1).

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Le cycle, le tirage, la condition d'invocation | `combat_controller_test.dart` : « cycle inchange : le pas suivant, modulo » (`:1532`), « pondere : frequences 2/3 et 1/3 sur 3000 tirages » (`:1517`), « condition en fin de phase : deux invoques vivants, il mord » (`:1565`), « la condition ne lit ni l armure ni les statuts du heros » (`:1636`) |
| Une intention annoncée ne change plus (B171) | `combat_controller_test.dart` : « B171 : un invoque tue au tour du heros ne retire pas l intention… » (`:1574`) |
| Une phase ne recule pas sous un soin | `combat_controller_test.dart` : « des PV rendus au-dessus du seuil ne ramenent pas la phase » (`:1862`) ; `phase_rules_test.dart` : « rien ne recule… » (`:70`) |
| La Puissance qu'un ennemi se donne reste douce (B210) | `enemy_effect_family_test.dart` : « famille douce : Gel, Foudre, Puissance… » (`:125`), « famille PV : degats et Armure suivent m » (`:51`) |
| La Puissance de l'Orc, le vol de vie | `enemy_effect_resolver_test.dart` : « apply_status : la Puissance au nom de la donnee, 99 tours » (`:131`), « deux Puissances fusionnent en une entree » (`:143`), « lifesteal : borne aux PV max » (`:292`) |
| Chaque ligne a sa stratégie, sa famille, ses lecteurs | `enemy_effect_resolver_test.dart` : « chaque ligne de castable a sa strategie… » (`:507`) ; `encounter_rules_data_test.dart` : « chaque ligne de castable a sa famille… » (`:378`) ; `enemy_intent_test.dart` : « chaque ligne de castable est lue par tous les lecteurs » (`:1137`), « chaque intention et chaque trait de chaque ennemi livre sont lus » (`:1251`) |
| L'ordre de la phase ennemie | `enemy_phase_sequence_test.dart` : « l ordre est celui du plateau au premier pas », « un ennemi gele rend frozen… », « un ennemi parti avant son tour ne joue pas » |
| L'invocation | `summon_test.dart` : les « invariant 1 » à « invariant 5 » et « invariant 7 » |
| Le champion et sa vue d'escorte | `test/encounter_system_test.dart` : « le champion est un entrant, et chacun peut l etre (B217) » ; `champion_reveal_test.dart` : « l instance n est pas ecrite » |
| L'ouverture d'un tier | `test/encounter_system_test.dart` : « un tier pese 0 a l ouverture − 1, la moitie… » (`:375`), « l elite et le boss lisent les tiers trois actes en avance… » (`:403`), « un tier sans ennemi qui tienne ne se tire pas » (`:479`) |
| Le coup perçant | `enemy_effect_resolver_test.dart` : « coup percant a 100 : 11 contre 12 d armure… » |
| Le chargement, l'éditeur, le debug | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` ; `debug_actions_test.dart` : « hors d une run debug, aucune action n ecrit rien », « spawnEnemy s arrete a six ennemis… » |

## 4. Les risques

1. **La tâche à risque de la fiche — la cible.** Choisie à l'annonce, elle peut mourir au tour du héros ou sous le Feu du début de phase, le Chaman rester seul, et deux soigneurs tenir un combat sans fin ; un chemin d'annonce oublié laisse un soutien sans cible, un soin peut relever un ennemi à 0 PV que le nettoyage n'a pas encore ôté. → **Tâche 2**, revue.
2. **La famille se trompe de ligne** : le renfort lu doux (+2 au lieu de +19), ou la Puissance de l'Orc passée à l'attaque ; suite verte, aucun ennemi livré n'en donnant. → **Tâche 1**.
3. **Un lecteur suppose deux effets au plus** (`intent_texts.dart:204`, `enemy_sheet_view.dart:274`) : la phrase du Miasme perd sa Faiblesse, ou lève. → **Tâche 3**.
4. **La marque ment** : un rendu qui retient un état ancien (l'animation d'une carte) nomme une cible partie ; la roulette du champion se trahit ; à cinq ennemis, le médaillon touche le voisin ; gelé, il reste en couleur. Aucun test d'écran (§6.5). → **Tâche 4**, revue.
5. **L'éditeur réécrit mal un soutien** : `select` perdu ou réordonné. → **Tâche 5**.

## 5. Les tâches — partie 1

Tests écrits avant le code ; chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert. **Revue par tâche** : la tâche 2, tâche à risque de la fiche, et **la tâche 4, que le rédacteur propose** : la marque se lit sur l'état d'un autre ennemi que celui qui la porte, se décale avec le rendu, croise la couronne du champion et ne s'éprouve qu'au test du propriétaire. Aucun fichier sous `assets/data/enemies/` ne bouge ; les fixtures de soutien vivent dans les tests.

### Tâche 1 — Le format

- **Fichiers** : `lib/models/enemy_intent.dart` (`ally`, `select`, les deux lignes de `castable`, `IntentCondition.hasTarget`, `maxEffects`, `IntentKind.heal`), `lib/models/data/target_selector.dart` (neuf), `lib/models/data/enemy_data.dart` (`_checkIntentMode` : `has_target` sans effet `ally`, ou mêlée à `can_summon`, refusée ; « est un soutien »), `lib/models/data/encounter_rules_data.dart` (la cible dans la clé d'une ligne), `lib/models/enemy_instance.dart` (`intentTargetId`, son effacement dans `copyWith` ; `_byFamily` lit la cible), `assets/data/encounters.json` (`heal`/`ally` en `hp`, `might`/`ally` en `attack`).
- **Comportement** : A1, A2, A4 à A6, A8, A15, A16. Refusés, nommés : `ally` sans `select` ; `select` hors d'un effet `ally` ; une règle inconnue ; `minLost` hors de 1 à 99, non entier, ou sur `strongest` ; `heal` vers soi ou le héros ; quatre effets ; un troisième effet qui n'est pas une altération à durée vers le héros, ou du même statut que le deuxième.
- **Tests** : `enemy_intent_test.dart` — « ally exige select ; select refuse ailleurs ; chaque faute du selecteur, nommee », « heal et la Puissance vers un allie : en tete, seuls », « un coup et deux alterations distinctes : admis ; quatre effets, un vol de vie ou un larcin en troisieme, deux fois le meme statut : refuses » (remplace `:322`), « has_target : seulement avec un effet ally ; mele a can_summon, refuse », « un soutien se lit et s ecrit : aller-retour toJson » ; `encounter_rules_data_test.dart` — `:378` étendu à la cible, « une ligne ally sans ligne de castable, ou deux fois, refusee » ; `enemy_effect_family_test.dart` — « la Puissance donnee a un allie suit le m d attaque, celle qu on se donne reste douce (B241) », « le soin suit m comme l Armure », à m et k posés.
- **Vérification** : `flutter test test/unit/enemy_intent_test.dart test/unit/encounter_rules_data_test.dart test/unit/enemy_effect_family_test.dart test/unit/real_bundle_load_test.dart`.

### Tâche 2 — La cible et le soutien (à risque, revue)

- **Fichiers** : `lib/game/systems/support_rules.dart` (neuf, pur : les alliés d'un soutien, le classement d'un sélecteur, son seuil, le réglage des cibles d'une liste d'ennemis), `lib/game/controllers/combat_controller.dart` (`rollIntent` écrit la cible ; `_holds` lit `has_target` ; le setter de `state` règle les cibles après les phases), `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (la stratégie `heal`, le cas `ally` de `ApplyStatusStrategy`, la table `:180-188`).
- **Comportement** : A3, A7 à A13. L'annonce écrit la cible sur le plateau du tirage ; toute écriture de l'état laisse chaque soutien avec une cible vivante, ou sans cible ; à l'action, le soin ou la Puissance tombe sur la cible écrite, ou se perd.
- **Tests** (`support_rules_test.dart`, neuf ; `combat_controller_test.dart` ; `enemy_effect_resolver_test.dart`) : « le plus blesse en part de PV : a 75 % pile il est soigne, a 76 % non » ; « le plus fort : le plus gros total effectif de sa liste, Puissance comprise ; a egalite, le plus a gauche » ; « un soutien ne vise ni lui-meme, ni un soutien, ni la reserve, ni un ennemi a 0 PV » ; « deux Chamans seuls annoncent leur Coup de baton » ; « deux soigneurs et un allie : seul l allie est soigne, les PV des soigneurs ne remontent jamais » ; « l annonce ecrit la cible a l ouverture, en fin de phase, a l invocation, a l entree de la reserve et par le debug » ; « has_target lit le plateau du tirage, jamais le heros » ; « la cible tuee au tour du heros : une autre, par la meme regle sans seuil, dans la meme ecriture ; l intention annoncee ne change pas (B171) » ; « la cible tuee par le Feu du debut de phase : le soin va a la nouvelle » ; « le Chaman reste seul : l action est depensee, rien ne leve » ; « le soin borne aux PV max ; jamais sur un ennemi a 0 PV ; la phase ne recule pas » ; « le renfort : une Puissance au nom du lanceur, a sa valeur effective, cumulable » ; « un Chaman gele depense son gel, sa cible reste, il retire au tour suivant ».
- **Vérification** : `flutter test test/unit/support_rules_test.dart test/unit/combat_controller_test.dart test/unit/enemy_effect_resolver_test.dart test/unit/summon_test.dart test/unit/enemy_phase_sequence_test.dart test/unit/debug_actions_test.dart`.

### Tâche 3 — Ce que le joueur lit, en calculs

- **Fichiers** : `lib/game/systems/intent_texts.dart` (le genre `heal` dans `visuals`, la pastille de compte, les phrases avec la cible, à trois effets, sans cible), `lib/models/data/model_extensions.dart` (titre et libellé de `heal`), `lib/ui/widgets/hud/enemy_sheet_view.dart` (`_sentence`, `_rule` sous `has_target`), `lib/ui/widgets/hud/intent_tooltip.dart` et `enemy_sheet_panel.dart` (le nom de la cible, lu sur l'état), les ARB FR et EN.
- **Comportement** : A17, A18, A22 à A24 ; les textes de P3.
- **Tests** : seulement les cas rares qu'on ne voit pas en jouant (§6.5, règle 1) — `enemy_intent_test.dart` : `:1137` étendu aux deux lignes `ally` et à une intention de trois effets ; `enemy_sheet_view_test.dart` — « la fiche et l infobulle d un soutien dont la cible est partie, ou sans cible, ne levent pas ». Les phrases, la règle, les pastilles et le « +N » vont au cahier des tests manuels, FR et EN.
- **Vérification** : `flutter test test/unit/enemy_intent_test.dart test/unit/enemy_sheet_view_test.dart test/unit/intent_texts_test.dart`.

### Tâche 4 — L'affichage : la marque, le « +N » (revue)

- **Fichiers** : `lib/game/systems/ornament_layout.dart` (le rectangle de la marque, symétrique de `championCrown`), `lib/game/components/widgets/ornament_paint.dart` (le médaillon, la pastille de compte), `lib/game/components/entities/enemy_crest.dart` (dessin, `zoneRects`), `lib/game/components/entities/enemy_card.dart` et le système qui pousse l'état aux cartes (les marques d'un ennemi, d'après les soutiens qui le visent ; cachées pendant la sélection du champion), `lib/ui/widgets/hud/intent_pip_chip.dart` (le « +N » de la fiche).
- **Comportement** : A19 à A22, l'aspect de P1 et P2. La marque se lit sur l'état appliqué au plateau ; une cible absente de ce rendu n'a pas de marque.
- **Tests** : aucun neuf (§6.5, règle 1). Au cahier des tests manuels : le soin et le renfort, pastille et marque, aux actes 16 et 21 (champ « Acte » puis combat, ou `spawnEnemy`) ; la marque d'un champion après l'arrêt de la couronne, jamais avant ; la marque qui passe à une autre cible quand la sienne meurt ; grise sous le Gel ; à cinq ennemis, la marque à côté d'un voisin large ; deux Chamans sur un même allié ; le Miasme, deux pastilles puis « +1 », au plateau et à la fiche.
- **Vérification** : `flutter test test/unit` ; `dart analyze`.

### Tâche 5 — Les outils

- **Fichiers** : `lib/services/content_editor/entity_descriptor.dart` (A25).
- **Comportement** : l'éditeur crée, valide et réécrit à l'identique un soutien ; le menu de debug ne change pas (A26).
- **Tests** : `content_editor/entity_descriptor_test.dart` — « select.rule est enumere sous la racine et sous phases[] » ; `content_editor/entity_validator_test.dart` — « un soutien fautif est refuse, nomme » ; `content_editor/entity_writer_test.dart` — « un soutien se reecrit a l identique ».
- **Vérification** : `flutter test test/unit/content_editor`.

**Fin de la partie 1** : `dart analyze` sans aucun problème, `flutter test` vert, rien de modifié sous `assets/data/enemies/`, `git diff --stat main -- assets/data/encounters.json` limité aux deux lignes de familles.

## 5 bis. Les tâches — partie 2

**À écrire dans ce fichier après l'implémentation de la partie 1**, sur ses commits (README §6.2) : les six sprites et leurs ombres (B2, B8), les six `enemy.json` (B1, B3 à B7, B9), le contrôle des tirages (B10), les comptes des tests de chargement, d'images et de sons que six ennemis déplacent, et les points du cahier des tests manuels sur les vrais fichiers.

## 6. Les options écartées

- **A1** : une cible par intention et non par effet — B239 met la règle sur l'effet ; un champ `ally` sans sélecteur — le choix serait du code.
- **A2** : le plus gros coup sur l'intention annoncée — B239 dit « son plus gros coup » ; `random` construit — aucun ennemi ne s'en sert (B46).
- **A3** : la réserve dans les alliés — elle ne se voit pas ; le soutien éligible — voir A9.
- **A6** : un type neuf (`ally_might`) — B1, un seul langage ; la famille sur l'effet du fichier — `encounters.json` est la seule source (vague 7, A17).
- **A8** : la condition déduite de l'effet sans clé — une règle cachée ; `when` sur l'effet — `when` est sur l'intention depuis ADR-130.
- **A9** : un plafond de soins par combat, un soin qui décroît — une valeur de plus à calibrer, une règle que le joueur ne lit pas ; interdire le seul soin entre soutiens — deux Chamans se renforceraient sans jamais frapper.
- **A10** : redésigner à l'action seulement — la marque disparaîtrait jusque-là, contre B240 ; garder le seuil — l'effet se perdrait avec un allié en vie, contre B239 et B171.
- **A11** : la Puissance au nom de la cible — elle fusionnerait avec la sienne et le joueur ne saurait plus ce que le Chaman a donné.
- **A15** : `maxEffects` sans borne — aucune intention n'en veut plus de trois ; tout complément en troisième — six phrases de plus pour aucun ennemi.
- **A19** : un fil de la pastille à la marque — écarté par B240.
- **A21** : la marque sur la valeur d'escorte — la cible elle-même trahit la couronne.
- **A26** : un bouton « aller à l'acte 16 » — le champ « Acte » le fait déjà.
- **B5** : `baseDamage` au premier coup, comme le catalogue — la Décharge de la foudre jouerait 14.

**Questions P** : P1 à P3 (§2.4), à trancher par le propriétaire à la relecture (README §6.4), sur la page des prérequis et ses maquettes.
