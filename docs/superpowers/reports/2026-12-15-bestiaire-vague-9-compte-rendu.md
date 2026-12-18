# Vague 9 — `0.6.9` — le tier 5 — compte rendu

**Branche** : `feat/v0.6.9-bestiaire-tier-5` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B273 à B282, §1.33 ; B283 à B286, §1.34) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_9_tier_5_lourd_spec.md) · **Fiche** : [vague 9](../../chantiers/chantier_bestiaire/vague_9_tier_5.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_bestiaire/README.md), §6)

*Ouvert le 15/12 à la fin de la partie 1 (le soin de soi, l'élan, la marque), complété à la fin de la partie 2 (les cinq ennemis), fermé à la fin de la vague.*

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-15-bestiaire-vague-9-tests-manuels.md), 17 tests) :
1. **La marque et la mort sous elle (T1 à T5).** Elle frappe à la fin du deuxième tour du héros, avant le Feu et les ennemis. Un héros qu'elle tue ne doit jamais voir de récompense, même si le dernier ennemi brûle.
2. **Le Bourreau (T6, T7).** 570 annoncés un tour avant ; le Gel au tour du coup l'annule. Un renfort monte le nombre ; une Faiblesse ne change pas la pastille, seulement le coup, comme pour tout ennemi.
3. **Le Démon (T8 à T10).** Ses deux seuils par de vraies cartes : seuls des PV baissés au menu de debug les ont franchis.
4. **Ce que personne n'a vu ni entendu (T13 à T16).** Un Bourreau tiré sans aide, l'esquive du Cavalier, le son à l'oreille.

**À juger (T17)** :
- la bannière « TOUR ENNEMI » couvre la barre du héros quand la marque frappe ; les nombres flottants restent lisibles ;
- les ombres du Démon, du Cavalier et de la Liche, reprises le 16/12 (« Corrections du 16/12/2026 ») ;
- le Démon champion déchaîné rapetisse ses voisins d'un cinquième.

**Les arbitrages que le joueur verra** : ceux que tu as tranchés, B283 à B286. Aucun autre : tous les choix faits sans toi sont de classe T, aucune décision absente, aucune décision B amendée hors de B286.

**Risques connus** : un coup de 570 à l'acte 21 n'a été joué que par un héros à 99 999 PV ; la difficulté réelle du tier 5 ne se lira qu'en partie. Le web et le mobile n'ont pas été lancés.

**Rejouer l'essentiel** :
```powershell
flutter test test/unit/combat_controller_test.dart test/unit/enemy_effect_resolver_test.dart test/encounter_system_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — le soin de soi, l'élan (un coup annoncé un tour plus tôt), la marque (un statut à échéance qui frappe avant la phase ennemie), sa languette, son médaillon et son coup, les gardes d'un combat fini, le bouton de debug | 8 commits (`8339836b..4fb00f3f`), correction de la revue d'ensemble comprise ; revue par tâche pour la tâche 4 (la marque et la fin du combat, à risque) et la tâche 5 (l'écran), approuvées sans critique ni important ; revue d'ensemble « prête après corrections », sans critique ni important | 2188 → **2216** | propre |
| Partie 2 — les quatorze images, les cinq `enemy.json` (Liche mineure, Bourreau, Cavalier de la mort, Golem moine, Démon enchaîné), le test des tirages étendu au tier 5 | 2 commits (`02c7cb98..5bdc6982`) ; une seule revue neuve pour la tâche 8, à risque, et l'ensemble de la partie : « prête », aucun constat dans la donnée ; les cinq joués dans l'application Windows, un cycle entier chacun, actes 21 et 18 | 2216 → **2216** | propre |

Version visée `0.6.9`, base `ada74adc` (`main`). Les outils : Superpowers 7.0.0 (`bb92a77`), Claude Code 2.1.340.

## 2. Les arbitrages

Une ligne par arbitrage. Les décisions A1 à A37 et C1 à C16 sont au fichier de lot, §2, avec leur raison ; leurs options écartées, à son §6.

### 2.1. Au fichier de lot et à sa relecture

| Question | Cl. | Choix | Filtre |
|:---|:---:|:---|:---|
| Le poids | T | Lourd — S1, S2, S3, S5, S7 | README §6.1 |
| Ce que l'état du Cavalier change à sa marque (P1) | P | Sa Puissance reçue et sa Faiblesse comptent à la pose, comme pour un coup | **B283** |
| Les textes neufs (P2) | P | « Marque », « Élan », et les textes du §2.4 | **B284** |
| Les gestes (P3) | P | L'attaque pour la marque, le renfort pour l'élan | **B285** |
| Le titre du tour d'élan (Q4) | D | « Hache levée » : une exception à B180, pour l'élan seul. Le rédacteur la tenait pour une reprise de B278 ; reclassée D et posée au propriétaire | **B286** |
| Un élan devant une phase pondérée ou sous condition (tour, moyen) | T | Refusé au chargement : son premier coup ne serait pas connu d'avance (A6) | 4, 6 |
| La marque dans la riposte (tour, moyen) | T | La riposte ne l'admet pas (A37) | 5, 7 |
| Un héros mort sous la marque (A20) | T | Aucun pas de la phase n'écrit plus : sans cela, le Feu du dernier ennemi donnait la victoire à un mort | 1 (ADR-122), 5 |
| `baseDamage` de la Liche, du Cavalier, du Démon (C4) | T | 16, 15 et 10, et non 22, 18 et 24 du catalogue : leurs petits coups auraient été gonflés | 1 (B281) |

### 2.2. À l'implémentation de la partie 1 (SDD)

Aucune décision absente au sens du README §6.5.

| Tâche | Choix | Coût s'il est faux |
|:---|:---|:---|
| 1 | Un test de textes affichés, ajouté par l'implémenteur, retiré (README §6.5, règle 1) | un texte vu au test manuel seulement |
| 2 | Le montant de l'élan se calcule dans `EnemyInstance.effectiveIntentOf`, à chaque lecture | un déplacement de code |
| 3 | La troisième famille de statuts se nomme `deadline` ; la Faiblesse passe par `DamagePipeline.weakened`, extraite et partagée | un renommage |
| 4 | La garde « combat fini » couvre aussi `enemyActions`, que la liste d'A20 ne nommait pas | aucun |
| 4 | `skipEnemyPhase` (debug) entre deux marques les décompte deux fois : dit au commentaire, sans code | une marque un tour trop tôt, en debug |
| 4 | L'écran de combat quitté pendant la phase : défaut antérieur, laissé hors du lot (§4) | une erreur asynchrone, sans dommage d'état |
| 5, 6 | Les outils passent avant l'écran : leur bouton sert à voir la marque | aucun |
| 5 | La bannière « TOUR ENNEMI » cède à l'écran de mort (`game_screen.dart`, hors de la fiche de la tâche) | une condition à retirer |
| 5 | L'Armure perdue et les PV perdus à une marque partent de part et d'autre du héros ; un coup ordinaire garde leur chevauchement | deux constantes |
| 5 | La bannière couvre la barre du héros quand la marque frappe : laissé au propriétaire, au test | la perte se lit aux nombres flottants |
| 6 | Le rouge du test n'a pas été vu avant le code | un test qui ne garderait rien ; relu en revue d'ensemble |
| revue | Corrigés : la famille livrée de la marque n'avait aucun test, une description d'ARB, un commentaire. Laissés : un crâne qui peut passer sur le bouclier précédent à trois marques du même soir ; un élan devant un coup perçant ou à complément, qui ne dirait que le montant ; un élan qui ne s'écrit pas par le seul formulaire de l'éditeur | des gênes brèves, ou sans ennemi livré |

### 2.3. À l'écriture et à l'implémentation de la partie 2

Aucune décision absente ; aucune question P ni D.

| Question | Cl. | Choix | Coût s'il est faux |
|:---|:---:|:---|:---|
| La revue de la tâche 8 et celle de la partie | T | Une seule, par un agent neuf : deux tâches de code, 34 Ko de diff, la tâche 9 n'écrit rien | un regard neuf au lieu de deux |
| L'esquive du Cavalier | T | 15 (B281) ; « comme le Kobold éclaireur », qui est à 20, ne valait que pour la forme du trait ; C3 reformulée | 5 points d'esquive |
| C16, les épées d'un renfort | T | Rectifiée sur le constat du jeu : un grand ennemi au sommet de l'arc seulement | aucun |
| Deux ombres mal posées : le Démon à genoux, une quinzaine de pixels trop basse ; le Cavalier, sous ses seuls sabots avant | T | Laissées : sprites validés par le propriétaire, `art_src` hors de la vague ; au cahier manuel | une retouche après le test, comme à la vague 8 |
| Un soin de soi n'affiche aucun nombre ; la pastille d'un ennemi gelé redevient rouge une demi-seconde | T | Laissés : antérieurs à la vague ; au cahier et à la file | deux gênes d'écran |
| La note de version | T | Une ligne « Corrections » (mourir pendant le tour ennemi ne donne plus la victoire) écrite puis retirée : en `0.6.8` le héros ne perd aucun PV entre la fin de son tour et le Feu ennemi, seule la marque crée le cas | une ligne à remettre |

## 3. Les tests manuels

[17 tests](2026-12-15-bestiaire-vague-9-tests-manuels.md), du plus risqué au moins risqué, écrits sur les rapports des tâches ; quatre attendus corrigés contre le code avant le commit. Résultat : à remplir par le propriétaire.

## 4. Trouvé périmé, et pour la file

- Le catalogue des ennemis donnait un `baseDamage` de 22, 18 et 24 à la Liche, au Cavalier et au Démon : il aurait gonflé leurs petits coups (C4) ; corrigé.
- C3 citait le Kobold éclaireur pour une esquive de 15 alors qu'il est à 20 ; C16 plaçait mal les épées du Cavalier renforcé ; corrigées.
- **Pour la file** (antérieurs à la vague) : un soin de soi n'affiche aucun nombre ; la pastille d'un ennemi gelé redevient rouge une demi-seconde après son tour perdu ; l'écran de combat quitté pendant la phase ennemie lit `ref` après sa destruction (`game_screen.dart`), sans dommage d'état, sur une fenêtre que la marque élargit de 0,7 à 1,1 s.
- Pour la `0.7.0` : un élan devant un coup perçant ou à complément ne dirait que son montant ; aucun ennemi livré n'est dans ce cas.

## 5. Les leçons

1. **L'essai à blanc des données pendant l'écriture des tâches** (les cinq fiches et les quatorze images, dans une copie jetable) a donné la liste exacte des six tests à mettre à jour : la partie 2 n'a connu aucune correction de code. Amendement proposé au README §6.3 : l'essai à blanc devient une étape du rédacteur quand la partie ne livre que des données.
2. **Une décision reclassée par l'orchestrateur** : le rédacteur tenait « Hache levée » pour une reprise de B278, alors qu'elle s'écartait de B180. Amendement : au gabarit du rédacteur, toute exception à une décision B se pose en D, même si une autre décision B la suggère.
3. **Un cahier manuel écrit sur les rapports portait quatre attendus faux**, dont la Faiblesse lue dans la pastille. C'est la deuxième vague de suite. Amendement : au gabarit du cahier, chaque attendu chiffré qu'aucun rapport n'a vu se vérifie dans le code avant d'être écrit.

## 6. Les statistiques de la session

**Mesuré le 16/12/2026 à 00:16**, avant le commit de §3.8 — sessions : 1 · arrêts : 2 (la réponse au push de `main`, 19:36 → 20:12, 36 min ; la relecture, 20:51 → 20:56, 5 min 31 s) · durée : 4 h 43 de bout en bout (19:33 → 00:16), dont 4 h 02 hors arrêt et 2 h 20 de travail de l'orchestrateur · tours de spec : 1 · tours de plan : 0
Prix lus le 16/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ ; Sonnet 5.5 : 2 / 2,50 / 4 / 0,10 / 10 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0733 $ (BCE, 15/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 1 h 02 | — | 2 h 48 | 0 h 24 | 2 h 20 | 6 h 33 |
| Agents — Opus / Sonnet | 3 / 0 | — | 10 / 4 | 1 / 3 | Opus 5.5 | 14 / 7 |
| Appels au modèle | 103 | — | 273 | 77 | 103 | 556 |
| Jetons traités, dont hors cache | 23,46 M, dont 2,87 M | — | 49,33 M, dont 3,01 M | 11,86 M, dont 0,95 M | 26,29 M, dont 0,83 M | 110,93 M, dont 7,66 M |
| Sortie (minimum) | 238 866 | — | 340 340 | 95 035 | 105 347 | 779 588 |
| Coût API — $ / € | 23,21 / 21,62 | — | 28,72 / 26,75 | 7,04 / 6,56 | 13,79 / 12,85 | **72,76 / 67,79** |

Les colonnes : *Spec*, le rédacteur du fichier de lot (tâches de la partie 2 comprises), la page de maquettes et le vérificateur ; *Implémentation*, les tâches 1 à 9, les revues des tâches 4 et 5, les deux revues d'ensemble et le correcteur ; *Fin de vague*, la note de version, la mémoire et le cahier des tests manuels. L'agent de mesure est exclu. Le total est un minimum : 22 compactions et 4 questions annexes n'ont pas laissé leur consommation dans les transcriptions.

## Corrections du 16/12/2026

**Le test du propriétaire** : les ombres du tier 5. Corrigées en `ec42c669`, dans les quatre sources `.aseprite` puis réexportées ; les créatures restent identiques au pixel près. Le Démon à genoux : l'ellipse sous les genoux, et non à la hauteur des anneaux plantés devant lui. Le Démon déchaîné, décalé à gauche : sous les pieds et les boulets. Le Cavalier : sous les quatre sabots. La Liche : aucune ombre. Le test strict des sprites admet la Liche sans ombre, et une ombre plus haute que le sol pour le seul Démon à genoux ; un test garde cette tolérance. Vus en combat dans l'application Windows, à l'acte 21, les trois formes du Démon ensemble. 2217 tests verts, `dart analyze` propre.

**Mesuré le 16/12/2026 à 01:14** — sessions : 1 (la même) · arrêts : 0 · durée : 10 min (01:05 → 01:14), sans agent · 17 appels au modèle · 5,54 M de jetons traités, dont 0,07 M hors cache · sortie 17 235 · **1,98 $ / 1,85 €**, tout à l'orchestrateur (prix et taux de la mesure du même jour) ; l'écriture de cette section n'est pas comptée.

**Puis les formes du Démon** (B287), en `15c08f2c` : debout, il faisait moins de masse qu'à genoux (12 893 pixels opaques contre 15 772), le générateur ayant musclé la seule forme à genoux. Debout et déchaîné refaits sur la même graine, en carrure massive, à `H7` et `H8` ; à genoux, inchangé. Sept images, deux tours. Seules les tailles du test des canevas changent. Vu en combat à l'acte 21 ; le champion ne l'a pas été. Le déchaîné, d'abord à 360 pixels, est ramené à 330 (`6a131bd9`) par le propriétaire : l'arc borne la hauteur près de son sommet, il s'y affiche à 327 dans les deux cas, et à 360 il réduisait tous les ennemis à 91 % au lieu de 99 % (mesuré en jeu). 2217 tests verts, `dart analyze` propre.

**Mesuré le 16/12/2026 à 01:47** — sessions : 1 (la même) · arrêts : 1 (le choix des formes) · durée : 24 min (01:23 → 01:47), sans agent · 25 appels au modèle · 7,08 M de jetons traités, dont 0,32 M hors cache · sortie 24 880 · **4,43 $ / 4,13 €**, tout à l'orchestrateur ; l'écriture de cette section n'est pas comptée.

**Mesuré le 16/12/2026 à 02:01, pour le retour à 330 pixels** — sessions : 1 (la même) · arrêts : 0 · durée : 11 min (01:50 → 02:01), sans agent · 14 appels au modèle · 4,58 M de jetons traités, dont 0,14 M hors cache · sortie 14 875 · **2,31 $ / 2,16 €** ; l'écriture de cette ligne n'est pas comptée.
