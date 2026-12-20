import fs from 'node:fs/promises';
import {execFileSync} from 'node:child_process';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const js=await fs.readFile('public/assets/host-badge.js','utf8');
ok(js.includes('MutationObserver'),'уборка: отслеживает повторную вставку бейджа');
ok(js.includes('shadowRoot'),'уборка: заглядывает в shadow DOM');
ok(js.includes("badge=1"),'уборка: есть режим отладки ?badge=1');
ok(js.includes('#agent,#palette,#drawer'),'уборка: интерфейс сайта защищён от удаления');
ok(js.includes("position==='fixed'"),'уборка: убирает только плавающие элементы');
const css=await fs.readFile('public/assets/app.css','utf8');
ok(css.includes('.netlify-badge'),'CSS: страховочные селекторы бейджа');
let out='';
try{out=execFileSync(process.execPath,['tools/netlify-build.mjs'],{encoding:'utf8'});console.log(out.trim());}
catch(e){bad++;console.log('FAIL сборка Netlify:\n'+(e.stdout||'')+(e.stderr||''));}
ok(out.includes('NETLIFY BUILD OK'),'сборка Netlify проходит');
const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
let miss=[];
for(const f of html){const s=await fs.readFile('public/'+f,'utf8');if(!s.includes('/assets/host-badge.js'))miss.push(f);}
ok(miss.length===0,'скрипт на всех '+html.length+' страницах'+(miss.length?' (нет: '+miss.join(', ')+')':''));
for(const f of ['studio.html','admin.html','index.html']){
 const s=await fs.readFile('public/'+f,'utf8');
 ok(s.includes('/assets/boot.js'),f+' — boot.js сохранён');
 ok(!/ style="/.test(s),f+' — без inline-стилей');
}
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nБЕЙДЖ ХОСТИНГА УБИРАЕТСЯ, интерфейс не затронут');
process.exit(bad?1:0);
