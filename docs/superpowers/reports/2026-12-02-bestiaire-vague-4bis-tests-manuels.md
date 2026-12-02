# Vague 4 bis — `0.6.4` — la sélection du héros — tests manuels

**Branche** : `feat/v0.6.4-bestiaire-tier-1` · **Compte rendu** : [2026-12-02-bestiaire-vague-4bis-compte-rendu.md](2026-12-02-bestiaire-vague-4bis-compte-rendu.md)
**Testé le** : 02/12/2026, sur `6ccfca2a` (le jeu livré en `8ff66c02` ; les suivants sont des documents), par le propriétaire
**Résultat** : 24 ✅ (T1 à T24) · 0 ❌ · 0 non testé

**Ce que la vague change, en bref.** **Un seul écran pour commencer une partie** : `HeroSelectionScreen` remplace l'écran du choix de la classe et celui de la constitution du deck. Trois colonnes : la liste des classes (médaillons tirés du sprite de combat), la fiche du héros choisi (le héros en pied, ses statistiques en petites cartes, ses trois passifs en cartes côte à côte, ses signatures en tableau), le deck de départ composé sur place (cinq emplacements, le lot du passif coché, les neutres, le bouton « ENTRER DANS L'UMBRA »). Chaque passif gagne une icône, une pastille « quand » et la valeur avec la Maîtrise (« Maîtrise 1 : ~~2~~ → 3 Armure »). Changer de passif ou de classe fait partir les cartes de l'ancien lot ; les neutres restent. Sous `k` = 0,6, l'écran devient une page étroite, le bouton et le compteur fixés en bas. Le tutoriel garde ses écrans (B153) ; le combat et la fiche du héros en combat ne changent pas.

**Les numéros d'origine.** `M1` à `M17` sont les tests manuels de la spec (§15.1), `M18` à `M22` ceux du plan (fin). Chaque test ci-dessous les cite entre parenthèses ; les tests marqués « neuf » n'ont pas de numéro d'origine (le défaut connu, la page large et basse, l'anglais).

**Déjà essayé, et ce qui ne l'a pas été — à lire avant de commencer.** Un essai a été fait dans le jeu lancé, **build web de debug, Edge sans tête**, à cinq tailles (1920 × 1009, 1536 × 793, 1264 × 681, 1100 × 600, 400 × 860 au rapport 3) : trois colonnes ou page étroite selon le seuil, aucune exception ni bande de débordement, les cinq emplacements et le bouton visibles, le deck complet allume le bouton. **Rien n'a été vu sous Windows ni au doigt.** La netteté du héros se juge dans l'application Windows (sur le web, il est lissé à 100 % comme à 125 %).

**Repères communs.**
- **Les entrées de l'écran.** Accueil, « Nouvelle partie » ; la « RUN DEBUG » de la colonne DEBUG de l'accueil (build debug) ; l'écran de mort, « Changer de classe ». La musique est celle du menu.
- **Les facteurs `k` attendus** (le corps de l'écran, sous l'en-tête de 56, tient dans une scène de 1920 × 1024 mise à l'échelle d'un seul facteur `k = min(L / 1920, H / 1024)`) : maximisée 1080p à 100 % ≈ **0,93** (corps ≈ 1920 × 953) ; à 125 % ≈ **0,72** (≈ 1536 × 737) ; à 150 % ≈ **0,58** (≈ 1280 × 593), donc la page étroite ; fenêtre restaurée (1280 × 720 extérieure) ≈ **0,61** (≈ 1264 × 625) ; 1366 × 768 à 100 % ≈ 0,63 ; 2560 × 1440 ≈ 1,28 ; 3840 × 2160 ≈ 1,99 ; 2880 × 1800 à 200 % ≈ 0,75. **Seuil : `k ≥ 0,6` trois colonnes, en dessous la page étroite** (B154). Les valeurs « ≈ » dépendent du cadre et de la barre des tâches de Windows.
- **Le héros (B158)** : un pixel d'art par pixel de scène, `t = k × rapport` pixels physiques par pixel d'art ; net (sans lissage) quand `t` est à 10 % près d'un entier, lissé sinon. Le Paladin fait 238 × 346 : ×1 net à 100 % (`t` ≈ 0,93) ; **×0,90 lissé à 125 %** (`t` ≈ 0,8997, à 0,0003 de la limite ; un corps de 738 de haut ou plus le rend net) ; ×0,61 lissé restaurée (145 × 211) ; ×1,28 lissé en 1440p ; ×2 net en 4K (476 × 692) ; ×1,5 lissé sur 2880 × 1800.
- **La Maîtrise de départ** : Paladin 1, Berserker 0, Mage 0. **Les lots** : Régénération d'Armure 6 cartes, Ferveur 5, Bénédiction 5. **Les quotas** : 2 cartes du lot et 3 neutres, cinq cartes au total (`n/5`).
- **Le menu de debug** n'existe que dans une « RUN DEBUG » ; sa poignée est au bord gauche de l'écran, à mi-hauteur. Sur la carte du monde : onglets « Heros », « Run » (« Or », « Acte (sans regenerer la carte) », « Niveau de run », « Drafts en attente », « Acte suivant (regenere la carte) »…), « Deck », « Reliques ». En combat : l'onglet « Combat » (« Gagner le combat », « Perdre le combat », « Soin complet »…). Aucun n'est changé par la vague.
- **Changer la taille de la fenêtre** : l'application Windows s'ouvre maximisée ; pour la restaurer, le bouton de la barre de titre. Pour 125 % et 150 %, le réglage de l'échelle de l'affichage de Windows (Paramètres, Affichage), puis relancer l'application. Smart App Control peut bloquer l'exécutable : noter alors « Windows non testé » et faire le web (Chrome, F12, barre d'appareil, Ctrl + Maj + M pour un téléphone).

## À tester d'abord
<!-- du plus risqué au moins risqué -->
**La colonne du deck — la tâche à risque**
1. **T1** — Prendre et rendre des cartes, les quotas 2 + 3, l'avertissement, le bouton éteint (M5, M8).
2. **T2** — Compléter le deck et entrer dans l'Umbra : la run démarre avec le bon héros, le bon passif, les cinq cartes (M9).
3. **T3** — **Le défaut connu** : les titres longs des cartes du deck passent sous le médaillon de coût et la coche — à constater, et à trancher parmi (a), (b), (c) du compte rendu §0 ; les faces lisibles, l'infobulle (M20, neuf).

**Les fenêtres**
4. **T4** — La fenêtre au lancement, maximisée, 1080p à 100 % puis à 125 % : trois colonnes, le héros net puis lissé (M13).
5. **T5** — La fenêtre restaurée : trois colonnes à `k` ≈ 0,61, les titres petits (M13).
6. **T6** — Sous `k` = 0,6 : la page étroite, le bouton et le compteur fixés en bas, au doigt (M14).
7. **T7** — **La page étroite sur une fenêtre large et basse** (1080p à 150 % maximisée) : toute la largeur, sans largeur maximale, des emplacements qui ne grandissent pas (neuf).
8. **T8** — Les autres tailles : 1366 × 768, 1440p, 4K, 2880 × 1800 à 200 % (M13).

**Changer de passif et de classe**
9. **T9** — Changer de passif avec un deck commencé : les cartes de l'ancien lot partent, les neutres restent (M6).
10. **T10** — Changer de classe avec un deck commencé : le premier passif coché, les neutres restent (M7).

**Les entrées de l'écran, et ce qui a été retiré**
11. **T11** — L'écran de mort et « Changer de classe » (M11).
12. **T12** — La partie de debug de l'accueil (M10).
13. **T13** — L'écran de choix des cartes du boss : **son en-tête inchangé**, sans bouton retour (M17).
14. **T14** — Le dictionnaire des cartes : ses signatures comme avant (M18, M12).
15. **T15** — **Le son du bouton d'entrée** : `uiTap` à l'entrée, rien tant que le bouton est éteint (M22).

**Ce que le joueur lit**
16. **T16** — L'ouverture : le titre, le Paladin choisi, son passif coché et levé, les cinq emplacements vides (M1).
17. **T17** — Les passifs du Paladin : pastilles, icônes, « Maîtrise 1 : 2 → 3 Armure », les lots de 6, 5, 5 (M3).
18. **T18** — Les passifs du Berserker et du Mage : « Maîtrise 0 au départ », les quatre libellés neufs, la hauteur commune des cartes (M4, M19).
19. **T19** — La fiche de chaque classe : le héros en pied, les statistiques, la Puissance, les signatures en tableau (M2).
20. **T20** — Le web dans Edge maximisé, à 100 % puis 125 % (M21).
21. **T21** — Le retour de l'en-tête et le livre du dictionnaire, depuis l'accueil (M12).
22. **T22** — L'interface en anglais (neuf).

**L'éditeur et le tutoriel**
23. **T23** — L'éditeur de contenu, onglet Passif : `icon` et unités exigés (M16).
24. **T24** — Le tutoriel, étapes 02 et 03 : inchangées (M15, B153).

---

## T1 — Prendre et rendre des cartes, les quotas, l'avertissement, le bouton éteint
*(M5, M8)*
- **Atteindre la situation** : accueil, « Nouvelle partie » ; le Paladin et Régénération d'Armure sont choisis d'emblée.
- **Faire** : dans la colonne de droite, taper deux cartes du lot (« Cartes de Régénération d'Armure »), puis une troisième ; taper deux neutres, puis une troisième, puis une quatrième ; taper une carte déjà prise, dans l'offre ; taper une carte d'un emplacement ; regarder le compteur et le bouton à chaque geste ; survoler une carte (infobulle), à la souris.
- **Attendu** : une carte prise occupe l'emplacement de son groupe (les deux premiers pour le lot, les trois suivants pour les neutres, chaque groupe dans l'ordre de l'offre), garde son aspect et prend la pastille cochée. **Une troisième carte du lot est refusée**, avec l'avertissement « Vous avez déjà choisi vos 2 cartes de passif. », la carte du lot restant inchangée ; une quatrième neutre, « Vous avez déjà choisi vos 3 cartes neutres. » Quand un groupe est plein, ses autres cartes sont **estompées** (0,4). Le compteur passe de « 0/5 » à « 5/5 » un geste à la fois ; **le bouton « ENTRER DANS L'UMBRA » reste éteint** (fond sombre, texte pâle, sans geste) tant que le deck n'a pas ses cinq cartes. Taper une carte prise, dans l'offre ou dans l'emplacement, la rend : l'emplacement se vide, le compteur baisse, le groupe se dégrise. L'infobulle d'une carte est celle d'aujourd'hui (la carte entière, hors de la scène, à sa taille d'avant la vague). Un emplacement vide du lot est pointillé, à la couleur de la classe, au nom du passif coché (« Régénération d'Armure », B160) ; un emplacement vide de neutre, pointillé blanc, « neutre ».
- **Ne doit pas changer** : la règle du deck de départ (cinq cartes, deux du lot, trois neutres) ; le son de pose à chaque geste, y compris un refus (`draftCardPick`).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T2 — Compléter le deck et entrer dans l'Umbra
*(M9)*
- **Atteindre la situation** : T1, jusqu'à « 5/5 ».
- **Faire** : cliquer « ENTRER DANS L'UMBRA » ; sur la carte du monde, ouvrir le premier combat ; regarder le héros, son passif, ses signatures, sa main ; dans le menu de la run (ou l'écran du deck), regarder le deck.
- **Attendu** : à « 5/5 » **le bouton s'allume** (dégradé à la couleur de la classe) ; il mène à la carte du monde, dont la musique se lance. Au premier combat : le Paladin, **Régénération d'Armure** (2 Armure en fin de tour, 3 avec la Maîtrise 1), ses deux signatures, un deck de **exactement les cinq cartes choisies** (deux du lot, trois neutres). Le retour n'est plus possible vers l'écran (l'accueil est la seule route en arrière). Refaire avec **un autre passif** (Ferveur) : c'est lui qui est actif en combat.
- **Ne doit pas changer** : le combat, ses règles, la carte du monde.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T3 — Le défaut connu : les titres longs des cartes du deck, et la lisibilité des faces
*(M20, neuf — à constater, puis à trancher)*
- **Atteindre la situation** : « Nouvelle partie » ; le Paladin, **Régénération d'Armure**, puis **Ferveur** et **Bénédiction** tour à tour pour voir tous les lots ; fenêtre maximisée, 1080p à 100 %, puis restaurée (T5). Prendre des cartes dans les emplacements : les cartes y mesurent **100** de large (scène), celles de l'offre **94**.
- **Faire** : lire le titre de chaque carte de l'offre et des emplacements, **en particulier les longs** : « FORTIFICATION », « CONCENTRATION », « REMPART BRISÉ », « PERCÉ », « FRÉNÉSIE SANGLANTE » (le plus long, ≈ 108 px de large pour une carte de 94 ou 100) ; regarder à gauche (le médaillon de coût) et à droite (la coche d'une carte prise) ; survoler une carte longue ; lire la valeur de l'effet, le libellé de type, et la description (quatre lignes au plus).
- **Attendu — le défaut** : **le titre déborde sous le médaillon de coût à gauche et sous la coche à droite** : « ORTIFICATION » (le F caché), « EMPART BRISÉ » (le R caché), « PERCÉ✓ ». C'est le défaut connu du compte rendu §0 ; il est présent sur toutes les tailles, plus petit quand la fenêtre est petite. **À constater, puis à trancher** :
  - (a) **laisser ainsi** : le titre est coupé, l'infobulle le donne entier ;
  - (b) **réduire uniformément la carte**, de la valeur à choisir ;
  - (c) **faire rétrécir le titre seul** dans `UiCard`, un widget que le tutoriel partage (B153).
  Le choix se note dans la table des défauts ; il est repris dans une session de correction.
- **Attendu — le reste** : la valeur de chaque effet (icône de 19 et valeur en gras) est lisible sur toutes les tailles trois colonnes ; le libellé de type est petit mais présent ; la description tient sur quatre lignes au plus, sans couper ; **l'infobulle s'ouvre hors de la scène, à sa taille d'aujourd'hui**, lisible, le titre entier. Les titres en pixels physiques valent ≈ 8,4 (maximisée 100 %), ≈ 8,1 (125 %), ≈ 5,5 (restaurée).
- **Ne doit pas changer** : `UiCard` hors de ce défaut (le tutoriel, le dictionnaire, la récompense de combat et le boss gardent les titres d'aujourd'hui, car leurs cartes sont plus grandes).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire : le titre coupé accepté tel quel, l'infobulle le donne entier (option a)

## T4 — La fenêtre au lancement (maximisée), 1080p à 100 % puis 125 %
*(M13)*
- **Atteindre la situation** : lancer l'application Windows (elle s'ouvre maximisée), 1080p, échelle de l'affichage à 100 %, « Nouvelle partie ». Puis la même chose avec l'échelle à 125 % (relancer l'application).
- **Faire** : regarder la disposition, le héros, les faces de carte ; lire la hauteur de l'écran de la fenêtre.
- **Attendu** : **à 100 %**, `k` ≈ 0,93 : **trois colonnes** (liste, fiche, deck), tout tient, la scène remplit la largeur ; le héros est **net, ×1** (238 × 346 pixels physiques). **À 125 %**, `k` ≈ 0,72 : toujours trois colonnes, les faces de carte lisibles sur leurs valeurs ; le héros **lissé à ×0,90** (c'est attendu, à un pixel de la limite : un corps de 738 de haut ou plus le rendrait net). Le héros est posé sur son ombre, ses pieds sur le centre de l'ellipse. Aucune bande de débordement, aucune exception.
- **Ne doit pas changer** : la proportion des éléments entre eux (tout suit le même facteur).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T5 — La fenêtre restaurée
*(M13)*
- **Atteindre la situation** : depuis l'application Windows, restaurer la fenêtre (1280 × 720 extérieure, ≈ 1264 × 625 de corps, rapport 1), « Nouvelle partie ».
- **Faire** : regarder la disposition ; lire les titres des cartes du deck ; survoler une carte.
- **Attendu** : `k` ≈ 0,61, **encore au-dessus du seuil : trois colonnes** (B154). Les faces de carte du deck sont petites : **titre ≈ 5,5 px, type ≈ 3,7**, mais **les valeurs des effets lisibles** (≈ 7,3) ; l'infobulle porte le texte entier. Le héros est **lissé, ×0,61** (145 × 211). Tout tient aux mêmes proportions, sans défilement de la scène.
- **Ne doit pas changer** : la disposition de T4 à plus petite échelle ; rien ne se coupe.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T6 — Sous `k` = 0,6 : la page étroite, et le geste au doigt
*(M14)*
- **Atteindre la situation** : une fenêtre sous le seuil : 1080p maximisée à **150 %** (corps ≈ 1280 × 593, `k` ≈ 0,58), ou une fenêtre plus étroite ; puis le **web sur un téléphone** (Chrome, F12, barre d'appareil, un appareil tactile, par exemple 390 × 844 au rapport 3), ou un écran tactile réel.
- **Faire** : parcourir la page de haut en bas, puis de bas en haut ; choisir une autre classe dans le bandeau ; cocher un passif ; prendre, rendre des cartes ; faire défiler pendant que le bouton reste là ; appui long sur une carte.
- **Attendu** : **une seule colonne qui défile**. De haut en bas : la **liste des classes en bandeau horizontal** (médaillon de 48 et nom, la classe choisie encadrée) ; la **fiche** (le portrait dans une zone de 40 % de la largeur, à côté le nom, l'orientation, la Puissance) ; les statistiques en rangée qui passe à la ligne ; les passifs, **une carte par rangée**, pleine largeur, le coché à la couleur de la classe ; les signatures en **blocs empilés** (l'icône et le nom, le coût et la recharge, l'effet) ; le deck, **cinq emplacements sur une rangée** ; le lot, puis les neutres, en grilles qui passent à la ligne. **Le compteur `n/5` et le bouton d'entrée sont fixés au bas de l'écran**, hors du défilement, toujours visibles. Taper une classe la choisit ; taper une carte de passif la coche ; taper une carte de l'offre la prend ou la rend ; **l'appui long ouvre l'infobulle** (au toucher). Sur un téléphone de 390 de large au rapport 3, le Paladin est **lissé à ≈ ×0,66** (la zone vaut 156). Aucun effet de survol.
- **Ne doit pas changer** : les règles du deck (quotas, avertissements) : les mêmes qu'à trois colonnes.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T7 — La page étroite sur une fenêtre large et basse
*(neuf ; l'arbitrage du compte rendu §0 et §2.3)*
- **Atteindre la situation** : l'application Windows maximisée, 1080p à **150 %** (corps ≈ 1280 × 593, `k` ≈ 0,58), « Nouvelle partie » ; sinon, le web dans une fenêtre d'environ 1280 × 600 logiques (par exemple 1280 × 650 de fenêtre, barre du navigateur comprise).
- **Faire** : regarder la page sur toute la largeur ; lire la largeur du bandeau des classes, des cartes de passif, de la rangée des cinq emplacements, du bouton fixé en bas ; prendre quelques cartes ; élargir puis réduire la fenêtre jusqu'à repasser au-dessus du seuil (`k` ≥ 0,6), et revenir.
- **Attendu** : la page étroite **s'étend sur toute la largeur de la fenêtre** (≈ 1280), **sans largeur maximale** ni colonne centrée : c'est l'arbitrage décidé en §5 de la spec (« aucune »), laissé à votre jugement ; si une largeur maximale vous manque, c'est un défaut à noter (une correction l'ajouterait, centrée). **Les emplacements du deck ne grandissent pas au-delà de leur taille** : chacun prend un cinquième du rang, jamais plus que sa taille de scène (≈ 100), si bien que sur une page de 1280 les cinq emplacements restent des cartes de taille normale, groupées, sans étirement. Les cartes de l'offre gardent leur taille (94). Le portrait garde sa taille de sprite (238 × 346 px logiques), non agrandi, lissé (`t` = 1,5, pas près d'un entier). Les passifs, rangée par rangée, sont très larges : le contenu en ligne (pastille et icône à gauche, texte au milieu, bouton radio et nombre de cartes à droite) reste lisible. Le bouton fixé en bas reste à sa largeur. Au passage du seuil, l'écran bascule entre les deux dispositions sans exception ni perte de l'état (la classe, le passif et les cartes prises restent).
- **Ne doit pas changer** : les règles du deck et les gestes de T6.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T8 — Les autres tailles : 1366 × 768, 1440p, 4K, 2880 × 1800
*(M13)*
- **Atteindre la situation** : l'application Windows maximisée sur chacun de ces affichages (ou, à défaut, le web redimensionné), « Nouvelle partie ».
- **Faire** : regarder la disposition, le héros, les bandes autour de la scène.
- **Attendu** : **1366 × 768 à 100 %** (`k` ≈ 0,63) : trois colonnes, le héros lissé ×0,63. **2560 × 1440** (`k` ≈ 1,28) : trois colonnes, le héros lissé ×1,28 (305 × 444). **3840 × 2160** (`k` ≈ 1,99) : trois colonnes, **le héros net ×2** (476 × 692). **2880 × 1800 à 200 %** (corps ≈ 1440 × 773, `k` ≈ 0,75) : trois colonnes, des bandes en haut et en bas, le héros lissé ×1,5. Une fenêtre plus large que 16:9 garde des bandes de fond à gauche et à droite, une plus haute en haut et en bas. Partout, tout tient aux mêmes proportions.
- **Ne doit pas changer** : la disposition de T4.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T9 — Changer de passif avec un deck commencé
*(M6)*
- **Atteindre la situation** : « Nouvelle partie », le Paladin ; prendre **deux cartes du lot de Régénération d'Armure** et **une neutre**.
- **Faire** : cocher **Ferveur** (la deuxième carte de passif) ; regarder les emplacements et le lot ; recocher Régénération d'Armure ; recocher le passif déjà coché.
- **Attendu** : la carte de Ferveur est **levée** (bordure à la couleur de la classe, fond dégradé, halo) ; la précédente retombe. **Le lot affiché est celui de Ferveur (5 cartes)** ; **les deux cartes du lot de Régénération quittent les emplacements, la neutre reste**, le compteur passe à « 1/5 ». Les deux emplacements du lot portent maintenant « Ferveur » (B160). Recocher le même passif ne change rien. Revenir à Régénération : le lot est celui de Régénération (6 cartes), sans les cartes d'avant.
- **Ne doit pas changer** : les neutres prises, dans l'ordre où elles ont été prises.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T10 — Changer de classe avec un deck commencé
*(M7)*
- **Atteindre la situation** : « Nouvelle partie », le Paladin, deux cartes du lot et deux neutres prises.
- **Faire** : choisir le **Mage** dans la liste ; regarder la fiche, le passif coché, le deck ; choisir le Berserker, puis revenir au Paladin ; choisir la classe déjà choisie.
- **Attendu** : le **premier passif de la nouvelle classe est coché** (Canalisation pour le Mage, Rage pour le Berserker, Régénération d'Armure pour le Paladin) ; **les cartes du lot du Paladin partent, les deux neutres restent** (« 2/5 »), le lot est celui du passif coché. Revenir au Paladin **recoche son premier passif** (la classe quittée n'est pas retenue). Rechoisir la classe choisie ne change rien. La fiche, les statistiques, la couleur de la classe suivent.
- **Ne doit pas changer** : la règle du deck de départ ; la liste des classes garde son ordre.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T11 — L'écran de mort et « Changer de classe »
*(M11)*
- **Atteindre la situation** : une run (T2), et mourir en combat (« PV » du héros à 1 par le menu de debug si c'est une run de debug, puis laisser un ennemi frapper, ou « Perdre le combat » ; sinon jouer).
- **Faire** : sur l'écran de mort, « Changer de classe » ; regarder l'écran, puis le retour de l'en-tête.
- **Attendu** : le **même écran de sélection du héros**, **la première classe choisie** (le Paladin), son premier passif coché, aucune carte prise, bouton éteint (l'état d'une partie morte ne revient pas). Le retour de l'en-tête mène à **la carte de la run morte**, comme avant la vague. Composer un deck et entrer lance une nouvelle partie normalement.
- **Ne doit pas changer** : l'écran de mort et ses autres boutons.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T12 — La partie de debug de l'accueil
*(M10)*
- **Atteindre la situation** : accueil, colonne DEBUG, la run de debug (build debug).
- **Faire** : regarder l'écran ; composer un deck ; entrer ; ouvrir le menu de debug (poignée au bord gauche).
- **Attendu** : **le même écran de sélection du héros** ; la run part **en mode debug** (le menu de debug est présent sur la carte et en combat, rien n'est sauvegardé).
- **Ne doit pas changer** : une « Nouvelle partie » normale n'a pas de menu de debug.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T13 — L'écran de choix des cartes du boss : son en-tête inchangé
*(M17)*
- **Atteindre la situation** : une run de debug (T12) ; sur la carte, le menu de debug, onglet « Run » : régler « Acte » si besoin, puis jouer jusqu'à un **nœud de boss dont la légende dit « cartes »** (la récompense « cartes du boss » ; les boss à Or ou Xp doublés ou à relique améliorée n'ouvrent pas cet écran). Le sortir par « Gagner le combat » dans l'onglet « Combat » du menu ; la récompense ouvre d'abord la relique éventuelle, puis l'écran des cartes. Ouvrir le menu de debug en combat, ou vérifier les nœuds de la carte, dit lesquels sont des boss.
- **Faire** : regarder l'en-tête de l'écran de choix ; essayer de revenir ; choisir une carte.
- **Attendu** : **l'en-tête est celui d'avant la vague** : un titre **centré**, **sans bouton retour** (le composant partagé a perdu son bouton retour, que seul l'ancien écran du deck utilisait). Rien ne change à la mise en page, à la taille des cartes (celles d'un écran de choix, plus grandes que celles du deck) ni au choix.
- **Ne doit pas changer** : tout l'écran, et l'écran des cartes de fin de combat ordinaire (qui lit le même composant).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T14 — Le dictionnaire des cartes : ses signatures comme avant
*(M18)*
- **Atteindre la situation** : accueil, le livre de l'en-tête, ou le bouton du dictionnaire dans le menu ; la section des signatures de chaque classe.
- **Faire** : regarder une tuile de signature de chaque classe ; comparer avec le jeu d'avant la vague (note, capture, `main`) si on y tient.
- **Attendu** : **les tuiles des signatures comme avant la vague** : le nom, le libellé du type, le coût et la recharge, l'effet (la version détaillée ; la version compacte n'existe plus, la détaillée est la seule). Aucune exception à l'ouverture.
- **Ne doit pas changer** : le reste du dictionnaire, ses filtres, ses cartes.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T15 — Le son du bouton d'entrée
*(M22, neuf pour le détail)*
- **Atteindre la situation** : « Nouvelle partie », le son de l'application activé ; le volume des effets audible.
- **Faire** : cliquer sur le bouton **éteint** avec un deck incomplet ; compléter le deck ; cliquer sur « ENTRER DANS L'UMBRA ».
- **Attendu** : le bouton éteint **ne joue aucun son** et ne fait rien (pas de navigation, pas d'avertissement). Une fois complet, le clic joue **le son de validation d'aujourd'hui (`uiTap`)**, le même que les autres boutons de l'interface, **puis** la carte du monde s'ouvre avec sa musique. Les gestes de cartes (prendre, rendre, refus) jouent leur son de pose (`draftCardPick`), pas `uiTap`. La musique de l'écran est celle du menu.
- **Ne doit pas changer** : aucun autre son de l'interface.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T16 — L'ouverture : le titre, le Paladin choisi, les cinq emplacements vides
*(M1)*
- **Atteindre la situation** : accueil, « Nouvelle partie », en 1080p.
- **Faire** : regarder l'écran sans rien toucher.
- **Attendu** : le titre de l'en-tête **« CHOISISSEZ VOTRE HÉROS »**, avec le bouton retour à gauche et le livre du dictionnaire à droite ; **trois colonnes** ; **le Paladin choisi** dans la liste (bordure à sa couleur, fond teinté), **Régénération d'Armure cochée et levée**, à la couleur de la classe ; dans la colonne de droite « Votre deck de départ », un compteur « 0/5 », **cinq emplacements vides : deux bleus portant « Régénération d'Armure » (B160) et trois blancs « neutre »** ; le lot « Cartes de Régénération d'Armure » (6 cartes) avec son invite « Choisissez-en deux. », les neutres (9 cartes) « Choisissez-en trois. » ; le bouton éteint.
- **Ne doit pas changer** : l'accueil, sa musique.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T17 — Les passifs du Paladin : pastilles, icônes, valeurs avec la Maîtrise, lots
*(M3)*
- **Atteindre la situation** : « Nouvelle partie », le Paladin (Maîtrise de départ 1).
- **Faire** : lire les trois cartes de passif, de gauche à droite.
- **Attendu** : dans l'ordre : **Régénération d'Armure** (pastille « Fin du tour », icône de renouvellement), **Ferveur** (pastille **« Quand votre Armure encaisse »**, icône de courbe montante), **Bénédiction** (pastille « Début du tour », icône de cœur). Chaque carte : pastille, icône, nom, description, **sous un filet, la ligne de Maîtrise** — « Maîtrise 1 : ~~2~~ → **3** Armure », « Maîtrise 1 : ~~1~~ → **2** Puissance », « Maîtrise 1 : ~~1~~ → **2** PV / tranche » (l'ancienne valeur barrée, la nouvelle en bleu clair gras) —, puis le bouton radio et **« 6 cartes », « 5 cartes », « 5 cartes »**. Les trois cartes ont la même hauteur (au moins 400 de scène). Le coché est levé, bordure et halo à la couleur de la classe ; les autres, plus ternes.
- **Ne doit pas changer** : les valeurs de jeu des passifs (rien n'est modifié en combat).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T18 — Les passifs du Berserker et du Mage : « Maîtrise 0 au départ », libellés neufs, hauteurs
*(M4, M19)*
- **Atteindre la situation** : « Nouvelle partie », choisir le Berserker, puis le Mage (Maîtrise de départ 0).
- **Faire** : lire les trois cartes de chaque classe ; regarder leur hauteur, en particulier **Canalisation** (description de 178 signes) ; si un passif a plus de trois cartes plus tard, elles passeraient à la ligne (aucune classe livrée).
- **Attendu** : **Berserker** — Rage (pastille « Début du tour »), Soif de Sang (**« Quand vous jouez une Attaque »**), Frénésie (**« Quand un ennemi est abattu »**) ; **Mage** — Canalisation (« Fin du tour »), Marque du Mage (**« Quand vous jouez une carte de dégâts »**), Flux de Mana (**« Quand vous jouez une Compétence »**). Sous chaque passif, **la ligne d'aujourd'hui, « Maîtrise 0 au départ : … »** (par exemple « +1 Puissance par tranche » pour Rage), **jamais une flèche « 2 → 2 »**. Les quatre pastilles neuves se lisent entières, sans coupure, et passent à la ligne si besoin. **Les trois cartes d'une classe ont la même hauteur, jamais moins de 400 ; la description de Canalisation tient entière dans sa carte ; la ligne « Maîtrise 0 au départ » ne coupe rien.** Le nombre de cartes du lot s'affiche sous chaque passif.
- **Ne doit pas changer** : les libellés des déclencheurs des reliques (la boutique, le dictionnaire, le carrousel de reliques) : « Fin Tour », « Début Tour », « Dégâts Subis »… restent tels quels.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T19 — La fiche de chaque classe : le héros, les statistiques, la Puissance, les signatures
*(M2)*
- **Atteindre la situation** : « Nouvelle partie » ; choisir tour à tour le Paladin, le Berserker, le Mage ; en 1080p à 100 % puis à 125 % (T4).
- **Faire** : regarder le portrait, le nom, l'orientation, le bloc de la Puissance, les statistiques, le tableau des signatures ; survoler une ligne du tableau ; regarder les médaillons de la liste.
- **Attendu** : **le héros en pied** (le sprite de combat), **net à 100 % (lissé à 125 %, T4)**, posé sur son ombre ; sous lui le nom (à la couleur de la classe), l'orientation (« Orienté Survie », « Orienté Dégâts », « Orienté Altération »), le bloc de la Puissance, **et pour le Berserker sa règle d'Armure en Puissance** (B162). **Les statistiques en petites cartes** : Paladin **3** (PV MAX 100, MANA 3, MAÎTRISE 1), Berserker **3** (PV MAX 80, MANA 3, CRITIQUE 10 %), Mage **2** (PV MAX 60, MANA 3). **Les signatures en tableau** (SIGNATURE, COÛT, RECHARGE, EFFET) : pour chaque ligne, l'icône de **la sorte de son premier effet** à sa couleur (celle du médaillon en combat), le nom, le coût, la recharge en tours, l'effet ; **Surtension de Mana à 0 de coût écrit « 0 »** ; Posture de Rage a l'icône de la Puissance (jamais une icône d'aide). Rien au survol. Les médaillons de la liste sont des cadrages du sprite de combat, sur un fond à la couleur de la classe, lissés.
- **Ne doit pas changer** : la fiche du héros en combat (« Ce qui doit rester inchangé ») ; l'illustration de carte de classe, qui reste ailleurs (la fiche de statistiques).
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T20 — Le web dans Edge maximisé, à 100 % puis à 125 %
*(M21)*
- **Atteindre la situation** : `flutter run -d edge` (ou le build web de debug), Edge maximisé, 1080p, zoom du navigateur à 100 %, puis à 125 % ; « Nouvelle partie ».
- **Faire** : mesurer le corps (console : `window.innerWidth`, `window.innerHeight`, moins l'en-tête de 56) et `k` ; regarder la disposition ; lire les faces de carte.
- **Attendu** : `k` ≈ **0,87** à 100 % et ≈ **0,66** à 125 % (la barre du navigateur en moins) : **trois colonnes aux deux tailles** ; à 125 %, les **valeurs des effets** lisibles sur les faces de carte (le titre peut être petit). Le héros est **lissé aux deux tailles** (`t` ≈ 0,87 et ≈ 0,83) : sa netteté se juge dans l'application Windows (T4).
- **Ne doit pas changer** : l'écran, à la même disposition, que sous Windows.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T21 — Le retour de l'en-tête et le livre du dictionnaire, depuis l'accueil
*(M12)*
- **Atteindre la situation** : accueil, « Nouvelle partie ».
- **Faire** : survoler le livre de l'en-tête, puis le taper ; revenir ; taper le bouton retour de l'en-tête.
- **Attendu** : **l'infobulle « Dictionnaire des Cartes »**, puis le dictionnaire des cartes ; au retour, l'écran de sélection est tel qu'on l'a laissé ; le bouton retour de l'en-tête mène à **l'accueil**, sans rien engager (aucune run commencée).
- **Ne doit pas changer** : l'accueil.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T22 — L'interface en anglais
*(neuf ; les textes neufs sont bilingues)*
- **Atteindre la situation** : l'application en anglais (la langue du système, ou le réglage de langue de l'accueil s'il existe) ; « Nouvelle partie ».
- **Faire** : lire l'en-tête, les titres, les passifs, les statistiques, le tableau, le deck, l'avertissement d'un refus, le bouton.
- **Attendu** : « CHOOSE YOUR HERO » ; « Passives — pick one » ; « Your starting deck » ; les statistiques « MAX HP », « MANA », « MASTERY », « CRITICAL » ; le tableau « SIGNATURE · COST · COOLDOWN · EFFECT » ; les pastilles « Start of turn », « End of turn », « When your Block absorbs damage », « When you play an Attack / a Skill / a damage card », « When an enemy is slain » ; la ligne « Mastery 1: 2 → 3 Block » (Paladin), « Mastery 1: 1 → 2 Might », « Mastery 1: 1 → 2 HP / tranche » ; « 6 cards » ; les invites « Pick two. », « Pick three. » ; les emplacements « neutral ». **Aucun texte français résiduel, aucune clé brute** (`heroSelect…`, `passiveTrigger…`).
- **Ne doit pas changer** : les textes déjà traduits d'autres écrans.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T23 — L'éditeur de contenu, onglet Passif
*(M16)*
- **Atteindre la situation** : l'éditeur de contenu (build debug), onglet Passif ; créer un passif ou en modifier un.
- **Faire** : essayer d'enregistrer un passif **sans `icon`** ; sans `unit_fr` ou `unit_en` dans son bloc `mastery` ; regarder le gabarit d'un passif neuf.
- **Attendu** : le passif sans icône est **refusé** avant l'écriture, comme celui à unité manquante ; le gabarit porte `"icon": "autorenew_rounded"` et, dans `mastery`, `"unit_fr": "Armure"`, `"unit_en": "Block"`. Les neuf passifs livrés se chargent toujours.
- **Ne doit pas changer** : les autres onglets de l'éditeur.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

## T24 — Le tutoriel, étapes 02 et 03 : inchangées
*(M15, B153)*
- **Atteindre la situation** : lancer le tutoriel (depuis l'accueil ou l'écran des tutoriels), jusqu'à son choix de la classe (étape 02) et à son deck de départ (étape 03).
- **Faire** : parcourir les deux étapes.
- **Attendu** : **identiques à avant la vague** : le choix de la classe en cartes et la grille de passifs d'aujourd'hui (le même bloc `ClassPassiveList`), le deck de départ à la grille d'aujourd'hui ; aucune exception, aucun écran de sélection du héros. Il ne ressemble plus au jeu (B153, il est à la file du compte rendu §4).
- **Ne doit pas changer** : tout le tutoriel.
- **Résultat** : ✅ — le 02/12, validé par le propriétaire

---

## Ce qui doit rester inchangé
- **Le tutoriel et ses deux écrans** (le choix de la classe et le deck de départ), et le reste de ses étapes (B153) : T24.
- **Le combat** : les tours, les intentions, les cartes, les ennemis du tier 1, les passifs et leurs valeurs (Régénération d'Armure 2 Armure, 3 avec la Maîtrise 1 ; rien ne change en combat).
- **La fiche du héros en combat** (la fiche de statistiques, son illustration de classe).
- **La règle du deck de départ** : cinq cartes, deux du lot, trois neutres.
- **Les libellés de déclencheurs des reliques** : « Fin Tour », « Début Tour »… dans les trois écrans qui les lisent.
- **Le dictionnaire des cartes** : à l'écran, identique (T14).
- **L'écran de choix des cartes du boss** : son en-tête, T13.
- **La carte du monde**, la boutique, les évènements, le repos, la forge.
- **Les sauvegardes** : le passif actif se sauvegarde par son `id`, rien d'autre n'est écrit ; une partie sauvegardée avant la vague se charge pour les parties du jour (les sauvegardes ne sont pas garanties d'une version à l'autre avant la `1.0.0`).
- **L'accueil**, sa musique, ses boutons.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| — | — | Aucun défaut | — | — |
