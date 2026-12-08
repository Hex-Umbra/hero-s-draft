### 3.5. `CombatDebugLogger` — Service de Journalisation Mathématique du Combat

**Type** : Service de journalisation dédié (`lib/game/services/combat_debug_logger.dart`).

**Responsabilités** :
- **Séparation des Responsabilités (SRP)** : Centraliser le formatage et l'affichage des logs détaillés d'initialisation de combat (DDA, calculs de budgets, modificateurs et ennemis générés), déchargeant ainsi `CombatController` de toute logique d'affichage textuelle.
- **Journalisation Conditionnelle** : Encapsuler les appels de log dans un wrapper `kDebugMode` (de `package:flutter/foundation.dart`) pour garantir qu'aucun traitement de journalisation ni de surcharge de StringBuffer ne s'exécute ou ne consomme de ressources en production (mode release).
- **Stylisation ANSI et Structure Visuelle** : Structurer les sorties de log sous forme d'un tableau délimité par des bordures en boîte ANSI (`┌`, `│`, `└`) avec des codes de couleurs ANSI (vert pour les calculs réussis, jaune pour les en-têtes de sections, magenta pour les ennemis scalés, rouge pour le titre de combat, cyan pour les bordures) pour une lisibilité maximale dans les consoles de débogage.

**Structure de Log d'Initialisation** — depuis la vague 7 du bestiaire, sur la branche
`feat/v0.6.7-difficulte` ([ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), A34) :
`logCombatInitialization(act:, nodeType:, encounter:)` écrit **la rencontre composée**, plus rien du héros.
1. **📊 Budget** : l'acte, le type de nœud, le budget du nœud (`encounter.budget`) et les places tirées
   (`encounter.places`).
2. **👾 Liste des Ennemis Générés** : par ennemi, le nom (EN), le tier, la marque « champion », sa part,
   m (`coefficient`) et k (`openTierSteps`).

Les sections d'avant — statistiques du joueur, formules de la difficulté dynamique (`PlayerPower`,
`ExpectedPower`, `BaseBudget`, `PowerModifier`, `FinalBudget`), niveau et multiplicateurs des ennemis,
`CombatRating` — ont disparu avec le moteur qu'elles décrivaient. La même rencontre va, en debug, au
journal de run par `EncounterRecord` ([`_patterns/18-1`](18-1-journal-de-run.md)).
