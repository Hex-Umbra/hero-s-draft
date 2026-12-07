# Le journal de run — conception

*05/12/2026. Issue du brainstorming avec le propriétaire, après une run jouée par Claude jusqu'au boss de l'acte 2 (0.6.6). Statut : approuvée par le propriétaire le 05/12/2026.*

## 1. Pourquoi

La vague 7 du bestiaire refond la difficulté. Pour la régler, le propriétaire veut voir **d'acte en acte** comment évoluent les stats du héros et la difficulté. C'est le moment qu'il a désigné : « après un acte surtout ».

Aujourd'hui rien ne le permet :
- `CombatDebugLogger` (`lib/game/services/combat_debug_logger.dart`) imprime dans la console le calcul du budget d'une rencontre, en debug seulement, et rien d'autre ;
- rien ne trace le déroulé d'un combat, son bilan, les choix du joueur ni l'économie ;
- relever une run à la main, comme l'a fait Claude, coûte des centaines d'actions et reste partiel.

La run jouée par Claude a montré ce que le journal doit rendre visible d'un coup d'œil : aux actes 1 et 2, les combats normaux se gagnaient au premier tour, l'Armure passive (13 par tour au niveau 3) absorbait presque tous les dégâts, et les récompenses de niveau sortaient épiques ou légendaires sans Chance.

## 2. Ce que c'est

Un **journal de run** : pendant une partie en développement, le jeu enregistre ce qui se passe dans un fichier, au fil de l'eau. Il se lit de deux façons :

1. **Claude le lit en direct** pendant que le propriétaire joue, et prend la parole **à chaque fin d'acte** avec un point sur l'acte écoulé.
2. **Le propriétaire le voit dans le jeu**, dans un onglet « Journal » du tiroir de debug : le point de l'acte et le combat en cours.

Le fichier passe d'abord. Le panneau vient ensuite, dans la même livraison ou juste après.

## 3. Buts, non-buts, anti-buts

**Buts**
- Tout ce qui sert à juger la difficulté est enregistré, sans que personne n'ait à noter quoi que ce soit.
- La fin de chaque acte produit un **point d'acte** : sept critères, chacun comparé à une cible et aux actes précédents.
- Le même point se lit dans le fichier (pour Claude) et dans l'onglet Journal (pour le propriétaire) : il est calculé **une seule fois, par le jeu**.
- Les événements ont la même forme pour le héros et pour les ennemis.

**Non-buts**
- Pas de télémétrie dans le jeu publié, pas de réseau, pas d'envoi de données.
- Pas de rejeu d'une partie à partir du journal.
- Pas de réglage automatique de la difficulté : le journal mesure, il ne corrige pas.
- Les **valeurs** des cibles ne sont pas décidées ici : ce document donne des valeurs de départ, le cadrage de la vague 7 les fixe.
- Pas de compatibilité entre versions du format : les saves comme les journaux sont jetables avant 1.0.

**Anti-buts** (ce qui ferait échouer le journal même s'il « marche »)
- Le journal change le comportement du jeu ou le ralentit visiblement.
- Des appels de journalisation éparpillés dans les composants Flame ou les widgets.
- Le journal ou son onglet existe dans un build release.
- Le point d'acte de Claude et celui de l'onglet disent des choses différentes.

## 4. Les décisions du propriétaire

| Sujet | Décision |
|:---|:---|
| Qui lit | Les deux : Claude en direct par le fichier, le propriétaire par un onglet en jeu |
| Support de test | Windows |
| Contenu | Calcul de la rencontre, tour par tour, bilan du combat, choix proposés et pris, or / XP / deck |
| Prise de parole de Claude | À chaque fin d'acte |
| Portée | Développement seulement |
| Critères du point d'acte | Les sept du §6 |
| Combat en cours dans l'onglet | Gardé (maquette validée) |

## 5. Ce que le journal enregistre

Un fichier par run, au format JSON Lines : un événement par ligne, écrit dès qu'il se produit. Chaque événement porte un socle commun — numéro d'ordre, horodatage, identifiant de run, acte, niveau du héros, nœud courant, type — puis ses propres champs.

| Type | Quand | Ce qu'il porte |
|:---|:---|:---|
| `run_start` | Début de run | Héros, passif, deck de départ, signatures, version du jeu, graine si elle existe |
| `encounter` | Initialisation d'un combat | Type de nœud ; le calcul complet du budget (ce que `CombatDebugLogger` affiche aujourd'hui : PlayerPower, ExpectedPower, BaseBudget, ratio, modificateur, multiplicateur de nœud, budget final) ; niveau ennemi, multiplicateurs PV et dégâts ; chaque ennemi tiré avec PV, dégâts, tier et prix (`calculateCombatRating`) |
| `turn_end` | Fin de chaque tour, des deux camps | Pour chaque acteur (héros et chaque ennemi) : PV, Armure, statuts ; dégâts infligés, subis, absorbés par l'Armure ; cartes et signatures jouées, mana dépensé |
| `combat_end` | Fin d'un combat | Issue, nombre de tours, PV perdus et soignés, si l'ennemi a agi au moins une fois, récompenses (or, XP, carte trouvée, relique) |
| `choice` | Chaque choix du joueur | Genre (récompense de niveau, événement, boutique, repos, relique, cartes de boss), options proposées avec leur rareté, option prise |
| `economy` | Chaque mouvement d'or, d'XP ou de deck hors combat | Source, montant, solde ; carte ajoutée ou retirée, taille du deck |
| `act_end` | Fin d'un acte (après son boss) | Le point d'acte du §6, valeurs et verdicts compris |
| `run_end` | Mort, abandon ou victoire | Cause, acte et niveau atteints |

Le champ « acteur » d'un événement de tour est symétrique : le héros et un ennemi s'écrivent de la même façon.

## 6. Le point d'acte

Le jeu le calcule au passage d'un acte à l'autre et l'écrit dans l'événement `act_end`. Chaque critère a une valeur pour l'acte écoulé, la même valeur pour chaque acte précédent, une cible et un verdict : **dans la cible**, **à la limite**, **hors cible**.

| # | Critère | Définition | Cible de départ (normal / élite / boss) |
|:---|:---|:---|:---|
| 1 | Tours pour mourir face aux tours pour tuer | Tours pour tuer : PV totaux des ennemis au départ ÷ dégâts infligés par le héros par tour. Tours pour mourir : PV du héros au départ ÷ dégâts bruts des ennemis par tour, avant Armure. Le critère est le rapport des deux, moyenné sur les combats de l'acte | rapport entre 2 et 4 |
| 2 | Durée des combats | Tours moyens par combat, par type de nœud | 2–4 / 3–6 / 5–8 |
| 3 | Ennemis qui n'agissent jamais | Part des combats gagnés avant la première action d'un ennemi | < 10 % |
| 4 | Usure | PV perdus par combat, soins du combat déduits, en % des PV max, par type de nœud | 5–15 % / 15–30 % / 25–50 % |
| 5 | Dégâts absorbés | Part des dégâts ennemis bruts arrêtés par l'Armure | < 70 % |
| 6 | Puissance face à la cible | `PlayerPower / ExpectedPower` (déjà calculé par `EncounterSystem.calculateBudget`), au dernier combat de l'acte ; à côté, le prix moyen des rencontres tirées face à leur budget | 0,9 à 1,2 |
| 7 | Économie | Or gagné et dépensé, cartes ajoutées et retirées, taille du deck en fin d'acte, rareté des récompenses de niveau proposées | à fixer à la vague 7 : valeurs affichées sans verdict d'ici là |

**Les cibles sont des données, pas du code.** Elles vivent dans un fichier JSON réservé au développement, par critère, par type de nœud et, si besoin, par acte, avec une marge « à la limite ». Changer une cible ne demande aucun changement de code.

**Les calculs sont des fonctions pures**, testées (règle D77 : les tests couvrent les calculs, pas les écrans).

## 7. Comment on le lit

### Claude, en direct

Pendant la session de test, Claude suit le fichier de la run en cours. Il ne dit rien tant qu'un événement `act_end` n'est pas arrivé ; à chaque `act_end`, il publie dans la conversation le tableau des sept critères (même contenu que l'onglet) et deux ou trois lignes d'explication. En fin de session, il peut rédiger le bilan de la run pour le cadrage de la vague 7.

### Le propriétaire, dans le jeu

Un onglet **Journal** dans le tiroir de debug existant (`lib/ui/widgets/debug/debug_drawer.dart`, 360 px, à gauche), à côté de Héros, Run, Deck et Reliques. Maquette validée dans la conversation du 05/12 :

- **Point du dernier acte** : une ligne par critère, avec une pastille de couleur (vert, orange, rouge), la valeur de chaque acte joué et la cible.
- **Combat en cours** : type de nœud et tour ; budget et prix de la rencontre ; une ligne par acteur (PV, Armure, intention ou Puissance) ; les quatre ou cinq derniers événements du combat.
- **Pied** : nom du fichier de la run et nombre d'événements.

Avant la fin du premier acte, la partie « point d'acte » est vide ou absente.

## 8. Contraintes

- **Développement seulement.** Tout le journal est derrière `kDebugMode`, constante de compilation : en release, le code disparaît. Les cibles ne sont pas chargées dans un build release.
- **Architecture du dépôt (CLAUDE.md).** L'état et la logique vivent dans des `Notifier` Riverpod ; aucun nouveau `StateNotifier`. Les composants Flame et les widgets ne journalisent rien eux-mêmes : l'onglet Journal ne fait que lire un provider.
- **Windows d'abord, avec un repli.** Sur Windows, le jeu écrit le fichier. Depuis le 22/11, Smart App Control peut bloquer l'exécutable ; le repli est le build web en debug, qui ne peut pas écrire de fichier. Le journal a donc **deux sorties** : le fichier, et une ligne par événement dans la console de debug, reconnaissable par un préfixe, que Claude peut lire dans le terminal de `flutter run`.
- **Pas de ralentissement.** L'écriture ne bloque pas la boucle de jeu.
- **`dart analyze` propre**, pas de code mort ; pas de `dart format`.

## 9. Mes choix (Claude), à vérifier en lisant

- Le fichier s'écrit dans un dossier `run_journal/` à la racine du dépôt, ignoré par git : en `flutter run`, le dossier courant est le dépôt, et Claude le lit sans chercher. Un fichier par run, gardé ; le nom porte la date et l'heure de début.
- Le fichier des cibles est lu par le jeu en debug depuis le dépôt (`tool/run_journal/difficulty_targets.json`), pas depuis `assets/`, pour qu'il n'entre jamais dans un build. Sur le web, faute de fichier, l'onglet montre les valeurs sans pastilles.
- Dans une run normale lancée en debug (pas une run de debug), le tiroir s'ouvre avec le seul onglet Journal ; dans une run de debug, Journal s'ajoute aux onglets existants.
- Le critère 1 compte les dégâts **bruts** des ennemis, avant Armure : l'effet de l'Armure est mesuré à part par le critère 5, pour que les deux ne se masquent pas.
- `CombatDebugLogger` reste tel quel : l'événement `encounter` reprend ses chiffres sans le remplacer.
- **Une run reprise depuis une sauvegarde** ouvre un nouveau fichier, et son premier événement est un `run_start` marqué « reprise ». `RunState` ne porte pas d'identifiant de run, et les saves sont jetables avant 1.0 : on ne cherche pas à recoller les morceaux. L'acte en cours au moment de la reprise a un point marqué **partiel**. Ses verdicts sont affichés, mais signalés comme portant sur une partie des combats.
- **Les mesures du critère 1** sont observées, pas annoncées.
  - Dégâts du héros par tour : PV réellement retirés aux ennemis, toutes sources comprises (cartes, signatures, statuts, riposte subie exclue), excédent du coup mortel exclu, divisés par le nombre de tours du héros.
  - Dégâts des ennemis par tour : dégâts de leurs attaques et de leurs statuts sur le héros, avant Armure, divisés par le nombre de tours ennemis joués.
  - Un combat où les ennemis n'ont jamais agi n'entre pas dans la moyenne du critère 1 : le critère 3 le compte déjà.
  - Chaque `turn_end` porte donc ces deux montants, par acteur.
- **Le point d'acte naît quand on quitte l'acte** (`advanceToNextWorld`), après le boss et toutes ses récompenses. Il couvre donc le boss et ses choix.
  - Une victoire finale écrit un `act_end` puis un `run_end`.
  - Une mort écrit un `act_end` marqué partiel, puis un `run_end`.
- **Les nœuds sans combat** (repos, boutique, événement, autel…) n'entrent que dans l'économie (critère 7) et dans la liste des choix. Un type de combat absent de l'acte, par exemple aucune élite, s'affiche « — », sans verdict.
- **La console** reçoit exactement la ligne JSON du fichier, précédée de `[journal] `, même longue : un seul format à lire.
- **L'emplacement du fichier** : `run_journal/` sous le dossier courant par défaut, qu'une option `--dart-define=RUN_JOURNAL_DIR=<chemin absolu>` peut remplacer. Le constructeur vérifie le dossier courant réel sous `flutter run -d windows`. S'il n'est pas le dépôt, il fait du dépôt la valeur par défaut d'une autre façon, ou il l'écrit dans le README du journal.
- **L'écriture** : chaque événement est vidé sur le disque dès qu'il est écrit. Une dernière ligne tronquée, si le jeu est tué, est tolérée et ignorée à la lecture.

## 10. Laissé au constructeur

- Comment les événements sont captés : écoute des providers (`ref.listen` sur les états de combat, de run, de récompense) ou appels explicites dans les contrôleurs. Préférence : le moins d'appels éparpillés possible, et un seul point d'entrée vers le journal.
- Les noms exacts des champs JSON et leur imbrication, tant que le §5 est couvert.
- La forme du fichier des cibles, tant que le §6 est respecté.
- Le découpage en tâches, et si l'onglet Journal est livré avec le fichier ou juste après.

## 11. Où accrocher (repérage du 05/12)

- Début de combat et calcul du budget : `CombatController.initializeCombat` (`lib/game/controllers/combat_controller.dart`), qui appelle déjà `EncounterSystem.calculateBudget` puis `CombatDebugLogger`.
- Écritures de l'état du combat : le setter `state` de `CombatController`, par lequel passe toute écriture (vague 6).
- Tours : `TurnPhaseManager` (`lib/game/controllers/combat/turn_phase_manager.dart`) — `startPlayerTurn`, `startEnemyTurn`, `endEnemyTurn`, `resolveEnemyIntent`.
- Fin de combat et récompenses : `RewardController.handleVictory`, `collectGoldAndXp`, `collectRelic`, `chooseCards`.
- Progression : `MapProgressionManager` — `travelToNode`, `completeCurrentNode`, `advanceToNextWorld` (le passage d'acte, où naît `act_end`).
- Héros : `PlayerStatsManager` — `gainXp`, `applyLevelUpReward`, `takeDamage`, `heal` ; les options de niveau viennent de `lib/game/services/level_up_reward_service.dart`.
- Événements, boutique : `EventController.selectChoice`, `ShopController` (`buyCard`, `buyDeckCopy`, `purgeCard`, `buyHeal`…).
- Tiroir de debug : `lib/ui/widgets/debug/debug_drawer.dart`, affiché par `map_screen.dart` et `game_screen.dart` sous `kDebugMode && isDebugRun`.
