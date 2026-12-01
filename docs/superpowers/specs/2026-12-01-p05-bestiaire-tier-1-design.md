# P-05 vague 4 — le tier 1 : ses mécanismes, sept ennemis neufs, le Gobelin qui vole — Conception

Date : 2026-12-01
Statut : **Conception** — vague 4 du chantier du bestiaire (`0.6.4`), branche `feat/v0.6.4-bestiaire-tier-1`

Chantier ROADMAP : **P-05** « Bestiaire ». Les décisions font foi dans le
[cadrage du bestiaire](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1 (B1 à B137) ; la fiche de
la vague est [`docs/chantier_bestiaire/vague_4_tier_1.md`](../../chantier_bestiaire/vague_4_tier_1.md) ; le socle est la
[spec du langage des intentions](2026-11-27-p05-langage-des-intentions-design.md) (§7 surtout) et
[ADR-124](../../../.obsidian_vault/_adr/ADR-124-le-langage-des-intentions.md), le plateau celle de la
[mise en scène](2026-11-29-p05-mise-en-scene-design.md) et [ADR-125](../../../.obsidian_vault/_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) ;
la méthode est celle du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md),
§3 à §6, lu pour ce chantier ([README du chantier](../../chantier_bestiaire/README.md), en tête).

> **Ce que le lot livre, en une phrase.** Les mécanismes du tier 1 s'écrivent dans le format des intentions comme ses
> extensions prévues — une intention porte deux effets au plus, un coup puis son complément (un statut ou une charge
> posés sur le héros, le vol de vie, le larcin) ; un ennemi porte des **traits**, l'esquive et la riposte, tirés par
> coup dans le chemin des cartes du héros ; un ennemi prend une **place**, entière ou demie, que la composition et le
> plateau comptent ; un effet coûte **+6** au budget ; sept ennemis neufs entrent au tier 1 avec leurs sprites, le Slime
> et le Gobelin reçoivent les leurs, et **le Gobelin vole 5 or par coup**.

Toute référence `fichier:ligne` de ce document a été lue le 2026-12-01 sur la branche à `331bdfcc`. La suite compte
**2165 tests** (chiffre de l'orchestrateur, non relancé ici), à re-mesurer au début de chaque plan.

**Les six points de la fiche** (« La spec doit fixer »), et ce que la vague y ajoute :

| # | Point | Où |
|:---:|:---|:---|
| 1 | Les mécanismes, un par un : demi-place, pose d'un statut ou d'une charge, riposte, vol de vie, larcin, esquive et traits | §4, §5 |
| 2 | Le prix d'un effet, et celui du Rat | §5.1 |
| 3 | Les sept ennemis et le Gobelin : fichiers, dossiers, ids, tier, valeurs, XP et or, textes | §4.6 |
| 4 | Ce que le joueur lit | §6 |
| 5 | Les outils | §7 |
| 6 | Les tests | §9 |
| + | L'export des neuf sprites, le Corbeau sans ombre, `sync_assets`, le catalogue des ennemis | §4.7, §11 |

---

## 1. Décisions

### 1.1. Les décisions acquises que le lot livre

| # | Ce que le lot en livre | Où |
|:---|:---|:---|
| **B2, B131** | Les familles et leurs signatures au tier 1 : Rat la meute (sa demi-place seule ici, B50), Slime les charges, Araignée le Poison, Gobelin le larcin, Corbeau le vol de vie, Kobold l'esquive | §4.6 |
| **B3, B28** (à l'écran **B104**) | La place, donnée de l'ennemi ; le Rat en prend une demie, deux rats pour une place dès l'acte 1 ; il se place sur l'arc par sa largeur | A1, A2, §5.1 |
| **B4** | L'esquive : un jet par coup, avant le calcul, dans le calcul partagé ; un coup esquivé ne pose ni charge ni statut (portée : **P1**, **P6**, **P8**) ; le Poison et le Feu déjà posés ne s'esquivent pas | A11, §5.4 |
| **B5, B44** | Le tier 1 : le Rat, les trois slimes élémentaires, créatures neuves, l'Araignée venimeuse, le Corbeau charognard, le Kobold éclaireur | §4.6 |
| **B48, B49, B52** | Le Gobelin évolue au tier 1 et porte le larcin ; le Slime et le Gobelin redessinés entrent en jeu | §4.6, §4.7 |
| **B53, B129, B130** | Les valeurs ; 5 % de critique pour les sept ; l'XP au prix arrondi aux 5 du dessous, l'or à 5 + XP / 5 ; **le Rat à 10 XP et 7 or** | §4.6, A3 |
| **B54** | Le Rat ne frappe qu'une fois ; son prix compte sa demi-place | A3 |
| **B55**, amendée par **B103** et **B136** | L'esquive est une icône de trait en tête des statuts du Kobold, son pourcentage en vert ; « Esquive ! » à chaque coup esquivé | §6.3, §6.5 |
| **B56** | Deux effets au plus par intention ; le « +1 » n'est pas construit | A6 |
| **B57**, amendée par **B103** | Le larcin : 5 or par coup, plafonné à l'or du héros, perdu ; « −5 or » au-dessus du héros, une icône de butin parmi les statuts du Gobelin | A9, §6.4 |
| **B58** | +6 au prix d'un ennemi qui porte un effet | A4, §5.1 |
| **B19, B21, B30**, amendées par **B104** | Six ennemis au plus sur le plateau, cinq places ; la réserve au-delà, sans changement | A5 |
| **B7, B17, B18**, amendées par **B72**, **B101** et **B104** | Le Rat se lit plus petit par son sprite, sans mise à l'échelle (B72), placé sur l'arc par sa largeur : aucune règle propre | §5.1 |
| **B6, B10, B31** | Une pastille par effet, à la couleur de son statut, la flèche violette de la Puissance ; une infobulle par intention, une phrase | §6.1, §6.2 |
| **B65, B97** | Le catalogue des ennemis : les neuf lignes du tier 1 à ✅ ; une fois livrées, elles renvoient à leur donnée | §11 |
| **B71, B132 à B137** | La riposte : un jet par coup ; tout coup du héros qui inflige des dégâts au porteur, ni Poison ni Feu ; elle s'ajoute à ce que le slime pose en attaquant ; un porteur tué ou un coup esquivé ne riposte pas ; une icône de trait en tête des statuts, « Riposte ! » ; un héros gelé suit la règle du Gel | A12, §5.5 |
| **B103, B104** | Les statuts en icônes, l'arc : rien ne change, hors l'ordre des traits (B136) | A20, §5.1 |

Lues et tenues sans être changées : **B60** (la cadence des tiers, un tous les cinq actes, plafonné à 3) et **B64**
(la difficulté reportée : le budget, le prix d'un effet et l'échelle des doses s'y réexaminent ; jusque-là, la formule
d'aujourd'hui, état transitoire `0.6.4 → 0.6.6` du README §3).

### 1.2. Les arbitrages

Classe T sauf mention, passés par l'arbre de l'orchestration §5 (le cadrage et B1 à B137 tiennent lieu du brainstorm
et de D1 à D76 ; les filtres 2 et 3 sont sans objet). **« Visible »** marque ce que la fiche ou une décision B confie
nommément à la spec : le propriétaire le lit au test.

**A1 — La place est un champ de l'ennemi, `"place"`, qui vaut `1` ou `0.5` ; 1 par défaut** *(filtre 1 : B3, puis 7)*.
B3 en fait une donnée de l'ennemi, et seul le Rat s'en sert. Toute autre valeur est refusée au chargement : un quart de
place n'a pas de sens sur un plateau de cinq places (A5), et l'ouvrir élargirait la vague. Le Rat écrit `"place": 0.5` ;
les dix autres ennemis n'écrivent rien.

**A2 — La composition compte des places, non des ennemis** *(filtre 1 : B28)*. `generateEnemiesForLevel` borne la
somme des places tirées à `maxEnemies` (`encounter_system.dart:268-289`, où la boucle compte `generatedEnemies.length`,
`:276`) : un candidat doit tenir dans le budget restant **et** dans les places restantes. Les trois fonctions du plafond
(`:66-79`) gardent leur nom et leurs valeurs, lues désormais comme un nombre de places. À l'acte 1, un combat normal a
une place : un Rat tiré en premier ne laisse place qu'à un autre Rat — deux rats pour une place, dès l'acte 1 (B28).

**A3 — Le prix d'un ennemi vaut `(prix d'aujourd'hui + prix de son effet) × place` ; le Rat coûte 11,65 à l'acte 1,
niveau 1, et rapporte 10 XP et 7 or** *(visible ; filtre 1 : B54 et B28, puis B130)*. B54 veut que son prix compte sa
demi-place et qu'une paire vaille à peu près un ennemi ; B28, que deux rats sortent dès l'acte 1. Le prix entier du Rat,
23,3, ferait 46,6 pour une paire, au-dessus d'un budget d'acte 1 de 37 à 40 (B58 situe le Gobelin voleur, à 39, à la
limite) : B28 ne tiendrait pas. Multiplier tout le prix par la place, tier compris, donne 11,65 et 23,3 la paire, entre
l'Araignée (29,2) et le Slime (27,9) d'un côté et rien de l'autre : « à peu près un ennemi ». B130 tire de 11,65 l'XP
(10, aux 5 du dessous) et l'or (5 + 10 / 5 = 7) ; ils s'écrivent dans son fichier, comme ceux des autres.

**A4 — « Porter un effet » se lit dans la table `castable` : chaque ligne dit si elle a un prix ; un trait en a
toujours un** *(filtres 1 : B58, puis 4 et 7)*. B58 reprend la proposition du 28/07, où le +6 frappait tout ennemi
portant un `onHitEffect` — Poison, vol de vie, vol d'or — et l'esquive, à 20 %, valait le même +6
([brainstorm du 28/07](../../possible_upgrades/28-07-2026_roster_tier1_mecaniques_onhit_Sonnet5.md), §3). Les trois lignes de
`0.6.3` — un coup, l'Armure, la Puissance sur soi — n'ont pas de prix : la Puissance de l'Orc n'est pas un effet au sens
de B58, et lui en donner un rééquilibrerait un ennemi existant (fiche, « Ne pas absorber »). Ont un prix : le statut ou
la charge posés sur le héros, le vol de vie, le larcin, et tout trait. Le prix est compté **une fois** par ennemi
(B130) : un slime élémentaire, qui pose une charge et riposte, paie 6. Un champ `priced` sur `CastableEffect` le dit,
une seule déclaration, que le prix lit (§5.1).

**A5 — Le plateau porte cinq places et six ennemis au plus ; une seule règle, `EncounterSystem.fitsOnBoard`, que
l'ouverture du combat et la réserve lisent ; la réserve reste une file stricte** *(filtres 1 : B21, B30, B19, puis 5)*.
B21 compte une meute pour 2 « sur les cinq », B30 borne le plateau à six : le plateau a cinq places, et six ennemis au
plus. Compter six ennemis sans les places mettrait six slimes là où il y en a cinq aujourd'hui — un changement de jeu
pour les ennemis livrés ; compter cinq ennemis contredirait B30. Le `5` écrit deux fois dans le contrôleur
(`combat_controller.dart:149`, `:423`) disparaît. Un ennemi entre si le plateau garde la place de la sienne et un
ennemi de moins que six ; sinon il attend, et ceux qui le suivent aussi : **aucun ne passe devant** (B19 : la réserve
sans changement). Après des morts, la file avance tant que sa tête tient. Pour des ennemis d'une place, la règle rend
exactement celle d'aujourd'hui.

**A6 — Une intention porte un effet, ou deux : un `damage` → `hero`, puis un complément ; un complément ne vient
jamais seul ni en tête** *(filtres 1 : B56 et B54, puis 7)*. `EnemyIntent.maxEffects` passe de 1 à 2
(`enemy_intent.dart:11`). B56 borne à deux ; deux `damage`, c'est « plusieurs coups », parti avec le tier 2 (B54) ; une
intention qui ne ferait que poser du Poison, sans coup, n'a pas d'ennemi au tier 1 (la Sorcière du tier 3 la portera :
B46). Chaque ligne de `castable` dit son rôle, `lead` ou `follow` ; le chargement refuse un complément en tête, seul, ou
après autre chose qu'un coup.

**A7 — Poser un statut ou une charge sur le héros : deux lignes de `castable`, une branche `hero` d'`ApplyStatusStrategy`
sur les règles existantes** *(filtres 4 puis 5 ; B46 pour la liste des ids)*. Une ligne `apply_status` → `hero` pour les
**statuts**, `{poison}`, qui exige `duration` ; une pour les **charges**, `{freeze, burn, shock}`, qui la refuse — une
charge se pose par sa règle, sa durée n'est pas lue (`strategies.dart:244-249`). La stratégie pose une charge par
`ChargeRules.pose(…, ChargeBearer.hero)` (`charge_rules.dart:68-106`), un statut par `EffectResolver.createStatus` puis
`RunController.addStatus`, comme une carte sur soi (`strategies.dart:281-282`, `:307-310`). Faiblesse et Vulnérable
attendent le Squelette et la Harpie (vague 5). Les doses sont celles de B53, telles qu'écrites : `effectiveEffect` ne
touche que les `damage` (A7 de la vague 3), l'échelle des doses reste à la difficulté (B64).

**A8 — Le vol de vie est un effet, `lifesteal` → `self`, dont la valeur est un pourcentage ; il lit les PV que le coup qui
le précède a fait perdre au héros** *(visible : la pastille ; filtres 1 : B53, puis 6)*. « 50 % des dégâts portés aux
PV » (B53) n'est pas la règle du héros, qui compte les dégâts du pipeline, Armure comprise (`strategies.dart:94-96`,
`:121`). L'interprète tient donc, d'un effet au suivant, un **contexte de résolution** (`EnemyStrike`, §5.3) : la frappe y
écrit les PV que le héros a perdus, lus avant et après `RunController.takeDamage`. Un effet plutôt qu'une clé sur le
coup : il a sa pastille, et le joueur lit sur l'ennemi qu'il se soignera (B6) ; une clé ne se verrait que dans la phrase.

**A9 — Le larcin est un effet, `steal_gold` → `hero` ; l'inventaire entre dans `EnemyCast` ; l'or volé s'écrit sur le
voleur, `EnemyInstance.loot`** *(filtres 1 : B57, puis 5)*. L'or vit dans `InventoryController`
(`inventory_controller.dart:17-25`), que l'interprète ne connaît pas (`enemy_effect_resolver.dart:9-30`) : `EnemyCast`
reçoit l'inventaire, comme la spec de la vague 3 le prévoyait (§7, #7). `InventoryController.loseGold(n)` retire
`min(n, or)` et rend ce qu'il a retiré — `spendGold` refuse tout quand l'or manque (`:21-25`), quand B57 plafonne.
L'or volé est **perdu** (B57) : il ne revient pas à la mort du voleur. Le butin cumulé s'écrit sur l'instance du
voleur, que le rendu du combat suit déjà ; c'est le chemin neuf que demande le « −5 or » (fiche, « Pièges ») : le rendu
lit la hausse du butin, et la montre au-dessus du héros (§6.5). La valeur, 5, ne suit pas l'échelle d'apparition (A7 de
la vague 3) : une élite vole aussi 5 or.

**A10 — Les traits sont une liste `traits` de l'ennemi : `EnemyTrait`, deux genres, `dodge` et `riposte` ; leurs règles
sont `EnemyTraitRules`** *(filtre 5)*. `TraitSystem` est le répartiteur des passifs du héros (`trait_system.dart:13-23`) :
le renommer sortirait du lot (filtre 7). Le préfixe `Enemy` range les traits à côté d'`EnemyEffect` et de
`enemy_effects/`, et aucun nom ne sert deux choses. Un trait est permanent, porté dès l'entrée en combat parce qu'il est
une donnée de l'ennemi : ni statut, ni durée, rien à poser.

**A11 — L'esquive est l'étape 0 du calcul partagé, `DamagePipeline.dodges(chance)`, que les deux frappes appellent avant
`calculate` ; sa chance se lit sur les traits du défenseur** *(filtres 1 : B4, puis 8)*. Le jet décide si le coup existe :
esquivé, il n'y a ni dégâts, ni coup noté (`ChargeRules.noteHit`), ni critique, ni riposte (B135), ni ce que P1, P6 et P8 lient au
coup. `calculate` garde sa signature et son résultat (`damage_pipeline.dart:11-64`) : ses tests, le tutoriel
(`tutorial_engine.dart:410`) et la frappe ennemie n'en changent pas. Le héros n'a pas de trait : la frappe ennemie
n'appelle pas `dodges` — l'appel viendra avec la première esquive du héros, sans rien changer à la règle partagée. Le jet
prend un `Random?` facultatif, comme l'écho (`effect_resolver.dart:139`).

**A12 — La riposte se résout dans le coup du héros, juste après lui, par l'interprète côté ennemi ; une riposte ne
porte, en `0.6.4`, que des statuts ou des charges sur le héros** *(filtres 1 : B132 à B135, puis 7)*. Le seul coup du
héros sur un ennemi est `DamageEffectStrategy._strike` (`strategies.dart:97-122`) : cartes et signatures
(`combat_controller.dart:233`, `:288`), cible unique ou tous les ennemis, coups multiples et éclaboussure de *Ricochant*
(`:51-87`) y passent — c'est « tout coup du héros » (B133) ; le Poison et le Feu se résolvent ailleurs
(`status_effect_processor.dart:101-151`, `charge_rules.dart:190`), et n'en sont pas. Le jet suit le coup infligé (un
coup de dégâts ≥ 1 au pipeline, absorbé ou non, B133), et seulement si le porteur est encore vivant (B135). La liste se
résout par `EnemyEffectResolver.resolve`, le porteur pour lanceur, chaque effet à sa valeur par `effectiveEffect`
(spec de la vague 3, §7). **Une contre-attaque en dégâts s'écrit dans la même liste**, mais le chargement la refuse
jusqu'à son premier ennemi : elle pourrait tuer le héros au milieu de sa carte, et ce que devient alors son tour n'est
pas tranché (vague 3, §7, « Une supposition commune »). En `0.6.4`, une riposte porte **un effet, et un seul**, et ce
ne peut être qu'un `apply_status` → `hero` : B71 donne à la riposte de « contre-attaquer, ou lui poser un statut ou
une charge », ni le larcin ni le vol de vie — celui-ci lirait d'ailleurs un coup de l'ennemi, qu'une riposte n'a pas —,
et l'aide de la fiche n'en formule qu'un (§6.3).

**A13 — Ce qui se voit d'un trait s'écrit dans un journal du porteur, `EntityStats.traitLog`, hors sauvegarde, que
Flame lit par différence** *(filtres 5, puis 8)*. Une esquive ne change aucune stat, une riposte que la charge reçue :
« Esquive ! » et « Riposte ! » n'ont pas d'état à lire. Le précédent est `chargeHits`, le journal des coups de Foudre,
écrit par les règles, lu par le rendu, vidé par `clearCombatEffects` (`entity_stats.dart:29-32`, `:178-179` ;
`combat_entity.dart:542-556`). Aucune file d'événements n'entre dans `CombatState`.

**A14 — Les compléments ne nomment pas l'intention : `IntentFollow` (`afflict`, `drain`, `steal`) à côté
d'`IntentKind`** *(filtre 5)*. Le nom d'une intention est celui de son premier effet (`EnemyIntent.lead`,
`enemy_intent.dart:53`), toujours un coup en `0.6.4` (A6) : donner aux compléments un genre d'`IntentKind` demanderait
des libellés qu'aucun écran ne lit. `IntentKind.of` lève toujours sur un complément (`:191-205`) ; `IntentFollow.of`
rend le genre d'un complément, et lève sur le reste.

**A15 — Les pastilles d'un complément** *(visible ; filtres 1 : B6, puis 4)*. Pour un statut ou une charge, l'icône et la
couleur de la table des effets des cartes, `status:<id>` de `assets/data/effect_icons.json` — la couleur du statut que
B6 demande, celle que le joueur lit déjà sur ses cartes : Poison `science_rounded` vert (`greenAccent`), Gel `ac_unit_rounded`
bleu clair (`lightBlueAccent`), Feu `local_fire_department_rounded` orange (`orangeAccent`), Foudre `flash_on_rounded`
ambre (`amberAccent`). Le vol de vie, `favorite_rounded` vert des bonus (`0xFF69F0AE`) ; le larcin, `paid_rounded` or
(`0xFFFFD54F`). La valeur suit le **rôle** de la ligne, non son type : un complément (`follow`) montre sa valeur nue —
la dose d'un statut ou d'une charge (« 2 »), le pourcentage du vol de vie (« 50 % » en français, « 50% » en anglais, par
`intentPercent`), l'or du larcin (« 5 ») ; une tête garde la règle d'aujourd'hui, les dégâts nus et « +N » pour le
reste (la Puissance « +2 », l'Armure « +10 »). `IntentPips` (`lib/game/systems/`) ne peut lire le convertisseur
de la table, qui vit sous `lib/ui/` : il garde ses visuels en Dart, comme aujourd'hui pour la Défense et la Puissance
(`intent_texts.dart:67-74`), et un test les compare à la table. **La Foudre du Slime d'orage** se pose à côté de son
attaque de 4, un éclair orange (`bolt`) ; à 6 dégâts ou plus, l'attaque prend `flash_on`, le même dessin que
la Foudre, arrondi (`flash_on_rounded`), que la couleur seule sépare. B6 s'applique — la pastille à la couleur de son statut, B31 n'exceptant que la
Puissance — ; le risque se regarde au test manuel M5.

**A16 — La phrase d'une intention à deux effets** *(visible ; filtre 6)*. Une phrase, celle du coup, que le complément
prolonge : une clé par paire, en français et en anglais, pour l'infobulle et pour la fiche (§6.2). Le libellé de
l'infobulle reste celui du coup (« Attaque Rapide : 3 »).

**A17 — Les icônes et les textes des traits et du butin** *(visible ; filtre 6)*. L'esquive 💨, la riposte ↩️ (celle
de la maquette, B136) ; leur pourcentage en vert des bonus (`0xFF69F0AE`, B136). Le butin 💰, sa valeur en or
(`0xFFFFD54F`), parmi les bonus — B57 le voulait « à gauche », du côté des bonus. « Esquive ! » au-dessus du Kobold et
« Riposte ! » à côté du porteur, en vert des bonus ; « −5 or » au-dessus du héros, en or. Le texte dit l'or
**réellement** retiré, B57 plafonnant le vol à l'or du héros : « −3 or » quand il n'en a que 3, **rien** quand il n'en
a plus — un vol de 0 n'est pas un vol, et le butin ne bouge pas.

**A18 — Les ids et les noms** *(visible ; filtre 5)*. Le dossier est l'id, en `snake_case` ASCII
(`entity_id_convention_test.dart`) ; les ids suivent les noms français, sans article, comme ceux d'aujourd'hui (l'Orc
Furieux est `orc`), mais en entier, pour qu'une forme plus haute de la famille ait le sien (une « Araignée géante » au
tier 3) : `rat`, `slime_givre`, `slime_braise`,
`slime_orage`, `araignee_venimeuse`, `corbeau_charognard`, `kobold_eclaireur`. Les slimes reprennent le nom de leur
sprite. Les noms : §4.6.

**A19 — Le Corbeau, sans ombre, garde un `sprite_shadow.png` : l'export de son calque Ombre, vide, à la taille de son
canevas ; le chargement ne change pas ; le contrôle des sprites livrés admet une ombre vide, et une créature qui descend
sous son sol de 11 pixels au plus** *(filtres 1 : B94 et la validation du propriétaire, puis 7 et 8)*. `shadowPath` est
exigé (`enemy_data.dart:72-77`) et l'ombre n'est jamais mesurée (spec de la mise en scène, §5.2). Le `.aseprite` du
Corbeau a un calque Ombre, laissé vide par la grille `--sans-ombre`
([son brief](../../../art_src/sprites/corbeau/tier_1/corbeau_brief.md), « La grille fine ») : la commande d'export de
tous les sprites rend une image transparente de 196 × 196, qui se dessine sans rien montrer. Rendre l'ombre facultative
toucherait le modèle, le peintre de silhouette et l'éditeur, que la vague ne reprend pas. **Mais le test des vrais
assets la refuserait** : `_spriteFaults` (`test/unit/referential_integrity_test.dart:661-696`, la fonction `:665-696`,
lue par le test des ennemis `:638-647`) veut une ombre dans les 12 dernières rangées (le verdict, `:692-694`), et aucune
créature opaque dans ces rangées. Deux sprites
validés y échouent : le Corbeau, sans ombre ; **l'Araignée**, dont l'ombre est remontée à `--pieds 136` à la demande du
propriétaire, et dont les pattes avant descendent jusqu'à 11 pixels sous son sol
([son brief](../../../art_src/sprites/araignee/tier_1/araignee_brief.md), « L'ombre remontée ») — la borne de l'outil
de grille, `MARGE − 1` (`art_src/tools/creature_grille.py:169`), et ce que la mise en scène admet déjà (« une arme ou une
queue peut descendre plus bas », §5.2). `_spriteFaults` sert aussi au test des héros (`:596-617`, appel `:601`, dont le
commentaire `:594-595` mesure la créature « au plus H − 13 ») : il s'amende donc par **deux paramètres nommés, aux
valeurs d'aujourd'hui par défaut** — l'ombre vide admise ou non, la profondeur admise de la créature sous son sol —, et
garde le reste (les tailles égales, l'alpha 0 ou 255). L'appel des héros reste tel quel, à sa règle stricte ; **seul le
test des ennemis passe les tolérances, et elles valent pour tous les ennemis**, non pour deux ids : une ombre vide est
admise, une ombre non vide doit toucher les 12 dernières rangées ; une créature opaque plus de 11 pixels sous son sol
reste une faute — la lecture de la mise en scène §5.2, un mécanisme plutôt qu'une liste (arbitrage de l'orchestrateur,
O6). La rangée exacte se mesure au plan, sur la règle de `creature_grille.py:163-169`.

**A20 — Les traits comptent parmi les trois icônes, toujours montrés en tête** *(filtre 1 : B103 et B136)*. B103 montre
trois icônes, B136 met un trait toujours en tête et jamais sous « +N » : `statusIcons` prend les traits d'abord, puis
les altérations, puis les bonus, et les trois premières se montrent ; si un ennemi portait plus de trois traits, tous
se montreraient. Au tier 1, chaque porteur a un trait : il reste deux icônes de statut avant « +N ».

**A21 — Le menu de debug force la chance d'un trait** *(filtres 5, puis 8)*. §7.2.

**A22 — Deux parties, deux plans** *(filtre 7)*. §10.

### 1.3. Les questions laissées ouvertes

**Classe P — nées en écrivant, visibles du joueur ; chacune appliquée à titre provisoire selon la recommandation, et
marquée « (provisoire) » là où elle s'applique.**

- **P1 — Ce qu'un coup esquivé ne pose pas, pour une carte du héros** (B4). Une carte se résout dans l'ordre, les effets
  de ses runes d'abord (`effect_resolver.dart:189`) — la rune *Congelant* pose son Gel avant le coup.
  (a) **Ce qui le suit** : dans la même résolution de la carte, un statut ou une charge que la carte poserait *ensuite*
  sur l'esquiveur ne se pose pas si tous les coups de l'effet de dégâts qui le précède sur lui ont été esquivés ; ce
  qui le précède, les runes comprises, se pose. (b) **Toute la carte** : rien de ce que la résolution poserait sur
  l'esquiveur, avant ou après le coup — demande de tirer les esquives avant les effets, ou de différer les poses, ce qui
  retire au coup l'effet d'un Vulnérable ou d'une Foudre posés juste avant lui. (c) **Le seul coup** : un coup esquivé ne
  note pas sa Foudre ; les statuts et les charges de la carte se posent. **Recommandation : (a)** — l'ordre de
  résolution reste celui que le joueur connaît, la règle s'écrit en une phrase, et elle couvre le cas courant, « Inflige
  6. Applique 2 Poison. » ; (b) reprend l'ordre du chemin des cartes, (c) laisse le Poison d'une carte esquivée se
  poser, contre la lettre de B4.
- **P2 — La durée du Poison de l'Araignée.** B53 dit « Poison 1 par morsure », sans durée ; la carte *Coup Empoisonné*
  pose 1 Poison pour 2 tours (`assets/data/cards/mage_mark/poison_stab.json`), la proposition du 28/07 posait 2 pour
  3 tours. Les morsures s'additionnent (valeur cumulée, durée la plus longue). (a) **3 tours** ; (b) 2 tours ; (c)
  1 tour. **Recommandation : (a)** — la menace différée du concept, la dose de B53 gardée.
- **P3 — Le vol de vie à l'écran et son arrondi.** (a) **La demie vers le haut**, comme la rune *Vampirique*
  (`strategies.dart:133`), et **le soin se lit comme tout soin d'ennemi aujourd'hui** : la barre remonte, le son du soin,
  sans texte (`combat_entity.dart:692-701`) ; (b) la même règle, et un « +N » vert flotte sur le Corbeau ; (c)
  l'arrondi vers le bas. **Recommandation : (a)** — aucune lecture neuve ; 4 dégâts portés font 2, un critique de 6 en
  fait 3.
- **P4 — Un nom propre pour la morsure de l'Araignée.** Le catalogue écrit « Morsure 2 ». (a) **Aucun en `0.6.4`** :
  l'infobulle dit « Attaque Rapide : 2 » et sa phrase la morsure empoisonnée ; (b) une clé bilingue facultative de nom
  sur l'intention (spec de la vague 3, §7), « Morsure » / « Bite ». **Recommandation : (a)** — un lecteur de plus pour un
  seul ennemi (B46) ; la clé reste prévue par le format.
- **P5 — La place des traits dans la fiche de l'ennemi.** B136 veut « la phrase entière » dans la fiche, sans dire où.
  (a) **Une section « Traits », avant les bonus** ; (b) en tête de la section des bonus ; (c) sous l'intention.
  **Recommandation : (a)** — un trait n'est pas un bonus : la riposte joue contre le héros, et B136 en fait une
  catégorie à part.
- **P6 — La Marque du Mage sur un ennemi qui a esquivé tous les coups de la carte.** Le passif du Mage pose son
  Vulnérable sur l'ennemi que visait une carte de dégâts, après la carte (`MageMarkPassive`,
  `lib/game/systems/passives/passive_strategies.dart:58-91`, sur l'événement de `combat_controller.dart:340-349`), sans
  rien savoir des coups. (a) **Elle ne se pose pas**, et son compteur du tour n'est pas consommé — comme sur une cible
  morte (`:69-73`) : la carte de dégâts suivante marque ; (b) elle se pose, la carte ayant été jouée. **Recommandation :
  (a)** — la lettre de B4, un coup esquivé ne pose aucun statut, et la ligne de P1 (a). Pour cela, ce que le registre
  des coups (§5.4) sait d'une carte — les ennemis que toutes ses résolutions ont entièrement manqués — remonte de
  `EffectResolver.resolveCard` à `_afterCardPlayed`, et l'événement de passif le porte (`PassiveEvent`,
  `passive_strategy.dart:12-37`). C'est le seul passif qui lise la cible (`event.enemyId`) ; les autres événements d'une
  carte jouée, et les reliques, partent comme aujourd'hui.
- **P7 — Un porteur gelé garde-t-il ses traits ?** ADR-117, D4 : « l'ennemi gelé ne fait rien ». (a) **Il les garde** :
  un slime gelé riposte, un Kobold gelé esquive — le Gel lui ôte son action, et un trait n'en est pas une ; (b) il ne
  riposte ni n'esquive tant que son gel est en attente. **Recommandation : (a)** — un trait est permanent (A10), le Gel
  se lit déjà sur les pastilles barrées de l'intention, et la règle ne demande aucun lien entre les charges et les traits.
- **P8 — L'éclaboussure de *Ricochant* quand le coup principal est esquivé.** Aujourd'hui, chaque coup sur la cible
  unique fait éclabousser les autres ennemis d'une part de `initialDamage` (`strategies.dart:65-86`), et jusqu'ici un coup
  portait toujours. (a) **Un coup esquivé ne ricoche pas** : rien n'éclabousse les autres ; (b) elle part
  quand même, chaque éclaboussure ayant son propre jet sur un esquiveur. **Recommandation : (a)** — pour *Ricochant*, « la cible
  frappée, les autres ennemis vivants prennent leur part du coup » (le commentaire du code, `strategies.dart:65-66`) : sans impact, rien ne rebondit ; et le joueur
  lit « Esquive ! » sans voir les voisins blessés par un coup qui n'a pas eu lieu. Quand la cible principale n'esquive
  pas, une éclaboussure sur un Kobold a son propre jet (A11), dans les deux options.

**Aucune question de classe D.**

**Lectures tenues sans question**, que le compte rendu signalera :

- **La Foudre qu'une riposte charge se perd avant le tour ennemi.** La riposte du Slime d'orage pose sa Foudre pendant
  le tour du héros ; à 3 points, elle se rompt et charge le héros « jusqu'à la fin de la phase en cours » (ADR-117, D4 ;
  D86 du brainstorm v3), et la fermeture du tour du joueur la remet à 0 (`charge_rules.dart:324-352`) : personne ne
  frappe le héros pendant ce temps. Sous le seuil, elle reste et sert au tour ennemi. La règle acquise s'applique telle
  quelle, comme B137 pour le Gel ; le test manuel M8 la montre au propriétaire.
- Le Corbeau à ses PV max ne se soigne de rien.

---

## 2. Périmètre et état mesuré

**Dans le lot** : la place, la composition et le plateau ; le prix d'un effet ; la table `castable` étendue, la borne à
deux effets, l'interprète et son contexte ; la pose d'un statut ou d'une charge sur le héros, le vol de vie, le larcin
et le butin ; les traits, l'esquive dans le calcul partagé et le chemin des cartes, la riposte ; le journal des traits ;
les lecteurs — pastilles, phrases, statuts, fiche, textes flottants ; l'éditeur et le menu de debug ; sept ennemis, le
Gobelin, neuf sprites exportés.

| Hors du lot | Où |
|:---|:---|
| Plusieurs coups (#4), Rat alpha, invocation, aura, meute, perce-armure, choix d'intention (#11, #12, #14, #16) | Vague 5 |
| Les phases, viser un allié, soin de soi, dégâts différés, ouverture des tiers 4 et 5, tier boss (#10, #13, #15, #17 à #19) | Vagues 6, 8, 9, 10 |
| Épines, étourdissement, malédictions (P-44 lot 2), affixes d'élite (P-14), intentions cachées (P-19), la fuite du voleur | Au catalogue |
| Le « +1 » (B56) | La première intention à trois effets |
| Une contre-attaque en dégâts portée par un ennemi | Son premier ennemi (A12) |
| Faiblesse et Vulnérable posés par un ennemi | Vague 5 (A7) |
| Toute reprise du format des intentions ou de la mise en scène, hors l'arc à six | — |
| Tout équilibrage des ennemis existants, hors le larcin du Gobelin ; la difficulté, l'échelle des doses | B64, vague 7 |
| Renommer `TraitSystem` | — (A10) |

### 2.1. L'état mesuré

Les pièges de la fiche, relevés le 23/11 sans exécution, re-mesurés le 01/12 :

| Prémisse de la fiche | Mesure | Où |
|:---|:---|:---|
| L'esquive et les effets d'un même coup : les effets se résolvent indépendamment | **Vrai, des deux côtés.** L'interprète résout chaque effet sans rien garder du précédent ; la carte du héros aussi, un effet après l'autre | `enemy_effect_resolver.dart:34-45` ; `effect_resolver.dart:189-213` |
| Le vol de vie du héros compte les dégâts avant l'armure | **Vrai** : `_strike` rend les dégâts du pipeline, « ceux que le vol de vie compte » ; l'absorption vient après, dans `takeDamage` | `strategies.dart:94-96`, `:105-121` ; `entity_stats.dart:216-247` |
| Le rendu du combat ne suit pas l'inventaire | **Vrai** : l'or n'est montré nulle part en combat — `GoldIndicator` est sur la carte, la boutique, la forge ; `GameScreen` écoute le combat et le deck, pas l'inventaire | `game_screen.dart:607-621` ; `grep -rn GoldIndicator lib` |
| Le plafond d'ennemis est un entier, le plateau à cinq écrit en dur dans le contrôleur | **Vrai** : `generatedEnemies.length < maxEnemies` ; `i < 5` à l'ouverture, `remainingEnemies.length < 5` à la réserve. Le menu de debug a son propre plafond, **six** | `encounter_system.dart:276` ; `combat_controller.dart:149`, `:423` ; `debug_actions.dart:223` |
| La riposte se résout pendant le tour du héros, au milieu de sa carte | **Vrai** : le seul coup du héros sur un ennemi est `_strike`, au milieu de la boucle des coups et des effets ; la vague 3 a laissé ce chemin identique | `strategies.dart:38-91` ; ADR-124, point 5 |

Ce que le cadrage a lu le 21/11 (§3), re-mesuré :

| Lecture du cadrage | Mesure |
|:---|:---|
| La valeur d'une attaque inclut la Puissance | Vrai : `effectiveEffect` (`enemy_instance.dart:37-48`) |
| Le panneau des intentions, le badge, l'indicateur de statuts | **Partis** avec la mise en scène (B108, B103) : `enemy_intents_panel.dart`, `stat_badge.dart`, `status_indicator.dart` n'existent plus ; les pastilles et les phrases vivent dans `lib/game/systems/intent_texts.dart`, l'infobulle dans `lib/ui/widgets/hud/intent_tooltip.dart` |
| Le nombre d'ennemis est un entier ; un tier tous les cinq actes, plafonné à 3 ; le prix `tier × 15 + PV / 4 + dégâts × 2 × (1 + critique)` | Vrai : `encounter_system.dart:276`, `:25`, `:55-58`, `:209` |
| `repositionEnemies` rétrécit les cartes trop nombreuses | **Remplacé** par l'arc : `placeOnArc` place chaque ennemi par sa largeur, à `32°` jusqu'à cinq, `128 / (n − 1)` au-delà, puis côte à côte et réduit d'un facteur commun — six ennemis s'y posent déjà, sans code neuf | `layout_system.dart:51-83` ; `arc_layout.dart:52`, `:65` |
| Seule l'entrée de debug pose une charge sur le héros | Vrai : la table n'admet aucun effet vers le héros hors du coup | `enemy_intent.dart:90-98` ; `debug_actions.dart:256` |

Et ce que la re-mesure ajoute :

| Sujet | Mesure | Où |
|:---|:---|:---|
| La fiche nomme `intent_pips.dart` et `enemy_intents_panel.dart` | **Faux depuis la mise en scène** : voir ci-dessus | `ls lib/ui/widgets/hud/` |
| Le défaut S9 de la vague des charges, « bloquant pour le premier contenu qui pose du Feu ou du Poison sur le héros » | **Résolu** : `_isCombatOver` garde l'ouverture du tour du joueur et la fin de la phase ennemie | `turn_phase_manager.dart:26-27`, `:58`, `:163` ; ADR-117, « Laissé pour la file » |
| Le héros gelé en plein tour | La rupture du Gel du héros passe « en attente » à la pose, devient active au début de son tour suivant, et s'éteint à la fin de celui-ci — B137 sans code neuf | `charge_rules.dart:85-96`, `:357-366`, `:343-347` |
| Une charge déjà rompue sur le héros | Un Gel en attente ne reçoit plus rien jusqu'à sa fin : une riposte ou un coup du Slime de givre n'y posent rien | `charge_rules.dart:75` |
| Un soin d'ennemi à l'écran | Un son, pas de texte | `combat_entity.dart:692-701` |
| Les sprites livrés | Tous ont deux calques, Ombre et Créature ; canevas : Rat 97 × 136, Slime 128 × 122, Slime de givre 127 × 129, Slime de braise 128 × 124, Slime d'orage 113 × 136, Araignée 188 × 153, Corbeau 196 × 196, Kobold 227 × 286, Gobelin 138 × 196 | `.aseprite` sous `art_src/sprites/*/tier_1/` |
| Les dossiers d'ennemis déclarés | Quatre | `pubspec.yaml:53-56` |
| Le filet de la vague 3 lit les vraies données des quatre ennemis | Il lit l'intention du Gobelin, ses pastilles et ses phrases : le larcin change ces lignes-là | `test/unit/enemy_phase_characterization_test.dart:38`, ses lectures `:55-82` |
| Le parcours de `castable` | Deux tests lisent chaque ligne par tous les lecteurs, un troisième veut une stratégie par ligne | `enemy_intent_test.dart:402` ; `enemy_effect_resolver_test.dart:161` |
| Numéro d'ADR | Le dernier est ADR-126 : le suivant est **ADR-127** | `.obsidian_vault/_adr/` |

Des prémisses des sources trouvées fausses : la page des prérequis 4 et 5 (Q4b) compte le +6 pour la Puissance de l'Orc
(81,9) — B58 suit le 28/07, qui ne le comptait pas (A4) ; l'Orc reste l'exception de B130 dans les deux lectures, et rien
ne change à ses valeurs. La fiche, « Ce que le joueur voit », écrit « chacun dans son cadre de tier 1 » : périmé par B101.

---

## 3. Où vit chaque chose

| Élément | Couche | Fichier | Pourquoi |
|:---|:---|:---|:---|
| `EnemyTrait`, `DodgeTrait`, `RiposteTrait`, `TraitKind` | Modèle | `lib/models/enemy_trait.dart` *(nouveau)* | A10 ; pur, 1:1 avec `traits` |
| La table étendue (`priced`, `role`), `maxEffects` à 2, `IntentFollow` | Modèle | `lib/models/enemy_intent.dart` | A4, A6, A14 |
| `place`, `traits`, `carriesEffect`, leurs refus | Données | `lib/models/data/enemy_data.dart` | 1:1 avec `enemy.json` |
| `loot` | Modèle | `lib/models/enemy_instance.dart` | A9 |
| `traitLog` | Modèle | `lib/models/entity_stats.dart` | A13 ; hors sauvegarde |
| `dodges` | Service pur | `lib/game/services/damage_pipeline.dart` | A11 |
| `EnemyCast.inventory`, `EnemyStrike` | Service | `lib/game/services/enemy_effects/enemy_effect_resolver.dart` | A8, A9 |
| La branche `hero` d'`ApplyStatusStrategy`, `DrainStrategy`, `StealGoldStrategy`, la frappe qui note `EnemyStrike` | Service | `lib/game/services/enemy_effects/enemy_effect_strategies.dart` | A7 à A9 |
| La riposte et la chance d'esquive d'un ennemi | Calcul pur | `lib/game/systems/enemy_trait_rules.dart` *(nouveau)* | A10 à A12 |
| L'esquive et la riposte dans le coup du héros ; ce que lie un coup esquivé (P1, P8) | Service | `lib/game/services/effects/strategies.dart`, `effect_strategy.dart`, `lib/game/services/effect_resolver.dart` | A11, A12, P1, P8 |
| Ce que la carte a entièrement manqué, jusqu'au passif (P6) | Contrôleur, passifs | `combat_controller.dart` (`_afterCardPlayed`), `lib/game/systems/passives/passive_strategy.dart` (`PassiveEvent`), `passive_strategies.dart` (`MageMarkPassive`) | P6 |
| Le prix, la composition en places, `fitsOnBoard` | Calcul pur | `lib/game/systems/encounter_system.dart` | A2 à A5 |
| L'ouverture du plateau et la réserve | Contrôleur | `lib/game/controllers/combat_controller.dart` | A5 |
| `EnemyCast` reçoit l'inventaire | Contrôleur | `lib/game/controllers/combat/turn_phase_manager.dart` | A9 |
| `loseGold` | Contrôleur | `lib/game/controllers/inventory_controller.dart` | A9 |
| Les pastilles, les phrases | Calcul pur | `lib/game/systems/intent_texts.dart` | A15, A16 |
| Les lignes d'un trait et du butin ; leurs tons | Calcul pur | `lib/game/systems/status_readout.dart` | A17 |
| L'ordre de la ligne des statuts | Calcul pur | `lib/game/systems/ornament_layout.dart` (`statusIcons`) | A20 |
| « Esquive ! », « Riposte ! », « −5 or » | Flame | `combat_entity.dart`, `enemy_card.dart` | A13, A17 |
| La fiche : la section des traits, le butin, la phrase | Flutter | `enemy_sheet_view.dart`, `enemy_sheet_panel.dart` | P5, A16 |
| Les textes | l10n | `lib/l10n/app_fr.arb`, `app_en.arb` | §6.6 |
| L'onglet Ennemi | Outil | `lib/services/content_editor/entity_descriptor.dart` | §7.1 |
| L'onglet Combat ; son plafond lu sur `EncounterSystem.boardEnemies` | Outil | `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_combat_tab.dart` | §7.2 |
| Sept dossiers d'ennemis, le Gobelin et le Slime | Données | `assets/data/enemies/<id>/` | §4.6 |

**Aucun champ neuf** sur `CombatState` ni `RunState`. `TraitSystem` ne change pas.

---

## 4. Données

### 4.1. Le fichier d'un ennemi

`assets/data/enemies/slime_givre/enemy.json` :

```json
{
  "id": "slime_givre",
  "name_en": "Frost Slime",
  "name_fr": "Slime de givre",
  "maxHp": 18,
  "baseDamage": 3,
  "spritePath": "assets/data/enemies/slime_givre/sprite.png",
  "shadowPath": "assets/data/enemies/slime_givre/sprite_shadow.png",
  "tier": 1,
  "xp": 30,
  "critChance": 5,
  "gold": 11,
  "intents": [
    { "effects": [
      { "type": "damage", "value": 3, "target": "hero" },
      { "type": "apply_status", "statusId": "freeze", "value": 2, "target": "hero" }
    ] }
  ],
  "traits": [
    { "type": "riposte", "chance": 50, "effects": [
      { "type": "apply_status", "statusId": "freeze", "value": 1, "target": "hero" }
    ] }
  ]
}
```

Deux clés neuves, facultatives : **`place`** (`1` ou `0.5`, 1 par défaut, A1) et **`traits`** (une liste, vide par défaut).
Le reste du fichier ne change pas.

### 4.2. La table de ce qu'un ennemi porte

```dart
/// Le rôle d'une ligne : en tête d'une intention, ou en complément d'un coup (A6).
enum CastableRole { lead, follow }

class CastableEffect {
  final String type;
  final EnemyEffectTarget target;
  final Set<String>? statusIds;
  final CastableRole role;
  /// Vrai si l'ennemi qui le porte paie le prix d'un effet (A4, B58).
  final bool priced;
  /// Pour `apply_status` : `duration` exigée (un statut) ou refusée (une charge).
  final bool? needsDuration;
  …
}

static const List<CastableEffect> castable = [
  CastableEffect('damage', hero, role: lead),
  CastableEffect('armor', self, role: lead),
  CastableEffect('apply_status', self, statusIds: {'might'}, role: lead),
  CastableEffect('apply_status', hero, statusIds: {'poison'}, role: follow, priced: true, needsDuration: true),
  CastableEffect('apply_status', hero, statusIds: {'freeze', 'burn', 'shock'}, role: follow, priced: true, needsDuration: false),
  CastableEffect('lifesteal', self, role: follow, priced: true),
  CastableEffect('steal_gold', hero, role: follow, priced: true),
];
```

`needsDuration` reste nul sur la ligne de la Puissance : sa `duration` reste facultative, comme aujourd'hui
(`test/unit/enemy_intent_test.dart:200-205` en charge une sans), et l'exiger durcirait un refus qu'aucune décision ne
demande. Les clés admises sur un effet ne changent pas (`type`, `value`, `statusId`, `duration`,
`target`, `enemy_intent.dart:100-106`) ; `statusId` et `duration` restent refusées hors d'`apply_status` (`:134-143`).
`value` d'un `lifesteal` est un pourcentage, de 1 à 100 ; d'un `steal_gold`, un nombre d'or ≥ 1.

**Une ligne neuve exige** son genre (`IntentKind` pour une tête, `IntentFollow` pour un complément), ses lecteurs, et
sa stratégie : les trois tests de parcours de la vague 3 la lisent (§9).

### 4.3. Un trait

```dart
// lib/models/enemy_trait.dart
enum TraitKind { dodge, riposte }

/// Un trait : permanent, porté dès l'entrée en combat (A10).
sealed class EnemyTrait {
  TraitKind get kind;
  /// La chance du jet, en points de pourcentage, de 1 à 100.
  int get chance;
  factory EnemyTrait.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
}

final class DodgeTrait implements EnemyTrait { final int chance; … }

final class RiposteTrait implements EnemyTrait {
  final int chance;
  /// Résolus sur le héros quand la riposte part, dans l'ordre (A12).
  final List<EnemyEffect> effects;
  …
}
```

`{ "type": "dodge", "chance": 20 }` ; `{ "type": "riposte", "chance": 50, "effects": [ … ] }`. Les effets d'une riposte se
lisent par `EnemyEffect.fromJson`, la même table, et **seules les lignes `apply_status` → `hero`** y sont admises — un
statut ou une charge ; un `steal_gold`, un `lifesteal` ou un `damage` de riposte sont refusés (A12). En `0.6.4`, la
liste `effects` d'une riposte porte **un effet** (A12). La borne de `chance`, de 1 à 100, ne se vérifie qu'au
chargement, dans `fromJson` ; les constructeurs l'admettent de 0 à 100, pour la copie que le menu de debug force
(§7.2).

### 4.4. Les refus du chargement

| Écrit dans `enemy.json` | Refusé parce que |
|:---|:---|
| `place` autre que `1` ou `0.5` | A1 |
| Une intention de plus de deux effets | B56 (A6) |
| Un complément en tête, seul, ou après autre chose qu'un `damage` → `hero` ; deux `damage` | A6 ; plusieurs coups : vague 5 (B54) |
| Un `apply_status` → `hero` d'un statut hors de `{poison}` ou d'une charge hors de `{freeze, burn, shock}` | La table (A7) |
| `duration` absente sur un statut, présente sur une charge | A7 |
| `value` d'un `lifesteal` hors de 1 à 100, d'un `steal_gold` sous 1 | §4.2 |
| Un trait d'un type inconnu, sans `chance`, une `chance` hors de 1 à 100 | A10 |
| Deux traits du même type | Une seule chance par jet |
| `effects` sur une esquive ; une riposte sans `effects`, vide, ou de plus d'un effet | A10, A12 |
| Un effet de riposte hors des lignes `apply_status` → `hero` — un `damage`, un `steal_gold`, un `lifesteal` compris | A12 |
| Une clé inconnue sur un trait (`chance`, `effects`, `type` seulement) | Comme sur un effet (A6 de la vague 3) |

Le message nomme l'ennemi, l'intention ou le trait (son indice) et la règle : « `kobold_eclaireur`, trait 0 : chance
`0` — admise : de 1 à 100 ».

### 4.5. Ce qu'un ennemi porte, lu une fois

`EnemyData.carriesEffect` : vrai si l'un de ses traits existe, ou si un effet d'une de ses intentions est admis par une
ligne `priced` de la table. Le prix (§5.1) et un test (§9) le lisent ; aucun autre code ne redit la règle.

### 4.6. Les sept ennemis et le Gobelin

Les valeurs de B53, le critique de B129, l'XP et l'or de B130 ; le prix à l'acte 1, niveau 1, recalculé par la formule
de §5.1.

| Id | `name_fr` · `name_en` | PV · dégâts · crit | Place | Intention | Traits | Prix | XP · or |
|:---|:---|:---|:---:|:---|:---|:---:|:---:|
| `rat` | Rat · Rat | 8 · 3 · 5 | 0.5 | `damage 3` | — | 11,65 | **10 · 7** |
| `slime_givre` | Slime de givre · Frost Slime | 18 · 3 · 5 | 1 | `damage 3`, `apply_status freeze 2` | riposte 50 : `freeze 1` | 31,8 | 30 · 11 |
| `slime_braise` | Slime de braise · Ember Slime | 18 · 3 · 5 | 1 | `damage 3`, `apply_status burn 1` | riposte 50 : `burn 1` | 31,8 | 30 · 11 |
| `slime_orage` | Slime d'orage · Storm Slime | 18 · 4 · 5 | 1 | `damage 4`, `apply_status shock 1` | riposte 50 : `shock 1` | 33,9 | 30 · 11 |
| `araignee_venimeuse` | Araignée venimeuse · Venomous Spider | 16 · 2 · 5 | 1 | `damage 2`, `apply_status poison 1`, **3 tours (provisoire, P2)** | — | 29,2 | 25 · 10 |
| `corbeau_charognard` | Corbeau charognard · Carrion Crow | 16 · 4 · 5 | 1 | `damage 4`, `lifesteal 50` → `self` | — | 33,4 | 30 · 11 |
| `kobold_eclaireur` | Kobold éclaireur · Kobold Scout | 14 · 4 · 5 | 1 | `damage 4` | esquive 20 | 32,9 | 30 · 11 |
| `gobelin` | Gobelin · Goblin *(inchangé)* | 28 · 5 · 10 *(inchangé)* | 1 | `damage 5`, **`steal_gold 5`** → `hero` | — | **39,0** | 35 · 12 *(inchangé)* |

Tous au tier 1 ; `baseDamage` est la valeur du coup ; toutes les cibles sont `hero`, sauf le vol de vie (`self`) ; le
coup est `{ "type": "damage", "value": v, "target": "hero" }`. Un seul pas de cycle pour chacun : une intention, répétée.
**Le Gobelin** ne change que d'intention (B49, B57) : ses PV, ses dégâts, son critique, son XP et son or restent — B130 les
retrouve, son larcin compté. Le Slime, le Squelette et l'Orc ne changent pas de donnée.

### 4.7. Les sprites

| Source (`art_src/sprites/`) | Cible (`assets/data/enemies/`) | Taille |
|:---|:---|:---|
| `rat/tier_1/rat.aseprite` | `rat/` | 97 × 136 |
| `slimes/tier_1/slime_givre.aseprite` | `slime_givre/` | 127 × 129 |
| `slimes/tier_1/slime_braise.aseprite` | `slime_braise/` | 128 × 124 |
| `slimes/tier_1/slime_orage.aseprite` | `slime_orage/` | 113 × 136 |
| `araignee/tier_1/araignee.aseprite` | `araignee_venimeuse/` | 188 × 153 |
| `corbeau/tier_1/corbeau.aseprite` | `corbeau_charognard/` — l'ombre, transparente (A19) | 196 × 196 |
| `kobold/tier_1/kobold.aseprite` | `kobold_eclaireur/` | 227 × 286 |
| `slimes/tier_1/slime.aseprite` | `slime/`, **remplace** le sprite et l'ombre en jeu | 128 × 122 |
| `gobelin/tier_1/gobelin.aseprite` | `gobelin/`, **remplace** le sprite et l'ombre en jeu | 138 × 196 |

Chaque sprite, deux commandes, depuis `art_src/tools/` (`art_src/docs/workflow_creature.md:388`) :
`python export_jeu.py <source> ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille LxH`, puis la même
avec `--calques Ombre` vers `sprite_shadow.png`. Aucune couleur convertie. Pour le Corbeau, le plan vérifie d'abord que son
calque Ombre est vide ; s'il ne l'était pas, l'export s'arrête et la question remonte au propriétaire. Le contrôle des
sprites livrés (`referential_integrity_test.dart:638-647`, `_spriteFaults` `:661-696`) refuserait l'ombre vide du Corbeau
et les pattes de l'Araignée sous son sol : il s'amende avant l'export, comme A19 le dit — deux paramètres nommés, que
seul le test des ennemis passe ; celui des héros (`:596-617`) garde sa règle stricte. Puis
`dart run tool/sync_assets.dart` ajoute les sept dossiers au `assets:` de `pubspec.yaml` (`:53-56`), et `--check` passe.

---

## 5. Le moteur

### 5.1. La place, le prix et le plateau

```dart
// EncounterSystem
static const int boardPlaces = 5;
static const int boardEnemies = 6;

/// Le prix d'un effet (B58), une fois par ennemi qui en porte un (A4).
static const double effectPrice = 6.0;

/// Le prix d'aujourd'hui, plus [effectPrice] si `data.carriesEffect`, le tout
/// multiplié par `data.place` (A3).
static double calculateCombatRating({…});

/// Vrai si [incoming] entre sur un plateau de [board] : la somme des places
/// reste ≤ [boardPlaces], le compte ≤ [boardEnemies] (A5).
static bool fitsOnBoard(Iterable<EnemyData> board, EnemyData incoming);
```

`calculateCombatRating` (`encounter_system.dart:181-210`) garde son terme d'aujourd'hui, à l'échelle de l'acte et du
niveau, et ajoute un prix d'effet **fixe**, qui ne suit pas l'acte (le 28/07, §3) : `(tier × 15 + PV / 4 + dégâts × 2
× (1 + crit)) + 6·[carriesEffect]`, puis `× place`. Les ennemis livrés gardent leur prix, sauf le Gobelin (+6, B58).

`generateEnemiesForLevel` (`:212-306`) : la boucle s'arrête quand les places tirées atteignent `maxEnemies` ou quand
aucun candidat ne tient à la fois dans le budget restant et dans les places restantes ; un candidat d'une place ne tient
plus quand il ne reste qu'une demie. Le tirage lit les places par `maxEnemies`, non par `fitsOnBoard` : il compose le
combat, réserve comprise, et le plateau se remplit ensuite. Le repli (`:292-303`) garde sa règle, le moins cher : un
Rat, si le pool en a un — il n'est plus atteint qu'avec un budget sous le prix du Rat (11,65 à l'acte 1, niveau 1).

**L'ouverture** (`combat_controller.dart:144-155`) : les ennemis tirés, dans l'ordre, entrent sur le plateau tant que
`fitsOnBoard` le permet ; le premier qui ne tient pas et tous ceux qui le suivent vont à la réserve. **La réserve**
(`:420-428`) : après le nettoyage des morts, tant que la tête de la file tient sur le plateau restant, elle entre, son
intention tirée. Deux rats peuvent remplacer un ennemi d'une place mort ; un ennemi d'une place peut attendre la mort
d'un second rat. **L'arc** reçoit jusqu'à six ennemis et place chacun par sa largeur (`layout_system.dart:51-83`) : deux
rats côte à côte, sans règle propre (B104). Le menu de debug garde son plafond de six, hors des places, lu désormais sur
`EncounterSystem.boardEnemies` (§7.2).

### 5.2. Le format d'une intention à deux effets

`EnemyIntent.fromJson` admet une ou deux entrées dans `effects` ; deux, c'est `[damage → hero, complément]` (A6).
L'interprète les résout dans l'ordre, jusqu'au dernier (`enemy_effect_resolver.dart:34-45`). `effectiveEffect` porte
toujours sur les seuls `damage` (`enemy_instance.dart:37-48`) : les doses, le pourcentage et l'or sont tels qu'écrits.
`EnemyActionCue.of` rend `strike` pour toute intention qui porte un coup (`enemy_action.dart:15-23`) : l'élan ne change pas.

### 5.3. L'interprète et son contexte

```dart
class EnemyCast {
  final String casterId;
  final CombatController combat;
  final RunController run;
  final InventoryController inventory;   // A9
  final ChargeCatalog charges;
  …
}

/// Ce que la dernière frappe de la résolution a fait : les PV que le héros a
/// perdus (A8). Neuf à chaque appel de [EnemyEffectResolver.resolve].
class EnemyStrike { int hpLost = 0; }

abstract class EnemyEffectStrategy {
  void resolve(EnemyCast cast, EnemyEffect effect, EnemyStrike strike);
}
```

| Stratégie | Ce qu'elle fait |
|:---|:---|
| `StrikeHeroStrategy` *(complétée)* | Comme aujourd'hui (`enemy_effect_strategies.dart:17-34`) ; elle écrit dans `strike` les PV du héros avant le coup moins ceux d'après |
| `ApplyStatusStrategy` *(branche neuve)* | `self` : la Puissance, inchangée (`:56-74`). `hero` : une charge du catalogue par `ChargeRules.pose(heroStats, charge, value, ChargeBearer.hero)` dans `run.updateHeroStats` ; un statut par `createStatus(statusId, value, duration)` — sans source, la règle des statuts autres que la Puissance (`effect_resolver.dart:18-29`) — puis `run.addStatus` |
| `DrainStrategy` *(neuve)* | `lifesteal` → `self` : soigne le lanceur de `(value × strike.hpLost + 50) ~/ 100` **(provisoire, P3)**, borné à ses PV max ; rien si `hpLost` est nul |
| `StealGoldStrategy` *(neuve)* | `steal_gold` → `hero` : `n = inventory.loseGold(value)` ; si `n > 0`, le lanceur gagne `n` à son `loot` |

Le registre (`:76-80`) gagne `lifesteal` et `steal_gold`. `TurnPhaseManager.resolveEnemyIntent` passe
`ref.read(inventoryProvider.notifier)` (`turn_phase_manager.dart:197-205`). Les gains passent toujours par `StatGains`
(`stat_gain_single_passage_test.dart`) : un soin n'en est pas un, comme le soin du héros
(`player_stats_manager.dart:177-191`).

### 5.4. L'esquive

```dart
// DamagePipeline
/// L'étape 0 du calcul partagé (B4, A11) : vrai si le coup est esquivé. Ne
/// tire rien sous 1 %.
static bool dodges(int chance, {Random? random});

// EnemyTraitRules (lib/game/systems/enemy_trait_rules.dart)
static int dodgeChance(EnemyInstance enemy);         // 0 sans trait d'esquive
static RiposteTrait? riposteOf(EnemyInstance enemy);
```

**Dans le coup du héros** (`_strike`, `strategies.dart:97-122`), avant le pipeline : si
`DamagePipeline.dodges(EnemyTraitRules.dodgeChance(enemy))`, le coup est esquivé — l'ennemi reçoit une entrée `dodge` à
son `traitLog`, rien d'autre ne lui est écrit (ni dégâts, ni `noteHit`), le coup compte 0 pour le vol de vie et la rune
*Vampirique* (`:90-91`), et `_strike` rend 0. Un jet par coup : chaque coup d'un effet à plusieurs coups, chaque cible
d'une carte sur tous les ennemis, chaque éclaboussure de *Ricochant* qui part. **Un coup esquivé sur la cible unique ne
ricoche pas (provisoire, P8 a)** : `DamageEffectStrategy.resolve` (`strategies.dart:51-87`) ne lance l'éclaboussure
(`:65-86`) que si `_strike` sur la cible (`:57-64`) a porté ; `_strike` rend donc aussi s'il a été esquivé. **La frappe
ennemie** n'appelle pas `dodges` : le héros n'a pas de trait (A11).

**Ce qu'un coup esquivé ne pose pas (provisoire, P1 a).** `EffectResolver._resolveEffects` (`effect_resolver.dart:180-214`)
crée, pour une résolution de la carte — l'écho en est une seconde, avec un registre neuf et des jets neufs —, un
registre des coups, `StrikeLedger` : chaque effet de dégâts y écrit, par cible, s'il l'a touchée au moins une fois ou si
tous ses coups sur elle ont été esquivés. `ApplyStatusEffectStrategy` (`strategies.dart:229-315`, `resolve` `:231-284`),
pour une cible ennemie, ne pose rien sur un ennemi que le dernier effet de dégâts **qui le précède** dans la résolution a
entièrement manqué ; ce qui précède tout coup se pose. Le registre passe aux stratégies par un paramètre neuf de
`EffectStrategy.resolve` (`effect_strategy.dart:9-19`), que les stratégies autres que les dégâts et les statuts ignorent.
**La Marque du Mage (provisoire, P6 a)** : `_resolveEffects` crée et **rend** son registre ; `resolveCard` garde son
`bool` (que quinze tests assertent, `grep -rn "expect(played" test/unit`) et verse, des registres de ses résolutions, les
ennemis que la carte a entièrement manqués — ceux qu'aucune résolution n'a touchés, l'écho compris — dans un
**collecteur passé par un paramètre nommé facultatif**, que seul le contrôleur passe (arbitrage de l'orchestrateur, O7) ;
`applyPlayerCardPlay` (`combat_controller.dart:228-256`) et `playSignature` (`:265-308`) le transmettent à
`_afterCardPlayed` (`:316-355`), qui le met dans `PassiveEvent` ; `MageMarkPassive` ne pose rien sur un tel ennemi et
ne consomme pas son compteur. Le Poison et le Feu déjà posés ne s'esquivent pas : ils ne passent pas par `_strike` (B4).
**Un Kobold gelé esquive (provisoire, P7 a)** : `dodgeChance` ne lit pas les charges.

### 5.5. La riposte

Dans `_strike`, une fois le coup écrit (`:112-120`), si les dégâts du pipeline valent au moins 1 (B133), si le porteur est
encore vivant (`currentPv > 0`, B135), relu dans l'état après l'écriture et non sur l'instantané `enemy` que `_strike` a
reçu, et si `EnemyTraitRules.riposteOf(enemy)` existe — gelé ou non (provisoire, P7 a) :

1. le jet de sa chance, un par coup (B132) — `Random?` facultatif, comme l'esquive ;
2. réussi : une entrée `riposte` au `traitLog` du porteur, puis
   `EnemyEffectResolver.resolve(EnemyCast(enemy.id, …), [for (e in riposte.effects) enemy.effectiveEffect(e)])` —
   l'inventaire et le catalogue des charges lus par `runController.ref`, comme le catalogue l'est déjà (`:36`).

Elle **s'ajoute** à ce que le slime pose en attaquant (B134) : ce sont deux chemins, l'intention à son tour, la riposte au
tour du héros. **L'ordre** : la riposte part entre deux coups, avant l'effet suivant de la carte, avant l'écho, avant les
passifs et les reliques de la carte jouée (`combat_controller.dart:316-355`) et avant le nettoyage des morts (`:354`) ; un
coup suivant de la même carte voit la charge posée. **Le héros gelé** par une riposte : sa rupture passe en attente,
devient active au début de son tour suivant et réduit alors ses dégâts de 50 % (B137, `charge_rules.dart:357-391`) — la
fin du tour en cours se joue normalement. Un héros dont le Gel est déjà en attente ne reçoit rien de plus
(`charge_rules.dart:75`). **La Foudre** posée par une riposte suit sa règle (§1.3, lectures tenues). Une riposte ne porte
aucun `damage` en `0.6.4` (A12) : elle ne tue pas le héros, et la carte se résout jusqu'au bout.

### 5.6. Le journal des traits

`EntityStats.traitLog`, une `List<TraitKind>`, une entrée par esquive ou par riposte, dans l'ordre ; vide par défaut,
`copyWith` le garde, `clearCombatEffects` le vide, ni `toJson` ni `fromJson` ne le lisent — la règle de `chargeHits`
(`entity_stats.dart:29-32`, `:178-179`).

---

## 6. Ce que le joueur lit

### 6.1. Les pastilles

`IntentPips.of` (`intent_texts.dart:34-51`) rend toujours une pastille par effet, dans l'ordre : au tier 1, deux au plus
(B56). Le coup garde ses paliers ; un complément prend les visuels d'A15 par `IntentFollow` ; un ennemi gelé, toutes
grisées et barrées (B10). `IntentTexts.compactValue` (`:82-85`) reçoit `l10n`, pour le pourcentage, et lit le **rôle**
de la ligne (A15) : un complément rend sa valeur nue — la dose d'un statut ou d'une charge, le pourcentage d'un vol de vie
(`intentPercent`, §6.6), l'or d'un larcin ; une tête garde la règle d'aujourd'hui (la Puissance « +2 », l'Armure « +10 »).

| Ennemi | Pastilles, à l'acte 1 |
|:---|:---|
| Rat | ⚡ 3 (orange) |
| Slime de givre | ⚡ 3 · ❄ 2 (bleu clair) |
| Slime de braise | ⚡ 3 · 🔥 1 (orange) |
| Slime d'orage | ⚡ 4 · ⚡ 1 (ambre) — M5 |
| Araignée venimeuse | ⚡ 2 · 🧪 1 (vert) ; libellé « Attaque Rapide : 2 », sans nom propre (provisoire, P4) |
| Corbeau charognard | ⚡ 4 · ♥ 50 % (vert) |
| Kobold éclaireur | ⚡ 4 |
| Gobelin | ⚡ 5 · 💲 5 (or) |

Les icônes sont des icônes Material (`bolt`, `ac_unit_rounded`…) ; les émojis du tableau les figurent.

### 6.2. L'infobulle et la fiche — la phrase d'une intention à deux effets

Le libellé reste celui du coup (« Attaque Rapide : 3 », `IntentTexts.label`, `:112-115`) ; l'Araignée n'a pas de nom
propre (provisoire, P4). La phrase (`explanation`, `:91-109` ; `EnemySheetView._sentence`, `enemy_sheet_view.dart:95-106`) :
celle du coup seul quand l'intention n'a qu'un effet, inchangée ; sinon une clé par complément. `{status}` est le nom du
statut (`statusName`) ou de la charge (`ChargeData.name`) : `explanation` reçoit la fonction qui le donne par un
paramètre **nommé et facultatif**, `statusName`, `l10n.statusName` par défaut ; tout lecteur du jeu passe celle qui lit
aussi le catalogue des charges. Les appels d'aujourd'hui, qui ne le passent pas, restent tels quels : celui du filet de
la vague 3 (`enemy_phase_characterization_test.dart:69-74`) — c'est l'invariant de la partie 1 (§10) — et celui du
parcours de la table (`enemy_intent_test.dart:387`), qui change pourtant à la ligne d'avant, `compactValue(intent.lead)`
(`:386`), avec le `l10n` de §6.1.

| Clé | Français | Anglais |
|:---|:---|:---|
| `intentAttackAfflictExplanation` | À son tour, {enemy} attaquera le héros pour {value} dégâts et lui posera {amount} {status}. | On its turn, {enemy} will attack the hero for {value} damage and apply {amount} {status}. |
| `intentAttackDrainExplanation` | À son tour, {enemy} attaquera le héros pour {value} dégâts et se soignera de {percent} % des PV qu'il lui fera perdre. | On its turn, {enemy} will attack the hero for {value} damage and heal for {percent}% of the HP it takes. |
| `intentAttackStealExplanation` | À son tour, {enemy} attaquera le héros pour {value} dégâts et lui volera {gold} or. | On its turn, {enemy} will attack the hero for {value} damage and steal {gold} gold. |
| `sheetIntentAttackAfflict` | Attaquera le héros pour {value} dégâts et lui posera {amount} {status}. | Will attack the hero for {value} damage and apply {amount} {status}. |
| `sheetIntentAttackDrain` | Attaquera le héros pour {value} dégâts et se soignera de {percent} % des PV qu'il lui fera perdre. | Will attack the hero for {value} damage and heal for {percent}% of the HP it takes. |
| `sheetIntentAttackSteal` | Attaquera le héros pour {value} dégâts et lui volera {gold} or. | Will attack the hero for {value} damage and steal {gold} gold. |

Les clés françaises gardent le pluriel de `intentAttackExplanation` (`app_fr.arb:234`, « 1 dégât » au singulier). Un
ennemi gelé garde `intentSkipped`.

### 6.3. Les statuts d'un ennemi

`statusIcons` (`ornament_layout.dart:176-184`) reçoit les traits par un paramètre **nommé et facultatif**, `traits`, vide
par défaut — ses appels d'aujourd'hui, dont `test/unit/ornament_layout_test.dart:100-182`, restent tels quels : **les
traits d'abord**, toujours montrés, puis les altérations, puis les bonus ; les trois premiers se montrent, le reste sous
« +N » (A20, `shownStatusCount`, `:75`). La valeur au repos d'un trait est son pourcentage par `intentPercent`
(« 20 % » / « 20% »).

| Entrée | Émoji, au repos | Ton | Fiche : titre · aide, en français | en anglais |
|:---|:---|:---|:---|:---|
| Esquive | 💨 « 20 % » | vert, `ReadoutTone.trait` | « Esquive 20 % » · « Esquive 20 % des coups du héros : un coup esquivé n'inflige rien, et ne pose rien de ce que la carte pose ensuite sur lui. » **(provisoire, P1 a)** | « Dodge 20% » · « Dodges 20% of the hero's hits: a dodged hit deals nothing, and applies nothing the card applies to it afterwards. » |
| Riposte | ↩️ « 50 % » | vert, `ReadoutTone.trait` | « Riposte 50 % » · « Quand le héros le frappe : 50 % de chances de lui poser 1 Gel. » | « Riposte 50% » · « When the hero hits it: 50% chance to apply 1 Freeze to the hero. » |
| Butin | 💰 « 5 » | or, `ReadoutTone.loot` | « Butin : 5 or » · « L'or volé est perdu. » | « Loot: 5 gold » · « Stolen gold is lost. » |

`StatusReadout` gagne `ofTraits(traits, …)` et `ofLoot(loot, l10n)` ; `StatusReadout.of` ne change pas
(`status_readout.dart:61-114`) ; `toneColor` (`:194-198`) gagne les deux tons. Le butin se range à la fin des bonus.
Le héros n'a ni trait ni butin : ses languettes ne changent pas.

### 6.4. La fiche de l'ennemi

`EnemySheetView.of` (`enemy_sheet_view.dart:59-92`) gagne `traits`, une liste d'entrées, que le panneau dessine **dans une
section « Traits » / « Traits », avant les bonus, en vert (provisoire, P5)** (`enemy_sheet_panel.dart:98-109`) ; une
section vide ne s'affiche pas (B34). Le butin est une entrée des bonus. La phrase de l'intention suit §6.2.

### 6.5. Les textes flottants

| Texte | Où | Couleur | Quand |
|:---|:---|:---|:---|
| « Esquive ! » / « Dodge! » | Au haut de la pile du Kobold | vert des bonus | Une entrée `dodge` de plus à son `traitLog` |
| « Riposte ! » / « Riposte! » | À côté du porteur | vert des bonus | Une entrée `riposte` de plus |
| « −5 or » / « −5 gold » | Au-dessus du héros | or | Le `loot` du voleur monte ; « −3 or » s'il ne restait que 3 or, rien s'il n'en restait pas (A17) |
| *(aucun)* | Le Corbeau | — | Il se soigne : la barre remonte, le son du soin, sans texte **(provisoire, P3 a)** |

`triggerHitReactions` (`combat_entity.dart:627`) lit la différence du `traitLog`, comme celle de `chargeHits`
(`:542-556`), un texte par entrée, décalés dans le temps ; `EnemyCard.updateStats` (`enemy_card.dart:257`) lit celle du
`loot` et fait flotter le texte au-dessus de `game.heroCard`. La charge que la riposte pose paraît sur le héros par ses
languettes, comme toute charge. Un vol de 0 or (le héros n'en a plus) ne montre rien : B57 plafonne le vol à l'or du
héros, et le butin ne bouge pas.

### 6.6. Les textes joueur

Neufs, en français et en anglais : les six phrases de §6.2 ; `intentPercent` (« {percent} % » / « {percent}% ») ;
`traitDodgeTitle`, `traitDodgeHint`, `traitRiposteTitle`, `traitRiposteHint`, `lootTitle`, `lootHint`,
`sheetSectionTraits` (« Traits » / « Traits ») ; `floatDodge`, `floatRiposte`, `floatGoldLost` (§6.5) — leurs textes
dans les deux langues sont ceux de §6.3 et §6.5. Les noms des ennemis sont dans leurs fichiers (§4.6), bilingues. Aucune
clé d'aujourd'hui ne change. Après chaque retouche d'un ARB, `flutter gen-l10n`.

---

## 7. Les outils

### 7.1. L'éditeur de contenu

L'onglet Ennemi (`entity_descriptor.dart:673-708`) lit la table, comme aujourd'hui (A14 de la vague 3) :

| Élément | `0.6.4` |
|:---|:---|
| `enumKeys` | `intents[].effects[].type`, `.target`, `.statusId` : la table étendue ; `traits[].type` : `dodge`, `riposte` ; `traits[].effects[].type`, `.target`, `.statusId` : les seules lignes `apply_status` → `hero` (le type `apply_status`, la cible `hero`, leurs statuts et charges). Les listes exactes que `entity_descriptor_test.dart:496-504` attend changent avec la table |
| `construct` | `EnemyData.fromJson` : les refus de §4.4 se voient avant l'écriture |
| `place`, `traits` | Facultatives : absentes du gabarit, qui ne change pas |

Les motifs à deux niveaux de liste sont déjà lus (`traits[].effects[]` comme `intents[].effects[]`).

### 7.2. Le menu de debug

L'onglet Combat (`debug_combat_tab.dart`) sert à atteindre chaque mécanisme en jeu :

| Besoin | Ce qui le donne |
|:---|:---|
| Faire entrer un ennemi du tier 1, deux rats, six ennemis | « Faire apparaître » (`:116-126`), qui liste déjà tous les ennemis ; plafond de six, hors des places, pour voir l'arc plein (`debug_actions.dart:220-250`) : `maxEnemiesOnBoard` lit désormais `EncounterSystem.boardEnemies`, et son commentaire (`:220-222`, qui parle encore de la « rangée » de la vague 2) dit le plateau de cinq places et six ennemis, que le menu dépasse exprès en places |
| Voir partir une esquive ou une riposte sans attendre le hasard | **Neuf** : pour chaque ennemi qui porte un trait, « Trait à 0 % · normal · 100 % » — `DebugActions.setTraitChance(read, enemyId, chance?)` remplace la donnée de cette instance par une copie au trait de chance forcée, `null` rend la donnée chargée. À 0 %, le trait reste, son icône à « 0 % » : la borne de 1 à 100 ne se vérifie qu'au chargement (§4.3) |
| Tester le plafond du larcin | « Or » de l'onglet Run (`DebugActions.setGold`, `debug_actions.dart:59`) |
| Geler le héros, le charger de Foudre | « Charges » du héros (`:256`), existant |
| Voir la composition en places | Un combat de l'acte 1 ou 2 (onglet Run : l'acte), et le journal du combat (`CombatDebugLogger`), qui écrit les ennemis tirés et le plafond |

`setTraitChance` écrit par `CombatController.updateEnemy`, comme les autres actions ; aucune règle de jeu ne lit le menu.

---

## 8. La sauvegarde

La sauvegarde ne contient aucun combat (`save_service.dart`, spec de la vague 3, §9) : rien à faire. `EnemyInstance.toJson`
écrit `place`, `traits` et `loot`, sans lecteur de persistance ; `EnemyInstance.fromJson` relit `loot`, et `place` et
`traits` refont l'aller-retour par `EnemyData.fromJson` : l'aller-retour de `test/unit/combat_state_test.dart:58` reste
vrai. `traitLog` est hors de `EntityStats.toJson`. Les sauvegardes ne se transfèrent pas d'une version à l'autre avant la
`1.0.0`.

---

## 9. Tests

**Sous [ADR-113](../../../.obsidian_vault/_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)** : les calculs, les
données, les contrôleurs ; aucun test d'écran neuf, tout ce qui se voit va au fichier de tests manuels. Base : 2165. Le
hasard se fixe par des ennemis de test à 0 ou 100 %, comme le critique, ou par le `Random?` des jets.

| Sujet | Fichier | Ce qu'il verrouille |
|:---|:---|:---|
| **Le format** | `test/unit/enemy_intent_test.dart` | Chaque refus de §4.4, nommé ; deux effets admis dans l'ordre `[damage, complément]` ; `maxEffects` vaut 2 (`:247`) ; les lignes neuves et leur rôle ; la Puissance sans `duration` toujours admise (`:200-205`). **Rouges dès la partie 1, à réécrire** : les messages qui citent la table entière, « admis : … » (`:105-118`, `:303-306`), suivent la table étendue |
| **Les traits** | `test/unit/enemy_trait_test.dart` *(nouveau)* | L'aller-retour ; les refus, dont un `steal_gold`, un `lifesteal`, un `damage` et un second effet dans une riposte ; `carriesEffect` (un trait, une ligne `priced`, et non la Puissance de l'Orc) |
| **Le prix et la composition** | `test/encounter_system_test.dart` | Le prix des quatre ennemis d'aujourd'hui inchangé sauf le Gobelin (+6) ; un ennemi de test à demi-place coûte la moitié ; à l'acte 1, un Rat tiré ne laisse tirer qu'un Rat ; la somme des places ne dépasse jamais `maxEnemies` ; `fitsOnBoard` (5 places, 6 ennemis) |
| **Le plateau et la réserve** | `test/unit/combat_controller_test.dart` | L'ouverture : cinq ennemis d'une place, et pas un sixième ; quatre et deux rats ; trois et quatre rats, le septième en réserve ; la file stricte, une tête d'une place bloquant les rats qui la suivent ; un mort d'une place fait entrer deux rats ; un ennemi d'une place attend la place que deux rats libèrent ; six ennemis d'une place posés par le debug, puis un mort : personne n'entre ; la victoire attend la réserve vide |
| **L'interprète** | `test/unit/enemy_effect_resolver_test.dart` | Le Poison sur le héros, sa durée ; Gel, Feu, Foudre par `ChargeRules.pose` (le Gel du héros à 5, la rupture en attente) ; le vol de vie sur les PV perdus, l'Armure ne compte pas, la demie vers le haut, borné aux PV max, rien sans PV perdus ; le larcin plafonné, l'inventaire à 0, le butin cumulé ; chaque ligne a sa stratégie (`:161`) |
| **L'esquive** | `test/unit/enemy_trait_rules_test.dart` *(nouveau)* | Contre un ennemi de test à 100 % : ni dégâts, ni `noteHit`, ni riposte, une entrée `dodge` par coup ; trois coups, trois jets ; une carte sur tous ; à 0 %, le jeu d'aujourd'hui ; le Poison et le Feu de l'ennemi le touchent ; `dodges(0)` ne tire rien ; un Kobold gelé esquive (P7 a) ; P1 (a) : la carte « dégâts puis Poison » ne pose rien sur l'esquiveur, la rune posée avant se pose ; P8 (a) : *Ricochant* sur une cible qui esquive n'éclabousse personne, une éclaboussure sur l'esquiveur a son propre jet ; P6 (a) : la Marque du Mage ne se pose pas sur l'ennemi que la carte a entièrement manqué, et son compteur reste ; l'écho : un registre neuf, des jets neufs |
| **La riposte** | même fichier | À 100 % : la charge sur le héros, une entrée `riposte` ; un jet par coup ; d'une signature ; sur tous les ennemis ; porteur tué, rien ; coup esquivé, rien (un ennemi de test aux deux traits) ; un coup de 0 au pipeline, rien ; absorbé par l'Armure, elle part ; le héros gelé : la rupture en attente, ses coups suivants du même tour pleins ; un Gel déjà en attente ne reçoit rien ; un porteur gelé riposte (P7 a) ; dans la seconde résolution de l'écho ; à 0 %, rien |
| **Le journal** | `test/unit/trait_log_test.dart` *(nouveau)* | `traitLog` gardé par `copyWith`, vidé par `clearCombatEffects`, absent de `toJson` |
| **Les lecteurs** | `intent_texts_test.dart`, `intent_pips_test.dart`, `enemy_sheet_view_test.dart`, `ornament_layout_test.dart`, le test de `status_readout` | Les pastilles de §6.1 (icône, couleur, valeur), comparées à `effect_icons.json` pour les statuts ; la Puissance et l'Armure gardent « +N » ; les six phrases en français et en anglais, le singulier ; `explanation` sans `statusName` inchangée ; les traits en tête et jamais sous « +N », le butin parmi les bonus, `statusIcons` sans `traits` inchangé (`ornament_layout_test.dart:100-182`) ; la section des traits de la fiche |
| **Les parcours de la table** | `enemy_intent_test.dart:402` | Chaque ligne, tête ou complément, et chaque intention et chaque riposte de chaque ennemi livré, par tous leurs lecteurs |
| **L'inventaire** | `test/unit/inventory_controller_test.dart` | `loseGold` : plafonné, rend ce qu'il a retiré |
| **Les ennemis livrés** | `enemy_intent_test.dart:309`, `real_bundle_load_test.dart:91`, `:117` | Les onze ennemis chargés ; les intentions et les traits de §4.6 ; **B130** : pour chaque ennemi livré sauf l'Orc, `xp` = le prix de l'acte 1, niveau 1, arrondi aux 5 du dessous, `gold` = 5 + `xp` / 5 |
| **Les comptes en dur des vrais assets** | `real_bundle_load_test.dart:26` (le titre, « 143 fichiers ») et `:59-67` (`enemy.json`, `4`) ; `entity_id_convention_test.dart:72-81` (`143`, « 4 enemy.json ») ; `test/unit/audio/audio_catalogue_test.dart:47-55` (`96` fichiers de contenu, « 4 ennemis ») | **Rouges à la partie 2** : 150 fichiers d'entité, 11 `enemy.json` ; 103 fichiers de contenu, « 11 ennemis » |
| **Le contrôle des sprites livrés** | `referential_integrity_test.dart:638-647` (les ennemis), `:596-617` (les héros), `_spriteFaults` `:661-696` | **Amendé avant l'export (partie 2)**, comme A19 : deux paramètres nommés, aux valeurs d'aujourd'hui par défaut ; le test des ennemis passe les tolérances — une ombre vide admise, une créature jusqu'à 11 pixels sous son sol admise, au-delà une faute — pour tous les ennemis ; celui des héros reste tel quel, à sa règle stricte. Les onze sprites d'ennemis et les trois héros passent |
| **Le filet de la vague 3** | `enemy_phase_characterization_test.dart` | **Inchangé à la partie 1.** À la partie 2, seules les attentes de lecture du Gobelin changent (ses lectures, `:55-82`) — deux pastilles, la phrase du larcin — ; ses PV et son Armure attendus restent mot pour mot, et le vérificateur relit ce diff ligne à ligne |
| **Le debug** | `debug_actions_test.dart` | `setTraitChance` : forcée, puis rendue |
| **L'éditeur** | `entity_descriptor_test.dart`, `entity_validator_test.dart` | Les motifs neufs, et les listes exactes de `entity_descriptor_test.dart:496-504` sur la table étendue ; un trait inconnu refusé ; le gabarit inchangé |
| Les gardes | `stat_gain_single_passage_test.dart`, `entity_id_convention_test.dart`, `sync_assets_test.dart` | Aucune addition en ligne ; les sept ids ; `pubspec.yaml` à jour |

**La preuve que le chemin des cartes ne change que là où la riposte et l'esquive entrent** : dans `git diff` sur
`lib/game/services/effects/` et `effect_resolver.dart`, seuls bougent `_strike` ; `DamageEffectStrategy.resolve`, là où il
appelle `_strike` sur la cible (`strategies.dart:57-64`) et sur les éclaboussures (`:77-84`), et la condition de
l'éclaboussure (`:67-68`, P8) ; `ApplyStatusEffectStrategy` ; le paramètre neuf de `EffectStrategy.resolve` et ses
implémentations ; dans `_resolveEffects`, le registre des coups qu'il crée et rend ; dans `resolveCard`, le collecteur
facultatif de P6, son `bool` gardé ; et, hors de ces fichiers, `applyPlayerCardPlay` (`combat_controller.dart:228-256`)
et `playSignature` (`:265-308`), qui passent le collecteur, `_afterCardPlayed`, `PassiveEvent` et `MageMarkPassive`
(P6) ; sur tout `git diff -- test`, aucune assertion du chemin du héros ne change — les quinze `expect(played…)`
compris —, les tests qui jouent une carte ne changent que pour passer le paramètre neuf, et le vérificateur le relit.

### 9.1. Ce qui s'atteint en jeu, et comment

| Élément | Comment l'atteindre |
|:---|:---|
| Deux rats, un rat et d'autres | Les combats de l'acte 1 et de l'acte 2 ; « Faire apparaître + Rat » |
| Six ennemis sur l'arc, la réserve | « Faire apparaître » jusqu'à six ; un combat de l'acte 6 et plus pour la réserve |
| Chaque complément | Faire apparaître l'ennemi ; laisser jouer sa phase |
| L'esquive, la riposte | « Trait à 100 % », puis frapper ; « normal » pour le hasard |
| Le larcin plafonné | Onglet Run, or à 3, puis laisser frapper le Gobelin |
| Le héros gelé par riposte | Charges du héros : 4 Gel, puis frapper un Slime de givre à 100 % |
| Une riposte de dégâts | **Pas en jeu** : refusée au chargement (A12) |

### 9.2. Les tests manuels

Le fichier de tests manuels de la vague (`bestiaire-vague-4`) les reprend :

| # | Ce que fait le propriétaire | Ce qu'il doit voir |
|:---:|:---|:---|
| M1 | Plusieurs combats de l'acte 1 | Des rats par deux, posés côte à côte sur l'arc, plus petits que leurs voisins ; les ennemis neufs, chacun son sprite ; le Slime et le Gobelin redessinés |
| M2 | Six ennemis (« Faire apparaître ») | L'arc à six, chacun à sa place, rien sous la barre du haut |
| M3 | Survole chaque ennemi neuf, ouvre sa fiche | Les pastilles de §6.1, le libellé du coup, la phrase à deux effets de §6.2, en français puis en anglais |
| M4 | Le Kobold, la ligne de ses statuts, sa fiche | 💨 « 20 % » en vert, en tête ; la section « Traits » et sa phrase (provisoire, P5) |
| M5 | Le Slime d'orage, ses deux pastilles ; puis le même en élite, ou monté par l'onglet Run, jusqu'à une attaque de 6 ou plus | Les deux éclairs se distinguent-ils ? À 6 et plus, l'attaque prend `flash_on`, le dessin même de la Foudre : seule la couleur les sépare (A15) |
| M6 | Frappe le Kobold, « Trait à 100 % » | « Esquive ! », aucun dégât ; une carte « dégâts puis Poison » ne lui pose rien (P1) ; une carte *Ricochant* qu'il esquive n'éclabousse pas ses voisins (P8) ; en Mage, la Marque ne s'y pose pas et la carte de dégâts suivante marque (P6) |
| M7 | Frappe un Slime de givre, « Trait à 100 % », d'une carte à plusieurs coups | « Riposte ! » à chaque coup, le Gel qui monte sur le héros ; à 5, le héros gelé au tour suivant, pas avant |
| M8 | La même chose sur un Slime d'orage, jusqu'à 3 Foudre | Le héros chargé, puis remis à 0 à la fin de son tour (§1.3, lectures tenues) |
| M9 | Tue un slime d'un coup, « Trait à 100 % » | Pas de riposte |
| M10 | Laisse frapper l'Araignée trois tours | Le Poison du héros monte et le blesse au début de ses tours |
| M11 | Laisse frapper le Corbeau, d'abord blessé, puis avec de l'Armure | Il se soigne de la moitié des PV perdus, la barre remonte, sans texte (provisoire, P3) ; rien quand l'Armure prend tout |
| M12 | Laisse frapper le Gobelin, or à 20, puis à 3, puis à 0 | « −5 or », puis « −3 or », puis rien ne flotte ; 💰 et son total parmi ses statuts ; l'or perdu après sa mort (onglet Run ou carte) |
| M13 | Un slime élémentaire gelé, puis frappé à 100 % ; un Kobold gelé, frappé à 100 % | Le slime riposte, le Kobold esquive (provisoire, P7) |
| M14 | L'éditeur, onglet Ennemi : un trait, une demi-place, un complément en tête | Les listes fermées ; le complément en tête refusé |
| M15 | Les fins de combat avec des rats morts et une réserve | Les entrants arrivent sur l'arc, la victoire attend la réserve vide |

---

## 10. Le découpage

**Deux parties, deux plans.** L'invariant : **à la fin de la partie 1, le jeu joue exactement comme en `0.6.3` avec ses
quatre ennemis — aucun fichier sous `assets/data/` n'a changé, le filet de la vague 3 passe sans être touché — et chaque
mécanisme est gardé par un test sur un ennemi de test** ; la partie 2 n'ajoute que des données et ce qui en dépend, et
s'écrit sur le code que la partie 1 a laissé (orchestration §3.4).

| Partie | Contenu | Tâches à risque |
|:---|:---|:---|
| **1. Les mécanismes du tier 1 et le prix d'un effet** | La table étendue et la borne à deux ; `EnemyTrait` et les refus ; `place`, le prix, la composition, `fitsOnBoard`, l'ouverture et la réserve ; l'interprète, son contexte et ses trois stratégies ; `loseGold`, `loot` ; l'esquive et la riposte dans le coup du héros, le registre des coups (P1, P8), la Marque du Mage (P6) ; `traitLog` ; les lecteurs, les textes, les textes flottants ; l'éditeur ; le debug ; leurs tests | **La demi-place** (la composition, le plateau, la réserve : trois écrivains du plateau à garder d'accord, par une seule règle) ; **la riposte** (le chemin des cartes, l'ordre avec les coups, l'écho, les runes, les reliques, les passifs et la mort) |
| **2. Les ennemis** | Les sept dossiers et leurs fichiers ; le larcin du Gobelin ; l'amendement de `_spriteFaults` (A19), puis l'export des neuf sprites et le contrôle du calque Ombre du Corbeau ; `sync_assets` ; les tests des données livrées, les comptes en dur, la règle de B130, le filet du Gobelin | Aucune ; le plan relit chaque sprite dans l'arc avant le test |

Dans la partie 1, l'ordre conseillé : la place et le plateau d'abord, testés seuls sur des ennemis d'une place puis de
test ; le format, l'interprète et les compléments ; les traits, l'esquive puis la riposte en dernier, sur un chemin
des cartes dont le reste est déjà vert.

---

## 11. Documentation et livraison

| Quoi | Où, par qui |
|:---|:---|
| **ADR-127 « les mécanismes du tier 1 »** — la place et le plateau (A1 à A5), le prix d'un effet (A3, A4), la borne à deux et les compléments (A6 à A9, A14), les traits, l'esquive dans le calcul partagé et la riposte dans le chemin des cartes (A10 à A13). **Complète ADR-124** (la table étendue, le contexte de résolution, `EnemyCast.inventory` : ses « extensions prévues ») et **ADR-125** sur la ligne des statuts (les traits en tête, B136 amendant B103) ; chacun ne change que de Statut | `memory-bank-sync` |
| Fiches : [`_rules/02-5`](../../../.obsidian_vault/_rules/02-5-bestiaire.md) (onze ennemis, leurs intentions et traits, la place) ; [`_rules/03-3`](../../../.obsidian_vault/_rules/03-3-pipeline-de-degats-centralise.md) (l'étape 0, l'esquive ; le vol de vie d'un ennemi, sur les PV ; la riposte après le coup) ; **[`_rules/02-6`](../../../.obsidian_vault/_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md)**, que la fiche ne nomme pas et que le lot périme (le prix d'un effet et la place dans `CombatRating`, la composition en places, le plateau à cinq places et six ennemis, la réserve en file) ; celle des statuts (`_rules/04-00`, la pose par un ennemi) et le motif du résolveur (`_patterns/03-4`, le registre des coups), si la re-mesure les trouve périmées | `memory-bank-sync` |
| [Le catalogue des ennemis](../../chantier_bestiaire/catalogue_ennemis.md), §2 : les neuf lignes du tier 1 renvoient à `assets/data/enemies/<id>/enemy.json`, valeurs retirées ; §8 : l'XP et l'or du Rat, les identifiants, tranchés | L'orchestrateur, à l'étape 3.8 — `memory-bank-sync` ne tient pas `docs/chantier_bestiaire/` ; ce n'est pas une tâche de la partie 2 |
| `docs/ROADMAP.md` | **Rien** : la ligne P-05 ne se ferme qu'à la clôture du chantier ([README du chantier](../../chantier_bestiaire/README.md), §4, ligne « la clôture » ; orchestration §3.7) |
| La note de version | Écrite à la fin, par `patch-notes-writer` — hors de cette spec |

**Ce que le joueur voit en `0.6.4`** : sept ennemis neufs dès le premier acte — des rats qui viennent par deux, trois
slimes qui gèlent, brûlent ou électrisent, y compris, une fois sur deux, celui qui les frappe ; une araignée qui
empoisonne, un corbeau qui se soigne en frappant, un kobold qui esquive —, et un gobelin qui vole de l'or. Chacun posé
nu sur le décor, dans l'arc, à sa taille ; le Slime et le Gobelin redessinés.

**Ce que le vérificateur contrôle** :

- sous `assets/data/`, à la partie 1, rien ; à la partie 2, les sept dossiers, `gobelin/enemy.json`, les sprites du
  Slime et du Gobelin ; `dart run tool/sync_assets.dart --check` passe ;
- le chemin des cartes : la preuve de §9 ;
- plus aucun `5` du plateau dans le contrôleur : `git grep -n "< 5" -- lib/game/controllers/combat_controller.dart` ne
  rend rien ;
- aucun test d'écran neuf : `git diff 331bdfcc -- test | grep -c '^+.*testWidgets(' || true` affiche `0` ;
- `dart analyze` propre ; `flutter test` vert.

---

## Pour le Review Focus du plan

- **Une seule règle du plateau** : l'ouverture et la réserve lisent `fitsOnBoard`, le tirage lit les places par
  `maxEnemies` ; un `5` ou un `length <` restés quelque part font deux règles. Le debug garde son plafond de six, exprès,
  lu sur `EncounterSystem.boardEnemies`.
- **La file stricte** : un ennemi d'une place en tête de la réserve bloque les rats derrière lui ; un test le dit. Six
  ennemis d'une place posés par le debug, puis un mort : personne n'entre.
- **Le prix × place, et le +6 une fois** : un slime qui pose et riposte paie 6, pas 12 ; la Puissance de l'Orc ne paie
  rien. La règle de B130 se vérifie sur les onze, l'Orc excepté — **sur les vraies données, à la partie 2 seulement** :
  en partie 1, les prix d'aujourd'hui (Slime 27,9, Gobelin 33,0, Squelette 53,1, Orc 75,9), le +6 du Gobelin n'arrivant
  qu'avec son larcin.
- **Le larcin et le Poison quand l'Armure absorbe tout le coup** : ils se posent quand même — un complément suit le coup,
  non les PV perdus (seul le vol de vie lit ceux-ci) ; règle implicite, qu'un test fixe.
- **L'écho** : sa seconde résolution ouvre un registre des coups neuf et tire des jets neufs, d'esquive comme de riposte.
- **La riposte relit le porteur** après avoir écrit le coup : l'instantané `enemy` que `_strike` reçoit
  (`strategies.dart:112-120`) a ses PV d'avant.
- **Une riposte de Gel sur un héros déjà en attente** ne pose rien (`charge_rules.dart:75`).
- **`entity_descriptor_test.dart:496-504`** attend des listes exactes, qui changent avec la table étendue.
- **`flutter gen-l10n`** après chaque retouche d'un ARB.
- **Le test des héros garde sa règle stricte** après l'amendement de `_spriteFaults` : son appel (`referential_integrity_test.dart:601`) ne change pas.
- **P6 par l'écho et par une signature** : une carte manquée à sa première résolution puis touchée à la seconde marque
  l'ennemi ; une signature (`playSignature`) suit le même chemin que la carte.
- **P8 sur une carte à plusieurs coups** : un coup esquivé n'éclabousse pas, le suivant qui porte éclabousse.
- **Une riposte de Poison**, sa durée comprise, est admise au chargement : la ligne des statuts vers le héros y vaut
  comme dans une intention.
- **`compactValue` d'un vol de vie** : « 50 % » en français, « 50% » en anglais.
- **La Foudre d'une riposte**, rompue à 3 pendant le tour du héros puis remise à 0 à la fin de son tour, se fixe par un
  test de contrôleur.
- **`DebugActions.maxEnemiesOnBoard == EncounterSystem.boardEnemies`**, à côté de `debug_actions_test.dart:372`.
- **Le coup esquivé** : rien n'est écrit sur l'esquiveur que son `traitLog` ; pas de `noteHit`, pas de critique tiré, pas de
  riposte ; le registre des coups vit le temps d'une résolution — l'écho en ouvre un neuf.
- **La riposte après le coup, avant le nettoyage** : le porteur à 0 PV est encore dans `state.enemies` quand `_strike`
  rend la main (`combat_controller.dart:354`) — le test de vie se lit sur ses PV, non sur sa présence.
- **`EnemyCast` hors de la phase** : la riposte construit le sien depuis `runController.ref` ; l'interprète relit le
  lanceur à chaque effet (`enemy_effect_resolver.dart:21-29`).
- **Les PV perdus** se lisent sur le héros avant et après `RunController.takeDamage`, qui déclenche *Ferveur*
  (`run_controller.dart:474-492`) : rien ne s'intercale.
- **`EffectStrategy.resolve` gagne un paramètre** : toutes ses implémentations et les faux des tests le reçoivent ; aucune
  assertion du chemin du héros ne bouge.
- **Le filet de la vague 3** ne se touche qu'à la partie 2, et seulement sur les lectures du Gobelin.
- **`build/unit_test_assets`** ne se purge pas : un sprite remplacé ou un dossier ajouté peut y laisser l'ancien état ;
  le vider avant de croire un test des vrais assets.
- **Le calque Ombre du Corbeau** : vérifié vide avant l'export ; l'image exportée a la taille du canevas.
