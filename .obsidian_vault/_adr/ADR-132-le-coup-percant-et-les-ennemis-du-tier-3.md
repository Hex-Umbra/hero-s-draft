---
description: The piercing strike and the tier-3 enemies (P-05 wave 6) — a "pierce" key (1 to 100, %) on a damage to the hero only, passed by StrikeHeroStrategy to the hero's takeDamage as armorPiercePercent, the ignored share of armor neither protecting nor consumed, Fervor fed only by the armor actually consumed, each hit of a multi-hit piercing; a piercing strike costs one effect (+6); it reads as its own intent kind, piercingAttack ("Attaque perçante" · Piercing Attack), with its own icon, a pure path (PierceGlyph: an arrow through a shield), and the sentence "…, en ignorant son armure."; the can_summon rule at max 1 gets its own sheet sentence ("Invoque s'il n'a pas de Squelette ; sinon, …"); a second Necromancer is admitted without a new rule; six new tier-3 enemies in data (Reaper Skeleton, Novice Necromancer, Fallen Knight, Swamp Witch, Brute Ogre, Animated Gargoyle), the Orc kept with a re-exported sprite, the Skeleton given its plural keys; 23 enemies; completes ADR-124, ADR-129 and ADR-130
---

# ADR-132 — Le Coup Perçant et les Ennemis du Tier 3

### Statut

✅ Accepté — 2026-12-05 (P-05, le bestiaire ; décisions du propriétaire **B185 à B198** au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.18 à §1.20,
« Tout recommandé » ; avec B2, B27, B130, B169 et B180 acquises). **Vague 6 du
[chantier du bestiaire](../../docs/chantier_bestiaire/README.md), le tier 3, livrée sur la branche
`feat/v0.6.6-bestiaire-tier-3` le 2026-12-05 ; testée et validée par le propriétaire le 2026-12-05
(11 sur 11), fusionnée dans `main` le 2026-12-05 par la PR #73 (`1ccc4791`), taguée `v0.6.6` sur ce
commit, CI de `main` verte — close, constatée le 2026-12-05.** [Fichier de lot](../../docs/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md)
(A23 à A32, §2.2 ; B1 à B12, §2.3) ;
[compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) (O1, O2,
L1 à L3, S3, S4, S6, S10 à S12). Livré avec [ADR-131](ADR-131-les-phases-d-un-ennemi.md), dans les
mêmes commits. Leurs motifs ne se recopient pas ici.

**Complète [ADR-124](ADR-124-le-langage-des-intentions.md)** (un `damage` vers le héros porte `pierce`),
**[ADR-129](ADR-129-les-mecanismes-du-tier-2.md)** (ignorer l'armure, qu'elle bornait aux chevaliers ; le
plateau d'un invocateur sans meute) **et [ADR-130](ADR-130-le-choix-d-intention.md)** (la règle à `max`
1). Tous trois ne changent que de Statut.

**Amendé le 2026-12-09 par [ADR-136](ADR-136-la-difficulte-sans-budget.md)** (lot 2 de la vague 7, sur la branche `feat/v0.6.7-difficulte`, en attente du test, de la PR, de la fusion et du tag du propriétaire) : le +6 que le coup perçant payait au prix de base sort avec lui (B229).

### Contexte

Le Chevalier déchu frappe au travers de l'armure (B169, B186) : la vague 5 ne l'avait pas construit, la
rune *Perforant* étant le seul perce-armure et le chemin des dégâts reçus par le héros n'en transmettant
aucun. Le Nécromancien relève un Squelette à la fois (B190, B191) : la règle de la fiche se serait lue
« moins de un squelettes ». Et le tier 3 attendait ses ennemis, confirmés le 04/12 (B185), leurs
sprites livrés le 05/12 (PR #71).

### Décision

1. **Le coup perçant** (A27 ; B169, B197). Une clé `pierce`, de 1 à 100 (en %), **sur un `damage` vers
   `hero` seulement** — refusée ailleurs. `StrikeHeroStrategy` la passe à `RunController.takeDamage`
   (`armorPiercePercent`, nul par défaut), qui la passe à `EntityStats.takeDamage`, la règle de la rune
   *Perforant* : la part ignorée de l'armure **ne protège pas et n'est pas consommée**. Chaque coup d'un
   coup multiple perce. **_Ferveur_ ne reçoit que l'armure réellement consommée** — l'armure avant moins
   l'armure après (S4) : rien à 100.

2. **Son prix** (A28 ; B193). Un effet : +6, une fois (`carriesEffect`) — le Chevalier, 75,7 + 6 = 81,7.

3. **Sa lecture** (A29, O1, O2 ; **B197, B198**). Un genre d'intention neuf, `IntentKind.piercingAttack`,
   « Attaque perçante » · *Piercing Attack* ; une pastille à **icône propre** — une flèche qui traverse
   un bouclier, un chemin pur (`PierceGlyph`, `lib/game/systems/pierce_glyph.dart`, dessiné comme la
   maquette) que peignent `Glyph.pierce` au plateau et un `CustomPaint` dans `IntentPipChip` —, à la
   couleur du palier de son total ; l'infobulle et la fiche : « Attaquera le héros pour 11 dégâts, en
   ignorant son armure. » (`intentIgnoringArmor`). À l'impact, rien de neuf.

4. **La règle à `max` 1** (A23, A24, A25 ; **B190**). Le Nécromancien invoque sous `can_summon`, puis
   frappe : la condition de l'alpha, sans code neuf. Sa fiche : « Invoque s'il n'a pas de Squelette ;
   sinon, Trait d'ombre 7. » — une clé ARB propre, `sheetIntentRuleConditionalOne`, écrite « pas de
   {invoqué} », sans élision (S6). Le pluriel exigé de l'invoqué `can_summon` ne change pas : **le
   Squelette reçoit `name_plural_fr` et `name_plural_en`** (« squelettes » · *skeletons*).

5. **Un second Nécromancien** (A26 ; B21, B191). Admis sans règle neuve : seul un chef de meute est
   borné, et l'empreinte lui donne déjà ses deux places.

6. **Les ennemis du tier 3** (B1 à B12 ; **B185 à B187, B191 à B193**). Six fichiers neufs sous
   `assets/data/enemies/` — `squelette_faucheuse` (un ennemi à part qui croise le Squelette, B187),
   `necromancien_novice`, `chevalier_dechu`, `sorciere_marais`, `ogre_bourrin` et `gargouille_animee`,
   ces deux derniers à phases (ADR-131) — aux valeurs, XP et or de B193 ; ne portent un nom que les
   intentions qu'une ligne de la fiche cite : la liste de la rage (Massue, Frappe énorme), Griffes, Trait
   d'ombre (B180, L2). **L'Orc Furieux garde ses données et son cycle** (B192) ; son sprite est réexporté
   (canevas 318 × 346, sa créature à `H8`, S12). Le Gel de la Sorcière s'écrit `freeze` 2, sans durée
   (S10). Huit sprites exportés de `art_src/sprites/<famille>/tier_3/`, sans retouche ; l'ombre
   éveillée de la Gargouille : `sprite_eveil_shadow.png` (L3).

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2 | `lib/models/enemy_intent.dart` (`pierce`, `IntentKind.piercingAttack`), `lib/models/data/enemy_data.dart` (`carriesEffect`), `lib/game/services/enemy_effects/enemy_effect_strategies.dart` (`StrikeHeroStrategy`), `lib/game/controllers/run_controller.dart` et `run/player_stats_manager.dart` (`takeDamage`, `armorPiercePercent`) |
| 3 | `lib/game/systems/pierce_glyph.dart`, `intent_texts.dart`, `lib/game/components/widgets/ornament_paint.dart`, `lib/ui/widgets/hud/intent_pip_chip.dart`, `enemy_sheet_view.dart`, `lib/models/data/model_extensions.dart`, `lib/l10n/app_fr.arb`, `app_en.arb` |
| 4 | `lib/ui/widgets/hud/enemy_sheet_view.dart`, `lib/l10n/app_fr.arb` (`sheetIntentRuleConditionalOne`), `assets/data/enemies/squelette/enemy.json` |
| 6 | les six dossiers neufs nommés au point 6, sous `assets/data/enemies/` ; `assets/data/enemies/orc/sprite.png` ; `pubspec.yaml` (`assets:`) |

Tests : `test/unit/enemy_intent_test.dart` (`pierce` refusé hors d'un `damage` vers le héros et hors de 1
à 100 ; « les six ennemis neufs du tier 3 : valeurs, intentions, phases ») ;
`enemy_effect_resolver_test.dart` (à 100 : l'armure gardée, *Ferveur* sans rien ; à 50 : la moitié
ignorée) ; `test/encounter_system_test.dart` (un coup perçant paie un effet ; les prix de B193 ; B130 sur
vingt-trois ennemis ; le Nécromancien livré, deux places, 132) ; `intent_pips_test.dart`,
`intent_texts_test.dart`, `enemy_sheet_view_test.dart` (la pastille, le titre, la phrase, la règle à
`max` 1, les vrais fichiers du tier 3) ; `real_bundle_load_test.dart` ; `referential_integrity_test.dart`
(« les huit sprites du tier 3 »). **2521 tests**, `dart analyze` propre, **23 ennemis** — vérifié le
2026-12-05 sur la branche à `198e97f1`.

### Conséquences

- **Ignorer l'armure est construit** : un ennemi à venir peut percer en partie (`pierce` < 100), *Ferveur*
  recevant la seule part d'armure qui protège ; la rune *Perforant* et le Brise-armure ne changent pas.
- **Le prix de l'Orc** : 81,9 à B193, 75,9 au code et à son test (L1) — la Puissance sur soi n'est pas
  une ligne payée ; rien n'écrit ce prix. Au cadrage, à corriger par le propriétaire.
- **Bornés à la vague 6** : « pas de {invoqué} » vaut pour un invoqué masculin à consonne initiale (S6) ;
  `IntentPips.visuals` lève sur le genre perçant, sa couleur suivant le total (S3) ; l'icône d'une
  pastille perçante est portée sans être dessinée, le glyphe la remplaçant (S9) ; aucun ennemi ne combine un coup perçant et un complément (S4).
- **Le tier 3 compte sept ennemis, dès l'acte 11** — l'Orc et les six neufs —, vingt-trois ennemis en
  tout ; les tiers 4 et 5 attendent la refonte de la difficulté (vague 7).
