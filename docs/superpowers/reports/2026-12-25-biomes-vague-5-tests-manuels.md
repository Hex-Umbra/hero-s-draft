# Vague 5 — `0.7.5` — les Abysses — tests manuels

**Branche** : `feat/v0.7.5-abysses` · **Fichier de lot** : [lourd](../../chantiers/chantier_biomes/spec/vague_5_abysses_lourd_spec.md) · **Décisions prises sans toi** : [M103 à M109](../../chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md)
**Testé le** : 26/12/2026 · **Résultat** : ✅ les vingt tests validés en bloc par le propriétaire, sans relevé étape par étape ; des points « À juger », les neuf premiers sont validés, les trois autres restent sans réponse

**Ce que la vague change.** L'acte 5 se joue aux Abysses, une mer noire où un œil géant bouge à l'horizon. Tu y croises huit créatures neuves et un boss parmi trois. Le Reflet te renvoie tes dernières cartes. La Tentatrice te vole une carte et retourne tes attaques contre toi. Le Passeur approche d'une rive à chaque tour. Les cinq actes ont enfin cinq lieux.

**Vingt tests.** Les plus importants sont les trois boss, tests 6 à 14. Mets ✅ ou ❌ dans la dernière colonne, puis passe à [À juger](#à-juger).

**Déjà joué une fois par un agent**, dans le navigateur, sur `7f3aca15` : les vingt tests, dont un vrai combat gagné contre chaque boss. Ce livret dit ce qui s'est vu à l'écran. Ce qui n'allait pas est à [Défauts trouvés](#défauts-trouvés) : inutile de le noter une seconde fois.

## Comment faire

**Lancer le jeu** : `flutter run -d chrome` ou `flutter run -d windows`. Le menu DEBUG n'existe pas dans un jeu construit pour la sortie.

**Aller aux Abysses** : à l'accueil, « RUN DEBUG ». Choisis un héros, un passif, deux cartes de ce passif et trois autres, puis « ENTRER DANS L'UMBRA ». Sur la carte, ouvre la poignée violette « DEBUG » au bord gauche, onglet « Run » : écris 5 dans « Aller a l'acte (regenere la carte) », puis **Entrée**.

**Ouvrir un boss** : même onglet, « Boss de fin d'acte (sur les trois noeuds) », clique son nom. Ferme le tiroir et remonte la carte à la molette : les boss sont tout en haut. Clique une tête reliée à ta position.

**Passer au boss suivant** : en combat, « DEBUG », « Gagner le combat », puis choisis tes récompenses. Tu arrives à l'acte 6 : **écris de nouveau 5**, puis choisis le boss.

| Héros | Passif | Ses cinq cartes | Pour |
|:---|:---|:---|:---|
| **Le Paladin** | Ferveur | Fléau béni, Riposte, Frappe, Défense, Concentration | les créatures, le Reflet |
| **Le Berserker** | Frénésie | Moulinet, Tourbillon, Frappe, Frappe Lourde, Défense | la Tentatrice |
| **Le Mage** | Canalisation | Cataclysme, Méditation, Frappe, Frappe Lourde, Défense | le Passeur |

- **Chaque champ se valide par Entrée.** Une run de debug ne sauvegarde rien.
- **Avant un combat**, onglet « Heros » : « PV max » 999 et « Chance de critique (%) » 0. **En combat**, clique « Soin complet » : tes PV ne montent pas seuls.
- **En combat** : « Mana plein », « Armure », un champ de PV par ennemi, « 0 PV », « Passer le seuil (… PV) », « Faire apparaitre » et « +1 Gel ». Pour le gel, la première ligne est ton héros, les suivantes les ennemis.
- **Jouer une attaque** : clique la carte, puis l'ennemi. Une carte sans cible se glisse vers le haut.
- **La fiche d'un ennemi** : clique dessus sans carte choisie. **Une infobulle** : passe la souris sur la pastille de son coup.

**Ce que le menu ne permet pas**
- Forcer la Séduction : elle reste un tirage. Le test 10 la monte à 30 % et te donne beaucoup d'attaques.
- Ouvrir une élite, ou faire apparaître un champion.
- Changer le passif d'une run : pour un autre héros ou un autre passif, relance une « RUN DEBUG ».

**Les boss à l'acte 5.** Leurs coups montent sous 67 %, puis sous 34 % de leurs PV.

| | PV | Seuils | Au début | 2ᵉ palier | 3ᵉ palier |
|:---|:---:|:---:|:---|:---|:---|
| **Reflet** : par carte | 384 | 257, 130 | coup 6, Armure 12, Puissance 2 | 8, 16, 2 | 10, 20, 3 |
| — cartes retenues | | | 2 | 3 | 3 |
| **Tentatrice** : Baiser | 352 | 235, 119 | 5 | 6 | 8 |
| — Trahison, **par mana de la carte** | | | coup 5, Armure 12, Puissance 2 | 6, 16, 2 | 8, 20, 3 |
| — Séduction | | | 10 % | 20 % | 30 % |
| **Passeur** : Rame | 400 | 267, 135 | 8 | 10 | 13 |
| — L'autre rive | | | 33 | 44 | 55 |
| — durée d'une traversée | | | 4 tours | 3 | 3 |

---

## Le lieu et ses créatures

Avec le Paladin.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **1** | **Le lieu et son œil.** Va à l'acte 5, puis entre dans un combat ordinaire. Regarde le fond une vingtaine de secondes | « Les Abysses » s'annonce ; le titre dit « Les Abysses — Acte 5 ». Fond en noir et blanc. L'œil regarde de côté, ouvre sa pupille, cligne, puis recommence. Deux ou trois ennemis | ✅ |
| **2** | **Les animations réduites.** Dans Windows : Paramètres, Accessibilité, Effets visuels, coupe « Effets d'animation ». Reviens au combat. Garde ce réglage, ouvre le Reflet et regarde-le, puis remets les animations | L'œil reste ouvert et fixe. Le tourbillon du Reflet ne tourne plus, aucun grain ne s'en échappe. Sa boîte « Il retient » se remplit toujours. Tout repart quand tu remets le réglage | ✅ |

**Test 3 — Les huit créatures neuves.** Dans un combat ordinaire de l'acte 5, « Faire apparaitre », clique « + » et son nom, puis « 0 PV » sur les autres. Pour la suivante, fais-la apparaître avant de retirer la précédente. *Une créature aussi fait des coups critiques : une fois et demie le nombre annoncé (33 pour 22). Refais alors un tour.*

| Créature | PV | Tu dois voir | |
|:---|:---:|:---|:--:|
| **Méduse luisante** | 95 | Seule, Piqûre à 19. Ajoute une Stèle, mets la Stèle à 100 PV et finis ton tour : la Méduse annonce Lueur. Au tour d'après, elle lui rend 22 PV | ✅ |
| **Étoile tombée** | 104 | Éclat à 19. La frapper te rend parfois Vulnérable (15 % des coups). « 100 % » dans le menu : à chaque coup | ✅ |
| **Œil errant** | 73 | Regard à 17, et tu deviens Vulnérable. Puis Rayon à 23, qui traverse l'Armure : tu en perds 29, à cause du Vulnérable | ✅ |
| **Tentacule** | 87 | Étreinte à 23. Blesse-le d'abord : il reprend 12 PV. Avec « Armure » à 50, il ne reprend rien | ✅ |
| **Stèle éveillée** | 147 | Avec une autre créature, Runes : 29 d'Armure à l'autre, **rien pour elle**. Puis Chute à 48. Seule, Chute à chaque tour | ✅ |
| **Cultiste** | 154 | Dague à 22. « Passer le seuil (76 PV) » : « Le masque tombe ! », son image change. Le coup déjà annoncé (22) part encore ; le suivant est Révélation, à 51 | ✅ |
| **Murène d'étoiles** | 132 | Plongée : elle ne frappe pas, mais annonce 66. Puis Morsure à 66. Elle esquive parfois (15 %) | ✅ |
| **Roue d'yeux** | 216 | Rayons, 16 × 3. Puis Éclat à 56, et 1 Faiblesse sur toi | ✅ |

**Test 4 — Les quatre créatures déjà connues.** Même façon de faire. Rien n'a changé dans leur jeu : regarde surtout si elles sont bien posées sur ce fond. À l'acte 5, les deux élémentaires ne sortent qu'à l'élite. Le Golem et la Liche n'y sortent jamais : ils attendent les boucles suivantes.

| Créature | PV | Tu dois voir | |
|:---|:---:|:---|:--:|
| **Élémentaire de foudre** | 192 | 56 et 4 Foudre, puis 40 et 4 Foudre | ✅ |
| **Élémentaire de givre** | 280 | 40 et 5 Gel, puis 56 et 5 Gel. Il ne vit plus qu'aux Abysses | ✅ |
| **Golem moine** | 286 | 61 à chaque coup, avec du Feu, du Gel, puis de la Foudre ; ensuite 69 d'Armure | ✅ |
| **Liche mineure** | 269 | 69 d'Armure ; 95 ; un soin de 52 ; puis 69 à travers l'Armure | ✅ |

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **5** | **Les têtes sur la carte du monde.** Réécris 5 dans « Aller a l'acte », sans choisir de boss, et remonte tout en haut. Survole chaque tête | Trois têtes différentes : le Reflet, la Tentatrice, le Passeur. L'infobulle donne le nom et la récompense : Cartes ou Relique. Celle de la récompense d'XP parle d'une carte du deck qui gagne un niveau. La tête du Reflet est celle de ton héros, en blanc | ✅ |

## Le Reflet

Avec le Paladin.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **6a** | Ouvre le Reflet. **Avant de jouer**, regarde-le | Ta silhouette toute blanche, l'arme en noir, un tourbillon noir qui tourne, un liseré violet. Il annonce « … il t'observe ». À gauche, « Il retient » a deux places vides | ✅ |
| **6b** | Joue Défense, Frappe, puis Fléau béni | Les places se remplissent, puis ne gardent que **les deux dernières cartes** : deux coups à 6. Fléau béni frappe deux fois, mais ne prend qu'une place | ✅ |
| **6c** | Finis ton tour | Il ne fait rien, puis annonce « 6×2 » | ✅ |
| **6d** | Joue Frappe, puis Défense, et finis ton tour | Il te frappe deux fois à 6. Il annonce ensuite un coup à 6 et 12 d'Armure pour lui | ✅ |
| **6e** | Joue Frappe, puis Concentration, et finis ton tour | Il annonce un seul coup, à 8 : la Puissance est déjà dedans | ✅ |
| **7a** | **Ses paliers.** Joue une carte, puis « Passer le seuil (257 PV) » | « Le miroir s'éclaircit ! ». La boîte passe à trois places et à des nombres plus grands. **Le coup déjà annoncé ne change pas.** Le tourbillon accélère | ✅ |
| **7b** | Finis ton tour. Au suivant, « Mana plein », puis Frappe, Riposte et Fléau béni ; finis ton tour | « 8×3 ». Riposte blesse et protège : elle compte comme un coup | ✅ |
| **7c** | « Passer le seuil (130 PV) », joue deux attaques puis Défense, finis ton tour | « Le miroir est parfait ! », puis deux coups à 10 (« 10×2 ») et 20 d'Armure pour lui. *Concentration ne sert qu'une fois par combat : elle est partie au test 6e* | ✅ |
| **7d** | Finis un tour sans jouer de carte | « … il t'observe » : il ne fera rien au tour d'après | ✅ |
| **7e** | Joue une attaque et finis ton tour. Puis « +1 Gel » six fois sur lui, et finis encore ton tour | Gelé, il ne renvoie rien, et ce coup est perdu | ✅ |
| **8** | **Un vrai combat.** Avant : « PV max » 150, « Puissance » 15. Rouvre le Reflet, « Soin complet », puis plus de triche | Rien ne bloque jusqu'à la récompense. Note si l'ordre de tes cartes compte vraiment, et si c'est trop dur ou trop facile | ✅ |

**Test 9 — Le Reflet selon le héros.** Il faut une run par héros : fais le Berserker et le Mage en arrivant à leur boss, plus bas.

| Héros | Tu dois voir, sur la carte puis en combat | |
|:---|:---|:--:|
| **Le Paladin** | Son épée et son bouclier en noir | ✅ |
| **Le Berserker** | Ses deux haches en noir | ✅ |
| **Le Mage** | Son bâton, sa flamme et son livre en noir | ✅ |
| *Pour les trois* | *Il te fait face comme dans un miroir ; le tourbillon est sur le torse ; la tête de la carte est la bonne* | ✅ |

## La Tentatrice

Avec le Berserker. Il n'a jamais d'Armure : ses coups sur lui-même portent en entier.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **10a** | Ouvre la Tentatrice. Regarde ta main | « ♥ 10 % » sur chaque carte qui blesse et sur Frappe Téméraire ; rien sur Défense. Elle annonce 5 et « vole une carte » | ✅ |
| **10b** | Joue Frappe, puis Frappe Lourde | Au-dessus de la défausse, la carte « visée » : Frappe, puis Frappe Lourde. Une attaque séduite compte aussi : elle peut être volée | ✅ |
| **10c** | Finis ton tour | 5 dégâts. Frappe Lourde va se placer à sa droite, « Volée ». Elle annonce 10 et « joue Frappe Lourde » : 5 par mana, et la carte en coûte 2 | ✅ |
| **10d** | Finis ton tour | 10 dégâts d'un seul coup, puis la carte retourne à la défausse | ✅ |
| **10e** | Joue Défense en dernier, finis ton tour | Elle vole Défense et annonce 12 d'Armure pour elle | ✅ |
| **10f** | Finis ce tour. Au suivant, celui du Baiser, ne joue rien et finis-le | Elle ne vole rien. Sa Trahison est un simple coup à 5 | ✅ |
| **11a** | **La Séduction.** Avant le combat : onglet « Deck », ajoute dix Frappe ; onglet « Heros », « Mana max » 20 ; onglet « Run », « Cartes par tour » 10. Rouvre-la et passe ses deux seuils (235, puis 119 PV) | « Elle t'envoûte ! », puis « Tu ne peux plus lui résister ! ». Le jeton passe à 20 %, puis à 30 % (à dix cartes, elles se recouvrent et cachent le « % »). Le même nombre est parmi les états de ton héros | ✅ |
| **11b** | Remets-lui 352 PV, puis joue tes attaques une à une, un ou deux tours | Le jeton reste à 30 %. Environ une attaque sur trois est séduite, d'une de ces deux façons | ✅ |
| — | *« Le héros refuse d'attaquer ! »* | La carte grise, tremble et tombe à la défausse. **Le mana n'est pas pris** | ✅ |
| — | *« Le héros se frappe ! »* | Le mana est pris. Tu perds les trois quarts du nombre écrit sur la carte : 5 pour une Frappe à 6, 9 pour une Frappe Lourde à 12. Elle n'a rien | ✅ |
| **11c** | Quand elle tient une carte, fais apparaître une créature, puis mets la Tentatrice à « 0 PV » | La carte revient à la défausse. Les jetons ♥ disparaissent | ✅ |
| **12** | **Un vrai combat.** Relance une run avec le Berserker : « PV max » 150, « Puissance » 15. Ouvre-la, « Soin complet », puis plus de triche | Rien ne bloque jusqu'à la récompense. Ton deck a toutes ses cartes après. Note si la Séduction amuse ou agace | ✅ |

## Le Passeur

Avec le Mage.

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **13a** | Ouvre le Passeur, ne joue rien | Une piste et sa petite barque, « l'autre rive dans 4 tours ». Il annonce 8. À l'orbe de mana, « l'obole est prête ». Deux de tes trois cristaux portent une flèche : ils passeront au tour suivant, le troisième sera pris | ✅ |
| **13b** | Finis ton tour ; le jeu demande « 2 Mana en réserve. Terminer le tour ? », confirme | « Tu paies l'obole », « la barque est retenue ». Tu perds 8 PV. Tu as ensuite 5 manas, et la rive est toujours dans 4 tours | ✅ |
| **13c** | Mets « Mana » à 0 et finis ton tour, trois fois | Pas d'obole. 8 dégâts par tour ; la barque avance : 3 tours, 2 tours, puis « l'autre rive à ce tour » | ✅ |
| **13d** | Regarde ses pastilles | Deux : 33, et en or « 1 : ⚔ 8 », ce qui reste du coup si tu paies | ✅ |
| **13e** | Garde du mana et finis ton tour | 8 dégâts seulement. La rive s'annonce encore au tour d'après | ✅ |
| **13f** | « Mana » à 0, finis ton tour | « L'autre rive ! » : 33 dégâts, l'écran tremble. La barque touche la rive, puis repart à 4 tours | ✅ |
| **14a** | **Ses paliers.** « Passer le seuil (267 PV) », puis va jusqu'à la rive sans payer | « Le courant l'emporte ! ». Il rame ensuite à 10. La traversée en cours garde ses 4 tours et finit à 44 ; la suivante en dure 3 | ✅ |
| **14b** | « Passer le seuil (135 PV) », puis finis ton tour | « La rive t'appelle ! ». Il rame ensuite à 13, et la rive frappera à 55 | ✅ |
| **14c** | « +1 Gel » six fois sur lui, garde du mana, finis ton tour | Il ne rame pas, la barque ne bouge pas, et **ton mana n'est pas pris** | ✅ |
| **14d** | **La rive qui tue.** À « l'autre rive à ce tour », mets « PV » à 20 et « Mana » à 0, puis finis ton tour | « VOUS ÊTES MORT », avec « Menu Principal » et « Changer de Classe » | ✅ |
| **14e** | **Un vrai combat.** Avant : « PV max » 150, « Puissance » 15, et allume la puce « attack » sous « Puissance : cibles » : elle est éteinte chez le Mage. Rouvre-le, « Soin complet », puis plus de triche | Rien ne bloque jusqu'à la récompense. Note si payer l'obole est un vrai choix | ✅ |

## Le reste

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **15** | **Les fiches.** Ouvre celle de chaque boss à son premier tour | Reflet, « Miroir » : 2 cartes, 6, 12 et 2. Tentatrice, « Voleur de cartes » : 5, 12 et 2, et « Séduction » : 10 %. Passeur, « Traversée » : 4 tours, un coup de 33, 1 Mana. Le palier suivant y est écrit, pas les deux | ✅ |
| **16** | **L'anglais.** Le jeu suit la langue du navigateur ou de Windows : mets l'anglais en premier, puis relance. Ouvre l'acte 5 et les trois boss ; le menu DEBUG reste en français, noms des boss compris | « The Abyss — Act 5 » ; Reflection, Temptress, Ferryman ; « It remembers », « targeted », « the toll is ready » ; le jeton dit « 10% », sans espace. Aucun mot français hors du menu DEBUG | ✅ |
| **17** | **Un écran étroit.** Dans Chrome : F12, puis Ctrl+Maj+M, 1000 × 460. Ouvre les trois boss et joue deux tours de chacun | La boîte du Reflet, la carte volée, la carte visée, la piste et l'obole se lisent. Rien ne couvre les barres de PV, les pastilles ni ta main | ✅ |
| **18** | **La boucle des cinq actes.** Écris 1, 2, 3, 4, puis 5 dans « Aller a l'acte ». Écris ensuite 6, puis 5, puis 6, cinq fois | La Forêt, le Cimetière, le Donjon, les Enfers, les Abysses. L'acte 6 change de lieu d'une fois à l'autre, et ce n'est **jamais** les Abysses | ✅ |
| **19** | **Un ancien lieu.** Acte 2, ouvre le Roi exhumé, mets-le à 1 PV et frappe-le. Puis acte 4, ouvre le Cerbère et finis un tour | Rien n'a bougé : le Roi tombe en trois os ; le Cerbère a ses trois têtes, et deux mordent à 7 | ✅ |
| **20** | **La fin de tour ordinaire.** Avec le Mage, dans un combat sans Passeur, finis ton tour sans rien jouer | Pas d'obole : tes trois cristaux portent la flèche. Le premier appui prévient, le second finit le tour. Ta main part à la défausse, et tu as 6 manas au tour suivant | ✅ |

## À juger

**Les choix faits sans toi.** Dis « ok », ou lesquels renverser ; tous sont expliqués au [fichier des décisions](../../chantiers/chantier_biomes/spec/vague_5_abysses_decisions_continu.md).

1. **M103** — la Stèle couvre les autres, **pas elle-même**. C'est une exception à M93, qui disait « tous les ennemis » : ✅ validé le 26/12
2. **M103** — les PV et les coups des huit créatures. À l'acte 5, l'Étoile tombée ne sort jamais à l'élite : ✅ validé le 26/12
3. **M104** — la Tentatrice ne vole qu'une carte du tour qui finit ; si tu n'as rien joué, elle ne vole rien : ✅ validé le 26/12
4. **M105** — une attaque refusée ne coûte rien, mais une signature refusée part quand même en recharge : ✅ validé le 26/12
5. **M105** — une attaque retournée devient un seul coup sur toi : son Armure, sa pioche et ses états sont perdus : ✅ validé le 26/12
6. **M106** — l'obole est prise avant tout le reste, reliques de fin de tour et *Canalisation* comprises : ✅ validé le 26/12
7. **M107** — qui réduit les animations voit l'œil ouvert et fixe, sans même un clignement : ✅ validé le 26/12
8. **M108** — la Forêt ne remplace plus un lieu absent : un sixième lieu devra arriver entier : ✅ validé le 26/12
9. **M109** — le Reflet s'appelle « **Reflection** » en anglais ; tous les autres mots sont au fichier : ✅ validé le 26/12
10. **M96**, sa mise à l'écran — la boîte « Il retient » montre **le genre du geste** (coup, Armure, Puissance), pas l'image de la carte :

**À l'usage**

11. La difficulté de chaque boss, jouée pour de vrai :
12. Les cris te tutoient (« Tu paies l'obole »), les fiches te vouvoient (« votre tour ») :

## À ne pas noter comme un défaut

- Le Reflet qui ne fait rien au premier tour.
- Un tour ou deux sans aucune attaque séduite, même à 30 %.
- Le jeu te prévient avant de finir le tour même quand l'obole va prendre du mana : c'est voulu (M106).
- Le contour jaune autour d'un boss que tu viens de viser : tous les ennemis l'ont.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| 1 | 13a, 20 | Sous l'orbe de mana, « +2 au prochain tour » est coupé par le bas de l'écran : on n'en voit que le haut des lettres, à toutes les tailles essayées. Déjà là en `0.7.4` | moyen | corrigé : la légende passe au-dessus de l'orbe, sous l'obole |
| 2 | 13a | Dans le navigateur, au premier Passeur : le signe de la barque, à gauche de la barre de PV, est noir sur noir, et le reste tant que son nombre ne change pas. Les anciens boss essayés ne l'ont pas | mineur | corrigé : le signe est redessiné quand la police arrive |
| 3 | 7a, 14a | Dès le 2ᵉ palier, deux signes identiques côte à côte près de la barre : deux miroirs au Reflet, deux barques au Passeur. L'un est le trait, l'autre le palier | mineur | corrigé : les paliers portent ✨ au Reflet, 🌊 au Passeur |
| 4 | 15 | La fiche de la Tentatrice dit « il » (« Il vole… »), ses cris disent « elle » | mineur | corrigé : « Vole la dernière carte… », sans « il » |
| 5 | 11a | À dix cartes en main, le « % » du jeton de Séduction est caché par la carte voisine | mineur | laissé : le nombre se lit, survoler la carte montre le « % » |
