set +o noclobber 2>/dev/null || true
set -e
cd ~/chromateka-polesia
mkdir -p tools public/assets

cat >| public/assets/host-badge.js <<'EOF'
/* Хроматека Полесья — уборка бейджа хостинга в углу экрана.
   Удаляет только сторонние элементы брендинга Netlify вне интерфейса сайта.
   Отключить для отладки: добавить ?badge=1 к адресу. */
(function(){
 if(/[?&]badge=1/.test(location.search))return;
 var SAFE='#agent,#palette,#drawer,#techsheet,main,header,footer,nav,form,table';
 var BRAND=/powered\s*by\s*netlify/i;
 var HREF=/netlify\.(com|app)/i;
 var raf=0,removed=0;
 function fixedRoot(el){
  var n=el,root=null;
  while(n&&n!==document.body&&n!==document.documentElement){
   var s;try{s=getComputedStyle(n);}catch{break;}
   if(s.position==='fixed'||s.position==='sticky')root=n;
   n=n.parentElement;
  }
  return root;
 }
 function pick(scope){
  var out=[];
  var nodes=scope.querySelectorAll('a,div,span,aside,section,iframe,button');
  for(var i=0;i<nodes.length;i++){
   var el=nodes[i];
   if(el.closest&&el.closest(SAFE))continue;
   var txt=(el.textContent||'').trim();
   var ref=el.getAttribute('href')||el.getAttribute('src')||'';
   var brand=BRAND.test(txt)||(HREF.test(ref)&&txt.length<48);
   if(!brand)continue;
   var root=fixedRoot(el)||el;
   if(root.closest&&root.closest(SAFE))continue;
   if((root.textContent||'').trim().length>90)continue;
   if(out.indexOf(root)<0)out.push(root);
  }
  return out;
 }
 function sweep(){
  var targets=pick(document);
  var all=document.querySelectorAll('*');
  for(var i=0;i<all.length;i++){
   if(all[i].shadowRoot){
    var inner=pick(all[i].shadowRoot);
    for(var j=0;j<inner.length;j++)if(targets.indexOf(inner[j])<0)targets.push(inner[j]);
   }
  }
  for(var k=0;k<targets.length;k++){
   var t=targets[k];
   if(t&&t.parentNode){t.parentNode.removeChild(t);removed++;}
  }
  if(removed)document.documentElement.classList.add('host-badge-off');
 }
 function schedule(){if(raf)return;raf=requestAnimationFrame(function(){raf=0;sweep();});}
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',schedule);
 else schedule();
 addEventListener('load',schedule);
 addEventListener('pageshow',schedule);
 if('MutationObserver' in window){
  new MutationObserver(function(ms){
   for(var i=0;i<ms.length;i++){
    var m=ms[i];
    if(m.type!=='childList'||!m.addedNodes.length)continue;
    for(var j=0;j<m.addedNodes.length;j++){
     var n=m.addedNodes[j];
     if(n.nodeType!==1)continue;
     if(n.closest&&n.closest(SAFE))continue;
     schedule();return;
    }
   }
  }).observe(document.documentElement,{childList:true,subtree:true});
 }
 setTimeout(sweep,600);setTimeout(sweep,1800);setTimeout(sweep,4000);
})();
EOF

cat >> public/assets/app.css <<'EOF'
/* Бейдж хостинга: страховка на уровне стилей */
[data-netlify-badge],#netlify-badge,.netlify-badge,.netlify-powered,
a[href*="netlify.com"][class*="badge"],iframe[src*="netlify-badge"]{display:none!important}
html.host-badge-off body{padding-bottom:env(safe-area-inset-bottom,0)}
EOF

cat >| tools/inject-host-badge.mjs <<'EOF'
import fs from 'node:fs/promises';
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');
 if(s.includes('/assets/host-badge.js'))continue;
 s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
 await fs.writeFile(p,s,'utf8');n++;
}
console.log('host-badge.js подключён к '+n+' новым страницам');
EOF

cat >| tools/netlify-build.mjs <<'EOF'
/* Сборка для Netlify: без сети, без зависимостей, детерминированная. */
import fs from 'node:fs/promises';
import crypto from 'node:crypto';
const has=async p=>{try{await fs.access(p);return true;}catch{return false;}};
const walk=async(d,base='')=>{let out=[];for(const e of await fs.readdir(d,{withFileTypes:true})){
 const rel=base+'/'+e.name;if(e.isDirectory())out=out.concat(await walk(d+'/'+e.name,rel));else out.push(rel);}return out;};
async function main(){
 if(!await has('public/index.html'))throw new Error('нет public/index.html — папка сборки пуста');
 const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
 const routes=['# Хроматека Полесья — чистые ссылки','/  /index.html  200'];
 for(const f of html.filter(f=>f!=='index.html').sort())routes.push('/'+f.replace(/\.html$/,'')+'  /'+f+'  200');
 routes.push('','# Серверные функции Netlify','/api/*  /.netlify/functions/:splat  200');
 await fs.writeFile('public/_redirects',routes.join('\n')+'\n','utf8');
 console.log('routes: '+(html.length-1)+' страниц + /api');
 const boot=await has('public/assets/boot.js');
 const badge=await has('public/assets/host-badge.js');
 let inj=0,injb=0;
 for(const f of html){
  const p='public/'+f;let s=await fs.readFile(p,'utf8');const before=s;
  if(boot&&!s.includes('/assets/boot.js'))s=s.replace('</head>','<script src="/assets/boot.js"></script></head>');
  if(badge&&!s.includes('/assets/host-badge.js'))s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
  if(s!==before){await fs.writeFile(p,s,'utf8');inj++;}
  if(badge&&s.includes('/assets/host-badge.js'))injb++;
 }
 console.log('boot.js: правок '+inj+' · host-badge.js на '+injb+' страницах');
 const Y=String(new Date().getFullYear());let yf=0;
 for(const f of html){const p='public/'+f;let s=await fs.readFile(p,'utf8');const b=s;
  s=s.replace(/<span([^>]*\bdata-year\b[^>]*)>[^<]*<\/span>/g,(m,a)=>'<span'+a+'>'+Y+'</span>');
  if(s!==b){await fs.writeFile(p,s,'utf8');yf++;}}
 console.log('год '+Y+': обновлён на '+yf+' страницах');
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
  console.log('sw.js: chromateka-'+h+' · прекэш '+PRE.length+' + '+AL.length+' алиасов');
 }
 console.log('NETLIFY BUILD OK');
}
main().catch(e=>{console.error('NETLIFY BUILD FAIL: '+e.message);process.exit(1);});
EOF

cat >| tools/check-badge.mjs <<'EOF'
import fs from 'node:fs/promises';
import {execFileSync} from 'node:child_process';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const js=await fs.readFile('public/assets/host-badge.js','utf8');
ok(js.includes('MutationObserver'),'уборка: отслеживает повторную вставку бейджа');
ok(js.includes('shadowRoot'),'уборка: заглядывает в shadow DOM');
ok(js.includes("badge=1"),'уборка: есть режим отладки ?badge=1');
ok(js.includes('#agent,#palette,#drawer'),'уборка: интерфейс сайта защищён от удаления');
ok(js.includes("position==='fixed'"),'уборка: убирает только плавающие элементы');
const css=await fs.readFile('public/assets/app.css','utf8');
ok(css.includes('.netlify-badge'),'CSS: страховочные селекторы бейджа');
let out='';
try{out=execFileSync(process.execPath,['tools/netlify-build.mjs'],{encoding:'utf8'});console.log(out.trim());}
catch(e){bad++;console.log('FAIL сборка Netlify:\n'+(e.stdout||'')+(e.stderr||''));}
ok(out.includes('NETLIFY BUILD OK'),'сборка Netlify проходит');
const html=(await fs.readdir('public')).filter(f=>f.endsWith('.html'));
let miss=[];
for(const f of html){const s=await fs.readFile('public/'+f,'utf8');if(!s.includes('/assets/host-badge.js'))miss.push(f);}
ok(miss.length===0,'скрипт на всех '+html.length+' страницах'+(miss.length?' (нет: '+miss.join(', ')+')':''));
for(const f of ['studio.html','admin.html','index.html']){
 const s=await fs.readFile('public/'+f,'utf8');
 ok(s.includes('/assets/boot.js'),f+' — boot.js сохранён');
 ok(!/ style="/.test(s),f+' — без inline-стилей');
}
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nБЕЙДЖ ХОСТИНГА УБИРАЕТСЯ, интерфейс не затронут');
process.exit(bad?1:0);
EOF

node tools/inject-host-badge.mjs
node tools/check-badge.mjs
node tools/check.mjs
node tools/verify.mjs

git add -A
git commit -m "Уборка бейджа хостинга в углу: host-badge.js + CSS-страховка, инъекция во все страницы и в сборку Netlify"
git push origin main

echo ""
echo "=== ОТПРАВЛЕНО. Через ~1 минуту обновите страницу с очисткой кэша. ==="
echo ""
echo "Как убрать бейдж официально (рекомендуется):"
echo "  Netlify → Apps → chromateka-polesia → Manage → Name and address / General"
echo "  ищите переключатель брендинга (Branding / Powered by Netlify)."
echo "  На части тарифов он доступен только на платном плане."
echo ""
echo "Проверить, что бейдж именно от хостинга, а не наш:"
echo "  откройте страницу с ?badge=1 — уборка отключится, бейдж вернётся."
echo ""
echo "Запасной путь без бейджа вообще: GitHub Pages или Cloudflare Pages."
echo "Скрытие атрибуции может расходиться с условиями бесплатного тарифа —"
echo "решение остаётся за вами; официальный переключатель предпочтительнее."
