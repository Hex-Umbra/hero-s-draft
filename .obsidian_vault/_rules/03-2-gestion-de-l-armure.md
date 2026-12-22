### 3.2. 🛡️ Gestion de l'Armure

**Absorption des dégâts** (`EntityStats.takeDamage(amount)`) :
```dart
if (armure >= amount) {
  armure -= amount;          // Armure absorbe tout
} else {
  int remaining = amount - armure;
  armure = 0;                // Armure brisée
  currentPv = (currentPv - remaining).clamp(0, maxPv);
}
```

**Maîtrise (`EntityStats.mastery`, renommée depuis `armorMastery`)** : Statistique cumulative et
permanente, dont l'effet n'est plus câblé sur l'armure — chaque passif déclare dans son fichier ce
qu'un point de Maîtrise lui apporte (bloc `mastery`, [ADR-096](../_adr/ADR-096-passifs-partages-eligibilite-et-maitrise-hybride.md)).
Depuis P-49, **`StatGains.apply`** n'a plus de règle spéciale pour `GainSource.passive` : la
Maîtrise n'est plus ajoutée au moment du gain, mais **avant**, par `TraitSystem.dispatch`, qui
applique `PassiveData.withMastery(heroStats.effectiveMastery)` au passif actif avant d'appeler la
stratégie de son `effectType` — la stratégie calcule donc directement le bon montant. `effectiveMastery`
(getter dynamique sur `EntityStats`) combine toujours la base `mastery` et les bonus temporaires de
combat issus du statut `'mastery'` (ex. Croc Kunaï, [`_rules/03-5`](03-5-systeme-de-reliques.md)).
Les gains d'armure de relique, de carte, de statut et d'intention ennemie (`RunController`,
`strategies.dart`, `status_effect_processor.dart`, `turn_phase_manager.dart`) n'ont jamais bénéficié
de la Maîtrise et continuent de n'en recevoir aucune. Depuis
[ADR-105](../_adr/ADR-105-moteur-de-runes-data-driven.md), la rune *Endurci* ne fait plus de gain à
part : elle augmente l'effet d'armure de la carte, et ne s'offre qu'à une carte qui en porte un.

**Persistance et Cycle de Reset** :
- **Reset de Tour** : L'armure accumulée par le joueur est réinitialisée à `0` au début de son tour (au lancement de `startTurn()` dans `RunController`, avant l'application des reliques et effets de statut de début de tour). **Le Feu et le Poison du héros frappent avant ce reset, à la fin du tour ennemi : l'Armure qui lui reste les absorbe** ([ADR-148](../_adr/ADR-148-la-fin-du-tour-ennemi.md)). Cela évite l'accumulation infinie d'armure d'un tour à l'autre et garantit l'équilibrage des reliques ou effets générateurs d'armure.
- **Suppression d'Animation** : Lors de cette réinitialisation en début de tour, les animations visuelles de perte d'armure (popup textuel négatif comme "-X" et animation de secousse de bouclier) sont désactivées via un drapeau transitoire (`suppressArmorChangeAnimation` sur `HeroCard`) pour éviter d'indiquer à tort que le joueur a subi des dégâts.
- **Fin de Combat** : L'armure restante est également remise à 0 à la fin de chaque combat (`completeCurrentNode()`).
- **Maîtrise** : La Maîtrise (`effectiveMastery`), quant à elle, reste persistante tout au long de la partie ou du combat selon son origine.

**L'armure d'un ennemi** — à 0 à son apparition, gagnée pendant sa seule phase (intention Défense,
statut `armor_regen`). **Depuis la vague 5 du bestiaire** (dans `main` depuis le
2026-12-04, B168 — [ADR-129](../_adr/ADR-129-les-mecanismes-du-tier-2.md)), **elle
retombe à 0 au début de sa phase**, comme celle du héros au début de son tour : dans l'écriture même
qui ouvre la phase (`TurnPhaseManager._openEnemyPhase`), avant la fermeture du tour du héros, les marques et la
première vague du Feu — le Feu et le Poison trouvent l'ennemi découvert. Elle le protège donc pendant le tour du
héros qui suit son gain, et seulement lui. **La retombée est muette** (B183) : `_playEnemyPhase` arme
`suppressArmorChangeAnimation` sur chaque `EnemyCard` qui en porte, ni « −N », ni son, ni secousse ; le
voile disparaît à zéro. Cinq ennemis
en gagnent — le Golem d'argile, le Chevalier déchu, la Gargouille animée en pierre, la Liche mineure et
le Golem moine — vérifié le 2026-12-16 (`grep -l '"armor"' assets/data/enemies/*/enemy.json`).

**Le Brise-armure** (B169, B181 — même vague) : `break_armor` N retire `min(N, armure)` à l'armure du
héros par `updateHeroStats`, **et rien d'autre** — ni PV, ni critique, ni Faiblesse, ni Vulnérable, ni
`takeDamage`, donc ni *Ferveur* ni coup de Foudre noté ; sans armure, rien. Sa valeur est celle du
fichier à tout acte. Les ennemis qui frappent ensuite dans la phase trouvent le héros découvert. À
l'écran, la ruée et le son d'attaque, puis le « −N » bleu au bouclier, tiré du diff des stats du héros.
**Ignorer l'armure** — le coup perçant (B169, B197 ; vague 6, livrée sur la branche
`feat/v0.6.6-bestiaire-tier-3`, en attente du test, de la PR, de la fusion et du tag du propriétaire —
[ADR-132](../_adr/ADR-132-le-coup-percant-et-les-ennemis-du-tier-3.md)). Un `damage` vers le héros peut
porter `pierce`, de 1 à 100 % ; `StrikeHeroStrategy` le passe à `RunController.takeDamage`
(`armorPiercePercent`, nul par défaut), qui suit la règle de la rune *Perforant* dans
`EntityStats.takeDamage` : la part ignorée — `pierce` % de l'armure, arrondi au plus proche, jamais plus
que l'armure présente — **ne protège pas et n'est pas consommée** ; seule la part qui protège encaisse.
Chaque coup d'un coup multiple perce. **_Ferveur_ ne reçoit que l'armure réellement consommée** (avant
moins après) : rien à 100. Le Chevalier déchu frappe à 100 : 11 dégâts contre 12 d'armure, 11 PV perdus,
les 12 d'armure gardés.

**La marque** (vague 9 du bestiaire, dans `main` depuis le 2026-12-16, `v0.6.9` —
[ADR-139](../_adr/ADR-139-les-degats-differes-l-elan-et-la-marque.md))
frappe l'armure puis les PV, par la même `EntityStats.takeDamage`. Elle tombe avant que l'armure du héros
ne retombe : se couvrir au dernier tour du compte à rebours l'absorbe. Elle ne passe pas par
`RunController.takeDamage` : *Ferveur* n'en reçoit rien.

> [!NOTE]
> **Son voile est la jauge de l'armure seule, pas des PV** (B15, B16 — vague 1 du bestiaire, sur la
> branche `feat/v0.6.1-interface-des-ennemis`, [ADR-121](../_adr/ADR-121-l-interface-des-ennemis-en-combat.md)).
> Sur la barre de PV, le voile couvre `armure / plein` de la largeur, le plein étant le plus haut
> montant atteint depuis que l'armure est tombée à 0 (`ArmorVeil`, `lib/game/systems/armor_veil.dart`) :
> tout gain devient le nouveau plein, un coup qui entame le laisse, zéro l'efface. 6 d'armure
> couvrent la barre d'un petit ennemi comme 40 celle d'un boss. Le plein est un état d'affichage de
> `EnemyCard`, hors de toute règle et de toute sauvegarde. Le montant s'écrit en cyan à côté des PV, dans la barre, et dans la fiche
> de l'ennemi (« Armure 4 », même à 0).
