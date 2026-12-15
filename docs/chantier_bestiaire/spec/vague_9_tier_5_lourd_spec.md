# Vague 9 — `0.6.9` — le tier 5 : fichier de lot

> Fichier de lot de la [fiche de la vague 9](../vague_9_tier_5.md) ([README](../README.md) §6.3). **Poids : lourd — S1, S2, S3, S5, S7.** Écrit le 15/12 sur `feat/v0.6.9-bestiaire-tier-5` (`ebc0011b`). Décisions acquises : le [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, B273 à B286 ; maquettes sur la [page des prérequis](../../presentations/2026-12-15_vague_9_prerequis/index.html). Hors du lot : « Ne pas absorber » de la fiche, et le vieillissement d'une Puissance de 99 tours (`entity_stats.dart:174-187`).
>
> **Deux parties.** Partie 1 : le soin de soi, l'élan, la marque, leur lecture à l'écran, les outils. Partie 2, les cinq ennemis : fichiers, sprites, textes, tirages. **Ce fichier porte les décisions des deux parties et les tâches de la partie 1** ; celles de la partie 2 s'écriront après son implémentation (README §6.2).
>
> **L'invariant qui fixe l'ordre** : *la partie 2 n'écrit que des données, des images, leurs textes et des comptes de tests.* Chaque clé qu'elle écrit est, à la fin de la partie 1, lue par le jeu, refusée hors format au chargement, éditable, et éprouvée sur des registres de test ; les vingt-neuf ennemis livrés jouent comme avant.

---

## 1. L'intention

À partir de l'acte 21 (18 en élite et au boss), cinq ennemis de tier 5. La Liche se soigne un tour sur quatre. Le Bourreau lève sa hache : un sablier montre le coup un tour plus tôt. Le Cavalier pose une marque qui frappe à la fin du deuxième tour du héros : une languette dit combien, un médaillon à droite de sa barre dit quand, et l'Armure de ce tour l'arrête. Le Golem moine change d'élément puis médite ; le Démon se relève, puis se déchaîne. Aucun effet animé.

## 2. Les décisions

T : tranchée par les huit filtres (orchestration §5), confirmée par l'orchestrateur le 15/12. P : la décision B reprise. Les valeurs d'exemple : combat de l'acte 21 (m 19), puis élite de l'acte 18 (m 18,9, attaque 15,1), calculées le 15/12 sur `encounters.json`.

### 2.1. Partie 1 — les mécanismes

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A1 | Le soin de soi | T | `heal` → `self`, une ligne `lead` de `castable` (`enemy_intent.dart:300-352`), seule dans son intention, sans `select`. La stratégie du soin (`enemy_effect_strategies.dart:151-168`) lit sa cible sur l'effet : le lanceur, ou l'allié visé. Borné aux PV max : à pleine vie, perdu ; aucune phase ne recule | 1 (**B279**), 5 |
| A2 | Sa famille | P | `hp`, comme l'Armure (12 → 228 ; élite 227) : une ligne `heal` sans cible dans `encounters.json`, à côté de celle de l'allié | **B279**, B210, B241 |
| A3 | La Liche est-elle un soutien | T | Non, sans rien écrire : `isSupport` ne regarde que la cible `ally` (`enemy_data.dart:154-157`). Un Chaman peut donc la soigner | 1 (B239, B279) |
| A4 | Le type de l'élan | T | Un type neuf, `wind_up` → `self`, `lead`, seul dans son intention. **Ni `value`, ni autre champ** : son montant est celui du coup qui suit ; écrit deux fois, il divergerait. Sa ligne de famille est `asWritten`, `value` y étant exigée (`encounter_rules_data.dart:654-656`). Rien n'y nomme le Bourreau : un boss le reprendra | 1 (**B278**), 4 |
| A5 | Le coup que l'élan lit | T | L'intention du pas, que l'annonce a déjà avancé (`combat_controller.dart:574-578`), dans la liste de la phase courante ; son premier effet, à sa valeur effective et ses coups. **Recalculé à chaque lecture**, jamais figé : un renfort reçu entre les deux tours monte la pastille, comme celle d'un coup (`enemy_instance.dart:143-150`). Cité par une ligne de phase (`enemy_sheet_view.dart:291-313`), un élan lit l'intention qui le suit dans cette liste-là | 1 (B278), 6 |
| A6 | Les élans refusés au chargement | T | En dernière position d'une liste ; hors d'un cycle (`weight`, `when`) ; sans un `damage` → `hero` en tête de l'intention suivante ; et, si une liste porte un élan, toute phase **ultérieure** qui n'est pas un cycle ouvrant par un tel coup : tirée ou sous condition, sa première annonce ne se connaît pas d'avance (`combat_controller.dart:579-587`) | 4, 6 |
| A7 | L'élan et un passage de phase | T | L'élan annoncé se joue (B189) ; le pas revient à 0 sur la liste neuve (`phase_rules.dart:34`) : il montre aussitôt son premier coup, celui qui viendra. A6 le garantit : la liste neuve est un cycle qui ouvre par un coup | 1 (B189), 6 |
| A8 | L'élan et le Gel | T | La règle d'aujourd'hui : l'ennemi gelé perd son action (`turn_phase_manager.dart:206-211`), son cycle avance quand même (`:181-189`). Gelé au tour du coup, le coup est perdu et l'élan revient ; gelé au tour de l'élan, le coup vient : l'élan n'est qu'une annonce | 1 (B278 : « comme pour tout ennemi »), 8 |
| A9 | Ce que fait l'élan | T | Rien dans l'état : une stratégie sans écriture, la table gardant une stratégie par ligne. `strongest` voit déjà l'Exécution : `strikeOf` lit toute la liste (`support_rules.dart:38-49`) | 5, 1 (B239) |
| A10 | La forme de la marque | T | `apply_status`, `statusId` `mark`, vers `hero`, `lead`, seul ; `value`, le montant ; `duration`, exigée, au moins 1 : **les tours du porteur au bout desquels elle frappe**. `EffectResolver.createStatus` (`effect_resolver.dart:24`) la connaît : une carte l'écrira dans le même format ; aucune n'est construite | 1 (**B276**), 4 |
| A11 | Deux marques | T | Une troisième famille, à côté de `periodic` et `lasting` (`status_effect.dart:6-20`) : les statuts à échéance. `mergesWith` (`:124`) est faux pour elle, même entre deux marques du même Cavalier : deux entrées, chacune son montant et sa date. `tickStatuses` ne la vieillit avec aucune des deux autres, **et son retrait des expirés se borne à la famille demandée** : il porte aujourd'hui sur tous les statuts (`entity_stats.dart:184`) et effacerait une marque à 0 qui attend son pas. Rien d'autre n'en dépend : les charges naissent à 1 sans vieillir (`charge_rules.dart:124`), et aucun statut ne se pose à 0 | 1 (B276), 5 |
| A37 | La riposte et la marque | T | La riposte ne l'admet pas : `RiposteTrait.castable`, qui prend tout `apply_status` → `hero` (`enemy_trait.dart:258-261`), l'exclut ; refusée au chargement, absente de l'éditeur | 5, 7 |
| A12 | Son échéance | T | Elle ne compte que les fins de tour de **son porteur** : posée en phase ennemie avec 2, elle passe à 1 à la fin du tour suivant, et frappe à la fin de celui d'après | 1 (B276) |
| A13 | Sa place dans la fin du tour | T | Après le passif et les reliques de fin de tour (`game_screen.dart:569`), dont l'Armure compte ; avant le vieillissement des durables, la première vague du Feu, les statuts ennemis et les actions. | 1 (B276, B167) |
| A14 | Un pas par marque | T | `StateSyncSystem` ne montre que le dernier état d'une image (`state_sync_system.dart:29-38`) : deux marques écrites d'un trait feraient un seul nombre. Le contrôleur offre **un pas qui frappe la prochaine marque due et dit s'il y en avait une** ; la scène le rejoue, une pause entre deux, avant `onStartEnemyTurn` (`heros_draft_game.dart:1353`), comme les vagues du Feu. **Le décompte tombe une fois par tour**, à l'ouverture de la phase. `startEnemyTurn` appelé seul solde d'abord les marques dues. Ordre : celui de la pose | 5, 6 |
| A15 | Comment elle frappe | T | L'Armure puis les PV, par `EntityStats.takeDamage` (`entity_stats.dart:233`), hors de `DamagePipeline` et de `RunController.takeDamage` (`run_controller.dart:482`) : ni critique, ni Vulnérable, ni Foudre, ni *Ferveur*, ni relique d'un coup reçu, ni esquive, riposte ou vol de vie — **la règle du Poison et du Feu du héros** (`run_controller.dart:640`) | 1 (B276), 8 |
| A16 | La famille de son montant | P | `value` : `attack` (18 → 342 ; élite 272 ; champion 408) ; `duration` : `asWritten` | **B281**, B276 |
| A17 | Ce que l'état du Cavalier change | P | La Puissance qu'il a reçue s'ajoute, comme à un coup ; sa Faiblesse, au moment de la pose, la réduit au même barème. Puis le montant est figé | **B283**, B276, B281 |
| A18 | Le Cavalier gelé, mort, parti | T | Gelé au tour de la marque, il n'en pose pas (A8). Mort, ses marques restent et frappent | 1 (B276) |
| A19 | Le plus gros coup d'un Cavalier | T | Sa Charge : `strikeOf` ne lit que `damage`, et la marque n'est pas un coup | 1 (B239) |
| A20 | La mort sous la marque | T | Comme sous un coup : `isDead` (`run_controller.dart:111`), l'écran de mort (`game_screen.dart:725`), le journal et la sauvegarde suivent seuls. **Mais elle tombe avant le Feu et les statuts ennemis**, un cas neuf : `startEnemyTurn`, que la scène appelle juste après la marque, `resolveNextFireWave` et `resolveEnemyStatuses` (`turn_phase_manager.dart:116`, `:134`, `:151`) n'ont pas de garde, et `cleanDeadEnemies` déclare la victoire sans regarder le héros (`combat_controller.dart:537-547`) ; un dernier ennemi en feu ouvrirait les récompenses d'un mort (`game_screen.dart:615-620`). Le combat fini (`isCombatOver`, `combat_controller.dart:145`), aucun des trois n'écrit plus, et les deux premiers rendent faux, « pas de vague » | 1 (ADR-122), 5 |
| A21 | Le dernier ennemi déjà mort | T | Même garde sur le pas de la marque : rien ne frappe. Une marque non mortelle, puis le Feu qui tue le dernier ennemi : victoire ordinaire | 1 (B276, ADR-122) |
| A22 | Ce qui l'efface | T | `clearCombatEffects`, déjà appelé à la fin du combat (`map_progression_manager.dart:38`) et au début du suivant (`run_controller.dart:595`). Aucun effet du jeu ne retire une altération | 1 (B276), 7 |
| A23 | Sur un ennemi | T | La même règle, par la même fonction pure, à la fin de sa phase (`endEnemyTurn`, `turn_phase_manager.dart:176`) : son Armure l'absorbe, les morts sont nettoyés **avant** le tirage, qui n'a pas lieu si le combat est fini. Éprouvée sur fixtures ; ni carte, ni médaillon d'ennemi | 1 (B276 : « symétrique »), 7 |
| A24 | Le journal | T | Le coup y entre avant son écriture, la phase ennemie déjà ouverte (`run_controller.dart:488-494`) : il compte au pic (`combat_tally.dart:128`) et à l'usure, dans `other`. L'ouverture de la phase et la retombée de l'Armure ennemie restent **une seule écriture** (`turn_phase_manager.dart:117-127`), sinon cette Armure passerait pour absorbée (`combat_tally.dart:112`) | 1 (B212, B213), 5 |

### 2.2. Partie 1 — ce que le joueur lit, les outils

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| A25 | La pastille du soin de soi | P | Le genre `heal` d'aujourd'hui : cœur rose, « +228 » ; sa phrase propre, sinon la Liche « n'a plus d'allié » (`intent_texts.dart:342-343`) | **B279**, B266 |
| A26 | La pastille de la marque | P | Un genre neuf : `crisis_alert_rounded`, `#FF5252`, le montant nu (« 342 ») ; l'infobulle dit le délai | **B277** |
| A27 | La pastille de l'élan | P | Un genre neuf : `hourglass_top_rounded`, ambre `#FFBF40`, le montant nu (« 570 », « 3×2 » à plusieurs coups). Le sablier de l'attente (`intent_texts.dart:64`) est blanc à 30 %, sans nombre | **B278** |
| A28 | Le nom de l'élan | P | Le `name_fr` ou `name_en` de l'intention titre l'infobulle, avec sa valeur (« Hache levée : 570 »), et la fiche, sans elle (« Hache levée », la pastille à côté portant le nombre) ; sans nom, « Élan ». Pour l'élan seul : ailleurs, le libellé du genre reste (B180) | **B286**, B278 |
| A29 | La languette de la marque | P | 💀, le montant en rouge, côté droit (`status_readout.dart:110-113`) ; les marques **en tête** de ce côté, la plus proche d'abord : au-delà de trois, une languette passe sous « +N » (`status_tabs.dart:24-26`) | **B277** |
| A30 | Le médaillon | P | À droite de la barre du héros, centre à 24 px réf de son bord, à mi-hauteur : rayon 18, cerne d'encre 2, anneau 3, les tours restants (20) ; ambre `#FFBF40` sur fond sombre, rouge `#FF5252` sur fond rouge sombre au dernier tour ; à plusieurs marques, la plus proche. Une marque due qui attend son pas se lit encore « 1 ». Le peintre du médaillon de soutien (`ornament_paint.dart:24-55`) se généralise ; il compte dans `zoneRects` (`hero_crest.dart:47`) | **B277** |
| A31 | Le coup à l'écran | P | Les nombres flottants d'aujourd'hui, « 🛡️ −260 » puis « 💀 −82 », préfixés comme le 🧪 du Poison (`floating_text.dart:71`) ; secousse et son d'un coup. `HeroCard` le reconnaît comme son Feu (`hero_card.dart:195`), à la marque partie dans la même écriture | **B277** (`q3_deroule.png`), B282 |
| A32 | La fiche du héros | P | Parmi les altérations : « 💀 Marque 342 · encore 2 tours » et, dessous, sa ligne d'aide, comme toute altération (`SheetEntry.hint`, `enemy_sheet_view.dart:14-30`) | **B277**, B113 |
| A33 | Le geste de la marque et de l'élan | P | La marque : geste et son de l'attaque (`EnemyActionCue.strike`), comme le Brise-armure (`enemy_action.dart:20`). L'élan : le renfort d'aujourd'hui | **B285**, B282 |
| A34 | L'éditeur de contenu | T | Rien à écrire : types, cibles et statuts suivent `castable` (`entity_descriptor.dart:706-717`) | 5 |
| A35 | Le menu de debug | T | Une section « Marque » : un bouton par porteur, héros et ennemis, qui pose 20 à deux tours par `createStatus`. L'acte et l'ajout d'un ennemi existent déjà (`debug_actions.dart:261`) | 7, 8 |
| A36 | Le nombre annoncé, le nombre posé | T | La pastille, l'infobulle et la fiche de l'ennemi disent le même nombre, l'intention effective : la Puissance y est, la Faiblesse non ; la languette et la fiche du héros disent le montant posé. Un renfort joué dans la même phase avant la pose compte : l'action relit l'ennemi (`turn_phase_manager.dart:204-213`) | 1 (**B283**) |

### 2.3. Partie 2 — les cinq ennemis

| # | Question | Cl. | Choix — raison | Filtre / B |
|:---:|:---|:---:|:---|:---|
| C1 | La liste, les noms, les familles | P | Ceux de B274 et B275 ; tier 5, une place ; la famille ne s'écrit pas en donnée | **B273** à **B275** |
| C2 | Les dossiers | T | `liche_mineure`, `bourreau`, `cavalier_mort`, `golem_moine`, `demon_enchaine` ; l'id suit le nom en jeu, seul `art_src/` garde `golem_runique` | 5, 1 (B275) |
| C3 | Les valeurs | P | Celles de B281 à m = 1 ; ni `xp` ni `gold` ; `pierce` 100 pour la Lance d'âme ; `duration` 2 pour la marque ; l'esquive 15, comme le trait du Kobold éclaireur | **B281**, B276 |
| C4 | `baseDamage` | T | Le plus petit coup unique de toutes ses listes, sinon ce coup se jouerait à la Puissance de frappe (`enemy_instance.dart:149`, `combat_controller.dart:233`) : **Liche 16**, Bourreau 30, **Cavalier 15**, Golem 14, **Démon 10**. Le catalogue écrit 22, 18 et 24 : à l'acte 21, la Lance d'âme jouerait 418 au lieu de 304, la Charge 342 au lieu de 285, le Coup de chaîne 456 au lieu de 190. Ni la marque, ni les Griffes, à deux coups, n'ont ce plancher | 1 (B281) |
| C5 | Le Bourreau | P | Un cycle de deux : l'élan, puis 30. Acte 21 : 1 900 PV, 570 | **B278**, B281 |
| C6 | Le Cavalier | P | Un cycle de deux : la marque, puis la Charge ; seul, sa marque frappe avant qu'il pose la suivante. Acte 21 : 1 140 PV, 342, 285 | **B276**, B281 |
| C7 | La Liche, le Golem | P | Deux cycles de quatre. Acte 21 : Liche 1 178 PV, Armure 304, 418, soin 228, 304 perçants ; Golem 1 254 PV, 266 + Feu 9, 266 + Gel 6, 266 + Foudre 5, Armure 304 | **B279**, **B274**, B281 |
| C8 | Le Démon | P | Une racine et deux phases, `below` 67 puis 34, chacune son sprite ; icônes ⛓️ et 💥. Acte 21 : 1 368 PV ; 190, puis 285, puis 209×2 et 456. Les phases de la vague 6 suffisent : un coup qui franchit les deux seuils mène à la dernière, **avec son seul cri** (`phase_rules.dart:12-21`, `enemy_card.dart:409-424`), l'annonce se joue (B189), l'arc et la barre suivent la taille (`enemy_card.dart:455-460`) | **B280** |
| C9 | 💥 | P | Repris de la maquette, bien que « 💥 CRIT » précède un coup critique (`floating_text.dart:71`) : texte et couleur les séparent | **B280** |
| C10 | Les noms d'intention | P | Hache levée (A28), et ceux que les lignes de phase citent : Coup de cornes, Griffes, Ruée. Les autres gardent le libellé de leur genre, malgré `q6_fiches.png`, qui titre « Coup de chaîne » | **B180**, B280 |
| C11 | Les sprites | T | `export_jeu.py` sur les sept `.aseprite` de `tier_5/`, calques `Créature` et `Ombre`, aux canevas relevés le 15/12 : Liche 263 × 376, Bourreau 251 × 406, Cavalier 239 × 406, Golem 199 × 256, Démon 161 × 256 (à genoux, `sprite.png`), 110 × 286 (debout), 222 × 346 (déchaîné) ; puis `dart run tool/sync_assets.dart` | 5, 8 |
| C12 | Le Golem sans ombre | T | Comme l'Élémentaire de foudre (`543de063`) : `shadowPath` désigne un PNG transparent à son canevas ; le calque `Ombre` de `golem_runique.aseprite` est déjà vide. Le test strict l'admet par son nom (`referential_integrity_test.dart:691-693`) | 5, 8 |
| C13 | Le contrôle des tirages | T | Le test du tier 4 (`test/encounter_system_test.dart:1166`) s'étend au tier 5, les actes lus dans `tierOpeningActs` et `nodeActOffsets` ; aucun chiffre livré. `openingActs` porte déjà 21 ; mesuré, le tier 5 fait 16,3 % des tirages à l'acte 21 | 1 (B273, B60) |
| C14 | Ce qui garde les valeurs | T | Aucun test neuf (§6.5, règle 2) : « a m = 1 et k = 0, chaque valeur est celle du fichier » rougit sur un `baseDamage` trop haut ; la revue lit les cinq fichiers contre C1 à C10 | 1 |
| C15 | Les textes | P | Ceux du §2.4 | **B284**, B275, B280 |
| C16 | Les épées d'un renfort au-dessus d'un très grand ennemi | T | Elles sortent par le haut de l'écran en une demi-seconde (le Bourreau qui lève sa hache, un Cavalier renforcé) : un point du cahier des tests manuels de la partie 2, constat à regarder, sans correction prévue | 1 (B282, B285), 7 |

### 2.4. Les textes retenus

Tous les textes neufs (B284 ; [page des questions](../../presentations/2026-12-15_vague_9_questions_lot/index.html)). Trois règles, relevées dans l'ARB :

- **La fiche dit l'infobulle sans « À son tour, {ennemi} »** · *On its turn, {enemy}*, la majuscule au verbe (`sheetIntentAttack`, `sheetIntentHeal`…).
- **Les espaces sont ordinaires**, devant « ; », « : » et « PV » : aucun des deux ARB n'a d'insécable. Une exception : le « ; » de la ligne d'aide de la marque, que sa maquette a montré seul en début de ligne, suit une espace insécable (U+00A0).
- Le français accorde « dégât » (`{value, plural, =1{1 dégât} other{…}}`). Les rangs passent par un `select` sur le nombre, comme `sheetIntentRuleConditional` : la donnée admet tout délai d'au moins 1.

| Où | Français | English |
|:---|:---|:---|
| Marque, son nom (pastille, fiches, `statusName`) | Marque | *Mark* |
| — titre de l'infobulle | Marque : 342 | *Mark: 342* |
| — infobulle | À son tour, {ennemi} marquera le héros : 342 dégâts à la fin du deuxième tour du héros. | *On its turn, {enemy} will mark the hero: 342 damage at the end of their second turn.* |
| — délai de 1 ; de n > 2 | … du prochain tour du héros ; … du {n}e tour du héros | *… their next turn* ; *… their third turn*, puis *{n}th* |
| — fiche de l'ennemi | Marquera le héros : 342 dégâts à la fin du deuxième tour du héros. | *Will mark the hero: 342 damage at the end of their second turn.* |
| — ligne d'aide, fiche du porteur | Frappera pour 342 dégâts à la fin de son 2e tour, celui-ci compris ; l'Armure l'absorbe. | *Will strike for 342 damage at the end of their 2nd turn, this one included; Armor absorbs it.* (*3rd*, puis *{n}th*) |
| — la même, au dernier tour | Frappera pour 342 dégâts à la fin de ce tour ; l'Armure l'absorbe. | *Will strike for 342 damage at the end of this turn; Armor absorbs it.* |
| Élan, sans nom propre | Élan ; Élan : 570 | *Wind-up* ; *Wind-up: 570* |
| — au Bourreau : fiche ; infobulle | Hache levée ; Hache levée : 570 | *Raised Axe* ; *Raised Axe: 570* |
| — infobulle | À son tour, {ennemi} prépare son coup : il frappera pour 570 dégâts au tour d'après. | *On its turn, {enemy} winds up: it will strike for 570 damage the turn after.* |
| — fiche | Prépare son coup : il frappera pour 570 dégâts au tour d'après. | *Winds up: it will strike for 570 damage the turn after.* |
| — à plusieurs coups | Hache levée : 3×2 ; … pour 3×2 dégâts … | *Raised Axe: 3×2* ; *… for 3×2 damage …* |
| Soin de soi (titre : « Soin : +228 », inchangé) | À son tour, {ennemi} se soignera de 228 PV. | *On its turn, {enemy} will heal itself for 228 HP.* |
| — fiche | Se soignera de 228 PV. | *Will heal itself for 228 HP.* |
| Démon, sous 67 % : nom ; état ; cri | il se relève ; Debout ; Il se relève ! | *it rises* ; *Standing* ; *It rises!* |
| Démon, sous 34 % | il se déchaîne ; Déchaîné ; Déchaîné ! | *it breaks loose* ; *Unchained* ; *Unchained!* |
| Ses coups nommés | Coup de cornes ; Griffes ; Ruée | *Horn Strike* ; *Claws* ; *Rush* |

## 3. Ce qui ne doit pas changer

Aucun test de la table ne se réécrit. Les parcours de `castable` (`enemy_intent_test.dart:1490`, `enemy_effect_resolver_test.dart:641`, `encounter_rules_data_test.dart:378`) s'étendent aux lignes neuves sans perdre un cas. Deux cas de refus du soin vers soi se retirent en tâche 1 (`enemy_intent_test.dart:216`, `:554-560`), remplacés par « heal vers soi : admis, seul, sans select ». Le cas « le soin sans sa cible » (`encounter_rules_data_test.dart:441-446`) devient en tâche 1 un doublon, « porte `heal` deux fois » : la ligne sans cible sera légitime, écrite après celle de l'allié. Trois textes exacts suivent le format : le message de la table, comparé en entier (cas `draw`, `enemy_intent_test.dart:198-209`), en tâches 1 à 3 ; « les types, cibles et statuts d un effet d intention sont des enumerations imbriquees » (`content_editor/entity_descriptor_test.dart:530`), en tâches 2 et 3 ; « StatusFamily.of : les cinq periodiques, tout le reste durable » (`status_family_test.dart:127`), la marque à part, en tâche 3. La liste de la riposte (`content_editor/entity_descriptor_test.dart:582`) reste telle quelle (A37).

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| Un combat fini ne rouvre aucun tour (ADR-122) | `combat_controller_test.dart`, groupe « Un combat fini a la phase ennemie ne rouvre aucun tour » (`:977`), dont « un combat qui continue rouvre bien le tour » (`:1135`) |
| Le début de phase | `combat_controller_test.dart` : « le Feu se resout avant le Poison » (`:667`), « l armure d un ennemi retombe a 0 avant le Feu » (`:683`) |
| L'ordre des actions, l'arrêt | `enemy_phase_sequence_test.dart` : « le heros tue par le premier, plus rien » (`:118`), « un combat fini pendant les statuts ne rend aucune action » (`:178`) |
| Le vieillissement en deux familles (B167) | `status_family_test.dart` : « tickStatuses ne vieillit que la famille demandee, les charges jamais » (`:148`) |
| Les autres statuts fusionnent | `status_source_test.dart` : « deux statuts sans source fusionnent comme avant » (`:69`) |
| Le cycle et le Gel | `combat_controller_test.dart` : « cycle inchange : le pas suivant, modulo » (`:1533`), « l ennemi gele ne resout rien et consomme son gel » (`:889`) |
| Le soin d'un allié | `enemy_effect_resolver_test.dart` : « le soin borne aux PV max… » (`:544`) ; `enemy_effect_family_test.dart` : « le soin suit m comme l Armure » (`:201`) |
| Les soutiens et leurs cibles | `support_rules_test.dart` : « le plus fort : le plus gros coup effectif… » (`:62`) |
| Un coup et ses valeurs | `enemy_effect_family_test.dart` : « famille PV : degats et Armure suivent m » (`:51`), « a m = 1 et k = 0, chaque valeur est celle du fichier » (`:353`) |
| Les phases | `phase_rules_test.dart` : « deux seuils d un coup menent a la plus profonde » (`:50`) ; `combat_controller_test.dart` : « des PV rendus au-dessus du seuil ne ramenent pas la phase » (`:1863`) |
| Le journal | `journal/run_journal_combat_test.dart` : « le pic : le plus gros tour, avant l Armure, sur les PV max » (`:252`), « un coup hors action ennemie va dans other » (`:204`) |
| Le debug, l'éditeur | `debug_actions_test.dart` : « hors d une run debug, aucune action n ecrit rien » (`:307`) ; `content_editor/shipped_entities_round_trip_test.dart:71` |

## 4. Les risques

1. **La tâche à risque de la fiche — la marque et la fin du combat.** Le héros meurt pour la première fois *avant* le Feu et les statuts ennemis : un pas sans garde donne la victoire à un mort, ou le journal clôt deux fois le combat ; à l'inverse, une marque frappe après la mort du dernier ennemi. → **Tâche 4**, revue.
2. **La marque se perd ou se double** : fusion, vieillissement par une autre famille, décompte au mauvais tour. → **Tâches 3 et 4**.
3. **L'élan ment** : il montre un coup qui ne viendra pas (phase neuve, renfort reçu, mauvais pas). → **Tâche 2**.
4. **Le soin de soi lu comme un soutien** : la phrase sans allié, ou la Liche exclue des cibles du Chaman. → **Tâche 1**.
5. **L'écran** : deux marques du même soir fondues en un nombre, la languette sous « +N », le médaillon resté après le coup. Aucun test d'écran (§6.5). → **Tâche 5**, revue.

## 5. Les tâches — partie 1

Tests avant le code ; chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert. **Une valeur d'énumération neuve entre avec tous ses `switch`, ses textes FR et EN et ses lignes de `castable` et de `families` dans la même tâche.** Jamais `dart format`. Les textes sont ceux du §2.4. Revues : la tâche 4, que la fiche nomme, et la tâche 5, qu'aucun test ne garde. Les commandes se lancent dans Git Bash.

### Tâche 1 — Le soin de soi

- **Fichiers** : `lib/models/enemy_intent.dart`, `lib/game/services/enemy_effects/enemy_effect_strategies.dart`, `lib/game/systems/intent_texts.dart`, `lib/ui/widgets/hud/enemy_sheet_view.dart`, `lib/l10n/` (les deux ARB et leur code généré), `assets/data/encounters.json` ; tests.
- **Comportement** : A1 à A3, A25. Le commentaire « ni soin de soi » de `castable` (`enemy_intent.dart:343-344`) suit.
- **Tests** : `enemy_intent_test.dart` — « heal vers soi : admis, seul, sans select » ; `enemy_effect_resolver_test.dart` — « le soin de soi : borne aux PV max, perdu a pleine vie, aucune phase ne recule » ; `enemy_effect_family_test.dart` — « le soin de soi suit m comme l Armure » ; `support_rules_test.dart` — « un ennemi qui se soigne lui-meme n est pas un soutien : un soutien peut le viser ».
- **Vérification** : `flutter test test/unit/{enemy_intent,enemy_effect_resolver,enemy_effect_family,support_rules,encounter_rules_data}_test.dart`.

### Tâche 2 — L'élan

- **Fichiers** : `enemy_intent.dart` (le type, son genre), `lib/models/data/enemy_data.dart` (les refus sur une liste et entre phases), `lib/models/enemy_instance.dart` (le montant dans l'intention effective), `lib/models/data/model_extensions.dart`, `enemy_effect_strategies.dart`, `intent_texts.dart`, `enemy_sheet_view.dart`, `lib/l10n/`, `encounters.json` ; tests.
- **Comportement** : A4 à A9, A27, A28 ; le geste d'A33 est celui d'aujourd'hui, sans rien écrire (`enemy_action.dart:22`). Le montant passe par l'intention effective, que lisent déjà la pastille, l'infobulle, la fiche et l'escorte du champion (`champion_reveal.dart:123`) ; la ligne de phase, qui lit chaque effet seul (`enemy_sheet_view.dart:246-259`), le reçoit de sa liste.
- **Tests** : `enemy_intent_test.dart` — « un elan : vers soi, seul ; value et tout autre champ refuses ; aller-retour toJson », « un elan sans coup derriere lui est refuse, nomme : en fin de liste, sous weight ou when, devant autre chose qu un coup, ou avec une phase ulterieure qui n ouvre pas par un coup, ou ponderee, ou sous condition, meme si sa premiere intention est un coup » ; `combat_controller_test.dart` — « l elan montre le coup qui le suit, Puissance recue entre-temps comprise, et n ecrit rien », « gele au tour de l elan, le coup vient ; gele au tour du coup, il est perdu et l elan revient », « un passage de phase sous l elan : il montre le premier coup de la liste neuve ».
- **Vérification** : `flutter test test/unit/{enemy_intent,combat_controller,enemy_phase_data,enemy_effect_resolver,encounter_rules_data}_test.dart test/unit/content_editor`.

### Tâche 3 — La marque, posée

- **Fichiers** : `enemy_intent.dart`, `lib/models/status_effect.dart`, `entity_stats.dart`, `enemy_instance.dart`, `enemy_action.dart`, `enemy_trait.dart`, `lib/game/services/effect_resolver.dart`, `lib/game/services/damage_pipeline.dart` si la part de la Faiblesse s'y partage, `enemy_effect_strategies.dart`, `model_extensions.dart`, `intent_texts.dart`, `enemy_sheet_view.dart`, `lib/l10n/`, `encounters.json` ; tests.
- **Comportement** : A10, A11, A16 à A19, A26, A33, A36, A37. Posée, elle ne frappe pas encore : la tâche 4 la règle.
- **Tests** : `enemy_intent_test.dart` — « la marque : vers le heros, seule, sa duree exigee et au moins 1 » ; `status_source_test.dart` — « deux marques ne s additionnent jamais, meme de meme montant, de meme date et de meme source » ; `status_family_test.dart` — « une marque ne vieillit avec aucune des deux familles, et une marque a 0 y survit » ; `enemy_trait_test.dart` — un cas de marque dans « les effets d un trait sont refuses hors de ce qu une riposte porte » (`:101`) ; `enemy_effect_resolver_test.dart` — « la marque se fige a la pose : le m d attaque, la Puissance recue et la Faiblesse du lanceur, ni critique, ni Vulnerable, ni Foudre du heros » (B283).
- **Vérification** : `flutter test test/unit/{enemy_intent,enemy_trait,status_source,status_family,charge_rules,enemy_effect_resolver,encounter_rules_data}_test.dart test/unit/content_editor`.

### Tâche 4 — La marque frappe, et la fin du combat (à risque, revue)

- **Fichiers** : une règle pure neuve sous `lib/game/systems/` (le décompte, les marques dues, le coup), `lib/game/controllers/combat/turn_phase_manager.dart`, `combat_controller.dart`, `run_controller.dart`, `lib/game/heros_draft_game.dart`, `lib/ui/screens/game_screen.dart`, `test/unit/enemy_phase_helper.dart` (le pas neuf, dans l'ordre du jeu) ; tests.
- **Comportement** : A12 à A15, A18, A20 à A24. Dès que le héros porte une marque, le premier pas ouvre la phase telle qu'aujourd'hui, Armure ennemie comprise, et fait tomber le décompte ; la phase déjà ouverte, un pas ne décompte plus : il frappe, ou dit qu'il n'y a rien. Sans marque, il n'écrit rien. Une marque sort et frappe en une seule écriture. Dans la scène, la retombée muette de l'Armure ennemie (`heros_draft_game.dart:1345-1347`) s'arme avant ce pas. Pause entre deux marques : `combatDelayAfterTicksMs`.
- **Tests** : `combat_controller_test.dart`, un groupe « La marque » — « posee en phase ennemie pour deux tours, elle frappe a la fin du deuxieme tour du heros, pas avant, que le pas soit appele avant startEnemyTurn ou par lui » ; « l Armure du tour l absorbe ; ni critique, ni Vulnerable, ni Foudre, ni Ferveur » ; « deux marques du meme soir frappent en deux pas, dans l ordre de pose ; la seconde ne frappe pas un mort » ; « elle frappe apres la mort de celui qui l a posee ». Au groupe de `:977` — « le heros tue par la marque : ni Feu, ni Poison, ni nettoyage, ni action, ni tour ; le dernier ennemi en feu ne donne pas la victoire », « le dernier ennemi mort au tour du heros, la marque ne frappe pas », « la marque frappe, puis le Feu tue le dernier ennemi : victoire », « sur un ennemi, la meme regle a la fin de sa phase ; le dernier mort, ni tirage, ni tour ». `journal/run_journal_combat_test.dart` — « la marque compte au pic et a l usure, dans other ; l Armure ennemie qui retombe le meme soir n est pas absorbee », « mortelle, elle est dans le combat que la mort clot, une seule fois ».
- **Vérification** : `flutter test test/unit/{combat_controller,enemy_phase_sequence,status_family,charge_symmetry,checkpoint_autosave}_test.dart test/unit/journal`, puis la suite. La revue suit ce que chaque pas de `_playEnemyPhase` (`heros_draft_game.dart:1339-1392`) écrit, le héros mort.

### Tâche 5 — La marque à l'écran (revue)

- **Fichiers** : `lib/game/systems/status_readout.dart`, `ornament_layout.dart`, `lib/game/components/widgets/ornament_paint.dart`, `lib/game/components/entities/hero_crest.dart`, `hero_card.dart`, `combat_entity.dart`, `lib/game/components/floating_text.dart`, `lib/l10n/`.
- **Comportement** : A29 à A32. Le médaillon de soutien garde son aspect.
- **Tests** : aucun (§6.5, règle 1). Au cahier des tests manuels, FR et EN, marques posées au debug : l'ambre puis le rouge ; deux marques de dates différentes, puis du même soir ; quatre altérations, la marque en tête ; l'Armure qui l'arrête toute, puis en partie ; la mort, un ennemi en feu à côté ; la fiche du héros ; le médaillon d'un Chaman, inchangé.
- **Vérification** : `flutter test` ; puis l'application, en run de debug (après la tâche 6).

### Tâche 6 — Les outils

- **Fichiers** : `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` ; `test/unit/debug_actions_test.dart`.
- **Comportement** : A34, A35.
- **Tests** : `debug_actions_test.dart` — « poseMark pose une marque au heros ou a l ennemi vise, une entree par appui », et le cas ajouté à « hors d une run debug, aucune action n ecrit rien » (`:307`).
- **Vérification** : `flutter test test/unit/{debug_actions,debug_run}_test.dart`.

**Fin de la partie 1** : `git diff --stat ebc0011b -- assets/data` ne montre qu'`encounters.json`, trois lignes de `families` de plus.

## 6. Les options écartées

- **A4** : `apply_status` d'un statut « prêt à frapper » — un état de plus à vieillir et à geler ; le montant écrit dans l'élan — deux sources pour un coup.
- **A5** : le montant figé à l'annonce — un Chaman le rendrait faux.
- **A6** : l'élan en fin de liste, le coup en tête — le premier coup viendrait sans élan.
- **A11** : une liste à part sur `EntityStats` — un second chemin pour chaque lecteur ; une source par pose — `StatusSource` nomme un contenu, jamais un exemplaire (`status_effect.dart:24-28`).
- **A14** : toutes les marques d'un trait — un seul nombre à l'écran.
- **A15** : par `RunController.takeDamage` — *Ferveur* réagirait, contre la règle du Poison.
- **A20** : une garde dans `cleanDeadEnemies` seul — le Feu écrirait encore sur un combat fini.
- **A17** (P1) : la Puissance seule, sans la Faiblesse — deux règles pour un même ennemi ; ni l'une ni l'autre — contre B281.
- **A28** (Q4) : « Élan : 570 », le libellé du genre — « Hache levée » ne se lirait nulle part.
- **A33** (P3) : le geste de renfort pour les deux — il annoncerait un effet hostile, sans un son.
- **C15** (P2) : « Marque de mort » · *Death Mark* — annonce une mort que l'Armure suffit à arrêter.
- **C12** : rendre `shadowPath` facultatif — il garde les autres d'un oubli.
