---
description: Amends ADR-113 after a second triage of the test suite (2667 to 2131 executed tests) — screen tests are banned even when written as pure functions in test/unit/, no test asserts a shipped balance value, and a characterization net written for a refactor is deleted by the task that finishes it; the three rules live in the bestiary README §6.5 and bind every lot file
---

# ADR-137 — Ce qu'un Test Garde : D77 Étendue aux Fonctions Pures, sans Valeur Livrée, sans Filet Survivant

### Statut

✅ Accepté — 2026-12-09, par le propriétaire, de méthode. **Amende
[ADR-113](ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md)** (D77), qui ne change que de
Statut ; **complète [ADR-133](ADR-133-la-methode-allegee-par-vagues.md)** : le texte fait foi au
[README du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md) §6.5, « Ce qu'un test garde ». Livré
hors des vagues, sans version, par la PR #80 (clôture : [`activeContext.md`](../_memory_bank/activeContext.md)).

### Contexte

Le 2026-12-09, le propriétaire demande à quoi servent 2 495 tests. D77 avait ramené la suite de 1916
à 1524 le 2026-11-04 ; elle était remontée de 971 déclarations en cinq semaines, et la vague 7 avait
écrit plus de lignes de tests que de jeu. Un second tri, fichier par fichier puis test par test, au
critère de D77 (« ce test rouge signalerait-il un bug que ni le propriétaire en jouant ni un autre
test ne verrait ? »), en retire 361 et en fusionne 226 en 79. **170 des retirés sont des tests
d'écran écrits après D77**, dans `test/unit/`, comme des calculs de position : D77 ne les arrêtait
pas, parce qu'elle nommait `test/widget/` et des widgets. Les autres : 80 doublons, 56 valeurs
d'équilibrage livrées figées, 33 lectures triviales d'un champ, 22 obsolètes — dont le filet de la
bascule des intentions (vague 3), resté après sa vague.

### Décision

**D1 — D77 vaut aussi dans `test/unit/`.** Un calcul de position, de taille, d'échelle, d'ordre de
dessin, d'icône, de couleur, de durée d'animation ou de texte affiché, l'ouverture d'une fiche par
un geste, est de l'écran, même écrit comme une fonction pure : il devient un point du fichier de
tests manuels. Reste un test un cas rare qu'on ne voit pas en jouant.

**D2 — Aucun test n'affirme une valeur d'équilibrage livrée** (PV, coût, dégâts, récompense,
durée) : il pose sa valeur dans une fixture, ou lit celle du JSON pour vérifier un calcul. Une
propriété de structure du contenu livré reste un gardien.

**D3 — Un filet de bascule meurt avec sa vague** : la tâche qui termine une refonte supprime le
test de caractérisation écrit pour elle ; le compte rendu le note.

**D4 — Les règles lient l'écriture** : le gabarit du rédacteur du fichier de lot (README §6.3) ne
prescrit aucun test contraire, le vérificateur d'un lot lourd (§6.4, point 4) et la revue
d'ensemble (§6.5) les contrôlent.

### Preuves dans le code

| Élément | Emplacement |
|:---|:---|
| Le texte qui fait foi | [README du bestiaire](../../docs/chantiers/chantier_bestiaire/README.md) §6.5, « Ce qu'un test garde » |
| La liste, test par test, et les mesures | [tri du 09/12](../../docs/possible_upgrades/09-12-2026_tri_des_tests_seconde_passe_Opus5.md) |
| Le tri appliqué | `9c1cc3a0` ; la sérialisation morte de `CombatState`, `CombatScale` et `EnemyInstance` retirée, `2cbd557f` ; les règles, `53a16c75` |

### Conséquences

- **2667 → 2131 tests exécutés**, 216 → 200 fichiers sous `test/` ; la durée de la suite ne bouge
  pas (2 min 06), le gain est dans ce qu'une vague maintient.
- **Les fusions gardent toutes leurs assertions** : un seul `test(` parcourt ses cas, chaque
  `expect` porte un `reason:` qui nomme le cas.
- **57 tests marqués `?`** dans le document du tri sont gardés, à trancher un jour par le
  propriétaire.
- **Ce qui ne change pas** : D77 et ses critères (ADR-113), la preuve rouge avant le code, `dart
  analyze` propre et la suite verte à chaque tâche.
