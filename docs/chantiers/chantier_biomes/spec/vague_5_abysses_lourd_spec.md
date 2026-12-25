# Vague 5 — `0.7.5` — les Abysses : fichier de lot

> Fichier de lot de la [fiche de la vague 5](../vague_5_abysses.md) ([README](../README.md) §6). **Poids : lourd — S1, S2, S3, S5, S6, S7.** Écrit le 25/12/2026 sur `feat/v0.7.5-abysses` (`b460481b`, 2 887 tests). Décisions acquises : M1 à M102 du [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md). **La vague se fait en continu** (P12) : M103 à M109 sont prises sur recommandation, avec leurs raisons et leurs options, au [fichier des décisions](vague_5_abysses_decisions_continu.md).
>
> **Deux parties.** Partie 1 : les règles des trois boss, l'œil du décor, et l'entrée du lieu. Partie 2 : l'écran des trois boss. **Des pistes parallèles sont à l'essai** (P16) : le §5 donne à chaque tâche ses fichiers, ses dépendances et sa piste.
>
> **L'invariant qui fixe l'ordre** : *tant que les Abysses ne sont pas entrées, rien ne change au jeu livré*. Aucun ennemi livré ne porte les mécanismes neufs.

---

## 1. L'intention

À l'acte 5, le héros passe « de l'autre côté » : une mer noire, un œil géant qui rôde à l'horizon, huit créatures jamais vues, quatre que la première boucle n'a pas pu montrer. Au bout, un boss parmi trois : le Reflet, qui rejoue ses dernières cartes contre lui ; la Tentatrice, qui vole une carte et retourne ses attaques ; le Passeur, dont la barque approche d'une rive à chaque tour. La boucle est complète : cinq actes, cinq lieux, et la Forêt ne remplace plus personne.

## 2. Les décisions

T : tranchée par les huit filtres. P : prise en continu, sous le numéro M cité.

### 2.1. Partie 1 — les règles, l'œil, le lieu

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| V1 | La forme en donnée | T | Aucun nom de boss dans le code. **Une part par phase**, `share` ; **quatre traits**, `mirror`, `theft`, `seduction`, `crossing` ; **deux effets de tête**, `reflect` et `betray` ; **un complément**, `steal_card` ; **un bloc d'allure**, `byHeroClass`. Tout ennemi peut les porter | 4, 5 |
| V2 | Les copies | T | Chaque clé neuve se relit par `toJson` et survit aux copies champ par champ : `effectiveIntentOf`, `withValue`, `withScaledFields`, `announcing`, `EnemyData._copy`, `copyWith` de l'instance. Même règle qu'à la vague 4, même faute à craindre | 4 |
| **Les paliers (M95, M99)** | | | | |
| V3 | `share` | T | Un pourcentage, à la racine (75) et sur chaque phase (100, 125) ; 100 sans la clé. Il multiplie ce que donnent les familles `hp` et `attack` des effets, des gestes et de la traversée, **avant le seul arrondi** : 3 → 5, 6, 8 à l'acte 5. Les PV max et les autres familles n'en suivent rien. **Le plancher d'un coup unique, la Puissance de frappe, prend la même part**, recalculée depuis `baseDamage` en un seul arrondi, jamais depuis la Puissance déjà arrondie : sans cela, un Baiser de 5 vaudrait 6, et le Reflet frapperait 14 au lieu de 13 à l'acte 10 | 4 |
| V4 | Le coup annoncé garde sa valeur | T | La part se lit **au tirage** et se fige avec l'intention : un palier franchi pendant le tour du héros ne vaut qu'au tirage suivant (B171, M96, M98). **Deux lectures, donc** : la part figée pour la seule intention annoncée ; celle de la phase actuelle pour tout le reste, la fiche et ce que le Reflet retient. Les trois boss passent de phase sans changer d'intention, et la Tentatrice garde son pas (`keepStep`) | 1 |
| **Les gestes (M96, M97)** | | | | |
| V5 | Une seule table | T | `gestures: {"damage", "armor", "might"}`, écrite dans `mirror` et dans `theft`, aux familles `attack`, `hp`, `attack`. **Le geste d'une carte se lit sur ses effets en vigueur, runes comprises, jamais sur son type** : un effet `damage`, un coup ; sinon `armor`, `heal`, ou un statut qui en donne à chaque tour (`armor_regen`, `hp_regen`), de l'Armure ; sinon, de la Puissance | 1, 4 |
| **Le Reflet (M96)** | | | | |
| V6 | `mirror` | T | `{"memory": [2, 3, 3], "gestures"}`, une mémoire par phase. Le porteur a pour seule intention `reflect` → `hero`, sans montant écrit | 4 |
| V7 | Ce qu'il retient | T | Chaque carte ou signature **jouée** pendant le tour du héros laisse son geste, noté dans `_afterCardPlayed`. Au tirage, l'intention prend les derniers, autant que la mémoire de la phase du moment, et la liste repart à vide. L'intention retient les gestes, jamais les cartes. Une carte séduite et refusée n'est pas jouée (M105) | 1, 4 |
| V8 | Ce qu'il renvoie | T | L'intention **effective** se déploie en un effet par geste, dans l'ordre des cartes, sans la borne des trois effets d'un fichier. La Puissance ne se pose pas en statut : **elle est déjà dans chaque coup annoncé**, quel que soit son rang (deux coups de 8 et une Puissance de 2 : deux coups de 10). La pastille dit donc ce qui tombera : **les coups d'un reflet ont tous la même valeur et se lisent en une seule pastille, « 10×3 »**, puis l'Armure, sans « +1 ». Le reflet a sa phrase à lui dans l'infobulle et dans la fiche. **Le signal de l'action se lit sur l'intention déployée** : un reflet ou une Trahison qui frappe s'élance comme un coup, sinon elle se couvre, sinon elle se renforce. Sans geste, il est « … il t'observe » et ne fait rien, ni élan ni son. Gelé, il perd ce qu'il devait renvoyer | 1 |
| **La Tentatrice (M97)** | | | | |
| V9 | `theft`, `steal_card`, `betray` | T | Le trait porte les gestes. Le Baiser : `damage` puis le complément `steal_card`. La Trahison : `betray`, dont la `value` écrite est le coup qu'elle donne **sans carte volée**. Refus : l'un des trois sans les autres | 4 |
| V10 | Quelle carte | **P** M104 | **La dernière carte jouée pendant le tour qui finit**, si elle n'est pas épuisée ; sinon celle d'avant, et ainsi de suite. Ni signature (elle n'a pas de pile), ni carte d'un tour précédent : ne rien jouer, c'est ne rien se faire voler. Elle se cherche dans toutes les piles (`takeCard`), une pioche de la phase ennemie pouvant l'avoir remélangée | 1 |
| V11 | Où elle vit | T | Sur l'instance du porteur, avec la carte, son geste et son coût. **Le coût est celui que la carte affiche au moment du vol**, runes comprises, au moins 1. Aucun test ne compte aujourd'hui les cartes hors des piles : T3 écrit l'invariant de combat, quatre piles, fosse et carte volée font le deck complet | 4 |
| V12 | Ce que vaut la Trahison | T | Le geste de la carte, arrondi, **fois son coût** ; un coup reste un seul coup. La Puissance est un statut ordinaire de **durée 2** : il vieillit à la fin de la phase où il naît et couvre exactement le Baiser suivant. Aucune règle neuve | 4 |
| V13 | Quand elle la rend | T | À la défausse : après la Trahison ; gelée ou annulée à la Trahison ; à sa mort, ou si elle quitte le plateau. Une seule sortie du code les écrit toutes | 1, 4 |
| **La Séduction (M97)** | | | | |
| V14 | `seduction` | T | `{"perPhase": [1, 1, 1], "chance": 10, "refusal": 50, "selfShare": 75}`. **La Séduction ne se stocke pas** : elle se calcule, la somme des charges jusqu'à la phase du porteur vivant, fois `chance`. Deux paliers d'un coup donnent donc leurs deux charges, et elle s'éteint seule à sa mort. L'écran la montre comme un statut du héros ; elle n'en est pas un | 4, 5 |
| V15 | Le tirage | T | Avant toute écriture, dans les deux chemins, carte et signature, si la carte a un effet `damage` : un jet pour la chance, un second pour l'issue, par le dé des intentions. La chance est celle **d'avant** la carte. Un seul tirage par carte, écho compris | 4 |
| V16 | Refusée | **P** M105 | Rien n'est payé, aucun effet ne joue. La carte va à la défausse, même si elle devait s'épuiser. **Elle n'est pas jouée** : ni passif, ni relique, ni compte du tour. Elle reste volable. **Une signature refusée part en recharge**, comme la carte part à la défausse | 1 |
| V17 | Retournée | **P** M105 | Le coût est payé, la carte part comme une carte jouée, et **tous ses effets sont remplacés par un coup sur le héros** : 75 % de ses dégâts affichés, Puissance et croissance comprises, tous coups additionnés, comptés une fois même sur un groupe ; la demie vers le haut, au moins 1. La source est la valeur que la carte écrit en main (`DisplayedEffectValue.inPlay`), effets des runes compris. Ni écho, ni remboursement de *Transfusion*. L'Armure l'absorbe, par le chemin ordinaire des dégâts du héros : *Ferveur* y répond, le journal le compte. Ni critique, ni Vulnérable, ni Foudre, ni statut. **C'est une carte jouée** pour les passifs et les reliques, tous les ennemis comptant comme manqués : rien ne se pose sur eux | 1, 6 |
| **Le Passeur (M98)** | | | | |
| V18 | `crossing` | T | `{"turns": [4, 3, 3], "fare": 1, "landing": {…}}`. La rame est l'intention écrite du porteur ; `landing` est une intention, nommée, que le tirage annonce quand la barque est à un cran de la rive. Le cran et la longueur de la traversée en cours vivent sur l'instance ; **la longueur neuve se lit à l'arrivée** | 4 |
| V19 | Qui avance | T | La barque avance quand la rame est jouée sans obole ; elle repart à 0 quand la rive a frappé. Gelé, elle ne bouge pas, et la rive reste annoncée | 1 |
| V20 | L'obole | **P** M106 | Prise **en premier à la fin du tour du héros**, avant les reliques et *Canalisation* : 1 mana s'il en reste, un porteur vivant qui va ramer, non gelé. Le tour retient alors la barque ; annoncée, la rive laisse sa place à la rame, à la part figée de l'annonce. **Une seule fonction finit le tour du héros** (obole, fin de tour de la run, défausse) ; l'écran, son seul appelant, ne les enchaîne plus lui-même. **L'aperçu de la réserve de *Canalisation* retire l'obole qui sera prise** : le « +n » affiché reste le n mis en réserve | 1, 4 |
| **Le décor, le lieu** | | | | |
| V21 | L'œil animé | **P** M107 | La planche se nomme d'après l'écran, `combat_anim.png` ; sa place, sa taille de pose et sa boucle s'écrivent dans `location.json`, sous `animations.combat`. L'une sans l'autre est une faute au chargement, comme une boucle vide, une pose hors de la planche ou un cadre hors du décor. **Qui réduit les animations voit le décor fixe** | 5, 6 |
| V22 | Le Reflet selon le héros | T | `byHeroClass` : pour chaque classe, corps, ombre et tête de carte, et la place du tourbillon, celle du [brief](../../../../art_src/sprites/reflet/boss/reflet_brief.md). Toutes les classes du jeu y sont, ou le chargement échoue. Lu en un seul point par le combat, la fiche, la carte du monde, le préchargement et les métriques des sprites | 4, 5 |
| V23 | La répartition | T | M92 à M94 à la lettre. Abysses : 2, 2, 3, 3, 2 ; Forêt : 7, 5, 3, 2, 2 | 1 |
| V24 | Le repli sur la Forêt (A9) | **P** M108 | **Retiré** : `loop.pending` et `loop.standIn` disparaissent, et tout biome de `loop.order` doit avoir son dossier. Une run sans biome, ou au biome inconnu, joue le premier de l'ordre | 5 |
| V25 | Les créatures. **La Stèle : exception à M93** | **D** M103 | Au fichier des décisions | 6 |
| V26 | Les valeurs des boss | T | M99. `baseDamage`, le plus petit coup unique : 4, 3 et 5. Aucun `critChance` | 1 |
| V27 | Les actes 6 et suivants | T | Rien n'est réglé, comme en M90 ; un banc donne les actes 5 et 10, et la boucle entière | 1 |

### 2.2. Partie 2 — l'écran

| # | Question | Cl | Choix — raison | Filtre |
|:---:|:---|:---:|:---|:---|
| V28 | Le Reflet | T | M100 et sa maquette. Le tourbillon, 24 images pour un demi-tour, à sa place sur chaque corps ; 2,4 s, puis 1,5 s, puis 0,8 s. Les grains noirs et le liseré violet sont des particules du code. **La boîte « Il retient »**, à sa gauche : autant de places que sa mémoire, remplies carte après carte du geste à venir, à la valeur du palier du moment | 1 |
| V29 | La Tentatrice | T | M97 et sa maquette. Le jeton « ♥ 10 % » sur chaque carte et chaque signature qui blesse ; la carte visée au-dessus de la défausse ; la carte volée à côté d'elle, avec ce qu'elle fera ; les deux cris ; la Séduction dans les statuts du héros | 1 |
| V30 | Le Passeur | T | M98 et sa maquette. La barque sur sa piste, le texte du compte, les deux pastilles quand la rive est là, « l'obole est prête » à l'orbe de mana dès que finir le tour la paierait. L'avertissement « mana restant » (B126) reste | 1 |
| V31 | Réduire les animations | T | Partout la même règle qu'en V21 : le tourbillon s'arrête, les particules ne naissent pas, la barque saute d'un cran à l'autre. L'information reste entière | 6 |
| V32 | Les mots | **P** M109 | Au fichier des décisions | 6 |

## 3. Ce qui ne doit pas changer

🔒 : le test garde une décision du propriétaire ; il ne se modifie qu'avec son accord.

| Invariant | Le test qui le garde (`test/unit/`) |
|:---|:---|
| L'intention annoncée se joue après un passage de phase, sauf `cutsIntent` | 🔒 `combat_controller_test.dart` |
| La fosse, le glas, la loi, les Contrats, les parties, la chute du Roi | 🔒 `pit_test.dart`, `toll_test.dart`, `contracts_test.dart`, `collapse_test.dart`, et les tests de la loi et des parties |
| Le sac et l'abri de la vague 3 | 🔒 leurs tests |
| *Canalisation* met en réserve le mana non dépensé, au plafond, quand aucun Passeur n'est là | les tests de `ManaReserve` et des passifs |
| Une signature entre en recharge et n'entre dans aucune pile | les tests de `playSignature` |
| Une carte refusée par ses coûts ou sa cible n'écrit rien | `combat_controller_test.dart` |
| Aucun ordre de boucle ne s'ouvre sur le dernier biome de la précédente | 🔒 `biome_rules_test.dart` (M21) |
| Chaque effet a sa famille, et chaque famille son effet | `encounter_rules_data_test.dart` |
| Les quatre piles se conservent | `deck_controller_test.dart` ; T3 écrit l'invariant du combat, fosse et carte volée comprises |
| Le « +n » de *Canalisation* affiché est celui mis en réserve | les tests de `ManaReserve` ; T5 y ajoute l'obole |

## 4. Les risques

1. **La carte volée perdue ou doublée** (T3) : rendue après la Trahison, au gel, à la mort par une carte, le Feu, le Poison, une marque, ou jamais si le combat finit. Un cas chacun, et l'invariant de conservation à chaque pas.
2. **Une carte séduite qui touche quand même** (T4) : l'écho, l'éclaboussure, un passif qui pose une charge, une relique, un vol de vie. Un cas chacun, carte et signature.
3. **L'obole prise deux fois, ou pour rien** (T5) : le porteur gelé, mort, ou absent ; l'aperçu de la réserve qui promet un mana de trop.
4. **Une part perdue ou comptée deux fois** (T1) : plancher du coup, annonce figée, intention effective.
5. **Le repli retiré trop tôt** (T9) : un lecteur du biome sans dossier. Prouvé par comparaison (P11).
6. **Trois ennemis dès le combat ordinaire, et la Foudre** (T8) : la Roue après un Élémentaire de foudre, la Méduse et la Stèle à côté d'un troisième. Le banc les mesure ; un écart se dit au compte rendu.
7. **Les pistes** (P16) : deux pistes ne touchent jamais au même fichier, sauf ceux que le §5 nomme.

**P11, un banc jetable** clôt les règles, avant l'entrée : des milliers de combats du jeu livré, par la version d'avant et par celle-ci, sur les mêmes graines, sans aucun écart. Un second, après T9, compare le lieu de chaque acte sur des milliers de runs : seule la place des Abysses change.

## 5. Les tâches

Chacune : ses tests d'abord, `dart analyze` propre, toute la suite verte, un commit. **Tests** : calculs, données, contrôleurs, sauvegarde ; jamais un écran, une position, une couleur, un texte affiché ni un chiffre livré (ADR-137). **Chaque champ neuf a, dans sa tâche, son test du JSON à l'intention effective d'un ennemi à l'échelle, et retour par `toJson`.** Les ennemis des tests sont des fixtures.

| Tâche | Dépend de | Où |
|:---|:---|:---|
| T1 → T2 → T3 → T4 → T5 → T5 bis → T6 | l'une de l'autre | la branche, une à la fois |
| T7 l'œil du décor | — | **piste `oeil`**, en même temps que T1 à T5 |
| T8 les huit créatures | — | **piste `creatures`**, en même temps ; copie jetable, rien n'est commité |
| T9 l'entrée des Abysses | T6, T7, T8 | la branche |
| T10 la base commune des écrans | T9 | la branche |
| T11, T12, T13 un écran par boss | T10 | **pistes `reflet`, `tentatrice`, `passeur`** |
| T14 les mesures, T15 le jeu lancé | T11 à T13 | la branche |

**Fusions** : une piste à la fois, `dart analyze` et toute la suite entre deux. **Un fichier appartient à une seule piste.** **Des fichiers partagés** que trois écrans devraient ouvrir, T10 fait d'avance tout le travail : elle y pose, pour chaque boss, un point d'accroche vide et son appel, dans `heros_draft_game.dart`, `state_sync_system.dart`, `enemy_card.dart`, `game_screen.dart` et `CombatHud`. Une piste ne remplit que ses propres fichiers neufs ; si elle doit toucher à un fichier partagé, elle n'y change que son accroche et le dit. Une piste ne touche à aucun ARB, à aucun fichier généré ni à `pubspec.yaml` : un texte qui manque se rend à l'orchestrateur.

### Faites, condensées (P5)

Le détail de chaque tâche, ses fichiers et ses tests, est à la version du fichier relue avant l'implémentation (`2c1cc6e8`).

| Tâche | Décisions | Commit |
|:---|:---|:---|
| T1 — la part d'un palier | V1 à V4 | `52169f04` |
| T2 — les gestes et le miroir | V5 à V8 | `fa9faf31` |
| T3 — le vol et la Trahison | V9 à V13 | `b40709d1`, `6a0fb51f` |
| T4 — la Séduction | V14 à V17 | `b20cbe52`, `6a0fb51f` |
| T5 — la traversée et l'obole | V18 à V20 | `99439b7c` |
| T5 bis — l'allure par classe | V22 | `55365e8c` |
| T6 — le banc jetable, `0.7.4` contre la vague | P11 | aucun écart ; rejoué sur `7f3aca15` |
| T7 — l'œil, piste `oeil` | V21 | `896096f4` |
| T8 — les huit créatures, piste `creatures` | V25 | entrées avec T9 |
| T9 — les Abysses en jeu, puis le retrait du repli | V23 à V26 | `ea6ed70d`, `e22cdae2` |
| T10 — la base commune des écrans, faite en piste, en même temps que T9 | V31, V32 | `2bd0dc7e` |
| T11 — l'écran du Reflet, piste `reflet` | V28 | `1f2d0b16` |
| T12 — l'écran de la Tentatrice, piste `tentatrice` | V29 | `edc9b276` |
| T13 — l'écran du Passeur, piste `passeur` | V30 | `a3495172` |
| T14 — les mesures | V27 | aux décisions, `0c459caa` |
| T15 — le jeu lancé | P13, P14 | le livret, `67f2f9b9` |
| Corrections, après la revue d'ensemble puis l'essai | — | `7f3aca15`, `8a285473` |

## 6. Les options écartées

- **Des valeurs écrites par palier** au lieu de `share` : 75 % d'une Armure de 2 ne s'écrit pas en entier.
- **Les vraies cartes rejouées par le Reflet** : écarté en M96.
- **La Puissance du Reflet en statut** : l'ordre des gestes la ferait valoir pour certains coups seulement, et la pastille mentirait.
- **La Séduction en statut sur le héros** : il faudrait la poser, la compter et la retirer à la mort ; le calcul dit la même chose.
- **La carte volée dans une cinquième pile du deck** : la sauvegarde et chaque pioche apprendraient une exception.
- **L'obole dans un trait du passif de la Mage**, ou réglée par l'écran : l'ordre dépendrait de l'appelant.
- **Le repli gardé comme garde-fou** : un chemin que rien ne joue et que nul test vivant ne prouve.
- **L'œil en vidéo ou en GIF** : une planche et sa boucle suffisent, et restent au pixel.
