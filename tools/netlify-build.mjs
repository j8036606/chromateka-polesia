/* Сборка для Netlify: без сети, без зависимостей, детерминированная. */
import fs from 'node:fs/promises';
import crypto from 'node:crypto';
const has=async p=>{try{await fs.access(p);return true;}catch{return false;}};
const walk=async(d,base='')=>{let out=[];for(const e of await fs.readdir(d,{withFileTypes:true})){
 const rel=base+'/'+e.name;if(e.isDirectory())out=out.concat(await walk(d+'/'+e.name,rel));else out.push(rel);}return out;};
async function main(){
 if(!await has('public/index.html'))throw new Error('нет public/index.html');
 const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
 const routes=['# Хроматека Полесья — чистые ссылки','/  /index.html  200'];
 for(const f of html.filter(f=>f!=='index.html').sort())routes.push('/'+f.replace(/\.html$/,'')+'  /'+f+'  200');
 routes.push('','# Серверные функции Netlify','/api/*  /.netlify/functions/:splat  200');
 await fs.writeFile('public/_redirects',routes.join('\n')+'\n','utf8');
 console.log('routes: '+(html.length-1)+' страниц + /api');
 const boot=await has('public/assets/boot.js');
 const badge=await has('public/assets/host-badge.js');
 const pcss=await has('public/assets/studio-polish.css');
 const pjs=await has('public/assets/studio-polish.js');
 let inj=0;
 for(const f of html){
  const p='public/'+f;let s=await fs.readFile(p,'utf8');const before=s;
  const studio=/studio|admin/.test(f);
  if(boot&&!s.includes('/assets/boot.js'))s=s.replace('</head>','<script src="/assets/boot.js"></script></head>');
  if(pcss&&studio&&!s.includes('/assets/studio-polish.css'))s=s.replace('</head>','<link rel="stylesheet" href="/assets/studio-polish.css"></head>');
  if(pjs&&studio&&!s.includes('/assets/studio-polish.js'))s=s.replace('</body>','<script src="/assets/studio-polish.js"></script></body>');
  if(badge&&!s.includes('/assets/host-badge.js'))s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
  if(s!==before){await fs.writeFile(p,s,'utf8');inj++;}
 }
 console.log('инъекции: '+inj+' страниц');
 const Y=String(new Date().getFullYear());let yf=0;
 for(const f of html){const p='public/'+f;let s=await fs.readFile(p,'utf8');const b=s;
  s=s.replace(/<span([^>]*\bdata-year\b[^>]*)>[^<]*<\/span>/g,(m,a)=>'<span'+a+'>'+Y+'</span>');
  if(s!==b){await fs.writeFile(p,s,'utf8');yf++;}}
 console.log('год '+Y+': '+yf+' страниц');
 if(await has('tools/sw-core.js')){
  const all=(await walk('public')).filter(p=>!p.endsWith('/sw.js'));
  const PRE=all.filter(p=>/\.(html|css|js|mjs|json|svg|png|woff2?|webmanifest|txt|xml)$/i.test(p));
  const AL=all.filter(p=>p.endsWith('.html')&&!p.endsWith('/index.html')&&!p.endsWith('/offline.html'))
   .map(p=>({file:p,alias:p.replace(/\.html$/,'')}));
  const core=await fs.readFile('tools/sw-core.js','utf8');
  const h=crypto.createHash('sha1').update(core+PRE.join('|')).digest('hex').slice(0,10);
  await fs.writeFile('public/sw.js',
   '/* Хроматека Полесья — service worker (Netlify build) */\n'
   +"const V='chromateka-"+h+"';\n"
   +'const PRECACHE='+JSON.stringify(PRE)+';\n'
   +'const ALIASES='+JSON.stringify(AL)+';\n'+core,'utf8');
  console.log('sw.js: chromateka-'+h+' · '+PRE.length+' ресурсов + '+AL.length+' алиасов');
 }
 console.log('NETLIFY BUILD OK');
}
main().catch(e=>{console.error('NETLIFY BUILD FAIL: '+e.message);process.exit(1);});
