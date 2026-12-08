# Suivi des vagues — Le bestiaire

**Chantier** : donner au jeu des ennemis qui se lisent mieux et qui se servent enfin de ses systèmes — P-05 dans `docs/ROADMAP.md`
**Versions** : de `0.6.1` à `0.7.0`
**Ouvert le** : 21/11/2026
**Avancement** : 7 vagues livrées sur 10, la troisième et la quatrième en deux parties — dernière : vague 7, la difficulté retravaillée, le 08/12/2026
**Ce qui fait foi techniquement** : le [chantier du bestiaire](../chantier_bestiaire/README.md) tient le journal de chaque vague ; les décisions de conception sont dans le [cadrage](../possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), §1
**Modèle** : [`_modele_suivi.md`](_modele_suivi.md)

---

## Le chantier en quelques lignes

Pendant les cinq premiers actes, le joueur ne croise que deux ennemis, le Slime et le Gobelin, qui répètent la même attaque. Aucun ennemi ne pose de Gel, de Feu, de Foudre ni de Poison sur le héros, alors que le jeu sait le faire. Et ce qu'un ennemi s'apprête à faire, ce qu'il porte comme bonus ou comme altération, se lit mal à l'écran.

Le chantier commence par l'écran : une première vague refait ce que le joueur voit d'un ennemi en combat, sans rien changer à ce que les ennemis font. Les vagues suivantes, qui ne sont pas encore ouvertes, donneront d'abord aux ennemis un cadre qui dit leur rang, un fond et une salle de combat redessinée ; puis des ennemis qui frappent avec les mêmes effets que les cartes, des familles reconnaissables, et une meute de rats menée par un chef qui appelle les siens. Le programme a été revu le 23/11 : après les trois premiers rangs d'ennemis, une vague retravaillera la difficulté du jeu, sur ce que les nouveaux ennemis auront montré en partie ; viendront ensuite les ennemis les plus hauts, puis de vrais boss.

---

## Vague 1 — version `0.6.1` — Ce qu'on voit d'un ennemi

*Livrée le 22/11/2026.*

**Pourquoi cette vague.** Ce qu'un ennemi s'apprêtait à faire se lisait dans un panneau encombré de ses PV, que sa carte affichait déjà. Au-dessus de sa carte, un petit badge serrait trois chiffres — sa Puissance, son armure, ses PV — et sa barre de vie n'occupait qu'une moitié de la carte. Ses bonus et ses altérations tenaient en icônes sans nom : pour savoir ce qu'était l'une d'elles et combien de tours elle durait, il fallait le deviner. Avant d'ajouter des ennemis qui posent du Gel, du Feu ou du Poison, il fallait que l'écran sache les montrer.

**Ce qu'elle apporte au jeu.** Le panneau des intentions ennemies tient en trois colonnes : le niveau, écrit « Niv. 1 », le nom, puis une pastille qui dit ce que l'ennemi va faire ; passer la souris dessus le dit en une phrase. Au-dessus de chaque ennemi il ne reste qu'une barre de PV, à la largeur de sa carte. De part et d'autre des cartes, celles des ennemis comme celle du héros, deux languettes rangent les bonus à gauche et les altérations et les charges à droite ; à la souris, survoler la carte les déroule pour lire le nom, la valeur et la durée de chacune. Et toucher un ennemi quand aucune carte n'est sélectionnée ouvre sa fiche : sa carte s'agrandit, le reste du plateau s'estompe, et tout ce qu'on sait de lui s'écrit à côté — ses PV, son armure, sa Puissance, ce qu'il prépare, ses bonus, ses altérations. La Puissance d'un ennemi ne s'affiche plus au-dessus de sa carte : elle se lit dans sa fiche. Le tutoriel suit. Rien ne change à ce que les ennemis font. Une chose reste en attente : la barre sait montrer l'armure d'un ennemi, par un voile bleu qui recule à mesure qu'on l'entame, mais aucun ennemi du jeu ne gagne encore d'armure — ce voile ne se verra qu'avec les ennemis à venir. Après le test, une précision dans la fiche : sous chaque bonus, altération et charge, une phrase dit d'un coup d'œil ce qu'il fait — le Gel au seuil fait perdre son action suivante, le Feu explose sur les voisins. La vague emporte enfin une correction : un combat gagné pendant le tour des ennemis ne rouvre plus de tour.

---

## Vague 2 — version `0.6.2` — Les ennemis dans leur cadre

*Livrée le 25/11/2026.*

**Pourquoi cette vague.** Les ennemis s'affichaient comme de grandes cartes peintes, toutes de la même taille, et rien ne disait d'un coup d'œil lequel était le plus dangereux. Le combat se jouait devant une image de donjon étirée à la taille de l'écran, et le plateau rétrécissait peu à peu quand les ennemis devenaient nombreux, si bien que leurs dessins perdaient leur netteté. Les ennemis à venir sont dessinés en pixel art, à une taille précise : avant de les faire entrer, il fallait leur préparer le cadre, l'échelle et le décor sur lesquels ils seront jugés.

**Ce qu'elle apporte au jeu.** Chaque ennemi est désormais posé dans un cadre de ronce d'encre, ajouré, dont les gemmes disent le rang : un cadre plus grand et plus orné pour un ennemi plus redoutable, et le même pour un boss que pour un ennemi de son rang. L'illustration des quatre ennemis d'aujourd'hui est recadrée dans la fenêtre du cadre, en attendant leurs nouveaux dessins. Le combat se joue devant une forêt, et le plateau ne rétrécit plus : la taille des ennemis suit celle de l'écran, comme celle du héros, et reste nette dans la plupart des cas — après les premiers tests, où les ennemis paraissaient trop petits sur un grand écran haute définition. Pour qu'ils soient un peu plus grands et tiennent encore à six, leurs places se resserrent : les languettes de deux voisins peuvent se chevaucher, et c'est celle du dessus qui répond au pointeur ; après un dernier test, les languettes sont réduites d'un quart, et sur un petit écran la rangée descend pour ne plus passer sous la barre du haut. La barre de vie, les bonus et les altérations se rangent autour de l'illustration ; un contour cyan entoure les ennemis qu'on peut viser, un contour ambre celui qu'on a choisi, et le liseré blanc des ennemis au repos disparaît. La fiche d'un ennemi double sa carte, et se décale pour rester entière près du bord de l'écran. Sous Windows, le jeu s'ouvre en plein écran fenêtré. Une chose reste en attente : chaque ennemi reçoit aussi un fond de forêt derrière son illustration, mais les peintures d'aujourd'hui le couvrent entièrement ; il ne se verra qu'avec les ennemis redessinés. Les autres écrans, le repos, la boutique, les événements, gardent leur fond d'aujourd'hui. Rien ne change à ce que les ennemis font.

---

## Vague 3 — version `0.6.3` — Les ennemis parlent la langue des cartes

*Livrée le 27/11/2026.*

**Pourquoi cette vague.** Jusqu'ici, un ennemi ne savait faire que trois choses, attaquer, se protéger ou gagner de la Puissance, et chacune était écrite à part, dans une forme que les cartes du héros n'utilisaient pas. Les ennemis à venir doivent empoisonner, geler, brûler, voler de l'or ou riposter, alors que tous ces effets existent déjà pour les cartes. Les leur écrire un par un, ennemi par ennemi, aurait doublé le travail et les risques d'écart. Avant de faire entrer les nouveaux ennemis du premier rang, il fallait donc que les ennemis parlent la même langue que les cartes.

**Ce qu'elle apporte au jeu.** Rien qui se voie en combat, et c'est voulu. Le Slime, le Gobelin, le Squelette et l'Orc attaquent, se renforcent et annoncent leurs intentions exactement comme avant : mêmes dégâts, même Puissance, mêmes pastilles, mêmes phrases, en français comme en anglais, et le tour des ennemis garde son rythme et ses animations. Ce qui change est en coulisses : ce qu'un ennemi va faire s'écrit désormais comme l'effet d'une carte, et son tour suit un ordre réglé une fois pour toutes, si bien que les prochains ennemis n'auront qu'à choisir leurs effets. Une seule petite différence touche un outil de test, et non le jeu : un ennemi supprimé pendant le tour des ennemis par le menu de développement ne s'élance plus avant de disparaître. Les ennemis qui empoisonnent, gèlent, brûlent ou volent arrivent avec la vague suivante, dès que leurs dessins seront prêts.

---

## Vague 3 bis — version `0.6.3` — Les ennemis entrent en scène

*Livrée le 30/11/2026.*

**Pourquoi cette vague.** Les ennemis se tenaient en rang, chacun dans un cadre de ronce, devant un fond de forêt qui se répétait derrière lui ; et autour du plateau, l'écran du combat était tenu par des panneaux : celui des intentions en bas à droite, celui des effets du héros, une bande pour les signatures, un bandeau pour le mana. Les nouveaux dessins des ennemis, en pixel art, se lisent mieux posés directement sur le décor que dans une fenêtre. Avant d'en faire entrer de nouveaux, avec le premier rang et ses rats qui viennent par deux, il fallait leur donner leur vraie place une fois pour toutes, pour que chaque nouveau dessin soit jugé dans la scène qui sera la sienne.

**Ce qu'elle apporte au jeu.** Les ennemis sont posés sur le sol d'une clairière de pins, en arc autour du héros, les plus proches au premier plan, sans cadre ni fond ; l'arc se resserre quand ils sont nombreux, et les réduit ensemble s'ils ne tiennent pas. Au-dessus de chacun, on lit ce qu'il prépare, sa barre de vie frappée de l'écusson et des gemmes de son rang, et jusqu'à trois de ses statuts, le reste au survol. Le Slime, le Gobelin, le Squelette et l'Orc sont redessinés, comme les trois héros, le Paladin, la Mage et le Berserker, à la même échelle qu'eux. Le contour qui montre une cible suit la silhouette de l'ennemi. Ouvrir la fiche d'un ennemi le fait grandir sur place, sous un voile qui estompe la scène, et le héros a désormais la sienne : un toucher sur lui la montre, ses PV, son armure, sa Puissance, ses effets et l'état de ses signatures. L'écran perd ses panneaux : l'orbe du mana est en bas à gauche, le sceau de fin de tour en bas à droite sous le numéro du tour, la pioche et la défausse dans les coins, les signatures deviennent deux médaillons de part et d'autre du héros, et sa barre de vie passe au-dessus de sa tête. Au repos, la main se range à moitié sous l'écran ; elle remonte quand la souris la survole ou qu'un doigt touche une de ses cartes, et le premier toucher ne joue rien. Le tutoriel est redessiné pour cette scène. Rien ne change à ce que les ennemis font. Les autres décors de combat, le cimetière et le donjon, attendent les lieux, après la version du tier boss.

**Après les tests.** Le propriétaire a joué les 46 tests de la vague le 30/11 et les a tous validés. Deux retouches en sont sorties : une carte survolée qui disparaissait sous l'écran quand on quittait la main est corrigée, et la main au repos est agrandie, ses cartes à peine réduites pour rester lisibles — sur une fenêtre basse, la carte du milieu passe devant les pieds du héros, pour que le dessin reste net.

---

## Vague 4 — version `0.6.4` — Le premier rang des ennemis

*Livrée le 01/12/2026.*

**Pourquoi cette vague.** Pendant les cinq premiers actes, le joueur ne croisait que le Slime et le Gobelin, qui répétaient la même attaque. Les cartes du héros savaient empoisonner, geler, brûler, électriser ou voler de la vie ; aucun ennemi ne le faisait. Maintenant que les ennemis parlent la langue des cartes et qu'ils ont leur place sur la scène, le premier rang peut se peupler : chaque nouvel ennemi apporte le mécanisme qui le distingue, et ce mécanisme ne se construit qu'avec lui.

**Ce qu'elle apporte au jeu.** Sept ennemis neufs entrent dès le premier acte. Le Rat, plus petit, ne prend qu'une demi-place : deux rats peuvent tenir la place d'un seul ennemi. Les Slimes de givre, de braise et d'orage posent du Gel, du Feu ou de la Foudre en frappant, et une fois sur deux rendent la pareille à celui qui les frappe — « Riposte ! ». L'Araignée venimeuse empoisonne pour trois tours, le Corbeau charognard se soigne de la moitié des PV qu'il fait perdre, et le Kobold éclaireur esquive un coup sur cinq — « Esquive ! » ; un coup esquivé ne pose rien de ce qui le suit, et ne ricoche pas. Le Gobelin, lui, vole 5 or par coup, et l'or volé est perdu ; il est désormais plus cher à faire entrer dans un combat, si bien qu'il ne sort plus au premier acte pour la Mage et le Berserker. Le Slime et le Gobelin sont redessinés. On lit le trait d'un ennemi, son esquive ou sa riposte, en tête de ses statuts, et sa fiche lui donne une section à part ; l'infobulle dit toute l'attaque en une phrase. Les doses restent faibles : une charge posée par coup gèle rarement le héros, et la Foudre qu'une riposte charge pendant son tour retombe avant que les ennemis frappent. La difficulté qui en découle, les ennemis neufs payés selon la formule d'aujourd'hui, se reprend après le troisième rang.

## Vague 4 bis — version `0.6.4` — Un seul écran pour choisir son héros

*Livrée le 02/12/2026.*

**Pourquoi cette vague.** Commencer une partie demandait de passer par deux écrans. Sur le premier, on choisissait la classe sur de grandes cartes, et il fallait déplier ses passifs pour les lire. Sur le second, on composait son deck sur toute la largeur, sans plus voir le héros. Les héros venaient d'être redessinés pour le combat, et ces écrans montraient encore leurs anciennes illustrations. Ce n'est pas du bestiaire : le propriétaire a voulu que ce nouvel écran sorte avec la même version que le premier rang des ennemis.

**Ce qu'elle apporte au jeu.** Un seul écran suffit maintenant pour commencer une partie. Les classes sont listées à gauche, chacune avec un médaillon tiré de son sprite. Au centre, le héros choisi apparaît en pied, tel qu'il se tient en combat. On y voit ses statistiques en petites cartes et ses trois passifs côte à côte. Chaque passif dit quand il agit, sa valeur avec la Maîtrise de la classe et le nombre de cartes de son lot. Les signatures suivent, en tableau : coût, recharge, effet. À droite, on compose le deck sans changer d'écran : cocher un passif montre aussitôt ses cartes, et on en prend deux, plus trois neutres. Changer de passif ou de classe retire les cartes de l'ancien lot et garde les neutres. Sur une fenêtre étroite ou un téléphone, les trois colonnes s'empilent en une page qui défile, avec le bouton d'entrée toujours en bas. Le tutoriel garde ses propres écrans. Un défaut reste à trancher au test : dans la colonne du deck, les cartes sont étroites, et le titre d'une carte longue passe sous son coût.

## Vague 5 — version `0.6.5` — Le deuxième rang des ennemis

*Livrée le 04/12/2026.*

**Pourquoi cette vague.** À partir du sixième acte, le seul ennemi nouveau était le Squelette, qui frappait sans rien poser. Le premier rang avait appris aux ennemis à empoisonner, geler ou esquiver ; il leur manquait encore de quoi changer la façon de jouer un tour : frapper plusieurs fois, ronger l'armure, affaiblir le héros, appeler du renfort, hésiter entre deux attaques. Chacun de ces gestes ne se construit qu'avec l'ennemi qui s'en sert, et le deuxième rang en a besoin pour se distinguer du premier.

**Ce qu'elle apporte au jeu.** Six ennemis neufs entrent à partir de l'acte 6, aux côtés du Squelette redessiné. Le Rat alpha appelle ses rats un à un, deux au plus, qui surgissent à ses côtés et font glisser leurs voisins sur l'arc ; tant qu'il vit, sa meute les rend plus forts, et lui avec, mais un rat appelé ne rapporte ni expérience ni or. Le Loup des ombres mord deux fois de suite ou frappe d'un seul croc, sans qu'on sache lequel avant son annonce, et sa fiche dit ses chances. Le Voleur des cryptes brise jusqu'à 8 points d'Armure sans toucher aux PV, le Golem d'argile se cuirasse un tour sur deux, la Harpie rend Vulnérable, le Zombie enragé empoisonne à chaque morsure, et le Squelette pose désormais une Faiblesse. L'Armure d'un ennemi ne s'accumule plus : elle retombe au début de son tour. Un statut dure enfin le nombre de tours qu'il annonce, même posé pendant le tour des ennemis, si bien que la Puissance de Ferveur sert deux tours au lieu d'un. Les ennemis plus durs, des actes suivants, et la reprise de la difficulté viennent avec les rangs suivants.

**Après les tests.** Une retouche, le 04/12, sur le premier constat du propriétaire : quand un rat appelé portait les ennemis à six, tout le groupe se tassait au centre de l'écran. Désormais, l'arc garde ses bords et seuls les voisins glissent pour faire place au nouveau venu ; les ennemis ne se rangent côte à côte que s'ils ne tiennent vraiment plus sur l'arc.

## Vague 6 — version `0.6.6` — Le troisième rang des ennemis

*Livrée le 05/12/2026.*

**Pourquoi cette vague.** À partir du onzième acte, le joueur ne retrouvait que l'Orc Furieux, qui suivait le même cycle d'un bout à l'autre du combat. Un ennemi ne changeait jamais de comportement, quelle que soit la façon dont le combat tournait, et aucun ne savait passer au travers de l'Armure du héros. Le deuxième rang avait appris aux ennemis à appeler du renfort et à hésiter entre deux attaques ; le troisième peut maintenant leur apprendre à changer quand ils faiblissent. C'est aussi ce que les boss, plus tard, attendent : plusieurs visages au cours d'un même combat.

**Ce qu'elle apporte au jeu.** Six ennemis neufs entrent à partir de l'acte 11, aux côtés de l'Orc Furieux, redessiné et plus grand. L'Ogre bourrin et la Gargouille animée changent sous la moitié de leurs PV : une encoche marque ce seuil sur leur barre de vie, et leur fiche dit d'avance ce qui vient. Quand le seuil tombe, l'Ogre crie « 💢 Rage ! » et frappe plus fort ; la Gargouille, jusque-là immobile derrière son Armure, crie « 👁️ Éveil ! », se dresse sous une autre apparence et griffe deux fois par tour. Une icône sous la barre rappelle l'état. L'attaque déjà annoncée se joue toujours : le changement ne commence qu'à l'annonce suivante, et un coup qui tue n'en déclenche aucun. Le Nécromancien novice relève un Squelette à la fois et, tant que le sien tient debout, frappe d'un Trait d'ombre. Le Chevalier déchu se cuirasse puis porte une Frappe perçante, annoncée par une nouvelle pastille, « Attaque perçante » : elle ignore toute l'Armure du héros sans l'user. La Squelette faucheuse affaiblit avant de faucher plus fort, et la Sorcière des marais alterne Poison et Gel. La reprise de la difficulté, pour les trois premiers rangs ensemble, est la vague suivante.

## Vague 7 — version `0.6.7` — La difficulté retravaillée

*Livrée le 08/12/2026.*

**Pourquoi cette vague.** La force d'un ennemi venait jusque-là d'un niveau qui suivait celui du héros : plus le joueur montait, plus tout montait avec lui, et les combats ordinaires de fin de partie devenaient écrasants. Les ennemis d'un rang ancien restaient aussi fréquents à l'acte 20 qu'à leur arrivée, si bien que le bestiaire ne se renouvelait pas. Et une élite n'était qu'un combat ordinaire un peu plus fort, sans figure pour le mener. Les trois premiers rangs d'ennemis étant joués, c'est le moment de reprendre la difficulté pour eux, avant que les quatrième et cinquième rangs ne s'y ajoutent.

**Ce qu'elle apporte au jeu.** La force d'un combat ne dépend plus que de l'acte et du type de combat — ordinaire, élite ou boss. Le nombre d'ennemis varie d'un combat à l'autre, et les ennemis d'un rang ancien se raréfient à mesure que les plus récents arrivent. Les cinq premiers actes gardent à peu près la menace d'avant, et les combats ordinaires restent raisonnables en fin de partie. Les effets des ennemis suivent leur force : les dégâts, l'Armure, le vol de vie, le Poison et la Brûlure grandissent avec elle ; les charges de Gel et de Foudre, la durée de la Faiblesse et de la Vulnérabilité, et la Puissance grandissent plus doucement. L'expérience et l'or d'un combat suivent sa difficulté, et le héros gagne environ deux niveaux par acte, au-delà de l'acte 15 compris. Chaque élite a maintenant son champion : à l'ouverture, une couronne et une aura dorées passent d'un ennemi à l'autre, ralentissent et s'arrêtent sur l'un d'eux, tiré au hasard, qui rejoint le milieu de l'arène et grandit un peu. Il porte une barre de vie cerclée d'or et une couronne 👑, et sa vraie force n'apparaît qu'au moment où il grandit ; une élite d'un seul ennemi reçoit la couronne d'emblée. Pendant ce tirage, le joueur ne peut pas agir. La fiche d'un ennemi n'affiche plus de niveau, et une carte ne se glisse plus pendant le tour des ennemis. Les champions n'ont pas encore de pouvoirs propres, et le boss reste un seul ennemi jusqu'à la vague des boss.
