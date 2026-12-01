# P-05 vague 4 — le tier 1, partie 2 — vérifications du plan

Ce fichier accompagne [le plan de la partie 2](2026-12-01-p05-bestiaire-tier-1-partie-2.md), écrit sur [la spec](../specs/2026-12-01-p05-bestiaire-tier-1-design.md) §10 et sur le code que la partie 1 a laissé (`db1c034c`). L'orchestrateur le tient (ADR-108 D4) : les options écartées des décisions du plan, et le journal des tours de vérification.

## 1. Les options écartées

Toutes de classe T, aucune visible du joueur.

| # | Question | Options écartées | Filtre |
|:---|:---|:---|:---:|
| D1 | L'ordre et le découpage | Les données avant les sprites (rouge en fin de tâche) ; une seule tâche | contraintes, puis 8 |
| D2 | Garder la borne de `_spriteFaults` | Aucun test ; une liste d'ids (refusée par O6) | 5, puis 8 |
| D3 | La rangée exacte de A19 | — | 1 |
| D4 | Relire les sprites dans l'arc | Le jeu lancé ; l'arc sur les PNG exportés (le mode PNG pose les pieds au dernier pixel opaque, l'Araignée remonterait de 11 pixels) | 7, puis 8 |
| D5 | Où l'outillage écrit son travail | `art_src/tools/.work/` | contraintes |
| D6 | Où vit la règle de B130 | `enemy_intent_test.dart` | 5, puis 8 |
| D7 | Le parcours des ripostes livrées | Un test neuf | 8 |
| D8 | `registry.enemies.first` passe de `gobelin` à `araignee_venimeuse` (douze lectures, huit fichiers) | Épingler ces lectures sur `gobelin` | 7 |
| D9 | La position de `"place"` dans le JSON | — | 5, puis 8 |

## 2. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé | Contesté et tranché |
|:---:|:---|:---:|:---:|:---:|:---:|:---|:---|
| 1 | complet, vérificateur neuf, sur `db1c034c` ; sans tâche à risque, mais tout rejoué dans un clone jetable : les neuf exports aux tailles de §4.7, les deux poses de l'arc (aucune alerte), `sync_assets`, les sept `enemy.json` et le larcin écrits sans toucher aux tests — 12 rouges, exactement ceux que le plan nomme —, la Task 1 implémentée et ses tests discriminants, les traces du filet du Gobelin identiques caractère pour caractère, B130 recalculée sur les onze — **prêt** | 0 | 0 | 4 | 1 | Au passage, par le rédacteur : un commentaire « 20 » de plus dans `flame_image_prefix_test.dart` ; le test des images vert dès la Task 2 ; le contrôle dans l'arc qui lit les sources, le remplacement en jeu lu au `git status` ; l'arbre « vide » hors des fichiers régénérés ; les deux briefs nommés | — |
