### 5.15. Le Regard et les Pièces d'un Ennemi

*Vague 3 du chantier des biomes : M63 et M71, le regard ; M72, les pièces, au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3 —
[ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md).*

#### Le regard

Un ennemi des côtés regarde le héros ; un sprite dessiné de face ne se retourne jamais.

- **La donnée** : `facing`, `left`, `right` ou `front` (le défaut), à la racine d'`enemy.json` et dans une
  phase qui a son propre sprite. Elle dit comment l'image est **dessinée**, pas où l'ennemi regarde.
- **La règle pure**, `lib/game/systems/enemy_gaze.dart` : `boardSides` donne le côté, `boardGazes` le sens,
  `isMirrored` le miroir. Au centre, un ennemi garde son sens ; s'il y naît, il est comme dessiné. Un boss
  ne se retourne pas.

> [!IMPORTANT]
> **L'ordre du calcul interdit la boucle** : le côté vient du **rang dans la liste**, le miroir du côté, les
> étendues du miroir, les places des étendues. Lire le côté sur une place ferait dépendre la place
> d'elle-même.

- **Ce que le miroir emporte** : `SpriteMetrics.mirrored`, calculé une fois, retourne étendues, boîte,
  masque, zone de toucher et axe des pieds ; `SilhouetteFx` dessine dans un canevas retourné, donc l'ombre,
  le contour, les halos et les pièces suivent sans code propre. **Jamais les ornements** : textes, barres,
  icônes.
- **Le moment** : d'un coup, quand les places changent. Pendant l'échange du champion, les sens de départ et
  d'arrivée sont figés au début, et le dessin bascule à la moitié du trajet.

#### Les pièces

Une image dessinée à part de la créature : la cage, le sac, le puits.

- **La donnée** : `pieces`, dans l'ordre du dessin — `path`, `layer` (`behind`, `front`), et au besoin
  `phases`, `when` (`sheltered`, `exposed`), `loot` (`from`, `below`), `ground`, la hauteur de son sol.
- **La règle pure**, `PieceRules` : `shown` dit lesquelles se montrent, `falling` lesquelles tombent quand
  une phase les ôte. Les autres s'échangent net.
- **Le composant**, `PieceStack` (`lib/game/components/visual_effects/piece_stack.dart`) : derrière, sous
  l'ombre et les halos ; devant, sur la créature, sous les textes. Elles suivent l'échelle, le miroir, l'élan
  et l'effacement de la mort. **Hors des étendues et du contour** ; celles de devant s'ajoutent à la zone de
  toucher.

#### Le lancer du sac

`EnemyActionCue.hurlSack` remplace l'élan quand l'intention porte `burst_sack` et que le sac n'est pas vide.
`SackFlight` (`lib/game/components/visual_effects/sack_throw.dart`) vole pendant la durée de l'élan : les
dégâts tombent à l'impact, comme pour tout coup. `PieceRules.shown(sackAway: true)` ôte le sac de la main
pendant le vol. `BurstSack`, le sac crevé, reste au sol puis s'efface. Leurs deux images sont des champs du trait `sack`.
