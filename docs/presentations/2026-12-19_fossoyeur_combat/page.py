"""La page du combat du Fossoyeur (M40) : python page.py. Une maquette, pas le jeu ; valeurs de valeurs_fossoyeur.py, acte 2."""
import json
import os
import re

from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
P = os.path.dirname(ICI)
os.makedirs(os.path.join(ICI, "img"), exist_ok=True)
Image.open(os.path.join(P, "2026-12-19_boss_cimetiere", "img", "c_fossoyeur.webp")).save(os.path.join(ICI, "img", "scene.webp"), quality=94, method=6)
for n in ("frappe", "sang", "eclat", "concentration", "pacte"):
    Image.open(os.path.join(P, "2026-12-18_nom_des_cartes", "cartes", f"N2_{n}.png")).crop((40, 104, 600, 952)).resize((280, 424), Image.LANCZOS).save(os.path.join(ICI, "img", f"{n}.webp"), quality=92)
css = re.search(r"<style>.*?</style>", open(os.path.join(P, "2026-12-19_boss_cimetiere", "index.html"), encoding="utf-8").read(), re.S).group(0)
MAIN = ["frappe", "sang", "eclat", "concentration", "pacte"]
PELLE = [["coup", 6], ["pelle", 1]]
AUTRE = dict(sang="pacte", pacte="sang", eclat="pacte")
suite = lambda c: [
    dict(t="Il l’enterre", pv=152, pips=[["coup", 20]], main=[], fosse=[c], cri="Enterrée !",
         p="La carte est dans la fosse, bien visible : ni dans ta pioche, ni dans ta défausse. Tu la retrouves de toute façon après le combat."),
    dict(t="Tu la déterres", pv=114, pips=[["coup", 20]], main=["frappe", c], fosse=[], tour=38, cri="Déterrée !", neuf=c,
         p="34 dégâts dans le même tour, en un coup ou en dix : la dernière carte enterrée revient aussitôt dans ta main."),
    dict(t="Sous 50 %", pv=75, pips=[["coup", 41]], main=[x for x in MAIN if x not in (c, AUTRE[c])], fosse=[c, AUTRE[c], "frappe"], tour=0, cri="",
         p="Le Coup de pelle gagne 7 dégâts par carte dans la fosse : 20 et trois fois 7, donc 41 ici. Déterres-en une avant la fin du tour, et il tombe à 34.")]
D = [
    dict(id="A", n="La dernière jouée", resume="Il prend la dernière carte que tu as jouée dans le tour.",
         plus="Tu choisis. L’ordre de tes cartes compte, et rien n’est laissé au hasard.",
         moins="Finir sur une carte faible limite la perte. La carte perdue compte alors peu.",
         e=[dict(t="Il annonce la Pelletée", pv=184, pips=PELLE, main=MAIN, fosse=[], tour=0, p="6 dégâts, et une carte à la fosse. La marque de la pelle suivra la dernière carte que tu joues."),
            dict(t="Tu joues", pv=152, pips=PELLE, main=["eclat", "concentration", "pacte"], jouee="sang", fosse=[], tour=32,
                 p="Tu as joué Frappe, puis Sang versé : la marque est sur Sang versé. Arrête-toi là et elle part. Joue encore, et la marque change de carte.")] + suite("sang")),
    dict(id="B", n="Une carte marquée", r=1, resume="Au début de ton tour, il marque une carte de ta main au hasard. Si tu ne la joues pas, il la prend.",
         plus="Très lisible : la marque est sur la carte dès le début du tour.",
         moins="Avec assez de mana, il suffit de la jouer et la fosse reste vide. Une carte trop chère part sans que tu puisses rien y faire.",
         e=[dict(t="Il annonce la Pelletée", pv=184, pips=PELLE, main=MAIN, marque="eclat", fosse=[], tour=0, p="6 dégâts, et une carte à la fosse. La marque tombe sur Éclat de bouclier, au hasard."),
            dict(t="Tu joues", pv=152, pips=PELLE, main=["eclat", "concentration", "pacte"], marque="eclat", fosse=[], tour=32,
                 p="Joue la carte marquée, et il n’enterre rien. Garde-la, et elle part.")] + suite("eclat")),
    dict(id="C", n="Au hasard", resume="Il prend une carte au hasard dans ta pioche.",
         plus="La règle la plus courte, et la menace la plus forte : ta meilleure carte peut partir.",
         moins="Tu ne peux ni le prévoir ni l’éviter. Le seul choix qui reste est de déterrer.",
         e=[dict(t="Il annonce la Pelletée", pv=184, pips=PELLE, main=MAIN, fosse=[], tour=0, p="6 dégâts, et une carte à la fosse. Rien ne dit laquelle."),
            dict(t="Tu joues", pv=152, pips=PELLE, main=["eclat", "concentration", "pacte"], fosse=[], tour=32, p="Ton tour ne change rien à la carte qu’il prendra.")] + suite("pacte"))]
html = f'''<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Le combat du Fossoyeur</title>
<meta name="claude:search" content="Maquette du combat d'un boss de jeu de cartes roguelike, le Fossoyeur, qui enterre les cartes du joueur. Trois façons de choisir la carte enterrée, montrées tour par tour, puis le cycle, les valeurs de départ et les cas limites. En français.">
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
.fosse{{left:21.5%;top:31.5%;width:18.5%}}.fosse .tt{{position:static!important;text-align:center;margin-bottom:.4cqw}}.trous{{position:static!important;display:flex;gap:.5cqw;justify-content:center}}.trou{{position:relative!important;width:5cqw;height:7.57cqw;border-radius:.4cqw;background:#120c08d9;box-shadow:inset 0 0 1cqw #000,0 0 0 .12cqw #5b4128}}.trou .c{{filter:brightness(.72)}}
.jauge{{position:relative!important;height:1.5cqw;margin-top:.6cqw;background:#101010cc;border:.1cqw solid #666;border-radius:.4cqw;overflow:hidden;font-size:1.05cqw}}.jauge i{{position:absolute;inset:0 auto 0 0;background:#a8702c}}.jauge b{{position:absolute;inset:0;text-align:center;line-height:1.45cqw}}
.carte{{width:8.4cqw;height:12.72cqw;transform-origin:50% 140%}}
.marque{{left:50%;top:-1.5cqw;transform:translateX(-50%);color:#201407;background:#f0b45c;border-radius:50%;width:2.5cqw;height:2.5cqw;display:grid;place-items:center;box-shadow:0 0 1.2cqw #f0b45c;text-shadow:none}}.marque svg{{width:1.7cqw;height:1.7cqw}}
.cri{{left:0;right:0;top:47%;text-align:center;font-size:2.4cqw;color:#ffcf7a}}
.def{{left:78%;bottom:1.5cqw;width:12cqw;text-align:center}}.def .carte{{position:relative!important;margin:2cqw auto 0}}
#etapes button{{font-weight:500}}#texte{{min-height:3.2em;font-size:18px}}
.pc{{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:clamp(18px,3vw,36px)}}.pc>div>*+*{{margin-top:8px}}
table{{border-collapse:collapse;width:100%;max-width:900px}}th,td{{text-align:left;padding:9px 14px 9px 0;border-bottom:1px solid var(--line);vertical-align:top}}th{{color:var(--mut);font-weight:600}}.tab{{overflow-x:auto}}ul{{margin:0;padding-left:1.2em;max-width:72ch}}li+li{{margin-top:7px}}
@media(max-width:760px){{.pc{{grid-template-columns:minmax(0,1fr)}}}}
</style></head><body>
<header class="b"><h1>Le combat du Fossoyeur</h1>
<p>Il marque une carte de ta main, et l’enterre si tu ne la joues pas : c’est la règle retenue le 19 décembre 2026. Passe d’une étape à l’autre sous l’image. Les deux autres idées restent à côté, pour mémoire.</p>
<div class="barre" id="choix"></div><p id="resume"></p>
<div class="scene" id="jeu"><img class="fond" src="img/scene.webp" alt="Le Fossoyeur face au Paladin, dans l’abbaye"><div id="hud"></div></div><div class="barre" id="etapes"></div><p id="texte" aria-live="polite"></p></header>
<section class="b"><h2>Les trois idées du départ</h2><div class="pc" id="pc"></div></section>
<section class="b mes"><h2>Le combat en entier</h2>
<div class="tab"><table><tr><th>Moment</th><th>Action</th><th>À l’acte 2</th></tr>
<tr><td>Tour 1, puis un tour sur deux</td><td><b>Pelletée</b> : un petit coup, et la carte marquée part si elle est encore dans ta main</td><td>6 dégâts</td></tr>
<tr><td>Les autres tours</td><td><b>Coup de pelle</b> : un gros coup</td><td>20 dégâts</td></tr>
<tr><td>Sous 50 % de ses PV</td><td>Le <b>Coup de pelle</b> frappe plus fort pour chaque carte enterrée</td><td>+7 par carte</td></tr>
<tr><td>Pendant ton tour</td><td><b>Déterrer</b> : assez de dégâts dans le tour rend la dernière carte enterrée, une fois par tour</td><td>34 dégâts</td></tr></table></div>
<h3>Les cas limites, proposés</h3><ul>
<li>La marque se pose après ta pioche, et ne change plus du tour. Une carte piochée ensuite n’est jamais marquée.</li>
<li>Une carte marquée qui quitte ta main avant la fin du tour, jouée ou non, est sauvée.</li>
<li>La fosse tient trois cartes. Pleine, la Pelletée ne marque rien et ne fait que frapper.</li>
<li>Gelé au tour de la Pelletée, il n’enterre rien : la carte va dans ta défausse.</li>
<li>Si ta main est pleine, la carte déterrée va dans ta défausse.</li>
<li>Toutes les cartes reviennent dans ton deck à la fin du combat.</li></ul></section>
<section class="b"><h2>Ce que donnent ces valeurs</h2>
<p>Un calcul, pas une partie. Il prend un héros moyen à l’acte 2 : 95 PV et 33 dégâts par tour, d’après les journaux de parties. Le Fossoyeur y a 184 PV.</p>
<div class="tab"><table><tr><th>La carte marquée</th><th>Durée</th><th>PV perdus</th></tr>
<tr><td>Toujours jouée</td><td>6 à 7 tours</td><td>37 à 45 %</td></tr>
<tr><td>Perdue une fois sur trois</td><td>6 à 7 tours</td><td>42 à 47 %</td></tr>
<tr><td>Perdue deux fois sur trois</td><td>6 à 7 tours</td><td>49 à 50 %</td></tr>
<tr><th>Visé pour un boss</th><th>5 à 8 tours</th><th>25 à 50 %</th></tr></table></div>
<p class="note">Un héros faible, aux trois quarts de ces dégâts, y perdrait 50 à 85 % de ses PV, et n’atteindrait presque jamais les 34 dégâts : c’est la valeur à surveiller en jeu. Le calcul ne compte ni la carte perdue, ni ce que coûte de jouer la marquée au mauvais moment.</p></section>
<script>
const D={json.dumps(D, ensure_ascii=False)},$=i=>document.getElementById(i);
const S={{coup:'<svg viewBox="0 0 24 24"><path d="M14 1 4 14h6l-2 9L20 9h-7z"/></svg>',pelle:'<svg viewBox="0 0 24 24"><path d="M15 1l8 8-2 2-2.600-2.600-6.800 6.800 1.800 1.800-5 5.500L1 23l.5-7.400L7 10.600l1.800 1.800 6.800-6.800L13 3z"/></svg>'}};
const img=n=>`<img class="c" src="img/${{n}}.webp" alt="">`,marque=`<div class="marque">${{S.pelle}}</div>`;
let o=D[1],k=0;
function voir(){{const e=o.e[k],n=e.main.length;
$('resume').textContent=o.resume;$('texte').textContent=e.p;
$('hud').innerHTML=`<div class="nom">Le Fossoyeur</div><div class="pv"><i style="width:${{e.pv/1.84}}%"></i><b>${{e.pv}}/184</b></div>${{e.pv>92?'<div class="cran"></div>':''}}<div class="pips">${{e.pips.map(([a,v])=>`<div class="pip ${{a}}">${{S[a]}}${{v}}</div>`).join('')}}</div>
<div class="fosse"><div class="tt">La fosse</div><div class="trous">${{[0,1,2].map(i=>`<div class="trou">${{e.fosse[i]?img(e.fosse[i]):''}}</div>`).join('')}}</div>${{e.tour!=null?`<div class="jauge"><i style="width:${{Math.min(100,e.tour/.34)}}%"></i><b>${{e.tour}} / 34 ce tour</b></div>`:''}}</div>
${{e.cri?`<div class="cri">${{e.cri}}</div>`:''}}
${{e.main.map((c,i)=>{{const d=i-(n-1)/2;return `<div class="carte" style="left:${{45.8+d*7.6}}%;bottom:${{-3.4-Math.abs(d)*.25}}cqw;transform:rotate(${{d*4}}deg)">${{img(c)}}${{e.marque===c?marque:''}}</div>`}}).join('')}}
${{e.jouee?`<div class="def">Dernière jouée<div class="carte">${{img(e.jouee)}}${{marque}}</div></div>`:''}}`;
$('etapes').innerHTML=o.e.map((x,i)=>`<button data-k="${{i}}" aria-pressed="${{i===k}}">${{i+1}}. ${{x.t}}</button>`).join('');
document.querySelectorAll('[data-o]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.o===o.id))}}
$('choix').innerHTML=D.map(x=>`<button data-o="${{x.id}}">${{x.id}}. ${{x.n}}</button>`).join('');
$('pc').innerHTML=D.map(x=>`<div><h3>${{x.id}}. ${{x.n}}</h3>${{x.r?'<p><b>Retenue.</b></p>':''}}<p><b>Pour :</b> ${{x.plus}}</p><p><b>Contre :</b> ${{x.moins}}</p></div>`).join('');
$('choix').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{o=D.find(x=>x.id===b.dataset.o);voir()}}}});
$('etapes').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{k=+b.dataset.k;voir();$('etapes').children[k].focus({{preventScroll:true}})}}}});voir();
</script></body></html>'''
open(os.path.join(ICI, "index.html"), "w", encoding="utf-8", newline="\n").write(html)
