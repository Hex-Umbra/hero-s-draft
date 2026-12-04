# Vague 5 — `0.6.5` — le tier 2 — tests manuels

**Branche** : `feat/v0.6.5-bestiaire-tier-2` · **Compte rendu** : [2026-12-04-bestiaire-vague-5-compte-rendu.md](2026-12-04-bestiaire-vague-5-compte-rendu.md) · **Spec** : [tier 2](../specs/2026-12-03-p05-bestiaire-tier-2-design.md), §9
**Testé le** : 04/12/2026, sur la branche (le jeu livré en `b9750cf4`, corrigé le 04/12 en `46a06eea` — B184, défaut 1 —, la note de version en `94e30405` ; les suivants sont des documents), par le propriétaire
**Résultat** : 12 ✅ · 0 ❌ · 0 non testé (T1 à T12) — un défaut trouvé (T3), corrigé par B184 et rejoué avec T12

**Ce que la vague change, en bref.** **Sept ennemis au tier 2, à partir de l'acte 6** : le Rat alpha, le Squelette repris et redessiné, le Zombie enragé, le Loup des ombres, le Voleur des cryptes, le Golem d'argile, la Harpie. Une attaque peut porter **plusieurs coups** (le Loup, « 3×2 » à l'acte 1), résolus un à un, lus d'**un seul texte agrégé** et du critique du dernier coup (B183). Un ennemi peut **briser l'armure** du héros sans toucher ses PV (le Voleur). **Faiblesse et Vulnérable** se posent sur le héros (le Squelette, la Harpie). Un statut **vieillit à la fin du tour de son porteur** (B167) : une Faiblesse posée par une carte dure le nombre d'actions qu'elle annonce, et *Ferveur* gagne un tour ; l'armure d'un ennemi **retombe à 0 au début de sa phase, sans bruit** (B168, A13). L'alpha **invoque** des Rats à ses côtés, deux au plus ; un invoqué ne rapporte rien et ne déclenche aucun effet « à chaque ennemi abattu » ; le trait **Meute** 🐾 donne de la Puissance tant que le lien vit. Une intention peut se **tirer au hasard** (le Loup) ou **sous condition** (l'alpha) : la fiche dit la règle. À l'écran : quatre pastilles neuves (« 3×2 », Brise-armure, Invocation, Faiblesse et Vulnérable en complément), 🐾 en tête des statuts, « 🔗 Invoqué » dans la fiche, la ligne de la règle sous la phrase de l'intention.

**Les numéros d'origine.** `M1` à `M10` sont les tests manuels de la spec (§9.2) ; M5 et M7 viennent en tête, comme le plan de la partie 2 le demande (Task 5, Step 6). Deux tests portent les points que le compte rendu (§0) réserve aux yeux du propriétaire : *Ferveur* qui gagne un tour (O2, dans T9) et le Squelette dont l'XP et l'or restent hors de la règle (A34, T10).

**Déjà essayé, et ce qui ne l'a pas été — à lire avant de commencer.** **Rien n'a été essayé dans le jeu lancé** pour cette vague : la vérification finale de la partie 2 (Task 5) n'a rejoué que des contrôles automatiques. Les sept sprites ont été relus dans l'arc par `creature_arc.py`, sur leurs sources, en images fixes (`build/arc_vague5/{a,b}_{forest,dungeon,graveyard,gros_plans}.png`) : le Squelette au centre laisse 139 pixels sous la barre du haut, le moins de tous. **Toutes les valeurs ci-dessous sont déduites des fichiers et du code, aucune n'a été vue à l'écran.**

**Repères communs.**
- **Menu de debug.** Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug), rien n'y est sauvegardé ; sa poignée violette, marquée « DEBUG », est au bord gauche de l'écran, à mi-hauteur. **Tout appui dans le tiroir ferme une fiche ouverte** : préparer la situation, puis ouvrir la fiche.
- **Aller à l'acte 6** (le tier 2 s'ouvre à l'acte 6, spec §9.1). Sur la carte, onglet « Run », **« Acte suivant (regenere la carte) » cinq fois** depuis l'acte 1 — la notification dit « Acte 6 — carte regeneree » —, puis entrer dans un **nœud de combat normal** (pas une élite, pas un boss : un rat invoqué prend l'échelle du combat, A16). À défaut, le champ « Acte (sans regenerer la carte) » à 6 mène à la même échelle.
- **Sur la carte**, quatre onglets : « Heros », « Run » (« Or », « Acte (sans regenerer la carte) », « Niveau de run », « Drafts en attente », **« Cartes par tour »**, « Main max », « Acte suivant (regenere la carte) »), « Deck » (« Piocher 1 », « Defausser la main », **« Ajouter une carte »** : « <nom> (coût) », tout le catalogue, cartes des lots comprises), « Reliques » (**« Ajouter une relique »**). Pour avoir toutes ses cartes en main à chaque tour : « Cartes par tour » et « Main max » à 10.
- **En combat, un seul onglet, « Combat »** : « Statistiques du heros » (« PV (max N) », « Mana (max N) », « Armure », validés par Entrée ; « Soin complet », « Mana plein ») ; « Ennemis (N) », une ligne par ennemi, « N. <nom> (PV/PV max) », un champ, un bouton « 0 PV » ; **« Faire apparaitre »**, un bouton par ennemi du jeu, **dix-sept**, triés par tier puis par nom — les neuf du tier 1 (« + Araignée venimeuse (tier 1) » … « + Slime de givre (tier 1) »), puis **« + Golem d'argile (tier 2) », « + Harpie (tier 2) », « + Loup des ombres (tier 2) », « + Rat alpha (tier 2) », « + Squelette (tier 2) », « + Voleur des cryptes (tier 2) », « + Zombie enragé (tier 2) »**, puis « + Orc Furieux (tier 3) » — aux PV et à la Puissance d'un combat normal de l'acte et du niveau courants, **ajouté à droite**, jusqu'à six ennemis (les boutons se grisent à six) ; les boutons « Trait 0 % · normal · 100 % », une ligne par ennemi dont un trait porte une chance (ni l'alpha ni ses rats n'en ont) ; « Tous les ennemis a 0 PV », « Gagner le combat », « Perdre le combat », « Sauter la phase ennemie » ; « Bonus (languette de gauche) », pour « Heros » et chaque ennemi : « +1 Puissance », « +1 Éveil de Puissance », « +1 Source de Mana », « +1 Métallisation », « +1 Source de Vie », et « Retirer les bonus » ; « Charges », pour « Heros » et chaque ennemi : « +1 Feu », « +1 Gel », « +1 Foudre », et « Retirer les charges ». **Aucun bouton neuf** dans cette vague.
- **Vider la rangée.** Un combat normal de l'acte 6 ouvre sur six places d'ennemis tirés, tiers 1 et 2, une réserve parfois. Pour composer sa rangée : faire apparaître d'abord ses ennemis, puis « 0 PV » sur ceux d'origine, un à un, et sur chaque entrant de la réserve ; si le plateau a déjà six ennemis, en retirer un avant. Ne jamais tuer le dernier ennemi (le combat est gagné). Chaque ennemi d'origine tué entre dans la récompense ; **« Gagner le combat » ne paie que les ennemis déjà tués** (les vivants ne comptent pas) : c'est la façon de lire une récompense seule (T5, T10).
- **Survivre** : « PV » du héros à 999 ; « Armure » se règle au champ, pendant le tour du héros, et tient jusqu'au début de son tour suivant. **Ne pas utiliser « Sauter la phase ennemie »** dans T2 et T9 : il saute la retombée de l'armure ennemie et le vieillissement de fin de tour du héros (spec §7.2).
- **Les valeurs à l'acte 6, niveau 1** (la fiche dit « Niv. 1 » ; à un niveau plus haut, +4 % de dégâts et +6 % de PV par niveau). Une pastille d'attaque prend son icône au palier de son total : sous 6, ⚡ orange `bolt` « Attaque Rapide » ; de 6 à 11, l'éclair rose `flash_on` « Attaque » ; de 12 à 19, la flamme rouge `whatshot` « Attaque Lourde ». L'Armure, le Brise-armure et les statuts posés gardent la valeur écrite à tout acte (B181). Critique ×1,5 arrondi ; 10 %, 20 % pour le Loup, 5 % pour le Rat et le Kobold.

| Ennemi | PV | Puissance (fiche) | Intentions à l'acte 6, dans l'ordre (libellé de l'infobulle, pastilles) | À l'acte 1 (la spec) | XP · or |
|:---|:---:|:---:|:---|:---|:---:|
| Rat alpha | 46 | 10, +1 par rat vivant | sous condition : « Invocation : +1 » tant qu'il a moins de deux rats ; sinon *Morsure* : « Attaque : 10 » seul, « Attaque : 11 » avec un rat, « Attaque Lourde : 12 » avec deux | Morsure 6, 7, 8 | 75 · 20 |
| Rat invoqué | 15 | 5, +1 tant que l'alpha vit | « Attaque : 6 » (alpha vivant), « Attaque Rapide : 5 » (orphelin) | 4, 3 | 0 · 0 |
| Squelette | 42 | 13 | « Attaque Lourde : 13 » + Faiblesse « 1 » (1 tour) ; « Attaque Lourde : 16 » | 8 + 1 ; 10 | 50 · 15 |
| Zombie enragé | 50 | 8 | « Attaque : 8 » + Poison « 2 » (3 tours) ; « Attaque : 11 » + Poison « 1 » (3 tours) | 5 + 2 ; 7 + 1 | 50 · 15 |
| Loup des ombres | 34 | 10 | tirage : « Attaque : 5×2 » (2 chances sur 3) ou « Attaque Lourde : 15 » (1 sur 3) | 3×2 ; 9 | 45 · 14 |
| Voleur des cryptes | 38 | 10 | « Brise-armure : 8 » ; « Attaque : 10 » | 8 ; 6 | 50 · 15 |
| Golem d'argile | 57 | 19 | « Défense : +10 » ; « Attaque Lourde : 19 » | +10 ; 12 | 60 · 17 |
| Harpie | 38 | 10 | « Attaque : 10 » + Vulnérable « 1 » (2 tours) ; « Attaque Lourde : 12 » | 6 + 1 ; 7 | 50 · 15 |
| *Rat (libre), aide* | 15 | 5 | « Attaque Rapide : 5 » | 3 | 10 · 7 |
| *Kobold éclaireur, aide* | 27 | 6 | « Attaque : 6 » (esquive 20 % : « Trait 0 % » pour la couper) | 4 | 30 · 11 |

- **Les pastilles neuves** : Brise-armure `remove_moderator`, orangé `#FF6E40`, valeur nue « 8 » ; Invocation `group_add`, violet `#E040FB`, « +1 » ; Faiblesse en complément `trending_down_rounded`, violet `purpleAccent` (`#E040FB`), « 1 » ; Vulnérable en complément `gps_fixed_rounded`, orangé `deepOrangeAccent` (`#FF6E40`), « 1 » ; le Poison, `science_rounded` vert, « 2 ». Un coup multiple : « 5×2 », l'icône et la couleur du palier du total.
- **Les textes flottants** : armure perdue « −N » bleu (`#3B82F6`) au bouclier, avec le son et l'animation d'armure touchée ; armure gagnée « +N » bleu clair au haut de la pile ; PV perdus « −N » rouge (`#F87171`), en critique **ambre (`#F59E0B`)**, texte du critique (halo orangé), secousse forte et son du critique ; le Poison en vert.
- **Les sprites** (canevas, en pixels d'art) : Rat alpha 162 × 196, Squelette **183 × 316** (166 × 286 avant), Zombie 188 × 286, Loup 103 × 256, Voleur 217 × 286, Golem 200 × 286, Harpie 184 × 226 ; chacun son ombre. Le Squelette est désormais **le plus haut** des ennemis (le Kobold fait 227 × 286).
- **Plateformes** : l'application Windows s'ouvre maximisée ; le plein écran 1080p se teste dans Chrome, build web, F11. Smart App Control peut bloquer l'exécutable Windows : noter alors « Windows non testé ».

## À tester d'abord
<!-- du plus risqué au moins risqué -->
**Ce que la spec laisse au test manuel — à voir en premier**
1. **T1** — Le Loup : une ruée, un texte agrégé, l'armure puis les PV, le critique du seul dernier coup (M5, B183).
2. **T2** — Le Golem : son Armure tient le tour du héros, puis retombe sans bruit à sa phase, branche différée comprise (M7, B168, A13, B183).

**L'invocation et la meute — la tâche à risque**
3. **T3** — L'alpha seul, puis ses deux rats, à droite puis à gauche ; la morsure à pleine meute (M2, B182).
4. **T4** — Un rat tué : l'alpha réinvoque du côté vide ; rien pour *Frénésie*, l'*Essence*, le *Croc* (M3, B178).
5. **T5** — L'alpha tué : ses rats restent, orphelins ; la récompense paie l'alpha seul (M4).

**Le choix d'intention**
6. **T6** — La règle de la fiche du Loup et ses tirages ; « 6×2 » passe en Attaque Lourde (M5 suite, B180, A5).

**Le perce-armure et les statuts**
7. **T7** — Le Voleur : « −8 » bleu, PV intacts, l'ennemi suivant frappe un héros découvert (M6).
8. **T8** — Le Squelette, la Harpie, le Zombie : Faiblesse, Vulnérable, Poison sur le héros (M8).
9. **T9** — *Ferveur* gagne un tour ; une carte de Faiblesse affaiblit autant d'actions qu'elle annonce — **à montrer au propriétaire** (M9, O2, B167).
10. **T10** — Le Squelette garde 50 XP et 15 or, hors de la règle de B130 — **à montrer au propriétaire** (A34).

**Ce que le joueur lit**
11. **T11** — Le violet de la Faiblesse à côté de la flèche de la Puissance ; l'orangé du Brise-armure à côté du Vulnérable (M10).

**Les sprites**
12. **T12** — Les sept dans l'arc, à leur taille, sur la forêt ; le Squelette sous son dessin neuf (M1).

---

## T1 — Le Loup : une ruée, un texte agrégé, l'armure puis les PV, le critique du seul dernier coup
*(M5, B183, P4)*
- **Atteindre la situation** : l'acte 6, un combat normal ; « Faire apparaitre » « + Loup des ombres (tier 2) » jusqu'à six Loups (Vider la rangée) ; PV du héros à 999, Armure 0. Un Loup annonce « 5×2 » deux fois sur trois : seuls ceux-là comptent ici.
- **Faire** : (a) finir le tour plusieurs fois, Armure 0, en regardant au-dessus du héros pendant chaque morsure double ; (b) puis « Armure » à 6, finir le tour ; (c) puis « Charges », « Heros : +1 Foudre », Armure 0, finir le tour ; (d) si le héros est un Paladin avec *Ferveur*, Armure 20, finir le tour, regarder sa languette de gauche.
- **Attendu** : la pastille **⚡ rose `flash_on` « 5×2 »**, libellé « Attaque : 5×2 », phrase « À son tour, Loup des ombres attaquera le héros 2 fois, pour 5 dégâts par coup. ». À l'action : **une seule ruée** et un seul son d'attaque, puis **un seul texte de PV** sur le héros pour les deux coups. (a) Armure 0 : **« −10 » rouge** sans critique ; **« −13 » rouge, sans rien du critique, quand seul le premier coup l'est** (8 + 5) ; **« −13 » ambre, en critique** (texte, secousse forte, son du critique) **quand le dernier l'est** (5 + 8) ; « −16 » ambre quand les deux le sont. C'est le point de B183 : **le critique se lit sur le dernier coup seul** ; un « −13 » rouge n'est pas un défaut. Avec six Loups, un critique du dernier coup vient environ une fois sur cinq. (b) Armure 6 : **« −6 » bleu au bouclier** (l'armure perdue sur les deux coups : 5, puis 1), avec le son et l'animation d'armure touchée, **puis « −4 »** de PV — deux textes, pas quatre. (c) Foudre 1 : **deux « +1 » jaunes** au haut de la pile du héros, un par coup, décalés (la Foudre sort coup par coup), et « −12 » de PV. (d) Armure 20 : les deux coups encaissés, « −10 » bleu ; **deux** déclenchements de *Ferveur* (+2 Puissance chacun avec la Maîtrise 1 du Paladin) : *Ferveur* part à chaque coup que l'armure encaisse (A3).
- **Ne doit pas changer** : le Croc, coup unique, « Attaque Lourde : 15 » (flamme rouge), un texte, comme tout coup d'aujourd'hui ; un coup multiple d'une carte du héros sur un ennemi, lu de même.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T2 — Le Golem : son Armure tient le tour du héros, puis retombe sans bruit à sa phase, branche différée comprise
*(M7, B168, A12, A13, B183)*
- **Atteindre la situation** : l'acte 6, un combat normal ; « + Golem d'argile (tier 2) », puis « + Rat (tier 1) », **à sa droite** (son voisin : Vider la rangée pour qu'il n'y ait qu'eux deux, dans cet ordre) ; PV du héros à 999. Le Golem annonce d'abord « Défense : +10 » (bouclier bleu « +10 », « À son tour, Golem d'argile gagnera 10 d'Armure. »), puis « Attaque Lourde : 19 », et ainsi de suite.
- **Faire** : (a) finir le tour : le Golem se cuirasse ; (b) à votre tour, ouvrir sa fiche, puis le frapper d'une carte qui n'entame pas toute son armure (*Attaque Rapide*, 3 dégâts plus la Puissance du héros, ajoutée au deck sur la carte) ; (c) finir le tour, **les yeux sur le Golem au tout début de la phase ennemie**, puis écouter ; (d) au cycle suivant (il se cuirasse de nouveau à (a)), à votre tour, armure en place, « Charges », « 2. Rat : +1 Feu » **×3** ; finir le tour, les yeux sur le Golem ; (e) « Retirer les charges ».
- **Attendu** : (a) « +10 » bleu clair au-dessus du Golem, le son du gain, le voile d'armure sur sa barre ; (b) la fiche dit « Armure 10 » ; le coup fait **« −N » bleu** au bouclier du Golem (N, les dégâts de la carte), le son et l'animation d'armure touchée, PV intacts, la fiche dit « Armure 10 − N » — **son armure tient pendant le tour du héros** ; (c) au début de la phase, l'armure restante retombe à 0 **sans rien** : **ni « −(10 − N) » bleu, ni son d'armure, ni animation**, le voile disparaît, la fiche dit « Armure 0 » ; puis le Golem frappe « 19 » ; (d) **la branche différée** : au début de la phase, l'armure du Golem retombe d'abord (A12), puis le Feu du Rat explose (le Rat perd 12) ; la boule de feu va au Golem, **qui attend son arrivée pour se mettre à jour** ; à l'impact, **« −12 » rouge, les 12 entiers sur ses PV** (57 → 45 s'il était intact), 1 Feu posé, **et aucun « −10 » bleu**, aucun son d'armure — l'armure, déjà tombée, n'a rien absorbé. Un « −10 » bleu au moment de l'impact serait le défaut que ce test cherche.
- **Ne doit pas changer** : la retombée de l'armure du héros au début de son tour, muette comme avant ; un coup du héros sur l'armure du Golem pendant son tour, lu « −N » bleu ; le gain « +10 », visible. **À noter si cela se voit** (déduit du code, non vu) : un gain d'armure d'un ennemi au tout début de sa phase (« +1 Métallisation » sur le Golem cuirassé) se fond dans la retombée, et son « +N » ne paraît pas.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T3 — L'alpha seul, puis ses deux rats, à droite puis à gauche ; la morsure à pleine meute
*(M2, B172, B173, B176, B177, B182)*
- **Atteindre la situation** : l'acte 6, un combat normal ; « + Rat alpha (tier 2) » et un ennemi d'origine à sa gauche, qu'on garde (ou un « + Rat (tier 1) » libre avant l'alpha) ; PV du héros à 999. Un combat normal de l'acte 6 peut aussi tirer un alpha de lui-même.
- **Faire** : lire l'alpha (pastille, statuts, infobulle, fiche) ; finir le tour ; relire l'alpha et lire le rat entré ; finir le tour ; relire ; finir le tour.
- **Attendu** :
  - **Seul** : pastille **`group_add` violette « +1 »**, libellé « Invocation : +1 », phrase « À son tour, Rat alpha invoquera un Rat à ses côtés (il en a 0 sur 2). » ; **🐾 « +0 » vert en tête de sa ligne de statuts** ; la fiche : « Puissance 10 » ; sous « INTENTION », « Invoquera un Rat à ses côtés (il en a 0 sur 2). », puis la ligne de la règle **« Invoque tant qu'il a moins de deux rats ; sinon, Morsure 10. »** ; sous « TRAITS », « 🐾 Meute +0 » et, dessous, « +1 Puissance par invoqué vivant (0 sur 2). Ses invoqués gagnent +1 Puissance tant qu'il vit. ». Aucune ligne « Trait 0 % · normal · 100 % » pour lui dans le menu.
  - **Première phase** : l'alpha s'anime comme un bonus (ni ruée, ni son d'attaque) ; **un Rat paraît à sa droite**, par le chemin des entrants, les voisins glissant sur l'arc ; **il n'agit pas** dans cette phase ; il annonce **« Attaque : 6 »** (5, plus 1 de meute ; « 4 » à l'acte 1). L'alpha passe à 🐾 « +1 », le rat à 🐾 « +1 » ; l'alpha annonce de nouveau l'invocation, « (il en a 1 sur 2) », et sa règle dit « sinon, Morsure 11 ». La fiche du rat : « Puissance 6 » ; « TRAITS » : « 🐾 Meute +1 » · « +1 Puissance tant que son invocateur vit. », puis **« 🔗 Invoqué » · « Ne rapporte ni XP ni or, et sa mort ne déclenche aucun effet « à chaque ennemi abattu ». »** ; sur la carte, au-dessus du rat, 🐾 seul — **pas de 🔗** dans la ligne des statuts.
  - **Deuxième phase** : le premier rat frappe 6 ; **le second paraît à gauche de l'alpha** et n'agit pas ; l'alpha 🐾 « +2 », chaque rat « +1 » ; « Puissance 12 », « Meute +2 », « (2 sur 2) » ; l'alpha annonce enfin **« Attaque Lourde : 12 »** (la flamme rouge ; « Attaque : 8 » à l'acte 1), phrase « À son tour, Rat alpha attaquera le héros pour 12 dégâts. », règle « sinon, Morsure 12 ».
  - **Troisième phase** : de gauche à droite, rat 6, alpha 12, rat 6.
- **Ne doit pas changer** : l'ordre de la phase, de gauche à droite, celui de l'arc ; la victoire, qui attend le dernier invoqué ; un « + Rat (tier 1) » du menu est un Rat libre, sans 🐾 ni 🔗.
- **Résultat** : ✅ validé par le propriétaire le 04/12, rejoué après la correction B184 (défaut 1)

## T4 — Un rat tué : l'alpha réinvoque du côté vide ; rien pour *Frénésie*, l'*Essence*, le *Croc*
*(M3, B171, B178, A17)*
- **Atteindre la situation** : RUN DEBUG **en Berserker, le passif *Frénésie*** (« Chaque ennemi abattu donne 2 Puissance pour le tour et fait piocher 1 carte. ») ; sur la carte, onglet « Reliques », « Ajouter une relique » : **Essence Spirituelle** (+1 Mana par ennemi mort) et **Croc Vampirique** (+8 PV) ; l'acte 6, un combat normal ; l'alpha et ses deux rats (T3), l'alpha annonçant « Attaque Lourde : 12 » ; un « + Rat (tier 1) » libre en plus ; PV du héros à 50 (sous son max), Mana entamé.
- **Faire** : (a) tuer le rat invoqué **de droite** (une carte, ou « 0 PV ») ; regarder la Mana, les PV, la languette de gauche du héros, sa main ; relire l'alpha ; (b) tuer le Rat libre, regarder de même ; (c) finir le tour, deux fois.
- **Attendu** : (a) **rien** : ni +1 Mana, ni +8 PV, ni Puissance, ni carte piochée ; l'alpha garde son intention annoncée (B171), **sa valeur suit la meute** : « Attaque : 11 » (l'éclair rose), 🐾 « +1 », « (1 sur 2) » ; (b) **+1 Mana, +8 PV, +2 Puissance et une carte piochée** : un Rat libre déclenche tout ; (c) l'alpha mord 11 ; en fin de phase il annonce « Invocation : +1 » « (il en a 1 sur 2) » ; à la phase suivante, **le rat neuf paraît à droite de l'alpha**, du côté vidé, n'agit pas, annonce « Attaque : 6 ».
- **Ne doit pas changer** : la mort de l'alpha déclenche les trois effets (T5) ; un rat tué pendant le tour du héros n'ouvre aucun tirage immédiat.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T5 — L'alpha tué : ses rats restent, orphelins ; la récompense paie l'alpha seul
*(M4, B24, B178, A17)*
- **Atteindre la situation** : comme T4, un alpha et ses deux rats, et un ennemi d'origine vivant qu'on ne tue pas ; le niveau du héros (« Niv. » de la fiche) noté.
- **Faire** : (a) tuer l'alpha ; regarder la Mana, les PV, la languette de gauche, la main ; lire les rats (pastille, 🐾, fiche) ; (b) finir le tour ; (c) tuer les deux rats (« 0 PV ») ; le combat continue ; « Gagner le combat » ; lire la bannière.
- **Attendu** : (a) l'alpha est libre : **+1 Mana, +8 PV, +2 Puissance, une carte** ; les rats **restent**, à leur place ; **🐾 « +0 »** sur chacun ; leur pastille tombe à **« Attaque Rapide : 5 »** (⚡ orange ; « 3 » à l'acte 1) ; leur fiche : « Puissance 5 », « 🐾 Meute +0 » · « Son invocateur est tombé : la meute ne lui donne plus rien. », et toujours « 🔗 Invoqué » ; (b) ils frappent 5 ; (c) leur mort ne déclenche rien ; tant qu'un rat vit, le combat n'est pas gagné ; la bannière : **« ⚔️ VICTOIRE ! +20 Or et +75 XP gagnés »** au niveau 1 (au niveau N, ×(1 + 0,1 × (N − 1)), arrondi) — **l'alpha seul**, les deux rats ne comptent pas. Si d'autres ennemis ont été tués avant, ajouter leur XP et leur or (le tableau des repères ; le Rat libre 10 · 7).
- **Ne doit pas changer** : un combat gagné en tuant le dernier ennemi paie tous les ennemis libres tués, comme avant ; aucune invocation après la fin du combat.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T6 — La règle de la fiche du Loup et ses tirages ; « 6×2 » passe en Attaque Lourde
*(M5 suite, B171, B180, A5, A29)*
- **Atteindre la situation** : l'acte 6, un combat normal ; trois Loups des ombres ; PV du héros à 999.
- **Faire** : (a) ouvrir la fiche d'un Loup ; (b) finir le tour une dizaine de fois en notant ce que chaque Loup annonce ; (c) « Bonus », sur la ligne d'un Loup, « +1 Puissance », puis relire sa pastille et sa fiche.
- **Attendu** : (a) sous la phrase de l'intention (« Attaquera le héros 2 fois, pour 5 dégâts par coup. » ou « Attaquera le héros pour 15 dégâts. »), la ligne **« Choisit au hasard : Morsures 5×2 (2 chances sur 3) ou Croc 15 (1 sur 3). »** (« Morsures 3×2 … Croc 9 » à l'acte 1) ; « Puissance 10 » ; pas de section « TRAITS » ; (b) environ deux annonces sur trois en « 5×2 », une sur trois en « Attaque Lourde : 15 » (la flamme rouge) ; **aucune marque** sur la pastille d'une intention tirée ; une intention annoncée ne change pas avant l'action ; (c) la pastille passe à **« 6×2 » sous la flamme rouge, libellé « Attaque Lourde : 6×2 »** — le palier suit le total, 12 — ou à « Attaque Lourde : 16 » ; la règle suit l'instance : « Morsures 6×2 … ou Croc 16 ».
- **Ne doit pas changer** : la fiche d'un ennemi au cycle fixe (le Squelette, le Golem) n'a pas de ligne de règle.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T7 — Le Voleur : « −8 » bleu, PV intacts, l'ennemi suivant frappe un héros découvert
*(M6, B169, A6, A7, B181)*
- **Atteindre la situation** : l'acte 6, un combat normal ; « + Voleur des cryptes (tier 2) », puis « + Kobold éclaireur (tier 1) » **à sa droite** (il agit après lui) ; Vider la rangée ; PV du héros à 999. Le Voleur annonce d'abord le Brise-armure.
- **Faire** : (a) lire la pastille, l'infobulle, la fiche ; (b) « Armure » à 8, finir le tour ; (c) au cycle suivant du Voleur, Armure 12 ; (d) puis Armure 0.
- **Attendu** : (a) pastille **`remove_moderator` orangée « 8 »** (valeur nue, sans « + »), libellé « Brise-armure : 8 », phrase « À son tour, Voleur des cryptes brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV. » ; fiche « Brisera jusqu'à 8 d'Armure du héros, sans toucher ses PV. » ; **8 à l'acte 6 comme à l'acte 1** (B181) ; (b) la ruée et le son d'attaque, puis **« −8 » bleu au bouclier du héros**, le son et l'animation d'armure touchée ; **PV intacts**, aucun critique ; puis le Kobold frappe **un héros découvert** : « −6 » rouge, sans bleu ; (c) « −8 » bleu, puis le Kobold : « −4 » bleu, « −2 » rouge ; (d) la ruée seule, **aucun texte**. Avec *Ferveur* (Paladin), le Brise-armure ne donne aucune Puissance. Sa seconde intention : « Attaque : 10 ».
- **Ne doit pas changer** : le chemin des dégâts reçus par le héros ; la rune `piercing` des cartes.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T8 — Le Squelette, la Harpie, le Zombie : Faiblesse, Vulnérable, Poison sur le héros
*(M8, A9, A10, A35, B167)*
- **Atteindre la situation** : l'acte 6, un combat normal, PV du héros à 999 ; dans le deck, *Frappe Lourde* (12), ajoutée sur la carte, « Cartes par tour » à 10. Trois rangées, l'une après l'autre : (a) « + Squelette (tier 2) » ; (b) « + Harpie (tier 2) », puis « + Kobold éclaireur (tier 1) » à sa droite ; (c) « + Zombie enragé (tier 2) ».
- **Faire** : (a) finir le tour ; à votre tour, *Frappe Lourde* sur un ennemi ; finir le tour ; à votre tour suivant, de nouveau ; (b) finir le tour trois fois, en lisant les PV perdus coup par coup ; (c) finir le tour deux fois, regarder le début des tours du héros.
- **Attendu** (hors critique) :
  - (a) pastilles **flamme rouge « 13 » · `trending_down` violette « 1 »**, libellé « Attaque Lourde : 13 », phrase « À son tour, Squelette attaquera le héros pour 13 dégâts et lui posera 1 Faiblesse. » ; fiche « Attaquera le héros pour 13 dégâts et lui posera 1 Faiblesse. ». Après le coup, la Faiblesse paraît dans la languette de droite du héros (même icône, même violet). **À votre tour suivant, *Frappe Lourde* fait les trois quarts de ses dégâts, arrondis** ; **à la fin de ce tour, la Faiblesse disparaît** : elle a servi un tour entier (avant la vague, elle expirait avant que le héros joue). Puis « Attaque Lourde : 16 », sans complément ; puis 13 et Faiblesse de nouveau.
  - (b) pastilles « Attaque : 10 » · **`gps_fixed` orangée « 1 »**, phrase « … pour 10 dégâts et lui posera 1 Vulnérable. ». Phase 1 : la Harpie 10, le Vulnérable sur le héros, **le Kobold 8 au lieu de 6** ; phase 2 : la Harpie « Attaque Lourde : 12 » fait **15**, le Kobold 8 ; à la fin du tour du héros qui suit, le Vulnérable disparaît ; phase 3 : la Harpie 10, puis le Vulnérable revient, le Kobold 8.
  - (c) « Attaque : 8 » · Poison vert « 2 », phrase « … pour 8 dégâts et lui posera 2 Poison. », puis « Attaque : 11 » · « 1 » ; le Poison paraît sur le héros, **le blesse au début de ses tours**, en vert ; une Armure qui absorbe tout le coup n'empêche pas le Poison.
- **Ne doit pas changer** : la règle du Poison du héros (l'Araignée) ; la phrase d'un complément ne dit pas la durée.
- **Résultat** : ✅ validé par le propriétaire le 04/12

## T9 — *Ferveur* gagne un tour ; une carte de Faiblesse affaiblit autant d'actions qu'elle annonce — à montrer au propriétaire
*(M9, O2, B167, A11)*
- **Atteindre la situation** : RUN DEBUG **en Paladin, le passif *Ferveur*** (« Quand votre Armure encaisse des dégâts, gagne 1 Puissance pendant 2 tours. » ; 2 avec la Maîtrise 1 de départ) ; dans le deck, *Frappe* (6), *Édit* (2 Faiblesse à tous les ennemis pendant 2 tours), *Sommation* (1 Faiblesse pendant 3 tours) ; « Cartes par tour » et « Main max » à 10. L'acte 6, un combat normal ; « + Kobold éclaireur (tier 1) », « Trait 0 % » sur sa ligne, seul ennemi après Vider la rangée ; PV du héros à 999. Ne jouer aucune carte d'Armure (*Châtiment* en donne).
- **Faire** : (a) au tour N, Armure 20, finir le tour ; aux tours N+1, N+2 et N+3, Armure 0, jouer *Frappe* sur le Kobold, lire la languette de gauche du héros ; (b) *Édit*, puis finir le tour trois fois en lisant ses coups et sa fiche ; (c) quand sa Faiblesse est partie, *Sommation*, puis finir le tour quatre fois.
- **Attendu** : (a) le Kobold frappe 6, l'armure l'encaisse (« −6 » bleu) : *Ferveur* donne **+2 Puissance pendant 2 tours** ; *Frappe* fait 2 de plus **au tour N+1 et au tour N+2**, et la Puissance n'est plus là au tour N+3. **Avant la vague, elle ne servait qu'au tour N+1** : *Ferveur* gagne un tour, B167 appliquée à la lettre ; **au propriétaire de dire s'il la garde** — la ramener à un tour amenderait B167, ce n'est pas un défaut. (b) la fiche du Kobold, « ALTÉRATIONS » : « Faiblesse 2 · encore 2 tours », puis « Faiblesse 2 · encore 1 tour », puis rien ; **ses deux actions suivantes font 3** (−50 %), la troisième 6 — avant la vague, une seule. (c) « Faiblesse 1 · encore 3 tours » ; **trois actions à 5** (6 × 0,75 = 4,5, arrondi à 5), puis 6.
- **Ne doit pas changer** : la Puissance d'*Éveil de Puissance* sur le héros dure ce qu'elle durait ; le Poison et les régénérations agissent et vieillissent au début du tour ; les charges ne vieillissent pas.
- **Résultat** : ✅ validé par le propriétaire le 04/12 : *Ferveur* garde ses deux tours, B167 reste telle quelle

## T10 — Le Squelette garde 50 XP et 15 or, hors de la règle de B130 — à montrer au propriétaire
*(A34, B179)*
- **Atteindre la situation** : l'acte 6, un combat normal ; le niveau du héros noté ; « + Squelette (tier 2) » ; un ennemi d'origine vivant qu'on ne tue pas.
- **Faire** : « 0 PV » au Squelette, puis « Gagner le combat » ; lire la bannière.
- **Attendu** : **« ⚔️ VICTOIRE ! +15 Or et +50 XP gagnés »** au niveau 1. Sa Faiblesse le fait valoir 59,1, que la règle de B130 paierait **55 XP et 16 or** : il garde 50 et 15, comme l'Orc garde les siens (A34). Les six neufs suivent la règle (le tableau des repères). **Au propriétaire de dire si cela lui convient** ; un changement serait une décision.
- **Ne doit pas changer** : ses PV (22 de base), son id, sa seconde intention (« Attaque : 10 » à l'acte 1).
- **Résultat** : ✅ validé par le propriétaire le 04/12 : le Squelette garde 50 XP et 15 or

## T11 — Le violet de la Faiblesse à côté de la flèche de la Puissance ; l'orangé du Brise-armure à côté du Vulnérable
*(M10, A7, A10, B6, B31)*
- **Atteindre la situation** : plein écran 1080p ; l'acte 6, un combat normal ; (a) « + Orc Furieux (tier 3) », finir le tour (il annonce alors « Buff Puissance : +2 »), puis « + Squelette (tier 2) » ; avec « + Rat alpha (tier 2) » en plus, l'Invocation ; (b) « + Voleur des cryptes (tier 2) » et « + Harpie (tier 2) » côte à côte, faits apparaître ensemble (leurs premières intentions).
- **Faire** : regarder les pastilles côte à côte, de loin, puis de près (Loupe).
- **Attendu** : (a) la flèche montante `trending_up` de l'Orc, la flèche descendante `trending_down` de la Faiblesse du Squelette et le `group_add` de l'alpha ont **exactement le même violet** (`#E040FB`) : **seul le sens de la flèche sépare la Puissance de la Faiblesse** ; (b) le bouclier barré du Brise-armure et la cible du Vulnérable ont **exactement le même orangé** (`#FF6E40`), le Vulnérable toujours second, derrière un coup. **Au propriétaire de juger** s'ils se lisent sur le plateau ; un changement de couleur serait une décision (A7, A10), non un défaut.
- **Ne doit pas changer** : les pastilles d'aujourd'hui (le Poison, le Gel, le Feu, la Foudre, le vol de vie, le larcin).
- **Résultat** : ✅ validé par le propriétaire le 04/12 : les couleurs restent

## T12 — Les sept dans l'arc, à leur taille, sur la forêt ; le Squelette sous son dessin neuf
*(M1, A32, B48, B52)*
- **Atteindre la situation** : plein écran 1080p (Chrome, F11), puis la fenêtre Windows maximisée ; l'acte 6, un combat normal (la forêt, le seul lieu du jeu) ; composer deux rangées : Rat alpha, Zombie enragé, **Squelette au centre**, Loup des ombres, Voleur des cryptes ; puis Golem d'argile, Harpie, Rat alpha ; l'alpha avec ses deux rats (T3) une fois. Les images de la relecture, pour le donjon et le cimetière : `build/arc_vague5/{a,b}_{dungeon,graveyard,gros_plans}.png`.
- **Faire** : regarder chaque créature, ses pieds, son ombre, l'ordre de dessin, le haut des pastilles ; de près (Loupe).
- **Attendu** : chacun **son sprite**, nu sur le sol, ni fond ni cadre ni liseré, **à sa taille** (un pixel d'écran par pixel d'art en 1080p, net) ; les pieds sur l'arc, **chaque ombre sous les pieds** (les sept en ont une) ; **le Squelette sous son dessin neuf**, 183 × 316, le plus haut des ennemis ; l'alpha nettement plus grand que ses rats (97 × 136) ; le Loup étroit et haut (103 × 256). **Rien sous la barre du haut** : le Squelette au centre garde le moins de marge, le haut de ses pastilles reste sous y = 56. **À juger par le propriétaire** : chaque dessin tel qu'il paraît en jeu ; une retouche serait une demande à part.
- **Ne doit pas changer** : les dix ennemis du tier 1 et l'Orc ; le placement sur l'arc par la largeur ; les ornements au-dessus des têtes.
- **Résultat** : ✅ validé par le propriétaire le 04/12, rejoué après la correction B184 (défaut 1)

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Les ennemis d'avant** : les neuf du tier 1 et l'Orc, leurs PV, dégâts, critiques, traits, intentions, XP et or ; le Rat ne gagne que son pluriel, lu par la seule règle de l'alpha.
- **Le chemin des cartes du héros** : rien de ce que fait une carte, une signature, une relique ou un passif ne change, **hors la durée des statuts** (B167, T9).
- **La règle des charges** : Gel, Feu, Foudre, sur le héros comme sur un ennemi ; l'esquive et la riposte du tier 1.
- **La phase ennemie** : de gauche à droite, un à la fois, ses délais, l'arrêt à la mort du héros ; un ennemi entré pendant la phase n'y agit pas.
- **L'armure du héros** : elle retombe au début de son tour, sans bruit, comme avant.
- **Les textes des intentions d'aujourd'hui**, mot pour mot ; le singulier « 1 dégât ».
- **La mise en scène** : l'arc, l'appui au masque, les ornements, la fiche agrandie sur place, la main ; seuls l'ordre des cartes sur l'arc (l'invoqué à côté de l'alpha) et la retombée muette sont neufs.
- **Le menu de debug** : aucun bouton neuf ; les boutons de chance des traits, pour les seuls ennemis à trait à chance.
- **Les autres écrans** : accueil, sélection du héros, carte du monde, boutique, événement, repos, récompenses, deck, forge, dictionnaire, éditeur de contenu.
- **La sauvegarde** : aucune sauvegarde en combat ; rien de neuf n'est sauvegardé.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
| 1 | T3 | Après l'invocation d'un rat par l'alpha, tous les ennemis se rapprochent au centre de l'écran : cinq sur l'arc, puis six rangés côte à côte (captures du propriétaire, 04/12) | — | B184, l'arc ajusté (`8cbecc8f`, `46a06eea`) — rejoué le 04/12 : T3 et T12 ✅ |
