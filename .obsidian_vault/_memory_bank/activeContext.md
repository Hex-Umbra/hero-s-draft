<!-- last-sync: 2026-12-08 | commit: 609621b4 -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Plafond : 240 lignes.** Focus courant, **3 dernières livraisons au maximum**, prochaine étape. Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Ce fichier ne contient jamais de backlog — voir `docs/ROADMAP.md`.

## Focus courant

**Le chantier du bestiaire (P-05) est ouvert.** Ses décisions sont au
[cadrage](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (§1) ; son
déroulé — les vagues, leurs versions, le journal, les fiches, le catalogue des mécanismes et celui
des ennemis — dans [`docs/chantier_bestiaire/`](../../docs/chantier_bestiaire/README.md). **Les
vagues 1 à 6 sont closes**, chacune fusionnée et taguée ; le journal du chantier (README §4) en
tient les dates et les commits.

**La vague 7, la difficulté, est livrée sur la branche `feat/v0.6.7-difficulte` — vague 7 du chantier
du bestiaire, en attente du test, de la PR, de la fusion et du tag du propriétaire** (le 2026-12-08 ;
[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md),
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md) ; livraison n° 1 ci-dessous ;
[compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md)). Triée
lourde, un seul [fichier de lot](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md)
en deux parties, un arrêt à la relecture sur neuf questions P (B216 à B224, Q2 renversée par le
propriétaire), un vérificateur, un tour (1/6/11/2) ; deux décisions absentes (S5, S20), filet non
déclenché. Le cahier des tests manuels et la section « Pour le propriétaire » du compte rendu sont
l'affaire de la clôture de la vague (3.8).

**La vague 6, le tier 3, est close** : fusionnée par la PR #73 (`1ccc4791`), taguée `v0.6.6`,
**constatée le 07/12 à la porte d'entrée de la vague 7** — CI de `main` verte sur `9d4fd554`, release
`v0.6.6` verte et publiée ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md),
[ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)). **Le journal de run**,
l'instrument de mesure de la difficulté, est entré dans `main` le 07/12 par la PR #76 (`932081df`),
hors des vagues (livraison n° 2) ; la vague 7 l'a complété.

**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
La ligne P-05 de `docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier, après la
vague 10 (arbitrage O3 de la spec de la vague 5) ; aucune ligne de la ROADMAP n'est la seule refonte
de la difficulté (B64 vit dans la fiche de la vague 7). **P-09 n'est pas clos mais préparé** : ses
phases existent (ADR-131), et le boss est un seul ennemi sur tout son budget jusqu'à `0.7.0` (B208).

**La méthode** est celle du chantier précédent — [ADR-102](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md),
[ADR-103](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md),
[ADR-108](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md),
[ADR-113](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) et les cinq amendements
d'[ADR-120](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D1 —,
avec le cycle et les gabarits du
[fichier d'orchestration](../../docs/possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md)
§3 à §6, figé ; ni D3 ni D4 d'ADR-120 ; autonomie `strict`. **La méthode allégée** est celle du
chantier depuis le 2026-12-05 ([ADR-133](../_adr/ADR-133-la-methode-allegee-par-vagues.md), son texte
au [README du chantier](../../docs/chantier_bestiaire/README.md) §6) : un tri sur sept signaux, un seul
fichier de lot sous `spec/`, une relecture en un tour, la revue par tâche à la seule tâche à risque, un
filet. Le mod `suivi-vagues` en suit les étapes (README §0). La vague 7 en est la deuxième.

**Le chantier « Économie unifiée et catalogue » est clos depuis le 2026-11-19** — P-43, P-42, P-44
lot 1 et P-53, en neuf vagues ; sa clôture est fusionnée dans `main` (`f1ecddce`).

Réserves à ne pas perdre de vue :

- **Ce que la vague 7 laisse ouvert**, consigné dans [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md)
  et [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md) §2.2 et
  §2.3 : **toutes les valeurs de `encounters.json` sont de départ** (B215), au calibrage du propriétaire
  avec le journal — un ennemi seul prend tout le budget (un Slime d'élite à l'acte 7 : 392 PV, coups de
  87), le boss seul de l'acte 6 frappe au-dessus de 80, le ×3 du boss « XP » sur un budget ×2, un Feu × m
  qui franchit une tranche de 3, l'unité d'XP (A25, 1 par point) ; **décisions absentes** — la
  composition vide sans repli (S5, A38), la vue d'escorte d'un `boss_` champion non traitée (S20) ;
  **gardés tels quels** — `xp_curve.json` lu sur un budget plat si `encounters.json` est illisible
  (S16), la garde qui peut rester levée au démontage de l'écran jusqu'à l'ouverture suivante (S25), les
  imports croisés du contrôleur de combat et de la garde (S27) ; **visible et au cahier** — le glisser
  d'une carte refusé au tour ennemi, le sceau de fin de tour inactif après une victoire (S23, S24), le
  champion qui ne revient pas au milieu après une mort (B19). `tool/run_journal/README.md` et la fiche
  de la vague nomment encore `maxTierAuthored`, parti du moteur.
- **Ce que la vague 6 laisse ouvert**, consigné dans [ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md)
  et [ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-05-bestiaire-vague-6-compte-rendu.md) §2.2, §2.3
  et §4 : **le prix de l'Orc** — 81,9 à B193, 75,9 au code (L1), B193 corrigée au cadrage
  le 05/12 ; **gardés tels quels** (S9) — A4 tenu par convention, la règle du seuil écrite aussi
  dans le debug, l'icône d'une pastille perçante portée sans être dessinée, la ligne de phase sous
  règle qui répète la règle ; **bornés à la vague 6** — « pas de {invoqué} » sans élision (S6), aucun coup
  perçant suivi d'un complément (S4) ; **au cahier manuel** — l'encoche, le cri, l'icône et le sprite
  éveillé, la fiche ouverte au passage, le coup double qui franchit puis tue (rien ne se montre), le
  canevas de l'Orc passé à 318 × 346 (S12) ; quelques images de « En rage » sur un ennemi tué au
  passage, fiche ouverte (S7). `enemy_intents_panel.dart`, cité par la fiche, n'existe plus (B108).
- **Les réserves des vagues précédentes** — la vague 5 du bestiaire est sortie le 2026-12-08, à la
  livraison de la vague 7, dans `../_archive/2026-12-08-activeContext-livraison-vague-7.md` ; la vague
  4 bis le 2026-12-04 dans `../_archive/2026-12-04-activeContext-cloture-vague-5.md` ; la vague 4 le
  même jour dans `../_archive/2026-12-04-activeContext-reserves.md` ; les vagues 3 et 3 bis, 1 et 2 du
  bestiaire, la vague 8 et les vagues 1 à 7 du chantier « Économie unifiée et catalogue » le 2026-12-02
  dans `../_archive/2026-12-02-activeContext-reserves.md`, qui renvoie aux rotations plus anciennes ;
  toutes restent dans leurs ADR (d'ADR-104 à ADR-130). **À reprendre avant le mobile** : le détail d'une
  signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables** : `test/widget/content_editor_screen_test.dart`, groupe des
  imports, a échoué une fois dans une suite complète pendant la vague 1 ;
  `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie
  partielle ») une fois pendant la partie 1 de la vague 7 ; `test/unit/map_generator_test.dart`
  (« quotas are balanced and respected ») une fois le 2026-11-30, vert trois fois seul puis dans la
  suite complète. À surveiller — la suite complète est verte le 2026-12-08 (2664 sur 2664, sur la
  branche de la vague 7 à `20bc446c`).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 6 du bestiaire (fusion `1ccc4791`, tag `v0.6.6`) ; sur la branche de la vague 7, la
  note de la vague est écrite (`fcf9fd01`, deux termes corrigés en `48a74855`), `verify_version.sh`
  cohérent le 2026-12-08. Les versions des vagues font foi au fichier d'orchestration, §1, pour le
  chantier clos, et au README du chantier du bestiaire, §1, pour le bestiaire.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte.** Si `gh`
  ne joint pas l'API à une porte d'entrée, c'est le propriétaire qui confirme, et le journal le
  note — la porte ne suppose jamais. La vague 1 du bestiaire en était dispensée (cadrage §4,
  troisième écart) ; la vague 2 a constaté la vague 1 taguée et verte le 2026-11-25, la vague 3 la
  vague 2 le 2026-11-27, la vague 4 la vague 3 le 2026-12-01, la vague 5 la vague 4 le 2026-12-03 ;
  la vague 5 elle-même est constatée taguée et verte le 2026-12-04, par sa session de clôture, puis à
  la porte d'entrée de la vague 6 le 2026-12-05 ; la vague 6, taguée, CI de `main` verte, le
  2026-12-05, sa release verte et publiée constatée le 2026-12-07 à la porte d'entrée de la vague 7.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont toujours pas été re-vérifiés contre le
  code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif
  identifié, non fait, voir [ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md).

## 3 dernières livraisons
1. **Bestiaire, vague 7 — la difficulté** (2026-12-07 → 2026-12-08, branche `feat/v0.6.7-difficulte`,
   ouverture `9f8b7a8b` sur `main` à `9d4fd554` ; fichier de lot `dd6fa8c7`, arrêt `571abcdf`, relecture
   `8f4ee382`, partie 1 `9829aa46` → `88b2acfd`, tâches de la partie 2 `102d71c1`, partie 2 `48fa5688` →
   `dac83c0d`, compte rendu `f43d9579` et `66a8867a`, note de version `fcf9fd01` et `48a74855` —
   **livrée sur la branche `feat/v0.6.7-difficulte` — vague 7 du chantier du bestiaire, en attente du
   test, de la PR, de la fusion et du tag du propriétaire**) — **la difficulté réinventée.** **Partie 1,
   le moteur** : les règles des rencontres en donnée (`assets/data/encounters.json`,
   `EncounterRulesData`, `encounterRulesProvider`) ; **un budget par acte et par nœud seuls**, le héros
   hors du moteur (28, 61, 122, 176, 278, puis 40 + 55 × (acte − 1) ; ×1, ×1,5, ×2) ; **trois temps** —
   un nombre de places, un tier par place sur la courbe de vie des tiers (seuils aux actes 6, 11, 16, 21,
   plancher 0,25 ; B203 remplace B60), un ennemi — puis **le partage** au prix de base × poids du tier,
   m sur les PV et la frappe ; le champion d'élite ×2,5 parmi les entrants ; le boss seul sur tout son
   budget ; **deux familles d'effets** dans `effectiveEffect`, PV × m et douce + k ; **l'XP et l'or sur la
   part du budget** (1 et 0,26 par point ; B211 remplace B130), `xp` et `gold` retirés des 23 fichiers
   et refusés au chargement ; la table d'XP recalculée et prolongée au-delà de l'acte 15 ; **le journal**
   gagne le pic, le pic max, l'usure brute, les PV payés, l'alerte et le bloc `classes`. **Partie 2, le
   champion à l'écran** : le champion assis au milieu des entrants dans l'état (B11) ; le module pur
   `ChampionReveal` ; **la garde** `championRevealGuardProvider`, levée par `initializeCombat`, baissée
   par la séquence Flame à chaque sortie, lue par le point unique `canPlayerAct` ; la séquence
   `ChampionRevealEffect` — la roulette, l'échange, la croissance ×1,15, la marque dorée (anneau, 👑,
   aura), les valeurs d'escorte. Revue par tâche aux tâches 2, 3, 7 et 8 ; deux revues d'ensemble et
   leurs corrections. **2661 tests** (2568 à l'ouverture, 2615 après la partie 1), `dart analyze`
   propre, **23 ennemis** (**vérifié le 2026-12-08**, sur la branche à `48a74855`) —
   [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), qui remplace ADR-028 (la difficulté
   dynamique), ADR-066, ADR-070, ADR-071 et ADR-072 et amende ADR-107, ADR-124, ADR-127 et ADR-129, et
   [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), qui complète ADR-134 et ADR-131.
   **Après la livraison, le playtest Paladin du 08/12** (mort à la 2ᵉ élite de l'acte 3) : la ligne d'une
   rune de statut compte la Puissance de statut (`8463d2f7`) ; **B225**, le Rat tient une place entière
   et ne vient plus en paire (`55b03eca`) — une demi-place payait moitié prix, donc deux fois la menace.
   **2664 tests** (**vérifié le 2026-12-08**, à `20bc446c`). **Le second playtest Paladin** (mort à la
   2ᵉ élite de l'acte 4, usure d'élite ≈ 39 %) : une musique déclarée mais absente ne se joue plus sur le
   web (`4e9b33f3`) ; **B226**, à l'élite les dégâts et la Puissance de frappe ne prennent que 0,8 de m,
   PV et stacks inchangés (`f9696115`). **2671 tests** (**vérifié le 2026-12-08**, à `497d23a5`). **Le
   troisième playtest Paladin** (mort au boss de l'acte 4, un Rat seul à 59 par coup ; à l'élite de
   l'acte 4, l'Araignée championne à 9 Poison par morsure, 81 des 90 PV perdus, usure ≈ 80 %) : **B227**,
   le Poison et le Feu d'un ennemi suivent √m, une famille amortie dont l'exposant (0,5) se lit dans
   `encounters.json` (`31ba09c8`). **2672 tests** (**vérifié le 2026-12-08**, à `3d534dcc`). **Le
   quatrième playtest Paladin** (actes 1 à 4, combats jugés longs et peu variés : aux actes 3 et 4, 8
   combats sur 10 n'opposent qu'un ennemi, qui prend tout le budget — le Rat boss de l'acte 4 à 159 PV) :
   **B228**, les PV d'un ennemi ne prennent que 0,7 du bonus de m, 1 + 0,7 × (m − 1), lu dans
   `encounters.json` (`8aafd482`). **2674 tests** (**vérifié le 2026-12-08**, à `609621b4`). La règle
   des places (tirage uniforme entre ⌈max/3⌉ et max, cause du combat à un seul ennemi) reste ouverte. Le boss reste
   une loterie jusqu'à la `0.7.0` (B208) : usure du boss 75 % puis 81 % aux actes 3 et 4.
2. **Le journal de run** (2026-12-05 → 2026-12-07, branche `feat/journal-de-run`, conception `e3d1f7cf`,
   plan `ecfc88e6`, code `2aa92848` → `ead19fa9`, rapport des trois runs `0bc58b3c` — **fusionné dans
   `main` le 2026-12-07 par la PR #76** (`932081df`), hors des vagues, sans tag ni note de version) —
   **l'instrument de la difficulté**, build de debug seulement : `RunJournalController` écoute les
   contrôleurs et écrit huit types d'événements dans un fichier `.jsonl` par run et dans la console ; à
   chaque fin d'acte, un point d'acte calculé une fois par le jeu juge sept critères contre
   `tool/run_journal/difficulty_targets.json`, lu dans l'événement `act_end` et dans l'onglet Journal du
   tiroir de debug. Ses mesures sur trois runs ont nourri le cadrage de la difficulté (B199 à B215) —
   [`_patterns/18-1`](../_patterns/18-1-journal-de-run.md) ; aucune ADR, ses motifs à
   [la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md).
3. **Bestiaire, vague 6 — le tier 3** (2026-12-05, branche `feat/v0.6.6-bestiaire-tier-3`, ouverture
   `061f935e` sur `main` à `439abf53` ; fichier de lot `17b59721` → `dfefadba`, arrêt levé `f9cd557a`,
   partie 1 `af633dcb` → `efb9e1cc`, tâches de la partie 2 `e949767b`, partie 2 `26cb9df0` → `67d664f7`,
   compte rendu `e63cbc0f` et `482f19e6`, note de version `198e97f1` — testée et validée par le
   propriétaire le 05/12 (11 sur 11), **fusionnée dans `main` le 05/12 par la PR #73 (`1ccc4791`),
   taguée `v0.6.6` — close, constatée le 05/12**) — **la rage et l'éveil.** **Les phases** (B185, B188, B189,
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
   ADR-124, ADR-129 et ADR-130. *Sa release `v0.6.6`, verte et publiée, et la CI de `main` verte sur
   `9d4fd554`, constatées le 07/12 à la porte d'entrée de la vague 7.*

> [!NOTE]
> **Rotations.** Toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La dernière, le 2026-12-08 à la livraison de la vague 7 :
> `2026-12-08-activeContext-livraison-vague-7.md` — le focus courant d'avant la vague 7, les livraisons
> des vagues 5 et 4 bis, la réserve de la vague 5 et la prochaine étape d'avant ; la précédente, le
> 2026-12-05, `2026-12-05-activeContext-livraison-vague-6.md` ; celle du 2026-12-04,
> `2026-12-04-activeContext-cloture-vague-5.md`, tient la liste des rotations du 2026-08-20 au 2026-12-04.

## Prochaine étape

**La clôture de la vague 7** (étape 3.8) : le cahier des tests manuels et la section « Pour le
propriétaire » du compte rendu, puis **le test du propriétaire**, la PR, la fusion et le tag, qu'il fait
lui-même. **La vague 8, le tier 4**, s'ouvre ensuite, quand ses sprites sont tous
livrés : elle ouvre le tier 4 et lui donne ses poids de part dans `encounters.json` ; le journal du
chantier (README §4) en tiendra l'avancement — ce fichier n'ouvre aucune vague. Le cadrage des boss
reste à tenir avant la vague 10. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
