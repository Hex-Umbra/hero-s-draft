# Vague 3 bis — `0.6.3` — la mise en scène — tests manuels

**Branche** : `feat/v0.6.3-langage-des-intentions` · **Compte rendu** : [2026-11-29-bestiaire-vague-3bis-compte-rendu.md](2026-11-29-bestiaire-vague-3bis-compte-rendu.md)
**Testé le** : 30/11/2026, sur `dde6be09` (le jeu livré en `338fa75d`, plus les deux corrections des tests : `dec0dfac`, `dde6be09`), sur Windows et le web (Chrome)
**Résultat** : 46 ✅ · 0 ❌ · 0 non testés

**Ce que la vague change, en bref.** **Tout le combat se voit autrement ; rien ne se joue autrement.** Les ennemis quittent leur cadre et leur fond de fenêtre : sprites neufs sur la grille ×1, leur ombre dessous, posés nus sur l'arène des pins, en arc autour du héros, placés par le moteur d'après la largeur de leur silhouette. Au-dessus de chaque tête, de haut en bas : l'intention, la marque du tier, la barre de PV, trois statuts. Le ciblage suit la silhouette (contour cyan, ambre et halo) et l'appui suit un masque élargi de 4 pixels. La fiche agrandit l'entité sur place ; le héros, neuf lui aussi, a la sienne. L'interface n'a plus de panneau : orbe, sceau, piles aux coins, icônes compactes, signatures en médaillons ; la main se range à 50 % et remonte. Le tutoriel est réécrit pour cette scène. Les règles de combat, les valeurs et les cycles des ennemis ne changent pas (`git diff 82844357 -- lib/game/controllers lib/game/services` est vide).

**Repères communs.**
- **Menu de debug — il ne change pas.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug), rien n'y est sauvegardé ; sa poignée est au bord gauche de l'écran, à mi-hauteur. **En combat, un seul onglet, « Combat »** : « Statistiques du heros » — « PV (max N) », « Mana (max N) », « Armure » (champs chiffrés validés par Entrée), « Soin complet », « Mana plein » ; « Ennemis (N) », une ligne par ennemi (« 1. <nom> (PV/PV max) », un champ, un bouton « 0 PV ») ; **« Faire apparaitre »**, un bouton « + <nom> (tier N) » par ennemi du jeu, aux PV et à la Puissance d'un combat normal **de l'acte courant**, ajouté **à droite** de la rangée, **jusqu'à six** sur le plateau (les boutons se grisent à six) ; « Tous les ennemis a 0 PV », « Gagner le combat », « Perdre le combat », « Sauter la phase ennemie » ; **« Bonus (languette de gauche) »**, pour « Heros » et pour chaque ennemi : « +1 Puissance », « +1 Éveil de Puissance », « +1 Source de Mana », « +1 Métallisation », « +1 Source de Vie » (valeur 1, trois tours, cumulables), et « Retirer les bonus » ; **« Charges »**, pour « Heros » et chaque ennemi : « +1 Feu », « +1 Gel », « +1 Foudre », et « Retirer les charges ». **Sur la carte du monde**, quatre onglets : « Heros » (« PV max », « Mana max », « Puissance », « Chance », « Chance de critique (%) », « Niveau (stat brute) », « XP », « Gagner un niveau (ouvre le draft) », et **« Évolutions de signature »** : par signature, un bouton par évolution que le prochain palier admet, et « Retirer les évolutions ») ; « Run » (« Or », « Acte (sans regenerer la carte) », « Niveau de run », « Drafts en attente », « Cartes par tour », « Main max », « Acte suivant (regenere la carte) ») ; « Deck » (« Piocher 1 », « Defausser la main », « Ajouter une carte », la liste du deck maître) ; « Reliques ».
- **Attention : tout appui dans le tiroir de debug ferme une fiche ouverte** (le `Listener` de l'écran ferme la fiche à tout appui qu'elle n'a pas retenu, HUD et tiroir compris, comme en `0.6.2`). Préparer la situation d'abord, ouvrir la fiche ensuite.
- **Composer une rangée exacte** : « + <nom> » ajoute à droite ; « 0 PV » retire. Pour qu'un ennemi précis soit **le premier à gauche**, le faire apparaître, puis mettre « 0 PV » aux ennemis d'origine qui le précèdent. Ne jamais tuer le dernier ennemi (le combat est gagné).
- **Les ennemis par acte** : actes 1 à 5, Slime et Gobelin (tier 1) ; 6 à 10, Squelette (tier 2) ; 11 et plus, Orc Furieux (tier 3). « Faire apparaitre » donne n'importe lequel à n'importe quel acte.
- **Les sprites livrés** (canevas, en pixels d'art ; boîte opaque) : Slime 162 × 152 (154 × 136) ; Gobelin 198 × 278 (190 × 262) ; Squelette 166 × 286 (158 × 270) ; Orc 280 × 306 (272 × 290) ; Paladin 238 × 346, Mage 229 × 346, Berserker 233 × 346 (330 de haut). Chacun a son ombre, une ellipse sombre sous les pieds, dans un fichier à part.
- **Les mesures en 1080p** (1920 × 1080, un pixel d'écran par pixel d'art ; ailleurs, tout se multiplie par l'échelle de l'écran) : pieds de l'ennemi du centre en (960, 530), aux places à ±32° en (557, 575,6) et (1363, 575,6), aux bords (±64°) en (277, 698,5) et (1643, 698,5) ; pieds du héros en (960, 940), sa tête vers y = 610. Le bas des icônes du haut : y = 56. L'orbe : centre (465, 1000), rayon 70 ; le sceau : centre (1455, 1000), rayon 60 ; le compteur de tours : (1455, 915) ; la pioche (70, 1010), la défausse (1850, 1010) ; la pause, le deck, le son centrés en x = 1872, 1816, 1760, y = 28 ; « Acte 1 - Niveau : 1 » en ambre à (20, 22). Les médaillons : rayon 40, centrés vers (735, 820) et (1185, 820) (Paladin ; à ±5 px près pour le Mage et le Berserker).
- **Net ou lissé** : net, ce sont des pixels carrés aux bords francs ; lissé, un flou léger sur les contours du sprite. Regarder de près à la Loupe de Windows (Win + « + »). Une capture (Win + Maj + S) collée dans Paint donne les coordonnées sous le curseur.
- **Plateformes et écrans** : l'application Windows s'ouvre **maximisée** (sur un écran 1080p avec la barre des tâches, une zone de jeu de 1920 × 1009) ; « Restaurer » la ramène à 1280 × 720 (zone de jeu ≈ 1264 × 681). Il n'y a **pas de plein écran dans l'application** : le plein écran 1080p se teste dans **Chrome, build web, touche F11**. Les autres tailles : Chrome, outils de développement (F12), barre d'appareil (Ctrl + Maj + M), dimensions saisies à la main, rapport de pixels 1 ; la même barre émule le **toucher** (choisir un appareil tactile, ou « Responsive » avec le toucher activé). Smart App Control peut bloquer l'exécutable Windows fraîchement construit : noter alors « Windows non testé » et passer par le web.
- **Le deck de départ a cinq cartes** et la main en pioche cinq par tour (« Cartes par tour » = 5).

## À tester d'abord
<!-- du plus risqué au moins risqué -->
**Le plateau et l'appui — les tâches à risque**
1. **T1** — Le plateau est plein dès l'ouverture d'un combat (S10, défaut corrigé à la vérification finale).
2. **T2** — L'arc à 1, 3 et 5 ennemis ; la profondeur (M1, M2).
3. **T3** — L'arc qui se resserre, le côte à côte, et six ennemis (M2, B104).
4. **T4** — Un ennemi meurt : il s'écrase vers ses pieds, les autres se replacent (M13).
5. **T5** — L'appui au masque : le bout d'une arme, l'anneau de 4 px, le vide, les ornements (M10, A5, A27).
6. **T6** — Glisser une carte : l'ennemi sous le pointeur, la ligne d'annulation (M11, M20).
7. **T7** — La fiche de l'ennemi, agrandi sur place (M6, B106).
8. **T8** — La fiche du héros (M8, B113, B122).
9. **T9** — Les fiches se ferment : toucher ailleurs, fin du tour, mort de l'ennemi ; les ornements reviennent (M29, M31).
10. **T10** — L'interface sans panneau : rien ne vole l'appui au-dessus de l'arc (M14, §7.3).

**La main**
11. **T11** — La main au repos et remontée, à la souris (M15, B109, B119).
12. **T12** — La main rangée au tour ennemi et sous une fiche ; la souris immobile ; la carte focalisée (B119, S9).
13. **T13** — La main au doigt : le premier toucher, l'appui hors d'une carte, **un glisser lancé de la main au repos** (M16, B117, B119).
14. **T14** — La main de dix cartes, bornée par l'orbe et le sceau (§5.11, §7.2).

**Les signatures**
15. **T15** — Les médaillons : l'icône du premier effet et les états (M34, B120).
16. **T16** — Le détail au survol ; l'appui long au doigt, qui ne joue ni n'arme (M18, A42, S7).
17. **T17** — Un médaillon couvert — par la main remontée, par le Mage agrandi — n'ouvre pas son détail (M17, D25, S11).
18. **T18** — Le coût évolué d'une signature, écrit pareil partout (S11).
19. **T19** — Les médaillons, l'orbe et le sceau restent nets au-dessus du voile (M19, B36).

**Les infobulles, le sceau, l'orbe, les piles**
20. **T20** — L'infobulle d'intention : survol, appui long, au-dessus ou dessous, retirée (M5, M32, A10, S6).
21. **T21** — L'infobulle d'une carte, à côté du héros, du côté opposé (M35, B125).
22. **T22** — Le sceau de fin de tour (M33, B126).
23. **T23** — L'orbe, la réserve de *Canalisation* et les avertissements (M34, B121).
24. **T24** — Les piles dans les coins, leurs comptes (§7.2).

**Les ornements**
25. **T25** — La pile au-dessus d'un ennemi et la marque de son tier (M3, B102).
26. **T26** — Les statuts d'un ennemi : trois icônes, « +N », le tiroir au survol (M4, B103).
27. **T27** — Le héros : sa barre, sa Puissance et son armure, l'ombre de l'Orc à 4 px (M7, §5.6).
28. **T28** — Les languettes du héros, « +N » au-delà de trois ; le compteur d'un passif (B118, B41).

**Les effets sur la silhouette**
29. **T29** — Le contour cyan, l'ambre et son halo, la ligne de ciblage (M9, B107).
30. **T30** — La Foudre chargée, le gel, et l'ordre de leurs couches (M27, B127).
31. **T31** — Un ennemi gelé perd son tour : le voile se brise en éclats (M28).
32. **T32** — Coups, sursauts, critique, Feu, sur un ennemi et sur le héros (M12, M30).
33. **T33** — Soin, armure, carte de zone sans cible (M26, A32).
34. **T34** — Les filtres d'image sur Windows et sur le web (M24, A24).

**Les écrans**
35. **T35** — Plein écran 1080p (Chrome, F11) : net (M1, M21).
36. **T36** — La fenêtre maximisée de 1080p, 1920 × 1009 : ×1, net (M21, A23, B124).
37. **T37** — 1440p, et 2880 × 1800 s'il est disponible : lissé (M21, B105).
38. **T38** — Un écran bas, 1280 × 720 : la fenêtre restaurée (M21).
39. **T39** — Plus large que 16:9, et 16:10 (M22, B124).

**Les trois héros, le tutoriel, les textes**
40. **T40** — Les trois héros neufs et leurs signatures, en combat ; la sélection de classe garde l'illustration (M25, B115).
41. **T41** — Le tutoriel : les cinq étapes et les quatre schémas (M23, B123).
42. **T42** — Le tutoriel : **relire les textes neufs que le propriétaire n'a pas encore lus** (D24, illustration 1, schéma des languettes).
43. **T43** — L'interface en anglais.

**Ce qui ne doit pas changer**
44. **T44** — L'éditeur de contenu : les deux emplacements d'image du héros, l'ombre de l'ennemi, le reste inchangé (§9, A30).
45. **T45** — Les règles de combat, les valeurs des ennemis, le cycle de l'Orc (M25).
46. **T46** — Les écrans hors combat, la note de version, une run entière (M25).

---

## T1 — Le plateau est plein dès l'ouverture d'un combat
- **Atteindre la situation** : RUN DEBUG, une classe, puis le premier nœud de combat de la carte ; ensuite trois autres combats (en sortant de chacun par « Gagner le combat »), dont un nœud élite si possible. Une fois au moins, avec la souris **immobile** pendant l'entrée en combat, et une fois **sans toucher la souris du tout** jusqu'à la fin de la bannière.
- **Faire** : regarder la toute première image du combat, avant tout mouvement de la souris ni aucun clic.
- **Attendu** : dès l'entrée, **tout est là** : le décor de l'arène des pins ; chaque ennemi sur son pied d'arc, son ombre dessous, et au-dessus de sa tête son intention, la marque de son tier, sa barre (« 18/18 » pour un Slime), sa ligne de statuts (vide) ; le héros au bas de l'arc, sa barre verte « N / N PV » et sa paire ⚡ / 🛡 au-dessus ; les deux médaillons de part et d'autre ; la main au repos, à moitié sous l'écran ; l'orbe (« 3/3 »), le sceau, « Tour 1 », la pioche et la défausse. **Aucun élément n'attend un mouvement de souris, un clic ou un redimensionnement pour paraître.**
- **Ne doit pas changer** : l'ordre d'arrivée de la `0.6.2` (la bannière de phase, la main qui se distribue) ; le nombre et la nature des ennemis tirés.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T2 — L'arc à 1, 3 et 5 ennemis ; la profondeur
- **Atteindre la situation** : RUN DEBUG, plein écran 1080p de préférence (T35), un combat de l'acte 1. Composer la rangée par « Faire apparaitre » et « 0 PV » (repères) : **un** Slime ; puis **trois** Slimes ; puis **cinq** Slimes ; puis cinq ennemis mêlés de l'acte 1 à 5 (Slimes et Gobelins, un Gobelin au milieu).
- **Faire** : à chaque composition, regarder les pieds, les ombres, l'ordre de dessin ; une capture pour lire les coordonnées.
- **Attendu** : **un** ennemi : pieds au centre, (960, 530). **Trois** : aux trois places du milieu, pieds en x ≈ 557, 960, 1363 et y ≈ 575,6, 530, 575,6. **Cinq** Slimes : à 32° l'un de l'autre, pieds en x ≈ 277, 557, 960, 1363, 1643, y ≈ 698,5, 575,6, 530, 575,6, 698,5. Chaque créature est **nue sur le sol** (ni fond, ni cadre, ni ronce), ses pieds posés sur l'arène, son ombre sous elle ; **les plus proches (les plus bas) sont dessinés devant les plus lointains** ; rien ne sort de l'écran ; en 1080p, net. L'arc se recentre à chaque ajout ou retrait.
- **Ne doit pas changer** : l'ordre de la rangée, de gauche à droite, est celui du combat (celui de la phase ennemie, vague 3) ; les ennemis tirés par un vrai combat sont les mêmes qu'en `0.6.2`.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T3 — L'arc qui se resserre, le côte à côte, et six ennemis
- **Atteindre la situation** : un combat de l'acte 1 ; composer, le premier à gauche nommé en tête (repères) : (a) Gobelin, Slime, Slime, Slime, Slime ; (b) Orc, Slime, Slime, Slime, Slime ; (c) cinq Orcs (« + Orc Furieux » ×5, puis « 0 PV » aux ennemis d'origine) ; (d) **six** Slimes ; (e) **six** Orcs. Puis un vrai combat de l'acte 11 à cinq ennemis, deux Orcs voisins, si le tirage le donne.
- **Faire** : regarder les places, les écarts, la taille, la netteté.
- **Attendu** : (a) un Gobelin au bord **resserre l'arc à 31°** : pieds en x ≈ 289, 569, 960, 1351, 1631 ; (b) un Orc au bord le **resserre à 28°** : x ≈ 330, 603, 960, 1317, 1590 ; (c) deux Orcs voisins se toucheraient : **tout le groupe passe côte à côte**, à 24 px l'un de l'autre, centré, pieds sur l'ellipse, en x = 368, 664, 960, 1256, 1552 et y ≈ 641,9, 553,7, 530, 553,7, 641,9 — aucun ne touche son voisin ; (d) six Slimes **sur l'arc à 25,6°** : x ≈ 277, 488, 792, 1128, 1432, 1643, y ≈ 698,5, 594,9, 537,5, 537,5, 594,9, 698,5 ; (e) six Orcs ne tiennent pas dans la bande (190 à 1730) : côte à côte **et réduits ensemble à ×0,870**, pieds en x ≈ 308, 569, 830, 1090, 1351, 1612 — **lissés**, même en 1080p (une échelle non entière), quand cinq Orcs restent nets. Partout : **le haut des pastilles reste sous le bas des icônes du haut** (y = 56), et les ornements (barre, marque, pastilles) **gardent leur taille** quand les créatures rétrécissent.
- **Ne doit pas changer** : un combat réel n'en pose jamais plus de cinq (la sixième place n'est atteignable que par le debug) ; les règles de composition.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T4 — Un ennemi meurt : il s'écrase vers ses pieds, les autres se replacent
- **Atteindre la situation** : cinq ennemis sur l'arc (T2) ; PV d'un ennemi du milieu à 1 par son champ, ou une attaque qui le tue.
- **Faire** : le tuer par une carte, puis un autre par « 0 PV ».
- **Attendu** : la créature, son ombre et ses effets **s'estompent**, sa pile (intention, marque, barre, statuts) disparaît d'un coup, et elle **s'écrase vers ses pieds** (vers le sol, pas vers son centre) ; puis **les autres se replacent** sur l'arc à quatre (places de l'arc pour quatre entités), sans saut ni téléportation, en gardant l'ordre ; si une fiche était ouverte sur lui, elle se ferme (T9).
- **Ne doit pas changer** : le butin, l'XP et l'or ; le son de mort ; un ennemi mort n'agit plus dans la phase (vague 3, T4).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T5 — L'appui au masque : le bout d'une arme, l'anneau de 4 px, le vide, les ornements
- **Atteindre la situation** : plein écran 1080p (T35, ×1 : un pixel d'art = un pixel d'écran), un combat à trois ennemis mêlés (Gobelin, Squelette, Orc), aucune carte focalisée. La Loupe de Windows pour viser au pixel.
- **Faire** : cliquer (a) le **bout le plus fin** de la silhouette de chaque ennemi (pointe d'arme, oreille, corne : un trait d'un ou deux pixels) ; (b) à **3 px** du bord d'une silhouette, puis à **6 px** ; (c) le vide entre les jambes ou sous un bras ; (d) la barre, la marque, une pastille, une icône de statut ; (e) l'ombre seule, sous les pieds ; puis (f) recommencer (a) à (d) avec une carte d'attaque focalisée, et (g) au doigt (émulation tactile).
- **Attendu** : (a) le bout d'une arme **désigne l'ennemi** (sa fiche s'ouvre ; avec une carte, la carte se joue sur lui) ; (b) à 3 px, l'ennemi ; à 6 px, **le décor** (rien ne s'ouvre ; une fiche ouverte se ferme ; une carte focalisée se repose) — l'anneau touchable fait 4 px autour de chaque pixel opaque ; (c) un vide de plus de 8 px de large, le décor ; (d) les ornements désignent **leur** ennemi (fiche, ou carte jouée) ; (e) l'ombre seule ne compte pas (hors de l'anneau, c'est le décor) ; (g) au doigt, les mêmes zones. Là où deux zones se recouvrent (s'il s'en trouve, p. ex. cinq Orcs côte à côte, ou la barre du héros sous les pieds de l'ennemi du centre), **le survol, l'appui et le lâcher désignent le même**, celui qui est dessiné par-dessus.
- **Ne doit pas changer** : un ennemi mort ou mourant ne se touche plus ; au tour ennemi, toucher un ennemi n'ouvre rien.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T6 — Glisser une carte : l'ennemi sous le pointeur, la ligne d'annulation
- **Atteindre la situation** : un combat à cinq ennemis (des Orcs côte à côte, ou une rangée où un ennemi du fond est en partie caché par un voisin plus proche) ; en main, une attaque à cible unique et une carte d'Armure (sur soi).
- **Faire** : (a) glisser l'attaque sur l'ennemi du fond **à moitié caché**, la lâcher sur la partie où on le voit, puis sur la partie où on voit son voisin ; (b) glisser la carte d'Armure et la lâcher **bas**, au niveau des jambes du héros (sous y ≈ 855 en 1080p), puis la relâcher plus haut, sur sa poitrine.
- **Attendu** : (a) pendant le glisser, l'ennemi sous la carte passe **en ambre avec son halo** ; la carte se joue sur **celui qu'on voit sous le pointeur**, jamais sur celui qui est caché derrière ; (b) dans la zone basse, la carte rétrécit (×0,9, l'annulation) et, lâchée, **revient en main** ; au-dessus de la ligne, elle **se joue** (l'Armure du héros monte).
- **Ne doit pas changer** : une carte sans mana tremble et revient ; une attaque à cible unique lâchée hors de tout ennemi revient en main ; la traînée lumineuse du glisser.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T7 — La fiche de l'ennemi, agrandi sur place
- **Atteindre la situation** : 1080p ; cinq ennemis dont un Orc **au centre** (composer : Slime, Slime, Orc, Slime, Slime) et un Gobelin à une place ±32° ; aucune carte focalisée.
- **Faire** : toucher l'ennemi d'un bord, puis le Gobelin, puis l'Orc du centre ; lire chaque panneau.
- **Attendu** : un **voile** estompe le plateau (55 %) ; l'ennemi **grandit sur place**, **ses pieds ne bougent pas**, en 0,15 s, contour **ambre** et **halo** ; **ses ornements au-dessus de lui disparaissent** (barre, marque, pastilles, statuts) et **passent dans le panneau**, posé à côté, du côté où il y a la place, avec sa barre (PV dedans) ; un bord : ×2 ; le Gobelin à ±32° : ×1,95 ; **l'Orc au centre : ×1,61, ramené sous les icônes du haut** (le haut de sa tête vers y = 64, 8 px sous le bas des icônes du haut). Une fiche à ×2 reste **nette** ; à ×1,61 ou ×1,95, **lissée** (attendu). Toucher un autre ennemi **remplace** la fiche.
- **Ne doit pas changer** : le contenu du panneau (nom, niveau, PV, Armure, Puissance, l'intention en une phrase, bonus, altérations, « À lire ») ; un ennemi agrandi au bord peut sortir de l'écran, il reste ancré ; aucune descente ni décalage de la fiche de la vague 2.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T8 — La fiche du héros
- **Atteindre la situation** : un combat, au tour du joueur, une signature jouée (pour qu'elle soit en recharge), deux bonus posés sur le héros par « Bonus », « Heros » (« +1 Puissance », « +1 Métallisation ») ; en main, une carte d'Armure (sur soi) et une attaque.
- **Faire** : (a) toucher le héros sans carte ; (b) focaliser la carte d'Armure, toucher le héros ; (c) focaliser l'attaque, toucher le héros ; (d) armer une signature à cible unique, toucher le héros ; (e) au tour ennemi, toucher le héros.
- **Attendu** : (a) le voile ; le héros **grandit ×2 sur place, pieds fixes**, contour ambre et halo ; le panneau (380 de large) à côté : en haut **le nom de la classe en capitales, « LE PALADIN » (ou « LE MAGE », « LE BERSERKER »), puis « Niv. 1 »** ; sa barre « N / N PV » ; « Armure N » en cyan, « ⚡ Puissance N » en rouge ; **ALTÉRATIONS puis BONUS** (nom, valeur, « encore 3 tours ») ; **SIGNATURES** : « <nom> · <coût> Mana » puis « prête » ou « dans 2 tours » ; une section vide ne s'affiche pas ; (b) **la carte se joue** sur le héros, la fiche ne s'ouvre pas ; (c) rien (ni fiche, ni carte jouée) ; (d) rien ; (e) rien.
- **Ne doit pas changer** : le panneau des effets du joueur a disparu, rien ne le remplace ailleurs ; le survol du héros ne fait rien.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T9 — Les fiches se ferment ; les ornements reviennent
- **Atteindre la situation** : un combat à trois ennemis, au tour du joueur.
- **Faire** : (a) ouvrir la fiche d'un ennemi, toucher le décor ; (b) la rouvrir, toucher le panneau lui-même ; (c) la rouvrir, toucher le sceau (fin de tour) ; (d) au tour suivant, ouvrir la fiche du héros et finir le tour ; (e) ouvrir la fiche d'un ennemi à 1 PV (préparé avant par son champ) et le tuer — par la carte focalisée dont le toucher ferme la fiche, ou par le Feu à sa phase ; (f) regarder le retour à chaque fermeture.
- **Attendu** : chaque fois, **la fiche se ferme** : le voile s'efface, l'entité **reprend sa taille de repos en 0,15 s** et **ses ornements reviennent à la fin du retour, à leur taille** (pas pendant, pas agrandis) ; (c) et (d) la fiche ne survit pas au tour ennemi ; (e) un ennemi ouvert qui meurt ferme sa fiche. La main reste au repos tant qu'une fiche est ouverte (T12).
- **Ne doit pas changer** : toucher le panneau le ferme aussi (comme en `0.6.2`, A12 de la vague 1) ; une fiche ne s'ouvre jamais au tour ennemi ni la run morte.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T10 — L'interface sans panneau : rien ne vole l'appui au-dessus de l'arc
- **Atteindre la situation** : 1080p, cinq Slimes (bords en (277, 698,5) et (1643, 698,5)), un ennemi gelé, une signature dont le détail est ouvert au survol.
- **Faire** : (a) regarder l'écran entier ; (b) toucher chaque ennemi au plus près des éléments de l'interface : ceux des bords, l'ennemi du centre par le haut de ses pastilles (sous les icônes du haut) ; (c) survoler une pastille, puis cliquer l'ennemi **à travers** son infobulle ; (d) ouvrir le détail d'un médaillon et cliquer l'ennemi ou le décor qu'il couvre ; (e) cliquer une pointe du sceau, hors de son disque, et le compteur ; (f) cliquer la pioche, la défausse, l'orbe, « Acte 1 - Niveau : 1 ».
- **Attendu** : (a) **aucun panneau** : ni panneau des intentions, ni panneau des effets du héros, ni barre du bas, ni bande des signatures ; l'orbe à gauche, le sceau symétrique à droite, « Tour 1 » au-dessus du sceau ; la pioche et la défausse aux coins du bas ; trois icônes sans fond en haut à droite (de droite à gauche : pause, deck, son) ; l'acte et le niveau en haut à gauche ; les médaillons de part et d'autre du héros ; (b) chaque ennemi se touche jusqu'au bord de sa silhouette ; **aucun élément permanent ne couvre la bande des ennemis** (les icônes finissent au-dessus de y = 56, l'orbe et le sceau commencent à y = 930) ; (c) et (d) l'infobulle et le détail **laissent passer le clic** à ce qu'ils couvrent ; (e) seul le **disque** du sceau finit le tour ; une pointe et le compteur valent un clic sur le décor ; (f) rien.
- **Ne doit pas changer** : la pause, le deck (« Mon Deck ») et le son (« Couper le son ») font ce qu'ils faisaient ; la poignée du tiroir de debug reste au bord gauche (noter si elle couvre un ennemi du bord).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T11 — La main au repos et remontée, à la souris
- **Atteindre la situation** : un combat, cinq cartes en main, souris loin du bas de l'écran.
- **Faire** : (a) regarder la main ; (b) approcher la souris d'une carte au repos ; (c) passer de carte en carte ; (d) quitter la main vers le haut, puis vers un coin bas de l'écran, hors de l'éventail ; (e) sélectionner une carte d'attaque (clic) et aller vers un ennemi ; (f) glisser une carte.
- **Attendu** : (a) **au repos, la main à ×0,8** (B109 disait 50 % ; retouchée aux tests le 30/11), l'écart entre les cartes à la même échelle, la carte du milieu centrée sur le bord bas de l'écran (on en voit le haut, environ 93 px en 1080p) ; (b) dès que la souris est sur une carte au repos, **toute la main remonte** à sa taille et à son éventail (la carte du milieu centrée vers y = 952) ; (c) la carte survolée **sort ×1,2, 60 px plus haut, droite** (non plus grossie sur place, inclinée) ; passer sur son haut visible **la garde** survolée ; la main ne tremble pas, n'oscille pas entre rangée et remontée ; (d) **elle redescend dès qu'on la quitte** (y compris vers le coin bas, hors de sa largeur au repos) ; (e) **une carte sélectionnée retient la main** remontée, même la souris sur un ennemi ; (f) **une carte glissée la retient** aussi, jusqu'au lâcher.
- **Ne doit pas changer** : le son de survol d'une carte, une fois par carte ; la focalisation (60 px plus haut, ×1,25) et le glisser d'aujourd'hui.
- **Résultat** : ✅ validé par le propriétaire le 30/11, après deux corrections : la carte survolée qui disparaissait sous l'écran en quittant la main (`dec0dfac`), la main au repos agrandie à ×0,8 (`dde6be09`).

## T12 — La main rangée au tour ennemi et sous une fiche ; la souris immobile ; la carte focalisée
- **Atteindre la situation** : un combat, cinq cartes en main.
- **Faire** : (a) main remontée, finir le tour ; regarder la main pendant toute la phase ennemie ; (b) laisser la souris **immobile sur l'emplacement d'une carte** jusqu'au retour du tour du joueur ; (c) main remontée, ouvrir une fiche (toucher un ennemi au-dessus de la main) ; (d) focaliser une carte, puis passer la souris sur la carte focalisée, puis sur celles qu'elle couvre ; (e) jouer une signature (main remontée).
- **Attendu** : (a) au tour ennemi, **la main est au repos**, même la souris dessus ; (b) au retour du tour, **elle remonte sous la souris immobile**, sans attendre un mouvement ; (c) **sous une fiche, la main est au repos** ; aucune carte ne se lève ; (d) **la carte focalisée reste celle que la souris désigne** : passer dessus ne fait pas surgir la carte qu'elle couvre ; (e) après le toucher d'un médaillon, la main se range.
- **Ne doit pas changer** : la main nouvelle piochée au début du tour ; aucun son de survol pendant le tour ennemi.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T13 — La main au doigt : le premier toucher, l'appui hors d'une carte, un glisser lancé de la main au repos
- **Atteindre la situation** : un écran tactile, ou Chrome en émulation tactile (repères) ; un combat, la main au repos.
- **Faire** : (a) toucher une carte de la main au repos ; (b) la toucher de nouveau ; (c) la retoucher ; (d) toucher le décor hors de la main ; (e) **main au repos, poser le doigt sur une carte et glisser aussitôt vers un ennemi** (sans lever le doigt entre les deux) — avec une attaque, puis avec une carte d'Armure vers le héros ; (f) appui sur le héros, puis sur un ennemi, la main remontée.
- **Attendu** : (a) **le premier toucher remonte la main et ne fait rien d'autre** : aucune carte n'est sélectionnée, aucun son de prise en main (B119) ; (b) la carte se sélectionne (sortie, ses cibles en cyan, son infobulle à côté du héros) ; (c) elle se repose ; (d) **un appui hors d'une carte range la main** ; (f) le toucher du héros ou d'un ennemi range la main et fait ce qu'il fait (fiche, ou carte jouée). **(e) — à observer et à noter tel quel** : le code laisse partir le glisser au même geste (le premier toucher remonte la main, puis le glisser emporte la carte, avec le son de prise en main) ; B119 dit que le premier toucher « ne fait rien d'autre ». Noter ce qui se voit — la carte suit-elle le doigt, se joue-t-elle au lâcher, la main remonte-t-elle derrière — et si ce comportement convient : un écart à trancher, non un défaut d'office.
- **Ne doit pas changer** : à la souris, rien de ce test ne s'applique (la main remonte au survol, T11).
- **Résultat** : ✅ validé par le propriétaire le 30/11 ; le point (e), le glisser lancé au même geste de la main au repos, lui convient tel quel.

## T14 — La main de dix cartes, bornée par l'orbe et le sceau
- **Atteindre la situation** : sur la carte du monde, onglet Run : « Cartes par tour » 10, « Main max » 10 ; onglet Deck : « Ajouter une carte » jusqu'à dix cartes au moins ; puis un combat.
- **Faire** : regarder la main au repos, puis remontée ; survoler les cartes des bouts.
- **Attendu** : l'éventail de dix cartes **tient entre l'orbe et le sceau** (en 1080p, de x ≈ 551 à 1369 pour les centres des cartes extrêmes ; aucune carte ne passe sur l'orbe, centré en 465, ni sur le sceau, en 1455) ; au repos comme remontée ; les cartes des bouts se survolent.
- **Ne doit pas changer** : la pioche de dix cartes ; la défausse de la main en fin de tour.
- **Résultat** : ✅ validé par le propriétaire le 30/11, la main au repos à ×0,8 comprise (ses centres extrêmes de x ≈ 633 à 1287 en 1080p, l'éventail remonté à l'échelle).

## T15 — Les médaillons : l'icône du premier effet et les états
- **Atteindre la situation** : un combat avec chacun des trois héros (au moins deux), au tour du joueur, puis au tour ennemi.
- **Faire** : regarder les deux médaillons ; jouer une signature ; vider le mana (« Mana » à 0 dans l'onglet Combat) ; armer une signature à cible unique ; finir le tour.
- **Attendu** : un **disque** de rayon 40 bordé de la couleur de la classe (Paladin bleu, Mage violet, Berserker rouge), **l'icône blanche du premier effet** au centre, le **coût** dans un rond bleu en haut à gauche, le **nom** dessous ; la première signature à gauche du héros, la seconde à droite. Icônes attendues : Paladin — *Bouclier Sacré* un bouclier, *Châtiment* un marteau ; Mage — *Projectile Magique* un marteau, *Surtension de Mana* un diamant ; Berserker — *Posture de Rage* un éclair, *Frappe Téméraire* un marteau. **États** (B120) : jouée, **en recharge** — voilée, l'icône grise, son compte de tours au centre (« 2 », puis « 1 » au tour suivant, puis prête) ; **sans mana** — le rond du coût **rouge**, l'icône et le bord gris ; un toucher la fait **trembler** et joue le son de mana insuffisant ; **armée** — le bord **pulse** de la couleur de la classe vers le blanc, « Choisissez une cible » sous le nom ; retoucher la désarme ; **au tour ennemi** — **estompée** (inactive), sans appui.
- **Ne doit pas changer** : ce que joue une signature, son coût, sa recharge de deux tours ; une signature à cible unique s'arme, les autres se jouent au toucher.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T16 — Le détail au survol ; l'appui long au doigt, qui ne joue ni n'arme
- **Atteindre la situation** : un combat, main au repos, une signature prête, une autre en recharge.
- **Faire** : (a) survoler chaque médaillon à la souris, puis le quitter ; (b) cliquer un médaillon prêt **en tenant le clic environ une demi-seconde** avant de relâcher ; (c) au doigt (émulation tactile) : **appui long** sur un médaillon prêt, puis relâcher ; (d) au doigt, toucher bref.
- **Attendu** : (a) la **tuile déployée** d'aujourd'hui s'ouvre **à côté du médaillon, vers l'extérieur** (à gauche du médaillon de gauche, à droite de celui de droite) : l'en-tête, la liste des effets, les puces d'évolution, la recharge ; elle se retire quand la souris quitte le médaillon ; (b) **à noter** : le clic tenu plus de 0,3 s compte comme un appui long — le détail s'ouvre, et la signature **ne se joue pas** au relâché ; (c) l'appui long **montre le détail sans jouer ni armer la signature** (A42) ; au relâché, le détail se retire ; aucun mana dépensé ; (d) le toucher bref joue (ou arme) la signature, au relâché.
- **Ne doit pas changer** : le contenu de la tuile déployée (valeurs de combat, Puissance comprise) ; le détail ne passe jamais par-dessus l'écran de mort.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T17 — Un médaillon couvert n'ouvre pas son détail
- **Atteindre la situation** : (a) un combat, main remontée de cinq cartes ; (b) un combat avec **le Mage**, sa fiche ouverte (toucher le héros) : agrandi ×2, il couvre en partie ses deux médaillons.
- **Faire** : (a) main remontée, passer la souris sur la partie d'un médaillon **couverte par une carte**, puis sur sa partie découverte ; ranger la main et le survoler ; (b) fiche du Mage ouverte, survoler la partie d'un médaillon **couverte par sa silhouette agrandie**, puis la partie hors d'elle.
- **Attendu** : (a) la main remontée **couvre en partie les médaillons** (diapositive 54) ; sous une carte, **la carte se survole, le médaillon n'ouvre pas son détail** ; sur sa partie découverte, le détail s'ouvre ; main au repos, le médaillon se survole et se touche ; (b) sous le Mage agrandi, **aucun détail** ; hors d'elle, le détail s'ouvre. Jamais deux choses désignées à la fois (une carte et un médaillon, une carte et un ennemi).
- **Ne doit pas changer** : les médaillons **ne sautent pas** quand la fiche du héros s'ouvre (ils restent posés sur sa silhouette au repos).
- **Résultat** : ✅ validé par le propriétaire le 30/11, la main au repos à ×0,8 comprise.

## T18 — Le coût évolué d'une signature, écrit pareil partout
- **Atteindre la situation** : RUN DEBUG avec le Berserker ; sur la carte du monde, onglet Heros, « Évolutions de signature » : pour *Frappe Téméraire* (coût 2), prendre **« Sang-froid »** (−1 au coût) — s'il n'est pas proposé, « Gagner un niveau » jusqu'à ce qu'il le soit. (Variante : le Paladin, *Châtiment* et « Dévotion », de 1 à 0.) Puis un combat.
- **Faire** : lire le coût dans le médaillon, dans son détail (survol), et dans la fiche du héros.
- **Attendu** : **1** partout : le rond du médaillon, la tuile déployée, et la fiche du héros (« Frappe Téméraire · 1 Mana ») ; avec 1 mana, la signature est jouable (le rond reste bleu).
- **Ne doit pas changer** : le mana réellement dépensé (1) ; les autres signatures, à leur coût écrit.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T19 — Les médaillons, l'orbe et le sceau restent nets au-dessus du voile
- **Atteindre la situation** : un combat, une fiche d'ennemi ouverte, puis celle du héros.
- **Faire** : regarder les médaillons, l'orbe, le sceau, les piles, les icônes du haut, sous le voile.
- **Attendu** : **les médaillons, l'orbe, le sceau, le compteur, les piles et les icônes restent nets et pleins** au-dessus du voile ; le reste du plateau — les autres ennemis, leurs pastilles, le héros (si la fiche est celle d'un ennemi), la main — est **estompé** ; le voile parti, les médaillons repassent **sous** la main remontée.
- **Ne doit pas changer** : le voile n'estompe ni l'infobulle, ni le panneau de la fiche.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T20 — L'infobulle d'intention : survol, appui long, au-dessus ou dessous, retirée
- **Atteindre la situation** : cinq ennemis dont un Orc **au centre** (le haut de ses pastilles est vers y = 85, sans place au-dessus) et des ennemis aux bords ; un ennemi gelé (« +1 Gel » ×3) ; l'Orc à son tour de Puissance (finir un tour). En fenêtre (Windows restaurée, ou Chrome hors plein écran) pour le point (e).
- **Faire** : (a) survoler les pastilles d'un ennemi du bord, puis celles de l'Orc du centre ; (b) survoler les pastilles de l'ennemi gelé ; (c) survoler une pastille puis ouvrir une fiche ; (d) au doigt, **appui long** sur des pastilles, puis relâcher ; toucher bref sur des pastilles ; (e) survoler une pastille, puis **sortir la souris de la fenêtre** d'un geste vif ; (f) à la souris, **un clic tenu environ 500 ms** sur une pastille, relâché sans bouger.
- **Attendu** : (a) l'infobulle d'aujourd'hui, **une seule par intention** : le libellé dans la couleur de la pastille (« Attaque Rapide : 4 »), puis sa phrase (« À son tour, Slime attaquera le héros pour 4 dégâts. »), 280 de large au plus, **au-dessus des pastilles** pour un ennemi des bords ; **au centre, dessous** (pas de place sous les icônes du haut) ; la pastille survolée prend le liseré ; l'infobulle ne couvre jamais les icônes du haut ; (b) gelé : pastilles **grisées et barrées**, libellé barré, « Gelé : ne fait rien ce tour », liseré bleu clair ; (c) **l'infobulle se retire quand la fiche s'ouvre** ; (d) l'appui long **ouvre l'infobulle et n'ouvre pas la fiche** ; au relâché, elle se retire ; le toucher bref **ouvre la fiche**, au relâché ; (e) **l'infobulle et le liseré de la pastille se retirent** quand la souris quitte la fenêtre ; (f) **à noter** : le clic tenu vaut un appui long — l'infobulle se retire au relâché, la fiche ne s'ouvre pas, et l'infobulle revient au premier mouvement de la souris : elle **clignote**. Noter si c'est gênant.
- **Ne doit pas changer** : les textes et les valeurs des intentions (vague 3) ; avec une carte focalisée ou une signature armée, un appui sur les pastilles **joue la carte** ou donne la cible, comme sur le reste de l'ennemi.
- **Résultat** : ✅ validé par le propriétaire le 30/11 ; le clignotement du clic tenu (f) est accepté tel quel.

## T21 — L'infobulle d'une carte, à côté du héros, du côté opposé
- **Atteindre la situation** : un combat, cinq cartes en main, dont une carte d'Armure (sur soi) ; 1080p.
- **Faire** : (a) sélectionner la carte la plus à gauche ; (b) la carte du milieu ; (c) la plus à droite ; (d) avec la carte d'Armure sélectionnée, **toucher le héros** (à la souris, puis au doigt).
- **Attendu** : l'infobulle (titre en capitales, description) se pose **à côté du héros, du côté opposé à la carte** : (a) carte à gauche → **à droite**, son bord gauche vers x = 1240, au-delà du médaillon de droite ; (b) carte du milieu → **à gauche** ; (c) carte à droite → **à gauche**, son bord droit vers x = 680 ; son haut vers y = 720, 300 de large au plus ; **jamais sur le héros, ni sur la carte** ; (d) l'infobulle ne prend jamais l'appui : **le héros se touche** et la carte se joue.
- **Ne doit pas changer** : le contenu de l'infobulle et sa couleur de bord ; elle se retire quand la carte se repose ou se joue ; elle n'apparaît pas sur l'écran de mort.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T22 — Le sceau de fin de tour
- **Atteindre la situation** : un combat, au tour du joueur, du mana restant.
- **Faire** : (a) regarder le sceau ; (b) cliquer le sceau avec du mana restant ; (c) jouer une carte, puis recliquer ; (d) recliquer deux fois ; (e) pendant le tour ennemi et pendant l'animation d'une carte jouée, cliquer le sceau ; (f) dépenser tout le mana, attendre, puis cliquer une fois.
- **Attendu** : (a) un sceau rouge à vingt-quatre pointes, « FIN DE / TOUR » sur deux lignes, « Tour N » au-dessus ; (b) **le premier clic montre l'avertissement** « Mana restant. Terminer le tour ? » **au-dessus du compteur**, centré sur le sceau, sans changer le sceau ; (c) **une carte payée retire l'avertissement** ; (d) premier clic, l'avertissement ; **second clic, la fin du tour** ; (e) **estompé et désaturé, sans appui** : le clic ne fait rien ; (f) 0,6 s après le dernier mana dépensé, « Plus de mana. Terminer le tour ? » paraît seul ; **un seul clic** finit alors le tour.
- **Ne doit pas changer** : ce que fait la fin du tour (défausse de la main, phase ennemie) ; seul le disque prend le clic (T10).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T23 — L'orbe, la réserve de *Canalisation* et les avertissements
- **Atteindre la situation** : une run avec **le Mage** et son passif **Canalisation** (sélection de classe) ; un combat.
- **Faire** : (a) regarder l'orbe ; (b) jouer une carte, garder du mana ; (c) cliquer le sceau une fois ; (d) finir le tour ; (e) recommencer avec le mana au plafond de la réserve.
- **Attendu** : (a) l'orbe : un disque bleu nuit cerné de bleu, « 3/3 » au centre, les cristaux dessous ; (b) **sous l'orbe, la légende** « +N au prochain tour » en cyan (« +N au prochain tour (plafond) » au plafond) ; (c) **au-dessus du compteur**, « N Mana en réserve. Terminer le tour ? » (bord cyan), ou « Réserve pleine : N Mana. Terminer le tour ? » ; (d) le tour suivant commence avec ce mana en plus, comme en `0.6.2`.
- **Ne doit pas changer** : le calcul de la réserve et son plafond ; aucune légende sous l'orbe sans ce passif ; l'orbe ne prend aucun appui.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T24 — Les piles dans les coins, leurs comptes
- **Atteindre la situation** : une RUN DEBUG neuve à l'acte 1, avec le deck de départ de cinq cartes, le premier combat.
- **Faire** : lire les deux piles au premier tour ; jouer une carte ; finir le tour ; relire.
- **Attendu** : en bas à gauche, **la pioche** (quatre dos décalés, le compte dessus, « Pioche » dessous) ; en bas à droite, **la défausse** (« Défausse ») ; au premier tour, **la pioche à 0 et la défausse à 0 sont justes** (les cinq cartes sont en main) ; une carte jouée : **défausse à 1** ; au tour suivant, la défausse remélangée, de nouveau 0 et 0.
- **Ne doit pas changer** : les règles de pioche et de remélange ; les piles ne prennent aucun appui.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T25 — La pile au-dessus d'un ennemi et la marque de son tier
- **Atteindre la situation** : un combat à l'acte 1 ; « + Squelette » et « + Orc Furieux » ; l'Orc à son tour de Puissance (finir un tour).
- **Faire** : regarder chaque ennemi de haut en bas ; poser un statut (« +1 Gel ») sur un ennemi qui n'en a aucun.
- **Attendu** : de haut en bas, **centrés sur ses pieds** : **l'intention** (une pastille par effet, côte à côte, fond sombre, liseré de sa couleur, icône et valeur), **la marque du tier** posée sur la barre — **une gemme verte** (Slime, Gobelin), **deux violettes** (Squelette), **trois rouges** (Orc), sur leur écusson —, **la barre** rouge 176 × 26 avec « PV/PV max » en blanc (l'armure en bleu à côté, si l'ennemi en a), **la ligne des statuts**, puis **la tête**. Sans statut, la ligne est **réservée vide** : poser le Gel fait paraître l'icône **sans que la barre saute**. La Puissance de l'Orc **ne s'affiche pas** sur le plateau (l'intention la compte, la fiche l'écrit) ; la flèche violette « +2 » à son tour de Puissance.
- **Ne doit pas changer** : les valeurs, couleurs et icônes des pastilles (vague 3) ; les marques des tiers 4 et 5 ne s'atteignent pas en jeu (aucun ennemi de ces tiers).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T26 — Les statuts d'un ennemi : trois icônes, « +N », le tiroir au survol
- **Atteindre la situation** : un Slime ; « Charges », sur lui : « +1 Feu », « +1 Gel », « +1 Foudre » (trois altérations) ; « Bonus », sur lui : « +1 Métallisation », « +1 Source de Vie » (deux bonus). Puis, à part, « +1 Gel » ×3 sur un autre ennemi et « +1 Foudre » ×3 sur un troisième.
- **Faire** : regarder la ligne des statuts du Slime ; le survoler, n'importe où dans sa zone ; au doigt, le toucher ; regarder les deux autres.
- **Attendu** : **trois icônes**, chacune son émoji et sa valeur en bas à droite, **les altérations d'abord** (les trois charges, « 1/3 »), puis **« +2 »** en bas à droite ; **au survol, les deux autres** (les deux bonus) s'ouvrent **dessous, dans un petit panneau peint par-dessus tout**, même par-dessus le haut de la créature et la barre du héros ; il se referme quand la souris quitte l'ennemi ; **au doigt, pas de tiroir : le toucher ouvre la fiche**, qui les montre tous. Le gelé : « Gelé » ; la Foudre au seuil : « Chargé », **en jaune**.
- **Ne doit pas changer** : ce que valent les statuts et leur durée ; le Feu se résout à la phase de l'ennemi (ne pas finir le tour avant d'avoir regardé).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T27 — Le héros : sa barre, sa Puissance et son armure, l'ombre de l'Orc à 4 px
- **Atteindre la situation** : 1080p plein écran (T35) ; un Orc **seul**, au centre (pieds en 530, le bas de son ombre en 534) ; le héros avec de l'Armure (champ « Armure » : 12) et de la Puissance (« Bonus », « Heros », « +1 Puissance »).
- **Faire** : regarder au-dessus de la tête du héros, à la Loupe ; perdre des PV (un tour).
- **Attendu** : au-dessus de la tête du héros, **sa barre verte**, 220 × 24, « N / N PV », **sans armure à côté** ; au-dessus d'elle, **⚡ la Puissance (ambre) puis 🛡 l'armure (cyan)** ; **leur haut (y ≈ 538) ne touche pas l'ombre de l'Orc (534) : 4 px d'écart**, mince mais net ; les PV baissent avec la baisse animée du vert.
- **Ne doit pas changer** : les PV, l'armure et la Puissance du héros ; le héros n'a plus de liseré blanc ni de lueur au repos.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T28 — Les languettes du héros, « +N » au-delà de trois ; le compteur d'un passif
- **Atteindre la situation** : un combat ; « Bonus », « Heros » : les cinq boutons une fois chacun (cinq bonus) ; « Charges », « Heros » : « +1 Feu », « +1 Gel », « +1 Foudre ». Puis une run avec un passif à compteur (le Mage et **Flux de Mana**, ou le Mage et **Marque du Mage**).
- **Faire** : regarder les flancs du héros, au repos ; le survoler ; ouvrir sa fiche ; avec le passif, jouer une Compétence (Flux de Mana) ou une carte de dégâts (Marque du Mage).
- **Attendu** : **les bonus en languettes contre le flanc gauche** (36 × 46, l'émoji en haut, la valeur dessous), **les altérations contre le droit** ; **à gauche, trois languettes puis une pastille « +2 »** (B118) ; à droite, trois languettes sans « +N » ; **les languettes ne se déroulent plus au survol** ; leur détail est la fiche (T8) ; 💎 et 💖 comme aujourd'hui ; le compteur du passif paraît en languette (« Compteur » dans la fiche) — noter de quel côté.
- **Ne doit pas changer** : ce que comptent les statuts et les passifs ; la Marque du Mage pose toujours sa Vulnérabilité sur l'ennemi (icône dans sa ligne de statuts).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T29 — Le contour cyan, l'ambre et son halo, la ligne de ciblage
- **Atteindre la situation** : cinq ennemis ; en main, une attaque à cible unique, une attaque sur tous les ennemis s'il y en a une, une carte d'Armure ; une signature à cible unique (*Châtiment*, *Projectile Magique* ou *Frappe Téméraire*).
- **Faire** : (a) sélectionner l'attaque ; (b) la glisser sur un ennemi ; (c) sélectionner la carte d'Armure ; (d) armer la signature et survoler un ennemi ; (e) regarder la ligne de ciblage passer devant les ennemis, le héros et la main.
- **Attendu** : (a) **un contour cyan de 2 px sur chaque silhouette** vivante, qui suit ses formes (bras, arme, oreilles), **sans lueur pulsante**, sans rectangle ; (b) l'ennemi visé passe **en ambre**, contour et **halo** flou autour de la silhouette ; (c) **le héros** prend le contour cyan, les ennemis rien ; (d) l'ennemi sous la souris passe en ambre ; (e) la ligne de ciblage passe **sur** les ennemis, **sous** le héros et la main. Au repos, **aucun contour** ; l'ombre n'est jamais cernée.
- **Ne doit pas changer** : quels ennemis sont des cibles possibles (cartes et signatures) ; la sélection d'une carte ne désigne pas d'ennemi au simple survol (seuls le glisser et la signature armée passent en ambre).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T30 — La Foudre chargée, le gel, et l'ordre de leurs couches
- **Atteindre la situation** : un Slime avec « +1 Foudre » ×3 (chargé) ; un Gobelin avec « +1 Gel » ×3 (gelé) ; un Squelette avec les deux. Sur le héros : « +1 Foudre » ×3, puis « +1 Gel » ×5 (le seuil du héros).
- **Faire** : (a) regarder chacun au repos ; (b) sélectionner une attaque (cyan sur tous) ; (c) la glisser sur le Squelette (ambre) ; (d) ouvrir la fiche du Slime chargé ; (e) sur le héros, après le Gel, finir le tour et regarder le début du tour suivant.
- **Attendu** : (a) la Foudre chargée : **un halo jaune qui pulse autour de la silhouette** (jamais un rectangle) ; le gel : **un voile bleu glace qui monte sur la créature**, du bas vers le haut, et la couvre ; (b) le contour cyan **lisible sur le halo jaune** ; (c) **l'ambre passe par-dessus le jaune**, le contour reste lisible, le voile de gel reste **sur** la créature ; (d) idem dans la fiche, à la taille agrandie ; (e) le héros chargé : halo jaune ; gelé : au début du tour suivant, **le voile sur le héros et le givre aux coins de l'écran**. L'ordre, du dessous au dessus (B127) : halo jaune, halo ambre, contour, éclat, ombre, créature, voile de gel ; **sous les pieds, l'ombre passe par-dessus l'anneau et les halos**.
- **Ne doit pas changer** : ce que font la Foudre (+2 par point au seuil) et le Gel (l'action perdue ; −50 % de dégâts du héros pendant son tour) ; la couleur et la pulsation de la Foudre d'aujourd'hui.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T31 — Un ennemi gelé perd son tour : le voile se brise en éclats
- **Atteindre la situation** : un Slime, « +1 Gel » ×3 ; un autre ennemi non gelé.
- **Faire** : finir le tour ; regarder le Slime pendant sa phase ; puis le tour suivant.
- **Attendu** : à son tour, **le voile tient pendant les trois secousses**, puis **se brise en éclats autour de sa silhouette** (non plus dans un rectangle de fenêtre), et « Gelé » flotte au-dessus de sa pile ; il ne s'élance pas, le héros ne perd rien de lui ; au tour suivant, plus de voile, il attaque de nouveau.
- **Ne doit pas changer** : la durée de sa phase (700 ms) ; l'autre ennemi agit normalement ; les pastilles barrées pendant le gel (vague 3, T13).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T32 — Coups, sursauts, critique, Feu, sur un ennemi et sur le héros
- **Atteindre la situation** : un combat à trois ennemis dont un Orc **au centre** ; pour le critique, sur la carte du monde, onglet Heros, « Chance de critique (%) » à 100 ; pour le Feu, « +1 Feu » ×3 sur l'ennemi du milieu ; pour l'éclat, de l'Armure au héros (champ « Armure »).
- **Faire** : (a) frapper un ennemi d'une attaque ; (b) un critique sur l'Orc du centre ; (c) finir le tour : les ennemis frappent le héros (avec puis sans armure) ; (d) le Feu de l'ennemi du milieu se résout à sa phase.
- **Attendu** : (a) **le sursaut part des pieds** ; le nombre de dégâts part du milieu du corps ; la teinte du coup sur la créature seule, **l'ombre ni teintée ni cernée** ; (b) **le sursaut grandit vers le haut depuis les pieds**, les pieds restent au sol ; (c) le héros sursaute depuis ses pieds ; un coup sur son armure : **un bref éclat cyan** autour de sa silhouette (0,26 s), « −armure » au milieu du corps ; (d) l'explosion du Feu sur l'ennemi, puis **une boule de feu d'un corps à l'autre** vers chaque voisin ; les textes et icônes d'état au-dessus de la pile, jamais dans la tête.
- **Ne doit pas changer** : les dégâts, le critique, la chaîne du Feu (12 et 1 Feu aux voisins), les sons.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T33 — Soin, armure, carte de zone sans cible
- **Atteindre la situation** : en main une carte de soin, une carte d'Armure, une carte qui frappe tous les ennemis (ajoutée par l'onglet Deck sur la carte du monde au besoin) ; le Paladin et *Bouclier Sacré*.
- **Faire** : jouer chacune ; jouer *Bouclier Sacré*.
- **Attendu** : le soin : **des particules autour du corps du héros**, à sa taille ; l'armure : **un dôme centré sur son corps**, de rayon la moitié de sa hauteur ; la carte de zone vole vers **le milieu des ennemis vivants** (non plus vers le haut de l'écran) ; avant de partir, une carte jouée passe un instant au point de lancer, entre l'ennemi du centre et la tête du héros, et cache un instant la tête et la barre du héros (A32, attendu).
- **Ne doit pas changer** : les valeurs de soin et d'armure ; la durée des animations.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T34 — Les filtres d'image sur Windows et sur le web
- **Atteindre la situation** : le même combat (T29, T30) **dans l'application Windows**, puis **dans le build web (Chrome)**.
- **Faire** : sur chaque plateforme, regarder à la Loupe : le contour cyan, l'ambre et son halo, le halo jaune, le voile de gel, au repos puis dans une fiche (×2 et ×1,61) et sous la réduction de six Orcs (T3).
- **Attendu** : sur les deux plateformes, **le contour fait 2 px et suit la silhouette**, sans trou sur un trait d'un pixel, une diagonale ou une pointe ; **les halos, ambre et jaune, suivent la silhouette, jamais un rectangle** ; sous les pieds, l'ombre couvre l'anneau et les halos ; l'anneau garde 2 px dans la fiche agrandie comme sous la réduction ; aucune image ne clignote ni ne se décale.
- **Ne doit pas changer** : la fluidité du combat (noter une saccade visible, les filtres se recréant à chaque image : coût non mesuré, compte rendu §4).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T35 — Plein écran 1080p (Chrome, F11) : net
- **Atteindre la situation** : build web dans Chrome, F11, sur un écran 1920 × 1080, l'affichage de Windows à 100 % ; un combat de l'acte 1 à cinq ennemis.
- **Faire** : regarder le décor, les créatures, les ornements, le HUD ; à la Loupe.
- **Attendu** : la **forêt-arène** (une grande clairière de pins) ; les ennemis **nets, ×1** (pixels carrés), posés sur le sol, leur ombre dessous ; le héros net ; toutes les mesures des repères tiennent (pieds du centre en 530, du héros en 940) ; la main au repos sous les pieds du héros.
- **Ne doit pas changer** : le décor couvre tout l'écran, sans bande noire.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T36 — La fenêtre maximisée de 1080p, 1920 × 1009 : ×1, net
- **Atteindre la situation** : l'application Windows, qui s'ouvre maximisée sur un écran 1080p (barre des tâches visible) ; un combat à cinq ennemis, dont un Orc au centre.
- **Faire** : regarder la netteté, les pieds sur le sol peint, la main, le haut de l'arc ; ouvrir la fiche de l'Orc du centre.
- **Attendu** : **le plateau ×1, net**, le même qu'en plein écran, ses 71 px du bas en moins : **la carte du milieu de la main au repos passe devant les pieds du héros, d'environ 22 px** (main au repos à ×0,8, retouchée aux tests le 30/11 : la netteté l'emporte sur le recouvrement) ; le HUD et la main un peu plus petits (×0,934), le plateau non ; **les pieds tombent environ 36 px sous leur sol peint** (le décor rogné de 35,5 px en haut et en bas) — ils restent sur le sol libre de l'arène, ils ne flottent pas ; le haut des pastilles de l'ennemi du centre **sous le bas des icônes du haut** ; la fiche de l'Orc au centre : ×1,62.
- **Ne doit pas changer** : la fenêtre s'ouvre maximisée, comme en `0.6.2` (B86).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T37 — 1440p, et 2880 × 1800 s'il est disponible : lissé
- **Atteindre la situation** : un écran 2560 × 1440 (plein écran Chrome ou fenêtre maximisée), sinon Chrome, barre d'appareil, 2560 × 1440 ; si disponible, un écran 2880 × 1800 (rapport 2), dans Chrome puis en plein écran.
- **Faire** : un combat à cinq ennemis ; le héros, sa paire Puissance / armure, l'Orc au centre ; une fiche.
- **Attendu** : tout est **×1,333, lissé** (pas de pixels carrés : attendu) ; le plateau et le HUD **suivent ensemble** ; les ornements à la même proportion qu'en 1080p — **la Puissance du héros ne chevauche pas l'ombre de l'Orc du centre** ; 2880 × 1800 : lissé lui aussi (×1,506 dans Chrome, ×1,667 en plein écran). Un écran 4K, s'il en est un : ×2, **net**.
- **Ne doit pas changer** : la mise en page relative (rien ne se décale ni ne sort de l'écran).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T38 — Un écran bas, 1280 × 720 : la fenêtre restaurée
- **Atteindre la situation** : l'application Windows, bouton « Restaurer » (1280 × 720, zone de jeu ≈ 1264 × 681) ; ou Chrome, barre d'appareil, 1280 × 720.
- **Faire** : un combat à cinq ennemis ; la main, les médaillons, le sceau, les icônes du haut, une fiche, le détail d'un médaillon.
- **Attendu** : tout est **lissé**, à ×0,631 environ, **le plateau et le HUD ensemble** ; l'arc entier dans l'écran ; la main et le HUD lisibles ; la fiche et le détail tiennent dans l'écran. **Connu** (compte rendu §4) : sous 925 px de haut, **les cibles de 48 px des trois icônes du haut se chevauchent** — noter si un clic sur le son ouvre le deck, ou l'inverse.
- **Ne doit pas changer** : rien n'est coupé ; le passage de maximisé à restauré, et retour, replace tout sans relancer le combat.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T39 — Plus large que 16:9, et 16:10
- **Atteindre la situation** : Chrome, barre d'appareil : 2560 × 1080 (21:9), 1920 × 800, puis 1920 × 1200 et 1440 × 900 (16:10) ; ou la fenêtre Windows étirée en largeur et basse.
- **Faire** : un combat à cinq ennemis, dont des Orcs ; regarder l'arc, le décor, le héros.
- **Attendu** : **plus large que 16:9, l'arc se pose à l'échelle de l'écran, depuis le haut** (B124) : il tient entier, rien ne sort par le haut ni par les côtés ; le décor couvre par la largeur, rogné en haut et en bas ; en 21:9 (×1, net), les pieds du centre tombent environ 3 px sous leur sol peint, ceux des bords 53 au-dessus, le héros 133 au-dessus de sa place peinte (attendu : aucun décalage ne poserait l'arc entier sur ce décor agrandi) ; **en 16:10, l'arc reste dans l'écran**, la bande des ennemis bornée à sa largeur.
- **Ne doit pas changer** : le HUD reste ancré à ses bords et à ses coins.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T40 — Les trois héros neufs et leurs signatures, en combat ; la sélection de classe
- **Atteindre la situation** : trois RUN DEBUG, une par classe (Paladin, Mage, Berserker), un combat chacune ; l'écran de sélection de classe.
- **Faire** : regarder le héros au repos, ciblé (une carte sur soi), dans sa fiche ; ses deux médaillons ; la sélection de classe.
- **Attendu** : chaque héros est **son sprite neuf**, sur la grille ×1, 330 px de haut, net en 1080p, **son ombre sous les pieds**, pieds en (960, 940) ; plus de carte peinte du héros ; ses médaillons portent ses signatures (T15) ; **la sélection de classe montre toujours l'illustration de la classe**, la grande image d'aujourd'hui, pas le sprite.
- **Ne doit pas changer** : les PV, le mana, les passifs et les signatures des classes (Paladin 100 PV, Mage 60, Berserker 80, 3 de mana).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T41 — Le tutoriel : les cinq étapes et les quatre schémas
- **Atteindre la situation** : accueil, « TUTORIEL » ; le parcourir jusqu'au bout, en français.
- **Faire** : lire les étapes « Votre deck de départ », « Le Combat — Vue d'ensemble », « Les Cartes & le Mana », « Jouer des cartes & finir le tour », « Les Effets Élémentaires », « Les Intentions Ennemies » ; regarder chaque visuel ; jouer le mini-combat.
- **Attendu** : les textes de la spec §8 validés en B123 : les signatures **« en médaillons de part et d'autre de votre Héros »** ; la vue d'ensemble décrit l'arc, la pile au-dessus des têtes, la main qui se range et remonte, l'orbe, le sceau, les piles, les icônes ; la carte qui « se relève » et dont le panneau « s'ouvre à côté de votre Héros » ; « un ennemi pour les attaques, votre Héros pour les cartes qui vous visent » ; l'intention « au-dessus de leur barre de PV », la pastille au sablier « En attente... », **la fiche en une phrase** (« Touchez un ennemi, ou votre Héros, pour ouvrir sa fiche : il s'agrandit sur place… »). **Les quatre visuels** : l'illustration 1, un schéma de la scène (l'arc, le héros, la main rangée, l'orbe, le sceau, les piles) ; l'illustration 2, le mini-combat, **le héros en silhouette sur le sol** (plus de carte « HÉROS ») ; l'illustration 3, **les pastilles au-dessus d'un ennemi schématique** (plus de panneau), sa légende des paliers d'attaque gardée (« < 6 », « 6–11 », « 12–19 », « ≥ 20 ») ; **le schéma des languettes** du héros (bonus à gauche, altérations à droite).
- **Ne doit pas changer** : les autres étapes (carte du monde, rencontres, armure, fusion, XP, draft, reliques) ; le mini-combat se joue et se termine ; le tutoriel se termine normalement.
- **Résultat** : ✅ validé par le propriétaire le 30/11, la main rangée du schéma de la scène à ×0,8 comprise.

## T42 — Le tutoriel : relire les textes neufs que le propriétaire n'a pas encore lus
- **Atteindre la situation** : le tutoriel, en français puis en anglais (changer la langue dans les réglages).
- **Faire** : **relire mot pour mot**, et dire s'ils conviennent, les textes écrits à l'implémentation hors de la spec §8 :
  - **Illustration 1** (« Le Combat — Vue d'ensemble ») : « Mana », « Signatures », « Fin de Tour », « Tour 1 », « Votre main, rangée », « Votre Héros », « Pioche », « Défausse », et en haut « Les ennemis en arc, chacun avec son intention, sa marque, sa barre et ses statuts » — en anglais : « Mana », « Signatures », « End Turn », « Turn 1 », « Your hand, tucked away », « Your Hero », « Draw », « Discard », « The enemies in an arc, each with its intent, mark, bar and statuses » ; vérifier que chacune désigne bien son élément du schéma ;
  - **Le schéma des languettes** (« Les Effets Élémentaires ») : les titres « Bonus » et « Altérations » (« Buffs », « Debuffs ») ;
  - **Les trois textes réécrits par D24** : dans le mini-combat, « Cette carte doit être jouée sur vous-même ! Touchez votre Héros. » (« This card must be played on yourself! Tap your Hero. ») et « Étape 2 : glissez ou touchez '<carte d'armure>' sur votre Héros. » (« Step 2: drag or tap '<card>' onto your Hero. ») ; au-dessus de l'illustration 3, « Leur intention s'affiche au-dessus de leur barre de PV : » (« Their intent shows above their HP bar: »).
- **Attendu** : chaque texte se lit en entier, sans clé brute, sans débordement ni coupure ; le vocabulaire est celui des textes validés (« votre Héros », « au-dessus de leur barre de PV ») ; **le propriétaire note ici ceux qu'il veut reprendre** (un texte à reprendre n'est pas un ❌ du jeu : le noter dans la table des défauts, gravité « texte »).
- **Ne doit pas changer** : les textes déjà validés de la spec §8 (T41).
- **Résultat** : ✅ validé par le propriétaire le 30/11 : les textes neufs, en français et en anglais, conviennent tels quels.

## T43 — L'interface en anglais
- **Atteindre la situation** : la langue en anglais ; un combat ; la fiche du héros ; une signature jouée.
- **Faire** : lire tout ce qui est neuf à l'écran.
- **Attendu** : « Draw » et « Discard » sous les piles ; « END / TURN » dans le sceau, « Turn N » ; « Act 1 - Level: 1 » ; la barre du héros « N / N HP » (sur le plateau et dans sa fiche) ; la fiche : « PALADIN », « MAGE » ou « BERSERKER » (le nom anglais, sans article), « Lvl. 1 », « Armor N », « Might N », « DEBUFFS », « BUFFS », « SIGNATURES », « <name> · N Mana », « ready », « in 2 turns » / « in 1 turn » ; « Choose a target » sous un médaillon armé ; « Mana remaining. End your turn? », « No mana left. End your turn? », et sous *Channeling* « +N next turn », « N Mana in reserve. End your turn? ».
- **Ne doit pas changer** : aucun texte français qui reste ; aucune clé brute ; les textes des intentions (vague 3, T18).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T44 — L'éditeur de contenu : les deux emplacements d'image du héros, l'ombre de l'ennemi
- **Atteindre la situation** : accueil, colonne DEBUG, « EDITEUR DE CONTENU » (application Windows : il écrit dans le dépôt).
- **Faire** : (a) onglet **Classe**, ouvrir le Paladin, puis une classe neuve (id `essai_vague_3bis`) ; (b) onglet **Ennemi**, ouvrir le Slime, puis un ennemi neuf ; (c) tenter une classe d'id `combat` ; (d) un coup d'œil aux autres onglets.
- **Attendu** : (a) la classe a **deux emplacements d'image neufs, obligatoires** : « combatSprite » (`combat.png`) et « combatShadow » (`combat_shadow.png`), à côté de « classCard » ; une classe neuve reçoit l'image de remplacement **magenta**, qui se voit, en combat comme en ombre ; (b) l'ennemi a l'emplacement « shadowPath » (`sprite_shadow.png`), obligatoire ; aucun point d'ancrage ; (c) **refusée** : deux chemins d'image égaux ; (d) les autres onglets comme avant. **Nettoyer ensuite** : supprimer les dossiers d'essai, relancer `dart run tool/sync_assets.dart`, vérifier `git status`.
- **Ne doit pas changer** : l'onglet Ennemi écrit les intentions au format de la vague 3 ; Carte, Signature, Relique, Passif, Événement… inchangés.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T45 — Les règles de combat, les valeurs des ennemis, le cycle de l'Orc
- **Atteindre la situation** : « + Orc Furieux » seul à l'acte 1, PV du héros à 1000, Armure 0 ; puis un Slime, un Gobelin, un Squelette.
- **Faire** : finir le tour six fois face à l'Orc, en lisant l'intention et les PV perdus ; quatre fois face au Squelette ; une fois face au Slime et au Gobelin.
- **Attendu** (acte 1, niveau 1, comme en vague 3) : l'Orc **8, +2, 14, 10, +2, 16** (sa Puissance de 8 à 10 puis 12) ; le Squelette **8, 10, 8, 10** ; le Slime 4 ; le Gobelin 5 (un coup plus fort est un critique : Slime 5 %, Gobelin 10 %, Squelette 10 %, Orc 15 %) ; les PV : Slime 18, Gobelin 28, Squelette 22, Orc 50 ; l'XP et l'or : 25/10, 35/12, 50/15, 100/25.
- **Ne doit pas changer** : tout ce qui se joue — dégâts, armure, Puissance, critique, charges, vol de vie, coûts, pioche, signatures et leur évolution ; l'ordre et les délais de la phase ennemie (vague 3).
- **Résultat** : ✅ validé par le propriétaire le 30/11.

## T46 — Les écrans hors combat, la note de version, une run entière
- **Atteindre la situation** : « JOUER » (run normale, sauvegardée), classe au choix.
- **Faire** : quelques combats, une récompense, la carte du monde, une boutique, un événement, un repos, le deck, le dictionnaire des cartes ; quitter et reprendre ; ouvrir les notes de version.
- **Attendu** : les écrans hors combat sont ceux de la `0.6.2` ; la run se sauvegarde et se reprend sur la carte du monde ; **la note de version `0.6.3`**, « Le Bestiaire Entre en Scène », s'affiche en tête des notes, en français.
- **Ne doit pas changer** : la sauvegarde (rien de neuf n'est sauvegardé ; une sauvegarde d'une version antérieure n'a pas à se reprendre) ; le décor des autres écrans.
- **Résultat** : ✅ validé par le propriétaire le 30/11.

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Les règles de combat** : aucun fichier de `lib/game/controllers/` ni de `lib/game/services/` n'a changé depuis `82844357` ; dégâts reçus et infligés, armure, Puissance, critique, charges (Gel, Feu, Foudre), vol de vie, coûts, pioche, gain de Mana, soins, signatures et leur évolution, passifs.
- **Les valeurs des ennemis** : PV, dégâts de base, chance de critique, XP, or, intentions (`enemy.json` n'a gagné que `shadowPath`).
- **Le cycle de l'Orc** : attaque, Puissance +2, attaque — 8, +2, 14, 10, +2, 16 à l'acte 1 ; le Squelette 8, 10 ; le Slime et le Gobelin sans cycle.
- **La phase ennemie** : de gauche à droite, un à la fois, ses délais, l'arrêt à la mort du héros (vague 3).
- **Les textes des intentions** : libellés, phrases d'infobulle et de fiche, mot pour mot ceux de la vague 3.
- **La fiche d'un ennemi** : son contenu (B106 : il ne change pas) ; seules changent sa place, l'agrandissement sur place et la barre dans le panneau.
- **L'éditeur de contenu** : tous les onglets comme avant, hors les deux emplacements d'image du héros et l'ombre de l'ennemi (T44).
- **Le menu de debug** : ses onglets, ses boutons, ses champs ; « Faire apparaitre » jusqu'à six.
- **Les autres écrans** : accueil, sélection de classe (l'illustration de la classe), carte du monde, boutique, événement, repos, récompenses, deck, forge, dictionnaire, notes de version.
- **La sauvegarde** : aucun `schemaVersion` ne change ; jamais de sauvegarde en combat.
- **Le tutoriel hors des cinq étapes reprises et des quatre visuels.**
- **Les données** : sous `assets/data`, seuls changent les sprites et ombres des ennemis et des héros, `shadowPath` dans les quatre `enemy.json`, `combatSprite` et `combatShadow` dans les trois `class.json`, l'arène (`locations/forest/combat.png`), les marques (`tier_marks/`), le départ de `frames/`, de `tier_frames.json` et des trois `window_<n>.png`, et la note de version ; `dart run tool/sync_assets.dart --check` passe.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| 1 | T11 | La souris quitte la carte survolée : la carte reste levée, trop grande, puis disparaît sous l'écran quand la main se range. Deux animations de pose dans la même frame s'additionnaient (un effet n'entre dans `children` qu'à la frame suivante). | bloquant | `dec0dfac` — `CardComponent.animateToPose`, seul écrivain de la pose |
| 2 | T11 | La main au repos, à 50 %, trop petite sous l'écran. | réglage | `dde6be09` — la main au repos à ×0,8, l'écart à la même échelle ; la netteté du plateau garde sa marge (B105 inchangée), la carte du milieu passe devant les pieds du héros sur les fenêtres basses |
