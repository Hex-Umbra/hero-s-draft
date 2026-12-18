# Proposition — le workflow allégé par vagues, à l'essai en vague 6 du bestiaire

> **Statut** : proposition du 04/12/2026, **ses six questions tranchées par le propriétaire le même jour** (§10) : l'essai se fera en vague 6. **La méthode est amendée le même jour** : elle fait foi au [README du bestiaire](../chantiers/chantier_bestiaire/README.md), §6 ; ce document garde le pourquoi. Le [fichier d'orchestration](01-10-2026_orchestration_chantier_economie_et_catalogue_Fable5.md) reste figé. Elle naît d'une discussion avec le propriétaire sur le temps et les jetons que coûtent la spec et le plan. Elle reprend R31 ([audit du 05/10](05-10-2026_audit_workflow_ia_et_orchestration_par_vagues.md), essayé une fois, sans verdict : [ADR-120](../../.obsidian_vault/_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) D5) et l'étend à tous les lots, selon leur poids.

## 0. Pour le propriétaire

**L'idée** : un seul document par lot, court, qui garde **tes décisions** et la **liste des tâches** ; plus de plan ; plus de boucle de vérification sur des documents. La vérification se déplace vers le code : les tests écrits avec chaque tâche, une seule relecture du diff, puis ton test manuel.

**Ce que tu as tranché le 04/12** : les six questions du §10 ; le texte ci-dessous suit tes réponses.

## 1. Pourquoi

- **Le coût est dans les documents, pas dans le code.** L'audit du 05/10 mesurait, sur trois vagues, **73 à 76 % des jetons en specs et plans**, 5 à 8 % en implémentation. ADR-108 a réduit les plans à des décisions ; le constat reste vrai en forme : la vague 5 du bestiaire a produit une spec de 95 Ko, un plan de 105 Ko (partie 1) et un de 47 Ko (partie 2), plus trois fichiers de vérifications — environ 270 Ko de documents.
- **Ce qui coûte, c'est la taille multipliée par le nombre de lecteurs neufs.** En vague 5 : la spec, deux tours, trois vérificateurs au premier ; le plan de la partie 1, trois tours, rejoué dans un clone avec trente-trois mutations puis vingt fois ; celui de la partie 2, deux tours, rejoué dans deux clones. Chaque implémenteur et chaque relecteur de SDD relit ensuite le plan, tâche par tâche.
- **Une grande part de ce que trouvent les vérificateurs de plan, le code le trouve gratuitement** : une signature absente, un décompte de tests faux, un import oublié — `dart analyze` et `flutter test` les voient à la première exécution.
- **Le seul essai d'allègement a tenu.** R31, en vague 6 du chantier économie : le plan sans spec a coûté **30,54 $** et 64 min d'agents, en trois tours, sans arrêt, contre 59,63 $ (vague 4) et 198,77 $ (vague 5) avec spec ; aucun constat n'est né d'une décision absente. Un seul essai, sur un lot moyen : un indice, pas une preuve.

## 2. Ce qui ne change pas

- Les **classes T · P · D** et l'arbre de décision (orchestration §5) ; les **questions P tranchées avant l'ouverture**, sur maquettes quand elles se voient (prérequis des fiches).
- La **porte d'entrée**, la **branche**, la **porte de sortie** ; les **garde-fous** (§6), sauf les tours de vérification, qui disparaissent avec les boucles.
- L'**implémentation par sous-agents** et toutes ses contraintes (§3.5) ; les **tests de calculs, pas d'écrans** (D77) ; les **skills de fin de vague**, le **compte rendu**, les **tests manuels**, le **suivi**, le **journal**.
- Le **fichier d'orchestration reste figé** (ADR-120) : un amendement adopté s'écrirait dans le README du bestiaire (§9).

## 3. Le triage — le poids d'un lot

Le poids ne se mesure pas à la taille du code mais au **coût d'une erreur découverte tard**. Sept signaux, relevés sur la fiche avant d'écrire quoi que ce soit :

| # | Signal | Exemple |
|:---:|:---|:---|
| S1 | **Un affichage nouveau**, que seul ton test manuel verra | la mise en scène (vague 3 bis) |
| S2 | **Un mécanisme nouveau**, pas du contenu | l'invocation, les phases ; ajouter un ennemi en JSON n'en est pas un |
| S3 | **Le déroulé du combat** : l'ordre des phases, le moment d'un tirage ou d'un vieillissement | le vieillissement des statuts (vague 5, D2) |
| S4 | **La sérialisation** d'un état qui dure | — rare avant la `1.0` : les sauvegardes sont jetables |
| S5 | **Plusieurs couches à la fois** : données, modèle, contrôleur, Flame ou UI | |
| S6 | **Plus de deux questions P** dans la fiche | |
| S7 | **Un format difficile à défaire**, que des vagues suivantes devront reprendre | le format des phases, que le Dragon et les boss reprendront |

**La règle** : 0 ou 1 signal, **léger** ; 2 ou 3, **moyen** ; 4 ou plus, **lourd**. Les seuils sont une première estimation, à recaler après deux vagues.

**Qui le fait** (Q1) : **l'orchestrateur**, à l'ouverture de la vague, comme il juge déjà de son importance. Il relève les signaux sur la fiche, en déduit le poids, et l'écrit au journal et en tête du fichier de lot (« lourd — S1, S2, S3, S5, S6, S7 »). La ligne « Poids » de la fiche reste une indication ; un écart entre elle et le triage se signale au compte rendu.

## 4. Les trois voies

| | Léger | Moyen | Lourd |
|:---|:---|:---|:---|
| **Document** | aucun : la liste des tâches tient dans le brief de l'implémenteur, copiée au compte rendu | le **fichier de lot** (§5) | le fichier de lot, avec ses maquettes ; un lot découpé en parties |
| **Relecture avant le code** | — | **toi** : l'intention et les décisions ; quelques minutes | toi, sur maquettes, puis **un seul vérificateur neuf, un seul tour**, après tes réponses (§6, Q3) |
| **Implémentation** | tâche par tâche, tests d'abord | idem | idem ; les tâches de la partie 2 s'écrivent après l'implémentation de la partie 1, comme aujourd'hui |
| **Revue** | une relecture du diff | une relecture du diff ; une revue par tâche pour la tâche à risque | idem |

![Le cheminement d'un lot](04-12-2026_workflow_allege_par_vagues.svg)

## 5. Le fichier de lot

**Où** (Q2) : **dans le répertoire du chantier**, sous `spec/`, nommé d'après la fiche de la vague, suivi de son poids et du mot `spec` : `docs/chantier_<chantier>/spec/vague_<n>_<sujet>_<poids>_spec.md` — pour la vague 6, `docs/chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md`, à côté de sa fiche `vague_6_tier_3.md`. Une vague à deux lots ajoute `_lot_<n>` avant le poids. Une ligne dans `docs/INDEX.md`, comme une spec. **Pas de fichier de vérifications** : les options écartées tiennent dans sa dernière section, une ligne par arbitrage.

**Plafond** : 25 Ko pour un lot moyen, 35 Ko pour un lot lourd. Un fichier qui le dépasse déclenche le filet (§8).

**Ses sections, dans l'ordre** :

1. **L'intention** — en cinq lignes au plus : ce que le joueur verra, ou ne verra pas.
2. **Les décisions** — une ligne chacune : la question, sa classe, le choix, sa raison en une phrase, le filtre de §5 qui l'a tranchée pour une T, la décision B qu'elle reprend pour une P.
3. **Ce qui ne doit pas changer** — les invariants et les comportements existants à protéger, chacun avec le test existant qui le garde quand il y en a un.
4. **Les risques** — trois à cinq modes d'échec qu'aucun test ne garde encore, chacun confié à une tâche ; la tâche à risque de la fiche en tête.
5. **Les tâches** — par tâche : les fichiers touchés, le comportement attendu, les **tests nommés par la règle qu'ils gardent** (« un invoqué ne dépasse jamais le plateau »), la commande de vérification.
6. **Les options écartées** — une ligne par arbitrage.

**Ce qu'il ne contient pas** : les signatures exactes, le total de tests attendu, le code — sauf un algorithme que la fiche impose ligne à ligne. L'implémenteur les trouve en lisant le code ; le compilateur et les tests les vérifient.

**Qui l'écrit** : un agent rédacteur, à partir de la fiche, du cadrage et des réponses P. Il classe chaque question qui naît en écrivant ; l'orchestrateur confirme les T et **arrête sur une P ou une D**, comme aujourd'hui.

## 6. La relecture avant le code

- **Toi, toujours** (voies moyenne et lourde) : tu lis l'intention et les décisions, tu confirmes ou tu renverses. Un renversement amende le fichier, sans autre tour.
- **Un vérificateur neuf, pour la voie lourde seulement** (Q3), **après tes réponses aux questions posées sur maquettes** : il lit le fichier tel que tes réponses l'ont amendé. **Un tour, complet, sans rejeu dans un clone et sans tour différentiel**. Sa grille est courte : une décision qui contredit une décision B acquise ; un invariant oublié ; une tâche qui ne garde pas sa règle ; un risque sans tâche. Le rédacteur corrige ; **personne ne revérifie**. Un constat bloquant qu'il conteste, l'orchestrateur le tranche par §5.

## 7. L'implémentation et la revue

- **SDD, comme aujourd'hui**, avec trois différences :
  1. l'implémenteur reçoit **sa tâche du fichier de lot**, et la section « Ce qui ne doit pas changer » ;
  2. **la revue par tâche ne se fait que pour la tâche à risque** (question Q4) ; pour les autres, `dart analyze` propre et `flutter test` vert à la fin de la tâche suffisent ;
  3. **la revue d'ensemble reste**, par un agent neuf, sur le diff du lot, contre le fichier de lot.
- **S'arrêter et demander** : un implémenteur qui rencontre une décision que le fichier ne prend pas **ne la prend pas**. Il s'arrête et la rend à l'orchestrateur, qui la classe : T, il la tranche, l'ajoute au fichier et au compte rendu ; P ou D, la vague s'arrête (orchestration §6).
- **Les tests s'écrivent avec la tâche, avant son code** (TDD), jamais en fin de lot : écrits après, ils valident le code tel qu'il est plutôt que la règle voulue.
- La règle d'arrêt des tests rouges ne change pas : deux tentatives sur une même tâche, puis l'arrêt.

## 8. Le filet

Le lot repasse au cycle actuel — une spec, puis un plan, vérifiés comme aujourd'hui, **un tour chacun au plus** — si l'un de ces cas se présente (question Q5) :

- le fichier de lot dépasse son plafond (§5) ;
- le vérificateur de la voie lourde rend plus de deux constats bloquants ;
- l'implémentation rend **trois décisions absentes ou plus** sur un même lot.

L'orchestrateur ne bascule pas seul : il s'arrête, et **tu choisis**. Le compte rendu note la bascule et son motif.

## 9. L'essai

### 9.1. En vague 6, voie lourde

La [fiche de la vague 6](../chantiers/chantier_bestiaire/vague_6_tier_3.md) la dit déjà lourde, et le triage le confirme : **S1** (la lecture d'une phase), **S2** (les phases), **S3** (l'intention annoncée doit être celle qui se résout quand un coup franchit un seuil), **S5** (données, modèle, `TurnPhaseManager`, panneau, fiche, éditeur, debug), **S6** (six questions P), **S7** (le format que le Dragon et les boss reprendront) — six signaux, S4 seul absent.

- **Son fichier de lot** : `docs/chantiers/chantier_bestiaire/spec/vague_6_tier_3_lourd_spec.md`, si le triage de l'orchestrateur confirme le poids.
- **Deux parties, comme la fiche les propose** : les mécanismes, puis les ennemis. Le fichier de lot écrit les décisions des deux et les tâches de la première ; les tâches de la seconde s'ajoutent après l'implémentation de la première.
- **Ses prérequis font déjà une grande part du travail** : la liste des ennemis, les sprites et les réponses P sur maquettes, avant l'ouverture. Le fichier de lot n'a plus qu'à les reprendre.
- **La tâche à risque** est celle de la fiche : les phases et l'annonce.
- **Elle ne s'ouvre qu'avec ses sprites** (B51, B65) : l'essai attend leur livraison.

### 9.2. Comment le juger

Le compte rendu de la vague 6 le juge dans une leçon de son §5, comme R31 l'avait été :

| Mesure | Source | Comparée à |
|:---|:---|:---|
| Coût et durée, par étape | le mod `suivi-vagues` (au tarif API) | les vagues 4 à 6 du chantier économie (comptes rendus) ; les comptes rendus du bestiaire ne chiffrent pas leur coût |
| Volume des documents | la taille du fichier de lot | environ 270 Ko en vague 5 du bestiaire |
| Décisions absentes, remontées par l'implémentation | le compte rendu | — |
| Défauts trouvés à ton test | les tests manuels | vague 4 : aucun sur 28 ; vague 5 : un sur 12 |
| Bascules par le filet, arrêts | le journal | — |

**Le verdict est à toi** : tu gardes la méthode pour les vagues suivantes, tu l'ajustes, ou tu reviens au cycle actuel.

### 9.3. Ce qui changerait, si tu l'adoptes

**Fait le 04/12**, sauf le mod et l'ADR : le README §6, la fiche de la vague 6, `CLAUDE.md`. Reste **le mod `suivi-vagues`** (dépôt à part), et **l'ADR** après le verdict.

- **Le README du bestiaire** : une section « La méthode allégée » qui remplace, à partir de la vague 6, l'orchestration §3.3, §3.4, la revue par tâche de §3.5 et les gabarits §4.1 à §4.4, §4.6 ; le gabarit du rédacteur du fichier de lot et celui du vérificateur de la voie lourde ; les colonnes « Spec » et « Plan » du journal réunies en « Fichier de lot ».
- **La fiche de la vague 6** : la ligne « Poids » avec ses signaux.
- **Le mod `suivi-vagues`** : ses étapes 3.3 et 3.4 et leurs frises de tours deviennent une étape « fichier de lot » avec, pour un lot lourd, son unique vérification.
- **`CLAUDE.md`** : la carte documentaire — « ce qui est conçu mais pas construit » vit aussi dans `docs/chantier_<chantier>/spec/` ; et la table des fichiers du README du bestiaire reçoit le répertoire `spec/`.
- **Un ADR**, par `memory-bank-sync`, une fois le verdict rendu.

## 10. Les questions au propriétaire

| # | Question | Recommandation | **Réponse du propriétaire, 04/12** |
|:---:|:---|:---|:---|
| **Q1** | Faire l'essai en vague 6, en voie lourde ? | **Oui** : c'est sur les vagues lourdes que le coût explose ; un essai sur un lot moyen ne l'apprendrait pas | **L'essai se fait ; l'orchestrateur trie la vague**, comme il juge déjà de son importance (§3) |
| **Q2** | Le nom du fichier de lot : `…-lot.md` dans `docs/superpowers/specs/` ? | Oui : il prend la place de la spec, au même endroit | **Dans le répertoire du chantier, sous `spec/`**, avec le nom de la vague, son poids et le mot `spec` (§5) |
| **Q3** | Voie lourde : un vérificateur neuf, un tour (§6), ou aucun ? | **Un tour** pour l'essai : un format que les boss reprendront mérite un regard neuf ; à retirer si son verdict est maigre | **Un vérificateur, après tes réponses aux questions sur maquettes** (§6) |
| **Q4** | Qui nomme les tâches à risque, seules à garder une revue par tâche ? | **La fiche**, comme aujourd'hui (« Tâche à risque ») ; le rédacteur peut en proposer une de plus, l'orchestrateur confirme | La recommandation |
| **Q5** | Les trois déclencheurs du filet (§8) ? | Tels quels pour l'essai | La recommandation |
| **Q6** | Les seuils du triage (0–1 · 2–3 · 4 et plus) ? | Tels quels, recalés après deux vagues | La recommandation |
