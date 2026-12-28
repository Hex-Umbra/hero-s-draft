"""Simulation du combat final (vague 6). Usage : python finale.py <racine> ; sort des tableaux."""
import json,glob,random,sys,math,statistics as S
ROOT=sys.argv[1]
E={}
for f in glob.glob(ROOT+'/assets/data/enemies/*/enemy.json'):
    d=json.load(open(f,encoding='utf8')); E[d.get('id') or f.replace('\\','/').split('/')[-2]]=d
ORD=[d for d in E.values() if not d.get('boss') and d.get('locations') and not d.get('summonedOnly')]
TIER={t:[d for d in ORD if d['tier']==t] for t in range(1,6)}
SIG=[('Chatiment',6,4),('Projectile',5,0),('Frappe',15,0)]
r1=lambda x:max(1,int(x+.5))

class Add:
    def __init__(s,d,t,m,k,c,parent=None):
        s.d=d;s.m=m;s.k=k;s.c=c;s.t=t;s.max=s.hp=r1(d['maxHp']*m*c['hp']);s.arm=0;s.i=0;s.might=0;s.parent=parent
        s.dodge=next((x['chance'] for x in d.get('traits',[]) if x['type']=='dodge'),0)
        if isinstance(s.dodge,dict): s.dodge=s.dodge.get('normal',0)
    def intents(s):
        pct=100*s.hp/s.max; L=s.d['intents']
        for p in s.d.get('phases',[]):
            if pct<=p.get('below',0) and p.get('intents'): L=p['intents']
        return L
    def pick(s,board):
        L=s.intents()
        for _ in range(len(L)+1):
            it=L[s.i%len(L)]; w=it.get('when') or it.get('skipUnless'); ok=True
            if w=='can_summon':
                e=it['effects'][0]; ok=sum(1 for a in board if a.parent is s)<e['max'] and len(board)<5 and s.parent is None
            elif w in('has_target','has_others'): ok=len(board)>1
            if ok: return it
            s.i+=1
        return it
def boss_m(act,lvl): return (lvl+act)/2

def fight(c,p,rng,loop=1):
    act=5*loop+1;lvl=4+loop;m=boss_m(act,lvl);kact=sum(act>=a for a in(6,11,16,21))
    B=bmax=r1(c['bossHp']*m**1.5);barm=0;batk=math.sqrt(m)*c['bossAtk']
    hp=p['start'];mx=p['max'];used=set();adds=[];nxt=0
    st={'weak':0,'vuln':0,'freeze':0,'shock':0,'burn':0};pois=[];marks=[]
    last=None;stun=1;rec=0;sg=0;half=False;L=dict(boss_raw=0,add_raw=0,bossacts=0,encore=0)
    def call(t):
        mt=(lvl+t+act)/3;k=max(0,kact-(t-1))
        pool=[d for d in TIER[t] if d['id'] not in used];a=rng.choice(pool);used.add(a['id'])
        while 1:
            b=rng.choice([d for d in pool if d is not a])
            if len(set(a['locations'])|set(b['locations']))>1: break
        used.add(b['id'])
        for d in(a,b): adds.append(Add(d,t,mt,k,c))
    call(1);ths=[.8,.6,.4,.2];ti=0
    for turn in range(1,61):
        # --- annonce
        plan=[(a,a.pick(adds)) for a in adds]
        inc=0
        for a,it in plan:
            for e in it['effects']:
                if e['type']=='damage': inc+=r1(e['value']*a.m*c['atk']+a.might)*e.get('hits',1)
        bossturn=stun==0
        if bossturn:
            v=r1(SIG[sg%3][1]*batk);inc+=v*(2 if rec%2==1 else 1)
        # --- tour du heros
        d=p['dmg']*math.exp(rng.gauss(-p['sig']**2/2,p['sig']))
        blk=p['blk']*math.exp(rng.gauss(-.08,.4))
        tr=0;need=inc-blk-p['tol']*mx
        if need>0:
            tr=min(p['trade'],need/(.4*d+1e-9));blk+=tr*d*.4;d*=1-tr
        if st['weak']>0: d*=.75
        if half: d*=.5;half=False
        if len(adds)>1: d*=p['aoe']
        cards=[d/4]*4;summoned=False
        for x in cards:
            while x>0.5:
                if adds:
                    a=min(adds,key=lambda a:(a.d['intents'][0].get('when')!='can_summon',a.hp))
                    if rng.random()*100<a.dodge: break
                    y=min(x,a.arm);a.arm-=y;x-=y;y=min(x,a.hp);a.hp-=y;x=0 if a.hp>0 else x-y if len(adds)>1 and p['aoe']>1 else 0
                    if a.hp<=0.01: adds.remove(a)
                else:
                    y=min(x,barm);barm-=y;x-=y
                    fl=bmax*ths[ti] if ti<4 else 0
                    B-=x;x=0
                    if B<=fl+1e-6:
                        B=fl
                        if ti<4: call(ti+2);ti+=1;stun=1;summoned=True
                        else: return dict(win=1,turns=turn,hp=hp,mx=mx,**L)
        # --- phase ennemie
        hit=0;dot=0
        def strike(v,pierce=0):
            nonlocal blk,hit
            v=v*(1+(.25 if st['vuln']>0 else 0))+st['shock']*(2 if st['shock']>=3 else 1)
            pr=v*pierce/100;v-=pr;y=min(v,blk);blk-=y;hit+=v-y+pr
            return v-y+pr
        for a in adds: a.arm=0
        barm=0
        for a in list(adds):
            it=a.pick(adds);a.i+=1
            for e in it['effects']:
                t=e['type'];v=e.get('value') or 0
                if t=='damage':
                    for _ in range(e.get('hits',1)):
                        q=r1(v*a.m*c['atk']+a.might);L['add_raw']+=q;strike(q,e.get('pierce',0))
                elif t=='armor':
                    q=r1(v*a.m*c['hp'])
                    for b in(adds if e.get('target')=='allies' else [a]): b.arm+=q
                elif t=='heal':
                    b=a if e.get('target')=='self' else min(adds,key=lambda b:b.hp/b.max);b.hp=min(b.max,b.hp+r1(v*a.m*c['hp']))
                elif t=='lifesteal': a.hp=min(a.max,a.hp+r1(4*a.m*c['atk']*.5))
                elif t=='break_armor': blk=max(0,blk-r1(v*a.m*c['hp']))
                elif t=='summon':
                    if len(adds)<5: adds.append(Add(E[e['enemyId']],a.t,a.m,a.k,c,a))
                elif t=='apply_status':
                    s=e['statusId']
                    if s=='poison': pois.append([r1(v*math.sqrt(a.m)),e.get('duration',3)])
                    elif s=='burn': st['burn']+=r1(v*math.sqrt(a.m))
                    elif s=='freeze': st['freeze']+=v+a.k
                    elif s=='shock': st['shock']+=v+a.k
                    elif s=='mark': marks.append([r1(v*a.m*c['atk']),e.get('duration',2)])
                    elif s=='weakness': st['weak']=max(st['weak'],e.get('duration',1)+a.k+1)
                    elif s=='vulnerable': st['vuln']=max(st['vuln'],e.get('duration',1)+a.k+1)
                    elif s=='might':
                        if e.get('target')=='self': a.might+=v+a.k
                        else:
                            for b in adds:
                                if b is not a: b.might+=r1(v*a.m*c['atk']);break
        if stun: 
            stun=0;rec=0
            if not summoned: pass
        else:
            n,v,ar=SIG[sg%3];sg+=1;q=r1(v*batk);strike(q);L['boss_raw']+=q;L['bossacts']+=1;last=q
            if ar and c['bossArm']: barm+=r1(ar*m**1.5*c['bossArm'])
            if rec%2==1: strike(q);L['boss_raw']+=q;L['encore']+=1
            rec+=1
        for z in pois: dot+=z[0];z[1]-=1
        pois=[z for z in pois if z[1]>0]
        if st['burn']: b=st['burn'];dot+=(b//3)*12+(b%3)*2;st['burn']=0
        for z in marks: z[1]-=1;dot+=z[0] if z[1]<=0 else 0
        marks=[z for z in marks if z[1]>0]
        y=min(blk,dot);dot-=y
        if st['freeze']>=5: half=True;st['freeze']=0
        for s in('freeze','shock','weak','vuln'): st[s]=0 if s=='shock' and st[s]>=3 else max(0,st[s]-1)
        hp-=hit+dot
        if hp<=0: return dict(win=0,turns=turn,hp=0,mx=mx,**L)
        hp=min(mx,hp+p['heal'])
    return dict(win=0,turns=60,hp=hp,mx=mx,**L)

P={'faible':dict(dmg=60,blk=22,heal=3,aoe=1.2),'moyen':dict(dmg=100,blk=28,heal=4,aoe=1.3),'fort':dict(dmg=160,blk=34,heal=5,aoe=1.4)}
for q in P.values(): q.update(sig=.45,trade=.5,tol=.06,max=130,start=120)
P['berserker']=dict(dmg=160,blk=6,heal=14,aoe=1.3,sig=.45,trade=.3,tol=.1,max=108,start=100)
BASE=dict(bossHp=50,bossAtk=1,bossArm=1,hp=.4,atk=1)
def run(c,p,n=1500,loop=1,seed=1):
    rng=random.Random(seed);R=[fight(c,p,rng,loop) for _ in range(n)];W=[r for r in R if r['win']]
    q=lambda f:S.mean(f(r) for r in R)
    T=sorted(r['turns'] for r in W) or [0]
    return dict(win=len(W)/n,T=S.median(T),t10=T[len(T)//10],t90=T[len(T)*9//10],left=S.mean(r['hp']/r['mx'] for r in W) if W else 0,boss=q(lambda r:r['boss_raw']/r['turns']),adds=q(lambda r:r['add_raw']/r['turns']),acts=q(lambda r:r['bossacts']))
def show(lab,c,loop=1,prof=P):
    for k,p in prof.items():
        r=run(c,p,loop=loop);print(f"{lab:34s} {k:9s} vic {r['win']*100:4.0f} %  tours {r['T']:4.0f} [{r['t10']}-{r['t90']}]  PV restants {r['left']*100:3.0f} %  brut/tour boss {r['boss']:4.0f} invoques {r['adds']:4.0f}  attaques du boss {r['acts']:.1f}")
if __name__=='__main__':
    # les valeurs retenues (M144), dans l'ordre de A15 : Deja-vu au reveil, puis Encore (M147)
    for l in(1,2): show(f'retenu, finale {l}',{**BASE,'bossArm':0,'hp':.25,'atk':.25},loop=l)
    for hp in(.3,.4,.5):
        for atk in(.4,.6,1): show(f'PV inv {hp} coups inv {atk}',{**BASE,'hp':hp,'atk':atk})
