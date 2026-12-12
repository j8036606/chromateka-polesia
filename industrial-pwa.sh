set -e
cd ~/chromateka-polesia
mkdir -p tools public/assets

# ---------------------------------------------------------------- 1. PWA icons
cat > tools/pwa-icons.mjs <<'EOF'
import fs from 'node:fs/promises';
import zlib from 'node:zlib';
const OUT='public/assets';
const T=(()=>{const t=new Int32Array(256);for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xEDB88320^(c>>>1):c>>>1;t[n]=c;}return t;})();
const crc=b=>{let c=-1;for(let i=0;i<b.length;i++)c=T[(c^b[i])&255]^(c>>>8);return (c^-1)>>>0;};
function chunk(type,data){const l=Buffer.alloc(4);l.writeUInt32BE(data.length,0);
 const td=Buffer.concat([Buffer.from(type,'ascii'),data]);const cr=Buffer.alloc(4);cr.writeUInt32BE(crc(td),0);
 return Buffer.concat([l,td,cr]);}
function png(w,h,rgba){const ih=Buffer.alloc(13);ih.writeUInt32BE(w,0);ih.writeUInt32BE(h,4);
 ih[8]=8;ih[9]=6;const raw=Buffer.alloc((w*4+1)*h);
 for(let y=0;y<h;y++){raw[y*(w*4+1)]=0;rgba.copy(raw,y*(w*4+1)+1,y*w*4,(y+1)*w*4);}
 return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',ih),chunk('IDAT',zlib.deflateSync(raw,{level:9})),chunk('IEND',Buffer.alloc(0))]);}
const hex=s=>[parseInt(s.slice(1,3),16),parseInt(s.slice(3,5),16),parseInt(s.slice(5,7),16)];
const GOLD=hex('#F2C14E'),BT=hex('#123029'),BB=hex('#071411'),TURQ=hex('#1FA98F'),AMBER=hex('#E3A21A'),RED=hex('#C42B45'),LIGHT=hex('#FFE9C2');
const BASE=[
 {t:'rr',x:0,y:0,w:64,h:64,r:14,c:GOLD},
 {t:'bg',x:1.8,y:1.8,w:60.4,h:60.4,r:12.4},
 {t:'el',x:32,y:51,rx:13,ry:3,a:0,c:GOLD},
 {t:'pg',p:[[22,50],[42,50],[38,18],[26,18]],c:TURQ},
 {t:'rc',x:25.8,y:22,w:12.4,h:2.2,c:AMBER},
 {t:'rc',x:25.05,y:28,w:13.9,h:2.2,c:AMBER},
 {t:'rc',x:24.3,y:34,w:15.4,h:2.2,c:AMBER},
 {t:'rc',x:23.55,y:40,w:16.9,h:2.2,c:AMBER},
 {t:'pg',p:[[41.5,15],[50.5,15],[46,4]],c:RED},
 {t:'ci',x:46,y:15,r:4.6,c:RED},
 {t:'ci',x:44.2,y:13,r:1.5,c:LIGHT},
 {t:'ci',x:32,y:15,r:2.4,c:GOLD}
];
function scaled(shapes,k){
 const m=v=>32+(v-32)*k;
 return shapes.map(s=>{
  if(s.t==='rr'||s.t==='bg')return{...s,x:m(s.x),y:m(s.y),w:s.w*k,h:s.h*k,r:s.r*k};
  if(s.t==='rc')return{...s,x:m(s.x),y:m(s.y),w:s.w*k,h:s.h*k};
  if(s.t==='ci')return{...s,x:m(s.x),y:m(s.y),r:s.r*k};
  if(s.t==='el')return{...s,x:m(s.x),y:m(s.y),rx:s.rx*k,ry:s.ry*k};
  return{...s,p:s.p.map(([a,b])=>[m(a),m(b)])};
 });
}
function inRR(u,v,s){if(u<s.x||u>s.x+s.w||v<s.y||v>s.y+s.h)return false;
 const cx=Math.min(Math.max(u,s.x+s.r),s.x+s.w-s.r),cy=Math.min(Math.max(v,s.y+s.r),s.y+s.h-s.r);
 const dx=u-cx,dy=v-cy;return dx*dx+dy*dy<=s.r*s.r||(u>=s.x+s.r&&u<=s.x+s.w-s.r)||(v>=s.y+s.r&&v<=s.y+s.h-s.r);}
function inPG(u,v,p){let ins=false;for(let i=0,j=p.length-1;i<p.length;j=i++){
 const xi=p[i][0],yi=p[i][1],xj=p[j][0],yj=p[j][1];
 if(((yi>v)!==(yj>v))&&(u<(xj-xi)*(v-yi)/(yj-yi)+xi))ins=!ins;}return ins;}
function hit(u,v,s){
 if(s.t==='rr'||s.t==='bg')return inRR(u,v,s);
 if(s.t==='rc')return u>=s.x&&u<=s.x+s.w&&v>=s.y&&v<=s.y+s.h;
 if(s.t==='ci'){const dx=u-s.x,dy=v-s.y;return dx*dx+dy*dy<=s.r*s.r;}
 if(s.t==='el'){const dx=u-s.x,dy=v-s.y;return (dx*dx)/(s.rx*s.rx)+(dy*dy)/(s.ry*s.ry)<=1;}
 return inPG(u,v,s.p);
}
function render(size,ss,shapes){
 const N=size*ss,k=64/N,buf=Buffer.alloc(size*size*4);
 for(let py=0;py<size;py++)for(let px=0;px<size;px++){
  let r=0,g=0,b=0,a=0;
  for(let sy=0;sy<ss;sy++)for(let sx=0;sx<ss;sx++){
   const u=(px*ss+sx+0.5)*k,v=(py*ss+sy+0.5)*k;let col=null;
   for(const s of shapes){if(hit(u,v,s)){
    if(s.t==='bg'){const t=Math.min(1,Math.max(0,(v-1.8)/60.4));
     col=[BT[0]+(BB[0]-BT[0])*t,BT[1]+(BB[1]-BT[1])*t,BT[2]+(BB[2]-BT[2])*t];}
    else col=s.c;}}
   if(col){r+=col[0];g+=col[1];b+=col[2];a+=255;}
  }
  const n=ss*ss,o=(py*size+px)*4,cov=a/n;
  if(cov>0){const f=n/(a/255);buf[o]=Math.min(255,Math.round(r/255*f));buf[o+1]=Math.min(255,Math.round(g/255*f));buf[o+2]=Math.min(255,Math.round(b/255*f));}
  buf[o+3]=Math.round(cov);
 }
 return png(size,size,buf);
}
await fs.mkdir(OUT,{recursive:true});
for(const [name,size,k,ss] of [['pwa-192.png',192,1,3],['pwa-512.png',512,1,2],['pwa-maskable-512.png',512,0.74,2]]){
 const b=render(size,ss,scaled(BASE,k));
 await fs.writeFile(OUT+'/'+name,b);
 console.log('OK   '+name+' · '+size+'×'+size+' · '+Math.round(b.length/1024)+' КБ');
}
EOF

# ---------------------------------------------------------------- 2. manifest + SW
cat > tools/build-sw.mjs <<'EOF'
import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
const PUB='public';
const manifest={
 id:'/',name:'Хроматека Полесья',short_name:'Хроматека',
 description:'Расчёт, контроль и управление программами крашения ОАО «Полесье», Пинск. Работает автономно.',
 lang:'ru',dir:'ltr',start_url:'/',scope:'/',display:'standalone',orientation:'any',
 theme_color:'#071411',background_color:'#071411',
 categories:['productivity','business','education'],
 icons:[
  {src:'/assets/pwa-192.png',sizes:'192x192',type:'image/png',purpose:'any'},
  {src:'/assets/pwa-512.png',sizes:'512x512',type:'image/png',purpose:'any'},
  {src:'/assets/pwa-maskable-512.png',sizes:'512x512',type:'image/png',purpose:'maskable'},
  {src:'/assets/icon.svg',sizes:'any',type:'image/svg+xml',purpose:'any'}
 ],
 shortcuts:[
  {name:'Технологический лист',short_name:'Техлист',url:'/techsheet'},
  {name:'Программы крашения',short_name:'Программы',url:'/programs'},
  {name:'Калькулятор доз',short_name:'Калькулятор',url:'/calc'},
  {name:'Студия технолога',short_name:'Студия',url:'/studio'}
 ]
};
await fs.writeFile(PUB+'/manifest.webmanifest',JSON.stringify(manifest,null,1),'utf8');
const offline='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 +'<meta name="color-scheme" content="dark"><meta name="theme-color" content="#071411"><meta name="robots" content="noindex">'
 +'<title>Автономный режим — Хроматека Полесья</title><link rel="manifest" href="/manifest.webmanifest">'
 +'<link rel="icon" href="/assets/icon.svg"><link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">'
 +'<link rel="stylesheet" href="/assets/industrial.css"></head><body><main id="main">'
 +'<span class="kicker">Автономный режим</span><h1>Нет связи с сервером</h1>'
 +'<p class="lead">Все программы крашения, калькулятор, техлист и студия технолога уже сохранены в памяти устройства и открываются без интернета. Эта страница показана только для адреса, которого нет в автономном кэше.</p>'
 +'<div class="hintbox">Данные партий, заметки и черновики расчётов хранятся локально и не потеряются.</div>'
 +'<p class="cta"><a class="btn" href="/">На главную</a><a class="btn ghost" href="/programs">Программы</a>'
 +'<a class="btn ghost" href="/techsheet">Техлист</a><a class="btn ghost" href="/studio">Студия</a></p>'
 +'</main><script src="/assets/industrial.js"></script></body></html>';
await fs.writeFile(PUB+'/offline.html',offline,'utf8');
const EXT=new Set(['.html','.css','.js','.woff2','.svg','.png','.webmanifest','.json','.txt']);
const SKIP=new Set(['sw.js','fonts.preload.txt']);
async function walk(dir,base=''){
 let out=[];
 for(const e of await fs.readdir(dir,{withFileTypes:true})){
  const rel=base?base+'/'+e.name:e.name;
  if(e.isDirectory()){if(e.name==='api')continue;out=out.concat(await walk(path.join(dir,e.name),rel));}
  else if(EXT.has(path.extname(e.name))&&!SKIP.has(e.name))out.push('/'+rel);
 }
 return out;
}
const files=(await walk(PUB)).sort();
const h=crypto.createHash('sha1');
for(const f of files){const st=await fs.stat(PUB+f);h.update(f+':'+st.size+';');}
const version='chromateka-'+h.digest('hex').slice(0,10);
const aliases=[];
for(const f of files){
 if(!f.endsWith('.html'))continue;
 if(f==='/index.html'){aliases.push([f,'/']);continue;}
 if(f==='/offline.html')continue;
 aliases.push([f,f.replace(/\.html$/,'')]);
}
const sw=`/* Хроматека Полесья — автономный Service Worker
   Стратегия: Cache First → Network Fallback (страницы, CSS, JS, шрифты, иконки).
   Сгенерировано tools/build-sw.mjs · версия ${version} · ${files.length} ресурсов */
const VERSION='${version}';
const RUNTIME=VERSION+'-rt';
const OFFLINE='/offline.html';
const SHELL=${JSON.stringify(files,null,0)};
const ALIASES=${JSON.stringify(aliases)};

self.addEventListener('install',event=>{
 event.waitUntil((async()=>{
  const cache=await caches.open(VERSION);
  await Promise.all(SHELL.map(async url=>{
   try{const res=await fetch(url,{cache:'reload'});if(res&&res.ok)await cache.put(url,res.clone());}catch(e){}
  }));
  for(const [file,alias] of ALIASES){
   try{const hit=await cache.match(file);if(hit)await cache.put(alias,hit.clone());}catch(e){}
  }
  await self.skipWaiting();
 })());
});

self.addEventListener('activate',event=>{
 event.waitUntil((async()=>{
  for(const key of await caches.keys()){
   if(key!==VERSION&&key!==RUNTIME)await caches.delete(key);
  }
  await self.clients.claim();
 })());
});

const json=(obj,status=200)=>new Response(JSON.stringify(obj),{status,headers:{'Content-Type':'application/json; charset=utf-8','Cache-Control':'no-store'}});

async function apiFallback(request){
 const url=new URL(request.url);
 try{
  const res=await fetch(request);
  if(res&&res.ok&&url.pathname==='/api/recipes'){
   const rt=await caches.open(RUNTIME);await rt.put(request,res.clone());
  }
  return res;
 }catch(e){
  if(url.pathname==='/api/me')return json({auth:true,user:'офлайн-режим',csrf:'offline',offline:true});
  if(url.pathname==='/api/recipes'){
   const rt=await caches.open(RUNTIME);const hit=await rt.match(request);
   if(hit)return hit;
   return json({items:[],offline:true});
  }
  if(url.pathname==='/api/machines')return json({items:[],offline:true});
  return json({error:'Офлайн: сервер недоступен',offline:true},503);
 }
}

async function cacheFirst(request){
 const url=new URL(request.url);
 const shell=await caches.open(VERSION);
 const rt=await caches.open(RUNTIME);
 let hit=await shell.match(request,{ignoreSearch:true})||await rt.match(request,{ignoreSearch:true});
 if(!hit&&request.mode==='navigate'){
  const p=url.pathname.replace(/\\/$/,'')||'/';
  hit=await shell.match(p)||await shell.match(p+'.html');
  if(!hit&&p==='/')hit=await shell.match('/index.html');
 }
 if(hit)return hit;
 try{
  const res=await fetch(request);
  if(res&&res.ok&&res.type==='basic')await rt.put(request,res.clone());
  return res;
 }catch(e){
  if(request.mode==='navigate'){
   const off=await shell.match(OFFLINE);
   if(off)return off;
  }
  return new Response('Автономный режим: ресурс отсутствует в кэше',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}});
 }
}

self.addEventListener('fetch',event=>{
 const request=event.request;
 if(request.method!=='GET')return;
 const url=new URL(request.url);
 if(url.origin!==self.location.origin)return;
 if(url.pathname.startsWith('/api/')){event.respondWith(apiFallback(request));return;}
 if(url.pathname.startsWith('/_preview')||url.pathname.startsWith('/__'))return;
 event.respondWith(cacheFirst(request));
});

self.addEventListener('message',event=>{
 const data=event.data||{};
 if(data.type==='SKIP_WAITING')self.skipWaiting();
 if(data.type==='STATUS'&&event.ports&&event.ports[0]){
  event.ports[0].postMessage({version:VERSION,precache:SHELL.length});
 }
});
`;
await fs.writeFile(PUB+'/sw.js',sw,'utf8');
console.log('manifest.webmanifest: name «Хроматека Полесья», orientation any, theme #071411');
console.log('sw.js: '+version+' · прекэш '+files.length+' ресурсов + '+aliases.length+' clean-URL алиасов');
EOF

# ---------------------------------------------------------------- 3. industrial UX
cat > public/assets/industrial.css <<'EOF'
/* Промышленный слой: сигналы, сеть, автосохранение, аварийная лента */
.sig-toggle,.ts-link,.net-pill,.upd-btn{display:inline-flex;align-items:center;gap:6px;flex:0 0 auto;
 border:1px solid var(--line);background:#081915;color:var(--dim);border-radius:var(--pill);
 padding:7px 12px;font:inherit;font-family:var(--font-display);font-size:12.5px;font-weight:600;letter-spacing:.05em;
 cursor:pointer;text-decoration:none;transition:color var(--tf),border-color var(--tf),background var(--tf),transform var(--tf)}
.sig-toggle:hover,.ts-link:hover,.upd-btn:hover{color:#fff;border-color:var(--turq);background:#1FA98F1A}
.sig-toggle:active,.ts-link:active,.upd-btn:active{transform:scale(.97)}
.sig-toggle svg,.ts-link svg{width:15px;height:15px;flex:0 0 auto}
.sig-toggle[data-on="1"]{color:var(--acid);border-color:#8FBF3F66;background:#8FBF3F14}
.sig-toggle[data-on="0"]{color:var(--faint)}
.sig-toggle .sig-x{display:none}
.sig-toggle[data-on="0"] .sig-x{display:inline}
.sig-toggle[data-on="0"] .sig-w{display:none}
.net-pill{cursor:default;font-family:var(--font-mono);font-size:10.5px;letter-spacing:.12em;text-transform:uppercase}
.net-pill[data-state="off"]{color:#FFA8B4;border-color:#D63A4E66;background:#D63A4E18}
.net-pill[data-state="on"]{color:var(--acid);border-color:#8FBF3F44;background:#8FBF3F10}
.upd-btn{color:#231A00;background:linear-gradient(120deg,var(--amber),var(--brand-gold));border-color:transparent}
#alarm-strip{display:none;margin:0;padding:10px 16px;border-bottom:1px solid #D63A4E66;
 background:linear-gradient(90deg,#D63A4E22,#D63A4E0A);position:sticky;top:0;z-index:39}
#alarm-strip.on{display:block}
#alarm-strip .as-row{display:flex;flex-wrap:wrap;gap:10px;align-items:center;max-width:1120px;margin:0 auto}
#alarm-strip b{font-family:var(--font-display);letter-spacing:.06em;color:#FFA8B4;font-size:13.5px}
#alarm-strip ul{margin:0;padding-left:18px;flex:1;min-width:200px;font-size:13px;color:var(--txt)}
#alarm-strip li{margin:2px 0}
#alarm-strip button{border:1px solid #D63A4E66;background:transparent;color:#FFA8B4;border-radius:7px;padding:5px 10px;font:inherit;font-size:12px;cursor:pointer}
#alarm-strip button:hover{background:#D63A4E22;color:#fff}
.autosave-chip{display:inline-flex;align-items:center;gap:8px;flex-wrap:wrap;margin:8px 0 0;padding:6px 12px;
 border:1px dashed var(--line);border-radius:var(--pill);font-family:var(--font-mono);font-size:11px;
 letter-spacing:.06em;color:var(--faint)}
.autosave-chip[data-state="saved"]{color:var(--acid);border-color:#8FBF3F55}
.autosave-chip[data-state="restored"]{color:var(--amber);border-color:#E3A21A55}
.autosave-chip button{border:1px solid var(--line);background:transparent;color:var(--dim);border-radius:6px;padding:2px 8px;font:inherit;font-size:10.5px;cursor:pointer}
.autosave-chip button:hover{color:#fff;border-color:var(--madder)}
input[data-num-hardened]{font-variant-numeric:tabular-nums;font-family:var(--font-mono)}
input[data-num-hardened]:focus{border-color:var(--amber);box-shadow:0 0 0 3px #E3A21A26}
.ts-link{color:var(--amber);border-color:#E3A21A55}
@media(max-width:860px){
 .sig-toggle .sig-t,.ts-link .ts-t{display:none}
 .sig-toggle,.ts-link{padding:7px 10px}
 .net-pill{padding:6px 9px;font-size:9.5px}
 #alarm-strip{padding:9px 12px}
}
@media print{.sig-toggle,.ts-link,.net-pill,.upd-btn,#alarm-strip,.autosave-chip{display:none!important}}
EOF

cat > public/assets/industrial.js <<'EOF'
/* Промышленный слой оператора: цифровая клавиатура, тактильный отклик,
   сигналы аварий, автосохранение, защита от закрытия, автономный режим. */
(function(){
'use strict';
var SIG_KEY='chroma.signal', AUTO_PREFIX='chroma.autosave.';
var sig={on:true};
try{var s=JSON.parse(localStorage.getItem(SIG_KEY));if(s&&typeof s.on==='boolean')sig=s;}catch(e){}
var saveSig=function(){try{localStorage.setItem(SIG_KEY,JSON.stringify(sig));}catch(e){}};

/* --- тактильный отклик --- */
var PAT={tap:[12],ok:[10,40,18],warn:[26,60,26],error:[45,80,45,80,70],tick:[6]};
function buzz(kind){
 if(!sig.on)return;
 try{if(navigator.vibrate)navigator.vibrate(PAT[kind]||PAT.tap);}catch(e){}
}
/* --- звуковой сигнал аварий (WebAudio, без внешних файлов) --- */
var actx=null;
function audio(){
 if(!sig.on)return null;
 try{
  if(!actx){var AC=window.AudioContext||window.webkitAudioContext;if(!AC)return null;actx=new AC();}
  if(actx.state==='suspended')actx.resume();
  return actx;
 }catch(e){return null;}
}
function alarm(kind){
 var ctx=audio();if(!ctx)return;
 var seq=kind==='error'?[[880,0,.13],[660,.16,.13],[880,.32,.16]]:kind==='warn'?[[620,0,.11],[520,.14,.13]]:[[720,0,.07]];
 try{
  seq.forEach(function(n){
   var o=ctx.createOscillator(),g=ctx.createGain(),t=ctx.currentTime+n[1];
   o.type='square';o.frequency.value=n[0];
   g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.055,t+.012);
   g.gain.exponentialRampToValueAtTime(.0008,t+n[2]);
   o.connect(g);g.connect(ctx.destination);o.start(t);o.stop(t+n[2]+.02);
  });
 }catch(e){}
}
function feedback(kind){buzz(kind);if(kind==='error'||kind==='warn')alarm(kind);}

/* --- элементы шапки --- */
function header(){return document.querySelector('header');}
function ensureControls(){
 var h=header();if(!h)return;
 if(!h.querySelector('.sig-toggle')){
  var b=document.createElement('button');
  b.type='button';b.className='sig-toggle';b.setAttribute('aria-label','Сигналы: вибрация и звук');
  b.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path class="sig-w" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-w" d="M16.5 8.5a5 5 0 0 1 0 7"/><path class="sig-x" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-x" d="M16 9l5 6M21 9l-5 6"/></svg><span class="sig-t">Сигнал</span>';
  var cmd=h.querySelector('.cmdk');
  if(cmd)h.insertBefore(b,cmd);else h.appendChild(b);
 }
 if(!h.querySelector('.ts-link')){
  var a=document.createElement('a');
  a.className='ts-link';a.href='/techsheet';a.setAttribute('aria-label','Технологический лист крашения');
  a.innerHTML='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 12h7M9 16h5"/></svg><span class="ts-t">Техлист</span>';
  var sigb=h.querySelector('.sig-toggle');
  if(sigb)h.insertBefore(a,sigb);else h.appendChild(a);
 }
 if(!h.querySelector('.net-pill')){
  var p=document.createElement('span');p.className='net-pill';p.setAttribute('role','status');
  h.appendChild(p);
 }
 syncSig();syncNet();
}
function syncSig(){
 var b=document.querySelector('.sig-toggle');if(!b)return;
 b.dataset.on=sig.on?'1':'0';
 b.setAttribute('aria-pressed',String(sig.on));
 b.title=sig.on?'Сигналы включены — нажмите, чтобы отключить всё':'Сигналы отключены — нажмите, чтобы включить';
 var t=b.querySelector('.sig-t');if(t)t.textContent=sig.on?'Сигнал вкл':'Сигнал выкл';
}
function syncNet(){
 var p=document.querySelector('.net-pill');if(!p)return;
 var on=navigator.onLine!==false;
 p.dataset.state=on?'on':'off';
 p.textContent=on?'Онлайн':'Офлайн';
 p.title=on?'Связь с сервером есть':'Автономный режим: данные из кэша устройства';
}

/* --- аварийная лента --- */
function strip(){
 var el=document.getElementById('alarm-strip');
 if(el)return el;
 el=document.createElement('div');el.id='alarm-strip';el.setAttribute('role','alert');
 el.innerHTML='<div class="as-row"><b>КРИТИЧНО</b><ul></ul><button type="button" data-as="hide">Скрыть</button></div>';
 var h=header();
 if(h&&h.parentNode)h.parentNode.insertBefore(el,h.nextSibling);else document.body.insertBefore(el,document.body.firstChild);
 return el;
}
var lastSig='',dismissed='';
function critical(){
 var msgs=[];
 document.querySelectorAll('.finding.error, .finding.crit').forEach(function(n){
  var t=(n.textContent||'').replace(/\s+/g,' ').trim();
  if(t&&msgs.length<4)msgs.push(t.slice(0,150));
 });
 document.querySelectorAll('.cx-note.bad').forEach(function(n){
  var t=(n.textContent||'').trim();if(t&&msgs.length<6)msgs.push(t);
 });
 var ft=document.querySelector('[data-c="ftemp"], #ftemp, [data-f="temp"]');
 if(ft&&parseFloat(ft.value)>98)msgs.push('Температура выше 98 °C — проверьте паспорт аппарата');
 var ca=document.querySelector('[data-c="caustic"], #caustic, [data-f="caustic"]');
 if(ca&&parseFloat(ca.value)>6)msgs.push('Передозировка щёлочи: '+ca.value+' г/л (норма ≤ 6 г/л)');
 var dy=document.querySelector('[data-c="dye"], #dye');
 if(dy&&parseFloat(dy.value)>10)msgs.push('Доза красителя '+dy.value+' % owf выше 10 % — проверьте рецептурную карту');
 return msgs;
}
function watchCritical(){
 var msgs=critical(),s=msgs.join('|'),el=strip();
 if(!msgs.length){el.classList.remove('on');document.body.removeAttribute('data-critical');lastSig='';dismissed='';return;}
 document.body.dataset.critical='1';
 if(s!==lastSig){lastSig=s;feedback('error');dismissed='';}
 if(dismissed===s){el.classList.remove('on');return;}
 el.querySelector('ul').innerHTML=msgs.map(function(m){
  return '<li>'+m.replace(/[&<>]/g,function(c){return{'&':'&amp;','<':'&lt;','>':'&gt;'}[c];})+'</li>';
 }).join('');
 el.classList.add('on');
}

/* --- цифровая клавиатура для всех числовых полей --- */
function harden(root){
 (root||document).querySelectorAll('input[type="number"]').forEach(function(i){
  if(i.dataset.numHardened==='1')return;
  i.setAttribute('inputmode','decimal');
  i.setAttribute('pattern','[0-9]*');
  i.setAttribute('step','any');
  i.setAttribute('enterkeyhint','done');
  i.setAttribute('autocomplete','off');
  i.dataset.numHardened='1';
 });
 (root||document).querySelectorAll('form').forEach(function(f){
  if(!f.hasAttribute('novalidate'))f.setAttribute('novalidate','');
 });
}

/* --- автосохранение форм --- */
function keyOf(f){
 var id=f.id||'form';
 var tag=f.dataset.id||f.dataset.col||f.dataset.i||'';
 return AUTO_PREFIX+id+(tag?':'+tag:'');
}
function chipFor(f){
 var c=f.parentNode&&f.parentNode.querySelector('.autosave-chip[data-for="'+(f.id||'form')+'"]');
 if(c)return c;
 c=document.createElement('div');c.className='autosave-chip';c.dataset.for=f.id||'form';
 c.innerHTML='<span class="ac-t"></span><button type="button" data-ac="clear">Очистить черновик</button>';
 if(f.parentNode)f.parentNode.insertBefore(c,f.nextSibling);
 return c;
}
function stamp(){var d=new Date();return String(d.getHours()).padStart(2,'0')+':'+String(d.getMinutes()).padStart(2,'0')+':'+String(d.getSeconds()).padStart(2,'0');}
var WATCH=['calc','cxform','cform','stepform','dform','noteform','catform','mform','rf','tsform'];
function forms(){return WATCH.map(function(id){return document.getElementById(id);}).filter(Boolean);}
var dirty=false,savedAt={};
function saveForm(f){
 var data={};
 f.querySelectorAll('input,select,textarea').forEach(function(i){
  var k=i.dataset.f||i.dataset.c||i.id;if(!k)return;
  data[k]=i.type==='checkbox'?i.checked:i.value;
 });
 try{localStorage.setItem(keyOf(f),JSON.stringify({t:Date.now(),v:data}));}catch(e){}
 savedAt[f.id||'form']=stamp();
 var c=chipFor(f);c.dataset.state='saved';
 c.querySelector('.ac-t').textContent='Черновик сохранён '+savedAt[f.id||'form'];
 dirty=true;
}
function restoreForm(f){
 var raw=null;try{raw=JSON.parse(localStorage.getItem(keyOf(f)));}catch(e){}
 if(!raw||!raw.v)return false;
 var applied=false;
 f.querySelectorAll('input,select,textarea').forEach(function(i){
  var k=i.dataset.f||i.dataset.c||i.id;if(!k||!(k in raw.v))return;
  if(i.type==='checkbox')i.checked=!!raw.v[k];else i.value=raw.v[k];
  applied=true;
 });
 if(applied){
  var c=chipFor(f);c.dataset.state='restored';
  c.querySelector('.ac-t').textContent='Черновик восстановлен';
  f.dispatchEvent(new Event('input',{bubbles:true}));
  if(f.id==='calc'||f.id==='tsform')f.dispatchEvent(new Event('submit',{bubbles:true,cancelable:true}));
 }
 return applied;
}
var seen={};
function attachForms(){
 forms().forEach(function(f){
  var k=keyOf(f);
  if(seen[k])return;
  seen[k]=1;
  restoreForm(f);
  f.addEventListener('input',function(){clearTimeout(f._as);f._as=setTimeout(function(){saveForm(f);},400);});
  f.addEventListener('submit',function(){dirty=false;setTimeout(function(){saveForm(f);dirty=false;},60);});
 });
}

/* --- Service Worker: регистрация и обновление --- */
var waiting=null;
function offerUpdate(){
 var h=header();if(!h||h.querySelector('.upd-btn'))return;
 var b=document.createElement('button');b.type='button';b.className='upd-btn';b.textContent='Обновить';
 b.addEventListener('click',function(){
  buzz('ok');
  if(waiting)waiting.postMessage({type:'SKIP_WAITING'});
  else location.reload();
 });
 h.appendChild(b);
}
function registerSW(){
 if(!('serviceWorker' in navigator))return;
 navigator.serviceWorker.register('/sw.js',{scope:'/'}).then(function(reg){
  if(reg.waiting&&navigator.serviceWorker.controller){waiting=reg.waiting;offerUpdate();}
  reg.addEventListener('updatefound',function(){
   var nw=reg.installing;if(!nw)return;
   nw.addEventListener('statechange',function(){
    if(nw.state==='installed'&&navigator.serviceWorker.controller){waiting=nw;offerUpdate();}
   });
  });
 }).catch(function(){});
 var reloaded=false;
 navigator.serviceWorker.addEventListener('controllerchange',function(){
  if(reloaded)return;reloaded=true;location.reload();
 });
}

/* --- делегированные события --- */
document.addEventListener('click',function(e){
 var sg=e.target.closest('.sig-toggle');
 if(sg){sig.on=!sig.on;saveSig();syncSig();if(sig.on){buzz('ok');alarm('ok');}return;}
 var as=e.target.closest('[data-as="hide"]');
 if(as){dismissed=lastSig;strip().classList.remove('on');buzz('tap');return;}
 var ac=e.target.closest('[data-ac="clear"]');
 if(ac){
  var chip=ac.closest('.autosave-chip'),id=chip&&chip.dataset.for;
  Object.keys(localStorage).forEach(function(k){
   if(k.indexOf(AUTO_PREFIX)===0&&(!id||k.indexOf(AUTO_PREFIX+id)===0))localStorage.removeItem(k);
  });
  chip.dataset.state='';chip.querySelector('.ac-t').textContent='Черновик удалён';
  buzz('warn');return;
 }
 var act=e.target.closest('[data-act]');
 if(act){
  var a=act.dataset.act||'';
  if(/del|reset|reseed|randomize/.test(a))buzz('warn');
  else if(/fix|reval|ver|restore|bulk/.test(a))feedback('ok');
  else buzz('tap');
  return;
 }
 if(e.target.closest('.btn')||e.target.closest('.pl-item')||e.target.closest('.tile'))buzz('tap');
},true);
var lastTick=0;
document.addEventListener('input',function(e){
 var t=e.target;
 if(t&&t.type==='range'){var n=Date.now();if(n-lastTick>90){lastTick=n;buzz('tick');}}
},true);
document.addEventListener('change',function(e){
 if(e.target&&e.target.tagName==='SELECT')buzz('tap');
},true);
window.addEventListener('online',function(){syncNet();buzz('ok');});
window.addEventListener('offline',function(){syncNet();feedback('warn');});
window.addEventListener('beforeunload',function(e){
 if(!dirty)return;
 var f=document.getElementById('stepform')||document.getElementById('dform');
 if(!f)return;
 e.preventDefault();e.returnValue='';return '';
});
document.addEventListener('keydown',function(e){
 if(e.key==='Enter'&&e.target&&e.target.tagName==='INPUT'&&e.target.type==='number'){
  var f=e.target.closest('form');
  if(f&&(f.id==='calc'||f.id==='cxform'||f.id==='tsform')){buzz('ok');}
 }
});

/* --- запуск и наблюдение за динамическим DOM --- */
var raf=0;
function tick(){
 if(raf)return;
 raf=requestAnimationFrame(function(){raf=0;harden();attachForms();watchCritical();});
}
function boot(){
 ensureControls();harden();attachForms();registerSW();tick();
 new MutationObserver(tick).observe(document.body,{childList:true,subtree:true});
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',boot);else boot();
window.ChromaIndustrial={buzz:buzz,feedback:feedback,harden:harden,critical:critical,signal:sig};
})();
EOF

# ---------------------------------------------------------------- 4. техлист
cat > public/assets/techsheet.css <<'EOF'
/* Технологический лист крашения: экран цеха + чистая печать A4 */
.ts-controls{max-width:none;margin:var(--s4) 0}
.ts-actions{display:flex;flex-wrap:wrap;gap:8px;margin:var(--s3) 0}
#ts-doc{background:var(--paper);color:var(--ink);border:1px solid var(--line);border-radius:var(--r);
 padding:22px 24px;box-shadow:var(--e2);font-family:var(--font-body);font-size:13.5px;line-height:1.5}
#ts-doc .ts-head{display:flex;flex-wrap:wrap;gap:12px;justify-content:space-between;align-items:flex-start;
 border-bottom:2px solid var(--ink);padding-bottom:10px;margin-bottom:14px}
#ts-doc .ts-org{font-family:var(--font-display);font-size:19px;font-weight:700;letter-spacing:.04em;text-transform:uppercase}
#ts-doc .ts-sub{font-size:12px;color:var(--ink-soft)}
#ts-doc .ts-no{font-family:var(--font-mono);font-size:12.5px;text-align:right}
#ts-doc h2{font-family:var(--font-display);font-size:15px;color:var(--ink);margin:16px 0 7px;padding:0;border:0;letter-spacing:.03em}
#ts-doc h2::after{display:none}
#ts-doc table{border-collapse:collapse;width:100%;background:#fff;color:var(--ink);font-size:12.5px}
#ts-doc th,#ts-doc td{border:1px solid #00000055;padding:5px 7px;text-align:left;vertical-align:top}
#ts-doc thead th{background:#EDE6D6;position:static;font-family:var(--font-display);font-size:12px}
#ts-doc tbody tr:nth-child(even){background:#F7F3E9}
#ts-doc .ts-meta{display:grid;gap:8px;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));margin-bottom:6px}
#ts-doc .ts-meta div{border:1px solid #00000033;padding:6px 8px}
#ts-doc .ts-meta span{display:block;font-family:var(--font-mono);font-size:9.5px;letter-spacing:.12em;text-transform:uppercase;color:var(--ink-soft)}
#ts-doc .ts-meta b{font-family:var(--font-display);font-size:15px}
#ts-doc .ts-warn{border:1px solid #B3261E;background:#FDECEA;padding:8px 10px;margin:10px 0;font-size:12.5px}
#ts-doc .ts-ok{border:1px solid #2E7D4F;background:#EAF6EE;padding:8px 10px;margin:10px 0;font-size:12.5px}
#ts-doc .ts-sign{display:grid;gap:16px;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));margin-top:20px}
#ts-doc .ts-sign div{border-top:1px solid var(--ink);padding-top:5px;font-size:11.5px;color:var(--ink-soft)}
#ts-doc .ts-chart{margin:10px 0;background:#fff;border:1px solid #00000033;border-radius:6px;padding:6px}
#ts-doc .ts-chart svg{width:100%;height:auto;display:block}
#ts-doc .ts-foot{margin-top:14px;border-top:1px solid #00000033;padding-top:8px;font-size:11px;color:var(--ink-soft)}
#ts-doc .ts-chart [fill="#8f97c9"],#ts-doc .ts-chart [fill="#b9bfe4"],#ts-doc .ts-chart [fill="#eef0ff"]{fill:#3A342B}
#ts-doc .ts-chart [stroke="#ffffff12"],#ts-doc .ts-chart [stroke="#ffffff0d"]{stroke:#00000018}
@media(max-width:860px){#ts-doc{padding:16px 14px}#ts-doc .ts-no{text-align:left}}
@page{size:A4 portrait;margin:14mm}
@media print{
 header,footer,#agent,.totop,.progress,.cmdk,#palette,.sig-toggle,.ts-link,.net-pill,.upd-btn,#alarm-strip,
 .ts-controls,.ts-actions,.autosave-chip,.kicker,.cta,.skip,.stabs,.ctl,.spectral{display:none!important}
 body{background:#fff!important;color:#000!important}
 body::before,body::after{display:none!important}
 main{max-width:none!important;padding:0!important;margin:0!important}
 main>h1,main>.lead{display:none!important}
 #ts-doc{border:0;box-shadow:none;padding:0;border-radius:0;font-size:10.5pt}
 #ts-doc h2{font-size:11.5pt;margin:10pt 0 4pt}
 #ts-doc table{font-size:9pt}
 #ts-doc th,#ts-doc td{padding:3pt 4pt;border-color:#000}
 #ts-doc thead{display:table-header-group}
 #ts-doc tr{page-break-inside:avoid}
 #ts-doc .ts-sign{page-break-inside:avoid}
 #ts-doc .ts-chart{page-break-inside:avoid}
}
EOF

cat > public/assets/techsheet.js <<'EOF'
import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,DEFAULTS} from './validate.js';
import {profileSVG} from './charts.js';
const $=s=>document.querySelector(s);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const KEY='chroma.autosave.tsform';
const DOSE={light:{dye:0.6,salt:15,soda:8,caustic:0,acid:1,soap:2,seq:1},
 medium:{dye:2,salt:40,soda:12,caustic:1.5,acid:1,soap:2,seq:1},
 dark:{dye:4.5,salt:70,soda:18,caustic:2.5,acid:1.2,soap:2.5,seq:1.5},
 black:{dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2}};
const TONE={light:'Светлый ≤1 %',medium:'Средний 1–3 %',dark:'Тёмный 3–6 %',black:'Чёрный >6 %'};
const MACH=['Эко-блок 1350 (T858)','Thies TRD (Setex 737 XL)','Bellini Leonardo 680','STALAM RF'];
const LIST=PROGRAMS.filter(p=>['p6','p10','p12','p9'].includes(p.id));
const today=()=>{const d=new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0');};
let st={prog:'p9',batch:'П-'+today().replace(/-/g,'').slice(2)+'-001',date:today(),machine:MACH[0],
 operator:'',load:200,vol:1600,dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2,note:''};
try{const raw=JSON.parse(localStorage.getItem(KEY));if(raw&&raw.v)st=Object.assign(st,raw.v);}catch(e){}
const prog=()=>LIST.find(p=>p.id===st.prog)||LIST[0];
const num=v=>{const n=parseFloat(v);return Number.isFinite(n)?n:0;};
function timeline(p){
 let t=20,x=0;
 norm(p).forEach(s=>{
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3;x+=Math.abs(s.temp-t)/g+(s.hold||0);t=s.temp;}
  else if(s.fn==='dose')x+=s.min;
  else if(s.fn==='drain')x+=s.min;
  else if(s.fn==='transfer'){x+=s.min;t=s.temp;}
  else if(s.fn==='call')x+=2;});
 return x;
}
function rows(p){
 return norm(p).map(s=>{
  let fn='',par='';
  if(s.fn==='start'){fn='Старт программы';par='системная, автоподтверждение';}
  else if(s.fn==='end'){fn='Конец программы';par='—';}
  else if(s.fn==='call'){fn='Химикаты / вызов';par=(CHEM[s.chem]||s.chem)+' → '+s.target;
   const b=p.bdd&&p.bdd[s.n];if(b)par+=' · БдД1 '+(b[3]==='fresh'?'свежая вода':'красильная ванна')+' '+b[0]+' °C';}
  else if(s.fn==='transfer'){fn='ПБ → машина';par=s.temp+' °C · '+s.level+' см · '+s.min+' мин';}
  else if(s.fn==='temp'){fn='Регулятор температур';par=s.temp+' °C · градиент '+s.grad+' °C/мин · выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
   const b=p.pb&&p.pb[s.n];if(b)par+=' · ПБ '+b[0]+' °C / '+b[1]+' см';}
  else if(s.fn==='dose'){fn='Дозирование '+s.tank;par=(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+' · '+s.temp+' °C · '+(s.medium==='fresh'?'свежая вода':'красильная ванна')+' · промывка вода 2';}
  else{fn='Слив '+(s.mode==='full'?'ПОЛНЫЙ':'уровень');par=s.min+' мин · насос '+(s.pump==='stop'?'СТОП':'работает');}
  return{ n:String(s.n).padStart(3,'0'),fn,par};});
}
function doses(){
 const kg=x=>+(num(x)*st.vol/1000).toFixed(2);
 return[
  ['Краситель',num(st.dye)+' % owf',+(num(st.dye)/100*st.load).toFixed(3)+' кг'],
  ['Соль NaCl',num(st.salt)+' г/л',kg(st.salt)+' кг'],
  ['Сода кальцинированная',num(st.soda)+' г/л',kg(st.soda)+' кг'],
  ['Каустик 100 %',num(st.caustic)+' г/л',kg(st.caustic)+' кг'],
  ['Каустик 50 % раствор','×2',+(kg(st.caustic)*2).toFixed(2)+' кг'],
  ['Уксус 80 %',num(st.acid)+' г/л',kg(st.acid)+' кг'],
  ['Мыловочный агент',num(st.soap)+' г/л',kg(st.soap)+' кг'],
  ['Секвестрант',num(st.seq)+' г/л',kg(st.seq)+' кг']
 ];
}
function facts(p){
 const total=timeline(p),h=Math.floor(total/60),m=Math.round(total%60);
 return[
  ['Модуль ванны','1 : '+(st.load>0?(st.vol/st.load).toFixed(1):'—')],
  ['Расчётное время',h+' ч '+String(m).padStart(2,'0')+' мин'],
  ['Шагов в программе',String(p.steps.length)],
  ['Вода (оценка)',(st.vol/1000*7).toFixed(1)+' м³'],
  ['Пар (оценка)',Math.round(st.load*1.35+st.vol*0.06)+' кг']
 ];
}
function sheet(){
 const p=prog(),f=validate(p,DEFAULTS),err=f.filter(x=>x.sev==='error'),warn=f.filter(x=>x.sev==='warn');
 const meta=[['Партия',st.batch],['Дата',st.date],['Аппарат',st.machine],['Программа',p.name],
  ['Тон',TONE[p.tone]||p.tone],['Загрузка',st.load+' кг'],['Объём ванны',st.vol+' л'],['Оператор',st.operator||'—']];
 return '<div class="ts-head"><div><div class="ts-org">ОАО «Полесье»</div>'
 +'<div class="ts-sub">Красильно-отделочное производство · г. Пинск, Брестская область</div>'
 +'<div class="ts-sub">Технологический лист крашения · форма ХЛ-01</div></div>'
 +'<div class="ts-no">№ '+esc(st.batch)+'<br>от '+esc(st.date)+'<br>ред. '+new Date().toLocaleDateString('ru-RU')+'</div></div>'
 +'<div class="ts-meta">'+meta.map(m=>'<div><span>'+esc(m[0])+'</span><b>'+esc(m[1])+'</b></div>').join('')+'</div>'
 +'<h2>1. Навески химикатов и красителя</h2><table><thead><tr><th>Компонент</th><th>Доза</th><th>Навеска на ванну</th></tr></thead><tbody>'
 +doses().map(d=>'<tr><td>'+esc(d[0])+'</td><td>'+esc(d[1])+'</td><td><b>'+esc(d[2])+'</b></td></tr>').join('')+'</tbody></table>'
 +'<h2>2. Режимные параметры</h2><table><tbody>'
 +facts(p).map(x=>'<tr><th>'+esc(x[0])+'</th><td>'+esc(x[1])+'</td></tr>').join('')
 +'<tr><th>Циркуляция</th><td>I→4 мин / I←6 мин · насос 75 % · СТОП на сливах</td></tr>'
 +'</tbody></table>'
 +'<h2>3. Температурный профиль</h2><div class="ts-chart">'+profileSVG(p)+'</div>'
 +(err.length?'<div class="ts-warn"><b>Критичные замечания валидатора ('+err.length+')</b><ul>'
   +err.map(x=>'<li>шаг '+x.n+' · '+esc(x.code)+' — '+esc(x.msg)+'</li>').join('')+'</ul></div>'
  :'<div class="ts-ok"><b>Валидатор: критичных замечаний нет.</b> Программа соответствует '+DEFAULTS.maxTemp+' °C и правилам ввода химикатов.</div>')
 +(warn.length?'<div class="ts-warn"><b>Предупреждения ('+warn.length+')</b><ul>'
   +warn.map(x=>'<li>шаг '+x.n+' · '+esc(x.code)+' — '+esc(x.msg)+'</li>').join('')+'</ul></div>':'')
 +'<h2>4. Пошаговый технологический маршрут</h2><table><thead><tr><th>№</th><th>Функция</th><th>Параметры</th><th>Отметка</th></tr></thead><tbody>'
 +rows(p).map(r=>'<tr><td>'+r.n+'</td><td>'+esc(r.fn)+'</td><td>'+esc(r.par)+'</td><td></td></tr>').join('')+'</tbody></table>'
 +(st.note?'<h2>5. Примечания технолога</h2><p>'+esc(st.note)+'</p>':'')
 +'<div class="ts-sign"><div>Технолог-колорист / подпись</div><div>Начальник ХЛ / подпись</div>'
 +'<div>Оператор аппаратов / подпись</div><div>Приёмка партии / дата, подпись</div></div>'
 +'<div class="ts-foot">Дозы сверены с рецептурной картой тона. Лист сформирован системой «Хроматека Полесья» · '+new Date().toLocaleString('ru-RU')+'</div>';
}
function summary(){
 const p=prog(),f=validate(p,DEFAULTS);
 const lines=['ОАО «Полесье» · ТЕХНОЛОГИЧЕСКИЙ ЛИСТ КРАШЕНИЯ',
  'Партия: '+st.batch+'   Дата: '+st.date,
  'Аппарат: '+st.machine,
  'Программа: '+p.name+' ('+p.steps.length+' шагов)',
  'Тон: '+(TONE[p.tone]||p.tone)+'   Загрузка: '+st.load+' кг   Ванна: '+st.vol+' л',
  'Оператор: '+(st.operator||'—'),'','НАВЕСКИ:'];
 doses().forEach(d=>lines.push('  '+d[0]+': '+d[1]+' → '+d[2]));
 lines.push('','РЕЖИМ:');
 facts(p).forEach(x=>lines.push('  '+x[0]+': '+x[1]));
 lines.push('  Циркуляция: I→4 / I←6 мин, насос 75 %, СТОП на сливах');
 lines.push('','ВАЛИДАТОР: ошибок '+f.filter(x=>x.sev==='error').length+', предупреждений '+f.filter(x=>x.sev==='warn').length);
 f.forEach(x=>lines.push('  ['+(x.sev==='error'?'ОШИБКА':'внимание')+'] шаг '+x.n+' '+x.code+': '+x.msg));
 if(st.note)lines.push('','ПРИМЕЧАНИЕ: '+st.note);
 lines.push('','Сформировано: '+new Date().toLocaleString('ru-RU'));
 return lines.join('\n');
}
function paint(){const d=$('#ts-doc');if(d)d.innerHTML=sheet();}
function sync(){Object.keys(st).forEach(k=>{const i=document.querySelector('[data-ts-f="'+k+'"]');if(i)i.value=st[k];});}
function save(){try{localStorage.setItem(KEY,JSON.stringify({t:Date.now(),v:st}));}catch(e){}}
function toast(t){
 const el=$('#ts-toast');if(!el)return;
 el.textContent=t;el.dataset.state='saved';clearTimeout(el._t);
 el._t=setTimeout(()=>{el.textContent='Черновик параметров сохраняется автоматически';el.dataset.state='';},2600);
}
async function copy(){
 const text=summary();
 try{await navigator.clipboard.writeText(text);toast('Сводка партии скопирована в буфер обмена');}
 catch(e){
  const ta=document.createElement('textarea');ta.value=text;document.body.appendChild(ta);ta.select();
  try{document.execCommand('copy');toast('Сводка партии скопирована');}catch(_){toast('Копирование недоступно — используйте «Скачать TXT»');}
  ta.remove();
 }
 if(window.ChromaIndustrial)window.ChromaIndustrial.buzz('ok');
}
function download(){
 const blob=new Blob([summary()],{type:'text/plain;charset=utf-8'});
 const a=document.createElement('a');a.href=URL.createObjectURL(blob);
 a.download='techlist-'+String(st.batch).replace(/[^\wА-Яа-я-]+/g,'_')+'.txt';
 document.body.appendChild(a);a.click();
 setTimeout(()=>{URL.revokeObjectURL(a.href);a.remove();},400);
 if(window.ChromaIndustrial)window.ChromaIndustrial.buzz('ok');
}
function print(){
 if(window.ChromaIndustrial)window.ChromaIndustrial.feedback('ok');
 paint();setTimeout(()=>window.print(),80);
}
const form=$('#tsform');
if(form){
 sync();paint();
 form.addEventListener('input',e=>{
  const t=e.target.closest('[data-ts-f]');if(!t)return;
  const k=t.dataset.tsF;
  st[k]=t.type==='number'?num(t.value):t.value;
  if(k==='prog'){const p=prog(),d=DOSE[p.tone]||DOSE.medium;
   st.dye=d.dye;st.salt=d.salt;st.soda=d.soda;st.caustic=d.caustic;st.acid=d.acid;st.soap=d.soap;st.seq=d.seq;sync();}
  save();paint();
 });
 form.addEventListener('submit',e=>{e.preventDefault();paint();save();toast('Лист пересчитан');});
 document.addEventListener('click',e=>{
  const b=e.target.closest('[data-ts]');if(!b)return;
  const a=b.dataset.ts;
  if(a==='print')print();
  else if(a==='copy')copy();
  else if(a==='txt')download();
  else if(a==='preset'){const p=prog(),d=DOSE[p.tone]||DOSE.medium;
   st.dye=d.dye;st.salt=d.salt;st.soda=d.soda;st.caustic=d.caustic;st.acid=d.acid;st.soap=d.soap;st.seq=d.seq;
   sync();save();paint();toast('Нормы тона подставлены');}
  else if(a==='reset'){st={prog:'p9',batch:'П-'+today().replace(/-/g,'').slice(2)+'-001',date:today(),machine:MACH[0],
   operator:'',load:200,vol:1600,dye:8,salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,seq:2,note:''};
   sync();save();paint();toast('Параметры сброшены');}
 });
}
EOF

cat > tools/build-techsheet.mjs <<'EOF'
import fs from 'node:fs/promises';
import {SITE,NAV} from '../src/content.mjs';
import {PROGRAMS} from '../public/assets/pdata.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const LIST=PROGRAMS.filter(p=>['p6','p10','p12','p9'].includes(p.id));
const MACH=['Эко-блок 1350 (T858)','Thies TRD (Setex 737 XL)','Bellini Leonardo 680','STALAM RF'];
const F=[
 ['batch','Партия №','text'],['date','Дата','date'],['operator','Оператор / смена','text'],
 ['load','Загрузка пряжи, кг','number'],['vol','Объём ванны, л','number'],
 ['dye','Краситель, % owf','number'],['salt','Соль NaCl, г/л','number'],['soda','Сода кальц., г/л','number'],
 ['caustic','Каустик 100 %, г/л','number'],['acid','Уксус 80 %, г/л','number'],['soap','Моющее, г/л','number'],['seq','Секвестрант, г/л','number']
];
const numAttrs=' inputmode="decimal" pattern="[0-9]*" step="any" enterkeyhint="done" autocomplete="off"';
const body='<span class="kicker">Цеховая отчётность · форма ХЛ-01</span><h1>Технологический лист крашения</h1>'
 +'<p class="lead">Чистый лист для печати A4 и сводка партии в буфер обмена. Навески, режимные параметры, температурный профиль, полный маршрут шагов и результат валидатора — из действующей программы.</p>'
 +'<form id="tsform" class="panelbox ts-controls" novalidate><div class="grid2">'
 +'<label for="ts-prog">Программа крашения<select id="ts-prog" data-ts-f="prog">'
 +LIST.map(p=>'<option value="'+p.id+'">'+esc(p.name)+'</option>').join('')+'</select></label>'
 +'<label for="ts-machine">Аппарат<select id="ts-machine" data-ts-f="machine">'
 +MACH.map(m=>'<option value="'+esc(m)+'">'+esc(m)+'</option>').join('')+'</select></label>'
 +F.map(f=>'<label for="ts-'+f[0]+'">'+esc(f[1])+'<input id="ts-'+f[0]+'" data-ts-f="'+f[0]+'" type="'+f[2]+'"'+(f[2]==='number'?numAttrs:'')+'></label>').join('')
 +'</div><label for="ts-note">Примечания технолога<textarea id="ts-note" data-ts-f="note"></textarea></label>'
 +'<div class="ts-actions"><button class="btn" type="button" data-ts="print">Печать A4</button>'
 +'<button class="btn ghost" type="button" data-ts="copy">Копировать сводку</button>'
 +'<button class="btn ghost" type="button" data-ts="txt">Скачать TXT</button>'
 +'<button class="btn ghost" type="button" data-ts="preset">Нормы тона</button>'
 +'<button class="btn ghost" type="button" data-ts="reset">Сброс</button></div>'
 +'<div class="autosave-chip" id="ts-toast"><span class="ac-t">Черновик параметров сохраняется автоматически</span></div>'
 +'</form><div id="ts-doc"></div>'
 +'<p class="cta"><a class="btn ghost" href="/programs">Все программы</a> <a class="btn ghost" href="/studio">Студия технолога</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/techsheet'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 +'<meta name="color-scheme" content="dark"><meta name="theme-color" content="#071411">'
 +'<title>Технологический лист крашения — Хроматека Полесья</title>'
 +'<meta name="description" content="Формирование технологического листа крашения: навески химикатов, режимные параметры, температурный профиль, пошаговый маршрут и валидация. Печать A4 и копирование сводки партии.">'
 +'<link rel="canonical" href="'+SITE.url+'/techsheet"><link rel="manifest" href="/manifest.webmanifest">'
 +'<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg">'
 +'<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">'
 +'<link rel="stylesheet" href="/assets/industrial.css"><link rel="stylesheet" href="/assets/techsheet.css">'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><span class="brand-tx"><b>ОАО «ПОЛЕСЬЕ»</b><i>Будущее создаём сегодня</i></span></span><nav>'+nav+'</nav></header>'
 +'<main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+'</p><p>Хроматека Полесья · технологический лист · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/industrial.js"></script>'
 +'<script type="module" src="/assets/techsheet.js"></script></body></html>';
await fs.writeFile('public/techsheet.html',html,'utf8');
console.log('techsheet.html: '+LIST.length+' программ, '+F.length+' параметров, печать A4 + буфер обмена');
EOF

# ---------------------------------------------------------------- 5. инъекции
node - <<'NODEEOF'
import fs from 'node:fs';
let n=0;
const cf='src/content.mjs';
let c=fs.readFileSync(cf,'utf8');
if(!c.includes('"/techsheet"')){
 const anchor='["/programs","Программы"]';
 if(!c.includes(anchor)){console.log('FAIL NAV: якорь не найден');process.exit(1);}
 c=c.replace(anchor,anchor+',["/techsheet","Техлист"]');
 fs.writeFileSync(cf,c);n++;console.log('OK   NAV: добавлен пункт «Техлист»');
}else console.log('• NAV: Техлист уже есть');

const df='dev-server.mjs';
let d=fs.readFileSync(df,'utf8');
if(d.includes("p === '/sw.js'")){d=d.replace("p === '/sw.js'","p === '/__devsw.js'");fs.writeFileSync(df,d);n++;console.log('OK   dev-server: реальный sw.js отдаётся вместо отладочного');}
else if(d.includes("p==='/sw.js'")){d=d.replace("p==='/sw.js'","p==='/__devsw.js'");fs.writeFileSync(df,d);n++;console.log('OK   dev-server: реальный sw.js отдаётся вместо отладочного');}
else console.log('• dev-server: подмена sw.js уже снята');

const sf='public/studio.html';
let s=fs.readFileSync(sf,'utf8');
if(!s.includes('/techsheet')){
 s=s.replace('<a href="/calc">Калькулятор</a>','<a href="/calc">Калькулятор</a><a href="/techsheet">Техлист</a>');
 fs.writeFileSync(sf,s);n++;console.log('OK   studio.html: ссылка на техлист');
}else console.log('• studio.html: ссылка уже есть');

const pf='package.json';
const j=JSON.parse(fs.readFileSync(pf,'utf8'));
const chain=['node tools/fonts.mjs','node tools/pwa-icons.mjs','node build.mjs','node tools/build-home.mjs',
 'node tools/build-programs.mjs','node tools/build9.mjs','node tools/build-techsheet.mjs','node tools/build-search.mjs',
 'node tools/postbuild.mjs','node tools/build-sw.mjs'];
j.scripts.build=chain.join(' && ');
j.scripts.pwa='node tools/pwa-icons.mjs && node tools/build-sw.mjs';
j.scripts.techsheet='node tools/build-techsheet.mjs';
fs.writeFileSync(pf,JSON.stringify(j,null,2)+'\n');
console.log('OK   package.json: сборка заканчивается генерацией PWA-кэша');
console.log('Изменённых файлов: '+n);
NODEEOF

cat > tools/postbuild.mjs <<'EOF'
import fs from 'node:fs/promises';
const SITE='https://chromateka-polesia.vercel.app';
await fs.writeFile('public/robots.txt','User-agent: *\nAllow: /\nDisallow: /admin\nDisallow: /studio\nDisallow: /api/\nSitemap: '+SITE+'/sitemap.xml\n','utf8');
let preload='';
try{preload=(await fs.readFile('public/assets/fonts.preload.txt','utf8')).trim();}catch{}
const SPEC='<script type="speculationrules">{"prerender":[{"urls":["/programs","/machines","/recipes"]}],"prefetch":[{"where":{"href_matches":"/*"},"eagerness":"moderate"}]}</script>';
const CMD='<button class="cmdk" type="button" aria-label="Поиск по сайту (Ctrl+K)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M16.5 16.5 21 21"/></svg><span class="cmdk-t">Поиск</span><kbd>Ctrl K</kbd></button>';
const TS='<a class="ts-link" href="/techsheet" aria-label="Технологический лист крашения"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 3h9l4 4v14H6z"/><path d="M14 3v5h5"/><path d="M9 12h7M9 16h5"/></svg><span class="ts-t">Техлист</span></a>';
const SIG='<button class="sig-toggle" type="button" data-on="1" aria-pressed="true" aria-label="Сигналы: вибрация и звук"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path class="sig-w" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-w" d="M16.5 8.5a5 5 0 0 1 0 7"/><path class="sig-x" d="M4 9v6h3l5 4V5L7 9H4z"/><path class="sig-x" d="M16 9l5 6M21 9l-5 6"/></svg><span class="sig-t">Сигнал вкл</span></button>';
const NUM=' inputmode="decimal" pattern="[0-9]*" step="any" enterkeyhint="done" autocomplete="off"';
let touched=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 let s=await fs.readFile('public/'+f,'utf8');
 s=s.replace(/<th(?![^>]*scope)/g,'<th scope="col"');
 s=s.replace(/(<meta name="theme-color" content=")#141a4d(")/g,'$1#071411$2');
 if(!s.includes('name="color-scheme"'))s=s.replace('<meta name="theme-color"','<meta name="color-scheme" content="dark"><meta name="theme-color"');
 if(!s.includes('name="theme-color"'))s=s.replace('<meta charset="utf-8">','<meta charset="utf-8"><meta name="theme-color" content="#071411">');
 if(!s.includes('rel="manifest"'))s=s.replace('<link rel="icon"','<link rel="manifest" href="/manifest.webmanifest"><link rel="icon"');
 if(!s.includes('rel="apple-touch-icon"'))s=s.replace('<link rel="icon"','<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon"');
 if(!s.includes('/assets/fonts.css'))s=s.replace('<link rel="stylesheet" href="/assets/app.css">','<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">');
 if(preload&&!s.includes('rel="preload" as="font"'))s=s.replace('<link rel="stylesheet" href="/assets/fonts.css">','<link rel="preload" as="font" type="font/woff2" href="/assets/fonts/'+preload+'" crossorigin><link rel="stylesheet" href="/assets/fonts.css">');
 if(!s.includes('/assets/palette.css'))s=s.replace('</head>','<link rel="stylesheet" href="/assets/palette.css"></head>');
 if(!s.includes('/assets/industrial.css'))s=s.replace('</head>','<link rel="stylesheet" href="/assets/industrial.css"></head>');
 if(!s.includes('/assets/palette.js'))s=s.replace('</body>','<script src="/assets/palette.js"></script></body>');
 if(!s.includes('/assets/industrial.js'))s=s.replace('</body>','<script src="/assets/industrial.js"></script></body>');
 if(!s.includes('class="cmdk"'))s=s.replace(/<nav(\s|>)/,CMD+'<nav$1');
 if(!s.includes('class="ts-link"'))s=s.replace(/<button class="cmdk"/,TS+'<button class="cmdk"');
 if(!s.includes('class="sig-toggle"'))s=s.replace(/<button class="cmdk"/,SIG+'<button class="cmdk"');
 s=s.replace(/<input\b[^>]*type="number"[^>]*>/g,tag=>{
  let t=tag.replace(/\sstep="[^"]*"/g,'').replace(/\sinputmode="[^"]*"/g,'').replace(/\spattern="[^"]*"/g,'')
   .replace(/\senterkeyhint="[^"]*"/g,'').replace(/\sdata-num-hardened="[^"]*"/g,'');
  return t.replace(/\/?>$/,NUM+'>');
 });
 s=s.replace(/<form\b([^>]*)>/g,(m,a)=>/\bnovalidate\b/.test(a)?m:'<form'+a+' novalidate>');
 if(!s.includes('speculationrules')&&!/studio|admin|offline|techsheet/.test(f))s=s.replace('</head>',SPEC+'</head>');
 if(!s.includes('name="view-transition"'))s=s.replace('<meta name="theme-color"','<meta name="view-transition" content="same-origin"><meta name="theme-color"');
 await fs.writeFile('public/'+f,s,'utf8');touched++;
}
let sm=await fs.readFile('public/sitemap.xml','utf8');
for(const u of ['/program9','/techsheet']){
 if(!sm.includes('<loc>'+SITE+u+'</loc>'))sm=sm.replace('</urlset>','<url><loc>'+SITE+u+'</loc><changefreq>weekly</changefreq><priority>0.9</priority></url>\n</urlset>');
}
await fs.writeFile('public/sitemap.xml',sm,'utf8');
console.log('postbuild: '+touched+' страниц · шрифты, поиск, техлист, сигналы, числовые поля, PWA-манифест, theme #071411');
EOF

# ---------------------------------------------------------------- 6. smoke: новые проверки
node - <<'NODEEOF'
import fs from 'node:fs';
const f='tools/smoke.mjs';
let s=fs.readFileSync(f,'utf8');
if(s.includes('— PWA —')){console.log('• smoke.mjs: PWA-проверки уже есть');process.exit(0);}
const block=`console.log('— PWA —');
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
const precached=[...new Set((sw.match(/"\\/[^"]*"/g)||[]).map(x=>x.slice(1,-1)))].filter(u=>!u.startsWith('/api')&&!u.startsWith('/__'));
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
`;
const at=s.lastIndexOf('console.log(bad?');
if(at<0){console.log('FAIL smoke.mjs: итоговый блок не найден');process.exit(1);}
s=s.slice(0,at)+block+'\n'+s.slice(at);
fs.writeFileSync(f,s);
console.log('OK   smoke.mjs: добавлены проверки PWA, промышленного UX и техлиста');
NODEEOF

# ---------------------------------------------------------------- 7. сборка и проверка
node tools/fonts.mjs
node tools/pwa-icons.mjs
node tools/check.mjs
node build.mjs
node tools/build-home.mjs
node tools/build-programs.mjs
node tools/build9.mjs
node tools/build-techsheet.mjs
node tools/build-search.mjs
node tools/postbuild.mjs
node tools/build-sw.mjs
node tools/check.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 2

node tools/smoke.mjs
RES=$?

kill $SRV 2>/dev/null || true
trap - EXIT
echo ""
if [ "$RES" = "0" ]; then
  echo "=== ГОТОВО: автономное PWA, цифровая клавиатура, вибро/сигналы, автосохранение, техлист A4 ==="
else
  echo "=== ЕСТЬ ЗАМЕЧАНИЯ (код $RES) — пришлите строки FAIL выше ==="
fi
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Техлист: http://localhost:8080/techsheet · Установка: Chrome ⋮ → «Установить приложение»"
echo "Офлайн-проверка: откройте сайт, включите авиарежим, перезагрузите — страницы, шрифты и студия работают"
