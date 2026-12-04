# Les effets visuels pilotés par les données — un « graphe d'effets » en JSON

**Date** : 2026-12-04 · **Auteur** : Claude (Opus 5.5) · **Statut** : 🔍 exploration, **rien n'est tranché**.

Le propriétaire a demandé s'il existait, pour Flame, un équivalent au système de particules de Unity ou
à son VFX Graph, pour donner un effet d'attaque propre à une carte ou à une signature. Il a ensuite
demandé un brainstorm et choisi de **sauter les questions** : toutes les orientations de ce document
sont donc des **choix de Claude**, récapitulés au §10 pour qu'il les valide ou les renverse. Les
questions qui lui reviennent sont au §9.

---

## 1. Pourquoi

### 1.1 Ce que Flame offre, et ce qu'il n'offre pas

Il n'existe pour Flame **aucun éditeur** comparable à celui de Unity : on ne règle pas un émetteur en
direct dans une fenêtre, et on ne branche pas de nœuds. Les briques existent, mais elles s'assemblent
dans le code :

- l'**API `Particle`** de Flame (`Particle.generate`, `AcceleratedParticle`, `MovingParticle`,
  `ComposedParticle`, `SpriteAnimationParticle`…), **déjà utilisée** par le jeu
  ([card_animator.dart:46](../../lib/game/components/visual_effects/card_animator.dart));
- les **planches d'animation** jouées par un `SpriteAnimationComponent`, la méthode naturelle d'un jeu
  en pixel art ;
- `flame_rive` (des *state machines* visuelles, mais un rendu vectoriel lissé), `flame_lottie`
  (After Effects), `flame_spine` (éditeur payant), et les shaders GLSL de Flutter
  (`FragmentProgram`). Aucun ne colle à la direction artistique pixel art sans friction.

L'équivalent réaliste d'un VFX Graph est donc **un graphe écrit en données** : c'est l'objet de ce
document.

### 1.2 Ce qui existe aujourd'hui : trois chemins, rien de partagé

| Ce qui se joue | Où se décide l'effet | Ce que voit le joueur |
|:---|:---|:---|
| Une **carte** | Un `switch` sur le champ `animation` ([card_animator.dart:185](../../lib/game/components/visual_effects/card_animator.dart)) | 7 clés pour 4 séquences ; toute carte `melee` produit le même `SlashEffect` rouge (`:322`) ; une faute de frappe retombe en silence sur `melee` |
| Une **signature** | **L'écran Flutter**, qui appelle directement l'animation du héros ([game_screen.dart:535](../../lib/ui/screens/game_screen.dart)) | Le héros s'élance ou affiche une icône, et rien n'arrive sur la cible |
| Une **intention ennemie** | La boucle du tour ennemi ([heros_draft_game.dart:1275](../../lib/game/heros_draft_game.dart)) | Un élan pour une frappe, une icône sinon, avec des délais fixes |

À côté, des effets écrits sur mesure : `SlashEffect`, `ShieldDome`, `FireBurst` et `Fireball` (la vague
de Feu), `FrostShell`, `RibbonTrail`, les croix de soin.

L'[audit animations du 25/07](25-07-2026_animations_juice_analysis_Opus5.md) avait relevé l'essentiel
(B1, B3, B5, C1, C3, C4) et proposait, en C4, un **registre Dart** indexé par l'id de la carte. Ce
document va un cran plus loin : **le registre en données**, comme tout le reste du jeu, et comme le
fait déjà l'audio avec les `moments` d'`audio.json`.

### 1.3 Pourquoi maintenant

L'audit notait qu'avec 23 cartes, une passe « un effet par carte » restait réaliste. Le jeu compte
aujourd'hui 58 fichiers de cartes, 6 signatures et 17 ennemis, et le chantier du bestiaire en ajoute
à chaque vague. Chaque ajout reçoit le même élan et la même entaille, et reste à reprendre plus tard.
Plus la fondation arrive tard, plus le rattrapage coûte.

---

## 2. L'idée en une phrase

**Une bibliothèque de primitives visuelles écrites une fois en Dart (les « nœuds »), et des séquences
en JSON qui les composent sur une ligne de temps (le « graphe »).** Une nouvelle combinaison est un
fichier ; seule une nouvelle primitive demande du code.

---

## 3. Objectifs, non-objectifs, anti-objectifs

**Objectifs**

- **O1** — Chaque carte, signature et intention ennemie *peut* avoir son effet propre, sans une ligne
  de code.
- **O2** — **Symétrie** : le même vocabulaire sert au héros et aux ennemis. Une séquence parle de
  *lanceur* et de *cible*, jamais de « héros » ou d'« ennemi ».
- **O3** — **Repli garanti** : une entité sans effet propre garde l'effet de sa famille. Aucune ne
  reste sans visuel.
- **O4** — Une faute de frappe **fait échouer le chargement**, au lieu de retomber en silence sur
  `melee` (fin de l'audit C3).
- **O5** — La séquence déclare **l'instant de la frappe** : les nombres flottants et les sons de
  conséquence tombent à ce moment-là, comme aujourd'hui avec `onImpact`.

**Non-objectifs de la première version**

- Pas d'éditeur visuel à la Unity, et pas de nœuds logiques (conditions, boucles, variables) : une
  séquence est une ligne de temps, pas un programme.
- Pas de migration de la vague de Feu, des ticks de statut, de la mort d'un ennemi, ni des écrans hors
  combat.
- **Pas de son dans les séquences** : l'audio garde ses `moments`. La séquence dit seulement quand
  tombe la frappe.
- Pas de variante selon l'évolution d'une signature, la forge ou la rareté (la porte reste ouverte,
  §8).

**Anti-objectifs** — ce qui ferait de ce chantier un échec, même s'il fonctionne :

- un JSON qui devient un langage de programmation ;
- une **régression visible** le jour de la bascule : la première phase doit être invisible au joueur ;
- de la **logique de jeu dans une séquence** : une séquence ne lit ni n'écrit l'état du combat. Elle
  reçoit des positions, une couleur et une magnitude, rien d'autre ;
- des effets lisses et flous qui jurent avec le pixel art (à trancher, §9).

---

## 4. Le modèle

### 4.1 Où vivent les fichiers

```
assets/data/
├── vfx_defaults.json          # plat : l'effet de chaque famille, comme les moments d'audio.json
├── vfx/<id>.json              # une séquence ; le nom du fichier est l'id
└── vfx/sheets/<id>.png        # une planche : bande horizontale d'images carrées,
                               #   lue au manifeste d'assets, sans JSON
```

- Une séquence est une entité comme les autres : une `EntitySource` sur `vfx/*.json`, un id en
  `snake_case`, couvert par `entity_id_convention_test.dart`.
- Une planche se lit au manifeste, comme les marques de tier. Son nombre d'images se déduit de ses
  dimensions (largeur ÷ hauteur), ce qui évite tout fichier d'accompagnement. Sa cadence se règle
  dans l'étape qui la joue.
- `vfx/*.json` et `vfx/sheets/*.png` n'ont pas le même nombre de segments : le motif du chargeur les
  sépare sans ambiguïté. `tool/sync_assets.dart` doit déclarer les deux dossiers.

### 4.2 Qui pointe vers quoi

Un champ optionnel `"vfx": "<id>"` apparaît à trois endroits :

- dans une **carte** ;
- dans une **signature** (`classes/<id>/skills/<id>.json`) ;
- dans une **intention ennemie** (`enemies/<id>/enemy.json`, au niveau de l'intention), et au niveau de
  l'**ennemi** lui-même, comme effet par défaut de ses frappes. Une araignée mord à chaque frappe sans
  le répéter dans chaque intention.

La **chaîne de résolution** est une fonction pure, testée :

| Ce qui se joue | 1 | 2 | 3 | 4 |
|:---|:---|:---|:---|:---|
| Carte ou signature | son `vfx` | sa famille `animation` dans `vfx_defaults.json` | `default` | — |
| Intention ennemie | le `vfx` de l'intention | le `vfx` de l'ennemi (frappes seulement) | sa famille par `EnemyActionCue` (`strike`, `guard`, `empower`, `frozen`) | `default` |

`vfx_defaults.json` reprend la forme des `moments` d'`audio.json` :

```json
{
  "schemaVersion": 1,
  "cards":   { "default": "card_melee",
               "byAnimation": { "melee": "card_melee", "magic": "card_magic", "buff": "card_buff",
                                "fire": "card_fire", "ice": "card_ice",
                                "lightning": "card_lightning", "poison": "card_poison" } },
  "intents": { "default": "enemy_strike",
               "byCue": { "strike": "enemy_strike", "guard": "enemy_guard",
                          "empower": "enemy_empower", "frozen": "enemy_frozen" } }
}
```

Le champ `animation` des cartes devient du même coup **validé** : une clé absente de `byAnimation` est
une faute de chargement.

### 4.3 Une séquence

```json
{
  "id": "smite_holy",
  "steps": [
    { "at": 0.00, "do": "actor_move", "preset": "anticipate", "distance": 40, "duration": 0.10 },
    { "at": 0.10, "do": "actor_move", "preset": "to_target", "duration": 0.15 },
    { "at": 0.25, "do": "flipbook", "sheet": "holy_column", "on": "target", "fps": 14, "scale": 1.2 },
    { "at": 0.30, "do": "impact" },
    { "at": 0.30, "do": "particles", "on": "target", "count": 18, "life": 0.6,
      "speed": [60, 160], "angle": [-120, -60], "gravity": 200,
      "colors": ["gold", "#FFFFFF"], "shape": "pixel", "size": [2, 4] },
    { "at": 0.30, "do": "shake", "on": "target", "strength": "magnitude" },
    { "at": 0.30, "do": "flash", "on": "target", "color": "gold", "duration": 0.08 }
  ]
}
```

Les règles :

- **`at`** est l'instant de départ de l'étape, en secondes depuis le début. Deux étapes au même `at`
  jouent ensemble : c'est tout le « graphe ».
- La séquence **finit** quand sa dernière étape finit. Le moteur le calcule, personne ne l'écrit.
- **`impact` apparaît exactement une fois** (validé au chargement). C'est lui qui déclenche
  `onImpact`.
- **`on`** désigne un rôle : `caster` (le lanceur), `target` (la cible), `cast_point` (le point de
  lancer, aujourd'hui le px de référence (960, 570)) ou `screen`. Sur une cible multiple, une étape
  `on: target` se **duplique sur chaque cible**, comme l'entaille de zone d'aujourd'hui. Une
  évolution comme *Rayonnement*, qui fait passer *Châtiment* à tous les ennemis, en hérite donc sans
  rien changer.
- Les distances sont en **px de référence** du plateau (`boardUnit`), pour suivre l'échelle de l'écran
  comme tout le reste.
- **Couleurs** : un code hexadécimal, ou un **jeton**. `element`, `class` et `rarity` désignent la
  couleur de l'entité jouée ; un nom (`gold`…) désigne une teinte de la palette unique.
- **`magnitude`** vaut `dégâts / PV max` de la cible (audit B4). Elle peut piloter un nombre ou une
  intensité, pour qu'un coup à 40 ne ressemble plus à un coup à 5.

### 4.4 Les primitives de la première version

| `do` | Ce que ça fait | Ce qui existe déjà |
|:---|:---|:---|
| `actor_move` | Déplace l'**acteur** selon un préréglage (`anticipate`, `to_target`, `rise`, `dash`, `pulse`, `vanish`) | Les `MoveEffect` du `CardAnimator`, `dashAnimation` |
| `projectile` | Du lanceur à la cible, avec une planche ou une traînée de particules, en ligne ou en arc | `Fireball`, `RibbonTrail` |
| `flipbook` | Joue une planche sur un ancrage, à une échelle relative à la silhouette | **Nouveau** (`SpriteAnimationComponent`) |
| `particles` | Un émetteur paramétré : nombre, durée de vie, vitesse, angle, gravité, couleurs, forme (`pixel`, `circle`, `cross`, `sheet`), taille | L'API `Particle`, déjà utilisée |
| `effect` | Un effet Dart nommé, avec ses paramètres : `slash`, `shield_dome`, `fire_burst`, `frost_shell`… | Tous les effets sur mesure actuels |
| `shake`, `flash`, `hitstop` | Secousse d'une entité ou de l'écran, éclair de teinte, gel de l'image | La secousse d'entité ; le reste vient de P-07 |
| `icon` | Une `EffectIcon` au-dessus de la pile | La réaction des ennemis qui se protègent ou se renforcent |
| `impact` | L'instant de la frappe | Le callback `onImpact` |

L'**acteur** dépend de ce qui se joue : la carte pour une carte, le sprite du héros pour une
signature, le sprite de l'ennemi pour une intention. C'est la symétrie de l'objectif O2.

`effect` est la **porte de sortie** : ce qu'aucune primitive n'exprime s'écrit en Dart, une fois, puis
se compose en JSON comme le reste. C'est aussi par là que les effets actuels entrent dans le système
sans être réécrits.

### 4.5 Le contrat avec le combat

- **L'état est déjà appliqué quand l'animation part** (le commentaire de
  [heros_draft_game.dart:753](../../lib/game/heros_draft_game.dart) le dit). Rien ne change :
  `onImpact` rend les coups en attente, la fin de séquence retire la carte et résout les morts.
- **Les signatures passent par le jeu**, comme les cartes passent par `tryPlayCard`, au lieu que
  l'écran Flutter commande lui-même l'élan du héros. L'interface cesse de piloter directement une
  animation Flame, ce que demande la séparation des couches de `CLAUDE.md`.
- **Le tour ennemi** attend aujourd'hui un délai fixe après l'élan (`combatDelayEnemyDashMs`, 200 ms).
  Il devra attendre la frappe de la séquence, puis sa fin. Garder le délai fixe comme minimum, ou
  non, est une décision de construction ; le rythme du tour ennemi relève de P-07 (audit J4).

### 4.6 Où vit le code (proposition)

- `lib/models/data/vfx_data.dart` : la séquence, ses étapes, la lecture et la validation ; branché dans
  `loadGameDataRegistry`.
- `lib/game/systems/vfx_resolution.dart` : **pur** ; résout l'id d'une entité et calcule la ligne de
  temps (instant de frappe, fin).
- `lib/game/services/vfx/` : le **lecteur** Flame et ses primitives. Il ne fait que poser des
  composants, il ne décide de rien.
- **Les tests** (règle D77 : des calculs, pas d'écrans) couvrent la lecture, les fautes de
  validation, la chaîne de résolution et la ligne de temps ; `real_bundle_load_test` couvre les vrais
  fichiers. Le rendu va au cahier de test manuel.

---

## 5. Les planches et le pixel art

- Une planche se dessine dans **Aseprite**, sur la même grille de pixels que les sprites, puis
  s'exporte en bande. L'outillage existe déjà (le MCP Aseprite, `art_src/`) ; un court
  `art_src/docs/workflow_vfx.md` pourra suivre, à côté des workflows existants.
- Une planche suit **la même règle de netteté que les sprites** : `FilterQuality.none` quand
  l'échelle physique affichée est entière, filtrée sinon
  ([combat_entity.dart:320](../../lib/game/components/entities/combat_entity.dart)).
- La forme de particule `pixel` dessine des carrés à la taille d'un pixel d'art, sans flou. Les
  cercles flous d'aujourd'hui restent disponibles, sans être la règle : c'est la question P1 du §9.

---

## 6. Le banc d'essai : ce qui se rapproche le plus de l'éditeur de Unity

Un onglet **VFX** dans le menu de debug (P-30) : choisir une séquence, un lanceur, une cible et une
magnitude, puis la rejouer en boucle. Relire le JSON sur le disque sans relancer le jeu, au moins sur
la version de bureau, en ferait un vrai outil de réglage. Cette phase est la dernière : le système
fonctionne sans elle.

---

## 7. Le découpage

| Phase | Contenu | Fini quand |
|:---|:---|:---|
| **1. Fondations, invisibles** | Le modèle, le chargement, la validation, `vfx_defaults.json`, le lecteur, les primitives qui enveloppent les effets existants ; les 7 familles de cartes réécrites en JSON ; les cartes jouées passent par le lecteur | Aucune différence visible en jeu ; les tests de calcul passent |
| **2. Symétrie** | Les signatures et les intentions passent par le même lecteur ; une frappe ennemie et une signature gagnent un vrai visuel d'impact sur leur cible | Héros et ennemis jouent des séquences, avec le même vocabulaire |
| **3. Contenu** | Les premières planches ; un effet propre aux 6 signatures ; une vraie différence entre feu, glace, foudre et poison ; une frappe par archétype d'ennemi (audit B6) | Pur contenu : aucun code hors nouvelles primitives |
| **4. Banc d'essai** | L'onglet VFX du menu de debug | Une séquence se règle sans relancer le jeu |

Ordre de grandeur, **à prendre comme une estimation grossière** : 3 à 4 jours pour la phase 1, 1 à 2
pour la phase 2. La phase 3 dépend surtout du dessin.

---

## 8. Le lien avec la feuille de route

Ce document **ne modifie pas** `ROADMAP.md`, qui reste la décision du propriétaire. Il croise trois
lignes :

- **P-06** (lot P0 animations) prévoit une **palette élémentaire unique** (`vfx_tokens.dart`, audit
  E1). Les jetons de couleur du §4.3 en dépendent : elle passe avant la phase 1, ou avec elle.
- **P-07** (juice) : secousse, gel de l'image et éclair deviennent des primitives. Les impacts par
  famille deviennent du contenu.
- **P-29** (signature visuelle des cartes de classe, différenciation des éléments) devient la phase 3,
  **sans code**.

**Portes laissées ouvertes**, hors de la première version : un `vfx` par évolution de signature
(*Rayonnement* qui change d'aspect et pas seulement de cible), une variante selon le palier de forge
ou la rareté (audit C2), la migration de la vague de Feu et des ticks de statut.

---

## 9. Ce qui revient au propriétaire

**Questions visibles par le joueur**, posées sur maquettes animées
([la page](../presentations/2026-12-04_effets_visuels_questions_p/index.html), et sa
[vidéo de démonstration](../presentations/2026-12-04_effets_visuels_questions_p/demo_effets_visuels.mp4)) :

- **P1** — Les particules : des **carrés de pixel nets**, dans la grille de l'art, ou des **cercles
  lisses avec flou**, comme aujourd'hui ?
- **P2** — Pour une carte d'attaque, **qui frappe** : la carte qui vole jusqu'à la cible, comme
  aujourd'hui, ou le héros qui s'élance comme pour une signature (audit A1, « le héros n'attaque
  jamais ») ? Le système permet les deux, mais la famille par défaut doit en choisir un.

**Décisions de programme** :

- **D1** — Ce chantier reçoit-il sa propre ligne `P-xx`, ou absorbe-t-il P-06, P-07 et P-29 ?
- **D2** — Où se place-t-il par rapport aux vagues du bestiaire : avant le tier 3, pour que les
  nouveaux ennemis naissent avec leur frappe, ou après la fin du programme ?

---

## 10. Les choix faits par Claude, à valider

Les questions ayant été sautées, voici ce que Claude a décidé seul :

1. **Le registre est en données** (JSON), et non en Dart comme le proposait l'audit C4.
2. **Une ligne de temps** (`at` en secondes), et non un vrai graphe de nœuds reliés.
3. **La porte de sortie `effect`**, pour réutiliser les effets existants sans les réécrire.
4. **Une planche est une bande d'images carrées**, sans fichier d'accompagnement.
5. **`vfx_defaults.json` copie la forme d'`audio.json`** (`default` puis `byAnimation` / `byCue`).
6. **Aucun son dans les séquences** : l'audio garde ses `moments`.
7. **Les signatures passent par le jeu**, et plus par l'écran Flutter.
8. **Un ennemi peut porter un `vfx` par défaut** pour ses frappes, en plus de celui de chaque
   intention.
9. **La première phase est une migration invisible** avant tout nouvel effet.
10. Ce document vit dans `possible_upgrades/` (exploré, pas tranché), et non dans
    `superpowers/specs/`.
