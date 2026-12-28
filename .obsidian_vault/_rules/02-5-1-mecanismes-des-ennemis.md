### 2.5.1. Les Mécanismes des Ennemis

Ce qu'un fichier d'ennemi peut écrire, et ce que cela fait en combat : le langage des intentions, puis
les mécanismes que chaque tier a apportés. Qui porte quoi, et à quelles valeurs : la table de
[`_rules/02-5`](02-5-bestiaire.md). **Ce que les boss ont apporté** — la phase qui agit quand elle
commence, les phases sœurs, l'éclosion (`countdown`), le Festin (`devour`), `skipUnless`, `needs` et
l'Armure en complément d'un coup unique — : [`_rules/02-5-2`](02-5-2-les-boss.md) ; l'enterrement
(`bury`), le glas, la chute et `keepStep` : [`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md) ;
l'abri, le sac, `cutsIntent`, la riposte par phase et `fixed` :
[`_rules/02-5-4`](02-5-4-les-mecanismes-des-boss-du-donjon.md) ; les têtes (`parts`), l'aide à tous les
autres (`allies`, `has_others`), la loi et les Contrats :
[`_rules/02-5-5`](02-5-5-les-mecanismes-des-boss-des-enfers.md) ; la part d'un palier (`share`), le miroir, le vol,
la Séduction et la traversée : [`_rules/02-5-6`](02-5-6-les-mecanismes-des-boss-des-abysses.md) ; le bouclier
(`guarded`), `stopsBlow`, `stun`, `call` et le Recommencement (`rewind`) :
[`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md).

> [!IMPORTANT]
> **Le langage des intentions** (vague 3 du bestiaire, B1 — fusionnée dans `main` le 2026-11-30 par
> la PR #64 ; [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)). Une intention s'écrit
> `{ "effects": [ { "type": …, "value": …, "target": "hero" | "self" } ] }`, avec les clés des effets
> de cartes ; la liste `intents`, **exigée et non vide**, est le cycle, joué dans l'ordre. Un ennemi
> ne porte que ce que la table `EnemyEffect.castable` admet ; tout le reste est refusé au chargement,
> l'ancien format (`type`/`value` à la racine) compris. Chaque effet suit sa
> famille — × m (et la hausse d'un ennemi promu), × √m (le Poison et le Feu, B227) ou + k, ou tel qu'écrit ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)) ; la Puissance s'ajoute aux dégâts. Le nom affiché (« Attaque
> Lourde », « Défense », « Buff Puissance ») se lit sur le premier effet, après l'échelle, aux seuils
> 6, 12 et 20 (`IntentKind`). Seule une pièce d'un ennemi qui tombe n'a pas d'intention. *Depuis la vague 5* : le cycle reste le défaut, mais une intention peut se tirer au poids ou sous condition
> (ci-dessous, [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)) ; *depuis la vague 6*, un
> ennemi peut porter d'autres listes, ses phases (ci-dessous, [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)).

> [!IMPORTANT]
> **Les mécanismes du tier 1** (vague 4, fusionnée dans `main` le 2026-12-02 par la PR #66 — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)).
> - **Deux effets au plus par intention** (B56) — trois depuis la vague 8, ci-dessous : un coup (`damage` → `hero`), puis un **complément**.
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
>   chance — un nombre, ou une table par rang `normal`/`elite`/`champion` depuis `25b810cd` — et **un** effet, un statut ou une charge sur le héros) : un jet par coup du héros qui inflige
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
>   | **`summon`** → self, `enemyId`, `max` | tête | +6 | **L'invocation** : `value` invoqués de `enemyId`, `max` vivants au plus ; pastille « Invocation +1 », l'infobulle dit le compte (« 0 sur 2 ») |
>
> - **L'invocation** (B23 à B27, B172 à B175, B178, B182). L'invoqué naît à l'échelle du combat, entre
>   **contre son invocateur** — le premier à droite, le second à gauche, puis du côté le moins garni —,
>   avec le premier pas de son cycle, et **n'agit qu'à la phase suivante**. **Il est marqué** : ni XP, ni
>   or, ni *Frénésie*, ni relique « à chaque ennemi abattu » ; il compte parmi les vivants et retient la
>   victoire ; sa fiche le dit (« 🔗 Invoqué »). Rien ne se lance si l'invocateur a déjà `max` invoqués
>   vivants ou si le plateau compte six ennemis. Un invocateur mort laisse ses invoqués, orphelins. **Un
>   invoqué n'invoque pas** (refusé au registre). Sa place, son m et sa promotion : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §11 et §13.
> - **La meute** (`pack`, B176, B177). Un trait sans chance : `{ "type": "pack", "value": 1 }`. L'alpha
>   gagne +1 Puissance par rat invoqué vivant, chaque rat invoqué +1 tant que son alpha vit, un orphelin
>   0 ; **un rat libre n'a pas le trait**. 🐾 « +N » en vert en tête des statuts, la Puissance du moment ;
>   la section « Traits » de la fiche dit le lien et le compte. Seul l'invocateur au trait est **chef de
>   meute** : un seul à l'écran.
> - **Le choix d'intention** (B166, B171, B180). Sans clé, le **cycle** ; `weight` sur toutes, le
>   **tirage pondéré** (le Loup) ; `when` sur toutes sauf la dernière, la **condition** — la première qui
>   tient, sinon la dernière (l'alpha). Une seule condition, `can_summon`, lue sur l'état des ennemis au
>   tirage, jamais sur celui du héros. **Une intention annoncée ne change plus**, sauf `cutsIntent`
>   ([`_rules/02-5-4`](02-5-4-les-mecanismes-des-boss-du-donjon.md)) et l'aide qui n'a plus personne
>   ([ADR-150](../_adr/ADR-150-aider-tous-les-autres.md)). La pastille ne porte aucune marque ; **la fiche dit la règle** — « Choisit au hasard : Morsures 3×2 (2 chances sur 3) ou
>   Croc 9 (1 sur 3). », « Invoque tant qu'il a moins de deux rats ; sinon, Morsure 6. » —, chaque option
>   à la valeur effective, nommée par sa clé `name_fr` / `name_en` si elle en porte une.
> - **La durée d'un statut** (B167) et **l'armure d'un ennemi** (B168) changent pour tous :
>   [`_rules/04-00`](04-00-alterations-d-etat-statuts.md), [`_rules/03-2`](03-2-gestion-de-l-armure.md).

> [!IMPORTANT]
> **Les mécanismes du tier 3** (vague 6, dans `main` depuis le 2026-12-05, `v0.6.6` —
> [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)).
> - **Les phases** (B185, B188, B189, B193 à B196). À côté de la racine `intents`, la première phase, la
>   clé `phases` porte les suivantes : chacune un seuil `below` (en % des PV max de l'instance, de 1 à 99,
>   strictement décroissant), sa liste `intents` (cycle, tirage ou condition, déduit par liste), une
>   icône, trois paires de textes — `name_*` (« la rage »), `state_*` (« En rage »), `shout_*`
>   (« Rage ! ») — et, au besoin, `spritePath`/`shadowPath`. **Le seuil tombe** quand
>   `PV × 100 < below × PV max` — à 50 % pile, rien ; **une seule fois**, sans retour même si les PV
>   remontent ; deux seuils d'un coup mènent à la plus profonde ; **un coup mortel ne fait pas passer**
>   (B195). **L'intention annoncée se joue** : au passage, seul le pas revient à 0 sur la liste neuve,
>   qui sert au tirage suivant (B189) — sur un coup de carte comme sur le Feu ou le Poison. Une phase
>   `keepStep` garde le pas ; une phase `cutsIntent` coupe l'annonce.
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
> **Le soutien et le tier 4** (vague 8, dans `main` depuis le 2026-12-13, `v0.6.8` —
> [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)).
> - **Viser un allié** (B239). `"target": "ally"` exige `"select": {"rule": …, "minLost": n}` :
>   `most_wounded`, la plus grande part de PV perdue, `minLost` (1 à 99 %) facultatif ; `strongest`, le
>   plus gros coup effectif de la liste courante, sans `minLost`. À égalité, le plus à gauche. Un allié :
>   un autre ennemi du plateau, vivant, **qui n'est pas un soutien** — deux Chamans seuls frappent.
> - **Deux lignes neuves**, en tête et seules : `heal` → `ally` (PV + valeur, bornés aux PV max ; ne
>   fait reculer aucune phase) et `apply_status` `might` → `ally` (une entrée à part de la Puissance
>   propre de la cible). Le soin suit la famille PV, la Puissance donnée la famille attaque
>   ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)), à la valeur du lanceur.
> - **La cible se lit à l'annonce**, et se redésigne à chaque écriture de l'état si elle meurt ou
>   manque, par la même règle sans son seuil : l'intention annoncée se joue (B171). Sans allié, l'action
>   est dépensée. **`has_target`**, seconde condition, tient si le sélecteur trouve une cible, seuil
>   compris.
> - **Trois effets** (B243, B244) : le deuxième et le troisième, deux altérations à durée sur le héros,
>   distinctes (le Miasme du Docteur).
> - **À l'écran** (B240, B266 à B268) : le soin en cœur rose (« Soin : +113 »), le renfort à la pastille
>   de Puissance ; **un médaillon** à droite de la barre de PV de la cible, à la couleur de la pastille,
>   gris sous le Gel, caché pendant la sélection du champion ; après deux pastilles, **« +N »** gris sans
>   icône ; l'infobulle nomme la cible (« À son tour, Chaman orc soignera Ogre bourrin de 113 PV. ») ;
>   la fiche dit la règle (« Soigne l'allié le plus blessé, s'il a perdu au moins 25 % de ses PV ;
>   sinon, Puissance +19 à l'allié qui frappe le plus fort ; sans allié, Coup de bâton 85. »). Aucun
>   effet animé (B248).

> [!IMPORTANT]
> **Les dégâts différés et le tier 5** (vague 9, dans `main` depuis le 2026-12-16, `v0.6.9` —
> [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)). Trois lignes neuves, toutes en
> tête et seules dans leur intention :
>
>   | Ligne | Règle |
>   |:---|:---|
>   | **`wind_up`** → self | **L'élan** : aucun effet, aucune valeur ; il annonce le coup de l'intention suivante |
>   | `apply_status` **`mark`** → hero | **La marque** : `duration` exigée, 1 au moins — les tours du héros au bout desquels elle frappe |
>   | **`heal`** → self | **Le soin de soi** : PV + valeur, bornés aux PV max, sans `select` ; perdu à pleine vie ; ne fait reculer aucune phase, et ne fait pas du lanceur un soutien |
>
> - **L'élan** (B278, B285, B286). Son montant est celui du coup qui le suit, **relu à chaque instant** :
>   une Puissance reçue entre-temps se voit. Passage de phase sous l'élan : il montre le premier coup de
>   la liste neuve. Gelé au tour de l'élan, l'ennemi frappe quand même au suivant ; **gelé au tour du
>   coup, le coup est perdu** et l'élan revient. Le chargement refuse un élan hors d'un cycle, en fin de
>   liste, sans `damage` → `hero` derrière lui, ou suivi d'une phase qui n'ouvre pas par un coup.
> - **La marque** (B276, B277, B283). Un coup unique, à date fixe : acte, Puissance gagnée et Faiblesse
>   du lanceur comptées **à la pose**, puis montant figé. Elle frappe **à la fin du tour du héros, après
>   son Feu et son Poison sur les ennemis et avant leurs actions** (M51), l'Armure puis les PV, **hors du calcul partagé**
>   ([`_rules/03-3`](03-3-pipeline-de-degats-centralise.md)) : ni critique, ni Vulnérable, ni Foudre, ni
>   esquive, ni riposte, ni relique. Plusieurs marques dues frappent l'une après l'autre, dans l'ordre
>   de leur pose, et **ne s'additionnent jamais**. Elle survit à la mort du Cavalier ; la fin du combat
>   l'efface. Un ennemi marqué la recevrait en fin de phase ennemie — aucun contenu ne le fait encore.
> - **Un combat fini n'écrit plus** : le dernier ennemi tué par le Feu ou le Poison du héros, ou à son
>   tour, la marque ne frappe pas et le héros gagne ; un héros mort de sa marque ne voit aucune action.
> - **À l'écran** : l'élan, un sablier ambre au montant nu, titré du nom de l'intention (« Hache levée :
>   570 ») ; la marque, une cible rouge au montant nu, puis 💀 **en tête des altérations du héros** et un
>   **médaillon compte à rebours** à droite de sa barre, rouge au dernier tour ; le soin de soi, le cœur
>   rose du soin. Aucun effet animé (B282).
