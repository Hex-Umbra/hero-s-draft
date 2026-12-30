# Archive — sorti de `progress.md` le 2026-12-30

Rotation FIFO du tableau `## 4. Historique des releases (10 dernières)` de
`_memory_bank/progress.md` : l'entrée `0.7.7` y est entrée, la plus ancienne en est
sortie. Ligne conservée **verbatim**, jamais réécrite.

| Version | Date | Titre | Clôture | Liens |
|:---|:---|:---|:---|:---|
| **0.6.7** | 2026-12-08 | La Difficulté Réinventée | PR #77, fusion `0654c655`, tag `v0.6.7`, CI et release vertes (2026-12-09) ; validée 29 sur 29 | Bestiaire, vague 7 ; [ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [ADR-136](../_adr/ADR-136-la-difficulte-sans-budget.md) |

Et le paragraphe « Hors build » de son §1, **verbatim**, réduit là-bas à un lien pour tenir le plafond :

**Hors build** — `tool/simulations/d26_economy_sim.dart`, entré dans `main` le 2026-10-01 : la
simulation de l'économie de deck, qui a mesuré les valeurs retenues par le brainstorm v3, avec sa
dernière sortie complète à côté d'elle, `d26_reference_output.md`. **Figée depuis ADR-108
(2026-10-13)** : aucune vague ne la relance ni ne la réaligne ; elle reste `dart analyze` propre —
[`_patterns/20-00`](../_patterns/20-00-simulation-de-l-economie-de-deck.md). Elle ne tourne plus depuis la vague 4 et ne lit
pas les cartes de lot de la vague 5 — accepté.
