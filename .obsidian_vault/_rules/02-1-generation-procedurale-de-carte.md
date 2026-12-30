### 2.1. Génération Procédurale de Carte (`MapGeneratorService`)

Le service statique `MapGeneratorService.generateMap({floors = 10, maxWidth = 5})` orchestre la génération d'un **Graphe Acyclique Dirigé (DAG)** en déléguant ses étapes à quatre sous-services spécifiques situés sous `lib/services/map/` :
- **`MapNodeGenerator`** (Phase 1) : Instancie les nœuds et définit leurs types par défaut selon l'étage.
- **`MapConnectionBuilder`** (Phase 2) : Établit les liaisons (Directed Acyclic Graph) entre les étages successifs.
- **`MapValidator`** (Phase 3) : Valide et ajuste les quotas minimum/maximum de nœuds par type, et applique la règle anti-répétition de chemin (maximum 2 nœuds Repos ou Élite consécutifs).
- **`MapContentPlacer`** (Phase 4) : Gère le placement conditionnel d'événements ou de nœuds spéciaux (comme l'échange de reliques ou le **Puits d'échange**), puis pose les boss du lieu de l'acte sur les trois nœuds du sommet (`placeBosses` — [ADR-140](../_adr/ADR-140-les-boss.md)).

**Le biome de l'acte s'ouvre avec sa carte** ([ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md)) : une run
avance par boucles de cinq biomes, un par acte.
- **Première boucle** : l'ordre écrit dans `assets/data/encounters.json` (`loop.order`) — Forêt, Cimetière,
  Donjon, Enfers, Abysses. **Les suivantes** : au hasard, tirées quand le choix de fin de boucle s'ouvre, jamais
  le dernier biome de la boucle d'avant en premier.
- **Chaque biome a son lieu**, son décor et ses boss ; l'un sans l'autre empêche le jeu de charger
  ([ADR-153](../_adr/ADR-153-chaque-biome-a-son-lieu.md)). Une run sans biome, faite à la main ou d'une vieille sauvegarde, joue le premier de l'ordre.
- **La carte dit où l'on est** ([ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md), M45) :
  son titre est le lieu et l'acte, « Le Cimetière — Acte 2 ». Le lieu s'annonce par-dessus la carte, 2,9 s, **une fois par acte** : il ne prend aucun
  clic, attend la fin d'une récompense ou d'un choix de niveau, et ne revient pas après une reprise.
  Le niveau de l'acte ne s'affiche pas.
- La carte elle-même — étages, nœuds, quotas — ne dépend pas du biome.

**La fin d'une boucle : continuer, ou entrer dans le Vide** ([ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md), M122, M141, M146).
- Le boss du cinquième acte vaincu et sa récompense prise, deux ouvertures déchirent son décor. À gauche, une
  **boucle de plus**, dans un ordre déjà tiré ; à droite, **le Vide**. Le survol, ou un premier appui au doigt, dit
  ce que chacune donne et coûte. Ni retour, ni confirmation.
- **Le choix se garde avec la run** : fermer le jeu devant le portail redonne les deux mêmes ouvertures.
- Un niveau gagné contre ce boss se choisit ensuite, sur la carte neuve.
- **Le Vide** est une carte comme une autre, à dix étages (M136), au sommet d'**un seul nœud** : le boss final,
  sans récompense. On n'y croise que ses ombres ([`_rules/02-5-7`](02-5-7-la-finale-ses-ombres-et-son-boss.md)).
- **Vaincre le boss final gagne la run**, même si le héros tombe avec lui (M142), et ce héros devient le boss final
  des runs suivantes ([ADR-156](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md)). Partout ailleurs, un héros qui
  tombe avec le dernier ennemi est mort, sans récompense.

**Le score** (M9, M23, M149, M161 ; `finale.score`), compté à la victoire seulement :

| Ligne | Points |
|:---|---:|
| Le boss final | 1 000 |
| Chaque boucle finie après la première | 1 000 |
| Chaque boss | 100 |
| Chaque nœud d'élite, ses ennemis compris | 25 |
| Chaque ennemi d'un combat ordinaire | 5 |

Un invoqué ne rapporte rien ; un combat rejoué compte une fois. Le livre montre aussi les chiffres de la run : durée
au premier plan, tours, cartes et signatures jouées, dégâts, plus gros coup sans l'excédent, or gagné.

**Trois temps** (M123, M176, M177, M180) : **le livre** ; **le prix**, le héros pris par les fils du Vide, en 6,55 s ;
**la suite**, qui l'attend à la prochaine boucle, avec le score et un seul bouton, « Accueil ».
- Le premier appui sur le livre écrit tout, « Fermer le livre » lance le prix, un appui sur le prix mène à la suite.
- **Un double appui ne fait jamais manquer un temps** : le prix est sourd 0,5 s, la suite ne se quitte qu'à 0,7 s.
- **Animations réduites**, ou classe sans héritier : le livre fermé donne la suite, sans le prix.

**Phase 1 — Création des nœuds** :
- Itère de l'étage 0 à `floors-1` (0 à 9).
- Chaque étage a 2 à `maxWidth` nœuds (aléatoire), sauf cas spéciaux.
- Positionnement : X réparti sur 1000px de largeur, Y = `(floors - 1 - y) * 200` (bottom-to-top).

**Règles spéciales par étage** :
| Étage | Contrainte |
|:---|:---|
| 0 | 100% Combat (entrée obligatoire) |
| `floors ~/ 2` (ex: 5) | **Chokepoint** : exactement 1 nœud de type `elite` (étage central dynamique) |
| 8 (`floors-2`) | 100% `rest` (tous les nœuds de l'étage 8 sont de type repos) |
| 9 (`floors-1`) | 3 nœuds de type `boss`, la récompense selon la position x ; chacun nomme un boss différent du lieu de l'acte, mélangés à chaque acte, sans lien avec la récompense ([`_rules/02-5-2`](02-5-2-les-boss.md)). **Dans le Vide, un seul nœud**, sans récompense |

**Distribution probabiliste initiale** (pour les étages 1-4, 6-7) :
| Type de Nœud | Probabilité |
|:---|:---|
| Combat standard | 60% |
| Événement narratif | 15% |
| Boutique (Shop) | 10% |
| Repos (Campfire/Rest) | 10% |
| Combat Élite | 5% |

**Phase 2 — Câblage des connexions (DAG)** :
- Pour chaque nœud de l'étage `y`, calcule un index de base proportionnel dans l'étage `y+1`.
- Connecte à 1 ou 2 nœuds (offset -1, 0, ou +1 par rapport à la base).
- **Garantie d'accessibilité** : Vérifie que chaque nœud de `nextFloor` est ciblé par au moins un nœud de `currentFloor`. Sinon, connecte la source proportionnellement la plus proche.

**Phase 3 — Optimisations et Contraintes Algorithmiques** :
- **Solver de Quotas de Nœuds** (`_balanceQuotas`) : Ajuste itérativement les types de nœuds générés pour respecter les quotas globaux de la carte :
  - Combat : 12 à 22 nœuds
  - Élite : 3 à 6 nœuds
  - Repos : 3 à 6 nœuds
  - Boutique (Shop) : 2 à 5 nœuds
  - Événement (Event) : 4 à 9 nœuds
- **Algorithme Anti-Répétition de Chemin** (`_hasThreeConsecutive`) : Parcourt tous les chemins du graphe de l'entrée aux boss. Garantit qu'aucun chemin ne comporte 3 nœuds consécutifs du type Élite ou du type Repos. Si une violation est détectée, le troisième nœud est converti en un type alternatif (Combat, Boutique ou Événement).

**Mécanique de Récompenses Spécifiques des Boss (Étage 9) selon la position** — depuis la vague 10, l'icône de la récompense est une pastille à côté de la tête du boss :
- **Position gauche (x = 0)** : Permet au joueur de sélectionner 5 cartes aléatoires de son propre deck actuel et d'en choisir 2 pour les cloner (icône Cartes).
- **Position centrale (x = 1)** : Triple (x3) l'or et l'expérience globale (XP) accumulés lors de la victoire (icône Magie/XP). **Depuis le lot E3 de P-43** (D42(a) — vague 3, fusionnée dans `main` le 2026-10-04, [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md)), **il n'octroie plus de carte : une rune du deck monte d'un niveau**, sans or. `GameConstants.bossXpRuneSharpens` (1) tirages, plus un par *Meule* portée (relique légendaire, `RunState.extraBossRuneSharpens`) ; chacun prend une paire (carte, rune) au hasard parmi celles dont la rune est sous son plafond effectif (`ForgeRuneRules.sharpenablePairs`, le bonus de *Transcendance* compris) et la monte par `DeckNotifier.raiseRuneLevel`, chaque tirage voyant le précédent. Une notification par rune montée nomme la carte, la rune et le niveau atteint ; **sans paire, rien ne monte**, et « Aucune rune de votre deck ne peut gagner de niveau. » le dit — fréquent en début de run. L'infobulle du nœud dit « le triple », plus « x2 » (`legendBossXp`, `tooltipBossXpDesc`).
- **Position droite (x = 2)** : Garantit l'obtention d'une relique de rareté supérieure (minimum Uncommon, excluant totalement les communes, icône Diamant). Les chances de rareté sont : Legendary 15%, Epic 30%, Rare 35%, Uncommon 20%.

**Génération du nœud du Puits d'échange (`MapNodeType.forgeFusion`)** — l'ancienne Forge de Fusion, remplacée par le lot E2 de P-43 ([ADR-106](../_adr/ADR-106-fusion-egale-forge.md), vague 2, fusionnée dans `main` le 2026-10-03 ; le type garde son nom) :
- Le Puits est **garanti tous les trois actes** — actes 3, 6, 9… (`act % 3 == 0`, D22) —, là où l'ancienne Forge de Fusion apparaissait avec une probabilité de 25 % par carte.
- Il remplace un nœud **de combat ou d'événement des étages 3 à 7**, tiré au hasard, qui garde son `originalType`. Cela évite les premiers étages d'apprentissage (0 à 2), le nœud de repos obligatoire (étage 8) et les boss (étage 9). L'Autel des reliques est placé avant lui : un nœud devenu Autel n'est plus candidat.
- Il garde son icône `Icons.layers_rounded` fuchsia ; l'infobulle et la légende de la carte (`MapLegend`) l'appellent « Puits d'échange ». Ses règles : [`_rules/03-8`](03-8-systeme-de-forge-forge-de-fusion.md) §3.8.6.

**Modèle `MapNode`** : `id` (ex: "node_0_0"), `type` (MapNodeType), `connections` (List\<String\>), `position` (Vector2 Flame), `isCompleted` (bool mutable), `bossId` (String?, le boss du nœud, écrit et relu avec la carte).
