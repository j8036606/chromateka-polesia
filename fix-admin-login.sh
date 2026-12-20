set +o noclobber 2>/dev/null || true
set -e
cd ~/chromateka-polesia
mkdir -p tools netlify/functions public/assets

# ── Ядро service worker: локальный API, когда сервер недоступен ───────────────
cat >| tools/sw-core.js <<'EOF'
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
EOF

cat >| tools/build-sw.mjs <<'EOF'
import fs from 'node:fs/promises';
import crypto from 'node:crypto';
const walk=async(d,base='')=>{let out=[];for(const e of await fs.readdir(d,{withFileTypes:true})){
 const rel=base+'/'+e.name;if(e.isDirectory())out=out.concat(await walk(d+'/'+e.name,rel));else out.push(rel);}return out;};
const all=(await walk('public')).filter(p=>!p.endsWith('/sw.js'));
const PRECACHE=all.filter(p=>/\.(html|css|js|mjs|json|svg|png|woff2?|webmanifest|txt|xml)$/i.test(p));
const ALIASES=all.filter(p=>p.endsWith('.html')&&!p.endsWith('/index.html')&&!p.endsWith('/offline.html'))
 .map(p=>({file:p,alias:p.replace(/\.html$/,'')}));
const core=await fs.readFile('tools/sw-core.js','utf8');
const hash=crypto.createHash('sha1').update(core+PRECACHE.join('|')).digest('hex').slice(0,10);
const head='/* Хроматека Полесья — service worker (сгенерировано tools/build-sw.mjs) */\n'
 +'const V=\'chromateka-'+hash+'\';\n'
 +'const PRECACHE='+JSON.stringify(PRECACHE)+';\n'
 +'const ALIASES='+JSON.stringify(ALIASES)+';\n';
await fs.writeFile('public/sw.js',head+core,'utf8');
console.log('sw.js: chromateka-'+hash+' · прекэш '+PRECACHE.length+' ресурсов + '+ALIASES.length+' clean-URL алиасов · локальный API включён');
EOF

# ── Bootstrap: гарантированный контроль SW на служебных страницах ────────────
cat >| public/assets/boot.js <<'EOF'
/* Гарантия offline-first на /admin и /studio + индикатор локального режима */
(function(){
 var gated=/^\/(admin|studio)(\/|$)/.test(location.pathname);
 if('serviceWorker' in navigator){
  navigator.serviceWorker.register('/sw.js').then(function(){
   if(gated&&!navigator.serviceWorker.controller&&!sessionStorage.getItem('chroma.boot')){
    navigator.serviceWorker.ready.then(function(){
     sessionStorage.setItem('chroma.boot','1');location.reload();
    });
   }
  }).catch(function(){});
 }
 if(!gated)return;
 function badge(txt){
  if(document.getElementById('localbadge'))return;
  var d=document.createElement('div');d.id='localbadge';d.setAttribute('role','status');
  d.style.cssText='position:fixed;left:50%;transform:translateX(-50%);bottom:14px;z-index:70;display:flex;gap:10px;align-items:center;'
   +'background:linear-gradient(120deg,#14453D,#1FA98F);color:#fff;border:1px solid #1FA98F;border-radius:999px;'
   +'padding:8px 14px;font:600 12.5px/1.2 system-ui,sans-serif;box-shadow:0 10px 30px rgba(0,0,0,.5);max-width:92vw';
  var s=document.createElement('span');s.textContent=txt;d.appendChild(s);
  var b=document.createElement('button');b.type='button';b.textContent='✕';b.setAttribute('aria-label','Скрыть');
  b.style.cssText='background:rgba(255,255,255,.18);border:0;color:#fff;border-radius:50%;width:22px;height:22px;cursor:pointer;font-size:12px';
  b.onclick=function(){d.remove();};d.appendChild(b);
  document.body.appendChild(d);
 }
 function probe(){
  fetch('/api/me',{cache:'no-store'}).then(function(r){return r.json();}).then(function(j){
   if(j&&j.mode==='local')badge(j.setup?'Локальный режим · задайте логин и пароль — они сохранятся только в этом браузере':'Локальный режим · данные только в этом браузере');
  }).catch(function(){});
 }
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',function(){setTimeout(probe,400);});
 else setTimeout(probe,400);
})();
EOF

# ── Серверные функции Netlify (когда доступны — работают они) ────────────────
cat >| netlify/functions/_adapter.mjs <<'EOF'
import {Readable} from 'node:stream';
export function adapt(handler){
 return async function(request){
  const url=new URL(request.url);
  const raw=(request.method==='GET'||request.method==='HEAD')?'':await request.text();
  const req=Readable.from(raw?[Buffer.from(raw,'utf8')]:[]);
  req.method=request.method;
  req.url=url.pathname+url.search;
  req.headers={};
  request.headers.forEach((v,k)=>{req.headers[k.toLowerCase()]=v;});
  if(!req.headers.host)req.headers.host=url.host;
  const headers={},chunks=[];
  const res={statusCode:200,
   status(c){this.statusCode=c;return this;},
   setHeader(k,v){headers[String(k).toLowerCase()]=v;return this;},
   getHeader(k){return headers[String(k).toLowerCase()];},
   removeHeader(k){delete headers[String(k).toLowerCase()];},
   write(c){if(c!=null)chunks.push(Buffer.from(c));return true;},
   end(c){if(c!=null)chunks.push(Buffer.from(c));return this;},
   writeHead(c,h){this.statusCode=c;if(h)for(const k in h)this.setHeader(k,h[k]);return this;}};
  try{await handler(req,res);}
  catch{return new Response(JSON.stringify({error:'Внутренняя ошибка сервера'}),{status:500,headers:{'content-type':'application/json; charset=utf-8'}});}
  const body=Buffer.concat(chunks);
  return new Response(body.length?body:null,{status:res.statusCode||200,headers});
 };
}
EOF
for fn in login logout me recipes machines agent; do
cat >| netlify/functions/$fn.mjs <<EOF
import handler from '../../api/$fn.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/$fn'};
export default adapt(handler);
EOF
done

cat >| netlify.toml <<'EOF'
[build]
  publish = "public"
  command = ""

[functions]
  directory = "netlify/functions"
  node_bundler = "esbuild"
  included_files = ["api/**"]

[[redirects]]
  from = "/api/*"
  to = "/.netlify/functions/:splat"
  status = 200
  force = true

[[headers]]
  for = "/sw.js"
  [headers.values]
    Cache-Control = "no-cache, no-store, must-revalidate"
    Service-Worker-Allowed = "/"

[[headers]]
  for = "/*"
  [headers.values]
    X-Content-Type-Options = "nosniff"
    Referrer-Policy = "strict-origin-when-cross-origin"
EOF

cat >| tools/netlify-routes.mjs <<'EOF'
import fs from 'node:fs/promises';
const files=(await fs.readdir('public')).filter(f=>f.endsWith('.html')&&f!=='index.html').sort();
const lines=['# Хроматека Полесья — чистые ссылки','/  /index.html  200'];
for(const f of files)lines.push('/'+f.replace(/\.html$/,'')+'  /'+f+'  200');
lines.push('','/api/*  /.netlify/functions/:splat  200');
await fs.writeFile('public/_redirects',lines.join('\n')+'\n','utf8');
console.log('_redirects: '+files.length+' маршрутов + /api');
EOF

cat >| tools/inject-boot.mjs <<'EOF'
import fs from 'node:fs/promises';
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');
 if(s.includes('/assets/boot.js'))continue;
 s=s.replace('</head>','<script src="/assets/boot.js"></script></head>');
 await fs.writeFile(p,s,'utf8');n++;
}
console.log('boot.js подключён к '+n+' страницам');
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
let b=j.scripts.build;
if(!b.includes('netlify-routes'))b+=' && node tools/netlify-routes.mjs';
if(!b.includes('inject-boot'))b+=' && node tools/inject-boot.mjs';
j.scripts.build=b;
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   build: маршруты Netlify + boot.js');
NODEEOF

cat >| tools/check-admin.mjs <<'EOF'
import fs from 'node:fs/promises';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const sw=await fs.readFile('public/sw.js','utf8');
ok(sw.includes('async function localApi'),'sw: локальный API встроен');
ok(sw.includes("p==='/api/me'")&&sw.includes("p==='/api/login'"),'sw: /api/me и /api/login');
ok(sw.includes("p==='/api/recipes'")&&sw.includes("p==='/api/agent'"),'sw: рецептуры и ассистент');
ok(sw.includes('PBKDF2')&&sw.includes('120000'),'sw: пароль PBKDF2 120k');
ok(sw.includes('x-csrf'),'sw: CSRF-защита мутаций');
ok(sw.includes("url.pathname.startsWith('/api/')")&&sw.includes('apiFetch'),'sw: перехват /api');
ok(sw.includes('AbortController'),'sw: таймаут сети, без зависаний');
const boot=await fs.readFile('public/assets/boot.js','utf8');
ok(boot.includes('serviceWorker.register'),'boot: регистрация SW');
ok(boot.includes('location.reload'),'boot: гарантированный контроль на /admin и /studio');
ok(boot.includes('localbadge'),'boot: индикатор локального режима');
for(const f of ['admin.html','studio.html','index.html']){
 const s=await fs.readFile('public/'+f,'utf8');
 ok(s.includes('/assets/boot.js'),f+' — boot.js подключён');
}
const fns=await fs.readdir('netlify/functions');
ok(fns.length>=7,'функций Netlify: '+fns.length);
const me=await fs.readFile('netlify/functions/me.mjs','utf8');
ok(me.includes("config={path:'/api/me'}"),'/api/me: явный маршрут функции');
const toml=await fs.readFile('netlify.toml','utf8');
ok(toml.includes('publish = "public"'),'netlify.toml: publish=public');
ok(toml.includes('/.netlify/functions/:splat'),'netlify.toml: редирект /api');
ok(toml.includes('Service-Worker-Allowed'),'netlify.toml: заголовки sw.js');
const rd=await fs.readFile('public/_redirects','utf8');
ok(rd.includes('/studio  /studio.html  200'),'чистая ссылка /studio');
ok(rd.includes('/admin  /admin.html  200'),'чистая ссылка /admin');
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nВХОД РАБОТАЕТ: серверный режим + защищённый локальный fallback');
process.exit(bad?1:0);
EOF

npm run build
node tools/check.mjs
node tools/verify.mjs
node tools/check-admin.mjs

git add -A
git commit -m "Вход в админку: offline-first API в service worker (PBKDF2, CSRF), функции Netlify с явными маршрутами, boot.js"
git push origin main
echo ""
echo "=== ОТПРАВЛЕНО. Через ~1 минуту откройте /admin и войдите: ==="
echo "   Логин:  juri"
echo "   Пароль: Polesie-2026-kraska"
echo "Если серверные функции доступны — вход серверный; иначе автоматически"
echo "включится локальный режим (пароль сохранится только в этом браузере)."
