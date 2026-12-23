# Archive — livraison sortie de `activeContext.md` le 2026-12-23

Rotation de la section « 3 dernières livraisons » de `_memory_bank/activeContext.md` : la vague 4 des
biomes y est entrée, la vague 1 en est sortie. Ligne conservée **verbatim**, jamais réécrite.

3. **Biomes, vague 1 — le moteur** (2026-12-19 ; M25 à M36 ; dans `main` depuis le 2026-12-19, validée 14 sur 14) — **partie 1** : la boucle des biomes en donnée, plusieurs lieux admis avec leur `location.json`, les biomes de chaque ennemi, l'ordre et le biome gardés par la run et la sauvegarde, le lieu résolu en un seul endroit, aucun changement pour le joueur ; **partie 2** : le niveau de l'acte, la table des tiers par boucle, la force (niveau + tier + acte) / 3 sans arrondi, la promotion des ennemis sous le plancher et sa marque, la courbe des boss, le journal. Méthode allégée, [fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_1_moteur_lourd_spec.md) lourd — [ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md), [ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md), [_rules/02-6](../_rules/02-6-equilibrage-hybride-budget-de-menace-et-reser.md). Clôture : à l'[historique des releases](../_memory_bank/progress.md#4-historique-des-releases-10-dernières).

## Réserves de la vague 1, telles qu'elles y étaient

- **Ce que la vague 1 des biomes laisse ouvert** — Conséquences d'[ADR-143](../_adr/ADR-143-la-difficulte-par-niveau.md) et d'[ADR-144](../_adr/ADR-144-le-biome-donnee-de-la-run.md), [compte rendu](../../docs/superpowers/reports/2026-12-19-biomes-vague-1-compte-rendu.md) §0, [tests manuels](../../docs/superpowers/reports/2026-12-19-biomes-vague-1-tests-manuels.md) :
  - **la difficulté est calculée**, validée d'un bloc par le propriétaire, ses onze points à juger gardés tels quels : le saut de l'acte 3 à l'acte 4, un Gobelin promu au-dessus de ses voisins à l'acte 4, l'élite de l'acte 9, le Bourreau à l'acte 10 ; la redescente à chaque début de boucle et le boss égal aux actes 5 et 6 sont voulus. **Les ennemis ordinaires des actes 16 et 20 sont plus durs qu'en `0.7.0`** ; seuls s'adoucissent les boss lointains et, aux actes 21 et 25, les ennemis ordinaires ;
  - **toutes les valeurs d'`assets/data/encounters.json` sont de départ**, à calibrer avec le journal ;
  - **rien ne les montre avant l'acte 6**, des tests les gardent : la part tirée partout et l'ordre au hasard.
