# Rotation de `activeContext.md` — 2026-12-02

Sortie du bloc « 3 dernières livraisons » de `../_memory_bank/activeContext.md` le **2026-12-02**,
poussée par l'entrée de la **vague 4 bis du bestiaire** (P-05, la sélection du héros), livrée sur la
branche `feat/v0.6.4-bestiaire-tier-1`. FIFO strict à 3 : la 4ᵉ livraison sort. Ses réserves étaient
déjà sorties le 2026-12-01 (`2026-12-01-activeContext-reserves.md`). Recopiée **telle quelle** —
chiffres, dates et affirmations intouchés ; ses liens `../_adr/` se résolvent depuis ce dossier comme
depuis le sien.

## La livraison sortie

3. **Bestiaire, vague 3 — le langage des intentions** (2026-11-27, branche
   `feat/v0.6.3-langage-des-intentions`, base `3b97dbd7` ; spec et plan `a691a689` → `3c314f89`, sept
   commits de code `10c78569` → `133b1de5`, note de version `31429b12` — testée et validée par le
   propriétaire le 28/11 (24 sur 24) ; **fusionnée et taguée avec la mise en scène, PR #64 — close,
   constatée le 01/12**) — **l'ennemi parle la langue
   des cartes.** **Une intention est une liste d'effets** aux clés de `CardEffect`, chaque effet
   enveloppé dans un `EnemyEffect` qui porte sa cible, `hero` ou `self`, exigée (B1, A2, A3) ; la
   liste `intents` reste le cycle. **La table `EnemyEffect.castable`**, déclarée une fois — `damage` →
   héros, `armor` → soi, Puissance → soi —, lue par le chargement, l'éditeur et les tests (A4, A14) ;
   un effet par intention ; refusés au chargement : l'ancien format, nommé, les clés inconnues,
   `hits`, `mightRatio`, `scaleWith`, `statusId` et `duration` hors d'`apply_status`, un ennemi sans
   intention. **Un interprète côté ennemi**, `EnemyEffectResolver`, et son registre de trois
   stratégies à côté de celui des cartes, sur `DamagePipeline`, `ChargeRules`, `StatGains` et
   `createStatus` — **le chemin des cartes du héros sans diff**, prouvé par une liste fermée de
   fichiers (A1). **L'échelle par effet** (`effectiveEffect`, A7) ; **`IntentKind`, seule source des
   seuils 6/12/20**, lue par les pastilles — une par effet (B6) —, le panneau, la fiche et la légende
   du tutoriel (A8) ; la Puissance de l'Orc écrit ses 99 tours (A9) ; **plus de tirage au hasard**
   (A10). **La séquence du tour ennemi au contrôleur** : `enemyActions()`, un itérable relu à chaque
   action, l'animation par `EnemyActionCue.of`, `_enemyRipostePhase` devenu `_playEnemyPhase` (A11,
   A12, A16). Les quatre ennemis migrent à valeurs identiques. Un filet mesuré sur le code d'avant et
   figé ; deux tours de spec, deux de plan, aucun arrêt ; quatre tâches de SDD et la vérification
   finale ; **après la revue d'ensemble** (S5), deux tests de parcours de `castable` et le refus de
   `statusId`/`duration` hors `apply_status`. **2124 tests** (+73 sur la base de **2051**),
   `dart analyze` propre (**vérifié le 2026-11-27**, sur la branche à `af615ab8`) —
   [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md), qui complète ADR-061 et ADR-121.
