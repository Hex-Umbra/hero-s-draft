<!-- last-sync: 2026-12-23 | commit: 8e5fed82 -->

# 🧠 Contexte Actuel

> [!IMPORTANT]
> **Focus courant, 3 dernières livraisons au maximum, prochaine étape.** Une 4ᵉ livraison pousse la plus ancienne vers `../_archive/`. Pas de backlog (`docs/ROADMAP.md`), pas de faits de clôture d'une version — PR, commit, tag, CI : ils sont à l'[historique des releases](progress.md#4-historique-des-releases-10-dernières). Plafonds : `.claude/skills/memory-bank-sync/check.mjs`.

## Focus courant

**Le chantier des biomes : les vagues 1 à 4 sont closes**, chacune fusionnée et taguée ; la dernière, les Enfers, le 2026-12-23. Faite **en continu**, elle laisse au propriétaire [sept décisions à juger, M84 à M90](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_decisions_continu.md), et les quatorze points « À juger » de son [cahier de tests](../../docs/superpowers/reports/2026-12-23-biomes-vague-4-tests-manuels.md). Cinq lieux par boucle, la finale et l'historique des runs (P-12, P-10, P-11, toutes trois ouvertes), en sept vagues, une version chacune. Vagues, portes et journal au [README du chantier](../../docs/chantiers/chantier_biomes/README.md) ; décisions au [cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) ; méthode à [ADR-142](../_adr/ADR-142-dix-retouches-et-des-versions-sans-trou.md), qui complète [ADR-141](../_adr/ADR-141-ce-que-le-chantier-du-bestiaire-legue-a-la-methode.md).

**Prêt à spécifier aussi : P-57, la face de carte en pixel art** ([`docs/ROADMAP.md`](../../docs/ROADMAP.md)), [cadrage](../../docs/possible_upgrades/17-12-2026_cadrage_illustrations_cartes_Opus5.md) clos le 2026-12-18.

## Réserves

- **Ce que la vague 4 des biomes laisse ouvert** — Conséquences d'[ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md) et d'[ADR-150](../_adr/ADR-150-aider-tous-les-autres.md), [compte rendu](../../docs/superpowers/reports/2026-12-23-biomes-vague-4-compte-rendu.md) :
  - **M84 à M90, prises sans le propriétaire**, pas encore jugées ; la plus lourde, M85, est une exception à B171 ;
  - **rien n'est réglé pour les actes 6 et suivants** : à l'acte 9, un combat ordinaire coûte au banc 26 % de PV de plus que dans le Donjon ;
  - **tout signer chez le Marchand coûte plus que tout refuser**, au banc, à l'inverse du calcul ;
  - **un porteur de têtes ou de Contrats qui ne serait pas un boss seul** n'est pas traité à l'écran ;
  - **le build web seul a été lancé**, sans son ; ni Windows, ni Android, ni le toucher.
- **Ce que les vagues 2 et 3 des biomes laissent ouvert** — Conséquences d'[ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md) à [ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md), comptes rendus de la [vague 2](../../docs/superpowers/reports/2026-12-20-biomes-vague-2-compte-rendu.md) et de la [vague 3](../../docs/superpowers/reports/2026-12-22-biomes-vague-3-compte-rendu.md) §0 et §4 : la difficulté de leurs six boss, calculée ; les points à juger du cahier de la vague 2, sans résultat écrit. **La Forêt est à trois créatures aux tiers 3, 4 et 5**, le minimum de M39 : les Abysses peuvent en partager, pas lui en prendre.
- **Ce que la vague 1 des biomes laisse ouvert** — Conséquences d'[ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md) et d'[ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md), détail à l'archive `2026-12-23-activeContext-biomes-vague-1.md` : la difficulté est calculée, toutes les valeurs d'`assets/data/encounters.json` sont de départ, à calibrer avec le journal ; rien ne montre avant l'acte 6 la part tirée partout et l'ordre au hasard.
- **Ce que les vagues 7 à 10 du bestiaire laissent ouvert** — Conséquences d'[ADR-134](../_adr/ADR-134-le-moteur-de-la-difficulte.md), [ADR-135](../_adr/ADR-135-la-selection-du-champion-d-elite.md), [ADR-138](../_adr/ADR-138-le-soutien-et-les-ennemis-du-tier-4.md), [ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md) et [ADR-140](../_adr/ADR-140-les-boss.md) :
  - vague 7 : S16, S25 et S27, gardés tels quels, et les invocations gratuites pour leur invocateur ;
  - vague 8 : `minLost` sans effet hors `has_target` ; le médaillon qui peut toucher son voisin à cinq ennemis ; un soin d'ennemi absent du journal ; une Puissance de 99 tours qui vieillit à 98 ;
  - vague 9 : la bannière « TOUR ENNEMI » peut couvrir la barre quand la marque frappe ; un élan devant un coup perçant n'en dit que le montant ; l'éditeur n'écrit pas un élan par son seul formulaire ; le [cahier des 17 tests](../../docs/superpowers/reports/2026-12-15-bestiaire-vague-9-tests-manuels.md), sans résultat écrit ;
  - vague 10 : l'arc d'un combat ordinaire ne glisse pas (B174) ; les onze points à juger du [cahier](../../docs/superpowers/reports/2026-12-17-bestiaire-vague-10-tests-manuels.md) (T19), gardés tels quels.
- **Réserves des vagues précédentes** : dans leurs ADR (ADR-104 à ADR-136) et les rotations de `../_archive/`. **À reprendre avant le mobile** : le détail d'une signature sous 400 px de haut, les cibles des icônes du haut sous 925 px.
- **Trois tests peut-être instables**, chacun rouge une fois puis vert : `test/widget/content_editor_screen_test.dart` (groupe des imports), `test/unit/content_editor/entity_writer_test.dart` (« une sauvegarde ratée ne laisse aucune copie partielle »), `test/unit/map_generator_test.dart` (« quotas are balanced and respected »).
- **La version se lit dans `pubspec.yaml` et la 1ʳᵉ entrée de `assets/data/patch_notes.json`**, jamais ici.
- **Une vague vérifie par `gh` que la précédente est taguée et que sa CI/CD est verte** ; si `gh` ne joint pas l'API, le propriétaire confirme et le journal le note.
- **Les tiers A, B, C et E de `docs/ROADMAP.md` n'ont pas été re-vérifiés contre le code** — seuls S et D l'ont été (2026-08-04).
- **Bouton de téléchargement mort** si le build Windows échoue quand le web réussit — correctif identifié, non fait ([ADR-080](../_adr/ADR-080-site-vitrine-pilote-par-la-donnee-et-jointure-decl.md)).

## 3 dernières livraisons

1. **Biomes, vague 4 — les Enfers** (2026-12-23 ; M73 à M90 ; dans `main` depuis le 2026-12-23) — **partie 1** : un ennemi fait de parties et sa rage, l'aide à tous les autres, la loi et ses fautes, les Contrats et leur dette, en donnée ; **partie 2** : le corps à trois têtes, les sceaux et la balance, les Contrats dans la main puis suspendus ; les Enfers à l'acte 4, 12 créatures, dont six neuves, et trois boss — 66 ennemis ; puis des corrections : plusieurs cartes en vol, un seul sursaut d'échelle à la fois. Méthode allégée en continu, [fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_lourd_spec.md) lourd — [ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md), [ADR-150](../_adr/ADR-150-aider-tous-les-autres.md), [_rules/02-5-5](../_rules/02-5-5-les-mecanismes-des-boss-des-enfers.md), [_patterns/05-16](../_patterns/05-16-le-corps-la-balance-et-les-contrats.md).
2. **Biomes, vague 3 — le Donjon** (2026-12-22 ; M52 à M72 ; dans `main` depuis le 2026-12-22) — le Feu et le Poison du héros à la fin du tour ennemi, que l'Armure restante absorbe ; l'abri, le sac, la phase qui coupe l'intention, la riposte par phase ; les ennemis des côtés tournés vers le héros, les pièces de décor ; le Donjon à l'acte 3, 14 créatures et trois boss — [ADR-147](../_adr/ADR-147-l-abri-le-sac-et-la-porte-les-boss-du-donjon-en-donnee.md), [ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md), [_rules/02-5-4](../_rules/02-5-4-les-mecanismes-des-boss-du-donjon.md), [_patterns/05-15](../_patterns/05-15-le-regard-et-les-pieces-d-un-ennemi.md).
3. **Biomes, vague 2 — le Cimetière** (2026-12-20 ; M37 à M51 ; dans `main` depuis le 2026-12-20) — l'enterrement, le glas et la chute en pièces, en donnée ; la fosse, la cloche et les os à l'écran, la récompense retenue ; le lieu nommé sur la carte, la partie sauvée dès l'ouverture d'un acte ; le Cimetière à l'acte 2, trois créatures neuves et trois boss — [ADR-145](../_adr/ADR-145-les-mecanismes-de-boss-portes-par-la-donnee.md), [ADR-146](../_adr/ADR-146-le-lieu-nomme-et-la-partie-sauvee-des-l-ouverture-d-un-acte.md), [_rules/02-5-3](../_rules/02-5-3-les-mecanismes-des-boss-du-cimetiere.md), [_patterns/05-14](../_patterns/05-14-la-fosse-la-cloche-et-la-chute.md).

> [!NOTE]
> **Rotations**, toutes dans `../_archive/`, nommées `<date>-activeContext-*.md`. La plus récente : `2026-12-23-activeContext-biomes-vague-1.md`. `2026-12-04-activeContext-cloture-vague-5.md` tient la liste de celles du 2026-08-20 au 2026-12-04.

## Prochaine étape

**Le jugement du propriétaire sur M84 à M90.** Ensuite **la vague 5, les Abysses**, en session neuve, par le prompt du [README du chantier](../../docs/chantiers/chantier_biomes/README.md) §0, une fois sa porte passée : sa répartition, tout son art et ses trois boss, dont rien n'est fait. P-57 attend sa spec et son plan ; l'ordre des deux revient au propriétaire. Ailleurs dans la ROADMAP : le calibrage des boss (B308) et de la difficulté attend les journaux des testeurs ; les dépendances à P-05 sont levées — les lots 2 à 4 de P-44 et leurs trois cartes dues, P-14 et ses affixes ; P-16 attend pour calibrer sur les neuf lots de cartes. **P-07 doit lire [ADR-083](../_adr/ADR-083-latence-et-synchronisation-du-chemin-de-lecture.md) D6 avant de toucher aux animations.**
