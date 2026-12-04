# Rotation de `activeContext.md` — 2026-12-04

Sortie du bloc « 3 dernières livraisons » de `../_memory_bank/activeContext.md` le **2026-12-04**,
poussée par l'entrée de la **vague 5 du bestiaire** (P-05, le tier 2), livrée sur la branche
`feat/v0.6.5-bestiaire-tier-2`. FIFO strict à 3 : la 4ᵉ livraison sort. Ses réserves étaient déjà
sorties le 2026-12-01 (`2026-12-01-activeContext-reserves.md`). Recopiée **telle quelle** — chiffres,
dates et affirmations intouchés ; ses liens `../_adr/` se résolvent depuis ce dossier comme depuis le
sien.

## La livraison sortie

3. **Bestiaire, vague 3 bis — la mise en scène** (2026-11-29 → 2026-11-30, seconde partie de la
   vague 3, sur la même branche `feat/v0.6.3-langage-des-intentions`, base `82844357` ; spec et plans
   `013acc50` → `193ab978`, partie 1 `782c5b79` → `856a221e`, partie 2 `77145f73` → `338fa75d`, note
   de version reprise pour la vague entière `1e4db7ac` — testée et validée par le propriétaire le 30/11
   (46 sur 46), **fusionnée dans `main` le 30/11 par la PR #64 (`6a4e8ee1`), taguée, CI et release
   vertes — close, constatée le 01/12**) — **le
   bestiaire entre en scène.** **Plus de
   fond ni de cadre** (B101) : les ennemis se posent nus sur l'arène des pins (B116) ; du cadre ne
   reste que la marque du tier, `assets/data/tier_marks/`, sans JSON, un tier sans marque refusé au
   chargement. **Un sprite, deux PNG** — la créature et son ombre à part —, les quatre ennemis et les
   trois héros neufs ; **l'entité ancrée au sol**, sa silhouette, sa couronne et son masque lus sur
   l'alpha une fois au chargement ; **un seul peintre de silhouette** (contour cyan ou ambre et halo,
   B107 ; voile de gel ; ordre de B127). **L'arc posé par le moteur** d'après la largeur réelle
   (B104) ; **une seule échelle `s`**, ×1 net en 1080p, arrondie à 10 % près quand elle tient (B105,
   A23). **Au-dessus de la tête** : pastilles, marque, barre et trois statuts, le reste au survol
   (B102, B103) ; le héros, sa barre, sa paire et ses languettes au repos (B118). **Les deux fiches
   agrandissent sur place** (B106, B113). **L'interface sans panneau** (B108) : orbe, sceau, piles,
   barre du haut compacte ; **les signatures en médaillons** autour du héros (B120) ; **la main au
   repos** à moitié sous l'écran, remontée au survol ou au toucher (B109, B117, B119) ; **un seul
   arbitre du survol**. Le tutoriel suit (B123). Deux arrêts à la spec, levés par B118 à B127 ; quatre
   tours de spec, deux plans (deux et trois tours), dix-huit tâches de SDD, deux revues d'ensemble ;
   le plateau vide à l'ouverture trouvé au jeu lancé (S10). **Après les tests du 30/11**, une carte en
   main n'a plus qu'une pose à la fois (`dec0dfac`) et la main au repos passe à ×0,8 (`dde6be09`,
   B128), la note complétée (`4015d9df`). **2165 tests** (2124 à l'ouverture, 2196 après la partie 1,
   59 tests de la vague 2 retirés avec leur code, 2161 à la livraison), `dart analyze` propre
   (**vérifié le 2026-11-30**, sur la branche à `4015d9df`) —
   [ADR-125](../_adr/ADR-125-la-mise-en-scene-le-plateau-sans-fond-ni-cadre.md), qui amende ADR-123,
   ADR-121 et ADR-002, amendé par [ADR-126](../_adr/ADR-126-les-retouches-des-tests-de-la-mise-en-scene.md).
