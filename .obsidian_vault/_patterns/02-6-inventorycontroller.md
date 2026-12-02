### 2.6. `InventoryController` (`inventoryProvider`)

**Provider** : `NotifierProvider<InventoryController, InventoryState>`

**État** : `gold`, `relics` (List\<RelicData\>), `bonusShopCards`.

**Responsabilités** : `gainGold()`, `spendGold()` (validation : refuse tout si l'or manque), `loseGold(n)` (vague 4 du bestiaire, sur la branche `feat/v0.6.4-bestiaire-tier-1` — [ADR-127](../_adr/ADR-127-les-mecanismes-du-tier-1.md) : retire au plus l'or possédé et rend ce qu'il a retiré, pour le larcin d'un ennemi, que lit `StealGoldStrategy` par `EnemyCast.inventory`), `addRelic()` (si trigger `startOfRun` → application immédiate via runProvider), `buyShopExpansion()`, `reset(initialGold: 50)`.
