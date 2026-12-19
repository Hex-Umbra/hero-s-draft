# Vague 1 — `0.7.1` — le moteur des biomes : fichier de lot

> Fichier de lot de la [fiche de la vague 1](../vague_1_moteur.md) ([README](../README.md) §6). **Poids : lourd — S2, S4, S5, S6, S7.** Écrit le 18/12/2026 sur `feat/v0.7.1-moteur-des-biomes` (`8e2f89f6`). Décisions acquises : M1 à M36 et A1 à A13 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Les questions, en images : [`2026-12-18_vague_1_questions_lot/index.html`](../../../presentations/2026-12-18_vague_1_questions_lot/index.html).
>
> **Deux parties.** Partie 1 : le biome, donnée de la run. Partie 2 : la difficulté par niveau. La partie 1 est faite ; les tâches de la partie 2 sont au §5, écrites le 19/12 sur `3de2e001`.
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change aucun chiffre*. À graine égale, une rencontre sort identique à celle de `0.7.0` ; toute la bascule de la difficulté est dans la partie 2.

---

## 1. L'intention

La même forêt, mais une run qui monte autrement : les ennemis du tier 2 arrivent dès l'acte 2, ceux du tier 3 dès l'acte 4, l'élite est toujours d'un tier au-dessus. Passé l'acte 5, une boucle plus dure commence, où les créatures du début reviennent, plus coriaces. Sous le capot, chaque acte a son biome, gardé avec la run ; la Forêt tient la place des quatre autres. Aucun art.

## 2. Les décisions

### 2.1. Les questions au propriétaire, et ses réponses

**Répondu le 18/12 : toutes les recommandations, K1 à K5 compris.** Chaque réponse est une décision du cadrage, citée en tête ; les options non retenues sont en une ligne au §6, leurs chiffres sur la page des questions. La vérification a fait naître M34 (L18), M35 (L23) et M36 (L19), répondues le même jour. Les chiffres sortent de [`valeurs_vague_1.py`](../../../presentations/2026-12-18_vague_1_questions_lot/valeurs_vague_1.py), ou d'un script jetable posé sur ses fonctions ; « PV / coup » est une moyenne par ennemi.

- **Q1 (D, amende M15) → M25 — le plancher se lit à chaque acte** : le tier le plus bas que cet acte tire en combat, niveau − 1, au moins 1. La première promotion se voit à l'acte 4. Par boucle, comme M15 l'écrivait, le tier 1 disparaissait de quatre actes sur cinq. **Ce que cela ne règle pas** : aux actes 14 et 15, puis à tout acte dès le 17, 60 % des tirages demandent un tier que seules les cinq créatures du tier 5 tiennent (M17).
- **Q2 (D, amende M22 et A7) → M26 — M ne s'arrondit plus, et la promotion a sa propre hausse** : par tier gravi, PV et Armure × 1,3, coups × 1,45, en donnée. Arrondi, M effaçait la promotion, et l'acte 3 n'était pas plus dur que l'acte 2 ; sans hausse propre, un tier gravi ne valait que 13 % de force à l'acte 4, 3 % à l'acte 20. L'écart mesuré entre deux tiers est de × 1,32 et × 1,48.
- **Q3 (P) → M27 — au-delà de la boucle 3, la dernière ligne se répète**, 40 / 40 / 20.
- **Q4 (P) → M28 — l'élite de l'acte 1 est toujours de tier 2** : la part sous le tier 1 revient au tier 1, *puis* tout monte d'un tier. Le champion, seul, a 54 à 90 PV et frappe à 12 à 29 (le Golem d'argile) ; en moyenne 68 / 17. Le Mage a 60 PV : trois coups du Golem.
- **Q5 (P, O4) → M29 — la force d'un boss : M = (niveau + acte) / 2**, sans tier ni arrondi ; PV et Armure à la puissance 1,5, coups à la puissance 0,5. À l'acte 1, rien ne change. Ses PV valent 2,35 fois ceux du champion en moyenne sur les actes 1 à 15, de 1,6 à 3,2. **Ses coups décrochent encore** : le plus gros vaut 45 à 52 à l'acte 4, contre 55 au champion moyen ; 63 à 74 contre 169 à l'acte 10. Un exposant en donnée le corrigera. Le nombre d'ennemis et la récompense lisent toujours l'acte.
- **Q6 (P, O8) → M30 — les cibles du journal restent par acte** ; l'assouplissement de l'acte 2 disparaît (ses coups font × 1,9), celui de l'acte 1 reste. Le journal note boucle, place, niveau et biome.
- **Q7 (P) → M31 — ni le nom du lieu ni son niveau ne s'affichent** : la question revient à la vague 2.
- **Q8 (D) → M32 — l'élite garde le plancher de l'acte** : elle ne tire pas de promu venu d'en bas, et n'a que cinq créatures possibles aux actes 14 et 15, puis dès le 17.
- **Q9 (P) → M33 — la marque d'un promu est celle du tier sous lequel il est tiré**, plafonnée à la plus haute, 5 (aujourd'hui, celui de son fichier : `state_sync_system.dart:274-275`).

| PV / coup | acte 2 | 4 | 5 | 10 | 16 | 20 | 21 | 25 |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.7.0` | 29 / 4 | 38 / 6 | 43 / 6 | 89 / 20 | 327 / 71 | 631 / 132 | 866 / 187 | 1 644 / 361 |
| **`0.7.1`** (M25, M26) | 41 / 8 | 95 / 20 | 106 / 23 | 286 / 63 | 406 / 88 | 937 / 256 | 695 / 171 | 1 485 / 452 |
| Boss, PV : `0.7.0` | — | 282 | 356 | 1 588 | — | — | — | 111 236 |
| **Boss, PV : `0.7.1`** (M29) | — | 720 | 880 | 2 037 | — | — | — | 7 040 |

- **Le début durcit beaucoup** : à l'acte 4, PV × 2,5 et **coups × 3,6**. C'est le point à jouer en premier.
- **Une bosse au premier cran** : promu au tier 2, un tier 1 a en moyenne 31 PV de base contre 23 pour un natif, et frappe moins (5 contre 7). Dès le tier 3, promu et natif se valent en moyenne ; le Gobelin dépasse ses voisins.

### 2.2. Confirmés par le propriétaire le 18/12

Des choix qui précisent ou étendent un choix A sans le renverser, ou qui se voient à peine.

| # | Le choix | Ce qu'il précise |
|:---:|:---|:---|
| K1 | **L'ordre entier d'une boucle est tiré à son début**, et gardé dans la run et la sauvegarde avec le biome de l'acte en cours | A4 ne gardait que le biome de l'acte ; M21 a besoin de l'ordre |
| K2 | **k** garde ses crans (6, 11, 16, 21), lus **à l'acte même**, élite comprise. **Perdre l'avance de trois actes ne change rien** : l'élite tire désormais des tiers trop hauts pour k, qui y vaut 0 avec ou sans avance. Les effets « doux » (Gel, Foudre, Puissance, durée des affaiblissements) ne grandissent donc plus à l'élite | A7 |
| K3 | **Un promu lit k sur son tier naturel** : un ennemi du tier 1 gagne + 1 en boucle 2, + 2 en boucle 3, comme aujourd'hui en combat. Lu sur le tier tiré, k ne vaudrait plus 1 qu'à la première place de chaque boucle | A7, muet là-dessus |
| K4 | Le contrôle « un tier sans ligne dans la table » devient : **les tiers se suivent sans trou depuis le tier 1, et chacun a au moins un ennemi dont l'empreinte tient en une place** | A7. La table est relative au niveau : aucun tier ne peut y manquer de ligne, le contrôle écrit ne refuserait jamais rien |
| K5 | Un ennemi de deux biomes compte **une fois** dans le tirage « tous les biomes » | A10, M18 |

### 2.3. Partie 1 — le biome, donnée de la run

T : tranchée par les huit filtres (orchestration §5).

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| L1 | Le fichier d'un lieu | T | `assets/data/locations/<id>/location.json` : `name_fr` et `name_en` obligatoires, non vides ; `id` admis s'il est identique au dossier ; toute autre clé refusée. Lu par une `EntitySource`, comme les autres entités. `sync_assets.dart` n'a rien à changer : le dossier est déclaré entier | 1 (A1), 5 |
| L2 | Ce que le chargeur refuse encore | T | Aucun lieu ; un fichier autre que `location.json` et les PNG connus ; un lieu sans `combat.png`, sans `location.json`, ou **sans boss** ; un id hors `snake_case`. Tombe : « un seul lieu est admis » | 1 (A1, M5) |
| L3 | Les identifiants | T | `forest`, `graveyard`, `dungeon`, `hell`, `abyss`. `void` est réservé à la vague 6 : il n'est écrit dans aucune donnée avant elle | 5 |
| L4 | L'ordre, et le biome absent | T | Un bloc `loop` dans `encounters.json` : `order`, les cinq ids ; `pending`, ceux dont le biome n'est pas fait ; `standIn`, le remplaçant (`forest`). **Fautes de chargement** : un id de l'ordre sans dossier et hors de `pending` ; un id de `pending` qui a un dossier (chaque vague de biome l'en retire) ou hors de l'ordre ; un dossier que l'ordre ne nomme pas (il ne se jouerait jamais ; la vague 6 déclarera le Vide à part) ; un doublon ; un remplaçant sans dossier | 1 (A2, A9), 4 |
| L5 | Ce que la run garde | T | Deux champs de `RunState`, écrits et relus avec la sauvegarde : l'ordre de la boucle en cours, et **le biome de l'acte**, tel que l'ordre le nomme, absent compris (`graveyard`). Le remplacement se fait à la lecture. La boucle et la place se calculent depuis l'acte (A4), la longueur de la boucle étant celle de `order` | 1 (A4, K1) |
| L6 | Le tirage d'une boucle | T | Boucle 1 : l'ordre écrit. Les suivantes : à l'ouverture de leur première place, une permutation des cinq ids, équiprobable parmi celles dont le premier n'est pas le dernier de la boucle d'avant. La source de hasard est un paramètre | 1 (M1, M4, M21) |
| L7 | **Une seule source** | T | **Une fonction de résolution**, un id de biome → le lieu joué, seul endroit du remplacement. Le registre ne sait plus ce qu'est « le lieu courant » ; les deux providers dérivent du biome de la run et vivent dans la couche des contrôleurs | 1 (A4), 5 |
| L8 | Les boss de la carte qui s'ouvre | T | `startNewRun` et `advanceToNextWorld` fixent **d'abord** le biome de l'acte qu'ils ouvrent, puis demandent **ses** boss au registre, sans passer par les providers : ceux-ci décrivent encore l'acte quitté et dépendraient de la run qui les lit. Biome, ordre, acte et carte s'écrivent en une fois | 1 (M5), 5 |
| L9 | Un biome nul ou inconnu | T | Une `RunState` faite à la main, un id sorti de l'ordre : le lieu est le remplaçant. Sans registre chargé, sans lieu, **ou sans `encounterRules`** (nullable, `game_data_registry.dart:48`) : ni ordre ni biome, sans lever ; les écrans gardent leur fond d'origine, et la carte n'a pas de boss | 1 (B76), 8 |
| L10 | Les biomes d'un ennemi | T | `locations` dans `enemy.json`, une liste non vide d'ids distincts — le mot du code, celui que `boss` désigne déjà. Refusée sur un boss et sur un `summonedOnly`. **Son absence sur un ennemi ordinaire, un id sans dossier ou un biome de `pending` sont des fautes du registre**, à côté de `bossLocationFaults`, et non d'`EnemyData.fromJson` : des dizaines de fixtures lisent un ennemi sans registre. Un biome pas encore fait n'est pas admis : rien ne le jouerait | 1 (A1, A10), 5 |
| L11 | Les 34 ennemis | T | Chacun écrit `["forest"]`. La Couvée et les trois boss n'écrivent rien. **En partie 1, le tirage ne lit pas cette liste** : elle se charge et se contrôle, la partie 2 la branche | 1 (A9), 7 |
| L12 | Le préchargement | T | **Le risque de la fiche n'existe pas** : `HerosDraftGame` naît à chaque combat, avec son propre cache, et attend le décor du lieu qu'on lui donne (`heros_draft_game.dart:780-784`). `imagesToPreload` ne cite plus le lieu | 5, 8 |
| L13 | Le menu de debug | T | « Aller à l'acte » régénère la carte (une boucle neuve tire son ordre) et clôt l'acte au journal comme `advanceToNextWorld` ; **le choix du biome** échange sa place avec celui de l'acte, pour que la boucle reste une permutation. « Acte (sans regenerer la carte) » ne touche pas au biome, celui de la carte. Vers une autre boucle, « le dernier de la boucle d'avant » est celui de l'ordre gardé | 7, 8 |
| L14 | Les vieilles sauvegardes | T | Rien n'est fait pour elles, aucun test n'en parle | 1 (cadrage §5) |

### 2.4. Partie 2 — la difficulté par niveau

| # | Question | Cl. | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| L15 | Les blocs d'`encounters.json` | T | Un par réglage (A2), écrits sous cette table ; `tierTable` a une ligne par boucle, en décalages relatifs au niveau. `coefficient` et `tiers` partent, les actes et le pas de k passant à `softSteps`. **Refus** : autant de niveaux que de places dans l'ordre, des niveaux qui ne baissent pas ; une table vide, un décalage qui n'est pas un entier, des parts positives de somme 1 ; une part tirée partout de 0 à 1 ; des poids et des diviseurs positifs ; une promotion d'au moins 1 ; des actes de k croissants | 1 (A2, M13) |
| L16 | Le niveau | P | 1, 2, 2, 3, 3 selon la place, + 1 par boucle accomplie | M10 |
| L17 | Le tier d'un ennemi | P | Le tier **voulu** se tire dans la ligne de la boucle ; la part sous le tier 1 revient au tier 1, puis l'élite monte d'un tier (Q4). Au-delà de la dernière ligne, elle se répète (Q3) | M11, M14 |
| L18 | Qui répond à un tier voulu | P | **Le tier effectif d'un ennemi = le plus grand de son tier naturel et du plancher de l'acte** (Q1, Q8). Répondent ceux dont le tier effectif est le tier voulu. **Un ennemi sous le plancher n'est jamais promu au-dessus du plancher** ; si personne ne répond, parce que le tier voulu dépasse l'échelle, répondent ceux du tier naturel le plus haut du jeu, promus jusqu'à lui (M17). **Plancher au-dessus de 5** (6 à l'acte 24, pour la première fois) : les 34 y sont promus et répondent au tier du plancher ; les tiers au-dessus ne prennent que les cinq du tier 5 | M25, M17, M34 |
| L19 | L'ordre du tirage, et une place trop petite | T | Par place, **M19 à la lettre** : le tier voulu, puis la provenance (le biome ou tous), puis l'ennemi, uniforme. L'empreinte filtre les candidats, comme aujourd'hui (`encounter_system.dart:293-297`). Aucun candidat du tier **dans le biome**, ou aucun qui tienne (M36) : les autres biomes, même tier. Aucun **nulle part** qui tienne : ce tier sort du tirage et les autres se partagent sa part, la règle d'aujourd'hui (`:341-343`). **Ce dernier cas n'arrive pas avec la donnée livrée** : K4 exige une créature d'une place par tier, et les empreintes livrées sont entières. Une créature d'une demi-place, que le chargeur admet, le rouvrirait : la vague qui en livre une le reprendra | 1 (M19), 4 |
| L20 | « Tous les biomes » | P | Ceux de l'ordre qui existent, celui du lieu compris ; 0 % en boucle 1, puis 10 points par boucle, 100 % au plus. Le Vide en est exclu par construction (A11) | M18 |
| L21 | La force d'un ennemi | P | M = (niveau + tier voulu + acte) / 3, **non arrondi** (Q2), à la place de m. Élite × 1,5, son ratio d'attaque 0,8 et champion × 1,5 inchangés (A8). **Elle dépend du tier : deux ennemis d'un même combat n'ont plus le même M** | M22, A7 |
| L22 | La hausse de la promotion | P | Facteur ^ (tier voulu − tier naturel), sur les PV et la famille `hp` d'un côté, la frappe et la famille `attack` de l'autre — les deux coefficients d'`EnemyInstance` (`enemy_instance.dart:100-129`), les familles `_byFamily` comprises (`:250-253`). **La vue d'escorte d'un champion** refait ce calcul à part (`champion_reveal.dart:212-223`) et prend la hausse aussi : un champion promu existe dès l'acte 9 (M17). Poison et Feu, amortis, suivent √M sans la hausse ; les doux suivent k (K3) | Q2, M16, A3 |
| L23 | Invoqués, entrants de phase, éclos | T | La force de leur invocateur, hausse comprise : le facteur se transmet partout où `coefficient` se transmet, **et avec lui les tiers gravis : leur marque est leur tier naturel, monté d'autant, 5 au plus (M35)** (`combat_controller.dart:98-106`, `:257-268`, `:435-445`) | 1 (B175, B307) |
| L24 | L'ennemi du debug, le Gobelin du tutoriel | T | Seuls à un nœud : M de l'acte, au tier effectif de L18. Le Gobelin à l'acte 1 vaut 1 et sort identique ; le tutoriel n'en lit d'ailleurs que l'XP (`tutorial_fixtures.dart:64`) | 1 (C17) |
| L25 | Le boss | P | Son M et sa courbe (Q5) ; k à l'acte même, ses petits à sa force | O4, B307 |
| L26 | La récompense | T | Sa table et ses nœuds ne bougent pas. Le partage reste au prorata du coefficient, champion compris, **sans la hausse de la promotion** : la somme du nœud ne change pas | 1 (Q5), 8 |
| L27 | Le journal de run | P | Le format change **une seule fois**, en partie 2. `encounter` perd son `m` et gagne `biome` (celui de la run, absent compris), `location`, `loop`, `loopPlace` et **`actLevel`** : `level` y est déjà le niveau du héros, que chaque événement porte (`journal_event.dart:35`) et qu'un champ du même nom écraserait. Chaque ennemi garde `tier`, son tier naturel, et gagne `drawnTier`, nuls tous deux pour un boss. `analyse_journal.py` lit l'ancien format et le neuf, **reconnu par sa clé `loop`** : il reconnaît aujourd'hui le format récent à la présence de `m` (`:185`), et lirait le neuf comme l'ancien. Les cibles : Q6 | O8 |
| L28 | Où vit la promotion | T | **Un seul objet sur `EnemyInstance`**, neutre par défaut : les tiers gravis et les deux hausses déjà élevées à leur nombre. Le tier tiré n'est pas gardé : c'est toujours le tier naturel plus les tiers gravis, ce qui donne aussi M35 (la donnée de l'invoqué, les tiers de l'invocateur). Les deux calculs partagés de l'instance (`enemy_instance.dart:100`, `:124`) **le demandent sans valeur par défaut** : le compilateur nomme chaque appelant, `champion_reveal.dart:212-215` et la part d'`EncounterSystem` compris. La famille `hp`, qui refait son calcul (`:252`), le prend à part. Il passe partout où passe `coefficient` : `combat_controller.dart:100`, `:259`, `:440`, `:472` | 5, 8 |
| L29 | Ce que `compose` reçoit | T | Rien de neuf : `act` et `location`, déjà là (`encounter_system.dart:258`, `:262`) et déjà donnés au combat. Le niveau, la boucle et la place se calculent de l'acte et de `rules.loop`. Le biome nommé par l'ordre, absent compris, n'intéresse que le journal, dont le contrôleur lit déjà la run (`run_journal_controller.dart:248`) | 5 |
| L30 | Un ennemi ou un combat sans biome | T | Au tirage, un ennemi dont la liste est vide vit partout ; sans `location`, tous les ennemis sont du lieu, comme les boss aujourd'hui. Cela ne concerne que les fixtures : le registre refuse une liste vide (L10) | 8 |

```json
"levels": { "places": [1, 2, 2, 3, 3], "perLoop": 1 },
"tierTable": [{ "-1": 0.75, "0": 0.25 }, { "-1": 0.5, "0": 0.35, "1": 0.15 }, { "-1": 0.4, "0": 0.4, "1": 0.2 }],
"elite": { "tierOffset": 1 },
"everywhere": { "start": 0, "perLoop": 0.1 },
"strength": { "level": 1, "tier": 1, "act": 1, "divisor": 3 },
"promotion": { "hp": 1.3, "attack": 1.45 },
"boss": { "level": 1, "act": 1, "divisor": 2, "hpExponent": 1.5, "attackExponent": 0.5 },
"softSteps": { "acts": [6, 11, 16, 21], "step": 1 }
```

## 3. Ce qui ne doit pas changer

| Invariant | Test qui le garde (`test/unit/` sauf mention) |
|:---|:---|
| **Un combat ne lit jamais le héros** (cadrage §5) | Aucun test. `EncounterSystem.compose` ne reçoit ni héros ni deck (`encounter_system.dart:255-264`) : la revue de la tâche 10 vérifie que sa signature n'a rien gagné de la run (L29) |
| Le nombre de places lit l'acte seul | `test/encounter_system_test.dart` : `:283`, `:314` ; `encounter_rules_data_test.dart:105` |
| La récompense du nœud, et son partage | `test/encounter_system_test.dart` : `:514`, `:576` ; `encounter_rules_data_test.dart:85` ; `reward_controller_test.dart:247` |
| L'Autel d'échange, tous les cinq actes | `relic_exchange_test.dart:24` |
| Le Puits d'échange, tous les trois actes | `map_content_placer_test.dart:8`, `:24` |
| La courbe d'XP | `xp_curve_data_test.dart:32` ; `reward_controller_test.dart:274` |
| La boutique, dont les raretés lisent l'acte (`shop_controller.dart:75-122`) | `shop_controller_test.dart`, ses cas à l'acte 3 (dès `:320`) |
| Le butin, dont les raretés de relique lisent l'acte (`reward_controller.dart:138-146`) | Aucun test ne garde la règle (`reward_controller_test.dart:378` n'exige qu'une variété) ; le code n'est pas touché |
| Un boss de son lieu par nœud, seul, sa récompense entière | `boss_map_test.dart` : `:56`, `:241`, `:255` ; `boss_reserve_test.dart` : `:97`, `:117` |
| Ni boss ni invoqué au tirage | `boss_reserve_test.dart` : `:61`, `:67` |
| Le plateau, la réserve, l'empreinte, le champion au milieu | `test/encounter_system_test.dart` : `:1209`, `:1232`, `:1269`, `:686` |
| Un invoqué prend la force de son invocateur, un petit celle de son boss | `test/encounter_system_test.dart:664` ; `boss_curve_test.dart:236` |
| La carte : dix étages, repos avant le sommet, quotas | `map_generator_test.dart` : `:6`, `:18`, `:133`, `:156` |
| La sauvegarde, la carte et ses boss compris | `save_service_test.dart:81` ; `boss_map_test.dart:152` |
| La vue d'escorte d'un champion : ses valeurs à la force d'une escorte | `champion_reveal_test.dart` |
| Le Gobelin du tutoriel | `test/tutorial/tutorial_fixtures_test.dart:55` ; `test/encounter_system_test.dart:642` |

**Les tests à réécrire en partie 2, leur règle gardée quand elle tient** : ceux qui décrivent m et les tiers par acte. À la **tâche 10** : `test/encounter_system_test.dart`, les groupes de `:243` et `:336`, et, pour leurs seules valeurs de m ou de tier par acte, `:479`, `:576`, `:664`, `:828`, `:950`, `:972`, `:997`, `:1090`, `:1120` ; `boss_reserve_test.dart:109` ; `boss_curve_test.dart`, `:174`, `:236` ; `champion_reveal_test.dart`, son montage de `:137` et `:250` ; `reward_controller_test.dart:198`. À la **tâche 12** : `journal/run_journal_combat_test.dart:137`, `journal/difficulty_targets_test.dart:236`. À la **tâche 13** : `encounter_rules_data_test.dart`, `:47`, `:66`, `:74`, `:123`, `:367` ; `enemy_boss_data_test.dart:419` ; `real_bundle_load_test.dart:272`. Un chiffre livré ne s'y réaffirme pas (bestiaire §6.5, règle 2).

## 4. Les risques

1. **Deux lieux pour un même acte** (la tâche à risque de la partie 1) : des boss tirés dans le biome qu'on quitte, un décor de l'autre, une reprise qui retire un ordre neuf. Invisible en jeu : il n'y a que la Forêt. → **Tâche 4**, faite, sur un monde fabriqué.
2. **La bascule du tirage et de la force** (la tâche à risque de la partie 2) : un lecteur oublié de l'ancien m, ou un facteur de promotion que l'invoqué perd. → **Tâches 9, 10** (revue) et **14**.
3. **Trois règles que personne ne peut voir** (M18, M19, M21) : fausses, elles ne paraîtraient qu'à la vague 2. → **Tâche 4** pour M21 ; **tâche 8** pour M18 et M19.
4. **Un dossier ou un id mal écrit, joué en Forêt sans bruit** (A9). → **Tâche 2** : ses refus sont la seule défense.
5. **Un acte 4 injouable** : coups × 3,6, deux ennemis d'un coup. Aucun test ne le dit. → **Tâche 15**, puis les tests manuels ; le propriétaire calibre en donnée.

## 5. Les tâches

Chaque tâche finit sur `dart analyze` sans aucun problème et `flutter test` vert ; jamais `dart format`. **Les tests d'abord, sur des fixtures** ; aucun test d'écran, aucun chiffre livré affirmé. **🔒 marque un test qui garde une décision du propriétaire : personne ne le réécrit sans le dire** (P1). « Vérification » : ces fichiers d'abord, puis la suite entière.

### Partie 1 — faite, 2 468 tests verts

- **1** (`b3211490`) : le catalogue admet plusieurs lieux, nommés par leur `location.json`.
- **2** (`cd1c24b0`) : le bloc `loop` et ses fautes (`biomeLoopFaults`) ; `lib/game/systems/biome_rules.dart`, dont `positionAt` rend la boucle et la place d'un acte : **le niveau part de là**.
- **3** (`4d87d4c3`) : `EnemyData.locations`, contrôlée au registre (`enemyLocationFaults`) ; **vide sur toute fixture faite sans lui** (L30).
- **4** (`90aadf3c`) : `RunState.biomeOrder` et `biome` ; `currentLocationProvider` (`run_location_providers.dart`) rend le lieu joué, **que le combat reçoit déjà** (`game_screen.dart:308`).
- **5** (`3de2e001`) : « Aller à l'acte » et le choix du biome au menu de debug ; la tâche 15 s'en sert.
- **6** : le banc, 250 000 rencontres, 0 écart avec `0.7.0` ; la tâche 14 le reprend.

### Partie 2 — l'ordre, et la bascule

**La tâche 10 bascule le jeu, et elle seule.** De 7 à 9, l'ancien moteur joue : les blocs neufs sont lus sans servir, les règles du tirage n'ont pour lecteurs que leurs tests, la promotion est neutre partout. Le banc de la partie 1 le prouve : il rend encore 0 écart après la tâche 9. De 10 à 12, l'ancien ne sert plus qu'au « m de l'acte » du journal ; la tâche 13 l'ôte.

Deux écarts à l'ordre annoncé, et leur raison : **le transport de la promotion (9) précède la force (10)**, pour que l'oubli d'un invoqué se voie à part de la bascule ; **le retrait (13) suit le journal (12)**, dernier lecteur de l'ancien m. Aucun filet de bascule dans le dépôt : le banc en tient lieu.

**Revues à part** : la tâche 4 (faite), la **10** (la force), et la **8**, proposée : M18, M19 et M36 ne se voient ni en jeu ni au banc avant la vague 2.

### Tâche 7 — Les règles en donnée

- **Fichiers** : `assets/data/encounters.json` et `encounter_rules_data.dart`, ensemble.
- **Comportement** : L15, les blocs neufs à côté des anciens. `boss` gagne ses trois clés et **garde son exposant de 2** jusqu'à la tâche 10. Les refus de longueur passent après ceux de `loop`.
- **Tests** : chaque refus de L15, la clé nommée ; une ligne de plus à la table, un tier ou une place de plus se lisent (M13). Les valeurs livrées ne s'affirment pas : le propriétaire les calibre en donnée, et le banc les relit une fois (tâche 14).
- **Vérification** : `encounter_rules_data_test`, `boss_curve_test`, `real_bundle_load_test`.

### Tâche 8 — Le tirage (à risque, revue proposée)

- **Fichiers** : une règle neuve, `lib/game/systems/tier_rules.dart` ; `game_data_service.dart`, pour K4.
- **Comportement** : L16 à L20, L30. Des règles pures : le niveau d'un acte, la loi des tiers d'un nœud, le plancher, qui répond à un tier, le tirage d'une place. `compose` ne les lit pas encore. Le plancher se lit dans la ligne de l'acte (son plus petit décalage), l'échelle dans les ennemis tirables : ni « − 1 » ni « 5 » dans le code. K4 s'ajoute aux fautes du registre ; `tierWeightFaults` reste jusqu'à la tâche 13.
- **Avant le code, la table des cas** : actes 1, 4, 5, 6, 11, 16, 24, au combat et à l'élite.
- **Tests**, sur un monde de trois lieux et de trois tiers : 🔒 la part sous le tier 1 lui revient (M11), puis l'élite monte (M14, M28) ; 🔒 la dernière ligne se répète (M27) ; 🔒 tout ennemi sous le plancher de l'acte y est promu, jamais au-dessus (M15, M25), et l'élite garde ce plancher (M32) ; 🔒 un tier hors de l'échelle prend le plus haut (M17), mais au plancher tous répondent (M34) ; 🔒 le tier d'abord, la provenance ensuite, et un venu d'ailleurs est du tier voulu (M19) ; la part tirée partout, par boucle, 1 au plus (M18) ; 🔒 le repli, biome sans ce tier (M19) ou sans place (M36) ; un ennemi de deux biomes compte une fois (K5) ; les fautes de K4, le tier nommé.
- **Vérification** : le test de la règle, `real_bundle_load_test`, `enemy_boss_data_test`.

### Tâche 9 — La promotion, portée par l'ennemi

- **Fichiers** : `enemy_instance.dart`, `encounter_system.dart` (les parts), `combat_controller.dart`, `champion_reveal.dart`.
- **Comportement** : L22, L23, L28. Tout tiré reçoit la promotion neutre : aucun chiffre ne bouge.
- **Tests**, sur une instance promue à la main : PV, Armure et soins prennent une hausse, coups, Puissance et marques l'autre, une fois chacune et un seul arrondi ; 🔒 Poison et Feu ne la prennent pas, ni les doux ; elle survit à `copyWith` ; 🔒 l'invoqué, l'entrant et l'éclos la reçoivent (M35), aux valeurs propres aussi ; l'éclos annoncé est celui qui sort ; l'escorte d'un champion promu vaut l'escorte du même tier.
- **Vérification** : `enemy_effect_family_test`, `enemy_values_test`, `summon_test`, `phase_entrance_test`, `hatching_test`, `champion_reveal_test` ; puis, sur le commit, `relance_banc.sh` : 0 écart.

### Tâche 10 — La force, et la bascule (à risque, revue)

- **Fichiers** : `encounter_system.dart`, `encounters.json` (l'exposant de PV du boss, à 1,5), `debug_actions.dart` s'il le faut.
- **Comportement** : L21, L24 à L26, L29, K2, K3 ; `compose`, `scale` et `alone` passent aux règles neuves, d'un coup. Chaque tiré porte son tier ; `coefficient` devient M. Le nombre de places reste le **premier** tirage de la graine : le banc s'y fie.
- **Tests** : 🔒 M suit niveau, tier tiré et acte, sans arrondi (M22, M26), sur des poids de fixture ; 🔒 le boss suit (niveau + acte), sans tier (M29), et ses petits sa force ; 🔒 les multiplicateurs d'élite et de champion tiennent (A8) ; 🔒 k lit l'acte même et le tier naturel (K2, K3) ; deux tiers d'un même combat n'ont pas le même M ; la somme des XP vaut la récompense du nœud, promus compris ; le seul d'un nœud prend le tier effectif ; le Gobelin de l'acte 1 est celui du fichier. Puis les tests du §3 à réécrire.
- **Un piège** : une fixture d'un seul ennemi à l'acte 6 ou 30 se fait désormais promouvoir au hasard (M17). Son test fixe la graine ou lit l'attendu sur l'instance ; il ne s'élargit pas.
- **La revue** : aucun lecteur de l'ancien m hors du journal ; la signature de `compose` inchangée (§3, première ligne).
- **Vérification** : `test/encounter_system_test.dart`, `boss_curve_test`, `boss_reserve_test`, `champion_reveal_test`, `combat_controller_test`, `debug_actions_test`, `test/tutorial`.

### Tâche 11 — La marque du tier

- **Fichiers** : `tier_mark_data.dart`, `state_sync_system.dart` (`:274`).
- **Comportement** : M33, M35. Le tier montré est le tier naturel plus les tiers gravis, tiré comme invoqué ; au-delà de la plus haute marque du catalogue, celle-ci.
- **Tests**, sur le calcul seul : 🔒 un promu a la marque de son tier tiré, plafonnée (M33) ; 🔒 un invoqué de promu, la sienne montée d'autant (M35).
- **Vérification** : `tier_marks_test`.

### Tâche 12 — Le journal de run

- **Fichiers** : `encounter_record.dart`, `run_journal_controller.dart`, `combat_debug_logger.dart`, `debug_journal_tab.dart` ; sous `tool/run_journal/`, `analyse_journal.py`, ses tests, `difficulty_targets.json`, `README.md`.
- **Comportement** : L27. La page lit trois formats ; au neuf, le niveau, la boucle et la place tiennent la colonne du « m de l'acte », et un promu s'écrit « 1 → 3 ». L'acte 2 sort des surcharges de `difficulty_targets.json`, l'acte 1 reste (M30) ; le README dit l'un et l'autre.
- **Tests** : l'événement porte les clés de L27, `level` restant celui du héros ; un boss n'a aucun tier ; en Python, les trois formats se reconnaissent, et un promu montre ses deux tiers ; 🔒 l'acte 2 se juge aux cibles de base (M30 ; `difficulty_targets_test.dart:236`).
- **Vérification** : `test/unit/journal`, `python -m unittest discover tool/run_journal`.

### Tâche 13 — Le retrait

- **Fichiers** : `encounters.json`, `encounter_rules_data.dart`, `encounter_system.dart`, `game_data_service.dart`, et les tests qui les décrivaient.
- **Comportement** : partent `coefficient`, `tiers`, la courbe du m, le fondu, le vieillissement, l'acte de tier, `tierWeightFaults`, le m de l'acte d'`Encounter`. Aucun tier ne s'ouvre plus : `openTierSteps` devient `softSteps`, partout. Les commentaires qui citent l'ancienne règle suivent.
- **Tests** : aucun de neuf ; ceux de l'ancien m partent avec lui.
- **Vérification** : un `grep` des noms retirés, vide dans `lib/` et `test/` ; `encounter_rules_data_test`, `real_bundle_load_test`.

### Tâche 14 — Le banc, partie 2 (P11)

- **Fichiers** : aucun dans le dépôt. Dans le scratchpad : `banc_biomes.dart` repris (mêmes graines, 2 000 rencontres, actes 1 à 25, combat, élite et trois boss), qui écrit aussi **les tiers gravis** de chaque ennemi et lit `softSteps` ; `relance_banc.sh` repris, sa dernière ligne appelant le script neuf. `compare_banc.py`, qui exige 0 écart, ne sert plus ; `banc_v070.txt` reste la référence des places et des récompenses.
- **Le script neuf**, en Python : il calcule depuis les formules du cadrage (M10, M11, M14, M17, M18, M22, M25 à M29, M32, M34, K2, K3), `encounters.json` et les `enemy.json`, après avoir vérifié que les valeurs du fichier sont celles du cadrage. **Son auteur n'ouvre pas le code Dart**, et n'est pas celui des tâches 8 et 10.
- **Comportement**, par acte et type de nœud : la part de chaque tier tiré (naturel plus gravis), à 4 écarts-types de la loi, **et zéro pile où elle est nulle** ; les ennemis sortis sont exactement ceux que la règle permet, empreinte comprise ; les PV, la Puissance, M et k de **chaque** ennemi, boss et champion compris, à l'unité ; face à `0.7.0`, les places identiques à chaque ligne, la somme des XP et de l'or égale à la récompense du nœud, à un demi près par ennemi.
- **Ce qu'il ne voit pas** : M18, M19 et M36 (un seul lieu), les invoqués et les effets. Les tests des tâches 8 et 9 les gardent.
- **Vérification** : le total comparé et les écarts, rendus à l'orchestrateur ; un écart s'explique avant d'être corrigé, et le script ne s'ajuste jamais au jeu sans un renvoi au cadrage ; `git status --short` sans trace ; `sync_assets.dart --check` à 0.

### Tâche 15 — Le jeu lancé

- **Comportement** : par le menu de debug, les actes 1, 2, 4, 6 et 11, **et le 9** : aucun invocateur n'est promu aux cinq autres (le Rat alpha l'est au 9, son Rat avec lui, M35), et l'élite y tire pour la première fois hors de l'échelle. À chacun, un combat, l'élite et un boss ; une sauvegarde reprise à l'acte 6, puis l'acte 7.
- **À regarder** : la marque des promus ; le champion seul de l'acte 1, de tier 2 ; l'acte 4 (risque 5), les deux PV et coups notés pour le propriétaire ; le Poison et le Feu des boss, qui suivent leur nouveau M ; le journal, ouvert par `analyse_journal.py`.
- **Rend** : les constats, pour le cahier des tests manuels ; aucun réglage touché.

## 6. Les options écartées

- **Par le propriétaire** (§2.1) : Q1, le plancher par boucle, ou par acte dès la boucle 2 ; Q2, garder l'arrondi, ou ne retirer que lui ; Q4, monter d'un tier avant le repli ; Q5, la courbe d'aujourd'hui, ou le carré de M ; Q8, un plancher d'élite monté d'un tier.
- **L1** : des noms sans fichier, dans les ARB : le contenu du jeu se traduit dans sa donnée (`CLAUDE.md`).
- **L4** : remplacer en silence tout id sans dossier : une faute de frappe se jouerait en Forêt. Déduire les absents des dossiers : même défaut.
- **K1** : tirer un biome à la fois, avec la mémoire de ceux déjà vus : le même état à garder, et un tirage de plus à chaque acte.
- **L5** : ne garder que l'ordre, et lire le biome par l'acte : le menu de debug change l'acte sans la carte, dont les boss ne suivraient plus. Garder le lieu déjà remplacé : M21 perdrait le dernier biome de la boucle.
- **L8** : lire les boss par le provider après avoir écrit l'acte : deux écritures, et un instant où la carte et le lieu se contredisent.
- **L10** : `biomes`, un second mot pour la même chose (A1) ; un ennemi sans biome tirable partout : un oubli passerait inaperçu.
- **K3** : lire k sur le tier tiré : un promu aurait des doses plus faibles qu'aujourd'hui.
- **K4** : garder le contrôle tel qu'A7 l'écrit : il ne refuserait jamais rien.
- **L19** : refaire le tirage du tier quand aucune créature ne tient : la loi des tiers changerait avec les places restantes.
- **L26** : partager aussi au prorata de la hausse : deux coefficients à tenir, pour une somme identique.
- **L27** : le biome au journal dès la partie 1 : deux formats neufs pour une version.
- **L28** : trois champs séparés (tiers, deux hausses) : trois oublis possibles à chacun des cinq passages.
- **L29** : donner la run à `compose` : il y lirait le héros.
