# Archive — `activeContext.md`, réserves sorties le 2026-11-30

Sortie de `../_memory_bank/activeContext.md` par la passe `memory-bank-sync` du 2026-11-30 (après les
tests de la vague 3 bis du bestiaire), pour tenir le plafond de 240 lignes. Texte conservé tel quel.

- **Ce que la vague 8 laisse ouvert**, consigné à la spec §2 et dans ADR-118 : **une Faiblesse de N
  tours réduit N − 1 attaques ennemies** — le porteur décompte avant d'agir ; moteur gardé (A19), les
  durées des cartes de Sanctifié allongées d'un tour, le décalage antérieur (*Sentence*) à la file ;
  l'ennemi affiche Vulnérable et Faiblesse au-delà du plafond du barème (Vulnérable 8 sous quatre
  marques, que lit *Exploitation*) ; la face en main d'une carte à source de cible montre sa base ;
  l'accord des noms anglais de `statusName` n'a pas de test (S4) ; **aucune relique n'écoute
  `onDamagingCardPlayed`**. **Aux tests manuels** : *Exécution* face aux boss (M10) et le Vulnérable
  qui s'accumule (M7), à juger — la calibration est P-16 ; **Carnage à l'acte 1**, où chaque combat
  n'a qu'un ennemi (M9). **Dues à P-44, hors du programme** : les épines de Rempart, la carte
  `retain` de Voile, *Forge de guerre* de Carnage — portées sur la ligne de P-44 de `docs/ROADMAP.md`.
