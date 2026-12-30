# Vague 7 — le héros vainqueur : les décisions prises en continu

> La vague 7 se fait en continu (P12, [README](../README.md) §6.3), au choix du propriétaire le 30/12/2026. Chaque question qui lui revenait a reçu la recommandation de l'agent, appliquée au [fichier de lot](vague_7_heros_vainqueur_lourd_spec.md). Il les juge à la fin : **M171 à M180 validées en bloc par lui le 30/12/2026**, aucune renversée. Toutes portent la mention **« prise en continu, sur recommandation »**. Écrites le 30/12/2026, et reportées au [cadrage](../../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3. « L'héritier » est le boss qu'est devenu le héros vainqueur.

## M171 — Le boss d'une run est fixé à sa naissance

*Précise M112 et A14. Fait exception à M169 pour une partie de la `0.7.6`.*

- **Question.** Quand le jeu décide-t-il qui attend dans le Vide, et que devient une partie commencée en `0.7.6` ?
- **Retenu.** À la naissance de la run : le dernier héros vainqueur, ou le Premier Héros si personne n'a encore gagné. Ce boss est sauvegardé avec la partie et ne change plus. Une partie commencée en `0.7.6` garde le Premier Héros, même si un héros a déjà gagné : c'est la seule exception à M169, qui veut qu'il ne revienne plus. Face à un autre boss que celui que la mémoire désigne, le joueur entend le premier dialogue ; mourir ou partir n'y écrit rien, gagner écrit toujours.
- **Raison.** Le joueur voit sa tête sur la carte et ses PV au portail : rien de ce qui est annoncé ne doit changer en route.
- **Autres options.** Le décider à l'entrée du Vide.
- **Renverser.** Une lecture à déplacer, deux tests.

## M172 — Chaque victoire remet la mémoire à neuf, même avec la même classe

*Précise M151 et M169.*

- **Question.** Si le Paladin bat le Paladin oublié, le nouveau boss se souvient-il du joueur ? Et que devient ce que la `0.7.6` a retenu ?
- **Retenu.** Il repart de son premier dialogue : c'est un autre Paladin qui vient d'être laissé là. Une mémoire de la `0.7.6` où un héros a déjà gagné donne ce vainqueur, à son premier dialogue. Sans victoire, le Premier Héros garde le souvenir des défaites du joueur.
- **Raison.** M169 donne à chaque vainqueur sa propre mémoire. « Tu m'as laissé ici » n'est vrai que pour celui qui vient de gagner.
- **Autres options.** Garder la mémoire quand la classe ne change pas ; tout effacer au passage en `0.7.7`.
- **Renverser.** Une condition, un test.

## M173 — Ce qui tombe quand les fils l'arrachent

*Précise M170.*

- **Question.** Que deviennent l'épée, le bâton, le chapeau et la hache ?
- **Retenu.** À l'arrachement, l'épée du Paladin tombe à plat devant lui ; le bâton et le chapeau de la Mage, de même. Chute de 260 ms, un rebond de 4 pixels en 120 ms, puis l'objet reste au sol, derrière le corps. Il disparaît dans le blanc de l'impact. **La hache du Berserker, qu'il tient à genoux, disparaît à l'arrachement**, sans tomber : son brief ne veut aucune hache au sol.
- **Raison.** Les objets tombés ont leur sprite, livré pour cela. La forme divine a sa propre épée : rien ne doit rester à ses pieds.
- **À regarder à l'essai.** La disparition de la hache, pendant la secousse. Si elle choque, il faudra un sprite de hache tombée.
- **Autres options.** Laisser les objets au sol pendant tout le combat ; les dissoudre dès l'arrachement.
- **Renverser.** Le film des classes concernées à réexporter ; pour une hache tombée, un sprite de plus.

## M174 — Le film de sa transformation

*Précise M130, M137 et M170.*

- **Question.** Que garde-t-on du film du Premier Héros, avec deux sprites au lieu de trois ?
- **Retenu.** Tout son déroulé et tous ses instants. Les cinq fils le saisissent en 6,6 s, dans le même ordre. À 1 845 ms de la transformation, ils l'arrachent ; **il est cambré dès cette image**, monte à 86 pixels du sol et se balance autour de 76. Les cinq décharges suivent, chacune le hisse de 3 pixels et ouvre **une fissure**, partie du cœur, aux couleurs de celles du Premier Héros. L'éclair, l'impact et les secousses sont les siens.
- **À genoux, son visage reste caché** : tête baissée pour le Paladin et le Berserker, sous le chapeau pour la Mage. La tête ne se lève pas. Seuls les yeux du Berserker blanchissent dans l'ombre du casque, 900 ms après le début. Les yeux blancs des deux autres paraissent quand ils se cambrent ; ils sont déjà dans ces sprites.
- **Le cadrage du dialogue ne change pas.** La Mage est plus haute à cause de son bâton : le haut du bâton, et peut-être la pointe du chapeau, passent sous la bande d'encre du haut.
- **Raison.** Le propriétaire a validé ce film ; ses sprites à genoux sont d'un seul tenant, et lever la tête demanderait de les découper.
- **Autres options.** Lever la tête de 1 à 3 pixels, comme le Premier Héros ; reculer la vue pour la Mage.
- **Renverser.** Les scènes à réexporter ; pour le cadrage, une valeur.

## M175 — Après l'impact, il est le Premier Héros

*Précise M130.*

- **Question.** La fin de la transformation lui est-elle propre ?
- **Retenu.** Non : dès la fin de l'éclair, les images, la version sans flashs, la pose et le combat sont ceux du Premier Héros, **éclats de pierre compris**. Chez lui, ce sont ceux de son siège ; ici, ceux du sol que l'impact brise. Il meurt aussi dans cette forme.
- **Raison.** M130 veut la même forme divine. Un impact sans débris paraîtrait mou, et ces images communes évitent 36 Mo.
- **Autres options.** Un impact sans éclats, ou des débris propres à chaque classe.
- **Renverser.** 2,2 Mo de plus par classe, et un export.

## M176 — « Le prix » : ses temps, et comment le passer

*Précise M123, complète M150.*

- **Question.** Que garde-t-on de la maquette, et le joueur peut-il passer ?
- **Retenu.** Les valeurs de la [maquette validée](../../../presentations/2026-12-26_ecran_scores/index.html). « Fermer le livre » lance la suite :
  - le livre se ferme en 0,75 s, tombe de 0,8 à 1,3 s, et a disparu à 1,35 s. Les instants suivants se comptent de là ;
  - la fissure bat de 0,45 à 1 s ; sept fils noirs frappent à partir de 1 s, un toutes les 0,035 s, chacun en 0,13 s ;
  - le héros ternit de haut en bas, de 1,5 à 2,8 s, ses fils tendus dès 1,5 s ; ses yeux sont blancs ;
  - « Rien n'échappe au Recommencement. » paraît de 2 à 2,4 s et part de 4,8 à 5,1 s ;
  - il est arraché vers la fissure de 3,5 à 3,92 s ; fin à 5,2 s, soit **6,55 s en tout** ;
  - trois secousses de 0,32 s : 13 pixels à 1,12 s, 10 à 3,52 s, 15 à 3,93 s, avec des éclats.
- **Un appui, une touche ou « retour » saute à la suite**, à tout moment. Le premier appui sur le livre continue d'afficher tous les chiffres. **Animations réduites** : le livre fermé, la suite paraît aussitôt. Aucun flash : le réglage n'y change rien.
- **Raison.** Le prix est un moment d'histoire ; il se voit à chaque victoire, donc il se passe.
- **Autres options.** Le rendre obligatoire, comme la transformation.
- **Renverser.** Une condition, un test.

## M177 — « La suite » : un seul bouton, vers l'accueil

*Précise M123 et M143.*

- **Question.** La maquette propose « Nouvelle run » et « Accueil » ; M143, venue après, ramène à l'accueil. Que garder ?
- **Retenu.** La page déchirée de la maquette, qui paraît en 0,5 s : « Il t'attendra au bout de la prochaine boucle. », puis « Score : N ». **Un seul bouton, « Accueil »** ; Échap et « retour » font de même.
- **Raison.** M143 est plus récente que la maquette. L'accueil mène au choix du héros en un appui.
- **Autres options.** Les deux boutons.
- **Renverser.** Un bouton et une route.

## M178 — Les mots

*Amende M156 et M162, complète M167 et M169.*

- **Question.** Comment accorder les textes à la Mage, et que disent les dialogues en anglais ?
- **Retenu.**
  - **Accords.** « Elle t'attendra au bout de la prochaine boucle. » pour la Mage. Au livre : « Le Paladin oublié est libre. », « La Mage oubliée est libre. », « Le Berserker oublié est libre. » À elle, les fils disent « laissée ». Sur elle, « Étourdie » et « Protégée ».
  - **Infobulles sans « il »**, à la place des textes de M156 et M162 ; ce qu'elles annoncent ne change pas. « Ne fait rien ce tour-ci. » ; « Rien ne peut le blesser… » devient « Aucun dégât tant qu'un autre ennemi est debout. » ; Encore : « Son attaque sera jouée deux fois. Gelé, le boss ne joue rien. » ; Déjà-vu finit par « Un étourdissement d'ici là l'annule. » ; sur la carte : « Le dernier combat. Gagne-le, et tu sors de la boucle. » L'anglais suit, sans *he*.
  - **Le premier dialogue, découpé** en phrases de deux lignes au plus : « Tu m'as laissé ici… » · « Nous avons gagné, mais moi, j'ai dû survivre à sa place. » · « Et maintenant, tu reviens pour sacrifier un nouveau héros. » · « Je refuse ! Ma tombe ne sera pas ici ! » · « Je me libérerai par moi-même ! »
  - **L'écran.** « Rien n'échappe au Recommencement. » / *Nothing escapes the loop.*, le Recommencement n'ayant pas de nom anglais au jeu ; *He / She will be waiting at the end of the next loop.* ; « Accueil » / *Home*.

| Situation | En anglais |
|:---|:---|
| Première rencontre | *You left me here…* · *We won, but I had to survive in his place.* · *And now you come back to sacrifice another hero.* · *I refuse! My grave will not be here!* · *I will free myself on my own!* |
| Premier retour | *I took your life. And here you are again.* · *I thought your death would free me.* · *Nothing has changed. It brings you back, and it keeps me.* · *Then we begin again.* |
| Retours suivants | *How many times is it now?* · *I no longer count. It does.* · *Strike harder this time.* |
| Après un abandon | *Leaving… That, you know how to do.* · *You had already left me behind.* · *This time, you stay with me.* |
| Vaincu | *The threads… They are letting me go.* · *It's over. For me.* · *Look at them. They are already searching for you.* · *This time… don't forg…* |

- **Raison.** Reformuler évite un accord par infobulle. *It* désigne le Recommencement, comme dans les textes du Premier Héros.
- **Autres options.** Accorder chaque infobulle.
- **Renverser.** Du texte seulement.

## M179 — Le menu de debug choisit le boss final

*Complète M154.*

- **Question.** Comment voir les quatre boss sans gagner trois runs ?
- **Retenu.** La section « Finale » du menu gagne un choix : le Premier Héros ou l'un des trois héritiers. Il vaut pour la run de debug en cours, carte comprise, à côté du choix du dialogue ; il s'applique avant le combat. Les scores de debug jouent aussi le prix et la suite. Rien ne s'écrit dans la mémoire. Sans choix, une run de debug prend le boss que la mémoire désigne.
- **Raison.** L'essai unique de la vague en dépend (P13).
- **Autres options.** Modifier la mémoire depuis le menu.
- **Renverser.** Un bouton à retirer.

## M180 — Un double appui ne fait jamais manquer un temps des scores

*Précise M176 et M177. Prise pendant l'implémentation : le lot n'en disait rien.*

- **Question.** « Fermer le livre » lance le prix, et tout appui sur le prix mène à la suite. Que fait un double appui ?
- **Retenu.** Rien de plus qu'un appui. Au début du prix, 0,5 s sans effet, la durée d'un double clic sous Windows ; à la suite, « Accueil » ne répond qu'une fois la page lisible, à 0,7 s. Les touches de modification seules (Maj, Ctrl, Alt) et celles du volume ne passent rien.
- **Raison.** Le prix est le moment de la vague : un doigt trop rapide ne doit pas le faire disparaître. Le reste de M176 tient.
- **Autres options.** « À tout moment », à la lettre.
- **Renverser.** Une condition à retirer.
