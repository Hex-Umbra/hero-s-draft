### 5.17. Les Tableaux des Mécanismes et le Décor Animé

*Vague 5 du chantier des biomes —
[ADR-151](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md),
[ADR-152](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md). Les règles de
jeu : [`_rules/02-5-6`](../_rules/02-5-6-les-mecanismes-des-boss-des-abysses.md).* Le même chemin qu'aux
Enfers ([`_patterns/05-16`](05-16-le-corps-la-balance-et-les-contrats.md)) : une donnée, un état, une règle
pure, un appel, un composant qui ne lit que l'état **montré**.

| | Le miroir | Le vol | La Séduction | La traversée |
|:---|:---|:---|:---|:---|
| Donnée | trait `mirror`, `GestureTable` | trait `theft`, `GestureTable` | trait `seduction` | trait `crossing` |
| État | `EnemyInstance.watched`, `reflected` | `EnemyInstance.stolen` → `StolenCard` ; `CombatState.stealableIds` | aucun ; `CombatState.seducedPlay` dit le dernier résultat | `EnemyInstance.boat`, `oar` → `FerryBoat` |
| Règle pure | `MirrorRules` | `TheftRules` | `SeductionRules` | `CrossingRules` |
| Appel | `_afterCardPlayed` | `stealCard`, `returnStolenCards` | `_drawSeduction`, avant toute écriture | `endPlayerTurn`, `resolveEnemyIntent` |
| Écran | `MirrorBoard`, `MirrorRim`, `MirrorVortex` | `TheftBoard`, `AimedCard` | `SeductionBoard`, `SeductionToken`, `SeductionGesture` | `FerryBoard`, `FareNotice` |

#### L'annonce, puis l'intention effective

- **`EnemyInstance.announcing` est le seul endroit où une annonce se fige** : la part du palier, les gestes
  retenus, la barque, la cible.
- **`effectiveIntent` calcule le reste à la lecture** : un reflet devient ses coups, son Armure et sa
  Puissance ; une Trahison, le geste de sa carte ; une rive payée, la rame. La pastille, la fiche, le journal
  et l'interprète des effets le lisent tous. `EnemyIntent.shown` réunit les coups d'un reflet (« 10×3 »).

#### Un tableau par trait

**`MechanismBoard`** (`lib/game/components/entities/mechanism_board.dart`) est né de la carte de son porteur,
`EnemyCard`, qui en monte un par trait et les retire avec elle ou quand elle éclôt.

- Trois temps : `show(before, next)` quand la carte montre un état neuf, à l'impact ; `leave()` une seule fois,
  au départ ; aucun appui. **Un mécanisme de plus est une sous-classe et une ligne dans `MechanismBoard.of`.**
- Posé sur le jeu, priorité 3, contre le bord gauche du corps au repos (`bodyLeft`) : ni une secousse ni une
  fiche ouverte ne le déplacent.
- **Les pastilles** qu'un mécanisme ajoute à l'intention passent par `MechanismPips` : la carte que la Trahison
  va jouer, l'autre issue d'une rive si l'on paie.
- **Sur le corps du Reflet**, le tourbillon, ses grains et le liseré se dessinent dans le repère du sprite :
  ses élans, sa fiche et sa mort les emportent.

#### Une carte séduite

`SeductionGesture` prend la place de l'élan du héros et du vol de la carte, sur le résultat déjà tiré par le
contrôleur. Le jeton « ♥ 10 % » se pose sur chaque carte et chaque médaillon qui blesse
(`HerosDraftGame.seductionOf`), lu sur les ennemis montrés.

#### Le décor animé

`DecorAnimationSprite` est un enfant du décor : il repeint le cadre de la planche par-dessus lui, au même
pixel, sous les mêmes couches. Sa boucle vient de `location.json`
([`_patterns/17-00`](17-00-chargeur-de-donnees-generique-et-motifs-de-che.md) §17.8). `closing`, à côté de `loop`,
est une fermeture jouée une fois, à la mort du boss : l'œil des Abysses. Le décor par calques du Vide :
[`_patterns/05-18`](05-18-les-scenes-en-images-le-portail-et-le-livre.md).

> [!IMPORTANT]
> **`reducesAnimationsIn(context)` (`lib/game/systems/reduced_motion.dart`) est la seule lecture du réglage de
> l'appareil** ; en combat, elle se lit par `HerosDraftGame.reducesAnimations`. Ce qui bouge
> pour le décor s'arrête, l'information reste. Un effet neuf la lit ; ceux d'avant la vague 5 ne la lisent pas.

#### L'allure par classe

`EnemyData.lookFor(heroClass)` choisit le corps, l'ombre et la tête d'un ennemi à `byHeroClass` ; sans lui, elle
rend ses images ordinaires. Le combat, la fiche, le nœud de boss de la carte et les métriques passent par
elle ; le préchargement prend celles de toutes les classes.
