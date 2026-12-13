/* Хроматека Полесья — автономный Service Worker
   Стратегия: Cache First → Network Fallback (страницы, CSS, JS, шрифты, иконки).
   Сгенерировано tools/build-sw.mjs · версия chromateka-53fea82828 · 71 ресурсов */
const VERSION='chromateka-53fea82828';
const RUNTIME=VERSION+'-rt';
const OFFLINE='/offline.html';
const SHELL=["/admin.html","/article-aktivnye-krasiteli.html","/article-defekty-krasheniya.html","/article-energiya.html","/article-kontrol-kachestva.html","/article-kontrollery.html","/article-raschet-doz.html","/article-voda-i-stoki.html","/articles.html","/assets/admin.js","/assets/agent.js","/assets/app.css","/assets/app.js","/assets/calc.js","/assets/charts.js","/assets/editor.js","/assets/fonts.css","/assets/fonts/golos-text-cyrillic.woff2","/assets/fonts/golos-text-latin.woff2","/assets/fonts/jetbrains-mono-cyrillic.woff2","/assets/fonts/jetbrains-mono-latin.woff2","/assets/fonts/manrope-cyrillic.woff2","/assets/fonts/manrope-latin.woff2","/assets/fonts/oswald-cyrillic.woff2","/assets/fonts/oswald-latin.woff2","/assets/fonts/pt-serif-cyrillic.woff2","/assets/fonts/pt-serif-latin.woff2","/assets/hero-clock.js","/assets/hero.css","/assets/hero.js","/assets/icon.svg","/assets/industrial.css","/assets/industrial.js","/assets/labcharts.js","/assets/labdata.js","/assets/ops.js","/assets/opscharts.js","/assets/opsdata.js","/assets/palette.css","/assets/palette.js","/assets/pdata.js","/assets/polesia-team-180.png","/assets/polesia-team-192.png","/assets/polesia-team-32.png","/assets/polesia-team.svg","/assets/polesie-emblem.svg","/assets/programs.js","/assets/pwa-192.png","/assets/pwa-512.png","/assets/pwa-maskable-512.png","/assets/recipes.js","/assets/search-index.json","/assets/studio.css","/assets/studio.js","/assets/techsheet.css","/assets/techsheet.js","/assets/validate.js","/assets/year.js","/calc.html","/glossary.html","/index.html","/lab.html","/machines.html","/manifest.webmanifest","/offline.html","/program9.html","/programs.html","/recipes.html","/robots.txt","/studio.html","/techsheet.html"];
const ALIASES=[["/admin.html","/admin"],["/article-aktivnye-krasiteli.html","/article-aktivnye-krasiteli"],["/article-defekty-krasheniya.html","/article-defekty-krasheniya"],["/article-energiya.html","/article-energiya"],["/article-kontrol-kachestva.html","/article-kontrol-kachestva"],["/article-kontrollery.html","/article-kontrollery"],["/article-raschet-doz.html","/article-raschet-doz"],["/article-voda-i-stoki.html","/article-voda-i-stoki"],["/articles.html","/articles"],["/calc.html","/calc"],["/glossary.html","/glossary"],["/index.html","/"],["/lab.html","/lab"],["/machines.html","/machines"],["/program9.html","/program9"],["/programs.html","/programs"],["/recipes.html","/recipes"],["/studio.html","/studio"],["/techsheet.html","/techsheet"]];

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
  const p=url.pathname.replace(/\/$/,'')||'/';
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
