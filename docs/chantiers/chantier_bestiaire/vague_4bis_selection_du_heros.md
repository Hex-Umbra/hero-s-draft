# Vague 4 bis — `0.6.4` — la sélection du héros : un seul écran pour le héros, son passif et son deck

> Fiche de vague du [chantier du bestiaire](README.md). Les décisions citées sont celles du [cadrage](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1, et d'abord B146 à B153 (§1.14). Écrite le 02/12, après l'accord du propriétaire sur ces décisions. C'est **la seconde partie de la vague 4** (B146) : même branche, même version, après le test de la [première partie](vague_4_tier_1.md). **Ce n'est pas du bestiaire** : un écran du jeu, que le propriétaire place dans ce chantier pour qu'il sorte avec `0.6.4`. Sa matière est l'[écran retenu](../../presentations/2026-12-01_vague_4bis_selection/retenue.html) et les trois pages de maquettes qui y ont mené, dans le même dossier. Les chemins et les lignes de code sont **à revérifier, pas à croire** : ils datent du 02/12, sur la branche de la vague 4 à `b5bdc8cd`.

**Poids** : moyen — une spec et un plan. Un écran Flutter réécrit, deux écrans retirés (le choix de la classe, la constitution du deck), une donnée peut-être neuve (l'icône d'un passif). Aucun mécanisme de combat, aucun ennemi, aucun sprite à produire : les sprites de combat des trois héros existent depuis la vague 3 bis.

## Ce qu'elle livre

- **Un seul écran** (B147), en trois colonnes : la liste des classes à gauche, la fiche de la classe choisie au centre, le deck à droite. Il remplace `ClassSelectionScreen` et `StarterDeckDraftScreen`.
- **Le héros en pied** (B148) : le sprite de combat sur le tiers gauche de la fiche, le nom, l'orientation et la phrase de la Puissance dessous ; les médaillons de la liste tirés du même sprite. L'illustration de classe quitte cet écran.
- **Les statistiques en petites cartes** (B149), en colonnes.
- **Les passifs en cartes côte à côte** (B150) : quand il agit, une icône, le nom, la description, la valeur avec la Maîtrise de la classe, le nombre de cartes du lot ; le passif coché levé.
- **Les signatures en tableau** (B151), juste sous les passifs.
- **Le deck composé sur le même écran** (B152) : les cinq emplacements, le lot du passif coché, les neutres, le bouton d'entrée ; deux cartes du lot et trois neutres, comme aujourd'hui.
- **Le retrait de ce qui ne sert plus** : les deux écrans remplacés et tout ce que seul l'un d'eux lisait — pas de code mort (`CLAUDE.md`). Ce que le tutoriel partage avec eux reste (B153, voir les pièges).

## Prérequis — avant l'ouverture

1. ✅ **Le test de la première partie par le propriétaire** (B146) : fait le 01/12, ses 28 tests validés ([tests manuels](../../superpowers/reports/2026-12-01-bestiaire-vague-4-tests-manuels.md)).
2. ✅ **Les décisions** : B146 à B153, données les 01 et 02/12 sur les maquettes (§1.14).
3. ✅ **Les sprites** : ceux des trois héros sont dans le jeu depuis la vague 3 bis (`assets/data/classes/<id>/combat.png`). Aucun autre n'est demandé.

## Porte d'entrée

Il n'y a pas de fusion à constater : la branche existe, et c'est une reprise (README §0). La porte vérifie le prérequis 1, puis les prérequis 2 et 3. La première partie reste telle qu'elle a été livrée : son compte rendu et ses tests manuels sont son histoire.

## Fichiers

`p05-selection-du-heros` pour la spec et le plan ; `bestiaire-vague-4bis` pour le compte rendu et les tests manuels.

## À lire

- **Les décisions** : le cadrage §1.14, puis B45 et B115 sous leur forme en vigueur ; l'[écran retenu](../../presentations/2026-12-01_vague_4bis_selection/retenue.html), qui fait foi pour la disposition, et les pages qui y ont mené (`index.html`, `variantes_b.html`, `variantes_passifs.html`).
- **Les deux écrans d'aujourd'hui** : `lib/ui/screens/class_selection_screen.dart` (la carte de classe, ses statistiques, ses signatures, le dépliage des passifs, l'inclinaison au survol) et `lib/ui/screens/starter_deck_draft_screen.dart` (le draft, ses quotas, l'infobulle d'une carte, le lancement de la run).
- **Ce qu'ils lisent** : `lib/game/systems/starter_draft.dart` (la règle du deck de départ) et `lib/game/systems/passive_availability.dart` (`availablePassivesFor`, le point d'accès unique aux passifs d'une classe) ; `lib/ui/widgets/class_passive_list.dart`, `class_identity.dart`, `ui_card.dart`, `signature_tile.dart`, `signature_run_card.dart` ; `lib/ui/widgets/draft/`.
- **La donnée** : `lib/models/data/hero_data.dart` (`combatSprite`, `classCard`, `mastery`, les statistiques), `passive_data.dart` (`trigger`, `value`, `mastery.perPoint` et sa phrase), `signature_data.dart` ; `assets/data/passives/*.json`, `assets/data/classes/*/class.json`.
- **Les textes** : `lib/l10n/app_fr.arb` et `app_en.arb` — dont `relicTrigger*` (les déclencheurs, déjà nommés pour les reliques) et `passiveMasteryAtStart` / `passiveMasteryCurrent`.
- **Qui ouvre l'écran** : `lib/ui/screens/home_screen.dart` (deux entrées, dont la run de debug) et `lib/ui/widgets/hud/death_overlay.dart`.
- **Le tutoriel** : `lib/tutorial/widgets/tutorial_class_choice_widget.dart` et `tutorial_starter_deck_widget.dart`, qui partagent `ClassPassiveList` et `StarterDraft` avec les écrans d'aujourd'hui.
- **La doc** : la spec de la fidélité du tutoriel (P-45, `docs/superpowers/specs/2026-08-22-p45-fidelite-du-tutoriel-design.md`) ; l'audit du responsive (`docs/possible_upgrades/05-08-2026_audit_responsive_mobile_tablette_Opus5.md`) ; la fiche `_patterns` de l'UI.

## La spec doit fixer

1. **La disposition en 1080p**, mesurée sur l'écran retenu : la largeur des trois colonnes, la place du portrait, la hauteur des cartes de statistiques et de passifs, le tableau des signatures, les cartes du deck. **Sa règle sur les autres fenêtres** : du 1280 × 720 au 4K, et ce qui se passe quand les trois colonnes ne tiennent plus.
2. **Au doigt et sur écran étroit** : ce que deviennent les trois colonnes (empilées, ou une à la fois), le survol qui n'existe pas (l'infobulle d'une carte), le geste qui coche un passif. Question de classe P : elle se pose sur maquettes (orchestration §6).
3. **L'état de l'écran** : la classe choisie, le passif coché, les cartes prises, en un modèle pur et testable — choisir une classe, cocher un passif (les cartes de l'ancien lot quittent le deck, B152), prendre ou rendre une carte sous les quotas de `StarterDraft`, savoir si le deck est complet. Où il vit : un état local à l'écran, ou un `Notifier` (`CLAUDE.md`).
4. **Ce que devient le deck quand on change de classe** : B152 dit le changement de passif, pas celui de classe. La recommandation est la même règle — les cartes de l'ancien lot partent, les neutres prises restent. Question de classe P.
5. **L'icône d'un passif** (B150) : un champ neuf dans le fichier du passif — et alors `PassiveData`, ses neuf fichiers, le descripteur de l'éditeur de contenu et le test de forme des données —, ou l'icône tirée de son effet. Les icônes elles-mêmes se voient : à montrer au propriétaire.
6. **La pastille « quand »** : un libellé par déclencheur que portent les passifs (`startOfTurn`, `endOfTurn`, `onDamageTaken`, `onAttackPlayed`, `onSkillPlayed`, `onEnemyKilled`, `onDamagingCardPlayed` au 02/12), en français et en anglais ; la reprise des libellés `relicTrigger*` ou des libellés neufs, plus proches d'une phrase (« Quand votre Armure encaisse » sur la maquette).
7. **La valeur avec la Maîtrise** (B150) : son calcul (la valeur du champ que `mastery.field` désigne, plus `perPoint` × la Maîtrise de départ de la classe), son unité, et **ce que la carte montre quand la Maîtrise de départ est 0** (le Berserker et le Mage au 02/12) : la valeur seule, ou la phrase par point de Maîtrise d'aujourd'hui.
8. **Le tableau des signatures** (B151) : d'où viennent l'icône, le coût, la recharge et la phrase d'effet ; une signature sans coût en Mana ; ce qui se lit au survol.
9. **Le deck** (B152) : les cinq emplacements et leur ordre, l'infobulle d'une carte (celle d'aujourd'hui), l'avertissement quand un quota est plein, l'état du bouton d'entrée, ce qui lance la run (le même appel qu'aujourd'hui).
10. **La navigation** : les trois entrées de l'écran ; le retour à l'accueil ; ce qui part avec les deux écrans remplacés, et ce qui reste parce que le tutoriel le lit.
11. **Les tests** — les calculs, les données et les contrôleurs seulement (ADR-113) : le modèle de la sélection, la valeur avec la Maîtrise, le libellé de chaque déclencheur, la donnée de l'icône si elle est neuve. Tout ce qui se voit va au fichier de tests manuels.

## Pièges relevés à la préparation, le 02/12

Lus dans le code, sans exécution : à revérifier.

- **Le tutoriel partage du code avec les écrans d'aujourd'hui** : `ClassPassiveList` (dans `tutorial_class_choice_widget.dart`, « et non une seconde implémentation » : le remède de la fidélité, P-45) et `StarterDraft`. Ils restent, puisque le tutoriel garde ses écrans (B153) ; mais **le tutoriel ne ressemblera plus à l'écran réel**, ce que la spec de P-45 cherchait à éviter. C'est accepté par B153 ; le compte rendu le porte à la file pour une vague ou un lot qui refera le tutoriel.
- **Un lot va jusqu'à six cartes et les neutres sont neuf** : la colonne du deck tient, en 1080p, cinq emplacements, une rangée de six et deux rangées de neutres ; sous le 1080p, c'est là que l'écran casse d'abord.
- **Les classes n'ont pas toutes le même nombre de passifs ni de statistiques** : trois passifs chacune au 02/12, deux à cinq statistiques selon ce qui n'est pas nul. Les cartes de passifs et de statistiques se partagent la largeur de la fiche ; un quatrième passif les rend étroites.
- **Le texte d'un passif est long** : jusqu'à trois lignes sur la carte de classe d'aujourd'hui ; sur une carte de passif étroite, cinq ou six.
- **Le sprite de combat est du pixel art** : il se dessine net, sans lissage, à un nombre entier de pixels d'écran par pixel d'art quand c'est possible (la règle de B105 pour le plateau).
- **L'écran d'aujourd'hui porte des effets de survol** (l'inclinaison de la carte, le halo) et un état de dépliage des passifs : ils partent avec lui.

## À arbitrer

Les questions P ont leur réponse dans B146 à B153 et dans l'écran retenu ; deux restent, à poser sur maquettes à la spec : l'écran au doigt et sur fenêtre étroite (point 2), le deck quand on change de classe (point 4). Les icônes des passifs (point 5) se montrent au propriétaire. Sont de classe T : l'état de l'écran et sa place, le calcul de la valeur avec la Maîtrise, la reprise des libellés des déclencheurs si elle ne change aucun texte que le joueur lit déjà. Une mesure que la maquette ne donne pas, et qui suit son échelle, est de classe T.

## Ne pas absorber

Le tutoriel (B153) ; la règle du deck de départ (cinq cartes, deux du lot, trois neutres) ; la fiche du héros en combat ; le dictionnaire des cartes ; la méta-progression qui filtrerait les passifs débloqués (P-13) ; « Il récompense », les mots-clés de `feeds` montrés sur les maquettes des passifs P2 et P4, non retenus ; aucune reprise du tier 1.

## Tâche à risque

**La colonne du deck** : elle reprend en une colonne étroite ce que l'écran de constitution du deck faisait sur toute la largeur, et c'est elle qui casse d'abord sur une petite fenêtre. Et **le retrait des deux écrans**, que trois entrées ouvrent et dont le tutoriel partage une part.

## Pour `memory-bank-sync`

Un ADR pour l'écran de sélection du héros ; la fiche `_patterns` de l'UI que le diff périme ; les deux idées de l'écran de sélection dans `docs/possible_upgrades/upgrade_ideas.md` (les statistiques nommées, l'illustration en fond), qui se cochent à la livraison — la seconde, écartée par B148, avec sa raison.

## Pour `patch-notes-writer`

La note `0.6.4` est reprise pour la vague entière, comme la note `0.6.3` l'avait été pour la vague 3 et sa seconde partie : elle n'est pas taguée.

## Ce que le joueur voit

Un seul écran pour commencer une partie : les classes en liste, le héros choisi en pied, ses statistiques, ses trois passifs en cartes côte à côte et ses signatures ; il coche un passif, voit aussitôt ses cartes, compose son deck de cinq cartes à côté, et entre dans l'Umbra sans changer d'écran.
