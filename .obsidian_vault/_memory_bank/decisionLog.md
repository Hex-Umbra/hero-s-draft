# 📋 Index des Décisions Architecturales (Decision Log)

Index des **ADR** de **Hero's Draft**. Le corps de chaque décision — contexte, décision, preuves, conséquences — vit dans son fichier sous `../_adr/` ; ici, seulement son titre, son statut et ses liens avec les autres.

> [!IMPORTANT]
> **Index, jamais contenu.** Une ligne : numéro, titre court lié au fichier, statut, version, relations (remplace, amende, complète). Plafonds et contrôle : `.claude/skills/memory-bank-sync/check.mjs`. Un nouvel ADR prend le numéro `max(index) + 1` lu ici.

**Vérifié le 2026-12-30** — 156 décisions, `ADR-001` à `ADR-156`, sans doublon ni trou, en bijection avec `../_adr/`. Version longue de cet index, avec le résumé de chaque décision : [archive du 2026-12-09](../_archive/2026-12-09-decisionLog-avant-remise-au-format.md).

| N° | Décision | Statut | Version | Relations |
|:---|:---|:---:|:---:|:---|
| ADR-156 | [Le Héros Vainqueur Devenu Boss : un Dossier par Héritier, des Scènes Empruntées](../_adr/ADR-156-le-heros-vainqueur-devenu-boss.md) | ✅ | — | amende ADR-154 ; complète ADR-155 |
| ADR-155 | [Le Boss Final en Donnée : Garde, Plancher, Recommencement et Scènes en Images](../_adr/ADR-155-le-boss-final-en-donnee.md) | ✅ | — | complète ADR-131, ADR-140, ADR-147 et ADR-152 ; complété par ADR-156 |
| ADR-154 | [La Forme de la Run et sa Fin](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md) | ✅ | — | amende ADR-143, ADR-144 et ADR-153 ; complète ADR-069 et ADR-146 ; amendé par ADR-156 |
| ADR-153 | [Chaque Biome a son Lieu : la Fin du Repli sur la Forêt](../_adr/ADR-153-chaque-biome-a-son-lieu.md) | ✅ | — | amende ADR-144 ; amendé par ADR-154 |
| ADR-152 | [Le Décor Animé, les Animations Réduites et l'Allure par Classe](../_adr/ADR-152-le-decor-anime-les-animations-reduites-et-l-allure-par-classe.md) | ✅ | — | complète ADR-125 et ADR-144 ; complété par ADR-155 |
| ADR-151 | [Les Cartes du Héros Retournées : les Boss des Abysses en Donnée](../_adr/ADR-151-les-cartes-du-heros-retournees-les-boss-des-abysses-en-donnee.md) | ✅ | — | complète ADR-116, ADR-124, ADR-127, ADR-131, ADR-140 et ADR-145 |
| ADR-150 | [Aider Tous les Autres, et l'Aide qui n'a Plus Personne](../_adr/ADR-150-aider-tous-les-autres.md) | ✅ | — | amende ADR-130 ; complète ADR-124 et ADR-138 |
| ADR-149 | [Les Têtes, la Loi et les Contrats : les Boss des Enfers en Donnée](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md) | ✅ | — | amende ADR-104 ; complète ADR-124, ADR-127, ADR-140, ADR-145 et ADR-148 |
| ADR-148 | [La Fin du Tour Ennemi](../_adr/ADR-148-la-fin-du-tour-ennemi.md) | ✅ | — | amende ADR-117 ; complète ADR-122 ; complété par ADR-149 |
| ADR-147 | [L'Abri, le Sac et la Porte : les Boss du Donjon en Donnée](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md) | ✅ | — | complète ADR-124, ADR-127, ADR-131 et ADR-145 ; complété par ADR-155 |
| ADR-146 | [Le Lieu Nommé, et la Partie Sauvée dès l'Ouverture d'un Acte](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md) | ✅ | — | amende ADR-069 et ADR-073 ; complète ADR-144 ; complété par ADR-154 |
| ADR-145 | [Les Mécanismes de Boss Portés par la Donnée](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md) | ✅ | — | complète ADR-124, ADR-127, ADR-131 et ADR-140 ; complété par ADR-147, ADR-149 et ADR-151 |
| ADR-144 | [Le Biome, Donnée de la Run](../_adr/ADR-144-le-biome-donnee-de-la-run.md) | ✅ | — | amende ADR-123 et ADR-140 ; amendé par ADR-153 et ADR-154 ; complété par ADR-146 et ADR-152 |
| ADR-143 | [La Difficulté par Niveau](../_adr/ADR-143-la-difficulte-par-niveau.md) | ✅ | — | remplace en partie ADR-136 ; amende ADR-134, ADR-135 et ADR-140 ; amendé par ADR-154 |
| ADR-142 | [Dix Retouches de Méthode Adoptées, et des Versions sans Trou](../_adr/ADR-142-dix-retouches-et-des-versions-sans-trou.md) | ✅ | — | complète ADR-102 et ADR-141 |
| ADR-141 | [Ce que le Chantier du Bestiaire Lègue à la Méthode par Vagues](../_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md) | ✅ | — | complète ADR-133 ; complété par ADR-142 |
| ADR-140 | [Les Boss : une Réserve par Lieu, une Courbe à Eux, des Phases qui Agissent](../_adr/ADR-140-les-boss.md) | ✅ | — | amende ADR-117, ADR-134 et ADR-136 ; complète ADR-124, ADR-125, ADR-129, ADR-130, ADR-131, ADR-138 et ADR-139 ; amendé par ADR-143 et ADR-144 ; complété par ADR-145, ADR-149, ADR-151 et ADR-155 |
| ADR-139 | [Les Dégâts Différés : l'Élan, la Marque, et un Combat Fini qui n'Écrit Plus](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md) | ✅ | — | amende ADR-104, ADR-129 et ADR-130 ; complète ADR-122, ADR-124, ADR-131, ADR-136 et ADR-138 ; complété par ADR-140 |
| ADR-138 | [Le Soutien et les Ennemis du Tier 4](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md) | ✅ | — | complète ADR-124, ADR-127, ADR-130 et ADR-136 ; complété par ADR-139, ADR-140 et ADR-150 |
| ADR-137 | [Ce qu'un Test Garde : D77 Étendue aux Fonctions Pures, sans Valeur Livrée](../_adr/ADR-137-ce-qu-un-test-garde.md) | ✅ | — | amende ADR-113 ; complète ADR-133 |
| ADR-136 | [La Difficulté sans Budget](../_adr/ADR-136-la-difficulte-sans-budget.md) | ⚠️ | — | remplace en partie ADR-134 ; amende ADR-107, ADR-127, ADR-129, ADR-131 et ADR-132 ; complété par ADR-138 et ADR-139 ; amendé par ADR-140 ; remplacé en partie par ADR-143 |
| ADR-135 | [La Sélection du Champion d'Élite](../_adr/ADR-135-la-selection-du-champion-d-elite.md) | ✅ | — | complète ADR-134 et ADR-131 ; complété par ADR-143 |
| ADR-134 | [Le Moteur de la Difficulté](../_adr/ADR-134-le-moteur-de-la-difficulte.md) | ⚠️ | — | remplace ADR-028, ADR-066, ADR-070, ADR-071 et ADR-072 ; amende ADR-107, ADR-124, ADR-127 et ADR-129 ; remplacé en partie par ADR-136 ; amendé par ADR-140 et ADR-143 |
| ADR-133 | [La Méthode Allégée par Vagues : un Fichier de Lot Trié selon son Poids, à la Place de la Spec, des Plans et de leurs Boucles de Vérification](../_adr/ADR-133-la-methode-allegee-par-vagues.md) | ✅ | — | amende ADR-108 ; complète ADR-120 ; complété par ADR-137 et ADR-141 |
| ADR-132 | [Le Coup Perçant et les Ennemis du Tier 3](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md) | ✅ | — | complète ADR-124, ADR-129 et ADR-130 ; amendé par ADR-136 |
| ADR-131 | [Les Phases d'un Ennemi](../_adr/ADR-131-les-phases-d-un-ennemi.md) | ✅ | — | complète ADR-124 et ADR-130 ; amendé par ADR-136 ; complété par ADR-139, ADR-140, ADR-145, ADR-147, ADR-151 et ADR-155 |
| ADR-130 | [Le Choix d'Intention](../_adr/ADR-130-le-choix-d-intention.md) | ✅ | — | complète ADR-124 ; complété par ADR-138 et ADR-140 ; amendé par ADR-139 et ADR-150 |
| ADR-129 | [Les Mécanismes du Tier 2](../_adr/ADR-129-les-mecanismes-du-tier-2.md) | ✅ | — | complète ADR-127, ADR-122 et ADR-124 ; amende ADR-125 ; amendé par ADR-134 et ADR-139 ; complété par ADR-140 |
| ADR-128 | [L'Écran de Sélection du Héros](../_adr/ADR-128-l-ecran-de-selection-du-heros.md) | ✅ | — | amende ADR-099 ; complète ADR-090 et ADR-125 |
| ADR-127 | [Les Mécanismes du Tier 1](../_adr/ADR-127-les-mecanismes-du-tier-1.md) | ✅ | — | complète ADR-124, ADR-125 et ADR-118 ; amende ADR-028 et ADR-071 ; amendé par ADR-134 ; complété par ADR-138, ADR-145, ADR-147, ADR-149 et ADR-151 |
| ADR-126 | [Les Retouches des Tests de la Mise en Scène](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md) | ✅ | — | amende ADR-125 |
| ADR-125 | [La Mise en Scène : le Plateau sans Fond ni Cadre](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md) | ✅ | — | amende ADR-123 ; complète ADR-119, ADR-109 et ADR-114 ; points 6 et 10 amendés par ADR-126 ; point 5 amendé par ADR-129 ; complété par ADR-140 et ADR-152 |
| ADR-124 | [Le Langage des Intentions](../_adr/ADR-124-le-langage-des-intentions.md) | ✅ | — | complète ADR-061 ; amendé par ADR-134 ; complété par ADR-138, ADR-139, ADR-140, ADR-145, ADR-147, ADR-149, ADR-150 et ADR-151 |
| ADR-123 | [Le Cadre de Tier et la Carte d'Ennemi Composée](../_adr/ADR-123-le-cadre-de-tier-et-la-carte-d-ennemi-composee.md) | ✅ | — | amende ADR-121 et ADR-002 ; compositing et placement amendés par ADR-125 ; couture de lieu amendée par ADR-144 |
| ADR-122 | [Un Combat Fini ne Rouvre Aucun Tour (S9)](../_adr/ADR-122-un-combat-fini-ne-rouvre-aucun-tour.md) | ✅ | — | complété par ADR-129, ADR-139 et ADR-148 |
| ADR-121 | [L'Interface des Ennemis en Combat](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md) | ✅ | — | amende ADR-119 ; complète ADR-104, ADR-117 et ADR-013 ; amendé par ADR-123 ; amendé par ADR-125 |
| ADR-120 | [Ce que le Chantier « Économie Unifiée et Catalogue » Lègue à la Méthode par Vagues](../_adr/ADR-120-ce-que-le-chantier-economie-et-catalogue-legue-a-la-methode.md) | ✅ | — | complète ADR-108 |
| ADR-119 | [Les Corrections de Fin de Vague 8](../_adr/ADR-119-les-corrections-de-fin-de-vague-8.md) | ✅ | — | amende ADR-106 A4 ; complète ADR-069, ADR-114 et ADR-118 ; point 3 amendé par ADR-121 |
| ADR-118 | [La Tranche 3 : la Carte de Dégâts, la Marque, la Source de Vie](../_adr/ADR-118-la-tranche-3-carte-de-degats-marque-et-source-de-vie.md) | ✅ | — | complète ADR-112, ADR-111 et ADR-116 |
| ADR-117 | [Les Charges Élémentaires : le Gel, le Feu et la Foudre](../_adr/ADR-117-les-charges-elementaires.md) | ✅ | — | amende ADR-023 et ADR-111 ; complète ADR-104, ADR-105, ADR-061, ADR-086 et ADR-100 ; amendé par ADR-140 et ADR-148 |
| ADR-116 | [*Canalisation*, une Banque de Mana](../_adr/ADR-116-canalisation-une-banque-de-mana.md) | ✅ | — | complète ADR-105 ; complété par ADR-151 |
| ADR-115 | [Le Choix Libre des Évolutions, les Deux Signatures sur un Écran, les Rideaux de la Carte](../_adr/ADR-115-le-choix-libre-des-evolutions-et-les-rideaux-de-la-carte.md) | ✅ | — | amende ADR-114 D3 et D4 |
| ADR-114 | [Les Évolutions de Signature : un Pool par Signature, un Tirage Pur, un Écran à Trois Rouleaux, une Tuile en Icônes](../_adr/ADR-114-les-evolutions-de-signature.md) | ✅ | — | complète ADR-109 ; amendés par ADR-115 |
| ADR-113 | [Les Tests Gardent les Calculs et les Données, Plus Aucun Test d'Écran](../_adr/ADR-113-les-tests-gardent-les-calculs-et-les-donnees.md) | ✅ | — | amende ADR-108 ; amendé par ADR-137 |
| ADR-112 | [La Forme C : un Lot de Cartes par Passif, le Passif Injecté par le Répertoire, et le Masquage d'un Passif sans Lot](../_adr/ADR-112-forme-c-un-lot-de-cartes-par-passif.md) | ✅ | — | amende ADR-109 ; complète ADR-086, ADR-096 et ADR-100 |
| ADR-111 | [La Profondeur, Lot 1 : Coûts Combinés, Croissance, Multi-coups, Statuts Proportionnels et Cinq Runes de Mécanisme](../_adr/ADR-111-profondeur-lot-1-couts-croissance-multi-coups-statuts-proportionnels.md) | ✅ | — | complète ADR-105 et ADR-097 ; D4 amendée par ADR-117 |
| ADR-110 | [Une Vague de Plus : les Charges Élémentaires en Vague 7, la Tranche 3 en Vague 8](../_adr/ADR-110-une-vague-de-plus-pour-les-charges-elementaires.md) | ✅ | — | amende ADR-102 |
| ADR-109 | [Les Signatures hors du Deck : des Compétences de Classe à Recharge, Jouées comme une Carte de leur Type](../_adr/ADR-109-signatures-hors-du-deck.md) | ✅ | — | amende ADR-094, ADR-101 et ADR-084 ; complète ADR-086 et ADR-100 ; amendé par ADR-112 |
| ADR-108 | [La Méthode par Vagues, Calibrée après Trois Vagues : des Plans de Décisions, une Vérification qui Converge, des Questions Classées, Plus de Simulation, un Compte Rendu Court](../_adr/ADR-108-methode-par-vagues-calibree-plans-de-decisions-sans-simulation.md) | ✅ | — | amende ADR-102 ; amendé par ADR-113 ; amendé par ADR-133 |
| ADR-107 | [Trouvaille et Progression : une Carte après Chaque Combat, la Main en Stat de Run, l'XP par Acte, la Difficulté sur les Rangs, l'Affûtage hors du Feu](../_adr/ADR-107-trouvaille-et-progression.md) | ✅ | — | amende ADR-078 ; complète ADR-096, ADR-097, ADR-098, ADR-099, ADR-101, ADR-105 et ADR-106 ; amendé par ADR-134 |
| ADR-106 | [Fusion = Forge : la Fusion Donne la Rune, le Feu Affûte, le Puits Échange, la Boutique Copie](../_adr/ADR-106-fusion-egale-forge.md) | ✅ | — | amende ADR-074, ADR-094, ADR-105 et ADR-067 ; A4 amendée par ADR-119 |
| ADR-105 | [Le Moteur de Runes Data-Driven : des Deltas Typés, un Applicateur, un Prédicat et un Plafond](../_adr/ADR-105-moteur-de-runes-data-driven.md) | ✅ | — | amende ADR-094 ; complète ADR-061 ; D1, D3, D7, D8 et D10 amendées par ADR-106 |
| ADR-104 | [Un Statut par Source, et le ratio de la Règle de Classe](../_adr/ADR-104-un-statut-par-source-et-ratio-de-conversion.md) | ✅ | — | complète ADR-097 ; amendé par ADR-139 et ADR-149 |
| ADR-103 | [La Méthode par Vagues, Relue avant la Première : la Fusion puis le Tag, une Référence de Simulation, un Compte Rendu Écrit et un Suivi en Clair](../_adr/ADR-103-vagues-fusion-puis-tag-reference-de-simulation-suivi.md) | ✅ | — | amende ADR-102 |
| ADR-102 | [Un Chantier par Vagues : une Version par Vague, une Session par Vague, et le Propriétaire Garde le Tag](../_adr/ADR-102-chantier-par-vagues-une-version-par-vague.md) | ✅ | — | amendé par ADR-103 |
| ADR-101 | [Le Prédicat de Proposabilité, Unique et Porté par CardData ; le Draft de Départ Reste Dehors](../_adr/ADR-101-predicat-de-proposabilite-unique-et-draft-de-depart.md) | ✅ | — | complète ADR-094 ; D1 et D3 amendées par ADR-109 |
| ADR-100 | [La Console Rattrape l'Identité de Classe — Vocabulaire Lu sur le Moteur, Identifiants en Attente de Transaction (P-41, lot D, partie 2)](../_adr/ADR-100-console-de-contenu-vocabulaire-du-moteur-et-ident.md) | ✅ | — | amende la famille 8 d'ADR-089 |
| ADR-099 | [Le Choix du Passif à la Sélection, et le Conditionnement des Récompenses par la Donnée (P-41, lot C, partie 2)](../_adr/ADR-099-choix-du-passif-et-conditionnement-des-recompenses.md) | ✅ | — | étend ADR-098 ; point 4 amendé par ADR-128 |
| ADR-098 | [Les Récompenses de Niveau en Donnée, Table Explicite et Gabarits à Trous (P-41, lot C, partie 1)](../_adr/ADR-098-recompenses-de-niveau-en-donnee-et-gabarits-a-tr.md) | ✅ | — | complète ADR-085 et ADR-086 ; étendu par ADR-099 |
| ADR-097 | [La Puissance Unique, Orientée par la Classe (P-41, lot B)](../_adr/ADR-097-puissance-unique-orientee-par-la-classe.md) | ✅ | — | amende la décision 2 d'ADR-095 |
| ADR-096 | [Passifs Partagés](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md) | ✅ | — | remplace la D4 d'ADR-086 |
| ADR-095 | [Passage Unique des Gains, Scission des Puissances et Chaîne de Migration de Sauvegarde (P-41, lot A)](../_adr/ADR-095-passage-unique-des-gains-scission-des-puissances-et.md) | ✅ | — | amende ADR-069 ; décision 2 remplacée par ADR-097 |
| ADR-094 | [Échelle de Rareté Explicite, Règle d'Acquisition Unique et Runes Non Cumulables (chantier P-40, bloc 2)](../_adr/ADR-094-echelle-de-rarete-explicite-et-runes-non-cumulables.md) | ✅ | — | amende ADR-025, dépasse en partie ADR-051 ; D1, D3, D4 et D5 amendées par ADR-105 |
| ADR-093 | [Éditeur de Contenu](../_adr/ADR-093-habillage-editeur-jetons-nommes-et-contrat-de-choix.md) | ✅ | — |  |
| ADR-092 | [Éditeur de Contenu](../_adr/ADR-092-formulaire-infere-du-document-et-ressources-liees.md) | ✅ | — | table étendue d'une 8ᵉ catégorie par ADR-100 |
| ADR-091 | [Menu d'Accueil](../_adr/ADR-091-menu-d-accueil-quitter-par-plateforme-et-retrait-du.md) | ✅ | — |  |
| ADR-090 | [Identité Visuelle de Classe Portée par la Donnée](../_adr/ADR-090-identite-visuelle-de-classe-portee-par-la-donnee.md) | ✅ | — |  |
| ADR-089 | [Éditeur de Contenu](../_adr/ADR-089-editeur-de-contenu-seam-disque-et-validation-totale.md) | ✅ | — | amendé par ADR-092, famille 8 amendée par ADR-100 |
| ADR-088 | [Tiroir de Debug Ancré et Sortie de Combat par sa Propre Route (chantier P-30, lot 1)](../_adr/ADR-088-tiroir-de-debug-ancre-et-sortie-de-combat-par-sa-pr.md) | ✅ | — |  |
| ADR-087 | [Run Debug Déclarée au Lancement et Verrou de Persistance dans SaveService (chantier P-30, lot 1)](../_adr/ADR-087-run-debug-declaree-au-lancement-et-verrou-de-persis.md) | ✅ | — |  |
| ADR-086 | [Autorité du Répertoire sur l'Appartenance, avec Expiration de la Tolérance de Champ Redondant (chantier P-48, lot 3)](../_adr/ADR-086-autorite-du-repertoire-avec-expiration-de-la-toler.md) | ✅ | — | D4 remplacée par ADR-096 |
| ADR-085 | [Règle de Partage Catalogue / Configuration dans assets/data/ (chantier P-48)](../_adr/ADR-085-regle-de-partage-catalogue-configuration.md) | ✅ | — |  |
| ADR-084 | [Suppression de la Chaîne de Compétences Héroïques, Morte et Inatteignable (chantier P-40, bloc 1)](../_adr/ADR-084-suppression-de-la-chaine-de-competences-heroiques.md) | ✅ | — | D3 amendée par ADR-109 |
| ADR-083 | [Latence et Synchronisation du Chemin de Lecture Audio](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) | ✅ | — |  |
| ADR-082 | [Directeur Audio Central et Mapping par Données](../_adr/ADR-082-directeur-audio-central-et-mapping-par-donnees.md) | ✅ | — |  |
| ADR-081 | [Amendement de la Règle d'Autonomie du Tutoriel](../_adr/ADR-081-amendement-autonomie-tutoriel-zero-provider-etat.md) | ✅ | 0.4.9 |  |
| ADR-080 | [Site Vitrine Piloté par la Donnée et Jointure Déclarée Version → Patch Note (chantier P-04, lot 2)](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md) | ✅ | 0.4.8 |  |
| ADR-079 | [Chaîne de Release Déclenchée par Tag et Garde-fou de Version à Trois Fichiers (chantier P-04, lot 1)](../_adr/ADR-079-chaine-de-release-declenchee-par-tag-et-garde-fou.md) | ✅ | — |  |
| ADR-078 | [Assainissement du Système de Pioche](../_adr/ADR-078-assainissement-du-systeme-de-pioche-remelange-a-sec.md) | ✅ | 0.4.7 | D3 amendée par ADR-107 |
| ADR-077 | [Clarté Visuelle du Mana des Reliques en Combat (v3.0.1)](../_adr/ADR-077-clarte-visuelle-du-mana-des-reliques-en-combat.md) | ✅ | v3.0.1 |  |
| ADR-076 | [Synchronisation Synchrone du Bouton Fin de Tour](../_adr/ADR-076-synchronisation-synchrone-du-bouton-fin-de-tour.md) | ✅ | v0.2.5 |  |
| ADR-075 | [Résolution Robuste des Clés Dupliquées dans l'Overlay de Notification (v0.2.8)](../_adr/ADR-075-resolution-robuste-des-cles-dupliquees-dans-l-over.md) | ✅ | v0.2.8 |  |
| ADR-074 | [Introduction de la Forge de Fusion Procédurale et Forge Pilotée par les Données (v3.1.0)](../_adr/ADR-074-introduction-de-la-forge-de-fusion-procedurale-et.md) | ⚠️ | v3.1.0 | amendé par ADR-106 |
| ADR-073 | [Réactivité du Bouton « Continuer » de HomeScreen après Retour via popUntil (branche fix/combat_scaling)](../_adr/ADR-073-reactivite-du-bouton-continuer-de-homescreen-apres.md) | ✅ | — | amendé par ADR-146 |
| ADR-072 | [Resserrement de la Cadence du Scaling de Difficulté — Palier tous les 2 Actes & Tier tous les 5 Actes (branche fix/combat_scaling, suite d'ADR-070/ADR-071)](../_adr/ADR-072-resserrement-de-la-cadence-du-scaling-de-difficult.md) | ⚠️ | v0.4.6 | remplacé par ADR-134 |
| ADR-071 | [Plafonnement du Nombre d'Ennemis par Acte & Résolution de la Dérive Log/Calcul (branche feature/combat_scaling, suite d'ADR-070)](../_adr/ADR-071-plafonnement-du-nombre-d-ennemis-par-acte-resoluti.md) | ⚠️ | — | amendé par ADR-127 ; remplacé par ADR-134 |
| ADR-070 | [Scaling de Difficulté en Escalier Géométrique & Déblocage de Tier d'Ennemi (branche feature/combat_scaling)](../_adr/ADR-070-scaling-de-difficulte-en-escalier-geometrique-debl.md) | ⚠️ | v0.4.5 | remplacé par ADR-134 |
| ADR-069 | [Système de Sauvegarde de Run — Checkpoint Carte, RefReader, et Dégradation Gracieuse du Contenu Manquant (v3.2.0)](../_adr/ADR-069-systeme-de-sauvegarde-de-run-checkpoint-carte-refr.md) | ✅ | v3.2.0 | point 5 amendé par ADR-095 ; amendé par ADR-146 ; complété par ADR-154 |
| ADR-068 | [Refonte Équilibrée, Rendu Visuel et Validation d'Éligibilité du Système d'Événements (v0.3.0)](../_adr/ADR-068-refonte-equilibree-rendu-visuel-et-validation-d-el.md) | ✅ | v0.3.0 |  |
| ADR-067 | [Équilibrage de l'Économie, Scaling par Acte des Cartes en Boutique et Réinitialisation du Miroir Magique (v0.2.9)](../_adr/ADR-067-equilibrage-de-l-economie-scaling-par-acte-des-car.md) | ✅ | v0.2.9 | point 5 amendé par ADR-106 |
| ADR-066 | [Révision du Scaling de Difficulté et du Spawn des Ennemis (v0.2.7)](../_adr/ADR-066-revision-du-scaling-de-difficulte-et-du-spawn-des.md) | ⚠️ | v0.2.7 | remplacé par ADR-134 |
| ADR-065 | [Double Confirmation de Fin de Tour avec Mana Restant (v0.2.6)](../_adr/ADR-065-double-confirmation-de-fin-de-tour-avec-mana-resta.md) | ✅ | v0.2.6 |  |
| ADR-064 | [Harmonisation de l'Architecture — Abstractions Flame, Riverpodisation du Registry et Simplification du Modèle de Carte (v0.2.4)](../_adr/ADR-064-harmonisation-de-l-architecture-abstractions-flame.md) | ✅ | v0.2.4 |  |
| ADR-063 | [Extension de Thème pour Jetons Gameplay & Diagnostic de Diagnostic Data (v0.2.3)](../_adr/ADR-063-extension-de-theme-pour-jetons-gameplay-diagnostic.md) | ✅ | v0.2.3 |  |
| ADR-062 | [Abstractions Graphiques Communes dans Flame (CombatEntity & BaseVisualEffect) (v0.2.3)](../_adr/ADR-062-abstractions-graphiques-communes-dans-flame.md) | ✅ | v0.2.3 |  |
| ADR-061 | [Strategy Pattern pour la résolution des effets de cartes (v0.2.3)](../_adr/ADR-061-strategy-pattern-pour-la-resolution-des-effets-de.md) | ✅ | v0.2.3 |  |
| ADR-060 | [Décomposition modulaire de la génération procédurale de la carte (v0.2.3)](../_adr/ADR-060-decomposition-modulaire-de-la-generation-procedura.md) | ✅ | v0.2.3 |  |
| ADR-059 | [Unification de l'UI et Composants d'Infrastructure Communs (v0.2.2)](../_adr/ADR-059-unification-de-l-ui-et-composants-d-infrastructure.md) | ✅ | v0.2.2 |  |
| ADR-058 | [Modularité Rendu Flame / Composants de Rendu (v0.2.10)](../_adr/ADR-058-modularite-rendu-flame-composants-de-rendu.md) | ✅ | v0.2.10 |  |
| ADR-057 | [Décomposition des Contrôleurs Globaux en Managers Spécialisés (v0.2.10)](../_adr/ADR-057-decomposition-des-controleurs-globaux-en-managers.md) | ✅ | v0.2.10 |  |
| ADR-056 | [Centralisation du Calcul des Dégâts via un Pipeline Unique (v0.1.9)](../_adr/ADR-056-centralisation-du-calcul-des-degats-via-un-pipelin.md) | ✅ | v0.1.9 |  |
| ADR-055 | [Immutabilité Stricte des Modèles d'État (v0.1.9)](../_adr/ADR-055-immutabilite-stricte-des-modeles-d-etat.md) | ✅ | v0.1.9 |  |
| ADR-054 | [Centralisation et Harmonisation des Constantes (v0.1.9)](../_adr/ADR-054-centralisation-et-harmonisation-des-constantes.md) | ✅ | v0.1.9 |  |
| ADR-053 | [Réinitialisation de l'Armure du Joueur en Début de Tour & Suppression de l'Animation (v0.1.8)](../_adr/ADR-053-reinitialisation-de-l-armure-du-joueur-en-debut-de.md) | ✅ | v0.1.8 |  |
| ADR-052 | [Amélioration Visuelle, Caching Anti-Exploit du Magic Mirror et Gating de Solde de la Boutique (v0.1.7)](../_adr/ADR-052-amelioration-visuelle-caching-anti-exploit-du-magi.md) | ✅ | v0.1.7 |  |
| ADR-051 | [Filtrage des Cartes de Rareté Unique dans les Récompenses de Boss (v0.1.7)](../_adr/ADR-051-filtrage-des-cartes-de-rarete-unique-dans-les-reco.md) | ⚠️ | v0.1.7 | dépassé en partie par ADR-094 |
| ADR-050 | [Animation Dynamique des Particules du Carrousel de Reliques (v0.1.7)](../_adr/ADR-050-animation-dynamique-des-particules-du-carrousel-de.md) | ✅ | v0.1.7 |  |
| ADR-049 | [Correction de la Relique Croc Kunaï (v0.1.7)](../_adr/ADR-049-correction-de-la-relique-croc-kunai.md) | ✅ | v0.1.7 |  |
| ADR-048 | [État Critique Déterministe, Nombres Flottants Néon et Décélération de Jauge HP (v0.1.7)](../_adr/ADR-048-etat-critique-deterministe-nombres-flottants-neon.md) | ✅ | v0.1.7 |  |
| ADR-047 | [Résolution des Armures de Forge sur Attaque et Persistance/Visualisation du Gel (v0.1.6)](../_adr/ADR-047-resolution-des-armures-de-forge-sur-attaque-et-per.md) | ✅ | v0.1.6 |  |
| ADR-046 | [Effet de Bordure Foil Progressif pour les Cartes Uniques (Progressive Unique Card Border Foil Effect)](../_adr/ADR-046-effet-de-bordure-foil-progressif-pour-les-cartes-u.md) | ✅ | v0.2.02 |  |
| ADR-045 | [Décomposition et Découplage de la God Class UiCard (UiCard Decomposition & Decoupling)](../_adr/ADR-045-decomposition-et-decouplage-de-la-god-class-uicard.md) | ✅ | v0.2.01 |  |
| ADR-044 | [Refonte Visuelle et Structurelle des Cartes (Unified Glassmorphic Card UI)](../_adr/ADR-044-refonte-visuelle-et-structurelle-des-cartes.md) | ✅ | v0.1.5 |  |
| ADR-043 | [Génération Dynamique du Goulot d'Étranglement Central (Dynamic Central Chokepoint Generation)](../_adr/ADR-043-generation-dynamique-du-goulot-d-etranglement-cent.md) | ✅ | v0.1.4 |  |
| ADR-042 | [Protection Anti-Spoil dans le Carrousel de Reliques & Décoration Dynamique (Relic Carousel Rarity Masking & Polish)](../_adr/ADR-042-protection-anti-spoil-dans-le-carrousel-de-relique.md) | ✅ | v0.1.4 |  |
| ADR-041 | [Système de Level Up Différé sur la Carte & Bloquant (Deferred Level Up & Interaction Blocking on Map)](../_adr/ADR-041-systeme-de-level-up-differe-sur-la-carte-bloquant.md) | ✅ | v0.1.4 |  |
| ADR-040 | [Harmonie Visuelle & Améliorations de Boutique (Visual Harmony & Shop Improvements)](../_adr/ADR-040-harmonie-visuelle-ameliorations-de-boutique.md) | ✅ | v0.1.3 |  |
| ADR-039 | [Système de Forge v2 — Anti-Exploit, Filtrage Typé, Achat Progressif et Layout Plein Écran](../_adr/ADR-039-systeme-de-forge-v2-anti-exploit-filtrage-type-ach.md) | ⚠️ | v0.2.00 |  |
| ADR-038 | [Interface UX Combat — Blocage de Pioche, Tooltips Ciblés, Étoiles de Forge et Double Jauge HP (v0.1.00)](../_adr/ADR-038-interface-ux-combat-blocage-de-pioche-tooltips-cib.md) | ✅ | v0.1.00 |  |
| ADR-037 | [Système de Design Centralisé & Uniformisation UI (Design System & UI Uniformization)](../_adr/ADR-037-systeme-de-design-centralise-uniformisation-ui.md) | ✅ | — |  |
| ADR-036 | [Optimisations Graphiques, Performances de Rendu Flame & Synchronisation des Animations (Graphics, Performance & Animation Optimizations)](../_adr/ADR-036-optimisations-graphiques-performances-de-rendu-fla.md) | ✅ | — |  |
| ADR-035 | [Modernisation Architecturale Riverpod & Découplage (Riverpod Notifier & Architectural Cleanups)](../_adr/ADR-035-modernisation-architecturale-riverpod-decouplage.md) | ✅ | — |  |
| ADR-034 | [Rencontre d'Échange de Reliques (Relic Exchange Shrine Node)](../_adr/ADR-034-rencontre-d-echange-de-reliques.md) | ✅ | — |  |
| ADR-033 | [Refonte des Reliques, Déclencheurs de Type de Carte et Système de Charges (Relic Overhaul, Card-Type Triggers & Charge Systems)](../_adr/ADR-033-refonte-des-reliques-declencheurs-de-type-de-carte.md) | ✅ | — |  |
| ADR-032 | [Finalisation du Refactoring des Récompenses de Boss (Boss Rewards Finalization)](../_adr/ADR-032-finalisation-du-refactoring-des-recompenses-de-bos.md) | ✅ | — |  |
| ADR-031 | [Centralisation des Récompenses de Combat et Refactoring du Gain d'Or (Combat Reward Centralization & Gold Drops)](../_adr/ADR-031-centralisation-des-recompenses-de-combat-et-refact.md) | ✅ | — |  |
| ADR-030 | [Polissage de l'UI de Combat Responsive et Signalétique de Ciblage Localisée (Combat UI Polish & Sizing)](../_adr/ADR-030-polissage-de-l-ui-de-combat-responsive-et-signalet.md) | ✅ | — |  |
| ADR-029 | [Génération Procédurale Avancée avec Quotas et Anti-Répétition (Advanced Map Generation Constraints)](../_adr/ADR-029-generation-procedurale-avancee-avec-quotas-et-anti.md) | ✅ | — |  |
| ADR-028 | [Équilibrage Hybride de la Difficulté et Système de Réserve de Vagues (Hybrid Difficulty Balancing & Wave Reserve System)](../_adr/ADR-028-equilibrage-hybride-de-la-difficulte-et-systeme-de.md) | ⚠️ | — | amendé par ADR-127 ; remplacé pour la difficulté dynamique par ADR-134 |
| ADR-027 | [Système de Coup Critique et Rééquilibrage du Scaling Ennemi (Critical Hit System & Enemy Scaling Tuning)](../_adr/ADR-027-systeme-de-coup-critique-et-reequilibrage-du-scali.md) | ✅ | — |  |
| ADR-026 | [Isolation des Cartes de Classe "Unique" et Standardisation du Draft Initial (Class Card Isolation & Starter Draft Overhaul)](../_adr/ADR-026-isolation-des-cartes-de-classe-unique-et-standardi.md) | ✅ | — |  |
| ADR-025 | [Système de Forge Découplé et Probabiliste](../_adr/ADR-025-systeme-de-forge-decouple-et-probabiliste.md) | ⚠️ | — | D1 amendé par ADR-094 |
| ADR-024 | [Progression par Rareté Dynamique et Fusion Interactive (3→1)](../_adr/ADR-024-progression-par-rarete-dynamique-et-fusion-interac.md) | ⚠️ | — |  |
| ADR-023 | [Système de Statuts Élémentaires Riches & Vulnérabilité Universelle](../_adr/ADR-023-systeme-de-statuts-elementaires-riches-vulnerabili.md) | ✅ | — | D1 à D3 amendées par ADR-117 |
| ADR-022 | [Ciblage Interactif en Deux Phases et Clarté des Info-bulles (Two-Phase Targeting & Canvas Cards Tooltips)](../_adr/ADR-022-ciblage-interactif-en-deux-phases-et-clarte-des-in.md) | ✅ | — |  |
| ADR-021 | [Stratégie de Responsivité Unifiée du Système de Tutoriel (Unified Tutorial Responsiveness Strategy)](../_adr/ADR-021-strategie-de-responsivite-unifiee-du-systeme-de-tu.md) | ✅ | — |  |
| ADR-020 | [Feedback de Focus de Récompenses (Hover & Selection Glow Visual Feedback in Draft Screen)](../_adr/ADR-020-feedback-de-focus-de-recompenses.md) | ✅ | — |  |
| ADR-019 | [Système de Tutoriel Autonome Isolant la Boucle Principale (Standalone Tutorial System with State Isolation)](../_adr/ADR-019-systeme-de-tutoriel-autonome-isolant-la-boucle-pri.md) | ✅ | — |  |
| ADR-018 | [Rareté Mythique & Transition d'Alerte Séquentielle en Draft (Mythic Rarity & Two-Step Draft Transition)](../_adr/ADR-018-rarete-mythique-transition-d-alerte-sequentielle-e.md) | ✅ | — |  |
| ADR-017 | [Système Interactif de Révélation de Cartes par Rouleaux 3D (Staggered Draft Slots & Reels)](../_adr/ADR-017-systeme-interactif-de-revelation-de-cartes-par-rou.md) | ✅ | — |  |
| ADR-016 | [Système de Progression XP & Échelonnement Dynamique des Ennemis (XP Progression & Enemy Scaling)](../_adr/ADR-016-systeme-de-progression-xp-echelonnement-dynamique.md) | ✅ | — |  |
| ADR-015 | [Système de Carrousel de Récompense de Reliques (Interactive Relic Carousel Reward System)](../_adr/ADR-015-systeme-de-carrousel-de-recompense-de-reliques.md) | ✅ | — |  |
| ADR-014 | [Système de Résolution des Altérations Élémentaires (Burn, Freeze, Shock)](../_adr/ADR-014-systeme-de-resolution-des-alterations-elementaires.md) | ✅ | — |  |
| ADR-013 | [Système de Mort et de Stats Synchronisé Z-Sync (Z-Sync Death & Stats System)](../_adr/ADR-013-systeme-de-mort-et-de-stats-synchronise-z-sync.md) | ✅ | — |  |
| ADR-012 | [Absence de Système Audio](../_adr/ADR-012-absence-de-systeme-audio.md) | ✅ | — | remplacée par ADR-082 |
| ADR-011 | [Absence de Système de Persistance](../_adr/ADR-011-absence-de-systeme-de-persistance.md) | ✅ | v3.2.0 |  |
| ADR-010 | [Absence Délibérée de Routeur Centralisé](../_adr/ADR-010-absence-deliberee-de-routeur-centralise.md) | ⚠️ | — |  |
| ADR-009 | [Graphe Acyclique Dirigé pour la Carte du Monde](../_adr/ADR-009-graphe-acyclique-dirige-pour-la-carte-du-monde.md) | ✅ | — |  |
| ADR-008 | [Double-Buffering pour la Synchronisation Flame ⇄ Riverpod](../_adr/ADR-008-double-buffering-pour-la-synchronisation-flame-riv.md) | ✅ | — |  |
| ADR-007 | [Système de Merge Automatique (3→1)](../_adr/ADR-007-systeme-de-merge-automatique.md) | ✅ | — |  |
| ADR-006 | [Localisation Data-Driven (i18n)](../_adr/ADR-006-localisation-data-driven.md) | ✅ | — |  |
| ADR-005 | [Immuabilité d'État et Pattern copyWith](../_adr/ADR-005-immuabilite-d-etat-et-pattern-copywith.md) | ✅ | — |  |
| ADR-004 | [Unification du Rendu de Cartes (Widget UiCard)](../_adr/ADR-004-unification-du-rendu-de-cartes.md) | ✅ | — |  |
| ADR-003 | [Architecture 100% Data-Driven (JSON Assets)](../_adr/ADR-003-architecture-100-data-driven.md) | ✅ | — |  |
| ADR-002 | [Responsivité Dynamique par ScaleFactor](../_adr/ADR-002-responsivite-dynamique-par-scalefactor.md) | ✅ | — | amendé par ADR-123 |
| ADR-001 | [Séparation Triangulaire État/Rendu/UI (Riverpod ⇄ Flame ⇄ Flutter)](../_adr/ADR-001-separation-triangulaire-etat-rendu-ui.md) | ✅ | — |  |

---

## Renumérotations du 2026-08-03

Quatre numéros portaient chacun deux décisions distinctes. Arbitrage : les références entrantes l'emportent, puis l'ancienneté. Détail en `docs/superpowers/specs/2026-08-03-documentation-overhaul-design.md` §2.1.

| Ancien | Nouveau | Décision déplacée |
|:---:|:---:|:---|
| `ADR-068` | `ADR-074` | Forge de Fusion (v3.1.0) |
| `ADR-067` | `ADR-075` | Clés Dupliquées de Notification (v0.2.8) |
| `ADR-028` | `ADR-076` | Synchronisation du Bouton Fin de Tour |
| `ADR-069` | `ADR-077` | Clarté du Mana des Reliques (v3.0.1) |
