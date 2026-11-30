### 5.6. Layout de Main en Arc

> [!NOTE]
> **La main au repos et la main remontée** — mise en scène, vague 3 bis du bestiaire, livrée sur la
> branche `feat/v0.6.3-langage-des-intentions`, en attente du test, de la PR, de la fusion et du tag du
> propriétaire ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) ; B109,
> B117, B119). Sur `main`, la main reste un seul éventail centré à 0,77·H.

Les poses sont des fonctions pures de `lib/game/systems/hand_geometry.dart`, en pixels de l'écran
(`H` sa hauteur, `W` sa largeur) ; l'écart entre deux cartes est le même aux deux poses :

```dart
step = handAngleStep(count, availableWidth: 2 * handHalfWidth * u, cardWidth, radius: 1.5 * H)
       // borné entre max(0.04, 0.4 / count) et 0.08
raisedHandPoses:  radius = 1.5 * H,  center = (W/2, H + 1.5 * H - 0.1185 * H),  scale 1
restingHandPoses: radius = 0.75 * H, center = (W/2, 1.75 * H),                 scale 0.5
hoveredHandPose:  la pose remontée, 60 * u plus haut, droite, ×1,2
```

- **La largeur de l'éventail** est bornée par l'orbe du mana et le sceau : `handHalfWidth` = 495 − 70 − 16
  = 409 px réf de HUD (`hud_layout.dart`), × `u` (`hudUnitFor`), au lieu de `handSideReserve`. Une carte
  de la main est à l'échelle `handCardScaleFor(H)` = `handScaleFor(H)` × 0,88, `handScaleFor` étant
  `H / 800` borné à [0,85 ; 2,5] — l'ancien `scaleFactor`, que la main garde.
- **`HandFrame`** (`hand_frame.dart`) lit la main une fois pour un écran et répond aux trois questions
  sur les mêmes poses : `pick` (quelle carte, l'hystérésis lisant la pose survolée), `raises` (le
  pointeur sur une pose au repos remonte la main), `retains` (l'union des poses remontées, de la pose
  survolée et des poses au repos la retient : la main n'oscille pas). `LayoutSystem.layoutHand` et
  l'arbitre du survol lisent le même `HerosDraftGame.handFrame()`, et `handTarget` choisit la pose de
  chaque carte : focalisée (60 px plus haut, ×1,25, sur la pose remontée), survolée, remontée ou au repos.
- **La main remonte** au survol d'une carte au repos ou au premier toucher d'une de ses cartes ; **elle se
  range** quand le pointeur sort de la zone qui la retient, sans carte focalisée ni glissée, à un appui
  hors d'une carte, au changement de phase, et reste au repos au tour ennemi et sous une fiche ouverte
  (`HerosDraftGame.handRaised`). Le lâcher sous `handCancelY` (0,7915·H) ramène la carte en main.
