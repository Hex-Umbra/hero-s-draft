# Vague 3 — `0.6.3` — tests manuels

**Branche** : `feat/v0.6.3-langage-des-intentions` · **Compte rendu** : [2026-11-27-bestiaire-vague-3-compte-rendu.md](2026-11-27-bestiaire-vague-3-compte-rendu.md)
**Testé le** : 28/11/2026, sur `31429b12` (le dernier commit qui touche au jeu ; les suivants sont des documents), par le propriétaire
**Résultat** : 24 ✅ (T1 à T24) · 0 ❌ · 0 non testé

**Ce que la vague change, en bref.** **Rien de ce que le joueur voit.** Sous le capot, une intention ennemie n'est plus un couple « type, valeur » : c'est une liste d'effets (`{ "effects": [ { "type", "value", "target" } ] }`), résolue par un interprète côté ennemi ; l'ordre des actions de la phase ennemie quitte le rendu Flame pour le contrôleur (`enemyActions()`) ; le nom, les pastilles, l'infobulle, la fiche et la légende du tutoriel se calculent sur les effets par une seule règle (`IntentKind`, seuils 6, 12, 20 écrits une fois) ; les quatre `enemy.json` migrent à valeurs identiques ; l'onglet Ennemi de l'éditeur lit la même table. Ces tests sont donc des tests de **non-régression visibles** : chaque chose que le joueur voit et que le code de la vague a touchée doit être **identique à `0.6.2`**. Un seul écart est connu et voulu (T4, A11).

**Repères communs.**
- **Menu de debug** : il ne change pas. Il n'existe que dans une « RUN DEBUG » (colonne DEBUG de l'accueil, build debug) : même sélection de classe, rien n'est sauvegardé. En combat, l'onglet **« Combat »** a : « PV (max N) », « Mana », « Armure » (du héros) ; « Ennemis (N) », une ligne par ennemi (« 1. <nom> (PV/PV max) », champ chiffré validé par Entrée, bouton « 0 PV ») ; « Tous les ennemis a 0 PV », « Gagner le combat », « Perdre le combat », **« Sauter la phase ennemie »** ; la section **« Faire apparaitre »** (un bouton par ennemi du jeu, aux PV et à la Puissance d'un combat normal de **l'acte courant**, jusqu'à six sur le plateau) ; la section « Charges » (« +1 Gel », « +1 Feu », « +1 Foudre », par cible, et « Retirer les charges »). Sur la carte du monde, onglet **« Run »** : « Acte suivant (regenere la carte) » et le champ « Acte (sans regenerer la carte) ». Ne jamais monter les PV d'un ennemi au-dessus de son max.
- **Les ennemis par acte** : acte 1 à 5 : Slime, Gobelin (tier 1) ; acte 6 à 10 : Squelette (tier 2) ; acte 11 et plus : Orc Furieux (tier 3). Les boutons « Faire apparaitre » donnent n'importe quel ennemi à n'importe quel acte, avec la Puissance de l'acte courant.
- **Les valeurs écrites** (`assets/data/enemies/*/enemy.json`, identiques à `0.6.2`) : Slime, 18 PV, base 4, intention `[attaque 4]` ; Gobelin, 28 PV, base 5, `[attaque 5]` ; Squelette, 22 PV, base 8, `[attaque 8, attaque 10]` ; Orc Furieux, 50 PV, base 8, `[attaque 8, Puissance +2 (99 tours) sur soi, attaque 12]`. Les quatre ont une chance de critique (Slime 5, Gobelin 10, Squelette 10, Orc 15) : un coup qui fait plus que la pastille annoncée est un critique, pas un défaut ; relancer.
- **La valeur affichée suit l'échelle d'apparition** : pour une attaque d'une valeur écrite `v`, valeur affichée = `arrondi(v × M₀ ÷ base) + P`, où `M₀` est la Puissance de l'ennemi à l'apparition (celle de sa languette de gauche avant tout renfort), `base` son `baseDamage`, et `P` la Puissance **gagnée** depuis (l'Orc : +2, puis +4). Une Armure ou une Puissance ne suivent pas l'échelle : « +2 » reste « +2 ».
- **Les paliers d'une attaque, d'après sa valeur affichée** (nom, icône, couleur de la pastille) : **moins de 6** « Attaque Rapide », éclair `bolt` orange ; **6 à 11** « Attaque », `flash_on` rose-rouge clair ; **12 à 19** « Attaque Lourde », `whatshot` rouge ; **20 et plus** « Attaque Dévastatrice », `gavel` rouge sombre. Anglais : Quick, Attack, Heavy, Devastating Attack. La Puissance : flèche montante `trending_up` **violette**, « Buff Puissance : +2 » / « Buff Might: +2 ».
- **Valeurs de référence** (mesurées en `0.6.2`, figées dans `test/unit/enemy_phase_characterization_test.dart`, combat **normal au niveau 1, acte 1** — c'est ce que donne un bouton « Faire apparaitre » à l'acte 1) : Slime 4 par tour ; Gobelin 5 ; Squelette **8, 10, 8, 10** ; Orc **8, +2, 14, 10, +2, 16** (sa Puissance passe de 8 à 10 puis 12 ; ses attaques de 12 écrites donnent 14 puis 16). Les mêmes ennemis en élite (niveau 6, acte 7) : Slime 14, Gobelin 18, Squelette 28 puis 35, Orc 28, +2, 44, 30, +2, 46 ; en boss (niveau 8, acte 10) : Slime 39, Gobelin 48, Squelette 77 puis 96, Orc 77, +2, 118, 79, +2, 120. Ces élites et boss se lisent en jeu sur un vrai nœud ; à un autre acte, les chiffres diffèrent, la règle ci-dessus tient.
- **Le tour du héros reprend** après la phase : mana plein, nouvelle main, nouvelles intentions affichées (chaque ennemi avance d'un pas dans son cycle, modulo sa longueur).
- **Délais de la phase ennemie** (inchangés, en ms) : début 600 ; après la chaîne du Feu/les statuts 400 ; élan d'un ennemi 200 puis résolution puis 400 (soit **600 par ennemi**) ; secousse d'un ennemi gelé 300 puis 400 (**700**) ; fin de tour 300. Une phase de N ennemis qui attaquent dure donc environ `600 + 400 + 600 × N + 300` ms (compter à la seconde près, au chronomètre ou à l'œil).
- **Plateforme** : build web de debug (Chrome) ou fenêtre Windows. Smart App Control peut bloquer l'exécutable Windows fraîchement construit : si c'est le cas, noter « Windows non testé » et passer par le web (l'éditeur de contenu, T7 à T10, écrit sur le disque : voir ses notes).

## À tester d'abord
<!-- du plus risqué au moins risqué -->
**La phase ennemie — son ordre et son rendu sont sortis du rendu Flame vers le contrôleur**
1. **T1** — Une phase entière à plusieurs ennemis : de gauche à droite, chacun son élan et son bruitage (M6).
2. **T2** — Le rythme d'une phase : les délais d'avant, et le tour du héros qui revient (M6).
3. **T3** — Le héros meurt au milieu de la phase : plus aucun ennemi n'agit (M7).
4. **T4** — Un ennemi tué par le menu de debug avant son tour ne s'élance plus (**écart voulu**, A11).
5. **T5** — Un renfort tiré de la réserve agit dans la même phase.
6. **T6** — L'animation de renfort (Orc) et de défense : l'icône (M3).

**L'éditeur de contenu — le nouveau format**
7. **T7** — L'onglet Ennemi : le gabarit au nouveau format (M9).
8. **T8** — Le formulaire à deux niveaux de liste : ajouter, retirer un effet, liste fermée des types (M9).
9. **T9** — Un effet `draw` est refusé ; l'Armure s'écrit (M9).
10. **T10** — L'enregistrement d'un ennemi, puis son chargement en jeu (M9).

**L'Orc : attaque, puis Puissance, puis attaque**
11. **T11** — Le cycle de l'Orc en combat normal (M3).
12. **T12** — L'Orc en élite et en boss : valeurs agrandies et paliers (M3, M4).

**Le gel**
13. **T13** — Un ennemi gelé : pastilles grisées et barrées, secousses, il ne fait rien (M5).
14. **T14** — Le gel d'un Orc au milieu de son cycle, et d'un ennemi parmi d'autres.

**Ce que le joueur lit**
15. **T15** — Le Slime et le Gobelin : pastilles, infobulle, fiche, dégâts reçus (M1, M2).
16. **T16** — Le Squelette : ses deux attaques en alternance.
17. **T17** — Élite et boss : les paliers par l'échelle (M4).
18. **T18** — Le tout en anglais.
19. **T19** — La fiche d'un ennemi et sa phrase (B13).
20. **T20** — La légende des intentions du tutoriel (M8).
21. **T21** — Le survol des pastilles : une seule infobulle par intention (B10).

**Ce qui ne doit pas bouger**
22. **T22** — Les cartes du héros : le chemin des cartes, runes, reliques, passifs, Puissance, critique, charges, vol de vie (voir la fin).
23. **T23** — Une run entière joue à l'identique (enchaînement combat, récompense, carte du monde, sauvegarde).
24. **T24** — Un ennemi sans intention n'est plus tiré au hasard : rien ne ressemble à une attaque à 60 % (garde-fou, dormant).

---

## T1 — Une phase ennemie entière, plusieurs ennemis
- **Atteindre la situation** : RUN DEBUG, un combat à plusieurs ennemis (jouer un combat de l'acte 3 à 5, ou section « Faire apparaitre » : « + Gobelin », « + Slime », « + Squelette », « + Orc Furieux », jusqu'à 4 ou 5 ennemis de natures différentes, pour que leurs élans et leurs valeurs se distinguent).
- **Faire** : sans jouer de carte, finir le tour. Regarder la phase ennemie sans toucher à rien, deux fois de suite (deux phases).
- **Attendu** : la bannière de phase passe à « ennemi » ; les ennemis agissent **de gauche à droite**, **un à la fois** : chacun s'élance vers le héros (élan), son bruitage d'attaque se joue **au moment de l'élan**, puis les PV du héros baissent de la valeur de sa pastille, puis le suivant. Aucun élan simultané, aucun ennemi sauté. Chaque ennemi qui attaque fait perdre au héros la valeur annoncée par sa pastille (hors critique et hors Armure).
- **Ne doit pas changer** : l'ordre (celui du plateau, gauche vers droite) ; un bruitage par attaque, pas de double ; le nombre de PV perdus (somme des pastilles) ; la chaîne du Feu et les statuts qui se jouent **avant** le premier ennemi, comme avant.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T2 — Le rythme de la phase, et le tour qui revient
- **Atteindre la situation** : deux Slimes (acte 1), puis la même chose avec un ennemi seul.
- **Faire** : finir le tour et chronométrer (ou compter) de « fin de tour » jusqu'à la reprise de la main. Puis recommencer avec trois ennemis.
- **Attendu** : environ `600 + 400 + 600 × N + 300` ms, soit à peu près 2,2 s pour un ennemi, 2,8 s pour deux, 3,4 s pour trois (à une demi-seconde près : le rendu n'a pas changé). Une phase **ne s'arrête pas** entre deux ennemis, ne saute pas, ne se rejoue pas. À la fin, le tour du héros revient : mana plein, main repiochée, et chaque ennemi montre l'intention suivante de son cycle.
- **Ne doit pas changer** : le rythme perçu d'une phase d'un tour de la `0.6.2` ; la reprise du tour (pas de double reprise, pas de tour sauté) ; le compteur de tours qui avance de 1.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T3 — Le héros meurt au milieu de la phase
- **Atteindre la situation** : combat à 3 ennemis au moins. Onglet Combat : « PV (max N) » du héros à une valeur que le **premier** ennemi dépasse (p. ex. 3 PV face à un Slime de 4), Armure à 0.
- **Faire** : finir le tour ; laisser le premier ennemi frapper.
- **Attendu** : le héros tombe ; la phase s'arrête là : **aucun autre ennemi ne s'élance**, aucun autre bruitage d'attaque ; l'écran de défaite arrive comme avant.
- **Ne doit pas changer** : l'écran de défaite et son délai ; le premier ennemi frappe bien (son élan et son bruitage jouent) ; rien ne se passe après la mort. Variante : héros à 5 PV face à deux ennemis de 4 — le premier ne tue pas, le second tue, le troisième n'agit pas.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T4 — Un ennemi tué par le menu de debug avant son tour ne s'élance plus *(écart connu et voulu, A11)*
- **Atteindre la situation** : Onglet Combat, section « Faire apparaitre » : amener six ennemis sur le plateau (le sixième est joué ~3 s après le début de la phase : une fenêtre confortable). Le menu de debug reste ouvert.
- **Faire** : finir le tour ; **pendant** la phase ennemie, pendant que le premier ou le deuxième ennemi agit, taper « 0 PV » sur la ligne du **dernier** ennemi (il n'a pas encore agi).
- **Attendu** : l'ennemi tué disparaît ; **il ne s'élance pas**, **son bruitage d'attaque ne se joue pas**, et la phase **n'attend pas** les 600 ms (élan 200 + résolution 400) qu'il aurait pris : elle finit environ 0,6 s plus tôt qu'avec lui vivant. Les ennemis restants agissent normalement, le tour du héros revient.
- **Ne doit pas changer** : tout le reste de la phase (ordre, délais, bruitages des vivants). **C'est le seul écart avec `0.6.2`** : là, la carte mourante s'élançait encore, avec son bruitage. Outil de développement seulement : un joueur ne tue jamais un ennemi pendant sa phase. Variante : tuer un ennemi **qui a déjà agi** pendant la phase : rien de plus à voir qu'avant.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T5 — Un renfort tiré de la réserve agit dans la même phase
- **Atteindre la situation** : un combat qui a une **réserve** (plus de cinq ennemis au tirage : acte élevé ou gros budget ; la réserve n'est pas atteignable par le menu de debug, qui ne remplit pas `pendingEnemies`). Rejouer des combats aux actes hauts jusqu'à en voir un (les ennemis restants s'affichent dans le compteur de la rangée). Si aucun ne se présente, noter « non testé : réserve non atteinte » ; le cas est gardé par `test/encounter_system_test.dart:373-391` et `enemy_phase_sequence_test.dart`.
- **Faire** : plateau à cinq ennemis plus la réserve ; réduire un ennemi à 0 PV pendant le tour du héros (ou par « 0 PV »), puis finir le tour.
- **Attendu** : au début de la phase ennemie, l'ennemi mort part, **le renfort entre sur le plateau avec son intention déjà affichée et agit dans cette même phase** (son élan, sa résolution), à sa place dans l'ordre du plateau (à droite des autres).
- **Ne doit pas changer** : le renfort n'attend pas un tour ; il n'agit pas deux fois ; sa pastille est correcte dès son entrée.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T6 — L'animation de renfort et de défense
- **Atteindre la situation** : « + Orc Furieux » (acte 1) seul. (Une intention de **Défense** n'existe sur aucun ennemi livré : elle n'est pas atteignable en jeu ; l'icône de défense est gardée par les tests `combat_controller_test.dart:150-201` et `enemy_phase_sequence_test.dart`.)
- **Faire** : finir le tour deux fois (attaque, puis Puissance) ; regarder la deuxième phase.
- **Attendu** : à la phase de la Puissance, l'Orc **ne s'élance pas** : une **icône de renfort** (la flèche montante de « buff ») apparaît **au-dessus de la carte** puis s'estompe ; pas de bruitage d'attaque ; la languette de gauche de l'Orc montre sa Puissance. La phase prend le même temps qu'une attaque (600 ms pour cet ennemi).
- **Ne doit pas changer** : l'icône est « buff » (pas « defend », le bouclier) ; elle apparaît au-dessus de la carte, devant elle ; aucune secousse.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T7 — L'éditeur, onglet Ennemi : le gabarit
- **Atteindre la situation** : accueil, colonne DEBUG, bouton « EDITEUR DE CONTENU ». Onglet **Ennemi**, nouvel ennemi (un `id` de test : `essai_vague_3`).
- **Faire** : ouvrir le formulaire d'un nouvel ennemi.
- **Attendu** : le gabarit est au **nouveau format** : `maxHp`, `baseDamage`, `critChance`, `gold`, et **`intents`** avec **une intention contenant une liste d'effets** : un effet `damage`, valeur 5, cible `hero`. Plus de clé `type` ni `value` à la racine de l'intention. La clé `intents` est **obligatoire** (un formulaire sans elle est refusé).
- **Ne doit pas changer** : les autres champs du gabarit d'ennemi (noms bilingues, `tier`, `xp`, `sfx`, `spritePath`) et l'absence de champ « description ».
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T8 — Le formulaire à deux niveaux de liste
- **Atteindre la situation** : T7, formulaire de `essai_vague_3` ouvert.
- **Faire** : dans `intents`, ajouter une seconde intention ; dans l'une d'elles, ajouter un effet, le retirer, changer son **type** dans la liste ; essayer la cible et, pour un `apply_status`, le statut.
- **Attendu** : le formulaire montre **deux niveaux** : la liste des intentions, et dans chacune la liste de ses effets (`intents[].effects[]`), chacun avec `type`, `value`, `target` (et `statusId`, `duration` pour la Puissance). Le **type** est une **liste fermée** : `damage`, `armor`, `apply_status`. La **cible** : `hero`, `self`. Le **statut** : `might` seulement. Ajouter et retirer un effet ou une intention marche, sans perdre les autres.
- **Ne doit pas changer** : la liste fermée d'un type n'offre **ni `fly`, ni `attack`, ni `buff`, ni `defend`** (les anciens noms) ; aucun autre onglet de l'éditeur n'est touché (Carte, Signature, Relique : un coup d'œil).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T9 — Un effet `draw` est refusé ; l'Armure s'écrit
- **Atteindre la situation** : T8.
- **Faire** : (a) mettre un effet de type `draw` (si la liste ne l'offre pas, l'écrire dans le JSON brut s'il est éditable) et tenter d'enregistrer ; (b) remplacer par un effet `armor`, valeur 6, cible `self`, et valider ; (c) tenter `armor` vers `hero`, `damage` vers `self`, un `apply_status` d'un autre statut que `might` (`poison`) ; (d) deux effets dans la même intention.
- **Attendu** : (a) **refusé** (liste fermée, puis construction), avec un message qui nomme l'ennemi, l'intention et l'effet ; (b) **accepté**, rien à dire ; (c) refusés chacun, message qui nomme la table admise (`damage` → `hero`, `armor` → `self`, `apply_status` (`might`) → `self`) ; (d) **refusé** (une intention n'a qu'un effet en `0.6.3`). L'éditeur n'écrit **jamais** l'ancien format.
- **Ne doit pas changer** : les autres validations (id en `snake_case`, PV positifs…).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T10 — L'enregistrement d'un ennemi, puis son chargement
- **Atteindre la situation** : T9 (b), formulaire valide : `essai_vague_3` avec une attaque de 5 puis une Armure de 6, un sprite existant (copier celui du Slime), un nom FR et EN.
- **Faire** : enregistrer. Relancer le jeu (build Windows ou web : l'éditeur écrit dans le dépôt, donc Windows ; sur le web noter « écriture non testée »). Faire apparaître l'ennemi par le menu de debug.
- **Attendu** : le fichier `assets/data/enemies/essai_vague_3/enemy.json` est écrit **au nouveau format** (`"intents": [ { "effects": [ … ] } ]`, `target` partout) ; le jeu se charge **sans erreur** ; l'ennemi apparaît (bouton « + <nom> ») et annonce « Attaque Rapide : 5 », puis « Défense : +6 » (pastille `shield` **bleue**, « +6 »), en alternance ; sa phase : une attaque s'élance ; la Défense montre **l'icône de défense** (le bouclier), pas l'élan, et lui donne 6 d'Armure (sa languette).
- **Ne doit pas changer** : les quatre vrais ennemis se chargent à l'identique. **Nettoyer ensuite** : supprimer le dossier `assets/data/enemies/essai_vague_3/`, relancer `dart run tool/sync_assets.dart`, vérifier `git status` (le propriétaire commite sur la branche : ne rien laisser de ce test). C'est le seul moyen d'atteindre en jeu une intention d'Armure.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T11 — Le cycle de l'Orc : attaque, Puissance, attaque
- **Atteindre la situation** : « + Orc Furieux » seul à l'acte 1 (ou acte 11 sur la carte du monde puis un combat réel, qui donne les chiffres de l'acte 11 : appliquer la règle des repères). PV du héros hauts (1000) pour ne pas mourir, Armure 0.
- **Faire** : finir le tour **six fois**, en lisant à chaque tour l'intention affichée avant de finir (pastille, survol), puis les PV du héros après.
- **Attendu** (acte 1, niveau 1) :

| Tour | Pastille | Libellé (survol) | PV du héros perdus | Puissance de l'Orc ensuite |
|:---:|:---|:---|---:|---:|
| 1 | `flash_on` rose, **8** | « Attaque : 8 » | 8 | 8 |
| 2 | flèche violette **+2** | « Buff Puissance : +2 » | 0 | 10 (languette : Puissance, 2) |
| 3 | `whatshot` rouge, **14** | « Attaque Lourde : 14 » | 14 | 10 |
| 4 | `flash_on`, **10** | « Attaque : 10 » | 10 | 10 |
| 5 | flèche violette **+2** | « Buff Puissance : +2 » | 0 | 12 (languette : 4) |
| 6 | `whatshot`, **16** | « Attaque Lourde : 16 » | 16 | 12 |

  L'infobulle du tour 2 : « À son tour, Orc Furieux gagnera 2 de Puissance. » ; du tour 1 : « À son tour, Orc Furieux attaquera le héros pour 8 dégâts. » La Puissance dans la languette de l'Orc reste ensuite (durée 99 tours : elle ne s'estompe pas).
- **Ne doit pas changer** : la pastille de la Puissance est **violette, une flèche montante, « +2 »** (pas un bouclier, pas un éclair) ; deux Puissances successives s'ajoutent en **une seule** entrée de la languette (2 puis 4) ; l'attaque qui suit **compte** la Puissance gagnée ; le cycle repart au tour 4 sur l'attaque de 8 (écrite) ; la Puissance reste après la fin du cycle.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T12 — L'Orc en élite et en boss
- **Atteindre la situation** : carte du monde, onglet Run : acte voulu (acte 11 pour qu'un Orc soit tiré). Un nœud élite, puis le nœud boss (atteint par la carte). Au besoin, à l'acte courant, « + Orc Furieux » ne donne que la Puissance d'un combat **normal** : pour l'élite et le boss, il faut le vrai nœud.
- **Faire** : sur un Orc élite, puis sur un Orc de boss, laisser trois tours (attaque, Puissance, attaque), en lisant l'intention avant chaque tour.
- **Attendu** : mêmes pas que T11 (attaque, flèche violette « +2 », attaque), mais les attaques sont **agrandies** par l'échelle : les paliers de nom suivent la valeur affichée (une attaque écrite à 8 devient souvent « Dévastatrice » dès 20 ; sa pastille est alors `gavel` rouge sombre). Règle de contrôle : l'attaque affichée du tour 3 = `arrondi(12 × M₀ ÷ 8) + 2` quand `M₀` est la Puissance de l'Orc au tour 1 (p. ex. élite niveau 6 acte 7 : 28 → 44 ; boss niveau 8 acte 10 : 77 → 118). La Puissance reste **« +2 »**, jamais agrandie.
- **Ne doit pas changer** : « +2 » n'est pas multiplié ; le palier de l'attaque suit sa valeur **après** l'échelle ; le boss n'a pas d'intention supplémentaire.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T13 — Un ennemi gelé : pastilles, secousses, rien ne se passe
- **Atteindre la situation** : « + Slime » (acte 1), puis « +1 Gel » **trois fois** sur « 1. Slime ». Il gèle (seuil 3 ; gangue de givre).
- **Faire** : survoler ses pastilles ; ouvrir sa fiche ; finir le tour.
- **Attendu** : ses pastilles sont **grisées et barrées** (la pastille garde son icône et sa valeur, 4, mais barrée) ; l'infobulle dit « Gelé : ne fait rien ce tour » ; la fiche aussi. À la phase ennemie : **il se secoue** (secousse du gel, ~300 ms puis 400), **il ne s'élance pas, pas de bruitage d'attaque**, le héros **ne perd aucun PV** ; son gel est dépensé (la gangue disparaît). Au tour suivant, il attaque de nouveau pour 4.
- **Ne doit pas changer** : durée de la phase pour cet ennemi (700 ms) ; les pastilles reviennent normales dès le tour suivant ; l'ennemi **n'a pas perdu** son intention (le Slime n'a qu'une intention : même chose).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T14 — Le gel d'un Orc au milieu de son cycle, et d'un ennemi parmi d'autres
- **Atteindre la situation** : « + Orc Furieux » et « + Slime » ensemble ; avancer l'Orc jusqu'à la Puissance (un tour), puis le geler (« +1 Gel » ×3) avant son tour de Puissance.
- **Faire** : finir le tour ; relever ce que fait chacun, et l'intention de l'Orc ensuite.
- **Attendu** : l'Orc gelé **ne gagne pas** sa Puissance ce tour : secousse, pas d'icône de renfort. Le Slime, lui, attaque. Notez ce que l'Orc montre au tour suivant (la même Puissance ou l'attaque de 14) : c'est ce qu'il faisait en `0.6.2` (le filet de la vague le fige à l'identique ; une différence est un défaut). L'ordre de la phase reste gauche → droite, l'Orc secoué compte un pas.
- **Ne doit pas changer** : les pastilles barrées de l'Orc gelé ; le Slime joue normalement ; le gel ne bloque pas la phase.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T15 — Le Slime et le Gobelin : pastilles, infobulle, fiche, dégâts reçus
- **Atteindre la situation** : un combat de l'acte 1 (jouer, ou « + Slime » et « + Gobelin »). Héros sans Armure.
- **Faire** : survoler la pastille de chaque ennemi ; toucher un ennemi pour ouvrir sa fiche ; finir le tour et lire les PV du héros.
- **Attendu** : Slime : **une** pastille, éclair `bolt` **orange**, valeur **4** ; survol : « **Attaque Rapide : 4** » puis « **À son tour, Slime attaquera le héros pour 4 dégâts.** » Gobelin : pastille orange, **5** ; « Attaque Rapide : 5 » ; « À son tour, Gobelin attaquera le héros pour 5 dégâts. » Les PV du héros baissent de **4**, de **5** (hors critique : Slime 5 %, Gobelin 10 % — un coup plus fort est un critique).
- **Ne doit pas changer** : le nombre de pastilles (une), leur couleur, le texte exact ; aucun texte brut (`intentQuickAttack`…) ni `null` ; les valeurs du tour 1 jusqu'au dernier (ils attaquent chaque tour pareil, sans cycle).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T16 — Le Squelette : deux attaques en alternance
- **Atteindre la situation** : « + Squelette » (acte 1), ou acte 6 puis un combat réel.
- **Faire** : finir le tour quatre fois, en lisant l'intention avant chaque tour.
- **Attendu** (acte 1, niveau 1) : **8, 10, 8, 10**, pastille `flash_on` rose-rouge, « Attaque : 8 » puis « Attaque : 10 », « À son tour, Squelette attaquera le héros pour 8 dégâts. » puis 10. PV du héros perdus : 8, 10, 8, 10.
- **Ne doit pas changer** : l'alternance (cycle à deux pas) ; pas de Puissance qui se glisse ; pas d'Armure.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T17 — Élite et boss : les paliers par l'échelle
- **Atteindre la situation** : carte du monde : un nœud élite, puis le nœud boss, à un acte où apparaissent des ennemis de tier 1 (acte 1 à 5), 2 (6 à 10), 3 (11+). Au besoin, plusieurs runs.
- **Faire** : à l'entrée du combat, lire la pastille de chaque ennemi et son libellé.
- **Attendu** : les attaques sont **agrandies** par rapport à la valeur écrite, et leur **nom suit la valeur affichée** : p. ex. un Slime d'élite à 14 est « Attaque Lourde » (`whatshot`, rouge) ; un Slime de boss à 39 est « Attaque Dévastatrice » (`gavel`, rouge sombre) ; un Squelette de boss alterne 77 et 96 ; seuils **5/6, 11/12, 19/20** : une attaque affichée à 5 est Rapide, à 6 « Attaque », à 11 « Attaque », à 12 Lourde, à 19 Lourde, à 20 Dévastatrice. La valeur affichée est ce que le héros perd (hors critique, hors Armure).
- **Ne doit pas changer** : aucune valeur n'a bougé depuis `0.6.2` à acte, niveau et nœud égaux (comparer avec la `0.6.2` ou avec les valeurs de référence) ; le boss n'est pas agrandi à l'écran (vague 2).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T18 — Le tout en anglais
- **Atteindre la situation** : changer la langue en anglais (réglages ou accueil), recommencer T15, T11 (au moins les tours 1 à 3) et T13 sur un ennemi.
- **Faire** : survoler les pastilles, ouvrir une fiche, geler un ennemi.
- **Attendu** : « **Quick Attack: 4** » / « On its turn, Slime will attack the hero for 4 damage. » ; « Attack: 8 », « Heavy Attack: 14 », « Devastating Attack: … » ; Orc : « **Buff Might: +2** » / « On its turn, Furious Orc will gain 2 Might. » ; fiche : « Will attack the hero for 4 damage. » ; gelé : « Frozen: does nothing this turn » ; sans intention : « Intent not known yet. » ; les noms des ennemis en anglais (Goblin, Skeleton, Furious Orc).
- **Ne doit pas changer** : aucun texte français qui reste en mode anglais ; pas de clé brute ; les mêmes valeurs qu'en français.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T19 — La fiche d'un ennemi et sa phrase
- **Atteindre la situation** : un combat avec Slime ou Orc ; toucher l'ennemi pour ouvrir sa fiche (la carte au double, vague 2).
- **Faire** : lire la section « INTENTION » : le nom de l'intention et **une phrase** ; la refermer ; la rouvrir après le tour de l'Orc (Puissance).
- **Attendu** : Slime : « **Attaque Rapide** » (sans valeur) puis « **Attaquera le héros pour 4 dégâts.** » ; Orc au tour de Puissance : « **Buff Puissance** » puis « **Gagnera 2 de Puissance.** » ; l'attaque lourde de l'Orc : « Attaque Lourde » et « Attaquera le héros pour 14 dégâts. ». Gelé : le nom grisé et « Gelé : ne fait rien ce tour » ; sans intention (impossible en jeu sauf un ennemi neuf sans intention, refusé au chargement) : « Intention pas encore connue. »
- **Ne doit pas changer** : une seule phrase ; la section « INTENTION » à sa place, aucune ligne en plus ni en moins ; les autres sections de la fiche (PV, statuts, charges, « À lire »).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T20 — La légende des intentions du tutoriel
- **Atteindre la situation** : accueil, « TUTORIEL » ; avancer jusqu'à l'étape des **intentions ennemies**.
- **Faire** : lire les quatre lignes d'exemple (ennemis d'entraînement : 4, 8, 15, 22) et la légende ; survoler une pastille ; passer aux autres étapes.
- **Attendu** : quatre lignes : « Rapide **< 6** » (`bolt` orange), « Attaque **6–11** » (`flash_on`), « Lourde **12–19** » (`whatshot`), « Dévastatrice **≥ 20** » (`gavel`) ; les quatre ennemis montrent respectivement 4 (Rapide), 8 (Attaque), 15 (Lourde), 22 (Dévastatrice) avec leur icône et couleur. Les bornes sont **écrites telles quelles** : « < 6 », « 6–11 », « 12–19 », « ≥ 20 ». L'ennemi du tutoriel (le Slime) montre « Attaque Rapide : 4 ». En anglais : Quick, Attack, Heavy, Devastating, mêmes bornes.
- **Ne doit pas changer** : l'étape et son texte ; la pastille cliquable ; les autres étapes du tutoriel ; le tutoriel se termine normalement.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T21 — Le survol des pastilles : une seule infobulle
- **Atteindre la situation** : un combat avec l'Orc (acte 1) ou n'importe quel ennemi, en haut le panneau des intentions.
- **Faire** : survoler la rangée de pastilles de chaque ennemi, puis un ennemi gelé, puis un ennemi sans intention connue (au tout début d'un combat, avant la première pastille).
- **Attendu** : **une seule** infobulle par ennemi, sur toute la rangée : le libellé (« Attaque Lourde : 14 ») puis sa phrase ; le liseré prend la **couleur de la pastille** (orange, rose, rouge…) ; gelé : liseré **bleu clair** et « Gelé : ne fait rien ce tour ». Un panneau « INTENTIONS ENNEMIES » titré comme avant ; « En attente… » tant qu'aucune intention n'est connue.
- **Ne doit pas changer** : le panneau (position, taille, pastilles compactes) ; la valeur compacte est la valeur **nue** pour une attaque (« 14 »), **signée** pour la Puissance (« +2 »).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T22 — Les cartes du héros : le chemin des cartes ne bouge pas
- **Atteindre la situation** : une run avec chacun des trois héros (Berserker, Mage, Paladin si disponibles), un combat normal, des cartes variées en main (attaque, Armure, soin, pioche, gain de Mana, statut).
- **Faire** : jouer au moins : une attaque seule, une attaque à plusieurs coups, une carte d'Armure, un soin, une pioche, un gain de Mana, une carte qui pose un statut sur l'ennemi, une signature, une carte avec rune ; avec une relique de dégâts et un passif en place.
- **Attendu** : tout se joue **exactement comme en `0.6.2`** : mêmes dégâts (Puissance du héros, Vulnérable, Faiblesse, Foudre), même Armure, mêmes chiffres de coût, critique, charges (Gel, Feu, Foudre), vol de vie (*Transfusion*), écho, perforation, éclaboussure. Les ennemis prennent les dégâts affichés sur la carte.
- **Ne doit pas changer** : tout. La vague n'a pas changé un octet du chemin des cartes (`effect_resolver`, `effects/`, `damage_pipeline`, `run_controller`, `deck_controller` sont intacts).
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T23 — Une run entière joue à l'identique
- **Atteindre la situation** : « JOUER » (run normale, sauvegardée), classe au choix.
- **Faire** : jouer une run de quelques combats : combat, récompense, carte du monde, boutique, événement ; quitter et reprendre (sauvegarde sur la carte du monde).
- **Attendu** : rien ne ressemble à autre chose qu'en `0.6.2` : la run se sauvegarde et se reprend ; un combat contre Slime, Gobelin, Squelette, Orc suit T15 à T17 ; l'XP, l'or et les récompenses (valeurs écrites : Slime 25 XP, 10 or ; Gobelin 35, 12 ; Squelette 50, 15 ; Orc 100, 25) sont les mêmes.
- **Ne doit pas changer** : la sauvegarde (aucune intention n'y figure) ; la carte du monde ; les cadres et décors de la vague 2.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

## T24 — Plus de tirage au hasard d'intention (garde-fou)
- **Atteindre la situation** : un long combat contre chacun des quatre ennemis, en regardant les intentions se succéder.
- **Faire** : sur une dizaine de tours, noter chaque intention annoncée.
- **Attendu** : chaque ennemi suit **exactement son cycle** (Slime, Gobelin : toujours la même attaque ; Squelette : 8, 10, 8, 10… ; Orc : 8, +2, 14, 10, +2, 16…). **Jamais** de Défense, ni de Puissance hors de l'Orc, ni d'attaque à une valeur étrangère. L'ancien tirage (60 % attaque, 25 % Défense, 15 % Puissance) a disparu : un ennemi qui n'a pas de cycle ne fait rien, il ne tire plus.
- **Ne doit pas changer** : le cycle reprend à la première intention après la dernière.
- **Résultat** : ✅ — le 28/11, validé par le propriétaire

---

## Ce qui doit rester inchangé
*Une ligne par chose. À contrôler en passant, pendant les tests ci-dessus ; une différence est un défaut.*
- **Les dégâts que le héros reçoit** : valeur de la pastille, moins l'Armure, plus Vulnérable, moins la Faiblesse de l'ennemi, avec la Foudre notée ; un critique d'ennemi fait plus que la pastille (Slime 5 %, Gobelin 10 %, Squelette 10 %, Orc 15 %).
- **Les PV, XP et or des quatre ennemis** : Slime 18/25/10 ; Gobelin 28/35/12 ; Squelette 22/50/15 ; Orc 50/100/25.
- **Le chemin des cartes du héros** : dégâts, Puissance par coup et orientée, runes, reliques, passifs, écho, perforation, éclaboussure, critique, charges (Gel, Feu, Foudre), vol de vie, coûts, pioche, gain de Mana, soins, signatures et leur évolution.
- **Les textes** : aucune clé de langue (ARB) n'a changé ; les seize textes d'intention (libellés, phrases d'infobulle, phrases de fiche) sont mot pour mot ceux de `0.6.2`.
- **L'animation du héros** : son élan à lui, sur le type de sa carte, inchangé ; rien de la phase ennemie n'y entre.
- **Le panneau des intentions** : une pastille par intention, couleurs et icônes d'avant ; la flèche violette de la Puissance ; barré et grisé quand gelé.
- **Les délais** : 600 / 400 / 200 / 300 ms (T2) ; l'ordre gauche → droite ; l'arrêt si le héros meurt.
- **Le tutoriel** : étapes, textes, légende « < 6 », « 6–11 », « 12–19 », « ≥ 20 ».
- **Le menu de debug** : ses onglets, ses boutons, ses champs ; « Faire apparaitre » donne les quatre ennemis ; seule différence, T4.
- **L'éditeur de contenu** : les autres onglets (Carte, Signature, Relique, Événement, Passif…) comme avant ; l'onglet Ennemi écrit le nouveau format.
- **La sauvegarde et la reprise d'une run**, **les cadres, décors et le plateau de la vague 2**, **la fiche doublée**.
- **Les données** : sous `assets/data`, seuls les quatre `enemies/*/enemy.json` et la note de version ont changé ; `dart run tool/sync_assets.dart --check` passe.

## Défauts trouvés
| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:---:|:---|:---|:---|:---|
