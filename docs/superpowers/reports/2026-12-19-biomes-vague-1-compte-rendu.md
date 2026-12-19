# Vague 1 des biomes — `0.7.1` — le moteur — compte rendu

**Branche** : `feat/v0.7.1-moteur-des-biomes` · **Cadrage** : [biomes et finale](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) (M1 à M24 ; M25 à M36, nées de cette vague) · **Fichier de lot** : [lourd — S2, S4, S5, S6, S7](../../chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md) · **Fiche** : [vague 1](../../chantiers/chantier_biomes/vague_1_moteur.md) · **Méthode** : la méthode allégée ([README du chantier](../../chantiers/chantier_biomes/README.md), §6)

## 0. Pour le propriétaire

**À tester d'abord, par risque** ([tests manuels](2026-12-19-biomes-vague-1-tests-manuels.md)) :
1. **La difficulté, jouée pour de vrai.** Personne ne l'a encore jouée : les essais gagnaient les combats par le menu de debug. Le saut est entre les actes 3 et 4 : les PV d'un combat passent de 75 à 192 en moyenne, les coups de 14 à 40.
2. **L'acte 1 en élite.** Le champion est toujours du tier 2, seul : 54 à 90 PV, un coup de 12 à 29.
3. **La reprise d'une vraie sauvegarde** d'un acte à l'autre, et la deuxième boucle (actes 6 et suivants).
4. **Windows** : seul le build web de debug a été lancé, avec le Paladin.

**À juger, vu au jeu lancé ou calculé par les revues** :
- **Le boss ne grandit pas de l'acte 5 à l'acte 6** : 880 PV et 20 de dégâts pour le Seigneur cornu aux deux. Le niveau recule d'un cran quand l'acte avance d'un (M29).
- **La difficulté redescend à chaque début de boucle**, alors que la récompense monte : 258 → 207 PV par combat de l'acte 5 au 6, 1 234 → 1 003 du 10 au 11. C'est la conséquence de M10 et M11.
- **Un Gobelin promu dépasse ses voisins à l'acte 4** : 164 PV et 22 de dégâts, contre 54 PV pour le Loup des ombres.
- **L'élite de l'acte 9 est très lourde** : quatre ennemis et environ 2 700 PV dans celle qui a été jouée.
- **L'élite de l'acte 2** durcit autant que l'acte 4 : coups du champion × 3,7. Un Ogre y annonce 67 quand le Mage a 60 PV.
- **Quelques pointes** : le Bourreau frappe à 190 en combat ordinaire à l'acte 10, 522 en champion promu ; le Chaman champion de l'acte 4 soigne de 99.

**Où cela se règle**, sans toucher au code : `assets/data/encounters.json`, blocs `levels`, `tierTable`, `strength`, `promotion` et `boss`.

**Ce qui ne se voit pas encore** : la part tirée dans tous les biomes, le repli sur un autre biome, l'ordre tiré au hasard. Avec un seul biome, tout rend la Forêt ; seuls des tests les gardent jusqu'à la vague 2.

**Rejouer l'essentiel** :
```powershell
flutter test test/encounter_system_test.dart test/unit/tier_rules_test.dart test/unit/biome_rules_test.dart test/unit/boss_curve_test.dart
dart analyze
flutter run -d windows
```

## 1. La branche et ses chiffres

| Partie | Commits de code | Tests | Preuve |
|:---|:---|:---|:---|
| 1 — le biome, donnée de la run : le catalogue des lieux, la boucle, les biomes des 34 ennemis, l'ordre et le biome dans la run et la sauvegarde, le menu de debug | `b3211490..3de2e001`, 5 commits | 2 408 → 2 468 | 250 000 rencontres identiques à la `0.7.0`, à graine égale |
| 2 — la difficulté par niveau : les blocs de données, le tirage, la promotion, la force, la marque, le journal, le retrait de l'ancien moteur | `f3a086dd..c7b56f9b` | 2 468 → 2 525 | 500 000 rencontres comparées à la loi du cadrage, recalculée en Python par un autre agent : 0 écart |

Version visée `0.7.1`, base `f23cc9e5` (`main`). `dart analyze` : aucun problème. Superpowers 7.0.0, Claude Code 2.1.340.

## 2. Les arbitrages

ADR nés de la vague : [ADR-143](../../../.obsidian_vault/_adr/ADR-143-la-difficulte-par-niveau.md), la difficulté par niveau, et [ADR-144](../../../.obsidian_vault/_adr/ADR-144-le-biome-donnee-de-la-run.md), le biome. Les neuf questions Q1 à Q9, les cinq confirmations K1 à K5 et les choix L1 à L30 sont au fichier de lot, §2, avec leur raison ; les options écartées, à son §6.

### 2.1. Répondus par le propriétaire, le 18/12

| Question | Cl. | Choix | Décision |
|:---|:---:|:---|:---|
| Le plancher de la promotion | D | Il se lit à chaque acte, et non par boucle | **M25** (amende M15) |
| L'arrondi de M | D | M ne s'arrondit plus ; un tier gravi vaut PV × 1,3, coups × 1,45 | **M26** (amende M22) |
| La table au-delà de la boucle 3 | P | La dernière ligne se répète | **M27** |
| L'élite de l'acte 1 | P | Toujours du tier 2 | **M28** |
| La force d'un boss | P | (niveau + acte) / 2, PV à la puissance 1,5, coups à la racine | **M29** |
| Les cibles du journal | P | Par acte ; seul l'acte 1 reste assoupli | **M30** |
| Le nom du lieu et son niveau | P | Pas affichés avant la vague 2 | **M31** |
| Le plancher à l'élite | D | Celui de l'acte, sans le monter | **M32** |
| La marque d'un promu | P | Celle du tier sous lequel il est tiré | **M33** |
| Dès l'acte 24, le plancher dépasse l'échelle (vérification) | D | Les 34 créatures peuvent sortir, promues | **M34** |
| La marque d'un invoqué (vérification) | P | La sienne, montée d'autant que son invocateur | **M35** |
| Une place trop petite pour le tier tiré (vérification) | D | La créature vient d'un autre biome | **M36** |

### 2.2. À l'implémentation

Aucune décision de classe P ou D absente du fichier de lot : le filet n'a pas joué.

| Tâche | Choix | Coût s'il est faux |
|:---|:---|:---|
| Revue 4 | Un acte ouvert sans lieu oublie le biome de l'acte quitté ; corrigé, avec son test | aucun en jeu |
| Revue 4 | Debug : « Acte (sans regenerer la carte) » garde l'ordre et le biome de la carte. Laissé, dit au cahier | une situation de debug |
| K1 | L'ordre d'une boucle se tire à l'ouverture de sa première place : recharger la partie avant le boss de l'acte 5 et le battre de nouveau peut tirer un autre ordre | aucun avant la vague 2 |
| 9 | Une créature éclose garde la marque de l'œuf, montée d'autant : les deux sont du même tier aujourd'hui | une marque, si un futur œuf n'a pas le tier de sa créature (`_hatchInto`) |
| 9 | Un invoqué a les crans de ses effets doux par son invocateur, comme avant : dès l'acte 11, la Faiblesse d'un Squelette de nécromancien dure un tour de moins que celle d'un Squelette tiré | un tour |
| 10 | Le Poison et le Feu d'un boss suivent √M : × 1,87 à l'acte 4, contre × 1,26 | une dose à calibrer |
| 12 | Un journal d'avant la vague, sans verdict écrit, juge l'acte 2 aux cibles de base (M30) | d'anciens journaux |
| 12 | La page du journal ne montre ni le biome ni le lieu : le format les porte | un affichage, vague 2 |
| Revues 8 à 10 | Gardes ajoutées : la part tirée partout, boucle par boucle et à l'élite ; un boss ne tient aucun tier ; un boss ajouté au debug hors de son nœud ; le ratio de PV ; le rang d'élite. Deux tests ne dépendent plus du calibrage livré | aucun |
| Revue d'ensemble | « Prête » : aucun constat bloquant ni moyen. Corrigé : le contrôle des tiers sans trou (K4) a son test au chargement. Au cahier plutôt qu'en test : la marque d'un promu à l'écran (T5, T8) | aucun |
| Revue d'ensemble | Laissé : le chargeur de données dépend d'`encounter_system.dart`, pour l'empreinte que lit K4 ; `tier_rules.dart` et `encounter_system.dart` s'importent l'un l'autre | un découpage |
| Note de version | « Les actes lointains sont plus doux » n'y est pas : les ennemis ordinaires des actes 16 et 20 sont plus durs qu'en `0.7.0`, ceux des actes 21 et 25 plus doux (PV × 0,75 et × 0,71) ; les PV d'un boss baissent dès l'acte 11 | aucun |

## 3. Les tests manuels

[14 tests](2026-12-19-biomes-vague-1-tests-manuels.md), du plus risqué au moins risqué, chaque attendu chiffré vérifié dans le code. **14 ✅ · 0 ❌ · 0 non testés**, le 19/12, validés d'un bloc par le propriétaire ; les onze points à juger sont gardés tels quels, sans réponse une à une.

## 4. Trouvé périmé, et pour la file

- **Vague 2** : un biome sans créature du tier 5 remplit ses places « au-delà de l'échelle » depuis les autres biomes (M17, M19). La question du nom du lieu et de son niveau à l'écran y revient (M31).
- **Vague 6** : le Vide est hors de l'ordre de la boucle, et le chargement refuse un dossier de lieu que l'ordre ne nomme pas ([ADR-144](../../../.obsidian_vault/_adr/ADR-144-le-biome-donnee-de-la-run.md)) ; son acte n'a ni place ni tirage « partout » (A11), et K4 compte aussi ses créatures.
- Une créature d'une demi-place rouvrirait L19 : aujourd'hui, une place restante en vaut toujours une.
- **Un second biome a été essayé** dans une copie, sans toucher au code : il se charge et se joue. La marche et les tests à relever sont à la [fiche de la vague 2](../../chantiers/chantier_biomes/vague_2_cimetiere.md).
- L'Autel d'échange, le Puits et la boutique lisent toujours l'acte seul : rien n'y a bougé.
- La fiche de vague annonçait une fin de run plus douce : ses chiffres dataient d'avant la hausse des promus (M26).
- **Pour la file**, antérieurs à la vague : des fiches du vault disent encore « sur sa branche » pour des vagues fusionnées ; `_patterns/03-6` garde un paragraphe que le suivant remplace.

## 5. Les leçons

1. **Un banc écrit par un autre agent, depuis le cadrage seul**, a remplacé la comparaison à la version d'avant quand la règle elle-même changeait. Il refuse 19 fautes injectées sur 20, la vingtième étant sans effet. Amendement à P11 : quand une règle est remplacée, le banc recalcule la loi ; il ne compare à l'ancienne que ce qui ne doit pas bouger.
2. **Une partie 1 qui ne change aucun chiffre** a rendu la bascule lisible : tout écart de la partie 2 venait d'elle. À garder pour toute vague qui change une structure et une formule.
3. **Les mutations ont trouvé ce que la lecture ne voyait pas** : cinq gardes absentes sur un code juste. Amendement : une tâche « à risque » se relit avec quelques mutations ciblées.
4. **Le réglage et la règle se mêlaient dans deux tests** : ils rougissaient si les niveaux étaient recalibrés. Amendement au gabarit du relecteur : changer les valeurs d'un bloc de réglage et relancer la suite.
5. **Deux consignes de l'orchestrateur étaient fausses** (« les actes lointains sont plus doux », « des promus à l'acte 6 ») ; les deux agents les ont refusées, chiffres à l'appui. Rien à changer : c'est P10 qui a joué.

## 6. Les statistiques de la session

**Mesuré le 19/12/2026 à 02:57**, avant le commit de §3.8 — sessions : 1 · arrêts : 2 (la relecture du fichier de lot, 23:22 → 23:48, 26 min ; les trois questions nées de la vérification, quelques minutes) · durée : 3 h 54 de bout en bout (23:03 → 02:57), dont 3 h 28 hors relecture et 3 h 05 de travail de l'orchestrateur · tours de spec : 1 · tours de plan : 0
Prix lus le 19/12 sur https://platform.claude.com/docs/en/about-claude/pricing · Opus 5.5 : 4 / 5 / 8 / 0,20 / 20 $ par MTok (entrée, écriture 5 min, écriture 1 h, lecture, sortie) · 1 € = 1,0704 $ (BCE, 18/12/2026) · suppléments : aucun (`server_tool_use`, `speed`, `inference_geo` vérifiés)

| | Spec | Plans | Implémentation | Fin de vague | Orchestrateur(s) | **Total** |
|:---|---:|---:|---:|---:|---:|---:|
| Temps actif | 0 h 32 | — | 4 h 03 | 0 h 24 | 3 h 05 | 8 h 04 |
| Agents — Opus / Sonnet | 2 / 0 | — | 19 / 0 | 3 / 0 | Opus 5.5 | 25 / 0 |
| Appels au modèle | 37 | — | 338 | 50 | 137 | 562 |
| Jetons traités, dont hors cache | 8,89 M, dont 1,11 M | — | 65,53 M, dont 4,62 M | 10,73 M, dont 1,11 M | 36,38 M, dont 1,41 M | 121,53 M, dont 8,26 M |
| Sortie (minimum) | 136 747 | — | 548 570 | 127 721 | 188 192 | 1 001 230 |
| Coût API — $ / € | 9,16 / 8,55 | — | 43,48 / 40,62 | 9,39 / 8,77 | 20,50 / 19,15 | **82,52 / 77,09** |

Les colonnes : *Spec*, le rédacteur du fichier de lot et son vérificateur ; *Implémentation*, les tâches 1 à 15, les deux bancs, les revues des tâches 4, 8, 9 et 10 et la revue d'ensemble ; *Fin de vague*, la note de version, la mémoire et le cahier des tests manuels. La page des questions, les tâches de la partie 2 et les corrections des revues sont de l'orchestrateur.
