# Vague 4 des biomes — `0.7.4` — les Enfers — compte rendu

**Branche** : `feat/v0.7.4-enfers` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M73 à M83 ; M84 à M90, nées de cette vague) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S6, S7](../../chantiers/chantier_biomes/spec/vague_4_enfers_lourd_spec.md) · **Fiche** : [vague 4](../../chantiers/chantier_biomes/vague_4_enfers.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6), **en continu** (P12) : aucun arrêt avant la porte de sortie
**Clôture, le 23/12/2026** : fusionnée, taguée `v0.7.4` et publiée ([journal du chantier](../../chantiers/chantier_biomes/README.md), §4). Tests manuels validés en bloc par le propriétaire. **M84 à M90 validées en bloc le même jour** ; les treize autres points à juger restent sans réponse.

## 0. Pour le propriétaire

**Les trois risques de la vague**, tels qu'annoncés avant le test ([tests manuels](2026-12-23-biomes-vague-4-tests-manuels.md)) :
1. **Les sept décisions prises sans toi**, M84 à M90 (§2.1). La plus lourde est M85 : une tête du Cerbère restée seule change d'intention aussitôt. C'est une exception à B171, qui dit qu'une intention annoncée ne change plus.
2. **Le Marchand d'âmes : signer doit valoir le coup.** Au banc comme au jeu lancé, tout signer coûte un peu plus de PV que tout refuser, alors que M79 calculait l'inverse. En échange, on gagne environ un tour.
3. **Le son, Windows et un écran tactile** : seul le build web a été lancé, sans l'écouter.

**À juger, vu au jeu lancé** : les quatorze points de la partie « À juger » du cahier.

**À savoir**
- **À l'acte 9, les Enfers coûtent 26 % de PV de plus que le Donjon** en combat ordinaire. Rien n'a été réglé (M90).
- **Un deck très défensif vide deux boss de leur danger** : avec 17 d'Armure par tour, le Cerbère prend 15 % des PV et le Marchand refusé 5 %.

**Où se règlent les combats**, sans toucher au code : `assets/data/enemies/<boss>/enemy.json` ; les PV et les coups du Cerbère sont dans ses trois têtes, `cerbere_mordeuse`, `cerbere_veilleuse` et `cerbere_hurleuse`.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/parts_test.dart test/unit/faults_test.dart test/unit/contracts_test.dart test/unit/allies_test.dart test/unit/contract_hand_test.dart test/unit/card_flight_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| 1 — les règles des trois boss, sans écran | `329e1c81..009ff0b4` | 2 727 → 2 868 | 3 000 combats rejoués contre la `0.7.3`, mêmes graines : résultats identiques à l'octet |
| 2 — les Enfers en jeu, l'écran des trois boss | `dcf0a944..8ed9250b` | 2 868 → 2 908 | les trois boss battus, les six créatures vues, actes 1, 3, 4 et 9, sur un build web ; écran large et 1000 × 460 ; français et anglais |
| Corrections, après la revue et l'essai | `545445ad` | 2 908 → 2 887 | neuf points ; la baisse vient des tests d'écran retirés (§2.2) |

Version visée `0.7.4`, base `e61300c8` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0.

Le jeu compte 66 fichiers d'ennemis, dont les trois têtes du Cerbère, et 4 lieux. Créatures par tier, du 1 au 5 : Forêt 7, 5, 3, 3, 3 ; Cimetière 5, 3, 3, 2, 2 ; Donjon 4, 3, 3, 2, 2 ; Enfers 3, 2, 3, 2, 2.

**Le banc**, en part des PV perdus par un héros moyen, sans relique ni soin. Il compare, il ne prédit pas.

| Boss, acte 4 | 17 d'Armure par tour | 5 d'Armure par tour | Joué une fois en web |
|:---|:---:|:---:|:---:|
| Cerbère | 15 % | 61 % | 35 % |
| Juge, en obéissant | 22 % | 26 % | 13 % |
| Juge, en ignorant la loi | 24 % | 54 % | 42 % |
| Marchand, tout signer | 32 % | 59 % | 37 % |
| Marchand, tout refuser | 5 % | 52 % | 26 % |
| *Témoins du Donjon : Bête, Hobgobelin, Gardien* | *36, 15, 79 %* | *77, 55, 132 %* | |

| Combat ordinaire | Enfers | Donjon |
|:---|:---|:---|
| Acte 4 : moyenne, médiane, combats perdus | 64 %, 39 %, 23 % | 62 %, 54 %, 17 % |
| Acte 9 : moyenne | 1 299 % | 1 027 % |

**Le Feu à deux, que la fiche demandait de mesurer** : à l'acte 4, la pire paire tirée est deux Slimes de braise, 44 %, sous la moyenne. À l'acte 9, deux Élémentaires de feu coûtent 462 %, contre 294 % pour deux Ogres ; cette paire existait déjà en Forêt.

## 2. Les arbitrages

ADR nés de la vague : [ADR-149](../../../.obsidian_vault/_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md), les têtes, la loi et les Contrats portés par la donnée, et [ADR-150](../../../.obsidian_vault/_adr/ADR-150-aider-tous-les-autres.md), aider tous les autres et l'exception à B171. Les choix F1 à F34 sont au fichier de lot.

### 2.1. Pris en continu, sur recommandation : validés en bloc par le propriétaire le 23/12

Chacun est expliqué, avec ses autres options et ce qu'il coûte à renverser, au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_4_enfers_decisions_continu.md).

| Décision | En une ligne |
|:---|:---|
| **M84** — les six créatures | Leurs valeurs et leurs intentions ; le Diablotin donne 1 de Puissance, pas 2 |
| **M85** — le Cerbère | Une tête seule change d'intention aussitôt (exception à B171) ; la rage vient à la chute ; chaque tête gèle à 6, comme un boss |
| **M86** — « Innocent ! » | Vulnérable pendant deux tours entiers du héros ; deux innocences ne s'ajoutent pas |
| **M87** — signer et payer | Signer n'est pas jouer une carte ; le mana vient aussitôt ; la dette prend dès la fin du même tour, après le Feu et le Poison |
| **M88** — le Contrat en main | Dernière carte de l'éventail, en plus de la main ; ses images sortent des maquettes validées |
| **M89** — les mots | Noms, coups, états et cris, en français et en anglais ; amendée : « Il signe à votre place ! », et 💰 pour « Il brade » |
| **M90** — les actes 6 et suivants | Aucun réglage propre : les courbes communes |

### 2.2. À l'implémentation

**Aucune décision de classe D n'a manqué au lot.** Les choix visibles du joueur, pris seul :

| Sujet | Choix | Coût s'il est faux |
|:---|:---|:---|
| Soutien | Quand un ennemi va aider ses alliés, chacun porte la marque de soutien | une condition |
| Cerbère | Une fiche par tête, sans la mention « Invoqué » ; le cri de rage dit la Puissance gagnée | du texte |
| Cerbère | Seule la dernière tête a le son de la mort ; la récompense attend 1,2 s après elle. *À juger* | un son, une constante |
| Cerbère | Le cri de rage se pose au-dessus du bandeau « TOUR ENNEMI », sur les pattes de la bête | une hauteur |
| Juge | Un coup annulé ou gelé garde les fautes | une ligne |
| Juge | Dessiné 8 % plus petit à 1080, pour que la loi ne couvre pas ses cornes. *À juger* | une constante |
| Juge | La loi s'écrit sous sa barre ; à zéro faute, la balance ne dit rien ; plusieurs juges : elle montre le compte le plus lourd | des placements |
| Juge | Ses infobulles disent le prix d'une faute et, sans faute, ce que rapporte l'innocence | du texte |
| Marchand | Un Contrat se signe comme une carte sur soi : deux touchers, ou un glisser | un geste |
| Marchand | Refusé, le parchemin attend devant lui jusqu'à ce qu'il signe. *À juger* | un moment |
| Marchand | S'il meurt pendant ton tour, le mana déjà reçu reste | une ligne |
| Marchand | Le Contrat de sang soigne par le soin ordinaire du jeu | sans effet |
| Chien des enfers | Il regarde à gauche, comme son dessin | un champ |
| **Tout le jeu** | Un ennemi tué par une carte attend l'impact de cette carte, même si une autre finit avant | une condition |

**Les tests d'écran retirés.** Le fichier de lot demandait de tester la place des barres, de la balance et des feuilles. C'était contraire à ta règle du 09/12 (bestiaire, §6.5) : j'ai fait retirer ces tests, et leurs points sont au cahier manuel.

**Les revues** : quatre revues de tâche (T2, T3, T4, T7) et une d'ensemble. Un important corrigé en partie 1 : un élan effaçait les fautes. La revue d'ensemble n'a relevé aucun point critique, un important (les tests d'écran) et quatre mineurs ; tous corrigés. **L'essai en web** n'a rien relevé de bloquant ni d'important ; trois de ses mineurs sont corrigés, les autres sont au cahier ou ici.

**Corrigé en passant, pour tous les combats** : le héros restait trop petit après deux coups rapprochés ; l'infobulle d'une carte sortait par le bas à 1000 × 460.

## 3. Les tests manuels

[Le cahier](2026-12-23-biomes-vague-4-tests-manuels.md) : un parcours court de seize étapes, le détail par boss, quatorze points à juger. Chaque étape a été jouée sur un build web par un agent, qui a corrigé celles qui coinçaient ; les chiffres du tableau viennent du jeu. **Le propriétaire a validé les 49 étapes en bloc le 23/12**, sans relevé étape par étape ni plateforme précisée ; des points à juger, seul le premier, M84 à M90, a reçu sa réponse. **Jamais essayés par un agent** (🆕) : un boss sans tricher avec chaque héros, le son, Windows ; ni un vrai écran tactile. **Joués en partie** : les fiches et infobulles en anglais, une seule des six créatures neuves en championne, un seul boss du Donjon rejoué.

## 4. Laissé ouvert, et pour la file

- **Un porteur ordinaire de ces mécanismes n'est pas prêt à l'écran**, et aucun n'est livré : deux Marchands à la fois, des feuilles à côté d'un voisin, un ennemi à parties à côté d'un champion.
- **Redimensionner la fenêtre pendant la chute d'une tête** la déplace une fraction de seconde. Le corps à parties alloue un peu à chaque image ; aucun ralentissement constaté.
- **Vu une seule fois, à confirmer** : « Il signe à votre place ! » caché un instant par le bandeau « TOUR ENNEMI », sur une page ralentie par les captures ; et un deck passé de 5 à 6 cartes après « Gagner le combat » du menu DEBUG, sans explication.
- **M86 disait que le joueur lit « 2 », puis « 1 »** sur le Juge vulnérable : c'est vrai dans sa fiche, pas sur la pastille, qui montre la force.
- **Mort par la dette** : l'écran de défaite couvre le chiffre.
- **Dans le navigateur**, quelques icônes manquent au premier tour du premier combat, le temps que leur police se charge. Le bouclier du héros le faisait déjà.
- **Le menu DEBUG** fait apparaître les têtes du Cerbère sans leur corps.
- **`art_src/tools/contrats_jeu.py` lit deux dossiers de `docs/presentations/`** : les déplacer casserait la refabrication des images des Contrats.
- **La flamme du Chien des enfers** a une place prévue dans son brief, mais aucun champ dans les données.
- **Pour la vague 5** : la Forêt n'a pas perdu de créature ; elle reste au minimum de M39 aux tiers 3 à 5.
- **Un ennemi qui ne saurait qu'aider tous les autres n'est pas refusé au chargement**, alors que, seul, il n'aurait rien à jouer. Aucun cas livré.
- **`CLAUDE.md` est incomplet, à compléter avec ton accord** : l'arbre des données ne cite ni les images des Contrats, ni un boss fait de parties ; la liste de `lib/models/data/` omet sept fichiers, dont `contract_data.dart` et `enemy_parts.dart`.
- **La mémoire disait encore M64 à M72 « à juger » et la `0.7.3` non fusionnée** : corrigé.

## 5. Les leçons

1. **Le lot peut contredire une règle acquise.** Ses tâches d'écran demandaient des tests que le propriétaire refuse ; trois agents les ont écrits et la revue d'ensemble les a fait retirer. Le vérificateur du lot doit lire §6.5 du bestiaire.
2. **Une maquette validée ne montre pas les bords.** « CONTRAT DE » passait sous le rouleau, le bandeau cachait le cri : seul le jeu lancé l'a montré.
3. **Jouer pour de vrai apprend plus que le menu de debug** : les cinq combats de boss gagnés sans aide ont confirmé le sens du banc sur le Marchand.
4. **Le continu tient quand les boss sont cadrés**, comme à la vague 3 : les sept décisions portent sur des valeurs, des bords et des mots.

## 6. Les statistiques de la session

**Mesuré le 23/12/2026 à 20:44**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (la question du mode, à l'ouverture) · durée : 8 h 07 de bout en bout (12:37 → 20:44) · tours de spec : 1 · tours de plan : 0
Prix lus le 23/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.6 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0678 $ (BCE, 23/12/2026) · suppléments : aucun

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 06 | — | 6 h 33 | 1 h 01 | 1 h 33 | 9 h 13 |
| Agents — Opus / Haiku | 1 / 0 | — | 15 / 0 | 2 / 1 | Opus 5.6 | 19 / 1 |
| Appels au modèle | 13 | — | 532 | 101 | 112 | 758 |
| Jetons traités, dont hors cache | 2,75 M, dont 0,51 M | — | 129,16 M, dont 8,25 M | 22,88 M, dont 1,62 M | 27,54 M, dont 2,02 M | 182,33 M, dont 12,41 M |
| Sortie (minimum) | 32 952 | — | 905 578 | 134 658 | 152 098 | 1 225 286 |
| Coût API — $ / € | 3,49 / 3,27 | — | 79,03 / 74,01 | 14,20 / 13,30 | 23,11 / 21,64 | **119,83 / 112,22** |

Les colonnes : *Spec*, le vérificateur du fichier de lot ; *Implémentation*, les tâches 1 à 4 et 6 à 10, les revues et le lot de corrections ; *Fin de vague*, la mémoire, la vérification du cahier en jeu, la lecture des prix ; *Orchestrateur*, tout le reste : le fichier de lot, les bancs, la note de version, ce compte rendu. Le total compte l'orchestrateur parmi les agents. La vague 3 avait coûté 65,79 $ : celle-ci a trois écrans neufs, et chacun a été joué.
