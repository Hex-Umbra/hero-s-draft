# Vague 1 — `0.7.1` — le moteur

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 18/12/2026. Les chemins et les constats de code datent de ce jour, sur `main` à `92a87bc8` : **à revérifier, pas à croire**.

**Poids** : lourd, à confirmer au triage — un mécanisme nouveau, plusieurs couches, un état sauvegardé, un format que six vagues reprendront. Un fichier de lot, deux parties proposées.

## Ce qu'elle livre

Tout ce dont les biomes ont besoin pour exister, **joué sur la seule Forêt et sans aucun art** (cadrage §7, point 1).

### Partie 1 — le biome, donnée de la run

- **Le chargeur des lieux ouvert** à plusieurs dossiers et à un fichier de données par lieu, avec ses noms en français et en anglais (A1).
- **Le biome de l'acte en cours**, gardé avec la carte et dans la sauvegarde (A4) ; les boss et le décor se lisent depuis lui, et non plus depuis « le seul lieu du jeu ».
- **L'ordre de la première boucle** (M1) et **le tirage sans répétition** des suivantes (M4, M21), la Forêt tenant la place de tout biome absent (A9).
- **Les biomes d'un ennemi**, une liste dans son `enemy.json` (A10). Les 34 ennemis déclarent la Forêt.

### Partie 2 — la difficulté par niveau

- **Le niveau de chaque place** et sa montée par boucle (M10).
- **La table des tiers par boucle** (M11), **l'élite un tier au-dessus** (M14), **la part tirée partout** (M18) et l'ordre du tirage (M19).
- **La force M** à la place de m (M22, A7) et **la promotion** par les statistiques (M15, M17, A3).
- **Les cibles du journal de run** revues (O8).
- Le retrait de ce que tout cela remplace : les tiers par acte et l'avance de trois actes de l'élite.

Tous les réglages vivent dans `assets/data/encounters.json`, un bloc chacun (A2).

## Prérequis — avant l'ouverture

1. **Le cadrage fusionné dans `main`** : ✅ PR #96, le 18/12.
2. **Ce répertoire dans `main`.**
3. **Aucun art, aucun cadrage de boss** : la vague peut s'ouvrir dès que la porte d'entrée commune passe (README §1).

Les questions ci-dessous se posent à la relecture du fichier de lot, calculs à l'appui : aucune ne bloque l'ouverture.

## Les questions que la vague tranche

- **O4, pour ce qui touche aux boss ordinaires, au nombre d'ennemis et à la récompense.** Un boss n'a pas de tier, donc pas de troisième terme pour M ; et sa courbe (PV × m², coups × √m) a été écrite pour un m qui monte lentement. Le nombre d'ennemis et la récompense lisent aujourd'hui l'acte seul. *Le boss final se traite à la [vague 6](vague_6_finale.md).*
- **O8, les cibles du journal de run**, aujourd'hui générales, avec un assouplissement aux actes 1 et 2 : par acte, par place, par niveau ou par boucle.
- **Le plancher de la promotion et l'arrondi de M** : voir les deux premiers constats des pièges. Questions nées à l'ouverture du chantier, absentes du cadrage, et **les premières à poser**.

## À lire

- **Le tirage et la force** : `lib/game/systems/encounter_system.dart`, `lib/models/data/encounter_rules_data.dart`, `lib/models/enemy_instance.dart`, `assets/data/encounters.json`.
- **Le lieu** : `lib/models/data/location_data.dart` ; dans `lib/services/game_data_service.dart`, `currentLocationProvider`, `currentBossIdsProvider`, `tierWeightFaults` et `bossLocationFaults` ; `lib/models/data/game_data_registry.dart` (`currentBossIds`, les images à précharger).
- **L'acte et la carte** : `lib/game/controllers/run/map_progression_manager.dart` (`advanceToNextWorld`), `lib/game/controllers/run_controller.dart`, `lib/services/map_generator_service.dart`.
- **L'écran** : `lib/ui/screens/game_screen.dart`, `lib/ui/widgets/location_backdrop.dart`.
- **Les outils** : `lib/game/services/debug_actions.dart`, `lib/ui/widgets/debug/tabs/debug_run_tab.dart` ; `tool/run_journal/` et son [README](../../../tool/run_journal/README.md).
- **Les règles et les ADR** : [la difficulté](../../../.obsidian_vault/_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md), [les boss](../../../.obsidian_vault/_rules/02-5-2-les-boss.md), [la carte](../../../.obsidian_vault/_rules/02-1-generation-procedurale-de-carte.md), [ADR-136](../../../.obsidian_vault/_adr/ADR-136-la-difficulte-sans-budget.md), [ADR-140](../../../.obsidian_vault/_adr/ADR-140-les-boss.md).

## Le fichier de lot doit fixer

1. **Le fichier de données d'un lieu** : son nom, ses champs, ce que le chargeur refuse encore.
2. **Les identifiants des cinq biomes et du Vide**, que l'ordre de la première boucle nommera. `forest` existe ; l'art utilise déjà `graveyard` et `dungeon`. Restent les Enfers, les Abysses et le Vide.
3. **Comment on distingue un biome absent d'une faute de frappe** : A9 veut que la Forêt remplace un biome qui n'existe pas encore, mais un identifiant mal écrit aurait alors le même effet, sans bruit.
4. **Ce qui se garde pour les boucles suivantes** : l'ordre entier de la boucle tiré à son début, ou un biome à la fois avec la mémoire de ceux déjà vus. M21 demande aussi de connaître le dernier biome de la boucle précédente.
5. **La table des tiers** : sa forme, et **ses lignes au-delà de la boucle 3**, que M11 laisse à « ainsi de suite ».
6. **L'élite à l'acte 1** : voir les pièges.
7. **La force des invoqués, du champion et d'un ennemi ajouté par le menu de debug** : ils prennent aujourd'hui le m de leur nœud ou de leur invocateur.
8. **Ce que devient k**, les crans des effets « doux », qui gardent leur liste d'actes (A7) une fois les tiers par acte partis.
9. **Un ennemi sans biome** : refusé au chargement, ou tirable partout.
10. **Les outils** : choisir dans le menu de debug un acte, une boucle et un biome ; ce que le journal de run enregistre du biome, du niveau et de la boucle.
11. **Les tests**, selon les trois règles du bestiaire (§6.5), et le banc de comparaison de P11 (README §6.3).

## Pièges

**Quatre constats chiffrés**, calculés le 18/12 sur les formules du cadrage et d'`encounters.json`, en combat ordinaire, la ligne de la boucle 3 prolongée aux suivantes. **Les deux premiers touchent des décisions M : ils se posent au propriétaire, en classe D.**

1. **Les créatures du début disparaissent quand même.** M15 fixe le plancher sur la *première place* de la boucle, mais la table tire des tiers qui montent à chaque place. Un ennemi du tier 1 ne sort donc qu'aux actes 1, 2, 3, 6, 11, 16 et 21 : dès la deuxième boucle, promu ou non, il est absent de quatre actes sur cinq. C'est l'un des échecs que le cadrage nomme (§5). Et la fin de run se resserre : **aux actes 19 et 20, puis à partir de l'acte 22, seules les cinq créatures du tier 5 peuvent sortir**, encore moins une fois réparties entre les biomes. Une issue à proposer : un plancher par acte, et non par boucle.

| Actes | Tiers tirés en combat | Créatures possibles, sur 34 |
|:---|:---|:---:|
| 1 | 1 | 9 |
| 2 et 3 | 1, 2 | 16 |
| 4 et 5 | 2, 3 | 14 |
| 6 | 1, 2, 3 | 23 |
| 9 et 10 | 3, 4, 5 | 18 |
| 11 | 2, 3, 4 — le tier 1 promu au 2 | 29 |
| 14 et 15 | 4, 5, et le 5 promu | 11 |
| 19 et 20 | 5, et le 5 promu | 5 |

2. **L'arrondi efface souvent la promotion.** Un tier de plus n'ajoute qu'un tiers de point à M. **À l'acte 11, le seul de la boucle 3 où le tier 1 sort promu au tier 2, sa force ne change pas** : M = 5 avant comme après. M15 veut pourtant un ennemi promu « aussi fort » que ceux de son nouveau tier, et ses valeurs de base restent, elles, celles du tier 1. Les issues : ne pas arrondir M, changer ses poids, ou donner à la promotion sa propre hausse.
3. **La fin de run devient plus douce qu'aujourd'hui.** M monte en ligne droite, m s'accélère ; ils se croisent vers l'acte 15. À l'acte 16, M vaut 8 et m vaut 9,4 ; à l'acte 25, M vaut 13 et m vaut 31,8. Le cadrage ne relève que l'inverse, un début plus dur. À montrer au propriétaire avec la courbe entière.
4. **M dans la courbe des boss les ferait bondir.** À l'acte 5, les PV d'un boss sont multipliés par 3,24 (1,8²). Avec M = 3 ou 4, ils le seraient par 9 ou 16. O4 ne se règle pas en remplaçant m par M.

**Dans les règles** :

- **L'élite de l'acte 1 dépend de l'ordre des opérations.** Si la table se décale d'un tier avant que « sous le tier 1 » ne revienne au tier 1, l'élite tire 75 % de tier 1 et 25 % de tier 2. Après, elle tire 100 % de tier 2. M14 dit « toujours d'un tier au-dessus ». À poser au propriétaire.
- **Trois règles seront invisibles en jeu** : avec un seul biome, M18, M19 et M21 rendent toujours la Forêt. Le test du propriétaire ne peut pas les voir : il faut les garder par des tests, sur un petit monde fabriqué de plusieurs biomes.
- **Un combat ne lit jamais le héros** : ni sa puissance, ni son niveau, ni son deck (cadrage §5). Aucune des formules neuves ne doit l'y ramener.

**Dans le code** :

- **`tiers.openingActs` sert quatre usages** : la pente de m, l'ouverture des tiers, les crans k et le contrôle de chargement. Retirer la liste casse les quatre ; A7 dit ce que chacun devient.
- **Le chargeur refuse aujourd'hui tout ce dont la vague a besoin** : un second dossier de lieu, un fichier qui n'est pas un PNG, un lieu sans boss. Cette dernière règle doit survivre : elle protégera les vagues 2 à 5.
- **`encounters.json` refuse une clé qu'il ne connaît pas** : le modèle et la donnée changent dans la même tâche.
- **Seules les images du lieu courant se préchargent.** Quand le lieu change avec l'acte, le décor suivant doit être prêt avant le combat.
- **D'autres systèmes comptent les actes par cinq ou par trois** : l'Autel d'échange garanti aux actes 5, 10 et 15, un placement de la carte tous les trois actes, la courbe d'XP, les prix de la boutique. Ils ne sont pas dans le périmètre et ne doivent pas bouger.
- **Le Gobelin du tutoriel passe par le moteur** (`lib/tutorial/tutorial_fixtures.dart`). À l'acte 1, M = 1 : il doit sortir identique.

## À arbitrer

Les questions ci-dessus : O4, O8, le plancher, l'arrondi, l'élite de l'acte 1, les lignes de la table au-delà de la boucle 3. Elles portent sur des chiffres, pas sur l'écran : un tableau ou une courbe les montre mieux qu'une maquette. Reste une question visible : **le joueur lit-il quelque part le nom du lieu ou son niveau dès cette vague ?** Si oui, sur maquette.

## Ne pas absorber

Aucun biome nouveau, aucun décor, aucun ennemi nouveau ni déplacé ; ni le portail, ni l'écran des scores ; aucun affixe (P-14) ; aucun équilibrage ennemi par ennemi. Le tutoriel est hors programme (cadrage §5).

## Tâches à risque

- **La bascule du tirage et de la force** : tout ennemi du jeu change de formule d'un coup.
- **Le biome dans la run** : la carte, la sauvegarde, les boss et le décor doivent lire la même source, y compris après une reprise.

## Pour `memory-bank-sync`

Un ADR pour la difficulté par niveau, qui remplace ADR-136 pour les tiers et pour m, et un pour le biome comme donnée de la run ; les fiches de la difficulté, des boss et de la carte ; la ligne P-12 de la ROADMAP reste ouverte jusqu'à la vague 5.

## Ce que le joueur voit

La même forêt, mais une run qui monte autrement. Les ennemis du rang 2 arrivent dès l'acte 2, ceux du rang 3 dès l'acte 4, et une élite est toujours d'un rang au-dessus de ce qu'on attend. Après l'acte 5, une nouvelle boucle commence, plus dure que la première, où les ennemis du début reviennent, plus coriaces.
