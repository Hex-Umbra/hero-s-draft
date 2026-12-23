# Vague 4 — `0.7.4` — les Enfers — tests manuels

**Branche** : `feat/v0.7.4-enfers` · **Compte rendu** : [vague 4](2026-12-23-biomes-vague-4-compte-rendu.md) · **Fichier de lot** : [lourd](../../chantiers/chantier_biomes/spec/vague_4_enfers_lourd_spec.md)
**Testé le** : 23/12/2026 · **Résultat** : 49 ✅ · 0 ❌ — validés en bloc par le propriétaire, sans relevé étape par étape ni plateforme précisée, étapes 🆕 comprises. Les points [à juger](#à-juger) n'ont pas reçu de réponse une à une : ils sont gardés tels quels, sauf le premier, M84 à M90, validé en bloc le 23/12.

**Ce que la vague change.** L'acte 4 se joue aux Enfers : 12 créatures, dont six neuves, et trois boss neufs. Le Cerbère a trois têtes, chacune avec ses PV et son coup. Le Juge interdit un type de carte à chaque tour et compte les fautes. Le Marchand tend des Contrats à signer ou à refuser. L'acte 5 se joue encore en Forêt : c'est normal.

**Par où commencer.** Le **parcours court** (20 min) suffit pour l'essentiel. Viennent ensuite le détail par boss, puis [À juger](#à-juger) : la vague s'est faite sans arrêt, c'est là que tes réponses comptent le plus. Mets ✅ ou ❌ dans la dernière colonne.

**Ce que personne n'a encore essayé** : le son, la version Windows, un vrai écran tactile. 🆕 marque une étape jamais jouée à l'écran par un agent ; ses chiffres viennent du code.

## Comment faire

**Aller aux Enfers** : à l'accueil, « RUN DEBUG », choisis un héros et cinq cartes, « ENTRER DANS L'UMBRA ». Pour ce cahier, prends **Le Paladin** avec Percée, Rempart brisé, Frappe, Balayage et Défense : le Juge demande trois Attaques en main. Sur la carte, ouvre la poignée violette « DEBUG » au bord gauche, onglet « Run » : écris 4 dans « Aller a l'acte (regenere la carte) », puis **Entrée**.
**Ouvrir un boss** : même onglet, « Boss de fin d'acte (sur les trois noeuds) », clique son nom. Ferme le tiroir, puis **remonte la carte à la molette** : les boss sont tout en haut. Les trois têtes sont celles du boss choisi ; clique-en une reliée à ta position par un trait.
**Passer au boss suivant** : dans le combat, « DEBUG », « Gagner le combat ». Choisis deux cartes, « CONFIRMER LA SÉLECTION ». Tu arrives à l'acte 5 : **écris de nouveau 4**, puis choisis le boss.

- **Tous les champs se valident par Entrée.** Une run de debug ne sauvegarde rien et ne touche pas à ta vraie partie.
- **Pour être tranquille**, avant un boss : onglet « Heros », « PV max » 999. Tes PV restent à 100 jusqu'à « Soin complet », en combat.
- **En combat**, onglet « Combat » : « Soin complet », « Mana plein », « Armure », un champ de PV par ennemi, « Passer le seuil (… PV) », « Faire apparaitre » et les charges « +1 Feu », « +1 Gel ». Pour les charges, la première ligne est ton héros, les suivantes les ennemis dans l'ordre de la liste.
- **Pour lire les chiffres exacts** : onglet « Heros », « Chance de critique (%) » à 0.
- **Le Paladin gagne 3 d'Armure à la fin de chaque tour** : tu perds donc 3 PV de moins que les coups annoncés ci-dessous.
- **La fiche d'un ennemi** : clique dessus sans carte choisie. **Une infobulle** : passe la souris sur la pastille de son coup.
- **Évite** « Faire apparaitre » avec la Mordeuse, la Veilleuse ou la Hurleuse : ces têtes sortent sans leur corps. C'est propre au menu.

**Les valeurs attendues des boss, à l'acte 4**

| | PV | Ses coups |
|:---|:---|:---|
| **Cerbère** — Mordeuse | 157 | Morsure 7, puis Mâchoires 15 |
| — Veilleuse | 65 | Morsure 7, puis Veille : +20 d'Armure aux deux autres |
| — Hurleuse | 65 | Hurlement : +2 de Puissance aux deux autres, puis Morsure 7. Seule, elle mord à chaque tour |
| — chaque tête coupée | | +2 de Puissance à celles qui restent |
| **Juge des damnés** | 262 | Maillet 11 (Attaques interdites), puis Sentence 9 (Compétences interdites) |
| — chaque faute | | +4 à la Sentence ; +7 sous 50 % |
| **Marchand d'âmes** | 354 | Coup de plume 9, puis Recouvrement 15 |

| Contrat | Si tu signes | Si tu refuses |
|:---|:---|:---|
| **de force** | +5 de Puissance | +2 de Puissance pour lui |
| **de mana** | +1 mana, tout de suite puis à chaque tour | son Coup de plume frappe une fois de plus |
| **de sang** | 15 % de tes PV max rendus | il récupère 21 PV |
| *chaque Contrat signé* | *7 PV à la fin de chaque tour, à travers l'Armure* | |

À l'acte 9 : Cerbère 398, 166 et 166 PV ; Juge 663 PV, Maillet 15, Sentence 13, +5 par faute, +10 sous 50 % ; Marchand 895 PV, 10 PV par Contrat et par tour.

---

## Parcours court — 20 minutes

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **C1** | Va à l'acte 4 | « Les Enfers » s'annonce en grand. Le titre dit « Les Enfers — Acte 4 » | ✅ |
| **C2** | Entre dans un combat | Le soleil noir en fond, des ennemis bien posés au sol | ✅ |
| **C3** | Ouvre le **Cerbère** | Une seule bête, trois barres de PV, le nom seulement en haut | ✅ |
| **C4** | Finis ton tour | La Mordeuse et la Veilleuse mordent à 7, la Hurleuse leur donne +2 de Puissance | ✅ |
| **C5** | Mets la Veilleuse à 1 PV, frappe-la | Sa tête tombe et laisse un cou tranché. « Les têtes enragent ! » : +2 de Puissance aux deux autres, dont les barres se recentrent | ✅ |
| **C6** | Finis tes tours jusqu'à ce que la Hurleuse annonce de nouveau « +2 » (un tour sur deux). Coupe alors la Mordeuse | La Hurleuse, restée seule, montre aussitôt une morsure à la place de son hurlement | ✅ |
| **C7** | Coupe la dernière | La bête s'efface, puis la récompense s'ouvre après un instant. Elle mène à l'acte 5 : reviens à l'acte 4 | ✅ |
| **C8** | Ouvre le **Juge des damnés** | « Interdit : Attaques » sous sa barre, une croix rouge sur tes Attaques, une balance violette près de ton héros | ✅ |
| **C9** | Joue trois Attaques, finis ton tour | La balance penche et dit « 3 fautes ». Il annonce ensuite une Sentence de 21 et interdit les Compétences | ✅ |
| **C10** | Finis ton tour sans jouer de Compétence | 21 dégâts (18 avec le Paladin), et la balance se redresse | ✅ |
| **C11** | Deux tours de suite, joue seulement ce qui est permis, ou rien | « Innocent ! » : la Sentence ne fait que 9, et il devient Vulnérable. Tes coups font la moitié de dégâts en plus | ✅ |
| **C12** | Ouvre le **Marchand d'âmes** | Un parchemin en plus de ta main, tout à droite de l'éventail | ✅ |
| **C13** | Survole-le | Ce que tu gagnes, ce que tu paies, et ce que lui gagne si tu refuses | ✅ |
| **C14** | Signe-le : glisse-le, ou touche-le puis touche ton héros | +5 de Puissance. Une feuille se suspend à gauche du Marchand, avec « −7 PV par tour » dessous | ✅ |
| **C15** | « Armure » à 50, finis ton tour | L'Armure arrête son coup, mais pas la dette : tu perds 7 PV | ✅ |
| **C16** | Au Contrat suivant (tour 3 : une offre un tour sur deux), finis ton tour sans signer | Le parchemin va vers lui : « Il signe à votre place ! ». Une feuille grise se suspend à sa droite, « Signé par lui » | ✅ |

---

## Le Cerbère, à l'acte 4

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **T1** | Deux têtes à 1 PV et sans Armure, joue « Balayage » | Elles tombent ensemble ; un seul cri, « Les têtes enragent ! +4 Puissance » | ✅ |
| **T2** | Rouvre le Cerbère. Une tête à 1 PV, pose « +1 Feu » dessus, finis ton tour | Elle tombe au début du tour ennemi, et la rage vient aussitôt | ✅ |
| **T3** | Rouvre-le. Pose « +1 Gel » six fois sur une seule tête, finis ton tour | Elle seule gèle ; les deux autres agissent | ✅ |
| **T4** | Joue une carte de mêlée sur une tête de côté | La bête bouge d'un bloc, les barres ne sautent pas | ✅ |
| **T5** | Ouvre la fiche de chaque tête, puis clique le corps | Une fiche par tête ; le corps n'ouvre rien | ✅ |

## Le Juge des damnés, à l'acte 4

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **J1** | Au premier tour, joue « Châtiment », la signature d'attaque du Paladin | Elle porte la croix rouge ; la jouer compte une faute. Le Mage n'a que des signatures de Compétence : teste-le au tour de la Sentence | ✅ |
| **J2** | À un tour « Interdit : Attaques », « Passer le seuil », puis fais trois fautes (« Mana plein » au besoin) et finis ton tour | « Chaque faute pèse double ! » au passage du seuil ; la Sentence annonce 30 | ✅ |
| **J3** | Au tour de la Sentence, avec des fautes, pose-lui « +1 Gel » six fois, finis ton tour | Il ne frappe pas et garde le compte. Il annonce le Maillet, et la Sentence gardée tombe au tour d'après | ✅ |
| **J4** | Survole la pastille de son coup, à droite de sa barre, à un tour de Maillet puis à un tour de Sentence sans faute | Maillet : le prix d'une faute. Sentence : ce prix et, tant que tu n'as aucune faute, ce que rapporte l'innocence | ✅ |
| **J5** | Après « Innocent ! », ouvre sa fiche à chaque tour. Au tour du Maillet, joue une Attaque, sinon une nouvelle innocence remet le compte à deux | Le Vulnérable tient deux de tes tours, pas plus : la fiche dit « encore 2 tours », puis « encore 1 tour ». Le 2 à côté de l'icône est sa force, il ne baisse pas | ✅ |

## Le Marchand d'âmes, à l'acte 4

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **M1** | Signe tout pendant trois offres (tours 1, 3 et 5) | Force, mana, puis sang ; la dette monte à 7, 14, puis 21 | ✅ |
| **M2** | Rouvre-le. Blesse-le d'au moins 21 PV, puis refuse tout pendant trois offres | Il gagne 2 de Puissance, puis un coup de plus, puis 21 PV. Pas assez blessé, il en reprend moins | ✅ |
| **M3** | « Passer le seuil » | « Tout doit partir ! » : dès le tour suivant, une offre à chaque tour, plus un tour sur deux | ✅ |
| **M4** | Rouvre-le. Signe les trois premières offres, « Passer le seuil », refuse les trois suivantes. Regarde à l'écran large, puis dans une petite fenêtre | Trois feuilles de chaque côté ; rien ne se recouvre au point de ne plus se lire | ✅ |
| **M5** | Avant le combat, sur la carte : onglet « Deck », « Ajouter une carte », clique « Frappe » jusqu'à dix cartes ; onglet « Run », « Cartes par tour » à 10. Ouvre le Marchand | Dix cartes et une offre. Les onze s'attrapent ; serrées, leur nom se lit en les survolant | ✅ |
| **M6** | Blessé, signe le Contrat de sang (troisième offre, tour 5) juste après avoir lancé une Attaque | Le nombre vert dit les PV vraiment rendus : « +150 PV » avec 999 PV max. Jamais « +0 » | ✅ |
| **M7** | Mets ses PV à 1. Signe, puis lance aussitôt une Attaque | Il meurt quand la carte le touche, pas avant | ✅ |
| **M8** | **À garder pour la fin** : la run s'arrête là. Un Contrat signé, « PV » à 5, « Armure » à 99, finis ton tour | Tu meurs de la dette | ✅ |
| **M9** | Tue-le avec des Contrats de force et de mana signés, puis ouvre un autre combat | Plus aucune feuille, ni Puissance, ni mana en plus | ✅ |

## Les six créatures neuves, à l'acte 4

Dans un combat ordinaire, « Faire apparaitre », puis « + » et son nom. Ensuite « 0 PV » sur les autres, pour l'avoir seul. *Un coup critique fait monter les dégâts.*

| N° | Ennemi | Tu dois voir | |
|:--|:---|:---|:--:|
| **N1** | **Diablotin** | 86 PV. Donne +4 de Puissance à l'allié le plus fort, à chaque tour. Seul, il griffe à 17 | ✅ |
| **N2** | **Damné** | 109 PV. Étreinte à 13. Le frapper pose parfois 1 Faiblesse sur toi (une fois sur cinq ; « 100 % » dans le menu pour le voir à coup sûr) | ✅ |
| **N3** | **Chien des enfers** | 66 PV. 9 × 2, puis 15 et 2 Feu. Avec un Diablotin à côté, il gagne 4 de Puissance à chaque tour | ✅ |
| **N4** | **Fondeur** | 78 PV. Retire 30 d'Armure, puis frappe à 24. Mets « Armure » à 100 à chaque tour pour le voir | ✅ |
| **N5** | **Tourmenteur** | 127 PV. 10 × 3, puis 30 et Vulnérable | ✅ |
| **N6** | **Ange déchu** | 205 PV. Te marque (44 dégâts, deux tours plus tard), prend 44 d'Armure, puis frappe à 44 à travers toute la tienne | ✅ |

## Le reste

| N° | Faire | Tu dois voir | |
|:--|:---|:---|:--:|
| **R1** | Rouvre le Roi exhumé (acte 2) et un boss du Donjon (acte 3). Mets le Roi à 1 PV, frappe-le, puis finis tes tours sans briser d'os | Rien n'a bougé : le Roi tombe en trois os, puis se relève avec 60 PV | ✅ |
| **R2** | Dans une **vraie partie**, quitte un boss des Enfers par la pause, « Retour au Menu Principal », puis « Continuer » | La carte d'avant le combat. Au combat suivant, rien ne reste du précédent | ✅ |
| **R3** | Une élite des Enfers dont le champion est une des six neuves. Le tirage est au hasard : recommence s'il n'en sort pas | Couronne, halo doré, et la récompense d'élite | ✅ |
| **R4** | Le Juge à l'acte 9 : écris 9 au lieu de 4 | Les nombres du tableau plus haut, et tous tiennent à l'écran | ✅ |
| **R5** 🆕 | Les trois boss, sans tricher, avec chaque héros | Rien de bloqué ; note si c'est trop dur ou trop facile | ✅ |
| **R6** 🆕 | Le son allumé | Le jeu sonne comme avant ; aucun son neuf | ✅ |
| **R7** 🆕 | La version Windows : C1 à C16 | Pareil que dans le navigateur | ✅ |
| **R8** | Le jeu en anglais, acte 4. Le jeu n'a pas de réglage de langue : il suit celle du navigateur ou de Windows. Mets l'anglais en premier dans les langues du navigateur, puis recharge | « The Hells — Act 4 » ; Cerberus, Judge of the Damned, Soul Merchant ; aucun mot français hors du menu DEBUG | ✅ |

## À juger

1. **Les sept décisions M84 à M90**, prises sans toi : [le fichier](../../chantiers/chantier_biomes/spec/vague_4_enfers_decisions_continu.md) les explique : ✅ validées en bloc le 23/12
2. La **difficulté** des trois boss, jouée pour de vrai :
3. **Signer vaut-il le coup ?** Aux essais, tout signer coûte un peu plus de PV que tout refuser, et fait gagner un tour :
4. Un combat ordinaire des Enfers, plus irrégulier qu'au Donjon : parfois doux, parfois rude :
5. Les cris recouvrent la barre de PV du héros pendant une seconde :
6. Les cris de phase du Juge et du Marchand, en orange sur leur corps, se lisent mal :
7. La balance touche l'icône d'Armure du héros :
8. Le Juge est dessiné 8 % plus petit pour que la loi ne couvre pas ses cornes :
9. Dans une petite fenêtre, les barres des têtes de côté sont à l'écart de leur tête, et les têtes sont de petites cibles :
10. Une tête coupée ne fait que le bruit du coup ; seule la dernière a le son de la mort :
11. Refusé, le parchemin reste devant le Marchand jusqu'à ce qu'il signe :
12. Mort par la dette : « Vous êtes mort » arrive avant qu'on ait vu le chiffre tomber :
13. En signant, les épées croisées cachent un instant une partie du gain, « +5 Puissance » ou « +150 PV » :
14. Le Vulnérable du Juge garde un « 2 » pendant ses deux tours ; seule sa fiche dit combien il en reste :

## À ne pas noter comme un défaut

- L'acte 5 en Forêt.
- L'éclair blanc d'une carte de mêlée qui touche : il existe depuis longtemps.
- Dans le navigateur, une icône qui manque au tout premier tour : la police des icônes se charge à ce moment-là.
- Le Marchand tué pendant ton tour : le mana déjà reçu ce tour-là reste.

## Défauts trouvés

| # | Test | Ce qui a été vu | Gravité ressentie | Corrigé par |
|:-:|:--|:---|:---|:---|
| | | | | |
