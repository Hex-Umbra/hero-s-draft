# Vague 7 — `0.6.7` — la difficulté — tests manuels

**Branche** : `feat/v0.6.7-difficulte` · **Compte rendu** : [2026-12-08-bestiaire-vague-7-compte-rendu.md](2026-12-08-bestiaire-vague-7-compte-rendu.md) · **Fichier de lot** : [lourd — S1, S2, S3, S5, S7](../../chantiers/chantier_bestiaire/spec/vague_7_difficulte_lourd_spec.md), §4 (les risques)
**Testé le** : du 08/12 au 09/12/2026, jusqu'à `c29abad3`, dans le jeu, par le propriétaire (playtests Paladin, actes 1 à 7) — écrit sur `66a8867a`
**Résultat** : 29 ✅ · 0 ❌ · 0 non testés (T1 à T29), validés par le propriétaire le 09/12. Les chiffres de T6 à T8, T27 et des repères (budgets, places, prix de base, demi-place du Rat) décrivent le lot 1 : le lot 2 (B229 à B233) et B225 à B236 les ont remplacés, le comportement est validé en jeu

## À tester d'abord
<!-- du plus risqué au moins risqué -->

**Ce qui peut bloquer le jeu : la garde de la sélection et ses sorties** (B2, B15, S22 à S25)
1. **T1** — Pendant la sélection du champion, rien ne répond : cartes, visée, fin de tour, médaillon, fiche, infobulles ; la main revient à la fin.
2. **T2** — Une victoire par le menu de debug en pleine roulette : la sélection s'arrête, la main se range.
3. **T3** — Quitter l'écran pendant la sélection, puis ouvrir le combat suivant : il est jouable.
4. **T4** — Le glisser d'une carte est refusé au tour ennemi (un changement voulu, S23).
5. **T5** — Après une victoire, le sceau de fin de tour est inactif et la main se range (S24).

**Le moteur : un ennemi échappe-t-il au partage, un acte durcit-il, le revenu est-il juste** (risques 1, 3, 4)
6. **T6** — Les actes 1 et 2 ne durcissent pas : la paire de Rats, le Gobelin, le héros qui ne compte plus.
7. **T7** — Le nombre d'ennemis varie d'un combat à l'autre, selon l'acte.
8. **T8** — L'XP et l'or d'un combat suivent son budget ; l'élite et le boss ; le ×3 du boss « XP ».

**Le champion à l'écran**
9. **T9** — L'ouverture d'une élite de 3 à 5 ennemis : aucune marque au départ, puis la roulette qui ralentit et s'arrête sur le champion.
10. **T10** — L'échange : le champion rejoint le milieu, l'autre prend sa place ; la traversée d'un voisin, à juger.
11. **T11** — Le champion déjà tiré au milieu : pas d'échange.
12. **T12** — La croissance d'environ ×1,15 : voisins, barre, couronne, statuts, pieds, filtrage.
13. **T13** — Les valeurs : celles de l'escorte pendant la sélection, le renfort à la croissance.
14. **T14** — L'élite d'un seul entrant : pas de roulette, la couronne se pose (B224).

**Les effets, les tiers, les invoqués**
15. **T15** — Les effets qui suivent l'ennemi : Poison, Feu, Brise-armure, Armure, dégâts.
16. **T16** — Les effets qui grandissent doucement : Gel, Faiblesse, Vulnérabilité, Puissance.
17. **T17** — L'invoqué prend le m de son invocateur et ne rapporte rien ; l'ennemi du debug.
18. **T18** — Le boss et le combat normal : aucune sélection, aucune marque ; le boss est seul, jamais un Rat.
19. **T19** — Le champion mort : sa marque part avec lui, aucun autre ennemi ne la reçoit.
20. **T20** — Après l'ouverture, le champion suit l'arc ; la fiche ouverte retire sa marque, qui revient.
21. **T21** — La couronne d'un champion entre deux ennemis étroits (des Rats).

**La progression, les tiers au fil des actes**
22. **T22** — La table d'XP et la montée d'environ deux niveaux par acte.
23. **T23** — Les anciens ennemis se raréfient au fil des actes.

**Le journal, la fiche, le calibrage**
24. **T24** — L'onglet Journal : pic, pic max, usure brute, PV payés.
25. **T25** — L'onglet Journal : l'alerte des tours d'élite, la classe, la trace de la rencontre.
26. **T26** — La fiche ennemie ne dit plus « Niv. N » ; celle du héros le garde.
27. **T27** — **À juger** : les cas de calibrage connus — un Slime d'élite seul, le boss de l'acte 6, le Feu × m.
28. **T28** — La couronne 👑 sous Windows, et les émojis de statut du héros.
29. **T29** — Le tutoriel : l'XP du Gobelin vient de la règle.

---

**Ce que la vague change, en bref.** **Un combat ne lit plus le héros** : son budget ne dépend que de l'acte et du nœud ; il tire un nombre de places, un tier par place, un ennemi par tier, puis **partage le budget** entre eux. Chaque ennemi garde son caractère ; **ses PV et sa Puissance de frappe valent ceux du fichier fois m** (sa part sur son prix de base), et chaque effet suit sa famille : **les effets en PV** (dégâts, Armure, Brise-armure, Poison, Feu) **suivent m**, **les effets en tours ou en seuil** (Gel, Foudre, Puissance, durée de la Faiblesse et de la Vulnérabilité) **gagnent +k**, k étant le nombre de crans de « tier ouvert » au-dessus du tier de l'ennemi. Les anciens tiers se raréfient. **L'XP et l'or d'un combat suivent son budget** ; la table d'XP est recalculée ; la fiche ennemie ne dit plus « Niv. N ». **Le journal** mesure le pic, l'usure brute, les PV payés, et signale d'une alerte (orange) les tours d'élite et de boss hors plage. **À l'ouverture d'une élite, un champion** est tiré au hasard parmi ses entrants : la marque dorée (anneau, couronne, aura) fait une roulette, s'arrête sur lui, il échange sa place avec l'ennemi du milieu et grandit d'environ ×1,15 ; ses valeurs d'escorte sont remplacées par les siennes (×2,5 environ) à la croissance. **Pendant la sélection, le joueur ne peut pas agir.**

**Déjà essayé, et ce qui ne l'a pas été — à lire avant de commencer.** Les tâches 1 à 8 n'ont joué que des tests automatiques (2 661 au total, `dart analyze` propre) : **rien de l'écran de la partie 2 n'a été vu dans le jeu lancé** — ni le rythme, ni l'échange, ni la croissance, ni la marque dorée. Les valeurs chiffrées ci-dessous sont **calculées** sur le code (le prix de base de B205, la formule du partage de B204) et sur `assets/data/encounters.json` : à l'arrondi près (une unité), jamais vues à l'écran. Les maquettes de la vidéo de la sélection (`docs/presentations/2026-12-06_selection_champion_elite/`) donnent l'intention du rythme.

## Repères communs

- **Menu de debug.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug) ; rien n'y est sauvegardé ; sa poignée violette, marquée « DEBUG », est au bord gauche de l'écran, à mi-hauteur. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche. Il ne change pas depuis la vague 6.
- **Les onglets.** Sur la carte : « Heros » (« PV max », « Mana max », « Puissance », « Chance », « Chance de critique (%) », « Niveau (stat brute) », « XP  (seuil N) » — N est le palier **de l'acte courant** —, « Gagner un niveau (ouvre le draft) »), « Run » (« Or », **« Acte (sans regenerer la carte) »**, « Niveau de run », « Drafts en attente », « Cartes par tour », « Main max », **« Acte suivant (regenere la carte) »**), « Deck » (« Ajouter une carte » : « <nom>  (coût) », tout le catalogue), « Reliques », **« Journal »**. **En combat**, deux onglets seulement : **« Combat »** et **« Journal »**. Dans « Combat » : « Statistiques du heros » (« PV  (max N) », « Mana  (max N) », « Armure », validés par Entrée ; « Soin complet », « Mana plein ») ; « Ennemis (N) », **une ligne par ennemi dans l'ordre de l'état**, « N. <nom>  (PV/PV max) », un champ, « 0 PV », et « Passer le seuil (N PV) » pour un ennemi à phase ; « Faire apparaitre », un bouton « + <nom> (tier N) » par ennemi du jeu (23), **ajouté à droite**, six au plus ; « Tous les ennemis a 0 PV » ; « Gagner le combat » ; « Perdre le combat » ; « Sauter la phase ennemie » ; « Bonus » et « Charges ».
- **Un seul ordre fait foi pour le champion.** Les lignes de l'onglet « Combat » sont dans l'ordre de l'état, que **la sélection n'écrit jamais** : à l'ouverture d'une élite, **le champion est la ligne de rang ⌊n/2⌋ + 1** (n entrants : la 2e de 3, la 3e de 4, la 3e de 5) **avant, pendant et après** la sélection. Ce qu'on voit à l'écran pendant la roulette, lui, est l'ordre d'affichage du départ. Les PV de cette ligne sont **les vrais** (ceux du champion, après croissance), même quand la barre à l'écran montre encore ceux de l'escorte.
- **« Faire apparaitre » donne à l'ennemi TOUT le budget du nœud** (A16 : un ennemi seul prend toute la part) — non la part qu'il aurait en rencontre. Un Slime apparu à l'acte 6 est donc **bien plus fort** que celui d'une rencontre à plusieurs. Les valeurs de chaque test sont données **à ce régime**. Le budget du nœud est celui de l'acte lu sur « Run », **à l'entrée du combat** : régler « Acte (sans regenerer la carte) » **avant** d'entrer au combat. Le héros (niveau, Puissance, PV max, reliques) **n'y entre plus**.
- **Les budgets** (normal / élite ×1,5 / boss ×2) : acte 1 **28** / 42 / 56 ; 2 **61** / 91,5 / 122 ; 3 **122** / 183 / 244 ; 4 **176** / 264 / 352 ; 5 **278** / 417 / 556 ; 6 **315** / 472,5 / 630 ; 7 **370** / 555 / 740 ; 8 **425** / 637,5 / 850 ; 9 **480** / 720 / 960 ; 10 **535** / 802,5 / 1 070 ; 11 **590** ; 16 **865** ; 21 **1 140** (40 + 55 × (acte − 1) à partir de l'acte 6). Le budget du combat en cours est écrit dans l'onglet « Journal » (« budget 425.0 »).
- **Les places** : un combat tire entre ⌈max/3⌉ et max places, max = 1 + ⌊budget normal / 100⌋ — acte 1 et 2 : 1 à 1 ; 3 et 4 : 1 à 2 ; 5 : 1 à 3 ; 6 et 7 : 2 à 4 ; 8 et 9 : 2 à 5 ; 10 et 11 : 2 à 6 ; 12 : 3 à 7. **Un Rat ne tient qu'une demi-place** (un Rat tiré complète sa place d'un second Rat). Le plateau porte cinq places et six ennemis ; le surplus attend en réserve et entre quand il y a de la place. L'élite tire sur le budget **normal** de son acte.
- **La situation « élite à 3 à 5 ennemis »** (appelée **E** plus bas, servie à T1, T2, T9 à T13, T19, T20, T21). Une RUN DEBUG ; sur la carte, « Heros » : « PV max » à 999 ; « Run » : **« Acte (sans regenerer la carte) » à 8** (2 à 5 places, élite à 637,5) — 9 ou 10 conviennent aussi ; puis **aller jusqu'à un nœud d'élite** (le goulot de la carte est toujours une élite ; « Gagner le combat » à chaque nœud de combat d'avant) et l'ouvrir. Au début du combat, « Combat », « Soin complet ». **Si l'élite n'a que 1 ou 2 entrants**, la noter et en tirer une autre : « Acte suivant (regenere la carte) » donne une carte neuve, donc une élite neuve, puis « Acte » à 8 de nouveau. Chaque ouverture d'élite est un tirage : **une seule ouverture sert plusieurs tests à la fois** ; la **filmer** (capture d'écran vidéo) aide beaucoup, la sélection dure moins de six secondes.
- **Le déroulé de la sélection, au départ** (`assets/data/encounters.json`, bloc `champion.reveal`, en secondes depuis l'ouverture). Avec échange : départ 0,8 ; neuf sauts de 0,14 · 0,14 · 0,15 · 0,17 · 0,20 · 0,24 · 0,30 · 0,38 · 0,50 (arrêt à **3,02**) ; l'impulsion dure 0,58 ; échange de **3,60 à 4,60** ; croissance **4,60 à 5,30** jusqu'à ×1,15 ; la main revient à **5,80**. Sans échange (déjà au milieu) : croissance 3,60 à 4,30, main à **4,80**. Seul (un entrant) : la couronne à 0,8, croissance 1,38 à 2,08, main à **2,58**. Les neuf sauts font le tour des entrants : trois tours pour trois ennemis, presque deux pour cinq.
- **Vider la rangée** (pour composer un plateau) : faire apparaître d'abord ses ennemis, puis « 0 PV » sur ceux d'origine, un à un, et sur chaque entrant de la réserve ; si le plateau a déjà six ennemis, en retirer un avant. Ne jamais tuer le dernier ennemi (le combat est gagné). **« Gagner le combat » ne paie que les ennemis déjà tués.**
- **Survivre** : « PV » du héros à 999 ; « Armure » se règle au champ pendant le tour du héros et tient jusqu'au début de son tour suivant. Ne pas utiliser « Sauter la phase ennemie » quand le test regarde la phase ennemie.
- **Les prix de base** (B205, calculés) : Rat 8,875 · Slime 25,5 · Gobelin 40,5 · Slime de givre et Slime de braise 26,25 · Araignée venimeuse 20,5 · Voleur des cryptes 44 · Squelette 66,5 · Nécromancien novice 117,5 (son Squelette compris) · Ogre bourrin 136. **m = part / prix de base** ; PV et Puissance de frappe = arrondi(valeur du fichier × m).
- **Les valeurs d'un ennemi apparu seul à l'acte 6, combat normal** (budget 315, k = 1 pour un ennemi du tier 1) : Slime m 12,35 → **222 PV, frappe 49** · Gobelin m 7,78 → **218 PV, frappe 39**, vol d'or 5 (tel qu'écrit) · Slime de givre m 12 → **216 PV, frappe 36**, Gel 2 + 1 = **3** · Slime de braise m 12 → **216 PV, frappe 36**, Feu **12** · Araignée venimeuse m 15,37 → **246 PV, frappe 31**, Poison **15** pendant **3 tours** · Voleur des cryptes (tier 2, k = 0) m 7,16 → **143 PV, frappe 43**, Brise-armure **57**.
- **Plateformes** : l'application Windows s'ouvre maximisée ; le plein écran 1080p se teste dans Chrome, build web, F11. Smart App Control peut bloquer l'exécutable Windows : noter alors « Windows non testé » et lire le jeu dans le build web. Les émojis de statut du héros s'y affichent en carrés : voir T28.

---

## T1 — Pendant la sélection du champion, rien ne répond ; la main revient à la fin
*(B2, B15, S22, S23 ; risque « un joueur agit avant que le champion soit choisi »)*
- **Atteindre la situation** : **E**. Dès l'ouverture, avoir en main des cartes (« Cartes par tour » et « Main max » à 10, sur la carte, avant le combat) et un héros avec une signature (le médaillon, près du héros).
- **Faire** : pendant les **5,8 s** de la sélection (ou 4,8 s sans échange) : (a) amener le pointeur sur la main, puis sur chaque carte ; (b) cliquer ou toucher une carte ; (c) glisser une carte vers un ennemi, puis vers le héros ; (d) cliquer le sceau de fin de tour ; (e) cliquer le médaillon de la signature ; (f) survoler un ennemi, puis ses pastilles d'intention et ses icônes de statut ; (g) cliquer un ennemi pour ouvrir sa fiche ; (h) ouvrir le tiroir de debug, onglet « Combat » : les lignes des ennemis y sont lisibles. Puis, **la sélection finie**, refaire (a) à (g) une fois.
- **Attendu** : pendant la sélection, (a) **aucune carte ne se lève** (la main est rangée, ou au repos), (b) rien, (c) **aucune visée** (ni flèche, ni cible cyan) et la carte revient à la main, (d) rien : le tour ne finit pas, (e) rien, (f) **aucune infobulle** (pas de liseré d'une pastille), (g) **aucune fiche** ne s'ouvre ; (h) le tiroir s'ouvre, ses lignes montrent les vrais PV (voir T13). **À la fin** (0,5 s après la croissance), la main revient, et (a) à (g) répondent comme à l'ordinaire. Aucun mana, aucune carte dépensés pendant la garde.
- **Ne doit pas changer** : la main, la visée, la fiche et les infobulles d'un combat normal et d'une élite **après** la sélection ; le menu de pause (le jeu s'y arrête, puis reprend).
- **Résultat** : ✅

## T2 — Une victoire par le menu de debug en pleine roulette : la sélection s'arrête, la main se range
*(S22, S26 ; la sortie unique de la séquence)*
- **Atteindre la situation** : **E**, deux fois de suite (deux élites).
- **Faire** : (a) ouvrir le tiroir de debug dès l'ouverture du combat (onglet « Combat »), puis appuyer sur **« Gagner le combat »** pendant la roulette (vers 1 à 3 s). (b) Sur la seconde élite, même chose avec **« Tous les ennemis a 0 PV »** pendant la roulette. (c) Sur une troisième, **« Perdre le combat »** pendant la roulette.
- **Attendu** : (a) la sélection **s'arrête** : plus de saut de marque, aucun échange ni croissance qui se joue sur un plateau vide ; la bannière de victoire paraît, la main **se range** ; on passe aux récompenses. (b) idem : le combat est gagné, la bannière ; (c) l'écran de défaite. **Jamais** : un jeu figé, une marque qui reste, un écran de récompenses sans main, un combat suivant bloqué (T3).
- **Ne doit pas changer** : « Gagner le combat » et « Tous les ennemis a 0 PV » hors sélection.
- **Résultat** : ✅

## T3 — Quitter l'écran pendant la sélection, puis ouvrir le combat suivant : il est jouable
*(S22, S25 ; la garde peut rester levée jusqu'à l'ouverture suivante, qui la baisse)*
- **Atteindre la situation** : **E**.
- **Faire** : pendant la roulette, ouvrir la pause (bouton de pause du HUD) et **retourner au menu principal** (le bouton de retour de la fenêtre de pause). Lancer une RUN DEBUG neuve, aller à un **combat normal** (le premier nœud), puis à un **second** ; tester la main, une carte jouée, la fin de tour, la fiche d'un ennemi. Puis, une autre fois : quitter pendant la **croissance** (vers 5 s) et refaire de même.
- **Attendu** : le combat normal s'ouvre, **la main répond** dès le premier tour (cartes qui se lèvent, visée, fin de tour, fiche) ; aucune garde restée levée ; le second combat aussi. Pas d'erreur dans la console du build.
- **Ne doit pas changer** : l'abandon d'une run depuis la pause d'un combat ordinaire.
- **Résultat** : ✅

## T4 — Le glisser d'une carte est refusé au tour ennemi
*(S23 — **un changement voulu**, au cahier et à la note de version)*
- **Atteindre la situation** : une RUN DEBUG, un combat normal ; « Cartes par tour » et « Main max » à 10 ; PV du héros à 999 ; faire apparaître cinq ennemis (« + … », dans l'onglet « Combat ») pour que la phase ennemie dure.
- **Faire** : finir le tour ; **pendant la phase ennemie** (bannière « tour ennemi », les ennemis qui agissent l'un après l'autre) : (a) amener le pointeur sur la main ; (b) saisir une carte et la glisser vers un ennemi, relâcher ; (c) toucher une carte (mode toucher) ; (d) cliquer le sceau de fin de tour. Au tour du héros suivant, glisser une carte : elle se joue.
- **Attendu** : pendant la phase ennemie, (a) aucune carte ne se lève, (b) **le glisser est refusé** : la carte ne se détache pas, ou revient à la main sans rien jouer, aucun mana dépensé, (c) pas de focus, (d) rien. **Au tour du héros**, tout répond comme avant.
- **Ne doit pas changer** : le jeu d'une carte au tour du héros ; le glisser, la visée, le survol d'un tour du héros.
- **Résultat** : ✅

## T5 — Après une victoire, le sceau de fin de tour est inactif et la main se range
*(S24)*
- **Atteindre la situation** : une RUN DEBUG, un combat normal ; « Cartes par tour » à 10 ; un ennemi seul affaibli (son champ de PV à 1).
- **Faire** : (a) jouer une carte de dégâts sur lui : victoire. Regarder la main au moment de la bannière, puis cliquer le sceau de fin de tour plusieurs fois. (b) Même chose avec « Gagner le combat ». (c) Même chose avec un combat où la victoire tombe **au tour ennemi** (la riposte d'un Slime de braise tue l'ennemi : si la situation est difficile, noter « (c) non testé »).
- **Attendu** : (a) la bannière de victoire paraît, **la main se range** ; **le sceau ne fait rien** (avant la vague, il relançait la victoire : récompenses ouvertes deux fois, XP et or doublés). Un seul écran de récompenses ; XP et or payés **une fois**. (b) idem.
- **Ne doit pas changer** : la bannière, les récompenses, l'XP et l'or d'une victoire ordinaire ; la mort du héros.
- **Résultat** : ✅

## T6 — Les actes 1 et 2 ne durcissent pas : la paire de Rats, le Gobelin, le héros qui ne compte plus
*(A2, A4, A11, risque 3 ; B199, B201)*
- **Atteindre la situation** : (a) une RUN DEBUG neuve, l'acte 1 ; entrer dans **trois ou quatre combats normaux** tels qu'ils sont tirés, sans rien faire apparaître. (b) Puis, sur la carte, « Heros » : « Niveau (stat brute) » à 15, « Puissance » à 40, « PV max » à 500, « Reliques » : deux reliques ajoutées ; entrer dans un nouveau combat normal de l'acte 1. (c) « Run » : « Acte » à 2, un combat normal.
- **Faire** : lire PV (barre), frappe (pastille) et fiche de chaque ennemi ; noter la composition. Dans le combat de (b), « + Gobelin (tier 1) », puis « 0 PV » sur l'ennemi d'origine, et relire.
- **Attendu** : (a) **un seul ennemi, ou une paire de Rats** — jamais plus à l'acte 1. Le budget (onglet « Journal ») dit « 28.0 ». Valeurs à 1 près : **Gobelin 19 PV, frappe 3** (m 0,69) · **Slime 20 PV, frappe 4** (m 1,10) · **chaque Rat de la paire : 13 PV, frappe 5** (m 1,58 : « une paire de Rats vaut ×1,58 ») ; le Gobelin vole toujours 5 or. La menace d'un combat est celle d'avant, non plus forte. (b) **les mêmes valeurs qu'en (a)** : le niveau, la Puissance, les PV max et les reliques du héros n'y changent rien ; le Gobelin de debug : **19 PV, frappe 3**. Un Rat apparu seul au debug : 25 PV, frappe 9 (il prend tout le budget). (c) acte 2, budget **61.0** : un seul ennemi ou une paire de Rats ; Gobelin 42 PV, frappe 8 ; chaque Rat de la paire 27 ou 28 PV, frappe 10 (m 3,44 : 30,5 de part chacun). **Aux actes 1 à 4, jamais un ennemi du tier 2 ou 3.**
- **Ne doit pas changer** : les ennemis d'un acte 1 jouent leurs intentions telles qu'écrites (Gobelin : coup puis vol d'or) ; le sprite, la taille, la pile d'ornements.
- **Résultat** : ✅

## T7 — Le nombre d'ennemis varie d'un combat à l'autre, selon l'acte
*(A5, B202)*
- **Atteindre la situation** : une RUN DEBUG, le premier nœud de combat de chaque cas : (a) acte 3 (« Run » : « Acte » à 3), (b) acte 6, (c) acte 8, (d) acte 10, (e) acte 12 ; par cas **quatre combats**, en « Gagner le combat » (récompenses passées) entre deux ; PV du héros à 999.
- **Faire** : à chaque ouverture, **compter les ennemis** et noter le budget (onglet « Journal », « budget … »).
- **Attendu** : le nombre **varie** d'un combat à l'autre pour un même acte. En places (un Rat = une demi-place) : (a) 1 à 2 ; (b) 2 à 4 ; (c) 2 à 5 ; (d) 2 à 6 ; (e) 3 à 7 (au-delà de cinq places ou six ennemis, **le surplus attend en réserve** : la ligne « Ennemis (N) » du debug n'en compte que ce qui est sur le plateau, et les suivants entrent quand une place se libère). Budgets lus : 122.0 · 315.0 · 425.0 · 535.0 · 645.0. **Jamais deux Chefs de meute** (Rat alpha) en même temps sur le plateau.
- **Ne doit pas changer** : l'empreinte d'un invocateur (le Nécromancien réserve la place de son Squelette) ; le tirage d'une intention à l'ouverture.
- **Résultat** : ✅

## T8 — L'XP et l'or d'un combat suivent son budget ; l'élite et le boss ; le ×3 du boss « XP »
*(A23, A25, A26, B211, B220 ; risque 4)*
- **Atteindre la situation** : une RUN DEBUG neuve, l'acte 1 ; noter l'XP et l'or de départ. Des combats **laissés se jouer jusqu'au bout** (pas de « Gagner le combat », qui ne paie que les ennemis tués).
- **Faire** : (a) gagner un combat normal en tuant tous ses ennemis (une carte, ou « 0 PV » sur chacun) ; lire la bannière « ⚔️ VICTOIRE ! +N Or et +M XP gagnés » ; (b) gagner une **élite** de l'acte 1 ; (c) gagner le **boss** de l'acte 1 (une récompense de boss « XP » doublée si elle est choisie sur la carte : noter laquelle) ; (d) au combat normal de l'acte 6 (« Acte » à 6 avant), la même mesure.
- **Attendu** : la somme de ce que paie chaque ennemi tué = **budget × 1 XP**, **budget × 0,26 or**, arrondis par ennemi. (a) acte 1 : **+28 XP** ; **+7 Or** (ennemi seul : 28 × 0,26 = 7,28) ou **+8 Or** (paire de Rats : 14 XP et 4 Or chacun). (b) élite, acte 1 : **+42 XP** ; **+11 Or** (10,92). (c) boss, acte 1 : **+56 XP** ; **+15 Or** (14,56) ; **×3 sur l'XP et l'or si le nœud porte la récompense « XP » doublée** (168 XP). (d) acte 6 : **+315 XP**, **+82 Or** (81,9), somme d'arrondis à 1 ou 2 près. Un ennemi qu'on n'a pas tué ne paie rien. Un invoqué ne paie rien (T17). **Ni le niveau du héros ni sa Puissance n'entrent** dans ces nombres.
- **Ne doit pas changer** : la carte, la relique, la bannière, l'écran de récompenses ; le gain d'une relique à l'élite ; la bannière à la mort du héros.
- **Résultat** : ✅

## T9 — L'ouverture d'une élite de 3 à 5 ennemis : aucune marque au départ, puis la roulette qui ralentit et s'arrête sur le champion
*(B12, B13, B16, B18 ; la tâche à risque de la partie 2)*
- **Atteindre la situation** : **E**, avec **3 à 5 entrants**. Lire dans le tiroir (onglet « Combat ») la liste des ennemis dès l'ouverture : n lignes ; **le champion est la ligne de rang ⌊n/2⌋ + 1**.
- **Faire** : regarder (filmer) l'ouverture, **sans toucher** : (a) la première seconde ; (b) la roulette ; (c) l'arrêt ; (d) recommencer sur **trois ouvertures** et noter à chaque fois la place où la marque s'arrête et le nombre d'ennemis.
- **Attendu** : (a) **aucune marque, aucune couronne, aucune aura** sur aucun ennemi jusqu'à 0,8 s ; le plateau est posé, les ennemis visibles. (b) **la marque entière** — l'anneau d'or (cerclé d'un liseré sombre) autour de la barre de PV, la couronne 👑 à gauche de la barre et l'aura dorée au sol sous les pieds — **saute d'un ennemi à l'autre, de gauche à droite, et recommence à gauche** : trois tours pour trois ennemis, presque deux pour cinq ; **les sauts ralentissent** (de 0,14 s à 0,50 s) ; un seul ennemi est marqué à la fois. (c) la marque **s'arrête** (à 3,02 s) sur un ennemi : **une impulsion** (la couronne gonfle, l'aura s'éclaire) qui retombe en 0,58 s ; la marque ne se déplace plus. (d) **la place d'arrêt change d'une ouverture à l'autre** : sur trois ouvertures, pas toujours la même place ; elle peut tomber à gauche, au milieu ou à droite.
- **Ne doit pas changer** : l'arc, la pile d'ornements au-dessus de chaque ennemi (barre, pastilles, statuts) pendant la roulette ; les intentions annoncées (tirées avant, B171).
- **Résultat** : ✅

## T10 — L'échange : le champion rejoint le milieu, l'autre prend sa place ; la traversée d'un voisin, à juger
*(B4, B11, B12)*
- **Atteindre la situation** : **E**, ouverture avec **n ≥ 3** entrants, la marque qui s'arrête **hors du milieu**. Pour juger la traversée : une ouverture à **4 ou 5 ennemis** où **la marque s'arrête à un bord** (le premier ou le dernier) — à guetter sur plusieurs ouvertures.
- **Faire** : après l'arrêt de la marque (3,02 s), regarder de 3,6 s à 4,6 s : qui bouge, par où. À l'issue, relever l'ordre des ennemis à l'écran et le comparer aux lignes de l'onglet « Combat ».
- **Attendu** : après 0,58 s d'arrêt, **le champion glisse vers le milieu de l'arc et l'ennemi du milieu glisse vers la place du champion** (en 1,0 s, doucement) ; **les autres ne bougent pas** (au regard du réalignement de l'arc). À la fin, **le champion est au milieu** (3e de 5, 3e de 4, 2e de 3) et occupe la place de **la ligne ⌊n/2⌋ + 1** du tiroir ; **l'ennemi qui était au milieu est à la place où la marque s'est arrêtée**. **À juger (le propriétaire)** : quand le champion part d'un bord avec 4 ou 5 ennemis, **il traverse un voisin en ligne droite** — se croisent-ils proprement (ordre de dessin, ombres, ornements), ou est-ce désagréable ? Un champion qui disparaît derrière un voisin, qui le chevauche mal ou qui saute d'un coup est à noter.
- **Ne doit pas changer** : les voisins d'une explosion de Feu se lisent dans l'ordre de l'état (B11) : après l'échange, le Feu d'un ennemi brûle ses voisins **à l'écran**, ceux que l'on voit (à tester en « +1 Feu » sur un ennemi voisin du champion, « Charges », puis finir le tour).
- **Résultat** : ✅

## T11 — Le champion déjà tiré au milieu : pas d'échange
*(B12 ; 1 chance sur n)*
- **Atteindre la situation** : **E** ; recommencer les ouvertures d'élite (3 entrants : une fois sur trois ; 5 : une fois sur cinq) jusqu'à ce que **la marque s'arrête sur l'ennemi du milieu**. Si ce cas n'est pas vu en six ouvertures, noter « non vu ».
- **Faire** : regarder après l'arrêt.
- **Attendu** : la marque s'arrête sur l'ennemi du milieu ; **aucun ennemi ne bouge** (pas d'échange) ; 0,58 s plus tard, la croissance commence (de 3,6 s à 4,3 s) ; la main revient à **4,8 s**, soit **un seul pas de moins qu'avec échange** (1 s plus tôt).
- **Ne doit pas changer** : la roulette, l'impulsion, la croissance.
- **Résultat** : ✅

## T12 — La croissance d'environ ×1,15 : voisins, barre, couronne, statuts, pieds, filtrage
*(B17, B10 ; le sprite grandi, non entier)*
- **Atteindre la situation** : **E** ; une ouverture complète, **les voisins du champion de taille voisine** si possible. Après la sélection, ouvrir la loupe si le jeu en propose une, sinon le plein écran 1080p (Chrome, F11).
- **Faire** : regarder la croissance (4,6 s à 5,3 s), puis le plateau posé : (a) **les voisins** ; (b) **la barre, la couronne et la ligne de statuts** du champion ; (c) **les pieds** et l'ombre ; (d) **l'aura** ; (e) le sprite de près ; (f) survoler le champion et sa fiche (clic), puis refermer ; (g) lui poser un statut (« Bonus », « +1 Puissance ») pour voir la ligne de statuts.
- **Attendu** : (a) **les voisins s'écartent** : la créature grandie prend plus de place, l'arc se recale ; pas de recouvrement, pas de saut brutal. (b) **la barre de PV, la couronne et les statuts gardent leur taille à l'écran** (ils ne grossissent pas ×1,15) et se recalent **sur le haut de la créature grandie** : ni écart au-dessus de la tête, ni recouvrement du sprite. (c) **les pieds restent sur l'arc**, l'ombre sous les pieds ; l'aura **grandit avec lui**. (d) la couronne reste lisible, l'impulsion terminée. (e) **À juger (le propriétaire)** : le pixel art à ×1,15 (non entier) — **le filtrage** : le trait reste-t-il net, ou flou et crénelé, par rapport aux voisins à ×1 ? (f) le contour de survol et celui de la cible suivent la forme grandie ; la fiche s'ouvre à la taille d'une fiche ordinaire. (g) la ligne de statuts se pose sur le champion comme sur tout autre.
- **Ne doit pas changer** : les ennemis non champions gardent leur taille, leur place relative et leur filtrage ; **le champion garde ×1,15 jusqu'à sa mort** (il ne rétrécit pas).
- **Résultat** : ✅

## T13 — Les valeurs : celles de l'escorte pendant la sélection, le renfort à la croissance
*(B14, B222 ; les pastilles sont lues par `effectiveEffect` sur la vue d'escorte)*
- **Atteindre la situation** : **E** ; avant l'ouverture, impossible de lire : **filmer** l'ouverture, et ouvrir le tiroir « Combat » pendant la sélection pour lire **les vrais PV** du champion (ligne ⌊n/2⌋ + 1).
- **Faire** : (a) pendant la roulette et l'échange, **noter la barre de PV (« N/N ») et la valeur de la pastille d'intention** du champion à l'écran ; (b) à la croissance (vers 4,6 s à 5,3 s), les relire ; (c) lire, dans le tiroir, la ligne du champion ; (d) comparer à un ennemi **du même type** de l'escorte si la composition en a un, ou au calcul : ennemi d'escorte du même tier = champion / 2,5.
- **Attendu** : (a) **jusqu'à la croissance, la barre et les pastilles du champion sont celles d'un ennemi d'escorte du même tier** (m / 2,5). (b) **à la croissance, elles passent aux vraies valeurs**, environ **2,5 fois plus** : PV max × 2,5 (à l'arrondi), pastille de frappe × 2,5 ; **le renfort se prend d'un coup à la croissance** (pas avant l'échange). (c) le tiroir donne **les vrais PV, tout du long** — même pendant la roulette : c'est la preuve que l'état est posé avant la sélection (B222 : « l'état porte le vrai, l'écran montre l'escorte »). Les statuts du champion (aucun au départ) et les statuts posés ensuite sont les siens.
- **Ne doit pas changer** : les pastilles des autres ennemis ; **les intentions annoncées**, tirées avant : celle du champion ne change pas à la croissance (la valeur seule change).
- **Résultat** : ✅

## T14 — L'élite d'un seul entrant : pas de roulette, la couronne se pose
*(B7, B224, B16 ; « avec une réserve » : à saisir)*
- **Atteindre la situation** : une RUN DEBUG neuve, **l'acte 1** : « Acte » à 1 ; aller à une élite (une place : **un seul ennemi, ou deux Rats**). Si l'élite a deux Rats (une fois sur neuf environ), la noter : c'est une élite de deux entrants, hors de ce test. Autres chances de la trouver : « Acte » à 2 (même une place). **Avec une réserve** : un entrant avec des ennemis qui attendent, c'est rare (deux Chefs de meute : le second ne tient pas tant que le premier vit) ; **à saisir si l'occasion se présente** sur les élites de T9, sinon « (b) non vu ».
- **Faire** : (a) regarder l'ouverture ; (b) si une élite à un entrant **et une réserve** se présente, la même chose.
- **Attendu** : (a) **aucune roulette** : le plateau s'ouvre sans marque, puis **à 0,8 s la couronne se pose** (anneau, couronne, aura) sur l'ennemi **avec une impulsion**, sans saut ; **aucun échange** (il est déjà au milieu) ; croissance de 1,38 s à 2,08 s ; **la main revient à 2,58 s** — bien avant les 5,8 s d'une élite à plusieurs. Ses PV et sa frappe : tout le budget de l'élite, soit (acte 1, élite 42) un Slime de **30 PV, frappe 7** (m 1,65) ; la barre dit d'abord celles de l'escorte (m / 2,5). (b) idem : la couronne se pose **sur l'entrant**, non sur un ennemi de la réserve ; la réserve entre ensuite comme d'habitude, sans marque.
- **Ne doit pas changer** : la garde (T1) joue aussi pendant ces 2,58 s ; l'XP de l'élite (T8).
- **Résultat** : ✅

## T15 — Les effets qui suivent l'ennemi : Poison, Feu, Brise-armure, Armure, dégâts
*(A17, A20, A22, B210, B219 ; risque 2 : une famille oubliée ne se voit qu'à m ≠ 1)*
- **Atteindre la situation** : une RUN DEBUG ; « Run » : « Acte » à 6 ; un combat normal (budget 315) ; Vider la rangée avec, **un par un**, « + Araignée venimeuse », « + Slime de braise », « + Voleur des cryptes (tier 2) » ; PV du héros à 999 ; **« Armure » du héros à 100** pendant le tour du héros.
- **Faire** : lire les pastilles et les fiches ; finir le tour ; lire les statuts du héros et ses PV, sur deux tours.
- **Attendu** (à 1 près, valeurs du repère à l'acte 6) : **Araignée** 246 PV, frappe **31**, pastilles « Attaque … : 31 » et Poison **15** (3 tours : **la durée reste 3**) — le Poison blesse le héros de 15 au début de ses tours, trois tours ; **Slime de braise** 216 PV, frappe **36**, Feu **12** (la riposte, quand on le frappe, pose elle aussi **12**) ; **Voleur** 143 PV, **Brise-armure 57** (l'Armure de 100 tombe à 43, aucun PV perdu) puis frappe 43 ; l'Armure qu'un ennemi se donne (la Défense du Chevalier déchu, « +12 » × m) suit aussi sa part. Le vol de vie (un %), le vol d'or (5), les coups multiples et la **perforation** (Chevalier déchu) restent **tels qu'écrits**.
- **Ne doit pas changer** : l'ordre des effets d'une intention ; le Brise-armure ne touche pas aux PV ; le Poison du héros suit les règles de statut ; la perforation (Chevalier : « −33 » rouge, aucun bleu).
- **Résultat** : ✅

## T16 — Les effets qui grandissent doucement : Gel, Faiblesse, Vulnérabilité, Puissance
*(A17, A19, B203, B210 ; k = tiers ouverts au-dessus du sien)*
- **Atteindre la situation** : une RUN DEBUG ; un combat normal où l'on fait apparaître un seul ennemi à la fois (Vider la rangée). Quatre combats : **(a)** « Acte » à **5** (budget 278 : k = 0) puis **6** (315 : k = 1) avec « + Slime de givre » ; **(b)** « Acte » à **10** (535, tier 2 : k = 0) puis **11** (590, tier 2 : k = 1) avec « + Squelette (tier 2) » ; **(c)** « Acte » à **11** (590 : tier 3, k = 0) puis **16** (865 : tier 3, k = 1) avec « + Orc Furieux (tier 3) » ; **(d)** un nœud d'**élite** : « Acte » à 5 (élite 417 ≥ 315 : k = 1 au tier 1) avec « + Slime de givre ».
- **Faire** : lire la pastille du Gel (ou de la Faiblesse, ou du Buff) et la fiche ; finir le tour et lire le statut posé sur le héros (valeur, durée).
- **Attendu** : (a) **Gel 2 à l'acte 5, Gel 3 à l'acte 6** (+1 : le premier +1 au tier 1 arrive au combat normal de l'acte 6) ; la frappe, elle, passe de 32 (278 / 26,25 = 10,6) à 36 (× m). La riposte du Slime de givre pose Gel 1 + k. (b) **Faiblesse 1 pendant 1 tour à l'acte 10, pendant 2 tours à l'acte 11** (la valeur reste 1, la durée gagne k) ; (c) **Buff Puissance : +2 à l'acte 11, +3 à l'acte 16** ; (d) **Gel 3** dès l'acte 5, à l'élite (k = 1 : élite à 417). La **Vulnérabilité** (durée), la **Foudre** (valeur) suivent la même règle (à lire sur un Slime d'orage). **La durée du Poison ne grandit pas** (T15).
- **Ne doit pas changer** : un ennemi du tier le plus ouvert garde k = 0 ; les actes 1 à 5 en combat normal : k = 0 partout.
- **Résultat** : ✅

## T17 — L'invoqué prend le m de son invocateur et ne rapporte rien ; l'ennemi du debug
*(A16, A23, B175, B178 ; risque 1)*
- **Atteindre la situation** : une RUN DEBUG ; « Run » : « Acte » à 11 (budget 590) ; un combat normal ; Vider la rangée avec « + Nécromancien novice (tier 3) » (seul) ; PV du héros à 999.
- **Faire** : lire le Nécromancien (PV, pastille « Invocation »), finir le tour, lire le Squelette entré (PV, pastilles, fiche, ses « TRAITS » : « 🔗 Invoqué »). Tuer le Nécromancien et le Squelette (« 0 PV ») ; « Gagner le combat » ; lire la bannière.
- **Attendu** : le Nécromancien, **seul, prend tout le budget** : m = 590 / 117,5 = 5,02 : **131 PV, frappe (Trait d'ombre) 35**. **Son Squelette, invoqué, prend le même m** : **110 PV**, frappe **40** puis **50** ; la Faiblesse : valeur 1, durée 1 (k = 0 au tier 3). **L'invoqué ne rapporte ni XP ni or** ; la bannière ne compte que le Nécromancien : **+590 XP** et **+153 Or** (590 × 0,26 = 153,4) — la part du Nécromancien **comprend** le Squelette (son prix, B175). **Au debug**, chaque ennemi apparu prend la part d'un ennemi seul au budget du nœud, jamais le niveau du héros.
- **Ne doit pas changer** : la règle « Invoque s'il n'a pas de Squelette ; sinon, Trait d'ombre » ; la meute de l'alpha ; la victoire attend le dernier invoqué.
- **Résultat** : ✅

## T18 — Le boss et le combat normal : aucune sélection, aucune marque ; le boss est seul, jamais un Rat
*(B9, A14, B218 ; B208)*
- **Atteindre la situation** : (a) **un combat normal** à l'acte 8 (« Acte » à 8) ; (b) **le boss** : aller au nœud de boss de la carte (l'acte 1 : une dizaine de nœuds, « Gagner le combat » à chacun) ; puis un boss d'un acte plus haut (« Acte » à 6 avant) ; refaire (b) **trois fois** si le temps le permet.
- **Faire** : regarder l'ouverture ; noter le nombre d'ennemis, la marque, le moment où la main revient ; lire le budget (« Journal »).
- **Attendu** : (a) **aucune sélection** : aucune marque ni couronne ni aura sur personne à aucun moment, **la main revient tout de suite** (pas de garde). (b) **un seul ennemi** : jamais deux, **aucune marque**, **aucune sélection**, la main tout de suite ; budget **56.0** à l'acte 1, **630.0** à l'acte 6 ; **jamais un Rat** (le boss ne tire que des ennemis d'une place ou plus : Gobelin, Slime, … ; au tier 2 ou 3 selon la courbe). Le boss paie **2 fois** (T8).
- **Ne doit pas changer** : la récompense de boss, le tier du boss à l'acte 1 (tier 1 seul).
- **Résultat** : ✅

## T19 — Le champion mort : sa marque part avec lui, aucun autre ennemi ne la reçoit
*(B8)*
- **Atteindre la situation** : **E**, la sélection finie ; repérer le champion (ligne ⌊n/2⌋ + 1 du tiroir, ou la marque dorée).
- **Faire** : tuer le champion (« 0 PV » sur sa ligne) ; regarder sa mort et les ennemis restants ; finir le tour et regarder le plateau ; puis tuer un autre ennemi.
- **Attendu** : à sa mort, **l'anneau, la couronne et l'aura disparaissent avec lui** (ils ne restent pas sur le cadavre) ; **aucun autre ennemi n'est marqué**, ni à l'instant, ni après, ni quand la réserve entre (**pas de nouveau champion**) ; la tuerie d'un autre ennemi ne change rien. Le combat continue normalement.
- **Ne doit pas changer** : la mort d'un ennemi ordinaire ; les récompenses de sa part (T8).
- **Résultat** : ✅

## T20 — Après l'ouverture, le champion suit l'arc ; la fiche ouverte retire sa marque, qui revient
*(B19, S17)*
- **Atteindre la situation** : **E** à 4 ou 5 ennemis, la sélection finie.
- **Faire** : (a) tuer un ennemi **à gauche** du champion (« 0 PV ») ; regarder la place du champion ; (b) faire apparaître un ennemi (« + … ») ; (c) ouvrir la fiche du champion (clic), regarder sa pile et son aura, la refermer.
- **Attendu** : (a) **l'arc se recale** : le champion se déplace avec les autres comme n'importe quel ennemi ; **il n'est au milieu qu'à l'ouverture** (B19 : aucune règle ne le replace). (b) idem. (c) **fiche ouverte, la marque se retire** avec les ornements (anneau, couronne ; l'aura aussi), **puis revient** à la fermeture, sans impulsion.
- **Ne doit pas changer** : l'ordre de l'état (les voisins du Feu se lisent à l'écran, T10) ; la fiche d'un ennemi ordinaire.
- **Résultat** : ✅

## T21 — La couronne d'un champion entre deux ennemis étroits (des Rats)
*(B5, B18 ; la couronne est à 22 px de la barre, hors de la pile)*
- **Atteindre la situation** : une élite dont **le champion a un Rat de chaque côté**, ou est lui-même un Rat voisin d'un Rat (le Rat ne tient qu'une demi-place : les voisins sont serrés). Pas d'accès direct : **à saisir**. À l'acte 1 : élite de deux Rats (une fois sur neuf) ; aux actes 8 à 10 : des Rats parmi les entrants. Plusieurs élites ; sinon noter « non vu ».
- **Faire** : à l'arrêt de la roulette (impulsion), puis une fois la croissance finie, regarder la couronne du champion et la barre, les pastilles et les statuts de ses voisins ; ouvrir la fiche d'un voisin.
- **Attendu** : **la couronne ne recouvre ni la barre, ni les statuts, ni les pastilles de son voisin** — ni au repos, ni gonflée par l'impulsion (×1,4). Elle peut chevaucher un coin de sprite : à noter si elle gêne la lecture.
- **Ne doit pas changer** : la pile d'ornements d'un Rat sans couronne.
- **Résultat** : ✅

## T22 — La table d'XP et la montée d'environ deux niveaux par acte
*(A27, B211 ; risque 4)*
- **Atteindre la situation** : une RUN DEBUG ; sur la carte, « Heros », lire « XP  (seuil N) » après chaque réglage de « Run » : « Acte ».
- **Faire** : (a) lire N aux actes **1, 2, 3, 4, 5, 6, 10, 15, 16, 21** ; (b) jouer **un acte entier** (combats normaux, élites, boss) en notant le niveau du héros au début et à la fin.
- **Attendu** : (a) **115, 250, 500, 725, 1 140, 1 295, 2 195, 3 325, puis 3 551 (acte 16) et 4 680 (acte 21)** (l'acte 16 : 3 325 × 865 / 810) ; la table se prolonge **au lieu de répéter la dernière**. (b) l'acte 1 donne environ 244 XP (8,7 budgets de 28), soit **environ deux niveaux** (1,5 à 3 selon les élites et le boss tirés) ; aux actes suivants, de même.
- **Ne doit pas changer** : le gain de niveau (draft, mana, PV), « Gagner un niveau (ouvre le draft) ».
- **Résultat** : ✅

## T23 — Les anciens ennemis se raréfient au fil des actes
*(A6, A7, B203, B216)*
- **Atteindre la situation** : une RUN DEBUG ; compter les ennemis vus par tier (le nom suffit : tier 1 — Rat, Gobelin, Slime ×4, Araignée venimeuse, Corbeau charognard, Kobold éclaireur ; tier 2 — Golem d'argile, Harpie, Loup des ombres, Rat alpha, Squelette, Voleur des cryptes, Zombie enragé ; tier 3 — les sept de la vague 6). Sur **vingt combats normaux** à l'acte 21 (« Acte » à 21, budget 1 140 : 4 à 12 places, **plusieurs ennemis en réserve** : lire les entrants, puis « Gagner le combat »), et sur dix à l'acte 6, dix à l'acte 10.
- **Faire** : noter pour chaque ennemi sa place et son tier.
- **Attendu** : **les tiers s'ouvrent en fondu** : aucun ennemi du tier 2 aux actes 1 à 4 ; le tier 2 **à environ un tiers** à l'acte 6 (poids 0,5 contre 1) ; le tier 3 **quasi absent à l'acte 9 (poids 0,03), à poids 0,27 à l'acte 10** (environ 12 % des tirages), plein à partir de l'acte 11. À l'**acte 21**, le tier 1 pèse 0,28, le tier 2 0,48, le tier 3 0,81 : environ **18 % du tier 1, 30 % du tier 2, 52 % du tier 3** — **à ± 10 points**, sur vingt combats. Le tier 1 reste présent (plancher à 0,25), jamais disparu. **Aucun ennemi des tiers 4 et 5** (il n'y en a pas encore).
- **Ne doit pas changer** : le choix d'un ennemi à l'intérieur de son tier (uniforme) ; le plafond d'un invocateur.
- **Résultat** : ✅

## T24 — L'onglet Journal : pic, pic max, usure brute, PV payés
*(A28, A29, B212, B213 ; risque 5)*
- **Atteindre la situation** : une RUN DEBUG neuve ; sur la carte : « Heros », « PV max » à 200 ; « Deck », « Ajouter une carte » : **Sang versé**  (0 mana, **4 PV** payés, 8 dégâts) ; « Run » : « Acte » à 6, « Cartes par tour » et « Main max » à 10. Entrer **le premier nœud de combat**. Dans « Combat » : PV à **200**, « + Slime », « + Gobelin (tier 1) », « 0 PV » sur chaque ennemi d'origine (les deux apparus, 222 PV et 218 PV, restent) ; **Armure à 30**.
- **Faire** : (a) jouer *Sang versé* sur le Slime (4 PV payés : PV 196) ; (b) finir le tour, regarder les coups reçus (**−49 et −39**, l'Armure absorbe 30 : −19 bleu au bouclier et −39 PV, ou dans l'ordre des ennemis) ; (c) « Gagner le combat », passer les récompenses, **retour sur la carte** (le journal ne compte le combat qu'à la fin du nœud) ; (d) « Run », « Acte suivant (regenere la carte) » ; (e) onglet « Journal » : lire le tableau de **l'acte 6**. **Option** : refaire un second combat normal de l'acte 6 avec « Tous les ennemis a 0 PV » au premier tour, avant le « Acte suivant ».
- **Attendu** : le pic est **le plus gros total, sur une phase ennemie, des dégâts bruts (avant l'Armure) divisé par les PV max** : (49 + 39) / 200 = **44 %** ; **« Pic normal » 44 %, « Pic max normal » 44 %** ; cible 10–25 %, **pastille rouge**. **L'usure brute** : les PV perdus sous les coups, après l'Armure : 88 − 30 = 58 PV, soit **29 %** (« Usure brute normal » ; cible 5–15 %, rouge), sans les 4 PV payés. **« PV payés (cartes) » : 2 %** (4 / 200), sans cible. « Usure nette » : sans cible, proche de 31 % (la valeur d'avant la vague, pour information). **Avec l'option** : « Pic normal » = la moyenne des pics (≈ 22 %), « **Pic max normal** » = le tour isolé qui tue (44 %) ; « Usure brute normal » ≈ 15 %. **Si un coup critique est tombé** (« −N » ambre, ×1,5), les nombres montent : recalculer avec le total vu.
- **Ne doit pas changer** : « Tours mourir / tuer », « Durée normal » (au tour 1, hors cible : rouge), « Ennemis inactifs », « Absorbé par l'Armure », « Puissance / cible » ; l'économie (or, cartes, deck, proposées).
- **Résultat** : ✅

## T25 — L'onglet Journal : l'alerte des tours d'élite, la classe, la trace de la rencontre
*(A30, A31, A34, B209, B214, B221 ; une cellule `alert` n'est jamais « hors cible »)*
- **Atteindre la situation** : une RUN DEBUG neuve, un héros de classe connue (Paladin) ; « Run » : « Acte » à **3** ; aller à une **élite** ; « Gagner le combat » **au premier tour** ; passer les récompenses ; retour carte ; « Acte suivant (regenere la carte) ». (b) Dans une run neuve, à l'acte 1 : une élite jouée **normalement**, plus de 6 tours (ne pas la tuer vite), puis « Acte suivant ». (c) Le fichier `run_journal/run_<date>_<héros>.jsonl` à la racine du dépôt (build Windows ; le build web écrit dans la console du navigateur, `[journal] …`).
- **Faire** : lire « Durée élite » et « Durée boss » dans l'onglet « Journal » ; lire en haut la ligne de la classe ; (c) ouvrir la ligne « encounter » de l'élite.
- **Attendu** : en haut : **« Classe : paladin »** (l'identifiant de la classe). **« Durée élite » : 1,0** (acte 3, cible **3,0–6,0**) avec **l'icône d'avertissement orange**, **non un cercle rouge** ; à l'**acte 1**, seule la borne haute (« < 6,0 ») juge : 1 tour n'alerte pas, **plus de 6 tours alerte** (orange). « Durée boss » de même (5,0–8,0). **Aux actes 1 et 2**, seules les bornes du « trop dur » jugent : « Usure brute », « Pic », « Durée » à borne haute seule, « Tours mourir / tuer » à borne basse seule (2) ; « Ennemis inactifs » **sans cible** ; « Absorbé par l'Armure » et « Puissance / cible » **gardent leur cible d'origine**. (c) l'événement `encounter` porte **le budget, les places tirées, le tier de chaque ennemi, m et k, le champion** ; la console de debug écrit aussi `budget … · places …` puis une ligne par ennemi (`champion`, `part`, `m`, `k`).
- **Ne doit pas changer** : une cellule sans `alert` (usure, pic) jugée comme avant (vert, orange, rouge) ; l'onglet Journal d'une run normale (« JOURNAL » sur la poignée, rien de plus que le point de l'acte).
- **Résultat** : ✅

## T26 — La fiche ennemie ne dit plus « Niv. N » ; celle du héros le garde
*(A37)*
- **Atteindre la situation** : une RUN DEBUG, un combat normal de l'acte 1 ; « Niveau (stat brute) » à 5 avant d'y entrer.
- **Faire** : ouvrir la fiche d'un ennemi, puis celle du héros.
- **Attendu** : **la fiche ennemie ne porte aucune ligne « Niv. N »** (ni « Niv. 1 » ni autre) : le haut de la fiche dit le nom, le tier, et le reste ; la fiche du héros dit sa classe puis **« Niv. 5 »** (« Lvl. 5 » en anglais).
- **Ne doit pas changer** : le reste de la fiche ennemie (PV, Puissance, intention, traits, règle) ; le panneau de statistiques de la carte (« Niv. N »).
- **Résultat** : ✅

## T27 — À juger : les cas de calibrage connus — un Slime d'élite seul, le boss de l'acte 6, le Feu × m
*(B215 : les valeurs sont des valeurs de départ, que le propriétaire calibre en jeu ; **ce ne sont pas des défauts attendus**)*
- **Atteindre la situation** : (a) « Run » : « Acte » à 7 ; une élite ; Vider la rangée avec « + Slime » seul (budget d'élite 555) ; PV du héros à 999. (b) Un **boss de l'acte 6** (« Acte » à 6 avant d'y entrer) ; ou, pour une valeur sûre, « + Slime » seul à ce nœud de boss (budget 630). (c) un combat normal à l'acte 6, « + Slime de braise » seul ; finir le tour.
- **Faire** : (a) lire les PV et la pastille du Slime ; (b) lire les valeurs du boss tiré, comparer sa frappe au maximum du héros (120 PV, par exemple) ; (c) laisser le Feu se poser sur le héros et regarder la tranche qui explose, puis le « −N » reçu au début de son tour.
- **Attendu — à juger par le propriétaire** : (a) **Slime d'élite seul à l'acte 7 : environ 392 PV et frappe 87** — un ennemi seul prend tout le budget : trop dur, ou une élite qui mord ? (b) **le boss seul de l'acte 6 frappe au-dessus de 80** (environ 68 % d'un héros de 120 PV, au-dessus du pic de B212 : 25 à 50 %) — acceptable pour un boss, ou trop ? À l'acte 6, un Slime boss frappe 99, un Gobelin 78. (c) **le Feu × m franchit une tranche de 3** : le Feu 12 d'un Slime de braise à l'acte 6 donne 4 tranches de 3 ; chaque tranche inflige 12 et explose (« jusqu'à ×2 au-dessus de l'échelle linéaire », A35) — le « −N » du début du tour est-il juste, ou trop lourd ? **Noter chaque ressenti, sans y voir un défaut.**
- **Ne doit pas changer** : la récompense du boss « XP » garde son ×3 (T8) sur un budget ×2.
- **Résultat** : ✅

## T28 — La couronne 👑 sous Windows, et les émojis de statut du héros
*(B18 ; l'émoji vient de la police du système)*
- **Atteindre la situation** : **l'application Windows** (non le build web) ; **E**. Puis, dans un combat, poser sur le héros quelques bonus (« Bonus (languette de gauche) », « Heros » : « +1 Puissance », « +1 Métallisation » …).
- **Faire** : regarder la couronne de la marque (à la roulette, à l'arrêt, au repos), de près ; regarder la languette de gauche et les statuts du héros ; refaire dans Chrome (build web) pour comparer.
- **Attendu** : **sous Windows, la couronne est l'émoji 👑 de la police du système** (couleur, lisible, 26 px, gonflée à l'arrêt), non un carré vide ; les émojis de statut du héros (languette) s'affichent. **Dans le build web, les émojis de statut du héros s'affichent en carrés** (c'est connu) : **à vérifier sous Windows** qu'ils y sont corrects. La couronne dans le build web : noter si elle s'affiche.
- **Ne doit pas changer** : les icônes de phase 💢 et 👁️ (vague 6) ; les icônes des pastilles.
- **Résultat** : ✅

## T29 — Le tutoriel : l'XP du Gobelin vient de la règle
*(A24 ; le tutoriel ne recopie plus l'XP)*
- **Atteindre la situation** : l'accueil, le tutoriel, jusqu'à l'étape de l'XP (le Gobelin de démonstration).
- **Faire** : lire le libellé du bouton de l'XP du Gobelin, jouer l'étape.
- **Attendu** : **« 28 XP »** (la règle : un Gobelin seul au combat normal de l'acte 1 prend tout le budget, 28 × 1) ; l'avant-vague disait 35. La barre d'XP du tutoriel se remplit de 28 / son seuil. Aucune erreur.
- **Ne doit pas changer** : les autres étapes du tutoriel, leurs textes, le déroulé.
- **Résultat** : ✅

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Le combat normal à m = 1** : les intentions, l'ordre de la phase ennemie (de gauche à droite), ses délais, le tirage en fin de phase, l'arrêt à la mort du héros ; un ennemi entré pendant la phase n'y agit pas.
- **Les intentions annoncées** : tirées avant la sélection ; une intention annoncée ne change pas quand l'ennemi change de valeurs (B171) ; **la croissance du champion ne change que ses valeurs**.
- **L'invocation et la meute** : la meute de l'alpha et sa règle (« Invoque tant qu'il a moins de deux rats ; sinon, Morsure N »), sa Puissance de meute **fixe**, hors des familles ; la règle du Nécromancien.
- **Le chemin des dégâts reçus par le héros** : un coup ordinaire entame l'Armure puis les PV ; *Ferveur* nourrie par tout coup que l'Armure encaisse ; le Brise-armure du Voleur ; la rune *Perforant* ; l'Attaque perçante du Chevalier.
- **Le chemin des cartes du héros** : rien de ce que fait une carte, une signature, une relique ou un passif ne change ; le héros ne change jamais de sprite.
- **Les phases et les sprites d'ennemis** : l'Ogre et la Gargouille changent de phase sous 50 % de leurs PV (encoche, cri, icône) ; « Passer le seuil (N PV) » du debug ; les 23 ennemis et leurs sprites, leurs ombres, leurs tailles ; ni sprite, ni PV de fichier modifiés.
- **La mise en scène hors élite** : l'arc, l'appui au masque, les ornements, la fiche agrandie sur place, la main ; la marque de tier ; les textes flottants.
- **Le héros** : sa barre, sa fiche, les coups reçus ; « Niv. N » sur sa fiche (T26).
- **Les récompenses hors XP et or** : une carte en combat, une ou deux en élite, aucune au boss ; la relique d'élite ; l'écran de récompenses.
- **Le menu de debug** : absent d'une run normale (la poignée dit « JOURNAL ») ; ses boutons d'avant ; **aucun bouton neuf** dans cette vague ; ses boutons ne marquent aucun champion.
- **Le chargement et l'éditeur de contenu** : le jeu démarre sans faute (aucun `xp` ni `gold` dans les fichiers d'ennemis) ; l'éditeur ouvre un ennemi sans les champs `xp` et `gold`.
- **Les autres écrans** : accueil, sélection du héros, carte du monde, boutique, événement, repos, deck, forge, dictionnaire.
- **La sauvegarde** : aucune sauvegarde en combat ; la reprise d'une run sur la carte.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| 1 | hors cahier | La ligne d'une rune de statut annonçait le chiffre de la rune, le moteur posait davantage (Puissance de statut) | moyenne | `8463d2f7`, puis B236 (`f1102ff6`) : la rune ne reçoit plus la Puissance |
| 2 | hors cahier | Une musique déclarée mais absente du manifeste se jouait sur le web | mineure | `4e9b33f3` |
