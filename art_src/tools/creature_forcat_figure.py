"""Les retouches de la figure du Forcat, avant la grille fine (etape 4 du workflow des creatures).

python creature_forcat_figure.py <figure brute.png> <masque.png> <figure.png>

Sur une copie de la generation : les tirets blancs de la peau, les ongles et les dents bleutes, la peau halee,
la chaine et les fers eclaircis, puis les cicatrices de fouet et le trou de serrure marque au fer, en blocs de
4 pixels, teintes par la lumiere de la peau dessous. Propre au Forcat : ses zones sont en pixels de sa figure.
"""
import math
import random
import sys

from PIL import Image, ImageFilter

P = 4  # le bloc des pieces posees par le code, en pixels de la figure

def nettoie(im):
    """Les tirets blancs de la peau prennent la mediane d'alentour."""
    med=im.filter(ImageFilter.MedianFilter(15)); px=im.load(); m=med.load(); n=0
    sale=set()
    for y in range(355,900):
        for x in range(230,770):
            r,g,b=px[x,y]; R,G,B=m[x,y]
            if min(r,g,b)>150 and R>120 and R>B+30 and (g-G)>28: sale.add((x,y))
    for x,y in list(sale):
        for dx in (-2,-1,0,1,2):
            for dy in (-2,-1,0,1,2):
                r,g,b=px[x+dx,y+dy]; R,G,B=m[x+dx,y+dy]
                if g>G+14 and R>B+30: sale.add((x+dx,y+dy))
    for x,y in sale: px[x,y]=m[x,y]; n+=1
    return im


def serrure(im, cx, cy, h, ang=0):
    """Rond et fente evasee ; coeur rouge brule, bord de cicatrice clair en haut, brun en bas."""
    r=h*.29; px=im.load(); a=math.radians(ang)
    def dans(x,y,e=0):
        u=(x-cx)*math.cos(a)+(y-cy)*math.sin(a); v=-(x-cx)*math.sin(a)+(y-cy)*math.cos(a)
        v0=-h/2+r
        if math.hypot(u,v-v0)<=r+e: return True
        if v0<=v<=h/2+e: return abs(u)<=h*.09+(v-v0)/(h-r)*h*.17+e
        return False
    R=int(h); d=im.copy().load(); rnd=random.Random(7)
    for by in range(int(cy-R)//P*P,int(cy+R),P):
        for bx in range(int(cx-R)//P*P,int(cx+R),P):
            x,y=bx+P/2,by+P/2; j0=rnd.uniform(-2.2,2.2)
            r_,g_,b_=d[x,y]; k=(r_+g_+b_)/3/125
            if dans(x,y,j0-1):
                bord=not(dans(x,y-P*1.5,j0) and dans(x-P*1.5,y,j0))
                c=(70,20,24) if bord else ((122,32,32) if dans(x+P*1.5,y+P*1.5,0) else (146,48,42))
            elif dans(x,y,P*1.4+j0) and rnd.random()<.8:
                c=(206,140,112) if (y>cy or x>cx) else (112,62,52)
            else: continue
            c=tuple(min(255,int(v*(.35+.65*k))) for v in c)
            for j in range(P):
                for i in range(P): px[bx+i,by+j]=c


def balafre(im, pts, l):
    """Une large cicatrice de fouet, pale, une ligne brune dessous."""
    px=im.load(); peau=lambda c:c[0]>c[2]+28
    d=im.copy().load()
    seg=[(pts[k],pts[k+1]) for k in range(len(pts)-1)]; L=sum(math.dist(*s) for s in seg)
    x0=min(p[0] for p in pts)-30;x1=max(p[0] for p in pts)+30;y0=min(p[1] for p in pts)-30;y1=max(p[1] for p in pts)+30
    for by in range(y0//P*P,y1,P):
        for bx in range(x0//P*P,x1,P):
            x,y=bx+2,by+2; best=(1e9,0,0); acc=0
            for (ax,ay),(ex,ey) in seg:
                n=math.dist((ax,ay),(ex,ey)); t=max(0,min(1,((x-ax)*(ex-ax)+(y-ay)*(ey-ay))/n/n))
                qx,qy=ax+t*(ex-ax),ay+t*(ey-ay); dd=math.dist((x,y),(qx,qy))
                if dd<best[0]: best=(dd,(acc+t*n)/L,y-qy)
                acc+=n
            dd,t,cote=best; w=l/2*math.sin(math.pi*min(1,max(0,t*.92+.04)))**.5*(.85+.2*math.sin(x*.11+y*.07))
            if dd>w+P or not peau(d[x,y]): continue
            r,g,b=d[x,y]; lum=(r+g+b)/3
            k=1
            if dd<=w: c=(min(238,int(r*1.08+38)),min(205,int(g*1.06+40)),min(185,int(b*1.06+36)))
            elif cote>0: c=(int(r*.66),int(g*.55),int(b*.58))
            else: continue
            for j in range(P):
                for i in range(P): px[bx+i,by+j]=c


def ongles(im, masque):
    """Les ongles des pieds, bleu-vert, prennent la corne."""
    px=im.load(); n=0; mk=masque.filter(ImageFilter.MinFilter(5)).load()
    for y in range(1330,1400):
        for x in list(range(225,390))+list(range(660,815)):
            r,g,b=px[x,y]
            if mk[x,y]>200 and g>r+2 and b>r+2 and all(any(px[x+dx*k,y-10][0]>px[x+dx*k,y-10][2]+25 for k in range(1,14)) for dx in (-1,1)):
                l=(r+g+b)/3; px[x,y]=(int(l*1.45),int(l*1.12),int(l*.86)); n+=1
    return im


def hale(im, masque, k):
    """La peau brunie : la teinte glisse vers le brun, sans toucher le reste."""
    mk=masque.load(); px=im.load()
    for y in range(160,1405):
        for x in range(205,885):
            r,g,b=px[x,y]
            if mk[x,y]<60 or not (r>b+14 and r>=g+8) or r<45: continue
            px[x,y]=(int(r*(1-.17*k)),int(g*(1-.27*k)),int(b*(1-.42*k)))
    return im

def fer(im, masque, k):
    """La chaine et les fers eclaircis, un peu de rouille sur les maillons."""
    mk=masque.load(); px=im.load()
    zones=[((395,690,520,1310),1.25),((205,760,394,860),1),((640,1240,726,1310),1),((727,1215,885,1385),.22)]
    for (x0,y0,x1,y1),f in zones:
        for y in range(y0,y1):
            for x in range(x0,x1):
                r,g,b=px[x,y]
                if mk[x,y]<60 or max(r,g,b)-min(r,g,b)>26 or max(r,g,b)>150 or b>r+9: continue
                l=(r+g+b)/3; q=1+.75*k*f; a=16*k*f
                if l<24: continue
                px[x,y]=(min(255,int(l*q*1.05+a)),min(255,int(l*q*.98+a)),min(255,int(l*q*.93+a)))
    return im


def dents(im):
    """Les dents, bleu-gris, passent a l'ivoire."""
    px = im.load()
    for y in range(346, 370):
        for x in range(482, 546):
            r, g, b = px[x, y]
            if min(r, g, b) > 70 and b > r - 26:
                l = (r + g + b) / 3
                px[x, y] = (min(255, int(l * 1.12)), min(255, int(l * 1.02)), int(l * .82))
    return im


CICATRICES = [([(385, 545), (440, 572), (520, 618), (600, 672)], 24), ([(392, 598), (440, 622), (500, 660)], 18),
              ([(350, 400), (392, 440), (430, 492)], 25), ([(292, 590), (322, 612), (350, 650)], 16)]


def main():
    brute, masque, sortie = sys.argv[1:4]
    masque = Image.open(masque).convert('L')
    im = dents(ongles(nettoie(Image.open(brute).convert('RGB')), masque))
    im = hale(fer(im, masque, 1), masque, .6)
    for points, largeur in CICATRICES:
        balafre(im, points, largeur)
    serrure(im, 582, 474, 88, -4)
    im.save(sortie)


if __name__ == '__main__':
    main()
