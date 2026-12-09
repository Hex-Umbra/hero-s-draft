### 2.5. Bestiaire

**23 ennemis**, un par dossier `assets/data/enemies/<id>/` (`enemy.json`, `sprite.png` et `sprite_shadow.png`, l'ombre à part, sur la grille fine ×1 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) — re-comptés le 2026-12-08 sur la branche `feat/v0.6.7-difficulte` (`ls assets/data/enemies/*/enemy.json | wc -l`) ; un ennemi à phases peut porter un second sprite et son ombre, au nom libre dans son dossier (`sprite_eveil.png`). Les sept du tier 1 et le larcin du Gobelin sont dans `main` depuis le 2026-12-02 (vague 4, PR #66, `v0.6.4` — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)). **Les six neufs du tier 2, le Squelette repris et les deux clés de pluriel du Rat sont dans `main` depuis le 2026-12-04** (vague 5, PR #67, `v0.6.5` — [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)) ; le Slime et l'Orc ne changent pas de donnée. **Les six neufs du tier 3, le sprite réexporté de l'Orc et les deux clés de pluriel du Squelette sont dans `main` depuis le 2026-12-05** (vague 6, PR #73, `v0.6.6` — [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)) ; l'Orc garde ses données (B192). **Depuis la vague 7, sur la branche `feat/v0.6.7-difficulte`** ([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md)), un fichier d'ennemi ne porte plus `xp` ni `gold`, que le chargement refuse : l'XP et l'or d'un ennemi suivent sa part du budget du combat (B211, qui remplace B130), et ses PV et ses dégâts écrits sont ceux d'un ennemi à m = 1 ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)). La colonne « XP · or » de la table a disparu avec eux.

| ID | Nom | PV | Dégâts | Tier | Crit | Place | Intentions (le cycle, sauf mention) | Traits |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---|:---|
| `rat` | Rat | 8 | 3 | 1 | 5 % | **½** | [damage 3 → hero] | — |
| `slime` | Slime | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | — |
| `slime_givre` | Slime de givre | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `freeze` 2 → hero] | riposte 50 % : 1 Gel |
| `slime_braise` | Slime de braise | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `burn` 1 → hero] | riposte 50 % : 1 Feu |
| `slime_orage` | Slime d'orage | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero, apply_status `shock` 1 → hero] | riposte 50 % : 1 Foudre |
| `araignee_venimeuse` | Araignée venimeuse | 16 | 2 | 1 | 5 % | 1 | [damage 2 → hero, apply_status `poison` 1 pour 3 tours → hero] (B139) | — |
| `corbeau_charognard` | Corbeau charognard | 16 | 4 | 1 | 5 % | 1 | [damage 4 → hero, lifesteal 50 % → self] | — |
| `kobold_eclaireur` | Kobold éclaireur | 14 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | esquive 20 % |
| `gobelin` | Gobelin | 28 | 5 | 1 | 10 % | 1 | [damage 5 → hero, **steal_gold 5 → hero**] | — |
| `rat_alpha` | Rat alpha | 24 | 6 | 2 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `rat` 1, 2 au plus → self] si `can_summon`, sinon [damage 6 → hero] « Morsure » | **meute** (`pack` 1) |
| `squelette` | Squelette | 22 | 8 | 2 | 10 % | 1 | [damage 8 → hero, apply_status `weakness` 1 pour 1 tour → hero], [damage 10 → hero] — cycle de deux, **repris en vague 5** (sprite neuf, sa Faiblesse) ; « squelettes » · *skeletons* (vague 6) | — |
| `zombie_enrage` | Zombie enragé | 26 | 5 | 2 | 10 % | 1 | [damage 5 → hero, apply_status `poison` 2 pour 3 tours → hero], [damage 7 → hero, `poison` 1 pour 3 tours → hero] | — |
| `loup_ombres` | Loup des ombres | 18 | 6 | 2 | 20 % | 1 | **tirage** : [damage 3, **hits 2** → hero] « Morsures », poids 2 ; [damage 9 → hero] « Croc », poids 1 | — |
| `voleur_cryptes` | Voleur des cryptes | 20 | 6 | 2 | 10 % | 1 | [**break_armor 8** → hero], [damage 6 → hero] | — |
| `golem_argile` | Golem d'argile | 30 | 12 | 2 | 10 % | 1 | [armor 10 → self], [damage 12 → hero] | — |
| `harpie` | Harpie | 20 | 6 | 2 | 10 % | 1 | [damage 6 → hero, apply_status `vulnerable` 1 pour 2 tours → hero], [damage 7 → hero] | — |
| `orc` | Orc Furieux | 50 | 8 | 3 | 15 % | 1 | [damage 8 → hero], [apply_status `might` 2 pour 99 tours → self], [damage 12 → hero] — cycle de trois ; sprite réexporté en vague 6 (canevas 318 × 346) | — |
| `squelette_faucheuse` | Squelette faucheuse | 34 | 10 | 3 | 15 % | 1 | [damage 10 → hero, apply_status `weakness` 1 pour 2 tours → hero], [damage 14 → hero] | — |
| `necromancien_novice` | Nécromancien novice | 26 | 7 | 3 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `squelette` 1, **1 au plus** → self] si `can_summon`, sinon [damage 7 → hero] « Trait d'ombre » | — |
| `chevalier_dechu` | Chevalier déchu | 40 | 9 | 3 | 15 % | 1 | [damage 9 → hero], [armor 12 → self], [damage 11, **pierce 100** → hero] | — |
| `sorciere_marais` | Sorcière des marais | 28 | 6 | 3 | 10 % | 1 | [damage 6 → hero, apply_status `poison` 3 pour 3 tours → hero], [damage 6 → hero, apply_status `freeze` 2 → hero] | — |
| `ogre_bourrin` | Ogre bourrin | 60 | 10 | 3 | 15 % | 1 | [damage 10], [damage 10], [damage 16] → hero ; **phase sous 50 %** 💢 « la rage » : [damage 13] « Massue », [damage 20] « Frappe énorme » | — |
| `gargouille_animee` | Gargouille animée | 44 | 9 | 3 | 10 % | 1 | [armor 12 → self], [damage 9 → hero] ; **phase sous 50 %** 👁️ « l'éveil », `sprite_eveil.png` : [damage 6, hits 2 → hero] « Griffes » | — |

Les familles et leur signature (B2, B131, B165) — au tier 1 : le Rat la meute (seul ici : il ne vient plus en paire depuis B225), les slimes les charges, l'Araignée le Poison, le Gobelin le larcin, le Corbeau le vol de vie, le Kobold l'esquive ; au tier 2 : le Rat alpha la meute, le Squelette la Faiblesse, le Zombie la contagion (du Poison à chaque coup), le Loup la curée (plusieurs coups), le Voleur briser l'armure, le Golem l'Armure, la Harpie le Vulnérable ; au tier 3 (B186) : l'Orc la Puissance, la Faucheuse la Faiblesse (un ennemi à part qui croise le Squelette, B187), le Nécromancien relever les morts, le Chevalier ignorer l'armure, la Sorcière les maléfices alternés, l'Ogre la rage, la Gargouille la forme de tier 3 du Golem. L'XP et l'or ne se lisent plus dans le fichier d'un ennemi : **B130** a cédé à B211 (vague 7, lot 1), puis à **B232** (lot 2) — la récompense de l'acte, partagée au prorata du m ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §8). Le Rat et, depuis la vague 6, le Squelette portent `name_plural_fr` et `name_plural_en`, que lit la règle de la fiche de leur invocateur.

> [!IMPORTANT]
> **Le langage des intentions** (vague 3 du bestiaire, B1 — fusionnée dans `main` le 2026-11-30 par
> la PR #64 ; [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)). Une intention s'écrit
> `{ "effects": [ { "type": …, "value": …, "target": "hero" | "self" } ] }`, avec les clés des effets
> de cartes ; la liste `intents`, **exigée et non vide**, est le cycle, joué dans l'ordre. Un ennemi
> ne porte que ce que la table `EnemyEffect.castable` admet ; tout le reste est refusé au chargement,
> l'ancien format (`type`/`value` à la racine) compris. Chaque effet suit sa
> famille — × m, × √m (le Poison et le Feu, B227) ou + k, ou tel qu'écrit — depuis la vague 7 ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)) ; la Puissance s'ajoute aux dégâts. Le nom affiché (« Attaque
> Lourde », « Défense », « Buff Puissance ») se lit sur le premier effet, après l'échelle, aux seuils
> 6, 12 et 20 (`IntentKind`). Un ennemi sans intention n'existe plus. *Depuis la vague 5* : le cycle reste le défaut, mais une intention peut se tirer au poids ou sous condition
> (ci-dessous, [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)) ; *depuis la vague 6, sur sa branche*, un
> ennemi peut porter d'autres listes, ses phases (ci-dessous, [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)).

> [!IMPORTANT]
> **Les mécanismes du tier 1** (vague 4, fusionnée dans `main` le 2026-12-02 par la PR #66 — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)).
> - **Deux effets au plus par intention** (B56) : un coup (`damage` → `hero`), puis un **complément**.
>   Chaque ligne de la table dit son rôle (en tête ou en complément) ; la colonne « Prix » dit ce qu'elle
>   ajoutait au prix de base d'un ennemi, **retiré avec lui au lot 2 de la vague 7** (B229,
>   [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)) : elle ne règle plus rien.
>
>   | Ligne | Rôle | Prix | Règle |
>   |:---|:---:|:---:|:---|
>   | `damage` → hero | tête | — | Le coup ; deux `damage` sont refusés — plusieurs coups s'écrivent `hits` sur un seul (vague 5, ci-dessous) |
>   | `armor` → self, `apply_status` `might` → self | tête | — | Inchangés ; la Puissance de l'Orc ne paie rien |
>   | `apply_status` → hero, statut `poison` | complément | +6 | `duration` exigée |
>   | `apply_status` → hero, charge `freeze`, `burn`, `shock` | complément | +6 | `duration` refusée ; posée par la règle des charges ([`_rules/04-00`](04-00-alterations-d-etat-statuts.md) §4.5) |
>   | `lifesteal` → self | complément | +6 | Soigne de la valeur, en %, des **PV réellement perdus** par le héros sous le coup qui précède, la demie vers le haut (B140), borné aux PV max ; rien si l'Armure a tout pris. Aucun texte flottant |
>   | `steal_gold` → hero | complément | +6 | Retire la valeur en or, plafonnée à l'or du héros ; l'or volé s'écrit au **butin** du voleur et **est perdu**, même à sa mort (B57) ; « −N or » au-dessus du héros, l'or réellement retiré, rien pour un vol de 0 |
>
>   Un complément ne vient jamais seul, ni en tête, ni après autre chose qu'un coup.
> - **La place** (B3, B28, B225) : `"place"` vaut `1` ou `0.5`, 1 par défaut. La composition et le
>   plateau la comptent ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)). Depuis le playtest du 08/12
>   (B225), le Rat tient une place entière et ne vient plus en paire : aucun ennemi livré ne porte plus de
>   demi-place, que le format admet toujours.
> - **Les traits** : permanents, portés dès l'entrée en combat, gardés par un porteur gelé (B144).
>   **L'esquive** (`dodge`, une chance) : un jet par coup du héros, avant le calcul
>   ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md), étape 0). **La riposte** (`riposte`, une
>   chance et **un** effet, un statut ou une charge sur le héros) : un jet par coup du héros qui inflige
>   au moins 1 dégât au porteur, Armure comprise, si le porteur survit ; ni le Poison ni le Feu ne la
>   déclenchent, un coup esquivé non plus (B132 à B135). Elle s'ajoute à ce que le slime pose en
>   attaquant (B134) ; un héros gelé par riposte l'est à son tour suivant (B137). Une contre-attaque en
>   dégâts est refusée au chargement jusqu'à son premier ennemi. Deux traits du même type sont refusés.
> - **À l'écran** : une pastille par effet, le complément à la couleur de son statut (B6) — Poison vert,
>   Gel bleu clair, Feu orange, Foudre ambre, vol de vie ♥ vert, larcin or —, sa valeur nue ; une phrase
>   par intention. Les traits **en tête de la ligne des statuts**, toujours montrés (💨 esquive, ↩️
>   riposte, leur pourcentage en vert, B136) ; le butin 💰 parmi les bonus ; dans la fiche, une section
>   « Traits » avant les bonus (B142). « Esquive ! » et « Riposte ! » flottent en vert.

> [!IMPORTANT]
> **Les mécanismes du tier 2** (vague 5, dans `main` depuis le 2026-12-04, `v0.6.5` —
> [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)).
> - **La table s'étend** :
>
>   | Ligne | Rôle | Prix | Règle |
>   |:---|:---:|:---:|:---|
>   | `damage` → hero, **`hits` N** | tête | — | N coups, chacun résolu à part, Puissance comprise à chaque coup, sans plancher ([`_rules/03-14`](03-14-couts-combines-croissance-et-multi-coups.md)) ; aucun complément après un coup multiple. Pastille « 3×2 », au palier du total |
>   | `apply_status` → hero, statut `poison`, **`weakness`**, **`vulnerable`** | complément | +6 | `duration` exigée ; leurs pastilles à l'icône et à la couleur du statut |
>   | **`break_armor`** → hero | tête | +6 | **Brise-armure N** : retire jusqu'à N d'armure au héros, et rien d'autre — ni PV, ni critique, ni *Ferveur* ; sans armure, rien. Valeur écrite à tout acte (B181) ; ruée, son d'attaque, « −N » bleu au bouclier ([`_rules/03-2`](03-2-gestion-de-l-armure.md)) |
>   | **`summon`** → self, `enemyId`, `max` | tête | +6 | **L'invocation** : `value` invoqués de `enemyId`, `max` vivants au plus ; pastille « Invocation +1 », l'infobulle dit le compte (« il en a 0 sur 2 ») |
>
> - **L'invocation** (B23 à B27, B172 à B175, B178, B182). L'invoqué naît à l'échelle du combat, entre
>   **contre son invocateur** — le premier à droite, le second à gauche, puis du côté le moins garni —,
>   avec le premier pas de son cycle, et **n'agit qu'à la phase suivante**. **Il est marqué** : ni XP, ni
>   or, ni *Frénésie*, ni relique « à chaque ennemi abattu » ; il compte parmi les vivants et retient la
>   victoire ; sa fiche le dit (« 🔗 Invoqué »). Rien ne se lance si l'invocateur a déjà `max` invoqués
>   vivants ou si le plateau compte six ennemis. Un invocateur mort laisse ses invoqués, orphelins. **Un
>   invoqué n'invoque pas** (refusé au registre). Sa place et son m : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3 et §7.
> - **La meute** (`pack`, B176, B177). Un trait sans chance : `{ "type": "pack", "value": 1 }`. L'alpha
>   gagne +1 Puissance par rat invoqué vivant, chaque rat invoqué +1 tant que son alpha vit, un orphelin
>   0 ; **un rat libre n'a pas le trait**. 🐾 « +N » en vert en tête des statuts, la Puissance du moment ;
>   la section « Traits » de la fiche dit le lien et le compte. Seul l'invocateur au trait est **chef de
>   meute** : un seul à l'écran.
> - **Le choix d'intention** (B166, B171, B180). Sans clé, le **cycle** ; `weight` sur toutes, le
>   **tirage pondéré** (le Loup) ; `when` sur toutes sauf la dernière, la **condition** — la première qui
>   tient, sinon la dernière (l'alpha). Une seule condition, `can_summon`, lue sur l'état des ennemis au
>   tirage, jamais sur celui du héros. **Une intention annoncée ne change plus.** La pastille ne porte
>   aucune marque ; **la fiche dit la règle** — « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou
>   Croc 9 (1 sur 3). », « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » —, chaque option
>   à la valeur effective, nommée par sa clé `name_fr` / `name_en` si elle en porte une.
> - **La durée d'un statut** (B167) et **l'armure d'un ennemi** (B168) changent pour tous :
>   [`_rules/04-00`](04-00-alterations-d-etat-statuts.md), [`_rules/03-2`](03-2-gestion-de-l-armure.md).

> [!IMPORTANT]
> **Les mécanismes du tier 3** (vague 6, livrée sur la branche `feat/v0.6.6-bestiaire-tier-3` le
> 2026-12-05, en attente du test, de la PR, de la fusion et du tag du propriétaire —
> [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)).
> - **Les phases** (B185, B188, B189, B193 à B196). À côté de la racine `intents`, la première phase, la
>   clé `phases` porte les suivantes : chacune un seuil `below` (en % des PV max de l'instance, de 1 à 99,
>   strictement décroissant), sa liste `intents` (cycle, tirage ou condition, déduit par liste), une
>   icône, trois paires de textes — `name_*` (« la rage »), `state_*` (« En rage »), `shout_*`
>   (« Rage ! ») — et, au besoin, `spritePath`/`shadowPath`. **Le seuil tombe** quand
>   `PV × 100 < below × PV max` — à 50 % pile, rien ; **une seule fois**, sans retour même si les PV
>   remontent ; deux seuils d'un coup mènent à la plus profonde ; **un coup mortel ne fait pas passer**
>   (B195). **L'intention annoncée se joue** : au passage, seul le pas revient à 0 sur la liste neuve,
>   qui sert au tirage suivant (B189) — sur un coup de carte comme sur le Feu ou le Poison.
> - **À l'écran** : **une encoche** sur la barre, au plateau et dans la fiche, pour chaque seuil encore
>   devant (B188), qui disparaît une fois franchi (B194) ; au passage, avec l'impact, **le sprite de la
>   phase** sur les mêmes pieds, l'arc replacé, puis **le cri** (« 💢 Rage ! », « 👁️ Éveil ! ») en
>   orange `#FF6E40` ; **l'icône de phase** dans la ligne des statuts, après les traits, avant les
>   altérations, sans valeur, jamais sous « +N » (B196) ; dans la fiche, sous l'intention, « Sous 50 %
>   de ses PV, la rage : Massue 51, puis Frappe énorme 78. », puis « 💢 En rage : … » (B188). Rien sur
>   un ennemi tué au coup qui l'a fait passer.
> - **Le coup perçant** (B169, B197). `pierce`, de 1 à 100 %, sur un `damage` → `hero` seulement :
>   cette part de l'armure du héros ne protège pas et n'est pas consommée
>   ([`_rules/03-2`](03-2-gestion-de-l-armure.md)) ; chaque coup d'un coup multiple perce. Une
>   pastille à icône propre, une flèche qui traverse un bouclier, « Attaque perçante » ; la phrase
>   « Attaquera le héros pour 11 dégâts, en ignorant son armure. »
> - **La règle à `max` 1** (B190, B191). Le Nécromancien relève un Squelette à la fois, sous
>   `can_summon` ; sa fiche : « Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7. » Un second
>   Nécromancien est admis : seul le chef de meute est unique sur le plateau.

> [!IMPORTANT]
> **La force d'un ennemi vient de l'acte** (vague 7, sur la branche `feat/v0.6.7-difficulte` —
> [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), remplacé pour son moteur par
> [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md)). Un ennemi n'a plus de niveau ni de part d'un
> budget : son **m** est celui de l'acte, × son nœud, × 2 s'il est le champion (B234, 2,5 avant) ; ses PV
> sont ceux de son fichier × m (B235, qui remplace le 1 + 0,7 × (m − 1) de B228) — les neuf ennemis du
> tier 1 ont 50 % de PV de base en plus dans leur fichier depuis B234 (le Rat 8 → 12) —, sa Puissance de frappe celle de son fichier × m — à l'élite, sa
> Puissance de frappe et ses dégâts ne prennent que 0,8 de m (B226) ; ses effets suivent m, √m (le Poison
> et le Feu, B227) ou k. La courbe du m, les places, les tiers (ouverts aux actes 6, 11, 16 et 21, qui
> vieillissent) et la récompense : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md).
> L'escalier d'acte, le niveau d'ennemi et le tier débloqué tous les cinq actes qui vivaient ici
> (ADR-070, ADR-072) sont remplacés.

> [!IMPORTANT]
> **Règle de Détermination de Boss (`isBoss`)** :
> Un ennemi ou un combat est classifié comme de type Boss si et seulement si :
> 1. Le nœud de la carte est explicitement de type Boss (`nodeType == MapNodeType.boss`).
> 2. Le type de nœud n'est pas spécifié/null (`nodeType == null`) **ET** le niveau/floor de la run est supérieur à 0 et divisible par 10 (`level > 0 && level % 10 == 0`).
> 
> *Raison de la correction* : Auparavant, toute rencontre au floor 10 (ou multiple de 10) était tagguée comme Boss, même si le joueur se trouvait sur un nœud de combat standard (`MapNodeType.combat`), appliquant à tort un multiplicateur massif de statistiques ($3.0 \times$ HP / $2.0 \times$ Dégâts). La correction garantit que les modificateurs de boss ne s'appliquent pas aux nœuds de combat classiques, préservant ainsi l'équilibrage de la courbe de difficulté.


Le **nombre** se lit en **places** : un entier tiré entre 1 + ⌊(acte − 1) / 3⌋ et 1 + ⌊(acte − 1) / 2⌋, l'élite comme le combat, le boss seul ; un Rat compte une place entière (B225), un invocateur son empreinte, l'alpha et le Nécromancien deux places — [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3 et §9.
