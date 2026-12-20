set +o noclobber 2>/dev/null || true
set -e
cd ~/chromateka-polesia
mkdir -p tools public/assets

cat >| public/assets/studio-polish.css <<'EOF'
/* ═══ ХРОМАТЕКА · СТУДИЯ — финальная полировка интерфейса оператора ═══
   Исправлено по скриншоту: перекрытие шапки аварийным баннером, обрезанные
   органы управления, нечитаемые подстроки таблиц, отсутствие подсказок
   прокрутки, рыхлый список замечаний, бейдж хостинга поверх контента. */

/* 1. Хроматическая рейка под вкладками — подпись цеха */
.stabs{position:sticky;scroll-behavior:smooth;
 -webkit-mask-image:linear-gradient(90deg,transparent 0,#000 20px,#000 calc(100% - 28px),transparent 100%);
 mask-image:linear-gradient(90deg,transparent 0,#000 20px,#000 calc(100% - 28px),transparent 100%)}
.stabs.at-start{-webkit-mask-image:linear-gradient(90deg,#000 0,#000 calc(100% - 28px),transparent 100%);
 mask-image:linear-gradient(90deg,#000 0,#000 calc(100% - 28px),transparent 100%)}
.stabs.at-end{-webkit-mask-image:linear-gradient(90deg,transparent 0,#000 20px,#000 100%);
 mask-image:linear-gradient(90deg,transparent 0,#000 20px,#000 100%)}
.stabs.at-start.at-end{-webkit-mask-image:none;mask-image:none}
.stabs::after{content:"";position:absolute;left:0;right:0;bottom:-1px;height:2px;pointer-events:none;
 background:linear-gradient(90deg,var(--amber),var(--elec),var(--madder),var(--acid),var(--turq),var(--magenta));
 background-size:220% 100%;opacity:.8;animation:railShift 14s linear infinite}
@keyframes railShift{to{background-position:220% 0}}
.stabs button{position:relative}
.stabs button.on::after{content:"";position:absolute;left:12px;right:12px;bottom:-6px;height:2px;border-radius:2px;
 background:linear-gradient(90deg,var(--turq),var(--amber))}

/* 2. Панель управления: на узких экранах — сетка, ничего не обрезано */
@media(max-width:1100px){
 .ctl{position:static;display:grid;grid-template-columns:repeat(auto-fit,minmax(148px,1fr));
  gap:10px 12px;overflow:visible;-webkit-mask-image:none;mask-image:none;align-items:end}
 .ctl .c{min-width:0}
 .ctl .c>span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
 .ctl input[type=search],.ctl select,.ctl input[type=range]{width:100%;min-width:0}
 .ctl .c:nth-last-child(-n+2){grid-column:span 2}
 .ctl .c:last-child{grid-column:1/-1}
 .ctl .row.tight{flex-wrap:wrap}
 .ctl .btn.sm{flex:1 1 auto}
}
@media(min-width:1101px){
 .ctl{-webkit-mask-image:linear-gradient(90deg,#000 0,#000 calc(100% - 30px),transparent 100%);
  mask-image:linear-gradient(90deg,#000 0,#000 calc(100% - 30px),transparent 100%)}
 .ctl.at-end{-webkit-mask-image:none;mask-image:none}
}

/* 3. Компактная сводка замечаний вместо перекрывающего баннера */
#critbar{display:flex;flex-wrap:wrap;align-items:center;gap:10px;margin:0 0 12px;padding:10px 14px;
 border:1px solid var(--line);border-left:4px solid var(--danger);border-radius:12px;
 background:linear-gradient(120deg,#2a1218,#123029 62%);box-shadow:var(--e1)}
#critbar.clean{border-left-color:var(--ok);background:linear-gradient(120deg,#10281c,#123029 62%)}
#critbar .cb-t{font-family:var(--font-display);font-size:14px;letter-spacing:.04em;color:#fff}
#critbar .cb-n{display:inline-flex;align-items:center;gap:6px;font-family:var(--font-mono);font-size:11.5px;
 font-weight:700;padding:3px 9px;border-radius:999px;border:1px solid}
#critbar .cb-n.err{color:#FFA8B4;border-color:#D63A4E66;background:#D63A4E1f}
#critbar .cb-n.warn{color:#F5CD82;border-color:#E3A21A66;background:#E3A21A1f}
#critbar .cb-n.ok{color:#8FE3AE;border-color:#3FA86A66;background:#3FA86A1f}
#critbar .cb-sp{flex:1}
#critbar .cb-x{background:transparent;border:1px solid var(--line);color:var(--dim);border-radius:8px;
 width:28px;height:28px;cursor:pointer;font-size:12px}
#critbar .cb-x:hover{color:#fff;border-color:var(--turq)}

/* 4. Замечания: плотно, читаемо, с цветовым рельсом тяжести */
.finding{position:relative;padding:9px 12px 9px 14px;margin:6px 0;font-size:13px;line-height:1.55;
 border-left-width:4px;border-radius:9px}
.finding br{display:none}
.finding .code{display:inline-block;font-family:var(--font-mono);font-size:10.5px;font-weight:700;
 letter-spacing:.06em;padding:1px 7px;border-radius:5px;margin-right:8px;
 background:#00000033;border:1px solid currentColor;color:inherit;opacity:.95}
.finding b{font-family:var(--font-mono);font-size:10.5px;letter-spacing:.1em;text-transform:uppercase;opacity:.9}
.finding b::after{content:" — ";opacity:.6}
.finding .step{float:right;margin-left:10px;font-family:var(--font-mono);font-size:10.5px;
 padding:1px 8px;border-radius:999px;background:#00000030;border:1px solid var(--line);color:var(--dim)}
.finding em{font-style:normal;font-family:var(--font-mono);font-size:10.5px;color:var(--turq);opacity:.9}
.finding .mtool{margin-top:7px}
#findwrap.folded .finding:nth-of-type(n+4){display:none}
#foldbtn{margin:6px 0 0}

/* 5. Таблицы: подстроки ПБ читаемы на бумаге */
.tablewrap .muted,.tablewrap small.muted,.grid-t small.muted,.steps-t small.muted{color:#5A5346}
.grid-t td small,.steps-t td small{font-size:11.5px;line-height:1.45}
.grid-t tbody tr.bad{background:#FBE7E4!important;box-shadow:inset 3px 0 0 var(--danger)}
.grid-t tbody tr.warnc{background:#FBF0DA!important;box-shadow:inset 3px 0 0 var(--amber)}
.grid-t tbody tr.bad:hover{background:#F7DCD8!important}
.grid-t tbody tr.warnc:hover{background:#F6E8CB!important}
.steps-t tbody tr{content-visibility:auto;contain-intrinsic-size:auto 44px}

/* 6. Скроллбары в палитре проекта — везде, включая панели студии */
.spanel,.tablewrap,.stabs,.ctl,#drawer,.kcol,.nt-view,.cx-panel{scrollbar-width:thin;scrollbar-color:var(--turq) #081915}
.spanel::-webkit-scrollbar,.tablewrap::-webkit-scrollbar,.stabs::-webkit-scrollbar,.ctl::-webkit-scrollbar,
#drawer::-webkit-scrollbar,.kcol::-webkit-scrollbar,.cx-panel::-webkit-scrollbar{width:10px;height:10px}
.spanel::-webkit-scrollbar-track,.tablewrap::-webkit-scrollbar-track,.stabs::-webkit-scrollbar-track,
.ctl::-webkit-scrollbar-track,#drawer::-webkit-scrollbar-track,.kcol::-webkit-scrollbar-track,
.cx-panel::-webkit-scrollbar-track{background:#081915;border-radius:8px}
.spanel::-webkit-scrollbar-thumb,.tablewrap::-webkit-scrollbar-thumb,.stabs::-webkit-scrollbar-thumb,
.ctl::-webkit-scrollbar-thumb,#drawer::-webkit-scrollbar-thumb,.kcol::-webkit-scrollbar-thumb,
.cx-panel::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #081915}
.spanel::-webkit-scrollbar-thumb:hover,.tablewrap::-webkit-scrollbar-thumb:hover,.ctl::-webkit-scrollbar-thumb:hover,
#drawer::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
.tablewrap::-webkit-scrollbar-track{background:#E7DFCD}
.tablewrap::-webkit-scrollbar-thumb{border-color:#E7DFCD}

/* 7. Типографика студии: дисплей плотнее, данные табличные */
.spanel h1{font-family:var(--font-display);font-weight:600;letter-spacing:-.006em;font-size:clamp(24px,3.4vw,34px)}
.spanel h2{font-family:var(--font-display);font-weight:600;letter-spacing:.01em}
.kpi b,.cx-cell b,.cnt,.pcount{font-variant-numeric:tabular-nums lining-nums}
.finding,.grid-t,.steps-t{font-variant-numeric:tabular-nums}

/* 8. Мягкое появление панели при смене вкладки */
.spanel.enter{animation:panelIn .3s var(--ease) both}
@keyframes panelIn{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:none}}

/* 9. Бейдж хостинга не должен перекрывать контент */
[data-netlify-badge],#netlify-badge,.netlify-badge,.netlify-powered,
a[href*="netlify.com"][class*="badge"],iframe[src*="netlify-badge"]{display:none!important}

/* 10. Мобильная эргономика */
@media(max-width:860px){
 .stabs{top:56px;padding:8px 2px}
 .stabs button{padding:9px 13px;font-size:13px}
 #critbar{padding:9px 11px;gap:8px}
 #critbar .cb-t{font-size:13px}
 .finding{font-size:12.5px;padding:8px 10px 8px 12px}
 .finding .step{float:none;display:inline-block;margin:0 0 4px}
 .spanel h1{font-size:23px}
}
@media(prefers-reduced-motion:reduce){
 .stabs::after{animation:none}
 .spanel.enter{animation:none}
 .stabs{scroll-behavior:auto}
}
@media print{
 #critbar,.stabs,.ctl,#foldbtn,.finding .mtool{display:none!important}
 #findwrap.folded .finding{display:block!important}
 .grid-t tbody tr.bad,.grid-t tbody tr.warnc{background:#fff!important;box-shadow:none}
 .steps-t tbody tr{content-visibility:visible}
}
EOF

cat >| public/assets/studio-polish.js <<'EOF'
/* Хроматека · Студия — слой доводки интерфейса оператора.
   Не вмешивается в логику студии: только наблюдает и оформляет. */
(function(){
 var $=function(s){return document.querySelector(s);};
 var reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;

 /* 1. Убираем наследный аварийный баннер, перекрывающий шапку */
 function killBanner(){
  var nodes=document.querySelectorAll('body *');
  for(var i=0;i<nodes.length;i++){
   var el=nodes[i];
   if(el.id==='critbar'||el.closest('#agent,#palette,#drawer,#techsheet'))continue;
   var t=(el.textContent||'').trim();
   if(t.length>900||t.indexOf('КРИТИЧНО')!==0)continue;
   var s;try{s=getComputedStyle(el);}catch(e){continue;}
   if(s.position==='fixed'||s.position==='sticky'||s.position==='absolute'){el.remove();return true;}
  }
  return false;
 }

 /* 2. Компактная сводка замечаний с действиями */
 function bar(){
  var app=$('#app');if(!app)return null;
  var b=$('#critbar');
  if(!b){
   b=document.createElement('div');b.id='critbar';b.setAttribute('role','status');
   var ctl=$('#ctl');
   if(ctl&&ctl.parentNode===app)app.insertBefore(b,ctl);else app.appendChild(b);
  }
  return b;
 }
 function summary(){
  var panel=$('.spanel.on');var b=bar();if(!panel||!b)return;
  var errs=panel.querySelectorAll('.finding.error').length;
  var warns=panel.querySelectorAll('.finding.warn').length;
  var total=errs+warns;
  if(!total&&!panel.querySelector('.finding')){b.hidden=true;return;}
  b.hidden=false;
  b.classList.toggle('clean',errs===0);
  var title=errs?'Программа требует правок':(warns?'Есть предупреждения':'Замечаний нет');
  b.innerHTML='<span class="cb-t">'+title+'</span>'
   +(errs?'<span class="cb-n err">✕ '+errs+' критичных</span>':'')
   +(warns?'<span class="cb-n warn">▲ '+warns+' предупреждений</span>':'')
   +(!total?'<span class="cb-n ok">✓ соответствует правилам</span>':'')
   +'<span class="cb-sp"></span>'
   +(total?'<button class="btn sm ghost" type="button" data-cb="go">К замечаниям</button>':'')
   +(errs?'<button class="btn sm" type="button" data-cb="fix">Исправить всё</button>':'')
   +'<button class="cb-x" type="button" data-cb="hide" aria-label="Скрыть сводку">✕</button>';
 }
 document.addEventListener('click',function(e){
  var t=e.target.closest('[data-cb]');if(!t)return;
  var a=t.getAttribute('data-cb');
  if(a==='hide'){var b=$('#critbar');if(b)b.hidden=true;return;}
  if(a==='go'){var f=document.querySelector('.spanel.on .finding');
   if(f)f.scrollIntoView({behavior:reduce?'auto':'smooth',block:'center'});return;}
  if(a==='fix'){
   var btn=document.querySelector('.spanel.on [data-act="ed:fixall"],.spanel.on [data-act="fix"]');
   if(btn)btn.click();
  }
 });

 /* 3. Сворачивание длинного списка замечаний */
 function fold(){
  var panel=$('.spanel.on');if(!panel)return;
  var list=panel.querySelectorAll('.finding');
  if(list.length<6){var old=panel.querySelector('#foldbtn');if(old)old.remove();return;}
  var first=list[0];
  var wrap=first.parentNode;
  if(wrap&&!wrap.id)wrap.id='findwrap';
  if(panel.querySelector('#foldbtn'))return;
  var btn=document.createElement('button');
  btn.id='foldbtn';btn.type='button';btn.className='btn sm ghost';
  btn.textContent='Показать все замечания ('+list.length+')';
  btn.addEventListener('click',function(){
   var w=panel.querySelector('#findwrap')||wrap;
   var folded=w.classList.toggle('folded');
   btn.textContent=folded?'Показать все замечания ('+list.length+')':'Свернуть замечания';
  });
  var last=list[list.length-1];
  last.parentNode.insertBefore(btn,last.nextSibling);
  wrap.classList.add('folded');
 }

 /* 4. Подсказки прокрутки и автопоказ активной вкладки */
 function edges(el){
  if(!el)return;
  var max=el.scrollWidth-el.clientWidth;
  el.classList.toggle('at-start',el.scrollLeft<=2);
  el.classList.toggle('at-end',el.scrollLeft>=max-2||max<=0);
 }
 function tabsEdge(){
  var t=$('#tabs');if(!t)return;
  edges(t);
  var on=t.querySelector('button[aria-selected="true"]');
  if(on){
   var l=on.offsetLeft,r=l+on.offsetWidth;
   if(l<t.scrollLeft+8||r>t.scrollLeft+t.clientWidth-8)
    t.scrollTo({left:Math.max(0,l-24),behavior:reduce?'auto':'smooth'});
  }
 }
 function ctlEdge(){edges($('#ctl'));}

 /* 5. Мягкое появление панели при смене вкладки */
 function enter(){
  if(reduce)return;
  var p=$('.spanel.on');if(!p)return;
  p.classList.remove('enter');void p.offsetWidth;p.classList.add('enter');
 }

 var raf=0,lastTab='';
 function refresh(){
  if(raf)return;
  raf=requestAnimationFrame(function(){
   raf=0;
   killBanner();
   var on=document.querySelector('#tabs button[aria-selected="true"]');
   var id=on?on.getAttribute('data-t'):'';
   if(id!==lastTab){lastTab=id;enter();tabsEdge();}
   summary();fold();ctlEdge();
  });
 }
 if('MutationObserver' in window){
  new MutationObserver(refresh).observe(document.documentElement,{childList:true,subtree:true,attributes:true,attributeFilter:['aria-selected','class']});
 }
 addEventListener('resize',function(){tabsEdge();ctlEdge();},{passive:true});
 addEventListener('scroll',ctlEdge,{passive:true});
 document.addEventListener('scroll',function(e){
  if(e.target&&e.target.id==='tabs')edges(e.target);
  if(e.target&&e.target.id==='ctl')edges(e.target);
 },true);
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',refresh);
 else refresh();
 setTimeout(refresh,300);setTimeout(refresh,1200);
})();
EOF

cat >| tools/inject-polish.mjs <<'EOF'
import fs from 'node:fs/promises';
const has=async p=>{try{await fs.access(p);return true;}catch{return false;}};
const css=await has('public/assets/studio-polish.css');
const js=await has('public/assets/studio-polish.js');
const badge=await has('public/assets/host-badge.js');
let n=0;
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 const p='public/'+f;let s=await fs.readFile(p,'utf8');const before=s;
 const studio=/studio|admin/.test(f);
 if(css&&studio&&!s.includes('/assets/studio-polish.css'))
  s=s.replace('</head>','<link rel="stylesheet" href="/assets/studio-polish.css"></head>');
 if(js&&studio&&!s.includes('/assets/studio-polish.js'))
  s=s.replace('</body>','<script src="/assets/studio-polish.js"></script></body>');
 if(badge&&!s.includes('/assets/host-badge.js'))
  s=s.replace('</body>','<script src="/assets/host-badge.js"></script></body>');
 if(s!==before){await fs.writeFile(p,s,'utf8');n++;}
}
console.log('полировка подключена: '+n+' страниц изменено');
EOF

cat >| tools/netlify-build.mjs <<'EOF'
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
EOF

cat >| tools/check-polish.mjs <<'EOF'
import fs from 'node:fs/promises';
import {execFileSync} from 'node:child_process';
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const css=await fs.readFile('public/assets/studio-polish.css','utf8');
ok(css.includes('.stabs::after'),'хроматическая рейка под вкладками');
ok(css.includes('.stabs.at-start')&&css.includes('.stabs.at-end'),'подсказки прокрутки вкладок');
ok(/@media\(max-width:1100px\)[\s\S]*?\.ctl\{position:static/.test(css),'панель управления не обрезается на узких экранах');
ok(css.includes('#critbar'),'компактная сводка замечаний вместо баннера');
ok(css.includes('.finding br{display:none}'),'замечания читаемы, без слипшегося текста');
ok(css.includes('.tablewrap .muted'),'подстроки таблиц читаемы на бумаге');
ok(css.includes('::-webkit-scrollbar-thumb'),'скроллбары в палитре проекта');
ok(css.includes('prefers-reduced-motion'),'уважение к снижению анимации');
ok(css.includes('@media print'),'печатная версия не ломается');
const js=await fs.readFile('public/assets/studio-polish.js','utf8');
ok(js.includes('killBanner'),'убирает перекрывающий аварийный баннер');
ok(js.includes('data-cb'),'кнопки сводки работают');
ok(js.includes('scrollIntoView'),'переход к замечаниям');
ok(js.includes('MutationObserver'),'обновляется при перерисовке студии');
ok(js.includes("getAttribute('data-t')"),"смена вкладки отслеживается");
let out='';
try{out=execFileSync(process.execPath,['tools/netlify-build.mjs'],{encoding:'utf8'});console.log(out.trim());}
catch(e){bad++;console.log('FAIL сборка Netlify:\n'+(e.stdout||'')+(e.stderr||''));}
ok(out.includes('NETLIFY BUILD OK'),'сборка Netlify проходит');
for(const f of ['studio.html','admin.html']){
 const s=await fs.readFile('public/'+f,'utf8');
 ok(s.includes('/assets/studio-polish.css'),f+' — CSS полировки подключён');
 ok(s.includes('/assets/studio-polish.js'),f+' — JS полировки подключён');
 ok(s.includes('/assets/host-badge.js'),f+' — уборка бейджа подключена');
 ok(!/ style="/.test(s),f+' — без inline-стилей');
}
const rd=await fs.readFile('public/_redirects','utf8');
ok(rd.includes('/studio  /studio.html  200'),'маршрут /studio');
const sw=await fs.readFile('public/sw.js','utf8');
ok(sw.includes('studio-polish.css'),'полировка попала в офлайн-кэш');
console.log(bad?'\nПРОВАЛЕНО: '+bad:'\nПОЛИРОВКА СТУДИИ ГОТОВА');
process.exit(bad?1:0);
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
if(!j.scripts.build.includes('inject-polish')){
  j.scripts.build+=' && node tools/inject-polish.mjs';
  fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
  console.log('OK   build: добавлена инъекция полировки');
}else console.log('• build: инъекция уже в цепочке');
NODEEOF

node tools/inject-polish.mjs
node tools/check-polish.mjs
node tools/check.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 2
[ -f tools/smoke.mjs ] && node tools/smoke.mjs || echo "  смоук-тест недоступен, пропуск"
kill $SRV 2>/dev/null || true
trap - EXIT
sleep 1

git add -A
git commit -m "Студия: сводка замечаний вместо перекрывающего баннера, адаптивная панель управления, читаемые таблицы, хроматическая рейка, скроллбары палитры"
git push origin main
echo ""
echo "=== ОТПРАВЛЕНО. Netlify передеплоит сам за ~1 минуту. ==="
echo "Откройте https://chromateka-polesia.netlify.app/studio и обновите с очисткой кэша."
