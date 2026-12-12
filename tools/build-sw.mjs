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
