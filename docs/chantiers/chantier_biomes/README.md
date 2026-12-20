# Chantier — les biomes et la finale, de `0.7.1` à `0.7.7`, vague par vague

> **Statut** : chantier ouvert le 18/12/2026, sur le [cadrage des biomes et de la finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). Sept vagues, la première close le 19/12 (`0.7.1`). Déroulé, numérotation (§1) et retouches de méthode (§6.3) validés par le propriétaire le 18/12.
>
> **Ce répertoire fait foi pour le déroulé** : l'ordre des vagues, ce que chacune livre, sa version, sa porte d'ouverture, son état. **Les décisions de conception n'y sont pas** : leur source est le cadrage, §3 (M1 à M49) et §4 (A1 à A13). Ce répertoire les cite par leur numéro, sans les recopier. En cas d'écart, le cadrage a raison sur le *quoi*, ce répertoire sur le *comment* et le *quand*.
>
> **Il livre trois lignes de [`ROADMAP.md`](../../ROADMAP.md)** : P-12 (les biomes), P-10 (la finale) et P-11 (l'historique des runs).

| Fichier | Ce qu'il tient |
|:---|:---|
| Ce `README.md` | Les vagues, leur ordre, leurs portes, les états transitoires, le journal, l'art à produire, la méthode, le prompt de lancement |
| `spec/` | Les fichiers de lot, un par vague, écrits par la vague : `vague_<n>_<sujet>_<poids>_spec.md`. Le dossier naît avec le premier |
| [`vague_1_moteur.md`](vague_1_moteur.md) · [`vague_2_cimetiere.md`](vague_2_cimetiere.md) · [`vague_3_donjon.md`](vague_3_donjon.md) · [`vague_4_enfers.md`](vague_4_enfers.md) · [`vague_5_abysses.md`](vague_5_abysses.md) · [`vague_6_finale.md`](vague_6_finale.md) · [`vague_7_historique.md`](vague_7_historique.md) | Une fiche par vague : ce qu'elle livre, ses prérequis, ce que son fichier de lot doit fixer, ses pièges |

---

## 0. Pour la session qui ouvre ce répertoire

**Tu es l'orchestrateur d'une vague. Une session, une vague, un orchestrateur.**

1. Lis `CLAUDE.md`, ce fichier en entier, le cadrage en entier, puis la fiche de ta vague.
2. **Trouve ta vague.** Cherche une branche de ce chantier non fusionnée : `git branch -a --no-merged main`, comparé aux noms de branche du §1. S'il y en a une, c'est une reprise ou une correction. Sinon, ta vague est la première ligne du journal (§4) à l'état « à faire ».
3. **Vérifie sa porte d'ouverture** (§1, et la section « Prérequis » de sa fiche). **Un prérequis manquant arrête la session avant la branche** : dis lequel, n'écris rien.
4. Déroule le cycle du §6, arrête-toi à la relecture du propriétaire, puis à la porte de sortie.
5. **Suivi en direct** : rapporte chaque étape au mod `suivi-vagues`, comme le dit le [README du bestiaire](../chantier_bestiaire/README.md), §0, point 5.

**Ce répertoire doit être dans `main` avant qu'une vague ne s'ouvre** : la porte d'entrée part de `main`, et le prompt ci-dessous le lit de là.

**Le prompt qui lance une vague**, le même pour toutes, à coller dans une session neuve :

````
Tu travailles dans le dépôt Hero's Draft (Flutter, Flame, Riverpod, 100 % data-driven). Lis `CLAUDE.md` d'abord, puis `docs/chantiers/chantier_biomes/README.md` en entier : ce répertoire fait foi pour le déroulé du chantier des biomes, le cadrage qu'il cite pour ses décisions. Tu es l'orchestrateur d'une vague : trouve laquelle comme son §0 le dit, vérifie sa porte d'ouverture, puis déroule le cycle de son §6 en orchestrant des sous-agents — la délégation est demandée, y compris par un workflow si tu en as l'outil. Arrête-toi à la relecture du propriétaire, puis à la porte de sortie. Réponds et écris en français.
````

Pour une session de correction, prends le prompt du [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3.10, en remplaçant le chemin qu'il cite par celui de ce `README.md`.

---

## 1. Les vagues et les versions

| Vague | Version | Ce qu'elle livre | Ce que le joueur voit | Branche | Fiche |
|:---:|:---|:---|:---|:---|:---|
| **1** | **`0.7.1`** | **Le moteur**, sur la seule Forêt, sans art | Le même lieu, mais une difficulté neuve : le rang des ennemis monte dès l'acte 2, et l'élite est toujours d'un rang au-dessus | `feat/v0.7.1-moteur-des-biomes` | [vague 1](vague_1_moteur.md) |
| **2** | **`0.7.2`** | **Le Cimetière** | L'acte 2 se joue dans un cimetière, avec ses créatures et ses trois boss | `feat/v0.7.2-cimetiere` | [vague 2](vague_2_cimetiere.md) |
| **3** | **`0.7.3`** | **Le Donjon** | L'acte 3 descend dans un donjon, avec ses créatures et ses trois boss | `feat/v0.7.3-donjon` | [vague 3](vague_3_donjon.md) |
| **4** | **`0.7.4`** | **Les Enfers** | L'acte 4 change de monde | `feat/v0.7.4-enfers` | [vague 4](vague_4_enfers.md) |
| **5** | **`0.7.5`** | **Les Abysses** | Une boucle complète : cinq actes, cinq lieux | `feat/v0.7.5-abysses` | [vague 5](vague_5_abysses.md) |
| **6** | **`0.7.6`** | **La finale** : le portail, le Vide, le boss final, l'écran des scores | Une run peut se gagner, pour la première fois | `feat/v0.7.6-finale` | [vague 6](vague_6_finale.md) |
| **7** | **`0.7.7`** | **L'historique des runs** | Toutes ses runs terminées, depuis l'accueil | `feat/v0.7.7-historique-des-runs` | [vague 7](vague_7_historique.md) |

**La numérotation, règle du propriétaire (18/12, [ADR-142](../../../.obsidian_vault/_adr/ADR-142-dix-retouches-et-des-versions-sans-trou.md))** : **une vague, une version, et aucun numéro ne se saute jamais.** Depuis la `0.7.0` d'aujourd'hui, les sept vagues prennent donc `0.7.1` à `0.7.7`, la finale comprise.

Si un autre chantier publie entre deux vagues (P-57, la face de carte, attend aussi sa version), il prend le numéro suivant, et toutes les vagues restantes glissent d'un cran. Le numéro se fixe donc à l'ouverture de la vague, avec le nom de sa branche ; cette table et le journal le suivent.

### La porte d'ouverture de chaque vague

Toutes partagent la porte d'entrée de l'orchestration, §3.1, avec une différence : elle se lit sur **la dernière version publiée**, pas forcément celle de la vague précédente. La vague précédente est fusionnée, la dernière version est taguée sur `main`, la CI et la release sont vertes. Chaque vague y ajoute la sienne :

| Vague | Ce qui doit être prêt |
|:---:|:---|
| **1** | Rien d'autre : ni art, ni cadrage. Close le 19/12 |
| **2 à 5** | **Tout l'art du biome** (le décor, les sprites de ses créatures nouvelles et de ses trois boss) et **le cadrage de ses trois boss** (M5) ; la répartition de ses créatures, décidée par le propriétaire (O7) |
| **6** | **Tout l'art du Vide** (le décor, les cinq créatures, le boss final), le cadrage du boss final (M7) et celui des cinq créatures (M8) ; les questions O2 et O3 répondues sur maquettes |
| **7** | La vague 6 livrée : l'historique garde ce que l'écran des scores montre (A13) |

---

## 2. Pourquoi cet ordre

- **Le moteur d'abord, seul, sans art.** Il change la difficulté de tout le jeu : le propriétaire le teste sur des ennemis qu'il connaît, dans le lieu qu'il connaît. Chaque vague de biome ne fait ensuite que remplir une place (A9). Et il se code pendant que l'art des biomes se produit.
- **Le Cimetière et le Donjon ensuite** : leurs décors de combat existaient à l'ouverture du chantier (celui du Cimetière a été refait le 19/12), et une bonne part des créatures qui leur conviennent aussi (leurs fiches).
- **Les Enfers et les Abysses après** : tout y est à produire, décor compris.
- **La finale après les biomes** : la boucle qu'elle conclut n'est complète qu'avec ses cinq lieux. **Elle peut passer avant les Enfers et les Abysses** si le propriétaire veut une fin plus tôt, la Forêt tenant leurs places (A9, cadrage §7). Échanger l'ordre revient à échanger les lignes du §1 et du §4.
- **L'historique en dernier**, parce qu'il archive ce que l'écran des scores affiche. S'il reste petit, il se fond dans la vague 6 : cela se décide à l'ouverture de celle-ci.

---

## 3. Les états transitoires

| Frontière | État transitoire | Réglé par |
|:---|:---|:---|
| `0.7.0` → `0.7.1` | La force d'un ennemi change de formule (M22) pour tout le jeu. Le début de run durcit : à l'acte 2, ×1,67 à ×2 au lieu de ×1,2 | Voulu ; le propriétaire calibre en jeu, avec le journal de run (cadrage §3.3) |
| `0.7.1` | Une run ne montre que la Forêt, aux cinq places de la boucle (A9). Les 34 ennemis lui appartiennent tous | Les vagues 2 à 5, une place chacune |
| `0.7.1` | **La part tirée dans tous les biomes (M18), le repli sur un autre biome (M19) et l'ordre tiré au hasard (M21) existent sans se voir** : avec un seul biome, ils rendent toujours la Forêt | La vague 2, où ils se voient pour la première fois. D'ici là, seuls des tests les gardent |
| `0.7.2` → `0.7.5` | La Forêt revient plusieurs fois par boucle, une pour chaque biome absent : la règle de non-répétition (M21) ne se tient pas encore à l'écran | Voulu (A9) ; tenue depuis la vague 5 |
| `0.7.2` → `0.7.5` | La Forêt perd des ennemis à chaque vague de biome, alors qu'elle tient encore des places de niveau 3, qui tirent des tiers 2 à 4 | M39 : la Forêt garde au moins trois créatures par tier jusqu'à la vague 5 ; le repli de M19 pour le reste |
| `0.7.1` → `0.7.6` | La run n'a toujours pas de fin : la boucle recommence après l'acte 5 | La vague 6 |
| `0.7.1` → après le chantier | La promotion ne passe que par les statistiques (A3) | P-14, les affixes d'élite, hors de ce chantier |
| `0.7.6` → `0.7.7` | Une run gagnée montre son score, mais ne laisse aucune trace | La vague 7 |

---

## 4. Le journal

| Vague | Version | Branche | Fichier de lot | Tests | État |
|:---|:---|:---|:---|:---|:---|
| 1 — le moteur | `0.7.1` | `feat/v0.7.1-moteur-des-biomes` | [le lot](spec/vague_1_moteur_lourd_spec.md) (**lourd — S2, S4, S5, S6, S7** ; un tour : 0 bloquant, 3 moyens, 8 mineurs, 3 de rédaction, corrigés) | 2 408 → 2 525 | ✅ **close** le 19/12, validée 14 sur 14 : PR #98, fusion `ac6e7b34`, tag `v0.7.1`, CI et release vertes ([compte rendu](../../superpowers/reports/2026-12-19-biomes-vague-1-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-19-biomes-vague-1-tests-manuels.md)) — porte d'entrée passée sur `f23cc9e5` (CI verte, `v0.7.0` taguée et publiée) ; le propriétaire a répondu aux neuf questions, toutes les recommandations retenues (M25 à M33), puis à trois nées de la vérification (M34 à M36) |
| 2 — le Cimetière | `0.7.2` | `feat/v0.7.2-cimetiere` | [le lot](spec/vague_2_cimetiere_lourd_spec.md) (**lourd — S1, S2, S3, S5, S7**) | 2 525 → | **en cours** depuis le 20/12, `3.3 · fait`, `3.4 · en cours` : le propriétaire a répondu le 20/12 aux quatre questions, toutes les recommandations retenues (M45 à M48) ; un tour de vérification, 1 bloquant, 1 moyen, 8 mineurs, 3 de rédaction, corrigés ; sept choix visibles confirmés le même jour (M49) ; `3.4 · fait` ; `3.5 · partie 1 faite` (tâches 1 à 5, 2 601 tests ; trois boss éprouvés en copie jetable, 138 contrôles et 22 544 combats sans écart), `3.5 · partie 2 en cours` : tâche 9 faite (2 602 tests) ; **les tâches 6 à 8, puis 10, attendent la réponse du propriétaire sur C41 à C47** ([maquette](../../presentations/2026-12-20_gestes_des_boss/index.html)) — porte d'entrée passée sur `22ab1994` (CI verte, `v0.7.1` taguée et publiée, art et cadrages livrés) ; répartition décidée le 19/12 (M37 à M39) ; ses trois boss choisis le même jour (M40), leurs combats cadrés (M41 à M44) et leurs sprites finis et validés le 20/12 (§5) |
| 3 — le Donjon | `0.7.3` | `feat/v0.7.3-donjon` | — | — | à faire — attend son art et ses cadrages (§5) |
| 4 — les Enfers | `0.7.4` | `feat/v0.7.4-enfers` | — | — | à faire — attend son art et ses cadrages (§5) |
| 5 — les Abysses | `0.7.5` | `feat/v0.7.5-abysses` | — | — | à faire — attend son art et ses cadrages (§5) |
| 6 — la finale | `0.7.6` | `feat/v0.7.6-finale` | — | — | à faire — attend l'art du Vide, ses cadrages et les questions O2 et O3 |
| 7 — l'historique des runs | `0.7.7` | `feat/v0.7.7-historique-des-runs` | — | — | à faire — attend la vague 6 |
| la clôture | — | `docs/cloture-chantier-biomes` | — | — | à faire |

**Tenir une ligne** : la colonne « Fichier de lot » porte son lien, son poids et, pour un lot lourd, le verdict de son tour de vérification. « Tests » va de la base au total. « État » dit l'étape et sa date, puis « livrée sur branche », puis « close », constatée par la vague suivante. Une ligne tient en quelques phrases : le détail est au compte rendu.

**Arrêts** : aucun.

---

## 5. Ce qui court en parallèle : l'art et les cadrages

**C'est le chemin critique du chantier.** Une vague de biome ne s'ouvre qu'avec tout son art : sa production doit la précéder de loin, et peut commencer dès maintenant, pendant que la vague 1 se code.

| Lieu | Décor de combat | Répartition des créatures (O7) | Sprites des créatures nouvelles | Les trois boss : cadrage, puis sprites |
|:---|:---|:---|:---|:---|
| **Forêt** | en jeu ; son remplaçant, [les pins au matin](../../../art_src/decors/forest/arene/forest_arene_matin_brief.md), validé le 19/12, arrive avec la vague 2 | 25 créatures après le Cimetière (M37) ; au moins trois par tier jusqu'à la vague 5 (M39), et tout juste trois au tier 5 | — | en jeu |
| **Cimetière** | l'[abbaye en ruine](../../../art_src/decors/graveyard/arene/graveyard_arene_abbaye_brief.md), dessinée par le code, retenue le 19/12 ; l'[arène du 28/11](../../../art_src/decors/graveyard/arene/graveyard_arene_brief.md) ne va plus en jeu | ✅ décidée le 19/12 (M37) | trois, de tier 1 (M38) : ✅ la [Main rampante](../../../art_src/sprites/main_rampante/tier_1/main_rampante_brief.md), l'[Âme errante](../../../art_src/sprites/ame_errante/tier_1/ame_errante_brief.md) et le [Crâne mordeur](../../../art_src/sprites/crane_mordeur/tier_1/crane_mordeur_brief.md), retenus le 19/12 | le Fossoyeur, le Sonneur de glas et le Roi exhumé, choisis le 19/12 (M40) ; combats cadrés (M41 à M44), sprites finis et validés le 20/12 ([fiche](vague_2_cimetiere.md)) |
| **Donjon** | ✅ [arène validée le 28/11](../../../art_src/decors/dungeon/arene/dungeon_arene_brief.md), pas encore dans `assets/` | à faire | liste inconnue avant la répartition | à faire |
| **Enfers** | à faire | à faire | liste inconnue avant la répartition | à faire |
| **Abysses** | à faire | à faire | liste inconnue avant la répartition | à faire |
| **Vide** | à faire | cinq créatures, une par tier (M8) : à cadrer | les cinq, à faire | le boss final (M7) : à faire |

**L'ordre, pour un lieu**, une session neuve par étape :

1. **La répartition** (O7) : quels ennemis existants vont dans ce biome, et quels nouveaux lui manquent. Une session de cadrage avec le propriétaire. Elle passe en premier, parce qu'elle dit combien de sprites produire.
2. **Les trois boss** : un cadrage chacun (M5) : son combat, ses phases, son titre, ses valeurs de départ. Le boss se montre sur maquette.
3. **Les sprites** : `/workflow-creature`, une créature à la fois, le propriétaire validant chaque étape. Le skill s'arrête au sprite ; la vague fait l'ennemi.
4. **Le décor**, pour les Enfers, les Abysses et le Vide : une arène, selon [`workflow_decor.md`](../../../art_src/docs/workflow_decor.md).

**Où s'écrivent les réponses.** Une décision du propriétaire, prise à un cadrage ou à la relecture d'un fichier de lot, devient une décision M du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), à la suite : M50 est la première libre. Prends le numéro suivant sur `origin/main`, plusieurs sessions pouvant cadrer en même temps. L'état de l'art se tient dans cette table et dans la fiche du lieu.

**Une valeur proposée au propriétaire** (des PV, un coup, une dose) se calcule sur les formules du jeu, avant d'être posée, jamais à la main (ADR-133, D5). Avant la vague 1, les formules sont celles d'aujourd'hui ; après elle, celles de M22. **Les valeurs d'un boss se calculent donc après la vague 1**, ou se recalculent.

---

## 6. La méthode

**C'est la méthode allégée par vagues**, adoptée au bestiaire ([ADR-133](../../../.obsidian_vault/_adr/ADR-133-la-methode-allegee-par-vagues.md)) et léguée par [ADR-141](../../../.obsidian_vault/_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md). **Son texte est au [README du bestiaire](../chantier_bestiaire/README.md), §6**, ses gabarits d'agents compris ; il ne se recopie pas ici. Le cycle qui l'entoure, l'arbre de décision (T, P, D) et les garde-fous sont au [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3, §5 et §6. Autonomie `strict`.

### 6.1. Le cycle d'une vague, en bref

| Étape | Ce qui s'y fait | Où c'est écrit |
|:---|:---|:---|
| **3.1** La porte d'entrée | Vérifier par commande, jamais de mémoire ; puis la porte de la vague (§1) | orchestration §3.1 |
| **3.2** La branche | Une branche du checkout principal, **jamais de worktree** ; le journal passe à « en cours » | orchestration §3.2 |
| Le triage | Léger, moyen ou lourd, en sept signaux | bestiaire §6.1 |
| **3.3** Le fichier de lot | Les décisions, pas le code ; un seul document par vague, sous `spec/` | bestiaire §6.3 |
| **3.4** La relecture | **Arrêt** : le propriétaire répond, sur maquettes pour tout ce qui se voit ; puis un vérificateur neuf, un tour, si le lot est lourd | bestiaire §6.4 |
| **3.5** L'implémentation | Par délégation, tâche par tâche, les tests avec la tâche | bestiaire §6.5, orchestration §3.5 |
| **3.7** Les deux skills | `patch-notes-writer`, avec la version de la vague, puis `memory-bank-sync` | orchestration §3.7 |
| **3.8** Les écrits de fin | Le compte rendu, les tests manuels, la section du [suivi](../../suivi_vagues_chantier/biomes.md), le journal | orchestration §3.8 |
| **3.9** La porte de sortie | **Arrêt** : le propriétaire teste, fusionne, puis pose le tag | orchestration §3.9 |

**Une session neuve par phase** : le cadrage d'un boss, la production d'un sprite et l'implémentation ne partagent pas leur session. Le fichier de lot et l'implémentation peuvent aussi se séparer : la seconde session lit alors le fichier de lot validé, et le journal dit où elle reprend.

**Les tests gardent les calculs, les données, les contrôleurs et la sauvegarde, jamais l'écran**, et n'affirment aucun chiffre d'équilibrage livré (bestiaire §6.5, « Ce qu'un test garde »). **Les sauvegardes ne se transfèrent pas d'une version à l'autre** avant la `1.0.0` : aucune vague n'en fait un objectif ni un risque.

### 6.2. Ce qui change en lisant les textes du bestiaire et de l'orchestration

| Ils disent | Lire |
|:---|:---|
| « une vague du bestiaire », dans les gabarits | « une vague du chantier des biomes » |
| `docs/chantiers/chantier_bestiaire/`, comme emplacement d'un fichier de lot ou d'une fiche | `docs/chantiers/chantier_biomes/` |
| `docs/chantiers/chantier_bestiaire/README.md` §6.3, §6.4, §6.5, comme règle | Inchangé : c'est bien ce texte qui vaut |
| Le cadrage du bestiaire et « les décisions B » ; « le brainstorm v3 » et « D1 à D76 » | Le cadrage des biomes et les décisions M, plus les choix A du §4. **Un choix A se renverse par une question P ; une décision M, par une question D** |
| « La spec doit fixer », section d'une fiche | « Le fichier de lot doit fixer » |
| `bestiaire-vague-<n>`, pour le compte rendu et les tests manuels | `biomes-vague-<n>` |
| Un numéro de version à décaler arrête la vague (orchestration §6) | Il n'arrête rien ici : la règle du §1 s'applique, et le journal le note |
| Le suivi `bestiaire.md` | [`biomes.md`](../../suivi_vagues_chantier/biomes.md) |

Les décisions B du bestiaire et les ADR qui en sont nés restent en vigueur partout où le cadrage des biomes ne les remplace pas. **Deux se remplacent à la vague 1** : le m par acte et les tiers par acte d'[ADR-136](../../../.obsidian_vault/_adr/ADR-136-la-difficulte-sans-budget.md).

### 6.3. Les retouches de méthode, en vigueur dans ce chantier

[ADR-141](../../../.obsidian_vault/_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md) (D3) laissait onze amendements, proposés par les comptes rendus du bestiaire. **Le propriétaire les adopte tous sauf P3, le 18/12** ([ADR-142](../../../.obsidian_vault/_adr/ADR-142-dix-retouches-et-des-versions-sans-trou.md)). Ils s'ajoutent au texte du bestiaire §6, qui ne les porte pas : **l'orchestrateur les recopie dans les dépêches qu'ils concernent.**

| | L'amendement | Adopté | Pourquoi |
|:---:|:---|:---:|:---|
| P1 | Le fichier de lot marque les tests qui gardent une décision du propriétaire ; personne ne les réécrit sans le dire | oui | Un tel test a été affaibli en silence à la vague 7 |
| P2 | Une séquence d'écran qui verrouille le joueur porte un test « chaque sortie, une fois » | oui | Le portail et l'écran des scores (vague 6) sont de ce genre |
| P3 | Garder en fichier les paquets d'une revue longue | non | Un incident technique, une seule fois, sans perte |
| P4 | `patch-notes-writer` reçoit les noms affichés des effets cités | oui | Une ligne de plus dans une dépêche |
| P5 | Les tâches faites d'une partie se condensent quand la suivante s'écrit ; le plafond vaut pour le fichier final | oui | Déjà fait aux vagues 7 et 8, jamais écrit |
| P6 | Un modèle d'avant [ADR-137](../../../.obsidian_vault/_adr/ADR-137-ce-qu-un-test-garde.md) ne se reprend pas pour ses tests | oui | Ces modèles affirmaient des chiffres livrés |
| P7 | La revue d'ensemble vérifie aussi les points du cahier de tests manuels | oui | Elle y a trouvé des valeurs fausses |
| P8 | Quand une partie ne livre que des données, le rédacteur les essaie d'abord dans une copie jetable | oui | Les vagues 2 à 5 sont surtout des données |
| P9 | Toute exception à une décision du cadrage se pose en D, même si une autre décision la suggère | oui | Évite qu'un agent amende le cadrage sans le dire |
| P10 | Chaque attendu chiffré du cahier de tests se vérifie dans le code | oui | Deux vagues de suite avaient des attendus faux |
| P11 | Supprimer un ancien chemin se prouve en comparant à la version d'avant, sur des milliers de combats, par un banc jetable | oui | La vague 1 remplace le tirage et la force de tous les ennemis |

---

## 7. La clôture

Une session sans version ni code, après le tag de la dernière vague, sur le modèle de l'orchestration §8.9 : le bilan du [suivi](../../suivi_vagues_chantier/biomes.md), l'en-tête et le journal de ce fichier, `memory-bank-sync`, les lignes P-10, P-11 et P-12 de la ROADMAP, les leçons de méthode à léguer.

---

*Chantier des biomes. Ce répertoire fait foi pour le déroulé ; le cadrage pour les décisions.*
