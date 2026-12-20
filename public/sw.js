/* Хроматека Полесья — service worker (Netlify build) */
const V='chromateka-c6d61382b6';
const PRECACHE=["/admin.html","/article-aktivnye-krasiteli.html","/article-defekty-krasheniya.html","/article-energiya.html","/article-kontrol-kachestva.html","/article-kontrollery.html","/article-raschet-doz.html","/article-voda-i-stoki.html","/articles.html","/assets/admin.js","/assets/agent.js","/assets/app.css","/assets/app.js","/assets/boot.js","/assets/calc.js","/assets/charts.js","/assets/editor.js","/assets/fonts/golos-text-cyrillic.woff2","/assets/fonts/golos-text-latin.woff2","/assets/fonts/jetbrains-mono-cyrillic.woff2","/assets/fonts/jetbrains-mono-latin.woff2","/assets/fonts/manrope-cyrillic.woff2","/assets/fonts/manrope-latin.woff2","/assets/fonts/oswald-cyrillic.woff2","/assets/fonts/oswald-latin.woff2","/assets/fonts/pt-serif-cyrillic.woff2","/assets/fonts/pt-serif-latin.woff2","/assets/fonts.css","/assets/fonts.preload.txt","/assets/hero-clock.js","/assets/hero.css","/assets/hero.js","/assets/host-badge.js","/assets/icon.svg","/assets/industrial.css","/assets/industrial.js","/assets/labcharts.js","/assets/labdata.js","/assets/ops.js","/assets/opscharts.js","/assets/opsdata.js","/assets/palette.css","/assets/palette.js","/assets/pdata.js","/assets/polesia-team-180.png","/assets/polesia-team-192.png","/assets/polesia-team-32.png","/assets/polesia-team.svg","/assets/polesie-emblem.svg","/assets/programs.js","/assets/pwa-192.png","/assets/pwa-512.png","/assets/pwa-maskable-512.png","/assets/recipes.js","/assets/search-index.json","/assets/studio-polish.css","/assets/studio-polish.js","/assets/studio.css","/assets/studio.js","/assets/techsheet.css","/assets/techsheet.js","/assets/validate.js","/assets/year.js","/calc.html","/glossary.html","/index.html","/lab.html","/machines.html","/manifest.webmanifest","/offline.html","/program9.html","/programs.html","/recipes.html","/robots.txt","/sitemap.xml","/studio.html","/techsheet.html"];
const ALIASES=[{"file":"/admin.html","alias":"/admin"},{"file":"/article-aktivnye-krasiteli.html","alias":"/article-aktivnye-krasiteli"},{"file":"/article-defekty-krasheniya.html","alias":"/article-defekty-krasheniya"},{"file":"/article-energiya.html","alias":"/article-energiya"},{"file":"/article-kontrol-kachestva.html","alias":"/article-kontrol-kachestva"},{"file":"/article-kontrollery.html","alias":"/article-kontrollery"},{"file":"/article-raschet-doz.html","alias":"/article-raschet-doz"},{"file":"/article-voda-i-stoki.html","alias":"/article-voda-i-stoki"},{"file":"/articles.html","alias":"/articles"},{"file":"/calc.html","alias":"/calc"},{"file":"/glossary.html","alias":"/glossary"},{"file":"/lab.html","alias":"/lab"},{"file":"/machines.html","alias":"/machines"},{"file":"/program9.html","alias":"/program9"},{"file":"/programs.html","alias":"/programs"},{"file":"/recipes.html","alias":"/recipes"},{"file":"/studio.html","alias":"/studio"},{"file":"/techsheet.html","alias":"/techsheet"}];
/* Хроматека Полесья — офлайн-first service worker.
   /api/* : сначала сеть, при недоступности — локальное защищённое хранилище.
   Пароль: PBKDF2-SHA256 120k, сессия 24 ч, CSRF-токен. Данные — только в этом браузере. */
const DBN='chroma-local',DBV=1;
const enc=new TextEncoder();
const hex=b=>[...new Uint8Array(b)].map(x=>x.toString(16).padStart(2,'0')).join('');
const rnd=()=>hex(crypto.getRandomValues(new Uint8Array(16)));
function idb(){return new Promise((res,rej)=>{const r=indexedDB.open(DBN,DBV);
 r.onupgradeneeded=()=>{const d=r.result;
  if(!d.objectStoreNames.contains('kv'))d.createObjectStore('kv');
  if(!d.objectStoreNames.contains('recipes'))d.createObjectStore('recipes',{keyPath:'id'});};
 r.onsuccess=()=>res(r.result);r.onerror=()=>rej(r.error);});}
async function kvGet(k){try{const d=await idb();return await new Promise(res=>{const q=d.transaction('kv','readonly').objectStore('kv').get(k);q.onsuccess=()=>res(q.result);q.onerror=()=>res(undefined);});}catch{return undefined}}
async function kvSet(k,v){try{const d=await idb();await new Promise(res=>{const t=d.transaction('kv','readwrite').objectStore('kv').put(v,k);t.onsuccess=()=>res();t.onerror=()=>res();});}catch{}}
async function recAll(){const d=await idb();return new Promise(res=>{const q=d.transaction('recipes','readonly').objectStore('recipes').getAll();q.onsuccess=()=>res(q.result||[]);q.onerror=()=>res([]);});}
async function recPut(r){const d=await idb();await new Promise(res=>{const t=d.transaction('recipes','readwrite').objectStore('recipes').put(r);t.onsuccess=()=>res();t.onerror=()=>res();});}
async function recDel(id){const d=await idb();await new Promise(res=>{const t=d.transaction('recipes','readwrite').objectStore('recipes').delete(id);t.onsuccess=()=>res();t.onerror=()=>res();});}
async function derive(pass,salt){
 const k=await crypto.subtle.importKey('raw',enc.encode(String(pass||'')),'PBKDF2',false,['deriveBits']);
 return hex(await crypto.subtle.deriveBits({name:'PBKDF2',salt:enc.encode(salt),iterations:120000,hash:'SHA-256'},k,256));
}
const csrfOf=t=>crypto.subtle.digest('SHA-256',enc.encode('csrf:'+t)).then(hex);
const json=(o,s)=>new Response(JSON.stringify(o),{status:s||200,headers:{'content-type':'application/json; charset=utf-8','cache-control':'no-store'}});
async function session(){const s=await kvGet('sess');if(!s||!s.token||Date.now()>s.exp)return null;return{token:s.token,csrf:await csrfOf(s.token),user:s.user};}
const SEED=[{id:'r6',name:'Программа 6',tone:'светлый',fix:'20 мин'},{id:'r10',name:'Программа 10',tone:'средний',fix:'40 мин'},{id:'r12',name:'Программа 12',tone:'тёмный',fix:'60 мин'},{id:'r9',name:'Программа 9',tone:'чёрный / бирюза',fix:'70 мин'}];
const MACHINES=[{n:'Эко-блок 1350',t:'Thies',c:'T858',p:'1600 л · 5 рядов · 140 °C'},{n:'Thies TRD',t:'Thies',c:'Setex 737 XL',p:'4200 л · струйный · 140 °C'},{n:'Bellini Leonardo 680',t:'Loris Bellini / OBEM',c:'Leonardo',p:'2400 л · автоклав'},{n:'STALAM RF',t:'STALAM',c:'—',p:'RF 27,12 МГц · сушка бобин'}];
const KB=[
 [['соль','электролит','nacl'],'Соль повышает выборку и вводится ДО красителя. NaCl: светлый 10–20 г/л, средний 30–50, тёмный 60–80, чёрный 80–100. Глауберова соль — дозу ×2. Для бирюзы вводить порционно.'],
 [['щелоч','щёлоч','сода','каустик'],'Щёлочь запускает фиксацию. Сода: 5–25 г/л по тону; каустик 100 %: 1–4 г/л (50 % раствор ×2). Растворять ТОЛЬКО в свежей воде и вводить линейно 15–35 мин. Разовый сброс даёт неисправимую неравномерность.'],
 [['дозир','линейн','градиент'],'Дозирование при изотерме 60 °C — линейное по времени, градиент 0. Краситель: светлый 15 мин, средний 24, тёмный 35, чёрный/бирюза 40–60. Мягчитель — 5–10 мин при 40 °C.'],
 [['миграц','выравнив'],'Миграция — единственное окно выравнивания, до щёлочи. Светлый 10–13 мин, средний 14, тёмный 15, чёрный и бирюза 20–30 мин.'],
 [['фиксац','выдержк'],'Фиксация при 60 °C: светлый 20 мин, средний 40, тёмный 60, чёрный 60–80. pH фиксации 11–13, нейтрализации 6,5–7,0, готовой пряжи 6,0–7,5 (ISO 3071).'],
 [['мылов','отмывк','устойчив'],'Мыловка 95–98 °C с агентом 1–3 г/л, 15–20 мин. При 60 °C гидролизат остаётся в волокне и устойчивость провалится. Для >6 % — два цикла.'],
 [['слив'],'Сливы полные перед нейтрализацией, мыловкой и выгрузкой; частичные — только чтобы освободить объём. На каждом сливе насос СТОП.'],
 [['нейтрал','уксус','кислот'],'Нейтрализация уксусной кислотой 80 %: 0,5–1,5 г/л до pH 6,5–7,0, после полного слива и промывки. Для тёмных — две нейтрализации.'],
 [['мягчит','катион'],'Мягчитель катионный, вводится последним: 40 °C, pH 5–6, 2–4 г/л, линейно 5–10 мин, выдержка 15 мин, не смывается. Только свежая вода — иначе осадок с анионным красителем.'],
 [['бирюз','фталоциан'],'Бирюза — фталоцианиновый краситель: секвестрант обязателен, растворять при 60 °C, электролит порционно, дозирование 30–40 мин, миграция 20–30 мин, отмывка двойная.'],
 [['пятн','осадок','неравномер','полос','дефект'],'Пятна: щёлочь/мягчитель в ванне с красителем, жёсткая вода, неполный слив. Неравномерность: быстрый ввод щёлочи, слабая циркуляция, короткая миграция. Полосы: низкий расход, деформация бобин, воздух.'],
 [['t858','858','контроллер'],'T858 — контроллер Thies Эко-блок 1350. Шаг = 1 главная функция + до 12 параллельных. Старт и Конец подтверждаются автоматически. Насос и реверс — копируемые функции. Аварии: Info / Hold / Stop.'],
 [['програм','пр.9','пр9','пр.6','пр.10','пр.12'],'Программы: пр.6 светлый 38 шагов, пр.10 средний 46, пр.12 тёмный 46, пр.9 глубокий >6 % и бирюза 52 шага с двойной мыловкой и мягчителем. Полные листы — /programs.'],
 [['расчет','расчёт','навеск','owf','модул'],'Краситель кг = % owf × загрузка / 100. Химикат кг = г/л × объём / 1000. Модуль ванны = объём / загрузка. Пример: 200 кг, 1600 л → 1:8; 2 % → 4 кг; соль 40 г/л → 64 кг.']
];
function agentAnswer(q){
 const t=String(q||'').toLowerCase().replace(/ё/g,'е');
 const n=(t.match(/\d+(?:[.,]\d+)?/g)||[]).map(x=>parseFloat(x.replace(',','.')));
 if(/%|owf/.test(t)&&/кг/.test(t)&&n.length>=2){const p=n.find(x=>x<=15)||n[0],l=n.find(x=>x>=20)||n[1];
  return 'Краситель: '+p+' % owf × '+l+' кг / 100 = '+(p/100*l).toFixed(3)+' кг.';}
 if(/г\/л|г \/ л/.test(t)&&n.length>=2){const d=n[0],v=n.find(x=>x>=100)||n[1];
  return 'Навеска: '+d+' г/л × '+v+' л / 1000 = '+(d*v/1000).toFixed(2)+' кг. Для каустика 50 % — ×2.';}
 const hits=KB.filter(([k])=>k.some(w=>t.includes(w))).map(([,a])=>a);
 return hits.length?hits.join('\n\n'):'Локальная база знаний (офлайн). Спросите про соль, щёлочь, дозирование, миграцию, фиксацию, мыловку, сливы, мягчитель, бирюзу, дефекты, T858, программы или расчёт навесок.';
}
async function localApi(req,url){
 const p=url.pathname.replace(/\/+$/,'');
 const body=async()=>{try{return JSON.parse((await req.text())||'{}')}catch{return{}}};
 if(p==='/api/me'){const s=await session();const cred=await kvGet('cred');
  return json(s?{auth:true,csrf:s.csrf,user:s.user,mode:'local'}:{auth:false,mode:'local',setup:!cred});}
 if(p==='/api/login'&&req.method==='POST'){
  const b=await body();let cred=await kvGet('cred');
  if(!cred){const salt=rnd();cred={user:String(b.user||'admin').slice(0,40),salt,hash:await derive(b.pass,salt)};await kvSet('cred',cred);}
  else if(String(b.user||'')!==cred.user||await derive(b.pass,cred.salt)!==cred.hash)return json({error:'Неверный логин или пароль'},401);
  const token=rnd();await kvSet('sess',{token,user:cred.user,exp:Date.now()+86400000});
  return json({ok:true,mode:'local'});}
 if(p==='/api/logout'){await kvSet('sess',null);return json({ok:true});}
 if(p==='/api/machines')return json({items:MACHINES,mode:'local'});
 if(p==='/api/agent'&&req.method==='POST'){const b=await body();return json({answer:agentAnswer(b.q),links:[{href:'/programs',label:'Программы'},{href:'/recipes',label:'Рецептуры'}],source:'offline'});}
 if(p==='/api/recipes'){
  let items=await recAll();
  if(!items.length){for(const r of SEED)await recPut(r);items=await recAll();}
  if(req.method==='GET')return json({items,mode:'local'});
  const s=await session();if(!s)return json({error:'auth'},401);
  if(req.headers.get('x-csrf')!==s.csrf)return json({error:'csrf'},403);
  if(req.method==='POST'){const b=await body();
   if(!b.name||!b.tone)return json({error:'Поля name и tone обязательны'},400);
   await recPut({id:'r'+rnd().slice(0,8),name:String(b.name).slice(0,120),tone:String(b.tone).slice(0,60),fix:String(b.fix||'').slice(0,60)});
   return json({ok:true,items:await recAll()});}
  if(req.method==='DELETE'){const id=url.searchParams.get('id');if(!id)return json({error:'id обязателен'},400);await recDel(id);return json({ok:true,items:await recAll()});}
  return json({error:'method'},405);}
 return json({error:'not found'},404);
}
async function apiFetch(req,url){
 try{
  const ctrl=new AbortController();const t=setTimeout(()=>ctrl.abort(),2500);
  const r=await fetch(req.clone(),{signal:ctrl.signal});clearTimeout(t);
  if(r.ok||r.status===401||r.status===429)return r;
 }catch{}
 try{return await localApi(req,url);}catch(e){return json({error:'Локальное хранилище недоступно'},500);}
}
addEventListener('install',e=>{e.waitUntil((async()=>{
 const c=await caches.open(V);
 await Promise.allSettled(PRECACHE.map(u=>c.add(u)));
 await Promise.allSettled(ALIASES.map(async a=>{try{const r=await fetch(a.file);if(r.ok)await c.put(a.alias,r.clone());}catch{}}));
 await self.skipWaiting();})());});
addEventListener('activate',e=>{e.waitUntil((async()=>{
 const ks=await caches.keys();await Promise.all(ks.filter(k=>k!==V).map(k=>caches.delete(k)));
 await self.clients.claim();})());});
addEventListener('message',e=>{if(e.data&&e.data.type==='SKIP_WAITING')self.skipWaiting();});
addEventListener('fetch',e=>{
 const req=e.request,url=new URL(req.url);
 if(url.origin!==location.origin)return;
 if(url.pathname.startsWith('/api/')){e.respondWith(apiFetch(req,url));return;}
 if(req.method!=='GET')return;
 e.respondWith((async()=>{
  const c=await caches.open(V);
  const hit=await c.match(req,{ignoreSearch:req.mode==='navigate'});
  if(hit){
   if(req.mode==='navigate'||url.pathname.startsWith('/assets/'))
    fetch(req).then(r=>{if(r&&r.ok)c.put(req,r.clone());}).catch(()=>{});
   return hit;}
  try{const r=await fetch(req);if(r&&r.ok)c.put(req,r.clone());return r;}
  catch{
   if(req.mode==='navigate'){const off=await c.match('/offline.html')||await c.match('/');if(off)return off;}
   return new Response('',{status:504,statusText:'Offline'});}
 })());
});
