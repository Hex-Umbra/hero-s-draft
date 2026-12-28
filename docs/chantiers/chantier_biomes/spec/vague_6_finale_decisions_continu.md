# Vague 6 — la finale : les décisions prises en continu

> La vague 6 se fait en continu (P12, [README](../README.md) §6.3), au choix du propriétaire le 28/12/2026. Chaque question qui lui revenait a reçu la recommandation de l'agent, appliquée au [fichier de lot](vague_6_finale_lourd_spec.md). Il les juge à la fin et renverse celles qu'il ne veut pas : **à la clôture, le 28/12, M147 à M164 restent à juger**, sauf M155, de lui. Toutes portent la mention **« prise en continu, sur recommandation »**. Écrites le 28/12/2026 ; à reporter au [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3.

## M147 — Le Recommencement commence par Déjà-vu

*Précise M118 et A15.*

- **Question.** Dans quel ordre viennent Encore et Déjà-vu, et que contient « la main du tour précédent » ?
- **Retenu.** Au réveil du boss, d'abord Déjà-vu, puis Encore, et ainsi de suite ; chaque étourdissement remet le compte à zéro. **Encore** : le boss joue son attaque, puis la rejoue aussitôt. **Déjà-vu** : la main piochée au début du tour où il s'annonce revient au début du tour suivant. Une carte épuisée ou sortie des piles manque à l'appel ; la pioche ordinaire comble sa place. Encore ne s'annonce que si une attaque est partie depuis le réveil : un boss resté gelé rejoue Déjà-vu. Si un seuil tombe entre l'annonce et le tour suivant, Déjà-vu n'a pas lieu.
- **Raison.** A15 interdit d'annoncer Encore tant que le boss n'a pas attaqué depuis son réveil : au premier tour, seul Déjà-vu est possible. Le joueur voit sa main en même temps que l'annonce, et peut préparer le tour suivant.
- **Ce que ça change à la difficulté.** La [simulation](vague_6_finale_simulation.py) de M144 faisait commencer par Encore ; elle suit maintenant A15. Rejouée dans l'ordre de A15, à la première finale : un deck moyen gagne 87 fois sur 100 (74 avant), toujours en 15 tours ; un deck fort, toujours ; un deck faible, 1 fois sur 100. À la deuxième finale : 4 pour le moyen, 86 pour le fort.
- **Autres options.** Commencer par Encore, contre A15 ; laisser un trou dans la main pour chaque carte épuisée, plus dur ; donner la main de la fin du tour, presque toujours vide.
- **Renverser.** L'ordre est une liste dans le fichier du boss : une ligne. Le trou dans la main : une condition et un test.

## M148 — Un seuil coupe l'attaque annoncée, sans la perdre

*Précise A15, M116 et M117.*

- **Question.** Que devient l'attaque que le boss annonçait quand un seuil l'étourdit ? Et le reste d'une carte à plusieurs coups ?
- **Retenu.** L'annonce est remplacée par « Étourdi ». Au réveil, le boss annonce **cette même attaque** : les trois signatures gardent leur tour de rôle. Le coup qui franchit le seuil s'arrête un point en dessous et le reste de ses dégâts est perdu ; les coups suivants de la même carte tombent sur le bouclier. Un boss gelé et étourdi passe d'abord son étourdissement, puis son gel.
- **Raison.** Un étourdi qui frappe quand même serait un mensonge à l'écran. Reprendre le même coup évite que la Frappe Téméraire disparaisse des combats où les seuils tombent vite.
- **Autres options.** Passer à l'attaque suivante ; faire payer le gel et l'étourdissement par le même tour.
- **Renverser.** Une ligne du passage de phase, un test.

## M149 — Ce que comptent le score et les statistiques

*Précise M123 et A18.*

- **Question.** Qu'est-ce qu'une élite, un ennemi, un dégât, une minute de jeu, au moment de compter ?
- **Retenu.**
  - **Le score.** Une élite est un nœud gagné : 25 points, et ses ennemis ne rapportent pas 5 points de plus. Un boss est un nœud gagné, en une ou plusieurs parties : 100. Un ennemi ordinaire vaincu : 5. Un invoqué, un petit ou une pièce ne rapportent rien, comme pour l'or. Boss final : 1 000, sans les 100 d'un boss (A18). Boucles osées : 1 000 par boucle accomplie **après la première**.
  - **Les statistiques.** Dégâts infligés : PV et Armure ôtés aux ennemis, poison et feu compris. Dégâts subis : PV perdus en combat ; ceux que le héros paie pour jouer une carte n'y sont pas. Plus gros coup : le plus grand total d'un seul coup. Or gagné : le total des gains, sans soustraire les achats. Durée : le temps passé dans la run, application au premier plan.
  - **Quand.** Depuis le premier combat, dans la run, avec la sauvegarde. Un combat quitté puis rejoué n'est compté qu'une fois.
- **Raison.** Ce qui rapporte de l'or rapporte des points : une règle déjà connue du joueur. Rejouer un combat ne doit pas gonfler un score.
- **Autres options.** Compter chaque invoqué, ce qui paierait la lenteur ; compter les ennemis des élites en plus.
- **Renverser.** Les cinq valeurs sont en donnée ; une règle de compte, un test.

## M150 — L'écran des scores s'arrête à la victoire

*Précise M133 et M143.*

- **Question.** Que montre la vague 6 des trois temps de M123, et quels boutons ?
- **Retenu.** Le premier temps seul : le livre, le héros, ses chiffres, ses lieux, le score. « Le prix » (les fils prennent le héros) et « la suite » (« Il t'attendra… ») arrivent à la vague 7, comme sa fiche le dit. La ligne sous le titre reste : « Le Premier Héros est libre. » Un seul bouton, « Fermer le livre », qui ramène à l'accueil.
- **Raison.** Les deux autres temps racontent la succession, qui n'existe pas encore : le joueur attendrait un boss qui ne viendrait pas.
- **Autres options.** Montrer « le prix » sans « la suite » : une chute sans explication ; garder le bouton « Nouvelle run » de la maquette, contre M143.
- **Renverser.** Deux temps de plus dans l'écran, et les trois images des héros pris, qui ne sont que des esquisses.

## M151 — Quel dialogue, et ce que le jeu retient du boss

*Précise M128 et M138, répond au piège de la fiche 7.*

- **Question.** Si plusieurs dialogues conviennent, lequel ? Et la vague 6 retient-elle qui a gagné ?
- **Retenu.** Dans l'ordre : **l'abandon**, si le combat avait commencé sans finir ; **le premier retour**, si le héros est mort contre lui et ne l'a pas encore entendu ; **« Le secret »**, s'il l'a entendu ou si le joueur a déjà gagné ; sinon **le premier combat**. La mémoire tient hors de la run : défaites, victoires, premier retour entendu, combat ouvert, **classe du dernier vainqueur**. Une nouvelle run referme le combat ouvert sans rien compter. Rien ne montre la classe retenue avant la vague 7.
- **Raison.** L'abandon vient d'avoir lieu : l'ignorer paraîtrait un oubli du boss. Retenir la classe dès maintenant évite qu'une victoire en `0.7.6` soit perdue pour la succession.
- **Autres options.** La défaite avant l'abandon ; faire partir la succession de zéro à la vague 7.
- **Renverser.** L'ordre : une ligne et un test. La classe retenue s'ignore sans rien changer.

## M152 — Le réglage des flashs, position par position

*Répond à M139.*

- **Question.** Que change chaque position ?
- **Retenu.**

| Moment | Normaux | Réduits | Désactivés |
|:---|:---|:---|:---|
| Image d'impact (attaque, sort, transformation) : le décor à l'encre | plein écran | le décor ne change pas | le décor ne change pas |
| Étoile géante de l'image d'impact | touche les quatre bords | à la taille de l'étoile de l'épée | absente |
| Étoile à la pointe de l'épée, qui annonce le coup | telle quelle | inchangée | inchangée, sans scintiller |
| Cinq étoiles de la saisie, une par fil | telles quelles | à 30 % | absentes, le fil se branche |
| Flash blanc (attaque, dernière décharge) | plein écran | voile blanc à 30 %, en fondu de 200 ms | rien |
| Œil du sort (2 × 45 ms) | les deux | la première seule, à 30 % | rien |
| Cinq décharges de la transformation | un éclat chacune | éclats à 30 % | la fissure s'ouvre sans éclat |
| Réveil : arène assombrie et rayons | tels quels | assombrie de moitié, rayons fixes | assombrie de moitié, sans rayon |
| Nimbe du réveil | tel quel | inchangé, il s'ouvre lentement | inchangé |
| Coup reçu par le bouclier : éclat, étincelles, onde | tels quels | éclat à 30 %, étincelles et onde inchangées | sans éclat, l'onde seule |
| Portail : fente blanche, éclatement | tels quels | fente à la couleur du lieu, sans blanc plein | l'ouverture apparaît en fondu, 400 ms |

  Les secousses, la poussière, les bandes d'encre et les durées ne changent pas : aucune n'est un flash. Le réglage part sur « normaux ».
- **Raison.** « Réduits » supprime les renversements noir et blanc, les plus pénibles, et garde le sens du coup ; « désactivés » ne laisse aucun saut de lumière.
- **Autres options.** Partir sur « réduits » ; couper aussi les secousses, qui demanderaient un réglage à elles ; suivre le réglage d'animation du système.
- **Renverser.** Une table de valeurs par position.

## M153 — Le portail est un écran, dans le décor du boss vaincu

*Précise M122, M141 et A17.*

- **Question.** Où se tient le joueur devant les deux ouvertures, et que retrouve-t-il s'il a fermé le jeu ?
- **Retenu.** Après la récompense, l'arène reste, vide d'ennemis, le héros au centre, à sa place de combat, entre les deux ouvertures : c'est un écran à part, au même décor et à la même place, si bien qu'on ne voit pas de changement. Une partie reprise l'ouvre directement, œil des Abysses fermé, ouvertures déjà là. On ne peut pas revenir à la carte du boss ; la pause reste possible, le deck et les reliques se consultent. Le choix est définitif, sans fenêtre de confirmation : l'appui sur mobile est déjà double (A17), et les risques sont affichés. Un niveau gagné contre ce boss se choisit après le portail, sur la carte neuve.
- **Raison.** Rouvrir un combat fini pour y poser deux portails ferait dépendre la reprise d'un combat qui n'existe plus.
- **Autres options.** Garder l'écran de combat ouvert ; demander une confirmation pour le Vide.
- **Renverser.** Une confirmation : une fenêtre et deux textes.

## M154 — Une run de debug voit la fin, mais ne laisse rien

*Précise A14.*

- **Question.** Que voit une run de debug qui gagne, et qu'écrit le journal ?
- **Retenu.** Elle joue tout : scènes, dialogues, scores, avec la mention « Run de debug » sous le score. Elle n'écrit ni défaite, ni victoire, ni combat ouvert, et n'efface aucune partie. Le menu de debug choisit le dialogue et ouvre directement le portail, le Vide, le boss final et les scores. **Le journal** gagne une fin `won`, avec le score et les statistiques, et un choix `loop` : continuer ou entrer. À l'égalité (M142), une seule fin, `won`.
- **Raison.** Le propriétaire teste par le menu de debug : il doit pouvoir voir chaque dialogue sans mourir trois fois.
- **Autres options.** Renvoyer une run de debug à l'accueil, sans écran.
- **Renverser.** La mention et les boutons sont indépendants.

## M155 — La police du jeu partout, sans famille embarquée

*Précise M123 et M129. **Tranchée par le propriétaire le 28/12/2026** ; elle remplace la recommandation, qui embarquait les quatre familles des maquettes.*

- **Question.** Quelles lettres pour les dialogues et le livre des scores ?
- **Retenu.** Pour le moment, celles que Flutter fournit, comme dans le reste du jeu. Aucun téléchargement, aucun changement de police.
- **Écart avec les maquettes, voulu.** Elles emploient IM Fell English, Grenze Gotisch, Grenze et Caveat : la taille, la graisse et la place restent les leurs, le dessin des lettres non.
- **Renverser.** Une ligne par style dans `AppFonts`, et les fichiers avec leur licence.

## M156 — Les mots qui manquaient

*Complète M118, M139, M145 et M146.*

- **Question.** Quels textes, en français et en anglais, pour ce que les maquettes ne nomment pas ?
- **Retenu.**

| Où | Français | Anglais |
|:---|:---|:---|
| Le lieu | Le Vide | The Void |
| Le boss, sans article (M49) ; l'article reste dans les phrases | Premier Héros | First Hero |
| Bouclier | Protégé : rien ne le blesse tant qu'un autre ennemi est debout. | Shielded: nothing can hurt him while another enemy stands. |
| Étourdi | Étourdi : il ne fait rien ce tour-ci. | Stunned: he does nothing this turn. |
| Encore | Encore : il jouera son attaque deux fois. S'il est gelé, il ne joue rien. | Again: he will play his attack twice. If frozen, he does nothing. |
| Déjà-vu | Déjà-vu : au prochain tour, tu reprends la main de ce tour. Les cartes épuisées sont remplacées. S'il est étourdi d'ici là, rien ne revient. | Déjà vu: next turn, you draw this turn's hand again. Exhausted cards are replaced. If he is stunned before then, nothing comes back. |
| Réglage | Flashs : désactivés, réduits, normaux | Flashes: off, reduced, normal |
| Scores | Tu sors de la boucle · Fermer le livre | You leave the loop · Close the book |
| Dialogue | Passer | Skip |

- **Raison.** Chaque infobulle dit aussi ce qui arrive quand l'action échoue.
- **Autres options.** « Encore » en « Once More » ; un nom propre au bouclier.
- **Renverser.** Des chaînes, sans code.

## M157 — Le bouclier arrête aussi l'aide

*Précise M116 et M118.*

- **Question.** Un invoqué qui soigne ou renforce ses alliés, comme le Chaman orc, le Diablotin ou la Stèle éveillée, peut-il aider le boss ?
- **Retenu.** Non. Tant qu'un autre ennemi est debout, le boss ne reçoit d'eux ni soin, ni Puissance, ni Armure, et aucun soutien ne le vise.
- **Raison.** M118 dit que le boss ne récupère jamais de PV : un Chaman orc tiré à un seuil l'aurait soigné. La simulation de M144 ne compte pas non plus ces aides pour lui.
- **Autres options.** Interdire le seul soin, et laisser la Puissance et l'Armure ; retirer les soutiens du tirage, contre M135, qui veut la chance pure.
- **Renverser.** Une condition, à un seul endroit, et deux tests.

## M158 — La vague garde son fichier de lot, malgré trois constats bloquants

*Décision de méthode.*

- **Question.** Le vérificateur a rendu trois constats bloquants. Le filet du bestiaire (§6.6) en admet deux ; au-delà, le propriétaire choisit entre le fichier de lot et l'ancien cycle, spec puis plan.
- **Retenu.** Rester sur le fichier de lot. Les trois se corrigent en une ligne chacun : l'aide au boss (M157), la place du héros devant le portail, l'image du héros au livre des scores.
- **Raison.** Aucun ne touche à la structure du lot. Réécrire une spec et un plan ferait relire les mêmes décisions sans en changer une.
- **Autres options.** Basculer sur l'ancien cycle ; un second tour de vérification.
- **Renverser.** Possible tant que l'implémentation n'est pas avancée : le lot se découpe alors en spec et plan.

## M159 — Une ombre tirée sous son tier naturel

*Précise M121 et M145. Rendue par l'implémentation (T2).*

- **Question.** Toutes les ombres répondent à chaque tier voulu. Que vaut le Noyé, de tier 5, quand la rencontre en demande un de tier 4 ?
- **Retenu.** Ses valeurs écrites, sans promotion ni affaiblissement, et la force du tier voulu : environ 6 % de moins qu'à son propre tier.
- **Raison.** Le budget de la rencontre reste celui du tier demandé, et une ombre n'est jamais une version diminuée d'elle-même.
- **Autres options.** La compter à son tier naturel : la rencontre serait un peu plus dure que ses voisines du même étage.
- **Renverser.** Une ligne au calcul de la force.

## M160 — Les flashs réduits, une seule règle pour toutes les scènes

*Précise M152. Rendue par l'implémentation (T9).*

- **Question.** Les éclats sont dessinés dans les images du boss. Comment les affaiblir ou les ôter, scène par scène ?
- **Retenu.** Chaque plage à éclats a une seconde version, sans éclat. Désactivés : cette version seule, sans encre, le voile sombre divisé par deux. Réduits : la même chose, avec la version normale posée dessus à 30 %, sauf pendant les images d'impact, de flash et le second œil ; le voile blanc de 200 ms reste.
- **Ce que cela change au tableau de M152.** En réduits, les rayons du réveil tournent encore, à 30 % ; l'étoile de l'épée ne scintille presque plus. En désactivés, le coup reçu par le bouclier garde ses étincelles. Le flash de la chute finale suit la même règle.
- **Raison.** Aucun saut de lumière ne revient, et une règle vaut pour les 22 scènes. Le poids monte de 2,9 Mo, à 14,5 Mo.
- **Autres options.** Une troisième version de chaque plage, fidèle au tableau à la lettre : environ 3 Mo de plus.
- **Renverser.** Réexporter les plages concernées ; l'outil est au dépôt.

## M161 — Quatre détails des statistiques

*Précise M149. Rendue par l'implémentation (T4).*

- **Question.** Que comptent exactement le plus gros coup, la durée, l'or gagné et les cartes jouées ?
- **Retenu.**
  - **Plus gros coup** : ce qui est vraiment ôté à un ennemi, sans l'excédent. Une vague de Feu compte comme un seul coup.
  - **Durée** : elle s'arrête quand l'application n'est plus active. Sur PC, une fenêtre visible derrière une autre ne compte pas.
  - **Or gagné** : l'or repris à un voleur n'est pas un gain, c'était déjà celui du héros.
  - **Cartes jouées** : les signatures comptent.
- **Raison.** Chaque ligne du livre dit ce que le joueur a fait, sans gonfler.
- **Autres options.** Compter l'excédent, qui ferait d'un petit ennemi achevé le record de la run ; compter l'or rendu.
- **Renverser.** Une règle de compte chacune, un test. Aucune n'entre dans le score.

## M162 — Le gel pendant Encore, et l'infobulle du boss final

*Précise M147 et M156. Rendue par l'implémentation (T6, T7).*

- **Question.** Que devient Encore si le boss est gelé ce tour-là ? Et que dit la carte au survol du boss final ?
- **Retenu.** Gelé, il perd Encore, et c'est Déjà-vu qui s'annonce ensuite. Gelé pendant Déjà-vu, il rend quand même la main : seul l'étourdissement l'annule. L'infobulle : « Le dernier combat. Bats-le, et tu sors de la boucle. » / « The last fight. Beat him, and you leave the loop. »
- **Raison.** Le gel fait déjà avancer le cycle des attaques : l'acte perdu suit la même règle, et le Mage y gagne une vraie réponse. L'infobulle dit l'enjeu, sans récompense à annoncer.
- **Autres options.** Garder Encore pour le tour d'après ; annuler aussi Déjà-vu par le gel.
- **Renverser.** Une condition et un test ; une chaîne.

## M163 — Ce que l'implémentation a tranché à l'écran et au combat

*Précise M117, M132, M150 et M153. Rendue par l'implémentation (T6, T10, T11, T12).*

- **Question.** Six détails visibles que ni le lot ni les maquettes ne nomment.
- **Retenu.**
  - **Deux seuils franchis dans le même tour** : un seul tour d'étourdissement, pas deux.
  - **Au portail**, rien ne se choisit avant que les deux ouvertures soient faites, environ 2,1 s. Un fondu de 0,4 s relie ensuite le lieu à sa carte.
  - **Fenêtre plus haute que large** : les ouvertures se resserrent ; une longue plaque peut couvrir en partie le héros.
  - **Écran plus large que 16:9** : les images plein écran du boss s'arrêtent aux bords de l'arène, et les fils s'écartent un peu de la fissure.
  - **Encore et Déjà-vu** ont chacun leur pastille mauve : une flèche de reprise, une horloge à rebours.
  - **Le livre des scores** nomme les lieux avec leur article, et la musique du combat continue jusqu'à l'accueil.
- **Raison.** Un appui pressé ne doit pas décider d'un choix définitif ; le reste suit ce que le jeu fait déjà.
- **Autres options.** Un étourdissement par seuil, qui donnerait deux tours gratuits aux decks les plus forts ; des images plus larges pour les écrans 21:9, à redessiner.
- **Renverser.** Une valeur ou une chaîne chacune, sauf l'écran large, qui demande de nouvelles images.

## M164 — Pas de pause pendant l'ouverture et la fin

*Précise M137. Rendue par l'implémentation (T14).*

- **Question.** Le menu de pause s'ouvre-t-il pendant les deux scènes du boss final ?
- **Retenu.** Non. « Passer » saute le dialogue ; la transformation, environ 16 s, se joue entière à chaque combat (M137). Fermer le jeu pendant l'ouverture compte comme un abandon ; pendant la fin, la victoire est acquise.
- **Raison.** Le joueur est sans prise pendant la scène, comme sur la maquette, et une pause au milieu laisserait les images et les mots décalés.
- **Autres options.** Une pause qui fige la scène ; « Passer » qui saute aussi la transformation après la première fois.
- **Renverser.** La seconde option est simple : une condition sur la mémoire du boss. La première demande d'arrêter l'horloge des scènes.

## M165 — L'appel d'ouverture n'étourdit pas le boss

*Amende M117. **Du propriétaire**, en testant la vague, le 28/12 : à ne pas juger.*

- **Constat.** Le boss était étourdi dès le premier tour : le jeu suivait M117, où chaque invocation l'étourdit, celle de l'ouverture comprise.
- **Retenu.** Seul un seuil franchi l'étourdit, un tour à chacun des quatre (confirmé par lui). À l'ouverture, ses deux invoqués arrivent et le protègent, et il joue dès le premier tour : son premier coup, avec Déjà-vu (M147).
- **Renverser.** Une ligne à la racine de son fichier, `"stun": 1`.
