### 2.5.5. Les Mécanismes des Boss des Enfers

*Vague 4 du chantier des biomes —
[ADR-149](../_adr/ADR-149-les-tetes-la-loi-et-les-contrats-les-boss-des-enfers-en-donnee.md),
[ADR-150](../_adr/ADR-150-aider-tous-les-autres.md) ; M75 à M83 et M85 à M88 au
[cadrage](../../docs/possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md) §3, F1 à F22 au
[fichier de lot](../../docs/chantiers/chantier_biomes/spec/vague_4_enfers_lourd_spec.md).* Chacun est une
donnée. Qui les porte, et à quelles valeurs : la table de [`_rules/02-5`](02-5-bestiaire.md).

#### Les têtes — le Cerbère

`parts` : `members`, au moins deux `summonedOnly` ; `rage` ; un cri. Le porteur n'écrit ni PV, ni attaque,
ni intentions, ni phases, ni traits, ni `collapse` : le chargement les refuse.

- **À l'ouverture, ses membres prennent sa place**, à son échelle. Ils agissent dans l'ordre du fichier.
  Chacun a ses PV, ses statuts, son intention, et **gèle à 6**, le seuil d'un boss.
- **Un membre à 0 PV est perdu.** Ce n'est pas une mort : ni *Frénésie*, ni relique, ni récompense. Les
  dégâts en trop sont perdus. Le porteur est vaincu, une fois, avec le dernier.
- **La rage** : chaque perte donne +2 Puissance à chaque membre qui reste, à tout acte, aussitôt, même par le
  Feu ou le Poison. Deux pertes d'un coup s'ajoutent.

#### Aider tous les autres — `allies`

- La cible `allies` : **tous les autres ennemis vivants**, pour de l'Armure ou de la Puissance. Son lanceur
  n'est pas un soutien ; un soutien la reçoit.
- `skipUnless: has_others` : seul, l'intention est sautée.
- **Annoncée, puis plus personne à aider** : si les ennemis n'ont pas encore agi, elle est **remplacée
  aussitôt** par la suivante de son cycle, l'exception à B171. Pendant leurs actions, elle ne fait rien.

#### La loi — le Juge des damnés

| Clé | Règle |
|:---|:---|
| `forbids` (intention) | `attack` ou `skill` : le type interdit tant qu'elle est annoncée, même gelée ou annulée. Une signature suit son type ; un Pouvoir n'est jamais interdit |
| `perFault` (champ d'un `damage`) | Ce que chaque faute ajoute au coup : un nombre, ou un par phase. Lu à chaque instant, au prix de la phase **actuelle** ; grandit avec l'attaque |
| `innocent` (intention à `perFault`) | Le statut que le porteur prend si le coup part sans faute |

- **Rien n'est empêché** : la carte interdite fait son effet, puis compte **une** faute, même gratuite, même
  répétée. La loi se lit avant la carte.
- **Le coup part, les fautes s'effacent.** Gelé ou annulé, il les garde.
- **« Innocent ! »** : Vulnérable 2, écrit 3 tours pour en couvrir deux entiers du héros. Une nouvelle
  innocence remplace la précédente.

#### Les Contrats — le Marchand d'âmes

Le trait `contracts` : la dette, le cri, et la liste, tendue **toujours dans le même ordre**. Une intention
`offers` tend le suivant au début du tour du héros, en plus des cartes piochées.

| Contrat | Signé par le héros | Refusé : le Marchand le signe |
|:---|:---|:---|
| de force | +5 Puissance | +2 Puissance |
| de mana | +1 mana, aussitôt puis à chaque tour | son Coup de plume frappe une fois de plus |
| de sang | soigne 15 % des PV max | se soigne |

- **Signer est gratuit et n'est pas jouer une carte** : aucune relique, aucun passif, aucun compte, aucune
  faute.
- **Refuser, c'est finir le tour sans signer.** Le Marchand signe quand son intention se résout, annulée
  comprise. Gelé, personne ne signe, et le suivant viendra.
- **La dette** : chaque Contrat signé par le héros lui prend des PV à la fin de chaque tour ennemi, dès celui
  de la signature, **après le Feu et le Poison, à travers l'Armure**. Elle peut tuer ; elle ne nourrit ni
  *Ferveur* ni relique.
- **Tout finit avec le Marchand** : Puissance, mana et dette. Le mana et le soin déjà reçus restent.

> [!NOTE]
> **Toutes les valeurs sont de départ** : calculées, pas encore jouées par une personne. À l'acte 4 : la
> Mordeuse a 157 PV et frappe à 7 puis 15, les deux autres têtes 65 PV et 7, la Veille donne 20 d'Armure ; le
> Juge a 262 PV, 11 au Maillet, 9 et 4 par faute à la Sentence, 7 sous 50 % ; le Marchand a 354 PV, frappe à 9
> puis 15, et chaque Contrat coûte 7 PV par tour.
