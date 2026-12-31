---
description: "The winning hero becomes the final boss of the next runs — one enemy folder per class (heirOf, taken), scenes borrowed from another enemy (from), the transformation cut in two moments so only its first half is owned, the run's boss fixed at birth and read through registry.finalBossOf, the memory renewed at each victory, and a pure ScoreFlow for the scores screen."
---

# ADR-156 — Le héros vainqueur devenu boss : un dossier par héritier, des scènes empruntées

### Statut

✅ Accepté — 2026-12-30, dans `main` depuis le même jour (P-10, la condition de victoire). Décisions du propriétaire
**M112, M123, M130 et M166 à M170** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3. **M171 à M180 ont été
prises en continu, et validées en bloc par le propriétaire**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_decisions_continu.md)). Vague 7 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md),
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_lourd_spec.md), H1 à H22. Sa
clôture est à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).

**Amende [ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md)** : la finale a plusieurs boss, dont un seul par
run ; la mémoire ne compte plus les victoires ; l'écran des scores a trois temps. **Complète
[ADR-155](ADR-155-le-boss-final-en-donnee.md)** : des scènes s'empruntent, la transformation a deux moments. Les
deux ne changent que de Statut.

### Contexte

Le héros qui bat le boss final prend sa place à la run suivante (M112) : même forme divine et même combat que le
Premier Héros (M130), une seule signature, la sienne (M166), son nom, sa tête et ses mots. Trois faits bornaient
la solution :

1. Tout le code lisait « le boss du lieu » : à quatre boss, le portail aurait levé, les scores auraient nommé le
   premier venu, le combat aurait tiré au sort.
2. Les scènes du Premier Héros pèsent 14,55 Mo. Seule la moitié de la transformation, jusqu'à l'impact, dépend de
   la classe ; trois copies complètes auraient fait 43,7 Mo.
3. La victoire écrit la mémoire pendant que la run gagnée se montre encore, et une run peut avoir été commencée
   avant la dernière victoire.

### Décision

**Un dossier d'ennemi par héritier, qui ne possède que ce qui lui est propre et emprunte le reste.**

1. **Un héritier est un boss du Vide comme un autre**, dans son dossier : `paladin_oublie`, `mage_oubliee`,
   `berserker_oublie`. `heirOf` nomme sa classe ; `taken`, exigé avec lui et refusé sans, porte l'image du héros
   pris et les sept attaches de ses fils. Le chargement veut un héritier par classe, ni plus ni moins, et
   exactement un boss de la finale sans `heirOf`.
2. **Des scènes s'empruntent** : `from`, à la racine de `scenes.json`, nomme l'ennemi chez qui se prend tout
   moment absent. Sans chaîne ; ouvert à tout ennemi ; résolu avant les contrôles.
3. **La transformation a deux moments** : `transform` s'arrête à la fin de l'éclair d'impact, à 6 155 ms ;
   `divine` joue la suite. L'héritier possède `seize` et `transform`, il emprunte `divine` et tous les gestes du
   combat. Le voile tenu et le voile blanc passent la couture.
4. **`registry.finalBossOf(classe)` est le seul endroit qui fait un ennemi d'une classe** ; classe nulle ou sans
   héritier, le Premier Héros. La carte, le portail, les scores et le debug passent par lui, le combat ouvre le
   boss que nomme la carte ; un tirage de secours ne sort jamais un héritier.
5. **Le boss est fixé à la naissance de la run** (M171) et sauvegardé avec elle, `RunState.finalBossClass`. Une
   partie sans la clé, donc de la `0.7.6`, garde le Premier Héros.
6. **Chaque victoire remet la mémoire à neuf**, au nom du vainqueur, même classe comprise (M172). Un boss qui
   n'est pas celui de la mémoire dit son premier dialogue et n'y écrit rien, sauf sa défaite.
7. **L'accueil attend la mémoire** (`gameReadyProvider`), au même titre que les données : une run ne peut pas
   naître avant qu'elle soit lue.
8. **Les scores sont une valeur pure** (`ScoreFlow`) : livre, prix, suite, accueil. Le temps et l'appui en rendent
   une autre ; l'écran la montre, et n'a qu'une sortie.

### Options écartées

- **Un seul ennemi, `byHeroClass` par vainqueur** : ce bloc lit la classe du joueur, pas celle du vainqueur, et ne
  porte ni nom, ni intentions.
- **Nommer dans `scenes.json` une image d'un autre dossier** : une seconde façon d'emprunter, que la coupe en deux
  moments rend inutile.
- **Copier toutes les scènes** : 36 Mo de plus au téléchargement, pour des images identiques.
- **Lire la mémoire à l'entrée du Vide** : le boss annoncé aurait pu changer en cours de partie.
- **Un héritage entre fichiers d'ennemis** (`"like": "premier_heros"`) : un mécanisme pour trois fichiers qu'un
  test de parité tient ensemble.
- **Garder un compteur de victoires** : plus rien ne le lit ; l'historique des runs (P-11) comptera les siennes.
- **Un calque de fissures dessiné à la main dans six fichiers** : tracées par le script, elles se corrigent en une
  ligne.

### Preuves dans le code

- `lib/models/data/enemy_data.dart` (`heirOf`, `taken`), `lib/models/data/taken_hero.dart`,
  `lib/models/data/enemy_scenes.dart` (`from`, `borrowing`, `SceneMoment.divine`),
  `lib/models/data/game_data_registry.dart` (`finalBossOf`, `bossIdsOf`).
- `lib/services/game_data_service.dart` (`resolveScenes`, `heirFaults`, `finaleFaults`).
- `lib/game/systems/scene_rules.dart` (`lookAt`, `before` et `after`),
  `lib/game/components/visual_effects/finale_view.dart`.
- `lib/models/final_boss_memory.dart`, `lib/game/controllers/final_boss_memory_controller.dart`,
  `lib/game/controllers/game_ready_provider.dart`, `lib/game/controllers/run_controller.dart`.
- `lib/game/systems/score_flow.dart`, `lib/game/systems/score_price_moment.dart`,
  `lib/ui/screens/scores_screen.dart`.
- `assets/data/enemies/paladin_oublie/`, `assets/data/enemies/mage_oubliee/`,
  `assets/data/enemies/berserker_oublie/`.
- Tests : `test/unit/final_boss_succession_test.dart`, `test/unit/final_boss_memory_test.dart`,
  `test/unit/heir_parity_test.dart`, `test/unit/enemy_scenes_test.dart`, `test/unit/finale_location_test.dart`,
  `test/unit/score_flow_test.dart`.

### Conséquences

- **Une classe neuve doit apporter son héritier** : son dossier, sa saisie, sa transformation, son héros pris. Le
  chargement refuse une classe sans le sien.
- **Changer le combat du Premier Héros, c'est changer quatre fichiers** : `heir_parity_test` le rappelle. Les
  valeurs de départ, à calibrer (ADR-155), se règlent donc quatre fois.
- **Les trois dossiers pèsent 9,4 Mo**, contre 7,7 Mo de scènes prévus au lot.
- **La forme divine est copiée, pas empruntée** : `sprite.png` et son ombre, dans chaque dossier, parce qu'un
  ennemi ne nomme que ses propres images.
- **Rouvrir la `0.7.6` après une victoire en `0.7.7`** oublie le vainqueur : les deux partagent la même clé de
  stockage.
- **À juger à l'essai** : la hache du Berserker, qui s'efface au lieu de tomber (M173) ; le bâton de la Mage sous
  la bande d'encre (M174) ; « Gelé », resté au masculin sur elle.
