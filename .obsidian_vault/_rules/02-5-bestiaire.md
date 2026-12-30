### 2.5. Bestiaire

**86 ennemis** — 60 ordinaires, dix-neuf boss et sept `summonedOnly` (la Couvée, les trois os du Roi exhumé, les trois têtes du Cerbère) — re-comptés le 2026-12-30 (`ls assets/data/enemies/*/enemy.json | wc -l`). Un dossier chacun, `assets/data/enemies/<id>/` : `enemy.json`, `sprite.png` et `sprite_shadow.png`, l'ombre à part, sur la grille fine ×1 ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)). Un ennemi à phases peut porter d'autres sprites et leurs ombres, au nom libre (`sprite_eveil.png`) ; un boss, `head.png`, sa tête sur la carte ; un ennemi dont une pièce balance, `sprite_swing.png` (la pièce) et `sprite_still.png` (le corps sans elle), l'un jamais sans l'autre ; un ennemi à pièces de décor, leurs images ([`_patterns/05-15`](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md)) ; un ennemi à `byHeroClass`, celles de chaque classe au lieu des siennes ([ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)).

Ce que chaque clé fait en combat : [`_rules/02-5-1`](02-5-1-mecanismes-des-ennemis.md) ; les boss : [`_rules/02-5-2`](02-5-2-les-boss.md), [`_rules/02-5-3`](02-5-3-les-mecanismes-des-boss-du-cimetiere.md), [`_rules/02-5-4`](02-5-4-les-mecanismes-des-boss-du-donjon.md), [`_rules/02-5-5`](02-5-5-les-mecanismes-des-boss-des-enfers.md) et [`_rules/02-5-6`](02-5-6-les-mecanismes-des-boss-des-abysses.md). **Les neuf ennemis du Vide**, tables comprises : [`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md). D'où vient chaque tier : [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) (1), [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md) (2), [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) (3), [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md) (4), [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md) (5) ; les boss de la Forêt, [ADR-140](../_adr/ADR-140-les-boss.md), ceux du Donjon, [ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md), ceux du Cimetière, [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md), ceux des Enfers, [ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md), ceux des Abysses, [ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md). Un fichier d'ennemi ne porte ni `xp` ni `gold`, que le chargement refuse ; ses PV et ses dégâts écrits, ceux de la table, sont ceux d'un ennemi à m = 1 ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md)).

| ID | Nom | PV | Dégâts | Tier | Crit | Place | Intentions (le cycle, sauf mention) | Traits |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---|:---|
| `rat` | Rat | 12 | 3 | 1 | 5 % | 1 | [damage 3 → hero] | — |
| `slime` | Slime | 23 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | — |
| `slime_givre` | Slime de givre | 23 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `freeze` 2 → hero] | riposte 10/20/33 % : 1 Gel |
| `slime_braise` | Slime de braise | 23 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `burn` 1 → hero] | riposte 10/20/33 % : 1 Feu |
| `slime_orage` | Slime d'orage | 23 | 4 | 1 | 5 % | 1 | [damage 4 → hero, apply_status `shock` 1 → hero] | riposte 10/20/33 % : 1 Foudre |
| `araignee_venimeuse` | Araignée venimeuse | 24 | 2 | 1 | 5 % | 1 | [damage 2 → hero, apply_status `poison` 1 pour 3 tours → hero] (B139) | — |
| `corbeau_charognard` | Corbeau charognard | 24 | 4 | 1 | 5 % | 1 | [damage 4 → hero, lifesteal 50 % → self] | — |
| `kobold_eclaireur` | Kobold éclaireur | 21 | 4 | 1 | 5 % | 1 | [damage 4 → hero] | esquive 20 % |
| `gobelin` | Gobelin | 42 | 5 | 1 | 10 % | 1 | [damage 5 → hero, **steal_gold 5 → hero**] | — |
| `main_rampante` | Main rampante | 24 | 3 | 1 | 5 % | 1 | [damage 3 → hero, apply_status `weakness` 1 pour 1 tour → hero], [damage 4 → hero] | — |
| `ame_errante` | Âme errante | 20 | 3 | 1 | 5 % | 1 | [damage 3, **pierce 100** → hero] | — |
| `crane_mordeur` | Crâne mordeur | 20 | 2 | 1 | 5 % | 1 | [damage 2, **hits 2** → hero] | — |
| `coffre_mimique` | Coffre mimique | 26 | 8 | 1 | 5 % | 1 | [**wind_up → self**] « Gueule ouverte », [damage 8 → hero] « Morsure » | — |
| `forcat` | Forçat | 24 | 6 | 1 | 5 % | 1 | [damage 6 → hero] « Coup de chaîne », [apply_status `might` 2 pour 99 tours → self] « Rage » | — |
| `diablotin` | Diablotin | 22 | 4 | 1 | 5 % | 1 | **sous condition** : [apply_status `might` 1 pour 99 tours → **ally**, `strongest`] « Encouragement » si `has_target`, sinon [damage 4 → hero] « Griffe » | — |
| `damne` | Damné | 28 | 3 | 1 | 5 % | 1 | [damage 3 → hero] « Étreinte » | riposte 20/30/40 % : 1 Faiblesse pour 1 tour |
| `rat_alpha` | Rat alpha | 24 | 6 | 2 | 10 % | 1 (empreinte 3) | **sous condition** : [summon `rat` 1, 2 au plus → self] si `can_summon`, sinon [damage 6 → hero] « Morsure » | **meute** (`pack` 1) |
| `squelette` | Squelette | 22 | 8 | 2 | 10 % | 1 | [damage 8 → hero, apply_status `weakness` 1 pour 1 tour → hero], [damage 10 → hero] — cycle de deux, **repris en vague 5** (sprite neuf, sa Faiblesse) ; « squelettes » · *skeletons* (vague 6) | — |
| `zombie_enrage` | Zombie enragé | 26 | 5 | 2 | 10 % | 1 | [damage 5 → hero, apply_status `poison` 2 pour 3 tours → hero], [damage 7 → hero, `poison` 1 pour 3 tours → hero] | — |
| `loup_ombres` | Loup des ombres | 18 | 6 | 2 | 20 % | 1 | **tirage** : [damage 3, **hits 2** → hero] « Morsures », poids 2 ; [damage 9 → hero] « Croc », poids 1 | — |
| `voleur_cryptes` | Voleur des cryptes | 20 | 6 | 2 | 10 % | 1 | [**break_armor 8** → hero], [damage 6 → hero] | — |
| `golem_argile` | Golem d'argile | 30 | 12 | 2 | 10 % | 1 | [armor 10 → self], [damage 12 → hero] | — |
| `harpie` | Harpie | 20 | 6 | 2 | 10 % | 1 | [damage 6 → hero, apply_status `vulnerable` 1 pour 2 tours → hero], [damage 7 → hero] | — |
| `archer` | Archer | 22 | 7 | 2 | 10 % | 1 | [apply_status **`mark` 8 pour 2 tours** → hero] « Viser », [damage 7 → hero] « Flèche » | — |
| `chien_enfers` | Chien des enfers | 22 | 5 | 2 | 10 % | 1 | [damage 3, **hits 2** → hero] « Morsures », [damage 5, `burn` 1 → hero] « Morsure ardente » | — |
| `fondeur` | Fondeur | 26 | 8 | 2 | 10 % | 1 | [**break_armor 10** → hero] « Fonte », [damage 8 → hero] « Coulée » | — |
| `orc` | Orc Furieux | 50 | 8 | 3 | 15 % | 1 | [damage 8 → hero], [apply_status `might` 2 pour 99 tours → self], [damage 12 → hero] — cycle de trois ; sprite réexporté en vague 6 (canevas 318 × 346) | — |
| `squelette_faucheuse` | Squelette faucheuse | 34 | 10 | 3 | 15 % | 1 | [damage 10 → hero, apply_status `weakness` 1 pour 2 tours → hero], [damage 14 → hero] | — |
| `necromancien_novice` | Nécromancien novice | 26 | 7 | 3 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `squelette` 1, **1 au plus** → self] si `can_summon`, sinon [damage 7 → hero] « Trait d'ombre » | — |
| `chevalier_dechu` | Chevalier déchu | 40 | 9 | 3 | 15 % | 1 | [damage 9 → hero], [armor 12 → self], [damage 11, **pierce 100** → hero] | — |
| `sorciere_marais` | Sorcière des marais | 28 | 6 | 3 | 10 % | 1 | [damage 6 → hero, apply_status `poison` 3 pour 3 tours → hero], [damage 6 → hero, apply_status `freeze` 2 → hero] | — |
| `ogre_bourrin` | Ogre bourrin | 60 | 10 | 3 | 15 % | 1 | [damage 10], [damage 10], [damage 16] → hero ; **phase sous 50 %** 💢 « la rage » : [damage 13] « Massue », [damage 20] « Frappe énorme » | — |
| `gargouille_animee` | Gargouille animée | 44 | 9 | 3 | 10 % | 1 | [armor 12 → self], [damage 9 → hero] ; **phase sous 50 %** 👁️ « l'éveil », `sprite_eveil.png` : [damage 6, hits 2 → hero] « Griffes » | — |
| `tourmenteur` | Tourmenteur | 38 | 9 | 3 | 15 % | 1 | [damage 3, **hits 3** → hero] « Fouet », [damage 9, `vulnerable` 1 pour 2 tours → hero] « Supplice » | — |
| `elementaire_feu` | Élémentaire de feu | 56 | 12 | 4 | 10 % | 1 | [damage 12 → hero, apply_status `burn` 2 → hero], [damage 16 → hero, `burn` 2 → hero] | — |
| `elementaire_givre` | Élémentaire de givre | 70 | 10 | 4 | 10 % | 1 | [damage 10 → hero, apply_status `freeze` 5 → hero], [damage 14 → hero, `freeze` 5 → hero] | — |
| `elementaire_foudre` | Élémentaire de foudre | 48 | 10 | 4 | 15 % | 1 | [damage 14 → hero, apply_status `shock` 4 → hero], [damage 10 → hero, `shock` 4 → hero] | — |
| `chevalier_spectral` | Chevalier spectral | 60 | 12 | 4 | 15 % | 1 | [damage 12, **pierce 100** → hero], [damage 16, **pierce 100** → hero] | — |
| `chaman_orc` | Chaman orc | 42 | 9 | 4 | 10 % | 1 | **sous condition** : [**heal 12 → ally**, `most_wounded`, `minLost` 25] si `has_target`, sinon [apply_status `might` 2 pour 99 tours → **ally**, `strongest`] si `has_target`, sinon [damage 9 → hero] « Coup de bâton » | — |
| `docteur_peste` | Docteur de la peste | 46 | 10 | 4 | 10 % | 1 | [damage 10 → hero, apply_status `vulnerable` 1 pour 2 tours → hero, `weakness` 1 pour 2 tours → hero] (**trois effets**), [damage 13 → hero] | — |
| `geolier` | Geôlier | 40 | 10 | 4 | 10 % | 1 (empreinte 2) | **sous condition** : [summon `forcat` 1, **1 au plus** → self] « Lever d'écrou » si `can_summon`, sinon [damage 10 → hero] « Coup de clé » | — |
| `ange_dechu` | Ange déchu | 56 | 12 | 4 | 15 % | 1 | [apply_status **`mark` 12 pour 2 tours** → hero] « Condamnation », [armor 12 → self] « Ailes closes », [damage 12, **pierce 100** → hero] « Lance » | — |
| `liche_mineure` | Liche mineure | 62 | 16 | 5 | 10 % | 1 | [armor 16 → self], [damage 22 → hero], [**heal 12 → self**], [damage 16, **pierce 100** → hero] | — |
| `bourreau` | Bourreau | 100 | 30 | 5 | 10 % | 1 | [**wind_up → self**] « Hache levée », [damage 30 → hero] | — |
| `cavalier_mort` | Cavalier de la mort | 60 | 15 | 5 | 15 % | 1 | [apply_status **`mark` 18 pour 2 tours** → hero], [damage 15 → hero] | esquive 15 % |
| `golem_moine` | Golem moine | 66 | 14 | 5 | 10 % | 1 | [damage 14, `burn` 2 → hero], [damage 14, `freeze` 6 → hero], [damage 14, `shock` 5 → hero], [armor 16 → self] | — |
| `demon_enchaine` | Démon enchaîné | 72 | 10 | 5 | 15 % | 1 | [damage 10 → hero] ; **phase sous 67 %** ⛓️ « il se relève », `sprite_debout.png` : [damage 15] « Coup de cornes » ; **phase sous 34 %** 💥 « il se déchaîne », `sprite_dechaine.png` : [damage 11, hits 2] « Griffes », [damage 24] « Ruée » | — |
| `couvee` | Couvée | 10 | 0 | 1, **invoquée seulement** | 0 | 1 | [**countdown → self**] ; `sprite_4.png` sous 67 %, `sprite_3.png` sous 34 % ; **éclôt après 2 tours** en `araignee_venimeuse`, 48 PV, attaque 6, × 100 / 80 / 60 % | — |
| `mere_araignees` | Mère des araignées | 120 | 6 | **boss** (forêt) | 0 | 1 | [summon `couvee` 1, 2 au plus → self] « Ponte », **sautée** si elle ne peut rien, [damage 6, `weakness` 1 pour 1 tour → hero] « Toile », [damage 12, `poison` 1 pour 3 tours → hero] « Morsure venimeuse » ; **sous 50 %, deux phases sœurs** : 🍖 « la faim », [**devour → ally**, `strongest`] « Festin » ; 💢 « la colère », [damage 24, `poison` 1 pour 3 tours → hero] « Morsure furieuse » ; puis le même cycle | — |
| `roi_slimes` | Roi des slimes | 100 | 10 | **boss** (forêt) | 0 | 1 | [damage 10, `shock` 1 → hero] « Orage », [damage 10, `freeze` 2 → hero] « Givre », [damage 10, `burn` 1 → hero] « Braise » ; **sous 75 %** 💧 entre un `slime_orage` (14 PV, attaque 6), plus d'Orage ; **sous 50 %** 💧 un `slime_givre` (14, 5), la Braise seule ; **sous 25 %** 👑 un `slime_braise` (14, 5), puis [wind_up → self], [damage 26 → hero] « Écrasement royal » | — |
| `seigneur_cornu` | Seigneur cornu | 110 | 10 | **boss** (forêt) | 0 | 1 | [damage 4, hits 3 → hero] « Griffes », [armor 24 → self] « Écorce », [damage 28 → hero, **needs armor**] « Ramure » ; **sous 50 %** 🌲 « l'éveil de la forêt » : [damage 10 → hero, armor 24 → self] « Écorce », [damage 28 → hero, **needs armor**] « Ramure » | — |
| `fossoyeur` | Fossoyeur | 65 | 4 | **boss** (cimetière) | 0 | 1 | [damage 4, **bury 1, 3 au plus** → hero] « Pelletée », [damage 14 → hero] « Coup de pelle » ; **sous 50 %** ⚰️ « la fosse ouverte », `keepStep` : la Pelletée, puis [damage 14, **perBuried 5** → hero] | **déterrement** 12 |
| `sonneur_glas` | Sonneur de glas | 60 | 5 | **boss** (cimetière) | 0 | 1 | [damage 2, hits 2 → hero] « Clochettes », [damage 5 → hero] « Bourdon » ; **sous 50 %** 🔔 « le glas pressé », `keepStep` : les mêmes coups | **glas** toutes les 10 cartes, puis 8 : [damage 18 → hero] |
| `roi_exhume` | Roi exhumé | 42 | 6 | **boss** (cimetière) | 0 | 1 | [damage 14 → hero] « Taille », [damage 6, pierce 100 → hero] « Estoc » ; **tombe** en trois os, se relève après 2 tours à 50 % de ses PV | — |
| `bete_cage` | Bête en cage | 50 | 4 | **boss** (donjon) | 0 | 1 | [apply_status `might` 3, **fixed** → self, **shelter**] « Barreaux », [damage 4 → hero] « Charge » deux fois ; **sous 75 %** 🌕 Charge 6 ; **sous 50 %** ⛓️ plus de Barreaux, [damage 6, hits 2] ; **sous 25 %** 🐺 [damage 6, hits 3] ; toutes `keepStep` | — |
| `hobgobelin_pillard` | Hobgobelin pillard | 55 | 6 | **boss** (donjon) | 0 | 1 | [damage 6, **perCoin 50**, steal_gold 10 → hero] « Larcin » ; **sous 50 %** 💰 **cutsIntent** : [damage 6, **perCoin 100** → hero, **burst_sack**] « Lancer du sac », puis Larcin [damage 6, steal_gold 20] deux fois, Lancer | **sac** |
| `gardien_gouffre` | Gardien du gouffre | 50 | 3 | **boss** (donjon) | 0 | 1 | [damage 4 → hero] « Griffe », [damage 3, `burn` 1, **fixed** → hero] « Fouet de flammes » ; **sous 75, 50 et 25 %** 🔥, `keepStep` : le même cycle, `burn` 1, 2, 3 | riposte 100 % : 1, 2, 3, 4 Feu selon la phase |
| `cerbere` | Cerbère | 44, ses têtes | — | **boss** (enfers) | 0 | 1 | aucune : **trois têtes** à sa place ; chacune perdue donne 2 Puissance à celles qui restent | — |
| `cerbere_mordeuse` | Mordeuse | 24 | 4 | —, **tête** | 0 | 1 | [damage 4 → hero] « Morsure », [damage 8 → hero] « Mâchoires » | — |
| `cerbere_veilleuse` | Veilleuse | 10 | 4 | —, **tête** | 0 | 1 | [damage 4 → hero] « Morsure », [armor 3 → **allies**] « Veille », sautée si elle est seule | — |
| `cerbere_hurleuse` | Hurleuse | 10 | 4 | —, **tête** | 0 | 1 | [apply_status `might` 2 pour 99 tours, **fixed** → **allies**] « Hurlement », sautée si elle est seule, [damage 4 → hero] « Morsure » | — |
| `juge_damnes` | Juge des damnés | 40 | 5 | **boss** (enfers) | 0 | 1 | [damage 6 → hero, **forbids** attack] « Maillet », [damage 5, **perFault 2** → hero, **forbids** skill, **innocent**] « Sentence » ; **sous 50 %** ⚖️ « la main lourde », `keepStep` : `perFault` 4 | — |
| `marchand_ames` | Marchand d'âmes | 54 | 5 | **boss** (enfers) | 0 | 1 | [damage 5, **perContract** → hero, **offers**] « Coup de plume », [damage 8 → hero] « Recouvrement » ; **sous 50 %** 💰 « la braderie », `keepStep` : les deux tendent un Contrat | **Contrats**, dette 4 |
| `meduse_luisante` | Méduse luisante | 22 | 4 | 1 | 5 % | 1 | **sous condition** : [heal 5 → ally, `most_wounded`] « Lueur » si `has_target`, sinon [damage 4 → hero] « Piqûre » | — |
| `etoile_tombee` | Étoile tombée | 24 | 4 | 1 | 5 % | 1 | [damage 4 → hero] « Éclat » | riposte 15/25/35 % : 1 Vulnérable, 2 tours |
| `oeil_errant` | Œil errant | 22 | 5 | 2 | 10 % | 1 | [damage 5, `vulnerable` 1 pour 2 tours → hero] « Regard », [damage 7, pierce 100 → hero] « Rayon » | — |
| `tentacule` | Tentacule | 26 | 7 | 2 | 10 % | 1 | [damage 7, lifesteal 50 % → hero] « Étreinte » | — |
| `cultiste` | Cultiste | 42 | 6 | 3 | 15 % | 1 | [damage 6 → hero] « Dague » ; **sous 50 %** 🎭 « la révélation », `sprite_revele.png` : [damage 14] « Révélation » | — |
| `murene_etoiles` | Murène d'étoiles | 36 | 18 | 3 | 15 % | 1 | [wind_up → self] « Plongée », [damage 18 → hero] « Morsure » | esquive 15 % |
| `stele_eveillee` | Stèle éveillée | 40 | 13 | 3 | 15 % | 1 | [armor 8 → **allies**] « Runes », sautée si elle est seule, [damage 13 → hero] « Chute » | — |
| `roue_yeux` | Roue d'yeux | 54 | 14 | 4 | 15 % | 1 | [damage 4, hits 3 → hero] « Rayons », [damage 14, `weakness` 1 pour 2 tours → hero] « Éclat » | — |
| `reflet` | Reflet | 48 | 4 | **boss** (abysses) | 0 | 1 | [**reflect** → hero] ; `share` 75, puis 100 et 125 **sous 67 et 34 %** ✨ | **miroir** : 2, 3, 3 cartes ; coup 4, Armure 2, Puissance 1 |
| `tentatrice` | Tentatrice | 44 | 3 | **boss** (abysses) | 0 | 1 | [damage 3, **steal_card** → hero] « Baiser », [**betray 3** → hero] « Trahison » ; mêmes paliers 💋, `keepStep` | **vol** : coup 3, Armure 2, Puissance 1 ; **Séduction** 10 % par charge |
| `passeur` | Passeur | 50 | 5 | **boss** (abysses) | 0 | 1 | [damage 5 → hero] « Rame » ; mêmes paliers 🌊 | **traversée** : 4, 3, 3 tours ; obole 1 ; [damage 22] « L'autre rive » |
| `roi_crane`, `roi_cotes`, `roi_epee` | Crâne, Côtes, Épée | 8 | 0 | —, **invoqués seulement** | 0 | 1 | aucune : les os du Roi ; le crâne brisé, il se relève à 25 % ; les côtes lui rendent 4 d'Armure ; l'épée brisée, ses coups à 50 % | — |

Les familles et leur signature (B2, B131, B165) — au tier 1 : le Rat la meute (seul ici : il ne vient plus en paire depuis B225), les slimes les charges, l'Araignée le Poison, le Gobelin le larcin, le Corbeau le vol de vie, le Kobold l'esquive, et au Cimetière (M38) la Main la Faiblesse, l'Âme ignorer l'armure, le Crâne plusieurs coups ; au tier 2 : le Rat alpha la meute, le Squelette la Faiblesse, le Zombie la contagion (du Poison à chaque coup), le Loup la curée (plusieurs coups), le Voleur briser l'armure, le Golem l'Armure, la Harpie le Vulnérable ; au tier 3 (B186) : l'Orc la Puissance, la Faucheuse la Faiblesse (un ennemi à part qui croise le Squelette, B187), le Nécromancien relever les morts, le Chevalier ignorer l'armure, la Sorcière les maléfices alternés, l'Ogre la rage, la Gargouille la forme de tier 3 du Golem ; au tier 4 (B238) : les trois Élémentaires une charge chacun, à forte dose, le Chevalier spectral ignorer l'armure, le Chaman le soutien, le Docteur les maléfices groupés ; au tier 5 (B274) : la Liche le soin de soi, le Bourreau le coup annoncé deux tours avant, le Cavalier la marque, le Golem moine l'Armure (la famille du Golem d'argile), le Démon les chaînes qui cèdent ; les boss (B289, M40) : la Mère l'éclosion, le Roi des slimes la division, le Seigneur l'écorce, le Fossoyeur l'enterrement, le Sonneur le glas, le Roi exhumé la chute ; aux Enfers (M74, M75) : le Diablotin l'encouragement, le Damné la Faiblesse en riposte, le Chien la morsure ardente, le Fondeur l'Armure brisée, le Tourmenteur le Vulnérable, l'Ange la condamnation, le Cerbère les têtes, le Juge la loi, le Marchand les Contrats ; aux Abysses (M93, M95) : la Méduse le soin, l'Étoile le Vulnérable en riposte, l'Œil le regard qui perce, le Tentacule le vol de vie, le Cultiste le masque, la Murène la plongée, la Stèle les runes, la Roue les rayons, le Reflet le miroir, la Tentatrice le vol, le Passeur la rive. L'XP et l'or ne se lisent plus dans le fichier d'un ennemi : **B130** a cédé à B211 (vague 7, lot 1), puis à **B232** (lot 2) — la récompense de l'acte, partagée au prorata du m ([`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §12). Le Rat et, depuis la vague 6, le Squelette portent `name_plural_fr` et `name_plural_en`, que lit la règle de la fiche de leur invocateur.

> [!IMPORTANT]
> **La force d'un ennemi vient du niveau de l'acte, du tier tiré et de l'acte**
> ([ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)). Son **m** est leur moyenne, × son nœud, × le
> poids du champion ; ses PV et sa Puissance de frappe sont ceux de son fichier × m, ses effets suivent m,
> √m (le Poison et le Feu, B227) ou k. **Un ennemi dont le tier est sous le plancher de l'acte revient
> promu** : PV et attaque en hausse, la marque du tier gagné. Le niveau, les tiers, les places et la
> récompense : [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md).

> [!IMPORTANT]
> **Un ennemi ordinaire nomme ses biomes** ([ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)) :
> `"locations": ["forest"]` dans `enemy.json`, une liste non vide de lieux qui existent, exigée au
> chargement ; refusée sur un boss, dont le lieu est `boss`, et sur un ennemi `summonedOnly`.
>
> | Lieu | Ordinaires, par tier 1 à 5 (comptés le 2026-12-28) | Les siens |
> |:---|:---|:---|
> | La Forêt | 19 : 7, 5, 3, 2, 2 | tous les autres |
> | Le Cimetière | 15 : 5, 3, 3, 2, 2 | Main rampante, Âme errante, Crâne mordeur, Corbeau, Squelette, Zombie, Faucheuse, Nécromancien, Chevalier spectral, Docteur, Cavalier |
> | Le Donjon | 14 : 4, 3, 3, 2, 2 | Coffre mimique, Forçat, Kobold, Archer, Orc, Chaman orc, Geôlier |
> | Les Enfers | 12 : 3, 2, 3, 2, 2 | Diablotin, Damné, Chien des enfers, Fondeur, Tourmenteur, Ange déchu, Démon enchaîné |
> | Les Abysses | 12 : 2, 2, 3, 3, 2 | Méduse luisante, Étoile tombée, Œil errant, Tentacule, Cultiste, Murène d'étoiles, Stèle éveillée, Roue d'yeux, Élémentaire de givre |
> | Le Vide, hors de la boucle | 5 : 1, 1, 1, 1, 1 | ses cinq ombres, à tous les tiers |
> | Partagés (M37, M52, M73, M92) | comptés dans chacun | Rat (Forêt, Cimetière) ; Voleur des cryptes, Gargouille animée (Forêt, Cimetière, Donjon) ; Gobelin, Golem d'argile (Forêt, Donjon) ; Golem moine (Forêt, Donjon, Abysses) ; Slime de braise, Ogre bourrin, Élémentaire de feu (Forêt, Enfers) ; Chevalier déchu (Donjon, Enfers) ; Bourreau (Forêt, Donjon, Enfers) ; Élémentaire de foudre (Forêt, Abysses) ; Liche mineure (Cimetière, Abysses) |

> [!IMPORTANT]
> **Un combat de boss, un ennemi boss : deux faits distincts** (vague 10, [ADR-140](../_adr/ADR-140-les-boss.md)).
> Le **combat** est de boss si son nœud l'est, ou, sans type de nœud, si le niveau de la run est un multiple
> de 10 : il ouvre sur un boss du lieu, joue la musique de boss et paie la récompense du nœud. L'**ennemi**
> est un boss si son fichier porte `boss` : lui seul gèle à 6 points et tient la barre du haut. Ses petits
> sont des ennemis ordinaires.

Le **nombre** se lit en **places** : un entier tiré entre 1 + ⌊(acte − 1) / 3⌋ et 1 + ⌊(acte − 1) / 2⌋, l'élite comme le combat ; un nœud de boss ouvre sur son seul boss ; un Rat compte une place entière (B225), un invocateur son empreinte, trois places pour l'alpha, deux pour le Nécromancien et le Geôlier — [`_rules/02-6`](02-6-equilibrage-hybride-budget-de-menace-et-reser.md) §8 et §13.
