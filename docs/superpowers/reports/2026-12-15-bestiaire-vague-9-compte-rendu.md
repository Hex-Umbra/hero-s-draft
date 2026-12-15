# Vague 9 — `0.6.9` — le tier 5 — compte rendu

**Branche** : `feat/v0.6.9-bestiaire-tier-5` · **Cadrage** : [bestiaire, P-05](../../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md) (B273 à B282, §1.33 ; B283 à B286, §1.34) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantier_bestiaire/spec/vague_9_tier_5_lourd_spec.md) · **Fiche** : [vague 9](../../chantier_bestiaire/vague_9_tier_5.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantier_bestiaire/README.md), §6)

*Ouvert le 15/12 à la fin de la partie 1 (le soin de soi, l'élan, la marque), complété à la fin de la partie 2 (les cinq ennemis), fermé à la fin de la vague.*

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | `dart analyze` |
|:---|:---|:---|:---|
| Partie 1 — le soin de soi, l'élan (un coup annoncé un tour plus tôt), la marque (un statut à échéance qui frappe avant la phase ennemie), sa languette, son médaillon et son coup, les gardes d'un combat fini, le bouton de debug | 8 commits (`8339836b..4fb00f3f`), correction de la revue d'ensemble comprise ; revue par tâche pour la tâche 4 (la marque et la fin du combat, à risque) et la tâche 5 (l'écran), approuvées sans critique ni important ; revue d'ensemble « prête après corrections », sans critique ni important | 2188 → **2216** | propre |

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
