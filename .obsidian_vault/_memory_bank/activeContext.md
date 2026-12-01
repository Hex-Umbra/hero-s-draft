<!-- last-sync: 2026-12-01 | commit: 90dbe053 -->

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
[ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md)). Les neuf sprites du tier 1
sont entrés dans `main` le 01/12 par la PR #65 (`2bae7d5f`).
**La vague 4, le tier 1, est livrée sur la branche `feat/v0.6.4-bestiaire-tier-1` le 01/12, en
attente du test, de la PR, de la fusion et du tag du propriétaire** : la place d'un ennemi et le
plateau à cinq places et six ennemis, le prix d'un effet, une intention à deux effets, les traits —
l'esquive et la riposte, résolues dans le coup du héros pendant son tour —, sept ennemis neufs et le
Gobelin qui vole — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md). Le fichier de
[tests manuels](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-tests-manuels.md) attend le
propriétaire ; le [compte rendu](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-compte-rendu.md)
reste ouvert (§0 et §3 à écrire en 3.8).
**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
`docs/ROADMAP.md` ne change pas à la vague 4 : P-05 se ferme à la clôture du chantier (arbitrage O4
de l'orchestrateur) ; le catalogue des ennemis est tenu par l'orchestrateur.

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

- **Ce que la vague 4 du bestiaire laisse ouvert**, consigné dans [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) (Conséquences) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-compte-rendu.md)
  §4 : **le chemin des cartes a un diff, borné** (`_strike`, l'éclaboussure, les statuts de la carte,
  le registre des coups, le collecteur de `resolveCard` jusqu'à *Marque du Mage*) ; **laissés pour
  plus tard** — le message de refus de `place` sans guillemets, un trait forcé par le debug qui ne
  refait pas l'aller-retour JSON, `morePill` ancré sur une troisième icône injoignable, la composition
  « statuts + butin, traits à part » écrite deux fois, le repli `Random()` de `StrikeLedger` sans
  lecteur ; **`registry.enemies.first` est devenu l'Araignée** dans douze lectures de test (D8, à
  épingler à la prochaine vague d'ennemis) ; **lectures tenues** — la Foudre qu'une riposte charge
  retombe à 0 à la fin du tour du héros (O2), le Corbeau à ses PV max ne se soigne de rien ; **aux
  tests manuels** — l'ombre du Slime neuf peu visible, le Corbeau peu contrasté sur le donjon et le
  cimetière (S7), les deux éclairs du Slime d'orage que seule la couleur sépare dès 6 dégâts (M5),
  deux rats côte à côte et leurs barres (M1) ; **trouvé par cette passe** : des ennemis posent
  désormais des charges sur le héros, et la règle du Gel du héros (`heroDescription`) n'a toujours
  aucun lecteur hors de son modèle ([`_rules/04-00`](../_rules/04-00-alterations-d-etat-statuts.md)).
  **Laissés aux vagues suivantes** : plusieurs coups, Faiblesse et Vulnérable posés par un ennemi
  (vague 5) ; une contre-attaque en dégâts ; le « +1 » de B56 ; le prix d'un effet, le budget et
  l'échelle des doses à la difficulté (B64, vague 7). Méthode : aux Tasks 2 à 5, 7 et 8 de la partie 1,
  le code a précédé les tests, sans rouge observé.
- **Ce que les vagues 3 et 3 bis du bestiaire laissent ouvert** est sorti le 2026-12-01 dans
  `../_archive/2026-12-01-activeContext-reserves.md`, et reste dans
  [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md),
  [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) et
  [ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md) et aux comptes rendus des
  deux parties. **À reprendre avant le mobile** : le détail d'une signature déborde sous 400 px de
  haut, les cibles des icônes du haut se chevauchent sous 925 px. **Ce que la vague 4 en a réglé** :
  l'esquive et le butin ont leur icône (💨, 💰) ; la valeur d'un effet qui n'est pas un `damage` — un
  complément la montre nue, une tête garde « +N » ; une intention de deux effets est atteignable en
  jeu. Restent l'indice `empower` sans code (S6) et l'échelle des doses d'un statut posé par un ennemi
  (B71, B64).
- **Ce que les vagues 1 et 2 du bestiaire laissent ouvert** est sorti dans `../_archive/` — le
  2026-11-30 (`2026-11-30-activeContext-livraisons.md`) et le 2026-12-01
  (`2026-12-01-activeContext-livraisons.md`) —, et reste dans
  [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md) et
  [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md).
- **Ce que la vague 8 laisse ouvert** est sorti le 2026-11-30 dans
  `../_archive/2026-11-30-activeContext-reserves.md`, et reste dans ADR-118.
- **Trois tests peut-être instables** : `test/widget/content_editor_screen_test.dart`, groupe des
  imports, a échoué une fois dans une suite complète pendant la vague 1 ;
  `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie
  partielle ») une fois pendant la partie 1 de la vague 7 ; `test/unit/map_generator_test.dart`
  (« quotas are balanced and respected ») une fois le 2026-11-30, vert trois fois seul puis dans la
  suite complète. À surveiller — la suite complète est verte le 2026-12-01 (2284 sur 2284).
- **Les réserves des vagues 1 à 7 du chantier « Économie unifiée et catalogue »** sont sorties le
  2026-11-27 dans `../_archive/2026-11-27-activeContext-reserves.md`, et restent dans leurs ADR
  (d'ADR-104 à ADR-117).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 3 du bestiaire ; sur la branche `feat/v0.6.4-bestiaire-tier-1`, celle de la
  vague 4 (`674be80e`), cohérents entre eux le 2026-12-01. Les versions des vagues font foi au
  fichier d'orchestration, §1, pour le chantier clos, et au README du chantier du bestiaire, §1, pour
  le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27, la vague 4 la vague 3 le 2026-12-01.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons

1. **Bestiaire, vague 4 — le tier 1** (2026-12-01, branche `feat/v0.6.4-bestiaire-tier-1`, ouverture
   `1eabd370` ; spec et plans `359d8421` → `99e06130`, partie 1 `21a862bf` → `f0be2792`, partie 2
   `4d07e4e3` → `bf95aa56`, note de version `674be80e` — **livrée sur la branche, en attente du test,
   de la PR, de la fusion et du tag du propriétaire**) — **sept créatures sortent de l'ombre.**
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
2. **Bestiaire, vague 3 bis — la mise en scène** (2026-11-29 → 2026-11-30, seconde partie de la
   vague 3, sur la même branche `feat/v0.6.3-langage-des-intentions`, base `82844357` ; spec et plans
   `013acc50` → `193ab978`, partie 1 `782c5b79` → `856a221e`, partie 2 `77145f73` → `338fa75d`, note
   de version reprise pour la vague entière `1e4db7ac` — testée et validée par le propriétaire le 30/11
   (46 sur 46), **fusionnée dans `main` le 30/11 par la PR #64 (`6a4e8ee1`), taguée, CI et release
   vertes — close, constatée le 01/12**) — **le
   bestiaire entre en scène.** **Plus de
   fond ni de cadre** (B101) : les ennemis se posent nus sur l'arène des pins (B116) ; du cadre ne
   reste que la marque du tier, `assets/data/tier_marks/`, sans JSON, un tier sans marque refusé au
   chargement. **Un sprite, deux PNG** — la créature et son ombre à part —, les quatre ennemis et les
   trois héros neufs ; **l'entité ancrée au sol**, sa silhouette, sa couronne et son masque lus sur
   l'alpha une fois au chargement ; **un seul peintre de silhouette** (contour cyan ou ambre et halo,
   B107 ; voile de gel ; ordre de B127). **L'arc posé par le moteur** d'après la largeur réelle
   (B104) ; **une seule échelle `s`**, ×1 net en 1080p, arrondie à 10 % près quand elle tient (B105,
   A23). **Au-dessus de la tête** : pastilles, marque, barre et trois statuts, le reste au survol
   (B102, B103) ; le héros, sa barre, sa paire et ses languettes au repos (B118). **Les deux fiches
   agrandissent sur place** (B106, B113). **L'interface sans panneau** (B108) : orbe, sceau, piles,
   barre du haut compacte ; **les signatures en médaillons** autour du héros (B120) ; **la main au
   repos** à moitié sous l'écran, remontée au survol ou au toucher (B109, B117, B119) ; **un seul
   arbitre du survol**. Le tutoriel suit (B123). Deux arrêts à la spec, levés par B118 à B127 ; quatre
   tours de spec, deux plans (deux et trois tours), dix-huit tâches de SDD, deux revues d'ensemble ;
   le plateau vide à l'ouverture trouvé au jeu lancé (S10). **Après les tests du 30/11**, une carte en
   main n'a plus qu'une pose à la fois (`dec0dfac`) et la main au repos passe à ×0,8 (`dde6be09`,
   B128), la note complétée (`4015d9df`). **2165 tests** (2124 à l'ouverture, 2196 après la partie 1,
   59 tests de la vague 2 retirés avec leur code, 2161 à la livraison), `dart analyze` propre
   (**vérifié le 2026-11-30**, sur la branche à `4015d9df`) —
   [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), qui amende ADR-123,
   ADR-121 et ADR-002, amendé par [ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md).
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
> [!NOTE]
> **Rotations.** Sorties le 2026-12-01, dans `../_archive/` : `2026-12-01-activeContext-livraisons.md`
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

**Le propriétaire** : le test de la vague 4 (le
[fichier de tests manuels](../../docs/superpowers/reports/2026-12-01-bestiaire-vague-4-tests-manuels.md)),
puis la PR, la fusion et le tag ; l'orchestrateur tient le catalogue des ennemis et clôt le compte
rendu en 3.8. Il produit en parallèle les sprites du tier 2, dont l'état se tient au catalogue des
ennemis : une vague d'ennemis ne s'ouvre qu'avec tous ses sprites (B51). Deux cadrages restent à tenir
avant leurs vagues : la difficulté, après le tier 3, et les boss.

**Puis la vague 5 du bestiaire (le tier 2)**, que le propriétaire ouvre — ce fichier n'en ouvre
aucune ; le journal du chantier (README §4) en tient l'avancement. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
