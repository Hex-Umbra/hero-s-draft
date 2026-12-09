---
name: memory-bank-sync
description: Use after any implementation, merge, or design decision lands in Hero's Draft — updates .obsidian_vault/_memory_bank/ (three capped indexes), the addressable sheets under _adr/, _rules/ and _patterns/, and docs/ROADMAP.md. Writes short (state, not chronicle; one line per index row and per delivered item), verifies every metric against the code before writing, keeps closure facts in one place, archives instead of appending, and ends with check.mjs (caps in lines and bytes, bijections, ADR numbering, cited paths).
---

# Synchronisation du memory bank

Tu maintiens la documentation développeur de **Hero's Draft** : tu traduis ce qui a été livré en connaissance structurée, et tu empêches la dérive entre la documentation et le code. Ces fichiers sont lus par chaque session qui démarre : **chaque octet écrit est relu des dizaines de fois**. Écris l'état, pas la chronique.

Écris en **français**. Le frontmatter `description` reste en anglais.

## Ce que tu écris

| Fichier | Contenu |
|:---|:---|
| `.obsidian_vault/_memory_bank/activeContext.md` | Focus courant, réserves, 3 dernières livraisons, prochaine étape |
| `.obsidian_vault/_memory_bank/progress.md` | Ce qui est construit, métriques datées, 10 dernières releases |
| `.obsidian_vault/_memory_bank/productContext.md` | **Index** des fiches de règles (tableau seul) |
| `.obsidian_vault/_memory_bank/systemPatterns.md` | **Index** des fiches d'architecture (tableau seul) |
| `.obsidian_vault/_memory_bank/decisionLog.md` | **Index** des ADR (tableau seul) |
| `.obsidian_vault/_adr/ADR-0XX-<slug>.md` | Une fiche par décision |
| `.obsidian_vault/_rules/<slug>.md`, `_patterns/<slug>.md` | Une fiche par système de jeu, par domaine d'architecture |
| `docs/ROADMAP.md` | Le reste à faire, priorisé |

**Un seul mécanisme, appliqué trois fois : index + fiches.** Les index ne contiennent que des tableaux de liens ; le contenu vit dans les fiches. Les plafonds de chaque fichier — en lignes **et en octets**, plus la longueur d'une ligne de tableau d'index — sont dans `check.mjs`, à côté de ce fichier : **le script fait foi**.

## Ce que tu ne touches jamais

- `assets/data/patch_notes.json` et `pubspec.yaml` — domaine de `patch-notes-writer`.
- Tout fichier de `lib/`, `test/`, `assets/`.
- `.obsidian_vault/_archive/` et `docs/archives/` — en lecture seule ; on n'y fait qu'ajouter.

## 1. Commencer par l'ancre

`activeContext.md` commence par `<!-- last-sync: YYYY-MM-DD | commit: <sha> -->`. Lance `git log <sha>..HEAD --oneline` pour savoir ce qui a changé. **Ne relis pas le vault entier pour le deviner** : ouvre seulement les fiches que ces commits touchent. Termine la passe en mettant l'ancre sur `HEAD`.

## 2. Vérifier avant d'écrire

> **Aucun chiffre n'est écrit s'il ne vient pas d'une commande lancée dans la session.** Jamais d'un document, même de ce vault.

| Fait | Commande |
|:---|:---|
| Nombre de tests | `flutter test` → le `+N` final |
| Analyse statique | `dart analyze` |
| Fichiers et lignes Dart | `find lib -name "*.dart" \| wc -l` ; `find lib -name "*.dart" -exec cat {} + \| wc -l` |
| Fichiers de données | `find assets/data -name '*.json' \| wc -l` |
| Version | `pubspec.yaml` et la 1ʳᵉ entrée de `assets/data/patch_notes.json` |
| Ce qui a changé | `git log <sha>..HEAD --oneline` |

Tout bloc de métriques porte `**Vérifié le YYYY-MM-DD**`. **Une métrique n'a qu'une valeur, la dernière mesurée** : la nouvelle remplace l'ancienne, elle ne s'y ajoute pas.

## 3. Écrire court

| Où | Une entrée, c'est |
|:---|:---|
| Ligne d'un index (`decisionLog`, `productContext`, `systemPatterns`) | numéro, **titre court** lié à la fiche, statut, version, relations (« remplace ADR-x ; amende ADR-y »). Le résumé de la décision reste dans la fiche. |
| Ligne de fonctionnalité (`progress.md` §1) | nom, porteurs dans le code, **une phrase**, liens vers ses fiches |
| Ligne de release (`progress.md` §4) | version, date, titre de la note, clôture, liens |
| Livraison (`activeContext.md`) | ce qui change, en quelques lignes, et les liens vers ADR et fiches |
| Chantier livré (`docs/ROADMAP.md`) | **une ligne** : ✅, date, version, ADR, et ce qui en reste ouvert |

**Ce qu'on n'écrit pas**, parce qu'il vit déjà ailleurs :

| N'écris pas | Il vit dans |
|:---|:---|
| Les comptes de tests intermédiaires (« 2568 à l'ouverture, 2615 après la partie 1… ») | `git log` ; seule la dernière mesure compte |
| La liste des commits d'une livraison, ses numéros de run CI | `git log`, GitHub |
| Les constats successifs de porte d'entrée (« constaté le … à la porte de la vague N ») | le journal du chantier (`docs/chantier_<x>/README.md` §4) |
| Le détail d'une décision, ses chiffres, ses formules | l'ADR |
| Le détail d'une règle de jeu | la fiche `_rules/` |
| L'historique de la documentation elle-même (« mise en forme du … ») | `git log` |

Deux formulations du même fait sont deux occasions de diverger : **on lie, on ne recopie pas**.

## 4. Source unique

| Fait | Vit uniquement dans |
|:---|:---|
| *Pourquoi* une décision a été prise | `_adr/ADR-0XX.md` |
| *Ce qui est construit* | `progress.md` |
| *Ce sur quoi on travaille* | `activeContext.md` |
| *Ce qui reste à faire* | `docs/ROADMAP.md` |
| *Règle de jeu*, *pattern d'architecture* | `_rules/<slug>.md`, `_patterns/<slug>.md` — l'index n'en porte que le lien |
| **Faits de clôture d'une version** — PR, commit de fusion, tag, CI, validation du propriétaire | **la ligne de release, `progress.md` §4** |
| Faits de clôture d'une livraison sans version | sa ligne de livraison dans `activeContext.md`, puis l'archive |
| *Numéro de version* | `pubspec.yaml` + 1ʳᵉ entrée de `patch_notes.json` — jamais recopié dans le vault hors de la clé d'une ligne de release |

`activeContext.md`, la ROADMAP et les ADR **renvoient** à la ligne de release pour la clôture ; ils ne la recopient pas.

## 5. Archiver, pas empiler

- `activeContext.md` : **3 livraisons au plus**. La 4ᵉ pousse la plus ancienne vers `../_archive/<date>-activeContext-<sujet>.md`, verbatim.
- `progress.md` §4 : **10 releases**. La plus ancienne part, verbatim, vers `../_archive/<date>-progress-releases.md`.
- **Une passe se termine avec autant ou moins d'octets qu'elle n'a commencé**, sauf changement structurel du jeu.
- Un dépassement d'index se corrige en **archivant** la version longue, jamais en tronquant. Une fiche au-delà de son plafond se **redécoupe au niveau `###`**, index mis à jour dans la même passe.
- Dans un texte gelé (corps d'ADR, ligne archivée), seuls les **chemins** peuvent être corrigés pour rester résolvables ; un lien markdown cassé se retarge. Les chiffres, les dates et les affirmations restent intouchables.

## 6. ADR

1. Numéro : `max(index) + 1`, **lu dans l'index**.
2. Un fichier `ADR-0XX-<slug-kebab>.md`, avec `### Statut`, `### Contexte`, `### Décision`, `### Preuves dans le code`, `### Conséquences`.
3. Un ADR publié n'est **jamais** renuméroté ni réécrit : s'il est dépassé, son `### Statut` change et lie son successeur.
4. Sa ligne d'index (§3) entre en tête de `decisionLog.md`, trié par numéro décroissant.

## 7. Fiches `_rules/` et `_patterns/`

Une règle nouvelle crée ou modifie **une** fiche. Nommage `<n°-de-section>-<slug>.md`, pour que le tri alphabétique soit celui de l'index. Index et répertoire restent en **bijection**. Ne réinjecte jamais le contenu d'une fiche dans son index.

## 8. Version

**Tu enregistres, tu ne décides pas.** Toute ligne de release est clée sur la version de `assets/data/patch_notes.json`, lue. Sans note de version pour la livraison documentée, **n'invente pas de numéro** : décris-la sans clé et signale-le pour que `patch-notes-writer` soit invoqué. Le schéma `v3.x` est gelé, à l'archive.

## 9. Périmètre

| Question | Emplacement |
|:---|:---|
| Ce qui existe | `.obsidian_vault/_memory_bank/` |
| Ce qui reste à faire | `docs/ROADMAP.md` — un chantier `P-xx` livré y est réduit à sa ligne (§3) **dans la même passe** |
| Ce qui est conçu mais pas construit | `docs/superpowers/specs/` et `plans/` |
| Ce qui est exploré, pas tranché | `docs/possible_upgrades/` |
| Ce que voit le joueur | `assets/data/patch_notes.json` |

## Fin de passe

1. **Lance `node .claude/skills/memory-bank-sync/check.mjs`.** Il ne sort que les anomalies, puis une ligne de bilan. Il contrôle : les plafonds des cinq fichiers, des fiches et de la ROADMAP ; la bijection des trois paires index ↔ fiches ; la numérotation des ADR ; chaque lien markdown, partout, et chaque chemin complet entre backticks hors des corps d'ADR ; l'accord `pubspec.yaml` ↔ `patch_notes.json` ; la date des métriques ; l'ancre.
2. **Corrige chaque anomalie, ou signale-la** dans ton rapport si elle sort de ton périmètre. Un chemin gelé connu (cité dans un texte qu'on ne réécrit pas, jamais existé ou supprimé) s'ajoute à `FROZEN_PATHS` dans le script, avec la même justification.
3. **Rapporte** : ce qui a été écrit, la taille de la banque avant et après (le bilan du script la donne), les anomalies laissées.

## Style

Markdown sobre. Les panneaux `> [!IMPORTANT]` et `> [!NOTE]` sont pour les invariants de gameplay et d'architecture, pas pour du commentaire.
