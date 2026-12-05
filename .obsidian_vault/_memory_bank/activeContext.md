<!-- last-sync: 2026-12-05 | commit: f765d3b6 -->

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

**La vague 5, le tier 2, est close** : testée et validée par le propriétaire le 04/12 (12 sur 12 ; un
défaut en T3, corrigé par B184, qui amende B104 — quand deux voisins se touchent, l'arc garde ses bords
et ses écarts s'ajustent —, puis T3 et T12 rejoués), fusionnée dans `main` le 04/12 par la PR #67
(commit de fusion `68ab6834`), taguée `v0.6.5` sur ce commit le même jour, CI de `main` verte sur
`68ab6834` (run `47384532853`), release `v0.6.5` verte et publiée (run `47385422355`) — constaté par
`gh` le 04/12 ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md),
[ADR-130](../_adr/ADR-130-le-choix-d-intention.md)). **Les trois choix laissés au propriétaire sont
gardés tels quels** : *Ferveur* garde ses deux tours (B167 telle quelle), le Squelette garde 50 XP et
15 or (A34), les couleurs de la Faiblesse et du Brise-armure restent (A7, A10). **Sa clôture est
écrite dans une session à part**, et non à l'ouverture de la vague 6 comme d'habitude, parce que la
vague 6 attend ses sprites ; le journal le dit (`2294cc5c`).

**La vague 6, le tier 3 (`0.6.6`), est à faire** et attend ses prérequis
([fiche](../../docs/chantier_bestiaire/vague_6_tier_3.md)). **Sa liste est tranchée le 04/12** : les sept
ennemis, la Gargouille devenue un second porteur des phases, l'éveil (B185), et les familles des cinq
neufs — Ogre la rage, Chevalier ignorer l'armure, Nécromancien relever les morts, Sorcière les
maléfices alternés, la Gargouille forme de tier 3 du Golem (B186). **Ses sept sprites sont livrés**
(B51, B65), les 04 et 05/12, par la PR #71 (`f765d3b6`) : l'Orc recalé à `H8`, la Faucheuse refaite à
`H9`, l'Ogre, la Gargouille en deux sprites (en pierre, éveillée), le Chevalier déchu, le Nécromancien
et la Sorcière ([catalogue des ennemis](../../docs/chantier_bestiaire/catalogue_ennemis.md), §1 :
« 7 / 7 »). Restent **les réponses du propriétaire** (classe P, sur maquettes quand elles se voient) — la
lignée de la Faucheuse, comment une phase se lit, le choix d'intention pour un ennemi de la vague, les
Squelettes du Nécromancien et leur prix, la signature de l'Orc, les valeurs. Son mécanisme : **les
phases** (#15), une liste d'intentions par seuil de PV ; sa tâche à risque, l'intention annoncée qui
doit être celle qui se résout quand un coup franchit un seuil.

**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
`docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier, après la vague 10 (arbitrage
O3 de la spec de la vague 5) ; les catalogues du chantier sont tenus par l'orchestrateur.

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
**L'ADR attend le verdict du propriétaire sur l'essai** (README §6.8).

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** — P-43, P-42, P-44
lot 1 et P-53, en neuf vagues ; sa clôture est fusionnée dans `main` (`f1ecddce`).

Réserves à ne pas perdre de vue :

- **Ce que la vague 5 laisse ouvert**, consigné dans [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)
  et [ADR-130](../_adr/ADR-130-le-choix-d-intention.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) §0 et §4 :
  **deux changements d'équilibre hors du tier 2**, par B167 — les quatre cartes de Faiblesse
  affaiblissent une action de plus, et **la Puissance de *Ferveur* sert deux tours** au lieu d'un,
  gardée telle quelle par le propriétaire aux tests — ; le Squelette garde 50 XP et 15 or hors de B130
  (A34), gardés tels quels ;
  **bornés à `0.6.5`** — le plateau d'un invocateur sans meute (le Nécromancien), un complément après
  un coup multiple, l'aura de soutien, un texte par coup ; **laissés pour plus tard** —
  `temporaryMight()` en quatre copies dans les tests, `{damage, break_armor}` écrit deux fois, des `!`
  qui reposent sur le seul invariant du chargement, un porteur de `pack` libre lu « orphelin », l'import
  circulaire `encounter_system` ↔ `pack_rules`, le test qui fige « fewer than one rats » ;
  **`rollIntentForEnemy` n'a plus d'appelant** (code mort antérieur à la vague, S7) ;
  `registry.enemies.first` reste l'Araignée (A33). Ignorer l'armure reste aux chevaliers (A8).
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
  suite complète. À surveiller — la suite complète est verte le 2026-12-04 (2465 sur 2465).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 5 du bestiaire (fusion `68ab6834`, tag `v0.6.5`), cohérents entre eux le
  2026-12-04 (`verify_version.sh`). Les versions des vagues font foi au fichier d'orchestration, §1,
  pour le chantier clos, et au README du chantier du bestiaire, §1, pour le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27, la vague 4 la vague 3 le 2026-12-01, la vague 5 la vague 4 le 2026-12-03 ;
  la vague 5 elle-même est constatée taguée et verte le 2026-12-04, par sa session de clôture.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons

1. **Bestiaire, vague 5 — le tier 2** (2026-12-03 → 2026-12-04, branche `feat/v0.6.5-bestiaire-tier-2`,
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
2. **Bestiaire, vague 4 bis — la sélection du héros** (2026-12-02, seconde partie de la vague 4, sur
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
3. **Bestiaire, vague 4 — le tier 1** (2026-12-01, branche `feat/v0.6.4-bestiaire-tier-1`, ouverture
   `1eabd370` ; spec et plans `359d8421` → `99e06130`, partie 1 `21a862bf` → `f0be2792`, partie 2
   `4d07e4e3` → `bf95aa56`, note de version `674be80e` — testée et validée par le propriétaire le 01/12,
   28 sur 28 ; **fusionnée dans `main` le 02/12 par la PR #66, taguée `v0.6.4` — close, constatée le
   03/12**) — **sept créatures sortent de l'ombre.**
   **La place** (B3, B28) : `"place"`, 1 ou ½, le Rat seul à demi ; **la composition compte des
   places** contre le plafond de l'acte (deux rats pour une place à l'acte 1) et **le plateau cinq
   places et six ennemis** (B21, B30), une seule règle — `EncounterSystem.fitsOnBoard`,
   `boardEntrants` — pour l'ouverture et la réserve, une file stricte (B19). **Le prix d'un effet**,
   +6 une fois, le tout × la place (B58, A3, A4 ; `carriesEffect`) ; l'XP et l'or du tier 1 par B130.
   **Une intention à deux effets** (B56), un coup puis un complément : un statut ou une charge sur le
   héros, le vol de vie sur les PV perdus (`EnemyStrike`, la demie vers le haut, B140), le larcin vers
   le butin du voleur, perdu (`loseGold`, `loot`, B57) ; chaque ligne de `castable` dit son rôle et son
   prix, `IntentFollow` ; l'inventaire dans `EnemyCast`. **Les traits** (`EnemyTrait`,
   `EnemyTraitRules`), gardés gelé (B144) : **l'esquive**, étape 0 du calcul partagé
   (`DamagePipeline.dodges`, B4) — un coup esquivé ne pose pas ce que la carte pose ensuite (B138, le
   registre des coups `StrikeLedger`), ne ricoche pas (B145), et *Marque du Mage* saute l'ennemi qui a
   tout esquivé (B143) — ; **la riposte**, dans le coup du héros, après un coup porté sur un porteur
   vivant (B71, B132 à B135, B137). **Le journal des traits** (`traitLog`, hors sauvegarde) :
   « Esquive ! », « Riposte ! », « −N or » ; une pastille et une phrase par complément ; les traits en
   tête de la ligne des statuts (B136) et dans une section « Traits » de la fiche (B142) ; l'éditeur et
   le debug (« Trait à 0 % · normal · 100 % »). **Sept ennemis neufs** — `rat`, `slime_givre`,
   `slime_braise`, `slime_orage`, `araignee_venimeuse` (B139), `corbeau_charognard`, `kobold_eclaireur`
   — et le Gobelin qui vole 5 or ; neuf sprites exportés, la tolérance des sprites d'ennemis (une ombre
   vide, 11 pixels sous le sol). Un arrêt à la spec sur huit questions P, levé le même jour (B138 à
   B145) ; deux tours de spec, un plan de deux tours et un d'un tour ; quatorze tâches de SDD, aucune en
   tour de correction ; les sept ennemis vus dans le jeu lancé. **2284 tests** (2165 à l'ouverture, 2279
   après la partie 1), `dart analyze` propre, **11 ennemis** (**vérifié le 2026-12-01**, sur la branche à
   `90dbe053`) — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md), qui complète ADR-124, ADR-125 et ADR-118 et amende ADR-028 et ADR-071.
> [!NOTE]
> **Rotations.** Toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La dernière, le 2026-12-04 à la clôture de la vague 5 :
> `2026-12-04-activeContext-cloture-vague-5.md` — le focus courant d'avant la clôture, les réserves de
> la vague 4 bis et la liste des rotations précédentes, du 2026-08-20 au 2026-12-04.

## Prochaine étape

**Le propriétaire** : le dernier prérequis de la vague 6 (le tier 3), sa liste (B185, B186) et ses sept
sprites étant faits — répondre à ses questions P, sur maquettes
([fiche](../../docs/chantier_bestiaire/vague_6_tier_3.md), prérequis 3).
Sa porte d'entrée (orchestration §3.1) porte sur la vague 5, déjà constatée fusionnée, taguée et verte
le 04/12. L'orchestrateur tient les catalogues du chantier. Deux cadrages restent à tenir avant leurs
vagues : la difficulté, après le tier 3, et les boss.

**Puis la vague 6 du bestiaire (le tier 3)**, la première de la méthode allégée, que le propriétaire ouvre — ce fichier n'en ouvre
aucune ; le journal du chantier (README §4) en tient l'avancement. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
