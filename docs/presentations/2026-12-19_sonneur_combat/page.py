"""La page du combat du Sonneur de glas (M40) : python page.py. Une maquette, pas le jeu ; valeurs de valeurs_sonneur.py, acte 2."""
import json
import os
import re

from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
P = os.path.dirname(ICI)
os.makedirs(os.path.join(ICI, "img"), exist_ok=True)
Image.open(os.path.join(P, "2026-12-19_boss_cimetiere", "img", "c_sonneur.webp")).save(os.path.join(ICI, "img", "scene.webp"), quality=94, method=6)
for n in ("frappe", "sang", "eclat", "concentration", "pacte"):
    Image.open(os.path.join(P, "2026-12-18_nom_des_cartes", "cartes", f"N2_{n}.png")).crop((40, 104, 600, 952)).resize((280, 424), Image.LANCZOS).save(os.path.join(ICI, "img", f"{n}.webp"), quality=92)
css = re.search(r"<style>.*?</style>", open(os.path.join(P, "2026-12-19_boss_cimetiere", "index.html"), encoding="utf-8").read(), re.S).group(0)
MAIN = ["concentration", "frappe", "pacte", "sang", "eclat"]
CLO, BOU = ["coup", "2×3"], ["coup", "7"]
debut = [
    dict(t="Ton tour commence", pv=139, c=6, pips=[CLO], main=MAIN, p="La cloche a déjà sonné 6 fois : encore 4 cartes avant le glas. Son action, les Clochettes, ne fait que 2 fois 3 dégâts."),
    dict(t="Tu joues trois cartes", pv=120, c=9, arm=12, pips=[CLO], main=["sang", "eclat"],
         p="La cloche en est à 9, et tu as 12 d’Armure. Tu peux t’arrêter là, ou jouer la dixième.")]
fin = dict(t="Sous 50 %", pv=80, c=5, sur=8, pips=[BOU], main=MAIN, p="Il se hâte : il ne faut plus que 8 coups au lieu de 10. Ici, la troisième carte fait tomber le glas.")
D = [
    dict(id="A", n="Aussitôt", r=1, resume="Le glas tombe au moment où tu joues la dixième carte, en plein dans ton tour.",
         plus="L’ordre de tes cartes compte : l’Armure d’abord, la dixième ensuite. Aucun autre boss ne demande cela.",
         moins="C’est le premier coup du jeu qui tombe pendant ton tour. Il doit se voir venir de loin.",
         e=debut + [dict(t="La dixième carte", pv=100, c=10, arm=0, pips=[CLO], main=["eclat"], cri="Le glas sonne !  −13 PV",
                         p="25 dégâts tombent aussitôt. Tes 12 d’Armure en arrêtent 12, tu en perds 13."),
                    dict(t="La cloche se tait", pv=100, c=0, muet=1, pips=[CLO], main=["eclat"],
                         p="Le compte repart de zéro, et la cloche se tait jusqu’à la fin du tour. Tu peux jouer le reste de ta main sans crainte.")] + [fin]),
    dict(id="B", n="À la fin du tour", resume="À la dixième carte, le glas s’ajoute à son action de ce tour.",
         plus="Il frappe pendant le tour ennemi, comme tous les autres.",
         moins="L’ordre des cartes ne compte plus : seul compte leur nombre dans le tour.",
         e=debut + [dict(t="La dixième carte", pv=100, c=10, arm=12, pips=[CLO, ["glas", 25]], main=["eclat"], cri="Le glas se prépare",
                         p="Le glas s’ajoute à ce qu’il annonçait. Tu as le reste du tour pour monter ton Armure."),
                    dict(t="Son tour", pv=100, c=0, arm=0, pips=[CLO, ["glas", 25]], main=[], cri="Le glas sonne !  −19 PV", p="Les Clochettes et le glas tombent ensemble : 31 dégâts, dont 12 pour ton Armure.")] + [fin]),
    dict(id="C", n="Au tour suivant", resume="À la dixième carte, il annonce le glas pour son prochain tour.",
         plus="Le plus doux : tu as un tour entier pour te préparer.",
         moins="C’est un gros coup annoncé, comme la Ramure du Seigneur cornu. La cloche ne fait plus peur.",
         e=debut + [dict(t="La dixième carte", pv=100, c=10, arm=12, pips=[CLO], main=["eclat"], cri="Le glas approche", p="Rien ne tombe ce tour-ci. Le glas remplacera sa prochaine action."),
                    dict(t="Ton tour suivant", pv=100, c=0, pips=[["glas", 25]], main=MAIN, p="Il annonce le glas : 25 dégâts à la fin de ce tour.")] + [fin])]
html = f'''<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Le combat du Sonneur</title>
<meta name="claude:search" content="Maquette du combat d'un boss de jeu de cartes roguelike, le Sonneur de glas, dont la cloche compte les cartes jouées. Trois moments possibles pour le coup de glas, montrés étape par étape, puis le cycle, les valeurs de départ et les cas limites. En français.">
{css}
<style>
#jeu{{container-type:inline-size;aspect-ratio:16/9}}#jeu>.fond{{position:absolute;inset:0;width:100%;height:100%;image-rendering:auto}}
#jeu .c{{position:static;width:100%;height:100%;image-rendering:auto;display:block}}
#jeu div{{position:absolute}}#hud{{inset:0}}#jeu{{font:600 1.25cqw/1.1 "Segoe UI",system-ui,sans-serif;color:#fff;text-shadow:0 0 .25cqw #000,0 0 .25cqw #000}}
.nom{{left:0;right:0;top:.35cqw;text-align:center;color:#ffecb3}}
.pv{{left:34.4%;width:31.2%;top:2cqw;height:1.75cqw;background:#101010cc;border:.1cqw solid #666;border-radius:.4cqw;overflow:hidden}}.pv i{{position:absolute;inset:0 auto 0 0;background:linear-gradient(90deg,#8b0000,#ff6b6b)}}.pv b{{position:absolute;inset:0;text-align:center;line-height:1.7cqw}}
.cran{{left:50%;top:3.8cqw;border:.45cqw solid transparent;border-bottom-color:#ffecb3;border-top:0;transform:translateX(-50%)}}
.pips{{left:66.4%;top:1.9cqw;display:flex;gap:.4cqw}}.pip{{position:static!important;display:flex;align-items:center;gap:.3cqw;background:#0d0a14;border:.14cqw solid;border-radius:.5cqw;padding:.12cqw .55cqw;font-size:1.35cqw}}.pip svg,.marque svg{{width:1.2cqw;height:1.2cqw;fill:currentColor}}
.coup{{color:#ff7b7b}}.pelle{{color:#e0a85a}}
.glas{{color:#ffd071}}.bouc{{color:#7cc7ff}}
.cloche{{left:55%;top:27.5%;width:11.2%;text-align:center}}.cloche b{{display:block;font-size:3.1cqw;color:#fff3c9}}.cloche.pres b{{color:#ff8a6b}}.cloche .pts{{position:static!important;display:flex;justify-content:center;gap:.28cqw;margin-top:.3cqw}}.pts i{{width:.75cqw;height:.75cqw;border-radius:50%;background:#1a1408;border:.1cqw solid #ffd071}}.pts i.on{{background:#ffd071}}.cloche.pres .pts i.on{{background:#ff8a6b;border-color:#ff8a6b}}
.arm{{left:43.2%;top:70%}}
.carte{{width:8.4cqw;height:12.72cqw;transform-origin:50% 140%}}
.cri{{left:0;right:0;top:49.5%;text-align:center;font-size:2.4cqw;color:#ffcf7a}}
#etapes button{{font-weight:500}}#texte{{min-height:3.2em;font-size:18px}}
.pc{{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:clamp(18px,3vw,36px)}}.pc>div>*+*{{margin-top:8px}}
table{{border-collapse:collapse;width:100%;max-width:900px}}th,td{{text-align:left;padding:9px 14px 9px 0;border-bottom:1px solid var(--line);vertical-align:top}}th{{color:var(--mut);font-weight:600}}.tab{{overflow-x:auto}}ul{{margin:0;padding-left:1.2em;max-width:72ch}}li+li{{margin-top:7px}}
@media(max-width:760px){{.pc{{grid-template-columns:minmax(0,1fr)}}}}
</style></head><body>
<header class="b"><h1>Le combat du Sonneur de glas</h1>
<p>Chaque carte que tu joues fait sonner sa cloche. À la dixième, le glas tombe aussitôt : c’est la règle retenue le 19 décembre 2026. Passe d’une étape à l’autre sous l’image. Les deux autres moments restent à côté, pour mémoire.</p>
<div class="barre" id="choix"></div><p id="resume"></p>
<div class="scene" id="jeu"><img class="fond" src="img/scene.webp" alt="Le Sonneur de glas face à la Mage, dans l’abbaye"><div id="hud"></div></div><div class="barre" id="etapes"></div><p id="texte" aria-live="polite"></p></header>
<section class="b"><h2>Les trois moments, face à face</h2><div class="pc" id="pc"></div></section>
<section class="b mes"><h2>Le combat en entier</h2>
<div class="tab"><table><tr><th>Moment</th><th>Action</th><th>À l’acte 2</th></tr>
<tr><td>Tour 1, puis un tour sur deux</td><td><b>Clochettes</b> : deux petits coups</td><td>2 fois 3 dégâts</td></tr>
<tr><td>Les autres tours</td><td><b>Bourdon</b> : un coup</td><td>7 dégâts</td></tr>
<tr><td>À la dixième carte jouée</td><td><b>Glas</b> : le vrai danger du combat. Le compte repart de zéro</td><td>25 dégâts</td></tr>
<tr><td>Sous 50 % de ses PV</td><td>Le glas tombe plus vite</td><td>8 cartes au lieu de 10</td></tr></table></div>
<h3>Les cas limites, proposés</h3><ul>
<li>Le compte se garde d’un tour à l’autre, et se lit sur la cloche.</li>
<li>Toute carte jouée compte, même à 0 de mana. Un effet qui se répète ne compte qu’une fois.</li>
<li>Après un glas, la cloche se tait jusqu’à la fin du tour : jamais deux glas dans le même tour.</li>
<li>Le geler annule son action, mais ne fait pas taire la cloche.</li>
<li>S’il passe sous 50 % alors que la cloche a déjà sonné 8 fois, le glas tombe à la carte suivante.</li>
<li>Si la dixième carte l’achève, le glas ne tombe pas.</li></ul></section>
<section class="b"><h2>Ce que donnent ces valeurs</h2>
<p>Un calcul, pas une partie. Il prend un héros moyen à l’acte 2 : 95 PV et 33 dégâts par tour. Le Sonneur y a 170 PV.</p>
<div class="tab"><table><tr><th>Cartes jouées par tour</th><th>En se protégeant du glas</th><th>Sans s’en occuper</th></tr>
<tr><td>2 à 3</td><td>6 tours, 30 %</td><td>6 tours, 40 %</td></tr>
<tr><td>3 à 4</td><td>7 tours, 42 %</td><td>6 tours, 46 %</td></tr>
<tr><td>5</td><td>8 tours, 60 %</td><td>6 tours, 64 %</td></tr>
<tr><th>Visé pour un boss</th><th colspan="2">5 à 8 tours, 25 à 50 % des PV perdus</th></tr></table></div>
<p class="note">Le nombre de cartes par tour est une hypothèse : les journaux ne le mesurent pas. Un deck de petites cartes souffre le plus, c’est le point à surveiller en jeu.</p></section>
<script>
const D={json.dumps(D, ensure_ascii=False)},$=i=>document.getElementById(i);
const S={{coup:'<svg viewBox="0 0 24 24"><path d="M14 1 4 14h6l-2 9L20 9h-7z"/></svg>',glas:'<svg viewBox="0 0 24 24"><path d="M12 1a2 2 0 0 1 2 2v.700c3.500.9 5 4 5 7.300v4l2.500 4h-19L5 15v-4c0-3.300 1.500-6.400 5-7.300V3a2 2 0 0 1 2-2zM9 20h6a3 3 0 0 1-6 0z"/></svg>',bouc:'<svg viewBox="0 0 24 24"><path d="M12 1 3 4v7c0 6 4 10 9 12 5-2 9-6 9-12V4z"/></svg>'}};
const img=n=>`<img class="c" src="img/${{n}}.webp" alt="">`;
let o=D[0],k=0;
function voir(){{const e=o.e[k],n=e.main.length,N=e.sur||10;
$('resume').textContent=o.resume;$('texte').textContent=e.p;
$('hud').innerHTML=`<div class="nom">Le Sonneur de glas</div><div class="pv"><i style="width:${{e.pv/1.7}}%"></i><b>${{e.pv}}/170</b></div>${{e.pv>85?'<div class="cran"></div>':''}}<div class="pips">${{e.pips.map(([a,v])=>`<div class="pip ${{a}}">${{S[a]}}${{v}}</div>`).join('')}}</div>
<div class="cloche ${{N-e.c<2?'pres':''}}"><b>${{e.muet?'se tait':e.c+'/'+N}}</b>${{e.muet?'':`<div class="pts">${{Array.from({{length:N}},(_,i)=>`<i class="${{i<e.c?'on':''}}"></i>`).join('')}}</div>`}}</div>
${{e.arm!=null?`<div class="arm"><div class="pip bouc">${{S.bouc}}${{e.arm}}</div></div>`:''}}${{e.cri?`<div class="cri">${{e.cri}}</div>`:''}}
${{e.main.map((c,i)=>{{const d=i-(n-1)/2;return `<div class="carte" style="left:${{45.8+d*7.6}}%;bottom:${{-3.4-Math.abs(d)*.25}}cqw;transform:rotate(${{d*4}}deg)">${{img(c)}}</div>`}}).join('')}}`;
$('etapes').innerHTML=o.e.map((x,i)=>`<button data-k="${{i}}" aria-pressed="${{i===k}}">${{i+1}}. ${{x.t}}</button>`).join('');
document.querySelectorAll('[data-o]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.o===o.id))}}
$('choix').innerHTML=D.map(x=>`<button data-o="${{x.id}}">${{x.id}}. ${{x.n}}</button>`).join('');
$('pc').innerHTML=D.map(x=>`<div><h3>${{x.id}}. ${{x.n}}</h3>${{x.r?'<p><b>Retenu.</b></p>':''}}<p><b>Pour :</b> ${{x.plus}}</p><p><b>Contre :</b> ${{x.moins}}</p></div>`).join('');
$('choix').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{o=D.find(x=>x.id===b.dataset.o);voir()}}}});
$('etapes').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{k=+b.dataset.k;voir();$('etapes').children[k].focus({{preventScroll:true}})}}}});voir();
</script></body></html>'''
open(os.path.join(ICI, "index.html"), "w", encoding="utf-8", newline="\n").write(html)
