# Chantier — le bestiaire, de `0.6.1` à `0.7.0`, vague par vague

> **Statut** : programme écrit le 22/11/2026 avec le propriétaire (décisions B45 à B52 et B59 à B61 du [cadrage](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.5), **révisé le 23/11 après l'audit du chantier** (B62 à B79, §1.7 ; B80 le 24/11), **puis les 27 et 28/11 sur l'étude du plateau sans fond ni cadre** (B94 à B113, §1.10, complétées par B114 à B117 le 29/11, puis par B118 à B127 le même jour, §1.11) : la vague 3 reçoit une seconde partie, la mise en scène, sous sa version (B99). Dix vagues, de `0.6.1` à `0.7.0`. Les vagues 2 à 6, 8 et 9 ont leur fiche, et la seconde partie de la vague 3 la sienne ; celle de la vague 7, la difficulté, attend son cadrage ; celle de la vague 10, les boss, est à écrire.
>
> **Ce répertoire fait foi pour le déroulé du chantier** : l'ordre des vagues, ce que chacune livre, sa version, son état. **Les décisions de conception n'y sont pas** : leur source de vérité est le cadrage, §1 (B1 à B127). Ce répertoire les cite sans les recopier ; en cas d'écart, le cadrage a raison sur le *quoi*, ce répertoire sur le *comment* et le *quand*. Le cadrage nomme les tiers ; **seul ce fichier leur donne un numéro de vague et une version**.
>
> **La méthode** est celle du chantier précédent — [ADR-102](../../.obsidian_vault/_adr/), ADR-103, [ADR-108](../../.obsidian_vault/_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md), ADR-113 et les amendements d'[ADR-120](../../.obsidian_vault/_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 — avec le cycle, les gabarits, l'arbre de décision et les garde-fous du [fichier d'orchestration](../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) §3 à §6. **Son journal et ses fiches sont remplacés par ceux de ce répertoire** ; partout où il dit « le brainstorm v3 » et « D1 à D76 », lire « le cadrage » et « B1 à B74 ». Autonomie `strict` par défaut. R31 (pas de spec séparée) ne s'applique pas, sauf si une fiche le dit.

| Fichier | Ce qu'il tient |
|:---|:---|
| Ce `README.md` | Les vagues, l'ordre, les états transitoires, le journal, le prompt de lancement |
| [`catalogue_mecanismes.md`](catalogue_mecanismes.md) | Tout ce qu'un ennemi peut savoir faire, et la vague qui le construit — ou « au catalogue » |
| [`catalogue_ennemis.md`](catalogue_ennemis.md) | Tous les ennemis du programme, tier par tier : leur famille, leurs valeurs, leurs intentions, leurs mécanismes, et **si leur sprite est livré** (B65) |
| [`vague_2_visuel.md`](vague_2_visuel.md) · [`vague_3_socle.md`](vague_3_socle.md) · [`vague_3bis_mise_en_scene.md`](vague_3bis_mise_en_scene.md) · [`vague_4_tier_1.md`](vague_4_tier_1.md) · [`vague_5_tier_2.md`](vague_5_tier_2.md) · [`vague_6_tier_3.md`](vague_6_tier_3.md) · [`vague_7_difficulte.md`](vague_7_difficulte.md) · [`vague_8_tier_4.md`](vague_8_tier_4.md) · [`vague_9_tier_5.md`](vague_9_tier_5.md) | Une fiche par vague : ses prérequis, ce qu'elle livre, ce que sa spec doit fixer, les pièges relevés à l'audit |

---

## 0. Pour la session qui ouvre ce répertoire

**Tu es l'orchestrateur d'une vague. Une session, une vague, un orchestrateur.**

1. Lis `CLAUDE.md`, ce fichier en entier, le cadrage en entier, les deux catalogues, puis la fiche de ta vague.
2. **Trouve ta vague** comme le fichier d'orchestration §0.2 le dit, avec les motifs `'*feat/v0.6.*' '*feat/v0.7.*'` : sans branche de vague non fusionnée, ta vague est la première ligne du journal (§4) à l'état « à faire » ; une branche existante est une reprise ou une correction.
3. **Vérifie ses prérequis** (la section « Prérequis » de sa fiche) : les sprites livrés — toutes les lignes de son tier à ✅ au [catalogue des ennemis](catalogue_ennemis.md) —, les questions du propriétaire répondues. **Un prérequis manquant arrête la session avant la branche** : dis lequel, n'écris rien.
4. Passe la porte d'entrée (orchestration §3.1, plus celle de la fiche), déroule le cycle (§3) en déléguant (§4), arbitre selon §5, respecte §6, arrête-toi à la porte de sortie (§3.9).

**Ce répertoire doit être dans `main` avant qu'une vague ne s'ouvre** : la porte d'entrée part de `main`, et le prompt ci-dessous le lit de là.

**Le prompt qui lance une vague** — le même pour toutes, à coller dans une session neuve :

````
Tu travailles dans le dépôt Hero's Draft (Flutter, Flame, Riverpod, 100 % data-driven). Lis `CLAUDE.md` d'abord, puis `docs/chantier_bestiaire/README.md` en entier : ce répertoire fait foi pour le déroulé du bestiaire, le cadrage qu'il cite pour ses décisions. Tu es l'orchestrateur d'une vague : trouve laquelle comme son §0 le dit, vérifie ses prérequis, puis déroule son cycle en orchestrant des sous-agents — la délégation est demandée, y compris par un workflow si tu en as l'outil —, arbitre seul selon le §5 du fichier d'orchestration, respecte ses garde-fous (§6) et arrête-toi à la porte de sortie. Réponds et écris en français.
````

La session de correction garde le prompt de l'orchestration §3.10, en remplaçant le chemin du fichier d'orchestration par celui de ce `README.md`.

---

## 1. Les vagues et les versions

| Vague | Version | Ce qu'elle livre | Ce que le joueur voit | Branche | Fiche |
|:---:|:---|:---|:---|:---|:---|
| **1** | **`0.6.1`** | L'interface des ennemis | Le panneau des intentions, la barre de PV et son voile, la fiche de l'ennemi, les languettes | `feat/v0.6.1-interface-des-ennemis` | [cadrage §4.2](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) |
| **2** | **`0.6.2`** | **Le visuel** : le cadre de tier, la règle d'échelle (B72), les fonds de fenêtre, le décor de combat, la couture de lieu (B66) | Chaque ennemi dans un cadre qui dit son tier, sur un fond de forêt, devant un décor de forêt redessiné | `feat/v0.6.2-cadres-et-decors` | [vague 2](vague_2_visuel.md) |
| **3** | **`0.6.3`** | **Le socle** : le langage des intentions (B1), seul (B62) | Rien de neuf : les ennemis frappent comme avant | `feat/v0.6.3-langage-des-intentions` | [vague 3](vague_3_socle.md) |
| **3 bis** | **`0.6.3`** | **La mise en scène** (B99 à B117) : les ennemis sur le décor, sans fond ni cadre, en arc autour du héros ; l'interface sans panneau ; les deux fiches | Les ennemis posés sur la forêt autour du héros, la marque de leur tier sur leur barre, une main qui se range au bas de l'écran | `feat/v0.6.3-langage-des-intentions`, la même | [vague 3 bis](vague_3bis_mise_en_scene.md) |
| **4** | **`0.6.4`** | **Le tier 1** : ses mécanismes, dont la riposte (B71), sept ennemis neufs, le Gobelin qui vole | Des ennemis de début de partie qui empoisonnent, gèlent, brûlent, volent, esquivent, se soignent en mordant, des slimes qui marquent celui qui les frappe, et des rats qui viennent par deux | `feat/v0.6.4-bestiaire-tier-1` | [vague 4](vague_4_tier_1.md) |
| **5** | **`0.6.5`** | **Le tier 2** : la meute du Rat alpha, l'invocation, l'aura, le perce-armure, plusieurs coups, le choix d'intention (B70) | Un chef de meute qui appelle ses rats, des ennemis qui affaiblissent et qui rongent l'armure, un ennemi dont le cycle ne se devine plus | `feat/v0.6.5-bestiaire-tier-2` | [vague 5](vague_5_tier_2.md) |
| **6** | **`0.6.6`** | **Le tier 3** : les phases | Des ennemis qui changent de comportement quand ils faiblissent, un nécromancien qui relève des squelettes | `feat/v0.6.6-bestiaire-tier-3` | [vague 6](vague_6_tier_3.md) |
| **7** | **`0.6.7`** | **La refonte de la difficulté** (B64, B69) : sa formule, sa mise à l'échelle | À dire par son cadrage | `feat/v0.6.7-difficulte` | [vague 7](vague_7_difficulte.md) — attend son cadrage |
| **8** | **`0.6.8`** | **Le tier 4** : l'ouverture du tier, viser un allié, le soutien | Des élémentaires, un chevalier que l'armure n'arrête pas, un chaman qui soigne ses alliés | `feat/v0.6.8-bestiaire-tier-4` | [vague 8](vague_8_tier_4.md) |
| **9** | **`0.6.9`** | **Le tier 5** : les dégâts différés, le soin de soi | Des quasi-boss : une marque qui frappe plus tard, un dragon qui enrage | `feat/v0.6.9-bestiaire-tier-5` | [vague 9](vague_9_tier_5.md) |
| **10** | **`0.7.0`** | **Le tier boss** (B47) | De vrais boss | à fixer | **à écrire** |

**Après `0.7.0`** : les lieux (biomes, P-12 — B69), dont la couture est posée en vague 2 et dont le système attend un cadrage propre ; et ce que le catalogue garde sans vague.

**Dans une vague, tout se déroule en série** : la spec ou le plan suivant s'écrit sur le code que le précédent a laissé sur la branche (orchestration §1).

---

## 2. Pourquoi cet ordre

- **Le visuel d'abord** (B61) : chaque sprite neuf se valide sur son vrai fond, dans son cadre ; la demi-place du Rat et la meute s'écrivent une seule fois, sur le placement définitif, où la largeur d'une carte suit son tier ; chaque vague d'ennemis se teste sur l'aspect final. Les cinq cadres se dessinent avant la vague (B81) ; seul celui des boss attend les boss.
- **La mise en scène dans la vague 3** (B99) : les raisons de B61 tiennent toujours, mais le placement de la vague 2 n'était pas définitif. Le plateau passe avant le tier 1, pour que la demi-place, les six places et la meute s'écrivent une seule fois, sur l'arc, et que chaque sprite neuf se valide dans le vrai jeu. La vague 3 n'étant pas taguée, elle la reçoit sous sa version : aucune autre version ne bouge.
- **Le socle seul, ensuite** (B62) : tout effet d'ennemi s'écrit dans le langage de B1, et rien ne migre deux fois. Il ne demande aucun sprite : il se code pendant que les neuf sprites du tier 1 se produisent, au lieu de les attendre.
- **Un tier par vague, et ses seuls mécanismes** (B45, B46). Chaque vague construit ce dont ses ennemis se servent, les branche, et le propriétaire les teste en jeu sur ces ennemis-là. Un mécanisme sans ennemi reste au catalogue : rien ne se construit qui ne se voie pas.
- **Le tier 2 avant le tier 3** : le Nécromancien du tier 3 invoque avec le mécanisme de la meute, et le Chevalier déchu perce l'armure avec celui du Voleur des cryptes.
- **Le tier 3 avant le tier 5 et les boss** : les phases, que l'Ogre étrenne, servent la rage du Dragon juvénile et sont le socle d'un boss (P-09).
- **Les ennemis d'aujourd'hui évoluent en chemin** (B48) : le Gobelin au tier 1, le Squelette au tier 2, l'Orc au tier 3. Aucune vague ne leur est consacrée.
- **La difficulté après le tier 3, avant le tier 4** (B69) : après, parce qu'elle se règle sur des ennemis qui existent, qui portent des effets et que le propriétaire a joués ; avant, parce que les tiers 4 et 5 s'ouvrent aux actes 16 et 21, là où la formule d'aujourd'hui tient le moins bien — un budget qui croît en ligne droite face à des prix qui croissent en puissance. Les construire d'abord, ce serait fixer leurs valeurs deux fois.
- **Les lieux après les boss** (B69) : leur système n'est pas conçu, et son coût est dans l'art — un décor et trois fonds de fenêtre par lieu.

---

## 3. Les états transitoires

| Frontière | État transitoire | Réglé par |
|:---|:---|:---|
| `0.6.2` → `0.6.3` | Les anciens sprites, des cartes peintes de 1696 × 2528 au rapport de la fenêtre, s'affichent dans les cadres de la vague 2 (B75) | La mise en scène (B100, B101, B114) : le Slime, le Gobelin, le Squelette et l'Orc neufs |
| `0.6.3` | Le langage des intentions existe, et seules les trois intentions d'aujourd'hui s'y écrivent | Voulu (B62) : la vague 4 |
| `0.6.4` | Le Rat existe seul, sans alpha ni meute : deux rats pour une place, jamais d'invocation | Voulu (B50) : la vague 5 |
| `0.6.3` → `0.6.9` | Un mécanisme du catalogue n'existe pas avant la vague qui le construit : le format d'intention de la vague 3 doit pouvoir les recevoir, et dit ce qu'il suppose de ceux dont la forme n'est pas tranchée | La spec de la vague 3 (sa fiche, point 1) |
| `0.6.4` → `0.6.6` | Les ennemis neufs entrent avec la formule d'aujourd'hui — le budget d'un combat, +6 par effet (B58). À stats brutes, ceux du tier 1 sont plus faibles que le Slime et le Gobelin : la difficulté peut baisser en début de partie | La refonte de la difficulté, en `0.6.7` |
| `0.6.6` → `0.6.9` | Les phases existent pour les ennemis ; les boss restent des ennemis ordinaires à ×3 en PV et ×3 en dégâts | Le tier boss, en `0.7.0` |
| jusqu'à `0.6.7` | Le tier le plus haut reste 3 (`maxTierAuthored`) | La vague 8 l'ouvre à 4, la vague 9 à 5 |
| `0.6.2` → après `0.7.0` | Un seul lieu : un décor de combat et un thème de fond de fenêtre pour tout le jeu (B66) | Les lieux, après `0.7.0` |

---

## 4. Le journal

| Vague | Version | Branche | Spec | Plan | Tests | État |
|:---|:---|:---|:---|:---|:---|:---|
| 1 — l'interface des ennemis | `0.6.1` | `feat/v0.6.1-interface-des-ennemis` | [spec](../superpowers/specs/2026-11-21-p05-interface-des-ennemis-design.md) — quatre tours | [plan](../superpowers/plans/2026-11-21-p05-interface-des-ennemis.md) — trois tours | 1866 → 1935 → **1939** (correction C1) | **fusionnée le 22/11** par la PR #57 (`32e2ad46`), **taguée `v0.6.1`** · [compte rendu](../superpowers/reports/2026-11-22-bestiaire-vague-1-compte-rendu.md) · [tests manuels](../superpowers/reports/2026-11-22-bestiaire-vague-1-tests-manuels.md) — **close**, constatée le 25/11 à la porte d'entrée de la vague 2 (CI de `main` et release `v0.6.1` vertes) |
| 2 — le visuel | `0.6.2` | `feat/v0.6.2-cadres-et-decors` | [spec](../superpowers/specs/2026-11-25-p05-cadres-et-decors-design.md) — deux tours, « prête » | [plan](../superpowers/plans/2026-11-25-p05-cadres-et-decors.md) — deux tours, « prêt » | 1939 → 2023 → 2030 → 2040 → 2044 → 2048 → **2051** | **livrée sur branche le 25/11**, corrigée le même jour (B90 et B91, la taille des ennemis ; B92, celle des languettes ; B93, la rangée sous la barre du haut), après un arrêt à la spec levé le même jour par B83 à B89 ([fiche](vague_2_visuel.md)) · [compte rendu](../superpowers/reports/2026-11-25-bestiaire-vague-2-compte-rendu.md) · [tests manuels](../superpowers/reports/2026-11-25-bestiaire-vague-2-tests-manuels.md) — **fusionnée le 25/11** par la PR #62 (`d45ae32f`), **taguée `v0.6.2`** le 26/11 — **close**, constatée le 27/11 à la porte d'entrée de la vague 3 (CI de `main` et release `v0.6.2` vertes) |
| 3 — le socle | `0.6.3` | `feat/v0.6.3-langage-des-intentions` | [spec](../superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md) — deux tours, « prête » | [plan](../superpowers/plans/2026-11-27-p05-langage-des-intentions.md) — deux tours, « prêt » | 2051 → **2124** | **livrée sur branche le 27/11**, sans arrêt : spec en deux tours, « prête » ; plan en deux tours, « prêt », la bascule rejouée dans un clone ; SDD en quatre tâches et la vérification finale, revue d'ensemble « prête à fusionner » et sa passe de correction ; le jeu vu identique à la `0.6.2` dans le jeu lancé · [compte rendu](../superpowers/reports/2026-11-27-bestiaire-vague-3-compte-rendu.md) · [tests manuels](../superpowers/reports/2026-11-27-bestiaire-vague-3-tests-manuels.md) — **testée et validée par le propriétaire le 28/11** (24 tests sur 24) ; la PR, la fusion et le tag attendent la mise en scène, sa seconde partie (B99) |
| 3 bis — la mise en scène | `0.6.3` | `feat/v0.6.3-langage-des-intentions`, la même | [spec](../superpowers/specs/2026-11-29-p05-mise-en-scene-design.md) — quatre tours, prête sur l'accord du propriétaire | [partie 1](../superpowers/plans/2026-11-29-p05-mise-en-scene-partie-1.md) — deux tours, « prêt » ; [partie 2](../superpowers/plans/2026-11-29-p05-mise-en-scene-partie-2.md) — trois tours, « prêt », les tâches à risque rejouées dans un clone | 2124 → 2196 → **2161** | **en cours** — `partie 2 · 3.5 · fait` le 30/11 : douze tâches par SDD, chacune revue et approuvée (tours de correction aux Tasks 5, 7, 9), le plateau vide à l'ouverture trouvé au jeu lancé et corrigé, revue d'ensemble « prête après corrections » et sa correction ; `partie 2 · 3.4 · fait` le 30/11 ; `partie 1 · 3.5 · fait` le 29/11 : six tâches par SDD, chacune revue et approuvée, revue d'ensemble « prête pour la partie 2 » ([compte rendu](../superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md), ouvert) ; `partie 1 · 3.4 · fait` ; `3.3 · fait` le 29/11 (V4-1 corrigé sur l'accord du propriétaire) ; arrêtée le 29/11 après le tour 3, levée le même jour (ligne « Arrêts », B118 à B127), puis arrêtée de nouveau après le tour 4 (0/1/2/2, V4-1) ; tour 1 complet par trois vérificateurs, 0/10/29/6 ; tour 2 différentiel, 0/1/6/2 ; tour 3 différentiel, 0/1/0/4 ; tous corrigés sauf V3-1 ; `3.2 · fait` le 29/11 : porte d'entrée passée (prérequis 1 à 6 de la [fiche](vague_3bis_mise_en_scene.md) constatés ; arbre rangé — `docs/.obsidian/workspace.json` en `stash` « vague 3bis ouverture 29/11 », B117 commitée ; `dart analyze` propre, 2124 tests verts ; Superpowers 7.0.0 `bb92a77`, Claude Code 2.1.319). Le catalogue des ennemis passe le Squelette et l'Orc à ✅ 29/11, comme leurs briefs le tracent |
| 4 — le tier 1 | `0.6.4` | `feat/v0.6.4-bestiaire-tier-1` | — | — | — | à faire — attend la vague 3 avec sa mise en scène (sa fusion et son tag) et ses prérequis |
| 5 — le tier 2 | `0.6.5` | `feat/v0.6.5-bestiaire-tier-2` | — | — | — | à faire — attend la vague 4 et ses prérequis |
| 6 — le tier 3 | `0.6.6` | `feat/v0.6.6-bestiaire-tier-3` | — | — | — | à faire — attend la vague 5 et ses prérequis |
| 7 — la difficulté | `0.6.7` | `feat/v0.6.7-difficulte` | — | — | — | à faire — attend la vague 6 et son cadrage ; fiche à compléter |
| 8 — le tier 4 | `0.6.8` | `feat/v0.6.8-bestiaire-tier-4` | — | — | — | à faire — attend la vague 7 et ses prérequis |
| 9 — le tier 5 | `0.6.9` | `feat/v0.6.9-bestiaire-tier-5` | — | — | — | à faire — attend la vague 8 et ses prérequis |
| 10 — le tier boss | `0.7.0` | — | — | — | — | fiche à écrire |
| la clôture | — | — | — | — | — | après la vague 10 : le bilan du [suivi](../suivi_vagues_chantier/bestiaire.md), et les lignes P-05, P-08, P-09 et P-15 de la ROADMAP |

**Arrêts** : la vague 1 en a eu deux, levés le 21/11 — voir le [cadrage, §4](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md). **La vague 2 est arrêtée le 25/11 à la spec**, après son tour 1 de vérification et sa correction : trois questions de classe D, qui ne se tranchent qu'en amendant B72 ou B79 — D1, les exemples de B72 (×4 en 1440p, ×6 en 4K) contredisent sa règle ; D2, la fiche ouverte au palier pair suivant (B72) ou doublée (B79) ; D3, le plateau sous le 1080p, où aucun palier pair ne tient — et trois de classe P : P2, le décor hors 16:9 ; P3, le tirage du fond de fenêtre ; P4, la carte du bord ouverte avec six cartes (non bloquante). Posées sur maquettes : <https://claude.ai/artifact/5fcccZZGtE1xJVW9eLtAAq> ; options et recommandations à la [spec](../superpowers/specs/2026-11-25-p05-cadres-et-decors-design.md) §1.3. **Levé le même jour** : le propriétaire répond aux six questions dans la session, toutes selon la recommandation — B83 à B89 du cadrage (§1.9) ; la spec les reprend, puis un tour 2 différentiel.

**La vague 3 bis est arrêtée le 29/11 à la spec**, après son troisième tour de vérification, pour deux motifs, en un seul arrêt (orchestration §3.3, §6). **Un constat moyen de classe T en autonomie `strict`** : V3-1, la main qui redescend quand le pointeur arrive sur le bas d'une carte remontée ; la correction recommandée et la forme d'un quatrième tour sont au [fichier de vérifications](../superpowers/specs/2026-11-29-p05-mise-en-scene-design-verifications.md), §3. **Dix questions de classe P sans réponse**, nées à l'écriture et à la vérification, chacune appliquée à titre provisoire selon la recommandation et marquée « (provisoire) » dans la spec (§1.3) : P1 les languettes du héros au-delà de trois ; P2 ce qui fait redescendre la main ; P3 ce que la maquette ne montre pas d'un médaillon ; P4 l'orbe et le sceau ; P5 le titre de la fiche du héros ; P6 les textes et les visuels du tutoriel ; P7 un écran plus large que 16:9, dont la fenêtre maximisée de 1080p ; P8 la place de l'infobulle d'une carte ; P9 le sceau inactif et sa confirmation ; P10 l'ordre visible des effets cumulés sur une silhouette. Options et recommandations : la spec §1.3, et le fichier de vérifications §2 ; posées sur maquettes, un cas réaliste et un pire cas chacune : [`docs/presentations/2026-11-29_vague_3bis_questions_p/`](../presentations/2026-11-29_vague_3bis_questions_p/index.html), publiée en privé, <https://claude.ai/artifact/2nWXsXEVwVq9YHfGqit6t9>. **Levé le 29/11 par le propriétaire**, dans la session de la vague : « Oui, tout recommandé » — les dix recommandations, écrites au cadrage en B118 à B127 (§1.11), et la correction recommandée de V3-1, suivie d'un quatrième tour différentiel. Reprise dans la même session, sans `stash` neuf. **Second arrêt le même jour** : le quatrième tour, que la levée accordait, ne rend pas « prête » — 0/1/2/2 ; le moyen, V4-1 (classe T), est un point de test de la correction de V3-1, faux quand la carte est survolée ; les quatre autres sont corrigés. Sa correction recommandée est au fichier de vérifications, §3 ; **levé le même jour** : le propriétaire l'accepte et demande le plan sans cinquième tour (« Oui, puis le plan ») ; corrigé par l'orchestrateur, la règle de la main relue par le vérificateur du plan. Une question signalée D par le rédacteur, l'échelle de la fenêtre maximisée, a été reclassée et tranchée par l'orchestrateur (A23, sur B86 maintenue par B105). Aucune question de classe D.

---

## 5. Ce qui court en parallèle des vagues

- **Les sprites.** Une vague d'ennemis ne s'ouvre qu'une fois **tous** ses sprites livrés (B51) ; leur état se tient au [catalogue des ennemis](catalogue_ennemis.md) (B65), qui est la file de production : 33 sprites hors boss, aucun livré au 23/11. Ils se produisent par `/workflow-creature`, un ennemi à la fois, le propriétaire validant chaque étape ; le skill s'arrête au sprite, la vague fait l'ennemi. **C'est le chemin critique du chantier** : les neuf sprites du tier 1 se produisent pendant que les vagues 2 et 3 se codent ; ceux du tier 2 pendant la vague 4, et ainsi de suite. **Depuis le 27/11**, un sprite se produit sur la grille fine ×1 (B94) et se valide dans l'arc, sur les décors de son lieu (B97). **Les sprites de la mise en scène passent avant ceux du tier 1** : le Squelette refait et l'Orc détouré (B100), puis les trois héros détourés (B110).
- **Les cadres et le décor de la vague 2.** Les cinq cadres, une gravure épineuse ajourée (B81), sont produits le 24/11 dans `art_src/cadres/`, corrigés le 25/11 (B82) et validés le même jour par le propriétaire, avec les trois fonds de fenêtre de forêt (`art_src/fonds/forest/`). Son décor de combat de forêt, en 640 × 360 (B74) et en couleurs peintes (B80), est validé depuis le 24/11 (`art_src/decors/forest/combat/`). Ses questions étant toutes tranchées (B72 à B82), la vague 2 peut s'ouvrir. *Depuis le 28/11, les cadres et les fonds de fenêtre ne s'affichent plus (B101) : seuls l'écusson et les gemmes du tier passent sur la barre (B102). Les trois décors de combat sont refaits sur un gabarit de perspective commun (B111, B112), le 28/11, puis en arène ; la forêt du jeu est l'arène des pins (B116).*
- **Les questions du propriétaire.** Chaque fiche liste, sous « Prérequis », les questions visibles du joueur (classe P) à trancher avant l'ouverture, sur maquettes quand elles se voient. Elles se posent hors vague, dans une session de cadrage ; leurs réponses deviennent des décisions B du cadrage.
- **Le cadrage de la difficulté** (B64) : un brainstorm à tenir après la vague 6, sur les tests des tiers 1 à 3. Il donne sa matière à la vague 7.
- **Le cadrage des boss**, avant la fiche de la vague 10 ; et celui des lieux, pour après `0.7.0`.
