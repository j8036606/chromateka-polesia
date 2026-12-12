set -e
cd ~/chromateka-polesia

cat > tools/verify.mjs <<'EOF'
import fs from 'node:fs/promises';
const P='public/';
const need=['index.html','machines.html','recipes.html','programs.html','program9.html','lab.html','articles.html','calc.html','glossary.html','admin.html','studio.html','sitemap.xml','robots.txt','manifest.webmanifest','sw.js'];
let bad=0;
for(const f of need){
 try{await fs.access(P+f);console.log('OK   файл '+f);}
 catch{bad++;console.log('FAIL нет файла '+f);}
}
const html=await fs.readFile(P+'programs.html','utf8');
const expect={p6:38,p10:46,p12:46,p9:52};
const parts=html.split('<section class="prog-sec" id="').slice(1);
const got={};
for(const part of parts){
 const id=part.slice(0,part.indexOf('"'));
 got[id]=(part.match(/data-step=/g)||[]).length;
}
for(const id of Object.keys(expect)){
 const ok=got[id]===expect[id];
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'программа '+id+': шагов '+(got[id]||0)+' (ожидается '+expect[id]+')');
}
const total=Object.values(got).reduce((a,b)=>a+b,0);
console.log((total===182?'OK   ':'FAIL ')+'всего строк шагов: '+total+' (ожидается 182)');
for(const k of ['Пр. 6 — светлый','Пр. 10 — средний','Пр. 12 — тёмный','Пр. 9 — >6 % и бирюза','id="psearch"','steps-t','/program9']){
 const ok=html.includes(k);
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'элемент: '+k);
}
for(const f of (await fs.readdir(P)).filter(x=>x.endsWith('.html'))){
 const s=await fs.readFile(P+f,'utf8');
 if(/ style="/.test(s)){bad++;console.log('FAIL inline-style (CSP) '+f);}
 if(!/<html lang="ru">/.test(s)){bad++;console.log('FAIL lang '+f);}
}
const sm=await fs.readFile(P+'sitemap.xml','utf8');
for(const u of ['/programs','/program9']){
 const ok=sm.includes(u);
 if(!ok)bad++;
 console.log((ok?'OK   ':'FAIL ')+'sitemap содержит '+u);
}
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ В ПОРЯДКЕ: программы 6 / 10 / 12 / 9 на одной странице, 182 шага');
process.exit(bad?1:0);
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.verify='node tools/verify.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('npm run verify добавлен');
NODEEOF

node tools/verify.mjs
echo ""
echo "=== Пр.9 в общих пошаговых программах: проверено ==="
echo "Перезапуск: pkill -f dev-server.mjs ; node dev-server.mjs"
echo "Открыть:  http://localhost:8080/programs"
