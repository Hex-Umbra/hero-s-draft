---
description: An animated combat backdrop, reduced animations and an enemy look per hero class, all data (biomes wave 5; M100 to M102, M107) — location.json may carry an animations block (frame position and size, a loop of poses with durations) next to a combat_anim.png sheet, played over the backdrop; HerosDraftGame.reducesAnimations is the only reading of the device setting in combat, ambient motion stops and information stays; byHeroClass gives an enemy one set of images per hero class, chosen by EnemyData.lookFor alone, every class required at load; a vortex image laid over the body
---

# ADR-152 — Le Décor Animé, les Animations Réduites et l'Allure par Classe

### Statut

✅ Accepté — 2026-12-26 (P-12, les biomes ; décisions du propriétaire **M100 à M102** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3). Vague 5 du
[chantier des biomes](../../docs/chantiers/chantier_biomes/README.md) ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
**M107 a été prise en continu, et validée par le propriétaire le 2026-12-26**
([décisions](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md)).
[Fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_5_abysses_lourd_spec.md), V21, V22 et V31.
Livrée avec [ADR-151](ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md).

**Complète [ADR-125](ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)** (un décor peut bouger) **et
[ADR-144](ADR-144-le-biome-donnee-de-la-run.md)** (`location.json` porte plus que des noms). L'un et l'autre
ne changent que de Statut.

**Complété le 2026-12-28 par [ADR-155](ADR-155-le-boss-final-en-donnee.md)** (vague 6 du chantier des biomes) : le réglage des animations se lit en un seul point, `reducesAnimationsIn`, en combat et sur les écrans.

### Contexte

L'œil des Abysses rôde : c'est le premier décor du jeu qui bouge. Le Reflet a la silhouette du héros,
donc une image par classe. Et la vague ajoute des mouvements continus à l'écran, alors que le combat ne
lisait nulle part le réglage de l'appareil qui réduit les animations.

### Décision

1. **L'animation d'un décor est une donnée du lieu.** `animations.<écran>` dit où se pose le cadre, sa
   taille, et sa boucle, une suite de poses et de durées ; la planche est `<écran>_anim.png`. Elle se
   repeint par-dessus le décor, sans lien avec le combat. Un second lieu animé ne demande aucun code.
2. **Ce qui ne se découpe pas est refusé au chargement** : planche sans boucle, boucle sans planche, cadre
   hors du décor, pose absente de la planche.
3. **Le réglage se lit une fois en combat**, `HerosDraftGame.reducesAnimations`, celui d'iOS compris. **Ce qui
   bouge pour le décor s'arrête, l'information reste** : l'œil est fixe, la barque saute d'un cran à
   l'autre, la carte volée paraît à sa place, les cris et les chiffres demeurent (M107).
4. **`byHeroClass` : une allure par classe du héros**, corps, ombre et tête. Elle remplace les images de la racine et
   exclut celles des phases. **Un seul choix**, `EnemyData.lookFor`, que lisent le combat, la fiche, la carte et le
   préchargement.
5. **Toutes les classes du jeu sont exigées** : une classe neuve sans l'image du Reflet fait échouer le
   chargement, au lieu d'un combat sans boss.

### Preuves dans le code

| Décision | Fichier |
|:---|:---|
| 1, 2 | `lib/models/data/location_data.dart` (`DecorAnimation`, `AnimatedDecor`), `lib/game/components/decor_animation_sprite.dart`, `lib/services/game_data_service.dart` (`decorSheetFaults`) |
| 3 | `lib/game/heros_draft_game.dart` (`reducesAnimations`) |
| 4, 5 | `lib/models/data/enemy_look.dart`, `lib/models/data/enemy_data.dart` (`lookFor`, `spriteAt`), `lib/services/game_data_service.dart` (`heroClassLookFaults`) |

Tests : `test/unit/decor_animation_test.dart`, `test/unit/enemy_look_test.dart`.

### Conséquences

- **Une classe neuve doit apporter ses images du Reflet**, en plus des siennes.
- **Un effet animé neuf lit `reducesAnimations`**, jamais `MediaQuery`. Ceux d'avant la vague ne le lisent
  pas encore.
- **À juger par le propriétaire** : M107.
- Les lieux au chargement : [`_patterns/17-00`](../_patterns/17-00-chargeur-de-donnees-generique-et-motifs-de-che.md)
  §17.8. L'écran :
  [`_patterns/05-17`](../_patterns/05-17-les-tableaux-des-mecanismes-et-le-decor-anime.md).
