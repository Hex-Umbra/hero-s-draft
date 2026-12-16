import 'tutorial_step.dart';

const List<TutorialStep> kTutorialSteps = [
  TutorialStep(
    titleEn: 'Welcome to Hero\'s Draft!',
    titleFr: 'Bienvenue dans Hero\'s Draft !',
    bodyEn:
        'Hero\'s Draft is a turn-based roguelike card game. Your objective is to build a powerful deck, draft unique bonuses upon level up, and defeat enemies as you climb the dangerous world map.',
    bodyFr:
        'Hero\'s Draft est un jeu de cartes roguelike au tour par tour. Votre objectif est de construire un deck puissant, de drafter des bonus uniques lors de vos passages de niveaux et de vaincre les ennemis en parcourant la carte du monde.',
    type: TutorialStepType.welcome,
  ),
  TutorialStep(
    titleEn: 'Choose Your Class',
    titleFr: 'Choisissez votre classe',
    bodyEn:
        'Every run starts here. The three classes differ by their health pool, '
        'by what their Might strengthens, and — above all — by their passive: '
        'it sets the style of your run, and each passive has its own set of '
        'cards.\n\n'
        'Choose a class, then tap a passive to keep it. The rest of this '
        'tutorial will use both.',
    bodyFr:
        'Toute partie commence ici. Les trois classes se distinguent par leurs '
        'points de vie, par ce que renforce leur Puissance, et surtout par leur '
        'passif : c\'est lui qui donne son style à la partie, et chaque passif '
        'a son propre lot de cartes.\n\n'
        'Choisissez une classe, puis touchez un passif pour le retenir. La '
        'suite de ce tutoriel s\'appuiera sur les deux.',
    type: TutorialStepType.classChoice,
  ),
  TutorialStep(
    titleEn: 'Your Starting Deck',
    titleFr: 'Votre deck de départ',
    bodyEn:
        'Pick 2 cards from your passive\'s set and 3 neutral cards: they form '
        'your starting deck, the one you will play the rest of the tutorial '
        'with.\n\n'
        'Your class also brings its two **signatures**, which are not cards: '
        'never drawn, they never merge. In combat they wait as medallions on '
        'either side of your Hero, from the first turn; playing a signature '
        'costs Mana, then it recharges for a few turns before it comes back.',
    bodyFr:
        'Choisissez 2 cartes du lot de votre passif et 3 cartes neutres : '
        'elles forment votre deck de départ, celui avec lequel vous jouerez le '
        'reste du tutoriel.\n\n'
        'Votre classe apporte en plus ses deux **signatures**, qui ne sont pas '
        'des cartes : jamais piochées, elles ne fusionnent pas. En combat, elles '
        'vous attendent en médaillons de part et d\'autre de votre Héros, dès le '
        'premier tour ; jouer une signature coûte du Mana, puis elle se recharge '
        'quelques tours avant de revenir.',
    type: TutorialStepType.starterDeck,
  ),
  TutorialStep(
    titleEn: 'The World Map',
    titleFr: 'La Carte du Monde',
    bodyEn:
        'Your journey climbs a map of ten floors, two to five nodes each. You '
        'start at the bottom and choose your path upward.\n\n'
        '**Touching a node commits you to it immediately** — there is no '
        'preview and no confirmation. Read the legend before you touch.\n\n'
        'The layout is not fully random: floor 1 is always a fight, floor 6 '
        'narrows to a single Elite you cannot avoid, floor 9 is a guaranteed '
        'Rest, and the summit offers three Bosses side by side.',
    bodyFr:
        'Votre voyage gravit une carte de dix planchers, de deux à cinq nœuds '
        'chacun. Vous partez du bas et choisissez votre chemin vers le haut.\n\n'
        '**Toucher un nœud vous y engage immédiatement** — aucun aperçu, aucune '
        'confirmation. Lisez la légende avant de toucher.\n\n'
        'Le tracé n\'est pas entièrement aléatoire : le plancher 1 est toujours '
        'un combat, le plancher 6 se resserre sur une Élite unique qu\'on ne '
        'peut éviter, le plancher 9 est un Repos garanti, et le sommet propose '
        'trois Boss côte à côte.',
    type: TutorialStepType.map,
  ),
  TutorialStep(
    titleEn: 'Types of Encounters',
    titleFr: 'Types de Rencontres',
    bodyEn:
        'Eight kinds of node share the map:\n'
        '• ⚔️ Combat: a standard fight, for gold, XP and a card.\n'
        '• 👑 Elite: a hard fight that rewards a Relic and a card — sometimes '
        'two.\n'
        '• 🏪 Shop: buy cards, reroll the stock, buy a potion, purge a card, '
        'expand the stock, clone a card or buy a copy of one of yours. No '
        'relics.\n'
        '• 🏕️ Rest: heal 30% of your max HP, raise a rune by one level for '
        'gold, **or remove a card from your deck**.\n'
        '• 🎭 Event: narrative choices with real consequences.\n'
        '• 🔄 Relic Shrine: sacrifice relics for a better one.\n'
        '• 🧩 Exchange Well: swap one of a card\'s runes for another, for '
        'gold — every third act.\n'
        '• 💀 Boss: three at the summit; the head shows the foe, the badge its '
        'reward: one reward each — cards, triple XP and gold with one rune '
        'raised a level if any still can, or an improved relic. Choosing the '
        'Boss is choosing both.',
    bodyFr:
        'Huit types de nœuds se partagent la carte :\n'
        '• ⚔️ Combat : affrontement standard, pour l\'or, l\'XP et une carte.\n'
        '• 👑 Élite : combat difficile qui récompense par une Relique et une '
        'carte — parfois deux.\n'
        '• 🏪 Boutique : acheter des cartes, relancer le stock, prendre une '
        'potion, purger une carte, agrandir le stock, cloner ou acheter la '
        'copie d\'une de vos cartes. Aucune relique.\n'
        '• 🏕️ Repos : soigner 30 % de vos PV max, monter une rune d\'un niveau '
        'contre de l\'or, **ou retirer une carte de votre deck**.\n'
        '• 🎭 Événement : choix narratifs aux conséquences réelles.\n'
        '• 🔄 Autel des Reliques : sacrifier des reliques pour une meilleure.\n'
        '• 🧩 Puits d\'échange : échanger une rune d\'une carte contre une '
        'autre, contre de l\'or — tous les trois actes.\n'
        '• 💀 Boss : trois au sommet ; la tête montre l\'adversaire, la pastille '
        'sa récompense : une récompense chacun — des cartes, le triple d\'XP et '
        'd\'or avec une rune montée d\'un niveau si l\'une peut encore monter, '
        'ou une relique améliorée. Choisir le Boss, c\'est choisir les deux.',
    type: TutorialStepType.nodeTypes,
  ),
  TutorialStep(
    titleEn: 'Combat Screen Overview',
    titleFr: 'Le Combat — Vue d\'ensemble',
    bodyEn:
        'The enemies stand in an arc above your Hero, on the backdrop. Above '
        'its head, each carries its intent, the mark of its tier, its HP bar '
        'and its statuses. At the bottom: your hand, tucked away, which rises '
        'when you hover it or touch a card; on the left the Mana orb, on the '
        'right the End Turn seal and the turn number; your signatures on '
        'either side of your Hero; the Draw and Discard piles in the corners; '
        'top right, the Deck, Pause and sound.',
    bodyFr:
        'Les ennemis se tiennent en arc au-dessus de votre Héros, sur le '
        'décor. Chacun porte au-dessus de sa tête son intention, la marque de '
        'son tier, sa barre de PV et ses statuts. En bas : votre main, qui se '
        'range et remonte quand vous la survolez ou touchez une carte ; à '
        'gauche l\'orbe du Mana, à droite le sceau de Fin de Tour et le numéro '
        'du tour ; vos signatures de part et d\'autre du Héros ; la Pioche et '
        'la Défausse dans les coins ; en haut à droite, le Deck, la Pause et '
        'le son.',
    type: TutorialStepType.combatOverview,
  ),
  TutorialStep(
    titleEn: 'Cards & Mana',
    titleFr: 'Les Cartes & le Mana',
    bodyEn:
        'Playing a card costs Mana. The cost sits in the **round cyan medallion '
        'at the top-left corner** of the card.\n\n'
        '• **Card body**: icons and numbers, not sentences — a sword for damage, '
        'a shield for Armor, and so on.\n'
        '• **Full description**: your hand rests at the bottom of the screen; '
        'hover it or touch a card and it rises. Then **tap** the card: it '
        'rises, its description panel opens beside your Hero, and every valid '
        'target lights up. Hovering only lifts it out of the hand.\n'
        '• **Three types**: Attack, Skill and Power. A Power is exiled once '
        'played — it will not come back this combat.\n\n'
        'The damage printed on a card is not the final number: your Hero\'s '
        'Might is added on top, depending on what their class strengthens, and '
        'rarity raises the base value.',
    bodyFr:
        'Jouer une carte coûte du Mana. Le coût est inscrit dans le **médaillon '
        'rond cyan en haut à gauche** de la carte.\n\n'
        '• **Corps de la carte** : des icônes et des chiffres, pas des phrases — '
        'une épée pour les dégâts, un bouclier pour l\'Armure, etc.\n'
        '• **Description complète** : votre main se range au bas de l\'écran ; '
        'survolez-la ou touchez une carte, elle remonte. **Appuyez** alors sur '
        'la carte : elle se relève, son panneau de description s\'ouvre à côté '
        'de votre Héros et les cibles valides s\'illuminent. Le survol ne fait '
        'que la sortir de la main.\n'
        '• **Trois types** : Attaque, Compétence et Pouvoir. Un Pouvoir joué part '
        'à l\'exil — il ne reviendra pas de ce combat.\n\n'
        'Les dégâts imprimés sur une carte ne sont pas le chiffre final : '
        'la Puissance de votre héros s\'y ajoute, selon ce que renforce sa '
        'classe, et la rareté augmente la valeur de base.',
    type: TutorialStepType.cards,
  ),
  TutorialStep(
    titleEn: 'Playing Cards & Ending the Turn',
    titleFr: 'Jouer des cartes & finir le tour',
    bodyEn:
        'A turn draws 5 cards. To play one, **drag it onto its target**: an '
        'enemy for attacks, your Hero for cards that '
        'affect you. Dragging a card to the bottom of the screen cancels it.\n\n'
        'You can also tap a card to raise it, then tap its target.\n\n'
        'When you end your turn, any leftover Mana triggers a warning — a '
        'second click confirms. Your hand is discarded, the enemy acts, and '
        'your next turn opens with your Armor back to 0 and your Mana refilled.',
    bodyFr:
        'Un tour pioche 5 cartes. Pour en jouer une, **glissez-la sur sa '
        'cible** : un ennemi pour les attaques, votre Héros '
        'pour les cartes qui vous visent. Relâcher la carte en bas de l\'écran '
        'l\'annule.\n\n'
        'Vous pouvez aussi appuyer sur une carte pour la relever, puis appuyer '
        'sur sa cible.\n\n'
        'Quand vous finissez votre tour, le mana restant déclenche un '
        'avertissement — un second clic confirme. Votre main est défaussée, '
        'l\'ennemi agit, puis votre tour suivant s\'ouvre avec votre Armure '
        'remise à 0 et votre Mana refait.',
    type: TutorialStepType.playCard,
  ),
  TutorialStep(
    titleEn: 'Armor & Damage',
    titleFr: 'Armure & Dégâts',
    bodyEn:
        'Armor absorbs damage before your HP. Any damage left over after the '
        'Armor is gone hits your health.\n\n'
        '**Armor always resets to 0 at the start of your turn** — every class, '
        'no exception — and again at the end of a combat. It is a one-turn '
        'expense, never a stock you build up.\n\n'
        'Your class decides two things. *How you earn it*: your cards, '
        'and sometimes your passive — Mastery, a permanent stat, strengthens what your passive '
        'produces, and each passive states what one point adds. And *what '
        'becomes of it*: most classes keep it for the turn, some turn it into '
        'something else at once.\n\n'
        'The demonstration below applies the rule of the class you picked.',
    bodyFr:
        'L\'Armure absorbe les dégâts avant vos PV. Ce qui dépasse une fois '
        'l\'Armure épuisée entame votre santé.\n\n'
        '**L\'Armure retombe toujours à 0 au début de votre tour** — toutes '
        'classes confondues, sans exception — et de nouveau à la fin d\'un '
        'combat. C\'est une dépense pour un tour, jamais un stock qu\'on '
        'accumule.\n\n'
        'Votre classe décide de deux choses. La *façon d\'en gagner* : vos '
        'cartes, et parfois votre passif — la Maîtrise, statistique permanente, renforce ce que '
        'produit votre passif, et chaque passif indique ce qu\'un point lui '
        'apporte. Et *ce qu\'elle devient* : la plupart des classes la gardent '
        'pour le tour, certaines la transforment aussitôt en autre chose.\n\n'
        'La démonstration ci-dessous applique la règle de la classe que vous '
        'avez choisie.',
    type: TutorialStepType.armorDamage,
  ),
  TutorialStep(
    titleEn: 'Elemental Effects',
    titleFr: 'Les Effets Élémentaires',
    bodyEn:
        'Some cards apply status effects to enemies:\n'
        '• 🧪 Poison: damage equal to its value at the start of their turn. '
        'The value never drops — only the duration ticks down.\n'
        '• ❄️ Freeze, 🔥 Burn and ⚡ Shock are **charges**: their points build up '
        'to a threshold, where they break.\n'
        '• ❄️ Freeze: at the threshold, the enemy freezes and **does nothing** '
        'on its next turn.\n'
        '• 🔥 Burn: on its turn, each full set hurts it and **explodes** onto '
        'its neighbours, who catch fire in turn.\n'
        '• ⚡ Shock: every hit it takes deals more; at the threshold, it is '
        '**charged** and the bonus per point doubles, until the end of the turn.',
    bodyFr:
        'Certaines cartes appliquent des altérations aux ennemis :\n'
        '• 🧪 Poison : inflige sa valeur en dégâts au début de leur tour. '
        'La valeur ne baisse jamais — seule la durée décrémente.\n'
        '• ❄️ Gel, 🔥 Feu et ⚡ Foudre sont des **charges** : leurs points '
        's\'accumulent jusqu\'à un seuil, où elles rompent.\n'
        '• ❄️ Gel : au seuil, l\'ennemi gèle et **ne fait rien** à son prochain '
        'tour.\n'
        '• 🔥 Feu : à son tour, chaque tranche complète le blesse et **explose** '
        'sur ses voisins, qui prennent feu à leur tour.\n'
        '• ⚡ Foudre : chaque coup qu\'il reçoit fait plus ; au seuil, il est '
        '**chargé** et le bonus par point double, jusqu\'à la fin du tour.',
    type: TutorialStepType.elements,
  ),
  TutorialStep(
    titleEn: 'Enemy Intentions',
    titleFr: 'Les Intentions Ennemies',
    bodyEn:
        'Enemies announce what they will do before you play: their intent '
        'shows above their HP bar.\n\n'
        'There are three: Attack, Defend, and Buff Might. Attacks change icon '
        'and colour with their size — Quick, Attack, Heavy, Devastating — so a '
        'glance is enough to tell a scratch from a threat.\n\n'
        'Until an enemy has an intent, an hourglass pip, **Waiting...**, shows '
        'in its place.\n\n'
        'The number is recalculated live: it grows with the enemy\'s level and '
        'accumulated Might; a Frozen enemy does nothing on its turn.\n\n'
        '**Tap an enemy**, or your Hero, to open its sheet: it grows where it '
        'stands, and the sheet gives its HP, Armor, Might, buffs, debuffs and, '
        'for an enemy, its intent.',
    bodyFr:
        'Les ennemis annoncent leur action avant que vous ne jouiez : leur '
        'intention s\'affiche au-dessus de leur barre de PV.\n\n'
        'Il en existe trois : Attaque, Défense et Buff Puissance. Les attaques '
        'changent d\'icône et de couleur selon leur ampleur — Rapide, Attaque, '
        'Lourde, Dévastatrice — pour distinguer d\'un coup d\'œil l\'égratignure '
        'de la menace.\n\n'
        'Tant qu\'un ennemi n\'a pas encore d\'intention, une pastille au '
        'sablier, **En attente...**, s\'affiche à sa place.\n\n'
        'Le chiffre est recalculé en direct : il monte avec le niveau de '
        'l\'ennemi et sa Puissance accumulée ; un ennemi Gelé ne fait rien à son '
        'tour.\n\n'
        '**Touchez un ennemi**, ou votre Héros, pour ouvrir sa fiche : il '
        's\'agrandit sur place, et la fiche donne ses PV, son Armure, sa '
        'Puissance, ses bonus, ses altérations et, pour un ennemi, son '
        'intention.',
    type: TutorialStepType.enemies,
  ),
  TutorialStep(
    titleEn: 'Card Merging',
    titleFr: 'La Fusion de Cartes',
    bodyEn:
        'Merging is **manual**, and only outside combat. Open your Deck: when '
        'you hold three copies of the same card **at the same rarity**, the '
        'group offers a merge. Select exactly three, confirm, and they become '
        'one card of the next rarity up.\n\n'
        'Rarity **never changes a card\'s Mana cost** — it raises its values: '
        '×1.2 uncommon, ×1.4 rare, ×1.6 epic, ×2.0 legendary, and always by at '
        'least 1 per merge. Cards drawn and Mana gained do not grow with '
        'rarity.\n\n'
        'The runes of the three copies are all kept — the same rune adds up '
        'its levels — and the merged card **gains one more, chosen among '
        'three**, at level 1; Quick and Eco only appear from the second '
        'merge. **The Exchange Well is a separate, paid system** — a dedicated map '
        'node, not to be confused with this free merging.',
    bodyFr:
        'La fusion est **manuelle**, et seulement hors combat. Ouvrez votre '
        'Deck : lorsque vous détenez trois exemplaires d\'une même carte **de '
        'même rareté**, le groupe propose une fusion. Sélectionnez-en exactement '
        'trois, confirmez, et elles deviennent une carte de la rareté '
        'supérieure.\n\n'
        'La rareté **ne change jamais le coût en Mana** — elle augmente les '
        'valeurs : ×1,2 peu commun, ×1,4 rare, ×1,6 épique, ×2,0 légendaire, et '
        'toujours d\'au moins 1 à chaque fusion. La pioche et le Mana qu\'une '
        'carte rend ne grandissent pas avec la rareté.\n\n'
        'Les runes des trois exemplaires sont toutes conservées — une même '
        'rune additionne ses niveaux — et la carte fusionnée **en reçoit une '
        'de plus, au choix parmi trois**, au niveau 1 ; Véloce et Économe '
        'n\'apparaissent qu\'à partir de la deuxième fusion. **Le '
        'Puits d\'échange est un système distinct et payant** — un nœud dédié '
        'de la carte du monde, à ne pas confondre avec cette fusion-ci, qui '
        'reste gratuite.',
    type: TutorialStepType.merge,
  ),
  TutorialStep(
    titleEn: 'Experience & Leveling Up',
    titleFr: 'L\'Expérience & le Level Up',
    bodyEn:
        'Defeating enemies grants XP. A level\'s price depends on the act: '
        '{xpAct1} XP in act 1, {xpAct2} in act 2, and so on — about two '
        'levels per act.\n\n'
        'Overflow XP carries into the next level, and if you gain several '
        'levels at once the rewards stack — **the world map stays locked until '
        'you have drafted them all**.\n\n'
        'Winning a fight refills your Mana, whether or not it also levels '
        'you up. Note that your hero\'s XP '
        'level and the "Level" shown next to the Act are two different '
        'counters: the second is the one a victory advances, and it tracks '
        'your progress across the map.',
    bodyFr:
        'Vaincre des ennemis rapporte de l\'XP. Le prix d\'un niveau dépend de '
        'l\'acte : {xpAct1} XP à l\'acte 1, {xpAct2} à l\'acte 2, et ainsi de '
        'suite — de quoi gagner deux niveaux par acte.\n\n'
        'L\'XP excédentaire est reportée sur le niveau suivant, et si vous '
        'gagnez plusieurs niveaux d\'un coup les récompenses s\'empilent — **la '
        'carte du monde reste verrouillée tant que vous ne les avez pas toutes '
        'draftées**.\n\n'
        'Gagner un combat restaure votre Mana, que ce combat vous fasse '
        'gagner un niveau ou non. '
        'Attention : le niveau d\'XP de votre héros et le « Niveau » affiché '
        'à côté de l\'Acte sont deux compteurs distincts : c\'est le second '
        'qu\'une victoire fait avancer, et il suit votre progression sur la '
        'carte.',
    type: TutorialStepType.xp,
  ),
  TutorialStep(
    titleEn: 'Reward Draft',
    titleFr: 'Le Draft de Récompenses',
    bodyEn:
        'Each level grants a draft. Three options are rolled from '
        '{rollableCount} kinds — {rollableNames} — and up to {mythicCount} '
        '**Mythic** options can appear on top: {mythicNames}.\n\n'
        'Rarity decides how much you get. Luck raises your odds on every roll, '
        'which makes the Clover the option that improves all the others.\n\n'
        'Careful with Affinity: it grants **Mastery**, which strengthens what '
        'your passive produces — each passive states what one point adds.',
    bodyFr:
        'Chaque niveau donne droit à un draft. Trois options sont tirées parmi '
        '{rollableCount} types — {rollableNames} — et jusqu\'à {mythicCount} '
        'options **Mythiques** peuvent s\'y ajouter : {mythicNames}.\n\n'
        'La rareté décide de l\'ampleur du gain. La Chance améliore vos '
        'probabilités à chaque tirage, ce qui fait du Trèfle l\'option qui '
        'améliore toutes les autres.\n\n'
        'Attention à l\'Affinité : elle donne de la **Maîtrise**, qui renforce '
        'ce que produit votre passif — chaque passif indique ce qu\'un point '
        'lui apporte.',
    type: TutorialStepType.draft,
  ),
  TutorialStep(
    titleEn: 'Relics',
    titleFr: 'Les Reliques',
    bodyEn:
        'Relics grant passive bonuses for the rest of your run. You get them '
        'from **Elite** fights, from the **improved-relic Boss** — only that '
        'one of the three — and from the **Relic Shrine**, which trades several '
        'sacrificed relics for a better one. The Shop sells none.\n\n'
        'Each relic fires on a specific trigger: start of run, start of combat, '
        'start or end of turn, when you play a card, when you play an attack, '
        'or when an enemy dies. Reading the trigger matters as much as reading '
        'the effect.',
    bodyFr:
        'Les Reliques accordent des bonus passifs pour le reste de votre run. '
        'Vous les obtenez en combat **Élite**, auprès du **Boss à relique '
        'améliorée** — celui-là seulement sur les trois — et à l\'**Autel des '
        'Reliques**, qui échange plusieurs reliques sacrifiées contre une '
        'meilleure. La Boutique n\'en vend aucune.\n\n'
        'Chaque relique se déclenche sur un moment précis : début de run, début '
        'de combat, début ou fin de tour, quand vous jouez une carte, quand vous '
        'jouez une attaque, ou quand un ennemi meurt. Lire le déclencheur compte '
        'autant que lire l\'effet.',
    type: TutorialStepType.relics,
  ),
];

