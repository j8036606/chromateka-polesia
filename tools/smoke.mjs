import fs from 'node:fs/promises';
import path from 'node:path';
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text()};};
const R=p=>fs.readFile(p,'utf8');
const has=async p=>{try{await fs.access(p);return true}catch{return false}};

console.log('— страницы —');
const pages=(await fs.readdir('public')).filter(f=>f.endsWith('.html')).sort();
for(const f of pages){
 const url='/'+f.replace(/\.html$/,'').replace(/^index$/,'');
 const r=await get(url==='/index'?'/':url);
 ok(r.status===200&&!/ style="/.test(r.text),(url==='/index'?'/':url)+' '+r.status+' без inline-стилей');
 ok(r.text.includes('<html lang="ru">')&&r.text.includes('<title>'),(url==='/index'?'/':url)+' — разметка');
}

console.log('— подвал —');
const appcss=await R('public/assets/app.css');
ok(/body footer\{[^}]*max-width:1120px/.test(appcss),'подвал: max-width 1120px');
ok(/body footer\{[^}]*margin:48px auto 0/.test(appcss),'подвал: центрирование margin auto');
ok(/body footer\{[^}]*text-align:center/.test(appcss),'подвал: текст по центру');
ok(appcss.includes('body footer::before'),'подвал: градиентный разделитель Полесья');
ok(appcss.includes('.ft-status'),'подвал: стиль статус-строки');
for(const f of pages){
 const s=await R('public/'+f);
 if(!s.includes('</footer>'))continue;
 ok(s.includes('ft-status')&&s.includes('PWA Offline Ready · 2025'),f+' — статус подвала');
}

console.log('— CSS-гигиена —');
async function cssFiles(dir,out=[]){
 for(const e of await fs.readdir(dir,{withFileTypes:true})){
  const f=path.join(dir,e.name);
  if(e.isDirectory())await cssFiles(f,out);
  else if(e.name.endsWith('.css'))out.push(f);
 }
 return out;
}
const cssList=await cssFiles('public');
let att=0;
for(const f of cssList){const s=await R(f);att+=(s.match(/background-attachment\s*:\s*fixed/gi)||[]).length;}
ok(att===0,'фон без background-attachment:fixed (найдено: '+att+' в '+cssList.length+' CSS)');

console.log('— фавикон —');
const home=await R('public/index.html');
ok(home.includes('<link rel="icon" type="image/svg+xml" href="/assets/polesie-emblem.svg">'),'главная: фавикон-эмблема');
ok(await has('public/assets/polesie-emblem.svg'),'файл polesie-emblem.svg существует');
const emb=await get('/assets/polesie-emblem.svg');
ok(emb.status===200&&emb.text.includes('<svg'),'эмблема отдаётся сервером');
ok(home.includes('id="console"'),'главная: пульт крашения');
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'главная: фирменная шапка');

console.log('— шрифты —');
if(await has('public/assets/fonts.css')){
 const fc=await R('public/assets/fonts.css');
 const faces=(fc.match(/@font-face/g)||[]).length;
 ok(faces>0,'@font-face правил: '+faces);
 ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
 const urls=[...new Set((fc.match(/url\('([^']+)'\)/g)||[]).map(s=>s.slice(5,-2)))];
 let miss=0;
 for(const u of urls){const r=await fetch(BASE+u);if(r.status!==200)miss++;}
 ok(miss===0,'файлов шрифтов доступно: '+urls.length+', недоступно '+miss);
}else ok(false,'fonts.css отсутствует');

console.log('— программы и валидатор —');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
const want={p6:38,p10:46,p12:46,p9:52};
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+p.steps.length+' шагов, '+f.length+' замечаний'+(f.length?' → '+f.map(x=>x.code+'@'+x.n).join(', '):''));
 if(want[p.id]!=null)ok(p.steps.length===want[p.id],p.id+' — шагов '+p.steps.length);
 if(['p6','p10','p12','p9'].includes(p.id))ok(f.length===0,p.id+' — без замечаний');
}
const prog=await R('public/programs.html');
let total=0;
for(const id of Object.keys(want)){
 const part=prog.split('<section class="prog-sec" id="'+id+'"')[1]||'';
 const n=(part.split('<section class="prog-sec"')[0].match(/data-step=/g)||[]).length;
 total+=n;ok(n===want[id],'programs.html '+id+': '+n+' шагов');
}
ok(total===182,'всего шагов на странице: '+total);
ok(VA.RULES.length>=25,'правил валидатора: '+VA.RULES.length);

console.log('— пульт: время выгрузки —');
const clock=await get('/assets/hero-clock.js');
ok(clock.status===200,'hero-clock.js отдаётся');
ok(clock.text.includes('Окончание'),'часы: метрика «Окончание»');
ok(clock.text.includes('setInterval'),'часы: живое обновление');
ok(home.includes('/assets/hero-clock.js'),'главная: часы подключены');
const hero=await get('/assets/hero.js');
ok(hero.status===200&&hero.text.includes('requestAnimationFrame'),'пульт: перерисовка через rAF');

console.log('— поиск —');
if(await has('public/assets/palette.js')){
 const pal=await get('/assets/palette.js');
 ok(pal.status===200&&pal.text.includes('showModal'),'палитра: dialog');
 ok(pal.text.includes("e.key.toLowerCase()==='k'"),'палитра: Ctrl+K');
 ok(home.includes('class="cmdk"'),'главная: кнопка поиска');
 const idx=JSON.parse((await get('/assets/search-index.json')).text);
 ok(Array.isArray(idx)&&idx.length>150,'индекс поиска: '+idx.length+' записей');
 ok(idx.some(r=>String(r.url).includes('#p9')),'индекс: ссылки на пр.9');
}

console.log('— PWA —');
if(await has('public/manifest.webmanifest')){
 const man=JSON.parse(await R('public/manifest.webmanifest'));
 ok(!!man.name&&!!man.short_name,'манифест: имя «'+man.name+'»');
 ok(man.theme_color==='#071411'||man.theme_color==='#141a4d','манифест: theme_color '+man.theme_color);
 ok(man.display==='standalone','манифест: standalone');
 const sw=await R('public/sw.js');
 ok(sw.includes('caches.open'),'sw.js: кэш');
 const urls=[...new Set((sw.match(/"\/[^"]*"/g)||[]).map(s=>s.slice(1,-1)))].filter(u=>!u.startsWith('/api')&&!u.startsWith('/__'));
 if(urls.length>10){
  let miss=0;for(const u of urls){const r=await fetch(BASE+u);if(r.status!==200)miss++;}
  ok(miss===0,'прекэш доступен: '+urls.length+' URL, недоступно '+miss);
 }
}

console.log('— модули студии —');
const ED=await import('../public/assets/editor.js');
const p9=PD.PROGRAMS.find(x=>x.id==='p9');
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>p9,findings:()=>VA.validate(p9,VA.DEFAULTS),selector:()=>'<select></select>'};
for(const [n,fn] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=fn();ok(typeof o==='string'&&o.length>400,n+' рендерится ('+o.length+' симв.)');}
 catch(e){bad++;console.log('FAIL '+n+': '+e.message);}
}
if(await has('public/assets/industrial.js')){
 const ind=await get('/assets/industrial.js');
 ok(ind.text.includes('navigator.vibrate'),'UX: вибро-отклик');
 ok(ind.text.includes('localStorage'),'UX: автосохранение');
 ok(home.includes('/assets/industrial.js'),'главная: industrial.js');
}
if(await has('public/techsheet.html')){
 const ts=await R('public/techsheet.html');
 ok(ts.includes('data-ts="print"')&&ts.includes('data-ts="copy"'),'техлист: печать и буфер обмена');
}

console.log('');
console.log('ПРОВАЛЕНО ПРОВЕРОК: '+bad);
if(bad===0)console.log('ВСЁ РАБОТАЕТ');
process.exit(bad?1:0);
