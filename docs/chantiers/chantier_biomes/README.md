# Chantier — les biomes et la finale, de `0.7.1` à `0.7.8`, vague par vague

> **Statut** : chantier ouvert le 18/12/2026, sur le [cadrage des biomes et de la finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). Huit vagues depuis le 27/12 (M133), les sept premières closes (`0.7.1` à `0.7.7`, la dernière le 30/12). Déroulé, numérotation (§1) et retouches de méthode (§6.3) validés par le propriétaire le 18/12.
>
> **Ce répertoire fait foi pour le déroulé** : l'ordre des vagues, ce que chacune livre, sa version, sa porte d'ouverture, son état. **Les décisions de conception n'y sont pas** : leur source est le cadrage, §3 (M1 à M50) et §4 (A1 à A13). Ce répertoire les cite par leur numéro, sans les recopier. En cas d'écart, le cadrage a raison sur le *quoi*, ce répertoire sur le *comment* et le *quand*.
>
> **Il livre trois lignes de [`ROADMAP.md`](../../ROADMAP.md)** : P-12 (les biomes), P-10 (la finale) et P-11 (l'historique des runs).

| Fichier | Ce qu'il tient |
|:---|:---|
| Ce `README.md` | Les vagues, leur ordre, leurs portes, les états transitoires, le journal, l'art à produire, la méthode, le prompt de lancement |
| `spec/` | Les fichiers de lot, un par vague, écrits par la vague : `vague_<n>_<sujet>_<poids>_spec.md`. Le dossier naît avec le premier |
| [`vague_1_moteur.md`](vague_1_moteur.md) · [`vague_2_cimetiere.md`](vague_2_cimetiere.md) · [`vague_3_donjon.md`](vague_3_donjon.md) · [`vague_4_enfers.md`](vague_4_enfers.md) · [`vague_5_abysses.md`](vague_5_abysses.md) · [`vague_6_finale.md`](vague_6_finale.md) · [`vague_7_heros_vainqueur.md`](vague_7_heros_vainqueur.md) · [`vague_8_historique.md`](vague_8_historique.md) | Une fiche par vague : ce qu'elle livre, ses prérequis, ce que son fichier de lot doit fixer, ses pièges |

---

## 0. Pour la session qui ouvre ce répertoire

**Tu es l'orchestrateur d'une vague. Une session, une vague, un orchestrateur.**

0. **Demande d'abord le mode** : en continu ou supervisée (§6.3, P12). Rien ne part avant la réponse.
1. Lis `CLAUDE.md`, ce fichier en entier, le cadrage en entier, puis la fiche de ta vague.
2. **Trouve ta vague.** Cherche une branche de ce chantier non fusionnée : `git branch -a --no-merged main`, comparé aux noms de branche du §1. S'il y en a une, c'est une reprise ou une correction. Sinon, ta vague est la première ligne du journal (§4) à l'état « à faire ».
3. **Vérifie sa porte d'ouverture** (§1, et la section « Prérequis » de sa fiche). **Un prérequis manquant arrête la session avant la branche** : dis lequel, n'écris rien.
4. Déroule le cycle du §6. Supervisée, arrête-toi à la relecture du propriétaire et à chaque décision qui lui revient ; en continu, prends tes recommandations sans t'arrêter. Dans les deux modes, arrête-toi à la porte de sortie.
5. **Suivi en direct** : rapporte chaque étape au mod `suivi-vagues`, comme le dit le [README du bestiaire](../chantier_bestiaire/README.md), §0, point 5.

**Ce répertoire doit être dans `main` avant qu'une vague ne s'ouvre** : la porte d'entrée part de `main`, et le prompt ci-dessous le lit de là.

**Le prompt qui lance une vague**, le même pour toutes, à coller dans une session neuve :

````
Tu travailles dans le dépôt Hero's Draft (Flutter, Flame, Riverpod, 100 % data-driven). Avant toute autre chose, demande-moi si la vague se fait en continu ou supervisée, et attends ma réponse. Ensuite, lis `CLAUDE.md`, puis `docs/chantiers/chantier_biomes/README.md` en entier : ce répertoire fait foi pour le déroulé du chantier des biomes, le cadrage qu'il cite pour ses décisions, et son §6.3 (P12) dit ce que change le mode. Tu es l'orchestrateur d'une vague : trouve-la comme son §0 le dit, vérifie sa porte d'ouverture, et déroule le cycle de son §6 en orchestrant des sous-agents — la délégation est demandée, y compris par un workflow si tu en as l'outil. Supervisée, arrête-toi à la relecture du propriétaire et à chaque décision qui me revient ; en continu, prends toujours ta recommandation et continue. Dans les deux cas, arrête-toi à la porte de sortie. Réponds et écris en français.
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
| **7** | **`0.7.7`** | **Le héros vainqueur** : il devient le boss final de la run suivante | Le héros avec lequel il a gagné l'attend au bout du Vide | `feat/v0.7.7-heros-vainqueur` | [vague 7](vague_7_heros_vainqueur.md) |
| **8** | **`0.7.8`** | **L'historique des runs** | Toutes ses runs terminées, depuis l'accueil | `feat/v0.7.8-historique-des-runs` | [vague 8](vague_8_historique.md) |

**La numérotation, règle du propriétaire (18/12, [ADR-142](../../../.obsidian_vault/_adr/ADR-142-dix-retouches-et-des-versions-sans-trou.md))** : **une vague, une version, et aucun numéro ne se saute jamais.** Depuis la `0.7.0` d'aujourd'hui, les huit vagues prennent donc `0.7.1` à `0.7.8`, la finale comprise.

Si un autre chantier publie entre deux vagues (P-57, la face de carte, attend aussi sa version), il prend le numéro suivant, et toutes les vagues restantes glissent d'un cran. Le numéro se fixe donc à l'ouverture de la vague, avec le nom de sa branche ; cette table et le journal le suivent.

### La porte d'ouverture de chaque vague

Toutes partagent la porte d'entrée de l'orchestration, §3.1, avec une différence : elle se lit sur **la dernière version publiée**, pas forcément celle de la vague précédente. La vague précédente est fusionnée, la dernière version est taguée sur `main`, la CI et la release sont vertes. Chaque vague y ajoute la sienne :

| Vague | Ce qui doit être prêt |
|:---:|:---|
| **1** | Rien d'autre : ni art, ni cadrage. Close le 19/12 |
| **2 à 5** | **Tout l'art du biome** (le décor, les sprites de ses créatures nouvelles et de ses trois boss) et **le cadrage de ses trois boss** (M5) ; la répartition de ses créatures, décidée par le propriétaire (O7) |
| **6** | **Tout l'art du Vide** (le décor, les cinq créatures, le boss final), le cadrage du boss final (M7) et celui des cinq créatures (M8) ; les questions O2 et O3 répondues sur maquettes |
| **7** | La vague 6 livrée ; les deux sprites de chaque classe (M130, M170) ; ✅ les questions de sa fiche, répondues le 28/12 (M166 à M170) |
| **8** | ✅ La vague 6 livrée : l'historique garde ce que l'écran des scores montre (A13) ; ✅ l'écran de l'historique validé sur [maquette](../../presentations/2026-12-31_vague_8_historique/index.html) et les questions tranchées le 31/12 (M181 à M188) |

---

## 2. Pourquoi cet ordre

- **Le moteur d'abord, seul, sans art.** Il change la difficulté de tout le jeu : le propriétaire le teste sur des ennemis qu'il connaît, dans le lieu qu'il connaît. Chaque vague de biome ne fait ensuite que remplir une place (A9). Et il se code pendant que l'art des biomes se produit.
- **Le Cimetière et le Donjon ensuite** : leurs décors de combat existaient à l'ouverture du chantier (celui du Cimetière a été refait le 19/12), et une bonne part des créatures qui leur conviennent aussi (leurs fiches).
- **Les Enfers et les Abysses après** : tout y est à produire, décor compris.
- **La finale après les biomes** : la boucle qu'elle conclut n'est complète qu'avec ses cinq lieux. **Elle peut passer avant les Enfers et les Abysses** si le propriétaire veut une fin plus tôt, la Forêt tenant leurs places (A9, cadrage §7). Échanger l'ordre revient à échanger les lignes du §1 et du §4.
- **Le héros vainqueur après la finale** (M133) : ses six sprites n'étaient pas faits, et la finale se joue sans lui.
- **L'historique en dernier**, parce qu'il archive ce que l'écran des scores affiche. Il garde sa propre vague (M124).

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
| `0.7.6` → `0.7.7` | Le boss final est toujours le Premier Héros, même après une victoire ; l'écran des scores n'annonce pas de successeur | La vague 7 |
| `0.7.6` → `0.7.8` | Une run gagnée montre son score, mais ne laisse aucune trace | La vague 8 |

---

## 4. Le journal

| Vague | Version | Branche | Fichier de lot | Tests | État |
|:---|:---|:---|:---|:---|:---|
| 1 — le moteur | `0.7.1` | `feat/v0.7.1-moteur-des-biomes` | [le lot](spec/vague_1_moteur_lourd_spec.md) (**lourd — S2, S4, S5, S6, S7** ; un tour : 0 bloquant, 3 moyens, 8 mineurs, 3 de rédaction, corrigés) | 2 408 → 2 525 | ✅ **close** le 19/12, validée 14 sur 14 : PR #98, fusion `ac6e7b34`, tag `v0.7.1`, CI et release vertes ([compte rendu](../../superpowers/reports/2026-12-19-biomes-vague-1-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-19-biomes-vague-1-tests-manuels.md)) — porte d'entrée passée sur `f23cc9e5` (CI verte, `v0.7.0` taguée et publiée) ; le propriétaire a répondu aux neuf questions, toutes les recommandations retenues (M25 à M33), puis à trois nées de la vérification (M34 à M36) |
| 2 — le Cimetière | `0.7.2` | `feat/v0.7.2-cimetiere` | [le lot](spec/vague_2_cimetiere_lourd_spec.md) (**lourd — S1, S2, S3, S5, S7** ; un tour : 1 bloquant, 1 moyen, 8 mineurs, 3 de rédaction, corrigés) | 2 525 → 2 618 | ✅ **close** le 20/12 : PR #101, fusion `6abfc375`, tag `v0.7.2`, CI et release vertes ([compte rendu](../../superpowers/reports/2026-12-20-biomes-vague-2-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-20-biomes-vague-2-tests-manuels.md)) — porte d'entrée passée sur `22ab1994` (CI verte, `v0.7.1` taguée et publiée, art et cadrages livrés) ; toutes les recommandations retenues (M45 à M48), puis les choix visibles des boss confirmés en deux fois (M49, M50) ; partie 1 éprouvée sur 22 544 combats sans écart ; un acte 2 entier joué sur un build web |
| 3 — le Donjon | `0.7.3` | `feat/v0.7.3-donjon` | [le lot](spec/vague_3_donjon_lourd_spec.md) (**lourd — S1, S2, S3, S5, S6, S7** ; un tour : 1 bloquant, 7 moyens, 13 mineurs, 3 de rédaction, corrigés) | 2 618 → 2 727 | ✅ **close** le 22/12 : PR #113, fusion `7c6cf292`, tag `v0.7.3`, CI et release vertes ([compte rendu](../../superpowers/reports/2026-12-22-biomes-vague-3-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-22-biomes-vague-3-tests-manuels.md)) ; faite en continu (P12, son choix le 21/12) : neuf [décisions prises en continu](spec/vague_3_donjon_decisions_continu.md), M64 à M72, validées en bloc par le propriétaire le 22/12 — porte d'entrée passée le 21/12 sur `34573051` (CI verte, `v0.7.2` taguée et publiée, art et cadrages livrés) ; répartition et boss cadrés (M52 à M62), le regard des ennemis ajouté (M63) |
| 4 — les Enfers | `0.7.4` | `feat/v0.7.4-enfers` | [le lot](spec/vague_4_enfers_lourd_spec.md) (**lourd — S1, S2, S3, S5, S6, S7** ; un tour : 2 bloquants, 2 moyens, 11 mineurs, corrigés) | 2 727 → 2 887 | ✅ **close** le 23/12 : PR #120, fusion `34f6a6d2`, tag `v0.7.4`, release verte ; CI verte sur la PR, annulée sur la fusion par le push suivant, `a799efcf`, un document seul, où elle est verte ([compte rendu](../../superpowers/reports/2026-12-23-biomes-vague-4-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-23-biomes-vague-4-tests-manuels.md), validés en bloc par le propriétaire le 23/12) ; faite en continu (P12, son choix le 23/12) : sept [décisions prises en continu](spec/vague_4_enfers_decisions_continu.md), M84 à M90, validées en bloc par le propriétaire le 23/12 — porte d'entrée passée sur `e61300c8` (CI verte, `v0.7.3` taguée et publiée, art et cadrages livrés) ; répartition et boss décidés (M73 à M83) |
| 5 — les Abysses | `0.7.5` | `feat/v0.7.5-abysses` | [le lot](spec/vague_5_abysses_lourd_spec.md) (**lourd — S1, S2, S3, S5, S6, S7** ; un tour : 0 bloquant, 10 moyens, 8 mineurs, corrigés) | 2 887 → 3 036 | ✅ **close** le 26/12 : PR #126, fusion `943656b4`, tag `v0.7.5`, release verte ; CI verte sur la PR et sur la fusion ; en continu (P12, son choix le 25/12) : [compte rendu](../../superpowers/reports/2026-12-26-biomes-vague-5-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-25-biomes-vague-5-tests-manuels.md) ; sept [décisions prises en continu](spec/vague_5_abysses_decisions_continu.md), M103 à M109, validées en bloc par le propriétaire le 26/12 ; la force du Reflet et du Passeur, à juger ; pistes parallèles à l'essai (P16), gardées par le propriétaire le 26/12 ; tests manuels validés en bloc par le propriétaire le 26/12 — porte d'entrée passée le 25/12 sur `a20bb958` (CI verte, `v0.7.4` taguée et publiée, art et cadrages livrés) ; répartition et boss décidés (M91 à M102) |
| 6 — la finale | `0.7.6` | `feat/v0.7.6-finale` | [le lot](spec/vague_6_finale_lourd_spec.md) (**lourd — S1, S2, S3, S4, S5, S6, S7** ; un tour : 3 bloquants, 9 moyens, 10 mineurs, 2 de rédaction, corrigés ; filet non joué, M158) | 3 036 → 3 276 | ✅ **close** le 28/12 : PR #128, fusion `564b6709`, tag `v0.7.6`, release verte ; CI verte sur la PR et sur la fusion ; tests manuels validés en bloc par le propriétaire le même jour, après M165, de lui ; **en continu** (P12, son choix le 28/12) : [compte rendu](../../superpowers/reports/2026-12-28-biomes-vague-6-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-28-biomes-vague-6-tests-manuels.md) ; dix-huit [décisions prises en continu](spec/vague_6_finale_decisions_continu.md), M147 à M164, à juger, sauf M155, de lui ; la force du boss final, à juger — porte d'entrée passée le 28/12 sur `84d88a23` (CI verte, `v0.7.5` taguée et publiée, art et cadrages livrés, M110 à M146) |
| 7 — le héros vainqueur | `0.7.7` | `feat/v0.7.7-heros-vainqueur` | [le lot](spec/vague_7_heros_vainqueur_lourd_spec.md) (**lourd — S1, S2, S4, S5, S7** ; un tour : 2 bloquants, 4 moyens, 5 mineurs, 2 de rédaction, corrigés) | 3 276 → 3 311 | ✅ **close** le 30/12 : PR #130, fusion `c6e1024c`, tag `v0.7.7`, release verte ; CI verte sur la PR et sur la fusion ; vingt-deux tests manuels validés en bloc par le propriétaire le même jour ; en continu (P12, son choix le 30/12) : [compte rendu](../../superpowers/reports/2026-12-30-biomes-vague-7-compte-rendu.md), [tests manuels](../../superpowers/reports/2026-12-30-biomes-vague-7-tests-manuels.md) ; dix [décisions prises en continu](spec/vague_7_heros_vainqueur_decisions_continu.md), M171 à M180, validées en bloc par le propriétaire le 30/12 — porte d'entrée passée le 30/12 sur `be01d923` (CI verte, `v0.7.6` taguée et publiée, six sprites livrés, cadrée par M166 à M170) |
| 8 — l'historique des runs | `0.7.8` | `feat/v0.7.8-historique-des-runs` | — | — | à faire — porte d'ouverture remplie le 31/12 (vagues 6 et 7 closes, [maquette](../../presentations/2026-12-31_vague_8_historique/index.html) et cadrage M181 à M188 validés, [fiche](vague_8_historique.md)) |
| la clôture | — | `docs/cloture-chantier-biomes` | — | — | à faire |

**Tenir une ligne** : la colonne « Fichier de lot » porte son lien, son poids et, pour un lot lourd, le verdict de son tour de vérification. « Tests » va de la base au total. « État » dit le mode, continu ou supervisé (§6.3, P12), puis l'étape et sa date, puis « livrée sur branche », puis « close », constatée par la vague suivante. Une ligne tient en quelques phrases : le détail est au compte rendu.

**Arrêts** : aucun.

---

## 5. Ce qui court en parallèle : l'art et les cadrages

**C'est le chemin critique du chantier.** Une vague de biome ne s'ouvre qu'avec tout son art : sa production doit la précéder de loin, et peut commencer dès maintenant, pendant que la vague 1 se code.

| Lieu | Décor de combat | Répartition des créatures (O7) | Sprites des créatures nouvelles | Les trois boss : cadrage, puis sprites |
|:---|:---|:---|:---|:---|
| **Forêt** | en jeu : [les pins au matin](../../../art_src/decors/forest/arene/forest_arene_matin_brief.md), depuis la vague 2 | 21 créatures après le Donjon (M37, M52) : 7, 5, 3, 3 et 3 ; au moins trois par tier jusqu'à la vague 5 (M39), et tout juste trois aux tiers 3, 4 et 5. **À la vague 5, elle en garde 19** : 7, 5, 3, 2 et 2 (M94) | — | en jeu |
| **Cimetière**, en jeu depuis la vague 2 | l'[abbaye en ruine](../../../art_src/decors/graveyard/arene/graveyard_arene_abbaye_brief.md), dessinée par le code, retenue le 19/12 ; l'[arène du 28/11](../../../art_src/decors/graveyard/arene/graveyard_arene_brief.md) ne va plus en jeu | ✅ décidée le 19/12 (M37) : 15 créatures, dont 3 partagées | trois, de tier 1 (M38) : ✅ la [Main rampante](../../../art_src/sprites/main_rampante/tier_1/main_rampante_brief.md), l'[Âme errante](../../../art_src/sprites/ame_errante/tier_1/ame_errante_brief.md) et le [Crâne mordeur](../../../art_src/sprites/crane_mordeur/tier_1/crane_mordeur_brief.md), retenus le 19/12 | le Fossoyeur, le Sonneur de glas et le Roi exhumé, choisis le 19/12 (M40) ; combats cadrés (M41 à M44), sprites finis et validés le 20/12 ([fiche](vague_2_cimetiere.md)) |
| **Donjon**, en jeu depuis la vague 3 | ✅ [la salle des piliers](../../../art_src/decors/dungeon/arene/dungeon_arene_piliers_brief.md), dessinée par le code, retenue et exportée le 22/12 ; elle remplace l'[arène du 28/11](../../../art_src/decors/dungeon/arene/dungeon_arene_brief.md) | ✅ décidée le 21/12 (M52 à M54) : 14 créatures, dont 6 partagées ; au moins deux par tier, 4, 3, 3, 2 et 2 ([page](../../presentations/2026-12-21_donjon_repartition/index.html)) | quatre (M53) : ✅ le Forçat (tier 1), le Coffre mimique (tier 1), l'Archer (tier 2, né Arbalétrier) et le Geôlier (tier 4), sprites validés le 21/12 | la Bête en cage, le Hobgobelin pillard et le Gardien du gouffre, choisis le 21/12 (M55) ; combats cadrés (M56 à M60), valeurs de départ (M61) ; la Bête devenue un loup-garou en quatre phases (M62), ses quatre sprites et sa cage ; les sprites des trois et leurs têtes validés le 21/12 ([fiche](vague_3_donjon.md)) |
| **Enfers**, en jeu depuis la vague 4 | ✅ [sous le soleil noir](../../../art_src/decors/hell/arene/hell_arene_soleil_noir_brief.md), dessiné par le code, retenu le 22/12 ([page](../../presentations/2026-12-22_decor_enfers/index.html)) ; exporté par la vague 4 | ✅ décidée le 22/12 (M73, M74) : 12 créatures, dont 6 partagées, 3, 2, 3, 2 et 2 du tier 1 au tier 5 ([page](../../presentations/2026-12-22_enfers_repartition/index.html)) | six (M74), une par une : ✅ le [Diablotin](../../../art_src/sprites/diablotin/tier_1/diablotin_brief.md) et le [Damné](../../../art_src/sprites/damne/tier_1/damne_brief.md) (tier 1), le [Chien des enfers](../../../art_src/sprites/chien_enfers/tier_2/chien_enfers_brief.md) et le [Fondeur](../../../art_src/sprites/fondeur/tier_2/fondeur_brief.md) (tier 2), le [Tourmenteur](../../../art_src/sprites/tourmenteur/tier_3/tourmenteur_brief.md) (tier 3) et l'[Ange déchu](../../../art_src/sprites/ange_dechu/tier_4/ange_dechu_brief.md) (tier 4), tous validés le 22/12 | le Cerbère, le Juge des damnés et le Marchand d'âmes, choisis le 22/12 (M75) ; combats cadrés (M76 à M78), valeurs de départ (M79) ([maquette](../../presentations/2026-12-22_boss_enfers/index.html)) ; ✅ sprites livrés le 23/12 ; la balance, les parchemins et la carte Contrat sont décidés (M81 à M83) ; sprites : ✅ le [Cerbère](../../../art_src/sprites/cerbere/boss/cerbere_brief.md), le [Juge des damnés](../../../art_src/sprites/juge_damnes/boss/juge_damnes_brief.md) et le [Marchand d'âmes](../../../art_src/sprites/marchand_ames/boss/marchand_ames_brief.md), tous validés le 23/12 ; la balance du Juge et les parchemins du Marchand passent au moteur, contre M80 ([fiche](vague_4_enfers.md)) |
| **Abysses** : « l'autre côté », une mer noire hors du monde (M91) | ✅ [l'autre côté](../../../art_src/decors/abyss/arene/abyss_arene_autre_cote_brief.md), en noir et blanc, dessiné par le code, retenu le 24/12 ([page](../../presentations/2026-12-24_decor_abysses/index.html)) ; son œil est animé, une première (M101, M102, [page](../../presentations/2026-12-24_oeil_abysses/index.html)) ; à exporter par la vague 5 | ✅ décidée le 24/12 (M92 à M94) : 12 créatures, dont 3 partagées, 2, 2, 3, 3 et 2 du tier 1 au tier 5 ([page](../../presentations/2026-12-24_abysses_repartition/index.html)) | ✅ huit (M93), une par une : la [Méduse luisante](../../../art_src/sprites/meduse_luisante/tier_1/meduse_luisante_brief.md) et l'[Étoile tombée](../../../art_src/sprites/etoile_tombee/tier_1/etoile_tombee_brief.md) (tier 1), l'[Œil errant](../../../art_src/sprites/oeil_errant/tier_2/oeil_errant_brief.md) et le [Tentacule](../../../art_src/sprites/tentacule/tier_2/tentacule_brief.md) (tier 2), la [Stèle éveillée](../../../art_src/sprites/stele_eveillee/tier_3/stele_eveillee_brief.md), le [Cultiste](../../../art_src/sprites/cultiste/tier_3/cultiste_brief.md), à deux sprites, et la [Murène d'étoiles](../../../art_src/sprites/murene_etoiles/tier_3/murene_etoiles_brief.md) (tier 3), et la [Roue d'yeux](../../../art_src/sprites/roue_yeux/tier_4/roue_yeux_brief.md) (tier 4) ; toutes livrées | ✅ choisis et cadrés le 24/12 (M95 à M100) : le Reflet, la Tentatrice et le Passeur ([page](../../presentations/2026-12-24_boss_abysses/index.html)) ; sprites : ✅ [le Reflet](../../../art_src/sprites/reflet/boss/reflet_brief.md), [la Tentatrice](../../../art_src/sprites/tentatrice/boss/tentatrice_brief.md), [le Passeur](../../../art_src/sprites/passeur/boss/passeur_brief.md) ; en réserve : le Peseur d'âmes |
| **Vide** | ✅ [les statues et la fissure](../../../art_src/decors/void/arene/void_arene_statues_brief.md), dessiné par le code, retenu le 26/12 (M110, M111) ; les statues suivent l'ordre des lieux visités (M113) | ✅ décidée le 26/12 (M120, M121) : les cinq ombres, une par lieu, qui sortent à tous les tiers | ✅ les cinq, validées le 26/12 | le boss final : le Premier Héros, tenu par le Recommencement, puis le dernier héros vainqueur (M112 à M119) ; combat cadré, valeurs à simuler, une scène où il se transforme (M125), ✅ le Premier Héros dessiné, ses scènes et sa tête validées le 27/12 ; puis le héros oublié, cadré le 28/12 (M166 à M170) ; ✅ ses deux sprites par classe, à genoux et cambré en l'air, livrés le 30/12, ses scènes en jeu à la vague 7 |

**L'ordre, pour un lieu**, une session neuve par étape :

1. **La répartition** (O7) : quels ennemis existants vont dans ce biome, et quels nouveaux lui manquent. Une session de cadrage avec le propriétaire. Elle passe en premier, parce qu'elle dit combien de sprites produire.
2. **Les trois boss** (M5) : le propriétaire les choisit sur **une liste de noms**, sans esquisse (règle du 21/12 ; les esquisses du Cimetière, M40, étaient un essai). Puis, pour chacun, son combat, ses phases et ses valeurs de départ, une question à la fois ; une maquette pour ce qui se voit de neuf à l'écran.
3. **Les sprites** : `/workflow-creature`, une créature à la fois, le propriétaire validant chaque étape. Le skill s'arrête au sprite ; la vague fait l'ennemi.
4. **Le décor**, pour le Vide, celui des Abysses étant retenu : une arène, selon [`workflow_decor.md`](../../../art_src/docs/workflow_decor.md).

**Où s'écrivent les réponses.** Une décision du propriétaire, prise à un cadrage ou à la relecture d'un fichier de lot, devient une décision M du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), à la suite : M189 est la première libre. Prends le numéro suivant sur `origin/main`, plusieurs sessions pouvant cadrer en même temps. L'état de l'art se tient dans cette table et dans la fiche du lieu.

**Une valeur proposée au propriétaire** (des PV, un coup, une dose) se calcule sur les formules du jeu, avant d'être posée, jamais à la main (ADR-133, D5). Avant la vague 1, les formules sont celles d'aujourd'hui ; après elle, celles de M22. **Les valeurs d'un boss se calculent donc après la vague 1**, ou se recalculent.

---

## 6. La méthode

**C'est la méthode allégée par vagues**, adoptée au bestiaire ([ADR-133](../../../.obsidian_vault/_adr/ADR-133-la-methode-allegee-par-vagues.md)) et léguée par [ADR-141](../../../.obsidian_vault/_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md). **Son texte est au [README du bestiaire](../chantier_bestiaire/README.md), §6**, ses gabarits d'agents compris ; il ne se recopie pas ici. Le cycle qui l'entoure, l'arbre de décision (T, P, D) et les garde-fous sont au [fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3, §5 et §6. Autonomie `strict`.

### 6.1. Le cycle d'une vague, en bref

| Étape | Ce qui s'y fait | Où c'est écrit |
|:---|:---|:---|
| **3.1** La porte d'entrée | Vérifier par commande, jamais de mémoire ; puis la porte de la vague (§1) | orchestration §3.1 |
| **3.2** La branche | Une branche du checkout principal, **jamais de worktree**, sauf pour une piste (P16) ; le journal passe à « en cours » | orchestration §3.2 |
| Le triage | Léger, moyen ou lourd, en sept signaux | bestiaire §6.1 |
| **3.3** Le fichier de lot | Les décisions, pas le code ; un seul document par vague, sous `spec/` | bestiaire §6.3 |
| Le plan de délégation | Les tâches écrites, l'orchestrateur dit **lesquelles partent en parallèle, et combien d'agents au plus** (P17) | §6.3 |
| **3.4** La relecture | **Arrêt**, supervisée : le propriétaire répond, sur maquettes pour tout ce qui se voit. En continu, ni arrêt ni maquette : tes recommandations sont prises et écrites au fichier des décisions (§6.3, P12). Puis un vérificateur neuf, un tour, si le lot est lourd ; il contrôle aussi les tests demandés (P15) et le plan de délégation (P17) | bestiaire §6.4 |
| **3.5** L'implémentation | Par délégation, tâche par tâche, les tests avec la tâche ; les tâches indépendantes en pistes parallèles (P16), selon le plan de délégation (P17). Puis le cahier de tests manuels, joué dans l'unique essai complet (P13, P14) | bestiaire §6.5, orchestration §3.5 |
| **3.7** Les deux skills | `patch-notes-writer`, avec la version de la vague, puis `memory-bank-sync` | orchestration §3.7 |
| **3.8** Les écrits de fin | Le compte rendu, le cahier de tests manuels mis au propre, la section du [suivi](../../suivi_vagues_chantier/biomes.md), le journal | orchestration §3.8 |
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
| « Jamais de worktree » (orchestration §3.2 et §6) ; une tâche après l'autre, jamais deux implémenteurs à la fois (orchestration §3.5, et le skill SDD) | Inchangé, **sauf pour les pistes de P16** (§6.3) |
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
| P12 | La vague se fait **en continu** ou **supervisée**, au choix du propriétaire, demandé dès le lancement | oui, le 21/12 | La vague 2 a duré 17 h 52, dont 11 h 15 à attendre sept confirmations, toutes prises telles que recommandées (M50) |
| P13 | **Un seul essai complet du jeu** : le cahier de tests manuels s'écrit avant, et l'agent d'essai le joue, le corrige et rend ses constats dans le même passage. Après les corrections, seules les étapes qu'elles touchent se rejouent | oui, le 23/12 | À la vague 4, un agent a joué tout le jeu (85 min), puis un autre le cahier (environ 45 min, hors panne) |
| P14 | **L'essai passe par le menu DEBUG** (« Gagner le combat », choix du boss et de l'acte, valeurs). Un seul combat par boss se joue pour de vrai, jusqu'à la récompense | oui, le 23/12 | Les trois boss vus en 14 min à la vague 3 ; 85 min à la vague 4, sans jamais « Gagner le combat » |
| P15 | **Le vérificateur du fichier de lot contrôle ses tests contre le bestiaire §6.5** : une tâche qui demande un test d'écran est un constat, corrigé avant de lancer les agents. Un lot sans vérificateur : l'orchestrateur le fait | oui, le 23/12 | Le lot de la vague 4 en demandait ; trois agents les ont écrits, puis il a fallu les retirer |
| P16 | **Les tâches indépendantes se font en pistes parallèles**, chacune dans son worktree ; le nombre d'agents vient du plan de délégation (P17). Les règles de combat restent l'une après l'autre | oui, le 26/12, après l'essai de la vague 5 | Les trois écrans de boss : 2 h 37 l'un après l'autre à la vague 4, 33 min en pistes à la vague 5 |
| P17 | **Le plan de délégation** : une fois le lot et ses tâches écrits, l'orchestrateur indique quelles tâches peuvent être confiées à des agents en parallèle, et jusqu'à combien d'agents peuvent partir en même temps | oui, le 26/12 | À la vague 5, les pistes étaient au lot, mais le nombre d'agents était fixé d'avance, à trois, quelle que soit la vague |

**Les pistes parallèles (P16).** Une piste est une suite de tâches confiée à un agent, qui avance en même temps que les autres.

1. **Le fichier de lot les désigne** : chaque tâche y dit ses fichiers, celles dont elle dépend et sa piste. Deux tâches ne vont dans deux pistes que si aucune n'attend l'autre et si leurs fichiers communs se réduisent à la base commune. Le vérificateur du lot le contrôle ; sans vérificateur, l'orchestrateur. Dans le doute, elles se suivent.
2. **Les règles de combat ne se mettent jamais en pistes** : elles partagent `combat_controller.dart`, `turn_phase_manager.dart` et `enemy_instance.dart`, et leurs erreurs naissent entre deux mécanismes.
3. **La base commune d'abord** : un seul agent écrit et commite, sur la branche de la vague, ce que les pistes partagent, textes ARB compris. Les pistes partent toutes de ce commit.
4. **Un worktree et une branche par piste** : `.claude/worktrees/vague-<n>-<piste>`, sur `piste/vague-<n>-<piste>`. **C'est la seule exception à « jamais de worktree »** : la branche de la vague reste dans le checkout principal. L'agent travaille et commite dans son seul worktree, avec les contraintes de l'orchestration §3.5 ; il ne touche ni au fichier de lot, ni au journal, et rend toute décision absente à l'orchestrateur.
5. **L'orchestrateur fusionne, une piste à la fois**, dans la branche de la vague : `dart analyze` propre et `flutter test` vert après chaque fusion, avant la suivante. Un fichier généré ne se fusionne pas à la main, il se régénère (`flutter gen-l10n`, `sync_assets`). Un conflit qui touche au comportement se fait relire par un agent neuf. Si une piste ne se fusionne pas en deux tentatives, sa tâche se refait seule, sur la branche de la vague.
6. **Le ménage** : la piste fusionnée, `git worktree remove`, sans `--force`, puis `git branch -d`. Aucune branche de piste ne se pousse ; le propriétaire ne teste et ne fusionne que la branche de la vague.
7. **La revue d'ensemble et l'essai du jeu (P13) viennent après la dernière fusion**, sur le tout.

**Le plan de délégation (P17).** Il s'écrit au fichier de lot, au §5, juste après les tâches, et avant la relecture.

1. **Un tableau, une ligne par moment de la vague**, dans l'ordre :

   | Moment | Tâches en même temps | Agents | Ce qu'elles attendent | Pourquoi elles sont indépendantes |
   |:---|:---|:---:|:---|:---|
   | 1 | T1 · T7 · T8 | 3 | — | aucun fichier commun |
   | 2 | T9 | 1 | T1, T7, T8 | elle réunit les trois |

2. **Chaque tâche du lot y figure**, y compris celles qui restent seules, avec leur raison : elle attend une autre tâche, elle partage un fichier, ou c'est une règle de combat (P16, point 2). Les revues, les mesures et les lectures y entrent aussi ; celles qui n'écrivent rien se passent de worktree.
3. **Une phrase au-dessus du tableau donne le maximum** : « Jusqu'à N agents en même temps, au moment M. » N est le plus petit de deux nombres : les tâches vraiment indépendantes à ce moment-là, et ce que la machine supporte quand chacun lance ses tests. **Au-delà de trois, jamais essayé, l'orchestrateur écrit pourquoi la machine tiendra** : à la vague 5, un test a échoué deux fois parce qu'elle était chargée. Un maximum n'est pas un objectif : dans le doute, une tâche de moins en parallèle.
4. **L'orchestrateur le montre aussi au propriétaire, dans la session.** Supervisée, il se valide avec le lot, à la relecture (3.4). En continu, il s'affiche et la vague continue.
5. **S'il change en route**, parce qu'une tâche se révèle liée à une autre, l'orchestrateur corrige le tableau avant de lancer la suite. Le compte rendu compare le prévu et le réel : agents en même temps, durées, conflits.

**La porte d'ouverture ne change pas** : tout l'art et tous les cadrages d'abord (§1).

**Essayée à la vague 5, gardée par le propriétaire le 26/12** : 1 h 35 en temps réel au lieu de 3 h 42 de travail additionné, cinq fusions, aucun conflit, aucun défaut né d'une fusion. Le prix : des doublons entre pistes, que la revue d'ensemble cherche. Le détail est au [compte rendu de la vague 5](../../superpowers/reports/2026-12-26-biomes-vague-5-compte-rendu.md), §5.

**Continu ou supervisé (P12).** Ta première action, avant toute lecture, est de demander au propriétaire : « La vague se fait-elle en continu ou supervisée ? » Rien d'autre ne part avant sa réponse.

- **Supervisée** : rien ne change. Chaque arrêt pour une décision du propriétaire tient, comme le disent ce fichier, le bestiaire §6 et l'orchestration §6.
- **En continu** : le propriétaire ne regarde pas les recommandations pendant la vague. **Partout où la méthode s'arrête pour lui demander une décision, tu prends ta recommandation et tu continues** : la relecture du fichier de lot (3.4), une décision P ou D rendue par l'implémentation (bestiaire §6.5), la bascule du filet (bestiaire §6.6). **Aucune maquette ne se dresse**, même pour ce qui se voit : chaque décision s'écrit au **fichier des décisions** de la vague, `spec/vague_<n>_<nom>_decisions_continu.md`, un seul fichier par vague, une section par décision — la question, la recommandation retenue et sa raison, les autres options, ce qu'il en coûte de la renverser. Elle prend aussi son numéro M au cadrage, en disant « prise en continu, sur recommandation ».
- **Ce qui s'arrête dans les deux modes** : un prérequis manquant, avant la branche (§0), et la porte de sortie (3.9), où le propriétaire teste, fusionne et pose le tag. Ce ne sont pas des recommandations.
- **Le compte rendu**, §2.1, range les décisions prises en continu à part, une ligne chacune, avec le lien vers le fichier des décisions : le propriétaire les juge en testant, et un renversement passe par une question P ou D, comme pour toute décision M.
- Le mode s'écrit au journal (§4) à l'ouverture. Le propriétaire peut en changer en cours de vague en le disant ; le journal le note.

### 6.4. Ajouter un biome : la marche

Écrite à l'entrée du Cimetière (vague 2, C39) ; **les vagues 3 à 5 la suivent.** L'art est fini et validé (§5). Aucun code ne change, sauf pour les mécanismes des boss, livrés avant elle. Les étapes 1 à 6 tiennent en **un seul commit** : un lieu sans boss, ou un boss sans lieu, fait échouer le chargement.

**1. Compter avant d'écrire.** Les créatures de chaque lieu, par tier, une partagée comptant dans chacun des siens :

```
python -c "import json,glob,collections as c; e=[json.load(open(f,encoding='utf-8')) for f in glob.glob('assets/data/enemies/*/enemy.json')]; print(sorted(c.Counter((l,x['tier']) for x in e for l in x.get('locations',[])).items()))"
```

- **La Forêt garde au moins trois créatures par tier** jusqu'à la vague 5 (M39) ; la règle est tombée avec le repli (M94, M108), et la Forêt en a 7, 5, 3, 2 et 2 depuis les Abysses. Après la vague 2 : 8, 5, 5, 4 et 3, du tier 1 au tier 5. Au tier 5 elle est au minimum : le Donjon et les Enfers peuvent y partager une créature, pas la lui prendre. Après la répartition du Donjon (M52) : 7, 5, 3, 3 et 3 ; les Enfers ne peuvent plus que partager, aux tiers 3 à 5, et partagent tout (M73) : la Forêt ne change pas.
- **Le jeu ne signale pas un lieu sans créature ordinaire** : M19 fait venir toutes les autres d'ailleurs. Trois espèces ne suffisent pas non plus. Le Cimetière en a 5, 3, 3, 2 et 2 ; le Donjon en a 4, 3, 3, 2 et 2 (M54) ; les Enfers en ont 3, 2, 3, 2 et 2 (M73, M74).
- Un invocateur reste dans un lieu où vit son invoqué.

**2. Le lieu**, dans `assets/data/locations/<id>/`, où `<id>` est celui de `loop.order` (`dungeon`, `hell`, `abyss`) :

- `location.json` : `id`, `name_fr`, `name_en`, rien d'autre. **Un lieu porte son article** (« Le Cimetière », « The Graveyard »), parce que son nom se lit seul, dans le titre et l'annonce ; **un boss n'en a pas** (« Fossoyeur »).
- `combat.png`, obligatoire, exporté depuis `art_src/tools/` :
  `python export_jeu.py ../decors/<lieu>/arene/<décor>.aseprite ../../assets/data/locations/<id>/combat.png --taille 640x360`
- Tout autre fichier est refusé, sauf les images facultatives `rest.png`, `shop.png`, `event.png`, `relic_exchange.png` et `forge_fusion.png`. Sans elles, ces écrans gardent leur fond habituel ; aucun lieu n'en a pour l'instant.

**3. Les trois boss**, un dossier chacun dans `assets/data/enemies/<id>/` :

- `enemy.json` avec `"boss": "<lieu>"`. Sont refusés : `tier`, `place`, `locations`, `xp`, `gold`.
- `sprite.png` et `sprite_shadow.png`, puis `head.png`, la tête du nœud de la carte :
  `python export_jeu.py ../sprites/<source>.aseprite ../../assets/data/enemies/<id>/sprite.png --calques Créature --taille <LxH>`
  De même pour l'ombre, avec `--calques Ombre`. La tête ajoute `--tete X0,Y0,X1,Y1`, et `--eclaircir F` si elle est trop sombre. Les cadres de chaque boss livré sont au [README des outils](../../../art_src/tools/README.md) ; ajoute-y les tiens.
- Une pièce ou un invoqué du boss est un ennemi `"summonedOnly": true`, sans `locations`. Une image découpée d'une autre (la cloche du Sonneur, `creature_sonneur_cloche.py`) se refait si le sprite change.

**4. Les créatures ordinaires.** Les nouvelles ont leur dossier : `sprite.png`, `sprite_shadow.png`, et un `enemy.json` avec `tier` et `locations`. Celles qui déménagent ou se partagent changent de `locations`. Deux oublis passent sans bruit : `critChance` absent vaut 0, et un sprite de tier 2 à 5 n'a sa règle stricte que s'il est ajouté à `canvasByTier` (étape 6).

**5. Ouvrir le lieu.** Son id est dans `loop.order`, dans `assets/data/encounters.json`, et son dossier entre dans le même commit : un biome de l'ordre sans dossier fait échouer le chargement (M108). Puis, à la racine :

```
dart run tool/sync_assets.dart
dart run tool/sync_assets.dart --check
```

**Un dossier non déclaré dans `pubspec.yaml` marche en développement et disparaît du build sans bruit.**

**6. Relever les tests**, dans `test/unit/`. Compter les **images**, pas les dossiers : sprite, ombre, images de phase ou de mouvement, pièces.

| Test | Ce qui s'y relève |
|:---|:---|
| `real_bundle_load_test` | Le nombre de fichiers d'entité, d'ennemis et de lieux ; les listes nommées de créatures, de têtes et de décors |
| `audio/audio_catalogue_test` | Le nombre de fichiers et d'ennemis |
| `flame_image_prefix_test` | Le nombre d'images |
| `enemy_phase_data_test` | La liste des ennemis à phases |
| `enemy_intent_test` | Les listes nommées, et les pièces sans intention |
| `referential_integrity_test` | Le canevas d'un sprite de tier 2 à 5, dans `canvasByTier`. Il refuse un pixel à demi transparent et une ombre qui n'atteint pas le sol, les 12 dernières rangées : **à contrôler dès la validation du sprite** ; les deux écarts admis y sont nommés |

`build/unit_test_assets` n'est jamais purgé : après avoir supprimé ou renommé une entité, effacer ce dossier, sinon elle compte encore.

**7. Vérifier, dans l'ordre.** `dart analyze`, `flutter test`, puis `flutter build web`, **et jouer ce build** : lui seul montre un dossier oublié. En run de debug, sur la carte, onglet « Run » : « Aller a l'acte (regenere la carte) », puis le bouton du biome, puis ceux de ses trois boss. Au-delà de l'acte 5, la place du lieu est tirée au sort : passer par le bouton du biome. Voir aussi un acte 6 à 10, où les biomes se mêlent (M18).

**8. Remettre l'art à jour.** Les briefs disent « en jeu », la table du §5 aussi ; `python index_art.py`, depuis `art_src/tools/`, si une image de `art_src` a changé.

---

## 7. La clôture

Une session sans version ni code, après le tag de la dernière vague, sur le modèle de l'orchestration §8.9 : le bilan du [suivi](../../suivi_vagues_chantier/biomes.md), l'en-tête et le journal de ce fichier, `memory-bank-sync`, les lignes P-10, P-11 et P-12 de la ROADMAP, les leçons de méthode à léguer.

---

*Chantier des biomes. Ce répertoire fait foi pour le déroulé ; le cadrage pour les décisions.*
