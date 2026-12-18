---
description: Opening decisions of the biomes programme (P-10, P-11, P-12) — the owner adopts ten of the eleven method amendments ADR-141 D3 left open (all but P3, keeping long-review packets on file), their text living in the biomes README §6.3; and sets a durable versioning rule, one wave = one version with strictly consecutive numbers, never skipping to a round minor for a large feature; settles ADR-141 D3, completes ADR-102
---

# ADR-142 — Dix Retouches de Méthode Adoptées, et des Versions sans Trou

### Statut

✅ Accepté — 2026-12-18, à l'ouverture du chantier des biomes
([README du chantier](../../docs/chantiers/chantier_biomes/README.md)). **Décision de méthode, sans
code.** **Tranche D3 d'[ADR-141](ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md)** ;
**complète [ADR-102](ADR-102-chantier-par-vagues-une-version-par-vague.md)**.

### Contexte

ADR-141 laissait onze amendements proposés, P1 à P11, à trancher à l'ouverture du chantier suivant.
Ce chantier a aussi proposé de sauter de `0.7.5` à `0.8.0`, pour marquer la finale du jeu. Le
propriétaire a refusé : « on ne saute jamais de version ».

### Décision

**D1 — P1, P2 et P4 à P11 sont adoptés ; P3 est écarté** (garder en fichier les paquets d'une revue
longue : un incident technique, une seule fois, sans perte). Leur texte fait foi au README du
chantier des biomes, §6.3.

**D2 — Une vague, une version, et aucun numéro ne se saute**, quelle que soit la taille de ce qu'elle
livre. Si une autre livraison publie entre deux vagues, elle prend le numéro suivant et les vagues
restantes glissent d'un cran. Le numéro se fixe à l'ouverture de la vague.

### Preuves dans le code

Aucun code : la décision porte sur la manière de travailler. Elle est écrite au
[README du chantier](../../docs/chantiers/chantier_biomes/README.md), §1 (D2) et §6.3 (D1).

### Conséquences

- Le chantier des biomes va de `0.7.1` à `0.7.7`, la finale comprise.
- Le texte de la méthode, au README du bestiaire, est clos et ne reçoit pas les dix retouches : un
  chantier suivant les lit au README des biomes.
