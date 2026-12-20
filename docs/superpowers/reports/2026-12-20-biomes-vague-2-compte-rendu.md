# Vague 2 des biomes — `0.7.2` — le Cimetière — compte rendu

**Branche** : `feat/v0.7.2-cimetiere` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M37 à M44 ; M45 à M51, nées de cette vague) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md) · **Fiche** : [vague 2](../../chantiers/chantier_biomes/vague_2_cimetiere.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6)

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-20-biomes-vague-2-tests-manuels.md), le parcours court en premier) :
1. **La difficulté des trois boss, jouée pour de vrai.** Leurs valeurs sont calculées pour un héros moyen à l'acte 2 (M44) ; les essais trichaient par le menu de debug.
2. **Le passage de l'acte 1 à l'acte 2** dans une vraie partie : le titre, l'annonce, les têtes de boss, le décor et les ennemis changent ensemble.
3. **Le son et Windows** : seul le build web a été lancé, sans l'écouter.

**Une règle, donnée par le propriétaire le 20/12 : les dégâts du joueur passent toujours avant la riposte ou tout autre dégât.** La question posée à la livraison était fausse : elle supposait qu'une riposte de Slime de braise pouvait tuer le héros au moment où il gagne. Une riposte n'inflige aucun dégât, elle pose une charge, et le Feu du héros ne brûle qu'au début de son tour. **Un seul cas contredit la règle** : en fin de tour, la marque du Cavalier (B276) frappait le héros avant que son Feu et son Poison agissent sur les ennemis. **Tranché le même jour (M51)** : le Feu et le Poison d'abord, puis la marque, toujours avant les actions des ennemis ; corrigé sur la branche, avec ses tests.

**À juger, vu au jeu lancé** : les dix points de la partie « À juger » du cahier, dont le Corbeau charognard, qui se fond dans le décor de nuit. Chacun se change en une ou deux lignes.

**À savoir pour la suite** : la Forêt n'a plus que trois créatures de tier 5, le minimum de M39. Le Donjon et les Enfers peuvent en partager une avec elle, pas la lui prendre.

**Où se règlent les combats**, sans toucher au code : `assets/data/enemies/<boss>/enemy.json`.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/pit_test.dart test/unit/toll_test.dart test/unit/collapse_test.dart test/unit/victory_hold_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| 1 — les règles des trois boss, sans écran : la fosse, le glas, la chute en os | `7b086787..d68a3dad` | 2 525 → 2 601 | 138 contrôles en copie jetable ; 22 544 combats comparés à la `0.7.1`, 0 écart |
| 2 — les écrans des boss, le nom du lieu, le décor de la Forêt, l'entrée du Cimetière | `500627fb..97a2f94c` | 2 601 → 2 618 | un acte 2 entier joué sur un build web, élite et boss compris ; les trois boss avec le Paladin et le Berserker ; en français et en anglais |

Version visée `0.7.2`, base `22ab1994` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.353.

Le jeu compte 47 ennemis et 2 lieux. Créatures par tier, du 1 au 5 : Forêt 8, 5, 5, 4, 3 ; Cimetière 5, 3, 3, 2, 2.

## 2. Les arbitrages

ADR nés de la vague : [ADR-145](../../../.obsidian_vault/_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md), les mécanismes de boss portés par la donnée, et [ADR-146](../../../.obsidian_vault/_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md), le lieu nommé et la partie sauvée dès l'ouverture d'un acte. Les choix C1 à C47 sont au fichier de lot, avec leur raison.

### 2.1. Répondus par le propriétaire, le 20/12

| Question | Cl. | Choix | Décision |
|:---|:---:|:---|:---|
| Le nom du lieu à l'écran | P | Dans le titre de la carte, et annoncé en grand une fois par acte | **M45** (répond à M31) |
| Le délai avant que le Roi se relève | D | La fin du tour où il tombe, puis deux tours entiers | **M46** (précise M43 et M44) |
| Les mots du passage sous 50 % | P | « La terre pèse plus lourd ! », « Le glas se presse ! » | **M47** |
| Les valeurs des trois créatures | P | 24, 20 et 20 PV, et leurs coups | **M48** |
| Sept choix visibles des boss | P | Tous confirmés | **M49** |
| Les textes et les gestes des boss (C41 à C47) | P | Tous confirmés, sur maquette | **M50** |
| L'ordre des dégâts en fin de tour, à la sortie | D | Le Feu et le Poison du héros, puis la marque du Cavalier | **M51** |

### 2.2. À l'implémentation

**Une seule décision absente du lot** (P) : les mots des traits des boss, rendue par la tâche 1, devenue C41. Le filet, qui joue à trois, n'a pas joué.

| Tâche | Choix de l'orchestrateur | Coût s'il est faux |
|:---|:---|:---|
| Avant 1 | M45 à la lettre : l'annonce déjà faite est sauvegardée | un champ de sauvegarde |
| 1 | Refus de chargement en plus : deux plafonds de fosse différents, deux os de même espèce, un os qui ne coûte rien | un refus à retirer |
| 2 | La carte marquée est reprise aussi dans la pioche ou la main, si le tour ennemi a remélangé | une ligne |
| 3 | Un sonneur entré pendant une carte ne la compte pas ; deux sonneurs ont chacun leur cloche. Aucun cas livré | une condition |
| 3 | Une carte ou une signature est refusée si le combat est fini ou le héros mort | une garde |
| 4 | La chute du Roi ne libère aucune place pour un ennemi en réserve. Aucun boss n'en a | une relecture de la file |
| 4 | La moitié des coups s'arrondit depuis le coup déjà à l'échelle, celui que le joueur a vu : 20 → 10, 8 → 4 | un écart de 1 |
| 6 | Écran étroit : la fosse tient dans 45 % de la largeur, à gauche ; sinon elle couvrait le boss. *À juger* | deux constantes |
| 6 | La pelle garde sa couleur pendant le tour du boss. *À juger* | une condition |
| 6 | Le Fossoyeur mort, la fosse disparaît sans geste ; les éclats de pierre et d'os de la maquette ne sont pas repris. *À juger* | un geste à ajouter |
| 7 | Deux clés facultatives, `swingPath` et `stillPath`, pour une pièce qui balance : aucun nom d'ennemi dans le code | deux clés, deux images |
| 7 | En grand écran, le cri du glas couvre la ligne Puissance et Armure du héros pendant 1,9 s. *À juger* | une condition |
| 7 | Écran étroit : les cris s'arrêtent au-dessus de l'Armure. *À juger* | une condition |
| 7 | **Défaut ancien corrigé hors liste** : le héros restait plus petit après un coup entamant Armure et PV. Vaut pour tous les combats | une ligne |
| 7 | Gelé, le Sonneur ne s'élance pas, mais sa cloche sonne | une condition |
| 8 | L'attente avant la récompense part de la fin de la carte, pas de l'impact, comme l'écrit C47 : 0,3 s de plus | un appel à déplacer |
| 8 | Deux os brisés ensemble crient sur une ligne ; leurs effets se rangent au-dessus du nom (*à juger*) ; à 390 px, les os sont réduits d'un cinquième | de la mise en page |
| 8 | Les trois os brisés d'un coup, avant d'avoir paru, valent la victoire, sans os à l'écran : il y faut une Puissance énorme | les faire naître avant le cri |
| 10 | Le Fossoyeur et le Sonneur gardent leur pas sous 50 %, les boss de la Forêt non (C17 lue avec M44) | une clé dans deux fichiers |
| 10 | L'ombre de la Main rampante s'arrête une rangée au-dessus du sol : le test l'admet, l'image validée ne bouge pas | une ligne de test |
| 11 | **Défaut ancien corrigé** : après un retour à l'accueil, « Continuer » manquait et « Jouer » écrasait la partie sans demander. La vague sauvegarde plus tôt, ce qui l'exposait dès l'acte 1 | une condition dans l'accueil |
| 11 | **Défaut ancien corrigé** : un coup visant un ennemi déjà tombé coûtait la carte et le mana, sans effet. Il est refusé | une condition (`canPlay`) |
| 11 | Le format téléphone debout, injouable avant la vague, n'est pas corrigé ici : voir §4 | une tâche à part |
| Revue d'ensemble | « Prête avec corrections » : 0 critique, 2 importants (« Continuer », l'étape F3 du cahier), 1 mineur. Corrigés en une passe, relue par un autre agent. Tous les mineurs reportés du registre : laissés | aucun |

## 3. Les tests manuels

[Le cahier](2026-12-20-biomes-vague-2-tests-manuels.md) : un parcours court de dix étapes, puis le détail par boss et dix points à juger. Non joué à ce jour par le propriétaire. Trois étapes n'ont été essayées par aucun agent : un boss sans tricher (P1), le son (P2), Windows (P3).

## 4. Trouvé périmé, et pour la file

- **La marche « ajouter un biome »** est au [README du chantier](../../chantiers/chantier_biomes/README.md), §6.4 ; les fiches des vagues 3 à 5 y renvoient.
- **La fiche annonçait 115 images et cinq tests à relever** : il y en a 117, et six.
- **Le Feu ne déterre jamais une carte** : il agit pendant le tour ennemi, et seuls les coups du joueur comptent (C10).
- **Pour la file, le plus gros : le jeu ne se joue pas sur un téléphone tenu debout.** À 390 × 844, l'orbe de mana et « Fin de tour » sortent de l'écran ; il faut 850 px de large pour 810 de haut.
- **Pour la file** : la carte redemande sa musique pendant le combat (`map_screen.dart:161`), inaudible tant qu'aucune piste n'est livrée.
- **`CLAUDE.md`, deux phrases incomplètes, à valider par le propriétaire** : la sauvegarde part aussi quand le lieu d'un acte s'annonce, et pas seulement quand un nœud se résout ; un ennemi `summonedOnly` n'écrit ni `locations` ni `boss`, et `sprite_swing.png` et `sprite_still.png` vont ensemble.
- **Laissé tel quel, antérieur à la vague** : les PV perdus par un héros empoisonné affichés en vert.
- **Non testé automatiquement** : la part des coups du Roi sans épée sur des coups multiples ou des marques, qu'il n'a pas ; une altération qui ferait quitter la main à la carte marquée, qu'aucun contenu ne provoque.

## 5. Les leçons

1. **Les règles d'abord, l'écran ensuite.** La partie 1 a éprouvé les trois boss sans une image : aucune règle n'a bougé en partie 2.
2. **Une maquette animée a suffi à confirmer sept gestes d'un coup.** Écrire les textes et les gestes en une table, puis les montrer ensemble, a coûté un seul arrêt.
3. **L'art se contrôle à sa validation, pas à l'entrée en jeu.** L'ombre de la Main rampante et la découpe de la cloche n'ont été vues qu'à la tâche 10. La marche le dit désormais.
4. **Jouer le jeu entier trouve ce que la lecture ne voit pas.** L'essai de la version construite a trouvé la carte perdue et l'écran du téléphone, après quatre revues. À garder pour les vagues 3 à 5 : un acte entier, joué à la souris, avant la note de version.
5. **Le cahier de tests avait encore un attendu faux** (F3), malgré P10 : le chiffre était juste, pas le moment. Amendement à P10 : une étape qui enchaîne plusieurs gestes se joue, elle ne se lit pas seulement.

## 6. Les statistiques de la session

**Mesuré le 20/12/2026 à 19:28**, avant le commit de §3.8 — sessions : 1 · arrêts : 3 (les quatre questions du lot et les sept choix visibles, quelques minutes chacun ; les textes et gestes des boss, 03:41 → 14:56, la nuit comprise) · durée : 17 h 52 de bout en bout (01:36 → 19:28), dont 6 h 37 hors de ce dernier arrêt et 4 h 21 de travail de l'orchestrateur · tours de spec : 1 · tours de plan : 0
Prix lus le 20/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0704 $ (BCE, 18/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 1 h 00 | — | 6 h 19 | 0 h 27 | 4 h 21 | 12 h 10 |
| Agents — Opus / Sonnet | 3 / 0 | — | 17 / 0 | 3 / 0 | Opus 5.5 | 24 / 0 |
| Appels au modèle | 93 | — | 546 | 67 | 123 | 829 |
| Jetons traités, dont hors cache | 19,81 M, dont 2,45 M | — | 123,65 M, dont 8,39 M | 13,51 M, dont 1,38 M | 32,14 M, dont 1,46 M | 189,10 M, dont 13,69 M |
| Sortie (minimum) | 218 778 | — | 1 040 636 | 125 531 | 171 892 | 1 556 837 |
| Coût API — $ / € | 19,01 / 17,76 | — | 80,56 / 75,26 | 11,21 / 10,48 | 19,84 / 18,54 | **130,62 / 122,03** |

Les colonnes : *Spec*, le rédacteur du fichier de lot, son vérificateur et la maquette du nom du lieu ; *Implémentation*, les tâches 1 à 10, l'épreuve des boss, la maquette de leurs gestes, les revues, l'essai de la version construite et sa passe de corrections ; *Fin de vague*, la marche et le cahier, la note de version, la mémoire.
