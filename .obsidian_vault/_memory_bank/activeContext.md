<!-- last-sync: 2026-12-10 | commit: 55bcbe91 -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Focus courant, 3 dernières livraisons au maximum, prochaine étape.** Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Pas de backlog (`docs/ROADMAP.md`), pas de faits de clôture d'une version — PR, commit, tag, CI : ils sont à l'[historique des releases](progress.md#4-historique-des-releases-10-dernières). Plafonds : `.claude/skills/memory-bank-sync/check.mjs`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Décisions au [cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1 ; déroulé — vagues, versions, journal, fiches, catalogues — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les vagues 1 à 7 sont closes**, chacune fusionnée et taguée.

**La vague 7, la difficulté, est close le 2026-12-09** : deux lots (livraisons n° 1 et 2 ci-dessous), validée par le propriétaire ([tests manuels](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-tests-manuels.md), [compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md)) ; version `0.6.7`.

**Le programme a été révisé le 2026-11-23** : le visuel, le langage des intentions, les tiers 1 à 3, la difficulté, puis les tiers 4 et 5 et les boss ; les lieux après. Suivi en clair : [`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md). P-05 se ferme à la clôture du chantier, après la vague 10. **P-09 est préparé, pas clos** : les phases existent ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)) ; le boss est un seul ennemi à m × 2 jusqu'à `0.7.0` (B208).

**La méthode** : la méthode allégée ([ADR-133](../_adr/ADR-133-la-methode-allegee-par-vagues.md), texte au [README du chantier](../../docs/chantier_bestiaire/README.md) §6) sur la base d'[ADR-102](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md), [ADR-103](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md), [ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md), [ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) (amendé par [ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md)) et [ADR-120](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 ; gabarits du [fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) §3 à §6, figé ; autonomie `strict`. Le mod `suivi-vagues` en suit les étapes (README §0).

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** (P-43, P-42, P-44 lot 1, P-53 ; neuf vagues).

## Réserves

- **Ce que la vague 7 laisse ouvert** — détail aux Conséquences d'[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) et au compte rendu §2.2-2.3 :
  - **toutes les valeurs de `encounters.json` sont de départ** (B215), à calibrer avec le journal : invocations gratuites pour leur invocateur, élite des actes 1 et 2 en champion seul (m 3,75 puis 4,5), menace de fin de run en nombre d'ennemis × m (B229) ;
  - **décisions absentes** : la composition vide sans repli (S5, A38), la vue d'escorte d'un `boss_` champion (S20) ;
  - **gardés tels quels** : S16, S25, S27 ;
  - `tool/run_journal/README.md` et la fiche de la vague nomment encore `maxTierAuthored`, parti du moteur.
- **Réserves des vagues précédentes** : dans leurs ADR (ADR-104 à ADR-132) et les rotations de `../_archive/` (voir la note en fin de fichier). **À reprendre avant le mobile** : le détail d'une signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables**, chacun rouge une fois puis vert : `test/widget/content_editor_screen_test.dart` (groupe des imports), `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie partielle »), `test/unit/map_generator_test.dart` (« quotas are balanced and respected »).
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de `assets/data/patch_notes.json`**, jamais ici.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte** ; si `gh` ne joint pas l'API, le propriétaire confirme et le journal le note.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont pas été re-vérifiés contre le code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif identifié, non fait ([ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md)).

## 3 dernières livraisons

1. **Le tri des tests, seconde passe** (2026-12-09 ; hors des vagues, sans version : PR #80, fusion `98be08f9`) — **2667 → 2131 tests** : 361 retirés, dont 170 tests d'écran écrits après D77 comme fonctions pures, et 226 fusionnés en 79 ; la sérialisation morte de `CombatState` et `EnemyInstance` retirée. **Trois règles** au [README du chantier](../../docs/chantier_bestiaire/README.md) §6.5, « Ce qu'un test garde », liant les fichiers de lot — [ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md), [liste du tri](../../docs/possible_upgrades/09-12-2026_tri_des_tests_seconde_passe_Opus5.md).
2. **Bestiaire, vague 7, lot 2 — la difficulté sans budget** (2026-12-08 → 2026-12-09 ; B229 à B236) — **le m vient de l'acte** : 1, +0,2 par acte, la pente doublant à chaque ouverture de tier, × le nœud, × 2 pour le champion (B234) ; les places suivent l'acte ; tiers, fondu, âge et k lus à l'acte de tier du nœud ; l'XP et l'or sur une table par acte, partagés au prorata du m ; budget, prix de base et partage sortent du moteur. Après la livraison : PV du tier 1 à +50 % (B234), PV à m entier (B235), part de Puissance d'un effet en donnée, `mightRatio` (B236). **Le test Paladin des actes 1 à 7** : élites réglées, mais **les combats normaux n'usent rien** (tués en 1 à 2,5 tours, l'Armure absorbe tout dès l'acte 3) ; la Puissance en pourcentage et un ratio par classe restent ouverts — [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), [ADR-111](../_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md) (Statut). Clôture : `0.6.7`.
3. **Bestiaire, vague 7 — la difficulté** (2026-12-07 → 2026-12-08, branche `feat/v0.6.7-difficulte`) — **partie 1, le moteur** : les règles des rencontres en donnée (`encounters.json`, `EncounterRulesData`), le héros hors du moteur, deux familles d'effets dans `effectiveEffect`, `xp` et `gold` refusés au chargement, le journal enrichi ; **partie 2, le champion à l'écran** : `ChampionReveal`, la garde `championRevealGuardProvider` lue par `canPlayerAct`, la séquence `ChampionRevealEffect`. Quatre playtests Paladin ont suivi (B225 à B228 : le Rat sur une place entière, l'élite à 0,8 de m, Poison et Feu à √m, PV à 0,7 du bonus de m, ce dernier remplacé par B235) — [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md). Clôture : `0.6.7`.

> [!NOTE]
> **Rotations**, toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La plus récente : `2026-12-10-activeContext-journal-de-run.md` (le journal de run). Avant elle : `2026-12-09-activeContext-avant-remise-au-format.md`, la version longue de ce fichier avant la remise au format ; `2026-12-09-activeContext-lot-2-vague-7.md` ; `2026-12-04-activeContext-cloture-vague-5.md` tient la liste des rotations du 2026-08-20 au 2026-12-04.

## Prochaine étape

**Le calibrage** des valeurs de départ de `encounters.json` (B215), au journal de run et aux playtests du propriétaire — les combats normaux qui n'usent rien en tête. **La vague 8, le tier 4**, s'ouvre quand ses sprites sont tous livrés ; son acte d'ouverture (16) est déjà en donnée ; le journal du chantier (README §4) en tiendra l'avancement. Le cadrage des boss reste à tenir avant la vague 10. **P-07 doit lire [ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher aux animations.**
