import fs from 'node:fs/promises';
const BASE=process.env.BASE||'http://localhost:8080';
let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const get=async p=>{const r=await fetch(BASE+p);return{status:r.status,text:await r.text(),buf:r};};
console.log('— типографика —');
const fc=(await get('/assets/fonts.css')).text;
ok((fc.match(/@font-face/g)||[]).length>=6,'@font-face правил: '+(fc.match(/@font-face/g)||[]).length);
ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
ok(fc.includes('Chroma Text'),'основной текстовый шрифт подключён');
for(const f of ['golos-text-cyrillic.woff2','oswald-cyrillic.woff2','jetbrains-mono-cyrillic.woff2']){
 const r=await fetch(BASE+'/assets/fonts/'+f);
 ok(r.status===200,f+' → '+r.status+(r.ok?' '+Math.round((await r.arrayBuffer()).byteLength/1024)+' КБ':''));
}
console.log('— палитра и стили —');
const css=(await get('/assets/app.css')).text;
for(const t of ['--turq:#1FA98F','--madder:#C42B45','--amber:#E3A21A','--acid:#8FBF3F','--paper:#FAF6EC','--font-brand','--rowpad','--ui-scale'])
 ok(css.includes(t),'токен '+t);
ok(!css.includes('background-attachment:fixed'),'фон без background-attachment:fixed');
ok(css.includes('body::before'),'фон вынесен в фиксированный слой');
ok(css.includes('header nav a{'),'правила навигации ограничены шапкой');
ok(css.includes('.prog-sec{')&&css.includes('content-visibility:visible'),'якоря программ не смещаются');
ok(css.includes('.chart [stroke="#0e9aa7"]'),'графики гармонизированы из токенов');
ok((css.match(/^\.tile\{/gm)||[]).length<=1,'нет дублей базового .tile');
ok((css.match(/^h3\{/gm)||[]).length<=1,'нет дублей h3');
console.log('— страницы —');
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await get(p);
 ok(r.status===200&&!/ style="/.test(r.text),p+' '+r.status+' без inline-стилей');
 ok(r.text.includes('ОАО «ПОЛЕСЬЕ»'),p+' — фирменная шапка');
 ok(r.text.includes('class="cmdk"'),p+' — поиск в шапке');
 ok(r.text.includes('/assets/fonts.css'),p+' — типографика подключена');
}
const home=(await get('/')).text;
ok(home.includes('id="console"'),'главная: пульт крашения');
ok(home.includes('polesie-emblem.svg'),'главная: фавикон-эмблема');
ok((home.match(/class="tile t/g)||[]).length===8,'главная: 8 плиток');
ok((home.match(/class="metric m/g)||[]).length===5,'главная: 5 метрик');
const prog=(await get('/programs')).text;
const want={p6:38,p10:46,p12:46,p9:52};let total=0;
for(const id of Object.keys(want)){
 const part=prog.split('<section class="prog-sec" id="'+id+'"')[1]||'';
 const n=(part.split('<section class="prog-sec"')[0].match(/data-step=/g)||[]).length;
 total+=n;ok(n===want[id],'programs '+id+': '+n+' шагов');
}
ok(total===182,'всего шагов: '+total);
console.log('— модули —');
const PD=await import('../public/assets/pdata.js');
const VA=await import('../public/assets/validate.js');
const ED=await import('../public/assets/editor.js');
for(const p of PD.PROGRAMS){
 const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+p.steps.length+' шагов, '+f.length+' замечаний');
 if(['p6','p10','p9'].includes(p.id))ok(f.length===0,p.id+' — без замечаний');
}
const p9=PD.PROGRAMS.find(x=>x.id==='p9');
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>p9,findings:()=>VA.validate(p9,VA.DEFAULTS),selector:()=>'<select></select>'};
for(const [n,fn] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=fn();ok(typeof o==='string'&&o.length>400,n+' рендерится ('+o.length+' симв.)');}
 catch(e){bad++;console.log('FAIL '+n+': '+e.message);}
}
const files=await fs.readdir('public/assets');
ok(files.includes('app.css')&&files.includes('studio.css')&&files.includes('hero.css')&&files.includes('palette.css'),'все таблицы стилей на месте');
console.log('— PWA —');
const man=JSON.parse((await get('/manifest.webmanifest')).text);
ok(man.name==='Хроматека Полесья','манифест: name «Хроматека Полесья»');
ok(man.short_name==='Хроматека','манифест: short_name «Хроматека»');
ok(man.orientation==='any','манифест: orientation any');
ok(man.theme_color==='#071411','манифест: theme_color #071411');
ok(man.background_color==='#071411','манифест: background_color #071411');
ok(man.display==='standalone','манифест: display standalone');
ok(man.start_url==='/'&&man.scope==='/','манифест: start_url и scope');
const sizes=man.icons.map(i=>i.sizes);
ok(sizes.includes('192x192')&&sizes.includes('512x512'),'манифест: иконки 192 и 512');
ok(man.icons.some(i=>String(i.purpose).includes('maskable')),'манифест: maskable-иконка');
ok(Array.isArray(man.shortcuts)&&man.shortcuts.length>=3,'манифест: ярлыки '+man.shortcuts.length);
for(const [file,dim] of [['pwa-192.png',192],['pwa-512.png',512],['pwa-maskable-512.png',512]]){
 const r=await fetch(BASE+'/assets/'+file);
 const b=Buffer.from(await r.arrayBuffer());
 const sig=b.subarray(0,8).toString('hex')==='89504e470d0a1a0a';
 ok(r.status===200&&sig&&b.readUInt32BE(16)===dim&&b.readUInt32BE(20)===dim,file+' PNG '+dim+'×'+dim);
}
const sw=(await get('/sw.js')).text;
ok(sw.includes('caches.open')&&sw.includes('SHELL'),'sw.js: прекэш-оболочка');
ok(sw.includes("request.mode==='navigate'"),'sw.js: обработка навигации');
ok(sw.includes('cacheFirst'),'sw.js: стратегия Cache First → Network Fallback');
ok(sw.includes('/assets/fonts/')||sw.includes('fonts.css'),'sw.js: шрифты в прекэше');
ok(sw.includes('/programs.html')&&sw.includes('/techsheet.html'),'sw.js: страницы в прекэше');
ok(sw.includes('offline.html'),'sw.js: автономная страница-заглушка');
const precached=[...new Set((sw.match(/"\/[^"]*"/g)||[]).map(x=>x.slice(1,-1)))].filter(u=>!u.startsWith('/api')&&!u.startsWith('/__'));
let miss=0;
for(const u of precached){const r=await fetch(BASE+u);if(r.status!==200){miss++;console.log('     недоступен: '+u);}}
ok(miss===0,'прекэш доступен целиком: '+precached.length+' URL, недоступно '+miss);
console.log('— промышленный UX —');
const calcHtml=(await get('/calc')).text;
const nums=calcHtml.match(/<input[^>]*type="number"[^>]*>/g)||[];
ok(nums.length>0,'калькулятор: числовых полей '+nums.length);
ok(nums.every(t=>t.includes('inputmode="decimal"')&&t.includes('pattern="[0-9]*"')&&t.includes('step="any"')),'калькулятор: inputmode/pattern/step на всех полях');
const ind=(await get('/assets/industrial.js')).text;
ok(ind.includes('navigator.vibrate'),'вибро-отклик navigator.vibrate');
ok(ind.includes('AudioContext'),'звуковой сигнал аварий');
ok(ind.includes('beforeunload'),'защита от случайного закрытия');
ok(ind.includes('localStorage'),'автосохранение в localStorage');
ok(ind.includes("register('/sw.js'"),'регистрация Service Worker');
ok(ind.includes('MutationObserver'),'обработка динамических полей студии');
for(const p of ['/','/calc','/programs','/studio','/techsheet','/program9']){
 const t=(await get(p)).text;
 ok(t.includes('/assets/industrial.js'),p+' — industrial.js');
 ok(t.includes('class="sig-toggle"'),p+' — переключатель сигналов');
 ok(t.includes('class="ts-link"'),p+' — быстрый техлист');
 ok(t.includes('manifest.webmanifest'),p+' — манифест подключён');
 ok(t.includes('content="#071411"'),p+' — theme-color палитры');
}
console.log('— технологический лист —');
const ts=(await get('/techsheet')).text;
ok(ts.includes('data-ts="print"'),'техлист: кнопка печати');
ok(ts.includes('data-ts="copy"'),'техлист: копирование сводки');
ok(ts.includes('data-ts="txt"'),'техлист: выгрузка TXT');
ok(ts.includes('/assets/techsheet.js'),'техлист: модуль подключён');
ok(ts.includes('id="ts-doc"'),'техлист: контейнер документа');
const tsc=(await get('/assets/techsheet.css')).text;
ok(tsc.includes('@page')&&tsc.includes('A4'),'техлист: печать A4');
ok(tsc.includes('@media print'),'техлист: печатные стили');
const tsj=(await get('/assets/techsheet.js')).text;
ok(tsj.includes('clipboard.writeText'),'техлист: буфер обмена');
ok(tsj.includes('window.print()'),'техлист: вызов печати');
const cssNow=(await get('/assets/app.css')).text;
ok(cssNow.includes('--turq:#1FA98F')&&cssNow.includes('--paper:#FAF6EC'),'палитра Полесья не нарушена');

console.log(bad?'\nПРОВАЛЕНО ПРОВЕРОК: '+bad:'\nВСЁ РАБОТАЕТ: палитра Полесья, кириллическая пара, пульт, программы, поиск');
process.exit(bad?1:0);
