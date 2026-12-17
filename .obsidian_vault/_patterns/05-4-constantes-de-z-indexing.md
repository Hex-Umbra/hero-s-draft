### 5.4. Constantes de Z-Indexing (`GameConstants`)

**Vérifié le 2026-12-17** sur la branche `feat/v0.7.0-boss`, une constante de plus ; avant elle, le 2026-11-30 sur la branche `feat/v0.6.3-langage-des-intentions`
(`lib/game/game_constants.dart`), où la mise en scène était livrée, fusionnée depuis dans `main` le
2026-11-30 par la PR #64 ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)).
Il n'existe ni `priorityHero` ni `priorityEnemy` : le héros est à 0 (`CombatEntity.restPriority`), un
ennemi à `priorityEnemyDepthBase` + son rang de profondeur (`EnemyCard.restPriority`).

| Constante | Valeur | Usage |
|:---|:---|:---|
| `priorityBackground` | -100 | Le décor du lieu |
| `priorityFrostVignette` | -50 | Givre aux coins de l'écran (héros gelé) : au-dessus du décor, sous les entités |
| `priorityEnemyDepthBase` | -40 | Les ennemis, -40 + rang (`depthRanks`, A6) : le plus haut sur l'arc, le plus loin, dessous ; tous sous le héros |
| *(aucune constante)* | 0 | `HeroCard` au repos |
| `priorityBossBar` | 4 | La barre d'un boss, en haut de l'écran (vague 10, sur sa branche — [ADR-140](../_adr/ADR-140-les-boss.md)) : au-dessus du plateau, sous le tiroir des statuts |
| `priorityStatusDrawer` | 5 | Les statuts cachés de l'ennemi survolé (A20) : au-dessus des entités, sous la main |
| `priorityMedallion` | 9 | Les médaillons des signatures, sous la main remontée |
| `priorityCardBase` | 10 | Cartes en main (+ index) |
| `priorityCardHovered` | 100 | Carte de la main survolée |
| `priorityCardFocused` | 150 | Carte de la main sélectionnée/ciblée |
| `priorityInspectionVeil` | 180 | Voile d'estompage d'une fiche, au-dessus de la carte focalisée |
| `priorityMedallionUnveiled` | 185 | Les médaillons tant que le voile est posé |
| `priorityInspectedEntity` | 190 | L'entité, ennemi ou héros, dont la fiche est ouverte, au-dessus du voile — et pendant son retour |
| `priorityCardTrail` | 200 | Effets de traînée |
| `priorityFloatingText` | 200 | Textes flottants, icônes d'effet, et particules d'un coup (posées avant à la priorité de l'entité + 10) |
| `priorityTargetingLine` | 300 | Ligne de ciblage |
| `priorityCardDraggingMax` | 500 | Carte en cours de drag |

`priorityEntityHovered` (5) et `priorityInspectedEnemy` (190) de la vague 1 sont partis : le survol ne
fait plus passer une entité au-dessus de ses voisines (A6), et l'entité ouverte peut être le héros. **La
ligne de ciblage n'est pas à 300 dans le jeu** : enfant de `CombatVisualSystem`, composant ajouté à 0
avant les entités, elle se dessine au rang 0 — sous le héros et la main, au-dessus des ennemis, passés en
priorités négatives.

**Les enfants d'une entité**, du dessous au dessus : `SilhouetteFx` (priorité 0), qui dessine lui-même ses
canaux, l'ombre, la créature et le voile de gel dans l'ordre de B127 (`silhouetteLayers`), puis le calque
des ornements (`OrnamentLayer`, priorité 1) — `EnemyCrest`, ou `HeroCrest` et les deux `StatusTabs`. Le
fond de fenêtre, le cadre, `TargetOutline`, la gangue et le halo, enfants de la carte d'ennemi de la
vague 2 ([ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md)), ont disparu.
