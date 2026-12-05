### 2.5. Bestiaire

**23 ennemis**, un par dossier `assets/data/enemies/<id>/` (`enemy.json`, `sprite.png` et `sprite_shadow.png`, l'ombre à part, sur la grille fine ×1 — [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) — re-comptés le 2026-12-05 sur la branche `feat/v0.6.6-bestiaire-tier-3` (`ls assets/data/enemies/*/enemy.json | wc -l`) ; un ennemi à phases peut porter un second sprite et son ombre, au nom libre dans son dossier (`sprite_eveil.png`). Les sept du tier 1 et le larcin du Gobelin sont dans `main` depuis le 2026-12-02 (vague 4, PR #66, `v0.6.4` — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)). **Les six neufs du tier 2, le Squelette repris et les deux clés de pluriel du Rat sont dans `main` depuis le 2026-12-04** (vague 5, PR #67, `v0.6.5` — [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)) ; le Slime et l'Orc ne changent pas de donnée. **Les six neufs du tier 3, le sprite réexporté de l'Orc et les deux clés de pluriel du Squelette sont livrés sur la branche `feat/v0.6.6-bestiaire-tier-3`** (vague 6, en attente du test, de la PR, de la fusion et du tag du propriétaire — [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)) ; l'Orc garde ses données (B192).

| ID | Nom | PV | Dégâts | Tier | Crit | Place | Intentions (le cycle, sauf mention) | Traits | XP · or |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---|:---|:---:|
| `rat` | Rat | 8 | 3 | 1 | 5 % | **½** | [damage 3 → hero] | — | 10 · 7 |
| `slime` | Slime | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | — | 25 · 10 |
| `slime_givre` | Slime de givre | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `freeze` 2 → hero] | riposte 50 % : 1 Gel | 30 · 11 |
| `slime_braise` | Slime de braise | 18 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `burn` 1 → hero] | riposte 50 % : 1 Feu | 30 · 11 |
| `slime_orage` | Slime d'orage | 18 | 4 | 1 | 5 % | 1 | [damage 4 → hero, apply_status `shock` 1 → hero] | riposte 50 % : 1 Foudre | 30 · 11 |
| `araignee_venimeuse` | Araignée venimeuse | 16 | 2 | 1 | 5 % | 1 | [damage 2 → hero, apply_status `poison` 1 pour 3 tours → hero] (B139) | — | 25 · 10 |
| `corbeau_charognard` | Corbeau charognard | 16 | 4 | 1 | 5 % | 1 | [damage 4 → hero, lifesteal 50 % → self] | — | 30 · 11 |
| `kobold_eclaireur` | Kobold éclaireur | 14 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | esquive 20 % | 30 · 11 |
| `gobelin` | Gobelin | 28 | 5 | 1 | 10 % | 1 | [damage 5 → hero, **steal_gold 5 → hero**] | — | 35 · 12 |
| `rat_alpha` | Rat alpha | 24 | 6 | 2 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `rat` 1, 2 au plus → self] si `can_summon`, sinon [damage 6 → hero] « Morsure » | **meute** (`pack` 1) | 75 · 20 |
| `squelette` | Squelette | 22 | 8 | 2 | 10 % | 1 | [damage 8 → hero, apply_status `weakness` 1 pour 1 tour → hero], [damage 10 → hero] — cycle de deux, **repris en vague 5** (sprite neuf, sa Faiblesse) ; « squelettes » · *skeletons* (vague 6) | — | 50 · 15 (hors B130) |
| `zombie_enrage` | Zombie enragé | 26 | 5 | 2 | 10 % | 1 | [damage 5 → hero, apply_status `poison` 2 pour 3 tours → hero], [damage 7 → hero, `poison` 1 pour 3 tours → hero] | — | 50 · 15 |
| `loup_ombres` | Loup des ombres | 18 | 6 | 2 | 20 % | 1 | **tirage** : [damage 3, **hits 2** → hero] « Morsures », poids 2 ; [damage 9 → hero] « Croc », poids 1 | — | 45 · 14 |
| `voleur_cryptes` | Voleur des cryptes | 20 | 6 | 2 | 10 % | 1 | [**break_armor 8** → hero], [damage 6 → hero] | — | 50 · 15 |
| `golem_argile` | Golem d'argile | 30 | 12 | 2 | 10 % | 1 | [armor 10 → self], [damage 12 → hero] | — | 60 · 17 |
| `harpie` | Harpie | 20 | 6 | 2 | 10 % | 1 | [damage 6 → hero, apply_status `vulnerable` 1 pour 2 tours → hero], [damage 7 → hero] | — | 50 · 15 |
| `orc` | Orc Furieux | 50 | 8 | 3 | 15 % | 1 | [damage 8 → hero], [apply_status `might` 2 pour 99 tours → self], [damage 12 → hero] — cycle de trois ; sprite réexporté en vague 6 (canevas 318 × 346) | — | 100 · 25 (hors B130) |
| `squelette_faucheuse` | Squelette faucheuse | 34 | 10 | 3 | 15 % | 1 | [damage 10 → hero, apply_status `weakness` 1 pour 2 tours → hero], [damage 14 → hero] | — | 80 · 21 |
| `necromancien_novice` | Nécromancien novice | 26 | 7 | 3 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `squelette` 1, **1 au plus** → self] si `can_summon`, sinon [damage 7 → hero] « Trait d'ombre » | — | 130 · 31 |
| `chevalier_dechu` | Chevalier déchu | 40 | 9 | 3 | 15 % | 1 | [damage 9 → hero], [armor 12 → self], [damage 11, **pierce 100** → hero] | — | 80 · 21 |
| `sorciere_marais` | Sorcière des marais | 28 | 6 | 3 | 10 % | 1 | [damage 6 → hero, apply_status `poison` 3 pour 3 tours → hero], [damage 6 → hero, apply_status `freeze` 2 → hero] | — | 70 · 19 |
| `ogre_bourrin` | Ogre bourrin | 60 | 10 | 3 | 15 % | 1 | [damage 10], [damage 10], [damage 16] → hero ; **phase sous 50 %** 💢 « la rage » : [damage 13] « Massue », [damage 20] « Frappe énorme » | — | 85 · 22 |
| `gargouille_animee` | Gargouille animée | 44 | 9 | 3 | 10 % | 1 | [armor 12 → self], [damage 9 → hero] ; **phase sous 50 %** 👁️ « l'éveil », `sprite_eveil.png` : [damage 6, hits 2 → hero] « Griffes » | — | 80 · 21 |

Les familles et leur signature (B2, B131, B165) — au tier 1 : le Rat la meute (sa demi-place seule ici), les slimes les charges, l'Araignée le Poison, le Gobelin le larcin, le Corbeau le vol de vie, le Kobold l'esquive ; au tier 2 : le Rat alpha la meute, le Squelette la Faiblesse, le Zombie la contagion (du Poison à chaque coup), le Loup la curée (plusieurs coups), le Voleur briser l'armure, le Golem l'Armure, la Harpie le Vulnérable ; au tier 3 (B186) : l'Orc la Puissance, la Faucheuse la Faiblesse (un ennemi à part qui croise le Squelette, B187), le Nécromancien relever les morts, le Chevalier ignorer l'armure, la Sorcière les maléfices alternés, l'Ogre la rage, la Gargouille la forme de tier 3 du Golem. L'XP et l'or suivent **B130** : l'XP au prix de l'acte 1, niveau 1 ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3), arrondi aux 5 du dessous, l'or à 5 + XP / 5 — un test le garde pour chaque ennemi livré sauf l'Orc et le Squelette (B179), sur les prix de B193 au tier 3 ; le prix de l'Orc reste 75,9 au code, 81,9 au cadrage (L1 du [compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) de la vague 6). Le Rat et, depuis la vague 6, le Squelette portent `name_plural_fr` et `name_plural_en`, que lit la règle de la fiche de leur invocateur.

> [!IMPORTANT]
> **Le langage des intentions** (vague 3 du bestiaire, B1 — fusionnée dans `main` le 2026-11-30 par
> la PR #64 ; [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md)). Une intention s'écrit
> `{ "effects": [ { "type": …, "value": …, "target": "hero" | "self" } ] }`, avec les clés des effets
> de cartes ; la liste `intents`, **exigée et non vide**, est le cycle, joué dans l'ordre. Un ennemi
> ne porte que ce que la table `EnemyEffect.castable` admet ; tout le reste est refusé au chargement,
> l'ancien format (`type`/`value` à la racine) compris. La valeur d'un `damage` suit l'échelle
> d'apparition et la Puissance ; tout autre effet se pose tel qu'écrit. Le nom affiché (« Attaque
> Lourde », « Défense », « Buff Puissance ») se lit sur le premier effet, après l'échelle, aux seuils
> 6, 12 et 20 (`IntentKind`). Un ennemi sans intention n'existe plus. *Depuis la vague 5* : le cycle reste le défaut, mais une intention peut se tirer au poids ou sous condition
> (ci-dessous, [ADR-130](../_adr/ADR-130-le-choix-d-intention.md)) ; *depuis la vague 6, sur sa branche*, un
> ennemi peut porter d'autres listes, ses phases (ci-dessous, [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)).

> [!IMPORTANT]
> **Les mécanismes du tier 1** (vague 4, fusionnée dans `main` le 2026-12-02 par la PR #66 — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md)).
> - **Deux effets au plus par intention** (B56) : un coup (`damage` → `hero`), puis un **complément**.
>   Chaque ligne de la table dit son rôle (en tête ou en complément) et si elle a un prix :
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
> - **La place** (B3, B28) : `"place"` vaut `1` ou `0.5`, 1 par défaut ; le Rat prend une demie. La
>   composition et le plateau la comptent ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)) ; à l'acte 1, deux rats pour une place.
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
>   invoqué n'invoque pas** (refusé au registre). Sa place et son prix : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md).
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
>   qui sert au tirage suivant (B189) — sur un coup de carte comme sur le Feu ou le Poison. Une phase
>   paie +6, une fois ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §3).
> - **À l'écran** : **une encoche** sur la barre, au plateau et dans la fiche, pour chaque seuil encore
>   devant (B188), qui disparaît une fois franchi (B194) ; au passage, avec l'impact, **le sprite de la
>   phase** sur les mêmes pieds, l'arc replacé, puis **le cri** (« 💢 Rage ! », « 👁️ Éveil ! ») en
>   orange `#FF6E40` ; **l'icône de phase** dans la ligne des statuts, après les traits, avant les
>   altérations, sans valeur, jamais sous « +N » (B196) ; dans la fiche, sous l'intention, « Sous 50 %
>   de ses PV, la rage : Massue 51, puis Frappe énorme 78. », puis « 💢 En rage : … » (B188). Rien sur
>   un ennemi tué au coup qui l'a fait passer.
> - **Le coup perçant** (B169, B197). `pierce`, de 1 à 100 %, sur un `damage` → `hero` seulement :
>   cette part de l'armure du héros ne protège pas et n'est pas consommée
>   ([`_rules/03-2`](03-2-gestion-de-l-armure.md)) ; chaque coup d'un coup multiple perce ; +6. Une
>   pastille à icône propre, une flèche qui traverse un bouclier, « Attaque perçante » ; la phrase
>   « Attaquera le héros pour 11 dégâts, en ignorant son armure. »
> - **La règle à `max` 1** (B190, B191). Le Nécromancien relève un Squelette à la fois, sous
>   `can_summon` ; sa fiche : « Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre 7. » Un second
>   Nécromancien est admis : seul le chef de meute est unique sur le plateau.

> [!IMPORTANT]
> **Refonte du Scaling de Difficulté par Acte — Escalier Géométrique & Déblocage de Tier (branche `feature/combat_scaling`, mergée vers `main` via PR #20, livrée en v0.4.5)** :
> L'ancien système comptait l'Acte **deux fois** : une fois dans `enemyLevel`, une seconde fois directement dans les multiplicateurs HP/Dégâts (introduits par ADR-066), provoquant une explosion de difficulté incontrôlée en mode endless (ex : Acte 25 ≈ x36.5 HP par le seul effet de l'Acte). La correction rend `enemyLevel` **strictement indépendant de l'Acte** — l'Acte n'apparaît plus que dans un facteur d'escalier géométrique dédié, ce qui rend le double comptage impossible par construction plutôt que patché numériquement. Voir `decisionLog.md` (ADR-070) pour l'arbitrage complet et `docs/superpowers/specs/2026-07-24-combat-difficulty-scaling-design.md` pour les valeurs numériques détaillées.

> [!IMPORTANT]
> **Accélération de la Cadence du Scaling de Difficulté (branche `fix/combat_scaling`, mergée vers `main` via PR #22, ADR-072)** :
> Suite à un retour de playtest indiquant que le joueur monte en puissance plus vite que les ennemis, la *cadence* du système ci-dessus (bases numériques inchangées) a été resserrée : le palier géométrique HP/Dégâts passe de 5 à **2 actes**, et le déblocage de tier de 10 à **5 actes**. Conséquence assumée : une courbe de difficulté exponentielle sans plafond, plus punitive en fin de run endless (facteur HP à l'Acte 25 : x36.64, proche en magnitude de l'ancien bug de double-comptage corrigé par ADR-070) — trade-off explicitement voulu, pas une régression. Voir `decisionLog.md` (ADR-072) et `docs/superpowers/specs/2026-07-26-difficulty-scaling-acceleration-design.md`.

**Scaling de combat** (`CombatController.initializeCombat` / `EncounterSystem`) :
- **Niveau d'ennemi** ($EnemyLevel$) : $EnemyLevel = \max(1, PlayerLevel + NodeModifier)$, où $NodeModifier$ est de $+2$ pour un Boss et $+1$ pour un Élite. **L'Acte n'intervient plus dans ce calcul.**
- **Facteur d'Acte en escalier géométrique** (palier de **2 actes**, resserré de 5 à 2 actes par ADR-072) :
  - $bracket = \lfloor (Act - 1) / 2 \rfloor$, $positionInBracket = (Act - 1) \bmod 2$
  - $ActFactor_{HP} = 1.35^{bracket} \times (1 + 0.05 \times positionInBracket)$
  - $ActFactor_{Dmg} = 1.25^{bracket} \times (1 + 0.03 \times positionInBracket)$
  - Chaque palier de 2 actes accélère géométriquement (composé, bases inchangées), tandis que la rampe intra-palier reste douce (max +5% HP / +3% Dégâts en fin de palier, un seul acte de ramp désormais) et **se réinitialise** à chaque nouveau palier.
- **Multiplicateurs finaux appliqués aux statistiques de base de l'ennemi** :
  - **Multiplicateur HP** : $(1.0 + 0.06 \times (EnemyLevel - 1)) \times ActFactor_{HP} \times NodeMultiplier$
  - **Multiplicateur Dégâts** : $(1.0 + 0.04 \times (EnemyLevel - 1)) \times ActFactor_{Dmg} \times NodeMultiplier$
  - Où $NodeMultiplier$ vaut $3.0$ pour un Boss, $1.5$ pour un Élite, et $1.0$ sinon.
- **Déblocage de tier d'ennemi tous les 5 actes** (resserré de 10 à 5 actes par ADR-072) : $UnlockedTier = \min(3, 1 + \lfloor (Act - 1)/5 \rfloor)$. Le pool d'ennemis disponibles est filtré à `tier <= UnlockedTier` avant la sélection par budget (repli automatique sur le pool complet si ce filtre viderait la sélection). **Gating strict assumé** : le Squelette (tier 2), auparavant accessible dès l'Acte 2 via la sélection molle par budget, n'est plus disponible avant l'**Acte 6** (tier 3 avant l'**Acte 11**). Ce compromis de design conscient réduit la variété d'ennemis des Actes 1-5 (fenêtre resserrée depuis les Actes 1-10) au roster du tier 1 — neuf ennemis depuis la vague 4 du bestiaire (ci-dessus) ; le tier 2, sept ennemis depuis la vague 5, s'ouvre à l'acte 6 ; le tier 3, sept ennemis depuis la vague 6 (l'Orc et les six neufs), à l'acte 11.
- *Comparaison Acte 25 (effet de l'Acte isolé, niveau joueur constant) : ancien système double-compté ≈ x36.5 HP / x18.2 Dégâts → palier 5 actes (ADR-070) ≈ x3.99 HP / x2.73 Dégâts → palier 2 actes (ADR-072, actuel) ≈ x36.64 HP / x14.55 Dégâts.*

> [!IMPORTANT]
> **Règle de Détermination de Boss (`isBoss`)** :
> Un ennemi ou un combat est classifié comme de type Boss si et seulement si :
> 1. Le nœud de la carte est explicitement de type Boss (`nodeType == MapNodeType.boss`).
> 2. Le type de nœud n'est pas spécifié/null (`nodeType == null`) **ET** le niveau/floor de la run est supérieur à 0 et divisible par 10 (`level > 0 && level % 10 == 0`).
> 
> *Raison de la correction* : Auparavant, toute rencontre au floor 10 (ou multiple de 10) était tagguée comme Boss, même si le joueur se trouvait sur un nœud de combat standard (`MapNodeType.combat`), appliquant à tort un multiplicateur massif de statistiques ($3.0 \times$ HP / $2.0 \times$ Dégâts). La correction garantit que les modificateurs de boss ne s'appliquent pas aux nœuds de combat classiques, préservant ainsi l'équilibrage de la courbe de difficulté.


| Type | Multiplicateur HP de Base | Multiplicateur Attaque de Base | Nombre |
|:---|:---|:---|:---|
| Normal (level ≤5) | ×1.0 | ×1.0 | 1-2 |
| Normal (level >5) | ×1.0 | ×1.0 | 1-3 |
| Élite | ×1.5 | ×1.5 | 2-3 |
| Boss | ×3.0 | ×2.0 | 1 |

Le **nombre** se lit en **places** depuis la vague 4 : un Rat compte une demie, et depuis la vague 5 un invocateur compte son empreinte, l'alpha et le Nécromancien deux places — plafonds par acte et plateau à [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §4 et §5.
