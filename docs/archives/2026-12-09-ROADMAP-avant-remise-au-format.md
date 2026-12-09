# Archive — `docs/ROADMAP.md` avant la remise au format du 2026-12-09

Copie **verbatim** de la ROADMAP juste avant que ses lots livrés soient réduits à une ligne et un lien. Les liens relatifs pointaient depuis `docs/`.

---

# 🗺️ Roadmap Priorisée — Hero's Draft

**Date de rédaction** : 31 juillet 2026
**Version du projet au moment de la rédaction** : v3.5.1 (ADR-073) — branche `main`, arbre propre
**Périmètre** : consolidation de **toutes** les améliorations documentées à ce jour (8 brainstorms de `docs/possible_upgrades/`, `backlog_and_roadmap_report_22072026.md`, `progress.md` §3-§5, `upgrade_ideas.md`, audit de dette non documentée du 24/07)
**Nature du document** : document de pilotage réutilisable — **source unique du « reste à faire »**. Il remplace `backlog_and_roadmap_report_22072026.md` (archivé), ainsi que les anciens §3 et §4 de `progress.md` (archivés). Maintenu par le skill `memory-bank-sync` : tout chantier livré y est coché dans la même passe.

---

## 0. Comment lire ce document

### Échelle d'effort
`1 jour` ≈ une session de travail focalisée complète (spec → plan TDD → implémentation → revue → `dart analyze` propre), au rythme réellement observé sur ADR-069 → ADR-073. Les estimations **excluent la production d'assets** (sprites, illustrations, sons), qui est signalée séparément quand elle existe — c'est presque toujours le vrai chemin critique.

### Échelle de difficulté
| Note | Signification |
|:---:|:---|
| ★☆☆☆☆ | Édition de données ou correctif localisé, aucun risque architectural |
| ★★☆☆☆ | Code isolé, patterns existants réutilisés tels quels |
| ★★★☆☆ | Touche plusieurs couches, ou demande une décision de design non tranchée |
| ★★★★☆ | Modifie un chemin critique existant, ou introduit un système nouveau |
| ★★★★★ | Nouvelle architecture transverse, calibration longue, risque de régression étendu |

### Échelle d'apport
🔥🔥🔥 = transforme l'expérience ou débloque plusieurs chantiers · 🔥🔥 = gain net et visible · 🔥 = confort, polish ou hygiène

---

## 1. Vue d'ensemble

```mermaid
pie title Répartition de l'effort restant estimé (~91 jours)
    "S — Fondations bloquantes (11j)" : 11
    "A — Contenu & feel à fort impact (20j)" : 20
    "B — Systèmes structurants (25j)" : 25
    "C — Équilibrage (9j)" : 9
    "D — Dette technique (12j)" : 12
    "E — Confort & polish (14j)" : 14
```

> [!NOTE]
> Seul le **Tier D** a été re-vérifié contre le code (le 2026-08-04) ; il est passé de 16 à
> 12 jours. Les cinq autres tiers portent encore les estimations du 31/07, non re-mesurées.
> Le Tier S a été ponctuellement recontrôlé à cette date et s'est révélé exact.

> [!WARNING]
> **Le camembert et le total de ~91 jours sont antérieurs au programme P-40→P-44** (ajouté le
> 2026-08-07) et ne l'incluent pas. Le solde net n'est pas calculable en l'état : P-41 était chiffré
> (5-7 j), chiffrage **caduc** depuis sa re-vérification du 2026-09-16, qui a doublé son périmètre et
> l'a découpé en quatre lots à chiffrer chacun dans son plan, plus un chantier frère, P-49 ; P-40 était chiffré aussi (1-1,5 j à l'origine ; **clos le 2026-09-15**, bloc 2 fusionné dans `main` le
> 2026-09-15 par la PR #37), mais **P-42, P-43 et P-44 attendent leur spec** *(redécoupés le 2026-10-01 : ils se livrent par vagues, une spec par lot — §4)*, tandis que P-18
> et P-20 sortent du Tier C par redistribution. Recalculer l'ensemble à la prochaine passe de
> re-priorisation, pas avant — un total partiellement mis à jour serait plus trompeur que celui-ci.

**Dépendances structurantes** (ce qui bloque quoi) :

```mermaid
graph TD
    P01["P-01 pubspec resync ✅ clos"] --> P04["P-04 CI/CD ✅ livré"]
    P02["P-02 Assainissement pioche ✅ livré"] --> B18[Mots-clés de deck]
    P02 --> B19[Effets interactifs]
    P02 --> B20[Malédictions ennemies]
    P05[P-05 Bestiaire + langage des intentions] --> P14[P-14 Variantes d'Élite]
    P05 --> P15[P-15 Tiers 2-5]
    P06[P-06 P0 animations] --> P07[P-07 P1 juice]
    P06 --> P08["P-08 Cadre ennemi ✅ clos"]
    P10[P-10 Finale + VictoryScreen] --> P11[P-11 Historique des runs]
    P11 --> P13[P-13 Méta-progression]
    P09[P-09 Boss multi-phases] -.mécanisme de seuil HP réutilisable.-> P10
    P40["P-40 Nettoyage héros & cartes ✅ clos"] -.annule un tiers de.-> P26[P-26 Lot d'hygiène]
    P41[P-41 Identité de classe] -.son lot A précède.-> P49[P-49 Passifs partagés]
    P49 -.précède le lot B de.-> P41
    P41 --> P43["P-43 Économie unifiée ✅ clos"]
    P43 --> P42["P-42 Catalogue par lots de passif ✅ clos"]
    P43 --> P44["P-44 Profondeur — lot 1 ✅, livré avec la tranche 1 de P-42"]
    P44 -.statuts proportionnels du lot 1, relus.-> P53["P-53 Charges élémentaires ✅ clos"]
    P53 -.précède la tranche 3.-> P42
    P05 -.lots 2 à 4 de P-44.-> P44
    P49 -.pose le point d'accès aux passifs.-> P13
    P41 -.pose la chaîne de migration.-> P13
```

---

## 2. Tier S — Fondations bloquantes *(≈ 11 jours)*

*Ce qui débloque le reste, corrige des règles cassées, ou comble le trou le plus criant. À faire avant tout ajout de contenu.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| ~~**P-01**~~ | ~~**Resynchroniser `pubspec.yaml`** (`0.1.0+1` → `0.4.7+1`) sur `patch_notes.json`~~ ✅ **Livré le 2026-08-03** — désormais maintenu automatiquement par le skill `patch-notes-writer` | — | — | — |
| ~~**P-02**~~ | ~~**Assainissement du système de pioche**~~ ✅ **Livré et validé le 2026-08-06** (code + playtest) — voir [ADR-078](../.obsidian_vault/_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md) | — | — | — |
| ~~**P-03**~~ | ~~**Système audio**~~ ✅ **Livré le 2026-08-25, publié en `0.5.0`** — moteur data-driven complet (directeur central, chaîne de repli à 4 niveaux, musique par scène, réglages persistés) et **31 bruitages sur 31** posés ; les 4 musiques sortent vers **P-46** — voir [ADR-082](../.obsidian_vault/_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md) | — | — | — |
| ~~**P-04**~~ | ~~**CI/CD GitHub Actions**~~ ✅ **Livré le 2026-08-20** en deux lots (chaîne CI/CD puis site vitrine), publié en `0.4.8` — voir [ADR-079](../.obsidian_vault/_adr/ADR-079-chaine-de-release-declenchee-par-tag-et-garde-fou.md) et [ADR-080](../.obsidian_vault/_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md) | — | — | — |

### P-01 — Resync de version
> [!NOTE]
> ✅ **Clos le 2026-08-03.** La resynchronisation a été faite, et la propriété du numéro de version est désormais portée par le skill `.claude/skills/patch-notes-writer/SKILL.md`, qui l'écrit simultanément dans `patch_notes.json`, `pubspec.yaml` et `site/_site/versions.json`. L'écart ne peut plus se recreuser.

*Diagnostic du 31/07/2026, conservé tel quel pour mémoire — le chantier est clos depuis (voir la note ci-dessus) :* « Cinq minutes de travail, mais **prérequis bloquant strict** de P-04 : le job `verify-version` compare le tag git à `pubspec.yaml` et échoue systématiquement tant que l'écart `0.1.0` / `0.4.7` subsiste. À faire immédiatement, indépendamment du reste. »

### P-02 — Assainissement de la pioche
> [!NOTE]
> ✅ **Livré le 2026-08-06** (branche `feat/p02-assainissement-pioche`, 8 commits TDD,
> 230/230 tests au vert, `dart analyze` propre). Conception et arbitrages :
> [ADR-078](../.obsidian_vault/_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md).
> Deux écarts au diagnostic ci-dessous, tranchés en conception :
> `maxHandSize` est devenue une **constante** (`GameConstants.maxHandSize = 10`) et non une
> statistique, l'arithmétique du deck actuel rendant une relique dessus statistiquement
> invisible — la relique livrée (`scholars_satchel`) cible donc `RunState.cardsPerTurn` ;
> et le chantier a produit **18 tests neufs plus 2 réécrits**, non 6.
>
> ✅ **Playtest de validation passé le 2026-08-06.** Le chantier est clos : la base de
> difficulté est désormais stable et **P-16 peut démarrer dessus**.

*Diagnostic du 31/07/2026, conservé tel quel pour mémoire — le chantier est livré depuis (voir la note ci-dessus) :*

**Ce que ça corrige** : `drawCards()` ne remélange jamais la défausse — une carte « Piocher 2 » avec pioche vide ne fait *rien*, silencieusement. Trois cartes du pool et la rune `quick` sont donc non fiables aujourd'hui. S'ajoutent : le seuil de remélange `< 5` qui détruit la capacité à compter son deck (compétence centrale du genre), l'absence de limite de main, un mélange non déterministe qui rend les tests de séquence inécrivables, `_turnCount` dupliqué (bug d'affichage « Tour 1 » sur une partie rechargée), et 4 blocs de code mort (`temporaryCost`, `IntentType.debuffDeck`, `onEnemyDebuffDeck`, deck de secours codé en dur).
**Pourquoi si haut** : c'est le socle de tous les axes de profondeur futurs (mots-clés de deck, effets interactifs, malédictions ennemies) — les construire sur les règles actuelles reviendrait à empiler sur du bancal.
**Risque** : ★★★★☆ car le chantier déplace la pioche hors de `game_screen.dart`, soit le chemin le plus emprunté du jeu. L'ordre relatif `runController.startTurn()` / pioche doit être préservé à l'identique sous peine de décaler les reliques d'un tour. Effet de bord assumé : **la difficulté ressentie change** (remélange à sec) — à re-playtester.
**Livrable annexe** : 6 tests aujourd'hui inécrivables + une première relique interagissant avec le deck (`maxHandSize`).

### P-03 — Audio
> [!NOTE]
> ✅ **Livré le 2026-08-25, publié en `0.5.0` le 2026-09-01**, branche `feat/p03-systeme-audio`
> **fusionnée dans `main`** par la PR #30 — **37 commits**, re-comptés le 2026-08-25 après la fusion
> (`git log --no-merges da5bc34^1..da5bc34^2`). Conception et
> arbitrages : [ADR-082](../.obsidian_vault/_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md).
> Catalogue des moments et chaîne de repli : [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md).
> Architecture : [`_patterns/16-00`](../.obsidian_vault/_patterns/16-00-architecture-du-systeme-audio.md).
>
> **L'estimation d'origine (3-5 j) était sous-chiffrée : le chantier a réellement demandé
> 6-9 j hors sourcing.** L'écart tient à trois postes absents du chiffrage du 31/07 : la
> **musique** (le diagnostic ne portait que sur les bruitages, pas les 4 pistes par scène),
> l'**écran de réglages** (créé de zéro — aucun n'existait avant ce chantier), et le
> **mapping par données** (`assets/data/audio.json` piloté par une chaîne de repli à 4
> niveaux, plutôt que le catalogue codé en dur envisagé au 31/07). Détail du chiffrage par
> poste : `docs/superpowers/specs/2026-08-24-p03-systeme-audio-design.md` §14.
>
> **Le sourcing des bruitages est clos** : **31 posés sur 31** au 2026-08-29, chacun des
> 22 `GameMoment` a son son, le jeu n'est plus muet. Les bruitages sont passés en WAV, la
> musique reste en MP3 — motif dans
> [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.3, qu'ADR-082 déléguait
> déjà à cette fiche. État courant à la demande :
> `flutter test test/unit/audio/audio_sourcing_report_test.dart --reporter expanded`.
>
> **Une seconde passe a suivi la première écoute**, le moteur n'ayant jamais été entendu avant
> d'avoir des fichiers : latence de lecture, piste manquante bruyante, premier son de session
> perdu, et son de conséquence désynchronisé de son animation — voir
> [ADR-083](../.obsidian_vault/_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md).
>
> **Chantier clos.** `v0.5.0` est taguée sur `main` et déployée — les neuf jobs de
> `release.yml` au vert, web en ligne et zip Windows publié. Les 4 musiques sortent vers
> **P-46** (§3, Tier A) et la seconde passe de couverture et de mixage vers **P-47** (§7,
> Tier E), pour ne pas retenir la publication des bruitages. Le silence sur les scènes musicales reste
> le comportement voulu (ADR-082, D5), pas une régression.
>
> **Les bruitages sont en WAV, les musiques en MP3** depuis le 2026-08-28 — bascule décidée
> après que les 7 premiers bruitages ont été livrés en WAV. Motif et arbitrage :
> [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.3.
>
> Le **Jalon 1 « Socle »** (§9) est clos avec cette livraison.

*Diagnostic du 31/07/2026, conservé tel quel pour mémoire — le chantier est livré depuis (voir
la note ci-dessus) :* « Le plus gros gain de game feel par heure investie du projet », et la
recommandation n°1 de l'audit du 25/07, très loin devant toutes les autres. État vérifié le
31/07 : aucune dépendance audio dans `pubspec.yaml`, aucun `AudioService`, aucun fichier son —
seulement des `// TODO: Audio Hook` disséminés. Chantier identifié depuis la Phase 4 de la
roadmap de dette technique et jamais entamé. **Difficulté technique modeste** (★★★☆☆) :
`flame_audio` + un service central, les points d'accroche existent déjà (`onTick`/`onLand` du
carrousel de reliques, hooks du draft). **Le vrai coût est le sourcing** : ~15 bruitages + 4
musiques (menu, carte, combat, boss) à trouver, licencier et calibrer. Prévoir cette part en
parallèle du code.

### P-04 — CI/CD
> [!NOTE]
> ✅ **Clos le 2026-08-20.** Livré en deux lots : la chaîne CI/CD (trois workflows, garde-fou de version à trois fichiers, smoke test, annonce Discord) puis le site vitrine, publié en `0.4.8`. **Le périmètre a dépassé le chiffrage initial** : remplacer la page de sélection des versions maintenue à la main par un site piloté par la donnée n'était pas prévu au 31/07.

*Diagnostic du 31/07/2026, conservé tel quel pour mémoire — le chantier est clos depuis (voir la note ci-dessus) :* « Automatise deux workflows manuels chronophages **déjà en place** (déploiement web sur VPS perso, zip Windows partagé aux testeurs) — il n'y a donc pas de coût d'amorçage « canal de distribution à créer ». Applique en prime automatiquement la règle `CLAUDE.md` (`dart analyze` propre) sur chaque push/PR, ce qui prend de la valeur à mesure que du contenu est généré par sub-agents. **Attention** : la fragilité est entièrement dans la config externe (4 secrets GitHub, 1 clé SSH dédiée, 1 modification nginx pour le symlink `latest`, 1 webhook Discord), pas dans la logique du pipeline. Valider la clé SSH manuellement **avant** d'en dépendre. »

> [!WARNING]
> **Deux prérequis de ce diagnostic sont périmés.** Le symlink `latest` a été abandonné au profit de dossiers versionnés explicites listés dans `site/_site/versions.json`, et le webhook Discord a été créé le 2026-08-20. Ne pas les rouvrir en relisant le diagnostic.

---

## 3. Tier A — Contenu & feel à fort impact *(≈ 20 jours)*

*Ce que le joueur voit et ressent immédiatement.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| **P-05** | **Le bestiaire** — l'interface des ennemis, le langage des intentions et sa mise en scène, de nouveaux ennemis, la meute · **cadré le 2026-11-21** ([cadrage](possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md)), **livré par vagues**, que le propriétaire ouvre une à une ; l'avancement de chaque vague se lit au [journal du chantier](chantier_bestiaire/README.md), pas ici | *par vagues* *(+ sprites)* | ★★☆☆☆ | 🔥🔥🔥 |
| **P-06** | **Lot P0 de l'audit animations** (12 correctifs : tokens VFX, perf, z-order, bugs) | **2-3 j** | ★★☆☆☆ | 🔥🔥 |
| **P-07** | **Lot P1 « juice »** (hit-stop, screenshake, héros qui attaque, impacts, idle, mort) | **4-6 j** | ★★★☆☆ | 🔥🔥🔥 |
| ~~**P-08**~~ | ~~**Cadre d'ennemi**~~ ✅ **Clos le 2026-11-25** — le cadre en PNG par tier, tranché par l'identité visuelle du 18/09, est construit par la vague 2 du [chantier du bestiaire](chantier_bestiaire/README.md), fusionnée dans `main` le 2026-11-25 par la PR #62 — [ADR-123](../.obsidian_vault/_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md). **Puis retiré par B101** : la mise en scène pose les ennemis sur le décor, sans fond ni cadre ; du cadre ne reste que l'écusson et les gemmes du tier, sur la barre de PV (B102) — [ADR-125](../.obsidian_vault/_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md). **La ligne reste close, sans reste à faire** : aucun cadre n'est à rebâtir ; celui des boss se tranchera avec eux | — | — | — |
| **P-09** | **Boss multi-phases** (changement de comportement au seuil 50 % HP) — les phases se construisent avec le tier 3 du [chantier du bestiaire](chantier_bestiaire/README.md), les boss ensuite | **3-4 j** | ★★★★☆ | 🔥🔥 |
| **P-46** | **Sourcing des 4 musiques** (menu, carte, combat, boss) — le moteur est livré, seuls les fichiers manquent | **0,5 j** *(+ 4 pistes)* | ★☆☆☆☆ | 🔥🔥 |
| ~~**P-45**~~ | ~~**Fidélité du tutoriel**~~ ✅ **Livré le 2026-08-23**, publié en `0.4.9` — 50 écarts corrigés entre `lib/tutorial/` et le jeu réel, tutoriel étendu de 13 à 15 étapes — voir [ADR-081](../.obsidian_vault/_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md) | — | — | — |

### P-05 — Le bestiaire
**Cadré avec le propriétaire les 20 et 21 novembre 2026** : le [cadrage du bestiaire](possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) est la source de vérité de ses décisions (§1) et remplace, là où ils divergent, les brainstorms du 27/07 et du 28/07 — notamment : une intention ennemie s'écrira avec la liste `effects` des cartes, et non avec un champ `onHitEffect` (B1). Le lot n'est donc plus « prêt à passer en spec sans travail de design » : il **se livre par vagues**, que le propriétaire ouvre une à une, et **l'avancement vague par vague se lit au [journal du chantier](chantier_bestiaire/README.md)** (§4), pas ici.
**Reste à faire** — l'ordre, les versions et l'état de chaque vague sont au [README du chantier](chantier_bestiaire/README.md), révisé le 2026-11-23 après un audit, puis les 27 à 29/11 (la mise en scène, B94 à B127, seconde partie de la vague du langage des intentions) : le visuel (cadres de tier, fonds, décor, et une couture de lieu qui prépare P-12), puis le langage des intentions (B1) et sa mise en scène — le plateau sans fond ni cadre —, puis les tiers 1, 2 et 3, un par vague, puis une refonte de la difficulté, les tiers 4 et 5, et les boss. Les lieux (P-12) viennent après. **Restent à cadrer** : la difficulté, par un brainstorm tenu après le tier 3, et les boss. Tous les ennemis du programme sont au [catalogue des ennemis](chantier_bestiaire/catalogue_ennemis.md).
**Double apport** : résout le backlog ADR-070/072 (fenêtre tier-1-only resserrée aux Actes 1-5 avec seulement Slime et Gobelin), **et** investit pour toute la run endless — les tier-1 restent piochés comme remplissage budgétaire bon marché à tous les actes, puisque `getMaxEnemiesForNormalCombat(act)` croît indéfiniment.
**Chemin critique réel** : les sprites — leur état, ennemi par ennemi, se lit au [catalogue des ennemis](chantier_bestiaire/catalogue_ennemis.md).

### P-06 — Lot P0 animations
Douze actions cadrées, dont **3 points chauds de performance** (`TextPaint` reconstruit à chaque frame, particules non throttlées à 60 Hz pendant le drag, ~18 `MaskFilter.blur` par frame pendant le ciblage) et **un bug visible** (échelle absolue dans la zone d'annulation). Crée `vfx_tokens.dart` — palette élémentaire unique (elle existe aujourd'hui en 3 versions divergentes), durées, courbes, priorités z. C'est la fondation de P-07 et P-08 : à faire avant, pas après.

### P-07 — Lot P1 juice
Hit-stop et screenshake pilotés par la magnitude `dégâts / PV max`, le héros qui participe visuellement à ses propres attaques (aujourd'hui il ne bouge jamais), impacts réels pour `magic`/`buff`/`status`, idle breathing déphasé, mort d'ennemi mise en scène, rythme du tour ennemi maîtrisé. **Meilleur ratio impact/effort après l'audio**, et se combine avec lui (un hit-stop sans son ne rend que la moitié de l'effet — envisager de livrer P-03 et P-07 dans la même fenêtre).

### P-08 — Cadre d'ennemi
> ✅ **Clos le 2026-11-25** : le cadre en PNG par tier est construit (vague 2 du bestiaire, [ADR-123](../.obsidian_vault/_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)), fusionnée dans `main` le 2026-11-25 par la PR #62. **Depuis B101, le cadre ne s'affiche plus** : la mise en scène retire cadres et fonds de fenêtre, et seule la marque du tier passe sur la barre (B102, [ADR-125](../.obsidian_vault/_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)). P-08 reste close et n'a plus d'objet ; le cadre des boss est hors de cette ligne. Le texte qui suit est celui d'avant.

**Tranché depuis** par l'[identité visuelle du 18/09](possible_upgrades/18-09-2026_identite_visuelle_pixel_art_Opus5.md) : un cadre en PNG par tier. Il se construit dans la vague 2 du [chantier du bestiaire](chantier_bestiaire/README.md), avec les fonds de fenêtre et le décor de combat ; la vague clôt cette ligne. Le texte qui suit est celui d'avant la décision.
**Une décision, deux documents concurrents.** Option PNG (cadre par tier, compositing 3 couches, `windowRect`) : plus fidèle à l'identité visuelle actuelle, mais risque d'alignement du détourage. Option procédurale (bordure Canvas + 4 icônes vectorielles réutilisées d'`EffectIcon`) : zéro asset, aucun problème d'alignement, mais rendu « UI systémique » plutôt que « portrait peint », et risque de perf sur 5 `EnemyCard` animées simultanément.
**Recommandation** : 0,5 jour de prototype sur un seul ennemi avant d'investir — c'est ce que les deux documents préconisent, et la décision conditionne la production des sprites de P-05.

### P-09 — Boss multi-phases
Marqué **priorité haute** dans le rapport du 22/07. Difficulté ★★★★☆ parce que `EntityStats`/`EnemyInstance` n'avaient **aucune notion de changement de comportement conditionné aux PV restants**. **Depuis la vague 6 du [chantier du bestiaire](chantier_bestiaire/README.md)** (le tier 3, fusionnée dans `main` le 2026-12-05 par la PR #73, taguée `v0.6.6`), ce mécanisme existe : **les phases** d'un ennemi, un seuil de PV, une liste d'intentions et un sprite par phase, l'Ogre bourrin et la Gargouille animée pour premiers porteurs — [ADR-131](../.obsidian_vault/_adr/ADR-131-les-phases-d-un-ennemi.md), qui dit aussi ce qu'il suppose des boss. Reste à P-09 le concept des boss eux-mêmes (cadrage du bestiaire §2) et, au besoin, un effet au passage ou des traits de phase. Le même format sert au « Dragon Juvénile » (seuil d'enrage, tier 5) et potentiellement au Boss de Cycle de P-10.

### P-46 — Sourcing des musiques
**Aucun code à écrire.** `MusicConductor` est livré, testé et branché : chaque écran déclare déjà sa `MusicScene` (`menu`, `map`, `combat`, `boss`) et le déverrouillage autoplay web est en place. Il manque quatre fichiers, et rien d'autre — c'est le reliquat de **P-03**, sorti dans son propre chantier le 2026-08-28 pour ne pas retenir la publication des bruitages.
**Format** : MP3 stéréo 44,1 kHz, bouclables proprement. La musique reste en MP3 quand les bruitages sont passés en WAV — motif et arbitrage dans [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.3. Les poser sous `assets/audio/music/` aux noms exacts déclarés dans `assets/data/audio.json`, puis vérifier avec `flutter test test/unit/audio/audio_sourcing_report_test.dart --reporter expanded`.

> [!WARNING]
> **`variants` n'est pas honoré pour la musique** : `MusicConductor.onScene()` lit `track.file`
> directement, sans passer par `SoundData.expectedFiles`. Une piste par scène, aucune rotation
> aléatoire — limitation connue et assumée, voir
> [`_patterns/16-00`](../.obsidian_vault/_patterns/16-00-architecture-du-systeme-audio.md) §16.4.

**Un effet de bord à trancher dans le même geste** : l'écran de Réglages expose un curseur « Musique » (`lib/ui/screens/settings_screen.dart`) qui ne contrôle rien tant qu'aucune piste n'existe. Le masquer jusqu'à la livraison, ou l'assumer — c'est la seule promesse visible que le jeu ne tient pas depuis `0.5.0`.

### P-45 — Fidélité du tutoriel
> [!NOTE]
> ✅ **Livré le 2026-08-23, publié en `0.4.9`** (branche `docs/p45-fidelite-tutoriel`, 31 commits
> TDD, **278 tests** au vert, `dart analyze` propre). Un audit avait relevé **50 écarts** entre `lib/tutorial/` et
> le jeu réel, nés d'une règle d'autonomie qui interdisait au tutoriel de lire même les données
> immuables du jeu, forçant une recopie manuelle qui a dérivé avec le temps. La règle est
> amendée en « zéro provider d'*état* » plutôt que « zéro Riverpod » —
> [ADR-081](../.obsidian_vault/_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md)
> — et le parcours passe de 13 à **15 étapes**, les deux nouvelles (choix de classe, draft du
> deck de départ) précédant désormais le premier combat, verrouillées une fois franchies.
> Détail du système : [`_rules/08-00`](../.obsidian_vault/_rules/08-00-systeme-de-tutoriel-autonome.md).
>
> **Effet de bord découvert en cours de route** : la légende de la carte du monde annonçait
> « Boss (XP & Or x2) » alors que `reward_controller.dart` applique `×3`. Corrigé dans le même
> chantier — l'affichage s'aligne sur le code, aucun rééquilibrage.

---

## 4. Tier B — Systèmes structurants *(≈ 25 jours)*

*Ce qui change la forme du jeu plutôt que son contenu. Chantiers plus lourds, à séquencer.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| **P-10** | **Finale de Séquence + `VictoryScreen`** — première condition de victoire du jeu | **3-5 j** | ★★★☆☆ | 🔥🔥🔥 |
| **P-11** | **Historique des runs** (`RunHistoryService`, `RunSummary`, écran dédié) | **2-3 j** | ★★☆☆☆ | 🔥🔥 |
| **P-12** | **Biomes** (5 séquences × 3 variantes, filtre de pool d'ennemis + fond de carte) | **2-3 j** *(+ 15 illustrations)* | ★★☆☆☆ | 🔥🔥 |
| **P-13** | **Méta-progression** : monnaie persistante inter-runs + boutique de méta-upgrades | **3-5 j** | ★★★☆☆ | 🔥🔥 |
| **P-14** | **Variantes d'Élite adaptatives** (5 affixes, triggers côté ennemi) | **5-8 j** | ★★★★★ | 🔥🔥🔥 |
| **P-15** | **Ennemis tiers 2-5** (20 concepts restants) | **3-5 j** *(+ sprites)* | ★★★☆☆ | 🔥🔥 |
| **P-41** | **Identité de classe** — Puissance orientée par la classe, `statRules`, 9 passifs sélectionnables, récompenses data-driven · **4 lots (A → D)** — ✅ **livré en entier, fusionné dans `main` le 2026-09-20 (PR #45 pour le dernier)** *(voir §4)* · [spec](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md), révisée les 2026-09-16 et 2026-09-17 | *à chiffrer par lot* | ★★★★☆ | 🔥🔥🔥 |
| **P-49** | **Passifs partagés** — répertoire commun, éligibilité déclarée par le passif, point d'accès unique, Maîtrise dont chaque passif déclare l'effet ; **prépare P-13** · ✅ **Fusionné dans `main` le 2026-09-17 (PR #39)** · [spec](superpowers/specs/2026-09-16-p49-passifs-partages-design.md) · [plan](superpowers/plans/2026-09-16-p49-passifs-partages.md) · [ADR-096](../.obsidian_vault/_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) | *non chiffré* | ★★★☆☆ | 🔥🔥 |
| ~~**P-43**~~ | ~~**Économie unifiée** — la fusion devient le moteur de progression du deck : moteur de runes en donnée, fusion = forge, affûtage et Puits, trouvaille de carte, signatures en compétences de classe · **cinq lots, E0 → E4**~~ ✅ **Clos le 2026-10-16 avec son dernier lot, E4, fusionné dans `main` le 2026-10-24 par la PR #50** (tag `v0.5.6`) — les cinq lots E0 à E4 sont dans `main` · [ADR-109](../.obsidian_vault/_adr/ADR-109-signatures-hors-du-deck.md) pour E4 · [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) · **vagues, versions et avancement : [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)** | — | — | — |
| ~~**P-42**~~ | ~~**Catalogue par lots de passif** — un lot de cartes par passif, rangé sous `cards/<passif>/`, et les évolutions de signature · **trois tranches**, après P-43~~ ✅ **Clos le 2026-11-18 avec sa dernière tranche, fusionnée dans `main` le 2026-11-19 par la PR #56** (tag `v0.6.0`, CI et Release vertes) — les neuf passifs ont leur lot et sont jouables · [spec de la tranche 3](superpowers/specs/2026-11-18-p42-tranche-3-design.md) · [ADR-118](../.obsidian_vault/_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md) · [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) · **tranches, versions et avancement : [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)** | — | — | — |
| **P-44** | **Profondeur de cartes** — **quatre lots** : ~~1 (`scaleWith`, multi-coups, statuts proportionnels, coûts combinés, runes de pipeline)~~ ✅ **clos le 2026-11-04, livré avec la tranche 1 de P-42, fusionné dans `main` le 2026-11-09 par la PR #51** — [ADR-111](../.obsidian_vault/_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md) ; 2 (malédictions, étourdissement, épines), 3 (mots-clés, production de cartes) et 4 (effets interactifs, cible `none`) **après le programme, derrière P-05** *(redécoupé le 2026-10-01, voir §4)* · **Trois cartes dues par le chantier clos le 2026-11-19**, que leur lot attend sans en avoir besoin pour atteindre ses cinq cartes : **une carte d'épines** pour le lot **Rempart** (*Régénération d'Armure*) — mécanisme du **lot 2** ; **une carte `retain`** pour le lot **Voile** (*Canalisation*) — **lot 3**, mots-clés ; ***Forge de guerre***, production de cartes, pour le lot **Carnage** (*Frénésie*) — **lot 3** · [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) §7.1 à §7.3 et §11, [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) §7.2 | *lot 1 : livré ; lots 2-4 : à chiffrer* | ★★★★☆ | 🔥🔥 |
| ~~**P-53**~~ | ~~**Charges élémentaires** — Gel, Feu et Foudre deviennent des charges à seuil, un cadre commun en donnée, utilisable par le héros comme par de futurs ennemis élémentaires ; Faiblesse et Poison inchangés~~ ✅ **Clos le 2026-11-17, fusionné dans `main` le 2026-11-18 par la PR #55** (tag `v0.5.9`, CI et Release vertes) · [spec](superpowers/specs/2026-11-15-p53-charges-elementaires-design.md) · [ADR-117](../.obsidian_vault/_adr/ADR-117-les-charges-elementaires.md) · [étude](possible_upgrades/03-11-2026_charges_elementaires_Opus5.md) | — | — | — |
| ~~**P-48**~~ | ~~**Réorganisation des données** — un fichier par entité, dossiers auto-suffisants, chargeur générique~~ ✅ **Livré le 2026-09-05** — 8 catalogues monolithiques éclatés en 71 fichiers d'entité, lus par un chargeur générique piloté par des motifs de chemin · [spec](superpowers/specs/2026-09-04-reorganisation-donnees-un-fichier-par-entite-design.md) | — | — | — |

### P-10 — Finale de Séquence
**Le jeu n'a aujourd'hui aucune condition de victoire** : les actes continuent indéfiniment et seule la mort termine une run. Le Portail Final (4ᵉ nœud optionnel à l'étage boss des Actes 5, 10, 15…, inspiré du téléporteur de Risk of Rain 2) donne enfin une sortie propre, sans supprimer l'endless pour qui veut continuer. C'est probablement **le manque de design le plus structurel du jeu actuel**.
Demande un « Boss de Cycle » dédié avec sa formule de scaling par boucle — non chiffré à ce jour, à faire en spec.

### P-11 — Historique des runs
Dépend de P-10 (il lui faut un état de Victoire à enregistrer, en plus de la Défaite existante). Mirroring direct du pattern `SaveService` déjà établi, donc peu risqué. **Réserve connue et assumée** : `shared_preferences` n'est pas taillé pour une liste illimitée ; migration vers `sqlite`/`drift`/`hive` comme échappatoire si la taille devient un problème réel.

### P-12 — Biomes
Côté code, c'est petit : un `biomes.json`, un champ `biomes` sur `EnemyData`, un filtre parallèle à celui du tier dans `generateEnemiesForLevel`, un fond conditionnel sur `MapScreen` avec repli sur le dégradé actuel. **Le goulot est artistique** : 15 illustrations, et ce serait la première image de fond du projet (rupture assumée avec le rendu 100 % procédural actuel). Le scope V1 se limite volontairement à `MapScreen` pour ne pas doubler le besoin à 30 illustrations.
**Depuis le 2026-11-23** : ce paragraphe décrit le brainstorm du 27/07, que la chaîne d'art a dépassé — elle produit des décors de combat et des fonds de fenêtre par lieu, non des images de carte. La vague 2 du [chantier du bestiaire](chantier_bestiaire/README.md) pose une couture de lieu (un identifiant, à valeur unique) ; le système lui-même attend un cadrage propre, et se place après la fin du chantier du bestiaire.

### P-13 — Méta-progression
Rien n'existe hors-run aujourd'hui. Gain d'une monnaie à la fin de chaque run proportionnel à la progression, dépensable en améliorations permanentes. Conceptuellement adossé à P-11 (qui produit déjà les données de fin de run). Chantier de **rétention**, pas de contenu : à faire quand la boucle de jeu est jugée bonne, pas avant.

> [!NOTE]
> **Préparé en amont par P-41 et P-49** — décision du propriétaire le 2026-09-16 : la méta-progression
> est pour plus tard, mais ses points d'accroche sont posés dès maintenant, pour ne pas avoir à rouvrir
> ces deux chantiers. Conception des points d'accroche :
> [spec de P-41, §10](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md).
> **Une case ne se coche que lorsque le chantier qui la porte est livré.**

**Points d'accroche posés par d'autres chantiers :**

- [x] Éligibilité des passifs par classe, déclarée par le passif (`"classes"`) — *P-49*, fusionné dans `main` le 2026-09-17 (PR #39), voir [ADR-096](../.obsidian_vault/_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md)
- [x] Point d'accès unique « passifs disponibles = éligibles **et** débloqués », qui vaut « tous » tant que P-13 n'existe pas — *P-49*, `availablePassivesFor` (même livraison)
- [x] Chaîne de migration de la sauvegarde de run — *P-41, lot A*, fusionné dans `main` le 2026-09-16 (PR #38)
- [x] Récompenses de passif éligibles par ce point d'accès — *P-41, lot C*, fusionné dans `main` le 2026-09-20 (PR #43), voir [ADR-099](../.obsidian_vault/_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md). ⚠️ **Livré par deux mécanismes distincts, et un seul passe par `availablePassivesFor`** : l'écran de sélection consomme le point d'accès en entier (tous les passifs rendus, sans `take(3)`), tandis que le conditionnement d'une récompense est un champ `requires` sur `LevelUpRewardData` qui lit `RunState.activePassive` — décision 3 d'ADR-099. P-13 branche donc ses déblocages derrière le point d'accès, et ses éventuelles récompenses conditionnées derrière `RewardRequirement`

**Reste entièrement à P-13 :**

- Un **stockage de profil** persistant — conception : [spec de P-41, §10](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md)
- L'**état de déblocage** des passifs, par personnage, branché derrière le point d'accès de P-49
- Les **conditions et coûts** de déblocage, en donnée
- L'**interface** de déblocage
- La **monnaie** méta et la boutique d'améliorations permanentes
- **Plusieurs passifs actifs** par run, si retenu : `RunState.activePassive` est singulier, son passage à une liste demande une étape de migration

### P-14 — Variantes d'Élite
**Le chantier le plus ambitieux de tout le backlog.** Cinq affixes (Ardent, Foudroyant, Glacial, Vampirique, Parfait) applicables à n'importe quel ennemi dans n'importe quel combat, s'additionnant aux multiplicateurs de nœud existants. Nécessite un **système de triggers côté ennemi** (`onAttackLanded`/`onDamageTaken`/`onTurnStart`) calqué sur celui des reliques — architecture nouvelle. Chaque affixe « riche » (Foudroyant et sa charge conditionnelle en particulier) est une mini-mécanique à concevoir et tester séparément.
**À faire après P-05**, qui pose déjà la moitié du socle : le langage des intentions (B1), où un affixe s'écrit comme une liste d'effets d'ennemi ajoutée aux intentions d'une instance, ou comme un trait ([spec du langage des intentions](superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md), §7). Livrer les 4 affixes communs d'abord, Parfait en itération 2.

### P-15 — Tiers 2-5
S'écrit dans le langage des intentions de P-05 (B1 : la liste `effects` des cartes, une cible par effet), sans nouveau format ; l'esquive (B4) prend place dans le calcul partagé des dégâts. Trois concepts demandent chacun une mécanique inédite et sont à isoler : Chaman Orc (première interaction ennemi → ennemi), Dragon Juvénile (seuil d'enrage — mutualisable avec P-09), Cavalier de la Mort (dégâts différés). Les tiers 4-5 exigent en plus de relever `maxTierAuthored` au-delà de 3. **Depuis le 23/11**, les tiers 2 et 3 se livrent un par vague, en vagues 5 et 6 du [chantier du bestiaire](chantier_bestiaire/README.md) ; les tiers 4 et 5 en vagues 8 et 9, après une refonte de la difficulté.

### P-48 — Réorganisation des données : un fichier par entité

> ✅ **Livré le 2026-09-05.** Les 8 catalogues JSON monolithiques sont éclatés en **71 fichiers
> d'entité**, dans des dossiers auto-suffisants par classe et par ennemi, lus par un chargeur
> générique piloté par des motifs de chemin. Le répertoire fait autorité sur l'appartenance : une
> carte rangée dans `classes/paladin/cards/` *est* une carte du paladin, et un JSON qui prétendrait
> le contraire échoue au chargement.

Éclater les catalogues JSON monolithiques en un fichier par entité, avec des dossiers auto-suffisants
par classe et par ennemi, chargés par un mécanisme générique piloté par des motifs de chemin.
Débloque le devtool d'édition de contenu, et l'écriture des ~25-30 cartes de P-42 sans doubler le
travail de relecture.

[Spec](superpowers/specs/2026-09-04-reorganisation-donnees-un-fichier-par-entite-design.md) ·
[Plan des lots 1 et 2](superpowers/plans/2026-09-04-reorganisation-donnees-lots-1-2.md) ·
[Plan du lot 3](superpowers/plans/2026-09-04-reorganisation-donnees-lot-3.md)

| Lot | Contenu | État |
|:---|:---|:---|
| 1 | Supprimer les quatre replis codés en dur | ✅ **livré le 2026-09-04** |
| 2 | Rendre explicite tout ordre d'affichage, renommer les ids de passifs, `displayOrder` | ✅ **livré le 2026-09-04** |
| 3 | La migration : découpage, chargeur générique, dossiers, pubspec généré | ✅ **livré le 2026-09-05** |

**Prérequis** : P-40 bloc 1, livré.

**Conséquence pour P-42.** Les ~25-30 cartes de classe s'écrivent désormais **directement dans
`assets/data/classes/<id>/cards/`**, un fichier par carte, nommé par l'`id`. Elles ne portent
**ni `heroClass` ni `category`** : le répertoire les injecte, et les déclarer fait échouer le
chargement. Chaque nouveau dossier impose un `dart run tool/sync_assets.dart`.

**La note `0.5.1` n'attend plus P-42.** Tranché le 2026-09-05 : les cartes de P-42 devaient rejoindre l'entrée `0.5.1`, rouverte en place. **Décision remplacée le 2026-09-16** par le propriétaire : `0.5.1` est publiée telle quelle (tag `v0.5.1`), et **P-42 comme tout ce qui suit iront en `0.5.2`**. **Fait, même jour** : la note `0.5.2` a finalement été rédigée pour P-41 lot A (`fbec30d`), pas encore taguée. **Tranché le 2026-09-16 par le propriétaire : pas de nouveau numéro, P-42 rejoint `0.5.2`**, rouverte en place par `patch-notes-writer`. **Rouverte en place le 2026-09-17 pour P-49** (`5f168db`), puis **le même jour pour la partie 1 du lot B de P-41** (`2da3c23`, la Puissance), puis **le 2026-09-18 pour sa partie 2** (`83e65b9`, l'identité des trois classes et les neuf passifs), puis **le même jour pour la partie 1 du lot C** (les récompenses de niveau en donnée, une entrée en Technique), puis **le 2026-09-20 pour sa partie 2** (`c29487e`, le choix du passif à la sélection de classe — quatre entrées neuves et, **pour la première fois, une entrée existante réécrite** : elle annonçait cet écran comme à venir), puis **le même jour pour la partie 1 du lot D** (PR #44, le tutoriel qui enseigne la classe choisie — deux entrées neuves, **aucune réécriture**), même numéro à chaque fois. **La partie 2 du lot D ne l'a pas rouverte une septième fois** (PR #45, 2026-09-20) : jugée sans entrée joueur **ni entrée Technique**, tous ses points d'entrée étant élagués du build release par `kDebugMode` et son seul modèle livré touché (`stat_rule.dart`) n'y gagnant que des lectures — la comparaison avec l'entrée Technique du lot C ne tient pas, celle-là décrivant des fichiers d'`assets/data/` réellement embarqués. **Publiée le 2026-09-21** : le propriétaire a tranché de ne pas attendre les cartes de P-42 et a tagué `v0.5.2` sur `d27edc9` au terme de sa campagne de test manuelle — neuf jobs verts, release en pré-release. **P-42 ira donc au numéro suivant**, qui reste à décider. *(Décidé le 2026-10-01 : le programme P-43 → P-42 → P-44 lot 1 se livre par vagues, **une version par vague** — la table des versions est dans le [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §1, et nulle part ailleurs.)*

**Conséquence pour P-41.** Sa spec est la seule non implémentée à contenir des **instructions
d'édition de données** ; elle a été rebasée le 2026-09-05. Un champ ajouté à une classe
(`statRules`, retrait de `baseDamage`) se pose désormais dans **chacun**
des trois `assets/data/classes/<id>/class.json`, et non plus en un point d'un catalogue
unique — il n'existe plus d'endroit où écrire une valeur « pour toutes les classes à la fois ».

#### Vault synchronisé le 2026-09-05

La commande de travail de `memory-bank-sync` est exécutée. ADR-003 n'a **pas** été amendé : la
Garantie 5 de la skill interdit de réécrire un ADR publié, son statut renvoie donc vers ses
successeurs et son corps reste gelé. Livré : [ADR-085](../.obsidian_vault/_adr/ADR-085-regle-de-partage-catalogue-configuration.md)
(règle de partage catalogue / configuration), [ADR-086](../.obsidian_vault/_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md)
(autorité du répertoire, avec D4 et D-P3), la fiche
[`_patterns/17-00`](../.obsidian_vault/_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md)
et la refonte de [`_rules/07-00`](../.obsidian_vault/_rules/07-00-architecture-des-donnees.md).

**Note de version écrite le 2026-09-05** (spec §11) : un PATCH. Ce que le joueur voit vient
entièrement des lots 1-2 — les réordonnancements du dictionnaire (cartes *et* reliques), du
pool de draft de départ et de la sélection de classe, **plus la casse du passif des
sauvegardes antérieures** que le passage des ids en `snake_case` (`7da5db2`) entraîne, clé et
`schemaVersion` étant inchangés. Le lot 3 est invisible et ne casse aucune sauvegarde.
**Publication** : différée le 2026-09-05 dans l'attente des cartes de **P-42**, puis tranchée
autrement — voir « La note `0.5.1` n'attend plus P-42 », plus haut dans cette section. Poser le tag
reste le seul geste déclenchant `release.yml`, et il suppose `main` poussé. **Vérifié une
deuxième fois le 2026-09-21** par la publication de `v0.5.2`.

---

### P-40 à P-44 — Programme « Identité de classe & catalogue »

> [!IMPORTANT]
> **Un seul programme, redécoupé le 2026-10-01.** Il naît du diagnostic du 05/08
> ([état des lieux](analysis_reports/05082026_etat_des_lieux_heros_et_cartes_Opus5.md),
> [brainstorm](analysis_reports/05082026_brainstorm_heros_et_cartes_Opus5.md)), dont le constat
> central est que *les trois classes ne se distinguent que par les PV et un passif, et que toute
> « progression » de carte est l'inflation numérique de l'une des 17 communes*. **P-40, P-41 et
> P-49 sont livrés.** Les trois chantiers restants ont été reconçus par le
> [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) — ses
> décisions acquises, D1 à D76, sa [revue](possible_upgrades/29-09-2026_revue_brainstorm_v3_heros_et_cartes_Fable5.md)
> en six passes et sa [simulation](possible_upgrades/30-09-2026_simulation_D26_economie_Fable5.md).
> **L'ordre est désormais P-43 → P-42 → P-44, et il ne se ré-ordonne pas** : l'économie décide
> combien de runes une carte porte et à quel rythme les doublons arrivent, donc combien de cartes
> un lot peut contenir — écrire le catalogue avant, c'est le réécrire (brainstorm §11, D64).
>
> **Le programme se livre par vagues** — une vague par version du jeu, une session par vague
> ([ADR-102](../.obsidian_vault/_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md), amendé
> par [ADR-103](../.obsidian_vault/_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md)). **Le
> déroulé fait foi dans le
> [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)** :
> les vagues, leurs versions, leur journal d'avancement. Cette section n'en garde qu'une ligne par
> chantier — aucun fait n'est écrit aux deux endroits.

| Lot | ID | Dépend de |
|:---|:---|:---|
| S1 — Nettoyage | ~~**P-40**~~ *(Tier D)* ✅ clos le 2026-09-15 | — |
| *Chantier frère* — Passifs partagés | **P-49** | **P-41**, son lot A (passage unique des gains) |
| S2 — Identité de classe | **P-41** | **P-49**, pour son lot B |
| S3 — Économie unifiée *(cinq lots, E0 → E4)* | ~~**P-43**~~ ✅ clos le 2026-10-16 — E4 fusionné dans `main` le 2026-10-24 (PR #50) | **P-41** (livré) |
| S4 — Catalogue par lots de passif *(trois tranches)* | ~~**P-42**~~ ✅ clos le 2026-11-18 — tranche 3 fusionnée dans `main` le 2026-11-19 (PR #56) | **P-43**, son lot E4 (fusionné) |
| S5 — Profondeur de cartes *(quatre lots)* | **P-44** | ~~Lot 1~~ ✅ clos le 2026-11-04, avec la tranche 1 de **P-42**, fusionné dans `main` le 2026-11-09 (PR #51) · lots 2 à 4 : **P-05**, après le programme |
| S6 — Charges élémentaires *(depuis D76, 2026-11-03)* | ~~**P-53**~~ ✅ clos le 2026-11-17 — fusionné dans `main` le 2026-11-18 (PR #55) | **P-44** lot 1 ; avant la tranche 3 de **P-42** |

**Périmètre des vagues, et ce qui reste dehors** *(2026-10-01)*. Les vagues couvrent ce que le
brainstorm v3 a conçu : P-43 en entier, P-42 en entier, P-44 lot 1 — et, depuis D76 (2026-11-03), P-53, en vague 7. **Restent pour après** : les
lots 2 à 4 de P-44 — qui devront trois cartes à des lots déjà livrés, les épines de Rempart, la
carte `retain` de Voile et la production de cartes de Carnage, portées sur la ligne de P-44, plus haut dans cette section — et **P-16**, qui calibrera sur les
neuf lots (§5).

**Pourquoi P-41 d'abord, et pas P-42.** Ce n'est pas une préférence, c'est une contrainte : une
seule ligne de `statRules` décide si `iron_wall` et `defend_basic` restent ou non dans le pool du
Berserker. On ne peut pas écrire les pools de P-42 avant. La réciproque ne tient pas — les neuf
passifs se conçoivent sans connaître la liste des cartes, et **P-41 se teste seul**, avec le
catalogue actuel de 23 cartes. Le raisonnement complet est en préambule de la
[spec de P-41](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md).

**P-41 et P-49 — découpage, révisé le 2026-09-16.** La spec de P-41 a été re-vérifiée contre le
code par six passes indépendantes. Aucun arbitrage n'est tombé, mais le périmètre avait doublé : le
propriétaire a découpé P-41 en lots et sorti les passifs partagés en chantier frère. Contenu des lots,
causes de leur ordre et invariant de découpage :
[spec, §2](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md). L'ordre lui-même est tenu ici.

| Lot | Contenu | Dépend de |
|:---|:---|:---|
| **P-41 A** | ✅ **Fusionné dans `main` le 2026-09-16 (PR #38)** — Point de passage unique des gains, à source étiquetée, scission de `attaque` en trois puissances, chaîne de migration de sauvegarde sous une nouvelle clé — **sans changement de comportement** · [plan](superpowers/plans/2026-09-16-p41-lot-a-passage-unique-scission-migration.md) | — |
| **P-49** | ✅ **Fusionné dans `main` le 2026-09-17 (PR #39)** — passifs partagés, dont la refonte de la Maîtrise d'Armure en Maîtrise/Affinité — [spec](superpowers/specs/2026-09-16-p49-passifs-partages-design.md) · [plan](superpowers/plans/2026-09-16-p49-passifs-partages.md) · [ADR-096](../.obsidian_vault/_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) | P-41 A |
| **P-41 B** | ✅ **Livré et fusionné dans `main` en entier.** Partie 1 le 2026-09-17 (PR #40) — la Puissance (`might`), à comportement identique. **Partie 2 le 2026-09-18 (PR #41**, merge `5086272`, 18 commits, 1021 tests, branche `feat/p41-lot-b-identite`) — orientation réelle de la Puissance par classe, conversion d'armure du Berserker (`statRules`), les **neuf passifs**, stats de départ, éclair de la Puissance. [ADR-097](../.obsidian_vault/_adr/ADR-097-puissance-unique-orientee-par-la-classe.md) · [spec, §7](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md) · [plan de la partie 1](superpowers/plans/2026-09-17-p41-lot-b-partie-1-puissance.md) · [plan de la partie 2](superpowers/plans/2026-09-17-p41-lot-b-partie-2-identite-de-classe.md) | P-41 A, P-49 ; la partie 2 après la partie 1 |
| **P-41 C** | ✅ **Livré et fusionné dans `main` en entier.** **Partie 1 le 2026-09-18 (PR #42**, merge `152fbcc`, 11 commits, branche `feat/p41-lot-c-recompenses`, 1065 tests) — les huit récompenses de niveau sont devenues de la donnée (`assets/data/level_up_rewards/`, neuvième source d'entités) : `LevelUpRewardType`, le `rng.nextInt(6)` et 17 clés ARB ont disparu, la table `values` remplace les deux régimes de valeur concurrents, les descriptions sont des gabarits à trous, et le rouleau du carrousel comme la prose du tutoriel lisent le registre — **sans que le jeu change** · [plan](superpowers/plans/2026-09-18-p41-lot-c-partie-1-recompenses-data-driven.md) · [ADR-098](../.obsidian_vault/_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md). **Partie 2 ✅ le 2026-09-20 (PR #43**, merge `2f850c4`, 20 commits de code, branche `feat/p41-lot-c-selection`, 1135 tests) — *Affinité* n'est plus tirée quand le passif actif ne déclare pas de Maîtrise (champ `requires` sur `LevelUpRewardData`, **le mécanisme et non la récompense**), `baseDamage` quitte `HeroData` et les trois `class.json` avec `sword_icon.dart`, et **l'écran de sélection laisse choisir le passif** : les **neuf passifs du lot B sont atteignables**, là où l'écran ne proposait que `passives.first`. La carte de classe montre désormais les stats de départ non nulles, ce que la Puissance de la classe renforce et sa règle de stat en clair, tous trois **générés depuis la donnée** (ADR-090) · [plan](superpowers/plans/2026-09-18-p41-lot-c-partie-2-filtre-et-ecran-de-selection.md) · [ADR-099](../.obsidian_vault/_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md) · [spec, §8](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md) | B (livré) ; la partie 2 après la partie 1, dont elle étend le modèle de récompense |
| **P-41 D** | ✅ **Livré et fusionné dans `main` en entier — dernier lot de P-41, qu'il clôt.** **Partie 1, le tutoriel — le 2026-09-20 (PR #44**, merge `54c28dd`, 9 commits, `30d48dc` → `639a222`, branche `feat/p41-lot-d-tutoriel`, 1159 tests) : l'étape de choix de classe déplie les passifs que `availablePassivesFor` ouvre à la classe, **dans le `ClassPassiveList` de l'écran de sélection** et non une seconde implémentation (spec §1.4) — retaper la classe déjà choisie replie sa carte au lieu de reposer son passif ; l'étape « Armure & Dégâts » fait passer son gain de démonstration par `StatGains.apply` et les `statRules` de la classe, **en deux temps** (le gain, puis le coup), sous un titre **généré** depuis la règle qui vise l'Armure et la règle écrite en clair sous les panneaux ; l'étape « Jouer des cartes » **mesure le gain réel** de part et d'autre de `playCard` au lieu de lire la valeur imprimée sur la carte. Les deux acquis que le lot B avait livrés sans les verrouiller — `critChance` forcé à 0, conversion d'armure appliquée par `playCard` — passent sous test. **Aucun mécanisme nouveau, donc aucun ADR** : la livraison applique ADR-081, ADR-090 et ADR-097 · [plan](superpowers/plans/2026-09-20-p41-lot-d-partie-1-tutoriel.md). **Partie 2, la console (spec §9.2) — ✅ le 2026-09-20 (PR #45**, merge `d27edc9`, 5 commits, `70fea1d` → `6c1a8dd`, branche `feat/p41-lot-d-console`, **1179 tests**) : `statRules` est borné par l'éditeur — `"mode": "convrt"` est refusé — sur un vocabulaire **lu sur `StatRule`** et jamais recopié ; la création guidée d'une classe écrit un **passif de départ** dérivé de son identifiant, si bien qu'une classe créée est jouable au lieu d'offrir un choix vide ; `EntityValidator` gagne **`pendingIds`**, les identifiants que la même transaction va écrire — seam qui nomme un trou décrit dans le code depuis P-30 ; les récompenses de niveau sont la **8ᵉ catégorie éditable** ; et l'onglet Héros du menu de debug règle les cibles de la Puissance — la dernière non retirable — en affichant classe, règles de stat et passif actif dans le vocabulaire du fichier · [plan](superpowers/plans/2026-09-20-p41-lot-d-partie-2-console-de-debug.md) · [ADR-100](../.obsidian_vault/_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md). **Aucune entrée de patch note** — ni joueur, ni Technique : tout est élagué du build release par `kDebugMode`, une première pour le dépôt. **Les deux parties ne partagent aucun fichier de `lib/`** et s'exécutent dans n'importe quel ordre. ⚠️ **Deux points du §9 étaient déjà livrés** et les plans le consignent : les récompenses du tutoriel lisent le registre depuis le lot C, et la validation de `classes` comme liste de références — que le §9.2 annonçait « à écrire » — l'a été par P-49. **Une prémisse avait vieilli** : l'étape « Armure » n'a aucune condition de franchissement, et rien n'était bloqué pour un Berserker — c'est la fidélité pédagogique qui l'était · [ADR-099](../.obsidian_vault/_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md), « Conséquences assumées » | B, C (livrés) |

**Une question ouverte reste, laissée par le lot D partie 2 : la Maîtrise dans l'onglet Héros du menu de debug.** Le §9.2 de la spec nomme trois lectures et un réglage — les cibles de la Puissance, la classe, les règles de stat, le passif actif. `mastery` n'en est pas, et n'a donc pas été ajoutée : l'exécutant s'en est tenu au périmètre écrit plutôt que de l'élargir de son propre chef ([ADR-100](../.obsidian_vault/_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md), conséquences). **Or c'est la stat qui pilote tout P-49** : chaque passif déclare ce qu'un point de Maîtrise lui apporte, et aucun moyen n'existe aujourd'hui de la faire varier en cours de run depuis la console — il faut passer par la récompense *Affinité*, donc par une montée de niveau. Le champ coûterait sept lignes copiées de `luck` dans `debug_hero_tab.dart`. **À trancher par le propriétaire** : l'ajouter (élargissement délibéré du §9.2), ou acter que le réglage de la Maîtrise n'a pas sa place dans le tiroir. À traiter **avec P-13**, qui branchera ses déblocages derrière le point d'accès de P-49 et aura besoin de la même poignée, si elle n'est pas traitée avant.

**Les questions ouvertes du lot B sont tranchées.** La forme de la Maîtrise l'a été au brainstorm de P-49
le 2026-09-16 ([spec de P-49](superpowers/specs/2026-09-16-p49-passifs-partages-design.md), N1). Les
deux autres — la conversion du Mage porte-t-elle sur la Force, et sur le retrait d'une relique ? — le
sont le 2026-09-17 par le propriétaire : une **Puissance unique que la classe oriente** remplace les trois
puissances, et plus aucun gain de puissance n'est converti
([spec, §0.3 et §7.1](superpowers/specs/2026-08-07-s2-identite-de-classe-design.md), D9 et D10).

**Une suite relevée à la revue finale du lot A, à traiter aux lots suivants** — voir aussi les six
suites techniques listées dans le plan du lot A lui-même
([§ Suites relevées, hors du lot A](superpowers/plans/2026-09-16-p41-lot-a-passage-unique-scission-migration.md#suites-relevées-hors-du-lot-a)) :
- **Surveiller le double bonus de Puissance sur les altérations** si une carte de statut et une rune
  élémentaire s'appliquent toutes deux à la même carte : les deux passent par
  `PowerRules.statusBonusFor` indépendamment, et rien n'empêche aujourd'hui un cumul non voulu — à
  vérifier dès qu'une classe oriente sa Puissance vers les altérations, à la partie 2 du lot B.

Deux autres suites de la revue finale portaient sur la compatibilité des sauvegardes entre versions
(arbitrage par `savedAt` entre `run_save` et `run_save_v1`, avertissement d'écrasement d'une partie
écrite par un build plus récent). **Retirées le 2026-09-16 par décision du propriétaire** : avant la
`1.0.0`, les sauvegardes ne se transfèrent pas d'une version à l'autre — voir « Plus tard, avant la
`1.0.0` » en §9.

**Ce que le programme referme ailleurs dans ce document** — à ne pas traiter deux fois :

| Chantier existant | Effet |
|:---|:---|
| **P-18** | Sa moitié « restrictions par classe » devient une conséquence de **P-42** ; ses deux autres points — limite de 15 cartes, coût de merge +1 mana — sont **annulés le 2026-10-01** par le brainstorm v3 (D2 : plus de plafond de deck ; D3 : la fusion donne la rune, sans surcoût) |
| **P-20** | « Scaling de `mastery` par classe » est absorbé par **P-41** (stats de départ différenciées) |
| **P-26** | Son tiers « `SkillData` bilingue » est **annulé** par P-40, qui supprime le modèle. ⚠️ Ne pas ouvrir P-26 avant P-40, sous peine de localiser en deux langues un modèle destiné à la suppression |
| **P-13** | P-49 pose le point d'accès unique aux passifs et P-41 la chaîne de migration, que la méta-progression alimentera — **ni l'un ni l'autre n'en dépend**. Liste tenue en section P-13. *(Le seam `passiveSlots` que cette ligne annonçait n'a jamais existé dans le code.)* |
| §7, correctif `unique` | Sa cause exacte et ses trois voies de duplication sont couvertes par P-40 — ✅ corrigées le 2026-09-15 |

**Ce que le programme laisse explicitement à P-16** : le rééquilibrage des valeurs et des paliers
de rareté des récompenses. P-41 hérite des paliers existants sans en inventer.

**Réserve honnête sur P-42** : c'est le chantier le plus lourd en **contenu** du dépôt — ~25-30
cartes à écrire, équilibrer, localiser en deux langues et playtester. Le code y est trivial (trois
prédicats de filtrage), le design ne l'est pas. À assumer comme un engagement de plusieurs sessions.
*(Périmètre revu le 2026-10-01 : neuf lots, un par passif, en trois tranches — le volume est en
brainstorm v3, §7.4.)*
*(✅ **Clos le 2026-11-18** — tranche 3 fusionnée dans `main` le 2026-11-19 par la PR #56, taguée `v0.6.0` : neuf lots, aucun passif masqué, [ADR-118](../.obsidian_vault/_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md).)*

**Sa condition préalable est levée** (2026-09-21, ADR-101) : le filtre de classe des pools d'offre
existe, et P-42 peut donner à ses cartes n'importe quelle rareté sans qu'aucune fuie d'une classe à
l'autre. Une conséquence à garder en tête au moment d'écrire ces cartes : **dès qu'une signature
cesse d'être `unique`, elle devient achetable en boutique et tirable au bonus de boss** — par sa
propre classe seulement, mais quand même. C'est le prédicat qui le décide, plus la rareté.
*(Depuis le 2026-10-01 la question change de forme : les signatures cessent d'être des cartes —
brainstorm v3, D49, lot E4 de P-43. **Réglé par E4**, fusionné dans `main` le 2026-10-24 : les signatures ne sont plus dans `registry.cards`, aucun pool ne les voit —
[ADR-109](../.obsidian_vault/_adr/ADR-109-signatures-hors-du-deck.md).)*

### P-53 — Charges élémentaires

Né pendant l'arrêt de la vague 5, sur la question P-1 de sa spec : **Gel et Faiblesse font la même chose** — tous deux réduisent ce que l'ennemi inflige —, et Brûlure et Poison sont deux dégâts sur la durée. L'idée : un statut élémentaire s'accumule en points et, à un seuil, provoque une rupture propre à son élément — le Gel ôte une action, le Feu explose sur le porteur et ses voisins, la Foudre amplifie chaque coup reçu —, dans un **cadre commun en donnée, symétrique** : le héros le pose aujourd'hui, de futurs ennemis élémentaires le poseront sur lui. **Hors de la vague 5, par choix du propriétaire** (T3) : `0.5.7` garde les statuts proportionnels de P-44 lot 1, que P-53 relira. **Programmé le 2026-11-03 par D76** (brainstorm v3) : une vague à lui, la **vague 7, `0.5.9`**, juste avant la tranche 3 de P-42, qui passe en vague 8, `0.6.0` — le lot *Marque* s'écrit ainsi sur les charges. Ses règles sont décidées le 2026-11-15 (D83 à D86, brainstorm v3) ; le déroulé est dans le [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), fiche 8.7. Les règles, les orientations du propriétaire, la faisabilité et les questions ouvertes : [l'étude](possible_upgrades/03-11-2026_charges_elementaires_Opus5.md).

> ✅ **Clos le 2026-11-17.** Livré sur la branche `feat/v0.5.9-p53-charges-elementaires` — vague 7 du fichier d'orchestration —, **fusionné dans `main` le 2026-11-18 par la PR #55** (commit de fusion `5d894785`), tagué `v0.5.9`, CI et Release vertes, constaté par la porte d'entrée de la vague 8 : un fichier par charge sous `assets/data/charges/`, quatre sortes de rupture, la chaîne du Feu vague par vague, le Gel hors du barème proportionnel, les dix contenus relus et les trois animations de rupture · [spec](superpowers/specs/2026-11-15-p53-charges-elementaires-design.md) · [ADR-117](../.obsidian_vault/_adr/ADR-117-les-charges-elementaires.md). Le cadre est symétrique, mais aucun ennemi ne pose encore de charge ; l'explosion du Feu à la mort d'un porteur reste écartée (D85).

---

## 5. Tier C — Équilibrage *(≈ 9 jours + playtests)*

*Techniquement légers, coûteux en validation. Difficulté sous-estimée si on ne compte que le code.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| **P-16** | **Refonte globale des probabilités & récompenses** (le mana n'est plus une ressource rare) | **2-3 j** | ★★★★☆ | 🔥🔥🔥 |
| **P-17** | **Problèmes d'équilibrage documentés** — ⚠️ **3 constats sur 5**, aucun re-mesuré *(2 sont faux, voir ci-dessous)* | *à re-chiffrer* | ★★★☆☆ | 🔥🔥 |
| **P-18** | **Contraintes de deckbuilding** : limite de 15 cartes + coût de merge +1 mana + restrictions par classe — ⚠️ **entièrement redistribué** sur P-42 et P-43 *(voir §4)* ; **ses deux points portés par P-43 sont annulés le 2026-10-01** (brainstorm v3, D2 et D3) | — | — | — |
| **P-19** | **Intentions ennemies cachées** en late game | **1 j** | ★★☆☆☆ | 🔥 |
| **P-20** | **Scaling de `mastery` par classe** — ⚠️ **absorbé par P-41** *(voir §4)* | — | — | — |

### P-16 — Le sujet le plus important de ce tier
Les runes de forge `eco` et `quick` (regain de mana / pioche à la lecture d'une carte) rendent le mana quasi illimité, alors que c'est la ressource la plus importante du jeu. Cumulé avec la récompense de mana au Level Up disponible jusqu'en légendaire, le joueur perd toute sensation de contrainte. Le chantier consiste à revoir **l'ensemble** des tables de probabilité et le poids des récompenses par rareté — donc à re-calibrer plusieurs systèmes en même temps, d'où ★★★★☆ malgré un code trivial.
**Interaction connue** : P-02 change la difficulté ressentie via le remélange à sec. ✅ **Levée le 2026-08-06** — P-02 est livré et son playtest validé, la base ne bougera donc plus sous P-16. Calibrer sur l'état actuel, pas sur les chiffres antérieurs au 2026-08-06.

**Son constat d'origine est traité en amont par P-43** *(2026-10-01)* : `eco` et `quick` deviennent rares et à niveau unique, et la récompense de mana passe en mythique (brainstorm v3, D11, D27, D48). **P-16 s'ouvre donc après la dernière vague du programme**, sur la mesure des neuf lots, et hérite de cinq constats que la simulation de l'économie de deck a posés — chiffres et méthode dans son [rapport](possible_upgrades/30-09-2026_simulation_D26_economie_Fable5.md), §5 et §7.2, jamais recopiés ici :
- **les reliques de mana**, qui deviennent la source principale de mana hors courbe ;
- **un puits d'or à créer** : dans le modèle, l'or déborde et ne contraint rien ;
- **la survie après l'acte 5**, que le modèle ne tient pas — à mesurer en jeu avant de calibrer ;
- **la boucle XP / niveau ennemi**, qui fait diverger tout palier constant : la table d'XP par acte se recale à chaque changement de budget ennemi (D58, D67) ;
- **l'échange 3 → 1 et l'événement de fusion** (D29, D56), dont la forme et les coûts restent ouverts (brainstorm §13, Q4 et Q18).
### P-17 — Trois constats, pas cinq

> [!WARNING]
> **Deux des cinq constats d'origine sont faux.** Re-vérifiés contre les données le 2026-08-11 :
> `quick_attack` porte `"cost": 1` (aujourd'hui `assets/data/cards/quick_attack.json`), et les
> `assets/data/classes/<id>/class.json` ne contiennent **aucun champ d'armure** — les trois classes
> n'ont, côté statistiques, que `maxHp`, `maxMana`, `baseDamage`, `luck`, `passiveTrait` et
> `skills`. Les deux entrées viennent de `6_analyse_game_balance.md`,
> reprises sans re-mesure. Détail en Partie III.C de l'[état des
> lieux](analysis_reports/05082026_etat_des_lieux_heros_et_cartes_Opus5.md), points 8 et 9.

| # | Constat d'origine | Statut au 2026-08-11 |
|:---:|:---|:---|
| 1 | Économie de mana permissive | ⚠️ non re-mesuré — **recouvre P-16**, ne pas traiter deux fois |
| 2 | ~~Paladin quasi invulnérable (20 armure de base)~~ | ❌ **faux** — aucune armure dans `assets/data/classes/paladin/class.json` ; son passif donne +2/tour |
| 3 | HP des sbires trop bas | ⚠️ non re-mesuré |
| 4 | ~~`Attaque Rapide` gratuite (0 mana → 3 dégâts + 1 pioche)~~ | ❌ **faux** — `"cost": 1` |
| 5 | Soin répétable | ⚠️ non re-mesuré |

**Périmètre réel : trois constats, dont aucun n'a été re-mesuré.** Les re-vérifier avant d'ouvrir le chantier, comme l'impose le §10.4 — c'est exactement le motif qui a fait tomber deux des cinq. Chacun reste une ligne de JSON ; **c'est le playtest de validation qui coûte**. À traiter dans la même passe que P-16 pour ne calibrer qu'une fois.

### P-18 et P-20 — Redistribués sur le programme P-40→P-44
> [!NOTE]
> **Aucun des deux n'est annulé — les deux sont déplacés**, et ne doivent plus être ouverts
> comme chantiers autonomes sous peine de traiter deux fois le même sujet.
>
> - **P-18** se scinde : « restrictions par classe » devient une conséquence de **P-42** (les pools
>   de classe *sont* la restriction) ; « limite de 15 cartes » et « coût de merge +1 mana » relèvent
>   de **P-43**, qui traite l'économie de deck d'un bloc. **Ces deux points sont annulés le
>   2026-10-01** : le brainstorm v3 retire tout plafond de deck (D2 — la seule limite est la main)
>   et fait de la fusion la source des runes, sans surcoût de mana (D3). Ne rouvrir ni l'un ni l'autre.
> - **P-20** est absorbé par **P-41**, dont les stats de départ différenciées (`armorMastery` pour
>   le Paladin, `critChance` pour le Berserker) sont exactement ce que ce chantier demandait.

---

## 6. Tier D — Dette technique *(≈ 12 jours)*

*Aucun apport joueur direct. À intercaler entre les chantiers de contenu, pas à empiler.*

> [!IMPORTANT]
> **Tier re-vérifié contre le code le 2026-08-04.** La rédaction du 31/07 avait consolidé
> ce tier depuis `technical_debt_report_Opus4.6.md` sans re-mesurer : **six des huit fiches
> énonçaient des faits périmés**, dont deux chantiers déjà livrés le 24/07 — soit une
> semaine *avant* la rédaction. L'ordre interne ci-dessous est celui qui découle des
> constats re-mesurés, pas de celui du 31/07. Chaque fiche corrigée cite désormais le
> `fichier:ligne` ou le commit qui l'établit, de sorte que la prochaine relecture puisse
> la réfuter en une commande.

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| ~~**P-40**~~ | ~~**Nettoyage héros & cartes**~~ ✅ **Clos le 2026-09-15**, **fusionné dans `main` le 2026-09-15 (PR #37)** — chaîne `skills.json` supprimée (`ced306e`), 3 bugs corrigés et un quatrième (`fix/p40-bloc-2`), dérives documentaires re-vérifiées, corpus de formation figé — *lot S1 du programme P-40→P-44* | — | — | — |
| **P-26** | **Lot d'hygiène** : `GameDataRegistry` en `Map` O(1), `MapNode` découplé de `Vector2`, ~~`SkillData` bilingue~~ *(annulé par P-40)* | **1 j** | ★★☆☆☆ | 🔥🔥 |
| **P-22** | **Typage des modèles** : `==`/`hashCode` sur les 12 modèles suivis, sérialisation d'`EventState` | **1,5-2 j** | ★★★☆☆ | 🔥🔥 |
| **P-27** | **Event Bus** (remplace les 13 callbacks de constructeur de `HerosDraftGame`) | **2-3 j** | ★★★★☆ | 🔥 |
| **P-21** | **Couverture de tests → ≥ 50 %** — *mesurer avant de chiffrer* | **2-4 j** | ★★★☆☆ | 🔥🔥 |
| **P-24** | **Routage centralisé** (`GoRouter`, 15 `Navigator.push` en dur) | **2-3 j** | ★★★★☆ | 🔥 |
| **P-23** | **`draft_screen.dart`** : découpe des 691 lignes | **1 j** | ★★☆☆☆ | 🔥 |
| **P-28** | **Validation des entrées** (`gainGold(-50)` passe silencieusement) | **0,5 j** | ★★☆☆☆ | 🔥 |
| **P-25** | **1 bloc `catch` totalement muet** + 8 muets en build release | **0,1 j** *(ou 0,5 j si élargi)* | ★☆☆☆☆ | 🔥 |

### P-40 — Nettoyage héros & cartes *(lot S1 du programme P-40→P-44)*
Trois blocs sans aucune décision de design à prendre, donc exécutable immédiatement et indépendamment de P-41.

> [!NOTE]
> **Bloc 1 livré le 2026-09-04** (`ced306e`). **Blocs 2 et 3 livrés le 2026-09-15**, branche
> `fix/p40-bloc-2`, **fusionnée dans `main` le 2026-09-15 par la PR #37** (`dc15184`) — conception et plan :
> [spec](superpowers/specs/2026-09-15-p40-bloc-2-cartes-et-forge-design.md) ·
> [plan](superpowers/plans/2026-09-15-p40-bloc-2-cartes-et-forge.md), décisions en
> [ADR-094](../.obsidian_vault/_adr/ADR-094-echelle-de-rarete-explicite-et-runes-non-cumulables.md).
> **Bloc 4 tranché le 2026-09-15** : le corpus de formation devient un instantané daté.
> Décisions du propriétaire le même jour : la carte neutre devenue `unique` par l'ancienne fusion de
> légendaires est réparée au chargement (`71d97cb`), et les changements visibles rejoignent la note
> `0.5.1` (`2d19d42`). **P-40 est clos et intégré** : plus rien n'en reste en attente.

1. ~~**Supprimer la chaîne `skills.json`**~~ — ✅ **livré** — 6 entrées de données, `SkillData`, `SkillController`, `SkillState`, les deux `executeSkill` et le champ de sauvegarde. Le système était **inatteignable** : aucun appelant de `_game.executeSkill(...)`, aucun bouton de compétence dans `lib/ui/`. Conception et conséquences — [ADR-084](../.obsidian_vault/_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md). ⚠️ **`applyLifestealBuff()`** a été conservée en paire : c'est la **façade** `RunController.applyLifestealBuff` (`run_controller.dart:438`) qui n'a plus d'appelant, l'implémentation (`run/player_stats_manager.dart:475`) restant appelée par elle. Elle vit dans `RunController`, pas dans le système de compétences ; ~~P-41 doit reprendre ou supprimer les deux~~ — **✅ sans objet depuis P-49** : la stratégie du passif de vol de vie appelle la façade (`passive_strategies.dart:198`), qui a donc retrouvé un appelant. Re-vérifié le 2026-09-20, à la clôture de P-41.
2. ~~**Trois bugs confirmés**~~ — ✅ **corrigés le 2026-09-15**, re-vérifiés d'abord : la rune `enduring` cassée dès le tier 2, la duplication des cartes `unique` par trois voies de copie, la capacité de forge 10 au lieu de 5 des cartes de classe. Un quatrième, de même cause que le dernier, est corrigé avec : trois légendaires fusionnaient en une carte `unique`. Suites relevées sans relever du bloc : §7, correctifs ponctuels.
3. ~~**Dix dérives documentaires**~~ — ✅ **re-vérifiées une à une le 2026-09-15** ([état des lieux](analysis_reports/05082026_etat_des_lieux_heros_et_cartes_Opus5.md), Partie III.C) : cinq étaient déjà corrigées (n° 1, 5 et 6 le 2026-09-05, n° 8 et 9 — P-17 — le 2026-08-11), deux sont **devenues vraies par le code** du bloc 2 (n° 3 et 4, `_rules/03-8`), trois sont corrigées dans le vault (n° 2 `heal_potion`, n° 7 coût des cartes, n° 10 statut d'ADR-051), plus une trouvée en chemin : `_rules/03-1` décrivait encore `CardInstance.temporaryCost`, supprimé.
4. ~~**Le corpus de formation `docs/formation-heros-draft/`**~~ — ✅ **figé en instantané daté le 2026-09-15** (`69fef58`), décision du propriétaire : bandeau en tête de sa page d'entrée, rangé dans `docs/INDEX.md` §12. Constat d'origine *(relevé le 2026-09-05)* : **13 de ses 21 chapitres** documentent la chaîne de compétences supprimée comme du code vivant, listings de source à l'appui — `grep -lE 'SkillController|SkillData|SkillState|executeSkill|skillProvider|skills\.json' docs/formation-heros-draft/ch*.html | wc -l`. Il n'est indexé nulle part dans `docs/INDEX.md` : décider s'il devient un instantané daté ou s'il est mis à jour.

**Double débloquage** : annule le tiers `SkillData` de P-26, et referme le correctif `unique` du §7.

### P-26 — Devenu le meilleur rapport de ce tier
> [!NOTE]
> **Périmètre réduit d'un tiers depuis le 2026-08-07.** Le volet « `SkillData` bilingue » est
> **annulé par P-40**, qui supprime le modèle au lieu de le localiser. Ne pas ouvrir P-26 avant
> P-40. Restent deux dettes sur trois.

Seule fiche du tier dont **les trois constats se vérifiaient encore intégralement** au 2026-08-04, et la seule qui contînt une **violation d'une règle explicite du projet** : `SkillData` n'exposait qu'un `final String name` alors que `CLAUDE.md` impose `_fr`/`_en` sur toute entrée à texte visible — **ce constat est clos depuis le 2026-09-04**, P-40 ayant supprimé le modèle avec son fichier. S'y ajoutent `MapNode.position` typé `Vector2` — un modèle de données couplé à un type Flame, contraire à la séparation de couches du même document — et un `GameDataRegistry` composé de **sept** `List<>` (re-mesuré le 2026-09-05, huit avant la suppression de `SkillData`) parcourues linéairement à chaque lookup. Deux dettes réelles restantes, un risque nul.

### P-22 — Périmètre réduit de moitié
Le constat `==`/`hashCode` tient intégralement : **aucun des 12 modèles suivis** n'en possède. En revanche la fiche du 31/07 réclamait un `toJson` pour `CardInstance` et `ShopState` : **les deux en ont un depuis le commit `3b2365c` du 24/06**, plus d'un mois avant la rédaction. Le seul modèle réellement dépourvu de sérialisation est **`EventState`** — ni `toJson` ni `fromJson`. Comme l'autosave se déclenche à la résolution d'un nœud et non pendant un événement, l'absence n'est pas exploitée aujourd'hui ; elle le deviendrait au premier événement multi-étapes.

> [!NOTE]
> Le tableau colonne par colonne vit dans `.obsidian_vault/_memory_bank/progress.md` §2
> (« Sérialisation Partielle des Modèles »), re-vérifié le 2026-08-04 — il portait les
> deux mêmes erreurs et a été corrigé dans la même passe. Ne pas le recopier ici.

### P-21 — La justification d'origine est tombée
La fiche du 31/07 plaçait ce chantier en tête au motif que `RewardController` n'avait **aucun** test. C'est faux : `test/unit/reward_controller_test.dart` existe, fait 434 lignes, et a été créé par `ec719af` le **24/07**. L'objectif « ≥ 50 % » reste légitime, mais il n'est plus chiffrable sans mesure : lancer `flutter test --coverage` **avant** d'ouvrir le chantier, et re-trancher l'effort à partir du taux réel. Note conservée : P-02 rend testable la règle de tour, alors inécrivable. ✅ **Fait le 2026-08-06** — le chantier a livré **18 tests neufs et 2 réécrits** (212 → 230), non 6 : le total de départ de ce chantier de couverture est donc à re-mesurer, pas à reprendre d'ici.

### P-23 — Rétrogradé : sa « bombe à retardement » a été désamorcée le 24/07
La fiche du 31/07 en faisait « le plus urgent de ce tier ». Ses trois justifications sont périmées : les clés de dispatch i18n en français ont disparu (le `switch` porte sur l'enum `LevelUpRewardType`), le fichier **est** couvert par `test/widget/draft_screen_test.dart`, et le tirage pondéré par la `luck` a été extrait dans `LevelUpRewardService` par le commit `b5ca823` — daté du **24/07**, lui aussi antérieur à la rédaction. Ne subsiste qu'un fichier de **691 lignes** à découper : utile, sans urgence.

### P-25 — Le chiffre « 7 » ne correspond à aucune lecture
Sur les 14 blocs `catch` de `lib/`, **un seul est totalement muet** : `lib/ui/screens/game_screen.dart:438` (`} catch (_) {}`). Deux relancent une `Exception` explicite, trois appliquent un repli documenté, et **huit journalisent via `debugPrint` sous garde `kDebugMode`** — donc muets en build release uniquement. D'où les deux chiffrages : 0,1 j pour la seule ligne réellement fautive, 0,5 j si l'on décide de traiter l'observabilité en release comme un chantier à part entière (ce qui est un autre sujet, à trancher avec P-04).

### P-28 — Une moitié du constat est fausse
`InventoryController.gainGold(int amount)` fait `state.gold + amount` sans aucune validation : `gainGold(-50)` retire bien 50 or silencieusement. **Confirmé.** En revanche « HP peut dépasser `maxHp` » ne tient pas : `PlayerStatsManager.heal()` applique `.clamp(0, maxPv)` (`lib/game/controllers/run/player_stats_manager.dart:112`). Périmètre restant : la validation des montants d'or.

---

## 7. Tier E — Confort, polish & petits correctifs *(≈ 14 jours)*

*À piocher opportunément entre deux gros chantiers, ou quand un playtest les fait remonter.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| **P-29** | **Lot P2 animations** : signature VFX des 6 cartes de classe + différenciation réelle feu/glace/foudre/poison | **4-6 j** | ★★★☆☆ | 🔥🔥 |
| ~~**P-30**~~ | ~~Menu de **debug** (`add_gold`, `spawn_relic`, `jump_to_floor`…)~~ ✅ **Livré le 2026-09-09**, fusionné dans `main` le 2026-09-15 (PR #36) — manipulateur de run *et* éditeur de contenu, voir ci-dessous | — | — | — |
| **P-31** | **Nœuds Trésor 💎 & Mystère ❓** sur la carte — ⚠️ **prérequis de rendu**, voir ci-dessous | **1-2 j** *(hors prérequis)* | ★★☆☆☆ | 🔥 |
| **P-32** | **Historique de notifications** (panneau consultable, type chat) | **1-2 j** | ★★☆☆☆ | 🔥 |
| **P-33** | **Système d'achievements / trophées** | **2-3 j** | ★★★☆☆ | 🔥 |
| **P-34** | **Animation de fusion 3→1** (mise en scène de la fusion de cartes) | **1 j** | ★★☆☆☆ | 🔥 |
| **P-35** | **Onglet Reliques** dans le dictionnaire | **0,5-1 j** | ★☆☆☆☆ | 🔥 |
| **P-36** | **Focus souris sur un ennemi** → panneau de stats détaillé | **0,5-1 j** | ★★☆☆☆ | 🔥 |
| **P-37** | **Icônes de type de dégâts** dans les descriptions de cartes | **0,5 j** | ★☆☆☆☆ | 🔥 |
| **P-38** | **Dashboard de perf** (FPS, drops) dans les logs de debug | **1 j** | ★★☆☆☆ | 🔥 |
| **P-39** | **Skins de héros** débloquables | **3 j+** *(art)* | ★★☆☆☆ | 🔥 |
| **P-54** | **Infobulles des cartes revisitées** — la reprise que le propriétaire a demandée en tranchant PN12 (vague 5) : les infobulles des cartes du deck, Flutter et Flame, laissées telles quelles par la vague ; elles pourront lire les icônes et les phrases par sorte d'effet que la tuile de signature emploie (`effect_icons.json`, `effect_line_texts.dart`), comme les intentions ennemies · [ADR-114](../.obsidian_vault/_adr/ADR-114-les-evolutions-de-signature.md) | *à chiffrer en spec* | ★★☆☆☆ | 🔥🔥 |
| **P-55** | **Une seule table d'icônes partout** — sous P-6 (a) (vague 5), passer sur `assets/data/effect_icons.json` ce qui garde encore sa propre table : **les faces des cartes** (`getEffectVisuals`, Flutter et Flame, aujourd'hui égales au document par un test), **les émojis des statuts ennemis** (Flame, `status_indicator.dart`) et **l'icône de la rune *Précis*** (`gps_fixed_rounded`, le Vulnérable des cartes), à aligner sur le critique `flare_rounded` · [ADR-114](../.obsidian_vault/_adr/ADR-114-les-evolutions-de-signature.md) | **0,5-1 j** | ★★☆☆☆ | 🔥 |
| **P-47** | **Seconde passe audio** — sonoriser l'économie et la fin de partie, réveiller le niveau 1 de la chaîne de repli, revoir le mixage | **1-2 j** *(+ ~10 bruitages)* | ★☆☆☆☆ | 🔥🔥 |

### P-30 — Menu de debug

> ✅ **Livré le 2026-09-09**, en deux lots, sur la branche `feat/menu-debug-lot-2` — **fusionnée dans
> `main`** le 2026-09-15 par la PR #36 (`5d62709`), **124 commits** comptés après la fusion
> (`git rev-list --count --no-merges 5d62709^1..5d62709^2`), dernier commit de code `2c9ba6d`. Le périmètre a dépassé la ligne d'origine :
> au manipulateur de run s'est ajouté un éditeur de contenu, que P-48 avait rendu possible, puis
> son formulaire inféré (2026-09-14) et son habillage « éditeur » (2026-09-15).

| Lot | Contenu | Conception |
|:---|:---|:---|
| 1 | Run debug déclarée au lancement, tiroir ancré sur la carte et en combat — [ADR-087](../.obsidian_vault/_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md), [ADR-088](../.obsidian_vault/_adr/ADR-088-tiroir-de-debug-ancre-et-sortie-de-combat-par-sa-pr.md) | [spec](superpowers/specs/2026-09-05-menu-debug-lot-1-manipulateur-de-run-design.md) · [plan](superpowers/plans/2026-09-05-menu-debug-lot-1.md) |
| 2 | Éditeur de contenu, puis création guidée — [ADR-089](../.obsidian_vault/_adr/ADR-089-editeur-de-contenu-seam-disque-et-validation-totale.md), [ADR-090](../.obsidian_vault/_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md) | [spec](superpowers/specs/2026-09-06-menu-debug-lot-2-editeur-de-contenu-design.md) · [plan](superpowers/plans/2026-09-06-menu-debug-lot-2.md) · [spec création guidée](superpowers/specs/2026-09-08-editeur-de-contenu-creation-guidee-design.md) · [plan](superpowers/plans/2026-09-08-editeur-de-contenu-creation-guidee.md) |
| 2 | Formulaire inféré du document, vocabulaires du disque, sons et images importés — [ADR-092](../.obsidian_vault/_adr/ADR-092-formulaire-infere-du-document-et-ressources-liees.md) | [spec](superpowers/specs/2026-09-14-editeur-de-contenu-formulaire-infere-et-ressources-design.md) · [plan](superpowers/plans/2026-09-14-editeur-de-contenu-formulaire-infere-et-ressources.md) |
| 2 | Habillage « éditeur » : onglets, explorateur, inspecteur, barre d'actions, contrat de choix — [ADR-093](../.obsidian_vault/_adr/ADR-093-habillage-editeur-jetons-nommes-et-contrat-de-choix.md) | [spec](superpowers/specs/2026-09-15-editeur-de-contenu-habillage-editeur-design.md) · [plan](superpowers/plans/2026-09-15-editeur-de-contenu-habillage-editeur.md) |

**Reste ouvert**, sans chiffrage :

- **La modification d'entité** a reçu ses corrections (formulaire inféré, commit `47f6731`) et chaque
  fichier livré en fait l'aller-retour en test (`25b2945`). La création est vérifiée : un redémarrage à
  chaud suffit (2026-09-14). Le propriétaire a vérifié à l'œil l'habillage et l'import de ressources
  le 2026-09-15 ; aucune passe dédiée à la modification d'une entité existante n'est consignée.
- **Suites différées de l'habillage** (2026-09-15), petites et sans risque de données :
  - les champs texte ont perdu leur nom accessible — le libellé est frère du champ, pas son parent
    (envelopper la rangée d'un `MergeSemantics`) ;
  - `EditorColors` : 18 jetons sur 33 n'ont qu'un emploi, plusieurs presque identiques à un voisin
    (mesuré le 2026-09-15) — à consolider ;
  - sur une fenêtre très basse, la barre d'actions fixe peut écraser le formulaire (seuil non mesuré) ;
  - « aller au champ » reste inerte pour une faute dont le champ n'a pas d'ancre montée.
- ~~**Les cartes de signature ne sont pas filtrées par classe** en boutique ni sur le bonus de
  boss~~ — ✅ **fait le 2026-09-21**, commit `3727f09`,
  [ADR-101](../.obsidian_vault/_adr/ADR-101-predicat-de-proposabilite-unique-et-draft-de-depart.md).
  `CardData.isOfferableTo` porte le prédicat, la boutique et le bonus de boss `doubleXp` l'appellent ;
  le draft de départ reste délibérément dehors, gardé par un test. **Livré sans note de version** :
  le défaut était **latent**, les six cartes de classe étant toutes `unique` et donc déjà exclues
  par `CardRarity.isAcquirable` — rien n'avait jamais fuité. **C'était la condition préalable à
  P-42, elle est levée.**
- **Une écriture de l'éditeur peut laisser un dossier de classe vide**, qui fait rougir la suite :
  `hero_display_order_test` lit `class.json` dans chaque dossier sans garde. Constaté le 2026-09-15
  sur un dossier `gambler` vide, supprimé depuis ; `entity_writer.dart` affirme au contraire un tel
  dossier « sans conséquence ».

### P-31 — Ne pas ouvrir sans lire le prérequis

> [!WARNING]
> **L'identité visuelle d'un nœud (icône + couleur + libellé) est écrite à quatre endroits**, dont
> deux `switch` distincts dans le seul `map_node_widget.dart`. Ajouter Trésor et Mystère revient
> donc à modifier quatre fichiers et à maintenir quatre listes synchronisées à la main.
>
> Aggravant, vérifié le 2026-08-11 : `map_legend.dart` **ne référence jamais `MapNodeType`** — il
> code en dur `Icons.flash_on` / `Colors.white` et consorts. Les widgets de tutoriel
> (`tutorial_map_widget.dart`, `tutorial_node_types_widget.dart`) font de même. Il n'existe donc
> **aucun lien de type** entre l'enum et trois de ses quatre rendus : le compilateur ne signalera
> rien, et un nœud neuf apparaîtra simplement absent de la légende et du tutoriel.
>
> Le chiffrage « 1-2 j » de P-31 suppose ce prérequis déjà traité. Analyse complète et pistes de
> correction : [brainstorm du 11/08](possible_upgrades/11-08-2026_systeme_carte_visuel_et_noeuds_Opus5.md).
> Le même prérequis conditionne le volet visuel de **P-12** (Biomes).

### Correctifs ponctuels signalés dans `upgrade_ideas.md` (non estimés séparément, ≈ 1,5 j au total)
- ~~Exclure les cartes de rareté `unique` du menu de draft post-boss~~ → **repris par P-40**, qui en identifie la cause exacte (le pool source du draft post-boss est devenu *le deck du joueur*, ADR-051 n'a donc pas été supprimé mais contourné) et **deux voies de duplication supplémentaires** : le Miroir Magique de boutique et la récompense « Miroir » de level-up. ✅ **Corrigé le 2026-09-15** (P-40 bloc 2, `DeckState.copyableCards`).
- **Le badge « Usage unique », l'avertissement d'infobulle et les particules d'épuisement ignorent Persistant**, à tout tier : la carte part en défausse mais le jeu l'annonce épuisée. `CardInstance.exhaustsOnPlay` est prêt à servir de source unique. *(Relevé le 2026-09-15, spec du bloc 2 de P-40, §6.)*
- **Un Miroir sans carte copiable échoue en silence** — deck réduit à ses cartes de classe : le Miroir de montée de niveau termine le draft sans rien donner, celui de la boutique ne s'ouvre pas. Masquer le choix ou prévenir le joueur, avec ses textes bilingues : décision d'interface. *(Même source.)*
- **La forge peut proposer une rune non cumulable que la carte porte déjà** : un emplacement gaspillé si le joueur la prend. *(Même source.)*
- Vérifier que la règle anti-répétition de nœuds fonctionne réellement, et que les quotas par acte sont respectés.
- Repositionner la popup d'aperçu des améliorations d'une carte (forge et tous les autres écrans concernés).
- Mettre `docs/animations/card_animations_system.md` en conformité avec le code (documentation fausse sur 4 points).
- **Un `flatBonus` qui vise un effet absent de sa signature est accepté en silence par le chargeur** : l'évolution ne change rien, sans faute nommée. Le refuser au chargement, en nommant l'évolution. *(Relevé le 2026-11-04, compte rendu de la vague 5, §4.)*
- **`DraftScreen` se quitte par le retour système sans choisir** : le draft de montée de niveau ne pose pas de `PopScope`, à la différence de l'écran d'évolution (S19), de l'événement et du repos. *(Même source.)*
- ✅ ~~**Le rideau de montée de niveau de la carte est en français en dur et ne dit pas ce qui attend**~~ — **réglé le 2026-11-07 sur la branche de la vague 5** : un rideau par ce qui attend, ses textes aux ARB (D80 à D82, [ADR-115](../.obsidian_vault/_adr/ADR-115-le-choix-libre-des-evolutions-et-les-rideaux-de-la-carte.md)). *(Même source.)*
- **À 360 px de large, le compteur d'or de la barre de la carte chevauche « RELIQUES » et « CHANCES »** dans le rendu de test, dont la police diffère du jeu : à confirmer sur un vrai téléphone avant de corriger. *(Relevé le 2026-11-07, série de corrections de la vague 5.)*

---

### Défauts et réserves laissés par le chantier « Économie unifiée et catalogue » (non estimés)

*Portés ici le 2026-11-19, à la clôture du chantier, depuis les sections « pour la file » de ses comptes rendus. Seuls ceux qui touchent au jeu ou à une décision y sont ; les mineurs techniques — tests faibles, polissage, factorisations, aides de test — restent dans ces sections : [vague 1, §5](superpowers/reports/2026-10-02-economie-et-catalogue-vague-1-compte-rendu.md), [vague 2, §5](superpowers/reports/2026-10-02-economie-et-catalogue-vague-2-compte-rendu.md), [vague 3, §5](superpowers/reports/2026-10-04-economie-et-catalogue-vague-3-compte-rendu.md), [vague 4, §4](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-compte-rendu.md), [vague 5, §4](superpowers/reports/2026-11-03-economie-et-catalogue-vague-5-compte-rendu.md), [vague 6, §4](superpowers/reports/2026-11-15-economie-et-catalogue-vague-6-compte-rendu.md), [vague 7, §4](superpowers/reports/2026-11-16-economie-et-catalogue-vague-7-compte-rendu.md), [vague 8, §4 et §7](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).*

- **La fin de la phase ennemie se joue après une victoire constatée par les statuts** (S9) : *Bénédiction* et *Prière* y soignent d'un tour de trop. **Bloquant pour le premier contenu qui pose du Feu ou du Poison sur le héros.** Garde suggérée dans `startPlayerTurn` et `endEnemyTurn`, avec un test ; **corrigé par la vague 1 du bestiaire, fusionnée le 2026-11-22** ([ADR-122](../.obsidian_vault/_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md)). *([vague 7, §4](superpowers/reports/2026-11-16-economie-et-catalogue-vague-7-compte-rendu.md), [vague 8, §4](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).)*
- **Une Faiblesse de N tours ne réduit que N − 1 attaques** : elle vieillit avant l'action de son porteur. Antérieur au chantier (*Sentence*, `0.5.7`) ; les cartes de la tranche 3 allongent leurs durées d'un tour pour compenser, le moteur n'a pas changé (A19, test manuel T20). *([vague 8, §4](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).)*
- **L'ennemi affiche Vulnérable au-delà de 4 points et la Faiblesse au-delà de 2**, quand les dégâts plafonnent (test manuel T19). *([vague 8, §4](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).)*
- **La main ne se redessine pas sur un changement du seul état de combat** — antérieur. *([vague 8, §7](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).)*
- **À trancher : quitter un combat avant d'y mourir rejoue le combat** (ADR-069) ; la question est consignée dans `docs/possible_upgrades/upgrade_ideas.md`. *([vague 8, §7](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md).)*
- **Le dialogue de fusion garde des textes français en dur** (`deck_screen.dart`, la consigne « Sélectionnez exactement 3 cartes… ») : un joueur anglais les voit. *([vague 2, §5](superpowers/reports/2026-10-02-economie-et-catalogue-vague-2-compte-rendu.md).)*
- **La description de *Flux de Mana* écrit « jamais sous 2 » en dur**, juste tant que son seuil plancher vaut 2 : un paramètre `{floor}` la tiendrait à jour. *([vague 3, §5](superpowers/reports/2026-10-04-economie-et-catalogue-vague-3-compte-rendu.md).)*
- **La section « Butin de Reliques » de la fiche des probabilités ne montre pas les chances des tirages** : dès Chance 10 elle normalise ses quatre poids quand les tirages les prennent en cascade, et la relique du boss « relique » se tire sur ses propres poids ; le test verrouille sa propre copie de la formule. *([vague 3, §5](superpowers/reports/2026-10-04-economie-et-catalogue-vague-3-compte-rendu.md), relevé le 2026-10-04.)*
- **Chez le Berserker, les reliques d'Armure de début de tour** (*Talisman de fer*, *Encensoir*) **ne donnent aucune Puissance** : leur Armure se convertit dans un tour qui meurt au même tic ; et **une carte d'Armure ne dit pas la Puissance qu'elle donnera**. *([vague 1, §5](superpowers/reports/2026-10-02-economie-et-catalogue-vague-1-compte-rendu.md), relevé le 2026-10-02, non re-vérifié depuis.)*
- **L'ennemi visé par la dernière carte garde sa bordure ambre pendant qu'une signature est armée**, la même que celle du survol : au tactile, le joueur peut croire que la signature le frappera. *([vague 4, §4](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-compte-rendu.md), S12, non re-vérifié depuis.)*
- **Un banc de test de l'écran de combat** : la glue entre l'écran, Flame et les contrôleurs n'a aucune garde automatique (D77), que la leçon 5 de la vague 4 demandait de porter ici. *([vague 4, §5](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-compte-rendu.md).)*
- **Éditeur de contenu (debug)** : une relique peut y choisir le déclencheur des cartes de dégâts, ou celui des dégâts subis, et ne se déclenchera jamais ; il nomme encore « carte » les champs d'une signature ; il accepte une carte à coût en Armure sous un passif sans classe unique. *([vague 8, §4](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md), [vague 4, §4](superpowers/reports/2026-10-16-economie-et-catalogue-vague-4-compte-rendu.md), [vague 5, §4](superpowers/reports/2026-11-03-economie-et-catalogue-vague-5-compte-rendu.md).)*
- **À écrire avec le premier contenu qui en aura besoin** : la phrase de l'appui long d'une signature à plusieurs coups (« ×N ») et celle d'une signature qui poserait la *Source de Mana*. *([vague 8, §7](superpowers/reports/2026-11-18-economie-et-catalogue-vague-8-compte-rendu.md), [vague 6, §4](superpowers/reports/2026-11-15-economie-et-catalogue-vague-6-compte-rendu.md).)*
- **`CLAUDE.md`, flux de contenu, étape 2**, ne dit pas qu'un dossier de lot `cards/<passif>/` exige lui aussi sa ligne dans `pubspec.yaml`, comme une classe ou un ennemi — `tool/sync_assets.dart` l'écrit, mais la consigne ne le dit pas. *([vague 5, §4](superpowers/reports/2026-11-03-economie-et-catalogue-vague-5-compte-rendu.md), [vague 6, §4](superpowers/reports/2026-11-15-economie-et-catalogue-vague-6-compte-rendu.md).)*

### P-47 — Seconde passe audio
Le moteur est livré, éprouvé en production depuis `0.5.0`, et **il reste sous-exploité**. Rien ici n'est bloquant ni structurant : c'est de la couverture et du mixage, à piocher quand l'envie d'entendre le jeu revient. À faire de préférence avec **P-46** (§3, Tier A), pour n'avoir qu'une seule campagne d'écoute.

**Ce qui n'a toujours pas de son.** Les écrans ont leur retour de bouton via `uiTap`, mais **aucun n'a de son pour son action propre** : achat en boutique, fusion à la forge, échange de relique, repos, résolution d'événement, gain d'or, montée de niveau. Et la fin de partie — victoire comme défaite — est muette. S'y ajoute le dernier `// TODO: Audio Hook` du dépôt, `floating_text.dart:166`, seul rescapé de P-03.

> [!IMPORTANT]
> **Le niveau 1 de la chaîne de repli n'est utilisé nulle part.** Aucune entité de
> `assets/data/*.json` ne déclare de `sfx` propre : le mécanisme qui permet à *une* carte ou
> *un* ennemi d'avoir sa signature sonore est construit, testé, et dort. Le donner à quelques
> cartes de classe et aux boss coûte une clé JSON par entité, sans une ligne de Dart —
> voir [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.4.
>
> Cas à part : **`RelicData.sfx` est parsé mais mort**, faute de moment de relique. C'est le
> seul des trois modèles porteurs de `sfx` dans ce cas, et le combler demande un `GameMoment`
> plus un site d'appel, donc du code.

**Ce qui mérite d'être retouché.** Le mixage n'a jamais été passé en revue d'ensemble : les volumes ont été posés un par un. Deux points connus — trois `DraftCardReel` émettent leur `reelTick` **simultanément** sur l'écran de niveau, et `_poolMinPlayers` vaut 1, si bien que la première superposition d'un son donné garde encore l'ancienne latence d'allocation ([ADR-083](../.obsidian_vault/_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md)). Le fondu enchaîné de la musique est accepté mais **jamais honoré** (`fadeMs`), limitation assumée décrite dans [`_patterns/16-00`](../.obsidian_vault/_patterns/16-00-architecture-du-systeme-audio.md) §16.4.

> [!WARNING]
> **Le build Windows n'est compilé qu'au moment du tag.** `ci.yml` ne tourne que sur
> `ubuntu-latest` ; c'est ce qui a transformé une dérive de toolchain MSVC en release cassée
> plutôt qu'en PR rouge, lors de la publication de `0.5.0`. Le correctif en place
> (`_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS`, `windows/CMakeLists.txt`) est une
> **suppression** : l'en-tête `<experimental/coroutine>` est annoncé pour disparaître, donc un
> futur MSVC recassera le build — au tag, encore. Arbitré le 2026-09-01 : on n'ajoute pas de
> job Windows au CI. À rouvrir si le cas se reproduit.

---

## 8. Corrections à apporter à la documentation existante

Constats faits en consolidant ce document — **à traiter avant de se fier aux anciens rapports** :

| # | Constat | Vérifié le 31/07 | Action |
|:---:|:---|:---|:---|
| 1 | `backlog_and_roadmap_report_22072026.md` présente « Persistance / Sauvegarde » comme le Jalon 1 immédiat | Livré en v3.2.0 (ADR-069) le 24/07 | Marquer le rapport comme superseded par ce document |
| 2 | `progress.md` §4 liste `map_screen.dart` (2 471 lignes) et `game_screen.dart` (1 667 lignes) comme chantiers **critiques** | **418** et **555 lignes** réellement | Retirer de la roadmap de dette — chantier clos le 24/07 |
| 3 | Métriques de tests contradictoires selon les documents | `progress.md` en-tête : « 145+ » · `progress.md` §Fiabilité : « 106 » · `activeContext.md` : « 211/211 » | ✅ **Fait le 2026-08-20** — `progress.md` porte la mesure unique, re-mesurée à chaque passe, et `ci.yml` la vérifie à chaque push |
| 4 | `pubspec.yaml` à `0.1.0+1` vs `patch_notes.json` à `0.4.7` | Confirmé | → **P-01** — ✅ clos le 2026-08-03 |
| 5 | Taux de complétion divergents | Rapport 22/07 : « ~86 % de 146 items » · `progress.md` §3 : « ~60 % de 95 items » | Recompter sur la base de ce document |
| 6 | Aucun `.github/workflows/` | Confirmé | → **P-04** — ✅ clos le 2026-08-20 (trois workflows) |
| 7 | `systemPatterns.md` : `## 2.` porte un `### 2.1.bis` et **deux** sous-sections `### 2.5` (`ShopController` et Immutabilité Stricte des Modèles d'État) | Constaté le 2026-08-20 | Slugs distincts → aucune collision de nom de fichier, mais la numérotation reste à trancher. Re-vérifié le 2026-09-15 : les en-têtes `### 2.5` ont quitté l'index le 2026-09-14, la double numérotation demeure dans les noms de fiche (`02-5-immutabilite-…`, `02-5-shopcontroller`) et le libellé `2.1.bis` |
| 8 | `CLAUDE.md`, « Data-Driven Content Workflow », étape 2 : elle dit qu'un dossier de classe ou d'ennemi neuf exige sa ligne de `pubspec.yaml`, **pas qu'un dossier de lot `cards/<passif>/` l'exige lui aussi** | Constaté le 2026-11-04 (compte rendu de la vague 5, §4) — trois dossiers de lot déclarés par `sync_assets` à la vague 5, [ADR-112](../.obsidian_vault/_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md) | Ajouter la demi-phrase à l'étape 2 ; `CLAUDE.md` n'est pas de la main de `memory-bank-sync` |

---

## 9. Séquencement proposé

Trois jalons, pensés pour que chaque bloc se termine sur quelque chose de jouable et mesurable.

```mermaid
gantt
    title Séquencement proposé — à partir du 31/07/2026
    dateFormat YYYY-MM-DD
    section Jalon 1 — Socle
    P-01 Resync version (clos)    :done, j1a, 2026-08-01, 1d
    P-02 Assainissement pioche    :done, j1b, after j1a, 3d
    P-04 CI/CD                    :done, j1c, after j1a, 3d
    P-03 Audio (clos)             :done, j1d, after j1b, 7d
    section Jalon 2 — Feel & contenu
    P-06 P0 animations            :j2a, after j1d, 3d
    P-07 P1 juice                 :j2b, after j2a, 6d
    P-08 Cadre ennemi (proto)     :j2c, after j2a, 1d
    P-05 Bestiaire par vagues     :j2d, after j2c, 3d
    section Jalon 3 — Structure
    P-10 Finale + Victoire        :j3a, after j2b, 5d
    P-11 Historique des runs      :j3b, after j3a, 3d
    P-16 Refonte probabilités     :j3c, after j3b, 3d
```

### Jalon 1 — Socle *(≈ 11 j annoncés)* → ~~P-01~~ ✅, ~~P-02~~ ✅, ~~P-04~~ ✅, ~~P-03~~ ✅
> [!NOTE]
> ✅ **Jalon clos le 2026-08-25**, avec la livraison de P-03. Son estimation réelle (6-9 j hors
> sourcing) dépasse celle annoncée ci-dessus — voir le détail dans sa propre section §2.

Corrige les règles cassées, comble le trou audio, automatise la distribution. **Rien de nouveau n'est ajouté** — c'est délibéré : tout ajout de contenu posé sur l'ancienne pioche aurait dû être re-testé après P-02, désormais livré.

### Jalon 2 — Feel & contenu *(≈ 14 j)* → P-06, P-08 (proto), P-07, P-05
L'ordre compte : P-06 crée `vfx_tokens.dart` dont P-07 dépend ; le prototype de P-08 tranche le pipeline d'assets dont dépendent les sprites de P-05, à lancer en production dès la décision prise. À la sortie de ce jalon, le jeu devrait être nettement plus agréable à jouer sans qu'aucun système n'ait changé de forme.

### Jalon 3 — Structure *(≈ 11 j)* → P-10, P-11, P-16
Donne une fin à une run, archive les résultats, puis recalibre l'économie **une fois** que P-02 et le nouveau contenu ont stabilisé la base. Intercaler **P-26 et P-25** (1,1 j de dette à faible risque ; la violation bilingue de `SkillData` qu'y comptait ce paragraphe est close depuis le 2026-09-04, P-40 ayant supprimé le modèle) selon l'humeur — c'est le couple qui remplace l'ancienne recommandation « P-23 et P-25 », P-23 ayant été rétrogradé après re-vérification.

**Au-delà** : P-14 (Variantes d'Élite) et P-13 (méta-progression) sont les deux gros morceaux suivants ; P-12 (Biomes) est prêt côté code mais attend 15 illustrations — c'est le seul chantier qu'il est rationnel de lancer *maintenant* côté art, en parallèle de tout le reste.

### Le programme P-43 → P-42 → P-44 lot 1, par vagues *(du 2026-10-01 au 2026-11-19 — clos)*
✅ **Clos le 2026-11-19** : neuf vagues, de la vague 0 à la vague 8, de `0.5.2` à `0.6.0`, la dernière fusionnée par la PR #56 et taguée `v0.6.0` ; méthode léguée : [ADR-120](../.obsidian_vault/_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md). **Le prochain chantier se choisit dans ce document**, par le propriétaire. *Ce qui suit est le texte d'avant la clôture.* Le programme « Identité de classe & catalogue » (§4) passe devant les jalons 2 et 3. Il se livre **par vagues, une par version du jeu** ([ADR-102](../.obsidian_vault/_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md)), et **son séquencement n'est pas tenu ici** : les vagues, leurs versions et leur journal sont dans le [fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md). **P-16, prévu au jalon 3, attend sa dernière vague** : il calibrera sur les neuf lots de cartes, pas avant. Les jalons 2 et 3 restent ouverts ; ils n'ouvrent pas les mêmes fichiers que le programme, hormis P-05, dont dépendent les lots 2 à 4 de P-44.

### Plus tard, avant la `1.0.0` — sans identifiant ni place dans la file

Idées retenues par le propriétaire, mais loin derrière le reste : elles ne reçoivent un `P-xx` que le
jour où elles entrent dans la file.

**Refonte complète du système de sauvegarde** *(noté le 2026-09-16)*. Aujourd'hui, `SaveService` tient
**une seule partie en cours**, écrite automatiquement quand un nœud de carte est résolu et reprise par
« Continuer ». Il deviendra un vrai système de sauvegarde :

- **plusieurs sauvegardes** possibles, et non plus une seule partie en cours ;
- **chargeables à n'importe quel moment**, pas seulement depuis l'écran d'accueil ;
- chacune avec **ses propres informations et données** : de quoi la reconnaître avant de la charger ;
- **en tenant compte de la version** du jeu qui l'a écrite.

> [!IMPORTANT]
> **Jusqu'à la `1.0.0`, les sauvegardes ne se transfèrent pas d'une version à l'autre**, et ce n'est
> pas un défaut : le jeu est en alpha. Une partie d'une ancienne version peut être effacée ou devenue
> inutilisable. Aucun chantier d'ici là ne doit se donner la compatibilité des sauvegardes comme
> objectif ; la chaîne de migration posée par P-41 lot A
> ([ADR-095](../.obsidian_vault/_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md))
> n'est à étendre que si un changement de format l'impose.

**À trancher en spec, le moment venu** — rien n'est décidé : nombre et nature des emplacements
(manuels, automatiques, les deux), ce que « à n'importe quel moment » autorise (en combat ou non —
`SaveService` n'est aujourd'hui jamais appelé en combat), les métadonnées affichées, le support de
stockage (`shared_preferences` n'est pas taillé pour plusieurs parties, même réserve que **P-11**),
le sort des sauvegardes d'une autre version, et l'articulation avec le stockage de profil de **P-13**.

---

## 10. Ce qu'il faut retenir

1. **Quatre chantiers font l'essentiel de la valeur** : audio (P-03), pioche (~~P-02~~ ✅), juice (P-07), et une condition de victoire (P-10). Le reste est de l'accumulation.
2. **Le chemin critique n'est presque jamais le code** — c'est le son (~~P-03~~ ✅ bruitages, P-46 musiques, P-47 couverture), les sprites (P-05, P-15), les illustrations (P-12) et le playtest de calibration (P-16, P-17). Lancer ces productions en parallèle du développement, pas après.
3. **P-02 avant tout ajout de contenu**, et **P-16 après P-02** — ✅ *les deux conditions sont remplies depuis le 2026-08-06 (code livré, playtest validé)*. P-16 peut désormais s'ouvrir sans risque de calibrer deux fois.
4. La dette technique restante est réelle mais **nettement plus faible que ne le disent les anciens documents** : les deux god classes UI sont résolues, la persistance est livrée, et la re-vérification du Tier D le 2026-08-04 a montré que **six de ses huit fiches énonçaient des faits périmés** — deux chantiers y étaient même déjà livrés. Corollaire de méthode : **une fiche de dette non re-mesurée depuis plus d'une semaine doit être re-vérifiée contre le code avant d'être ouverte**, jamais crue sur parole. Les tiers A, B, C et E n'ont pas encore subi ce contrôle.

---

*Document à relire et re-prioriser après chaque jalon. Les identifiants `P-xx` sont stables : les réutiliser dans les specs, les plans d'implémentation et les entrées de `decisionLog.md` pour garder la traçabilité.*
