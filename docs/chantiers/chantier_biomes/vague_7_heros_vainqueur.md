# Vague 7 — `0.7.7` — le héros vainqueur

> Fiche de vague du [chantier des biomes](README.md). Les décisions M et les choix A sont ceux du [cadrage](../../possible_upgrades/18-12-2026_cadrage_biomes_et_finale_Opus5.md), §3 et §4. Écrite le 27/12/2026, quand le propriétaire a séparé cette vague de la [finale](vague_6_finale.md) (M133).

**Poids** : à fixer au triage.

## Ce qu'elle livre

- **La succession du boss final** (M112, A14) : le héros qui gagne une run devient le boss final des suivantes. Seule une victoire change le boss ; il est fixé au début de la run et ne garde que la classe du vainqueur.
- **Son combat** (M166) : celui du Premier Héros, mais il ne joue que sa propre signature, au cycle 6, 5 et 15.
- **Son nom et sa tête** (M167, M168) : Paladin oublié, Mage oubliée, Berserker oublié ; son portrait terni, tenu par les fils ([page](../../presentations/2026-12-28_tete_du_heros_vainqueur/index.html)).
- **Sa scène** (M126, M130, M170) : à genoux il parle, les fils l'arrachent du sol et le cambrent, puis il prend la même forme divine que le Premier Héros, avec le même sprite. **Le Berserker refuse d'être soulevé** : les fils se branchent sur lui à genoux, il se relève seul en s'appuyant sur sa grande hache, puis il se transforme.
- **Ses dialogues** (M126, M169), ci-dessous.
- **La fin de l'écran des scores** qui l'annonce (M123) : « le prix » et « la suite ».

## Prérequis — avant l'ouverture

1. ✅ **La vague 6 livrée**, close le 28/12.
2. **Deux sprites par classe** (M130, M170) : à genoux, puis cambré en l'air, les yeux blancs, ou debout pour le Berserker ; soit six sprites. ✅ Le Paladin et la Mage, livrés le 29/12 avec leurs objets tombés. **Le Berserker, arrêté par le propriétaire le 30/12** : le modèle rate trop les haches et les petits détails ; le sprite à genoux est fini mais non validé, celui debout n'existe pas ([brief](../../../art_src/sprites/heros/berserker/oublie/berserker_oublie_brief.md)).
3. ✅ **Les questions du cadrage**, répondues par le propriétaire le 28/12 (M166 à M170).

## Ses dialogues

En français, validés par le propriétaire. L'anglais s'écrit au fichier de lot.

| Situation | Ses mots |
|:---|:---|
| **Premier combat** (M126) | « Tu m'as laissé ici… Nous avons gagné, mais moi, j'ai dû survivre à sa place. Et maintenant, tu reviens pour sacrifier un nouveau héros. Je refuse ! Ma tombe ne sera pas ici ! Je me libérerai par moi-même ! » |
| **Premier retour**, après une défaite contre lui | « J'ai pris ta vie. Et te revoilà. » · « Je croyais que ta mort me libérerait. » · « Rien n'a changé. Il te ramène, et il me garde. » · « Alors on recommence. » |
| **Les retours suivants** | « Combien de fois, maintenant ? » · « Moi, je ne compte plus. Lui, si. » · « Frappe plus fort, cette fois. » |
| **Après un abandon** | « Partir… Ça, tu sais faire. » · « Tu m'avais déjà laissé derrière toi. » · « Cette fois, tu restes avec moi. » |
| **Vaincu, à genoux** | « Les fils… Ils me lâchent. » · « C'est fini. Pour moi. » · « Regarde-les. Ils te cherchent déjà. » · « Cette fois… ne m'oubl… » |

La Mage oubliée dit « laissée » au premier combat et après un abandon.

## Ce que son fichier de lot doit fixer

- **Une classe de boss, distincte de celle du joueur** : `byHeroClass` suit aujourd'hui la classe du héros joué ; ici, l'allure, le nom, les mots et les attaques suivent la classe du **vainqueur**.
- **La scène de la Mage est « spell »**, celle du Projectile Magique ; les deux autres frappent avec « attack ».
- **L'accord des textes communs** : « Le {boss} est libre » (`scoresFreed`) et « Il t'attendra… » ne vont pas à la Mage.
- **Le poids des scènes** : la transformation se rend une fois par classe ; le build web fait déjà 82,4 Mo.

## Pièges

- **Qui a gagné avant cette vague ?** La `0.7.6` retient déjà la classe du dernier vainqueur (`FinalBossMemory.lastVictor`, M151) : la succession part de là, pas de zéro.
- **La mémoire d'aujourd'hui compte pour tous les boss à la fois** : après une victoire, elle choisit « Le secret ». Elle doit repartir à neuf pour chaque vainqueur (M169).
- **La victoire et le nouveau boss s'enregistrent à la mort du boss** (A18), avant l'animation, hors de la sauvegarde de la run.
- **Le boss est fixé au début de la run** (A14), et **une run de debug ne le change pas**.

## Ne pas absorber

L'historique des runs ([vague 8](vague_8_historique.md)), un corps de combat par classe (écarté par M130), la méta-progression (P-13).

## Pour `memory-bank-sync`

La fiche des boss et celle de la sauvegarde ; **la ligne P-10 de la ROADMAP se clôt ici**.

## Ce que le joueur voit

Il a gagné avec un héros. À la finale suivante, c'est ce héros qui l'attend, à genoux, et qui lui reproche de l'avoir laissé là.
