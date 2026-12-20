"""La page du combat du Roi exhume (M40) : python page.py. Une maquette, pas le jeu ; valeurs de valeurs_roi.py, acte 2.

img/roi.webp, sans_roi.webp, crane.png, cotes.png et epee.png viennent du modele de creature_boss.py.
"""
import json
import os
import re

ICI = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(os.path.dirname(ICI), "2026-12-19_sonneur_combat", "index.html"), encoding="utf-8").read()
css = "\n".join(re.findall(r"<style>.*?</style>", src, re.S))
MAIN = ["frappe", "sang", "eclat", "concentration", "pacte"]
TAILLE, ESTOC = ["coup", 20], ["perce", 8]
vivant = dict(t="Il va tomber", roi=[24, 119], pips=[TAILLE], main=MAIN,
              p="Il a 119 PV et frappe chaque tour : la Taille, 20 dégâts, puis l’Estoc, 8 dégâts qui passent l’Armure. Ici, tes prochaines cartes vont le faire tomber.")
OS = lambda a, b, c: [["crane", 39.6, a, 23, "Crâne"], ["cotes", 50, b, 23, "Côtes"], ["epee", 60.4, c, 23, "Épée"]]
D = [
    dict(id="A", n="Trois os à briser", r=1, resume="Il tombe en trois morceaux. Chacun que tu brises lui manquera s’il se relève.",
         plus="Tu choisis quoi lui enlever. Les cartes qui touchent tout le monde prennent de la valeur.",
         moins="La règle la plus longue à apprendre, et la plus lourde à construire : trois cibles qui redeviennent un seul boss.",
         e=[vivant,
            dict(t="Il tombe en os", os=OS(23, 23, 23), n=2, main=["frappe", "sang", "eclat"], p="Trois os de 23 PV, et deux tours avant qu’il se relève. Il n’attaque pas pendant ce temps. Ce qui te reste à jouer ce tour-ci compte déjà."),
            dict(t="Un tour plus tard", os=OS(0, 23, 9), n=1, main=MAIN, cri="Le crâne se brise !", p="Le crâne est cassé, l’épée presque. Il reste un tour : finir l’épée, ou attaquer les côtes ?"),
            dict(t="Il se relève", roi=[30, 30], arm=11, pips=[["coup", 10]], main=MAIN, cri="Le Roi se relève !",
                 p="Sans son crâne, il revient avec 30 PV au lieu de 60. Sans son épée, ses coups sont divisés par deux. Ses côtes sont entières : il se couvre de 11 d’Armure à chaque tour. Cette fois, sa chute est la bonne."),
            dict(t="Ou il ne revient pas", os=OS(0, 0, 0), main=["eclat"], cri="Le Roi est vaincu", p="Les trois os brisés à temps : le combat est gagné sur-le-champ.")]),
    dict(id="B", n="Un seul tas", resume="Il tombe en un tas d’os avec ses propres PV. Ce qu’il en reste fait la force de son retour.",
         plus="Très simple à lire, et presque prête dans le jeu : c’est la Couvée de la Mère des araignées.",
         moins="Rien à choisir : il n’y a qu’une cible, et qu’à frapper le plus fort possible.",
         e=[vivant,
            dict(t="Il tombe en os", os=[["tas", 50, 69, 69, "Tas d’os"]], n=2, main=["frappe", "sang", "eclat"], p="Un tas de 69 PV, et deux tours avant qu’il se relève."),
            dict(t="Un tour plus tard", os=[["tas", 50, 35, 69, "Tas d’os"]], n=1, main=MAIN, p="Le tas est à moitié détruit. Encore un tour."),
            dict(t="Il se relève", roi=[15, 60], pips=[TAILLE], main=MAIN, cri="Le Roi se relève !", p="Il revient avec la part du tas qui reste : un quart, donc 15 PV sur 60. Ses coups n’ont pas faibli."),
            dict(t="Ou il ne revient pas", os=[["tas", 50, 0, 69, "Tas d’os"]], main=["eclat"], cri="Le Roi est vaincu", p="Le tas détruit à temps : le combat est gagné.")]),
    dict(id="C", n="Il revient toujours", resume="On ne peut rien casser. Il se relève après deux tours, avec la moitié de ses PV.",
         plus="Deux tours de répit pour te couvrir d’Armure et poser tes Pouvoirs.",
         moins="Rien ne l’empêche de revenir : c’est une longue barre de PV, coupée par une pause.",
         e=[vivant,
            dict(t="Il tombe en os", os=[["tas", 50, None, 0, "Tas d’os"]], n=2, main=["frappe", "sang", "eclat"], p="Le tas ne peut pas être visé. Tu as deux tours pour te préparer."),
            dict(t="Un tour plus tard", os=[["tas", 50, None, 0, "Tas d’os"]], n=1, main=MAIN, p="Encore un tour de répit."),
            dict(t="Il se relève", roi=[60, 60], pips=[TAILLE], main=MAIN, cri="Le Roi se relève !", p="Il revient toujours avec 60 PV et ses coups entiers.")])]
html = f'''<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Le combat du Roi exhumé</title>
<meta name="claude:search" content="Maquette du combat d'un boss de jeu de cartes roguelike, le Roi exhumé, un squelette qui tombe en os et se relève. Trois règles possibles pour ses restes, montrées étape par étape, puis le cycle, les valeurs de départ et les cas limites. En français.">
{css}
<style>.et{{background:#101010cc;border-radius:.3cqw;padding:0 .5cqw}}.perce{{color:#d9b3ff}}.temps{{color:#ffbf40}}.bouc{{color:#7cc7ff}}
#jeu .os{{width:10.4cqw;bottom:51.8%;transform:translateX(-50%);text-align:center}}#jeu .os .pile{{position:static;display:grid;justify-items:center;gap:.35cqw;margin-bottom:.4cqw}}#jeu .os img{{position:static;display:block;margin:auto;height:auto;image-rendering:auto}}
#jeu .os .bar{{position:relative;width:8.6cqw;height:1.35cqw;background:#101010cc;border:.1cqw solid #666;border-radius:.35cqw;overflow:hidden;font-size:1.05cqw}}.bar i{{position:absolute;inset:0 auto 0 0;background:linear-gradient(90deg,#8b0000,#ff6b6b)}}.bar b{{position:absolute;inset:0;line-height:1.3cqw}}
.casse img{{opacity:.28;filter:grayscale(1)}}#jeu .statut{{right:66.4%;left:auto;top:1.9cqw}}
#jeu>.fond[hidden]{{display:none}}</style></head><body>
<header class="b"><h1>Le combat du Roi exhumé</h1>
<p>À 0 PV, il tombe en os, puis se relève si tu ne l’en empêches pas. Les trois os à briser sont la règle retenue le 20 décembre 2026. Passe d’une étape à l’autre sous l’image. Les deux autres règles restent à côté, pour mémoire.</p>
<div class="barre" id="choix"></div><p id="resume"></p>
<div class="scene" id="jeu"><img class="fond" id="f1" src="img/roi.webp" alt="Le Roi exhumé face au Berserker, dans l’abbaye"><img class="fond" id="f2" src="img/sans_roi.webp" alt="Le Berserker face aux restes du Roi" hidden><div id="hud"></div></div><div class="barre" id="etapes"></div><p id="texte" aria-live="polite"></p></header>
<section class="b"><h2>Les trois règles, face à face</h2><div class="pc" id="pc"></div></section>
<section class="b mes"><h2>Le combat en entier</h2>
<div class="tab"><table><tr><th>Moment</th><th>Action</th><th>À l’acte 2</th></tr>
<tr><td>Tour 1, puis un tour sur deux</td><td><b>Taille</b> : un gros coup</td><td>20 dégâts</td></tr>
<tr><td>Les autres tours</td><td><b>Estoc</b> : un coup qui passe l’Armure</td><td>8 dégâts</td></tr>
<tr><td>À 0 PV, la première fois</td><td>Il tombe en os pendant deux tours, sans attaquer</td><td>3 os de 23 PV</td></tr>
<tr><td>Il se relève</td><td>Avec la moitié de ses PV, et son cycle reprend par la Taille</td><td>60 PV</td></tr></table></div>
<h3>Ce que lui coûte chaque os brisé, proposé</h3><ul>
<li><b>Le crâne :</b> il revient avec 30 PV au lieu de 60.</li>
<li><b>L’épée :</b> ses coups sont divisés par deux.</li>
<li><b>Les côtes :</b> il ne se couvre plus de 11 d’Armure à chaque tour.</li></ul>
<h3>Les cas limites, proposés</h3><ul>
<li>Il ne se relève qu’une fois. Sa deuxième chute finit le combat.</li>
<li>Les dégâts en trop, sur le coup qui le fait tomber, sont perdus.</li>
<li>Geler un os ne retarde rien : les trois se relèvent ensemble.</li>
<li>Ses statuts disparaissent quand il tombe.</li></ul></section>
<section class="b"><h2>Ce que donnent ces valeurs</h2>
<p>Un calcul, pas une partie. Il prend un héros moyen à l’acte 2 : 95 PV et 33 dégâts par tour, qui attaque presque tout le temps. Le Roi y a 119 PV, puis 60.</p>
<div class="tab"><table><tr><th>Règle</th><th>Durée</th><th>PV perdus</th><th>Il se relève</th></tr>
<tr><td>A. Trois os à briser</td><td>7 tours</td><td>48 %</td><td>une fois sur deux</td></tr>
<tr><td>B. Un seul tas</td><td>6 tours</td><td>44 %</td><td>une fois sur quatre</td></tr>
<tr><td>C. Il revient toujours</td><td>8 tours</td><td>63 %</td><td>toujours</td></tr>
<tr><th>Visé pour un boss</th><th>5 à 8 tours</th><th>25 à 50 %</th><th></th></tr></table></div>
<p class="note">Avec la règle A, un héros faible, aux trois quarts de ces dégâts, ne brise jamais les trois os à temps : 10 tours, et 69 % de ses PV perdus. C’est la valeur à surveiller en jeu.</p></section>
<script>
const D={json.dumps(D, ensure_ascii=False)},$=i=>document.getElementById(i);
const v=d=>`<svg viewBox="0 0 24 24"><path d="${{d}}"/></svg>`,S={{coup:v('M14 1 4 14h6l-2 9L20 9h-7z'),perce:v('M22 2 9 12l3 3zM8 13l3 3-3 1-4 4-1-1 4-4z'),bouc:v('M12 1 3 4v7c0 6 4 10 9 12 5-2 9-6 9-12V4z'),temps:v('M5 1h14v3l-5 8 5 8v3H5v-3l5-8-5-8z')}};
const L={{crane:5.21,cotes:8.75,epee:6.98,tas:14}},pip=(a,x)=>`<div class="pip ${{a}}">${{S[a]}}${{x}}</div>`;
let o=D[0],k=0;
function voir(){{const e=o.e[k],n=e.main.length;
$('resume').textContent=o.resume;$('texte').textContent=e.p;$('f1').hidden=!e.roi;$('f2').hidden=!!e.roi;
$('hud').innerHTML=(e.roi?`<div class="nom">Le Roi exhumé</div><div class="pv"><i style="width:${{e.roi[0]/e.roi[1]*100}}%"></i><b>${{e.roi[0]}}/${{e.roi[1]}}</b></div><div class="pips">${{e.pips.map(p=>pip(...p)).join('')}}</div>${{e.arm?`<div class="pips statut">${{pip('bouc',e.arm)}}</div>`:''}}`:'')
+(e.os||[]).map(([i,x,p,m,nom])=>`<div class="os ${{p===0?'casse':''}}" style="left:${{x}}%;${{i==='tas'?'width:14cqw':''}}"><div class="pile"><span class="et">${{p===0?'Brisé':nom}}</span>${{e.n&&p!==0&&(x===50||o.id!=='A')?pip('temps',e.n):''}}${{p?`<div class="bar"><i style="width:${{p/m*100}}%"></i><b>${{p}}/${{m}}</b></div>`:''}}</div><img src="img/${{i}}.png" alt="" style="width:${{L[i]}}cqw"></div>`).join('')
+(e.cri?`<div class="cri">${{e.cri}}</div>`:'')
+e.main.map((c,i)=>{{const d=i-(n-1)/2;return `<div class="carte" style="left:${{45.8+d*7.6}}%;bottom:${{-3.4-Math.abs(d)*.25}}cqw;transform:rotate(${{d*4}}deg)"><img class="c" src="img/${{c}}.webp" alt=""></div>`}}).join('');
$('etapes').innerHTML=o.e.map((x,i)=>`<button data-k="${{i}}" aria-pressed="${{i===k}}">${{i+1}}. ${{x.t}}</button>`).join('');
document.querySelectorAll('[data-o]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.o===o.id))}}
$('choix').innerHTML=D.map(x=>`<button data-o="${{x.id}}">${{x.id}}. ${{x.n}}</button>`).join('');
$('pc').innerHTML=D.map(x=>`<div><h3>${{x.id}}. ${{x.n}}</h3>${{x.r?'<p><b>Retenue.</b></p>':''}}<p><b>Pour :</b> ${{x.plus}}</p><p><b>Contre :</b> ${{x.moins}}</p></div>`).join('');
$('choix').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{o=D.find(x=>x.id===b.dataset.o);k=Math.min(k,o.e.length-1);voir()}}}});
$('etapes').addEventListener('click',e=>{{const b=e.target.closest('button');if(b){{k=+b.dataset.k;voir();$('etapes').children[k].focus({{preventScroll:true}})}}}});voir();
</script></body></html>'''
open(os.path.join(ICI, "index.html"), "w", encoding="utf-8", newline="\n").write(html)
