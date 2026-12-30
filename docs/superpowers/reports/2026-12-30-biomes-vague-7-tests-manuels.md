# Vague 7 — `0.7.7` — le héros vainqueur — tests manuels

**Branche** : `feat/v0.7.7-heros-vainqueur` · **Fichier de lot** : [lourd](../../chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_lourd_spec.md) · **Décisions prises sans toi** : [M171 à M180](../../chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_decisions_continu.md)
**Testé le** : 30/12/2026 · **Résultat** : ✅ les vingt-deux tests validés en bloc par le propriétaire, sans relevé étape par étape ni plateforme précisée. Le point 11 « À juger », le poids, reste sans réponse

**Ce que la vague change.** Le héros qui bat le boss final prend sa place. À la partie suivante, c'est lui qui attend dans le Vide : Paladin oublié, Mage oubliée ou Berserker oublié. Après le livre des scores, deux temps neufs montrent ce prix. Les règles du combat ne changent pas.

**Vingt-deux tests, du plus important au moins important.** Les tests 1 à 8, 13, 15 et 16 se jouent sans relancer le jeu ; chaque fin de combat ramène à l'accueil, il faut alors refaire « RUN DEBUG ». Mets ✅ ou ❌ dans la dernière colonne, puis passe à [À juger](#à-juger).

**Déjà joué par deux agents, sur le jeu web en debug, le 30/12.** Les vingt-deux tests sont passés. Un défaut trouvé, les yeux du Berserker qui clignotaient en petite fenêtre, est corrigé. Les trois combats du test « pour de vrai » ont été **perdus**, avec un deck de départ sans relique : aux tours 9 (Paladin), 10 (Mage) et 6 (Berserker), le boss à 257, 128 et 386 PV. Les fins ont été vues par le raccourci du test 4, et la succession (9 à 12) par une sauvegarde fabriquée. **Les agents n'ont pas essayé** : Windows, un vrai téléphone et son bouton « retour », Firefox et Safari.

## Comment faire

**Lancer le jeu** : `flutter run -d windows` ou `flutter run -d chrome`. Le menu DEBUG n'existe pas dans un jeu construit pour la sortie.

**Ouvrir une partie de debug** : à l'accueil, « RUN DEBUG ». Choisis un héros, un passif, deux cartes de ce passif et trois autres, puis « ENTRER DANS L'UMBRA ». La poignée violette « DEBUG » est au bord gauche.

| Partie | Héros, passif et cartes | « Boss final de la run » | « Dialogue du boss final » | Flashs, à régler **avant** |
|:---|:---|:---|:---|:---|
| **1** | Le Paladin, Ferveur : Fléau béni, Riposte, Frappe, Défense, Concentration | Paladin oublié | Premier combat | Normaux |
| **2** | Le Mage, Marque du Mage : Coup Empoisonné, Boule de Feu, Frappe, Défense, Concentration | Mage oubliée | Premier retour | Normaux |
| **3** | Le Berserker, Frénésie : Moulinet, Tourbillon, Frappe, Frappe Lourde, Défense | Berserker oublié | Le secret, ou retours suivants | Normaux |
| **4** | Au choix | Mage oubliée | Abandon | Réduits |
| **5** | Au choix | Berserker oublié | Premier combat | Désactivés |

- **Tout est sur la carte**, onglet « Run », en bas, sous « Finale ». Allume le boss, puis le dialogue, puis clique « Devant le boss final » : tu es juste avant lui, monte tout en haut et clique sa tête.
- **« Scores d'une victoire de »** ouvre le livre, puis le prix et la suite, pour la classe que tu cliques, sans combat.
- **Une partie de debug ne change jamais ce que le boss retient** : la vraie succession est aux tests 9 à 11.
- **Avant un vrai combat**, onglet « Heros » : « PV max » 130, « Puissance » 20, « Chance de critique (%) » 0, chacun validé par Entrée ; pour le Mage, allume aussi « attack » sous « Puissance : cibles ». Une fois chez le boss, « Soin complet », puis plus de triche.
- **Pendant une scène**, la poignée DEBUG disparaît : c'est voulu.

**Les trois ont les chiffres du Premier Héros**, à la première finale : 645 PV ; seuils à 515, 386, 257 et 128 ; coups de 14, 12, puis 35.

---

## Les trois héritiers

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **1** | **La carte.** Partie 1. « Devant le boss final », monte en haut et survole la tête. Puis rouvre le menu et essaie les trois autres boss, avant de revenir au Paladin | Une seule tête au sommet, et elle change avec ton choix : celle du héros, ternie, les fils derrière. « Paladin oublié », « Mage oubliée », « Berserker oublié » ou « Premier Héros », puis « Le dernier combat. Gagne-le, et tu sors de la boucle. » | ✅ |
| **2a** | **Le Paladin parle.** Entre chez lui. Un appui finit la phrase, le suivant passe à la prochaine | Il est à genoux, le visage caché, sans main ni compteurs. Cinq phrases : « Tu m'as laissé ici… » ; « Nous avons gagné, mais moi, j'ai dû survivre à sa place. » ; « Et maintenant, tu reviens pour sacrifier un nouveau héros. » ; « Je refuse ! Ma tombe ne sera pas ici ! » ; « Je me libérerai par moi-même ! » | ✅ |
| **2b** | Ne touche plus à rien. Regarde les fils, puis l'épée | Cinq fils le saisissent en 6,6 s, chacun **sur** son corps. Vers 8,4 s ils l'arrachent du sol, déjà cambré ; l'épée tombe, rebondit un peu et reste au sol. Cinq décharges, une fissure de plus à chacune | ✅ |
| **2c** | **La couture.** Guette l'éclair blanc, vers 12,8 s (6,2 s après la fin de la saisie) | Le héros devient la forme divine **dans** l'éclair : ni image vide, ni saut de place ou de lumière. L'épée n'est plus là. Vers 16 s, la forme divine est prête, puis tes cartes et deux ennemis paraissent | ✅ |
| **3** | **Le combat, pour de vrai.** Joue-le jusqu'au bout, sans triche | Toujours la même attaque, le Châtiment à l'épée, à 14, 12, puis 35, sous un cocon tant qu'un autre ennemi vit. « Déjà-vu » et « Encore » alternent. À chaque seuil il tombe à genoux, « Étourdi », et deux ennemis entrent. Rien de neuf dans les règles | ✅ |
| **4** | **Sa défaite.** S'il te bat, note-le, puis reprends la partie 1 : dans son champ de PV écris 1, « 0 PV » sur les autres, frappe-le | À genoux dans sa forme divine, il dit : « Les fils… Ils me lâchent. » ; « C'est fini. Pour moi. » ; « Regarde-les. Ils te cherchent déjà. » ; « Cette fois… ne m'oubl… ». Il part en poussière au milieu du mot, puis le livre s'ouvre | ✅ |
| **5a** | **Le livre et le prix.** Laisse tout s'écrire, puis « Fermer le livre », **une seule fois**, et ne touche plus à rien | « Le Paladin oublié est libre. » Le livre se ferme et tombe. Ton héros est seul dans le Vide ; la fissure bat, sept fils noirs le frappent, il ternit de haut en bas, puis il est arraché vers la fissure et y reste pendu. « Rien n'échappe au Recommencement. » Trois secousses, 6,5 s en tout, aucun flash | ✅ |
| **5b** | Regarde la page, puis « Accueil » | Une page déchirée : « Il t'attendra au bout de la prochaine boucle. », « Score : » et le même total qu'au livre. Un seul bouton. Il ramène à l'accueil | ✅ |

**Avec la partie 2, la Mage.** Elle a un corps plus haut et des mots au féminin : c'est elle qui montre le plus vite un défaut.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **6a** | **La Mage parle.** Regarde sous la bande noire du haut | « J'ai pris ta vie. Et te revoilà. » ; « Je croyais que ta mort me libérerait. » ; « Rien n'a changé. Il te ramène, et il me garde. » ; « Alors on recommence. » Le haut du bâton, et peut-être la pointe du chapeau, passent sous la bande : c'est connu (M174). Dis si cela gêne | ✅ |
| **6b** | Laisse la transformation se jouer | Le bâton **et** le chapeau tombent quand elle est arrachée, et restent au sol jusqu'à l'éclair. Même couture propre qu'au 2c | ✅ |
| **6c** | **Le combat, pour de vrai.** Passe la souris sur ses pastilles et ouvre sa fiche, sous le cocon puis à un seuil | Toujours le Projectile Magique : le geste du **sort**, jamais l'épée. « Protég**ée** » puis « Étourdi**e** », partout où le mot paraît | ✅ |
| **6d** | Lis les quatre infobulles | Aucune ne dit « il » du boss : « Aucun dégât tant qu'un autre ennemi est debout. » ; « Ne fait rien ce tour-ci. » ; « Son attaque sera jouée deux fois. Gelé, le boss ne joue rien. » ; Déjà-vu finit par « Un étourdissement d'ici là l'annule. » | ✅ |
| **6e** | Bats-la et va jusqu'à la suite | « La Mage oubliée est libre. », puis « **Elle** t'attendra au bout de la prochaine boucle. » : c'est ton héros, le Mage, qui prend sa place | ✅ |

**Avec la partie 3, le Berserker.**

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **7a** | **Le Berserker parle**, puis se transforme. Guette sa hache à l'arrachement, vers 8,4 s | « Combien de fois, maintenant ? » ; « Moi, je ne compte plus. Lui, si. » ; « Frappe plus fort, cette fois. » Ses yeux blanchissent dans l'ombre du casque. La hache **disparaît d'un coup** à cet instant, sans tomber (M173) : dis si cela choque. Même couture propre | ✅ |
| **7b** | **Le combat, pour de vrai**, jusqu'au livre | Toujours la Frappe Téméraire, à l'épée, à 14, 12, puis 35. Au livre : « Le Berserker oublié est libre. » Puis « Il t'attendra… » | ✅ |
| **8** | **Le Premier Héros n'a pas bougé.** Nouvelle partie, flashs « Normaux », boss « Premier Héros », dialogue « Premier combat » | La même scène qu'en `0.7.6`, sept phrases, sans saut à l'éclair. Ses trois attaques : Châtiment 14, Projectile Magique 12, Frappe Téméraire 35 | ✅ |

## La vraie succession, sans debug

Il faut une partie ordinaire gagnée. **Sur Windows** : dans Chrome, `flutter run` peut tout oublier d'un lancement à l'autre. Pour voir le boss suivant sans rejouer cinq actes : « RUN DEBUG », ne touche ni au boss ni au dialogue (« Selon le passe »), puis « Devant le boss final ». Le menu lit la mémoire, il ne l'écrit pas. *Si tu as déjà gagné une vraie partie en `0.7.6`, ce vainqueur t'attend déjà.*

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **9** | **Quitter pendant l'agonie.** Gagne une partie ordinaire et ferme le jeu pendant que le boss parle. Relance, puis regarde qui t'attend | Plus de « Continuer » : la victoire est acquise. Le boss est l'héritier de **ton** héros, à son premier dialogue, « Tu m'as laissé ici… » (« laissée » pour la Mage). Le livre, lui, ne revient pas | ✅ |
| **10a** | **Il se souvient.** Dans une nouvelle partie ordinaire, quitte son combat en fermant le jeu, relance, « Continuer » et rentre | « Partir… Ça, tu sais faire. » ; « Tu m'avais déjà laissé derrière toi. » ; « Cette fois, tu restes avec moi. » | ✅ |
| **10b** | Perds contre lui, puis regarde par « RUN DEBUG » | « J'ai pris ta vie. Et te revoilà. » | ✅ |
| **11** | **La même classe deux fois.** Bats le Paladin oublié avec un Paladin, en partie ordinaire. Va jusqu'à la suite, puis regarde par « RUN DEBUG » | Encore le Paladin oublié, mais un autre : il repart de « Tu m'as laissé ici… », même si le précédent t'avait déjà battu (M172) | ✅ |
| **12** | **Une partie commencée en `0.7.6`**, s'il t'en reste une : « Continuer », jusqu'au Vide | Elle s'ouvre sans erreur. Le Premier Héros est au bout, même si un héros a déjà gagné (M171) | ✅ |

## Les lumières, les appuis, l'écran

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **13a** | **Flashs « Réduits ».** Partie 4, la transformation jusqu'au combat | « Tu m'avais déjà laissé**e** derrière toi. » Pas de décor renversé en noir et blanc ; un voile blanc léger à l'éclair. À la couture, ni trou, ni saut de lumière | ✅ |
| **13b** | Dans ce combat, « Perdre le combat » | « VOUS ÊTES MORT ». Ni livre, ni prix | ✅ |
| **13c** | **Flashs « Désactivés ».** Partie 5 ; clique « Passer » dès la première phrase | Les mots sautent, **pas** la transformation. Aucun éclat ; à l'éclair, le héros laisse la place à la forme divine sans trou ni saut | ✅ |
| **14** | **Animations réduites.** Windows, Accessibilité, Effets visuels, coupe « Effets d'animation », puis relance le jeu. Partie 1, dialogue « Vaincu (gagne aussitot) ». Au livre, ferme-le ; recommence avec Échap appuyé deux fois très vite. **Rallume l'effet après** | Droit à la fin du combat, quatre phrases écrites d'un bloc. Le livre fermé, la suite paraît aussitôt, sans prix, ni secousse, ni balancement. Même en appuyant deux fois, la suite reste à l'écran | ✅ |
| **15a** | **Les appuis trop rapides.** « Scores d'une victoire de », « Le Mage ». Un appui pendant que le livre s'écrit | Tous les chiffres d'un coup ; le livre reste ouvert | ✅ |
| **15b** | Double clic sur « Fermer le livre » | Le prix se joue quand même : ses 0,5 premières secondes n'écoutent rien (M180) | ✅ |
| **15c** | Attends une seconde, puis double-clique, là où « Accueil » va paraître | La suite vient, et elle **reste** : « Accueil » ne répond qu'une fois la page lisible, après 0,7 s. Un clic à côté du bouton ne fait rien | ✅ |
| **15d** | Double clic sur « Accueil » | L'accueil, une seule fois, sans écran noir ni second retour | ✅ |
| **16** | **Le clavier.** Même chose avec « Le Berserker ». Une fois les chiffres écrits, Échap ferme le livre, une touche passe le prix, Échap sort. Essaie Maj, Ctrl et Alt pendant le prix. Sur Android, le bouton « retour » | Échap et « retour » valent le bouton du moment. Maj, Ctrl et Alt seules ne passent rien | ✅ |
| **17** | **Fenêtre étroite.** Dans Chrome, F12 puis Ctrl+Maj+M : 1000 × 460, puis 500 × 900. Un dialogue, puis les scores | Tout se lit. En 500 × 900, le héros reste visible, la phrase du prix passe sous lui, la page de la suite se pose en bas, et « Accueil » se touche sans peine | ✅ |
| **18** | **La fluidité**, en ouvrant chaque héritier une première fois, puis pendant le prix | Aucun arrêt au début de la saisie, ni à l'éclair, ni quand le livre tombe. Le mode debug est plus lent que le vrai jeu : note où cela accroche, et sur quoi | ✅ |

**Test 19 — L'anglais.** Mets Windows ou le navigateur lui-même en anglais, puis relance. Prends la Mage oubliée, « Premier combat », puis « Vaincu (gagne aussitot) ».

| N° | Où | Tu dois lire | |
|:--|:---|:---|:--:|
| **19a** | La carte | *Forgotten Mage*, *Forgotten Paladin*, *Forgotten Berserker* ; *The last fight. Win it, and you leave the loop.* | ✅ |
| **19b** | Le premier dialogue | *You left me here…* ; *We won, but I had to survive in his place.* ; *And now you come back to sacrifice another hero.* ; *I refuse! My grave will not be here!* ; *I will free myself on my own!* | ✅ |
| **19c** | Le combat | *Shielded*, *Stunned*, *Again*, *Déjà vu*. Aucune infobulle ne dit *he* du boss | ✅ |
| **19d** | La fin | *The threads… They are letting me go.*, jusqu'à *This time… don't forg…* ; *The Forgotten Mage is free.* ; *Nothing escapes the loop.* | ✅ |
| **19e** | La suite | *She will be waiting at the end of the next loop.* si ton héros est le Mage, *He* sinon ; *Score:* ; *Home*. Aucun mot français dans la finale ni aux scores. (À l'accueil, « JOUER », « TUTORIEL » et « DICTIONNAIRE » restent en français, comme avant.) | ✅ |

**Tests 20 à 22 — Trois regards, pendant les tests d'avant.**

| N° | Regarde | Tu dois voir | |
|:--|:---|:---|:--:|
| **20** | **Les fils**, en saisie (2b, 6b, 7a) et au prix (5a), pour les trois classes | Chaque fil finit sur le corps, jamais à côté, et le suit quand il bouge | ✅ |
| **21** | **Le héros pris**, au prix et à la suite | C'est la classe de **ton** héros, pas celle du boss vaincu ; ses yeux sont blancs ; il se balance un peu | ✅ |
| **22** | **Le portail**, par « Portail », avec un héritier choisi | Les mêmes chiffres qu'avant : « un boss de 645 PV » | ✅ |

## À juger

**Les choix faits sans toi : M171 à M180 validées en bloc le 30/12/2026.** Reste le point 11, le poids. Tous sont au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_7_heros_vainqueur_decisions_continu.md). **Deux touchent à des décisions déjà prises** : M171 et M178.

1. **M171** — le boss est fixé à la naissance de la partie. **Amende M169** : une partie de la `0.7.6` garde le Premier Héros, même après une victoire. Regarde le test 12 :
2. **M172** — chaque victoire remet la mémoire à neuf, même avec la même classe. Regarde le test 11 :
3. **M173** — l'épée, le bâton et le chapeau tombent ; la hache disparaît d'un coup, ton brief n'en voulant aucune au sol. Si cela choque, il faut un sprite de hache tombée. Regarde les tests 2b, 6b et 7a :
4. **M174** — le film du Premier Héros, le visage caché à genoux, la Mage un peu coupée par la bande. Regarde les tests 2b et 6a :
5. **M175** — après l'éclair, il est le Premier Héros, éclats de pierre et mort compris. Regarde les tests 2c et 4 :
6. **M176** — le prix dure 6,55 s et se passe d'un appui. Regarde le test 5a : trop long à la troisième fois ?
7. **M177** — un seul bouton à la suite, « Accueil », sans « Nouvelle run ». Regarde le test 5b :
8. **M178** — les mots : accords, premier dialogue en cinq phrases, anglais. **Amende M156 et M162** : les infobulles du boss sont réécrites sans « il ». Regarde les tests 6d et 19 :
9. **M179** — le menu DEBUG choisit le boss final et n'écrit rien. Regarde le test 1 :
10. **M180** — un double appui ne fait jamais manquer un temps des scores. Regarde les tests 15b et 15c :
11. **Le poids** — environ 9 Mo d'images de plus à télécharger. Le jeu web passe de 82,4 à 91,9 Mo. Est-ce acceptable ?

## À ne pas noter comme un défaut

- **Le nom de la signature ne s'écrit nulle part** : comme pour tous les ennemis, la pastille et la fiche disent « Attaque Lourde » ou « Attaque Dévastatrice » (B180). Le geste et les chiffres la montrent.
- **« Gelé » reste au masculin** sur la Mage oubliée : ce mot vient du Gel, commun à tous les ennemis. Dis si tu veux l'accorder.
- **Un total de 1 000 tout rond** après « Vaincu (gagne aussitot) » : ce raccourci ne compte aucun ennemi.
- **Rouvrir la `0.7.6`** depuis le site après une victoire en `0.7.7` : elle oublie le vainqueur, et le Premier Héros revient. Les deux partagent le même stockage ; les sauvegardes ne se gardent pas d'une version à l'autre avant la `1.0`.
- **Le livre perdu** quand tu fermes le jeu avant lui : la victoire, elle, est gardée.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| | | | | |

## Annexe — pour l'agent testeur : la succession sans cinq actes

*Essayé sur le web le 30/12 : la méthode va du boss de l'acte 5 jusqu'à l'accueil. Pas essayé sur Windows.* Sur le web, garde le même port et le même profil ; modifie, puis **recharge la page**. Une valeur y est du JSON encodé deux fois. Sur Windows, jeu fermé, **copie d'abord le fichier** et modifie-le avec Python, jamais avec Node, qui écrit `200` pour `200.0` et ferait effacer la sauvegarde : mêmes clés dans `%APPDATA%\com.example\roguelike_card_game\shared_preferences.json`, encodées une seule fois.

```js
// La mémoire. Pour une mémoire de la 0.7.6, ajoute victories: 1.
localStorage.setItem('flutter.final_boss_memory_v1', JSON.stringify(JSON.stringify(
  {defeats: 0, returnHeard: false, fightOpen: false, lastVictor: 'paladin'})));
// Écris la mémoire AVANT de créer la partie, puis recharge : le boss est fixé à la naissance.
// La sauvegarde d'une partie ordinaire, dès l'arrivée sur la carte : la pose devant le boss de l'acte 5.
const s = JSON.parse(JSON.parse(localStorage.getItem('flutter.run_save'))), r = s.run;
const boss = r.mapNodes.filter(n => n.type === 'boss').map(n => n.id);
const avant = r.mapNodes.find(n => n.connections.some(c => boss.includes(c)));
avant.isCompleted = true; r.currentNodeId = avant.id;
r.act = 5; r.biome = r.biomeOrder[4];   // à ne pas refaire une fois dans le Vide
Object.assign(r.heroStats, {maxPv: 999, currentPv: 999, might: 200});
// delete r.finalBossClass;             // une partie de la 0.7.6 (test 12)
localStorage.setItem('flutter.run_save', JSON.stringify(JSON.stringify(s)));
```

- **Changer de boss une fois dans le Vide** demande deux écritures : `r.finalBossClass = 'mage'`, et `n.bossId = 'mage_oubliee'` sur chaque nœud de type `boss`.
- **Pour aller vite** : `r.pendingDrafts = 0`, `maxMana` et `currentMana` à 20, `might` à 2000, `r.cardsPerTurn = 8`. **Pour perdre** : `maxPv` et `currentPv` à 20.
- **Les têtes de la carte de l'acte 5** restent celles du premier lieu : c'est l'effet de la pose, pas un défaut.

Bats ce boss, entre dans le Vide, recharge et refais la pose, sans la ligne de l'acte : le boss final est devant toi, dans une partie ordinaire.
