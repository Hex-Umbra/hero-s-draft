# Vague 8 — `0.6.8` — le tier 4 : fichier de lot

> Fichier de lot de la [fiche de la vague 8](../vague_8_tier_4.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 12/12 sur `feat/v0.6.8-bestiaire-tier-4` (`f1d9333a`). Décisions acquises : le [cadrage](../../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, B237 à B244, B248 et B266 à B268 ; maquettes sur la [page des prérequis](../../../presentations/2026-12-10_vague_8_prerequis/index.html). Hors du lot : la liste « Ne pas absorber » de la fiche, B245 à B247, B249 à B265 ; les porteurs de version, déjà à `0.6.8` (exception de la fiche).
>
> **Deux parties.** Partie 1, viser un allié et le soutien : le mécanisme, sa lecture à l'écran, la pastille « +N », les outils. Partie 2, les six ennemis : fichiers, sprites, textes, et le contrôle des tirages aux actes 13 (élite), 16 et 17. **Ce fichier porte les décisions et les tâches des deux parties** ; celles de la partie 2, au §5 bis, écrites après l'implémentation de la partie 1 (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que des données, des images et leurs textes.* Chaque clé qu'elle écrit est, à la fin de la partie 1, lue par le jeu, refusée hors format au chargement, éditable, et éprouvée sur des registres de test ; les vingt-trois ennemis livrés jouent comme avant.

---

## 1. L'intention

À partir de l'acte 16 (13 en élite), six ennemis de tier 4. Le Chaman orc soigne l'allié le plus blessé ou renforce celui qui frappe le plus fort : sa pastille le dit, un médaillon à droite de la barre de sa cible la désigne, la fiche nomme la cible et dit la règle. Si la cible meurt avant qu'il agisse, le médaillon passe aussitôt à une autre. Le Docteur de la peste montre deux pastilles puis « +1 ». Aucun effet animé : le soutien se joue avec le geste, le son et les icônes d'aujourd'hui (B248). Rien ne change chez les vingt-trois ennemis d'aujourd'hui.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5, « D1 à D76 » lu « B1 à B268 »). P : la décision B reprise. Les valeurs d'exemple sont calculées le 12/12 par `EncounterSystem.scale` et `EnemyInstance.effectiveEffect` sur `assets/data/encounters.json` (combat de l'acte 16 : m 9,4 ; élite : m 14,1, ratio d'attaque 0,8 ; champion : poids 1,5 lu dans le fichier).

### 2.1. Partie 1 — viser un allié

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Où s'écrit la cible | T | Une troisième cible, `"target": "ally"` (`EnemyEffectTarget`, `enemy_intent.dart:182`), qui exige une clé `select` sur l'effet, refusée partout ailleurs : `{"rule": …, "minLost": n}`. Le sélecteur est un modèle neutre (`lib/models/data/target_selector.dart`, neuf) qui classe des candidats `EnemyInstance` : les alliés d'un soutien aujourd'hui, les ennemis du héros un jour | 4, 7 (**B239**) |
| A2 | Les règles du sélecteur | T | `most_wounded` : la plus grande part de PV perdue ; `minLost`, facultatif, de 1 à 99, en % des PV max perdus au moins ; sans `minLost`, tout candidat vivant compte, à 0 % perdu compris. `strongest` : parmi les effets `damage` de la liste courante de chaque candidat, la plus grande valeur effective × coups (`effectiveEffect`, Puissance comprise) — son plus gros coup, non une somme sur la liste. À égalité, le plus à gauche — A10 en dépend. `minLost` refusé sur `strongest` ; `random` n'est pas construit | 1 (B239, B46) |
| A3 | Qui est un allié | T | Un autre ennemi du plateau (`state.enemies`, jamais la réserve), à PV > 0, qui n'est pas un soutien — un ennemi dont une liste, phases comprises, porte un effet `ally` | 1 (B239), 4 |
| A4 | Ce qu'un effet vers un allié peut être | T | Deux lignes de `castable` (`enemy_intent.dart:254-297`), `lead` : `heal` → `ally` et `apply_status` (`might`) → `ally`. Un complément ne suivant qu'un `damage` → `hero` (`:96-102`), elles sont seules dans leur intention : une cible par intention. Ni soin de soi (la Liche, vague 9, B68), ni Armure à un allié | 1 (B46, B68) |
| A5 | Les familles | P | Le soin, famille `hp` (12 → 113 à l'acte 16) ; la Puissance donnée à un allié, famille `attack` (2 → +19 ; élite +23 ; champion +34) ; celle qu'un ennemi se donne reste `soft` (2) | **B241**, B210 |
| A6 | La clé d'une ligne de famille | T | Type, `statusId` et cible : une ligne écrit `"target": "ally"` pour un effet vers un allié, et rien sinon ; la bijection avec `castable` (`encounter_rules_data.dart:573-650`) compte la cible. Deux lignes s'ajoutent à `encounters.json` (`:61-75`) en partie 1 — sans elles le chargement refuse les lignes neuves | 5, 8 |
| A7 | Quand la cible se lit | P | À l'annonce : `rollIntent` (`combat_controller.dart:564-586`) écrit `intentTargetId` sur l'instance pour une intention qui porte un effet `ally`, nul sinon, sur le plateau qu'il reçoit, jamais sur le héros. Tous les chemins y passent : ouverture (`:115`), invocation (`:165`), entrée de la réserve (`:525`), fin de phase ennemie (`turn_phase_manager.dart:186`), debug (`debug_actions.dart:287`) | **B239**, B166 |
| A8 | La condition du Chaman | T | Une seconde clé de `when`, `has_target` : tient si le sélecteur de l'effet `ally` de l'intention trouve une cible sur le plateau du tirage, seuil compris ; refusée sur une intention sans effet `ally` ; une liste qui mêle `can_summon` et `has_target`, refusée — aucun ennemi n'en veut | 1 (B239, B166), 8 |
| A9 | Deux soigneurs | T | A3 : un soutien ne vise jamais un soutien. Les PV d'un soutien ne remontent donc par aucun soin : ce que le héros lui ôte est acquis, et un combat ne peut durer que si le héros ne frappe plus. Deux Chamans seuls n'ont pas de cible : chacun donne son Coup de bâton | 1 (B239 : « reste à la spec, classe T »), 4, 8 |
| A10 | La cible qui meurt | T | Au seul point d'écriture, le setter de `state` (`combat_controller.dart:50-55`), après les phases : un soutien dont l'intention annoncée porte un effet `ally` et dont la cible est absente, à 0 PV ou nulle en reçoit une autre par la même règle **sans son seuil** — l'intention annoncée se joue même si son motif a disparu (B171) —, ou n'en a plus. Une cible nulle compte comme absente : un soutien sans cible en cherche une à chaque écriture, et un allié entré de la réserve ou invoqué avant que le Chaman agisse devient sa cible. Carte, Feu, Poison, nettoyage des morts et debug sont couverts ; la marque suit dans la même écriture | 1 (B239, B171, B240), 5 |
| A11 | La résolution | T | `heal` : une stratégie neuve, PV + valeur, bornés aux PV max comme le vol de vie (`enemy_effect_strategies.dart:114-132`), sur la cible lue sur l'instance du lanceur ; rien sans cible ni sur une cible à 0 PV. La Puissance : `ApplyStatusStrategy` (`:70-110`) gagne le cas `ally`, `addStatus` sur la cible, source = le lanceur comme pour soi (`:84`), durée écrite. Un soin ne fait reculer aucune phase (A4 de la vague 6) | 1 (B239, B241), 5 |
| A12 | La valeur d'un effet vers un allié | T | Celle du lanceur : son `effectiveEffect`, son m, son ratio de nœud, champion compris ; le m de la cible n'y entre pas | 1 (B241 : « × le m d'attaque »), 5 |
| A13 | Le Chaman seul | P | L'effet se perd : l'action est dépensée, la pastille reste (B171), rien ne lève | **B239** |
| A14 | Le geste du soutien | P | Le signal `empower` (`enemy_action.dart:15-23`), le son de soin sur l'allié (`combat_entity.dart:773-782`), l'icône de Puissance dans sa ligne de statuts — une entrée à part de la sienne, la ligne lisant statut et source (`status_readout.dart:77`) ; ni animation, ni ancre, ni « +113 » au-dessus de l'allié | **B248** |
| A15 | Trois effets | T | `maxEffects` passe de 2 à 3 (`enemy_intent.dart:11`) : à trois effets, le deuxième et le troisième sont tous deux des `apply_status` → `hero` à durée (Poison, Faiblesse, Vulnérable), de statuts distincts ; le reste est refusé. L'interprète boucle déjà (`enemy_effect_resolver.dart:45-57`) | 1 (B243, B244), 7 |
| A16 | La sauvegarde | T | `intentTargetId` ne s'écrit pas : un combat ne se sauvegarde jamais (`SaveService`) — S4 absent | 5 |

### 2.2. Partie 1 — ce que le joueur lit, les outils

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A17 | La pastille du soin | P | Un genre neuf, `IntentKind.heal` : le cœur rose, la valeur « +113 », le libellé « Soin : +113 » | **B240**, **B266** |
| A18 | La pastille du renfort | P | Le genre `buff` d'aujourd'hui (`intent_texts.dart:103`), `trending_up`, `#E040FB`, « +19 » | **B240**, **B266** |
| A19 | La marque | P | Un médaillon à droite de la barre de la cible, symétrique de la couronne du champion (`ornament_layout.dart:154-161`, écart `championCrownGap`, `:83`), à mi-hauteur de la barre : disque sombre, anneau et icône à la couleur de la pastille (maquette : rayon 15, anneau 3, icône 20). Il compte dans `zoneRects` (`enemy_crest.dart:95-103`). Un médaillon par soutien qui la vise, vers la droite, dans l'ordre du plateau. Pas de fil | **B240** |
| A20 | La marque d'un soutien qui ne jouera pas | T | Gelé, sa pastille est barrée et grise (`intent_texts.dart:79`) : la marque prend ce gris. Sans cible, pas de marque | 1 (B240 : « à l'icône et à la couleur de cette pastille ») |
| A21 | La marque pendant la sélection du champion | T | Cachée jusqu'à l'arrêt de la couronne : le champion, souvent le plus fort, serait désigné avant la fin de la roulette | 1 (B217, B222) |
| A22 | Le « +N » | P | `IntentPips.of` (`intent_texts.dart:40-57`) rend les deux premières pastilles, puis une pastille de compte, « +N » (N = effets − 2), sans icône, à l'aspect de B267 ; même constructeur pour le plateau et la fiche ; son survol ouvre l'infobulle de l'intention | **B244**, **B267**, B6 |
| A23 | L'infobulle et la fiche | P | Elles nomment la cible, lue sur l'état courant (« Soignera Ogre bourrin de 113 PV. », A27) ; à trois effets, une phrase dit les deux statuts ; sans cible, ou une cible partie que le rendu retient encore, la phrase sans cible de B268, jamais une erreur | **B240**, **B268**, B244 |
| A24 | La règle du Chaman dans la fiche | P | Une clause par intention sous `has_target`, tirée de son sélecteur, valeur effective et seuil de la donnée, jointes par « ; sinon, », puis le repli nommé (Coup de bâton, B180) ; la règle de `can_summon` (`enemy_sheet_view.dart:174-190`) ne change pas | **B240**, **B268**, B180 |
| A25 | L'éditeur de contenu | T | `enumKeys` (`entity_descriptor.dart:706-721`) gagne `intents[].effects[].select.rule`, sous la racine et sous `phases[]` ; `target` et `when` suivent déjà leurs énumérations ; le reste, `fromJson` le refuse | 5 |
| A26 | Le menu de debug | T | Rien de neuf : le champ « Acte » de l'onglet Run (`debug_run_tab.dart:29-33`) pose l'acte, le combat suivant se compose à cet acte ; `spawnEnemy` (`debug_actions.dart:261-291`) ajoute un ennemi, cible tirée ; `setEnemyHp` blesse un allié sous le seuil | 7 |
| A27 | Le nom de la cible dans une phrase | T | Le nom nu, `getName(locale)`, comme le `{enemy}` des phrases d'intention d'aujourd'hui (`intent_tooltip.dart:88` ; « À son tour, Orc Furieux attaquera le héros… ») : « Soignera Ogre bourrin de 113 PV. » ; aucun système d'articles | 5, 8 |

### 2.3. Partie 2 — les six ennemis

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| B1 | La liste | P | Élémentaires de feu, de givre et de foudre, Chevalier spectral, Chaman orc, Docteur de la peste ; tier 4, une place chacun | **B237** |
| B2 | Les dossiers | T | `elementaire_feu`, `elementaire_givre`, `elementaire_foudre`, `chevalier_spectral`, `chaman_orc`, `docteur_peste` — la convention de `loup_ombres`, `sorciere_marais` | 5 |
| B3 | Les familles | P | Celles de B238 ; aucun champ en donnée : le dossier de `art_src/sprites/<famille>/tier_4/` et le catalogue les portent | **B238** |
| B4 | Les valeurs | P | Celles de B243 à m = 1, PV, critique, intentions ; les doses de B242 (Feu 2, Gel 5, Foudre 4, sans durée) ; Miasme : Vulnérable 1 et Faiblesse 1, deux tours chacun ; `pierce` 100 sur les deux coups du Chevalier ; ni `xp` ni `gold` (refusés, B232) | **B243**, B242 |
| B5 | `baseDamage` | T | La convention des vingt-trois : `baseDamage` ≤ le plus petit coup unique de ses listes (égal pour 22 ennemis sur 23 ; `loup_ombres` 6 pour 9) ; les six prennent l'égalité : feu 12, givre 10, foudre **10**, Chevalier 12, Chaman 9, Docteur 10. Le catalogue écrit 14 pour la foudre : un coup unique ne descend jamais sous la Puissance de frappe (`enemy_instance.dart:149`, posée de `baseDamage`, `combat_controller.dart:233`), et la Décharge se jouerait à 14 × m au lieu de 10 × m | 1 (B243) |
| B6 | Le Chaman | P | Liste sous condition : Soin 12 → allié, `most_wounded`, `minLost` 25, `has_target` ; Puissance 2 (99 tours, comme l'Orc) → allié, `strongest`, `has_target` ; Coup de bâton 9 → héros, le repli. À l'acte 16 : 395 PV, Soin 113, +19, Coup de bâton 85 | **B239**, B241, B243 |
| B7 | Les noms d'intention | P | Coup de bâton seul, que la règle cite ; les autres au libellé de leur genre | **B180** |
| B8 | Les sprites | T | `art_src/tools/export_jeu.py` depuis les six `.aseprite` de `tier_4/`, calques `Créature` et `Ombre`, à leurs canevas, relevés le 12/12 sur les `.aseprite` (206 × 346, 247 × 346, 236 × 346, 193 × 346, 222 × 346, 152 × 316 ; le catalogue donne la boîte de la figure, 8 × 16 de moins), sans retouche ; le Chevalier sans flamme du col (B248) ; puis `dart run tool/sync_assets.dart` — la recette des vagues 5 et 6 | 5, 8 |
| B9 | Les textes | P | Ceux de B268 | **B268**, B198 |
| B10 | Le contrôle des tirages | T | Sur le pool et les règles livrés : à l'élite de l'acte 13 et aux combats des actes 16 et 17, le tier 4 a un poids non nul et des candidats, chaque place tirée est remplie ; au combat de l'acte 15, jamais. Une propriété de structure, sans pourcentage livré (§6.5, règle 2). Mesuré le 12/12 : 17,9 % des tirages à l'acte 16, 31,7 % à l'acte 17, 17,9 % à l'élite de l'acte 13. Le tier 5 n'aura à écrire que ses ennemis : son ouverture est déjà dans les règles (`openingActs` `[6, 11, 16, 21]`, `encounters.json:43`) | 7 |
| B11 | Les actes du contrôle | T | Le test lit l'ouverture du tier 4 dans `openingActs` et l'avance de l'élite dans `nodeActOffsets` : il n'écrit ni 13, ni 16, ni 17, qu'un recalibrage déplacerait (README §6.5, règle 2). Né en écrivant la partie 2 | 1 (B10), 8 |
| B12 | Ce qui garde les valeurs des six | T | Aucun test neuf : la règle 2 interdit d'affirmer un chiffre livré. La revue de la tâche 7 lit les six fichiers contre B3 à B7, B13 et B268 ; les tests de structure les lisent tous, et « a m = 1 et k = 0, chaque valeur est celle du fichier » (`enemy_effect_family_test.dart:353`) rougit sur un `baseDamage` au-dessus du plus petit coup (B5). Né en écrivant la partie 2 | 1 (README §6.5) |
| B13 | L'ordre du Miasme | T | Le coup, le Vulnérable, la Faiblesse : l'ordre de B243 ; les deux premiers sont les pastilles que B244 nomme (« les dégâts, le Vulnérable, +1 »). Né en écrivant la partie 2 | 1 (B243, B244) |

### 2.4. Les questions P, tranchées

Tranchées le 12/12 par le propriétaire, « Tout recommandé » : P1 a, P2 a, P3 a, écrites au cadrage en B266, B267 et B268 (§1.31). Aucune option n'amendait une décision B (B240, B243, B244 laissaient ces choix à la spec). Les options b sont en §6.

**B266 — Les couleurs du soutien (P1 a).** B240 fixe les icônes : le cœur du soin, la flèche montante du renfort ; le « ⊖ » de la maquette du renfort (`q2_b_puissance_zoom.png`) est un défaut de police, le texte de B240 prévaut. Soin : `favorite_rounded`, `pinkAccent`, le soin des cartes (`effect_icons.json:4`), distinct du cœur vert du vol de vie. Renfort : la pastille de Puissance d'aujourd'hui, `trending_up`, `#E040FB` : la Puissance de l'Orc et le renfort du Chaman se lisent pareil, la marque seule dit l'allié.

**B267 — La pastille « +N » (P2 a).** Le fond sombre des pastilles, liseré et texte gris `#BDBDBD`, sans icône, de leur hauteur.

**B268 — Les textes neufs (P3 a).** Noms : *Fire Elemental*, *Frost Elemental*, *Lightning Elemental*, *Spectral Knight*, *Orc Shaman*, *Plague Doctor* ; Coup de bâton · *Staff Strike* ; Soin · *Heal*, « Soin : +113 » · *Heal: +113*. Infobulle : « À son tour, {ennemi} soignera {cible} de 113 PV. » · *On its turn, {enemy} will heal {target} for 113 HP.* ; « À son tour, {ennemi} donnera 19 de Puissance à {cible}. » · *…will give {target} 19 Might.* ; sans cible : « À son tour, {ennemi} n'aura plus d'allié à soutenir. » · *…will have no ally left to support.* ; trois effets : « …et lui posera 1 Vulnérable et 1 Faiblesse. » · *…and apply 1 Vulnerable and 1 Weakness.* La fiche, de même sans « À son tour » (« Soignera Ogre bourrin de 113 PV. », le nom nu, A27). Règle : « Soigne l'allié le plus blessé, s'il a perdu au moins 25 % de ses PV ; sinon, Puissance +19 à l'allié qui frappe le plus fort ; sans allié, Coup de bâton 85. » · *Heals the most wounded ally, if it has lost at least 25% of its HP; otherwise, Might +19 to the ally that hits hardest; with no ally, Staff Strike 85.*

## 3. Ce qui ne doit pas changer

Lignes de la table re-mesurées le 12/12 après la partie 1 ; celles de ce paragraphe et de la liste, d'avant elle. Aucun de ces tests ne se réécrit ; trois parcours (`:507`, `:378`, `:1137`) s'étendent aux lignes neuves sans perdre un cas, dans la tâche qui les ajoute. Trois tests se remplacent dans la tâche qui change ce qu'ils gardent, et gardent ensuite une règle :

- « trois effets sont refuses ; maxEffects vaut 2 » (`enemy_intent_test.dart:322`), tâche 1 → la règle des trois effets (A15) ;
- le cas « une cible inconnue » de « une cle ou une cible fautive est refusee, nommee » (`enemy_intent_test.dart:52-55`), qui attend « cible `ally` inconnue », tâche 1 → une cible hors de l'énumération reste refusée (`"allies"`), `ally` sans `select` aussi ;
- « les types, cibles et statuts d un effet d intention sont des enumerations imbriquees » (`content_editor/entity_descriptor_test.dart:530`), aux listes exactes : `heal` et `ally` en tâche 1, `has_target` en tâche 2 → l'éditeur suit les énumérations du format.

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Le cycle, le tirage, la condition d'invocation | `combat_controller_test.dart` : « cycle inchange : le pas suivant, modulo » (`:1533`), « pondere : frequences 2/3 et 1/3 sur 3000 tirages » (`:1518`), « condition en fin de phase : deux invoques vivants, il mord » (`:1566`), « la condition ne lit ni l armure ni les statuts du heros » (`:1637`) |
| Une intention annoncée ne change plus (B171) | `combat_controller_test.dart` : « B171 : un invoque tue au tour du heros ne retire pas l intention… » (`:1575`) |
| Une phase ne recule pas sous un soin | `combat_controller_test.dart` : « des PV rendus au-dessus du seuil ne ramenent pas la phase » (`:1863`) ; `phase_rules_test.dart` : « rien ne recule… » (`:70`) |
| La Puissance qu'un ennemi se donne reste douce (B210) | `enemy_effect_family_test.dart` : « famille douce : Gel, Foudre, Puissance… » (`:125`) |
| La famille PV | `enemy_effect_family_test.dart` : « famille PV : degats et Armure suivent m » (`:51`) |
| La Puissance de l'Orc, le vol de vie | `enemy_effect_resolver_test.dart` : « apply_status : la Puissance au nom de la donnee, 99 tours » (`:135`), « deux Puissances fusionnent en une entree » (`:147`), « lifesteal : borne aux PV max » (`:296`) |
| Chaque ligne a sa stratégie, sa famille, ses lecteurs | `enemy_effect_resolver_test.dart` : « chaque ligne de castable a sa strategie… » (`:641`) ; `encounter_rules_data_test.dart` : « chaque ligne de castable a sa famille… » (`:378`) ; `enemy_intent_test.dart` : « chaque ligne de castable est lue par tous les lecteurs » (`:1490`), « chaque intention et chaque trait de chaque ennemi livre sont lus » (`:1650`) |
| La règle de `can_summon` dans la fiche | `enemy_sheet_view_test.dart` : « regle conditionnelle : Morsure 6 seul… » (`:119`), « max 1 : Invoque s il n a pas de Squelette… » (`:167`) |
| Le journal : un soin d'ennemi n'est pas consigné, comme le vol de vie (`CombatTally.observeEnemies`, `lib/game/systems/journal/combat_tally.dart:95-117`, ne compte que les PV perdus) | Aucun test neuf : point du cahier des tests manuels (tâche 8) |
| L'ordre de la phase ennemie | `enemy_phase_sequence_test.dart` : « l ordre est celui du plateau au premier pas », « un ennemi gele rend frozen… », « un ennemi parti avant son tour ne joue pas » |
| L'invocation | `summon_test.dart` : les « invariant 1 » à « invariant 5 » et « invariant 7 » |
| Le champion et sa vue d'escorte | `test/encounter_system_test.dart` : « le champion est un entrant, et chacun peut l etre (B217) » ; `champion_reveal_test.dart` : « l instance n est pas ecrite » |
| L'ouverture d'un tier | `test/encounter_system_test.dart` : « un tier pese 0 a l ouverture − 1, la moitie… » (`:375`), « l elite et le boss lisent les tiers trois actes en avance… » (`:403`), « un tier sans ennemi qui tienne ne se tire pas » (`:479`) |
| Le coup perçant | `enemy_effect_resolver_test.dart` : « coup percant a 100 : 11 contre 12 d armure… » |
| Le chargement, l'éditeur, le debug | `real_bundle_load_test.dart` : « le registre se charge entierement depuis le vrai bundle » ; `content_editor/shipped_entities_round_trip_test.dart` ; `debug_actions_test.dart` : « hors d une run debug, aucune action n ecrit rien », « spawnEnemy s arrete a six ennemis… » |

## 4. Les risques

1. **La tâche à risque de la fiche — la cible.** Choisie à l'annonce, elle peut mourir au tour du héros ou sous le Feu du début de phase, le Chaman rester seul, et deux soigneurs tenir un combat sans fin ; un chemin d'annonce oublié laisse un soutien sans cible, un soin peut relever un ennemi à 0 PV que le nettoyage n'a pas encore ôté. → **Tâche 2**, revue ; la résolution (A11), tâche 1.
2. **La famille se trompe de ligne** : le renfort lu doux (+2 au lieu de +19), ou la Puissance de l'Orc passée à l'attaque ; suite verte, aucun ennemi livré n'en donnant. → **Tâche 1**.
3. **Un lecteur suppose deux effets au plus** (`_explanation`, `intent_texts.dart:204` ; `_sentence`, `enemy_sheet_view.dart:274`) : la phrase du Miasme perd ses deux altérations — à trois effets, elle retombe sur l'attaque seule, sans lever. → **Tâche 3**.
4. **La marque ment** : un rendu qui retient un état ancien (l'animation d'une carte) nomme une cible partie ; la roulette du champion se trahit ; à cinq ennemis, le médaillon touche le voisin ; gelé, il reste en couleur. Aucun test d'écran (§6.5). → **Tâche 4**, revue.
5. **L'éditeur réécrit mal un soutien** : `select` perdu ou réordonné. → **Tâche 5**.

## 5. Les tâches — partie 1, faites

Les tâches 1 à 5 — le format, la résolution et les aiguillages de `ally` et `heal`, la cible et le soutien (à risque, revue), ce que le joueur lit, l'affichage (revue), les outils — sont faites : six commits (`43fbf39e..76310561`), cinq de tâche et la correction de la revue d'ensemble, 2 161 → 2 187 tests, `dart analyze` propre ; revues des tâches 2 et 4 approuvées sans constat important, revue d'ensemble « prête avec corrections », cinq constats mineurs corrigés. Leurs fichiers, leurs tests et les choix de l'implémentation sont au [compte rendu](../../../superpowers/reports/2026-12-12-bestiaire-vague-8-compte-rendu.md), §2.2 ; leurs points du cahier des tests manuels, qui demandent le vrai Chaman, passent à la tâche 8.

## 5 bis. Les tâches — partie 2

Écrites sur `58c531a7`, la partie 1 faite. Tests avant les données ; chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert, après `rm -rf build/unit_test_assets`. Rien sous `lib/` ni `art_src/` : des données, des images, leurs textes et les comptes des tests (l'invariant). **La tâche à risque de la partie est la tâche 7, revue que le rédacteur propose** : aucun test n'affirme une valeur livrée (B12), et le premier soutien livré peut se jouer faux sans rien lever — un seuil, une règle, une durée ou un ordre mal écrits ne se voient qu'au test du propriétaire. Les tâches 6 et 8, sans revue.

### Tâche 6 — Les six sprites

- **Fichiers** : `sprite.png` et `sprite_shadow.png` des six dossiers de B2, sous `assets/data/enemies/` ; `pubspec.yaml` ; `test/unit/referential_integrity_test.dart`, `test/unit/real_bundle_load_test.dart`.
- **Comportement** : B2, B8. Depuis `art_src/tools/`, par source : `python export_jeu.py ../sprites/<famille>/tier_4/<id>.aseprite ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <LxH>`, puis `--calques Ombre` vers `sprite_shadow.png` ; familles `elementaire` (les trois Élémentaires), `chevalier`, `orc`, `peste`. Une taille refusée arrête la tâche, sans retouche. Puis `dart run tool/sync_assets.dart` : six lignes. Sans `enemy.json`, le chargeur ignore les six dossiers. À blanc le 12/12, hors du dépôt, les douze images sortent à leur canevas et passent la règle stricte.
- **Tests** : `referential_integrity_test.dart` — « les sprites des tiers 2 à 4 : la regle stricte, sans tolerance, et leur canevas » (`:653`, le tier 4 ajouté à sa table) ; `real_bundle_load_test.dart` — « les images d entites sont declarees, pas seulement presentes » (`:82`), les six ids ajoutés.
- **Vérification** : `flutter test test/unit/referential_integrity_test.dart test/unit/real_bundle_load_test.dart test/unit/asset_path_convention_test.dart test/unit/sync_assets_test.dart` ; `dart run tool/sync_assets.dart --check` → 0 ; `git status --short -- art_src` vide.

### Tâche 7 — Les six ennemis (à risque, revue)

- **Fichiers** : les six `enemy.json` de B2 ; `test/unit/real_bundle_load_test.dart`, `test/unit/audio/audio_catalogue_test.dart`, `test/unit/flame_image_prefix_test.dart`.
- **Comportement** : B1, B3 à B7, B9, B13. Sur le modèle de `sorciere_marais/enemy.json` (un coup suivi d'une altération) et de `chevalier_dechu/enemy.json` (`pierce`) : `tier` 4, une place (sans clé `place`), les PV, la critique et les intentions de B4, `baseDamage` de B5 ; chaque Élémentaire, un cycle de deux coups suivis de sa charge, sans durée ; le Chevalier, `pierce` 100 sur ses deux coups ; le Docteur, le Miasme (B13) puis la Canne ; le Chaman, la liste de B6 — `select` sur chaque effet `ally`, `minLost` 25 sur le soin seul, `has_target` sur les deux, le Coup de bâton en dernier, sans condition. Seul le Coup de bâton porte `name_fr`/`name_en` (B7) ; les noms de B268. Ni `xp`, ni `gold`, ni phase, ni trait.
- **Tests** : aucun neuf (B12). Les comptes : 162 → 168 fichiers d'entité (`real_bundle_load_test.dart:25`), 23 → 29 ennemis (`:64`, `:150`) ; 115 → 121 fichiers de contenu (`audio/audio_catalogue_test.dart:53`, sa raison `:55`) ; 60 → 72 images (`flame_image_prefix_test.dart:56`, `:69`, le commentaire `:64-67` : trente-trois sprites et trente-trois ombres). Gardent les six sans les nommer : « chaque intention et chaque trait de chaque ennemi livre sont lus » (`enemy_intent_test.dart:1650`), « a m = 1 et k = 0, chaque valeur est celle du fichier » (`enemy_effect_family_test.dart:353`), « …chaque fichier livre se modifie a l identique » (`content_editor/shipped_entities_round_trip_test.dart:71`), les deux tests de `entity_id_convention_test.dart`, « les regles des rencontres se chargent, un acte d ouverture par tier livre » (`real_bundle_load_test.dart:177`).
- **Vérification** : `flutter test test/unit/real_bundle_load_test.dart test/unit/audio/audio_catalogue_test.dart test/unit/flame_image_prefix_test.dart test/unit/enemy_intent_test.dart test/unit/enemy_effect_family_test.dart test/unit/enemy_phase_data_test.dart test/unit/entity_id_convention_test.dart test/unit/referential_integrity_test.dart test/unit/content_editor/shipped_entities_round_trip_test.dart` ; la revue lit les six fichiers contre B3 à B7, B13 et B268.

### Tâche 8 — Les tirages, et le cahier sur les vrais fichiers

- **Fichiers** : `test/encounter_system_test.dart`.
- **Comportement** : B10, B11 ; aucun code, aucune donnée.
- **Tests** : `encounter_system_test.dart`, groupe « La place et le plateau », sur le pool et les règles livrés, comme « le Rat livre vient seul… » (`:1136`) — « le tier 4 livre se tire des son ouverture : au combat de l acte d ouverture et du suivant, et a l elite qui la lit en avance, un ennemi de tier 4 sort sur N graines et chaque composition remplit ses places ; au combat de l acte d avant, jamais », les actes lus dans les règles (B11).
- **Au cahier des tests manuels** (`docs/superpowers/reports/<date>-bestiaire-vague-8-tests-manuels.md`, écrit à la clôture), FR et EN, aux actes 16 et 21 (champ « Acte » puis combat, ou `spawnEnemy`) : les six dans l'arc — sprite, ombre, marque du tier 4, le Chevalier au col vide (B248) ; la charge de chaque Élémentaire à chaque coup, aux doses de B242 ; les deux coups du Chevalier contre de l'Armure ; le Miasme, deux pastilles puis « +1 », au plateau et à la fiche, et sa phrase des deux statuts ; le Chaman — sa règle dans la fiche, le soin au plus blessé passé le seuil, sinon le renfort au plus fort, seul le Coup de bâton, aux valeurs de B6 ; pastille et marque, la marque qui passe à une autre cible quand la sienne meurt, grise sous le Gel, deux Chamans sur un même allié, à cinq ennemis à côté d'un voisin large, sur un champion après l'arrêt de la couronne et jamais avant (élite de l'acte 13) ; le journal d'un combat avec un Chaman ne compte aucun soin (§3).
- **Vérification** : `flutter test test/encounter_system_test.dart`.

**Fin de la partie 2** : `dart analyze` sans aucun problème, `flutter test` vert, `dart run tool/sync_assets.dart --check` à 0, `git diff --stat 58c531a7 -- lib art_src assets/data/encounters.json` vide.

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
- **B11** : 13, 16 et 17 écrits dans le test — il rougirait au recalibrage d'une ouverture.
- **B12** : un test des valeurs de chaque ennemi, comme la vague 6 — contraire à la règle 2 depuis le 09/12.
- **B266** (P1 b) : le renfort en `orangeAccent`, la couleur du statut Puissance — un second aspect pour un même genre.
- **B267** (P2 b) : l'aspect ambre et or du « +N » des statuts (`ornament_paint.dart:129-142`) — il se confond avec la ligne des statuts.
- **B268** (P3 b) : la règle de la maquette, « un quart » et « seul » — le seuil est une donnée (B239), « seul » est faux quand l'allié restant est un soutien (A9).
- **A27** : un article devant le nom (« l'Ogre bourrin ») — aucune phrase d'intention n'en met, il faudrait un système d'articles.
