# 🗺️ Roadmap Priorisée — Hero's Draft

**Date de rédaction** : 31 juillet 2026
**Version du projet au moment de la rédaction** : v3.5.1 (ADR-073) — branche `main`, arbre propre
**Périmètre** : consolidation de **toutes** les améliorations documentées à ce jour (8 brainstorms de `docs/possible_upgrades/`, `backlog_and_roadmap_report_22072026.md`, `progress.md` §3-§5, `upgrade_ideas.md`, audit de dette non documentée du 24/07)
**Nature du document** : document de pilotage réutilisable — **source unique du « reste à faire »**. Il remplace `backlog_and_roadmap_report_22072026.md` (archivé), ainsi que les anciens §3 et §4 de `progress.md` (archivés). Maintenu par le skill `memory-bank-sync` : tout chantier livré y est coché dans la même passe. **Un chantier livré se réduit à une ligne** — ✅, date, version, ADR, et ce qui en reste ouvert ; ses faits de clôture (PR, commit, tag, CI) sont à l'historique des releases de `progress.md`. Récits de livraison d'avant le 2026-12-09 : [archive](archives/2026-12-09-ROADMAP-avant-remise-au-format.md).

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
    P05["P-05 Bestiaire + langage des intentions ✅ clos"] --> P14[P-14 Variantes d'Élite]
    P05 --> P15["P-15 Tiers 2-5 ✅ clos"]
    P06[P-06 P0 animations] --> P07[P-07 P1 juice]
    P06 --> P08["P-08 Cadre ennemi ✅ clos"]
    P10[P-10 Finale + VictoryScreen] --> P11[P-11 Historique des runs]
    P11 --> P13[P-13 Méta-progression]
    P09["P-09 Boss multi-phases ✅ clos"] -.mécanisme de seuil HP réutilisable.-> P10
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

✅ **Clos le 2026-08-03** : le numéro de version appartient au skill `patch-notes-writer`, qui l'écrit ensemble dans `patch_notes.json`, `pubspec.yaml` et `site/_site/versions.json`.

### P-02 — Assainissement de la pioche

✅ **Livré le 2026-08-06** : remélange à sec (la défausse ne revient dans la pioche que si celle-ci est vide), arrêt net sur main pleine — [ADR-078](../.obsidian_vault/_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md).

### P-03 — Audio

✅ **Livré le 2026-08-25, publié en `0.5.0`** : un directeur audio central, scènes et moments déclarés en donnée ; bruitages en WAV, musiques en MP3 ([`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.3). Le silence des scènes musicales est voulu (ADR-082, D5). Les quatre musiques sont parties vers **P-46**, la couverture et le mixage vers **P-47** — [ADR-082](../.obsidian_vault/_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md), [ADR-083](../.obsidian_vault/_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) (D6, à lire avant P-07).

### P-04 — CI/CD

✅ **Clos le 2026-08-20**, en deux lots : la chaîne CI/CD (trois workflows, garde-fou de version à trois fichiers, smoke test, annonce Discord), puis le site vitrine, publié en `0.4.8` — [ADR-079](../.obsidian_vault/_adr/ADR-079-chaine-de-release-declenchee-par-tag-et-garde-fou.md), [ADR-080](../.obsidian_vault/_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

---

## 3. Tier A — Contenu & feel à fort impact *(≈ 20 jours)*

*Ce que le joueur voit et ressent immédiatement.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| ~~**P-05**~~ | ~~**Le bestiaire**~~ ✅ **clos le 2026-12-17** — dix vagues, `0.6.1` à `0.7.0` — §3, P-05 | — | — | — |
| **P-06** | **Lot P0 de l'audit animations** (12 correctifs : tokens VFX, perf, z-order, bugs) | **2-3 j** | ★★☆☆☆ | 🔥🔥 |
| **P-07** | **Lot P1 « juice »** (hit-stop, screenshake, héros qui attaque, impacts, idle, mort) | **4-6 j** | ★★★☆☆ | 🔥🔥🔥 |
| ~~**P-08**~~ | ~~**Cadre d'ennemi**~~ ✅ **clos le 2026-11-25** — §3, P-08 | — | — | — |
| ~~**P-09**~~ | ~~**Boss multi-phases**~~ ✅ **clos le 2026-12-17**, avec P-05 — §3, P-09 | — | — | — |
| **P-46** | **Sourcing des 4 musiques** (menu, carte, combat, boss) — le moteur est livré, seuls les fichiers manquent | **0,5 j** *(+ 4 pistes)* | ★☆☆☆☆ | 🔥🔥 |
| **P-57** | **La face de carte en pixel art** — les sept dessins aux cinq raretés, les cadres de rareté, les icônes et les runes en pixels, la nouvelle mise en page — [cadrage](possible_upgrades/17-12-2026_cadrage_illustrations_cartes_Opus5.md) clos | **3-4 j** *(+ export des assets)* | ★★★☆☆ | 🔥🔥🔥 |
| ~~**P-45**~~ | ~~**Fidélité du tutoriel**~~ ✅ **Livré le 2026-08-23**, publié en `0.4.9` — 50 écarts corrigés entre `lib/tutorial/` et le jeu réel, tutoriel étendu de 13 à 15 étapes — voir [ADR-081](../.obsidian_vault/_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md) | — | — | — |

### P-05 — Le bestiaire

✅ **Clos le 2026-12-17** : dix vagues, de `0.6.1` à `0.7.0` — déroulé et journal au [README du chantier](chantiers/chantier_bestiaire/README.md), décisions au [cadrage](possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1, méthode léguée : [ADR-141](../.obsidian_vault/_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md). **Reste ouvert** : les lieux (P-12), et les mécanismes que le [catalogue](chantiers/chantier_bestiaire/catalogue_mecanismes.md) garde sans vague.

### P-06 — Lot P0 animations
Douze actions cadrées, dont **3 points chauds de performance** (`TextPaint` reconstruit à chaque frame, particules non throttlées à 60 Hz pendant le drag, ~18 `MaskFilter.blur` par frame pendant le ciblage) et **un bug visible** (échelle absolue dans la zone d'annulation). Crée `vfx_tokens.dart` — palette élémentaire unique (elle existe aujourd'hui en 3 versions divergentes), durées, courbes, priorités z. C'est la fondation de P-07 et P-08 : à faire avant, pas après.

### P-07 — Lot P1 juice
Hit-stop et screenshake pilotés par la magnitude `dégâts / PV max`, le héros qui participe visuellement à ses propres attaques (aujourd'hui il ne bouge jamais), impacts réels pour `magic`/`buff`/`status`, idle breathing déphasé, mort d'ennemi mise en scène, rythme du tour ennemi maîtrisé. **Meilleur ratio impact/effort après l'audio**, et se combine avec lui (un hit-stop sans son ne rend que la moitié de l'effet — envisager de livrer P-03 et P-07 dans la même fenêtre).

### P-08 — Cadre d'ennemi

✅ **Clos le 2026-11-25** : un cadre PNG par tier, construit à la vague 2 du bestiaire ([ADR-123](../.obsidian_vault/_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)). **Depuis B101, il ne s'affiche plus** : la mise en scène ne garde du cadre que la marque du tier ([ADR-125](../.obsidian_vault/_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)).

### P-09 — Boss multi-phases

✅ **Clos le 2026-12-17**, `0.7.0`, par la vague 10 du [chantier du bestiaire](chantiers/chantier_bestiaire/README.md) : trois boss de forêt, choisis sur la carte, à phases — [ADR-140](../.obsidian_vault/_adr/ADR-140-les-boss.md), sur les phases d'[ADR-131](../.obsidian_vault/_adr/ADR-131-les-phases-d-un-ennemi.md). **Reste ouvert** : le calibrage des valeurs de départ (B308) ; un boss par lieu à venir (P-12) ; le format sert au Boss de Cycle de P-10.

### P-46 — Sourcing des musiques
**Aucun code à écrire.** `MusicConductor` est livré, testé et branché : chaque écran déclare déjà sa `MusicScene` (`menu`, `map`, `combat`, `boss`) et le déverrouillage autoplay web est en place. Il manque quatre fichiers, et rien d'autre — c'est le reliquat de **P-03**, sorti dans son propre chantier le 2026-08-28 pour ne pas retenir la publication des bruitages.
**Format** : MP3 stéréo 44,1 kHz, bouclables proprement. La musique reste en MP3 quand les bruitages sont passés en WAV — motif et arbitrage dans [`_rules/09-00`](../.obsidian_vault/_rules/09-00-systeme-audio.md) §9.3. Les poser sous `assets/audio/music/` aux noms exacts déclarés dans `assets/data/audio.json`, puis vérifier avec `flutter test test/unit/audio/audio_sourcing_report_test.dart --reporter expanded`.

> [!WARNING]
> **`variants` n'est pas honoré pour la musique** : `MusicConductor.onScene()` lit `track.file`
> directement, sans passer par `SoundData.expectedFiles`. Une piste par scène, aucune rotation
> aléatoire — limitation connue et assumée, voir
> [`_patterns/16-00`](../.obsidian_vault/_patterns/16-00-architecture-du-systeme-audio.md) §16.4.

**Un effet de bord à trancher dans le même geste** : l'écran de Réglages expose un curseur « Musique » (`lib/ui/screens/settings_screen.dart`) qui ne contrôle rien tant qu'aucune piste n'existe. Le masquer jusqu'à la livraison, ou l'assumer — c'est la seule promesse visible que le jeu ne tient pas depuis `0.5.0`.

### P-57 — La face de carte en pixel art

Ouvert le 2026-12-18, **petit chantier à part, avant le remaniement des cartes** (Q11). Tout est tranché au [cadrage](possible_upgrades/17-12-2026_cadrage_illustrations_cartes_Opus5.md) §4, sur maquettes : les dessins des sept cartes de base dans une fenêtre, un cadre par rareté, les icônes d'effets en 12 × 12 et les runes en 16 × 16, les coûts en icônes sertis dans des chatons en haut à gauche, le nom en bas dans un cartouche, l'usage unique en coin brûlé, plus de texte de type, le survol en halo et faisceaux. **Il absorbe les faces de cartes de P-55**. Spec et plan restent à écrire ; les deux points notés au cadrage pour l'intégration (Q16, Q17) sont à régler dedans.

### P-45 — Fidélité du tutoriel

✅ **Livré le 2026-08-23, publié en `0.4.9`** : les 50 écarts entre `lib/tutorial/` et le jeu sont résorbés ; la règle d'autonomie devient « zéro provider d'*état* », et le parcours passe à 15 étapes — [ADR-081](../.obsidian_vault/_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md), [`_rules/08-00`](../.obsidian_vault/_rules/08-00-systeme-de-tutoriel-autonome.md).

---

## 4. Tier B — Systèmes structurants *(≈ 25 jours)*

*Ce qui change la forme du jeu plutôt que son contenu. Chantiers plus lourds, à séquencer.*

| ID | Chantier | Effort | Difficulté | Apport |
|:---|:---|:---:|:---:|:---:|
| **P-10** | **La finale** — le portail, le Vide et son boss final, l'écran des scores : la première condition de victoire du jeu · par le [chantier des biomes](chantiers/chantier_biomes/README.md) : vague 6 **implémentée sur branche, pas livrée**, vague 7 à faire — §4, P-10 | *par vagues* *(+ sprites et décor)* | ★★★☆☆ | 🔥🔥🔥 |
| **P-11** | **L'historique des runs** — l'archive des runs terminées et son écran · livré par le [chantier des biomes](chantiers/chantier_biomes/README.md), vague 8 — §4, P-11 | *par vagues* | ★★☆☆☆ | 🔥🔥 |
| **P-12** | **Les biomes** — cinq lieux par boucle, leurs créatures, leurs boss, et la difficulté par niveau · **cadrés le 2026-12-18** ([cadrage](possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md)), **les cinq lieux sont livrés**, le dernier par la `0.7.5` ; l'avancement se lit au [journal du chantier](chantiers/chantier_biomes/README.md), pas ici | *par vagues* *(+ sprites et décors)* | ★★★☆☆ | 🔥🔥🔥 |
| **P-13** | **Méta-progression** : monnaie persistante inter-runs + boutique de méta-upgrades | **3-5 j** | ★★★☆☆ | 🔥🔥 |
| **P-14** | **Variantes d'Élite adaptatives** (5 affixes, triggers côté ennemi) | **5-8 j** | ★★★★★ | 🔥🔥🔥 |
| ~~**P-15**~~ | ~~**Ennemis tiers 2-5**~~ ✅ **clos le 2026-12-17**, avec P-05 — §4, P-15 | — | — | — |
| ~~**P-41**~~ | ~~**Identité de classe**~~ ✅ **livré le 2026-09-20**, quatre lots — programme P-40 à P-44, plus bas | *à chiffrer par lot* | ★★★★☆ | 🔥🔥🔥 |
| ~~**P-49**~~ | ~~**Passifs partagés**~~ ✅ **livré le 2026-09-17** ; prépare P-13 — [ADR-096](../.obsidian_vault/_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) | *non chiffré* | ★★★☆☆ | 🔥🔥 |
| ~~**P-43**~~ | ~~**Économie unifiée**~~ ✅ **clos le 2026-10-16** — programme P-40 à P-44, plus bas | — | — | — |
| ~~**P-42**~~ | ~~**Catalogue par lots de passif**~~ ✅ **clos le 2026-11-18** — programme P-40 à P-44, plus bas | — | — | — |
| **P-44** | **Profondeur de cartes** — lot 1 ✅ clos le 2026-11-04 ([ADR-111](../.obsidian_vault/_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md)) ; **lots 2 à 4 après P-05** (clos le 2026-12-17 : la dépendance est levée) : 2 (malédictions, étourdissement, épines), 3 (mots-clés, production de cartes), 4 (effets interactifs, cible `none`). Trois cartes dues : épines pour **Rempart** (lot 2), `retain` pour **Voile** (lot 3), *Forge de guerre* pour **Carnage** (lot 3) — [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) §7.1 à §7.3 | *lot 1 : livré ; lots 2-4 : à chiffrer* | ★★★★☆ | 🔥🔥 |
| ~~**P-53**~~ | ~~**Charges élémentaires**~~ ✅ **clos le 2026-11-17** — §4, P-53 | — | — | — |
| ~~**P-48**~~ | ~~**Réorganisation des données**~~ ✅ **livré le 2026-09-05** — §4, P-48 | — | — | — |

### P-10 — La finale
**Jusqu'à la `0.7.5`, seule la mort termine une run.** La finale lui donne une sortie, sans supprimer le jeu sans fin. Deux vagues du [chantier des biomes](chantiers/chantier_biomes/README.md) : **la 6 (`0.7.6`) est implémentée sur `feat/v0.7.6-finale` depuis le 2026-12-28, pas livrée** — le portail, le Vide, le Premier Héros, la victoire et les scores ([ADR-154](../.obsidian_vault/_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md), [ADR-155](../.obsidian_vault/_adr/ADR-155-le-boss-final-en-donnee.md)) ; elle attend le test du propriétaire et son jugement sur M147 à M164 ; **la 7 (`0.7.7`) clôt P-10** — le héros vainqueur devenu boss final, « le prix » et « la suite » de l'écran des scores ; elle attend ses sprites (M130) ; décisions au [cadrage](possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3.2.

### P-11 — L'historique des runs
Livré par la vague 8 du [chantier des biomes](chantiers/chantier_biomes/README.md) ; décisions au même cadrage (M24, M124, M133, A13). Il dépend de P-10, dont il garde l'écran des scores, et prépare P-13.

### P-12 — Les biomes
Cadrés le 2026-12-18, **livrés par les vagues 1 à 5 du [chantier des biomes](chantiers/chantier_biomes/README.md)** : le moteur (✅ `0.7.1`), le Cimetière (✅ `0.7.2`), le Donjon (✅ `0.7.3`), les Enfers (✅ `0.7.4`), les Abysses (✅ `0.7.5` ; [ADR-151](../.obsidian_vault/_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md) à [ADR-153](../.obsidian_vault/_adr/ADR-153-chaque-biome-a-son-lieu.md)). Ce répertoire fait foi pour l'ordre, les versions et l'état de chaque vague ; le [cadrage](possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3 et §4 pour les décisions, qui remplacent le brainstorm du 27/07. **Le goulot est artistique** : une vague de biome ne s'ouvre qu'avec son décor, ses sprites et le cadrage de ses trois boss.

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
**À faire après P-05** — clos le 2026-12-17, la dépendance est levée —, qui pose déjà la moitié du socle : le langage des intentions (B1), où un affixe s'écrit comme une liste d'effets d'ennemi ajoutée aux intentions d'une instance, ou comme un trait ([spec du langage des intentions](superpowers/specs/2026-11-27-p05-langage-des-intentions-design.md), §7). Livrer les 4 affixes communs d'abord, Parfait en itération 2.

### P-15 — Tiers 2-5

✅ **Clos le 2026-12-17**, avec P-05 : un tier par vague du [chantier du bestiaire](chantiers/chantier_bestiaire/README.md) — les tiers 2 et 3 en vagues 5 et 6, les tiers 4 et 5 en vagues 8 et 9 (`0.6.5` à `0.6.9`) —, écrits dans le langage des intentions ; leurs trois mécaniques inédites livrées : le soutien ([ADR-138](../.obsidian_vault/_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md)), les phases du Démon enchaîné, qui remplace le Dragon juvénile (B272 ; [ADR-131](../.obsidian_vault/_adr/ADR-131-les-phases-d-un-ennemi.md)), la marque ([ADR-139](../.obsidian_vault/_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md)). **Reste ouvert** : leurs valeurs, de départ, au calibrage.

### P-48 — Réorganisation des données : un fichier par entité

✅ **Livré le 2026-09-05**, en trois lots : les catalogues JSON monolithiques éclatés en un fichier par entité, lus par un chargeur générique à motifs de chemin ; le répertoire fait autorité sur l'appartenance (`CLAUDE.md`, « Data-Driven Content Workflow ») — [ADR-085](../.obsidian_vault/_adr/ADR-085-regle-de-partage-catalogue-configuration.md), [ADR-086](../.obsidian_vault/_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md), [`_patterns/17-00`](../.obsidian_vault/_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md), [`_rules/07-00`](../.obsidian_vault/_rules/07-00-architecture-des-donnees.md).

**Reste** : le passage des ids de passifs en `snake_case` (`7da5db2`) casse le passif des sauvegardes antérieures, que `SaveMigrator` ne migre pas.

---

### P-40 à P-44 — Programme « Identité de classe & catalogue »

Né du diagnostic du 05/08 ([état des lieux](analysis_reports/05082026_etat_des_lieux_heros_et_cartes_Opus5.md)) : les trois classes ne se distinguaient que par les PV et un passif. Reconçu par le [brainstorm v3](possible_upgrades/22-09-2026_brainstorm_heros_et_cartes_v3_Fable5.md) (D1 à D76), livré par vagues du 2026-10-01 au 2026-11-19 ([fichier d'orchestration](possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), [ADR-102](../.obsidian_vault/_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md), [ADR-120](../.obsidian_vault/_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md)). **Tout est livré, sauf les lots 2 à 4 de P-44.**

| Lot | ID | État |
|:---|:---|:---|
| S1 — Nettoyage | ~~**P-40**~~ | ✅ clos le 2026-09-15 (§6) |
| Chantier frère — Passifs partagés | ~~**P-49**~~ | ✅ livré le 2026-09-17 — [ADR-096](../.obsidian_vault/_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) |
| S2 — Identité de classe | ~~**P-41**~~ | ✅ lots A à D, du 2026-09-16 au 2026-09-20 — [ADR-095](../.obsidian_vault/_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md), [ADR-097](../.obsidian_vault/_adr/ADR-097-puissance-unique-orientee-par-la-classe.md), [ADR-098](../.obsidian_vault/_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md), [ADR-099](../.obsidian_vault/_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md), [ADR-100](../.obsidian_vault/_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md) |
| S3 — Économie unifiée | ~~**P-43**~~ | ✅ clos le 2026-10-16, lots E0 à E4 — [ADR-105](../.obsidian_vault/_adr/ADR-105-moteur-de-runes-data-driven.md), [ADR-106](../.obsidian_vault/_adr/ADR-106-fusion-egale-forge.md), [ADR-107](../.obsidian_vault/_adr/ADR-107-trouvaille-et-progression.md), [ADR-109](../.obsidian_vault/_adr/ADR-109-signatures-hors-du-deck.md) |
| S4 — Catalogue par lots de passif | ~~**P-42**~~ | ✅ clos le 2026-11-18, trois tranches, neuf lots — [ADR-118](../.obsidian_vault/_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md) |
| S5 — Profondeur de cartes | **P-44** | lot 1 ✅ clos le 2026-11-04 ; **lots 2 à 4 après P-05** (clos le 2026-12-17 : la dépendance est levée) (§4) |
| S6 — Charges élémentaires | ~~**P-53**~~ | ✅ clos le 2026-11-17 — [ADR-117](../.obsidian_vault/_adr/ADR-117-les-charges-elementaires.md) |

**Restent ouverts** :

- **La Maîtrise dans l'onglet Héros du menu de debug** : absente, faute d'être au périmètre écrit ([ADR-100](../.obsidian_vault/_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md), Conséquences). À trancher par le propriétaire — l'ajouter (sept lignes copiées de `luck` dans `debug_hero_tab.dart`) ou acter qu'elle n'a pas sa place ; à traiter avec P-13 au plus tard.
- **Surveiller le double bonus de Puissance sur les altérations** quand une carte de statut et une rune élémentaire s'appliquent à la même carte : toutes deux passent par `PowerRules.statusBonusFor`.
- **Le rééquilibrage des valeurs et des paliers de rareté des récompenses** revient à P-16.

**Ce que le programme referme ailleurs** : P-18 (restrictions par classe → P-42 ; le reste annulé le 2026-10-01), P-20 (absorbé par P-41), le tiers `SkillData` de P-26 (annulé par P-40), le correctif `unique` du §7 (P-40). P-13 n'en dépend pas, mais s'appuiera sur le point d'accès de P-49.

### P-53 — Charges élémentaires

✅ **Clos le 2026-11-17**, version `0.5.9` : Gel, Feu et Foudre deviennent des charges à seuil, un fichier par charge, un cadre commun utilisable par le héros comme par les ennemis — [ADR-117](../.obsidian_vault/_adr/ADR-117-les-charges-elementaires.md).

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

✅ **Clos le 2026-09-15**, quatre blocs : la chaîne `skills.json` supprimée ([ADR-084](../.obsidian_vault/_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md)) ; trois bugs corrigés (rune `enduring`, duplication des cartes `unique`, capacité de forge des cartes de classe ; [ADR-094](../.obsidian_vault/_adr/ADR-094-echelle-de-rarete-explicite-et-runes-non-cumulables.md)) ; les dix dérives documentaires re-vérifiées ; le corpus `docs/formation-heros-draft/` figé en instantané daté. Il annule le tiers `SkillData` de P-26 et referme le correctif `unique` du §7.

### P-26 — Devenu le meilleur rapport de ce tier
> [!NOTE]
> **Périmètre réduit d'un tiers depuis le 2026-08-07.** Le volet « `SkillData` bilingue » est
> **annulé par P-40**, qui supprime le modèle au lieu de le localiser. Ne pas ouvrir P-26 avant
> P-40. Restent deux dettes sur trois.

Seule fiche du tier dont **les trois constats se vérifiaient encore intégralement** au 2026-08-04, et la seule qui contînt une **violation d'une règle explicite du projet** : `SkillData` n'exposait qu'un `final String name` alors que `CLAUDE.md` impose `_fr`/`_en` sur toute entrée à texte visible — **ce constat est clos depuis le 2026-09-04**, P-40 ayant supprimé le modèle avec son fichier. S'y ajoutent `MapNode.position` typé `Vector2` — un modèle de données couplé à un type Flame, contraire à la séparation de couches du même document — et un `GameDataRegistry` composé de **sept** `List<>` (re-mesuré le 2026-09-05, huit avant la suppression de `SkillData`) parcourues linéairement à chaque lookup. Deux dettes réelles restantes, un risque nul.

### P-22 — Périmètre réduit de moitié
Le constat `==`/`hashCode` tient intégralement : **aucun des 12 modèles suivis** n'en possède. En revanche la fiche du 31/07 réclamait un `toJson` pour `CardInstance` et `ShopState` : **les deux en ont un depuis le commit `3b2365c` du 24/06**, plus d'un mois avant la rédaction. Le seul modèle réellement dépourvu de sérialisation est **`EventState`** — ni `toJson` ni `fromJson`. Comme l'autosave se déclenche à la résolution d'un nœud et non pendant un événement, l'absence n'est pas exploitée aujourd'hui ; elle le deviendrait au premier événement multi-étapes. *Depuis le 2026-12-10*, `CombatState` et `EnemyInstance` n'en ont plus non plus, par choix : elle était morte, un combat n'étant jamais sauvegardé ([ADR-137](../.obsidian_vault/_adr/ADR-137-ce-qu-un-test-garde.md)).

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
| **P-56** | **Les effets animés des ennemis** — le jeu les pose et les anime sur le sprite, par des points d'ancrage en donnée. **Validés, à construire** : [la flamme du col](presentations/2026-12-11_flamme_du_col/index.html) du Chevalier spectral, [le soin et le renfort](presentations/2026-12-11_lueur_du_soutien/index.html) du Chaman orc, [les flammes](presentations/2026-12-11_flammes_sorciere/index.html) de la Sorcière des marais, les Élémentaires de [feu](presentations/2026-12-11_elementaire_feu/index.html), de [givre](presentations/2026-12-11_elementaire_givre/index.html) et de [foudre](presentations/2026-12-11_elementaire_foudre/index.html), [le miasme et la canne](presentations/2026-12-11_docteur_peste/index.html) du Docteur de la peste ; au tier 1, [les quatre slimes](presentations/2026-12-11_quatre_slimes/index.html), avec [la reprise de la braise et des ripostes](presentations/2026-12-11_slimes_riposte_et_braise/index.html), et [les cinq autres ennemis](presentations/2026-12-11_cinq_ennemis_tier_1/index.html), avec [la reprise de leurs coups](presentations/2026-12-12_cinq_ennemis_tier_1_reprise/index.html) ; au tier 2, [les trois bêtes](presentations/2026-12-11_trois_betes_tier_2/index.html) (Loup des ombres, Rat alpha, Harpie), avec [la reprise de leurs coups](presentations/2026-12-12_trois_betes_tier_2_reprise/index.html), et [les quatre autres ennemis](presentations/2026-12-11_quatre_autres_tier_2/index.html) (Squelette, Voleur des cryptes, Zombie enragé, Golem d'argile), avec [la reprise de leurs coups](presentations/2026-12-12_quatre_autres_tier_2_reprise/index.html) et le Squelette en poses repeintes, [son Épée](presentations/2026-12-12_squelette_epee_poses/index.html) et [son Bouclier](presentations/2026-12-12_squelette_bouclier_poses/index.html) ; au tier 3, [les trois ennemis armés](presentations/2026-12-11_trois_armes_tier_3/index.html) (Chevalier déchu, Orc furieux, Squelette faucheuse) et [les trois derniers](presentations/2026-12-11_trois_derniers_tier_3/index.html) (Nécromancien novice, Ogre bourrin, Gargouille animée). **À concevoir**, au tier 5 : les boules du Golem moine, la lueur de la paume de la Liche mineure, les chaînes du Démon enchaîné qui cèdent. Version à fixer · cadrage du bestiaire, [B245 à B265 et B282](possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) | *à chiffrer en spec* | ★★★☆☆ | 🔥🔥 |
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

✅ **Livré le 2026-09-09**, en deux lots : la run debug et son tiroir ([ADR-087](../.obsidian_vault/_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md), [ADR-088](../.obsidian_vault/_adr/ADR-088-tiroir-de-debug-ancre-et-sortie-de-combat-par-sa-pr.md)), puis l'éditeur de contenu, son formulaire inféré et son habillage ([ADR-089](../.obsidian_vault/_adr/ADR-089-editeur-de-contenu-seam-disque-et-validation-totale.md), [ADR-090](../.obsidian_vault/_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md), [ADR-092](../.obsidian_vault/_adr/ADR-092-formulaire-infere-du-document-et-ressources-liees.md), [ADR-093](../.obsidian_vault/_adr/ADR-093-habillage-editeur-jetons-nommes-et-contrat-de-choix.md)).

**Reste ouvert**, sans chiffrage :

- aucune passe dédiée à la **modification d'une entité existante** n'est consignée ;
- suites de l'habillage : les champs texte sans nom accessible (`MergeSemantics`), 18 jetons d'`EditorColors` sur 33 à un seul emploi, la barre d'actions qui peut écraser le formulaire sur une fenêtre très basse, « aller au champ » inerte sans ancre montée ;
- une écriture de l'éditeur peut laisser un **dossier de classe vide**, qui fait rougir `hero_display_order_test`.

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
- **`tickStatuses` (`lib/models/entity_stats.dart`) n'épargne pas la durée 99** : une Puissance « permanente » (l'Orc, le renfort du Chaman) passe à 98 tours et la fiche affiche « 98 tours ». Antérieur à la vague 8 ; à corriger dans le code, pas dans la donnée. *([compte rendu de la vague 8 du bestiaire](superpowers/reports/2026-12-12-bestiaire-vague-8-compte-rendu.md), §4.)*
- **Un soin de soi n'affiche aucun nombre** : un ennemi qui regagne des PV — le vol de vie, le soin de la Liche mineure, celui du Chaman ou le Festin de la Mère des araignées — ne montre aucun « +N ». Antérieur à la vague 9. *([compte rendu de la vague 9 du bestiaire](superpowers/reports/2026-12-15-bestiaire-vague-9-compte-rendu.md), §4.)*
- **La pastille d'un ennemi gelé redevient rouge une demi-seconde** après son tour perdu, son gel consommé avant le tirage de l'intention suivante. Antérieur à la vague 9. *(Même source.)*
- **L'écran de combat quitté pendant la phase ennemie lit `ref` après sa destruction** (`lib/ui/screens/game_screen.dart`, les rappels de la phase) : une erreur asynchrone, sans dommage d'état, sur une fenêtre que la marque élargit de 0,7 à 1,1 s. Antérieur à la vague 9. *(Même source.)*
- **Sur l'arc d'un combat ordinaire, les voisins sautent à leur place** au lieu de glisser quand un ennemi entre, contre B174. Le glissement écrit pour les combats de boss se généralise en une ligne de `lib/game/systems/layout_system.dart`. Antérieur à la vague 10. *([compte rendu de la vague 10 du bestiaire](superpowers/reports/2026-12-17-bestiaire-vague-10-compte-rendu.md), §4.)*
- **Quatre défauts d'affichage vus au jeu lancé**, antérieurs à la vague 10 : en anglais, l'accueil garde « JOUER », « TUTORIEL », « DICTIONNAIRE » ; la Foudre et la Puissance ont la même icône ; « Niveau », en haut du combat, compte les nœuds passés ; à six ennemis, les barres de droite se touchent. *(Même source.)*
- **Le jeu ne se joue pas sur un téléphone tenu debout** : à 390 × 844, l'orbe de mana et « Fin de tour » sortent de l'écran de combat ; il faut 850 px de large pour 810 de haut. Antérieur à la vague 2 des biomes. *([compte rendu de la vague 2 des biomes](superpowers/reports/2026-12-20-biomes-vague-2-compte-rendu.md), §4.)*
- **La carte redemande sa musique pendant le combat** (`lib/ui/screens/map_screen.dart`) : elle reste montée dessous et se reconstruit, sans la garde que l'accueil a reçue. Inaudible tant qu'aucune piste n'est livrée ; à corriger avant la première (P-46). *(Même source.)*
- **Le Reflet et le Passeur sont plus doux que les autres boss** pour un joueur automatique : 9 et 5 % des PV perdus à l'acte 5, contre 16 à 51 % ailleurs. Valeurs à trancher par le propriétaire, après son test. *([décisions de la vague 5 des biomes](chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md).)*
- **`test/unit/content_editor/entity_writer_test.dart` échoue parfois sous Windows chargé** : un fichier temporaire verrouillé, errno 32. Sans lien avec la vague 5 des biomes.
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
    P-08 Cadre ennemi (clos)      :done, j2c, after j2a, 1d
    P-05 Bestiaire (clos)         :done, j2d, after j2c, 3d
    section Jalon 3 — Structure
    P-10 Finale + Victoire        :j3a, after j2b, 5d
    P-11 Historique des runs      :j3b, after j3a, 3d
    P-16 Refonte probabilités     :j3c, after j3b, 3d
```

### Jalon 1 — Socle *(≈ 11 j annoncés)* → ~~P-01~~ ✅, ~~P-02~~ ✅, ~~P-04~~ ✅, ~~P-03~~ ✅

✅ **Clos le 2026-08-25**, avec P-03 : règles cassées corrigées, audio, distribution automatisée, sans contenu neuf.

### Jalon 2 — Feel & contenu *(≈ 14 j)* → P-06, ~~P-08~~ ✅, P-07, ~~P-05~~ ✅
L'ordre compte : P-06 crée `vfx_tokens.dart` dont P-07 dépend ; le prototype de P-08 tranche le pipeline d'assets dont dépendent les sprites de P-05, à lancer en production dès la décision prise. À la sortie de ce jalon, le jeu devrait être nettement plus agréable à jouer sans qu'aucun système n'ait changé de forme.

### Jalon 3 — Structure *(≈ 11 j)* → P-10, P-11, P-16
Donne une fin à une run, archive les résultats, puis recalibre l'économie **une fois** que P-02 et le nouveau contenu ont stabilisé la base. Intercaler **P-26 et P-25** (1,1 j de dette à faible risque ; la violation bilingue de `SkillData` qu'y comptait ce paragraphe est close depuis le 2026-09-04, P-40 ayant supprimé le modèle) selon l'humeur — c'est le couple qui remplace l'ancienne recommandation « P-23 et P-25 », P-23 ayant été rétrogradé après re-vérification.

**Au-delà** : P-14 (Variantes d'Élite) et P-13 (méta-progression) sont les deux gros morceaux suivants ; P-12 (les biomes) se livre avec P-10 et P-11 par le [chantier des biomes](chantiers/chantier_biomes/README.md), dont l'art peut se produire dès maintenant, en parallèle de tout le reste.

### Le programme P-43 → P-42 → P-44 lot 1, par vagues *(du 2026-10-01 au 2026-11-19 — clos)*
✅ **Clos le 2026-11-19** : neuf vagues, de `0.5.2` à `0.6.0` ; méthode léguée : [ADR-120](../.obsidian_vault/_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md). **P-16 attend** pour calibrer sur les neuf lots de cartes ; les jalons 2 et 3 restent ouverts, et les lots 2 à 4 de P-44 dépendaient de P-05, clos le 2026-12-17.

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
2. **Le chemin critique n'est presque jamais le code** — c'est le son (~~P-03~~ ✅ bruitages, P-46 musiques, P-47 couverture), les sprites (P-05, P-15), les décors, les créatures et les boss des biomes (P-12) et le playtest de calibration (P-16, P-17). Lancer ces productions en parallèle du développement, pas après.
3. **P-02 avant tout ajout de contenu**, et **P-16 après P-02** — ✅ *les deux conditions sont remplies depuis le 2026-08-06 (code livré, playtest validé)*. P-16 peut désormais s'ouvrir sans risque de calibrer deux fois.
4. La dette technique restante est réelle mais **nettement plus faible que ne le disent les anciens documents** : les deux god classes UI sont résolues, la persistance est livrée, et la re-vérification du Tier D le 2026-08-04 a montré que **six de ses huit fiches énonçaient des faits périmés** — deux chantiers y étaient même déjà livrés. Corollaire de méthode : **une fiche de dette non re-mesurée depuis plus d'une semaine doit être re-vérifiée contre le code avant d'être ouverte**, jamais crue sur parole. Les tiers A, B, C et E n'ont pas encore subi ce contrôle.

---

*Document à relire et re-prioriser après chaque jalon. Les identifiants `P-xx` sont stables : les réutiliser dans les specs, les plans d'implémentation et les entrées de `decisionLog.md` pour garder la traçabilité.*
