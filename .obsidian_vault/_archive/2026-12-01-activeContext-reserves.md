# Rotation de `activeContext.md` — réserves sorties le 2026-12-01

Sorties de la liste « Réserves à ne pas perdre de vue » de `../_memory_bank/activeContext.md` le
**2026-12-01**, quand la vague 3 du bestiaire et sa seconde partie, la mise en scène, ont été
constatées closes (PR #64, `6a4e8ee1`, fusionnée le 2026-11-30) : le fichier dépassait son plafond.
Recopiées **telles quelles**, dans l'état du commit `90dbe053` — chiffres, dates et affirmations
intouchés ; leurs liens se résolvent depuis ce dossier comme depuis le sien. Ce que la vague 4 en a
réglé est dit, à la sortie, dans `activeContext.md`.

- **Ce que la vague 3 bis du bestiaire laisse ouvert**, consigné dans
  [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-11-29-bestiaire-vague-3bis-compte-rendu.md)
  §4 ; **aux tests manuels, joués le 30/11** : 46 ✅ sur 46, deux défauts corrigés
  ([ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md)) — une carte en main
  n'a qu'une pose à la fois ; la main au repos à ×0,8 (B128), qui passe devant les pieds du héros
  sur une fenêtre basse ; les autres effets d'une carte se retirent encore par `children` ;
  le glisser lancé au même geste de la main au repos, au doigt, convient au propriétaire (T13) ;
  **à reprendre avant le mobile** : le détail d'une signature déborde sous 400 px de
  haut, les cibles des icônes du haut se chevauchent sous 925 px ; des `Paint` et filtres d'image
  créés à chaque image, coût non mesuré ; `heros_draft_game_targeting_test.dart` monte le jeu par
  des membres internes de Flame (au deuxième test qui le fera, une aide commune ou `flame_test`) ;
  des noms et docs périmés (« gangue », `_squeezeAnimation`, `_frostKind`) ; « Pioche » et
  « Défausse » en dur dans le tutoriel ; l'arbre de `CLAUDE.md` ne liste pour un lieu que
  `combat.png`. **Pour la vague 4** : deux rats côte à côte porteront des barres plus larges qu'eux ;
  l'esquive et le butin n'ont pas d'icône (B55, B57). Deux commits portent l'attribution de l'agent
  qui les a écrits, laissée telle quelle (S12).
- **Ce que la vague 3 du bestiaire laisse ouvert**, consigné dans
  [ADR-124](../_adr/ADR-124-le-langage-des-intentions.md) et au
  [compte rendu de la vague](../../docs/superpowers/reports/2026-11-27-bestiaire-vague-3-compte-rendu.md)
  §2 : **deux comportements par défaut laissés à la vague 4, sans code** (S6) — l'indice `empower` et
  la valeur « +N » pour tout effet qui n'est pas un `damage` ; **une ligne neuve de `castable` demande
  son genre `IntentKind` et ses lecteurs**, gardés par deux tests de parcours depuis la revue
  d'ensemble (S5) ; un ennemi tué par le menu de debug pendant la phase ne s'élance plus (S7, au test
  M6) ; **non atteignables en jeu** : une intention d'Armure (aucun ennemi livré n'en porte) et une
  intention de deux effets (refusée au chargement) ; **l'échelle des doses d'un statut posé par un
  ennemi** reste au propriétaire (B71, B64). **Aux tests manuels, joués le 28/11** : 24 ✅ sur 24.
