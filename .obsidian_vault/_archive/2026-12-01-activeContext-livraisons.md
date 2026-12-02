# Rotation de `activeContext.md` — 2026-12-01

Sortie du bloc « 3 dernières livraisons » de `../_memory_bank/activeContext.md` le **2026-12-01**,
poussée par l'entrée de la **vague 4 du bestiaire** (P-05, le tier 1), livrée sur la branche
`feat/v0.6.4-bestiaire-tier-1`. FIFO strict à 3 : la 4ᵉ livraison sort, avec le bloc de réserves qui
la suivait. Recopiées **telles quelles** — chiffres, dates et affirmations intouchés ; leurs liens
`../_adr/` se résolvent depuis ce dossier comme depuis le sien.

## La livraison sortie

3. **Bestiaire, vague 2 — les cadres de tier et les décors** (2026-11-25, branche
   `feat/v0.6.2-cadres-et-decors`, base `e2a96432` ; spec et plan, puis dix commits de code
   `589917be` → `4b108dfe`, notes de version `252159df` et `a0c9e60e`, corrections B90 à B93
   `30e09645` → `f699ce0a` — **testée par le propriétaire le 25/11, fusionnée dans `main` par la
   PR #62 (`d45ae32f`), taguée `v0.6.2` le 26/11, CI et release vertes — close, constatée le 27/11**) —
   **l'ennemi a un cadre et un décor.** **Cinq cadres de tier**, une gravure de ronce en PNG sous
   `assets/data/frames/`, déclarés par `tier_frames.json` (un tier sans cadre est refusé au
   chargement), autour d'une **fenêtre invariante de 64 × 96** (B73, B81, B82). **La carte composée**
   en calques — fond de fenêtre, créature, cadre, contour — avec barre et languettes ancrées à un
   gabarit de 88 × 120 (B77) ; **le contour entoure la fenêtre**, le liseré blanc du repos disparaît
   (B78) ; **la fiche double la carte** à tout palier et se décale vers l'intérieur au bord (B79, B84,
   B89). **La règle d'échelle** (B90, amendée par B91, tranchées le 25/11 après les tests du propriétaire) : 2,2 pixels
   d'écran par pixel de cadre pour 1080 pixels physiques de hauteur, plafonnée par la rangée de six
   cartes (la place d'une carte compte son gabarit et une languette, 117 ; deux languettes voisines se superposent, la carte dessinée par-dessus reçoit le survol, l'appui et le lâcher ; les languettes réduites d'un quart, B92, la place gardée à 117 ; la rangée sous la barre du haut, B93, descendue et réduite sur un écran bas), la barre et le héros, arrondie à l'entier ≥ 2 quand elle en est à 10 % au plus et qu'il tient
   (net), lissée sinon — ×2 net en 1080p, ×3 net en 1440p, 3,31 lissé sur 2880 × 1800 dans Chrome, 3,667 en plein écran, ×4 net en 4K (B72, B83, B85, B90, B91) ;
   le plateau ne rétrécit pas avec le nombre d'ennemis. **La couture de lieu** : `assets/data/locations/<id>/`, un seul lieu, la
   forêt, un décor de combat de 640 × 360 en couleurs peintes (B66, B74, B76, B80, B88) ; `bg_dungeon`
   supprimé ; **le fond de fenêtre** tiré au hasard à l'entrée de chaque ennemi parmi les trois du lieu
   (B67, B87), dormant derrière les anciennes peintures, recadrées par la taille de leur image (B75).
   **La fenêtre Windows s'ouvre maximisée** (B86) ; **l'outil d'export** `art_src/tools/export_jeu.py`.
   Aucune règle de combat ne change. Un arrêt à la spec après son tour 1 (six questions, B83 à B89,
   levées le même jour sur maquettes) ; deux tours de spec, deux tours de plan, sept tâches de SDD
   et une passe de revue d'ensemble ; après les tests, B90 à B93 et le menu de debug (un ennemi au
   choix, des bonus). **2051 tests** (+112 sur la base de **1939**), `dart analyze` propre
   (**vérifié le 2026-11-25**, sur `main`) — [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md),
   qui amende ADR-121 et ADR-002.

## Ses réserves, sorties avec elle

- **Ce que la vague 2 du bestiaire laisse ouvert**, consigné dans
  [ADR-123](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md) et au compte rendu de la
  vague : `CLAUDE.md`, que le lot périmait sur trois points, est retouché le 25/11 à la demande du
  propriétaire ; **la pose du décor et la
  couture Flame n'ont aucun test permanent**, faute de pouvoir monter un jeu sans membres `@internal`
  de Flame — un rejeu monté jetable les a mesurées (S4) ; **dormants** : les fonds de fenêtre derrière
  les anciennes peintures, le décor des six écrans autres que le combat ; **le héros et la main
  gardent `scaleFactor`**, deux échelles cohabitent sur le plateau ; `build/unit_test_assets` garde
  `bg_dungeon.png`, sans lecteur. **Un combat ne place jamais plus de cinq ennemis** : la rangée de
  six ne s'atteint que par le menu de debug, qui fait apparaître un ennemi et pose des bonus ; une
  carte morte reçoit encore l'appui pendant son effacement. **Aux tests manuels, joués le 25/11** :
  7 ✅ sur 25 (T1, T2, T8, T17, T23, T24, T25), aucun ❌, 18 non testés ; quatre corrections, B90 à B93.
  *Sur la branche de la vague 3 bis* ([ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md)) :
  les cadres et les fonds de fenêtre partent, la rangée et les languettes des ennemis aussi, le héros
  quitte `scaleFactor` (la main le garde).
