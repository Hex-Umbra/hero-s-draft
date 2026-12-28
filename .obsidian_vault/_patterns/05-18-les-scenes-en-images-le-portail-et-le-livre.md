### 5.18. Les Scènes en Images, le Portail et le Livre des Scores

*Vague 6 du chantier des biomes —
[ADR-155](../_adr/ADR-155-le-boss-final-en-donnee.md),
[ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md). Les règles de jeu :
[`_rules/02-5-7`](../_rules/02-5-7-la-finale-ses-ombres-et-son-boss.md) et
[`_rules/02-1`](../_rules/02-1-generation-procedurale-de-carte.md).*

#### Une scène : de la donnée à l'écran

| Étage | Porteur | Ce qu'il fait |
|:---|:---|:---|
| Donnée | `enemies/<id>/scenes/scenes.json` → `EnemyScenes`, `SceneData`, `SceneMoment` | les poses d'un moment : image, durée, calque `back` ou `front`, place depuis les pieds, en pixels d'une arène de 1920 × 1080 ; le temps du coup (`hit`) ; les touches de secousse, de voile et d'encre |
| Règles pures | `SceneReel`, `SceneRules`, `FinaleScript`, `SpeechClock`, `RewindPips` (`lib/game/systems/`) | la pose à un instant, l'ordre des moments, le rythme des lettres |
| Images | `SceneFilms` (`scene_film.dart`) | le chargement à l'avance des planches `.webp`, leur libération |
| Combat | `SceneStage` (`scene_stage.dart`), `SceneInkDecorator` (`scene_ink.dart`) | jouent un moment à la place du sprite, puis rendent la place |
| Cinéma | `FinaleView` (`finale_view.dart`), `SpeechOverlay` (`lib/ui/widgets/speech/`) | la vue qui s'approche, les bandes d'encre, le texte lettre à lettre |

- **`scenes.json` n'est pas dans `enemy.json`** : l'ennemi se lit et se règle sans elles. Une intention nomme la
  sienne par `scene`.
- **Une scène illisible ne coûte pas le combat** : le sprite reste, l'action se résout. Les fautes de donnée,
  elles, arrêtent le chargement (`sceneFaults`).
- **Ce qui dépend de la vue ne se cuit pas dans l'image** : secousse, éclat, encre et voile sont ajoutés par le
  jeu. C'est ce qui permet de les régler.
- **`HerosDraftGame.isStaged`** cache la main et les compteurs tant que l'ouverture ou la fin se joue. L'état du
  combat est composé avant la scène ; l'écran n'en montre que le boss.
- **Animations réduites** : la première image de chaque pose, rien d'autre ne bouge.

> [!IMPORTANT]
> **Un éclat passe par `flashPlayOf(FlashCue, FlashSetting)`** (`lib/game/systems/flash_rules.dart`), **la seule
> traduction du réglage**. Un effet neuf lui demande quoi jouer ; il ne lit pas `flashSettingProvider` pour
> décider lui-même. De même, `reducesAnimationsIn(context)` (`lib/game/systems/reduced_motion.dart`) est la
> seule lecture du réglage de l'appareil ; en combat, on y passe par `HerosDraftGame.reducesAnimations`.

#### Le portail

- **`MapScreen` monte `PortalScreen` à la place de la carte** tant que `RunState.awaitsLoopChoice`. Aucune
  route : une partie reprise y retombe d'elle-même.
- `portalSceneProvider` réunit les images, `PortalPainter` dessine les deux ouvertures, `PortalStage` tient leur
  temps, `PortalForecast` (`lib/game/systems/portal_forecast.dart`) calcule les nombres des plaques avec les règles du
  combat, jamais recopiés.
- **Trois manières de choisir** : le survol puis le clic, deux appuis au doigt, le focus puis Entrée. Rien ne se
  choisit avant que les deux ouvertures soient nées, 2,1 s environ.
- **Sans ses images**, deux plaques sur fond noir : le choix reste possible, la run n'est jamais bloquée.

#### Le décor du Vide

`location.json` décrit ses calques (`layers` → `DecorLayers`) ; `decor_composition.dart` en fait **une seule
image**, les statues et les ombres des lieux dans l'ordre visité, pour le combat comme pour le portail.
`DecorFrame` donne le cadre d'un décor, animé ou non ; `closing`, la fermeture de l'œil des Abysses.

#### Le livre des scores

`ScoresScreen` et `lib/ui/widgets/scores/` lisent `RunState.score`, déjà jugé : **l'écran ne calcule aucun
point**. `ScoreBookRules` (`lib/game/systems/score_book_rules.dart`) tient le rythme des lignes. Un appui montre tout, le
bouton ramène à l'accueil. La police reste celle du jeu, par `lib/ui/theme/app_fonts.dart` (M155).
