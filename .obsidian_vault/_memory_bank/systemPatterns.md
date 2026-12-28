# 🏗️ Architecture & Conception — Index

> [!IMPORTANT]
> **Plafond : 300 lignes.** Ce fichier est un index, jamais un contenu. Chaque pattern d'architecture vit dans sa fiche sous `../_patterns/`. Les arbitrages qui les ont produits vivent dans `../_adr/`.

**Vérifié le 2026-12-28** — 54 fiches, en bijection avec `../_patterns/`, colonne « Lignes » re-mesurée par `wc -l`. Provenance du découpage, sections ajoutées et numéros non réattribués (§2.7, §13, §14) : `../_archive/2026-09-05-systemPatterns-historique.md` et `../_archive/2026-08-25-systemPatterns-historique.md`.

> [!NOTE]
> **Mise en forme du 2026-09-14**, arbitrage du propriétaire : le plafond passe de 120 à 150 lignes, et les sections qui ne portent qu'une fiche perdent leur en-tête `###`, dont le titre répétait à l'identique la ligne de tableau. Elles sont regroupées dans le premier tableau ; seules les sections à plusieurs fiches gardent un en-tête. Aucune ligne de fiche n'a disparu.

### Sections à fiche unique

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 1. Architecture Globale — Séparation Triangulaire | [01-00-architecture-globale-separation-triangulaire.md](../_patterns/01-00-architecture-globale-separation-triangulaire.md) | 67 |
| 4. Synchronisation Bidirectionnelle Flame ⇄ Riverpod | [04-00-synchronisation-bidirectionnelle-flame-riverp.md](../_patterns/04-00-synchronisation-bidirectionnelle-flame-riverp.md) | 169 |
| 6. Stratégie de State Management (Riverpod v2.5.1) | [06-00-strategie-de-state-management.md](../_patterns/06-00-strategie-de-state-management.md) | 51 |
| 7. Flux Complet d'un Tour de Combat | [07-00-flux-complet-d-un-tour-de-combat.md](../_patterns/07-00-flux-complet-d-un-tour-de-combat.md) | 206 |
| 8. Conventions de Code & Standards Techniques | [08-00-conventions-de-code-standards-techniques.md](../_patterns/08-00-conventions-de-code-standards-techniques.md) | 135 |
| 9. Architecture du Système de Tutoriel Autonome (Tutorial System Technical Design) | [09-00-architecture-du-systeme-de-tutoriel-autonome.md](../_patterns/09-00-architecture-du-systeme-de-tutoriel-autonome.md) | 174 |
| 10. Architecture du Système de Runes et de Fusion de Cartes (Runes & Card Merge Technical Design) | [10-00-architecture-du-systeme-de-forge-et-de-fusion.md](../_patterns/10-00-architecture-du-systeme-de-forge-et-de-fusion.md) | 178 |
| 11. Système de Reliques Avancé : Déclencheurs de Cartes Spécifiques et Charges | [11-00-systeme-de-reliques-avance-declencheurs-de-ca.md](../_patterns/11-00-systeme-de-reliques-avance-declencheurs-de-ca.md) | 70 |
| 12. Autel d'Échange de Reliques (`RelicExchangeScreen`) | [12-00-autel-d-echange-de-reliques.md](../_patterns/12-00-autel-d-echange-de-reliques.md) | 47 |
| 15. Chaîne de Release et Site Vitrine (`.github/` et `site/`) | [15-00-chaine-de-release-et-site-vitrine.md](../_patterns/15-00-chaine-de-release-et-site-vitrine.md) | 83 |
| 16. Architecture du Système Audio | [16-00-architecture-du-systeme-audio.md](../_patterns/16-00-architecture-du-systeme-audio.md) | 149 |
| 17. Chargeur de Données Générique et Motifs de Chemin (`GameDataLoader`) | [17-00-chargeur-de-donnees-generique-et-motifs-de-che.md](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md) | 184 |
| 20. Simulation de l'Économie de Deck (`tool/simulations/`) | [20-00-simulation-de-l-economie-de-deck.md](../_patterns/20-00-simulation-de-l-economie-de-deck.md) | 168 |

### 2. Rôle des Contrôleurs et Architecture Modulaire (`lib/game/controllers/`)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 2. Rôle des Contrôleurs et Architecture Modulaire (`lib/game/controllers/`) | [02-00-role-des-controleurs-et-architecture-modulair.md](../_patterns/02-00-role-des-controleurs-et-architecture-modulair.md) | 5 |
| 2.1. `RunController` (`runProvider`) — Superviseur Global (Façade) | [02-1-runcontroller-superviseur-global.md](../_patterns/02-1-runcontroller-superviseur-global.md) | 45 |
| 2.1.bis Persistance de Run — `SaveService`, Checkpoints et Réhydratation (v3.2.0) | [02-1-bis-bis-persistance-de-run-saveservice-checkpoint.md](../_patterns/02-1-bis-bis-persistance-de-run-saveservice-checkpoint.md) | 22 |
| 2.2. `CombatController` (`combatProvider`) — Pilote de Combat (Façade) | [02-2-combatcontroller-pilote-de-combat.md](../_patterns/02-2-combatcontroller-pilote-de-combat.md) | 37 |
| 2.3. `DeckNotifier` (`deckProvider`) — Maître du Deck | [02-3-decknotifier-maitre-du-deck.md](../_patterns/02-3-decknotifier-maitre-du-deck.md) | 37 |
| 2.4. `EventController` (`eventProvider`) | [02-4-eventcontroller.md](../_patterns/02-4-eventcontroller.md) | 60 |
| 2.5. `ShopController` (`shopProvider`) | [02-5-shopcontroller.md](../_patterns/02-5-shopcontroller.md) | 64 |
| 2.5. Immutabilité Stricte des Modèles d'État | [02-5-immutabilite-stricte-des-modeles-d-etat.md](../_patterns/02-5-immutabilite-stricte-des-modeles-d-etat.md) | 4 |
| 2.6. `InventoryController` (`inventoryProvider`) | [02-6-inventorycontroller.md](../_patterns/02-6-inventorycontroller.md) | 7 |
| 2.8. `RewardController` (`rewardProvider`) — Pilote des Récompenses de Combat | [02-8-rewardcontroller-pilote-des-recompenses-de-co.md](../_patterns/02-8-rewardcontroller-pilote-des-recompenses-de-co.md) | 33 |

### 3. Systèmes Transversaux (`lib/game/systems/`)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 3.1. `EncounterSystem` — le Moteur des Rencontres (Niveau, Tiers, Places, Récompense) | [03-1-encountersystem-generateur-de-combats-courbes.md](../_patterns/03-1-encountersystem-generateur-de-combats-courbes.md) | 99 |
| 3.2. `MapGeneratorService` — Générateur de Graphe de Carte du Monde (DAG World Map) | [03-2-mapgeneratorservice-generateur-de-graphe-de-c.md](../_patterns/03-2-mapgeneratorservice-generateur-de-graphe-de-c.md) | 21 |
| 3.3. `TraitSystem` — Passifs de Héros | [03-3-traitsystem-passifs-de-heros.md](../_patterns/03-3-traitsystem-passifs-de-heros.md) | 127 |
| 3.4. `EffectResolver` — Résolution d'Effets de Cartes | [03-4-effectresolver-resolution-d-effets-de-cartes.md](../_patterns/03-4-effectresolver-resolution-d-effets-de-cartes.md) | 117 |
| 3.5. `CombatDebugLogger` — Service de Journalisation Mathématique du Combat | [03-5-combatdebuglogger-service-de-journalisation-m.md](../_patterns/03-5-combatdebuglogger-service-de-journalisation-m.md) | 22 |
| 3.6. Systèmes de Jeu et Rendu Flame (`lib/game/systems/`) | [03-6-systemes-de-jeu-et-rendu-flame.md](../_patterns/03-6-systemes-de-jeu-et-rendu-flame.md) | 99 |
| 3.7. Logique des Runes Data-Driven & Puits d'Échange | [03-7-logique-de-forge-data-driven-forge-de-fusion.md](../_patterns/03-7-logique-de-forge-data-driven-forge-de-fusion.md) | 18 |
| 3.8. `SignatureEvolutionRules` — les Règles Pures des Évolutions de Signature | [03-8-signatureevolutionrules-regles-pures-des-evolutions.md](../_patterns/03-8-signatureevolutionrules-regles-pures-des-evolutions.md) | 50 |

### 5. UI et Composants Graphiques

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 5.1. Écrans Flutter (`lib/ui/screens/`) | [05-1-ecrans-flutter.md](../_patterns/05-1-ecrans-flutter.md) | 20 |
| 5.2. Widget `UiCard` (`lib/ui/widgets/ui_card.dart`) | [05-2-widget-uicard.md](../_patterns/05-2-widget-uicard.md) | 42 |
| 5.3. Composants Flame (`lib/game/components/`) | [05-3-composants-flame.md](../_patterns/05-3-composants-flame.md) | 61 |
| 5.3.1. Abstractions Graphiques Communes (CombatEntity & BaseVisualEffect) | [05-3-1-abstractions-graphiques-communes.md](../_patterns/05-3-1-abstractions-graphiques-communes.md) | 18 |
| 5.4. Constantes de Z-Indexing (`GameConstants`) | [05-4-constantes-de-z-indexing.md](../_patterns/05-4-constantes-de-z-indexing.md) | 40 |
| 5.5. Dimensions de Carte | [05-5-dimensions-de-carte.md](../_patterns/05-5-dimensions-de-carte.md) | 31 |
| 5.6. Layout de Main en Arc | [05-6-layout-de-main-en-arc.md](../_patterns/05-6-layout-de-main-en-arc.md) | 38 |
| 5.7. Courbes de Ciblage Réactives en Bézier Quadratique | [05-7-courbes-de-ciblage-reactives-en-bezier-quadra.md](../_patterns/05-7-courbes-de-ciblage-reactives-en-bezier-quadra.md) | 26 |
| 5.8. Rendu Vectoriel direct sur Canvas & Auras Sensoriels | [05-8-rendu-vectoriel-direct-sur-canvas-auras-senso.md](../_patterns/05-8-rendu-vectoriel-direct-sur-canvas-auras-senso.md) | 34 |
| 5.9. Pattern de Draft Card Reels Staggered et 3D Flip (Interactive Reels Reveal) | [05-9-pattern-de-draft-card-reels-staggered-et-3d-f.md](../_patterns/05-9-pattern-de-draft-card-reels-staggered-et-3d-f.md) | 27 |
| 5.10. Optimisations de Rendu GPU/CPU & Effet Physique de Pioche | [05-10-optimisations-de-rendu-gpu-cpu-effet-physique.md](../_patterns/05-10-optimisations-de-rendu-gpu-cpu-effet-physique.md) | 16 |
| 5.11. Unification UI et Composants Communs (v0.2.2) | [05-11-unification-ui-et-composants-communs.md](../_patterns/05-11-unification-ui-et-composants-communs.md) | 31 |
| 5.12. Signatures en Combat — les Médaillons Flame et leur Détail (la Barre, sur `main` : le `RenderBox` de la Bande et le Calque `OverlayPortal`) | [05-12-barre-de-signatures-bande-et-calque.md](../_patterns/05-12-barre-de-signatures-bande-et-calque.md) | 92 |
| 5.13. Table d'Icônes d'Effet — `EffectIconTable`, `EffectKind` et `effect_style` | [05-13-table-d-icones-d-effet.md](../_patterns/05-13-table-d-icones-d-effet.md) | 78 |
| 5.14. La Fosse, la Cloche et la Chute — de la Donnée à l'Écran | [05-14-la-fosse-la-cloche-et-la-chute.md](../_patterns/05-14-la-fosse-la-cloche-et-la-chute.md) | 63 |
| 5.15. Le Regard et les Pièces d'un Ennemi | [05-15-le-regard-et-les-pieces-d-un-ennemi.md](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md) | 47 |
| 5.16. Le Corps en Parties, la Balance et les Contrats Suspendus | [05-16-le-corps-la-balance-et-les-contrats.md](../_patterns/05-16-le-corps-la-balance-et-les-contrats.md) | 56 |
| 5.17. Les Tableaux des Mécanismes et le Décor Animé | [05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md](../_patterns/05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md) | 63 |
| 5.18. Les Scènes en Images, le Portail et le Livre des Scores | [05-18-les-scenes-en-images-le-portail-et-le-livre.md](../_patterns/05-18-les-scenes-en-images-le-portail-et-le-livre.md) | 56 |

### 18. Menu de Debug et Journal de Run (build de debug)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 18. Menu de Debug — Run Déclarée et Tiroir Ancré (P-30, lot 1) | [18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md](../_patterns/18-00-menu-de-debug-run-declaree-et-tiroir-ancre.md) | 168 |
| 18.1. Le Journal de Run — Événements, Point d'Acte et Cibles de Difficulté | [18-1-journal-de-run.md](../_patterns/18-1-journal-de-run.md) | 80 |

### 19. Éditeur de Contenu (P-30)

| Domaine | Fiche | Lignes |
|:---|:---|---:|
| 19. Éditeur de Contenu — Seam Disque, Validation, Écriture (P-30, lot 2) | [19-00-editeur-de-contenu-seam-disque-validation-ecriture.md](../_patterns/19-00-editeur-de-contenu-seam-disque-validation-ecriture.md) | 183 |
| 19.5. Éditeur de Contenu — Interface : Formulaire Inféré et Habillage « Éditeur » | [19-5-editeur-de-contenu-interface.md](../_patterns/19-5-editeur-de-contenu-interface.md) | 99 |
