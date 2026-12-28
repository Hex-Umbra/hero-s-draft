# Vague 6 — `0.7.6` — la finale — tests manuels

**Branche** : `feat/v0.7.6-finale` · **Fichier de lot** : [lourd](../../chantiers/chantier_biomes/spec/vague_6_finale_lourd_spec.md) · **Décisions prises sans toi** : [M147 à M164](../../chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md)
**Testé le** : 28/12/2026 · **Résultat** : ✅ les vingt-cinq tests validés en bloc par le propriétaire, sans relevé étape par étape ni plateforme précisée ; un défaut trouvé et corrigé pendant le test, M165. Les chiffres du test 15 et les points « À juger » restent sans réponse

**Ce que la vague change.** Après le boss de l'acte 5, le décor s'ouvre en deux : repartir pour une boucle plus dure, ou entrer dans le Vide. Au bout du Vide attend le Premier Héros. Le battre finit la run, pour la première fois, et ouvre le livre des scores.

**Vingt-cinq tests, du plus important au moins important.** Trois réglages de partie, un par héros, couvrent les tests 1 à 14 ; une fin gagnée ramène à l'accueil, il faut alors relancer « RUN DEBUG ». Mets ✅ ou ❌ dans la dernière colonne, puis passe à [À juger](#à-juger).

**Déjà joué par deux agents, sur le jeu web, le 28/12.** Ils ont joué les tests 1 à 18 et 20 à 25, sans les Berserker et Mage du 15 ; la partie des tests 24 et 25 partait d'une sauvegarde fabriquée devant le boss de l'acte 5. Leurs défauts sont corrigés ou listés [plus bas](#connu-et-laissé-ainsi). **Personne n'a encore essayé** : Windows, un vrai téléphone, Firefox et Safari. Sur le web, en debug, tout est fluide, sauf un arrêt d'environ 0,8 s en entrant chez le boss (19). Le jeu n'a pas encore de musique.

## Comment faire

**Lancer le jeu** : `flutter run -d windows` ou `flutter run -d chrome`. Le menu DEBUG n'existe pas dans un jeu construit pour la sortie.

**Ouvrir une partie de debug** : à l'accueil, « RUN DEBUG ». Choisis un héros, un passif, deux cartes de ce passif et trois autres, puis « ENTRER DANS L'UMBRA ». La poignée violette « DEBUG » est au bord gauche.

| Partie | Héros et passif | Ses cinq cartes | Flashs, à régler **avant** dans « Réglages » |
|:---|:---|:---|:---|
| **1** | Le Paladin, Ferveur | Fléau béni, Riposte, Frappe, Défense, Concentration | Normaux |
| **2** | Le Berserker, Frénésie | Moulinet, Tourbillon, Frappe, Frappe Lourde, Défense | Réduits |
| **3** | Le Mage, Marque du Mage | Coup Empoisonné, Boule de Feu, Frappe, Défense, Concentration | Désactivés |

**Les raccourcis, sur la carte**, onglet « Run », tout en bas, sous « Finale » :

| Bouton | Où il mène |
|:---|:---|
| « Portail » | Devant les deux ouvertures, sans combat |
| « Vide » | La carte du Vide |
| « Devant le boss final » | La carte du Vide, au repos juste avant lui : monte tout en haut et clique sa tête |
| « Scores » | Le livre, avec les chiffres de la partie en cours |
| « Dialogue du boss final » | Une puce à allumer **avant** d'entrer dans son combat |

- **Chaque champ se valide par Entrée.** Une partie de debug ne sauvegarde rien, et le boss n'en retient rien.
- **Avant le boss**, onglet « Heros » : « PV max » 999 et « Chance de critique (%) » 0. **En combat**, « Soin complet ».
- **Pendant une scène**, la poignée DEBUG disparaît : c'est voulu.
- **« Gagner le combat » ne compte aucun ennemi**, ni XP ni points. Pour que la mort compte, prends « Tous les ennemis a 0 PV ».
- **Amener le boss au bord de la mort** : écris 1 dans son champ, puis « 0 PV » sur chaque autre ennemi. Il passe ses quatre seuils d'un coup ; il reste seul, à 1 PV.

**Le Premier Héros, à la première finale (acte 6)** : 645 PV. Seuils : 515, 386, 257, 128. Châtiment 14, Projectile Magique 12, Frappe Téméraire 35.

---

## Partie 1 — la fin de la boucle, d'un bout à l'autre

Avec le Paladin, flashs « Normaux ».

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **1a** | **Le vrai enchaînement.** Onglet « Run » : 5 dans « Aller a l'acte (regenere la carte) », puis clique « Reflet ». Onglet « Heros » : 1139 dans « XP (seuil 1140) ». Entre chez le Reflet, puis « Tous les ennemis a 0 PV » | Le Reflet tombe, puis l'œil des Abysses se ferme, en une demi-seconde environ. La récompense vient ensuite | ✅ |
| **1b** | Prends la récompense et ne touche plus à rien | Aucune coupure : même décor, œil **déjà fermé**, ton héros au centre. L'ouverture de gauche naît, puis celle du Vide une seconde après. Rien ne se choisit avant qu'elles soient faites, environ 2 s | ✅ |
| **1c** | Survole la gauche, puis la droite, sans cliquer | L'une s'éclaire, l'autre s'assombrit. Gauche, « Continuer » : le prochain lieu, jamais les Abysses ; « Cinq lieux », « 1 000 points de plus », « de 645 à 1 239 PV », « 24 % plus fort ». Droite, « Entrer dans le Vide » : « Dix étages, un boss de 645 PV, aucun retour » | ✅ |
| **1d** | Clique à droite | L'ouverture grandit, remplit l'écran en une seconde environ, puis fond vers la carte. Le choix du niveau gagné ne s'ouvre qu'**ici**, sur « Le Vide — Acte 6 » | ✅ |
| **2** | **Le Vide.** Monte en haut de la carte et survole la tête. Puis entre dans un combat ordinaire | Un seul boss au sommet : « Premier Héros », « Le dernier combat. Bats-le, et tu sors de la boucle. », sans récompense. En combat : fond blanc, cinq statues, leurs cinq ombres au sol, **devant** elles, une fissure. Les ennemis ne sont que des ombres du Vide | ✅ |
| **3a** | **L'ouverture du combat.** Sors du combat par « Tous les ennemis a 0 PV » (deux fois si d'autres arrivent), en notant combien tu en as vaincu. Allume « Premier combat », puis « Devant le boss final », et entre | Un vieil homme assis, sans main ni compteurs. La vue s'approche, deux bandes d'encre se ferment, les mots s'écrivent lettre à lettre | ✅ |
| **3b** | Clique pendant une phrase, puis encore une fois | Le premier appui finit la phrase, le second passe à la suivante. Sept phrases, la première : « N'avance plus… Je dois t'arrêter… » | ✅ |
| **3c** | Après la dernière, clique partout pendant la transformation | Les cinq fils le saisissent, puis il change de forme : 16 s environ, qui **ne se passent pas**. Le passage à sa pose de combat est net, sans saut ni image vide. Puis ses deux invoqués, tes cartes et tes compteurs paraissent | ✅ |

**Test 4 — Le combat, tour par tour.** « Soin complet » d'abord. Regarde aussi les secousses et la fluidité.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **4a** | Retiens ta main. Attaque le boss, puis passe la souris sur ses pastilles et ouvre sa fiche | Un cocon arrête le coup, il ne perd rien. Il est **debout, pas étourdi** (M165) : il annonce 14 et « Déjà-vu ». La fiche dit « Protégé » et ses phrases | ✅ |
| **4b** | « 0 PV » sur les deux invoqués | Le cocon s'ouvre au second. Il annonce toujours 14 et « Déjà-vu » | ✅ |
| **4c** | Joue tes cartes (Concentration si tu l'as), finis ton tour | 14 dégâts **dès ce premier tour**, à l'instant où la lame touche. La **main du début** revient ; une carte pioche la place de Concentration, partie pour le combat | ✅ |
| **4d** | Il annonce 12 et « Encore ». Finis ton tour | Le sort se joue **en entier, deux fois de suite** : 12, puis 12. Aucun temps mort bizarre entre les deux | ✅ |
| **4e** | Il annonce 35 et « Déjà-vu ». « +1 Gel » six fois sur lui, finis ton tour | Il ne frappe pas, mais ta main revient quand même | ✅ |
| **4f** | Il annonce 14 et « Encore ». « +1 Gel » sept fois, regarde ses pastilles, sa fiche, puis finis ton tour | « Encore » devient gris et barré. Il ne joue rien. Il annonce ensuite 12 et « Déjà-vu » : Encore est perdu | ✅ |
| **4g** | Écris 516 dans son champ de PV, puis joue Fléau béni (deux coups) sur lui | Il s'arrête à **515** : le second coup tombe sur le cocon. Il tombe à genoux, « Étourdi », et deux nouveaux ennemis entrent | ✅ |
| **4h** | Laisse les deux ennemis en vie et finis ton tour, deux fois | La main ne revient pas : l'étourdissement a annulé Déjà-vu. Puis il se réveille **sous son cocon** et reprend son attaque à 12. Il sort du cocon pour frapper et le referme | ✅ |
| **4i** | Écris 500 dans son champ, « + Chaman orc (tier 4) », et finis deux tours | Le boss reste à 500 : le Chaman ne le soigne pas, ne lui donne ni Armure ni Puissance | ✅ |
| **4j** | « 0 PV » sur tous les autres, écris 387 dans son champ et frappe-le. Puis « 0 PV » sur les deux nouveaux, et finis ton tour | Il s'arrête à 386, à genoux, « Étourdi ». Il ne frappe pas, puis se réveille à découvert : arène assombrie, rayons, 3 s environ. **Tu as déjà la main** : joue une carte pendant ce temps, rien ne doit se figer ni sauter | ✅ |

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **5a** | **Gagner par une carte.** Amène le boss à 1 PV, puis frappe-le | Il tombe à genoux, la vue s'approche. Trois phrases, la dernière : « Je m'appelle Umb… ». Elle se lit bien, **même devant ton héros** | ✅ |
| **5b** | Laisse la dernière phrase s'écrire | Il part en poussière au milieu de son nom, lettres comprises, en 5 s environ. **Le livre ne s'ouvre qu'après** | ✅ |
| **6** | **Le livre.** Ne touche à rien, puis vérifie les comptes | La couverture tourne, cinq lignes s'écrivent. Boss final 1 000 ; boucles « aucune » ; boss 1 × 100 ; élites 0 ; ennemis : ton compte du test 3a × 5. Le total est leur somme. À gauche, ton héros, ses chiffres et **six** lieux. « Run de debug » en bas | ✅ |
| **7** | « Fermer le livre » | L'accueil. Si tu avais une vraie partie en cours, « Continuer » est toujours là | ✅ |

## Partie 2 — la victoire pendant le tour ennemi

Avec le Berserker, flashs « Réduits ». Allume « Premier retour », puis « Devant le boss final ».

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **8** | Écoute les quatre phrases | « Tu es déjà **tombé** ici. » Pas de renversement noir et blanc ; les éclats sont faibles. À une attaque : un voile blanc léger, et les secousses restent | ✅ |
| **9** | **Par le Feu, la pause ouverte.** Boss à 1 PV, « +1 Feu » sur lui. Finis ton tour et ouvre **aussitôt** la pause : tu as une demi-seconde environ | La pause se ferme seule, puis la scène de fin se joue en entier, une fois, jusqu'au livre | ✅ |
| **10** | **Vous deux au bord de la mort.** Relance une partie, reviens au boss. Boss à 1 PV, « +1 Feu » sur lui ; ton héros à 1 PV, « +1 Feu » sur lui aussi. Finis ton tour | Le boss brûle d'abord : c'est une victoire. Jamais « VOUS ÊTES MORT » | ✅ |

## Partie 3 — le poison, les flashs coupés

Avec le Mage, flashs « Désactivés ». Allume « Premier retour ».

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **11** | Écoute la première phrase, puis « Passer » | « Tu es déjà **tombée** ici. » « Passer » saute les mots, **pas** la transformation. Aucun saut de lumière, ni là, ni aux attaques, ni au réveil | ✅ |
| **12** | **Par le Poison.** Boss à 100 PV et seul, joue Coup Empoisonné, puis écris 1 dans son champ. Finis ton tour | La scène de fin se joue une seule fois, sans contour jaune autour du boss, puis le livre | ✅ |
| **13** | **Le portail sans flash.** Nouvelle partie, « Portail » | Les ouvertures apparaissent en fondu, sans fente blanche | ✅ |

**Test 14 — Les autres dialogues.** Pour chacun, allume la puce, « Devant le boss final », entre. Quitte par la pause et relance une partie, ou « Gagner le combat ».

| Puce | Tu dois lire d'abord | |
|:---|:---|:--:|
| **« Le secret »** | « Non… Personne d'autre n'aurait dû trouver cet endroit. » Quatre phrases | ✅ |
| **« Abandon »** | « Tu étais là… puis plus rien. » Quatre phrases | ✅ |
| **« Vaincu (gagne aussitot) »** | Droit à la fin : « Les fils… Je ne les sens plus. » Trois phrases, puis le livre | ✅ |

## La difficulté du boss

**Test 15 — Trois vrais combats.** Avant : « PV max » 130, « Puissance » 20, critique 0 ; chez le Mage, allume aussi « attack » sous « Puissance : cibles ». « Devant le boss final », « Soin complet », puis plus de triche. Ces réglages visent un deck moyen ; c'est une estimation, pas une mesure. **La cible : 12 à 15 tours.** Le nombre de tours est à l'écran et dans le livre.

| Classe | Gagné ? | Tours | PV restants | Trop dur, trop facile, trop long ? | |
|:---|:---:|:---:|:---:|:---|:--:|
| **Le Paladin** | | | | | ✅ |
| **Le Berserker** | | | | | ✅ |
| **Le Mage** | | | | | ✅ |

## L'écran, la langue, la vitesse

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **16** | **Au doigt.** Dans Chrome : F12, puis Ctrl+Maj+M. « Portail ». Touche la gauche, puis la droite, puis encore la droite | Le premier appui montre la plaque ; changer d'ouverture montre l'autre, **sans entrer** ; le second appui sur la même fait entrer | ✅ |
| **17** | **Fenêtre étroite.** Au même endroit, 1000 × 460, puis 500 × 900 : le portail, un dialogue, un tour du boss, le livre | Tout se lit. Les pastilles « Étourdi », « Encore » et « Déjà-vu » ne débordent pas et ne se couvrent pas. Le livre passe une page sur l'autre en hauteur | ✅ |
| **18** | **Écran très large**, 2560 × 1080, ou ton écran 21:9 : la transformation, une attaque, la fin | Les images s'arrêtent aux bords de l'arène, les fils s'écartent un peu de la fissure : c'est connu (M163). Note si cela gêne | ✅ |
| **19** | **La fluidité**, sur Windows puis Chrome : l'ouverture, le réveil, Encore, la fin | Aucun arrêt, aucune image vide, le coup tombe avec la lame. Le mode debug est plus lent que le vrai jeu : note où cela accroche et sur quoi | ✅ |
| **20** | **L'anglais.** Mets Windows ou le navigateur en anglais, puis relance : portail, dialogue, infobulles, livre | « The Void », « First Hero », « Stunned », « Shielded », « Again », « Déjà vu », « Skip », « Close the book », « My name is Umb… ». Du portail au livre, aucun mot français hors du menu DEBUG. (À l'accueil, « JOUER », « TUTORIEL » et « DICTIONNAIRE » restent en français : ce n'est pas cette vague.) | ✅ |
| **21** | **La police.** Partout où tu es passé | Celle du reste du jeu, dialogues et livre compris (M155) | ✅ |
| **22** | **La deuxième boucle.** 10 dans « Aller a l'acte », puis « Portail » ; ensuite « Devant le boss final » | « De 1 239 à 1 950 PV », « 16 % plus fort ». Le boss a 1 239 PV et frappe à 17, 15 et 44. Au livre, boucles osées : 1 × 1 000 | ✅ |

**Test 23 — Les cinq ombres.** Dans un combat ordinaire du Vide, « Faire apparaitre », clique « + » et son nom, puis « 0 PV » sur les autres. *Elles font aussi des coups critiques : une fois et demie le nombre annoncé.*

| Ombre | PV | Tu dois voir | |
|:---|:---:|:---|:--:|
| **Ronce** | 264 | 30 × 2. La frapper t'empoisonne parfois (20 %) | ✅ |
| **Pleureuse** | 203 | 53 et 1 Faiblesse, puis 74 | ✅ |
| **Heaume vide** | 273 | Seul, 73 à chaque tour. Avec un autre : 52 d'Armure pour l'autre, puis 73 | ✅ |
| **Cornu** | 280 | Il prend son élan, puis 100 et du Feu | ✅ |
| **Noyé** | 352 | 75 et 5 Gel, puis 85 ; il se soigne de la moitié | ✅ |

## Une vraie partie, si tu en as le temps

Le menu DEBUG n'enregistre rien : ces deux tests demandent une partie ordinaire menée jusqu'au bout de l'acte 5. **Sur Windows** : dans Chrome, `flutter run` peut oublier la partie d'un lancement à l'autre.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **24a** | Devant le portail, retiens le lieu de gauche. Ferme le jeu, relance, « Continuer » | Le portail s'ouvre aussitôt, œil fermé, ouvertures déjà là, **même lieu**, récompense gardée | ✅ |
| **24b** | Entre chez le boss et ferme le jeu pendant l'ouverture. Relance, « Continuer », rentre | La carte, juste avant lui. Il dit « Tu étais là… puis plus rien. », et toute la scène rejoue | ✅ |
| **24c** | Ferme de nouveau en plein combat, puis reviens | Encore le dialogue de l'abandon ; le combat repart du début | ✅ |
| **25** | Bats-le et ferme le jeu pendant qu'il parle. Relance | Plus de « Continuer » : la victoire est acquise, la partie finie | ✅ |

## À juger

**Les choix faits sans toi.** Dis « ok », ou lesquels renverser ; tous sont expliqués au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md). M155, la police, est de toi ; M158 ne touche que la méthode.

1. **M147, M162** — Déjà-vu d'abord, puis Encore ; le gel fait perdre Encore, pas Déjà-vu :
2. **M148, M163** — l'attaque coupée par un seuil revient au réveil ; deux seuils dans un tour, un seul étourdissement :
3. **M157** — aucun invoqué n'aide le boss :
4. **M149, M161** — ce qui compte au score et dans les chiffres du livre :
5. **M150** — le livre s'arrête à la victoire ; la suite vient à la vague 7 :
6. **M151** — l'ordre des dialogues : abandon, premier retour, « Le secret », premier combat :
7. **M152, M160** — ce que font les flashs réduits et désactivés :
8. **M153** — le choix du portail est définitif, sans confirmation :
9. **M154** — une partie de debug voit tout et ne laisse rien :
10. **M156** — les mots, français et anglais :
11. **M159** — le Noyé tiré sous son tier garde ses valeurs, environ 6 % de moins :
12. **M163** — les six détails, dont l'écran très large (la musique ne s'entend pas : le jeu n'a encore aucun fichier de musique) :

**À l'usage**

13. Les deux ouvertures donnent-elles autant envie l'une que l'autre ?
14. **M164** — pas de menu de pause pendant l'ouverture et la fin, et seize secondes de transformation à chaque combat : est-ce trop ?
15. **La force du boss (M144)** — à l'essai, le Paladin du test 15 a perdu deux fois sur deux, aux tours 11 et 9 ; au banc, un héros moyen gagne 55 à 57 fois sur 100, contre 87 à la simulation ; mesuré avant M165, qui lui donne une attaque de plus :
16. **Le contour jaune du boss choisi** suit aussi ses fils, quand il est au repos :
17. La note de version te vouvoie, comme les précédentes ; les textes de la finale te tutoient :

## À ne pas noter comme un défaut

- Des poses fixes et des phrases écrites d'un bloc, si les effets d'animation de Windows sont coupés : c'est voulu. Rallume-les pour ces tests.
- Un total de 1 000 tout rond quand tu n'as fait que « Gagner le combat ».
- Le boss et toi tombés **du même coup** : aucun ennemi de la finale ne peut le provoquer aujourd'hui. La règle (M142, une victoire) est tenue par les tests automatiques ; le test 10 en est le plus proche.

## Connu, et laissé ainsi

- **En fenêtre haute et étroite, 500 × 900**, un combat se joue mal : ni mana ni « FIN DE TOUR ». C'est le cas de tous les combats, pas seulement de la finale.
- **La pause du portail propose « Reprendre le Combat »**, comme celle de la carte.
- **Flashs désactivés**, la lumière baisse encore d'un cran au réveil du boss, et l'entrée dans le Vide passe d'un coup du sombre au blanc.
- **Les notifications de récompense** couvrent un instant l'ouverture de gauche.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| | | | | |
