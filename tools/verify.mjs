import fs from 'node:fs/promises';
const P='public/';
const dec=s=>s.replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#39;/g,"'").replace(/&amp;/g,'&');
const need=['index.html','machines.html','recipes.html','programs.html','program9.html','lab.html','articles.html','calc.html','glossary.html','admin.html','studio.html','sitemap.xml','robots.txt','manifest.webmanifest','sw.js'];
let bad=0;
for(const f of need){
 try{await fs.access(P+f);console.log('OK   файл '+f);}
 catch{bad++;console.log('FAIL нет файла '+f);}
}
const raw=await fs.readFile(P+'programs.html','utf8');
const html=dec(raw);
const expect={p6:38,p10:46,p12:46,p9:52};
const parts=raw.split('<section class="prog-sec" id="').slice(1);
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
const {P9,P9ORIG}=await import('../public/assets/pdata.js');
const {validate,DEFAULTS}=await import('../public/assets/validate.js');
const fO=validate(P9ORIG,DEFAULTS),fF=validate(P9,DEFAULTS);
console.log('     пр.9 исходная: '+fO.length+' замечаний ('+fO.filter(x=>x.sev==='error').length+' критичных)');
if(fF.length){bad++;console.log('FAIL пр.9 исправленная: осталось '+fF.length+' замечаний');fF.forEach(x=>console.log('     '+x.code+' шаг '+x.n+': '+x.msg));}
else console.log('OK   пр.9 исправленная: замечаний нет');
console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ В ПОРЯДКЕ: программы 6 / 10 / 12 / 9 на одной странице, 182 шага');
process.exit(bad?1:0);
