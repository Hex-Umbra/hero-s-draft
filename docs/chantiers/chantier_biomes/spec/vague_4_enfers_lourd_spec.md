# Vague 4 — `0.7.4` — les Enfers : fichier de lot

> Fichier de lot de la [fiche de la vague 4](../vague_4_enfers.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S5, S6, S7.** Écrit le 23/12/2026 sur `feat/v0.7.4-enfers` (`4fbe1d5c`, 2 727 tests). Décisions acquises : M1 à M83 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). **La vague se fait en continu** (P12) : M84 à M90 sont prises sur recommandation, avec leurs raisons et leurs options, au [fichier des décisions](vague_4_enfers_decisions_continu.md).
>
> **Deux parties.** Partie 1 : les règles des trois boss, dans les données et la logique. Partie 2 : leur écran, puis l'entrée des Enfers. Les tâches de la partie 2 s'écrivent sur le code de la première.
>
> **L'invariant qui fixe l'ordre** : *la partie 1 ne change rien au jeu livré*. Aucun ennemi livré ne porte ses mécanismes. Les Enfers entrent ensuite d'un seul commit (README §6.4).

---

## 1. L'intention

À l'acte 4, le héros descend sous un soleil noir : six créatures neuves, six connues. Au bout, un boss parmi trois : le Cerbère, trois têtes à trancher dans l'ordre qu'on veut et qui enragent à chaque perte ; le Juge, qui interdit un type de cartes par tour et pèse les fautes ; le Marchand, qui tend un Contrat et le signe lui-même si on le refuse. La Forêt ne tient plus que les places 1 et 5 de la boucle.

## 2. Les décisions

T : tranchée par les huit filtres. P : prise en continu, sous le numéro M cité.

### 2.1. Partie 1 — les règles

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| F1 | La forme en donnée | T | Aucun nom de boss dans le code. **Un bloc d'ennemi**, `parts` ; **une cible d'effet**, `allies` ; **une condition**, `has_others` ; **deux clés d'intention**, `forbids` et `offers` ; **une clé d'intention liée à `perFault`**, `innocent` ; **deux champs d'un coup**, `perFault` et `perContract` ; **un trait**, `contracts`. Tout ennemi peut les porter | 4, 5 |
| F2 | Les copies | T | Chaque clé neuve se relit par `toJson`, et **survit aux copies champ par champ** : `effectiveIntentOf`, `withValue`, `withScaledFields`, `announcing`, `EnemyData._copy`, `copyWith` de l'instance. C'est la faute la plus fréquente des vagues 2 et 3 | 4 |
| **Les parties (M76)** | | | | |
| F3 | Le bloc `parts` | T | `{"members": [ids], "rage": n, "shout_fr", "shout_en"}`. Chaque membre est une espèce `summonedOnly` qui a ses intentions. Le porteur n'écrit ni `intents`, ni `maxHp`, ni `baseDamage`, ni `phases`, ni `traits`, ni `collapse` ; le registre lui donne pour `maxHp` la somme de ses membres, que lit le journal (à un point près du plateau, qui arrondit tête par tête : écart accepté). Refus : membre inconnu, en double, qui en fait venir d'autres ou qui porte lui-même `parts` ; moins de deux membres ; `rage` sous 1 ; cri absent | 4 |
| F4 | Le corps hors du plateau | T | À l'ouverture, le porteur cède sa place à ses membres, à son échelle (`_scaledLike`), marqués de son id. Il attend dans la même liste que l'ennemi tombé en pièces (`fallen`), sous un type commun : ce qu'ils partagent (qui le tient, quels ids sont brisés, « vaincu quand tous le sont », la victoire bloquée) ne s'écrit qu'une fois. **Seul l'ennemi tombé se relève** : `risesOnTurn`, le sablier et `withRisen` ne lisent que lui. **Un membre de `parts` n'est pas une pièce inerte** : il agit, sa fiche montre son intention, et rien de ce qui dit « pièce, donc n'agit pas » ne le lit. **Il prend `isBoss` du porteur** : une tête gèle comme le boss qu'elle est, au seuil des boss (M85) | 4, 5 |
| F5 | L'ordre d'action | T | Celui de `members` : Mordeuse, Veilleuse, Hurleuse. Le hurlement sert donc au tour suivant et l'Armure tient pendant le tour du héros, comme le script de M79 les compte. L'écran, lui, place les têtes par leurs images | 1 |
| F6 | `allies` | T | Tous les autres ennemis vivants du plateau, sans `select`, refusé. Deux lignes de tête : `armor` et `apply_status` (`might`). Un tel effet **ne fait pas de son lanceur un soutien** : la Hurleuse doit pouvoir être couverte par la Veilleuse. Sa Puissance peut être `fixed`, celle de la Hurleuse l'est (M79 : fixe à tout acte). Leurs familles s'écrivent dans `encounters.json` : `armor` → `hp`, `might` → `attack` | 1, 4 |
| F7 | Seule. **Exception à B171**, limitée à `has_others` | **D** M85 | `skipUnless: "has_others"` saute l'intention d'un cycle quand aucun autre ennemi ne vit. **Annoncée puis privée d'alliés avant les actions, elle est remplacée aussitôt** par la suivante du cycle ; pendant les actions, elle ne fait rien. `can_summon` ne change pas : annoncée, elle se joue | 1 |
| F8 | La rage | **P** M85 | Dans `cleanDeadEnemies`, une fois par membre perdu, à chaque membre encore en vie : `rage` de Puissance, 99 tours, sans échelle, source propre. Plusieurs pertes d'un coup s'ajoutent. Aucun survivant, aucun cri | 1 |
| F9 | Une mort, une récompense | T | Un membre brisé ne donne ni `onEnemyKilled`, ni récompense, ni entrée dans `defeatedEnemies` : c'est le porteur, au dernier, une fois | 1 |
| **La loi (M77)** | | | | |
| F10 | `forbids` | T | `"attack"` ou `"skill"`, sur une intention. La loi est celle de l'intention **annoncée** : rien d'autre à retenir, et un porteur gelé la garde. Elle n'empêche rien | 1, 5 |
| F11 | Compter une faute | T | Dans `_afterCardPlayed`, seul point commun aux cartes et aux signatures : un de plus pour chaque ennemi vivant dont l'intention, **lue avant la carte**, interdit ce type. Le compte vit sur l'instance. Un effet répété ne passe là qu'une fois | 4 |
| F12 | `perFault` | T | Sur un `damage` → `hero`, lu à chaque instant comme `perBuried`, à la famille `attack` : arrondi d'abord, multiplié ensuite (2 → 4, 4 → 7 à l'acte 4). **Un nombre, ou une liste d'un nombre par phase**, lue par la phase **actuelle du porteur** et non par l'intention retenue : une Sentence déjà annoncée prend le nouveau prix au passage des 50 % sans que l'intention change (M77 et B189 tiennent ensemble). La même liste s'écrit dans la racine et dans la phase. Refusé sans aucun `forbids` chez l'ennemi, ou si la liste n'a pas la longueur des phases | 1, 5 |
| F13 | La remise à zéro | T | Quand le coup qui porte `perFault` est résolu, après lui. Gelé, il ne l'est pas : les fautes restent | 1 |
| F14 | `innocent` | **P** M86 | `{"statusId", "value", "duration", "shout_fr", "shout_en"}`, sur une intention à `perFault` seulement. Le coup résolu sans faute, le lanceur prend ce statut, hors échelle. **`duration` 3** : le statut vieillit à la fin de la phase où il naît ; il couvre ainsi deux tours entiers du héros. **Une innocence nouvelle remplace la sienne, sans s'y ajouter** : la Sentence suivante tombe pendant que la première court encore, et deux de suite doubleraient les dégâts que M79 n'a pas comptés. Pas d'innocence si le coup tue le héros | 1 |
| **Les Contrats (M78)** | | | | |
| F15 | Le trait `contracts` | T | `{"debt", "list": [...]}`, dans l'ordre où ils s'offrent. Un contrat : `id`, `name_fr`, `name_en`, `hero` et `bearer`, un gain chacun, et ses trois images (F28). Gains du héros : `might`, `mana`, `heal` (en % des PV max) ; du porteur : `might`, `hits`, `heal`. Refus : liste vide, id en double, gain inconnu ou sous 1, `offers` sans le trait ou l'inverse, `hits` sans aucun `perContract` | 4 |
| F16 | Où vit l'offre | T | **Sur l'instance du porteur, jamais dans le deck** : le contrat offert, ceux que le héros a signés, ceux que le porteur a signés, le rang du prochain. La main pleine, la défausse, la pioche, la fosse et la sauvegarde n'en savent rien, et tout s'éteint avec le porteur. L'écran l'ajoute à la main | 4, 5 |
| F17 | Quand il s'offre | T | À l'ouverture du tour du héros ; au premier tour, à la fin d'`initializeCombat`, comme la carte marquée (la scène ouvre le tour avant de poser les ennemis). Si l'intention annoncée porte `offers`, une fois par tour. Un passage sous 50 % en cours de tour n'offre donc rien avant le suivant, et le rang ne revient jamais en arrière | 1 |
| F18 | Signer | **P** M87 | Un geste à part, gratuit, au tour du héros seulement. **Ce n'est pas jouer une carte** : ni relique, ni passif, ni glas, ni faute, ni compte du tour. Force : +5 Puissance, 99 tours, sans échelle. **Mana : +1 aussitôt**, puis à chaque début de tour. Sang : 15 % des PV max, par le soin ordinaire. Mana et soin passent par `StatGains`, avec une source à eux | 1, 6 |
| F19 | Refuser | T | Quand l'intention du porteur est résolue avec une offre encore ouverte, **après ses effets**, il la signe : `might` (sans échelle, 99 tours), `hits` ou `heal` (part de ses PV max). Gelé : l'offre s'éteint, personne ne signe, le rang avance. Rien si le héros vient de mourir | 1 |
| F20 | `perContract` | T | `true` sur un `damage` → `hero` : un coup de plus par contrat à `hits` que le porteur a signé. Le petit coup le porte, dans la racine et dans la phase | 5 |
| F21 | La dette | **P** M87 | Dans `closeEnemyPhase`, après le Feu et le Poison du héros : `debt` à la famille `attack` (4 → 7), par contrat signé et porteur vivant. Une perte de PV : ni Armure, ni *Ferveur*, ni relique ; elle peut tuer, et entre au journal hors du pic, comme le Poison. Elle prend dès le tour de la signature. **Seule, elle suffit à marquer le temps** que la scène donne à une blessure de fin de tour ; elle ne se prend pas si le Feu ou le Poison vient de tuer le héros | 1 |
| F22 | La mort du porteur | T | Ses dettes, le mana et la Puissance qu'il a donnés partent avec lui, dans `cleanDeadEnemies`. **La Puissance se retire par sa source** : celle qui vient d'ailleurs reste. Le soin reste | 1 |

### 2.2. Partie 2 — l'écran, les Enfers

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| F23 | Le corps du Cerbère | T | Il tient le centre de l'arc comme un boss. Ses membres ne sont pas sur l'arc : leurs images ont **le cadre du corps** (505 × 480) et se posent sur ses pieds, à son échelle. Une tête tranchée part avec son ombre | 4, 5 |
| F24 | Les trois piles | T | M76 : une barre et une pastille au-dessus de chaque tête, à la largeur d'une barre d'os ; ses statuts au-dessus. En haut de l'écran, le nom seul. Chaque tête se touche par son masque | 1 |
| F25 | La loi et les sceaux | T | M77 : « Interdit : Compétences » au-dessus du Juge, un sceau rouge ✕ sur chaque carte interdite de la main **et sur chaque signature interdite**. La Sentence annoncée monte à chaque faute | 1 |
| F26 | La balance | T | M81 et sa maquette `melange_*` : violette, autour du héros, fléau au-dessus de sa barre, plateaux à ±245 px, droite à 0 faute, penchée à 1, au plus bas dès 2 ; « 1 faute » à côté du plateau de droite. Dessinée par le code ; elle glisse d'un cran à l'autre | 1, 6 |
| F27 | La carte Contrat | **P** M88 | M83 : le parchemin sans cadre, à la fin de la main, plus une carte de plus pour l'éventail. Le glisser ou le toucher comme une carte sans cible le signe. Au survol, ce que gagne le Marchand s'il est refusé. Non signé à la fin du tour, il quitte la main vers lui | 1 |
| F28 | Les images des Contrats | **P** M88 | Exportées sans texte par les générateurs des maquettes validées, dans le dossier du Marchand : la carte, la feuille claire du héros, la feuille grise du porteur, une de chaque par sorte. Le jeu écrit le nom, le gain, la dette, « ×2 » et les titres | 1 |
| F29 | Les suspendus | T | M82 : ceux du héros à gauche, la dette totale dessous ; les siens à droite, « Signés par lui » | 1 |
| F30 | La répartition | T | M73 à la lettre : `hell` ajouté aux six existants. Avec M74 : 3, 2, 3, 2, 2 | 1 |
| F30 bis | La boucle | T | `hell` sort de `loop.pending` dans le commit d'entrée : les actes 4 et 9 jouent les Enfers, la Forêt ne garde que les places 1 et 5. `abyss` y reste | 1 |
| F31 | Les valeurs des boss | T | M79. `baseDamage`, le plus petit coup unique : 4 pour chaque tête, 5 pour le Juge et le Marchand. Aucun `critChance` | 1 |
| F32 | Créatures | **P** M84 | Au fichier des décisions | 6 |
| F33 | Les mots | **P** M89 | Au fichier des décisions | 6 |
| F34 | Les actes 6 et suivants | **P** M90 | Rien n'est réglé dans cette vague : les valeurs de M79 suivent les courbes. Le banc de la partie 2 mesure l'acte 9 | 1 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Le test qui le garde (`test/unit/`) |
|:---|:---|
| La chute du Roi exhumé, ses os, son relèvement, sa récompense | 🔒 `collapse_test.dart` |
| La fosse, le glas | 🔒 `pit_test.dart`, `toll_test.dart` |
| Un soutien n'est jamais l'allié d'un autre soutien | 🔒 `support_rules_test.dart` |
| L'intention annoncée se joue après un passage de phase, sauf `cutsIntent` | 🔒 `combat_controller_test.dart` |
| Une invocation annoncée se joue même si la place manque | 🔒 `combat_controller_test.dart`, `summon_test.dart` (B171) |
| Le Feu puis le Poison du héros, une fois par phase, sur l'Armure restante | 🔒 les tests de M60 |
| Un combat fini n'ouvre plus rien ; un héros mort ne rejoue pas | `combat_controller_test.dart`, `summon_test.dart` |
| Chaque effet a sa famille, et chaque famille son effet | `encounter_rules_data_test.dart` |
| Une carte Statut ne se joue pas | aucun aujourd'hui (`effect_resolver.dart`) : T4 l'écrit |
| La sauvegarde ne connaît ni contrat ni combat | aucun aujourd'hui : T4 écrit que le deck sauvé ne garde rien d'un contrat |

## 4. Les risques

1. **Un combat du Cerbère qui ne finit pas, ou qui récompense trois fois** (T2) : la dernière tête tombe par une carte, une carte de zone, le Feu, le Poison, une marque, une signature. Un cas chacun.
2. **Une clé perdue par une copie** (F2, T1 à T4) : chaque champ neuf a un test qui part du JSON et lit l'intention **effective** d'un ennemi à l'échelle.
3. **La dette jouée deux fois, jamais, ou après la mort du Marchand** (T4) : la scène joue `closeEnemyPhase`, puis `endEnemyTurn` ; même garde que M60.
4. **La liste `fallen` lue comme « va se relever »** par un appelant oublié (T2) : tous ses lecteurs sont recensés, écran compris.
5. **Les Enfers font échouer le chargement** (partie 2) : essai d'abord dans une copie jetable (P8).
6. **Les rencontres à plusieurs porteurs de Feu** (partie 2) : Slime de braise, Chien, Élémentaire de feu. Le banc les mesure aux actes 4 et 9 ; un écart se dit au compte rendu, il ne se règle pas en silence.

**P11, un banc jetable** clôt la partie 1 : des milliers de combats du jeu livré, joués par la version d'avant et par celle-ci sur les mêmes graines, sans aucun écart.

## 5. Les tâches

Chacune : ses tests d'abord, `dart analyze` propre, toute la suite verte, un commit. **Tests** : calculs, données, contrôleurs ; jamais un écran ni un chiffre livré (ADR-137). **Chaque champ neuf a, dans sa tâche, son test du JSON à l'intention effective d'un ennemi à l'échelle, et retour par `toJson`** (risque 2). Les ennemis des tests sont des fixtures.

### Partie 1

**T1 — Aider tous les autres** (F1, F2, F6, F7). `enemy_intent.dart`, `enemy_instance.dart`, `support_rules.dart`, `enemy_effect_strategies.dart`, `combat_controller.dart`, `encounters.json`, `encounter_rules_data.dart` (qui refuse aujourd'hui toute cible de famille autre que `ally`), `intent_texts.dart`, l'éditeur de contenu, ARB. Tests : l'Armure et la Puissance vont à tous les autres vivants, jamais au lanceur ; un soutien ordinaire en reçoit ; `fixed` ne grandit pas ; `has_others` saute l'intention quand il est seul, la remplace quand il le devient au tour du héros, la laisse sans effet pendant les actions ; `can_summon` inchangé ; les refus.

**T2 — Les parties** (F3 à F5, F8, F9 ; *à risque*). `enemy_data.dart`, un modèle neuf du bloc, le registre et ses contrôles (`resolveSummons`), `fallen_enemy.dart`, `combat_state.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `collapse_rules.dart`, `encounter_system.dart`, `state_sync_system.dart`, `status_readout.dart`, `enemy_sheet_panel.dart`, `enemy_sheet_view.dart`, `debug_actions.dart` (leurs lectures de `fallen`), l'éditeur de contenu, le journal. Tests : l'ouverture pose les membres dans l'ordre, à l'échelle du porteur ; les six fins du risque 1, chacune avec une seule victoire et une seule récompense ; l'excès de dégâts est perdu ; la rage, une perte, deux d'un coup, aucune au dernier ; une tête gèle au seuil des boss ; un membre brisé ne déclenche pas `onEnemyKilled` ; rien ne se relève ; les refus.

**T3 — La loi** (F10 à F14). `enemy_intent.dart`, `enemy_data.dart`, `enemy_instance.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `intent_texts.dart`, `encounters.json`, `encounter_rules_data.dart`, l'éditeur, ARB. Tests : une faute par carte et par signature du type interdit, à 0 de mana comprise ; aucune pour un Pouvoir ; l'annonce monte aussitôt ; le prix change au passage de phase pour les fautes déjà comptées, l'intention annoncée restant la même ; la remise à zéro après le coup ; gelé, la loi compte et les fautes restent ; l'innocence, sans jouer comprise ; le statut couvre deux tours entiers du héros et pas le troisième (🔒) ; deux innocences de suite : la valeur reste celle écrite, la durée repart ; les refus.

**T4 — Les Contrats** (F15 à F22 ; *à risque*). `enemy_trait.dart`, `enemy_data.dart`, `enemy_instance.dart`, `combat_controller.dart`, `turn_phase_manager.dart`, `run_controller.dart`, `run_journal_controller.dart`, `encounters.json`, `encounter_rules_data.dart`, `status_readout.dart`, l'éditeur, ARB. Tests : l'offre au premier tour, puis selon `offers`, une fois par tour, dans l'ordre, main pleine comprise ; les trois gains du héros et leur moment ; signer ne compte ni comme carte, ni pour une relique, un glas, une loi ; les trois refus, qui comptent au tour suivant ; gelé, personne ne signe ; la dette à travers l'Armure, dès le premier tour, une fois par phase, mortelle, sans *Ferveur*, absente si le Poison a déjà tué, et qui suffit seule à dire que le héros a été blessé ; deux contrats de même sorte ; tout s'éteint à la mort du porteur, mais la Puissance venue d'ailleurs reste ; le deck n'en garde rien ; les refus du chargement.

**T5 — Le banc jetable** (P11), hors du dépôt : aucun écart sur le jeu livré.

### Partie 2

Écrite le 23/12 sur le code de la partie 1. **Les Enfers entrent d'abord** (T6), d'un seul commit : chaque écran se juge ensuite dans le vrai combat, à l'acte 4, par le menu de debug.

**T6 — Les Enfers en jeu** (F30 à F33, F28 pour les images ; risques 5 et 6). D'abord dans une copie jetable (P8), puis README §6.4, points 1 à 6. `assets/data/locations/hell/`, six créatures, trois boss, trois têtes `summonedOnly`, `encounters.json`, les six existants, `pubspec.yaml` par `sync_assets`, l'outil d'export des Contrats dans `art_src/tools/`, les briefs et l'index de l'art, les tests qui comptent. Tests : ceux du chargement et de la répartition, relevés ; aucun sur une valeur. Un banc jetable donne les rencontres des actes 4 et 9.

**T7 — Les têtes à l'écran** (F23, F24 ; *à risque*). Un composant du corps et un de tête, sur le modèle de `bone_card.dart` ; `state_sync_system.dart`, `layout_system.dart`, `boss_card.dart`, `boss_bar_layout.dart`, `combat_visual_system.dart`. Une tête tranchée part, son cou apparaît, la rage se lit ; le corps s'efface à la dernière. Chaque pile reste lisible aux deux tailles d'écran, sans en couvrir une autre. Tests : la géométrie des piles (aucun chevauchement, dans l'écran).

**T8 — La loi à l'écran** (F25, F26). Le libellé, les sceaux sur les cartes et les signatures, la balance dessinée par le code. L'infobulle du Maillet dit ce que coûtera une faute, celle de la Sentence ce que rapporte l'innocence. Tests : l'angle et la place des plateaux selon les fautes.

**T9 — Les Contrats à l'écran** (F27 à F29). La carte parchemin au bout de l'éventail, son geste, son infobulle, son départ vers le Marchand ; les feuilles suspendues des deux côtés, la dette totale. Rien ne passe par le deck. Tests : la géométrie de l'éventail avec une carte de plus, et des suspendus jusqu'à trois sortes de chaque côté.

**T10 — Le jeu lancé** : `flutter build web`, les trois boss jusqu'à la victoire, les six créatures, acte 4 puis acte 9, écran large et 1000 × 460, sans exception.

## 6. Les options écartées

- **Un code par boss** : contre « un mécanisme est une donnée ».
- **Le corps du Cerbère en quatrième ennemi du plateau, intouchable** : chaque règle de ciblage, de zone et de victoire devrait l'ignorer.
- **Une liste à part pour le corps**, à côté de `fallen` : la victoire et le compte des pièces s'écriraient deux fois.
- **Le Contrat en `CardInstance` dans la main** : la défausse, la pioche, la limite de main, la fosse et la sauvegarde apprendraient toutes une exception.
- **Un trait « juge »** qui porterait la loi tour à tour : l'intention annoncée le dit déjà.
- **Un compte de tours pour l'innocence** : la durée d'un statut suffit.
