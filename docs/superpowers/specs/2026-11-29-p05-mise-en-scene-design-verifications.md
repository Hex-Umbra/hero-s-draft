# Vérifications — spec de la mise en scène (vague 3 bis, `0.6.3`)

> Fichier tenu par l'orchestrateur de la vague (orchestration §3.3, ADR-108 D4) : les options écartées de chaque arbitrage, puis le journal des tours de vérification. La spec, [`2026-11-29-p05-mise-en-scene-design.md`](2026-11-29-p05-mise-en-scene-design.md), ne garde que le choix et sa raison. Autonomie `strict`.

## 1. Les arbitrages et leurs options écartées

| N° | Question | Classe | Options écartées | Choix | Filtre |
|:---|:---|:---|:---|:---|:---|
| A1 | Les couches du plateau | T | — | Flame dessine tout le plateau, que le voile doit estomper ; Flutter garde l'interface ; rappels et setters, sans état Riverpod neuf | 5 |
| A2 | Les métriques d'un sprite | T | Déclarées dans la donnée | Lues sur l'alpha au chargement dans Flame (cache) ; l'analyse est pure, `SpriteMetrics.fromRgba` | 1 (B102, B104), puis 5 |
| A3 | L'ombre | T | Aplatie dans le sprite (le contour la suivrait, contre B107) ; dessinée par le code ; supprimée (visible) | Deux PNG par sprite, `shadowPath` (ennemi) et `combatShadow` (héros) | 1, puis 5 |
| A4 | L'ancre, les sursauts et la mort | T (fiche) | Ancre au centre du corps, avec compensation ; enfant « corps » animé à part | Ancre au sol `(⌊W/2⌋, H−12)` ; sursauts et mort depuis les pieds | 1 (B106, B113), puis 8 |
| A5 | L'appui | T (fiche) | Boîte opaque ; masque exact ; dilatation de 2 px | Masque dilaté de 4 px d'art, plus les rectangles des ornements | 6 |
| A6 | L'ordre de dessin | T (fiche) | Un conteneur d'entités ; priorité égale à l'ordonnée | Priorité −40 + rang de profondeur, héros à 0 ; le survol ne fait plus passer une entité devant ses voisines | 5, puis 8 |
| A7 | L'arc | T | Arc dans le repère du décor (en 21:9, les pieds du héros sortent de l'écran) ; réduire la seule créature trop haute | Fonction pure en px de référence, portée à l'écran par `s` ; la hauteur entre dans le facteur commun `k` | 1, puis 6 |
| A8 | L'échelle des ornements | T | La règle de B90 / B91 (2,2, arrondie) : en 1440p, la Puissance du héros chevauche l'ombre de l'ennemi du centre de 7 px logiques ; des pixels logiques fixes | Une seule échelle `s`, les ornements à 2·s ; `boardScaleFor` disparaît | 6 |
| A9 | La marque du tier | T | Garder la table des cadres en changeant son sens ; garder le dossier `frames/` | `assets/data/tier_marks/tier_<n>.png`, l'écusson et les gemmes rognés, sans JSON ; un tier sans marque est refusé au chargement | 1 (B101), puis 5 |
| A10 | Les pastilles d'intention | T | Une couche Flutter qui suit les ennemis (nette sous le voile, contre B36) ; l'infobulle écrite en Flame | Composant Flame ; infobulle Flutter, demandée par Flame | 1 (B36), puis 6 |
| A11 | Les médaillons des signatures | T | Médaillons Flutter (ils passeraient sur la main et lui prendraient l'appui, contre la diapositive 54) ; médaillons Flutter masqués quand la main remonte | Composants Flame, priorité 9, et 185 sous le voile ; le détail est la tuile déployée Flutter | 1 (B108, diapositive 54 ; B36), puis 6 |
| A12 | La barre du héros | T | Garder `PlayerHealthBar` en Flutter | La barre Flame des ennemis, généralisée ; le voile du héros reste armure ÷ PV max | 1 (B36), puis 4 |
| A13 | La fiche | T | — | Une seule entité ouverte (ennemi ou héros) ; ×2 de la taille affichée, plafonné ; les ornements passent dans le panneau | 5, puis 8 |
| A14 | Les mesures de la main | T (mesure) | Garder le centre de la main à 0,77·H | Main remontée à 952/1080 ; au repos ×0,5, centrée sur le bas ; carte survolée ×1,2, 60 px plus haut, droite (diapositive 54) ; zone d'annulation à 0,7915·H | maquette |
| A15 | Le HUD sur les autres écrans | T | Des pixels logiques fixes | Px de référence × `u`, l'échelle de la main (égale à `s` entre 680 et 2000 px de haut) ; seuil du haut à 56 | 6, puis 8 |
| A16 | Les fonctions d'intention | T | Les laisser dans `lib/ui` | Déménagées dans `lib/game/systems/intent_texts.dart` | 5 |
| A17 | Le peintre de silhouette | T (fiche) | — | Un seul composant `SilhouetteFx`, en quatre modes | 4 |
| A18 | Les fonctions pures d'abord | T (fiche) | Un plan unique, laissé en repli | Deux parties : la partie 1 sans effet visible, la partie 2 qui bascule | — |
| A19 | Un interrupteur | T (fiche) | Un interrupteur entre l'ancien et le nouveau plateau | Aucun | 5 |
| A20 | Les statuts cachés | T | — | Panneau sur une couche haute (priorité 5), ouvert au survol de l'ennemi | 1, puis 6 |
| A21 | L'export des sprites | T | Un nouvel outil | `export_jeu.py` gagne `--calques` et `--rogner` | 8 |
| A22 | La donnée du héros | T | — | Champs `combatSprite` et `combatShadow`, obligatoires, gérés par les emplacements d'images de l'éditeur | 5 |
| A23 | L'échelle d'une fenêtre maximisée de 1080p (1920 × 1009), signalée D1 par le rédacteur | **reclassée par l'orchestrateur** : la réponse est dans B86, que B105 maintient, et dans l'arrondi de B90 | (a) B105 à la lettre, ×0,934 lissé : contredit B86 (« net dès l'ouverture ») ; (c) l'échelle lue sur le moniteur : une fenêtre restaurée ne tient plus l'arc | (b) l'arrondi à 10 % près : 1009 donne ×1 net, et tous les exemples de B105 tiennent | 1 |

| A24 | Le contour et le halo (R2, R3, R10) | T | Silhouette décalée dans huit directions (trous sur une hampe, une diagonale) ; `MaskFilter.blur` (halo rectangulaire) ; anneau précalculé en pixels d'art depuis `SpriteMask` (doublé dans la fiche, contre la maquette) ; image de halo précalculée | `ImageFilter.dilate` ou `compose(blur, dilate)`, rayons de 2 et 4 px réf rapportés à l'échelle de l'entité | 1, puis 6 |
| A25 | Dessiner sous et sur la créature (R4) | T | Deux couches enfants à garder synchrones ; un enfant à une seule priorité | `SilhouetteFx` étend le `SpriteComponent` : c'est le `sprite` de l'entité | 5 |
| A26 | Le cumul des effets (R5) | T | Un seul mode à la fois ; l'ordre des priorités d'aujourd'hui | Canaux indépendants : jaune, ambre, contour, éclat, créature, voile | 6 |
| A27 | Survol contre appui (R6) | T | Dire l'écart voulu (la courante garde toute sa zone) | Le dessiné par-dessus, sauf dans le tiroir ouvert | 6 |
| A28 | Ce qui reste de `ChargeHalo` (R8) | T | Garder la classe comme porte-constantes ; dupliquer la couleur | Couleur et pulsation passent dans `SilhouetteFx`, le fichier part | 5 |
| A29 | L'état des médaillons (R12) | T | Tout passer par le constructeur ; un état Riverpod | Lu sur l'état synchronisé, plus deux setters (`armedSignatureId`, `signaturesInteractive`) et des rappels au constructeur | 5 |
| A30 | Une classe d'id `combat` ou `combat_shadow` (M7) | T | Interdire ces deux ids ; des noms avec trait d'union (hors snake_case) ; un sous-dossier `combat/` (lignes `pubspec` en plus) | `HeroData.fromJson` refuse deux chemins d'image égaux | 4 |
| A31 | `markFor` qui rend `null` (M9) | T | Hauteur nulle, sans marque | `StateError`, comme aujourd'hui | 5 |
| A32 | Le point de lancer et le repli d'une carte de zone (M6) | T | Les garder (0,45·H tombe dans le corps de l'ennemi du centre, 0,25·H passe au-dessus des têtes) | Moyenne des `bodyCenter`, et le px réf (960, 570) | 6 |

**Les arbitrages A1 à A22** sont tranchés par le rédacteur et confirmés par l'orchestrateur le 29/11. **A24 à A32**, nés de la correction du tour 1, par le correcteur, confirmés par l'orchestrateur le 29/11. **A23** est tranché par l'orchestrateur : une option ne contredit aucune décision acquise, ce n'est donc pas une question D (orchestration §5, filtre 1). Le joueur le voit (net ou lissé) : le §0 du compte rendu le signale au propriétaire.

## 2. Les questions P ouvertes

Appliquées à titre provisoire selon la recommandation du rédacteur, marquées « (provisoire) » dans la spec ; posées en une fois au propriétaire, sur maquettes, quand il ne restera qu'elles (orchestration §6).

État après la correction du tour 1 ; la spec (§1.3) les tient.

| N° | Question | Options | Recommandé, appliqué à titre provisoire |
|:---|:---|:---|:---|
| P1 | Les languettes du héros au-delà de trois par flanc | toutes · trois puis « +N » · resserrées | trois puis « +N » |
| P2 | Ce qui fait redescendre la main | remontée tant qu'une carte la retient, ou jusqu'à un délai ; le premier toucher remonte seulement, ou remonte et focalise | remontée tant qu'une carte est focalisée ou glissée, et à la souris tant que le pointeur est sur l'une de ses cartes, remontées ou au repos ; au doigt, le premier toucher remonte seulement, un appui hors de la main la range ; au repos pendant le tour ennemi et sous une fiche |
| P3 | Ce que la maquette ne montre pas d'un médaillon | icône : du premier effet, du type, l'émoji ; détail : tuile déployée, infobulle, rien | l'icône du premier effet, les états de la tuile d'aujourd'hui, la tuile déployée au survol, l'alternance au-delà de deux signatures |
| P4 | L'orbe et le sceau (les libellés des piles en sortent, la maquette les montre, I20) | légende sous l'orbe ou en infobulle ; avertissements au-dessus du compteur ou à côté du sceau | légende sous l'orbe, avertissements au-dessus du compteur |
| P5 | Le titre de la fiche du héros | le nom seul · acte et niveau (la maquette) · la classe et le niveau | la classe, puis « Niv. N » |
| P6 | Le tutoriel — **élargie au tour 1 (I3, I4)** : cinq étapes, trois illustrations | les textes de §8, d'autres formulations ; schéma ou capture | les textes de §8 en français et en anglais, des schémas de la scène ; la fiche en une phrase (B37) |
| P7 | Un écran plus large que 16:9 — **élargie au tour 1 (M2)** : la fenêtre maximisée de 1080p (1920 × 1009, 1,903), le cas par défaut | (a) l'arc par `s` : en 1009, pieds 36 px réf sous le sol peint, tout reste ×1 net, fiche ×1,62 · (b) le plateau décalé de Δ = (H − 1080·s)/2 : pieds sur le sol peint, mais garde du haut à 87,8, l'Orc du centre réduit le groupe à `k` = 0,990 et tout se lisse, fiche ×1,50. En 21:9, les deux sont identiques. Le décor calé en haut amende B88 : écarté (filtre 1) | (a) : le cas par défaut reste net, et le sol de l'arène est plat et libre (B111) |
| P8 | **Neuve au tour 1 (I11)** : la place de l'infobulle d'une carte, qui couvre le torse du héros (son appui, `IgnorePointer` toujours, est T) | sa place d'aujourd'hui · fixe à gauche du héros · du côté opposé à la carte focalisée · au-dessus de la carte | du côté opposé à la carte focalisée, 16·`u` au-delà du médaillon, son haut à H − 360·`u` |
| P9 | **Neuve au tour 1 (I14)** : le sceau inactif et le second clic de confirmation | estompé, caché ou sourd ; l'avertissement seul, le sceau qui change aussi, ou un délai | ce que le jeu fait aujourd'hui : estompé comme le bouton désactivé, l'avertissement au premier clic, la confirmation au second |
| P10 | **Neuve au tour 2 (V2-6)** : l'ordre visible du cumul des effets sur une silhouette (l'ambre du ciblage contre le jaune de la Foudre chargée) | l'ordre d'A26 · l'ordre d'aujourd'hui, le halo jaune au-dessus du contour | l'ordre d'A26 |

## 3. Le journal des tours

| Tour | Mode | Bloquants | Moyens | Mineurs | Rédaction | Corrigé, contesté, tranché |
|:---|:---|---:|---:|---:|---:|:---|
| 1 | complet, trois vérificateurs par domaine (moteur et donnée M, rendu Flame R, interface et découpage I), consolidés par l'orchestrateur | 0 | 10 | 29 | 6 | M1 et I9 fusionnés. Reclassés P par l'orchestrateur : M2 (P7 élargie), I4 et I3 (P6 élargie), I11 (P8 neuve), I14 (P9 neuve). Tous les autres de classe T. Correction : un correcteur neuf (orchestration §4.6), tous les constats, mineurs et rédaction compris. **Corrigés** : les 45, spec de 1066 à 1324 lignes. **Contestés en partie, avec preuve, acceptés** : M1 (×2 ne tient qu'à partir de 1996 px de haut, non 1944), I15 (748 n'est pas une borne : le pied va jusqu'à 830 en côte à côte), I16 (« tels quels » était en §5.11). **Tranchés** : A24 à A32 par le correcteur, confirmés. Deux coquilles hors constats, relevées par le correcteur, corrigées par l'orchestrateur (le px réf à la ligne 27 ; deux renvois à un « §6.6 » qui n'existe pas, vers §7.5) |
| 2 | différentiel, un vérificateur neuf, sur `git diff 013acc50 26da2f6c` | 0 | 1 | 6 | 2 | 42 constats du tour 1 corrigés et tenus ; trois mal corrigés (I10 → V2-1, R6 → V2-3, R14 → V2-4). A24 et A25 réalisables (Flutter 3.41.6 : `ImageFilter.dilate` et `compose`, CanvasKit et skwasm compris) ; tous les chiffres recalculés justes. **Reclassé P par l'orchestrateur** : V2-6 (l'ordre visible du cumul d'A26) → P10. Correction : le correcteur du tour 1, repris avec son contexte. **Corrigés** : les neuf, spec de 1324 à 1355 lignes ; aucun contesté, aucun arbitrage neuf (V2-8 précise A32 : le point de lancer est le centre de la carte jouée, haute de 233 px réf, et aucun point n'est libre entre l'arc et le héros) ; P10 ouverte |

| 3 | différentiel, un vérificateur neuf, sur `git diff 26da2f6c 5edf4719` | 0 | 1 | 0 | 4 | V2-1 à V2-9 tenus, mais la correction de V2-1 ouvre **V3-1** (moyen, T). Les quatre de rédaction (V3-2 à V3-5) corrigés au passage par l'orchestrateur. **Arrêt** (orchestration §3.3, point 4 ; §6) : après le troisième tour, un constat moyen de classe T en autonomie `strict`, et dix questions P ouvertes |

| 4 | différentiel, un vérificateur neuf, sur `git diff 5edf4719 ce03a770`, accordé par la levée du 29/11 | 0 | 1 | 2 | 2 | V3-1 corrigé et recalculé (une, cinq, dix cartes : aucun point désigné hors de la zone qui retient la main, contre 798, 1734 et 608 avant) ; B118 à B127 reprises fidèlement ; les quatre corrections de l'orchestrateur justes. Reste **V4-1** (moyen, T). V4-2 à V4-5 corrigés au passage par le correcteur |

### Tour 4 — les constats

| N° | Où | Constat | Gravité | Classe | Suite |
|:---|:---|:---|:---|:---|:---|
| V4-1 | §12 (« La main »), Review Focus | Le point de test « à côté d'une main d'une carte… ou à x < 877 » est faux quand la carte est survolée : sa pose survolée va de x 860,2 à 1059,8 pour y de 752,3 à 1031,7 ; (870, 1000), (865, 950), (1050, 1000) retiennent la main avec la carte survolée. Un test écrit d'après ce texte serait rouge | moyen | T | **Corrigé par l'orchestrateur le 29/11, sur l'accord du propriétaire** (« Oui, puis le plan »), sans cinquième tour : le vérificateur du plan relit la règle de la main. Correction : retirer la clause « ou à x < 877 » et garder « sous y = 1068,4, hors des x 918 à 1002 », avec l'exemple (900, 1075) ; les points qui ne retiennent pas la main se testent avec la carte survolée, et « tout point désigné retient la main » pour chaque carte survolée possible, sur une, cinq et dix cartes |
| V4-2 | §6.5 | L'empilement de 100 px réf, la source des états (`signature_bar.dart:597-605`) et `EffectIconTable`, perdus avec l'ancienne ligne P3 | mineur | T | Corrigé |
| V4-3 | §5.1, M22 | Les chiffres du 21:9 (3, 53, 133 px réf), perdus avec l'ancienne ligne P7 | mineur | T | Corrigé |
| V4-4 | §1.3 | « Le texte… ne change pas » : sauf la correction de V3-1 | rédaction | T | Corrigé |
| V4-5 | A32 | La carte couvre les deux, pas « l'un ou l'autre » | rédaction | T | Corrigé |

### Tour 3 — les constats

| N° | Où | Constat | Gravité | Classe | Suite |
|:---|:---|:---|:---|:---|:---|
| V3-1 | §5.11, P2 | La zone qui retient la main exclut la pose remontée de la carte survolée, puisqu'elle « se dessine » dans sa pose survolée ; or l'arbitre désigne la carte dans sa pose remontée. Le pointeur qui arrive sur le bas visible d'une carte remontée la fait passer survolée et monter de 60·`u` : il n'est plus sur aucune carte dessinée ni sur une pose au repos, et la main redescend — la carte sursaute, puis la main tombe. Pas d'oscillation, mais un comportement faux qu'aucun test listé ne verrait. En 1080p, la zone désignée et non retenue fait 3108 px² pour une carte (x 877–1043, y 1032–1068, moins le repos x 918–1002), 6934 pour cinq, 2396 pour dix ; exemple à cinq cartes : (1218, 1065) | moyen | T | **Ouvert.** Correction recommandée par l'orchestrateur, celle du vérificateur : la zone qui retient la main est l'union de toutes les poses remontées (celle de la carte survolée comprise), de la pose survolée et des poses au repos — tout ce que l'arbitre peut désigner ; même phrase dans P2 ; `hand_geometry_test` vérifie que tout point où l'arbitre désigne une carte retient la main, par (1218, 1065) dans une main de cinq cartes, et prend le point « à côté d'une main d'une carte » sous y = 1068,4 ou à x < 877. Puis un quatrième tour, différentiel, par un vérificateur neuf, centré sur cette correction |
| V3-2 | A17 | Pas mis à jour après V2-7 : « jamais l'ombre » contre A25, où `SilhouetteFx` dessine l'ombre | rédaction | T | Corrigé : ses modes ne touchent jamais l'ombre, qu'il dessine aussi, sous la créature |
| V3-3 | Review Focus | « Leur échelle compense `k` et `inspectionFactor` » peut compter `k` deux fois | rédaction | T | Corrigé : 2/`k` au repos, 2/`inspectionFactor` dans la fiche |
| V3-4 | Review Focus | L'ombre n'est plus un enfant depuis V2-7 | rédaction | T | Corrigé : « dont `SilhouetteFx`, l'ombre comprise, et la pile » |
| V3-5 | A32 | 454–686 ne vaut que pour un centre à 570 | rédaction | T | Corrigé : la carte, haute de 233, couvre l'un ou l'autre des pieds (530) et de la tête (610) ; à 570, la bande de 454 à 686 |

Pour le Review Focus du plan, du tour 3 : tout point où l'arbitre désigne une carte retient la main ; le grep des clés ARB retirées passe de 72 lignes à 0, la boucle des lecteurs reste à ses neuf clés.

### Tour 2 — les constats

| N° | Où | Constat | Gravité | Classe |
|:---|:---|:---|:---|:---|
| V2-1 | §5.11, P2 | La main redescend quand le pointeur sort de « l'union des poses remontées et au repos », qui ne contient pas la pose survolée (haut à 752,3 contre 835,6 en 1080p) : le défaut d'I10 revient ; « les cartes au repos remplissent la bande » est faux hors de l'éventail au repos (une carte : x 877–918 et 1002–1043 non couverts) | moyen | T |
| V2-2 | §5.5, A24, §5.1 | L'échelle de la fiche écrite deux fois (`s·inspectionFactor` contre `s·k·inspectionFactor`) | mineur | T |
| V2-3 | §5.2 | « Sa règle ne change pas » (`pickHoveredEntity`) contredit A27 | mineur | T |
| V2-4 | A10 | Sans le « sinon dessous » de §7.4 | rédaction | T |
| V2-5 | §14 | La boucle ARB confond `statusMight` avec l'énum `RuleTarget.statusMight` | mineur | T |
| V2-6 | A26 | L'ordre du cumul est visible et tranché en T | mineur | **P → P10** |
| V2-7 | §5.4, A25 | La maquette pose l'ombre par-dessus l'anneau (`maquette_barre.py:188-189`) | mineur | T |
| V2-8 | A32 | Le point de lancer (960, 570) est le haut de la barre du héros | mineur | T |
| V2-9 | §8, §13, M23, P6 | Trois illustrations et le schéma des languettes : quatre visuels | rédaction | T |

## 4. Tour 1 — les constats

Spec à 1066 lignes, sur `82844357`. Preuves complètes dans les rapports des vérificateurs ; ici, l'essentiel de chacune.

### 4.1. Moyens

| N° | Où | Constat | Preuve | Classe | Correction demandée |
|:---|:---|:---|:---|:---|:---|
| R1 | §2.2, §5.12 | Deux sites d'ancrage manquent (vingt, pas dix-huit) : les particules de soin et le dôme d'armure se posent sur `hero.position`, qui devient les pieds (A4) ; le rayon du dôme est en dur (70) | `card_animator.dart:399`, `:433` (`startY = heroPos.y + 40`), `:556`, `:562` (`radius = 70.0 * pulse`) | T | Les ajouter à §5.12 : `bodyCenter`, rayon calé sur `silhouetteRect` ; corriger le compte en §2.2 |
| R2 | A17, §6.3 | Le contour « décalé dans les huit directions de 2 pixels » laisse des trous sur un trait d'un pixel, une diagonale, une pointe (admis par B96) ; la maquette dilate par un carré plein | hampe 1 px : 28 manquants sur 60, diagonale : 48 sur 96 ; `maquette_barre.py:108` (`MaxFilter(5)`) | T | Contour = dilatation carrée de rayon 2 moins le masque, calculée une fois depuis `SpriteMask` (pur, testable) ou par `ImageFilter.dilate` |
| R3 | A17, §6.3 | `MaskFilter.blur` sur un dessin d'image floute le rectangle de l'image : le halo redevient rectangulaire | doc Skia `SkCanvas` (« generate mask from image bounds ») ; aujourd'hui `charge_halo.dart:53-59`, `hero_card.dart:90-100` floutent un `drawRRect` | T | `Paint.imageFilter` composant `ImageFilter.dilate(4)` et `ImageFilter.blur` (`maquette_barre.py:111-112`), ou une image de halo précalculée depuis le masque ; M24 garde le web |
| M1 = I9 | A15, §5.3, §12 (`hud_layout_test`) | « `u` vaut `s` de 680 à 2000 » est faux sous A23 : en 1920 × 1009, `s` = 1, `u` = 0,934 ; de 1944 à 2000 à dpr 1, `s` = 2, `u` ≈ 1,8. Le test serait rouge, et la garde du haut (56·`s`) ne suit plus le bas des icônes (56·`u`), trop courte jusqu'à 5,6 px | `heros_draft_game.dart:89` ; spec :208-209, :468, :897 | T | `u` = hauteur logique / 1080, égal à `s` hors arrondi ; garde du haut en unités du HUD (56·`u`/`s` px réf dans `k_v` et `inspectionFactor`) ; le test vérifie `u` = h/1080, et en 1009 `s` = 1, `u` = 0,934 |
| M2 | §5.1, §1.3 P7 | La fenêtre maximisée (B86, le défaut en 1080p) est à 1,903, plus large que 16:9 : le décor y est rogné de 35,5 px en haut et en bas (B88), l'arc posé depuis le haut — les pieds tombent 36 px réf sous le sol peint, sur tout l'arc. La spec affirme le contraire | `decor_fit.dart:24-30` ; A7 `y = y_réf·s` ; spec :476-477 | **P** (P7 élargie) | Corriger §5.1 ; étendre P7 à 1920 × 1009 avec ses options — (a) l'arc par `s` ; (b) le plateau calé sur le rognage du décor ; une option qui calerait le décor en haut amende B88 et est écartée (filtre 1) ; recommandation chiffrée ; contrôle en M21 |
| I1 | §5.10 | La fiche du héros s'ouvrirait avec une carte d'attaque focalisée, et sans lire la phase ; B113 : « au tour du joueur, quand aucune carte ni signature n'attend de cible » | spec :640-642 ; cadrage :179 ; `hero_card.dart:106-125` ; `heros_draft_game.dart:605-627` | T | Conditions de `_handlePlayerTargeting` : run vivante, tour du joueur, aucune carte focalisée (une carte sur soi se joue, toute autre ne fait rien), aucune signature armée |
| I4 | §8 | Quatre étapes du tutoriel décrivent encore l'ancien écran (la barre de signatures à gauche, « votre carte Héros au centre » et le mini-combat qui dessine le héros en carte, « ce même panneau affiche un sablier », « elle se relève, son panneau s'ouvre ») | `tutorial_data.dart:39-42`, `:47-51`, `:143-144`, `:155-157`, `:170`, `:178`, `:259-260`, `:274-275` ; `tutorial_play_card_widget.dart:324` | **P** (P6 élargie) | Ajouter ces étapes à §8 et à P6 ; P6 compte trois illustrations, pas deux |
| I10 | §5.11, P2 | L'hystérésis de `pickHoveredCard` lit la pose de base ×1,2 (y 812 à 1092), alors que la carte survolée se dessine de 752 à 1032 : la souris sur son haut visible perd le survol, la main redescend ; au centre, une bande entre le bas de la carte remontée (1068) et le bord remonte la main sans qu'aucune carte ne la garde : oscillation | `hand_geometry.dart:88-95` ; `layout_system.dart:55-59` ; `card_animation_system.dart:40-48` | T | Hystérésis lue sur la pose survolée (décalée, ×1,2, angle 0) ; la main ne redescend que quand le pointeur quitte l'union des poses remontées et des poses au repos ; dans §5.11 et `hand_geometry_test` |
| I11 | §7.4 | `CombatTooltipOverlay` (`bottom: 270`, prend l'appui, s'affiche à la focalisation) couvre en 1080p x 810–1110, y 680–810 : le torse du héros au moment où une carte sur soi attend qu'on le touche, et le haut de la carte focalisée | `combat_tooltip_overlay.dart:20-29` ; `card_animation_system.dart:100` | **P** (P8 neuve) pour sa place ; T pour son appui | `IgnorePointer` toujours (T) ; P8 : sa place, à titre provisoire hors de la silhouette du héros, avec options et recommandation ; un test manuel |
| I13 | A12, §5.6 | La barre du héros n'est pas fixée : celle des ennemis est un dégradé rouge « 14/14 », l'armure à côté ; `PlayerHealthBar` et les diapositives 53 et 54 : un dégradé vert « 52 / 70 PV », l'armure dans la paire au-dessus. Généralisée sans plus, la barre du héros devient rouge et montre l'armure deux fois ; « PV » est en dur | `linear_progress_bar.dart:45-48` ; `enemy_health_bar.dart:91` ; `player_health_bar.dart:237-241`, `:285` ; `maquette_interfaces.py:161-167`, `:412-413` | T (la maquette répond) | Héros en vert, la baisse animée gardée, sans armure à côté (la paire Puissance / armure au-dessus), le texte de la maquette, « PV » par une clé ARB |

### 4.2. Mineurs

| N° | Où | Constat et correction |
|:---|:---|:---|
| R4 | §5.4, §6.1, A17 | Un seul composant ne dessine pas sous et sur la créature (une priorité vaut pour tout le composant) : un peintre, deux couches enfants (dessous, dessus), ou `SilhouetteFx` dessine aussi la créature |
| R5 | A17, §6.3 | Le cumul n'est pas dit (Foudre chargée ciblée ou ouverte, gelé ciblé ; aujourd'hui `TargetOutline` 3, `FrostShell` 4, `ChargeHalo` 5) : des canaux indépendants qui s'empilent, avec leur ordre |
| R6 | A6, §5.9 | Survol et appui peuvent désigner deux ennemis (`entity_hover.dart:72-74`, `:82-83` contre `card_interaction_handler.dart:161-166`) : dire l'écart voulu ou limiter « la courante l'emporte » au rectangle de son tiroir |
| R7 | A17, §6.3 | La gangue relâchée tient aujourd'hui jusqu'à son bris (`enemy_card.dart:459-486`, `combat_entity.dart:401-414`) : le voile relâché tient jusqu'au `shatter()` ou au fondu ; les éclats naissent dans `silhouetteRect` |
| R8 | §4.5, §6.3 | Le sort de `ChargeHalo` est ambigu (sa couleur et son pouls restent lus, `combat_entity.dart:351`) : dire ce qui reste de la classe, sans code mort ni doublon |
| R9 | §5.10, §5.5 | Les ornements « rendus à la fermeture » sont faux pendant les 0,15 s du retour (`enemy_card.dart:55-56`, `:147-152`, `:433-441`) : les rendre à la fin du retour |
| R10 | §6.3 | Le contour double dans la fiche (`maquette_fiche.py:76-80` le trace après l'agrandissement) : contour en px réf (2·`s`), quelle que soit l'échelle de l'entité |
| R11 | §5.4 | « Ligne de ciblage, 300, inchangée » est inexact : enfant de `CombatVisualSystem` posé à 0 (`combat_visual_system.dart:14-17`) ; écrire l'ordre effectif |
| R12 | A11, §6.5 | Les médaillons ne savent pas d'où vient leur état (`game_screen.dart:683-707`) : nommer les setters (modèle `awaitingEnemyTarget`) et l'injection au constructeur |
| R13 | §4.5 | Code mort des languettes : le déroulé de `StatusTabs` (`status_tabs.dart:67`, `:99-158`, `:213`, `:283-301`), `StatusReadout.subtitle`, `tabTurns` — à la table de §4.5 (voir I8) |
| R14 | §7.4, A10 | L'infobulle d'intention au-dessus n'a pas la place pour l'ennemi du centre (pastilles vers y 56 à 85) : au-dessus, sinon dessous |
| R15 | §5.9 | Carte ou signature en attente : la zone des pastilles agit à l'appui, comme le reste de la zone (`heros_draft_game.dart:610-624`) |
| M3 | §5.11 | Le texte se contredit (« l'éventail d'aujourd'hui », « tel quel ») alors que le survol et le centre changent ; écrire ce qui change et le centre au repos (W/2 ; 1,75·H) (voir I16) |
| M4 | §1.1 | La table des décisions amendées ne cite pas B78, B79, B84, B80, B81, B82, B96, B110, B52, B62, B45 : les ajouter avec leur section |
| M5 | §5.1 | `crisp` ignore la réduction de l'arc (`k` < 1) : net si et seulement si l'échelle physique affichée (`s·k·f·dpr`) est entière |
| M6 | §5.12 | Le repli de la cible d'une carte de zone à 0,25·H (`card_animator.dart:270-272`) passe au-dessus des têtes ; le point de lancer à 0,45·H (`:219`, `:269`, `:340`) tombe dans le corps de l'ennemi du centre : les rebrancher (moyenne des `bodyCenter` ; entre 530·`s` et 610·`s`) ou dire qu'on les garde |
| M7 | §4.1, §9 | Une classe d'id `combat` ou `combat_shadow` partagerait un fichier entre deux emplacements (`entity_descriptor.dart:626`, `entity_writer.dart:220-230`) : refuser ces ids, ou des noms sans collision |
| M8 | §4.5, §6.2 | `StatusTabs` reste et lit les constantes `statusTab*` qui partent : le dire redessiné aux mesures de la maquette (36 × 46 px réf, dans `ornament_layout`) |
| M9 | §4.2, §6.2 | `markFor(tier)` peut rendre `null` (registres de test vides) : écrire la règle (hauteur nulle, ou `StateError` comme aujourd'hui, `state_sync_system.dart:169-176`) |
| I2 | §5.10 | `closeInspectionIfStale` fermerait la fiche du héros au premier état (`heros_draft_game.dart:695-702`) : pour le héros, fermer sur fin de combat, phase différente ou run morte |
| I3 | §8 | B37 : la fiche en une phrase, la spec en écrit deux : une phrase (sous P6) |
| I5 | §8 | `StatusTabs` est un composant Flame (`status_tabs.dart:16`) : dans le tutoriel, un schéma Flutter lu sur `StatusReadout.of` |
| I6 | A16, §7.1, §13 | `EnemyIntentsPanel` a un second lecteur, le tutoriel (`tutorial_enemy_intents_widget.dart:7`, `:139`) ; `IntentPipChip` (`enemy_intents_panel.dart:342`) est lu par `EnemySheetPanel` qui reste : le déménager sous `lib/ui/widgets/hud/`, retirer le panneau en 2.7 |
| I7 | §7.6 | Clés ARB sans lecteur non listées : `enemyIntentsTitle`, les 17 de `StatusEffectsPanel`, `tabTurns` ; ajouter au contrôle final que chaque clé de `app_en.arb` a un lecteur dans `lib/` |
| I8 | §4.5, §14 | Code mort non recensé : le déroulé de `status_tabs.dart`, `CombatTopBar.bandTop`, `heroRowY`, `enemyHealthBarTop`, `isMobile` et `textScaleFactor` de `game_screen` — à §4.5 et au grep de §14 |
| I12 | §7.2 à §7.4 | Les places sont données, pas les zones d'appui (un `Container` décoré prend le pointeur, `game_screen.dart:596-605`) : par élément, `IconButton` 48, disque, ou `IgnorePointer` ; les bulles sans enfant d'appui |
| I14 | P1 à P7 | Le sceau inactif (tour ennemi, animation ; `turn_control_panel.dart:141`) et le second clic de confirmation (`game_screen.dart:654-672`) : **P9 neuve**, avec recommandation |
| I17 | §13 | Le garde-fou « un lecteur hors de `test/` » n'a ni liste ni commande : lister les symboles et donner le `git grep` |
| I19 | §6.5 | Les médaillons sur `silhouetteRect` sauteraient sous la fiche du héros : les placer sur sa silhouette au repos |

### 4.3. Rédaction

R16 (citer le flash d'armure du héros, `hero_card.dart:47-50`) · M10 (`game_constants.dart:102-103` et non `:100-103` ; l'arène en RGBA 32 bits ; la marge droite de la Mage à 5 px) · I15 (la borne des pieds côte à côte, vers 748 ; à six, les bords sont ceux de cinq) · I16 (le centre de la main passe de 0,77·H à 0,8815·H : à §2.2, retirer « tels quels ») · I18 (56 est `boardTopClearance`, choisi à la place du 66 de la maquette) · I20 (les libellés des piles sont sur la maquette : hors de P4 ; « dans N tours » de la diapositive 73).

### 4.4. Pour le Review Focus du plan

Remontés par les trois vérificateurs, transmis au rédacteur du plan : le survol contre `topmostWhere` sur deux zones qui se chevauchent ; l'anneau du contour sur une hampe, une diagonale, une pointe ; l'appui sur un ennemi réduit et agrandi, au bout d'une arme, dans l'anneau de 4 px et juste au-delà ; l'état des médaillons par setters ; `flame_image_prefix_test.dart:69-75` (`classCard` → `combatSprite`), `real_bundle_load_test.dart:80` et `:88-99`, `game_data_registry_preload_test.dart:75-131`, `game_data_loader_test.dart:325-350`, `referential_integrity_test.dart:546-569`, les tests de l'éditeur (`entity_descriptor_test.dart:224-237`, `entity_draft_test.dart:83-96`, `shipped_entities_round_trip_test.dart:49`) ; les champs neufs `required` cassent 64 constructions de `HeroData` et 32 d'`EnemyData` (re-mesuré au tour 2 ; 33 au tour 1) — un défaut au constructeur, l'obligation au chargement ; l'aller-retour `EnemyInstance.toJson` / `fromJson` avec `shadowPath`, à créer ; `enemy_sheet_view_test.dart:85`, `:100` (`sheetHp`) ; `enemy_intent_test.dart:374-376` et `enemy_phase_characterization_test.dart:69-70` (lisent `EnemyIntentsPanel`), dès la tâche 1.2 ; la fixture `tier_frame_fixture.dart` doit fournir les marques dès la partie 1 ; six ennemis sur composants montés, construits directement (`combat_controller.dart:149` en limite cinq), et la fenêtre de 1920 × 1009 ; la fiche du héros : pas au tour ennemi, ni avec une carte non-soi focalisée, ni avec une signature armée, et ouverte après un état appliqué ; le survol entre la main remontée et un médaillon couvert ; `hand_geometry_test` sur le haut de la carte survolée, la bande du bas, et une main de dix cartes bornée par 409·`u`. Tests manuels à ajouter : soin et dôme sur le corps du héros ; halos qui suivent la silhouette, sur Windows et le web ; effets cumulés ; la gangue pendant les secousses ; les ornements au retour de la fiche ; le sursaut critique de l'Orc du centre ; la fiche fermée à la fin du tour et à la mort ; l'infobulle d'intention retirée quand une fiche s'ouvre ; le sceau inactif et sa confirmation ; P1, P3, P4 ; l'infobulle d'une carte contre le héros ; le HUD contre le plateau en 1009.
