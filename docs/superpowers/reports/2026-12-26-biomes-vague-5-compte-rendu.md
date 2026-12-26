# Vague 5 des biomes — `0.7.5` — les Abysses — compte rendu

**Branche** : `feat/v0.7.5-abysses` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M91 à M102 ; M103 à M109, nées de cette vague) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S6, S7](../../chantiers/chantier_biomes/spec/vague_5_abysses_lourd_spec.md) · **Fiche** : [vague 5](../../chantiers/chantier_biomes/vague_5_abysses.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6), **en continu** (P12), avec des pistes parallèles à l'essai (P16)

**Clôture, le 26/12/2026** : fusionnée, taguée `v0.7.5` et publiée ([journal du chantier](../../chantiers/chantier_biomes/README.md), §4). Tests manuels validés en bloc par le propriétaire. **M103 à M109 validées en bloc, et P16 gardée, le même jour.** Restent à juger : les points 10 à 12 du livret, et la force du Reflet et du Passeur.

## 0. Pour le propriétaire

**Les trois risques de la vague**, tels qu'annoncés avant le test ([tests manuels](2026-12-25-biomes-vague-5-tests-manuels.md)) :
1. **La force du Reflet et du Passeur.** Au banc, ils prennent 9 % et 5 % des PV à l'acte 5, contre 16 % à 51 % pour les boss des autres lieux. Rien n'a changé : M99 te réserve ces valeurs.
2. **Les sept décisions prises sans toi**, M103 à M109 (§2.1). M103 contient une exception à M93 : la Stèle ne se couvre pas elle-même.
3. **Windows, le son et un écran tactile** : seul le build web a été joué, sans l'écouter.

**À juger** : les douze points de la partie « À juger » du livret.

**À savoir**
- **La Tentatrice est dure pour le Berserker** : 39 % des PV à l'acte 5, contre 17 % en moyenne sur les trois classes.
- **Le Passeur est long pour qui paie toujours** : au vrai combat, le Mage a gagné en 15 tours avec 8 PV sur 150.

**Où se règlent les combats**, sans toucher au code : `assets/data/enemies/<boss>/enemy.json`. Des nombres déjà essayés, si tu les trouves trop doux :

| Boss | Aujourd'hui | Essayé | PV perdus, actes 5 et 10 |
|:---|:---|:---|:---|
| Passeur | rame 5, rive 22 | rame 8, rive 30 | de 5 et 3 % à 13 et 6 % |
| Reflet | coup 4, PV 48 | coup 7, PV 56 | de 9 et 1 % à 19 et 9 % |

**Rejouer l'essentiel** :
```powershell
flutter test
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| 1 — les règles, l'œil, l'entrée du lieu | `52169f04..e22cdae2` | 2 887 → 3 030 | 3 570 combats rejoués contre la `0.7.4`, mêmes graines : aucun écart ; rejoués sur `7f3aca15`, aucun écart |
| 2 — l'écran des trois boss | `2bd0dc7e..405060e0` | 3 030 → 3 036 | les trois boss battus pour de vrai, les cinq actes, l'acte 6 tiré cinq fois ; français et anglais ; écran large et 1000 × 460 |
| Corrections, après la revue puis l'essai | `7f3aca15`, `8a285473` | 3 036 | trois points de la revue, quatre de l'essai, revus en jeu |

Version visée `0.7.5`, base `a20bb958` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.353.

Le jeu compte 77 fichiers d'ennemis et 5 lieux. Créatures par tier, du 1 au 5 : Forêt 7, 5, 3, 2, 2 ; Cimetière 5, 3, 3, 2, 2 ; Donjon 4, 3, 3, 2, 2 ; Enfers 3, 2, 3, 2, 2 ; Abysses 2, 2, 3, 3, 2.

**Le banc des boss** (45 héros de script, à PV pleins ; il compare, il ne prédit pas) : le tableau complet est au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md). Le script lit parfaitement les intentions ; un vrai joueur perdra sans doute plus.

## 2. Les arbitrages

ADR nés de la vague : [ADR-151](../../../.obsidian_vault/_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md), les cartes du héros retournées contre lui ; [ADR-152](../../../.obsidian_vault/_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md), le décor animé, les animations réduites et l'allure par classe ; [ADR-153](../../../.obsidian_vault/_adr/ADR-153-chaque-biome-a-son-lieu.md), chaque biome a son lieu. Les choix V1 à V32 sont au fichier de lot.

### 2.1. Pris en continu, sur recommandation : validés en bloc par le propriétaire le 26/12

| Décision | En une ligne |
|:---|:---|
| **M103** — les huit créatures | Leurs valeurs et leurs intentions ; la Stèle couvre les autres, pas elle-même (exception à M93) |
| **M104** — la carte volée | La dernière jouée du tour qui finit ; un tour sans carte, rien n'est volé |
| **M105** — une attaque séduite | Refusée, elle ne coûte rien, mais une signature part en recharge ; retournée, elle devient un seul coup, sans ses autres effets |
| **M106** — l'obole | Prise avant tout autre effet de fin de tour, *Canalisation* comprise |
| **M107** — l'œil | Qui réduit les animations voit l'œil ouvert et fixe |
| **M108** — le repli | La Forêt ne remplace plus un lieu absent : un sixième lieu devra arriver entier |
| **M109** — les mots | Noms, coups et cris, en français et en anglais ; le Reflet devient « Reflection » |

### 2.2. À l'implémentation

**Aucune décision de classe D n'a manqué au lot.** Les choix visibles du joueur, pris seul :

| Sujet | Choix | Coût s'il est faux |
|:---|:---|:---|
| Reflet | La boîte « Il retient » montre le genre du geste et sa valeur, pas l'image de la carte. *À juger* | un composant |
| Paliers | Près de la barre, ✨ au Reflet et 🌊 au Passeur, pour ne pas doubler le signe du trait | quatre émojis |
| Fiche de la Tentatrice | « Vole la dernière carte… », sans « il » ; le titre « Voleur de cartes » reste au masculin | du texte |
| Cris et fiches | Les cris te tutoient, les fiches te vouvoient. *À juger* | du texte |
| **Tout le jeu** | « +2 au prochain tour » passe au-dessus de l'orbe : dessous, l'écran le coupait, déjà en `0.7.4` | deux distances |

**Deux tests acquis (🔒) retirés** : ils gardaient le repli d'A9, que M108 retire.

**Les revues** : quatre revues de tâche (T3, T4, T5, T9) et une d'ensemble. Aucun point critique ni important ; un moyen, sur des tests, et des mineurs, tous corrigés.

## 3. Les tests manuels

[Le livret](2026-12-25-biomes-vague-5-tests-manuels.md) : vingt tests, douze points à juger. **Validés en bloc par le propriétaire le 26/12**, sans relevé étape par étape ; les points 1 à 9, M103 à M109, sont validés, les trois autres restent sans réponse. Un agent les a joués sur un build web et a corrigé ceux qui se trompaient. **Jamais essayés** : Windows, le son, un écran tactile. **Joué en partie** : le Passeur à 1000 × 460, un tour sur deux.

## 4. Laissé ouvert, et pour la file

- **Pour la vague 6** : le chargement refuse un lieu que l'ordre de la boucle ne nomme pas. Le Vide, hors de la boucle, demandera d'assouplir cette règle.
- **À dix cartes en main**, le « % » du jeton de Séduction est caché par la carte voisine ; le nombre se lit, survoler la carte montre le reste.
- **À l'acte 5, l'Étoile tombée ne sort jamais à l'élite** : ses chances écrites pour l'élite n'y servent pas encore.
- **Au banc, un héros gagne environ 10 % des combats d'élite aux actes 4 et 5.** Le saut vient de l'acte 4, pas des Abysses.
- **Une carte refusée ne laisse aucune trace** dans le journal de run.
- **`entity_writer_test.dart` a échoué deux fois** pendant que d'autres agents chargeaient la machine : Windows verrouillait un fichier temporaire. Il passe au calme.
- **Le menu DEBUG** lève une exception d'affichage, sans effet, dans son onglet Deck.
- **`CLAUDE.md` est corrigé** le 26/12, avec l'accord du propriétaire (`6b41c712`, `c1e36f89`) : `loop.order`, les décors animés, les images par classe et les deux modèles neufs.
- **Un dossier vide**, `.claude/worktrees/vague-5-creatures`, est tenu ouvert par un programme ; Git ne le connaît plus, tu peux le supprimer.

## 5. Les leçons, et le verdict sur les pistes parallèles (P16)

| Ce qui a tourné en même temps | Somme des durées | Temps réel |
|:---|---:|---:|
| Règles T1 et T2, l'œil, les créatures | 1 h 29 | 36 min |
| L'entrée des Abysses, la base des écrans | 40 min | 26 min |
| Les trois écrans de boss | 1 h 33 | 33 min |
| **Total** | **3 h 42** | **1 h 35** |

Cinq fusions, chacune suivie de la suite entière (environ 3 min) : **aucun conflit, aucun défaut né d'une fusion**. Les trois écrans avaient pris 2 h 37 à la vague 4. Le prix : des doublons entre pistes, que la revue d'ensemble a trouvés et fait retirer. **Recommandation : garder P16.** Le propriétaire l'a gardée le 26/12.

1. **La base commune fait le travail** : aucun conflit parce que T10 avait posé d'avance les points d'accroche et les textes. *Amendement : rien, P16 le demande déjà.*
2. **La base peut partir en même temps que l'entrée du lieu**, contre l'ordre du lot : rien ne s'est heurté. *Amendement : le lot peut le prévoir.*
3. **J'ai fusionné la piste de la Tentatrice avant de lire le résultat de la suite précédente**, qui avait un échec, étranger à la vague. *Amendement : la lecture du résultat est une étape à part, avant la fusion suivante.*
4. **L'essai est devenu la partie la plus longue** : 2 h, malgré le menu DEBUG. Il a trouvé cinq défauts que ni les tests ni les revues n'avaient vus. *Amendement : couper le livret en deux essais parallèles.*

## 6. Les statistiques de la session

**Mesuré le 26/12/2026 à 00:33**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (la question du mode, à l'ouverture) · durée : 6 h 05 de bout en bout · tours de spec : 1 · tours de plan : 0
Prix lus le 26/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.6 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0695 $ (BCE, 24/12/2026) · suppléments : aucun

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 04 | — | 11 h 35 | 0 h 14 | 3 h 15 | 15 h 10 |
| Agents | 1 | — | 21 | 3 | 1 | 26 |
| Appels au modèle | 11 | — | 568 | 46 | 122 | 747 |
| Jetons traités, dont hors cache | 2,56 M, dont 0,34 M | — | 129,38 M, dont 8,73 M | 10,39 M, dont 0,80 M | 29,79 M, dont 1,14 M | 172,12 M, dont 11,01 M |
| Sortie (minimum) | 32257 | — | 918942 | 62698 | 151289 | 1165186 |
| Coût API — $ / € | 2,80 / 2,62 | — | 86,15 / 80,56 | 6,96 / 6,51 | 17,91 / 16,75 | 113,82 / 106,43 |

Tous les agents sont des Opus 5.6, sauf la lecture des prix (Haiku 5.5, moins d'un centime, non compté). Le temps actif additionne des agents qui tournaient ensemble : il dépasse la durée. La vague 4 avait duré 8 h 07 et coûté 119,83 $.
