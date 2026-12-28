---
description: The named place and the run saved from the opening of an act (biomes wave 2; M45; C34 to C36) — the world map is titled after the location that plays the act and its number, and the place is announced once per act over the map; the announcement is a saved flag, RunState.actAnnounced, reset in the same write that opens the act and raised as the announcement starts, which also saves the run, so a run is saved before its first node; the act level stays hidden; the home screen subscribes to its route being current and re-reads the save on every return; amends ADR-069 and ADR-073, completes ADR-144
---

# ADR-146 — Le Lieu Nommé, et la Partie Sauvée dès l'Ouverture d'un Acte

### Statut

✅ Accepté — 2026-12-20 (P-12, les biomes ; décision du propriétaire **M45** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 2 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md), le Cimetière ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_2_cimetiere_lourd_spec.md) (C34 à C36, §2 ;
options écartées, §6). Livrée avec [ADR-145](ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md).

**Amende [ADR-069](ADR-069-systeme-de-sauvegarde-de-run-checkpoint-carte-refr.md)** (la sauvegarde ne part
plus du seul nœud résolu) **et [ADR-073](ADR-073-reactivite-du-bouton-continuer-de-homescreen-apres.md)**
(l'accueil se relit par sa route, et non plus au retour de ses propres `push`). **Complète
[ADR-144](ADR-144-le-biome-donnee-de-la-run.md)** (son point 8 : le nom du lieu s'affiche). Les trois ne
changent que de Statut.

**Complété le 2026-12-28 par [ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md)** (vague 6 du chantier des biomes) : la partie se sauve aussi avec le choix de fin de boucle, puis à la réponse.

### Contexte

Avec un deuxième lieu, le joueur doit savoir où il est. M45 demande un titre et une annonce brève, jouée
une fois par acte. « Une fois » doit tenir quand on ferme le jeu pendant l'annonce ; or une partie ne
s'écrivait qu'au premier nœud résolu. Et l'accueil, qui ne se relisait qu'au retour de deux de ses
boutons, ne proposait pas toujours de reprendre une partie née si tôt.

### Décision

1. **La carte se nomme par le lieu joué** et le numéro de l'acte : « Le Cimetière — Acte 2 ». Un biome
   absent se joue en Forêt, et c'est « La Forêt » qui s'affiche : le titre dit ce que le joueur voit. Un
   lieu porte son article dans sa donnée, un boss non.

2. **Le niveau de l'acte reste caché.** M45 répond à M31 pour le nom seul.

3. **L'annonce est un fait de la run, pas de l'écran** : `RunState.actAnnounced`, sauvegardé. L'ouverture
   d'un acte le remet à faux dans la même écriture ; le départ de l'annonce le met à vrai **et sauve**. Lire
   « aucun nœud choisi » à la place aurait rejoué l'annonce à chaque reprise en début d'acte.

4. **La partie existe donc dès l'ouverture de son premier acte.** Quitter avant le premier nœud ne la perd
   plus.

5. **L'accueil s'abonne à sa route** : il se reconstruit chaque fois qu'il redevient l'écran du dessus, quel
   que soit le chemin du retour, et relit alors la sauvegarde. Couvert, il se tait : sa musique ne repart pas
   sous un autre écran.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1 | `lib/ui/screens/map_screen.dart`, `lib/l10n/app_fr.arb` (`mapTitle`), `lib/models/data/location_data.dart` (`getName`) |
| 3, 4 | `lib/game/controllers/run_controller.dart` (`RunState.actAnnounced`, `announceAct`), `lib/game/controllers/run/map_progression_manager.dart` (`_enterAct`), `lib/ui/widgets/map/place_announcement.dart` |
| 5 | `lib/ui/screens/home_screen.dart` (`ModalRoute.isCurrentOf`) |

Tests : `test/unit/run_biome_test.dart`, `test/unit/run_state_persistence_test.dart`.

### Conséquences

- **« Continuer » paraît dès qu'on revient à l'accueil depuis une partie neuve**, sans nœud joué.
- Une sauvegarde sans `actAnnounced` se lit à faux : l'annonce se joue une fois de plus, rien d'autre.
- **`MapScreen` n'a pas la garde du point 5** : elle redemande sa musique pendant le combat. Inaudible sans
  piste livrée ; à corriger avant la première, à la [ROADMAP](../../docs/ROADMAP.md).
- Les règles : [`_rules/02-1`](../_rules/02-1-generation-procedurale-de-carte.md),
  [`_rules/03-13`](../_rules/03-13-persistance-de-run.md).
