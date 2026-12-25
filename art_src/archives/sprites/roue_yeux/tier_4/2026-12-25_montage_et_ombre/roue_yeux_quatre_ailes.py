"""337491 a quatre ailes : la paire d'origine relevee, une copie plus petite dessous."""
import sys
from PIL import Image,ImageDraw,ImageOps,ImageChops
H,BA,EB=(float(x) for x in sys.argv[1:4])  # angle haut, angle bas, echelle bas
im=Image.open('../archives/sprites/roue_yeux/tier_4/2026-12-25_montage_et_ombre/roue_yeux_337491.png').convert('RGB'); m=Image.open('../archives/sprites/roue_yeux/tier_4/2026-12-25_montage_et_ombre/roue_yeux_337491_masque.png').convert('L').resize(im.size,0).point(lambda v:255*(v>127))
FOND=im.getpixel((5,5))
# le voile de la lumiere redevient fond, la lumiere reste
d=ImageDraw.Draw(m); px=im.load(); mp=m.load()
for y in range(500,710):
    for x in range(620,870):
        r,g,b=px[x,y]
        if (x-765)**2+(y-617)**2>50**2 and b>=r-2 and (r+g+b)>200 and max(r,g,b)-min(r,g,b)<30: mp[x,y]=0
# le coeur : la roue et ses yeux
c=Image.new('L',im.size,0); dc=ImageDraw.Draw(c); dc.ellipse((468,338,1078,948),fill=255)
for x,y,r in ((595,430,54),(532,513,39),(515,680,52),(965,432,62),(1045,552,48),(1040,686,42),(758,905,62),(626,836,46),(868,850,46),(965,797,60)): dc.ellipse((x-r,y-r,x+r,y+r),fill=255)
aile=ImageChops.multiply(m,ImageChops.invert(c)); g=Image.new('L',im.size,0); g.paste(aile.crop((0,0,660,1280)),(0,0)); 
# ne garder que l'aile, sans les filets de l'anneau
gp=g.load(); vus=set(); best=[]
for sx,sy in ((400,400),):
    pile=[(sx,sy)]; vus.add((sx,sy))
    while pile:
        x,y=pile.pop()
        for q in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
            if 0<=q[0]<660 and 0<=q[1]<1280 and q not in vus and gp[q]: vus.add(q); pile.append(q)
g=Image.new('L',im.size,0); gp=g.load()
for q in vus:
    if not (q[0]>470 and q[1]>700): gp[q]=255
from PIL import ImageFilter
g=ImageChops.multiply(g,g.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(11)))
A=im.convert('RGBA'); A.putalpha(g)
# plumes restees sous l'anneau, a gauche et a droite
co=ImageChops.multiply(m,c); C=im.convert('RGBA'); C.putalpha(co)
W,Ht=2100,1500; ox,oy=282,170
def pose(ang,ech,piv,vers,ombre):
    L=Image.new('RGBA',(W,Ht)); a=A
    big=Image.new('RGBA',(2400,2400)); big.paste(a,(1200-piv[0],1200-piv[1]))
    big=big.resize((round(2400*ech),)*2,0); k=big.size[0]//2
    big=big.rotate(ang,0,center=(k,k))
    if ombre<1:
        r,g_,b,al=big.split(); big=Image.merge('RGBA',[z.point(lambda v:int(v*ombre)) for z in (r,g_,b)]+[al])
    L.alpha_composite(big.crop((k-(vers[0]+ox) if k>vers[0]+ox else 0,k-(vers[1]+oy) if k>vers[1]+oy else 0,2*k,2*k)),(max(0,vers[0]+ox-k),max(0,vers[1]+oy-k)))
    return L
ax=772+ox
def deux(L):
    M=ImageOps.mirror(L); s=2*ax-W; R=Image.new('RGBA',(W,Ht)); R.paste(M,(s+1 if s>=0 else 0,0)); return R
T=Image.new('RGBA',(W,Ht),FOND+(255,))
bas=pose(BA,EB,(545,430),(560,650),.86); haut=pose(H,1,(560,420),(575,440),1)
for L in (bas,haut): T.alpha_composite(L); T.alpha_composite(deux(L))
T.alpha_composite(C,(ox,oy))
T.convert('RGB').crop((ax-920,300,ax+920,1452)).save('.work/roue_compo.png')
