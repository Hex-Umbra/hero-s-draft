# Rotation de `activeContext.md` — 2026-12-10 — le journal de run

Sortie de `../_memory_bank/activeContext.md` le **2026-12-10**, à l'entrée du tri des tests
([ADR-137](../_adr/ADR-137-ce-qu-un-test-garde.md)). La FIFO à trois livraisons fait sortir la plus
ancienne, verbatim :

3. **Le journal de run** (2026-12-05 → 2026-12-07, branche `feat/journal-de-run` ; hors des vagues, sans version : PR #76, fusion `932081df`) — **l'instrument de la difficulté**, build de debug seulement : `RunJournalController` écrit huit types d'événements dans un `.jsonl` par run ; à chaque fin d'acte, sept critères jugés contre `tool/run_journal/difficulty_targets.json`, lus dans l'onglet Journal du tiroir de debug. Ses trois runs ont nourri B199 à B215 — [`_patterns/18-1`](../_patterns/18-1-journal-de-run.md), [spec](../../docs/superpowers/specs/2026-12-05-journal-de-run-design.md).
