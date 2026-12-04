<!-- last-sync: 2026-12-04 | commit: e012969c -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Plafond : 240 lignes.** Focus courant, **3 dernières livraisons au maximum**, prochaine étape. Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Ce fichier ne contient jamais de backlog — voir `docs/ROADMAP.md`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Ses décisions sont au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1) ; son
déroulé — les vagues, leurs versions, le journal, les fiches, le catalogue des mécanismes et celui
des ennemis — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les
vagues 1 et 2 sont closes** (PR #57 le 22/11, PR #62 le 25/11, taguées, CI/CD verte —
[ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md),
[ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)). **La vague 3 est close
avec sa seconde partie, la mise en scène** : fusionnée dans `main` le 2026-11-30 par la PR #64 (commit
de fusion `6a4e8ee1`), taguée sur ce commit le même jour, CI de `main` verte sur `1eabd370` et release
verte — constaté le 2026-12-01 à la porte d'entrée de la vague 4
([ADR-124](../_adr/ADR-124-le-langage-des-intentions.md),
[ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md),
[ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md)). **La vague 4 est close
avec sa seconde partie, la sélection du héros** : testées et validées par le propriétaire (28 sur 28 le
01/12, 24 sur 24 le 02/12 — le titre des cartes étroites accepté tel quel, T3, option a), fusionnées
dans `main` le 02/12 par la PR #66 (`e2ccab96`), taguées `v0.6.4`, CI de `main` verte sur `a8d1468c` et
release verte — constaté le 03/12 à la porte d'entrée de la vague 5, sa clôture faite à l'ouverture
(`e6c06af2`) ([ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md),
[ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)). Le 03/12, hors vague, les trois héros
passent **de dos au combat**, de face dans les menus (`portraitSprite`, `HeroData.menuSprite`),
fusionné dans `main` (`da6df3ef`, `32377971`).
**La vague 5, le tier 2, est livrée sur la branche `feat/v0.6.5-bestiaire-tier-2` le 04/12, en attente
du test, de la fusion et du tag du propriétaire** : plusieurs coups, le Brise-armure, Faiblesse et
Vulnérable posés sur le héros, la durée des statuts en deux familles (B167), l'armure d'un ennemi qui
retombe (B168), l'invocation et la meute, le choix d'intention, sept ennemis du tier 2 —
[ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), [ADR-130](../_adr/ADR-130-le-choix-d-intention.md).
Son [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) est
clos et son [cahier des tests manuels](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-tests-manuels.md) écrit (`e5f6e962`). **Aux tests, le
propriétaire a tranché B184**, qui amende B104 : quand deux voisins se touchent sur l'arc, l'arc garde
ses bords et ses écarts s'ajustent — corrigé en place sur la branche (`8cbecc8f`, `46a06eea`), note
reprise (`e012969c`), sans changement de version ([ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md), point 11).
**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
`docs/ROADMAP.md` ne change pas à la vague 5 : P-05 se ferme à la clôture du chantier (arbitrage O3
de la spec) ; les catalogues du chantier sont tenus par l'orchestrateur.

**La méthode** est celle du chantier précédent — [ADR-102](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md),
[ADR-103](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md),
[ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md),
[ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) et les cinq amendements
d'[ADR-120](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 —,
avec le cycle et les gabarits du
[fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)
§3 à §6, figé ; ni D3, ni D4, ni R31 ; autonomie `strict`. **Trois écarts du propriétaire pour la
vague 1** (cadrage §4) : la session de cadrage l'orchestre, la branche part de la correction S9, la
porte d'entrée ne contrôle ni fusion ni CI d'une vague précédente.

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** — P-43, P-42, P-44
lot 1 et P-53, en neuf vagues ; sa clôture est fusionnée dans `main` (`f1ecddce`).

Réserves à ne pas perdre de vue :

- **Ce que la vague 5 laisse ouvert**, consigné dans [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)
  et [ADR-130](../_adr/ADR-130-le-choix-d-intention.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-compte-rendu.md) §0 et §4 :
  **deux changements d'équilibre hors du tier 2**, par B167 — les quatre cartes de Faiblesse
  affaiblissent une action de plus, et **la Puissance de *Ferveur* sert deux tours** au lieu d'un (O2 :
  la garder à un tour amenderait B167) — ; le Squelette garde 50 XP et 15 or hors de B130 (A34) ;
  **bornés à `0.6.5`** — le plateau d'un invocateur sans meute (le Nécromancien), un complément après
  un coup multiple, l'aura de soutien, un texte par coup ; **laissés pour plus tard** —
  `temporaryMight()` en quatre copies dans les tests, `{damage, break_armor}` écrit deux fois, des `!`
  qui reposent sur le seul invariant du chargement, un porteur de `pack` libre lu « orphelin », l'import
  circulaire `encounter_system` ↔ `pack_rules`, le test qui fige « fewer than one rats » ;
  **`rollIntentForEnemy` n'a plus d'appelant** (code mort antérieur à la vague, S7) ;
  `registry.enemies.first` reste l'Araignée (A33). Ignorer l'armure reste aux chevaliers (A8).
- **Ce que la vague 4 bis laisse ouvert**, consigné dans [ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)
  (Conséquences) et au [compte rendu](../../docs/superpowers/reports/2026-12-02-bestiaire-vague-4bis-compte-rendu.md)
  §0 et §4 : **le tutoriel ne ressemble plus au jeu** (B153) — ses étapes 02 et 03 gardent les cartes
  de classe et la grille, `ClassPassiveList.isMobile` n'a plus d'appelant pour `false`, ses commentaires
  nomment les écrans retirés ; une reprise est à la file. Le titre d'une carte de 94 ou 100 px qui
  déborde dans la colonne du deck est **accepté tel quel** par le propriétaire (T3, option a). **Risques** :
  le héros lissé à ×0,90 dans la fenêtre maximisée d'un 1080p à 125 % (V3-1) ; la page étroite sans
  largeur maximale (M14) ; les titres mesurés en Segoe UI seulement.
- **Les réserves des vagues précédentes** — la vague 4 du bestiaire est sortie le 2026-12-04 dans
  `../_archive/2026-12-04-activeContext-reserves.md` ; les vagues 3 et 3 bis, 1 et 2 du bestiaire, la
  vague 8 et les vagues 1 à 7 du chantier « Économie unifiée et catalogue » le 2026-12-02 dans
  `../_archive/2026-12-02-activeContext-reserves.md`, qui renvoie aux rotations plus anciennes ; toutes
  restent dans leurs ADR (d'ADR-104 à ADR-127). **À reprendre avant le mobile** : le détail d'une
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
  celle de la vague 4 du bestiaire ; sur la branche `feat/v0.6.5-bestiaire-tier-2`, celle de la
  vague 5 (`94e30405`), cohérents entre eux le 2026-12-04 (`verify_version.sh`). Les versions des vagues font foi au
  fichier d'orchestration, §1, pour le chantier clos, et au README du chantier du bestiaire, §1, pour
  le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27, la vague 4 la vague 3 le 2026-12-01, la vague 5 la vague 4 le 2026-12-03.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons

1. **Bestiaire, vague 5 — le tier 2** (2026-12-03 → 2026-12-04, branche `feat/v0.6.5-bestiaire-tier-2`,
   ouverture `e6c06af2` sur `a8d1468c` ; spec `e07dc3fb`, arrêt levé `4342262e`, plans `cc83fa6f` et
   `0e3a0d94`, partie 1 `492ef761` →
   `5e1fb99a`, partie 2 `d0d68b5a` → `b9750cf4`, compte rendu `bc0070f1`, note de version `94e30405` —
   **livrée sur la branche, en attente du test, de la fusion et du tag du propriétaire**) — **la meute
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
   (**vérifié le 2026-12-04** à `e012969c`) —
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
> **Rotations.** Sorties le 2026-12-04, dans `../_archive/` : `2026-12-04-activeContext-livraisons.md`
> (la vague 3 bis du bestiaire, la mise en scène) et `2026-12-04-activeContext-reserves.md` (les
> réserves de la vague 4). Sortie le 2026-12-02 : `2026-12-02-activeContext-livraisons.md`
> (la vague 3 du bestiaire, le langage des intentions). Sorties le 2026-12-01 : `2026-12-01-activeContext-livraisons.md`
> (la vague 2 du bestiaire et ses réserves), `2026-12-01-activeContext-reserves.md` (celles des vagues
> 3 et 3 bis). Sortie le 2026-11-30 : `2026-11-30-activeContext-livraisons.md`
> (la vague 1 du bestiaire et ses réserves). Sortie le 2026-11-27 : `2026-11-27-activeContext-livraisons.md`
> (la clôture du chantier « Économie unifiée et catalogue »). Sortie le 2026-11-25 : `2026-11-25-activeContext-livraisons.md`
> (la vague 8, P-42 tranche 3). Sortie le 2026-11-22, dans `../_archive/` : `2026-11-22-activeContext-livraisons.md`
> (la vague 7, P-53). Sortie le 2026-11-19 : `2026-11-19-activeContext-livraisons.md`
> (la vague 6, P-42 tranche 2). Sortie le 2026-11-18 : `2026-11-18-activeContext-livraisons.md`
> (la vague 5, P-42 tranche 1 et P-44 lot 1). Sortie le 2026-11-17 : `2026-11-17-activeContext-livraisons.md`
> (la vague 4, P-43 lot E4). Sortie le 2026-11-15 : `2026-11-15-activeContext-livraisons.md`
> (la vague 3, P-43 lot E3). Sortie le 2026-11-04 : `2026-11-04-activeContext-livraisons.md`
> (la vague 2, P-43 lot E2). Sortie le 2026-10-16 : `2026-10-16-activeContext-livraisons.md`
> (la vague 1, P-43 lots E0 et E1). Sortie le 2026-10-04 : `2026-10-04-activeContext-livraisons.md`
> (le dossier du programme — brainstorm v3, revue, simulation, méthode par vagues). Sorties le
> 2026-10-02 : `2026-10-02-activeContext-livraisons-2.md` (le filtre de classe sur les pools
> d'offre) et `2026-10-02-activeContext-livraisons.md` (P-41 lot D partie 2). Sortie le 2026-10-01 :
> `2026-10-01-activeContext-livraisons.md` (P-41 lot D partie 1). Sortie le 2026-09-21 :
> `2026-09-21-activeContext-livraisons.md` (P-41 lot C partie 2). Sorties le 2026-09-20 :
> `2026-09-20-activeContext-livraisons-3.md`, `-2.md` et `2026-09-20-activeContext-livraisons.md`
> (P-41 lots C partie 1 et B). Sorties le 2026-09-18 : `2026-09-18-activeContext-livraisons-2.md`
> (P-49) et `2026-09-18-activeContext-livraisons.md` (P-41 lot A). Les onze rotations précédentes
> portent le même nom, daté du 2026-09-17 au 2026-08-20.

## Prochaine étape

**Le propriétaire** : le test de la vague 5, en cours — le [cahier des tests manuels](../../docs/superpowers/reports/2026-12-04-bestiaire-vague-5-tests-manuels.md)
(T1 à T12, d'après M1 à M10 de la [spec](../../docs/superpowers/specs/2026-12-03-p05-bestiaire-tier-2-design.md),
§9.2), dont *Ferveur* à deux tours ; B184 y est déjà tranchée et corrigée — puis la fusion et le tag
`v0.6.5`. L'orchestrateur tient les
catalogues du chantier (les lignes du tier 2 renvoient à leurs données). Les sprites du tier 3 se
produisent en parallèle : une vague d'ennemis ne s'ouvre qu'avec tous ses sprites (B51). Deux cadrages
restent à tenir avant leurs vagues : la difficulté, après le tier 3, et les boss.

**Puis la vague 6 du bestiaire (le tier 3)**, que le propriétaire ouvre — ce fichier n'en ouvre
aucune ; le journal du chantier (README §4) en tient l'avancement. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
