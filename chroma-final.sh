set -e
cd ~/chromateka-polesia
mkdir -p public/assets/fonts tools

cat > tools/fonts.mjs <<'EOF'
import fs from 'node:fs/promises';
const DIR='public/assets/fonts';
const CY='U+0301,U+0400-045F,U+0490-0491,U+04B0-04B1,U+2116';
const LA='U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+2074,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD';
const FAM=[
 {slug:'oswald',fam:'Chroma Display',weight:'200 700',ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/oswald/Oswald%5Bwght%5D.ttf'},
 {slug:'manrope',fam:'Chroma Text',weight:'200 800',ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/manrope/Manrope%5Bwght%5D.ttf'},
 {slug:'jetbrains-mono',fam:'Chroma Mono',weight:'100 800',ttf:'https://raw.githubusercontent.com/google/fonts/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf'}
];
await fs.mkdir(DIR,{recursive:true});
async function grab(urls,path,min){
 try{if((await fs.stat(path)).size>min)return true;}catch{}
 for(const u of urls){
  try{const r=await fetch(u,{signal:AbortSignal.timeout(20000),redirect:'follow'});
   if(!r.ok)continue;const b=Buffer.from(await r.arrayBuffer());
   if(b.length>min){await fs.writeFile(path,b);return true;}
  }catch{}
 }
 return false;
}
const faces=[];let ok=0,preload='';
for(const f of FAM){
 for(const [sub,range] of [['cyrillic',CY],['latin',LA]]){
  const file=f.slug+'-'+sub+'.woff2',path=DIR+'/'+file;
  const got=await grab([
   'https://cdn.jsdelivr.net/fontsource/fonts/'+f.slug+'@latest/'+sub+'-wght-normal.woff2',
   'https://cdn.jsdelivr.net/fontsource/fonts/'+f.slug+'@latest/'+sub+'-500-normal.woff2'
  ],path,3000);
  if(got){ok++;faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+file+"') format('woff2');font-weight:"+f.weight+";font-style:normal;font-display:swap;unicode-range:"+range+";}");
   if(f.slug==='oswald'&&sub==='cyrillic')preload=file;
   console.log('OK   '+f.fam+' · '+sub+' · '+Math.round((await fs.stat(path)).size/1024)+' КБ');}
 }
 if(!faces.some(x=>x.includes(f.slug))){
  const path=DIR+'/'+f.slug+'.ttf';
  if(await grab([f.ttf],path,20000)){ok++;faces.push("@font-face{font-family:'"+f.fam+"';src:url('/assets/fonts/"+f.slug+".ttf') format('truetype-variations');font-weight:"+f.weight+";font-style:normal;font-display:swap;}");
   console.log('OK   '+f.fam+' · полный TTF (запасной источник)');}
  else console.log('• '+f.fam+' недоступен — системный запасной стек');
 }
}
await fs.writeFile('public/assets/fonts.css',"/* Хроматека Полесья — собственная типографика, self-hosted, CSP font-src 'self' */\n"+faces.join('\n')+'\n','utf8');
await fs.writeFile('public/assets/fonts.preload.txt',preload,'utf8');
console.log('fonts.css: '+ok+' файлов шрифтов подключено');
EOF

cat > tools/build-search.mjs <<'EOF'
import fs from 'node:fs/promises';
import {ARTICLES,GLOSSARY,MACHINES,DEFECTS,CHEMS,TONES,QC} from '../src/content.mjs';
import {PROGRAMS,norm,CHEM} from '../public/assets/pdata.js';
const rec=[];
const add=(kind,title,sub,url,body,keys)=>rec.push({kind,title,sub,url,body:String(body||'').slice(0,240),keys:String(keys||'').toLowerCase()});
const PAGES=[['/','Главная','Пульт крашения, метрики, разделы'],['/machines','Оборудование','Паспорт парка'],['/recipes','Рецептуры','Дозы по тонам'],['/programs','Программы','Пошаговые листы 6 / 10 / 12 / 9'],['/program9','Аудит программы 9','Разбор ошибок и бирюза'],['/lab','Лаборатория','Методики, ISO, химикаты'],['/articles','Статьи','База знаний'],['/calc','Калькулятор','Навески и модуль ванны'],['/glossary','Словарь','Термины'],['/studio','Студия технолога','Партии, брак, склад, KPI']];
PAGES.forEach(p=>add('Раздел',p[1],p[2],p[0],p[2],p[1]));
const PID={p6:'p6',p10:'p10',p12:'p12',p9:'p9'};
for(const p of PROGRAMS){
 if(!PID[p.id])continue;
 add('Программа',p.name,'полный пошаговый лист','/programs#'+PID[p.id],p.meta.volume+' л · '+p.steps.length+' шагов',p.name);
 norm(p).forEach(s=>{
  let ptxt='';
  if(s.fn==='temp')ptxt=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин, '+s.label;
  else if(s.fn==='dose')ptxt='дозирование '+s.tank+', '+s.min+' мин, '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'красильная ванна');
  else if(s.fn==='call')ptxt='вызов оператора: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')ptxt='перекачка ПБ → машина, '+s.temp+' °C, '+s.level+' см';
  else if(s.fn==='drain')ptxt='слив '+(s.mode==='full'?'полный':'уровень')+', '+s.min+' мин, насос '+s.pump;
  else ptxt='системная функция';
  add('Шаг',String(s.n).padStart(3,'0')+' · '+p.name.replace('Программа ','пр. ').split(' · ')[0],ptxt,'/programs?s='+String(s.n).padStart(3,'0')+'#'+PID[p.id],ptxt,p.name+' '+s.label);
 });
}
ARTICLES.forEach(a=>add('Статья',a.title,a.desc,'/article-'+a.slug,a.lead,a.title));
GLOSSARY.forEach(g=>add('Термин',g[0],g[1],'/glossary',g[1],g[0]));
MACHINES.forEach(m=>add('Аппарат',m.n,m.t,'/machines',m.p+' · '+m.u,m.n+' '+m.c));
DEFECTS.forEach(d=>add('Дефект',d[0],d[1],'/article-defekty-krasheniya',d[2],d[0]+' '+d[1]));
CHEMS.forEach(c=>add('Химикат',c[0],c[1],'/lab','доза '+c[2]+' · '+c[3],c[0]));
TONES.slice(1).forEach(t=>add('Тон',t[0],'краситель '+t[1]+' % owf','/recipes','соль '+t[2]+' г/л · '+t[3]+' · фиксация '+t[5],t[0]));
QC.forEach(q=>add('Контроль',q[0],q[1],'/lab',q[2]+' · '+q[3],q[0]+' '+q[1]));
[['batches','Журнал партий'],['defects','Брак и перекрасы'],['stock','Склад химикатов'],['kpi','KPI right-first-time'],['cat','Каталоги'],['notes','Заметки'],['edit','Редактор программ'],['valid','Валидатор'],['grad','Калькулятор'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал проверок'],['set','Настройки']].forEach(t=>add('Студия',t[1],'вкладка студии технолога','/studio',t[1],t[1]));
await fs.writeFile('public/assets/search-index.json',JSON.stringify(rec),'utf8');
console.log('search-index.json: '+rec.length+' записей');
EOF

cat > public/assets/palette.css <<'EOF'
.cmdk{display:inline-flex;align-items:center;gap:8px;flex:0 0 auto;border:1px solid var(--line);
 background:#0d1233;color:var(--dim);border-radius:999px;padding:7px 13px;font:inherit;font-size:12.5px;cursor:pointer;
 transition:border-color var(--tf),color var(--tf),background var(--tf)}
.cmdk:hover{color:#fff;border-color:var(--turq);background:#0e9aa71a}
.cmdk svg{width:15px;height:15px;flex:0 0 auto}
.cmdk kbd{font-family:var(--font-mono);font-size:10px;border:1px solid var(--line);border-radius:5px;padding:1px 5px;color:var(--faint)}
#palette{border:0;padding:0;background:transparent;color:var(--txt);max-width:min(720px,94vw);width:100%;margin:auto}
#palette::backdrop{background:rgba(6,9,26,.76);backdrop-filter:blur(6px)}
#palette .pl-box{background:linear-gradient(170deg,#161d4d,#0c1130);border:1px solid var(--turq);border-radius:18px;
 box-shadow:0 34px 90px #000c;overflow:hidden;display:flex;flex-direction:column;max-height:min(78vh,660px)}
#palette .pl-top{display:flex;align-items:center;gap:10px;padding:14px 16px;border-bottom:1px solid var(--line);background:#0d1233}
#palette .pl-top svg{width:18px;height:18px;color:var(--turq);flex:0 0 auto}
#palette input{flex:1;border:0;background:transparent;color:#fff;font:inherit;font-size:16px;padding:4px 0;min-width:0}
#palette input:focus{outline:none;border:0}
#palette .pl-esc{border:1px solid var(--line);background:transparent;color:var(--faint);border-radius:6px;padding:3px 8px;font-family:var(--font-mono);font-size:10.5px;cursor:pointer}
#palette .pl-list{overflow-y:auto;padding:8px;display:flex;flex-direction:column;gap:4px;min-height:120px}
#palette .pl-list::-webkit-scrollbar{width:10px}
#palette .pl-list::-webkit-scrollbar-track{background:#0a0e28}
#palette .pl-list::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #0a0e28}
#palette .pl-list::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
#palette .pl-group{font-family:var(--font-mono);font-size:9.5px;letter-spacing:.18em;text-transform:uppercase;color:var(--faint);padding:10px 10px 4px;font-weight:700}
#palette .pl-item{display:grid;grid-template-columns:auto 1fr auto;gap:10px;align-items:center;text-align:left;
 border:1px solid transparent;background:transparent;color:var(--txt);border-radius:11px;padding:9px 11px;cursor:pointer;font:inherit}
#palette .pl-item:hover,#palette .pl-item.on{background:#0e9aa71f;border-color:#0e9aa766}
#palette .pl-kind{font-family:var(--font-mono);font-size:9.5px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;
 border-radius:5px;padding:3px 7px;color:#04202a;background:var(--turq);white-space:nowrap}
#palette .pl-kind.k-step{background:#c22f4c;color:#fff}
#palette .pl-kind.k-prog{background:#e8a020;color:#231a00}
#palette .pl-kind.k-art{background:#7fb069;color:#0d2110}
#palette .pl-kind.k-term{background:#5a6b9e;color:#fff}
#palette .pl-kind.k-app{background:#1f6fb2;color:#fff}
#palette .pl-kind.k-def{background:#d33a52;color:#fff}
#palette .pl-kind.k-chem{background:#b0348c;color:#fff}
#palette .pl-kind.k-studio{background:#0e9aa7;color:#04202a}
#palette .pl-tx{min-width:0}
#palette .pl-t{display:block;font-weight:600;font-size:14px;color:#fff;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#palette .pl-s{display:block;font-size:12px;color:var(--dim);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#palette .pl-go{color:var(--faint);font-size:15px}
#palette .pl-empty{padding:22px 16px;color:var(--dim);font-size:13.5px;text-align:center}
#palette .pl-foot{display:flex;flex-wrap:wrap;gap:12px;padding:10px 16px;border-top:1px solid var(--line);background:#0d1233;font-size:11px;color:var(--faint)}
#palette .pl-foot b{font-family:var(--font-mono);color:var(--dim);font-weight:600}
@media(max-width:860px){
 .cmdk{padding:7px 10px}
 .cmdk .cmdk-t,.cmdk kbd{display:none}
 #palette{max-width:100vw;margin:auto 0 0;align-self:flex-end}
 #palette .pl-box{border-radius:18px 18px 0 0;max-height:86vh}
}
@media print{.cmdk,#palette{display:none!important}}
EOF

cat > public/assets/palette.js <<'EOF'
const ICON='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M16.5 16.5 21 21"/></svg>';
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const KIND={'Раздел':'','Программа':'k-prog','Шаг':'k-step','Статья':'k-art','Термин':'k-term','Аппарат':'k-app','Дефект':'k-def','Химикат':'k-chem','Тон':'k-prog','Контроль':'k-art','Студия':'k-studio'};
let idx=null,items=[],sel=0,loading=false;
const dlg=document.createElement('dialog');dlg.id='palette';dlg.setAttribute('aria-label','Поиск по сайту');
dlg.innerHTML='<div class="pl-box"><div class="pl-top">'+ICON+'<input id="plq" type="search" placeholder="Поиск: программа, шаг, дефект, химикат, термин…" autocomplete="off" aria-label="Строка поиска"><button class="pl-esc" type="button" id="plclose">ESC</button></div>'
 +'<div class="pl-list" id="pllist" role="listbox" aria-label="Результаты"></div>'
 +'<div class="pl-foot"><span><b>↑↓</b> выбор</span><span><b>Enter</b> открыть</span><span><b>Esc</b> закрыть</span><span><b>Ctrl+K</b> вызов</span><span id="plcount"></span></div></div>';
document.body.appendChild(dlg);
const q=dlg.querySelector('#plq'),list=dlg.querySelector('#pllist'),count=dlg.querySelector('#plcount');
const SUG=['программа 9','дозирование','мыловка','бирюза','соль','мягчитель','ΔE','валидатор','склад','T858'];
async function load(){
 if(idx||loading)return;loading=true;
 try{const r=await fetch('/assets/search-index.json');idx=await r.json();}catch{idx=[];}
 loading=false;
}
function score(r,terms){
 const t=(r.title+' '+r.sub+' '+r.body+' '+r.keys).toLowerCase();
 let s=0;
 for(const w of terms){
  if(!t.includes(w))return 0;
  if(r.title.toLowerCase().startsWith(w))s+=14;
  else if(r.title.toLowerCase().includes(w))s+=9;
  if(r.keys.includes(w))s+=5;
  if(r.sub.toLowerCase().includes(w))s+=3;
  if(r.body.toLowerCase().includes(w))s+=2;
 }
 if(r.kind==='Раздел')s+=3;
 if(r.kind==='Программа')s+=2;
 return s;
}
function render(){
 const raw=q.value.trim().toLowerCase();
 if(!idx){list.innerHTML='<div class="pl-empty">Загружаю индекс…</div>';count.textContent='';return;}
 if(!raw){
  const recent=(()=>{try{return JSON.parse(localStorage.getItem('chroma.recent'))||[]}catch{return[]}})();
  const picks=idx.filter(r=>r.kind==='Раздел'||r.kind==='Программа').slice(0,10);
  items=picks;sel=0;
  list.innerHTML='<div class="pl-group">Быстрый переход</div>'+picks.map((r,i)=>row(r,i)).join('')
   +'<div class="pl-group">Попробуйте</div><div class="pl-sugs">'+SUG.map(s=>'<button class="pl-sug" type="button" data-s="'+esc(s)+'">'+esc(s)+'</button>').join('')+'</div>'
   +(recent.length?'<div class="pl-group">Недавнее</div>'+recent.slice(0,4).map(r=>'<button class="pl-item" type="button" data-url="'+esc(r.url)+'"><span class="pl-kind">↺</span><span class="pl-tx"><span class="pl-t">'+esc(r.title)+'</span></span><span class="pl-go">→</span></button>').join(''):'');
  count.textContent=idx.length+' записей в индексе';
  return;
 }
 const terms=raw.split(/\s+/).filter(Boolean);
 const hits=idx.map(r=>({r,s:score(r,terms)})).filter(x=>x.s>0).sort((a,b)=>b.s-a.s).slice(0,24);
 items=hits.map(x=>x.r);sel=0;
 if(!items.length){list.innerHTML='<div class="pl-empty">Ничего не найдено. Попробуйте: «мыловка», «пр. 9», «соль», «бирюза», «валидатор».</div>';count.textContent='0';return;}
 let html='',last='';
 items.forEach((r,i)=>{
  if(r.kind!==last){html+='<div class="pl-group">'+esc(r.kind)+'</div>';last=r.kind;}
  html+=row(r,i);
 });
 list.innerHTML=html;count.textContent=items.length+' совпадений';
}
function row(r,i){
 return '<button class="pl-item'+(i===sel?' on':'')+'" type="button" role="option" aria-selected="'+(i===sel)+'" data-i="'+i+'" data-url="'+esc(r.url)+'">'
 +'<span class="pl-kind '+(KIND[r.kind]||'')+'">'+esc(r.kind)+'</span>'
 +'<span class="pl-tx"><span class="pl-t">'+esc(r.title)+'</span><span class="pl-s">'+esc(r.sub)+'</span></span>'
 +'<span class="pl-go">→</span></button>';
}
function move(d){
 if(!items.length)return;
 sel=(sel+d+items.length)%items.length;
 [...list.querySelectorAll('.pl-item[data-i]')].forEach(b=>{
  const on=+b.dataset.i===sel;b.classList.toggle('on',on);b.setAttribute('aria-selected',String(on));
  if(on)b.scrollIntoView({block:'nearest'});
 });
}
function go(url){
 if(!url)return;
 const r=items.find(x=>x.url===url)||{url,title:url};
 try{const rec=JSON.parse(localStorage.getItem('chroma.recent'))||[];
  const next=[{url:r.url,title:r.title}].concat(rec.filter(x=>x.url!==r.url)).slice(0,6);
  localStorage.setItem('chroma.recent',JSON.stringify(next));}catch{}
 dlg.close();location.href=url;
}
async function open(){
 if(!dlg.open){dlg.showModal();q.value='';render();q.focus();}
 await load();render();q.focus();
}
dlg.querySelector('#plclose').addEventListener('click',()=>dlg.close());
dlg.addEventListener('click',e=>{if(e.target===dlg)dlg.close();});
q.addEventListener('input',render);
dlg.addEventListener('keydown',e=>{
 if(e.key==='ArrowDown'){e.preventDefault();move(1);}
 else if(e.key==='ArrowUp'){e.preventDefault();move(-1);}
 else if(e.key==='Enter'){e.preventDefault();if(items[sel])go(items[sel].url);}
});
list.addEventListener('click',e=>{
 const s=e.target.closest('.pl-sug');if(s){q.value=s.dataset.s;render();q.focus();return;}
 const b=e.target.closest('.pl-item');if(b)go(b.dataset.url);
});
document.addEventListener('keydown',e=>{
 if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='k'){e.preventDefault();open();}
 if(e.key==='/'&&!/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName)&&!dlg.open){e.preventDefault();open();}
});
document.addEventListener('click',e=>{if(e.target.closest('.cmdk')){e.preventDefault();open();}});
EOF

cat > public/assets/hero.js <<'EOF'
const $=s=>document.querySelector(s);
const root=$('#console');
if(root){
const TONE={light:{n:'Светлый ≤1 %',dye:0.6,salt:15,soda:8,caustic:0,fix:20,dose:15,mig:12},
 medium:{n:'Средний 1–3 %',dye:2,salt:40,soda:12,caustic:1.5,fix:40,dose:24,mig:14},
 dark:{n:'Тёмный 3–6 %',dye:4.5,salt:70,soda:18,caustic:2.5,fix:60,dose:35,mig:16},
 black:{n:'Чёрный >6 %',dye:8,salt:90,soda:22,caustic:3.5,fix:70,dose:45,mig:24}};
const LIM={load:[60,400],vol:[800,3200],grad:[0.5,4],fix:[10,90],pump:[40,100],rev:[2,8],dye:[0.1,10],ftemp:[40,98]};
const DEF={tone:'medium',load:200,vol:1600,grad:2,fix:40,pump:75,rev:4,dye:2,ftemp:60,grid:true,flow:true};
let st=Object.assign({},DEF);
try{const s=JSON.parse(localStorage.getItem('chroma.hero'));if(s&&typeof s==='object')st=Object.assign(st,s);}catch{}
function clamp(){
 if(!TONE[st.tone])st.tone='medium';
 for(const k in LIM){const v=Number(st[k]);st[k]=Number.isFinite(v)?Math.min(LIM[k][1],Math.max(LIM[k][0],v)):DEF[k];}
 st.grid=!!st.grid;st.flow=!!st.flow;
}
clamp();
function model(){
 const t=TONE[st.tone],segs=[];let temp=20,x=0;
 const push=(name,to,hold,color,kind)=>{
  const g=st.grad>0?st.grad:2,ramp=Math.abs(to-temp)/g;
  segs.push({name,x0:x,x1:x+ramp,t0:temp,t1:to,color,kind:'ramp'});x+=ramp;
  segs.push({name,x0:x,x1:x+hold,t0:to,t1:to,color,kind});x+=hold;temp=to;};
 push('Смачивание',70,14,'#e8a020','hold');
 push('Кислотная подготовка',60,12,'#e8a020','hold');
 push('Соль',60,14,'#1f6fb2','hold');
 push('Дозирование красителя',st.ftemp,t.dose,'#c22f4c','dose');
 push('Миграция',st.ftemp,t.mig,'#c22f4c','hold');
 push('Щёлочь',st.ftemp,Math.max(15,Math.round(t.dose*0.6)),'#7fb069','dose');
 push('Фиксация',st.ftemp,st.fix,'#7fb069','hold');
 push('Промывка',40,12,'#0e9aa7','rinse');
 push('Нейтрализация',50,12,'#0e9aa7','hold');
 push('Мыловка',98,st.tone==='black'?40:18,'#b0348c','soap');
 push('Горячая промывка',85,10,'#0e9aa7','rinse');
 push('Финальная промывка',40,12,'#0e9aa7','rinse');
 return{segs,total:x,tone:t};
}
function draw(m){
 const W=880,H=340,L=52,R=18,T=26,B=46,M=110,total=m.total;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-B);
 let g='';
 if(st.grid){
  for(let y=0;y<=100;y+=20)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff12"/><text x="'+(L-8)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">'+y+'</text>';
  for(let t=0;t<=total;t+=60)g+='<line x1="'+sx(t)+'" y1="'+T+'" x2="'+sx(t)+'" y2="'+(H-B)+'" stroke="#ffffff0d"/><text x="'+sx(t)+'" y="'+(H-22)+'" font-size="10" fill="#8f97c9" text-anchor="middle" font-family="monospace">'+t+'</text>';
 }
 let area='M'+sx(0)+' '+sy(20),line='',marks='',flow='';
 m.segs.forEach(s=>{
  area+=' L'+sx(s.x1)+' '+sy(s.t1);
  line+='<line x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="'+s.color+'" stroke-width="'+(s.kind==='ramp'?2.4:3.4)+'" stroke-linecap="round"/>';
  if(s.kind!=='ramp'){
   flow+='<line class="cx-flow" x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="#ffffff88" stroke-width="1.6"/>';
   if(s.x1-s.x0>total*0.045){const cx=sx((s.x0+s.x1)/2);
    marks+='<text x="'+cx+'" y="'+(sy(s.t0)-9)+'" font-size="10.5" fill="#eef0ff" text-anchor="middle" font-family="monospace">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text><circle cx="'+cx+'" cy="'+sy(s.t0)+'" r="3" fill="'+s.color+'"/>';}
  }});
 area+=' L'+sx(total)+' '+sy(0)+' L'+sx(0)+' '+sy(0)+' Z';
 return '<svg class="cx-svg" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="Температурный профиль крашения, '+Math.round(total)+' минут">'
 +'<defs><linearGradient id="cxg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0e9aa744"/><stop offset="1" stop-color="#0e9aa700"/></linearGradient></defs>'
 +'<path d="'+area+'" fill="url(#cxg)"/>'+g+line+flow+marks
 +'<text x="'+L+'" y="16" font-size="10" fill="#8f97c9" font-family="monospace">°C</text>'
 +'<text x="'+(W-R)+'" y="'+(H-6)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">минуты от начала · всего '+Math.round(total)+' мин</text></svg>';
}
function facts(m){
 const lr=st.vol/st.load,dyeKg=st.dye/100*st.load;
 const h=Math.floor(m.total/60),mn=Math.round(m.total%60);
 return[['Длительность',h+' ч '+String(mn).padStart(2,'0'),''],
  ['Модуль ванны','1 : '+lr.toFixed(1),''],
  ['Краситель',dyeKg.toFixed(2)+' кг',''],
  ['Соль NaCl',(m.tone.salt*st.vol/1000).toFixed(0)+' кг',''],
  ['Вода',(st.vol/1000*7).toFixed(1)+' м³','оценка'],
  ['Пар',Math.round(st.load*1.35+st.vol*0.06)+' кг','оценка'],
  ['Себестоимость',Math.round(dyeKg*96+st.load*5.4+(st.tone==='black'?st.load*1.8:0))+' BYN','оценка'],
  ['Дозирование',m.tone.dose+' мин','по тону']];
}
function notes(m){
 const out=[],lr=st.vol/st.load;
 const add=(c,t)=>out.push('<span class="cx-note '+c+'">'+t+'</span>');
 if(st.fix<m.tone.fix)add('bad','Фиксация '+st.fix+' мин < нормы '+m.tone.fix+' мин');else add('ok','Фиксация по тону');
 if(st.grad>3)add('warn','Градиент '+st.grad+' °C/мин выше 3');else add('ok','Градиент в норме');
 if(st.pump>85)add('warn','Насос '+st.pump+' % — деформация бобин');
 else if(st.pump<60)add('warn','Насос '+st.pump+' % — риск полос');
 else add('ok','Циркуляция '+st.pump+' % · реверс '+st.rev+'/'+(10-st.rev));
 if(lr>10)add('warn','Модуль 1:'+lr.toFixed(1)+' — перерасход');else add('ok','Модуль 1:'+lr.toFixed(1));
 if(st.tone==='black'&&st.ftemp<60)add('bad','Для >6 % не ниже 60 °C');
 return out.join('');
}
const LEGEND=[['#e8a020','подготовка'],['#1f6fb2','электролит'],['#c22f4c','крашение'],['#7fb069','фиксация'],['#0e9aa7','промывки'],['#b0348c','мыловка']];
function paint(){
 const m=model(),stage=$('#cxstage');
 stage.innerHTML=draw(m)
 +'<div class="cx-out">'+facts(m).map(c=>'<div class="cx-cell"><span>'+c[0]+'</span><b>'+c[1]+'</b>'+(c[2]?'<i>'+c[2]+'</i>':'')+'</div>').join('')+'</div>'
 +'<div class="cx-notes">'+notes(m)+'</div>'
 +'<div class="cx-legend">'+LEGEND.map(l=>'<span><i data-bg="'+l[0]+'"></i>'+l[1]+'</span>').join('')+'</div>';
 stage.querySelectorAll('[data-bg]').forEach(e=>{e.style.background=e.dataset.bg;});
 root.classList.toggle('cx-noflow',!st.flow);
 const set=(id,v)=>{const o=$('#o-'+id);if(o)o.textContent=v;};
 set('tone',TONE[st.tone].n);
 set('load',st.load+' кг');set('vol',st.vol+' л');set('grad',Number(st.grad).toFixed(1)+' °C/мин');
 set('fix',st.fix+' мин');set('pump',st.pump+' %');set('rev',st.rev+' / '+(10-st.rev)+' мин');
 set('dye',Number(st.dye).toFixed(1)+' %');set('ftemp',st.ftemp+' °C');
 try{localStorage.setItem('chroma.hero',JSON.stringify(st));}catch{}
}
function sync(){
 for(const k in LIM){const i=$('#c-'+k);if(i)i.value=st[k];}
 const t=$('#c-tone');if(t)t.value=st.tone;
 const g=$('#c-grid'),f=$('#c-flow');if(g)g.checked=st.grid;if(f)f.checked=st.flow;
}
let raf=0;
function schedule(){if(raf)return;raf=requestAnimationFrame(()=>{raf=0;paint();});}
root.addEventListener('input',e=>{
 const c=e.target.closest('[data-c]');if(!c)return;const k=c.dataset.c;
 if(c.type==='checkbox')st[k]=c.checked;
 else if(k==='tone'){st.tone=c.value;const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;sync();}
 else st[k]=parseFloat(c.value)||0;
 clamp();schedule();
});
root.addEventListener('change',e=>{const c=e.target.closest('[data-c]');if(c&&c.dataset.c==='tone')schedule();});
root.addEventListener('click',e=>{
 const b=e.target.closest('[data-a]');if(!b)return;
 const a=b.dataset.a;
 if(a==='reset')st=Object.assign({},DEF);
 if(a==='preset'){const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;st.ftemp=60;st.grad=2;st.pump=75;st.rev=4;}
 if(a==='random'){
  const keys=Object.keys(TONE);st.tone=keys[Math.floor(Math.random()*keys.length)];
  st.load=Math.round(120+Math.random()*240);st.vol=Math.round(900+Math.random()*1900);
  st.grad=Math.round((0.5+Math.random()*3.5)*2)/2;st.fix=Math.round(15+Math.random()*70);
  st.pump=Math.round(50+Math.random()*45);st.rev=Math.round(2+Math.random()*6);
  st.dye=Math.round((0.2+Math.random()*9)*10)/10;st.ftemp=Math.round(50+Math.random()*40);}
 if(a==='svg'){
  const node=root.querySelector('svg');if(!node)return;
  const src=new XMLSerializer().serializeToString(node);
  const blob=new Blob(['<?xml version="1.0" encoding="UTF-8"?>\n'+src],{type:'image/svg+xml'});
  const link=document.createElement('a');link.href=URL.createObjectURL(blob);link.download='profil-krasheniya.svg';
  document.body.appendChild(link);link.click();setTimeout(()=>{URL.revokeObjectURL(link.href);link.remove();},400);return;}
 clamp();sync();schedule();
});
sync();paint();
}
EOF

cat >> public/assets/app.css <<'EOF'
/* Оптическая типографика и передовые возможности платформы */
:root{font-optical-sizing:auto}
h1,h2,h3,.brand-tx b,.tile-title,.metric b,.cx-cell b{font-optical-sizing:auto;font-synthesis-weight:none}
.prog-sec{content-visibility:visible;contain-intrinsic-size:auto}
.machine{content-visibility:auto;contain-intrinsic-size:auto 420px}
.pl-sugs{display:flex;flex-wrap:wrap;gap:6px;padding:4px 10px 10px}
.pl-sug{border:1px solid var(--line);background:#ffffff0d;color:var(--dim);border-radius:999px;padding:6px 12px;font:inherit;font-size:12px;cursor:pointer}
.pl-sug:hover{color:#fff;border-color:var(--amber);background:#e8a0201a}
header .cmdk{margin-left:auto}
header nav{margin-left:0}
@supports (animation-timeline:scroll()){
 @media(prefers-reduced-motion:no-preference){
  header::after{animation:hdrHue linear both;animation-timeline:scroll(root block);animation-range:0% 100%}
  @keyframes hdrHue{from{filter:hue-rotate(0deg);opacity:.5}to{filter:hue-rotate(48deg);opacity:1}}
 }
}
@supports selector(:has(*)){
 .tile:has(:focus-visible){border-color:var(--tc,var(--turq))}
}
@starting-style{
 #agent.open .panel{opacity:0;transform:translateY(14px)}
}
#agent .panel{transition:opacity .26s var(--ease),transform .26s var(--ease)}
@media(prefers-reduced-motion:reduce){#agent .panel{transition:none}}
@media(max-width:860px){header .cmdk{order:2;margin-left:auto}header nav{order:3;width:100%}}
EOF

cat > tools/postbuild.mjs <<'EOF'
import fs from 'node:fs/promises';
const SITE='https://chromateka-polesia.vercel.app';
await fs.writeFile('public/robots.txt','User-agent: *\nAllow: /\nDisallow: /admin\nDisallow: /studio\nDisallow: /api/\nSitemap: '+SITE+'/sitemap.xml\n','utf8');
let preload='';
try{preload=(await fs.readFile('public/assets/fonts.preload.txt','utf8')).trim();}catch{}
const SPEC='<script type="speculationrules">{"prerender":[{"urls":["/programs","/machines","/recipes"]}],"prefetch":[{"where":{"href_matches":"/*"},"eagerness":"moderate"}]}</script>';
const CMD='<button class="cmdk" type="button" aria-label="Поиск по сайту (Ctrl+K)"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M16.5 16.5 21 21"/></svg><span class="cmdk-t">Поиск</span><kbd>Ctrl K</kbd></button>';
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 let s=await fs.readFile('public/'+f,'utf8');
 s=s.replace(/<th(?![^>]*scope)/g,'<th scope="col"');
 if(!s.includes('name="color-scheme"'))s=s.replace('<meta name="theme-color"','<meta name="color-scheme" content="dark"><meta name="theme-color"');
 if(!s.includes('rel="apple-touch-icon"'))s=s.replace('<link rel="icon"','<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon"');
 if(!s.includes('/assets/fonts.css'))s=s.replace('<link rel="stylesheet" href="/assets/app.css">','<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">');
 if(preload&&!s.includes('rel="preload" as="font"'))s=s.replace('<link rel="stylesheet" href="/assets/fonts.css">','<link rel="preload" as="font" type="font/woff2" href="/assets/fonts/'+preload+'" crossorigin><link rel="stylesheet" href="/assets/fonts.css">');
 if(!s.includes('/assets/palette.css'))s=s.replace('</head>','<link rel="stylesheet" href="/assets/palette.css"></head>');
 if(!s.includes('/assets/palette.js'))s=s.replace('</body>','<script src="/assets/palette.js"></script></body>');
 if(!s.includes('class="cmdk"'))s=s.replace(/<nav(\s|>)/,CMD+'<nav$1');
 if(!s.includes('speculationrules')&&!/studio|admin/.test(f))s=s.replace('</head>',SPEC+'</head>');
 if(!s.includes('name="view-transition"'))s=s.replace('<meta name="theme-color"','<meta name="view-transition" content="same-origin"><meta name="theme-color"');
 await fs.writeFile('public/'+f,s,'utf8');
}
let sm=await fs.readFile('public/sitemap.xml','utf8');
if(!sm.includes('/program9'))sm=sm.replace('</urlset>','<url><loc>'+SITE+'/program9</loc><changefreq>weekly</changefreq><priority>0.9</priority></url>\n</urlset>');
await fs.writeFile('public/sitemap.xml',sm,'utf8');
console.log('postbuild: шрифты, палитра поиска, speculation rules, view-transition, robots, sitemap');
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/programs.js';
let s=fs.readFileSync(f,'utf8');
if(!s.includes('URLSearchParams')){
 s+='\nconst qs=new URLSearchParams(location.search);\nconst step=qs.get("s");\nif(step&&search){search.value=step;filter();}\nif(location.hash){const t=document.querySelector(location.hash);if(t)setTimeout(()=>t.scrollIntoView({behavior:"smooth",block:"start"}),120);}\n';
 fs.writeFileSync(f,s);console.log('OK   programs.js: переход к шагу из поиска (?s=014#p9)');
}
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.build='node tools/fonts.mjs && node build.mjs && node tools/build-home.mjs && node tools/build-programs.mjs && node tools/build9.mjs && node tools/build-search.mjs && node tools/postbuild.mjs';
j.scripts.search='node tools/build-search.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   build: шрифты → страницы → индекс поиска → постобработка');
NODEEOF

node tools/fonts.mjs
node tools/check.mjs
node build.mjs
node tools/build-home.mjs
node tools/build-programs.mjs
node tools/build9.mjs
node tools/build-search.mjs
node tools/postbuild.mjs
node tools/verify.mjs

pkill -f dev-server.mjs 2>/dev/null || true
sleep 1
node dev-server.mjs &
SRV=$!
sleep 2

node - <<'NODEEOF'
const base='http://localhost:8080';let bad=0;
const ok=(c,m)=>{if(!c)bad++;console.log((c?'OK   ':'FAIL ')+m);};
const idx=await(await fetch(base+'/assets/search-index.json')).json();
ok(Array.isArray(idx)&&idx.length>200,'индекс поиска: '+idx.length+' записей');
const kinds=[...new Set(idx.map(r=>r.kind))];
ok(kinds.length>=9,'типов записей: '+kinds.length+' → '+kinds.join(', '));
ok(idx.filter(r=>r.kind==='Шаг').length===182,'шагов в индексе: '+idx.filter(r=>r.kind==='Шаг').length);
ok(idx.some(r=>r.url.includes('?s=014#p9')),'глубокая ссылка на шаг 014 пр.9');
const home=await(await fetch(base+'/')).text();
ok(home.includes('class="cmdk"'),'кнопка поиска в шапке');
ok(home.includes('/assets/palette.js'),'palette.js подключён');
ok(home.includes('/assets/palette.css'),'palette.css подключён');
ok(home.includes('ОАО «ПОЛЕСЬЕ»'),'фирменная шапка сохранена');
ok(home.includes('polesie-emblem.svg'),'фавикон-эмблема на главной сохранён');
ok(home.includes('id="console"'),'пульт крашения на месте');
const fc=await(await fetch(base+'/assets/fonts.css')).text();
const faces=(fc.match(/@font-face/g)||[]).length;
ok(faces>0,'@font-face правил: '+faces);
ok(fc.includes('unicode-range'),'субсеты cyrillic/latin');
for(const f of ['oswald-cyrillic.woff2','manrope-cyrillic.woff2','jetbrains-mono-cyrillic.woff2']){
 const r=await fetch(base+'/assets/fonts/'+f);
 console.log('     '+f+' → '+r.status+(r.ok?' '+Math.round((await r.arrayBuffer()).byteLength/1024)+' КБ':''));}
const pal=await(await fetch(base+'/assets/palette.js')).text();
ok(pal.includes('showModal')&&pal.includes('ArrowDown')&&pal.includes('Ctrl')===false||pal.includes("e.key.toLowerCase()==='k''),'палитра: dialog + клавиатура + Ctrl+K');
const hero=await(await fetch(base+'/assets/hero.js')).text();
ok(hero.includes('function facts(m)')&&hero.includes("set('tone'"),'пульт: один расчёт на кадр + вывод тона');
ok(hero.includes('requestAnimationFrame'),'пульт: перерисовка через rAF');
const css=await(await fetch(base+'/assets/app.css')).text();
ok(css.includes('.prog-sec{content-visibility:visible'),'якоря программ не смещаются');
ok(css.includes('animation-timeline:scroll('),'scroll-driven акцент шапки');
ok(css.includes('@starting-style'),'современные входные анимации');
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await fetch(base+p);const t=await r.text();
 ok(r.status===200&&!/ style="/.test(t),p+' '+r.status+' без inline-стилей');
 ok(t.includes('class="cmdk"'),p+' — поиск доступен');
}
const ED=await import('./public/assets/editor.js');
const PD=await import('./public/assets/pdata.js');
const VA=await import('./public/assets/validate.js');
for(const p of PD.PROGRAMS){const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+f.length+' замечаний ('+f.filter(x=>x.sev==='error').length+' критичных)');
 if(p.id==='p9'&&f.length)bad++;}
const ctx={ui:{q:''},sel:new Set(),cfg:VA.DEFAULTS,store:PD.PROGRAMS,catKind:'dyes',catSort:'name',noteTag:'',cmpIdx:1,
 calc:{tone:'medium',load:200,vol:1600,dye:2,salt:40,soda:12,caustic:1.5,soap:2,t1:20,t2:60,g:2,price:96},
 prog:()=>PD.PROGRAMS[4],findings:()=>VA.validate(PD.PROGRAMS[4],VA.DEFAULTS),selector:()=>'<select></select>'};
for(const [n,f] of [['Редактор',()=>ED.renderEditor(ctx)],['Графики',()=>ED.renderGraphs(ctx)],['Калькулятор',()=>ED.renderCalc(ctx)+ED.calcOut(ctx.calc)]]){
 try{const o=f();ok(o.length>400,n+' рендерится ('+o.length+' симв.)');}catch(e){bad++;console.log('FAIL '+n+': '+e.message);}}
console.log(bad?'\nОШИБОК: '+bad:'\nГОТОВО: типографика, поиск Ctrl+K, пульт, передовые веб-технологии');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ОБНОВЛЕНО: субсет-шрифты, палитра поиска Ctrl+K, исправления пульта и якорей ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Поиск: Ctrl+K или / ; переход к шагу: /programs?s=014#p9"
