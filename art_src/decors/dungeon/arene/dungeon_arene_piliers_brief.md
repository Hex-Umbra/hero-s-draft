# Brief — Donjon, la salle des piliers, arène de combat

**État :** **retenu par le propriétaire le 22/12/2026**, dessiné entièrement par le code (`art_src/tools/decor_piliers.py`) ; c'est `assets/data/locations/dungeon/combat.png`

Le décor de combat du Donjon, en 640 × 360 (B74), en couleurs libres (B80), dessiné entièrement par le code selon le [workflow des décors](../../../docs/workflow_decor.md). Il prend la suite de l'[arène du 28/11](dungeon_arene_brief.md). C'est le premier intérieur de la méthode, et sa première lumière de feu.

## 1. Identité

- **Le lieu et l'écran :** le Donjon (`dungeon`), le combat.
- **Ce qu'on comprend au premier regard :** une salle immense, creusée sous la montagne ; le sol s'y est fendu, et au bout, une arche géante s'ouvre sur le feu des Enfers.
- **D'où vient le sujet :** quatre premières idées refusées le 22/12 (la porte du dehors, la grande cheminée, la citerne, la grande porte). Le propriétaire veut des tréfonds, des mines, l'échelle de la Moria, et un acte qui approche des Enfers. Sur trois idées de tréfonds (le pont sur le gouffre, la salle des piliers, la mine abandonnée), **il a choisi la salle des piliers, sans mur au bout : la salle continue.** Devant le décor dessiné, il a ajouté un mur tout au bout, percé d'une énorme arche ouverte. Tout est sur [la page du décor](../../../../docs/presentations/2026-12-22_decor_donjon/index.html).
- **Un lieu à nous :** l'échelle vient de la Moria, aucun lieu ni aucun motif n'en est repris.

## 2. L'écran et son interface

Le plan suit la caméra du gabarit de perspective (`decor_gabarit.py`) : l'horizon à y = 60 sur la grille, le point de fuite au centre, les pieds du héros en y = 313.

- **Le sol est libre et plat** dans la zone des pieds et à la place du héros. Le script refuse un pilier, le bloc tombé ou le wagonnet qui empiète dessus.
- **Une allée large** passe entre les deux files du milieu et mène l'œil au point de fuite.
- **Les trois boss :** la cage de la Bête, le sac du Pillard et le puits du Gardien se posent au centre, où le décor n'a aucun objet debout.

## 3. Les plans et les objets

Du plus lointain au plus proche : le noir ; les profondeurs vues par l'arche (une caverne, ses chutes de feu, son lac de braise) ; le mur du bout et son arche ; le sol et ses deux failles ; les rangées de piliers d'au-delà de la première faille ; une benne de minerai pendue à sa chaîne ; deux rangées de piliers de ce côté, un calque chacun ; deux lanternes ; aux bords, un pilier brisé à gauche et un wagonnet à droite.

- **La lumière :** la première faille, en trois points, et les deux lanternes. Chaque pilier y fait ses ombres, au bord net.
- **Les lanternes éclairent les côtés,** où le Voleur, le Geôlier et le Kobold se perdaient sur la maquette.

## 4. Couleurs et style

Une seule rampe pour la pierre, du noir bleuté à l'orange : la lumière la fait monter. Du rouge au jaune pâle pour le feu, un bois brun et un fer gris pour le wagonnet. Pas de brume.

**À ne pas retrouver :** le bleu-vert du Cimetière, l'ancienne salle au mur plein, et un décor tout rouge, qui revient aux Enfers.

L'écart de clarté entre chaque créature et le décor autour d'elle, sur 255 (`decor_lisibilite.py`) :

| Décor | Voleur | Archer | Chevalier | Gobelin | Geôlier | Kobold | Bête | Pillard | Gardien |
|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Arène du 28/11 | 21 | 20 | 21 | 51 | 15 | 13 | 39 | 33 | 32 |
| La maquette choisie | 18 | 20 | 72 | 39 | 12 | 13 | 43 | 60 | 63 |
| Le plan | 33 | 23 | 59 | 32 | 28 | 33 | 41 | 59 | 50 |
| **Le décor** | 37 | 24 | 55 | 32 | 27 | 34 | 39 | 49 | 43 |

## Le journal des tours

| Tour | Ce qui change | Retenu | Pourquoi |
|:---|:---|:---|:---|
| Idées 1 | Quatre salles de château | aucune | Le propriétaire veut des tréfonds et des mines |
| Idées 2 | Le pont, les piliers, la mine | **les piliers** | Sans mur au bout : la salle continue |
| Plan | La salle ouverte, quatre failles, deux lanternes, quatre objets de mine | **validé** | — |
| Décor | La pierre en relief, les dalles usées, la roche de la faille, les objets dessinés ; plus aucun tramage : 19 calques, 35 couleurs | à reprendre | Le propriétaire retire l'échafaudage, et voit que le deuxième pilier de droite est incomplet |
| Reprise | Sans échafaudage. L'ombre d'un objet repeignait du sol par-dessus les objets déjà posés, et effaçait le pied des piliers du deuxième rang : une ombre au sol ne couvre plus que du sol. 18 calques, 34 couleurs | à compléter | Le propriétaire veut une énorme arche ouverte dans un mur, tout au bout |
| L'arche | Le mur du bout, l'arche et les profondeurs, un calque pour l'arche et un pour ce qu'on voit au travers. L'ouverture tient sous la barre du haut. 20 calques, 35 couleurs | **validé** | — |

## Les fichiers

| Fichier | Rôle |
|:---|:---|
| `dungeon_arene_piliers_detail.aseprite`, `dungeon_arene_piliers.png` | Le décor, un calque par objet, et son rendu à plat : `python decor_piliers.py ../decors/dungeon/arene/dungeon_arene_piliers.png --aseprite ../decors/dungeon/arene/dungeon_arene_piliers_detail.aseprite` |
| `dungeon_arene_piliers_plan.png` | Le plan validé, agrandi deux fois |
| [`decor_piliers.py`](../../../tools/decor_piliers.py), [`decor_interieur.py`](../../../tools/decor_interieur.py) | Le script du décor, et le socle des intérieurs |
