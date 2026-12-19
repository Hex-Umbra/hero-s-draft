### 3.5. `CombatDebugLogger` — Service de Journalisation Mathématique du Combat

**Type** : Service de journalisation dédié (`lib/game/services/combat_debug_logger.dart`).

**Responsabilités** :
- **Séparation des Responsabilités (SRP)** : Centraliser le formatage et l'affichage des logs détaillés d'initialisation de combat (l'échelle de la rencontre et les ennemis générés), déchargeant ainsi `CombatController` de toute logique d'affichage textuelle.
- **Journalisation Conditionnelle** : Encapsuler les appels de log dans un wrapper `kDebugMode` (de `package:flutter/foundation.dart`) pour garantir qu'aucun traitement de journalisation ni de surcharge de StringBuffer ne s'exécute ou ne consomme de ressources en production (mode release).
- **Stylisation ANSI et Structure Visuelle** : Structurer les sorties de log sous forme d'un tableau délimité par des bordures en boîte ANSI (`┌`, `│`, `└`) avec des codes de couleurs ANSI (vert pour les calculs réussis, jaune pour les en-têtes de sections, magenta pour les ennemis scalés, rouge pour le titre de combat, cyan pour les bordures) pour une lisibilité maximale dans les consoles de débogage.

**Structure de Log d'Initialisation** ([ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md)) :
`logCombatInitialization(rules:, act:, nodeType:, encounter:)` écrit **la rencontre composée**, rien du héros.
1. **📊 Scale** : l'acte, le type de nœud, puis « niveau · boucle, place · recompense · places » — le niveau et
   la position de l'acte, lus dans les règles, la récompense du nœud (`encounter.reward`) et les places tirées
   (`encounter.places`). Une rencontre n'a plus de m à elle.
2. **👾 Liste des Ennemis Générés** : par ennemi, le nom (EN), le tier — « Tier 1 → 3 » pour un promu —, la
   marque « champion », m (`coefficient`, hausse exclue), le coefficient d'attaque, celui des PV, k
   (`softSteps`), l'XP et l'or.

Les sections d'avant — statistiques du joueur, formules de la difficulté dynamique (`PlayerPower`,
`ExpectedPower`, `BaseBudget`, `PowerModifier`, `FinalBudget`), niveau et multiplicateurs des ennemis,
`CombatRating` — ont disparu avec le moteur qu'elles décrivaient. La même rencontre va, en debug, au
journal de run par `EncounterRecord` ([`_patterns/18-1`](18-1-journal-de-run.md)).
