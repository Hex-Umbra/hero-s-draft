### 5.18. Les Scènes en Images, le Portail et le Livre des Scores

*Vagues 6 et 7 du chantier des biomes —
[ADR-155](../_adr/ADR-155-le-boss-final-en-donnee.md),
[ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md),
[ADR-156](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md). Les règles de jeu :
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

**Emprunter des scènes** : `"from": "<ennemi>"`, à la racine de `scenes.json`. `resolveScenes` prend chez lui tout
moment absent, avant `sceneFaults` ; un inconnu, un ennemi sans scènes ou un emprunteur est une faute. Un héros
vainqueur ne possède que `seize` et `transform`, le reste est au Premier Héros.

**Une transformation, deux moments** : `transform`, jusqu'à la fin de l'éclair d'impact (6 155 ms), propre à
chacun ; `divine`, la suite, commune. `FinaleView` enchaîne `seize`, `transform`, `divine`. Le voile sombre tenu et
le voile blanc qui s'éteint débordent la coupe : `SceneRules.lookAt` reçoit la scène d'avant (`before`) et d'après
(`after`) et lit les repères des deux. Les autres enchaînements ne lisent qu'une scène.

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

#### Le boss final d'une run

> [!IMPORTANT]
> **`GameDataRegistry.finalBossOf(classe)` est le seul endroit qui fait un ennemi d'une classe.** La run ne garde que
> `RunState.finalBossClass`, lue de `FinalBossMemory.lastVictor` par `startNewRun`. Carte (`bossIdsOf`,
> `finalBossClass:` exigé), plaque du portail, vaincu et successeur des scores, debug : tous passent par lui ; le
> combat ouvre le boss que nomme la carte. Ne jamais prendre « le boss du lieu » dans la finale : elle en a quatre.

`gameReadyProvider` réunit les données et la mémoire : `SplashScreen` l'attend, donc aucune run ne naît avant la
lecture. `FinalBossMemoryNotifier` compare le boss de la run à celui de la mémoire avant d'écrire une entrée ou une
défaite ; une victoire s'écrit toujours.

#### L'écran des scores

`ScoresScreen` et `lib/ui/widgets/scores/` lisent `RunState.score`, déjà jugé : **l'écran ne calcule aucun
point**. `ScoreBookRules` (`lib/game/systems/score_book_rules.dart`) tient le rythme des lignes.

**`ScoreFlow`** (`lib/game/systems/score_flow.dart`), une valeur sans widget, dit où l'on en est — `book`, `price`,
`sequel`, `home` — et ce que fait un appui : `after(secondes)`, `pressed(ScorePress)`, `withStill(réduites)` rendent
la suivante. Bouton, touche, Échap et « retour » passent tous par `pressed` ; `_show`, dans l'écran, est la seule
porte vers l'accueil, passée une fois. La garde du double appui (M180) y vit, testée sans écran.
`ScorePriceMoment` (`lib/game/systems/score_price_moment.dart`) donne la scène à un instant du prix ; l'image du héros
et les attaches de ses fils viennent du `taken` de son héritier : l'écran ne connaît aucune classe. Le vaincu se
nomme par `finalBossClass` de la run, la mémoire nommant déjà le vainqueur. La police reste celle du jeu, par `lib/ui/theme/app_fonts.dart` (M155).
