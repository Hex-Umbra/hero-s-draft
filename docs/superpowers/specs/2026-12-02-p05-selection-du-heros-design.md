# P-05 vague 4 bis — la sélection du héros : un seul écran pour la classe, le passif et le deck — Conception

Date : 2026-12-02
Statut : **Conception** — seconde partie de la vague 4 du chantier du bestiaire (`0.6.4`), branche `feat/v0.6.4-bestiaire-tier-1`

Chantier ROADMAP : **P-05** « Bestiaire », qui accueille cet écran sans qu'il en soit (B146). Les décisions font foi dans le
[cadrage du bestiaire](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1.14 (B146 à B153) ; la fiche
de la vague est [`docs/chantier_bestiaire/vague_4bis_selection_du_heros.md`](../../chantier_bestiaire/vague_4bis_selection_du_heros.md) ;
**la disposition fait foi dans l'[écran retenu](../../presentations/2026-12-01_vague_4bis_selection/retenue.html)**, une scène
dessinée à 1920 × 1080 dont les mesures se lisent en pixels ; la méthode est celle du
[fichier d'orchestration](../../possible_upgrades/01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md), §3 à §6.

> **Ce que le lot livre, en une phrase.** `HeroSelectionScreen` remplace `ClassSelectionScreen` et
> `StarterDeckDraftScreen` : trois colonnes — la liste des classes, la fiche de la classe choisie (le héros en pied, ses
> statistiques en petites cartes, ses passifs en cartes côte à côte, ses signatures en tableau), le deck composé sur
> place — tenues par un état pur, `HeroSelection`, que porte un `Notifier` ; chaque passif gagne une icône et l'unité de sa
> valeur avec la Maîtrise, en donnée ; les deux écrans remplacés et ce qu'eux seuls lisaient partent.

Toute référence `fichier:ligne` de ce document a été lue le 2026-12-02 sur la branche à `fdc23a3b`. La suite compte
**2284 tests** (`flutter test`, mesuré le 02/12 sur cette branche), à re-mesurer au début du plan.

**Les onze points de la fiche** (« La spec doit fixer »), et ce que le prompt y ajoute :

| # | Point | Où |
|:---:|:---|:---|
| 1 | La disposition en 1080p ; sa règle sur les autres fenêtres | §4 |
| 2 | Au doigt et sur écran étroit | §5 (P1) |
| 3 | L'état de l'écran, et sa place | §6 |
| 4 | Le deck quand on change de classe | §6.3 (P2) |
| 5 | L'icône d'un passif | §7.1 (P3) |
| 6 | La pastille « quand » | §8.1 (P4) |
| 7 | La valeur avec la Maîtrise | §7.2, §8.2 |
| 8 | Le tableau des signatures | §9 |
| 9 | Le deck | §10 |
| 10 | La navigation, ce qui part, ce qui reste | §11 |
| 11 | Les tests | §15 |
| + | Les textes joueur neufs, la sauvegarde, la documentation | §12, §14, §16 |

---

## 1. Décisions

### 1.1. Les décisions acquises que le lot livre

| # | Ce que le lot en livre | Où |
|:---|:---|:---|
| **B146** (amende B45) | La seconde partie de la vague 4, sous `0.6.4`, sur la même branche, en cycle complet : cette spec, un plan, un compte rendu | §16 |
| **B147** | Un seul écran pour le héros, son passif et son deck ; trois colonnes ; une liste qui accueille les classes à venir sans réorganiser l'écran | §4, §6, A3 |
| **B148** (complète B115) | Le héros de la fiche est `combatSprite`, en pied, sur le tiers gauche ; dessous son nom, son orientation, la phrase de la Puissance ; les médaillons de la liste tirés du même sprite ; `classCard` quitte cet écran, ses autres lecteurs ne changent pas | §4.2, A17, P5 |
| **B149** | Les statistiques en petites cartes, en colonnes ; le même choix qu'aujourd'hui : PV et Mana toujours, les autres quand elles ne sont pas nulles | §4.2, A21 |
| **B150** | Les passifs en cartes côte à côte, toutes visibles ; pastille « quand », icône, nom, description, valeur avec la Maîtrise (« 2 → 3 Armure »), nombre de cartes du lot ; le coché levé, à la couleur de la classe ; le premier coché d'abord ; la fiche ne montre pas les cartes d'un lot | §7, §8 |
| **B151** | Les signatures en tableau, juste sous les passifs : signature (icône et nom), coût, recharge, effet | §9 |
| **B152** | Le deck dans la colonne de droite : cinq emplacements, le lot du passif coché, les neutres, le bouton ; cinq cartes, deux du lot, trois neutres ; changer de passif fait partir les cartes de l'ancien lot | §6, §10 |
| **B153** | Le tutoriel garde ses écrans : la vague ne touche pas son code | §11.3, A15 |

Lues et tenues sans être changées : **B45** sous sa forme en vigueur (un tier par vague, amendée par B99 et B146) ;
**B115** (les trois héros sont des sprites neufs, produits par la recette des ennemis) — B148 les met sur cet écran ;
**B105** — « La créature est à ×1 en 1080p ; sur les autres écrans, elle suit la hauteur de l'écran, lissée : ×1,33 en
1440p, ×2 en 4K, net » — et **B85** — « sous le plus petit écran qui tient le palier ×2, le plateau garde la mise en page
du palier ×2, réduit en continu jusqu'à tenir et lissé : la netteté n'y est pas recherchée » — : la fiche étend leur règle
au portrait « quand c'est possible », ce qui ouvre P5.

### 1.2. Les arbitrages

Classe T sauf mention, passés par l'arbre de l'orchestration §5 (le cadrage et B1 à B153 y tiennent lieu du brainstorm et
de D1 à D76 ; les filtres 2 et 3 sont sans objet, aucune décision du cadrage ne les porte ici). **« Visible »** marque ce
que le joueur lira, que la fiche confie à la spec ou que l'écran d'aujourd'hui montre déjà et que la spec reprend en le
citant : le propriétaire le lit au test.

**A1 — L'écran est une scène de référence de 1920 × 1024 sous l'en-tête, mise à l'échelle d'un seul facteur
`k = min(L / 1920, H / 1024)`, centrée** *(visible ; filtre 1 : « la maquette retenue fait foi pour la disposition », §1.14 ;
puis 8)*. `L × H` est la taille logique du corps, sous `PageHeader`, dont la hauteur est celle de la barre de la maquette :
`kToolbarHeight`, 56 (`page_header.dart:64`). Les mesures de §4 sont donc celles de la maquette, moins 56 en ordonnée, et
valent sur toute fenêtre de même proportion ; une fenêtre plus large que 16:9 garde des bandes de fond à gauche et à droite,
une plus haute en haut et en bas. C'est la règle du combat, où tout suit la hauteur de l'écran (`board_unit.dart:48-65`). Des
colonnes à largeur fixe en pixels logiques ne tiendraient pas en dessous de 1920 de large : 250 + 910 + 664 et leurs
marges remplissent la scène.

**A2 — Le seuil des trois colonnes est une fonction pure de `k` (§3), testée ; sa valeur est visible, et c'est P1 qui la
fixe : `k ≥ 0,6` (provisoire)** *(filtre 5 pour la forme ; la valeur, classe P — arbitrage O2 de l'orchestrateur)*. Le seuil
décide de la lisibilité des faces de carte, que la scène réduit avec elle (§1.3, P1). La fonction ne prend que `k` : la
largeur et la hauteur y entrent déjà.

**A3 — Les mesures que la maquette ne donne pas suivent son contenu, jamais en débordant** *(filtre 1 : B147, « la liste
accueille les classes à venir sans que l'écran se réorganise », et B150, « toutes visibles sans rien ouvrir » ; puis 7)*.
Les cartes de passif prennent toutes la hauteur de la plus haute, au moins 400 ; au-delà de trois passifs, elles passent
à la ligne par trois, sans rétrécir. La zone de droite de la fiche défile verticalement si son contenu dépasse ses 944 de
haut. La liste des classes défile au-delà de sa hauteur — dix classes y tiennent. Dans la colonne du deck, les cinq
emplacements et le bouton restent en place ; la zone du lot et des neutres, entre eux, défile si un lot de plus de six
cartes ou plus de douze neutres la font déborder. Une classe aux statistiques plus nombreuses partage la même largeur,
une colonne par statistique (deux à cinq).

**A4 — L'état de l'écran est une valeur pure, `HeroSelection`, que porte un `Notifier` à durée de vie liée à l'écran,
`heroSelectionProvider` ; lancer la run est une méthode de ce contrôleur** *(filtre 5 : `CLAUDE.md`, « all shared/business
state lives in Riverpod Notifiers — never in UI widgets »)*. Ce que l'écran retient — la classe, le passif, les cartes
prises — décide de la run qui démarre et applique les quotas du deck de départ : c'est un état métier. La valeur pure vit
avec la règle qu'elle applique (`lib/game/systems/hero_selection.dart`, à côté de `starter_draft.dart`) ; le contrôleur
(`lib/game/controllers/hero_selection_controller.dart`) la construit depuis le registre, la fait avancer, et lance la run
par les trois appels d'aujourd'hui (`starter_deck_draft_screen.dart:97-105`), testés au niveau du contrôleur (ADR-113).
Le fournisseur est `NotifierProvider.autoDispose`, sur un contrôleur qui étend `AutoDisposeNotifier<HeroSelection>`
(riverpod 2.6.1, `pubspec.lock`) : l'état meurt avec l'écran, si bien qu'un retour à l'accueil puis une
nouvelle partie repartent de la première classe, comme aujourd'hui. **C'est le premier `autoDispose` du dépôt** (§16, la
fiche `_patterns/06-00`).

**A5 — Les transitions de l'état** *(filtre 1 : B152 ; puis 8)*. Une carte se reconnaît à son `id`. Recocher le passif
coché, ou rechoisir la classe choisie, ne change rien. Quand le quota des neutres baisse — d'une classe sans passif, où il
vaut 5, vers une classe à lot, où il vaut 3 —, les neutres prises restent dans l'ordre où elles ont été prises, jusqu'au
quota ; les suivantes partent. Une classe sans passif disponible (`availablePassivesFor` vide) n'a ni carte de passif ni
lot, et son deck se fait de cinq neutres, comme aujourd'hui (`starter_draft.dart:34-36` ; la section du lot absente,
`starter_deck_draft_screen.dart:146`) ; aucune classe livrée
n'est dans ce cas.

**A6 — La valeur avec la Maîtrise se calcule sur le passif, par sa propre règle** *(filtre 5 : un seul calcul, celui que
le combat applique)*. `PassiveData.masteryValues(int points)` rend `({int base, int mastered})`, ou `null` sans bloc
`mastery` : `base` est le paramètre que `mastery.field` désigne (`value`, `duration` ou `threshold`), `mastered` le même
paramètre de `withMastery(points)` — plancher compris (`passive_data.dart:157-174`, `:193-199`). `points` est la Maîtrise de
départ de la classe, `HeroData.mastery`. Régénération d'Armure du Paladin : 2 → 3 ; Flux de Mana à 1 point : 3 → 2, et à 5
points encore 2, son plancher.

**A7 — L'unité de cette valeur est une donnée du passif : `mastery.unit_fr` et `mastery.unit_en`, exigées avec le bloc
`mastery`** *(filtres 4, le mécanisme en donnée, puis 6)*. Le paramètre ne dit pas son unité : `value` est de l'Armure chez
l'un, de la Puissance chez l'autre. Les textes des neuf passifs sont en §7.2 ; ceux du Paladin sont ceux de la maquette
(« Armure », « Puissance », « PV / tranche »). Les six autres ne se lisent sur aucun écran livré, le Berserker et le Mage
partant à 0 de Maîtrise (A8), mais un passif pris par une classe à Maîtrise de départ les montrerait.

**A8 — À Maîtrise de départ nulle, la carte de passif garde la ligne d'aujourd'hui, « Maîtrise 0 au départ : {effet} »
(provisoire)** *(classe P : **P8**, §1.3 ; la valeur appliquée reprend l'écran d'aujourd'hui, `class_passive_list.dart:252-270`,
clé `passiveMasteryAtStart`, `app_fr.arb:41`)*. « 2 → 2 » ne dirait rien ; la phrase par point dit ce que la Maîtrise gagnée
en cours de partie (*Affinité*) apportera, ce pour quoi elle a été écrite. La règle appliquée : la flèche quand
`base ≠ mastered`, sinon la ligne d'aujourd'hui quand `describeMastery(from: 0, to: 1)` n'est pas `null`, sinon rien (§8.2).

**A9 — La pastille « quand » lit des libellés neufs, `passiveTrigger*`, un par valeur de `RelicTrigger` ; les libellés
`relicTrigger*` ne sont pas repris** *(filtre 1, la condition de la fiche : la reprise seulement si elle ne change aucun
texte que le joueur lit déjà ; puis 6)*. Repris tels quels, ils diraient « Fin Tour » et « Début Tour » là où la maquette
écrit « Fin du tour » et « Début du tour » ; les aligner sur la maquette changerait le texte des reliques, que le joueur lit
dans trois écrans. Quatre déclencheurs n'ont d'ailleurs pas de clé : leurs libellés de relique sont écrits en dur, trois
fois (`relics_dialog.dart:189-204`, `card_dictionary_screen.dart:332-346`, `relic_carousel_card.dart:49-63`), et « Dégâts
Subis » dirait faux pour *Ferveur*, que `onDamageTaken` ne déclenche que si l'Armure a absorbé (`run_controller.dart:483-491`).
Une fonction pure, `passiveTriggerLabel(l10n, trigger)`, au `switch` exhaustif, porte les onze ; les textes sont en §12
(tous **P4**, provisoires — ceux de la maquette compris, qu'elle range parmi ce qui reste à décider, `retenue.html:147`).

**A10 — L'icône d'un passif est une donnée : un champ `icon`, exigé, qui nomme une icône de `effectIcons`** *(filtres 4,
puis 6)*. C'est la forme de `evolutions[].icon` et des sortes d'`effect_icons.json` : un nom, traduit par la table
`effectIcons` (`effect_style.dart:9-28`), que le test d'intégrité garde (`referential_integrity_test.dart:140-160`). L'icône
« tirée de l'effet » n'existe pas : `effectType` (`gain_armor`, `fervor`, `blessing`…) n'est pas une sorte d'effet de la
table, et la première entrée de `feeds` vaut `armor` pour les trois passifs du Paladin — trois icônes identiques. Le champ
entre dans `PassiveData`, ses neuf fichiers, le descripteur de l'éditeur et les tests (§7, §13, §15). Les icônes elles-mêmes
sont **P3**.

**A11 — L'icône de la pastille « quand » se lit dans une table du code, par déclencheur, à côté de son libellé** *(filtre 5 :
les déclencheurs sont une énumération du code, non une donnée)*. Trois viennent de la maquette ; les autres sont **P3**.

**A12 — Le tableau des signatures lit ce que le jeu montre déjà d'elles** *(visible ; filtres 6, puis 8 ; la source de
l'icône est **P10**, §1.3)*. L'icône et sa couleur (provisoire) sont celles de la sorte du premier effet de la signature,
`EffectKind.of(effects.first)` (`signature_instance.dart:205`) — `status:might` pour Posture de Rage, qui commence par un
`apply_status` —, lue dans `effect_icons.json` par `effectVisualsOf` (`effect_style.dart:106-115`) : l'icône même du médaillon
de combat (`heros_draft_game.dart:1180-1185`), que le joueur retrouvera en partie. Le coût est
`cost`, écrit même à 0 (Surtension de Mana), comme la tuile d'aujourd'hui (« Coût : 0 Mana », `app_fr.arb:271`) ; la
recharge, `cooldown` tours (`signatureTurnsLeft`, `app_fr.arb:276`) ; l'effet, `getDescription(locale)`, la phrase de la
tuile d'aujourd'hui. Rien au survol (T) : le tableau dit tout, et la tuile d'aujourd'hui n'avait rien.

**A13 — Le deck reprend ce que l'écran de constitution fait aujourd'hui, à la place que la maquette lui donne** *(visible ;
filtre 1 : B152 ; puis 6)*. Les emplacements : d'abord ceux du lot, autant que son quota, puis ceux des neutres, chaque
groupe dans l'ordre de son offre (`StarterDraft`, `CardData.compareByDisplayOrder`) — c'est l'ordre de la maquette
(`deckSlots`, `retenue.html:191-193`). L'infobulle d'une carte est celle de `UiCard` (`ui_card.dart:120-168`) ; une carte
prise garde l'aspect et la pastille cochée d'aujourd'hui (`starter_deck_draft_screen.dart:252-282`), une carte de groupe
plein s'estompe à 0,4 (`:241-249`) ; prendre une carte d'un groupe plein affiche l'avertissement d'aujourd'hui
(`draftDeckSnackbarMaxLot`, `draftDeckSnackbarMaxNeutral`, `:76-81`) et joue `draftCardPick` à chaque geste (`:68`). Le
bouton est éteint tant que le deck n'est pas complet (`:124` ; `.btn.dis` de la maquette) ; il lance la run par les mêmes
appels (A4) puis `pushAndRemoveUntil` vers la carte (`:108-111`).

**A14 — Ce qui part et ce qui reste se mesure par `grep`, et la liste de §11.2 est exacte** *(filtre 5 : « no dead code »,
`CLAUDE.md` ; filtre 1 : B153 pour ce que le tutoriel lit)*.

**A15 — `ClassPassiveList` ne change pas, son paramètre `isMobile` compris** *(filtre 1 : B153)*. Après le retrait, son
seul lecteur est le tutoriel, qui passe toujours `isMobile: true` (`tutorial_class_choice_widget.dart:157`). La branche
`false` n'a plus d'appelant, mais le widget est lu et son paramètre fait partie de ce que le tutoriel lit : le supprimer
toucherait le code du tutoriel, que B153 exclut. Le compte rendu le porte à la file, avec les commentaires du tutoriel qui
nomment les écrans retirés et le reste de sa reprise (A20, §11.3).

**A16 — `SignatureTile` perd son paramètre `detailed` et sa version compacte** *(filtre 5)*. La version compacte était
celle de la sélection de classe (`signature_tile.dart:10-11`) ; le dictionnaire, son autre lecteur, passe `detailed: true`
(`card_dictionary_screen.dart:236-240`). La tuile devient sa version détaillée, sans paramètre.

**A17 — Le médaillon d'une classe est un cadrage de son sprite de combat, au cadrage de la maquette, lissé** *(visible ;
filtres 1 : B148 et B105/B85, puis 6)*. Le sprite y est mis à 220 % de la largeur du médaillon, centré en largeur, calé à
4 % du haut (`medal2`, `retenue.html:215`), sur un fond radial à la couleur de la classe. L'échelle y est sous 1 : 132 px
de large pour un sprite de 238, soit 0,55 ; B85 la veut lissée, **là où la maquette dessine sans lissage**
(`.frame .medal{image-rendering:pixelated}`, `retenue.html:121`) — l'écart est voulu : sous 1, l'échantillonnage sans lissage
supprime des pixels du sprite. `ClassAvatar`, qui lit l'illustration, reste à la fiche des stats (`stats_dialog.dart:68`).

**A18 — L'en-tête et le fond sont ceux des écrans du jeu** *(filtre 5 : l'unification de `_patterns/05-11`)*.
`ScreenScaffold` en fond sombre et `PageHeader` à bouton retour, comme l'écran d'aujourd'hui (`class_selection_screen.dart:76-94`) ;
son titre est la barre de la maquette (« CHOISISSEZ VOTRE HÉROS », `PageHeader` met en capitales, `page_header.dart:36`) ;
le bouton du dictionnaire des cartes y reste, à droite (`menu_book`, comme la maquette et `:81-91`), avec son infobulle
`l10n.cardDictionary` (`:83`).

**A19 — Le nombre de cartes d'un lot se lit par le prédicat du deck de départ** *(filtre 5 : un seul prédicat par
question)* : `StarterDraft.of(registry.cards, passive.id).lot.length`, c'est-à-dire `CardData.isOfferable`. 6, 5, 5 pour le
Paladin (les dossiers `cards/<passif>/` en portent 6, 5, 5). Le calcul vit dans `HeroSelection` (`lotCount(passive)`),
code pur, non dans un widget (§3).

**A20 — Les commentaires qui nomment un écran retiré ou deviennent faux sont réécrits hors de `lib/tutorial/`, et le
message de diagnostic de `turn_phase_manager.dart:39-42` aussi ; la vague ne touche aucun fichier de `lib/tutorial/`,
commentaires compris** *(filtre 5 ; pour le tutoriel, filtre 1 : B153 — arbitrage O1 de l'orchestrateur)*. Les
commentaires du tutoriel qui nomment les écrans retirés restent tels quels ; le compte rendu les porte à la file avec
`isMobile` (A15). La liste est en §11.3.

**A21 — Les cartes de statistiques reprennent les icônes, l'ordre et la règle d'aujourd'hui ; leurs noms sont neufs**
*(visible ; filtre 1 : B149)*. PV max, Mana, puis Maîtrise, Critique et Chance quand elles ne sont pas nulles, avec les
icônes d'aujourd'hui (`class_selection_screen.dart:392-436`) — la liste des statistiques montrées se calcule en code pur,
`heroStats(HeroData)` dans `hero_selection.dart` (§3), l'interface n'y ajoute que l'icône ; le Critique s'écrit « 10 % » par `intentPercent`
(`app_fr.arb:238`) ; les noms sont ceux de la maquette (« PV MAX », « MANA », « MAÎTRISE », « CRITIQUE »), « Chance » pour
la cinquième, qu'aucune classe livrée ne montre.

**A22 — Sous le nom, le bloc de la Puissance garde la règle de stat de la classe (provisoire)** *(classe P : **P9**, §1.3 ;
la valeur appliquée reprend l'écran d'aujourd'hui, `class_selection_screen.dart:620-667`)*. B148 nomme « la phrase de la
Puissance » ; aujourd'hui, le même bloc porte la phrase (`mightTargets.sentence`) puis, pour le Berserker, sa règle de stat
(`StatRule.describe`). La maquette ne dessine que le Paladin, qui n'en a pas ; le bloc est repris entier. L'orientation est `HeroData.getDescription` (« Orienté
Survie », `classes/paladin/class.json`).

**A23 — Un plan, sans parties** *(filtre 7)*. Un écran, une donnée de deux champs, un retrait : aucune partie ne laisserait
un état jouable que la suivante prolongerait mieux qu'un plan ordonné (§16, les tâches à risque).

### 1.3. Les questions laissées ouvertes

**Classe P — dix, chacune appliquée à titre provisoire, marquée « (provisoire) » là où elle s'écrit.** Le propriétaire les
tranche sur maquettes (orchestration §6) ; la spec se termine et se vérifie autour d'elles.

- **P1 — L'écran sur fenêtre étroite, petite, et au doigt** (point 2 ; le seuil des trois colonnes y entre, arbitrage O2).
  *Le seuil.* Les cartes du deck sont des `UiCard` posées dans la scène : elles rétrécissent avec elle. La fenêtre Windows
  **s'ouvre maximisée** (`win32_window.cpp:153`, `SW_SHOWMAXIMIZED` ; B86) : sur un 1080p à 100 %, corps ≈ 1920 × 953,
  `k ≈ 0,93` ; à 125 %, corps ≈ 1536 × 737, `k ≈ 0,72` ; à 150 %, `k ≈ 0,58`. La fenêtre de `Size(1280, 720)`
  (`windows/runner/main.cpp:29`) n'apparaît que si le joueur la restaure : c'est une taille extérieure, zone cliente
  ≈ 1264 × 681, corps ≈ 1264 × 625, `k ≈ 0,61`. Une face de carte porte le titre (9 px de scène, `ui_card.dart:217`), le
  libellé de type (6, `:286`), le badge d'épuisement (6, `:249`), et ses effets — une icône de 19 et une valeur de 12 en
  gras (`card_compact_description.dart:77`, `:88-100`) ; la description en texte, à 7 (`:37`), n'est que la branche d'une
  carte sans effet (`:30`), qu'aucune des 58 cartes livrées ne prend. En pixels physiques (`taille × k × dpr`) :

  | Fenêtre | Titre | Type, badge | Valeur d'un effet |
  |:---|:---:|:---:|:---:|
  | Maximisée, 1080p à 100 % | ≈ 8,4 | ≈ 5,6 | ≈ 11,2 |
  | Maximisée, 1080p à 125 % | ≈ 8,1 | ≈ 5,4 | ≈ 10,8 |
  | Restaurée, au rapport 1 | ≈ 5,5 | ≈ 3,7 | ≈ 7,3 |
  | Maximisée, 2880 × 1800 au rapport 2 | ≈ 13,5 | ≈ 9 | ≈ 18 |

  Dans la fenêtre restaurée, le titre et le type deviennent petits, les valeurs des effets restent lisibles, et l'infobulle,
  qui s'ouvre hors de la scène, porte le texte entier. Options du seuil, et ce qu'elles donnent : (i) `k ≥ 0,6` — au
  lancement, le 1080p maximisé à 100 % et à 125 % en trois colonnes, à 150 % en disposition étroite ; restaurée, la fenêtre
  reste en trois colonnes ; (ii) `k ≥ 0,75` — au lancement, le 1080p maximisé à 100 % en trois colonnes, à 125 % et à 150 %
  en disposition étroite ; restaurée, la fenêtre passe en disposition étroite ; 2880 × 1800 à 200 % (`k ≈ 0,75`) reste à la
  limite ; (iii) le seuil (i) et un
  agrandissement propre des cartes du deck dans la scène, au prix des mesures de la colonne (§4.2). Le 1080p maximisé à
  150 % passe en disposition étroite avec chacune. *La disposition étroite.* (a) les trois
  colonnes s'empilent en une seule page qui défile — la liste en bandeau horizontal, la fiche, le deck —, le bouton d'entrée
  et son compteur fixés en bas ; (b) une colonne à la fois, en trois étapes « Héros · Passif · Deck » avec un bouton
  « Suivant » ; (c) deux colonnes, fiche et deck, la liste en bandeau, puis l'empilement. *Le doigt*, partout : taper coche,
  prend, rend ; l'appui long ouvre l'infobulle d'une carte (le geste par défaut de `Tooltip` au toucher, celui d'aujourd'hui).
  **Recommandation : seuil (i) et disposition (a)** : sur un 1080p à 100 % et à 125 %, les réglages les plus courants,
  l'écran s'ouvre maximisé dans la disposition de la maquette, ses faces de carte lisibles (≈ 8,4 et ≈ 8,1 px physiques de
  titre, ≈ 11 de valeur) ; la fenêtre restaurée la garde aussi, son titre petit mais ses valeurs lisibles, et l'infobulle y
  porte le texte d'une carte ; une seule
  disposition de repli ne cache rien. Appliquée en A2, §4.1 et §5.
- **P2 — Le deck quand on change de classe** (point 4). Options : (a) la règle de B152 — la nouvelle classe a son premier
  passif coché, les cartes de l'ancien lot partent, les neutres prises restent ; (b) tout le deck part ; (c) chaque classe
  garde en mémoire son passif et ses cartes. **Recommandation : (a)**, celle de la fiche : une seule règle pour deux gestes,
  et les neutres sont les mêmes pour toutes les classes. Appliquée en §6.3.
- **P3 — Les icônes des passifs et des pastilles « quand »** (point 5 ; A10, A11). Options : (a) la table de §7.1 et celle
  de §8.1 — les trois icônes de passif et les trois de pastille de la maquette, et une proposition pour chacune des autres,
  toutes dans le jeu `Icons.*_rounded` que le dépôt emploie déjà ; (b) les mêmes, avec la seconde proposition que §7.1 donne
  à chaque passif proposé et que §8.1 donne aux pastilles hors « carte jouée » (`onEnemyKilled`, `startOfCombat`,
  `startOfRun`) ; (c) pour les pastilles « carte jouée », une icône distincte par déclencheur (les secondes propositions de
  §8.1 pour ces cinq), au lieu de la carte commune. (b) et (c) se combinent. **Recommandation : (a)**. À montrer au propriétaire avant le test.
- **P4 — Les onze libellés des pastilles « quand »** (point 6). La maquette en donne trois (« Début du tour », « Fin du
  tour », « Quand votre Armure encaisse ») mais les range parmi ce qui reste à décider (`retenue.html:147`) ; quatre
  déclencheurs portés par un passif n'en ont pas : `onAttackPlayed`, `onSkillPlayed`, `onEnemyKilled`,
  `onDamagingCardPlayed` ; quatre autres ne sont portés par aucun passif. Options : (a) des phrases courtes, à la manière de
  la maquette (« Quand vous jouez une Attaque ») ; (b) les formes brèves des reliques (« Attaque Jouée ») ; (c) ne nommer
  que les sept que portent les passifs, les quatre autres retombant sur un libellé générique. **Recommandation : (a)**, les
  onze textes de §12, tous provisoires. Appliquée en §8.1.
- **P5 — La taille, la netteté et la place du héros en pied.** La maquette le dessine à 333 × 484, soit ×1,4 ; la fiche
  demande un nombre entier de pixels d'écran par pixel d'art quand c'est possible. *La taille et la netteté* — options : (a) le plus grand entier qui tient dans la
  zone du portrait, net ; (b) la taille de la maquette, lissée ; (c) la taille de la maquette, sans lissage, aux pixels
  inégaux ; (d) **la règle de B105 telle qu'elle est** : le sprite suit la scène, un pixel d'art par pixel de scène, soit
  `t = k × dpr` pixels physiques par pixel d'art ; net quand `t` est à 10 % près d'un entier `n ≥ 1`, comme `BoardUnit.of`
  (`board_unit.dart:43-65`), lissé sinon — ×1 net en 1080p (238 × 346 pour le Paladin), ×1,28 lissé en 1440p maximisée
  (×1,33 en plein écran du navigateur), ×2 net en 4K, ×1 net dans la fenêtre maximisée d'un 1080p à 100 % (`t ≈ 0,93`) et,
  à la limite, à 125 % (`t ≈ 0,90`), ×0,61 lissé dans la fenêtre restaurée. En disposition étroite, le portrait a sa propre
  règle (§5). **Recommandation : (d)** : la seule qui garde les proportions de l'écran sur toute fenêtre, comme le reste de
  la scène, et la règle du héros au combat. *La place* — options : (e) les pieds sur le centre de l'ombre (y 603 de la
  fiche), comme au combat ; (f) la place de la maquette, les pieds à ≈ 563 (`retenue.html:233-234`), 40 au-dessus du centre
  de l'ombre. **Recommandation : (e)** : le héros se tient sur son ombre, comme partout ailleurs dans le jeu. Appliquées en
  §4.2.
- **P6 — La musique de l'écran.** Aujourd'hui, le choix de la classe joue la musique du menu
  (`class_selection_screen.dart:67`), la constitution du deck celle de la carte (`starter_deck_draft_screen.dart:116`).
  Options : (a) celle du menu ; (b) celle de la carte. **Recommandation : (a)** : l'écran précède la partie, et la carte
  ouvre la musique de la carte en s'ouvrant. Appliquée en §11.1.
- **P7 — Le texte d'un emplacement vide du lot.** La maquette écrit « neutre » dans un emplacement vide des neutres et
  donne un style aux emplacements du lot, sans texte (ils y sont remplis). Options : (a) le nom du passif coché ; (b)
  « passif » ; (c) aucun texte, la bordure à la couleur de la classe seule. **Recommandation : (a)** : il dit d'où la carte
  doit venir. Appliquée en §10.
- **P8 — Ce que la carte de passif montre à Maîtrise de départ 0** (point 7 ; le Berserker et le Mage). Options : (a) la
  phrase d'aujourd'hui, « Maîtrise 0 au départ : +1 Puissance par tranche » ; (b) la valeur seule avec son unité, « 1
  Puissance / tranche » ; (c) les deux. **Recommandation : (a)** : elle dit ce qu'un point de Maîtrise gagné en partie
  apportera, et la description porte déjà la valeur. Appliquée en A8 et §8.2.
- **P9 — La règle de stat du Berserker sous la phrase de la Puissance.** Options : (a) la reprendre, comme aujourd'hui ;
  (b) la phrase seule, comme la maquette du Paladin. **Recommandation : (a)** : c'est ce qui distingue le Berserker, et elle
  ne se lit nulle part ailleurs avant la partie. Appliquée en A22 et §4.2.
- **P10 — L'icône d'une signature dans le tableau.** La maquette dessine une icône propre à chaque signature, colorée par
  le type de carte (`shield_with_heart`, `gavel`, `retenue.html:201`, `:229`). Options : (a) l'icône de la sorte du premier
  effet, à sa couleur, celle du médaillon de combat ; (b) une icône par signature, en donnée (un champ `icon` sur la
  signature), comme la maquette. **Recommandation : (a)** : le joueur retrouve en combat l'icône qu'il a lue ici, et la
  vague ne s'élargit pas aux six fichiers de signature. Appliquée en A12 et §9.

**Aucune question de classe D.**

**Lectures tenues sans question**, que le compte rendu signalera :

- **Le tutoriel ne ressemble plus au jeu** (fiche, pièges) : ses étapes 02 et 03 gardent les cartes de classe et la grille
  d'aujourd'hui, et `ClassPassiveList` n'a plus que lui pour lecteur. B153 l'accepte ; le compte rendu porte à la file une
  reprise du tutoriel sur ce nouvel écran, `isMobile` de `ClassPassiveList` compris (A15), et les commentaires du tutoriel
  qui nomment encore les écrans retirés (A20, §11.3).
- **« Changer de classe »** remplace l'écran de combat par celui-ci (`death_overlay.dart:49-55`) : la pile garde l'accueil
  et la carte de la partie morte, comme aujourd'hui, si bien que le retour de l'en-tête y mène (§11.1). Rien ne change ici.

---

## 2. Périmètre et état mesuré

**Dans le lot** : l'écran `HeroSelectionScreen` et ses widgets ; l'état pur `HeroSelection` et son contrôleur ; la règle de
mise à l'échelle et du portrait ; `icon` et `mastery.unit_*` dans les passifs ; les libellés « quand » et la ligne de
Maîtrise ; le retrait des deux écrans et de ce qu'eux seuls lisaient ; l'éditeur de contenu pour les deux champs ; les
textes ; les tests.

| Hors du lot | Où |
|:---|:---|
| Le tutoriel, ses écrans 02 et 03, leur fidélité au jeu (B153) | La file du compte rendu |
| La règle du deck de départ (`StarterDraft` : cinq cartes, deux du lot, trois neutres) | Inchangée |
| La fiche du héros en combat | Inchangée |
| Le dictionnaire des cartes | Inchangé à l'écran ; une ligne retirée, l'argument `detailed: true` (A16) |
| Les passifs débloqués par la méta-progression | P-13 |
| « Il récompense » (les mots-clés de `feeds`, maquettes P2 et P4) | Non retenu |
| Le tier 1 (la première partie de la vague) | Testé et validé le 01/12 |
| Les libellés des déclencheurs de reliques, leurs trois copies en dur (A9) | Inchangés |
| L'écran de choix de cartes du boss (`BossCardDraftScreen`, `CardDraftLayout`) | Inchangé |

### 2.1. L'état mesuré

Les prémisses de la fiche, relevées le 02/12 à `b5bdc8cd`, re-mesurées à `fdc23a3b` :

| Prémisse de la fiche | Mesure | Où |
|:---|:---|:---|
| Trois entrées ouvrent l'écran : l'accueil (deux, dont la run de debug) et l'écran de mort | **Vrai** | `home_screen.dart:97-102`, `:136-138` ; `death_overlay.dart:49-55` |
| Le tutoriel partage `ClassPassiveList` et `StarterDraft` | **Vrai, et plus** : il lit aussi `UiCard.fromData` et trois clés ARB du deck (`draftDeckLotSection`, `draftDeckNeutralSection`, `draftDeckQuota`) | `tutorial_class_choice_widget.dart:144-164` ; `tutorial_starter_deck_widget.dart:29`, `:64`, `:73`, `:132`, `:157` |
| Les passifs portent sept déclencheurs | **Vrai** : `startOfTurn` (Rage, Bénédiction), `endOfTurn` (Régénération, Canalisation), `onDamageTaken`, `onAttackPlayed`, `onSkillPlayed`, `onEnemyKilled`, `onDamagingCardPlayed` ; l'énumération en compte onze | `assets/data/passives/*.json` ; `relic_data.dart:5-26` |
| `relicTrigger*` nomme déjà les déclencheurs | **En partie faux** : sept clés sur onze ; `onAttackPlayed`, `onSkillPlayed`, `onPowerPlayed`, `onDamageTaken` sont écrits en dur, en trois copies, et « Dégâts Subis » ne dit pas ce que fait `onDamageTaken` (l'Armure a absorbé) | `app_fr.arb:86-92` ; A9 |
| La Maîtrise de départ du Berserker et du Mage vaut 0 | **Vrai** : leur `class.json` n'a pas de `mastery` ; le Paladin a 1 | `classes/*/class.json` |
| Trois passifs par classe, deux à cinq statistiques | **Vrai** : Paladin 3 (PV, Mana, Maîtrise), Berserker 3 (PV, Mana, Critique), Mage 2 | `class_selection_screen.dart:392-436` |
| Un lot va jusqu'à six cartes, les neutres sont neuf | **Vrai** : lots de 5 et 6 ; neuf neutres, aucune de type `status` | `assets/data/cards/` |
| L'« orientation » de la classe | **Pas de champ de ce nom** : c'est `description_fr` / `_en` (« Orienté Survie ») | `classes/paladin/class.json` |
| Les icônes « nom Material, comme les maquettes » | **À préciser** : les maquettes emploient les noms de Material Symbols, dont certains n'existent pas dans `Icons` de Flutter (`swords`, `shield_with_heart`) ; le dépôt nomme ses icônes `*_rounded` dans `effectIcons` | `effect_style.dart:9-28` |
| La maquette dessine le héros au pixel net | **Faux** : 333 × 484 pour un sprite de 238 × 346, soit ×1,4 (P5) | `retenue.html:234` ; `classes/paladin/combat.png` |
| L'écran d'aujourd'hui porte inclinaison, halo, dépliage | **Vrai** ; ils partent avec lui | `class_selection_screen.dart:28-49`, `:289-367`, `:504-527` |

Et ce que la re-mesure ajoute :

| Sujet | Mesure | Où |
|:---|:---|:---|
| Aucun test d'écran sur les deux écrans retirés | Aucun fichier de `test/` ne les nomme ; `starter_draft_test.dart` reste | `grep -rn "ClassSelectionScreen\|StarterDeckDraftScreen" test` |
| `ClassIdentity.gradientOf` | Lu par le seul bouton « Sélectionner » d'aujourd'hui ; le bouton d'entrée le lira (§10) | `class_selection_screen.dart:832` |
| `MightTargets.sentence` | Lu par la seule sélection de classe ; la fiche le lira (A22) | `class_selection_screen.dart:640` |
| La table `effectIcons` | Un test exige que chaque nom serve, un autre que chaque nom livré y soit : les icônes de passif y entrent toutes deux | `referential_integrity_test.dart:140-160`, `:163-186` |
| La fixture de passif de l'éditeur | `fixturePassive` construit un passif sans `icon` : une fois `icon` exigé, les tests qui l'appellent lèvent | `test/unit/content_editor/fixtures.dart:57-72` ; `entity_validator_test.dart:249`, `:250`, `:565`, `:573`, `:795` |
| `CardDraftLayout.onBack` | Un seul appelant, l'écran du deck retiré ; le boss ne le passe pas | `card_draft_layout.dart:14-17`, `:29`, `:73`, `:77-92` ; `starter_deck_draft_screen.dart:136` ; `boss_card_draft_screen.dart:60-72` |
| L'éditeur | Listes exactes des clés du gabarit d'un passif et de ses `vocabularyKeys` | `entity_descriptor_test.dart:350-361`, `:490-491` |
| Les fichiers générés de `lib/l10n/` | Déjà modifiés dans l'arbre de travail au 02/12, hors du lot | `git status` |
| Numéro d'ADR | Le dernier est ADR-127 : le suivant est **ADR-128** | `.obsidian_vault/_adr/` |

---

## 3. Où vit chaque chose

| Élément | Couche | Fichier | Pourquoi |
|:---|:---|:---|:---|
| `HeroSelection` : la classe, le passif, l'offre, les cartes prises, les emplacements ; `lotCount(passive)` ; `heroStats(HeroData)`, les statistiques montrées et leurs valeurs | Calcul pur | `lib/game/systems/hero_selection.dart` *(nouveau)* | A4, A5, A19, A21 ; à côté de `StarterDraft`, qu'il applique |
| `heroSelectionProvider`, `HeroSelectionNotifier` | Contrôleur | `lib/game/controllers/hero_selection_controller.dart` *(nouveau)* | A4 |
| `k`, le seuil des trois colonnes, l'échelle du portrait | Calcul pur | `lib/game/systems/hero_selection_layout.dart` *(nouveau)* | A1, A2, P5 ; comme `board_unit.dart` |
| `passiveTriggerLabel`, la ligne de Maîtrise | Calcul pur | `lib/game/systems/passive_card_texts.dart` *(nouveau)* | A8, A9 ; comme `intent_texts.dart` |
| `icon`, `mastery.unitFr` / `unitEn`, `masteryValues` | Données | `lib/models/data/passive_data.dart` | A6, A7, A10 |
| Les neuf passifs | Données | `assets/data/passives/*.json` | §7 |
| Les icônes nouvelles de passif | UI | `lib/ui/widgets/effect_style.dart` (`effectIcons`) | A10 |
| L'écran | UI | `lib/ui/screens/hero_selection_screen.dart` *(nouveau)* | — |
| La liste, la fiche, la carte de passif, le tableau, la colonne du deck, le médaillon, la table des icônes de pastille | UI | `lib/ui/widgets/hero_selection/` *(nouveau dossier)* | §4, §8 à §10 |
| `SignatureTile` sans `detailed` | UI | `lib/ui/widgets/signature_tile.dart`, `card_dictionary_screen.dart` | A16 |
| Les trois entrées | UI | `home_screen.dart`, `death_overlay.dart` | §11.1 |
| Les textes | l10n | `lib/l10n/app_fr.arb`, `app_en.arb` | §12 |
| Le passif dans l'éditeur | Outil | `lib/services/content_editor/entity_descriptor.dart` | §13 |

**Aucun champ neuf** sur `RunState`, `DeckState` ni `HeroData`. Rien sous `assets/data/classes/` ni `assets/data/cards/`.

---

## 4. La disposition (point 1)

### 4.1. La règle sur les fenêtres

L'écran est `ScreenScaffold` + `PageHeader` (A18) ; son corps pose la scène de 1920 × 1024 dans un `FittedBox` de mode
`contain`, centré, au facteur `k = min(L / 1920, H / 1024)` (A1). Les trois colonnes valent tant que `k ≥ 0,6`
**(provisoire, P1)** (A2) ; en dessous, §5. La fenêtre Windows **s'ouvre maximisée** (`win32_window.cpp:153`,
`SW_SHOWMAXIMIZED` ; B86) : sa zone cliente perd la barre de titre et la barre des tâches, son corps encore l'en-tête. La
fenêtre de `Size(1280, 720)` (`windows/runner/main.cpp:29`), une taille extérieure, n'apparaît que si le joueur la restaure.
Aucun plein écran n'existe dans `lib/` : seul le navigateur en offre un (F11).

| Fenêtre | Corps (logique) | `k` | Disposition | Titre d'une carte du deck, px physiques (`9 × k × dpr`) | Le héros (P5) |
|:---|:---|:---:|:---|:---:|:---|
| **Au lancement, maximisée, 1080p à 100 %** | ≈ 1920 × 953 | ≈ 0,93 | Trois colonnes | ≈ 8,4 | ×1 net (`t ≈ 0,93`) |
| **Au lancement, maximisée, 1080p à 125 %** | ≈ 1536 × 737 | ≈ 0,72 | Trois colonnes | ≈ 8,1 | ×1 net, à la limite (`t ≈ 0,90`) |
| **Au lancement, maximisée, 1080p à 150 %** | ≈ 1280 × 593 (1080 − 72 − 34 physiques, moins l'en-tête) | ≈ 0,58 | **Étroite (§5)**, quelle que soit l'option de P1 | — | §5 |
| Maximisée, 1366 × 768 à 100 % | ≈ 1366 × 641 | ≈ 0,63 | Trois colonnes | ≈ 5,6 | ×0,63 lissé |
| Maximisée, 2560 × 1440 à 100 % | ≈ 2560 × 1313 | ≈ 1,28 | Trois colonnes | ≈ 11,5 | ×1,28 lissé |
| Maximisée, 3840 × 2160 à 100 % | ≈ 3840 × 2033 (2160 − 71, moins l'en-tête) | ≈ 1,99 | Trois colonnes | ≈ 17,9 | ×2 net |
| Maximisée, 2880 × 1800 à 200 % (1440 × 900 logique) | ≈ 1440 × 773 (1800 − 96 − 45 physiques, moins l'en-tête) | ≈ 0,75 | Trois colonnes, bandes en haut et en bas | ≈ 13,5 | ×1,5 lissé (`t ≈ 1,5`) |
| **La fenêtre restaurée**, 1280 × 720 extérieure, à 100 % | ≈ 1264 × 625 | ≈ 0,61 | Trois colonnes | ≈ 5,5 | ×0,61 lissé |
| Navigateur en plein écran (F11), 1920 × 1080 | 1920 × 1024 | 1 | Trois colonnes, mesures de §4.2 | 9 | ×1 net |
| Navigateur en plein écran, 2560 × 1080 (21:9) | 2560 × 1024 | 1 | Trois colonnes, bandes à gauche et à droite | 9 | ×1 net |
| Tout téléphone | — | < 0,6 | Étroite (§5) | — | §5 |

Les valeurs « ≈ » dépendent du cadre et de la barre des tâches de Windows (celles d'un 1080p à 100 % suivent la mesure de
la mise en scène, 1920 × 1009 de zone cliente, `2026-11-29-p05-mise-en-scene-design.md:594`) ; la fonction de §3 ne lit
que `k`.

### 4.2. Les mesures, en 1080p

Coordonnées dans la scène (origine sous l'en-tête : l'ordonnée de la maquette moins 56), sauf celles de l'intérieur de la
fiche — portrait, ellipse, nom, zone de droite —, relatives au coin haut gauche de la fiche, comme dans la maquette. Les
tailles de texte sont en px de scène ; les couleurs, celles de la maquette (`retenue.html:5-13`, `:37-135`).

**La liste des classes** (B147) — x 24, y 20, largeur 250 ; un élément par classe, dans l'ordre de `displayOrder`, écart
12. Un élément : marge 10 × 12, coins 14, bordure 2 ; le médaillon de 60 (A17), bordure 2 à la couleur de la classe, halo
12 ; à 12 de lui, le nom (19, graisse 500, couleur de la classe) et l'orientation (13, italique, blanc à 69 %). La classe
choisie : bordure à sa couleur, fond de sa couleur à 22 % ; les autres : bordure blanche à 12 %, fond noir à 40 %.
Défilement au-delà de la hauteur (A3). Taper un élément choisit la classe.

**La fiche** (B148 à B151) — x 298, y 20, 910 × 988 ; fond `#262A38`, bordure 2 et halo 22 à la couleur de la classe,
coins 16.

- *Le portrait*, tiers gauche (x 0 à 350 de la fiche) : un halo radial à la couleur de la classe ; l'ombre au sol, une
  ellipse de 260 × 26 en (46, 590) de la fiche ; **le sprite de combat** (`combatSprite`), ses pieds en x 175 et sur le
  centre de l'ellipse (y 603 de la fiche), posé sur son ombre comme au combat **(provisoire, P5 e)** ; la maquette pose
  l'image sans l'ancrer, ses pieds y tombent à ≈ 563 (96 + 334 × 484 / 346, `retenue.html:233-234`), 40 au-dessus du
  centre de l'ellipse (P5 f). Les pieds suivent la convention du combat, calculée depuis les seules dimensions de l'image,
  sans en décoder les pixels : l'abscisse `largeur ~/ 2` et la rangée `hauteur − spriteGroundMargin`, soit `hauteur − 12`
  (`spriteGroundMargin`, `sprite_metrics.dart:10` ; la même règle que `SpriteMetrics.fromRgba`, `:118-119`, que seul le
  combat construit, en lisant les pixels, `heros_draft_game.dart:703`) — (119, 334) pour le Paladin, une convention qui
  coïncide avec le bas opaque des trois héros. `sprite_metrics.dart` n'importe que `dart:typed_data` et `dart:ui` :
  l'interface peut lire sa constante. L'échelle suit P5 **(provisoire)**, la règle de B105 : un pixel d'art par pixel de
  scène, soit `t = k × dpr` pixels physiques par pixel d'art ; quand `t` est à 10 % près d'un entier `n ≥ 1`, l'échelle
  physique est `n` et le sprite se dessine sans lissage, sinon elle est `t`, lissée (`board_unit.dart:43-65`). Ce que cela
  donne au Paladin (238 × 346) : la colonne « Le héros » de §4.1 — ×1 net (238 × 346 px physiques) dans la fenêtre
  maximisée d'un 1080p à 100 %, et à la limite à 125 % ; ×1,28 lissé en 1440p maximisée (305 × 443) et ×1,33 en plein écran du navigateur (317 × 461) ; ×2 net en 4K
  (476 × 692) ; ×0,61 lissé dans la fenêtre restaurée (145 × 211) ; ×1,5 lissé sur 2880 × 1800 à 200 %. Net, la position
  se cale sur le pixel physique.
- *Sous le portrait*, x 24, y 640 de la fiche, largeur 310, écart 12 : le nom (42, graisse 500, couleur de la classe, ombre portée),
  l'orientation (16, italique) ; le bloc de la Puissance (12,5, `#FFB74D`, fond blanc à 5 %, coins 8, marge 7 × 10) :
  `mightTargets.sentence`, puis chaque `statRules[].describe`, en italique (A22, P9 **(provisoire)**).
- *La zone de droite*, x 350, y 22 de la fiche, 536 × 944, en colonne, écart 12, défilant si besoin (A3) :
  - **les statistiques** (B149, A21) : une carte par statistique, en colonnes égales, écart 12, hauteur 118, coins 12,
    bordure 1,5 blanche à 19 % ; l'icône (28, sa couleur), la valeur (26, gras), le nom (12, capitales, espacement 0,06 em) ;
  - **« Passifs — cochez-en un »** (13,5, graisse 500, couleur de la classe), 8 au-dessus ;
  - **les cartes de passif**, 12 au-dessus : §8 ;
  - **« Signatures »** (même style), 14 au-dessus, puis le tableau, 8 dessous : §9.

**La colonne du deck** (B152) — le panneau en x 1232, y 20, 664 × 988 (fond `#10121A` à 80 %, bordure 1,5 à la couleur de
la classe à 45 %, coins 16) ; son contenu en x 1258, y 38, largeur 612 : §10.

La somme verticale de la colonne, en 1080p, avec les vraies cartes (`UiCard`, proportion 70/110, `ui_card.dart:118-119`) :
en-tête ≈ 31 (la pastille du compteur), 20, emplacements 157, filet 35, en-tête 26, 18, une rangée de lot 148, 20, en-tête 26, 18, deux rangées de
neutres 148 + 16 + 148, 22, bouton 56 — le bas à y ≈ 927, ≈ 81 au-dessus du bord du panneau. Celle de la fiche : 118 + 12 +
26 + 12 + 412 + 14 + 26 + environ 110 de tableau — moins de 750 sur 944.

---

## 5. Au doigt et sur fenêtre étroite (point 2) — P1 (provisoire)

Sous le seuil d'A2 (`k < 0,6`, provisoire), une seule colonne qui défile, aux tailles en px logiques, sans facteur `k` :

1. **La liste** en bandeau horizontal défilant : médaillon de 48 et nom, la classe choisie encadrée.
2. **La fiche** : le portrait, dans une zone de 40 % de la largeur, et, à côté, le nom, l'orientation, le bloc de la
   Puissance. Le portrait y a sa propre règle **(provisoire, P1 et P5)**, faute de `k` : `s = min(1, zone / largeur du
   sprite)` pixels logiques par pixel d'art, `t = s × dpr` ; net à l'échelle physique `n` quand `t` est à 10 % près d'un
   entier `n ≥ 1` **et** que `n / dpr × largeur ≤ zone`, lissé à `s` sinon. Sur un téléphone de 390 de large au rapport 3,
   la zone vaut 156 : `s ≈ 0,66`, `t ≈ 1,97`, `n = 2` donnerait 159 de large, plus que la zone — le Paladin est lissé à
   0,66 ; dans une zone de 160 au même rapport, il est net à ×2 physique. Puis les statistiques en une rangée qui passe à la ligne ; puis les passifs, **une carte par
   rangée**, pleine largeur, son contenu en ligne (la pastille et l'icône à gauche, le nom, la description et la ligne de
   Maîtrise au milieu, le bouton radio et le nombre de cartes à droite), le coché à la couleur de la classe ; puis les
   signatures en blocs empilés (l'icône et le nom ; le coût et la recharge ; l'effet), le tableau ne tenant pas.
3. **Le deck** : les cinq emplacements sur une rangée, chacun d'un cinquième de la largeur ; le lot, puis les neutres, en
   grilles qui passent à la ligne.
4. **Le bouton d'entrée et le compteur `n/5`** (`draftDeckQuota`), fixés au bas de l'écran, hors du défilement.

Les gestes, aux deux dispositions : taper une classe la choisit ; taper une carte de passif la coche ; taper une carte
de l'offre la prend ou la rend ; taper une carte d'un emplacement la rend ; l'appui long sur une carte ouvre son infobulle
(au toucher, le geste par défaut de `Tooltip` ; au survol, à la souris). Aucun effet de survol : ceux d'aujourd'hui partent
(§11.2).

---

## 6. L'état de l'écran (points 3 et 4)

### 6.1. La valeur pure

`HeroSelection` est immuable. Ce qu'elle porte :

| Champ | Sens |
|:---|:---|
| `registry` | Le `GameDataRegistry` chargé, dont `withHero` et `withPassive` relisent les passifs et les cartes |
| `classes` | Les classes, triées par `displayOrder` (`class_selection_screen.dart:71-72`) |
| `hero` | La classe choisie ; d'abord la première |
| `passives` | `availablePassivesFor(hero, registry)` (`passive_availability.dart:24-38`) |
| `passive` | Le passif coché, `null` si `passives` est vide ; d'abord le premier (B150) |
| `draft` | `StarterDraft.of(registry.cards, passive?.id)` (`starter_draft.dart:22-29`) |
| `chosen` | Les cartes prises, dans l'ordre où elles l'ont été |

Ce qu'elle rend : `accepts(card)` — `draft.accepts(chosen, card)` (`starter_draft.dart:39-43`) ; `isComplete` —
`draft.isComplete(chosen)` (`:46-49`) ; `slots` — `StarterDraft.deckSize` emplacements, d'abord `lotQuota` emplacements du
lot puis `neutralQuota` des neutres (`:34-36`), chacun marqué de son groupe et portant sa carte ou rien, les cartes de
chaque groupe dans l'ordre de l'offre (A13) ; `deck` — les cartes des emplacements, dans leur ordre. L'ordre du deck n'a pas
d'effet de jeu : la pile est mélangée au combat (`deck_controller.dart:161`).

### 6.2. Les transitions

| Transition | Effet |
|:---|:---|
| `HeroSelection.initial(registry)` | Première classe, son premier passif, aucune carte |
| `withPassive(p)` | `p` est dans `passives`. `p` = `passive` : rien. Sinon `passive` = `p`, `draft` refait ; les cartes de l'ancien lot partent, les neutres restent jusqu'au nouveau quota (B152, A5) |
| `withHero(h)` | `h` = `hero` : rien. Sinon : §6.3 |
| `toggle(card)` | `card` est dans `draft.pool`. Prise : elle est rendue. Sinon, acceptée : elle est prise. Sinon : rien, et le contrôleur dit le refus |

Une carte se reconnaît à son `id` (A5).

### 6.3. Changer de classe — P2 (provisoire)

`withHero(h)` : `hero` = `h`, `passives` relus, `passive` = le premier, `draft` refait ; les cartes de l'ancien lot partent,
les neutres prises restent jusqu'au nouveau quota. La classe quittée n'est pas retenue : y revenir recoche son premier
passif. Les neutres sont les mêmes pour toutes les classes (`CardData.isOfferable`, `card_data.dart:322-323`) : celles qui
restent sont toujours offertes.

### 6.4. Le contrôleur

`heroSelectionProvider` = `NotifierProvider.autoDispose<HeroSelectionNotifier, HeroSelection>` (A4). `build()` rend
`HeroSelection.initial` sur `ref.watch(gameDataLoaderProvider).requireValue`, chargé dès l'écran de démarrage, comme l'écran d'aujourd'hui le suppose
(`class_selection_screen.dart:69-70`).

| Méthode | Effet |
|:---|:---|
| `chooseHero(HeroData)` | `withHero` |
| `choosePassive(PassiveData)` | `withPassive` |
| `toggleCard(CardData)` → `CardToggle` | `taken`, `returned` ou `refused` ; l'écran joue `draftCardPick` à chaque geste et affiche l'avertissement sur `refused` (A13) |
| `startRun()` | Exige `isComplete`, lève sinon. Puis, dans l'ordre d'aujourd'hui (`starter_deck_draft_screen.dart:97-105`) : `deckProvider.notifier.clearDeck()` ; `runProvider.notifier.startNewRun(hero, passive, hero.getSignatures(registry))` ; `deckProvider.notifier.initializeStarterDeck` des cinq cartes en `CardInstance`. La navigation reste à l'écran |

L'écran observe le fournisseur (`ref.watch`), ce qui le garde en vie tant qu'il est affiché.

---

## 7. Données (point 5, et l'unité du point 7)

### 7.1. `icon` — P3 (provisoire pour les valeurs)

Un champ `icon`, texte non vide, **exigé** par `PassiveData.fromJson` ; `PassiveData` le porte (défaut `''` pour un
passif construit en code), `_copyWith` le recopie (`passive_data.dart:201-218`). C'est un nom de `effectIcons`
(`effect_style.dart:9-28`), que l'interface traduit ; un nom inconnu y retombe sur `Icons.help_outline`, et le test
d'intégrité le refuse (§15).

| Passif | Icône (provisoire) | D'où | Seconde proposition (P3 b) | Ajout à `effectIcons` |
|:---|:---|:---|:---|:---:|
| `regen_armor` — Régénération d'Armure | `autorenew_rounded` | La maquette (`autorenew`) | — | — |
| `fervor` — Ferveur | `trending_up_rounded` | La maquette (`trending_up`) | — | oui |
| `blessing` — Bénédiction | `favorite_rounded` | La maquette (`favorite`) | — | — |
| `rage` — Rage | `heart_broken_rounded` | Proposée : la Puissance tirée des PV manquants | `whatshot_rounded` | oui |
| `bloodthirst` — Soif de Sang | `water_drop_rounded` | Proposée : le sang drainé | `bloodtype_rounded` | oui |
| `frenzy` — Frénésie | `military_tech_rounded` | Proposée : une décoration par ennemi abattu | `sports_martial_arts_rounded` | oui |
| `channeling` — Canalisation | `battery_charging_full_rounded` | Proposée : le Mana mis en réserve | `savings_rounded` (déjà dans la table) | oui |
| `mage_mark` — Marque du Mage | `my_location_rounded` | Proposée : la cible marquée, voisine du Vulnérable (`gps_fixed_rounded`) sans le copier | `ads_click_rounded` | oui |
| `mana_flux` — Flux de Mana | `waves_rounded` | Proposée : le flux | `cyclone_rounded` | oui |

La colonne « Ajout » vaut pour la première proposition ; une seconde retenue entre dans la table à sa place.

Toutes existent dans `Icons` de Flutter (vérifié dans le SDK du dépôt).

### 7.2. `mastery.unit_fr`, `mastery.unit_en`

Deux textes non vides, **exigés** par `PassiveMastery.fromJson` quand le bloc `mastery` est là ; `PassiveMastery` les
porte (`unitFr`, `unitEn`, défaut `''` en code). Ils suivent le nombre de la flèche (§8.2), sans accord : le texte est écrit
pour la valeur avec la Maîtrise.

| Passif | `unit_fr` | `unit_en` | Vu en `0.6.4` |
|:---|:---|:---|:---:|
| `regen_armor` | Armure | Block | oui (maquette) |
| `fervor` | Puissance | Might | oui (maquette) |
| `blessing` | PV / tranche | HP / tranche | oui (maquette) |
| `rage` | Puissance / tranche | Might / tranche | non |
| `bloodthirst` | PV drainés | HP drained | non |
| `frenzy` | Puissance / ennemi abattu | Might / enemy slain | non |
| `channeling` | Mana de réserve en plus | extra reserve Mana | non |
| `mage_mark` | tours de Vulnérable | turns of Vulnerable | non |
| `mana_flux` | Compétences à réunir | Skills to gather | non |

### 7.3. `masteryValues`

`PassiveData.masteryValues(int points)` → `({int base, int mastered})?` (A6). Aucune autre donnée ne change : `trigger`,
`value`, `mastery.perPoint`, `mastery.description_*` gardent leur sens.

Le fichier d'un passif, en `0.6.4` :

```json
{
  "id": "regen_armor",
  "name_en": "Armor Regeneration",
  "name_fr": "Régénération d'Armure",
  "description_en": "Gain 2 Block automatically at the end of each turn.",
  "description_fr": "Gagne 2 points d'Armure automatiquement à la fin de chaque tour.",
  "classes": ["paladin"],
  "feeds": ["armor", "status:armor_regen", "scale:armor", "cost:armor"],
  "trigger": "endOfTurn",
  "effectType": "gain_armor",
  "value": 2,
  "displayOrder": 1,
  "icon": "autorenew_rounded",
  "mastery": {
    "field": "value",
    "perPoint": 1,
    "description_en": "+{amount} Block at end of turn",
    "description_fr": "+{amount} Armure en fin de tour",
    "unit_en": "Block",
    "unit_fr": "Armure"
  }
}
```

---

## 8. La carte de passif (points 6 et 7)

Une carte par passif de `passives`, au plus trois par rangée (A3), écart 12, hauteur commune d'au moins 400, coins 14,
marge 12 / 12 / 10, contenu centré en colonne, écart 8. **Non cochée** : bordure 1,5 blanche à 19 %, fond `#0D1020` à
80 %. **Cochée** (B150) : bordure 2 à la couleur de la classe, fond dégradé de cette couleur à 30 % vers `#0D1020`, levée
de 10, halo 18. Taper la carte la coche. De haut en bas :

1. la pastille « quand » (§8.1) ;
2. l'icône du passif (52 ; couleur de la classe si cochée, blanc à 69 % sinon), 6 au-dessus ;
3. le nom (16, gras) ;
4. la description (12,5, blanc à 85 %) ;
5. en bas, sous un filet blanc à 12 %, la ligne de Maîtrise (§8.2) ;
6. le bouton radio (22, couleur de la classe ; coché ou non) et le nombre de cartes du lot (A19 ; 12,5, blanc à 63 %).

### 8.1. La pastille « quand » — P3 et P4 (provisoires)

Une pastille (12,5, graisse 500, `#FFE082`, fond blanc à 8 %, bordure blanche à 19 %, marge 3 / 10 / 3 / 7), son icône
(16) puis son libellé ; elle passe à la ligne si le libellé est long. Le libellé est `passiveTriggerLabel(l10n, trigger)`
(A9), l'icône celle d'une table de l'interface, par déclencheur (A11) :

Tous les libellés et toutes les icônes sont provisoires (P4, P3) :

| Déclencheur | Libellé (fr) | Icône | Seconde proposition (P3 b, c) | D'où |
|:---|:---|:---|:---|:---|
| `startOfTurn` | Début du tour | `wb_twilight_rounded` | — | La maquette |
| `endOfTurn` | Fin du tour | `hourglass_bottom_rounded` | — | La maquette |
| `onDamageTaken` | Quand votre Armure encaisse | `shield_rounded` | — | La maquette |
| `onAttackPlayed` | Quand vous jouez une Attaque | `style_rounded` | `hardware_rounded` | Proposé |
| `onSkillPlayed` | Quand vous jouez une Compétence | `style_rounded` | `psychology_rounded` | Proposé |
| `onDamagingCardPlayed` | Quand vous jouez une carte de dégâts | `style_rounded` | `gps_fixed_rounded` | Proposé |
| `onEnemyKilled` | Quand un ennemi est abattu | `dangerous_rounded` | `close_rounded` | Proposé |
| `onCardPlayed` | Quand vous jouez une carte | `style_rounded` | `touch_app_rounded` | Proposé ; aucun passif |
| `onPowerPlayed` | Quand vous jouez un Pouvoir | `style_rounded` | `auto_awesome_rounded` | Proposé ; aucun passif |
| `startOfCombat` | Début du combat | `flag_rounded` | `sports_kabaddi_rounded` | Proposé ; aucun passif |
| `startOfRun` | Début de la partie | `flag_rounded` | `map_rounded` | Proposé ; aucun passif |

En (a), les cinq déclencheurs « on joue une carte » partagent l'icône d'une carte : leur libellé les distingue ; la seconde
proposition leur donne une icône chacun (P3 c).

### 8.2. La ligne de Maîtrise (A6 à A8)

Avec `points = hero.mastery` et `v = passive.masteryValues(points)` :

| Cas | Ce que la ligne montre |
|:---|:---|
| `v` existe et `v.base ≠ v.mastered` | « Maîtrise {points} : » (blanc à 63 %), `base` barré (14, blanc à 75 %), « → », `mastered` (15, gras, `#40E0FF`), l'unité de la langue — « Maîtrise 1 : ~~2~~ → **3** Armure » |
| Sinon, `describeMastery(locale, from: 0, to: 1)` n'est pas `null` | **(provisoire, P8)** La ligne d'aujourd'hui, `passiveMasteryAtStart(points, effet)` : « Maîtrise 0 au départ : +1 Puissance par tranche » |
| Sinon | Rien |

Le calcul de la ligne est une fonction pure de `passive_card_texts.dart`, qui rend le cas et ses morceaux ; le style est
celui de la carte.

---

## 9. Le tableau des signatures (point 8)

Juste sous les passifs (B151). Une ligne par signature de `hero.getSignatures(registry)`, dans l'ordre de `skills`. Le
tableau : fond noir à 35 %, coins 12. L'en-tête : quatre colonnes, « SIGNATURE », « COÛT », « RECHARGE », « EFFET » (12,
espacement 0,08 em, couleur de la classe, marge 7 × 10, filet 1,5 à la couleur de la classe à 50 %). Les cellules (13,5,
marge 9 × 10, filet blanc à 9 %) :

| Colonne | Contenu (A12) |
|:---|:---|
| Signature | **(provisoire, P10)** L'icône de la sorte du premier effet, `EffectKind.of(effects.first)`, à sa couleur (19), puis le nom, gras, sur une ligne |
| Coût | `diamond_rounded` (17, `#18FFFF`) et `cost`, centrés ; 0 s'écrit |
| Recharge | `schedule_rounded` (17, `#FFD54F`) et `signatureTurnsLeft(cooldown)` (« 2 tours »), centrés |
| Effet | `getDescription(locale)`, blanc à 85 % |

Rien au survol. Une classe sans signature n'a ni titre ni tableau, comme aujourd'hui (`class_selection_screen.dart:668`).

---

## 10. Le deck (point 9)

Dans la colonne de droite (B152), x 1258, largeur 612 :

1. **L'en-tête** : « Votre deck de départ » (17, graisse 500, blanc) ; à droite, le compteur `draftDeckQuota(n, 5)` dans
   une pastille (bordure 1,5 à la couleur de la classe à 70 %, 15, haute d'≈ 31). Il s'écrit « 3/5 » (`app_fr.arb:218`), sans
   les espaces de la maquette (« 3 / 5 ») : la clé reprise garde son texte.
2. **Les cinq emplacements**, 20 dessous : cartes de 100 de large, écart 12, dans l'ordre de `slots` (A13). Un emplacement
   rempli montre sa carte (`UiCard.fromData`, son infobulle) ; la taper la rend. Un emplacement vide : bordure pointillée 2,
   coins 8, texte 12 centré — blanche à 25 % et « neutre » pour les neutres (la maquette) ; à la couleur de la classe et le
   nom du passif coché pour le lot (**P7, provisoire**).
3. **Un filet**, 20 dessus, 14 dessous, blanc à 12 %.
4. **Le lot du passif coché** — absent sans passif : le titre `draftDeckLotSection(nom)` (17, graisse 500, couleur de la
   classe) suivi du quota `draftDeckQuota(pris, lotQuota)` (blanc) ; à droite l'invite `heroSelectPickHint(pickCountWord(lotQuota))`
   (12,5, italique, blanc à 63 %). 18 dessous, ses cartes de 94 de large, écart 8, six par rangée.
5. **Les neutres**, 20 dessous : `draftDeckNeutralSection` (blanc), son quota, son invite ; 18 dessous, leurs cartes de 94,
   écart 8 en largeur et 16 en hauteur.
6. **Le bouton**, 22 dessous, centré, 440 × 56, coins 12 : `draftDeckProceed` (« ENTRER DANS L'UMBRA », 20, gras,
   espacement 0,04 em), sur `ClassIdentity.gradientOf(couleur)` quand le deck est complet ; éteint sinon (fond `#2A2B33`,
   texte blanc à 44 %, bordure blanche à 19 %), sans geste.

Les cartes de l'offre : prises, l'aspect et la pastille cochée d'aujourd'hui ; d'un groupe plein, estompées à 0,4 ; les
taper : `toggleCard`, le son, l'avertissement sur un refus (A13). La zone 4–5 défile si elle déborde (A3).

---

## 11. La navigation et le retrait (point 10)

### 11.1. Les entrées et les sorties

| Geste | Effet |
|:---|:---|
| Accueil, « Nouvelle partie » (`home_screen.dart:136-138`) | Pousse `HeroSelectionScreen`, comme aujourd'hui l'écran de classe |
| Accueil, la run de debug (`:97-102`) | Pousse `HeroSelectionScreen` ; le mode est posé avant, inchangé |
| Écran de mort, « Changer de classe » (`death_overlay.dart:49-55`) | Remplace par `HeroSelectionScreen` |
| Le retour de l'en-tête | `maybePop` (`page_header.dart:27`) : l'écran précédent — l'accueil, ou la carte de la run morte après « Changer de classe », qui remplace l'écran de combat (`death_overlay.dart:50`), comme aujourd'hui ; rien n'est engagé |
| Le livre de l'en-tête | Pousse `CardDictionaryScreen`, comme aujourd'hui |
| « Entrer dans l'Umbra » | `startRun()`, puis `pushAndRemoveUntil(MapScreen, route.isFirst)` |

La musique de l'écran est celle du menu, `MusicScene.menu` (**P6, provisoire**).

### 11.2. Ce qui part, ce qui reste

Mesuré par `grep -rn` sur `lib/` et `test/` :

| Élément | Lecteurs aujourd'hui | Sort |
|:---|:---|:---|
| `lib/ui/screens/class_selection_screen.dart` — `ClassSelectionScreen`, `_InteractiveClassCard` (inclinaison, halo, flottement, dépliage), `_PremiumSelectionButton` | `home_screen.dart` (deux), `death_overlay.dart` | **Part** |
| `lib/ui/screens/starter_deck_draft_screen.dart` — `StarterDeckDraftScreen` | `class_selection_screen.dart` | **Part** |
| ARB `selectClass` (`app_fr.arb:5`, `app_en.arb:8`) | La sélection de classe | **Part** — remplacée par `heroSelectTitle` |
| ARB `select` (`app_fr.arb:30`, `app_en.arb:48`) | Le bouton « Sélectionner » | **Part** |
| ARB `draftDeckTitle`, `draftDeckSubtitle`, `draftDeckSelectedCount` et sa description (`app_fr.arb:213-215`, `app_en.arb:525-532`) | L'écran du deck | **Part** |
| `SignatureTile.detailed` et sa version compacte | La sélection de classe (compacte), le dictionnaire (`detailed: true`) | **Part** (A16) |
| ARB `draftDeckLotSection`, `draftDeckNeutralSection`, `draftDeckQuota` | L'écran du deck, le tutoriel | **Reste** ; le nouvel écran les lit |
| ARB `draftDeckProceed`, `draftDeckSnackbarMaxLot`, `draftDeckSnackbarMaxNeutral` | L'écran du deck | **Reste** ; le nouvel écran les lit |
| ARB `passivesLabel`, `passiveMasteryAtStart` | `ClassPassiveList` | **Reste** ; le nouvel écran lit le second (A8) |
| ARB `cardDictionary` | La seule infobulle du livre de la sélection de classe (`class_selection_screen.dart:83`) | **Reste** ; l'infobulle du livre du nouvel écran la lit (A18) |
| ARB `signatures`, `signatureCostAndCooldown` | La sélection, et d'autres écrans | **Reste** |
| `ClassPassiveList` | La sélection, le tutoriel | **Reste**, inchangé (A15) |
| `StarterDraft` | L'écran du deck, le tutoriel | **Reste** ; `HeroSelection` le lit |
| `CardDraftLayout.onBack`, son commentaire (`card_draft_layout.dart:14-17`), son paramètre (`:29`), le bouton retour (`:77-92`) ; et avec eux le `Stack` (`:64-68`, `StackFit.passthrough` et son commentaire `:65-66`) et le `Padding` à marge conditionnelle (`:69-76`), qui n'ont plus qu'un enfant | Le seul écran du deck (`starter_deck_draft_screen.dart:136`) ; le boss ne le passe pas (`boss_card_draft_screen.dart:60-72`) | **Part** : l'en-tête devient son seul contenu, `_buildHeaderContent` (`:75`), sans changement pour le boss |
| `UiCard`, `CardDraftLayout` (le reste), `showNotification` | D'autres écrans | **Restent** |
| `ClassAvatar`, `ClassIdentity.imageOf` | La sélection, la fiche des stats | **Restent** (B148 : ses autres lecteurs ne changent pas) |
| `ClassIdentity.gradientOf` | Le bouton « Sélectionner » | **Reste** ; le bouton d'entrée le lit |
| `MightTargets.sentence`, `StatRule.describe` | La sélection ; le tutoriel pour le second | **Restent** ; la fiche les lit (A22) |

Après le lot, `grep -rn "ClassSelectionScreen\|StarterDeckDraftScreen\|class_selection_screen\|starter_deck_draft_screen" lib test`
ne rend plus rien hors de `lib/tutorial/`, où restent les commentaires de §11.3.

### 11.3. Les commentaires qui nomment un écran retiré ou deviennent faux (A20)

**Hors de `lib/tutorial/`, réécrits sans changer une ligne de code** : `passive_availability.dart:8-9` ;
`hero_data.dart:14-16` et `:54` ; `model_extensions.dart:145` ; `signature_tile.dart:10-11` ; `music_scene.dart:3-4` et
`:8-9` ; `run_controller.dart:388` (« deux écrans après le bouton ») ; `debug_run_controller.dart:14-16` (« deux ecrans plus
loin, apres le choix de classe et le draft de depart ») ; `relic_data.dart:17-19` et `:24` (« trois lecteurs », « trois
`switch` » : `passiveTriggerLabel` en ajoute un) ; `card_data.dart:473` (« l'écran du draft de départ ») ;
`deck_screen.dart:173-175` (« les cartes de la sélection de classe ») ; et le nom du test `debug_run_test.dart:41` (« la run
nee deux ecrans plus loin »). Le message de `turn_phase_manager.dart:40-41` nomme l'écran du deck : il nomme
`HeroSelectionScreen`.

**Dans `lib/tutorial/`, rien ne change** (arbitrage O1, B153) : les commentaires qui nomment les écrans retirés —
`tutorial_engine.dart:168`, `tutorial_fixtures.dart:67`, `tutorial_starter_deck_widget.dart:12`,
`tutorial_class_choice_widget.dart:16-20` et `:148-152`, `tutorial_engine.dart:141` (« comme à l'écran de sélection »),
`tutorial_armor_widget.dart:435` (« de sélection de classe ») — restent, et le compte rendu les porte à la file avec
`isMobile` (A15).

---

## 12. Textes joueur

Neufs, en français et en anglais, dans `lib/l10n/app_fr.arb` et `app_en.arb` ; `flutter gen-l10n` après chaque retouche :

| Clé | Français | English | D'où |
|:---|:---|:---|:---|
| `heroSelectTitle` | Choisissez votre héros | Choose your hero | La maquette |
| `heroSelectPassivesLabel` | Passifs — cochez-en un | Passives — pick one | La maquette |
| `heroSelectDeckTitle` | Votre deck de départ | Your starting deck | La maquette |
| `heroSelectPickHint` | `{word, select, one{Choisissez-en une.} two{Choisissez-en deux.} three{Choisissez-en trois.} four{Choisissez-en quatre.} five{Choisissez-en cinq.} other{Choisissez vos cartes.}}` | `{word, select, one{Pick one.} two{Pick two.} three{Pick three.} four{Pick four.} five{Pick five.} other{Pick your cards.}}` | La maquette (deux, trois). Un `select` et non un `plural` : `flutter gen-l10n` refuse les cas `=3` à `=5` d'un `plural`. `word`, un `String`, vient d'une fonction pure de `passive_card_texts.dart`, `pickCountWord(int)` : `one` à `five` de 1 à 5, `other` sinon |
| `heroSelectSlotNeutral` | neutre | neutral | La maquette |
| `heroSelectLotCount` | `{count, plural, =1{1 carte} other{{count} cartes}}` | `{count, plural, =1{1 card} other{{count} cards}}` | La maquette |
| `heroSelectSignatureHeader`, `heroSelectCostHeader`, `heroSelectCooldownHeader`, `heroSelectEffectHeader` | Signature · Coût · Recharge · Effet | Signature · Cost · Cooldown · Effect | La maquette (capitales à l'affichage) |
| `heroStatMaxHp`, `heroStatMana`, `heroStatMastery`, `heroStatCrit`, `heroStatLuck` | PV max · Mana · Maîtrise · Critique · Chance | Max HP · Mana · Mastery · Critical · Luck | La maquette ; Chance, A21 |
| `passiveMasteryAt` | Maîtrise {mastery} : | Mastery {mastery}: | La maquette |
| `passiveTriggerStartOfTurn` | Début du tour | Start of turn | La maquette ; **P4 (provisoire)** |
| `passiveTriggerEndOfTurn` | Fin du tour | End of turn | La maquette ; **P4 (provisoire)** |
| `passiveTriggerDamageTaken` | Quand votre Armure encaisse | When your Block absorbs damage | La maquette ; l'anglais comme `fervor.json` ; **P4 (provisoire)** |
| `passiveTriggerAttackPlayed` | Quand vous jouez une Attaque | When you play an Attack | **P4 (provisoire)** |
| `passiveTriggerSkillPlayed` | Quand vous jouez une Compétence | When you play a Skill | **P4 (provisoire)** |
| `passiveTriggerDamagingCardPlayed` | Quand vous jouez une carte de dégâts | When you play a damage card | **P4 (provisoire)** |
| `passiveTriggerEnemyKilled` | Quand un ennemi est abattu | When an enemy is slain | **P4 (provisoire)** |
| `passiveTriggerCardPlayed` | Quand vous jouez une carte | When you play a card | **P4 (provisoire)** |
| `passiveTriggerPowerPlayed` | Quand vous jouez un Pouvoir | When you play a Power | **P4 (provisoire)** |
| `passiveTriggerStartOfCombat` | Début du combat | Start of combat | **P4 (provisoire)** |
| `passiveTriggerStartOfRun` | Début de la partie | Start of run | **P4 (provisoire)** |

Repris sans changement : `draftDeckLotSection`, `draftDeckNeutralSection`, `draftDeckQuota`, `draftDeckProceed`,
`draftDeckSnackbarMaxLot`, `draftDeckSnackbarMaxNeutral`, `passiveMasteryAtStart`, `signatures`, `signatureTurnsLeft`,
`intentPercent`, `mightTargetsSentence`, `cardDictionary`. Retirés : §11.2. Aucune clé gardée ne change de texte.

En donnée, bilingues : les unités des neuf passifs (§7.2). Le nom du passif dans un emplacement vide du lot (**P7,
provisoire**) est son `getName`. La ligne « Maîtrise 0 au départ » (**P8, provisoire**) relit `passiveMasteryAtStart`.

---

## 13. L'éditeur de contenu

Le descripteur du passif (`entity_descriptor.dart:386-423`) :

| Élément | `0.6.4` |
|:---|:---|
| `requiredKeys` | Gagne `icon` |
| `vocabularyKeys` | `{'effectType', 'icon'}` : comme `evolutions[].icon` d'une signature (`:327-338`), un nom admis s'il est déjà employé par un fichier livré ou par le gabarit, sans lire les tables de `lib/ui/` |
| Gabarit | Gagne `"icon": "autorenew_rounded"` et, dans `mastery`, `"unit_fr": "Armure"`, `"unit_en": "Block"` |
| `construct` | `PassiveData.fromJson` : un `icon` absent ou une unité manquante se refusent avant l'écriture |

Le commentaire de `effectIcons` (`effect_style.dart:5-8`) nomme désormais aussi l'icône d'un passif.

---

## 14. La sauvegarde

Rien ne change. Le passif actif s'écrit par son `id` et se relit par `PassiveData.getById` (`run_controller.dart:219-222`) :
`icon` et l'unité ne s'écrivent pas. L'état de la sélection vit et meurt avec l'écran ; la run ne commence qu'à « Entrer dans
l'Umbra », comme aujourd'hui. Les sauvegardes ne se transfèrent pas d'une version à l'autre avant la `1.0.0`.

---

## 15. Tests (point 11)

**Sous [ADR-113](../../../.obsidian_vault/_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)** : les calculs,
les données, les contrôleurs ; aucun test d'écran neuf, tout ce qui se voit va au fichier de tests manuels. Base : **2284**.

| Sujet | Fichier | Ce qu'il verrouille |
|:---|:---|:---|
| **L'état** | `test/unit/hero_selection_test.dart` *(nouveau)* | `initial` sur les vrais assets : le Paladin, Régénération d'Armure, aucune carte, cinq emplacements vides — deux du lot, trois neutres —, incomplet ; une troisième carte du lot refusée, `chosen` inchangé ; reprendre une carte la rend ; deux du lot et trois neutres → `isComplete`, `slots` dans l'ordre lot puis neutres, chacun dans l'ordre de l'offre ; `withPassive(Ferveur)` : les cartes de Régénération partent, les neutres restent, le lot est celui de Ferveur ; `withPassive` du coché et `withHero` du choisi ne changent rien ; `withHero(Berserker)` : Rage cochée, les cartes du lot du Paladin parties, les neutres restées (P2) ; sur un registre de test, une classe sans passif : cinq neutres exigées, et de cette classe vers une classe à lot, les trois premières neutres prises restent ; `lotCount` : 6, 5, 5 pour les passifs du Paladin ; `heroStats` : Paladin PV 100, Mana 3, Maîtrise 1 ; Berserker PV 80, Mana 3, Critique 10 ; Mage PV 60, Mana 3 |
| **Le contrôleur** | `test/unit/hero_selection_controller_test.dart` *(nouveau)* | `build` rend `initial` ; `toggleCard` rend `taken`, `returned`, `refused` ; `startRun` incomplet lève et ne touche ni la run ni le deck ; `startRun` complet : `heroClassId`, l'`id` du passif actif, les signatures de la classe, et les cinq `id` du `masterDeck` ; le fournisseur se vide quand plus personne ne l'écoute |
| **La valeur avec la Maîtrise** | `test/unit/passive_data_test.dart` | `masteryValues` : Régénération à 1 → (2, 3) ; Flux de Mana à 1 → (3, 2), à 5 → (3, 2), son plancher ; Marque du Mage à 1 → (2, 3), sur `duration` ; à 0 point, `base == mastered` ; sans `mastery`, `null`. `icon` absent ou vide refusé ; `unit_fr` ou `unit_en` absente ou vide refusée ; les fixtures JSON du fichier gagnent les deux champs |
| **La fixture de l'éditeur** | `test/unit/content_editor/fixtures.dart:57-72` | `fixturePassive` gagne `icon` (elle n'écrit pas de bloc `mastery`, donc pas d'unité) ; sans quoi `entity_validator_test.dart:249`, `:250`, `:565`, `:573`, `:795` lèvent |
| **Les textes de la carte** | `test/unit/passive_card_texts_test.dart` *(nouveau)* | `passiveTriggerLabel` pour chacune des onze valeurs de `RelicTrigger`, en français et en anglais, aux textes de §12 ; la ligne de Maîtrise : Régénération du Paladin → « Maîtrise 1 : », 2, 3, « Armure » (« Mastery 1: », « Block ») ; Rage du Berserker → « Maîtrise 0 au départ : +1 Puissance par tranche » (provisoire, P8) ; un passif sans `mastery` → rien ; `pickCountWord` : 2 → `two`, 3 → `three`, 0 et 6 → `other` |
| **La mise à l'échelle** | `test/unit/hero_selection_layout_test.dart` *(nouveau)* | `k` : 1920 × 1024 → 1 ; 1920 × 953 (maximisée, 1080p à 100 %) → ≈ 0,93 ; 1536 × 737 (maximisée, 1080p à 125 %) → ≈ 0,72 ; 1264 × 625 (la fenêtre restaurée) → ≈ 0,61 ; 3840 × 2104 → 2. Le seuil (provisoire, P1) : `k = 0,6` → trois colonnes, `k = 0,59` → étroite. Le portrait (238 × 346, provisoire, P5), échelle physique et netteté : 1920 × 953 au rapport 1 (`t ≈ 0,93`) → ×1 net ; 1536 × 737 au rapport 1,25 (`t ≈ 0,90`) → ×1 net, à la limite des 10 % (`boardSnapEpsilon`) ; `t` = 1,333 → ×1,333 lissé, 317 × 461 ; 2 → ×2 net, 476 × 692 ; 0,61 (fenêtre restaurée, rapport 1) → ×0,61 lissé, 145 × 211 ; 1,05 → ×1 net. En disposition étroite (§5) : zone 156 au rapport 3 → lissé à ≈ 0,66 (×2 physique déborderait, 159 > 156) ; zone 160 au rapport 3 → ×2 physique net ; zone 240 au rapport 1 → ×1 net |
| **Les icônes** | `test/unit/referential_integrity_test.dart:140-160`, `:163-186` | L'icône de chaque passif livré est connue d'`effectIcons` ; les icônes des passifs comptent parmi les noms qui servent — les sept ajoutés servent |
| **Les données livrées** | `test/unit/real_bundle_load_test.dart:42`, `:127` | Inchangé : les neuf passifs se chargent — `fromJson` exige désormais `icon` et les unités — et les comptes de fichiers ne bougent pas |
| **L'éditeur** | `test/unit/content_editor/entity_descriptor_test.dart:350-361`, `:435-439`, `:490-491` | Le gabarit du passif gagne `icon` ; `requiredKeys` contient `icon` ; `vocabularyKeys` vaut `{'effectType', 'icon'}` |
| Les gardes | `starter_draft_test.dart`, `stat_rule_label_test.dart`, les tests du tutoriel | Inchangés et verts |

### 15.1. Les tests manuels

Le fichier de tests manuels de la vague (`bestiaire-vague-4bis`) les reprend :

| # | Ce que fait le propriétaire | Ce qu'il doit voir |
|:---:|:---|:---|
| M1 | Nouvelle partie, en 1080p | Le titre « CHOISISSEZ VOTRE HÉROS » ; trois colonnes ; le Paladin choisi, Régénération d'Armure cochée et levée, à la couleur de la classe ; cinq emplacements vides, deux bleus (« Régénération d'Armure », provisoire, P7) et trois « neutre » |
| M2 | Regarde la fiche de chaque classe | Le héros en pied, net, posé sur son ombre ; nom, orientation, phrase de la Puissance, et pour le Berserker sa règle d'Armure en Puissance (provisoire, P9) ; les statistiques : trois cartes, trois, deux ; les signatures en tableau, chacune à l'icône de son premier effet (provisoire, P10), Surtension de Mana à 0 de coût |
| M3 | Lit les passifs du Paladin | « Fin du tour », « Quand votre Armure encaisse », « Début du tour » (provisoires, P4) ; l'icône de chacun (provisoire, P3) ; « Maîtrise 1 : ~~2~~ → 3 Armure », « ~~1~~ → 2 Puissance », « ~~1~~ → 2 PV / tranche » ; « 6 cartes », « 5 cartes », « 5 cartes » |
| M4 | Lit les passifs du Berserker et du Mage | « Maîtrise 0 au départ : … » sous chacun (provisoire, P8) ; les pastilles des quatre libellés neufs (provisoires, P4) |
| M5 | Prend deux cartes du lot, une troisième | La troisième refusée, l'avertissement « Vous avez déjà choisi vos 2 cartes de passif » ; les autres estompées |
| M6 | Coche Ferveur après avoir pris deux cartes du lot et une neutre | Le lot de Ferveur à la place ; les deux cartes du lot quittent les emplacements, la neutre reste |
| M7 | Passe au Mage avec un deck commencé | Canalisation cochée ; les cartes du lot parties, les neutres restées (P2) |
| M8 | Survole une carte ; tape une carte d'un emplacement | L'infobulle d'aujourd'hui ; la carte rendue |
| M9 | Complète le deck, entre dans l'Umbra | Le bouton s'allume à « 5/5 » ; la carte du monde ; au premier combat, le héros, son passif, ses signatures, ses cinq cartes |
| M10 | La run de debug depuis l'accueil | Le même écran ; la run part en mode debug |
| M11 | Meurt, « Changer de classe » | Le même écran, la première classe choisie ; son retour mène à la carte de la run morte, comme aujourd'hui |
| M12 | Depuis l'accueil : retour de l'en-tête ; le livre de l'en-tête, survolé puis tapé | L'accueil ; l'infobulle « Dictionnaire des Cartes », puis le dictionnaire |
| M13 | La fenêtre au lancement (maximisée), sur un 1080p à 100 %, puis à 125 % ; puis restaurée (≈ 1264 × 681, rapport 1) ; puis maximisée en 1440p, en 4K ou sur 2880 × 1800 | Maximisée, à 100 % et à 125 % : trois colonnes, les faces de carte lisibles, le héros net (provisoire, P1 et P5). Restaurée : trois colonnes (provisoire, P1), les faces des cartes du deck petites — leur titre à ≈ 5,5 px —, l'infobulle lisible, le héros lissé. Partout, tout tient aux mêmes proportions ; le héros net en 4K, lissé en 1440p (provisoire, P5) |
| M14 | Une fenêtre réduite jusqu'à `k < 0,6` (1080p maximisé à 150 %, ou plus étroite), puis le web sur un téléphone | La disposition empilée de §5 ; le bouton et le compteur fixés en bas ; l'appui long ouvre l'infobulle (provisoire, P1) |
| M15 | Le tutoriel, étapes 02 et 03 | Inchangées |
| M16 | L'éditeur, onglet Passif : un passif sans icône | Refusé ; le gabarit porte `icon` et les unités |
| M17 | Bat un boss qui ouvre le choix de cartes de boss | Son en-tête inchangé : titre centré, sans bouton retour (après le retrait d'`onBack`) |

---

## 16. Documentation et livraison

| Quoi | Où, par qui |
|:---|:---|
| **ADR-128 « l'écran de sélection du héros »** — un écran pour la classe, le passif et le deck (B147 à B152), la scène mise à l'échelle et le seuil des trois colonnes (A1, A2), l'état pur et son contrôleur `autoDispose` (A4, A5), l'icône et l'unité en donnée (A7, A10), le retrait (A14 à A16) | `memory-bank-sync` |
| Fiches périmées : **`_patterns/05-1-ecrans-flutter.md`** (ses lignes de `ClassSelectionScreen` et `StarterDeckDraftScreen`, `:6-7` — la seconde décrit aussi `onBack`, qui part) ; `_patterns/06-00-strategie-de-state-management.md` (le fournisseur neuf, premier `autoDispose`, sur `AutoDisposeNotifier<HeroSelection>`) ; `_patterns/05-11-unification-ui-et-composants-communs.md` (`CardDraftLayout` ne sert plus qu'au boss) ; `_patterns/05-13-table-d-icones-d-effet.md` (les icônes de passif) ; `_patterns/03-3-traitsystem-passifs-de-heros.md` (`:22`, les lecteurs de la Maîtrise) ; `_rules/01-00` (`:14`, `:20`) ; `_rules/02-2` (`:114`, `:123`) ; `_rules/08-00` (`:72`, `:79` : le tutoriel ne partage plus son bloc de passifs avec un écran du jeu, B153) ; `_rules/09-1` (`:50`, `draftCardPick`) ; `progress.md` (`:125`) | `memory-bank-sync` |
| `docs/possible_upgrades/upgrade_ideas.md`, `:163-165` : « les statistiques nommées » cochée (B149) ; « l'illustration en fond » cochée, **écartée par B148 au profit du héros en pied**, avec cette raison ; la ligne `:166` reste ouverte, sa part du boss n'étant pas faite | À la livraison |
| `CLAUDE.md`, la liste des écrans de `lib/ui/screens/` : `ClassSelection` et `StarterDeckDraft` y deviennent `HeroSelection` ; et sa ligne Riverpod (« `extends Notifier<T>`, exposed via `NotifierProvider` »), à compléter de la forme `AutoDisposeNotifier<T>` / `NotifierProvider.autoDispose`, pour un état qui vit avec un écran | L'orchestrateur, à la livraison |
| `docs/ROADMAP.md` | **Rien** |
| La note de version | `0.6.4`, reprise pour la vague entière à la fin, par un autre agent — hors de cette spec |

**Ce que le joueur voit en `0.6.4`** : un seul écran pour commencer une partie — les classes en liste, le héros choisi en
pied, ses statistiques, ses trois passifs en cartes côte à côte et ses signatures ; il coche un passif, voit aussitôt ses
cartes, compose son deck de cinq cartes à côté, et entre dans l'Umbra sans changer d'écran.

**Les tâches à risque**, pour le plan : **la colonne du deck** — elle reprend en une colonne étroite ce que l'écran de
constitution faisait sur toute la largeur, et c'est elle qui casse d'abord sous le 1080p : ses mesures (§4.2, §10), son
défilement (A3), la fenêtre maximisée et la fenêtre restaurée (`k ≈ 0,61`, P1) se vérifient à l'écran avant le test ; **le retrait des deux écrans**, que trois
entrées ouvrent et dont le tutoriel partage une part : la liste de §11.2, rien de plus, rien de moins.

**Ce que le vérificateur contrôle** :

- `git grep -n "ClassSelectionScreen\|StarterDeckDraftScreen" -- lib test ':!lib/tutorial'` ne rend rien ; dans
  `lib/tutorial/`, seuls les commentaires de §11.3 nomment encore les écrans retirés ;
- `git grep -n '"selectClass"\|"select"\|"draftDeckTitle"\|"draftDeckSubtitle"\|"draftDeckSelectedCount"' -- lib/l10n/*.arb` ne
  rend rien ;
- `git diff main...HEAD -- lib/tutorial` est vide (O1, B153) ;
- aucun test d'écran neuf : `git diff fdc23a3b -- test | grep -c '^+.*testWidgets(' || true` affiche `0` ;
- les neuf fichiers de `assets/data/passives/` portent `icon` et `mastery.unit_*`, et rien d'autre ne change sous
  `assets/data/` ; `dart run tool/sync_assets.dart --check` passe ;
- `dart analyze` propre ; `flutter test` vert.

---

## Pour le Review Focus du plan

- **Le premier `autoDispose` du dépôt** : l'écran doit `watch` le fournisseur, faute de quoi un `read` dans un geste le
  recrée vide ; le test du contrôleur l'écoute (`container.listen`) et vérifie qu'il se vide quand on cesse.
- **`startRun` rejoue les trois appels d'aujourd'hui, dans leur ordre** (`starter_deck_draft_screen.dart:97-105`) ; le mode de
  la run de debug se pose dans `startNewRun` (`run_controller.dart:393`), et rien ne s'intercale.
- **Le quota des neutres qui baisse** (A5) : les premières prises restent ; un test le dit, sur un registre de test.
- **Une carte se reconnaît à son `id`** : le registre de test et le vrai registre construisent des instances distinctes.
- **`icon` et `unit_*` exigés** : chaque test qui écrit le JSON d'un passif les reçoit (`passive_data_test.dart`), la fixture
  de l'éditeur `fixturePassive` gagne `icon` (`test/unit/content_editor/fixtures.dart:57-72`, sans quoi
  `entity_validator_test.dart:249`, `:250`, `:565`, `:573`, `:795` lèvent), et `_copyWith` les recopie — sinon `withMastery`
  perd l'icône.
- **Les deux tests d'`effectIcons`** (`referential_integrity_test.dart:140-160`, `:163-186`) changent ensemble : un nom ajouté
  sans lecteur, ou une icône de passif hors de la table, les rougit.
- **`entity_descriptor_test.dart:350-361` et `:490-491`** attendent des ensembles exacts.
- **Le portrait (P5, provisoire)** : `t = k × devicePixelRatio` (le `FittedBox`), arrondi à l'entier à 10 % près comme
  `BoardUnit.of` (`board_unit.dart:43-65`) ; net, le sprite se dessine sans lissage et se cale sur le pixel physique ;
  `BoardUnit.crispAt` (`board_unit.dart:69-72`) dit l'entier.
- **L'icône d'une signature** se lit par `EffectKind.of(effects.first)`, non par `effect.type` : Posture de Rage
  (`rage_form`) commence par un `apply_status` et doit donner l'icône de `status:might`, jamais l'icône d'aide.
- **L'infobulle de `UiCard` dans la scène mise à l'échelle** : elle s'ouvre dans l'`Overlay`, hors du `FittedBox`, à sa taille
  d'aujourd'hui.
- **`flutter gen-l10n`** après chaque retouche d'un ARB ; les fichiers générés de `lib/l10n/` étaient déjà modifiés dans
  l'arbre de travail le 02/12, hors du lot : à constater avant la première tâche.
- **Le tutoriel** : `ClassPassiveList` et `StarterDraft` gardent leur API ; `git diff main...HEAD -- lib/tutorial` est vide,
  commentaires compris (O1).
- **`SignatureTile`** : le dictionnaire, son seul lecteur restant, garde l'aspect d'aujourd'hui (la version détaillée).
- **Les cartes de passif à hauteur commune** : une description longue (Canalisation, 178 signes) tient dans une carte de 170
  de large ; la hauteur suit la plus haute, jamais moins de 400. La hauteur des cartes du Mage, avec la ligne de Maîtrise 0,
  se vérifie à l'écran.
- **Le total attendu de tests**, compté par le plan sur la base de 2284.
- **Le test de l'`autoDispose`** : `await container.pump()` après `sub.close()`, avant de constater le fournisseur vidé.
- **`HeroSelectionNotifier` est le premier contrôleur à lire `gameDataLoaderProvider`** : ses tests le surchargent avec un
  registre chargé.
- **`UiCard` à 94 et 100 de large** : la description tient sur quatre lignes ; l'infobulle s'ouvre hors du `FittedBox`.
- **`shipped_entities_round_trip_test.dart`** : l'aller-retour des fichiers livrés couvre `icon` et `mastery.unit_*`.
- **`passive_card_texts`** se teste sur un `AppLocalizations` réel par langue (`lookupAppLocalizations`).
- **`heroSelectPickHint`** est un `select` : `flutter gen-l10n` refuse `=3` à `=5` dans un `plural`. Son
  `@heroSelectPickHint` déclare `word` de type `String`, dans les deux ARB ; `pickCountWord` se teste aussi pour 1, 4 et 5.
- **Le test d'échelle prend la fenêtre maximisée** : 1920 × 953 au rapport 1, `k ≈ 0,93`, ×1 net ; 1536 × 737 au rapport
  1,25, `t ≈ 0,90`, à la limite des 10 % — la comparaison tient compte de `boardSnapEpsilon` (`board_unit.dart:12`).
- **La règle du portrait en disposition étroite** (§5) a son test : une zone de 156 au rapport 3 (lissé, ×2 physique
  déborderait) et le cas où il tient (160 au rapport 3, net).
- **L'en-tête de l'écran du boss** reste le même après le retrait d'`onBack`, du `Stack` et du `Padding` : un test manuel le
  vérifie.
- **M13 et M14 sur le web** : Edge maximisé en 1080p à 100 % et à 125 % ; `k` y est à mesurer (≈ 0,87 et ≈ 0,66, la
  barre du navigateur en moins) ; à 125 %, les faces de carte se jugent sur les valeurs des effets, non sur le titre.
- **Les pieds du portrait** se lisent par `spriteGroundMargin` (`sprite_metrics.dart:10`) et les dimensions de l'image, sans
  décoder ses pixels ; un test pur vérifie (119, 334) pour le Paladin (238 × 346).
