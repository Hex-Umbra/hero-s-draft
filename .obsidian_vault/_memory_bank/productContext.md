# 🎯 Contexte Produit & Règles Métier — Index

> [!IMPORTANT]
> **Plafond : 240 lignes.** Ce fichier est un index, jamais un contenu. Chaque règle métier vit dans sa fiche sous `../_rules/`. Les arbitrages qui les ont produites vivent dans `../_adr/`.

**Vérifié le 2026-12-30** — 36 fiches, en bijection avec `../_rules/`, colonne « Lignes » re-mesurée par `wc -l`, découpées depuis un `productContext.md` de 807 lignes. La **§5 (Compétences Héroïques) a été retirée le 2026-09-05** : le système qu'elle décrivait est supprimé du jeu ([ADR-084](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md)), sa fiche est archivée verbatim dans `../_archive/2026-09-05-competences-heroiques.md`, et son numéro n'est pas réattribué.

### 1. Boucle de Gameplay Principale (Core Loop)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 1. Boucle de Gameplay Principale (Core Loop) | [01-00-boucle-de-gameplay-principale.md](../_rules/01-00-boucle-de-gameplay-principale.md) | 57 |

### 2. Systèmes de Progression

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 2.1. Génération Procédurale de Carte (`MapGeneratorService`) | [02-1-generation-procedurale-de-carte.md](../_rules/02-1-generation-procedurale-de-carte.md) | 99 |
| 2.2. Système de Héros | [02-2-systeme-de-heros.md](../_rules/02-2-systeme-de-heros.md) | 183 |
| 2.3. Catalogue de Cartes | [02-3-catalogue-de-cartes.md](../_rules/02-3-catalogue-de-cartes.md) | 128 |
| 2.4. Progression de Rareté Dynamique et Fusion Interactive | [02-4-progression-de-rarete-dynamique-et-fusion-int.md](../_rules/02-4-progression-de-rarete-dynamique-et-fusion-int.md) | 33 |
| 2.5. Bestiaire | [02-5-bestiaire.md](../_rules/02-5-bestiaire.md) | 117 |
| 2.5.1. Les Mécanismes des Ennemis | [02-5-1-mecanismes-des-ennemis.md](../_rules/02-5-1-mecanismes-des-ennemis.md) | 182 |
| 2.5.2. Les Boss | [02-5-2-les-boss.md](../_rules/02-5-2-les-boss.md) | 151 |
| 2.5.3. Les Mécanismes des Boss du Cimetière | [02-5-3-les-mecanismes-des-boss-du-cimetiere.md](../_rules/02-5-3-les-mecanismes-des-boss-du-cimetiere.md) | 96 |
| 2.5.4. Les Mécanismes des Boss du Donjon | [02-5-4-les-mecanismes-des-boss-du-donjon.md](../_rules/02-5-4-les-mecanismes-des-boss-du-donjon.md) | 60 |
| 2.5.5. Les Mécanismes des Boss des Enfers | [02-5-5-les-mecanismes-des-boss-des-enfers.md](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md) | 68 |
| 2.5.6. Les Mécanismes des Boss des Abysses | [02-5-6-les-mecanismes-des-boss-des-abysses.md](../_rules/02-5-6-les-mecanismes-des-boss-des-abysses.md) | 81 |
| 2.5.7. La Finale : ses Ombres et son Boss | [02-5-7-la-finale-ses-ombres-et-son-boss.md](../_rules/02-5-7-la-finale-ses-ombres-et-son-boss.md) | 95 |
| 2.6. La Force d'un Ennemi par Niveau, les Places, les Tiers, la Récompense et la Réserve de Vagues (`EncounterSystem`, `encounters.json`) | [02-6-equilibrage-hybride-budget-de-menace-et-reser.md](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md) | 130 |
| 2.7. 🔄 Autel d'Échange de Reliques (Relic Exchange Shrine) | [02-7-autel-d-echange-de-reliques.md](../_rules/02-7-autel-d-echange-de-reliques.md) | 24 |
| 2.8. ✨ Évolutions de Signature | [02-8-evolutions-de-signature.md](../_rules/02-8-evolutions-de-signature.md) | 78 |

### 3. Règles Métier Majeures

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 3.1. 🔋 Gestion du Mana | [03-1-gestion-du-mana.md](../_rules/03-1-gestion-du-mana.md) | 10 |
| 3.2. 🛡️ Gestion de l'Armure | [03-2-gestion-de-l-armure.md](../_rules/03-2-gestion-de-l-armure.md) | 77 |
| 3.3. ⚔️ Pipeline de Dégâts Centralisé | [03-3-pipeline-de-degats-centralise.md](../_rules/03-3-pipeline-de-degats-centralise.md) | 113 |
| 3.4. 🃏 Système de Piles de Cartes | [03-4-systeme-de-piles-de-cartes.md](../_rules/03-4-systeme-de-piles-de-cartes.md) | 79 |
| 3.5. 🎒 Système de Reliques | [03-5-systeme-de-reliques.md](../_rules/03-5-systeme-de-reliques.md) | 83 |
| 3.6. 🎪 Système d'Événements | [03-6-systeme-d-evenements.md](../_rules/03-6-systeme-d-evenements.md) | 74 |
| 3.7. 🏕️ Feu de Camp / Repos (`RestScreen`) | [03-7-feu-de-camp-repos.md](../_rules/03-7-feu-de-camp-repos.md) | 30 |
| 3.8. 🔨 Runes — la Fusion qui les Donne, l'Affûtage au Feu et le Puits d'Échange | [03-8-systeme-de-forge-forge-de-fusion.md](../_rules/03-8-systeme-de-forge-forge-de-fusion.md) | 223 |
| 3.9. 🛒 Boutique (Shop) | [03-9-boutique.md](../_rules/03-9-boutique.md) | 20 |
| 3.10. 🃏 Poli Visuel et Sélection de Récompenses (Draft Screen Polish) | [03-10-poli-visuel-et-selection-de-recompenses.md](../_rules/03-10-poli-visuel-et-selection-de-recompenses.md) | 10 |
| 3.11. 🎯 Système de Coup Critique (Critical Hit System) | [03-11-systeme-de-coup-critique.md](../_rules/03-11-systeme-de-coup-critique.md) | 21 |
| 3.12. 🎨 Optimisations Visuelles, Fluidité & Animations de Combat | [03-12-optimisations-visuelles-fluidite-animations-d.md](../_rules/03-12-optimisations-visuelles-fluidite-animations-d.md) | 20 |
| 3.13. 💾 Persistance de Run (Autosave) | [03-13-persistance-de-run.md](../_rules/03-13-persistance-de-run.md) | 19 |
| 3.14. 🩸 Coûts Combinés, Croissance et Multi-coups (P-44, lot 1) | [03-14-couts-combines-croissance-et-multi-coups.md](../_rules/03-14-couts-combines-croissance-et-multi-coups.md) | 135 |

### 4. Altérations d'État & Statuts (Status Effects)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 4. Altérations d'État & Statuts (Status Effects) | [04-00-alterations-d-etat-statuts.md](../_rules/04-00-alterations-d-etat-statuts.md) | 215 |

### 6. Économie de Jeu

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 6. Économie de Jeu | [06-00-economie-de-jeu.md](../_rules/06-00-economie-de-jeu.md) | 173 |

### 7. Architecture des Données (100% Data-Driven)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 7. Architecture des Données (100% Data-Driven) | [07-00-architecture-des-donnees.md](../_rules/07-00-architecture-des-donnees.md) | 219 |

### 8. Système de Tutoriel Autonome (Tutorial System)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 8. Système de Tutoriel Autonome (Tutorial System) | [08-00-systeme-de-tutoriel-autonome.md](../_rules/08-00-systeme-de-tutoriel-autonome.md) | 225 |

### 9. Système Audio

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 9. Système Audio | [09-00-systeme-audio.md](../_rules/09-00-systeme-audio.md) | 117 |
| 9.1. Catalogue des moments et de leurs déclencheurs | [09-1-catalogue-des-moments.md](../_rules/09-1-catalogue-des-moments.md) | 73 |

---

## Historique

Les rapports de sprint v0.0.97 → v0.2.2 (anciennes §9 à §11) sont dans `../_archive/2026-08-03-productContext-sprints.md`.

## Renumérotation des `### 3.x` du 2026-08-03

`### 3.10` était intercalée entre `### 3.7` et `### 3.8`. Les sous-sections ont été renumérotées dans leur ordre d'apparition physique.

| Titre (texte inchangé) | Avant | Après |
|:---|:---:|:---:|
| 🔨 Système de Forge & Forge de Fusion (Forge v2.5) | 3.10 | 3.8 |
| ↳ Forge classique (sous-section) | 3.10.1 | 3.8.1 |
| ↳ Forge de Fusion (sous-section) | 3.10.2 | 3.8.2 |
| 🛒 Boutique (Shop) | 3.8 | 3.9 |
| 🃏 Poli Visuel et Sélection de Récompenses (Draft Screen Polish) | 3.9 | 3.10 |
