import fs from 'node:fs/promises';
import {execFileSync} from 'node:child_process';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const css=await fs.readFile('public/assets/studio-polish.css','utf8');
ok(css.includes('.stabs::after'),'хроматическая рейка под вкладками');
ok(css.includes('.stabs.at-start')&&css.includes('.stabs.at-end'),'подсказки прокрутки вкладок');
ok(/@media\(max-width:1100px\)[\s\S]*?\.ctl\{position:static/.test(css),'панель управления не обрезается на узких экранах');
ok(css.includes('#critbar'),'компактная сводка замечаний вместо баннера');
ok(css.includes('.finding br{display:none}'),'замечания читаемы, без слипшегося текста');
ok(css.includes('.tablewrap .muted'),'подстроки таблиц читаемы на бумаге');
ok(css.includes('::-webkit-scrollbar-thumb'),'скроллбары в палитре проекта');
ok(css.includes('prefers-reduced-motion'),'уважение к снижению анимации');
ok(css.includes('@media print'),'печатная версия не ломается');
const js=await fs.readFile('public/assets/studio-polish.js','utf8');
ok(js.includes('killBanner'),'убирает перекрывающий аварийный баннер');
ok(js.includes('data-cb'),'кнопки сводки работают');
ok(js.includes('scrollIntoView'),'переход к замечаниям');
ok(js.includes('MutationObserver'),'обновляется при перерисовке студии');
ok(js.includes("getAttribute('data-t')"),"смена вкладки отслеживается");
let out='';
try{out=execFileSync(process.execPath,['tools/netlify-build.mjs'],{encoding:'utf8'});console.log(out.trim());}
catch(e){bad++;console.log('FAIL сборка Netlify:\n'+(e.stdout||'')+(e.stderr||''));}
ok(out.includes('NETLIFY BUILD OK'),'сборка Netlify проходит');
for(const f of ['studio.html','admin.html']){
 const s=await fs.readFile('public/'+f,'utf8');
 ok(s.includes('/assets/studio-polish.css'),f+' — CSS полировки подключён');
 ok(s.includes('/assets/studio-polish.js'),f+' — JS полировки подключён');
 ok(s.includes('/assets/host-badge.js'),f+' — уборка бейджа подключена');
 ok(!/ style="/.test(s),f+' — без inline-стилей');
}
const rd=await fs.readFile('public/_redirects','utf8');
ok(rd.includes('/studio  /studio.html  200'),'маршрут /studio');
const sw=await fs.readFile('public/sw.js','utf8');
ok(sw.includes('studio-polish.css'),'полировка попала в офлайн-кэш');
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nПОЛИРОВКА СТУДИИ ГОТОВА');
process.exit(bad?1:0);
