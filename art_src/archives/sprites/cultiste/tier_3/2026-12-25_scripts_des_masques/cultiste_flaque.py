"""Retire du masque la flaque peinte : sous Y0, ne reste que la matiere claire, et son trait noir de 5 pixels."""
from PIL import Image, ImageFilter
D='../sprites/cultiste/tier_3/cultiste_'; Y0=1360
c=Image.new('RGB',(2000,430))
for i,n in enumerate(('masque','revele')):
    f=Image.open(D+n+'_figure.png').convert('RGB'); m=Image.open(f'.work/cultiste_{n}_m0.png').convert('L'); W,H=f.size; p,q=f.load(),m.load()
    clair={(x,y) for y in range(Y0-20,H) for x in range(W) if q[x,y]>128 and max(p[x,y])>50}
    garde=set(); reste=set(clair)
    while reste:
        t=reste.pop(); comp=[t]; k=0
        while k<len(comp):
            x,y=comp[k]; k+=1
            for v in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if v in reste: reste.remove(v); comp.append(v)
        if len(comp)>400: garde.update(comp)
    g=Image.new('L',(W,H),0); gp=g.load()
    for x,y in garde: gp[x,y]=255
    g=g.filter(ImageFilter.MaxFilter(11)); t=g.resize((W//5,H//5),0)
    b=Image.new('L',(t.width+40,t.height+40),0); b.paste(t,(20,20)); b=b.filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.MinFilter(13)).crop((20,20,20+t.width,20+t.height)).resize((W,H),0)
    from PIL import ImageChops; g=ImageChops.lighter(g,b); gp=g.load()
    for y in range(Y0,H):
        for x in range(W):
            if not gp[x,y]: q[x,y]=0
    m.save(D+n+'_masque.png'); print(n,m.getbbox())
    v=Image.composite(f,Image.new('RGB',f.size,(200,0,200)),m); c.paste(v.crop((140,1270,1140,1480)).resize((980,412),0),(i*1000,0))
c.save('.work/cultiste_decoupe2.png')
