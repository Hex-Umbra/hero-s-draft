"""Etape 4 de la Mage de dos, sur une copie de 214073 a 0.6 : le livre retire, le baton de face greffe en miroir."""
from PIL import Image
BG=(113,110,109)
B=Image.open('.work/comfy/mage_dos_t5_d060_s214073_d0.6.png').convert('RGB')
F=Image.open('../sprites/heros/mage/mage_figure.png').convert('RGB')
FM=Image.open('../sprites/heros/mage/mage_masque.png').convert('L')
out=B.copy(); px=out.load(); src=B.load()

def skin(c): return (c[0]>150 and c[1]>100 and c[0]>c[2]+30) or (c[0]>125 and c[0]>c[1]+30 and c[0]>c[2]+50)
def brown(c): return c[0]>c[2]+18 and c[0]>c[1]+8

# --- 1. le livre : ses pixels bruns et creme rendus au fond, la cape et la main gardees
for y in range(790,968):
    for x in range(222,336):
        c=src[x,y]
        cape=c[2]>=c[0]-8 and max(c)<90
        if x<318 and not cape: px[x,y]=BG
        elif brown(c) or (c[0]>150 and c[1]>120): px[x,y]=BG

# --- 2. l'ancien baton efface, la manche et la main gardees
keep=lambda x,y,c: 680<=x<=832 and 600<=y<=725 and (skin(c) or (not brown(c) and not (x>=786 and (y<668 or y>718))))
for y in range(40,1470):
    for x in range(700,1000):
        c=src[x,y]
        if y<430 or x>=748:
            if x<748 and y>=330: continue
            if keep(x,y,c): continue
            px[x,y]=BG

# --- 3. le baton de face, extrait par son masque, la main retiree et le trou comble
x0,y0,x1,y1=96,80,246,1495
st=Image.new('RGBA',(x1-x0,y1-y0),(0,0,0,0)); sp=st.load(); f=F.load(); fm=FM.load()
for y in range(y0,y1):
    for x in range(x0,x1):
        if fm[x,y]<128: continue
        c=f[x,y]
        if 583<=y<=666 and (x>=150 or skin(c)): continue       # la main et la manche de face
        if skin(c): continue
        if 570<=y<583 and c[0]>c[1]+40: continue               # le bout rouge des doigts de face
        if y>1355: continue                                    # la traine de la cape : le pied se recopie
        sp[x-x0,y-y0]=c+(255,)
def span(img,row):
    xs=[x for x in range(img.width) if img.getpixel((x,row))[3]>128]
    return min(xs),max(xs)
def centre(img,row):
    a,b=span(img,row); return (a+b)/2
# le trou de la main : comble rangee par rangee avec le fut du dessous, glisse en biais
# et elargi en fuseau, du fut au-dessus de la main (582) a celui du dessous (667)
(ta,tb),(ba,bb)=span(st,582-y0),span(st,667-y0)
for y in range(583,667):
    t=(y-583)/(667-583)
    srow=668+(y-583)%110
    sa,sb=span(st,srow-y0)
    row=st.crop((sa,srow-y0,sb+1,srow-y0+1))
    w=round((tb-ta)+((bb-ba)-(tb-ta))*t)+1
    row=row.resize((w,1),Image.NEAREST)
    c=(ta+tb)/2+((ba+bb)/2-(ta+tb)/2)*t
    st.paste(row,(round(c-w/2),y-y0),row)
foot=st.crop((0,1215-y0,st.width,1355-y0)); st.paste(foot,(0,1355-y0),foot)  # le pied, sous la traine, recopie du fut
st=st.transpose(Image.FLIP_LEFT_RIGHT)
s=1308/1412
st=st.resize((round(st.width*s),round(st.height*s)),Image.LANCZOS)
# le fut cale au milieu du poing de dos (x 798 a y 692, comme l ancien fut), la main le serre
top=1446-st.height
row=692-top
xs=[x for x in range(st.width) if st.getpixel((x,row))[3]>128]
left=798-(min(xs)+max(xs))//2
a=st.split()[3].point(lambda v:255 if v>128 else 0)
out.paste(st.convert('RGB'),(left,top),a)

# --- 4. la main et la manche de dos, remises par-dessus le baton
for y in range(600,726):
    for x in range(680,833):
        c=src[x,y]
        if x>=786 and (y<668 or y>718) and not skin(c): continue   # les restes du contour de l'ancien fut
        if skin(c) or (not brown(c) and max(c)<95 and abs(c[0]-BG[0])+abs(c[1]-BG[1])+abs(c[2]-BG[2])>30):
            px[x,y]=c
# --- 5. la main gauche, sans le livre : la main droite de dos, en miroir, sous la manchette gauche
hand=B.crop((772,650,832,718)); hm=Image.new('L',hand.size,0); hp=hand.load(); mp=hm.load()
for y in range(hand.height):
    for x in range(hand.width):
        if skin(hp[x,y]): mp[x,y]=255
hand=hand.transpose(Image.FLIP_LEFT_RIGHT); hm=hm.transpose(Image.FLIP_LEFT_RIGHT)
out.paste(hand,(286,792),hm)
out.save('.work/mage_dos_retouche.png'); print('baton', st.size, 'en', left, top)
