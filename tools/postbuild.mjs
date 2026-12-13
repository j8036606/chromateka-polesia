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
 /* FIX-ALL-INJECT */
 const FT='<p class="ft-status">ОАО «Полесье» · Цех крашения · PWA Offline Ready · 2025</p>';
 if(s.includes('</footer>')&&!s.includes('ft-status'))s=s.replace('</footer>',FT+'</footer>');
 if(!s.includes('/assets/hero-clock.js'))s=s.replace('</body>','<script src="/assets/hero-clock.js"></script></body>');
 if(f==='index.html'){
  const EMB='<link rel="icon" type="image/svg+xml" href="/assets/polesie-emblem.svg">';
  s=s.replace(/<link rel="icon" href="\/assets\/polesia-team\.svg"[^>]*>/g,'');
  if(!s.includes('polesie-emblem.svg'))s=s.replace('</head>',EMB+'</head>');
 }
 await fs.writeFile('public/'+f,s,'utf8');touched++;
}
let sm=await fs.readFile('public/sitemap.xml','utf8');
for(const u of ['/program9','/techsheet']){
 if(!sm.includes('<loc>'+SITE+u+'</loc>'))sm=sm.replace('</urlset>','<url><loc>'+SITE+u+'</loc><changefreq>weekly</changefreq><priority>0.9</priority></url>\n</urlset>');
}
await fs.writeFile('public/sitemap.xml',sm,'utf8');
console.log('postbuild: '+touched+' страниц · шрифты, поиск, техлист, сигналы, числовые поля, PWA-манифест, theme #071411');
