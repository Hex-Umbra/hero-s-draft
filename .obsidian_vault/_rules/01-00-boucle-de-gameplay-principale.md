## 1. Boucle de Gameplay Principale (Core Loop)

La progression dans **Hero's Draft** est structurée autour d'une boucle classique de roguelike deckbuilder enrichie d'une mécanique de draft tactique de héros et de cartes.

> [!IMPORTANT]
> **Persistance de Run (Autosave, v3.2.0)** : Depuis l'introduction du `SaveService`, l'écran d'accueil (`HomeScreen`) propose un bouton **« Continuer »** (visible uniquement si une sauvegarde valide existe) qui court-circuite entièrement la Sélection du Héros — la classe, le passif et le deck de départ, sur un seul écran depuis la vague 4 bis du bestiaire ([ADR-128](../_adr/ADR-128-l-ecran-de-selection-du-heros.md)) — pour reprendre directement sur la `MapScreen`, avec le deck — runes comprises —, l'or et les reliques exacts du dernier checkpoint résolu. Voir §3.13 pour les règles métier détaillées de ce mécanisme.

```
[Écran d'Accueil (HomeScreen)]
       │
       ├─► [Continuer] (si sauvegarde existante) ──────────────────────┐
       │                                                                │
       ▼                                                                │
[Sélection du Héros (HeroSelectionScreen)] — un seul écran : la classe, un passif parmi ceux qui ont un lot, le deck │
  Paladin (100 PV, 3 Mana, Maîtrise 1 — Puissance sur tout)
  Berserker (80 PV, 3 Mana, Critique 10 — Puissance sur les Attaques, armure convertie en Puissance)
  Mage (60 PV, 3 Mana — Puissance sur les Compétences et les altérations)
  Deck de départ, composé à côté : 5 cartes choisies — 2 du lot du passif coché, 3 neutres (ADR-112) ; la classe apporte ses deux signatures, hors du deck (ADR-109) ;
  changer de passif ou de classe retire l'ancien lot, garde les neutres (B152, B155) ; la run naît à « Entrer dans l'Umbra » (ADR-128)
       │                                                                │
       ▼                                                                ▼
[Carte Stratégique (MapScreen)] ◄──────────────────────────────────────┘ ◄─── Graphe Acyclique Dirigé (10 étages)
  │   ▲ (Si pendingDrafts > 0 ou une évolution attend : rideau bloquant → DraftScreen, puis SignatureEvolutionScreen)
  │   │
  ├─► [Écrans Spécifiques] : Boutique (ShopScreen), Feu de Camp (CampfireScreen), Événement (EventScreen)
  │
  └─► [Combat (GameScreen)]
        │
        ▼
      [Récompenses de combat] (XP et or ; une carte trouvée en combat normal, une ou deux en élite — avec sa relique —,
                               commune, ajoutée au deck sans choix ; le boss garde la récompense de son type :
                               des clones, le triple d'XP et d'or avec une rune montée d'un niveau, ou une relique)
        │
        ▼
      [Évaluation Auto-Merge (3→1)] (Fusion 3× identiques → 1× de rareté supérieure)
        │
        ▼
      [Retour à la Carte (MapScreen)] (Si montée de niveau : pendingDrafts > 0)
        │
        ▼ (le boss du cinquième acte vaincu, sa récompense prise)
      [Portail (PortalScreen)] ─► « Continuer » : une boucle de plus, plus dure
        │
        ▼ « Entrer dans le Vide »
      [La finale] ─► le boss final vaincu : la run est GAGNÉE ─► [Scores (ScoresScreen) : le livre, le prix, la suite] ─► Accueil
```

**Une run finit de deux façons** : la mort, ou la victoire sur le boss final —
[`_rules/02-1`](02-1-generation-procedurale-de-carte.md), [ADR-154](../_adr/ADR-154-la-forme-de-la-run-et-sa-fin.md).

La carte trouvée après chaque combat, et le prix d'un niveau par acte, sont du lot E3 de P-43 —
vague 3, fusionnée dans `main` le 2026-10-04 : règles en [`_rules/06-00`](06-00-economie-de-jeu.md)
§6.4 et §6.5, décision en [ADR-107](../_adr/ADR-107-trouvaille-et-progression.md).

Le lot de cartes par passif, le draft à deux quotas et les évolutions de signature sont de la
tranche 1 de P-42 — vague 5, fusionnée dans `main` le 2026-11-09 ; la tranche 2 rouvre trois passifs (vague 6, fusionnée
dans `main` le 2026-11-15) : règles en [`_rules/02-3`](02-3-catalogue-de-cartes.md)
et [`_rules/02-8`](02-8-evolutions-de-signature.md).
