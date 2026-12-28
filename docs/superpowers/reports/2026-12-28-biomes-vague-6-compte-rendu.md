# Vague 6 des biomes — `0.7.6` — la finale — compte rendu

**Branche** : `feat/v0.7.6-finale` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M110 à M146 ; M147 à M164, nées de cette vague) · **Fichier de lot** : [lourd — S1 à S7](../../chantiers/chantier_biomes/spec/vague_6_finale_lourd_spec.md) · **Fiche** : [vague 6](../../chantiers/chantier_biomes/vague_6_finale.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6), **en continu** (P12), en pistes parallèles (P16)

**Clôture** : close le 28/12/2026, à l'[historique des releases](../../../.obsidian_vault/_memory_bank/progress.md#4-historique-des-releases-10-dernières) ; tests manuels validés en bloc ; M147 à M164 restent à juger, sauf M155.

## 0. Pour le propriétaire

**Les trois risques de la vague**, à tester d'abord ([tests manuels](2026-12-28-biomes-vague-6-tests-manuels.md)) :
1. **La force du boss final.** À l'essai, le Paladin « moyen » du test 15 a perdu deux fois sur deux, aux tours 11 et 9, le boss à 128 puis 257 PV sur 645. Au banc, un héros moyen gagne 55 à 57 fois sur 100, contre 87 à la simulation de M144. Rien n'a changé : M144 te réserve ces valeurs.
2. **Windows et un vrai téléphone.** Seul le jeu web a été joué, en mode debug. Il y est fluide, sauf un arrêt d'environ 0,8 s en entrant chez le boss.
3. **Dix-sept décisions prises sans toi** (§2.1). M155, la police, est de toi.

**À savoir**
- **Le jeu pèse environ 15 Mo de plus** : 82,4 Mo sur le web, contre 67,5 (déduit). Ce sont surtout les scènes du boss.
- **La transformation dure 16 secondes et ne se passe pas**, à chaque combat (M137, M164).
- **Sur un écran 21:9**, les images du boss s'arrêtent aux bords de l'arène (M163).
- **Tomber du même coup que le boss** est une victoire (M142), mais aucun ennemi de la finale ne peut le provoquer : seuls les tests automatiques le tiennent.
- **La note de version vouvoie** le joueur, comme les précédentes ; les textes de la finale le tutoient.
- **Changé hors de la finale** : le réglage « Flashs » ; tomber avec le dernier ennemi est une mort, sans récompense ; un héros relevé par le Vol de Vie de la même carte garde sa sauvegarde ; les icônes du haut du combat ont un cerne sombre.

**Où se règle le combat**, sans toucher au code : `assets/data/enemies/premier_heros/enemy.json` — les PV (`maxHp`, 50), les trois coups (6, 5 et 15), et la part des invoqués, un quart.

**Rejouer l'essentiel** :
```powershell
flutter test
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| Le Vide, le choix, la fin gagnante (T1 à T4) | `95c8e0e4..064ba43a`, `0ca8a974` | 3 036 → 3 119 | deux relectures neuves |
| Le combat du boss (T5, T6) | `5b6de63b`, `661f3b90` | 3 119 → 3 173 | 6 480 combats rejoués contre la `0.7.5`, mêmes graines : aucun écart ; 3 600 finales sans rupture de règle |
| Les écrans, en quatre pistes (T7, T10 à T12), l'ouverture et la fin (T14), l'entrée en jeu (T13) | `4c0bf55c..a44de479` | 3 173 → 3 267 | une revue des écrans, une revue d'ensemble, les images regardées |
| Corrections, après les revues puis l'essai | `7830d1de`, `f464146c`, `6b394f21`, `c668ab66`, `e8bb0856`, `33322fa4`, `c8337e7c` | 3 267 → **3 275** | la suite entière sur `33322fa4` ; les corrections revues en jeu, sauf la dernière, une taille de texte au livre |

Version visée `0.7.6`, base `84d88a23` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.353.

**Le boss au banc** (T8 ; un joueur de script, qui ne lit pas les intentions : il compare, il ne prédit pas) :

| Héros | Acte 6 (645 PV) | Prévu par M144 | Acte 11 (1 239 PV) |
|:---|:---|:---|:---|
| Faible | 9 à 13 %, 24 à 26 tours | 1 % | — |
| Moyen | 55 à 57 %, 15 tours | 87 % | 38 à 54 %, 25 tours |
| Berserker moyen | 71 à 85 %, 10 à 11 tours | 93 % | — |
| Fort | trop peu de combats | — | 72 à 79 %, 15 tours |

La politique du banc, qui pare et soigne moins que le modèle, explique une vingtaine des trente points d'écart ; les dix autres restent inexpliqués.

## 2. Les arbitrages

ADR nés de la vague : [ADR-154](../../../.obsidian_vault/_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md), la forme de la run et sa fin ; [ADR-155](../../../.obsidian_vault/_adr/ADR-155-le-boss-final-en-donnee.md), le boss final en donnée. Les choix W1 à W38 sont au fichier de lot ; la revue d'ensemble n'en a trouvé aucun manquant.

### 2.1. Pris en continu, sur recommandation : à juger

Chacun est expliqué, avec ses options et la façon de le renverser, au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md).

| Décision | En une ligne |
|:---|:---|
| **M147, M162** | Déjà-vu d'abord, puis Encore ; le gel fait perdre Encore, pas Déjà-vu |
| **M148, M163** | L'attaque coupée par un seuil revient au réveil ; deux seuils dans un tour, un seul étourdissement |
| **M149, M161** | Ce qui compte au score et dans les chiffres du livre |
| **M150** | Le livre s'arrête à la victoire ; la suite vient à la vague 7 |
| **M151** | L'ordre des dialogues : abandon, premier retour, secret, premier combat |
| **M152, M160** | Ce que font les flashs réduits et désactivés |
| **M153** | Le portail est un écran, dans le décor du boss vaincu ; le choix est définitif |
| **M154** | Une partie de debug voit tout et ne laisse rien |
| **M156** | Les mots, en français et en anglais |
| **M157** | Aucun invoqué n'aide le boss sous son bouclier |
| **M158** | La vague garde son fichier de lot malgré trois constats bloquants, corrigés |
| **M159** | Une ombre tirée sous son tier garde ses valeurs |
| **M164** | Pas de pause pendant l'ouverture et la fin |

**Du propriétaire, à son test : M165.** L'appel d'ouverture n'étourdit plus le boss, qui frappe dès le premier tour ; seuls les seuils l'étourdissent. Le jeu suivait M117, amendée. Au banc, sur 1 200 finales rejouées avec les mêmes graines, il porte une attaque de plus par combat ; les victoires, tous decks confondus, passent de 21 à 18 % à l'acte 6 et de 66 à 64 % à l'acte 11. La suite entière est verte, 3 276 tests ; le nouveau départ n'a pas été revu à l'écran.

### 2.2. À l'implémentation

**Cinq décisions ont manqué au lot** : M159, M161 à M164. Toutes sont petites ; M163 en réunit six.

**Les relectures** : quatre de tâche, une des écrans, une d'ensemble. Aucun point bloquant ; quatre moyens et une vingtaine de mineurs, corrigés sauf un : un décor animé pourrait sauter d'une image entre le combat et le portail, mais aucun lieu n'est concerné.

## 3. Les tests manuels

[Le cahier](2026-12-28-biomes-vague-6-tests-manuels.md) : vingt-cinq tests, dix-sept points à juger. Deux agents l'ont joué en même temps sur le jeu web. Il a trouvé **huit défauts que ni les tests ni les revues n'avaient vus**, tous corrigés :

| Défaut | Gravité |
|:---|:---|
| Sur le web, le portail s'ouvrait sans aucune image : une fonction de lecture n'y existe pas | bloquant |
| Le Projectile Magique du boss jouait la scène de l'épée | majeur |
| Le contour jaune de sélection teignait les rayons et l'anneau du boss, puis sa scène de fin | moyen |
| Le clavier ne servait pas pendant les dialogues | moyen |
| Icônes blanches sur le blanc du Vide ; Entrée sans effet au portail ; noms de lieux inégaux au livre | faible |

**Joué en partie** : les tests 24 et 25 partaient d'une sauvegarde fabriquée devant le boss de l'acte 5, et les dix étages du Vide n'ont pas été enchaînés. **Pas joué** : les Berserker et Mage du test 15, Windows, Firefox, Safari, un vrai téléphone.

## 4. Laissé ouvert, et pour la file

- **L'entrée chez le boss final s'arrête environ 0,8 s** sur le web en debug, sans doute le chargement : à remesurer sur le jeu publié.
- **Un combat en 500 × 900** ne montre ni mana ni « FIN DE TOUR » : c'était déjà le cas partout.
- **Une image refusée à l'entrée d'un combat donne un écran rouge sans sortie**, vu une fois, serveur surchargé ; le jeu n'a pas d'écran de secours à cet endroit.
- **La pause de la carte et du portail** propose « Reprendre le Combat ».
- **En anglais**, « DICTIONNAIRE » à l'accueil et « [FEU 🔥] » dans une infobulle restent en français.
- **Flashs désactivés**, l'entrée dans le Vide passe d'un coup du sombre au blanc.
- **`progress.md`** touche son plafond : la vague 7 devra y faire de la place.
- **Deux dossiers vides**, `vague-6-creatures` et `vague-6-portail` sous `.claude/worktrees/`, sont tenus ouverts par un programme ; Git ne les connaît plus, tu peux les supprimer.

## 5. Les leçons

1. **Les tests ne voient pas le web** : le portail noir a passé 3 274 tests et deux revues. *Amendement : une piste qui lit des images se regarde une fois dans un navigateur avant sa fusion.*
2. **Copier un objet champ par champ perd les champs neufs** : le sort du boss en est mort. *Amendement : la revue cherche les copies d'un type auquel la vague ajoute un champ.*
3. **L'essai en deux agents tient** : 1 h 17 au lieu d'une somme de 2 h 11. *Amendement : l'écrire dans P13.*
4. **La tâche T4 a eu ses tests après son code** ; la relecture demandée en conséquence a trouvé un défaut moyen. *Amendement : rien.*

## 6. Les statistiques de la session

**Mesuré le 28/12/2026 à 05:38**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (la question du mode, à l'ouverture) · durée : 4 h 42 de bout en bout · tours de spec : 1 · tours de plan : 0
Prix lus le 28/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.6 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0695 $ (BCE, 24/12/2026)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 35 | — | 9 h 51 | 0 h 21 | 3 h 36 | 14 h 24 |
| Agents | 2 | — | 21 | 3 | 1 | 27 |
| Appels au modèle | 34 | — | 822 | 48 | 154 | 1 058 |
| Jetons traités, dont hors cache | 7,66 M, dont 1,43 M | — | 187,10 M, dont 10,33 M | 9,92 M, dont 1,22 M | 39,20 M, dont 1,07 M | 243,88 M, dont 14,05 M |
| Sortie (minimum) | 117 779 | — | 1 291 723 | 108 473 | 138 974 | 1 656 949 |
| Coût API — $ / € | 10,16 / 9,50 | — | 106,38 / 99,46 | 9,49 / 8,87 | 17,82 / 16,66 | 143,85 / 134,50 |

Tous les agents sont des Opus 5.6, sauf la lecture des prix (Haiku 5.5, moins d'un centime, non compté). Le temps actif additionne des agents qui tournaient ensemble : il dépasse la durée. La vague 5 avait duré 6 h 05 et coûté 113,82 $.
