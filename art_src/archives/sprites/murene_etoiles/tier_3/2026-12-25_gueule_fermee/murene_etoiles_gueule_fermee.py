"""Ferme la gueule de 925446 et refait son regard, en cellules de 5 px."""
from PIL import Image, ImageDraw
im=Image.open('../archives/sprites/murene_etoiles/tier_3/2026-12-25_gueule_fermee/murene_etoiles_face_925446.png').convert('RGB')
K=5; L=Image.new('RGBA',(256,256),(0,0,0,0)); d=ImageDraw.Draw(L)
O=(10,7,13);D=(74,34,36);M=(112,56,40);B=(150,82,48);H=(196,122,78);T=(226,164,116);V=(52,28,44)
P=(236,236,214);PS=(150,152,150)
AX=129
def sym(pts): return pts+[(2*AX-x,y) for x,y in reversed(pts)]
def poly(pts,c): d.polygon(sym(pts),fill=c)
def deux(f):
    f(lambda x:x); f(lambda x:2*AX-x)
# machoire du bas, sous le museau
def el(x0,y0,x1,y1,c): d.ellipse((x0,y0,x1,y1),fill=c)
poly([(AX,125),(98,128),(100,138),(105,149),(113,161),(122,168),(AX,169)],O)
poly([(AX,125),(100,128),(102,138),(107,148),(114,159),(123,166),(AX,167)],D)
poly([(AX,130),(106,140),(111,150),(117,159),(124,163),(AX,164)],M)
poly([(AX,140),(115,146),(119,155),(125,160),(AX,160)],B)
# museau : une masse ronde, plus large en bas, sans arete droite
el(98,90,160,146,D); el(100,86,158,143,M); el(105,82,153,140,B)
el(112,84,146,133,H); el(118,88,140,118,T); el(120,94,138,122,H)
def details(s):
    for x,y,w,h in ((104,104,5,4),(108,111,3,3),(103,116,4,5),(110,121,4,3),(109,97,3,3),(108,150,3,3),(116,157,4,2)):
        a,b=sorted((s(x),s(x+w))); d.ellipse((a,y,b,y+h),fill=V)
    # narines en tubes
    a,b=sorted((s(119),s(123))); d.ellipse((a,112,b,117),fill=D); a,b=sorted((s(120),s(122))); d.rectangle((a,113,b,115),fill=O)
    d.line([(s(x),y) for x,y in ((116,104),(113,110),(112,118))],fill=B)
    d.line([(s(x),y) for x,y in ((124,93),(120,97),(117,102))],fill=M)
deux(details)
# levres : large, tombante, elle remonte dans les joues
def bouche(s):
    pts=[(s(AX),129),(s(122),131),(s(114),134),(s(106),136),(s(99),134),(s(94),129)]
    d.line(pts,fill=O,width=3); d.line([(x,y-2) for x,y in pts[:-1]],fill=T)
deux(bouche)
# dents : des triangles courbes, peu nombreux, inegaux
def dent(x,y,h,w,sens,s):
    for i in range(h):
        l=max(1,round(w*(1-i/h)+.3)); x0=x-l//2+(i*i)//(h*7)
        for j in range(-1,l+1):
            c=O if j in(-1,l) else (P if j<max(1,l-1) else PS)
            d.point((s(x0+j),y+sens*i),fill=c)
def dents(s):
    for x,y,h,w in ((110,136,10,3),(118,134,8,3)): dent(x,y-1,h,w,-1,s)
    for x,y,h,w in ((125,131,11,4),(114,134,20,5),(104,137,13,4)): dent(x,y,h,w,1,s)
deux(dents)
# regard
def oeil(s):
    d.polygon([(s(x),y) for x,y in ((103,79),(110,80),(119,87),(118,94),(111,94),(104,88))],fill=O)
    d.polygon([(s(x),y) for x,y in ((106,84),(111,85),(116,89),(115,91),(110,90))],fill=(214,226,220))
    d.line([(s(109),86),(s(114),89)],fill=(250,255,250))
    d.polygon([(s(x),y) for x,y in ((101,76),(107,75),(115,80),(123,89),(121,91),(112,85),(104,81))],fill=B)
    d.line([(s(x),y) for x,y in ((102,76),(107,75),(115,80),(123,89))],fill=H)
    d.line([(s(x),y) for x,y in ((102,81),(105,82),(112,86),(120,92))],fill=O)
deux(oeil)
# leurres de la joue
def leurres(s):
    for x,y,r in ((95,92,1),(91,100,1),(89,110,2),(90,122,2)):
        d.ellipse((s(x)-r-1,y-r-1,s(x)+r+1,y+r+1),fill=(46,120,134)); d.ellipse((s(x)-r,y-r,s(x)+r,y+r),fill=(150,250,252))
deux(leurres)
g=L.resize((1280,1280),0); im.paste(g,(0,0),g); im.save('.work/murene_base.png')
a=Image.open('../archives/sprites/murene_etoiles/tier_3/2026-12-25_gueule_fermee/murene_etoiles_face_925446.png').convert('RGB')
c=Image.new('RGB',(2000,1000)); box=(120,20,1160,1240)
c=Image.new('RGB',(1720,1000))
c.paste(a.crop(box).resize((852,1000)),(0,0)); c.paste(im.crop(box).resize((852,1000)),(866,0)); c.save('.work/murene_avant_apres.png')
