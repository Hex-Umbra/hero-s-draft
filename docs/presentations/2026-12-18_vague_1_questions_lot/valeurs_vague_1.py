"""Vague 1 des biomes : les chiffres des questions, sur les formules du jeu et du cadrage.
Usage : python calc.py <racine du depot>"""
import glob, json, math, os, sys
root = sys.argv[1]
R = json.load(open(os.path.join(root, 'assets/data/encounters.json'), encoding='utf-8'))
E = []
for p in glob.glob(os.path.join(root, 'assets/data/enemies/*/enemy.json')):
    e = json.load(open(p, encoding='utf-8'))
    e['id'] = os.path.basename(os.path.dirname(p))
    if not e.get('summonedOnly'):
        E.append(e)
ORD = [e for e in E if not e.get('boss')]
BOSS = [e for e in E if e.get('boss')]
OPEN = R['tiers']['openingActs']
rnd = lambda x: math.floor(x + 0.5)  # arrondi de Dart, pour un nombre positif


def m_old(a):
    m = R['coefficient']['start']
    for x in range(2, a + 1):
        m += R['coefficient']['slope'] * R['coefficient']['slopeFactor'] ** sum(o <= x for o in OPEN)
    return m


def w_old(t, a):
    if t > 5: return 0
    op = 1 if t == 1 else OPEN[t - 2]
    fade = 1 if t == 1 else min(1, max(0, (a - op + 1) / 2))
    return fade * max(.25, .9 ** max(0, a - op - 8))


loop = lambda a: (a + 4) // 5
lvl = lambda a: [1, 2, 2, 3, 3][(a - 1) % 5] + loop(a) - 1
LINE = {1: {-1: .75, 0: .25}, 2: {-1: .5, 0: .35, 1: .15}, 3: {-1: .4, 0: .4, 1: .2}}


def tiers(a, elite=False, shift_first=False):
    """tier voulu (non borne en haut) -> part ; shift_first : le +1 de l'elite avant le repli au tier 1"""
    out = {}
    for d, p in LINE[min(3, loop(a))].items():
        t = lvl(a) + d
        t = max(1, t + 1) if (elite and shift_first) else max(1, t) + (1 if elite else 0)
        out[t] = out.get(t, 0) + p
    return out


M = lambda a, t: (lvl(a) + t + a) / 3
pc = lambda d: ' '.join(f'T{k}:{v*100:.0f}%' for k, v in sorted(d.items()))
mean = lambda l: sum(l) / len(l)


def cands(target, floor):
    """tirables au tier `target` : tier effectif = max(naturel, plancher) ; au-dessus de l'echelle,
    les ennemis du tier naturel le plus haut (M17)"""
    got = [e for e in ORD if max(e['tier'], floor) == target]
    return got or [e for e in ORD if e['tier'] == 5]


print('== moyennes par tier (PV, frappe)')
B = {}
for t in range(1, 6):
    l = [e for e in ORD if e['tier'] == t]
    B[t] = (mean([e['maxHp'] for e in l]), mean([e['baseDamage'] for e in l]))
    print(t, len(l), f'PV {B[t][0]:.1f}  frappe {B[t][1]:.1f}')
print('rapports tier/tier precedent', [(round(B[t][0] / B[t-1][0], 2), round(B[t][1] / B[t-1][1], 2)) for t in range(2, 6)])

print('\n== acte, niveau, tiers, M brut par tier, M arrondi, m actuel')
for a in range(1, 31):
    T = tiers(a)
    print(a, 'n', lvl(a), pc(T), '|', ' '.join(f'{M(a,t):.2f}->{rnd(M(a,t))}' for t in sorted(T)), '| m', round(m_old(a), 2))

print('\n== creatures possibles : plancher par boucle (M15) / plancher par acte / tier 1 present ?')
for a in range(1, 31):
    T = tiers(a)
    fl = max(1, loop(a) - 1)
    fa = max(1, lvl(a) - 1)
    f = lambda fl: {e['id'] for t in T for e in cands(t, fl)}
    s, u = f(fl), f(fa)
    t1 = lambda S: sum(1 for e in ORD if e['tier'] == 1 and e['id'] in S)
    share = lambda fl: sum(p * mean([e['tier'] == 1 for e in cands(t, fl)]) for t, p in T.items())
    print(f'{a:2d} boucle {len(s):2d} (T1 {t1(s)}, {share(fl)*100:.0f}% des tirages) | acte {len(u):2d} (T1 {t1(u)}, {share(fa)*100:.0f}%)')

print('\n== ce qu un tier de plus ajoute a M : arrondi / brut')
for a in (6, 9, 11, 12, 14, 16, 21):
    print(a, [(t, rnd(M(a, t)), rnd(M(a, t + 1)), f'{M(a,t+1)/M(a,t):.3f}') for t in range(1, 6)])

print('\n== un combat ordinaire moyen : PV et frappe moyens par ennemi, aujourd hui / arrondi / brut')
for a in (1, 2, 3, 4, 5, 6, 8, 10, 11, 13, 15, 16, 20, 25):
    wo = {t: w_old(t, a) for t in range(1, 6)}; s = sum(wo.values())
    old = [sum(wo[t] / s * B[t][i] for t in wo) * m_old(a) for i in (0, 1)]
    T = tiers(a)
    new = [sum(p * B[min(5, t)][i] * rnd(M(a, t)) for t, p in T.items()) for i in (0, 1)]
    raw = [sum(p * B[min(5, t)][i] * M(a, t) for t, p in T.items()) for i in (0, 1)]
    print(f'{a:2d} auj {old[0]:.0f}/{old[1]:.1f}  arrondi {new[0]:.0f}/{new[1]:.1f} (x{new[0]/old[0]:.2f}/{new[1]/old[1]:.2f})  brut {raw[0]:.0f}/{raw[1]:.1f} (x{raw[0]/old[0]:.2f}/{raw[1]/old[1]:.2f})  places {1+(a-1)//3}-{1+(a-1)//2}')

print('\n== elite acte 1 a 6 : repli puis +1 / +1 puis repli')
for a in range(1, 7):
    print(a, pc(tiers(a, True)), '|', pc(tiers(a, True, True)))

print('\n== boss (PV de base', mean([b['maxHp'] for b in BOSS]), ', frappe', mean([b['baseDamage'] for b in BOSS]), ') face au champion d elite moyen')
hp, dm = mean([b['maxHp'] for b in BOSS]), mean([b['baseDamage'] for b in BOSS])
for a in (1, 2, 3, 4, 5, 6, 8, 10, 11, 15, 20, 25):
    m = m_old(a)
    L = (lvl(a) + a) / 2
    T = tiers(a, True)
    champ = [sum(p * B[min(5, t)][i] * M(a, t) * 2.25 * (1 if i == 0 else .8) for t, p in T.items()) for i in (0, 1)]
    wo = {t: w_old(t, a + 3) for t in range(1, 6)}; s = sum(wo.values())
    chold = [sum(wo[t] / s * B[t][i] for t in wo) * m * 2.25 * (1 if i == 0 else .8) for i in (0, 1)]
    print(f'{a:2d} garde m: {hp*m**2:.0f}/{dm*m**.5:.1f} | (n+a)/2={L:.1f} PV^1 {hp*L:.0f} PV^1.25 {hp*L**1.25:.0f} PV^1.5 {hp*L**1.5:.0f} PV^2 {hp*L**2:.0f} frappe^.5 {dm*L**.5:.1f} | champion auj {chold[0]:.0f}/{chold[1]:.1f} demain {champ[0]:.0f}/{champ[1]:.1f}')

print('\n== la hausse propre de la promotion : facteur par tier gravi')
FH = (B[5][0] / B[1][0]) ** .25
FA = (B[5][1] / B[1][1]) ** .25
print(f'moyenne geometrique mesuree du tier 1 au tier 5 : PV x{FH:.2f}, frappe x{FA:.2f} ; retenu 1.3 et 1.45')
PH, PA = 1.3, 1.45


def fight(a, floor, rounded, factor, elite=False):
    """PV et frappe moyens d'un ennemi tire a l'acte a ; None si aucun"""
    T = tiers(a, elite)
    out = [0, 0]
    for t, p in T.items():
        l = cands(t, floor)
        for e in l:
            up = max(0, t - e['tier'])
            m = M(a, t)
            m = rnd(m) if rounded else m
            out[0] += p / len(l) * e['maxHp'] * m * (PH ** up if factor else 1)
            out[1] += p / len(l) * e['baseDamage'] * m * (PA ** up if factor else 1)
    return out


print('\n== ennemi moyen PV/frappe : auj | cadrage tel quel | plancher par acte, brut | + hausse propre')
for a in range(1, 31):
    wo = {t: w_old(t, a) for t in range(1, 6)}; s = sum(wo.values())
    old = [sum(wo[t] / s * B[t][i] for t in wo) * m_old(a) for i in (0, 1)]
    fl, fa = max(1, loop(a) - 1), max(1, lvl(a) - 1)
    r = [old, fight(a, fl, True, False), fight(a, fa, False, False), fight(a, fa, False, True)]
    print(f'{a:2d} ' + ' | '.join(f'{x[0]:5.0f}/{x[1]:5.1f}' for x in r))

print('\n== un Gobelin et un Rat promus, a cote de la moyenne du tier ou ils sortent (PV/frappe)')
by = {e['id']: e for e in ORD}
for a in (4, 9, 11, 14, 19):
    fa = lvl(a) - 1
    t = min(5, fa)
    for i in ('gobelin', 'rat'):
        e = by[i]; up = fa - 1; m = M(a, fa)
        print(a, i, f'tier {fa}: M seul {e["maxHp"]*m:.0f}/{e["baseDamage"]*m:.0f}',
              f'avec hausse {e["maxHp"]*m*PH**up:.0f}/{e["baseDamage"]*m*PA**up:.0f}',
              f'| moyenne tier {B[t][0]*m:.0f}/{B[t][1]*m:.0f}')
print('\n== elite acte 1, champion seul : tier 2 (M 1.33) et tier 1 (M 1)')
for t, m in ((2, 4 / 3), (1, 1)):
    print(t, [(e['id'], round(e['maxHp'] * m * 2.25), round(e['baseDamage'] * m * 2.25 * .8)) for e in ORD if e['tier'] == t])

if len(sys.argv) > 2:  # second argument : le fichier de donnees de la page
    acts = list(range(1, 26))
    ids = lambda a, fl: len({e['id'] for t in tiers(a) for e in cands(t, fl)})
    today, asis, reco, champ = [], [], [], []
    for a in acts:
        wo = {t: w_old(t, a) for t in range(1, 6)}; s = sum(wo.values())
        today.append([sum(wo[t] / s * B[t][i] for t in wo) * m_old(a) for i in (0, 1)])
        asis.append(fight(a, max(1, loop(a) - 1), True, False))
        reco.append(fight(a, max(1, lvl(a) - 1), False, True))
        c = fight(a, max(1, lvl(a) - 1), False, True, elite=True)
        champ.append([c[0] * 2.25, c[1] * 2.25 * .8])
    L = [(lvl(a) + a) / 2 for a in acts]
    r1 = lambda l: [[round(x[0], 1), round(x[1], 1)] for x in l]
    json.dump({
        'acts': acts,
        'poolLoop': [ids(a, max(1, loop(a) - 1)) for a in acts],
        'poolAct': [ids(a, max(1, lvl(a) - 1)) for a in acts],
        'today': r1(today), 'asis': r1(asis), 'reco': r1(reco), 'champ': r1(champ),
        'bossOld': [[round(hp * m_old(a) ** 2), round(dm * m_old(a) ** .5, 1)] for a in acts],
        'bossNew': [[round(hp * l ** 1.5), round(dm * l ** .5, 1)] for a, l in zip(acts, L)],
        'bossSq': [[round(hp * l ** 2), round(dm * l ** .5, 1)] for a, l in zip(acts, L)],
    }, open(sys.argv[2], 'w'))
