# Produire un décor d'écran en pixel art

**État au 24/12/2026 : un décor se dessine entièrement par le code, sans génération d'image.** Le propriétaire l'a demandé sur l'abbaye du Cimetière ([son brief](../decors/graveyard/arene/graveyard_arene_abbaye_brief.md)), qu'il a préférée à quatre images de ComfyUI. Il a validé cette méthode le même jour. Les cinq décors retenus en sortent aujourd'hui : l'abbaye, [les pins au matin](../decors/forest/arene/forest_arene_matin_brief.md) de la Forêt, et [la salle des piliers](../decors/dungeon/arene/dungeon_arene_piliers_brief.md) du Donjon, premier intérieur et première lumière de feu, [le soleil noir](../decors/hell/arene/hell_arene_soleil_noir_brief.md) des Enfers, et [l'autre côté](../decors/abyss/arene/abyss_arene_autre_cote_brief.md) des Abysses, premier noir et blanc et premier décor animé. La méthode d'avant, un plan par le code puis une image peinte par ComfyUI, devient un repli : elle a son document, [le décor par ComfyUI](workflow_decor_comfyui.md), avec ses essais.

Les commandes se lancent depuis `art_src/tools/`. Leurs prérequis et les règles communes à toutes les images sont dans le [README des outils](../tools/README.md).

## Le principe

**Un décor est l'image posée derrière tout un écran** : le combat, l'aire de repos, une boutique. Il se désigne par un lieu et par un écran ([cadrage du bestiaire](../../docs/possible_upgrades/21-11-2026_cadrage_bestiaire_P05_Fable5.md), B66 et B76).

**Pourquoi le code.** Sur l'abbaye, le générateur descendait le mur sur l'ennemi du centre, perdait la rosace au sol et ajoutait des objets. Le code garde la composition validée au pixel près. Il donne aussi ce que ComfyUI ne donnait pas : **un calque par objet**, un rendu qui se rejoue à l'identique, et une correction qui ne touche que ce qu'on corrige.

**Ce que le code ne fait pas tout seul :** la matière. Une pierre, un lierre ou un nuage sortent plats tant que le script ne les travaille pas un par un. C'est là que va le temps.

**Les règles de tout décor :**

- **640 × 360** (B74). Le jeu l'agrandit par pixels entiers : 3 en 1080p, 4 en 1440p, 6 en 4K.
- **Des couleurs libres** (B80) : le décor n'est pas ramené sur la palette Apollo. Il s'en tient à quelques rampes, une par matière.
- **Un calque par objet,** complet, avec sa lumière et son ombre dedans. Le masquer retire l'objet en entier et montre ce qu'il cachait.
- **Le décor reste derrière :** calme là où se posent les créatures et l'interface.
- **Pas de brume :** elle aplatit l'image et tue le détail.

**Les créatures gardent ComfyUI.** Le propriétaire l'a tranché le même jour : le code n'en dessine que l'esquisse, pour garder le style des sprites du jeu ([workflow des créatures](workflow_creature.md)).

## Les étapes

Le propriétaire valide à la fin des étapes 1, 2 et 5. On ne passe pas à la suivante sans son accord.

### 1. Le brief et les idées

Le brief fixe quatre blocs, écrits dans `<nom>_brief.md` :

| Bloc | Ce qu'il décide |
|:---|:---|
| **Identité** | Le lieu, l'écran, et ce qu'on comprend au premier regard, en une phrase |
| **L'écran et son interface** | Ce que l'interface recouvre, et où le regard doit aller |
| **Les plans et les objets** | L'ordre des calques, l'objet principal, la source de lumière, ce qui ne doit pas s'y trouver |
| **Couleurs et style** | L'heure, les rampes, les accents, et le décor du jeu auquel celui-ci ne doit pas ressembler |

**Quand le lieu est ouvert, montrer plusieurs idées en maquette,** dessinées par le code sous le même combat : quatre pour le Cimetière, quatre puis trois pour le Donjon. Elles se distinguent par le lieu, l'heure et la lumière, pas par des détails. Chacune dit ce qu'elle a pour elle et contre elle.

**À valider :** une idée.

### 2. Le plan sous le gabarit

**Un décor de combat part du gabarit de perspective** (B111), [`decor_gabarit.py`](../tools/decor_gabarit.py) : l'horizon à y = 60 sur la grille du décor, le point de fuite au centre, les pieds des ennemis sur un cercle posé au sol, ceux du héros en y = 313.

- **Le milieu est libre et plat**, sous les ennemis et à la place du héros. Un motif plat, comme une dalle gravée ou une lumière, y est permis.
- **Les objets debout** se posent derrière l'arc, sur les côtés, ou aux coins du premier plan. Ils cadrent la scène ; ils ne dessinent pas un cercle, qui se lirait comme une arène.
- **Chaque objet a la taille de sa profondeur.** Les ennemis gardent la leur, par convention.

Le script du plan prend la caméra du gabarit : `cam.sol(latéral, z)` place un point du sol, `cam.px(longueur, z)` donne une taille à une profondeur, `cam.libre(x0, x1, y)` dit si un objet debout laisse la place aux ennemis et au héros.

```
python decor_gabarit.py <sortie.png> <plan.png> --interface --legende
python creature_arc.py <sortie> 0=<sprite> 1=<sprite> 2=<sprite> 3=<sprite> 4=<sprite> --decor <plan.png> --heros <héros.png>
```

Pour un autre écran que le combat, la place de l'interface se mesure sur une capture du jeu.

**À valider :** le plan, sous le gabarit et sous un combat.

### 3. Le dessin par le code

**Un script par décor, `decor_<nom>.py`,** avec Pillow seul. [`decor_abbaye.py`](../tools/decor_abbaye.py) est le modèle d'une architecture, [`decor_foret_pins.py`](../tools/decor_foret_pins.py) celui d'un lieu naturel, [`decor_piliers.py`](../tools/decor_piliers.py) celui d'un intérieur. [`decor_matiere.py`](../tools/decor_matiere.py) porte les matières communes : sol, herbe, troncs, feuillages, rochers, soleil ; [`decor_interieur.py`](../tools/decor_interieur.py), les volumes et les feux d'une salle.

```
python decor_<nom>.py <décor.png> --aseprite <décor.aseprite>
```

1. **Les mesures d'abord.** Le sol se mesure en rayons de l'arc, par la caméra ; la façade ou le fond, dans leur propre unité. Aucune position ne s'écrit en pixels à la main.
2. **Une rampe par matière,** et deux pour le sol : à l'ombre et au clair de lune. Une fonction commune choisit le ton. Un peu de trame entre deux tons voisins passe dehors ; dans une salle, elle éparpille des points : `decor_piliers.py` n'en a pas.
3. **La lumière se calcule.** Dire où est la source, puis, pour chaque point du sol, si son rayon passe. L'ombre du mur, des piliers et des tombes vient du même calcul : tout s'accorde. Le bord d'une ombre reste net : le propriétaire ne veut pas de points dispersés autour.
4. **La matière, une par une :** pierres de tailles inégales, joints, arêtes qui prennent la lumière, herbe au pied des objets, lierre, cassures par rangs de pierre.
5. **Un calque par objet,** du fond vers l'avant. L'objet peint son ombre dans son propre calque : le sol, redessiné sans lumière. Cette ombre ne couvre que du sol, jamais un objet déjà posé.
6. **Deux refus écrits dans le script :** un objet debout qui empiète sur la place des ennemis ou du héros, et un calque qui laisse un trou quand on le masque (`check_independent`).
7. **Un hasard à graine fixe.** Pour retirer un élément tiré au hasard, on le tire quand même sans le dessiner : sinon, tous les suivants bougent.

### 4. Le regarder seul, agrandi

À chaque rendu, l'agent regarde le décor **seul, agrandi trois fois**, puis zone par zone : le ciel, l'objet principal, le sol du milieu, les côtés, les coins. Sous un combat, les créatures cachent une part des défauts.

| Défaut vu sur les essais de l'abbaye | Ce qui l'a réglé, ou ce qu'il faut viser |
|:---|:---|
| Un pilier se lit comme un bloc | Des cannelures et un bord pris par la lune |
| Des taches de dalles font un camouflage au premier plan | Des taches plus rares et moins contrastées près du joueur |
| Des traits clairs parasitent le ciel près de la lune | Le liseré de lune ne se pose que sur la pierre |
| Le dessin d'une lumière au sol se brouille | Un dessin plus simple que l'ouverture, des bords nets, aucune herbe dedans |
| Ce dessin ressemble à un autocollant | Garder les joints et les nuances de la pierre sous la lumière |
| Un pilier semble coupé au pied (Donjon) | L'ombre d'un autre objet repeignait du sol par-dessus : elle s'arrête aux objets déjà posés |
| Un objet cassé en gradins se lit comme un escalier (Donjon) | Une cassure en biais, d'un seul plan, et la face gravée tournée vers le joueur |

### 5. Le contrôle sous un combat, puis la validation

```
python creature_arc.py <sortie> 0=<sprite> … 4=<sprite> --decor <décor.png> --heros <héros.png>
python decor_lisibilite.py <décor.png> [--creatures <place>=<sprite> …]
```

- **Un combat avec les créatures du lieu,** dont la plus sombre et la plus pâle.
- **La mesure de lisibilité** donne, pour chaque créature, l'écart de clarté avec le décor autour d'elle, sur 255. Le repère est la Forêt, en jeu : Corbeau 36, Voleur 43, Faucheuse 36, Squelette 22, Zombie 25, Rat 33.
- **Elle alerte, elle ne choisit pas.** Une version de l'abbaye au sol plus clair mesurait mieux sur sept créatures sur neuf ; le propriétaire a gardé la première, pour son contraste entre la lune et l'ombre. Une fois toutes les créatures lisibles, l'ambiance passe avant la mesure.
- **Une créature pâle** se perd devant une ouverture claire ou sur un sol très éclairé : la regarder à la place du centre.

**À valider :** le décor, sur une page qui montre les versions au même endroit, avec et sans les créatures, et des détails côte à côte.

### 6. Corriger

Une correction se fait dans le script, puis le décor se rejoue : 17 secondes pour l'image de l'abbaye. **Comparer les calques avant et après** : seuls ceux qu'on a voulu changer doivent bouger. La version d'avant se garde avec son script, le temps que le propriétaire choisisse.

Une retouche à la main dans Aseprite reste possible, sur les calques. Elle se fait en dernier : rejouer le script l'efface. Le brief la signale.

### 7. Ranger et exporter

Le décor rangé, relancer `python index_art.py`. Son entrée dans le jeu se fait par la vague qui ouvre le lieu :

`python export_jeu.py ../decors/<lieu>/<écran>/<nom>_detail.aseprite ../../assets/data/locations/<lieu>/<écran>.png --taille 640x360`

Le décor de combat d'un lieu est `combat.png`. L'outil ne convertit aucune couleur.

## Quand prendre le repli

[Le décor par ComfyUI](workflow_decor_comfyui.md) reste possible si le propriétaire le demande, ou si une matière ne vient pas par le code. Aucun décor du jeu n'en sort plus : les anciens restent rangés avec leur brief. Son image est à plat, sans calques, et sa composition bouge : elle se contrôle aux étapes 4 et 5, comme les autres.

## Quel modèle dessine

L'abbaye a été dessinée deux fois depuis le même plan, par Opus 5.5 et par Fable 5.2. Les deux ont livré un décor complet. Celui d'Opus avait plus de matière et un contraste plus fort ; celui de Fable, une lumière plus nette et un sol plus calme. Le propriétaire a gardé celui d'Opus. **Un seul essai ne départage pas deux modèles** : la comparaison se refait si le propriétaire la demande, dans une session à part qui ne voit pas l'autre version.

## Un intérieur et une lumière de feu

Ce que la salle des piliers a appris, le 22/12 :

- **Des volumes, rayon par rayon.** Chaque pixel cherche la face qu'il voit, puis les feux qui l'atteignent. La perspective et les ombres croisées tombent juste sans rien placer à la main.
- **Peu de hauteur.** Il n'y a que 60 pixels au-dessus de l'horizon, et la barre du haut en couvre 19 : une voûte ne se voit pas. Ce qui dit la grandeur, ce sont les rangées qui s'éloignent et une ouverture géante au bout.
- **Le feu se place derrière l'arc.** Il détoure l'ennemi du centre, et laisse les côtés trop noirs. Une petite lumière de chaque côté les rattrape : le Geôlier est passé de 12 à 27, le Kobold de 13 à 34.
- **Le feu reste plus vif que ce qu'il éclaire.** Une dalle aussi claire que la braise la fait disparaître : la clarté du sol est plafonnée.
- **Le relief fait la matière.** Une hauteur par point de pierre, comparée à celle du point voisin : les joints, la gravure, les éclats et les fissures prennent la lumière d'un même calcul. De biais ou au loin, le détail devient du bruit : on le simplifie.
- **Le calcul se partage.** Le sol et les objets se peignent sur quatre processus, puis les ombres se posent dans l'ordre : moins de 40 secondes.

## Un grand objet et un contre-jour

Ce que le soleil noir a appris, le 22/12 :

- **Un objet qu'on veut de biais se modèle en volume.** Le crâne dessiné de face ne se tournait pas. En volume (`decor_crane.py`), son angle et sa profondeur sont des réglages, et se montrent en plusieurs versions.
- **Un objet enterré garde ce qui le nomme.** À 75 %, l'œil du crâne disparaissait et l'on voyait un rocher : montrer plusieurs profondeurs.
- **Le grand objet va sur un côté.** Au centre, l'ennemi du milieu le cache.
- **Des créatures rouges sur un sol rouge** se perdent. Éclaircir la cendre sous l'arc a fait passer le Slime de braise de 8 à 27 et le Démon de 13 à 34, sans éclaircir le premier plan.

## Une eau noire et un décor animé

Ce que l'autre côté a appris, le 24/12 :

- **Une eau noire s'éclaire par ce qu'elle reflète.** Une bande claire, placée dans le ciel plus haut que l'écran, ne se voit que dans la mer : le Chevalier spectral est passé de 12 à 33 au centre, sans rien de clair derrière lui.
- **La couleur dit le lieu avant le dessin.** Le même dessin, en bleu et en violet, disait « espace » ; en noir et blanc et sans étoiles, il dit « tréfonds ». Juger la palette à part.
- **Sans couleur, la clarté sépare tout.** Il a fallu noircir le ciel et éclaircir les objets, qui s'y fondaient.
- **Un objet animé se tire en poses du décor entier.** Le script rejoue la scène avec un autre réglage et découpe le même cadre : ce qui passe devant l'objet et son reflet suivent seuls. Il vérifie que rien ne bouge hors du cadre, et que la pose de repos est l'image fixe ([`decor_autre_cote_oeil.py`](../tools/decor_autre_cote_oeil.py)).

## Ce qui reste ouvert

- **L'animation dans le jeu.** Il ne charge aujourd'hui qu'une image par décor ; la vague 5 des biomes lui apprend à jouer l'œil des Abysses (M102). Des nuages qui glissent, une herbe qui bouge ou une lumière qui tremble restent à essayer.

## Le dossier d'un décor

**Un décor se range par lieu, puis par écran :** `art_src/decors/<lieu>/<écran>/`. L'[index des images](../INDEX.md) montre tout ce qui existe.

| Fichier | Rôle |
|:---|:---|
| `<nom>_brief.md` | Le brief : les quatre blocs, les mesures, le journal des tours et les commandes |
| `<nom>_plan.png` | Le plan validé |
| `<nom>_detail.aseprite` | Le décor, un calque par objet : le livrable |
| `<nom>.png` | Son rendu à plat |

Les scripts vont dans `art_src/tools/` ; les rendus de travail restent dans `art_src/tools/.work/`, que git ignore. **On ne supprime rien :** une version écartée va aux [archives](../archives/README.md), avec le script qui la dessine.

Le brief commence par son état, que l'index reprend :

```markdown
# Brief — <Nom> (<lieu>, <écran>)

**État :** en cours | retenu par le propriétaire le <date>

## 1. Identité
## 2. L'écran et son interface
## 3. Les plans et les objets
## 4. Couleurs et style
## Le journal des tours
| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
## Les fichiers
```
