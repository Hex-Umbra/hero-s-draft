# Le catalogue des mécanismes — ce qu'un ennemi peut savoir faire

> **Rôle** : la liste de tout ce qu'un ennemi pourra faire, et la vague qui le construit. Écrit le 22/11/2026 avec le propriétaire (B46), remis en ordre le 23/11 (B62, B68 à B71) ; il réunit le cadrage, les brainstorms du [27/07](../../possible_upgrades/27-07-2026_nouveaux_ennemis_par_tier_Sonnet5.md) et du [28/07](../../possible_upgrades/28-07-2026_roster_tier1_mecaniques_onhit_Sonnet5.md) — dont le champ `onHitEffect` est remplacé par B1 — et la ROADMAP (P-09, P-14, P-15, P-19, P-44 lot 2). Son pendant est le [catalogue des ennemis](catalogue_ennemis.md) : ici ce qu'un ennemi sait faire, là qui le fait.
>
> **Les règles** : une vague ne construit un mécanisme que si l'un de ses ennemis s'en sert, et c'est sa fiche qui le prend ici ; le propriétaire le teste en jeu sur cet ennemi (B46). Un mécanisme s'ajoute, se retire ou change de vague par une décision du propriétaire. **Ce qui est décrit ici est une intention, non une spec** : la forme exacte se fixe dans la spec de la vague qui le construit.
>
> **« Côté héros »** : le mécanisme existe déjà pour le héros. Une fois la résolution des effets rendue symétrique (B1, vague 3), il ne demande presque rien de plus pour un ennemi.
>
> **La colonne « Vague »** : 3 est le socle (`0.6.3`), 4 le tier 1, 5 le tier 2, 6 le tier 3, 7 la refonte de la difficulté, 8 le tier 4, 9 le tier 5, 10 les boss (`0.7.0`).

---

## 1. Les mécanismes et leur vague

| # | Mécanisme | Ce qu'il fait | Ennemis qui s'en servent | Côté héros | Vague | Décisions |
|:---:|:---|:---|:---|:---:|:---:|:---|
| 1 | **Le langage des intentions** | Une intention est une liste d'effets, celle des cartes ; un effet part d'un lanceur, héros ou ennemi, vers sa cible | tous | ✅ les cartes | **3** | B1, B6, B62 |
| 2 | ~~**Le prix d'un effet**~~ — **retiré par B229** | Ce qu'un effet ajoutait au coût d'un ennemi dans le budget d'un combat. Le budget sorti à la vague 7 (lot 2, C15, C16), la force d'un ennemi vient de l'acte et du nœud : plus aucun prix ne se compte | — | — | **4**, retiré en **7** | B58 (+6), B64, B229 |
| 3 | **La demi-place** | Un ennemi prend une part de place à la composition d'un combat : deux rats pour une place ; le plateau porte six cartes au plus. Le format l'admet toujours, mais plus aucun ennemi ne la porte : le Rat tient une place entière depuis le 08/12 (B225) | — (le Rat jusqu'au 08/12) | — | **4** | B3, B28, B7, B17, B30 |
| 4 | **Plusieurs coups** | Une attaque en N coups, chacun résolu à part ; se lit « 3×2 », l'icône suit le total | Loup des ombres | ✅ `hits` | **5** | B54, B170 |
| 5 | **Poser un statut ou une charge** | Poison, Faiblesse, Vulnérable, Gel, Feu, Foudre, sur le héros | Araignée, slimes de givre, de braise et d'orage ; puis Squelette, Zombie, Harpie, Faucheuse, Sorcière ; Élémentaires, Docteur de la peste, Golem moine | ✅ | **4** | B5, B53, B167 |
| 6 | **Vol de vie** | L'ennemi se soigne d'une part des dégâts qu'il inflige | Corbeau | ✅ statut et rune | **4** | B53 |
| 7 | **Larcin** | L'ennemi vole de l'or au héros | Gobelin | — | **4** | B2, B49, B57 |
| 8 | **Esquive** | Un jet par coup avant le calcul des dégâts ; un coup esquivé ne pose ni charge ni statut ; le Poison et le Feu déjà posés ne s'esquivent pas | Kobold ; plus tard le Cavalier de la mort | — | **4** | B4, B55 |
| 9 | **Les traits** | Des effets permanents qu'un ennemi porte dès l'entrée en combat — l'esquive et la riposte en sont. Un trait se lit par une icône propre, toujours en tête de la ligne des statuts, son pourcentage en vert (B136). Sa chance s'écrit d'un nombre, ou d'une table par rang (`normal`, `elite`, `champion`) lue au rang du porteur : un boss prend le taux d'élite, ses petits celui d'un ennemi ordinaire (B317) ; un invoqué, le rang d'élite de son invocateur, jamais celui de champion | Kobold, slimes élémentaires ; plus tard les boss et les affixes d'élite (P-14) | ~ les passifs | **4** | — |
| 10 | **Se renforcer** | Armure, Puissance, soin de soi | Golem, Gargouille, Orc ; Liche, Golem moine | ✅ | Armure et Puissance existent ; le soin de soi livré par la vague 9, avec la Liche | B68, B168, B279 |
| 11 | **L'invocation** | Un effet qui fait entrer un ennemi du bestiaire, au prix de l'action du tour ; annoncée un tour avant, l'invoqué agit au tour suivant ; un invoqué n'a ni récompense ni effets de mort | Rat alpha, puis Nécromancien | — | **5** | B20, B23 à B27, consigne du cadrage §1.3, §2, B172 à B175, B178 |
| 12 | **L'aura** | Un bonus qui dépend des alliés vivants ; le lien de meute en est un cas : +1 Puissance par rat invoqué vivant pour l'alpha, +1 au rat ; lu par le trait « Meute » 🐾 | Rat alpha et ses rats ; plus tard les soutiens | — | **5** | B22, B24, B29, B176, B177 |
| 13 | **Viser un allié** | Un effet d'ennemi qui vise un autre ennemi : armure, Puissance, soin. Livré par la vague 8, sur sa branche : le soin et la Puissance, la cible par un sélecteur en donnée (`select`, `most_wounded` ou `strongest`), lue à l'annonce ; l'armure à un allié n'est pas construite (fichier de lot, A4) | le Chaman orc, premier soutien | — | **8** | B68, B239 à B241 |
| 14 | **Le perce-armure** | Le coup ignore l'armure, ou la détruit au lieu de toucher les PV. Le Voleur la détruit, jusqu'à N, sans toucher les PV (B169) ; les chevaliers l'ignoreront | Voleur des cryptes, puis Chevalier déchu, Chevalier spectral, Liche | ✅ rune `piercing` | **5** | B169 |
| 15 | **Les phases** | Sous un seuil de PV, l'ennemi change de liste d'intentions | Ogre (la rage) et Gargouille (l'éveil), B185 ; le seuil se voit avant de tomber, B188 ; le Démon enchaîné, à deux seuils, B280 ; les trois boss de la forêt, B297, B300, B305 | — | **6** | P-09 |
| 16 | **Le choix d'intention** | À côté du cycle fixe d'aujourd'hui : un tirage pondéré, ou une intention sous condition (« s'il a moins de deux rats… ») ; une condition ne lit que l'état des ennemis, au tirage, et une intention annoncée ne change plus | Rat alpha (la condition) et Loup des ombres (le tirage), B166 ; au tier 3, le Nécromancien (la condition), B190 ; puis la Mère des araignées, dont la Ponte est sautée dans son cycle si elle a déjà deux petits : `skipUnless`, livré par la vague 10 ([ADR-140](../../../.obsidian_vault/_adr/ADR-140-les-boss.md)) | — | **5** | B68, B70, B166, B171, B293 |
| 17 | **L'ouverture d'un tier** | Fixer l'acte où le tier se débloque, un tier tous les cinq actes : `openingActs`, dans `encounters.json`, depuis la vague 7 ; un tier sans ennemi est sauté au tirage. Les deux ont leurs ennemis : le tier 4 depuis la vague 8, le tier 5 depuis la vague 9 | tout le tier 4, puis le tier 5 | — | **8**, puis **9** | B59, B60, B69, P-15 |
| 18 | **Les dégâts différés** | Une marque posée sur le héros, un statut à elle : un coup unique à la fin de son deuxième tour, que l'Armure absorbe ; survit à qui l'a posée ; le montant en languette, les tours restants en médaillon. Livré par la vague 9 : `apply_status` `mark`, montant figé à la pose, frappé avant la phase ennemie, hors du calcul partagé, symétrique sur un ennemi ([ADR-139](../../../.obsidian_vault/_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)) | Cavalier de la mort | — | **9** | B59, B276, B277 |
| 19 | **Le tier boss** | Une réserve de boss à part, par biome, hors de l'échelle 1 à 5, avec sa propre courbe de force ; trois boss différents sur les trois nœuds de fin d'acte, montrés sur la carte. Livré par la vague 10 : `boss: "<lieu>"` dans la donnée, `MapNode.bossId`, deux exposants dans `encounters.json` ; un lieu sans boss est refusé au chargement ([ADR-140](../../../.obsidian_vault/_adr/ADR-140-les-boss.md)) | Mère des araignées, Roi des slimes, Seigneur cornu | — | **10** | B47, B288, B289, B306 à B309 |
| 20 | **La riposte** | Un trait, comme l'esquive : quand le héros attaque son porteur, celui-ci a une chance de résoudre une liste d'effets sur lui — lui poser un statut ou une charge, ou contre-attaquer. Un jet par coup ; tout coup du héros qui inflige des dégâts, ni Poison ni Feu ; s'ajoute à ce que le porteur pose en attaquant ; un porteur tué par le coup ou un coup esquivé ne la déclenche pas ; un héros gelé en plein tour suit la règle du Gel (B132 à B135, B137) | slimes de givre, de braise et d'orage (10 % au combat, 20 % en élite, 33 % au champion, 1 charge ; 50 % à tout rang jusqu'au 10/12) ; la contre-attaque en dégâts avec son premier ennemi, à désigner | ~ les épines dues au lot Rempart en seraient le cas à 100 % | **4** | B71, B132 à B137 |
| 21 | **L'annonce à deux tours** | Une attaque annoncée deux tours avant, au lieu d'un : un tour d'élan sans frapper, dont la pastille montre déjà le montant, puis le coup. Livré par la vague 9 : `wind_up`, sans effet ni valeur, le montant lu sur le coup suivant (ADR-139) | Bourreau ; le Roi des slimes, l'Écrasement royal | — | **9** | B270, B278, B302 |
| 22 | **La phase au bout de N tours** | Une phase qui se déclenche après un nombre de tours, et non sous un seuil de PV : l'ennemi change de sprite et de liste d'intentions, et revient à pleins PV. Un Gel la retarde d'un tour. Livrée par la vague 10 : `afterTurns` et `becomes`, son compte à rebours par l'effet `countdown` ; refusée sur un boss | la Couvée, qui éclôt | — | **10** | B294 à B296 |
| 23 | **La phase qui agit quand elle commence** | Le passage d'un seuil fait entrer un ennemi, en plus de changer la liste d'intentions. Livrée par la vague 10 : `onEnter`, et `opening`, une intention jouée une fois avant la liste | Roi des slimes, un slime détaché à 75, 50 et 25 % | — | **10** | B300 |
| 24 | **La phase selon les compagnons** | Au passage d'un seuil, la suite dépend des alliés encore vivants. Livrée par la vague 10 : deux phases sœurs au même seuil, `when: has_minion` puis `no_minion` | Mère des araignées : le Festin ou la colère | — | **10** | B297, B298 |
| 25 | **Dévorer un allié** | L'ennemi annonce qu'il va manger un de ses petits : il le retire du combat et regagne les PV qui restaient à celui-ci. S'il n'en reste aucun, il perd son tour. Livré par la vague 10 : l'effet `devour` | Mère des araignées | — | **10** | B297, B298 |
| 26 | **Le coup annulé si l'Armure est brisée** | Un coup annoncé ne part que s'il reste de l'Armure à l'ennemi à la fin du tour du joueur. Livré par la vague 10 : `needs: armor` | Seigneur cornu | — | **10** | B303, B310 |

**La famille d'une valeur** (PV, douce, telle qu'écrite : comment elle suit la difficulté) se lit par type d'effet dans la section `families` de [`assets/data/encounters.json`](../../../assets/data/encounters.json), seule source (vague 7, A17) ; elle n'est copiée nulle part ici.

**Les lignes #19 et #22 à #26 sont livrées par la vague 10**, sur la branche `feat/v0.7.0-boss` ; le préfixe `boss_` qui tenait la place du #19 a disparu avec elle. Ce qu'elles font en combat : [`_rules/02-5-2`](../../../.obsidian_vault/_rules/02-5-2-les-boss.md).

---

## 2. Au catalogue, sans vague avant `0.7.0`

| Mécanisme | Ce qu'il fait | Qui s'en servirait | Où il est noté |
|:---|:---|:---|:---|
| **Les épines, l'étourdissement, les malédictions** | Symétriques héros / ennemis ; une malédiction est une carte posée dans le deck du héros. Les épines sont une riposte (#20) sûre, en dégâts | la Sorcière en serait candidate ; la carte d'épines due au lot Rempart | P-44 lot 2 |
| **Les affixes d'élite** | Une liste d'effets ajoutée aux intentions d'un ennemi tiré en élite | tout ennemi | P-14 — ils réutiliseront les traits (#9) |
| **Les intentions cachées** | En fin de partie, une intention ne se lit plus | tous | P-19 |
| **La fuite** | Un ennemi quitte le combat, avec ce qu'il a volé | le Gobelin, ou une forme plus haute de sa famille | écartée pour le tier 1 (B57) |
| **Les lieux** (biomes, P-12) | Un décor, des fonds de fenêtre et peut-être des ennemis propres à un lieu | — | après `0.7.0` (B69) ; la couture est posée en vague 2 (B66) |

---

## 3. Les ennemis

Tous les ennemis du programme, tier par tier, avec l'état de leur sprite, sont au [catalogue des ennemis](catalogue_ennemis.md). Concepts et premières valeurs : [27/07](../../possible_upgrades/27-07-2026_nouveaux_ennemis_par_tier_Sonnet5.md), [28/07](../../possible_upgrades/28-07-2026_roster_tier1_mecaniques_onhit_Sonnet5.md). Ce sont des propositions : un ennemi s'écrit dans le langage de B1, et ses valeurs sont au propriétaire.
