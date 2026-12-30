---
description: "The final boss as data — a guard while others live, a floor at each threshold, a stun, drawn reinforcements and the Rewind (Encore, Déjà-vu) are reusable traits and keys; its scenes are image sequences described by their own file, and every flash goes through one setting."
---

# ADR-155 — Le boss final en donnée : garde, plancher, Recommencement et scènes en images

### Statut

✅ Accepté — 2026-12-28 (P-10, la condition de victoire). Décisions du propriétaire **M112, M115 à M119, M125,
M127 à M129, M131, M134, M135, M137, M139, M144 et M165** au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3, et choix A15, §4.
**M147, M148, M151, M152, M156, M157, M160, M162, M163 et M164 ont été prises en continu, à juger par le
propriétaire** ([décisions](../../docs/chantiers/chantier_biomes/spec/vague_6_finale_decisions_continu.md)).
Vague 6 du [chantier des biomes](../../docs/chantiers/chantier_biomes/README.md),
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_6_finale_lourd_spec.md), W14 à W23 et W31 à
W36. Dans `main` depuis le 2026-12-28 ; sa clôture est à
l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).
Livrée avec
[ADR-154](ADR-154-la-forme-de-la-run-et-sa-fin.md).

**Complète [ADR-131](ADR-131-les-phases-d-un-ennemi.md)** (une phase arrête le coup, étourdit et appelle),
**[ADR-140](ADR-140-les-boss.md)** (les entrants d'une phase peuvent se tirer),
**[ADR-147](ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md)** (l'abri vient aussi d'un trait)
**et [ADR-152](ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md)** (les animations
réduites se lisent en un seul point, en combat et sur les écrans). Aucun n'est amendé.

**Complété le 2026-12-30 par [ADR-156](ADR-156-le-heros-vainqueur-devenu-boss.md)** (vague 7) : des scènes
s'empruntent, la transformation a deux moments, la mémoire se renouvelle à chaque victoire.

### Contexte

Le Premier Héros demandait ce qu'aucun boss ne faisait : être intouchable tant qu'un autre ennemi vit,
s'arrêter à quatre seuils, perdre un tour à chaque appel, appeler des ennemis des lieux visités, rejouer son
attaque, rendre au joueur sa main. Et il parle, se transforme et meurt en scènes de plusieurs secondes, dessinées
hors du jeu, pleines d'éclairs.

Deux risques : un boss écrit en code, que la vague 7 devrait recopier pour ses successeurs ; et des images et
des flashs dispersés dans les composants, sans réglage commun pour un joueur photosensible.

### Décision

**Les règles sont des traits et des clés que tout ennemi peut porter ; les scènes sont un fichier à part ; les
flashs ont un seul traducteur.**

1. **La garde** (trait `guarded`, `GuardRules.settle`) : abrité tant qu'un autre ennemi est sur le plateau ou
   attend. Elle s'écrit au setter de l'état, et `EnemyInstance.isSheltered` la réunit à l'abri d'une intention :
   tous les lecteurs de l'abri en héritent. Elle arrête aussi l'aide (M157) : ni soin, ni Puissance, ni Armure
   des autres.
2. **Le plancher** (`stopsBlow` sur une phase, `EntityStats.hpFloor`) : un coup s'arrête au seuil, le surplus
   est perdu ; jamais deux seuils d'un coup.
3. **L'étourdissement** (`stun`, à la racine ou sur une phase) : l'ennemi passe ses tours, garde son attaque
   pour le réveil. Deux seuils dans le même tour ne font qu'un tour (M163). Le Premier Héros ne l'écrit que sur
   ses phases : son appel d'ouverture ne l'étourdit pas (M165).
4. **L'appel tiré** (`call` : tier, nombre, part de force) : des ennemis ordinaires des lieux visités, de
   deux lieux différents, jamais une espèce déjà appelée. Ils ne rapportent ni or, ni XP, ni points.
5. **Le Recommencement** (trait `rewind`, ses actes en donnée) : Déjà-vu, puis Encore, en alternance, repris à
   chaque réveil. Encore rejoue l'attaque juste après elle ; Déjà-vu rend au tour suivant la main notée au
   début de ce tour-ci. Un étourdissement l'annule ; le Gel fait perdre Encore, pas Déjà-vu (M162).
6. **Les valeurs partent de celles du joueur** : ses trois signatures, à 6, 5 et 15 pour 50 PV écrits (M144),
   à la force de l'étape.
7. **Une scène est une suite de poses**, décrite par `scenes/scenes.json` à côté de l'ennemi — durée, image,
   calque, place depuis les pieds, touches de secousse, de voile et d'encre —, jamais dans `enemy.json`. Le jeu
   ajoute lui-même ce qui bouge avec la vue : secousses, éclats, encre. Une scène illisible laisse le sprite et
   le combat continue.
8. **Les textes sont en donnée** (`dialogues` : cinq situations, deux langues, une variante par classe au
   besoin) ; la mémoire du boss choisit la situation.
9. **Un réglage des flashs, à trois positions** (`FlashSetting`), et **un seul traducteur**, `flashPlayOf` :
   normaux ; réduits, sans renversement noir et blanc, les éclats à 30 % ; désactivés, aucun saut de lumière.
   Aucun composant ne lit le réglage pour décider lui-même.

### Options écartées

- **Le bouclier comme effet d'une intention** : l'abri existant dure le temps d'une intention, celui-ci tant
  qu'un autre vit.
- **Étendre `onEnter`** au tirage : il nomme des ennemis précis, dont le chargement vérifie l'existence.
- **Commencer par Encore** : au réveil, il n'y a rien à rejouer.
- **Un tour d'étourdissement par seuil franchi** : un gros tour aurait figé le combat deux ou trois tours.
- **Redessiner les scènes en Dart** : validées en maquette, elles auraient changé d'aspect.
- **Cuire les secousses et les éclats dans les images** : le réglage n'aurait rien pu ôter. Une troisième
  version de chaque passage à éclats ajoutait 3 Mo pour un cas que le mélange de deux versions couvre.

### Preuves dans le code

- `lib/game/systems/guard_rules.dart`, `lib/game/systems/phase_rules.dart` (`highestUnder`),
  `lib/game/systems/call_rules.dart`, `lib/game/systems/rewind_rules.dart`,
  `lib/game/systems/support_rules.dart` (`canBeHelped`), `lib/models/rewind_state.dart`,
  `lib/models/data/enemy_call.dart`.
- `lib/models/data/enemy_scenes.dart`, `lib/models/data/enemy_dialogues.dart`,
  `lib/game/components/visual_effects/scene_stage.dart`, `lib/game/components/visual_effects/finale_view.dart`,
  `lib/game/systems/finale_script.dart`.
- `lib/models/flash_setting.dart`, `lib/game/systems/flash_rules.dart`, `lib/game/systems/reduced_motion.dart`.
- `assets/data/enemies/premier_heros/enemy.json`, `assets/data/enemies/premier_heros/scenes/scenes.json`.
- Tests : `test/unit/guard_test.dart`, `test/unit/finale_call_test.dart`, `test/unit/rewind_test.dart`,
  `test/unit/enemy_scenes_test.dart`, `test/unit/enemy_dialogues_test.dart`, `test/unit/scene_reel_test.dart`,
  `test/unit/flash_rules_test.dart`, `test/unit/finale_script_test.dart`.

### Conséquences

- **La vague 7 n'a pas de règle à écrire pour ses successeurs** : même combat, même forme (M130), des dialogues
  par classe déjà prévus.
- **Les valeurs sont un départ.** Au banc, à l'acte 6 : 9 à 13 % de victoires avec un deck faible, 55 à 57 % avec
  un deck moyen — la simulation en annonçait 87 —, 71 à 85 % pour le Berserker. Une dizaine de points de cet
  écart reste inexpliquée. Le banc ne joue ni l'écran, ni des decks construits.
- **Le jeu pèse plus** : les scènes font 14,5 Mo ; les ressources passent de 23,1 à 38 Mo.
- **`facing` et des scènes ne vont pas ensemble** : le chargement refuse un ennemi qui a les deux.
- **Pendant l'ouverture et la fin, le menu de pause est hors d'atteinte**, soit une seizaine de secondes pour la
  transformation, qui ne se passe pas (M137). Quitter pendant l'ouverture est un abandon ; pendant la fin, la
  victoire est déjà acquise.
- **Limites** : Firefox, Safari et Android non essayés pour les scènes ; sur un écran plus large que 16:9, leurs
  images s'arrêtent aux bords de l'arène.
