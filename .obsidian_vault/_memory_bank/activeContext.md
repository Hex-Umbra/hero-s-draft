<!-- last-sync: 2026-12-05 | commit: 198e97f1 -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Plafond : 240 lignes.** Focus courant, **3 dernières livraisons au maximum**, prochaine étape. Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Ce fichier ne contient jamais de backlog — voir `docs/ROADMAP.md`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Ses décisions sont au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1) ; son
déroulé — les vagues, leurs versions, le journal, les fiches, le catalogue des mécanismes et celui
des ennemis — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les
vagues 1 à 5 sont closes**, chacune fusionnée, taguée, sa CI et sa release vertes ; le journal du
chantier (README §4) en tient les dates et les commits.

**La vague 6, le tier 3, est livrée sur la branche `feat/v0.6.6-bestiaire-tier-3`** — vague 6 du
chantier du bestiaire, **en attente du test, de la PR, de la fusion et du tag du propriétaire**
([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md),
[ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) ; livraison n° 1 ci-dessous).
**Première vague de la méthode allégée**, à l'essai : un seul
[fichier de lot](../../docs/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md), trié lourd, arrêté
une fois à la relecture du propriétaire sur cinq questions P (B194 à B198, levées le même jour), puis
un vérificateur, un tour ; deux parties, aucune décision absente, filet non déclenché
([compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md), dont le §0,
les tests manuels, les leçons et les statistiques s'écrivent à la clôture). **La vague 5 est close** :
fusionnée dans `main` le 04/12 par la PR #67 (`68ab6834`), taguée `v0.6.5`, CI et release vertes —
constaté le 04/12, et repassé à la porte d'entrée de la vague 6 le 05/12 (`main` à `439abf53`).

**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
La ligne P-05 de `docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier, après la
vague 10 (arbitrage O3 de la spec de la vague 5) ; les catalogues du chantier sont tenus par
l'orchestrateur — le catalogue des ennemis renvoie aux données du tier 3 depuis le 05/12. **P-09 n'est pas clos mais préparé** : ses phases existent (ADR-131) ; sa
section de `docs/ROADMAP.md` le dit depuis le 05/12.

**La méthode** est celle du chantier précédent — [ADR-102](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md),
[ADR-103](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md),
[ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md),
[ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) et les cinq amendements
d'[ADR-120](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 —,
avec le cycle et les gabarits du
[fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)
§3 à §6, figé ; ni D3, ni D4, ni R31 ; autonomie `strict`. **À partir de la vague 6, la méthode
allégée est à l'essai** ([README du chantier](../../docs/chantier_bestiaire/README.md) §6, fusionné le
04/12 par la PR #69 ; le pourquoi dans la
[proposition](../../docs/possible_upgrades/04-12-2026_workflow_allege_par_vagues.md)) : l'orchestrateur
trie la vague sur sept signaux (léger, moyen, lourd), un seul fichier de lot, dans le dossier `spec/` du chantier (créé
avec la vague 6), remplace la spec et le plan, la relecture se fait en un tour (le
propriétaire, puis un vérificateur pour un lot lourd), la revue par tâche ne reste qu'à la tâche à
risque ; un filet ramène à la spec et au plan. Le mod `suivi-vagues` en suit les étapes (README §0).
**L'ADR attend le verdict du propriétaire sur l'essai** (README §6.8), que la clôture de la vague 6
lui apportera.

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** — P-43, P-42, P-44
lot 1 et P-53, en neuf vagues ; sa clôture est fusionnée dans `main` (`f1ecddce`).

Réserves à ne pas perdre de vue :

- **Ce que la vague 6 laisse ouvert**, consigné dans [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)
  et [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) §2.2, §2.3
  et §4 : **le prix de l'Orc** — 81,9 à B193, 75,9 au code (L1), à corriger au cadrage par le
  propriétaire ; **gardés tels quels** (S9) — A4 tenu par convention, la règle du seuil écrite aussi
  dans le debug, l'icône d'une pastille perçante portée sans être dessinée, la ligne de phase sous
  règle qui répète la règle ; **bornés à la vague 6** — « pas de {invoqué} » sans élision (S6), aucun coup
  perçant suivi d'un complément (S4) ; **au cahier manuel** — l'encoche, le cri, l'icône et le sprite
  éveillé, la fiche ouverte au passage, le coup double qui franchit puis tue (rien ne se montre), le
  canevas de l'Orc passé à 318 × 346 (S12) ; quelques images de « En rage » sur un ennemi tué au
  passage, fiche ouverte (S7). `enemy_intents_panel.dart`, cité par la fiche, n'existe plus (B108).
- **Ce que la vague 5 laisse ouvert**, consigné dans [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)
  et [ADR-130](../_adr/ADR-130-le-choix-d-intention.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) §0 et §4 :
  **deux changements d'équilibre hors du tier 2**, par B167 — les quatre cartes de Faiblesse
  affaiblissent une action de plus, et **la Puissance de *Ferveur* sert deux tours** au lieu d'un,
  gardée telle quelle par le propriétaire aux tests — ; le Squelette garde 50 XP et 15 or hors de B130
  (A34), gardés tels quels ;
  **bornés à `0.6.5`** — le plateau d'un invocateur sans meute (le Nécromancien, levé par la vague 6), un complément après
  un coup multiple, l'aura de soutien, un texte par coup ; **laissés pour plus tard** —
  `temporaryMight()` en quatre copies dans les tests, `{damage, break_armor}` écrit deux fois, des `!`
  qui reposent sur le seul invariant du chargement, un porteur de `pack` libre lu « orphelin », l'import
  circulaire `encounter_system` ↔ `pack_rules`, le test qui fige « fewer than one rats » ;
  **`rollIntentForEnemy` n'a plus d'appelant** (code mort antérieur à la vague, S7) ;
  `registry.enemies.first` reste l'Araignée (A33). Ignorer l'armure, laissé aux chevaliers (A8), est construit
  par la vague 6 (`pierce`, ADR-132).
- **Les réserves des vagues précédentes** — la vague 4 bis du bestiaire est sortie le 2026-12-04, à la
  clôture de la vague 5, dans `../_archive/2026-12-04-activeContext-cloture-vague-5.md` ; la vague 4 le
  même jour dans `../_archive/2026-12-04-activeContext-reserves.md` ; les vagues 3 et 3 bis, 1 et 2 du
  bestiaire, la vague 8 et les vagues 1 à 7 du chantier « Économie unifiée et catalogue » le 2026-12-02
  dans `../_archive/2026-12-02-activeContext-reserves.md`, qui renvoie aux rotations plus anciennes ;
  toutes restent dans leurs ADR (d'ADR-104 à ADR-128). **À reprendre avant le mobile** : le détail d'une
  signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables** : `test/widget/content_editor_screen_test.dart`, groupe des
  imports, a échoué une fois dans une suite complète pendant la vague 1 ;
  `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie
  partielle ») une fois pendant la partie 1 de la vague 7 ; `test/unit/map_generator_test.dart`
  (« quotas are balanced and respected ») une fois le 2026-11-30, vert trois fois seul puis dans la
  suite complète. À surveiller — la suite complète est verte le 2026-12-05 (2521 sur 2521, sur la
  branche de la vague 6 à `198e97f1`).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 5 du bestiaire (fusion `68ab6834`, tag `v0.6.5`) ; sur la branche de la vague 6,
  celle de sa note (`198e97f1`), `pubspec.yaml` et la 1ʳᵉ entrée de `patch_notes.json` d'accord le
  2026-12-05. Les versions des vagues font foi au fichier d'orchestration, §1,
  pour le chantier clos, et au README du chantier du bestiaire, §1, pour le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27, la vague 4 la vague 3 le 2026-12-01, la vague 5 la vague 4 le 2026-12-03 ;
  la vague 5 elle-même est constatée taguée et verte le 2026-12-04, par sa session de clôture, puis à
  la porte d'entrée de la vague 6 le 2026-12-05.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons
1. **Bestiaire, vague 6 — le tier 3** (2026-12-05, branche `feat/v0.6.6-bestiaire-tier-3`, ouverture
   `061f935e` sur `main` à `439abf53` ; fichier de lot `17b59721` → `dfefadba`, arrêt levé `f9cd557a`,
   partie 1 `af633dcb` → `efb9e1cc`, tâches de la partie 2 `e949767b`, partie 2 `26cb9df0` → `67d664f7`,
   compte rendu `e63cbc0f` et `482f19e6`, note de version `198e97f1` — **livrée sur la branche
   `feat/v0.6.6-bestiaire-tier-3` — vague 6 du chantier du bestiaire, en attente du test, de la PR, de
   la fusion et du tag du propriétaire**) — **la rage et l'éveil.** **Les phases** (B185, B188, B189,
   B193 à B196) : une clé `phases` à côté de la racine `intents`, chaque phase son seuil `below`, sa
   liste (tout mode), son icône, trois paires de textes, un sprite au besoin ; le seuil
   `PV × 100 < below × PV max`, une fois, sans recul, jamais sur un coup mortel ; **un seul point de
   décision**, `PhaseRules.settle` dans le setter de `state` de `CombatController` ; **l'intention
   annoncée se joue**, la liste neuve au tirage suivant ; une phase paie +6 ; l'encoche des seuils
   devant, le cri orange, l'icône de phase après les traits, la ligne de phase dans la fiche, le sprite
   remplacé sur place (`wearSprite`) ; « Passer le seuil » au debug, les listes de l'éditeur sous
   `phases[]`. **Le coup perçant** (`pierce`, B169, B197) : la part ignorée de l'armure ne protège ni
   ne s'use, *Ferveur* nourrie de la seule armure consommée, +6, une pastille « Attaque perçante » à
   icône propre (`PierceGlyph`). **La règle à `max` 1** : « Invoque s'il n'a pas de Squelette ;
   sinon, Trait d'ombre 7. » (B190), le Squelette et ses pluriels. **Six ennemis neufs** —
   `squelette_faucheuse`, `necromancien_novice`, `chevalier_dechu`, `sorciere_marais`, `ogre_bourrin`,
   `gargouille_animee` — et l'Orc gardé, son sprite réexporté ; huit sprites. Un arrêt à la relecture
   sur cinq questions P, levé le même jour (B194 à B198) ; un tour de vérification, 0/2/5/3 ; neuf
   tâches, revue par tâche aux tâches 2 et 5 seules. **2521 tests** (2465 à l'ouverture, 2516 après la
   partie 1), `dart analyze` propre, **23 ennemis** (**vérifié le 2026-12-05**, sur la branche à
   `198e97f1`) — [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md), qui complète ADR-124 et
   ADR-130, et [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md), qui complète
   ADR-124, ADR-129 et ADR-130.
2. **Bestiaire, vague 5 — le tier 2** (2026-12-03 → 2026-12-04, branche `feat/v0.6.5-bestiaire-tier-2`,
   ouverture `e6c06af2` sur `a8d1468c` ; spec `e07dc3fb`, arrêt levé `4342262e`, plans `cc83fa6f` et
   `0e3a0d94`, partie 1 `492ef761` →
   `5e1fb99a`, partie 2 `d0d68b5a` → `b9750cf4`, compte rendu `bc0070f1`, note de version `94e30405` —
   testée et validée par le propriétaire le 04/12 (12 sur 12), **fusionnée dans `main` le 04/12 par la
   PR #67 (`68ab6834`), taguée `v0.6.5` — close, constatée le 04/12**) — **la meute
   sort des ombres.** **Plusieurs coups** (`hits`, B170) : chacun résolu à part dans
   `StrikeHeroStrategy`, la Puissance à chaque coup, sans plancher, « 3×2 », un texte agrégé (B183).
   **Le Brise-armure** (`break_armor`, B169, B181) : retire l'armure du héros et rien d'autre, à sa valeur
   écrite. **Faiblesse et Vulnérable** posés sur le héros. **La durée d'un statut en deux familles**
   (`StatusFamily`, B167) — les périodiques au début du tour, les durables à sa fin : une Faiblesse d'un
   tour affaiblit enfin le tour suivant, *Ferveur* sert deux tours — ; **l'armure d'un ennemi retombe**
   au début de sa phase, muette (B168, B183). **L'invocation** (`summon`, résolue au registre en
   `EnemyData.summon`) : l'invoqué naît à l'échelle du combat (`CombatScale`), contre son invocateur
   (B182), l'arc suivant l'ordre de l'état (`arcOrder`), marqué `summonerId` — ni récompense ni effet de
   mort (B178) —, sans sauter de pas (`phaseActorIds`, B173) ; **l'empreinte** d'un invocateur et un seul
   chef de meute (B174), son prix qui compte ses invoqués (B175). **La meute** (`pack`, `PackRules.refresh`,
   B176, B177), un trait sans chance. **Le choix d'intention** (B166, B171, B180) : `weight`, `when`,
   `can_summon`, le dé `intentRandomProvider`, la règle dite par la fiche, les noms d'intention et le
   pluriel de l'invoqué. **Six ennemis neufs** — `rat_alpha`, `zombie_enrage`, `loup_ombres`,
   `voleur_cryptes`, `golem_argile`, `harpie` — et le Squelette repris ; sept sprites exportés. Un arrêt à
   la spec sur quatre questions P, levé le même jour (B180 à B183) ; deux tours de spec, plans en trois et
   deux tours ; quatorze tâches, deux en tour de correction ; deux revues d'ensemble et leurs corrections.
   **2461 tests** (2337 à l'ouverture, 2455 après la partie 1), `dart analyze` propre, **17 ennemis**
   (**vérifié le 2026-12-04**, sur la branche à `94e30405`). **Aux tests, B184** : l'arc ajusté quand deux
   voisins se touchent (`8cbecc8f`, `46a06eea`, note `e012969c`) ; **2465 tests**, `dart analyze` propre
   (**vérifié le 2026-12-04** à `e012969c`, puis re-mesuré le même jour sur le code de `main` à
   `68ab6834`) —
   [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), qui complète ADR-127, ADR-122 et ADR-124 et
   amende ADR-125 (point 5), et [ADR-130](../_adr/ADR-130-le-choix-d-intention.md), qui complète ADR-124.
3. **Bestiaire, vague 4 bis — la sélection du héros** (2026-12-02, seconde partie de la vague 4, sur
   la même branche `feat/v0.6.4-bestiaire-tier-1`, reprise à `6c8a2657` ; spec et plan `23f4b597` →
   `95f13180`, onze commits de code `8d4ee8bb` → `8ff66c02`, note de version reprise pour la vague
   entière `7d26801b` — testée et validée par le propriétaire le 02/12 (24 sur 24), **fusionnée dans
   `main` le 02/12 par la PR #66 (`e2ccab96`), taguée `v0.6.4` — close, constatée le 03/12**) — **un seul écran pour commencer une partie.** `HeroSelectionScreen` remplace
   `ClassSelectionScreen` et `StarterDeckDraftScreen`, supprimés (B147) : la liste des classes, la
   fiche, le deck. **Le héros en pied**, son sprite de combat, net par la règle de B105, partagée
   (`nearestCrispScale` ; B148, B158) ; **les statistiques en petites cartes** (B149) ; **les passifs en
   cartes côte à côte** — la pastille « quand » en une phrase (B157), une icône et une unité de
   Maîtrise en donnée (`icon`, `mastery.unit_*`, exigés ; B156), « 2 → 3 Armure » (`masteryValues`),
   la phrase d'aujourd'hui à Maîtrise 0 (B161) — ; **les signatures en tableau**, l'icône de leur
   premier effet (B151, B163) ; **le deck composé sur place** : changer de passif ou de classe retire
   l'ancien lot et garde les neutres (B152, B155). **L'état pur `HeroSelection` derrière le premier
   `AutoDisposeNotifier` du dépôt**, que l'écran observe ; `startRun` rejoue les trois appels d'avant.
   **Une scène de 1920 × 1024 mise à l'échelle par un seul facteur `k`**, trois colonnes tant que
   `k ≥ 0,6`, une page qui défile en dessous (B154). Le tutoriel laissé à part (B153, O1). Un arrêt à
   la spec sur dix questions P et la correction V3-1, levé le même jour (B154 à B163) ; quatre tours de
   spec, deux de plan, neuf tâches de SDD sans tour de correction, une revue d'ensemble et sa
   correction ; vu dans un build web de debug à cinq tailles. **2335 tests** (+51 sur 2284), `dart
   analyze` propre (**vérifié le 2026-12-02**, sur la branche à `7d26801b`) —
   [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md), qui amende ADR-099 (point 4) et complète
   ADR-090 et ADR-125.
> [!NOTE]
> **Rotations.** Toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La dernière, le 2026-12-05 à la livraison de la vague 6 :
> `2026-12-05-activeContext-livraison-vague-6.md` — le focus courant d'avant la vague 6, la livraison de
> la vague 4 et la prochaine étape d'avant ; la précédente, le 2026-12-04,
> `2026-12-04-activeContext-cloture-vague-5.md`, tient la liste des rotations du 2026-08-20 au 2026-12-04.

## Prochaine étape

**Le propriétaire** : tester la vague 6 sur sa branche (le cahier des tests manuels du compte rendu,
§3, que la clôture écrit), puis ouvrir la PR, fusionner et taguer ; la session de clôture constate la
fusion, le tag et la CI, et écrit le §0, les leçons et les statistiques du compte rendu — avec le
verdict sur l'essai de la méthode allégée (README §6.8). Le prix de l'Orc au cadrage (L1) est à
corriger par lui.

**Puis la vague 7, la difficulté (`0.6.7`)**, qui attend son cadrage (B64) : un brainstorm à tenir sur
les tests des tiers 1 à 3 — ce fichier n'ouvre aucune vague ; le journal du chantier (README §4) en
tient l'avancement. Le cadrage des boss reste à tenir avant la vague 10. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
