"""Le Reflet et la Mage, sur un decor ou sur un fond transparent (-), depuis art_src/tools : python reflet.py <decor|-> <sortie.png> ; le lisere violet est une maquette."""
import sys, os
sys.path.insert(0, os.getcwd())
from PIL import Image, ImageFilter, ImageChops
import creature_arc as ca
B='../../docs/presentations/2026-12-24_boss_abysses/img/'
d=Image.open(sys.argv[1]).convert('RGBA').resize((1920,1080),0) if sys.argv[1]!='-' else Image.new('RGBA',(1920,1080),(0,0,0,0))
im=ca.png(B+'reflet_mage_blanc.webp'); t=Image.open(B+'tourbillon.webp').convert('RGBA').crop((0,0,57,57))
m=Image.new('L',(im.width+40,im.height+40),0); m.paste(im.getchannel('A'),(20,20))
fx,fy=ca.feet(2); x,y=fx-m.width//2,fy-im.height+ca.MARGE-19
for r,c,o in ((25,(98,49,189),.45),(15,(161,92,255),.8)):
    k=m.filter(ImageFilter.MaxFilter(r)).filter(ImageFilter.GaussianBlur(3)).point(lambda v:round(v*o))
    l=Image.new('RGBA',m.size,c+(0,)); l.putalpha(k); d.alpha_composite(l,(x,y))
d.alpha_composite(im,(x+20,y+20)); d.alpha_composite(t,(x+20+88,y+20+125))
ca.hero(d,'../../assets/data/classes/mage/combat.png'); d.save(sys.argv[2])
