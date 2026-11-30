<!-- last-sync: 2026-11-30 | commit: d7d2a5ba -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Plafond : 240 lignes.** Focus courant, **3 dernières livraisons au maximum**, prochaine étape. Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Ce fichier ne contient jamais de backlog — voir `docs/ROADMAP.md`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Ses décisions sont au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1) ; son
déroulé — les vagues, leurs versions, le journal, les fiches, le catalogue des mécanismes et celui
des ennemis — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **La
vague 1, l'interface des ennemis, est close** : fusionnée dans `main` le 2026-11-22 par la PR #57,
taguée `v0.6.1`, CI/CD verte — constaté le 2026-11-25 à la porte d'entrée de la vague 2.
**La vague 2, le visuel, est close** : fusionnée dans `main` le 2026-11-25 par la PR #62 (commit de
fusion `d45ae32f`), taguée `v0.6.2` sur ce commit le 2026-11-26, CI de `main` et release vertes,
release publiée — constaté le 2026-11-27 à la porte d'entrée de la vague 3, re-vérifié par `gh` le
même jour ([ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)).
**La vague 3, le langage des intentions, livrée sur la branche
`feat/v0.6.3-langage-des-intentions` le 27/11, est testée et validée par le propriétaire le 28/11**
(24 tests sur 24) — [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md). **La vague 3 bis, la
mise en scène, seconde partie de la vague 3 (B99), est livrée sur la même branche, en attente du
test, de la PR, de la fusion et du tag du propriétaire** : les ennemis nus sur le décor, en arc
autour du héros neuf, l'interface sans panneau, la main au repos —
[ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md). La PR, la fusion et le
tag portent les deux parties ensemble.
**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).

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

- **Ce que la vague 3 bis du bestiaire laisse ouvert**, consigné dans
  [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md)
  §4 : **la fin de vague reste à écrire** (§3.8 : le cahier de tests manuels, le §0 et les leçons du
  compte rendu) ; **à reprendre avant le mobile** : le détail d'une signature déborde sous 400 px de
  haut, les cibles des icônes du haut se chevauchent sous 925 px ; des `Paint` et filtres d'image
  créés à chaque image, coût non mesuré ; `heros_draft_game_targeting_test.dart` monte le jeu par
  des membres internes de Flame (au deuxième test qui le fera, une aide commune ou `flame_test`) ;
  des noms et docs périmés (« gangue », `_squeezeAnimation`, `_frostKind`) ; « Pioche » et
  « Défausse » en dur dans le tutoriel ; l'arbre de `CLAUDE.md` ne liste pour un lieu que
  `combat.png`. **Pour la vague 4** : deux rats côte à côte porteront des barres plus larges qu'eux ;
  l'esquive et le butin n'ont pas d'icône (B55, B57). Deux commits portent l'attribution de l'agent
  qui les a écrits, laissée telle quelle (S12).
- **Ce que la vague 3 du bestiaire laisse ouvert**, consigné dans
  [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-11-27-bestiaire-vague-3-compte-rendu.md)
  §2 : **deux comportements par défaut laissés à la vague 4, sans code** (S6) — l'indice `empower` et
  la valeur « +N » pour tout effet qui n'est pas un `damage` ; **une ligne neuve de `castable` demande
  son genre `IntentKind` et ses lecteurs**, gardés par deux tests de parcours depuis la revue
  d'ensemble (S5) ; un ennemi tué par le menu de debug pendant la phase ne s'élance plus (S7, au test
  M6) ; **non atteignables en jeu** : une intention d'Armure (aucun ennemi livré n'en porte) et une
  intention de deux effets (refusée au chargement) ; **l'échelle des doses d'un statut posé par un
  ennemi** reste au propriétaire (B71, B64). **Aux tests manuels, joués le 28/11** : 24 ✅ sur 24.
- **Ce que la vague 2 du bestiaire laisse ouvert**, consigné dans
  [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md) et au compte rendu de la
  vague : `CLAUDE.md`, que le lot périmait sur trois points, est retouché le 25/11 à la demande du
  propriétaire ; **la pose du décor et la
  couture Flame n'ont aucun test permanent**, faute de pouvoir monter un jeu sans membres `@internal`
  de Flame — un rejeu monté jetable les a mesurées (S4) ; **dormants** : les fonds de fenêtre derrière
  les anciennes peintures, le décor des six écrans autres que le combat ; **le héros et la main
  gardent `scaleFactor`**, deux échelles cohabitent sur le plateau ; `build/unit_test_assets` garde
  `bg_dungeon.png`, sans lecteur. **Un combat ne place jamais plus de cinq ennemis** : la rangée de
  six ne s'atteint que par le menu de debug, qui fait apparaître un ennemi et pose des bonus ; une
  carte morte reçoit encore l'appui pendant son effacement. **Aux tests manuels, joués le 25/11** :
  7 ✅ sur 25 (T1, T2, T8, T17, T23, T24, T25), aucun ❌, 18 non testés ; quatre corrections, B90 à B93.
  *Sur la branche de la vague 3 bis* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) :
  les cadres et les fonds de fenêtre partent, la rangée et les languettes des ennemis aussi, le héros
  quitte `scaleFactor` (la main le garde).
- **Ce que la vague 1 du bestiaire laisse ouvert** est sorti le 2026-11-30 dans
  `../_archive/2026-11-30-activeContext-livraisons.md`, et reste dans
  [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md).

- **Ce que la vague 8 laisse ouvert**, consigné à la spec §2 et dans ADR-118 : **une Faiblesse de N
  tours réduit N − 1 attaques ennemies** — le porteur décompte avant d'agir ; moteur gardé (A19), les
  durées des cartes de Sanctifié allongées d'un tour, le décalage antérieur (*Sentence*) à la file ;
  l'ennemi affiche Vulnérable et Faiblesse au-delà du plafond du barème (Vulnérable 8 sous quatre
  marques, que lit *Exploitation*) ; la face en main d'une carte à source de cible montre sa base ;
  l'accord des noms anglais de `statusName` n'a pas de test (S4) ; **aucune relique n'écoute
  `onDamagingCardPlayed`**. **Aux tests manuels** : *Exécution* face aux boss (M10) et le Vulnérable
  qui s'accumule (M7), à juger — la calibration est P-16 ; **Carnage à l'acte 1**, où chaque combat
  n'a qu'un ennemi (M9). **Dues à P-44, hors du programme** : les épines de Rempart, la carte
  `retain` de Voile, *Forge de guerre* de Carnage — portées sur la ligne de P-44 de `docs/ROADMAP.md`.
- **Deux tests peut-être instables** : `test/widget/content_editor_screen_test.dart`, groupe des
  imports, a échoué une fois dans une suite complète pendant la vague 1 ;
  `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie
  partielle ») une fois pendant la partie 1 de la vague 7. Tous deux verts dans la suite complète
  de cette synchronisation (2026-11-22). À surveiller.
- **Les réserves des vagues 1 à 7 du chantier « Économie unifiée et catalogue »** sont sorties le
  2026-11-27 dans `../_archive/2026-11-27-activeContext-reserves.md`, et restent dans leurs ADR
  (d'ADR-104 à ADR-117).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 2 du bestiaire ; sur la branche `feat/v0.6.3-langage-des-intentions`, celle de
  la vague 3 (`31429b12`), dont la note est reprise le 30/11 pour la vague entière, mise en scène
  comprise (`1e4db7ac`). Les versions des vagues font foi au fichier d'orchestration,
  §1, pour le chantier clos, et au README du chantier du bestiaire, §1, pour le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons

1. **Bestiaire, vague 3 bis — la mise en scène** (2026-11-29 → 2026-11-30, seconde partie de la
   vague 3, sur la même branche `feat/v0.6.3-langage-des-intentions`, base `82844357` ; spec et plans
   `013acc50` → `193ab978`, partie 1 `782c5b79` → `856a221e`, partie 2 `77145f73` → `338fa75d`, note
   de version reprise pour la vague entière `1e4db7ac` — **livrée sur la branche, en attente du test,
   de la PR, de la fusion et du tag du propriétaire**) — **le bestiaire entre en scène.** **Plus de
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
   le plateau vide à l'ouverture trouvé au jeu lancé (S10). **2161 tests** (2124 à l'ouverture, 2196
   après la partie 1, 59 tests de la vague 2 retirés avec leur code), `dart analyze` propre
   (**vérifié le 2026-11-30**, sur la branche à `d7d2a5ba`) —
   [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), qui amende ADR-123,
   ADR-121 et ADR-002.
2. **Bestiaire, vague 3 — le langage des intentions** (2026-11-27, branche
   `feat/v0.6.3-langage-des-intentions`, base `3b97dbd7` ; spec et plan `a691a689` → `3c314f89`, sept
   commits de code `10c78569` → `133b1de5`, note de version `31429b12` — **livrée sur la branche, testée
   et validée par le propriétaire le 28/11 (24 sur 24)** ; la PR, la fusion et le tag attendent la
   mise en scène) — **l'ennemi parle la langue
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
3. **Bestiaire, vague 2 — les cadres de tier et les décors** (2026-11-25, branche
   `feat/v0.6.2-cadres-et-decors`, base `e2a96432` ; spec et plan, puis dix commits de code
   `589917be` → `4b108dfe`, notes de version `252159df` et `a0c9e60e`, corrections B90 à B93
   `30e09645` → `f699ce0a` — **testée par le propriétaire le 25/11, fusionnée dans `main` par la
   PR #62 (`d45ae32f`), taguée `v0.6.2` le 26/11, CI et release vertes — close, constatée le 27/11**) —
   **l'ennemi a un cadre et un décor.** **Cinq cadres de tier**, une gravure de ronce en PNG sous
   `assets/data/frames/`, déclarés par `tier_frames.json` (un tier sans cadre est refusé au
   chargement), autour d'une **fenêtre invariante de 64 × 96** (B73, B81, B82). **La carte composée**
   en calques — fond de fenêtre, créature, cadre, contour — avec barre et languettes ancrées à un
   gabarit de 88 × 120 (B77) ; **le contour entoure la fenêtre**, le liseré blanc du repos disparaît
   (B78) ; **la fiche double la carte** à tout palier et se décale vers l'intérieur au bord (B79, B84,
   B89). **La règle d'échelle** (B90, amendée par B91, tranchées le 25/11 après les tests du propriétaire) : 2,2 pixels
   d'écran par pixel de cadre pour 1080 pixels physiques de hauteur, plafonnée par la rangée de six
   cartes (la place d'une carte compte son gabarit et une languette, 117 ; deux languettes voisines se superposent, la carte dessinée par-dessus reçoit le survol, l'appui et le lâcher ; les languettes réduites d'un quart, B92, la place gardée à 117 ; la rangée sous la barre du haut, B93, descendue et réduite sur un écran bas), la barre et le héros, arrondie à l'entier ≥ 2 quand elle en est à 10 % au plus et qu'il tient
   (net), lissée sinon — ×2 net en 1080p, ×3 net en 1440p, 3,31 lissé sur 2880 × 1800 dans Chrome, 3,667 en plein écran, ×4 net en 4K (B72, B83, B85, B90, B91) ;
   le plateau ne rétrécit pas avec le nombre d'ennemis. **La couture de lieu** : `assets/data/locations/<id>/`, un seul lieu, la
   forêt, un décor de combat de 640 × 360 en couleurs peintes (B66, B74, B76, B80, B88) ; `bg_dungeon`
   supprimé ; **le fond de fenêtre** tiré au hasard à l'entrée de chaque ennemi parmi les trois du lieu
   (B67, B87), dormant derrière les anciennes peintures, recadrées par la taille de leur image (B75).
   **La fenêtre Windows s'ouvre maximisée** (B86) ; **l'outil d'export** `art_src/tools/export_jeu.py`.
   Aucune règle de combat ne change. Un arrêt à la spec après son tour 1 (six questions, B83 à B89,
   levées le même jour sur maquettes) ; deux tours de spec, deux tours de plan, sept tâches de SDD
   et une passe de revue d'ensemble ; après les tests, B90 à B93 et le menu de debug (un ennemi au
   choix, des bonus). **2051 tests** (+112 sur la base de **1939**), `dart analyze` propre
   (**vérifié le 2026-11-25**, sur `main`) — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md),
   qui amende ADR-121 et ADR-002.
> [!NOTE]
> **Rotations.** Sortie le 2026-11-30, dans `../_archive/` : `2026-11-30-activeContext-livraisons.md`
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

**D'abord la fin de la vague 3 bis** (§3.8 du compte rendu : le cahier de tests manuels, le §0 et
les leçons), **puis le propriétaire** : tester la mise en scène, puis la PR, la fusion et le tag de
la vague 3 entière. Il produit en parallèle les sprites du tier 1, dont l'état se tient au catalogue des ennemis :
une vague d'ennemis ne s'ouvre qu'avec tous ses sprites (B51). Deux cadrages restent à tenir avant
leurs vagues : la difficulté, après le tier 3, et les boss.

**Puis la vague 4 du bestiaire (le tier 1)**, que le propriétaire ouvre — ce fichier n'en ouvre
aucune ; le journal du chantier (README §4) en tient l'avancement. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
