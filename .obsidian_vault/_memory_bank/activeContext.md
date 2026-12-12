<!-- last-sync: 2026-12-12 | commit: efd0378d -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Focus courant, 3 dernières livraisons au maximum, prochaine étape.** Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Pas de backlog (`docs/ROADMAP.md`), pas de faits de clôture d'une version — PR, commit, tag, CI : ils sont à l'[historique des releases](progress.md#4-historique-des-releases-10-dernières). Plafonds : `.claude/skills/memory-bank-sync/check.mjs`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Décisions au [cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) §1 ; déroulé — vagues, versions, journal, fiches, catalogues — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les vagues 1 à 7 sont closes**, chacune fusionnée et taguée. **La vague 8, le tier 4, est livrée sur la branche `feat/v0.6.8-bestiaire-tier-4` — vague 8 du bestiaire, en attente du test, de la PR, de la fusion et du tag du propriétaire** (livraison n° 1 ci-dessous).

**La vague 7, la difficulté, est close le 2026-12-09** : fusionnée, taguée, CI et release vertes, constaté à la porte d'entrée de la vague 8 ([historique des releases](progress.md#4-historique-des-releases-10-dernières)) ; ses livraisons sont à l'archive `../_archive/2026-12-12-activeContext-vague-7.md`.

**Le programme a été révisé le 2026-11-23** : le visuel, le langage des intentions, les tiers 1 à 3, la difficulté, puis les tiers 4 et 5 et les boss ; les lieux après. Suivi en clair : [`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md). P-05 se ferme à la clôture du chantier, après la vague 10. **P-09 est préparé, pas clos** : les phases existent ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)) ; le boss est un seul ennemi à m × 2 jusqu'à `0.7.0` (B208).

**La méthode** : la méthode allégée ([ADR-133](../_adr/ADR-133-la-methode-allegee-par-vagues.md), texte au [README du chantier](../../docs/chantier_bestiaire/README.md) §6) sur la base d'[ADR-102](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md), [ADR-103](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md), [ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md), [ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) (amendé par [ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md)) et [ADR-120](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 ; gabarits du [fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) §3 à §6, figé ; autonomie `strict`. Le mod `suivi-vagues` en suit les étapes (README §0).

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** (P-43, P-42, P-44 lot 1, P-53 ; neuf vagues).

## Réserves

- **Ce que la vague 7 laisse ouvert** — détail aux Conséquences d'[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) et au compte rendu §2.2-2.3 :
  - **toutes les valeurs de `encounters.json` sont de départ** (B215), à calibrer avec le journal : invocations gratuites pour leur invocateur, élite des actes 1 et 2 en champion seul (m 3,75 puis 4,5), menace de fin de run en nombre d'ennemis × m (B229) ;
  - **décisions absentes** : la composition vide sans repli (S5, A38), la vue d'escorte d'un `boss_` champion (S20) ;
  - **gardés tels quels** : S16, S25, S27.
- **Ce que la vague 8 laisse ouvert** — Conséquences d'[ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md), [compte rendu](../../docs/superpowers/reports/2026-12-12-bestiaire-vague-8-compte-rendu.md) §2.2 et §4 : le seuil `minLost` sans effet hors `has_target` ; le médaillon qui peut toucher son voisin à cinq ennemis ; un soin d'ennemi absent du journal ; une Puissance de 99 tours qui vieillit à 98 (`tickStatuses`, antérieur, à la file de `docs/ROADMAP.md`). Le compte rendu §0, §3, §5 et les tests manuels s'écrivent à la clôture.
- **Réserves des vagues précédentes** : dans leurs ADR (ADR-104 à ADR-136) et les rotations de `../_archive/` (voir la note en fin de fichier). **À reprendre avant le mobile** : le détail d'une signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables**, chacun rouge une fois puis vert : `test/widget/content_editor_screen_test.dart` (groupe des imports), `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie partielle »), `test/unit/map_generator_test.dart` (« quotas are balanced and respected »).
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de `assets/data/patch_notes.json`**, jamais ici.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte** ; si `gh` ne joint pas l'API, le propriétaire confirme et le journal le note.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont pas été re-vérifiés contre le code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif identifié, non fait ([ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md)).

## 3 dernières livraisons

1. **Bestiaire, vague 8 — le soutien et le tier 4** (2026-12-12, branche `feat/v0.6.8-bestiaire-tier-4` ; B237 à B244, B248, B266 à B268) — **partie 1** : un effet d'intention vise un allié (`"target": "ally"`) par un sélecteur en donnée (`most_wounded`, `strongest`, `minLost`), le soin `heal` et la Puissance donnée et leurs familles, la cible choisie à l'annonce et redésignée à chaque écriture de l'état (`SupportRules`), `has_target`, trois effets par intention, le médaillon à droite de la barre de la cible, le « +N », l'éditeur ; **partie 2** : les six ennemis du tier 4 en donnée, avec leurs sprites — 29 ennemis. Méthode allégée, [fichier de lot](../../docs/chantier_bestiaire/spec/vague_8_tier_4_lourd_spec.md) lourd — [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md), [_rules/02-5](../_rules/02-5-bestiaire.md). Clôture : à l'[historique des releases](progress.md#4-historique-des-releases-10-dernières), à venir.
2. **Le journal chez les testeurs, et les sprites du tier 4** (2026-12-10 ; hors des vagues, même version que la vague 8 : PR #81, fusion `ebc938fd` ; PR #82, fusion `fe977a3c`) — **le journal chez les testeurs** : écrit en release derrière un interrupteur des Paramètres, activé par défaut, exporté en un zip, les 100 plus récents gardés ([_patterns/18-1](../_patterns/18-1-journal-de-run.md)) ; **la riposte des slimes par rang** (10/20/33 %), les slimes à 23 PV, le champion à poids 1,5 et grandi ×1,5 ([_rules/02-5](../_rules/02-5-bestiaire.md), [_rules/02-6](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md)) ; Flutter 3.50.2 ; les six sprites du tier 4.
3. **Le tri des tests, seconde passe** (2026-12-09 ; hors des vagues, sans version : PR #80, fusion `98be08f9`) — **2667 → 2131 tests** : 361 retirés, dont 170 tests d'écran écrits après D77 comme fonctions pures, et 226 fusionnés en 79 ; la sérialisation morte de `CombatState` et `EnemyInstance` retirée. **Trois règles** au [README du chantier](../../docs/chantier_bestiaire/README.md) §6.5, « Ce qu'un test garde », liant les fichiers de lot — [ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md), [liste du tri](../../docs/possible_upgrades/09-12-2026_tri_des_tests_seconde_passe_Opus5.md).

> [!NOTE]
> **Rotations**, toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La plus récente : `2026-12-12-activeContext-vague-7.md` (les deux livraisons de la vague 7). Avant elle : `2026-12-10-activeContext-journal-de-run.md` (le journal de run) ; `2026-12-09-activeContext-avant-remise-au-format.md`, la version longue de ce fichier avant la remise au format ; `2026-12-09-activeContext-lot-2-vague-7.md` ; `2026-12-04-activeContext-cloture-vague-5.md` tient la liste des rotations du 2026-08-20 au 2026-12-04.

## Prochaine étape

**Le test de la vague 8 par le propriétaire**, au cahier des tests manuels écrit à la clôture (le compte rendu §3), puis sa PR, sa fusion et son tag. Ensuite **la vague 9, le tier 5**, qui s'ouvre quand ses sprites sont tous livrés — son acte d'ouverture (21) est déjà en donnée —, puis le cadrage des boss avant la vague 10. **Le calibrage** des valeurs de départ (B215) attend les journaux des testeurs. **P-07 doit lire [ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher aux animations.**
