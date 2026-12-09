<!-- last-sync: 2026-12-09 | commit: c29abad3 -->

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

**La vague 7, la difficulté, est livrée sur la branche `feat/v0.6.7-difficulte` en deux lots — vague 7
du chantier du bestiaire, en attente du test, de la PR, de la fusion et du tag du propriétaire.** Le
lot 1 (le 2026-12-08 ; [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md),
[ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md) ; livraison n° 2 ci-dessous ;
[compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md)) : trié
lourd, un seul [fichier de lot](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md)
en deux parties, un arrêt à la relecture sur neuf questions P (B216 à B224, Q2 renversée par le
propriétaire), un vérificateur, un tour (1/6/11/2) ; deux décisions absentes (S5, S20), filet non
déclenché ; puis quatre playtests (B225 à B228). **Le lot 2, la difficulté sans budget** (le
2026-12-09 ; [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), qui remplace ADR-134 pour son
moteur ; livraison n° 1 ci-dessous) : B229 à B233, tranchées au cadrage le 08/12 après le quatrième
playtest, un [fichier de lot](../../docs/chantier_bestiaire/spec/vague_7_difficulte_lot_2_moyen_spec.md)
moyen, relu par le propriétaire. Le cahier des tests manuels, la section « Pour le propriétaire » et le
lot 2 au compte rendu sont l'affaire de la clôture de la vague (3.8).

**La vague 6, le tier 3, est close** : fusionnée par la PR #73 (`1ccc4791`), taguée `v0.6.6`,
**constatée le 07/12 à la porte d'entrée de la vague 7** — CI de `main` verte sur `9d4fd554`, release
`v0.6.6` verte et publiée ([ADR-131](../_adr/ADR-131-les-phases-d-un-ennemi.md),
[ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)). **Le journal de run**,
l'instrument de mesure de la difficulté, est entré dans `main` le 07/12 par la PR #76 (`932081df`),
hors des vagues (livraison n° 3) ; la vague 7 l'a complété.

**Le programme a été révisé le 2026-11-23, après un audit** : le visuel et une couture de lieu,
puis le langage des intentions seul, puis les tiers 1 à 3, un par vague, puis une refonte de la
difficulté, les tiers 4 et 5 et les boss ; les lieux viennent après. Suivi en clair :
[`docs/suivi_vagues_chantier/bestiaire.md`](../../docs/suivi_vagues_chantier/bestiaire.md).
La ligne P-05 de `docs/ROADMAP.md` ne change pas : P-05 se ferme à la clôture du chantier, après la
vague 10 (arbitrage O3 de la spec de la vague 5) ; aucune ligne de la ROADMAP n'est la seule refonte
de la difficulté (B64 vit dans la fiche de la vague 7). **P-09 n'est pas clos mais préparé** : ses
phases existent (ADR-131), et le boss est un seul ennemi, à m × 2, jusqu'à `0.7.0` (B208).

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

- **Ce que la vague 7 laisse ouvert**, consigné dans [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md),
  [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md) et
  [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md) (Conséquences) et au
  [compte rendu](../../docs/superpowers/reports/2026-12-08-bestiaire-vague-7-compte-rendu.md) §2.2 et
  §2.3 : **toutes les valeurs de `encounters.json` sont de départ** (B215), au calibrage du propriétaire
  avec le journal — depuis le lot 2, **les invocations ne coûtent plus rien à leur invocateur** (un
  invoqué prend son m, aucun prix ne le paie), **l'élite des actes 1 et 2 est un champion seul**, à m
  3,75 puis 4,5, la menace d'un combat croît en fin de run comme le nombre d'ennemis × m (B229), un Feu ×
  m qui franchit une tranche de 3, l'unité d'XP (1 par point de récompense). Le boss seul à m(a) × 2 (3,6 à
  l'acte 5) **n'est pas un risque** : ses ratios sont provisoires, les ennemis de tier boss de la `0.7.0`
  les remplaceront. **Décisions absentes** — la composition vide sans repli (S5, A38), la vue d'escorte
  d'un `boss_` champion non traitée (S20) ; **gardés tels quels** — `xp_curve.json` lu sur une
  récompense plate si `encounters.json` est illisible (S16), la garde qui peut rester levée au démontage
  de l'écran jusqu'à l'ouverture suivante (S25), les imports croisés du contrôleur de combat et de la
  garde (S27) ; **visible et au cahier** — le glisser d'une carte refusé au tour ennemi, le sceau de fin
  de tour inactif après une victoire (S23, S24), le champion qui ne revient pas au milieu après une mort
  (B19) ; le libellé d'attaque de quatre traces d'élite du filet passé de « Dévastatrice » à « Lourde »,
  dérivé du seul nombre. `tool/run_journal/README.md` et la fiche de la vague nomment encore
  `maxTierAuthored`, parti du moteur.
- **Les réserves des vagues précédentes** — la vague 6 du bestiaire est sortie le 2026-12-09, au lot 2
  de la vague 7, dans `../_archive/2026-12-09-activeContext-lot-2-vague-7.md` ; la vague 5 le 2026-12-08,
  à la livraison de la vague 7, dans `../_archive/2026-12-08-activeContext-livraison-vague-7.md` ; la vague
  4 bis le 2026-12-04 dans `../_archive/2026-12-04-activeContext-cloture-vague-5.md` ; la vague 4 le
  même jour dans `../_archive/2026-12-04-activeContext-reserves.md` ; les vagues 3 et 3 bis, 1 et 2 du
  bestiaire, la vague 8 et les vagues 1 à 7 du chantier « Économie unifiée et catalogue » le 2026-12-02
  dans `../_archive/2026-12-02-activeContext-reserves.md`, qui renvoie aux rotations plus anciennes ;
  toutes restent dans leurs ADR (d'ADR-104 à ADR-132). **À reprendre avant le mobile** : le détail d'une
  signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables** : `test/widget/content_editor_screen_test.dart`, groupe des
  imports, a échoué une fois dans une suite complète pendant la vague 1 ;
  `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie
  partielle ») une fois pendant la partie 1 de la vague 7 ; `test/unit/map_generator_test.dart`
  (« quotas are balanced and respected ») une fois le 2026-11-30, vert trois fois seul puis dans la
  suite complète. À surveiller — la suite complète est verte le 2026-12-09 (2663 sur 2663, sur la
  branche de la vague 7 à `7b9d2cfb`).
- **⚠️ Les lots 1-2 de P-48 cassent toujours les sauvegardes antérieures à leurs ids de passifs en
  `snake_case`** (commit `7da5db2`) : la seule étape de `SaveMigrator` migre `attaque` →
  `attackPower`, pas l'id de passif.
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de
  `assets/data/patch_notes.json`, jamais ici.** Sur `main`, les trois porteurs de version portent
  celle de la vague 6 du bestiaire (fusion `1ccc4791`, tag `v0.6.6`) ; sur la branche de la vague 7, la
  note de la vague est écrite (`fcf9fd01`, deux termes corrigés en `48a74855`), complétée au lot 2
  (`7b9d2cfb`), `verify_version.sh` cohérent le 2026-12-09. Les versions des vagues font foi au fichier d'orchestration, §1, pour le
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
1. **Bestiaire, vague 7, lot 2 — la difficulté sans budget** (2026-12-08 → 2026-12-09, même branche ;
   décisions B229 à B233 au cadrage `d3355927`, fichier de lot `374f1f35`, relu par le propriétaire
   `3688f27a`, corrigé `18baf8f1` ; tâche 1 `2aa13aa4`, tâche 2 `615de457`, tâche 3 `526c8667` ; note de
   version complétée `7b9d2cfb` — **livré sur la branche `feat/v0.6.7-difficulte`, en attente du test,
   de la PR, de la fusion et du tag du propriétaire**) — **le m vient de l'acte.** Le budget, le prix de
   base, le partage, l'acte équivalent et le prix d'un effet sortent du moteur ; **le m de l'acte**
   (1, +0,2 par acte, la pente doublant à chaque ouverture de tier — 1,8 à l'acte 5, 31,8 à l'acte 25),
   × le nœud (1 / 1,5 / 2), × 2,5 pour le champion ; **les places suivent l'acte** (de 1 + ⌊(a − 1)/3⌋ à
   1 + ⌊(a − 1)/2⌋, l'élite comme le combat) ; **les tiers, leur fondu, leur âge et k se lisent à l'acte
   de tier du nœud** (+3 à l'élite et au boss) ; **l'XP et l'or sur une table de récompense par acte**,
   les valeurs de l'ancien budget, × son propre nœud, partagés au prorata du m ; la table d'XP prolongée
   sur elle, mêmes nombres ; la trace, le logger et l'onglet Journal écrivent m, récompense et places ;
   le filet réenregistre ses traces d'élite et de boss, les normales sans diff. Revue par tâche à la
   tâche 2. **2663 tests** (les tests du prix de base sortent avec lui), `dart analyze` propre,
   **23 ennemis** (**vérifié le 2026-12-09**, sur la branche à `7b9d2cfb`) —
   [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md), qui remplace ADR-134 pour son moteur et
   amende ADR-107, ADR-127, ADR-129, ADR-131 et ADR-132.
   **Après la livraison, les PV et la Puissance** (2026-12-09, cadrage §1.24) : **B234**, les PV de base
   des neuf ennemis du tier 1 à +50 % et le champion d'élite à ×2 au lieu de ×2,5 (`7d73ace2`) ;
   **B235**, `hpBonus.ratio` à 1, les PV suivent m entier, B228 remplacé (`3e01c868`) — ADR-136,
   Statut. **Le test Paladin du propriétaire, actes 1 à 7** (journaux `post_correction_2`) : les élites
   sont réglées (usure de 9 à 41 % selon l'acte, 3 à 4,7 tours, le héros tombé à 4 PV à l'acte 5 ; le
   Slime de braise champion fait 124 des 219 PV perdus en élite, dont 110 par le Feu), mais **les
   combats normaux n'usent rien** : tués en 1 à 2,5 tours, l'Armure absorbe tout dès l'acte 3 ; PV
   d'élite et dégâts du héros par tour montent tous deux ×5,6 de l'acte 1 à l'acte 7. Le propriétaire
   juge les combats normaux difficiles à évaluer par lui-même et ne chiffre aucun levier ; il retient
   un défaut de la Puissance : fixe, elle touche tout, statuts compris (une rune à 1 Feu en posait 16 à
   15 de Puissance). **B236**, la part de Puissance d'un effet devient une donnée, `mightRatio` dans
   [0, 1], 0 par défaut partout, sur les dégâts et les statuts, runes et évolutions comprises ; écrit à
   1 partout où la Puissance comptait, si bien que seules *Brûlant*, *Congelant* et *Surchargé* la
   perdent (`f1102ff6`) — ADR-111, Statut. **Restent ouverts** : la Puissance en pourcentage et un
   ratio par classe, à rouvrir avec la future mise à jour où le joueur choisira la stat qu'il monte
   aux récompenses (`docs/possible_upgrades/upgrade_ideas.md`) ; *Braise* garde la Puissance (écrite à
   1). Note de version complétée (`c29abad3`). **2667 tests**, `dart analyze` propre, **23 ennemis**
   (**vérifié le 2026-12-09**, à `c29abad3`).
2. **Bestiaire, vague 7 — la difficulté** (2026-12-07 → 2026-12-08, branche `feat/v0.6.7-difficulte`,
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
   des places (tirage uniforme entre ⌈max/3⌉ et max, cause du combat à un seul ennemi), restée ouverte,
   est refaite par le lot 2 (B230, livraison n° 1), qui remplace aussi le budget. Le boss reste
   une loterie jusqu'à la `0.7.0` (B208) : usure du boss 75 % puis 81 % aux actes 3 et 4.
3. **Le journal de run** (2026-12-05 → 2026-12-07, branche `feat/journal-de-run`, conception `e3d1f7cf`,
   plan `ecfc88e6`, code `2aa92848` → `ead19fa9`, rapport des trois runs `0bc58b3c` — **fusionné dans
   `main` le 2026-12-07 par la PR #76** (`932081df`), hors des vagues, sans tag ni note de version) —
   **l'instrument de la difficulté**, build de debug seulement : `RunJournalController` écoute les
   contrôleurs et écrit huit types d'événements dans un fichier `.jsonl` par run et dans la console ; à
   chaque fin d'acte, un point d'acte calculé une fois par le jeu juge sept critères contre
   `tool/run_journal/difficulty_targets.json`, lu dans l'événement `act_end` et dans l'onglet Journal du
   tiroir de debug. Ses mesures sur trois runs ont nourri le cadrage de la difficulté (B199 à B215) —
   [`_patterns/18-1`](../_patterns/18-1-journal-de-run.md) ; aucune ADR, ses motifs à
   [la spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md).

> [!NOTE]
> **Rotations.** Toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La dernière, le 2026-12-09 au lot 2 de la vague 7 :
> `2026-12-09-activeContext-lot-2-vague-7.md` — la livraison de la vague 6 et sa réserve ; la
> précédente, le 2026-12-08, `2026-12-08-activeContext-livraison-vague-7.md` — le focus courant d'avant
> la vague 7, les livraisons des vagues 5 et 4 bis, la réserve de la vague 5 et la prochaine étape
> d'avant ; celle du 2026-12-05, `2026-12-05-activeContext-livraison-vague-6.md` ; celle du 2026-12-04,
> `2026-12-04-activeContext-cloture-vague-5.md`, tient la liste des rotations du 2026-08-20 au 2026-12-04.

## Prochaine étape

**La clôture de la vague 7** (étape 3.8) : le lot 2 au compte rendu, le cahier des tests manuels et
la section « Pour le propriétaire », puis **le test du propriétaire**, la PR, la fusion et le tag,
qu'il fait lui-même. **Le calibrage** des valeurs de départ de `encounters.json` (B215) suit, au
journal de run. **La vague 8, le tier 4**, s'ouvre ensuite, quand ses sprites sont tous
livrés : son acte d'ouverture (16) est déjà en donnée, et un tier ne pèse plus que par ses ennemis ; le journal du
chantier (README §4) en tiendra l'avancement — ce fichier n'ouvre aucune vague. Le cadrage des boss
reste à tenir avant la vague 10. **P-07 doit lire
[ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher
aux animations.**
