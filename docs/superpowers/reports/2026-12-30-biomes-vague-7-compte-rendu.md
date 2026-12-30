# Vague 7 des biomes — `0.7.7` — le héros vainqueur — compte rendu

**Branche** : `feat/v0.7.7-heros-vainqueur` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M112, M123, M126, M130, M166 à M170 ; M171 à M180, nées de cette vague) · **Fichier de lot** : [lourd — S1, S2, S4, S5, S7](../../chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_lourd_spec.md) · **Fiche** : [vague 7](../../chantiers/chantier_biomes/vague_7_heros_vainqueur.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6), **en continu** (P12), en pistes parallèles (P16)

**Clôture** : close le 30/12/2026, à l'[historique des releases](../../../.obsidian_vault/_memory_bank/progress.md#4-historique-des-releases-10-dernières) ; tests manuels et M171 à M180 validés en bloc ; le poids du jeu web reste sans réponse.

## 0. Pour le propriétaire

**Les trois risques de la vague**, écrits avant ton test ([tests manuels](2026-12-30-biomes-vague-7-tests-manuels.md)) :
1. **Windows et un vrai téléphone.** Seul le jeu web a été joué, en mode debug.
2. **La vraie succession** (tests 9 à 12). Elle marche sur le web, à partir d'une sauvegarde fabriquée devant le boss de l'acte 5 ; personne n'a enchaîné cinq actes, puis une seconde partie.
3. **Dix décisions prises sans toi** (§2.1), que tu as validées en bloc le 30/12. Deux touchent à des décisions déjà prises : M171 et M178.

**À savoir**
- **Le jeu web pèse 91,9 Mo**, contre 82,4 : ce sont les trois transformations.
- **La hache du Berserker disparaît d'un coup** quand les fils l'arrachent. Ton brief ne voulait aucune hache au sol ; si cela choque, il faut un sprite de hache tombée.
- **Le haut du bâton de la Mage** passe sous la bande noire pendant son dialogue (M174).
- **La force du boss** n'a pas changé, et reste à juger depuis la vague 6. À l'essai, trois combats, trois défaites, aux tours 9, 10 et 6, avec un deck de départ sans relique : cela ne dit rien de l'équilibrage.
- **Le nom de la signature ne s'affiche pas** : pastille et fiche disent « Attaque Lourde », comme pour tous les ennemis (B180).
- **Ajouter une classe de héros** demandera désormais son héritier : sans lui, le jeu refuse de charger.

**Où se règle un héritier**, sans toucher au code : `assets/data/enemies/<paladin_oublie|mage_oubliee|berserker_oublie>/enemy.json`. Un test exige que ses PV, ses seuils et ses coups restent ceux du Premier Héros.

**Rejouer l'essentiel** :
```powershell
flutter test
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| T1, la base commune | `aa20c8be`, `61abf301` | 3 276 → 3 295 | une relecture neuve : 0 bloquant, 0 moyen, 4 mineurs |
| T4, les trois ennemis et le debug | `91836013` | → 3 301 | un test de parité avec le Premier Héros |
| T3, le prix et la suite | `297322f4`, `622e0488` | → 3 311 | les images regardées, cinq formats de fenêtre |
| T2 et T5, les images et les scènes | `ae113463..d00ba293`, `1ebee3c8`, `c72e0c0b`, `27ce0934` | (inclus) | le Premier Héros recoupé, identique au pixel sur 137 instants |
| Corrections de la revue | `f75a4068`, `0f38f795` | **3 311** | la suite entière, puis l'essai en jeu |

Version `0.7.7`, base `be01d923` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.353.

## 2. Les arbitrages

ADR né de la vague : [ADR-156](../../../.obsidian_vault/_adr/ADR-156-le-heros-vainqueur-devenu-boss.md). Les choix H1 à H22 sont au fichier de lot.

### 2.1. Pris en continu, sur recommandation : validé en bloc par le propriétaire le 30/12

Chacun est expliqué, avec ses options et la façon de le renverser, au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_decisions_continu.md).

| Décision | En une ligne |
|:---|:---|
| **M171** | Le boss est fixé à la naissance de la partie. **Amende M169** : une partie de la `0.7.6` garde le Premier Héros |
| **M172** | Chaque victoire remet la mémoire à neuf, même avec la même classe |
| **M173** | L'épée, le bâton et le chapeau tombent ; la hache disparaît |
| **M174** | Le film et les instants du Premier Héros, visage caché à genoux |
| **M175** | Après l'éclair, il est le Premier Héros, éclats et mort compris |
| **M176** | « Le prix » dure 6,55 s et se passe d'un appui |
| **M177** | « La suite » n'a qu'un bouton, « Accueil » |
| **M178** | Les mots : accords, premier dialogue, anglais. **Amende M156 et M162** : infobulles du boss sans « il » |
| **M179** | Le menu DEBUG choisit le boss final et n'écrit rien |
| **M180** | Un double appui ne fait jamais manquer un temps des scores |

### 2.2. À l'implémentation

**Une seule décision a manqué au lot**, M180. Le filet n'a pas joué.

**Les relectures.** Le lot : 2 bloquants, 4 moyens, 5 mineurs, 2 de rédaction, corrigés avant de coder. La revue d'ensemble : 0 bloquant, 0 moyen, 3 mineurs, 3 de rédaction, corrigés sauf un : rouvrir la `0.7.6` après une victoire en `0.7.7` efface le vainqueur, les sauvegardes étant jetables avant la `1.0`.

**Le plan de délégation (P17)**

| Moment | Prévu | Réel |
|:---|:---|:---|
| 1 | T1 et T2, 2 agents | comme prévu |
| 2 | T3, T4 et T2, 3 agents | comme prévu ; les scènes écrites pendant T3 |
| 3 et 3 bis | export et cahier, puis T5 | T5 faite par la piste des scènes ; le cahier pendant les retouches des scores |
| 4 et 5 | la revue, puis 1 agent à l'essai | l'essai à deux agents, notes et mémoire du projet en même temps |

## 3. Les tests manuels

[Le cahier](2026-12-30-biomes-vague-7-tests-manuels.md) : vingt-deux tests, **validés en bloc par le propriétaire le 30/12**, sans plateforme précisée ; onze points à juger, dont les dix premiers, M171 à M180, validés le 30/12. Deux agents l'ont joué sur le jeu web : tout passe. Un défaut mineur que ni les tests ni la revue n'avaient vu, corrigé : les yeux blancs du Berserker, hauts d'un pixel, clignotaient en petite fenêtre.

L'écriture du cahier, elle, a trouvé un défaut avant l'essai : en animations réduites, un double appui faisait manquer la suite.

**Pas joué par les agents** : Windows, Firefox, Safari, un vrai téléphone et son bouton « retour ».

## 4. Laissé ouvert, et pour la file

- **De petits arrêts** sur le web en debug : 0,2 à 0,3 s à l'entrée en combat après la transformation, 0,2 s à l'ouverture du livre. À remesurer sur le jeu publié.
- **« Gelé »** reste au masculin sur la Mage oubliée : le mot vient du Gel, commun à tous.
- **L'éditeur de contenu** ne connaît pas `heirOf` ni `taken` : une classe créée par lui empêche le jeu de charger tant qu'elle n'a pas son héritier.
- **Vu en passant, ancien ou non daté** : à l'accueil, trois boutons restent en français dans le jeu anglais ; l'infobulle du boss cache le haut de sa tête sur la carte ; les titres « Audio » et « Flashs » des réglages sont presque illisibles ; le contour jaune reste sur l'ennemi après la carte jouée.
- **La suite de tests** : `entity_writer_test` prend 92 s à lui seul ; le découper rendrait la suite plus courte.
- **`progress.md`** est à 59 646 octets pour 60 000 : la vague 8 devra archiver.

## 5. Les leçons

1. **Plusieurs `flutter test` en même temps écrivent le même fichier de cache**, et l'un d'eux échoue ou se fige. *Amendement : donner à chaque commande son propre `--dart-define`, qui change le nom du fichier.*
2. **Écrire le cahier en vérifiant chaque attendu dans le code trouve des défauts** : celui des animations réduites est venu de là. *Amendement : rien, P10 le demande déjà.*
3. **Un détail d'un pixel disparaît quand l'image est réduite.** *Amendement : une piste d'images se regarde aussi à 1280 × 720.*
4. **Le lot vérifié avant de coder a payé** : ses deux bloquants auraient arrêté deux pistes. *Amendement : rien.*

## 6. Les statistiques de la session

**Mesuré le 30/12/2026 à 06:47**, avant le commit de §3.8 — sessions : 1 · arrêts : 1 (la question du mode, à l'ouverture) · durée : 2 h 54 de bout en bout · tours de spec : 1 · tours de plan : 0
Prix lus le 30/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.6 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0662 $ (BCE, 29/12/2026)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 19 | — | 3 h 19 | 0 h 07 | 2 h 05 | 5 h 51 |
| Agents | 2 | — | 9 | 2 | 1 | 14 |
| Appels au modèle | 37 | — | 319 | 18 | 70 | 444 |
| Jetons traités, dont hors cache | 7,76 M, dont 0,82 M | — | 67,70 M, dont 3,17 M | 3,22 M, dont 0,35 M | 17,23 M, dont 0,60 M | 95,90 M, dont 4,94 M |
| Sortie (minimum) | 92 146 | — | 415 852 | 34 217 | 82 819 | 625 034 |
| Coût API — $ / € | 7,31 / 6,86 | — | 36,99 / 34,69 | 3,02 / 2,83 | 9,73 / 9,13 | 57,05 / 53,51 |

Tous les agents sont des Opus 5.6, sauf la lecture des prix (Haiku 5.5, non comptée). Le temps actif additionne des agents qui tournaient ensemble : il dépasse la durée. La vague 6 avait duré 4 h 42 et coûté 143,85 $.
