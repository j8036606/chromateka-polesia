set -e
cd ~/chromateka-polesia
mkdir -p public/assets/fonts tools

cat > tools/fonts.mjs <<'EOF'
import fs from 'node:fs/promises';
const DIR='public/assets/fonts';
const SRC=[
 ['oswald.ttf','Chroma Display','200 700','https://raw.githubusercontent.com/google/fonts/main/ofl/oswald/Oswald%5Bwght%5D.ttf'],
 ['manrope.ttf','Chroma Text','200 800','https://raw.githubusercontent.com/google/fonts/main/ofl/manrope/Manrope%5Bwght%5D.ttf'],
 ['jetbrains.ttf','Chroma Mono','100 800','https://raw.githubusercontent.com/google/fonts/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf']
];
await fs.mkdir(DIR,{recursive:true});
const faces=[];let got=0;
for(const [file,fam,weight,url] of SRC){
 const path=DIR+'/'+file;
 let size=0;
 try{size=(await fs.stat(path)).size;}catch{}
 if(size<20000){
  try{
   const r=await fetch(url,{signal:AbortSignal.timeout(25000),redirect:'follow'});
   if(r.ok){const b=Buffer.from(await r.arrayBuffer());if(b.length>20000){await fs.writeFile(path,b);size=b.length;}}
  }catch{}
 }
 if(size>20000){got++;faces.push("@font-face{font-family:'"+fam+"';src:url('/assets/fonts/"+file+"') format('truetype-variations');font-weight:"+weight+";font-style:normal;font-display:swap;}");
  console.log('OK   шрифт '+fam+' · '+Math.round(size/1024)+' КБ');}
 else console.log('• шрифт '+fam+' недоступен — работает системный запасной стек');
}
await fs.writeFile('public/assets/fonts.css',
 '/* Хроматека Полесья — собственная типографика (self-hosted, CSP font-src \'self\') */\n'+faces.join('\n')+'\n','utf8');
console.log('fonts.css: '+got+' из '+SRC.length+' семейств загружены');
EOF

cat > public/assets/hero.css <<'EOF'
.console{position:relative;margin:var(--s6) 0 var(--s7);border:1px solid var(--line);border-radius:20px;overflow:hidden;
 background:linear-gradient(158deg,#171f52 0%,#101636 60%,#0c1130 100%);box-shadow:var(--e3)}
.console::before{content:"";position:absolute;inset:0;pointer-events:none;
 background:radial-gradient(680px 320px at 12% -12%,#0e9aa733,transparent 62%),radial-gradient(560px 300px at 92% 108%,#c22f4c2e,transparent 60%)}
.console-head{position:relative;display:flex;flex-wrap:wrap;gap:12px;align-items:flex-end;justify-content:space-between;
 padding:18px 20px;border-bottom:1px solid var(--line);background:#0d1233aa;backdrop-filter:blur(6px)}
.console-head h2{margin:0;border:0;padding:0;color:#fff;font-size:22px}
.console-head h2::after{display:none}
.console-head .kicker{margin-bottom:4px}
.console-body{position:relative;display:grid;gap:0;grid-template-columns:minmax(280px,340px) 1fr}
.cx-panel{border-right:1px solid var(--line);padding:16px 18px 20px;background:#0b1030aa;max-height:none;overflow-y:auto}
.cx-panel::-webkit-scrollbar{width:9px}
.cx-panel::-webkit-scrollbar-track{background:#0a0e28}
.cx-panel::-webkit-scrollbar-thumb{background:linear-gradient(180deg,var(--turq),var(--indigo));border-radius:8px;border:2px solid #0a0e28}
.cx-panel::-webkit-scrollbar-thumb:hover{background:linear-gradient(180deg,var(--amber),var(--madder))}
.cx-group{margin-bottom:14px}
.cx-group>span{display:block;font-family:var(--font-mono);font-size:10px;letter-spacing:.18em;text-transform:uppercase;color:var(--faint);font-weight:700;margin-bottom:8px}
.cx-row{display:grid;grid-template-columns:1fr auto;gap:4px 10px;align-items:center;margin-bottom:11px}
.cx-row label{grid-column:1/2;margin:0;font-size:12.5px;color:var(--dim);font-weight:600}
.cx-row output{grid-column:2/3;font-family:var(--font-mono);font-size:12.5px;color:var(--amber);font-weight:700;font-variant-numeric:tabular-nums;min-width:64px;text-align:right}
.cx-row input[type=range]{grid-column:1/3;width:100%;accent-color:var(--turq);height:22px}
.cx-row select{grid-column:1/3}
.cx-sw{display:flex;align-items:center;gap:8px;font-size:12.5px;color:var(--dim);margin:8px 0;cursor:pointer}
.cx-sw input{width:16px;height:16px;accent-color:var(--turq)}
.cx-actions{display:flex;flex-wrap:wrap;gap:7px;margin-top:14px;padding-top:14px;border-top:1px solid var(--line-soft)}
.cx-stage{padding:18px 20px 20px;min-width:0}
.cx-svg{width:100%;height:auto;display:block;border-radius:14px;background:linear-gradient(170deg,#0e1436,#0a0e28);border:1px solid var(--line-soft)}
.cx-flow{stroke-dasharray:10 14;animation:cxflow 2.4s linear infinite}
@keyframes cxflow{to{stroke-dashoffset:-48}}
.cx-noflow .cx-flow{animation:none;stroke-dasharray:none}
.cx-out{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(126px,1fr));margin-top:14px}
.cx-cell{border:1px solid var(--line);border-radius:12px;padding:11px 12px;background:linear-gradient(155deg,#1a2158,#141a45)}
.cx-cell span{display:block;font-family:var(--font-mono);font-size:9.5px;letter-spacing:.15em;text-transform:uppercase;color:var(--faint);font-weight:700}
.cx-cell b{display:block;font-family:var(--font-display);font-size:23px;color:#fff;font-variant-numeric:tabular-nums;line-height:1.15;margin-top:3px}
.cx-cell i{font-style:normal;font-size:11px;color:var(--dim)}
.cx-notes{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px}
.cx-note{display:inline-flex;align-items:center;gap:7px;border-radius:999px;padding:6px 13px;font-size:12.5px;font-weight:600;border:1px solid}
.cx-note.ok{color:#8fe0ac;border-color:#2e9e5b66;background:#2e9e5b1f}
.cx-note.warn{color:#f5cd82;border-color:#e8a02066;background:#e8a0201f}
.cx-note.bad{color:#ffa8b4;border-color:#d33a5266;background:#d33a521f}
.cx-legend{display:flex;flex-wrap:wrap;gap:10px;margin-top:12px;font-size:11.5px;color:var(--dim)}
.cx-legend i{display:inline-block;width:11px;height:11px;border-radius:3px;margin-right:5px;vertical-align:-1px}
@media(max-width:960px){
 .console-body{grid-template-columns:1fr}
 .cx-panel{border-right:0;border-bottom:1px solid var(--line);max-height:none}
 .cx-stage{padding:16px 14px 18px}
 .console-head{padding:16px 14px}
}
@media(prefers-reduced-motion:reduce){.cx-flow{animation:none}}
@media print{.console{break-inside:avoid}.cx-panel{display:none}.cx-svg{background:#fff;border:1px solid #000}}
EOF

cat > public/assets/hero.js <<'EOF'
const $=s=>document.querySelector(s);
const root=$('#console');if(!root)throw new Error('no console');
const TONE={light:{n:'Светлый ≤1 %',dye:0.6,salt:15,soda:8,caustic:0,fix:20,dose:15,mig:12},
 medium:{n:'Средний 1–3 %',dye:2,salt:40,soda:12,caustic:1.5,fix:40,dose:24,mig:14},
 dark:{n:'Тёмный 3–6 %',dye:4.5,salt:70,soda:18,caustic:2.5,fix:60,dose:35,mig:16},
 black:{n:'Чёрный >6 %',dye:8,salt:90,soda:22,caustic:3.5,fix:70,dose:45,mig:24}};
const DEF={tone:'medium',load:200,vol:1600,grad:2,fix:40,pump:75,rev:4,dye:2,ftemp:60,grid:true,flow:true};
let st=Object.assign({},DEF);
try{const s=JSON.parse(localStorage.getItem('chroma.hero'));if(s&&typeof s==='object')st=Object.assign(st,s);}catch{}
const PH=[['Смачивание',70,'#e8a020'],['Кислотная подготовка',60,'#e8a020'],['Соль',60,'#1f6fb2'],
 ['Дозирование красителя',null,'#c22f4c'],['Миграция',null,'#c22f4c'],['Щёлочь',null,'#7fb069'],
 ['Фиксация',null,'#7fb069'],['Промывка',40,'#0e9aa7'],['Нейтрализация',50,'#0e9aa7'],
 ['Мыловка',98,'#b0348c'],['Горячая промывка',85,'#0e9aa7'],['Финальная промывка',40,'#0e9aa7']];
function model(){
 const t=TONE[st.tone],segs=[];let temp=20,x=0;
 const push=(name,to,hold,color,kind)=>{
  const g=st.grad>0?st.grad:2,ramp=Math.abs(to-temp)/g;
  segs.push({name,x0:x,x1:x+ramp,t0:temp,t1:to,color,kind:'ramp'});x+=ramp;
  segs.push({name,x0:x,x1:x+hold,t0:to,t1:to,color,kind});x+=hold;temp=to;};
 push('Смачивание',70,14,'#e8a020','hold');
 push('Кислотная подготовка',60,12,'#e8a020','hold');
 push('Соль',60,14,'#1f6fb2','hold');
 push('Дозирование красителя',st.ftemp,st.dose,'#c22f4c','dose');
 push('Миграция',st.ftemp,t.mig,'#c22f4c','hold');
 push('Щёлочь',st.ftemp,Math.max(15,Math.round(st.dose*0.6)),'#7fb069','dose');
 push('Фиксация',st.ftemp,st.fix,'#7fb069','hold');
 push('Промывка',40,12,'#0e9aa7','rinse');
 push('Нейтрализация',50,12,'#0e9aa7','hold');
 push('Мыловка',98,st.tone==='black'?40:18,'#b0348c','soap');
 push('Горячая промывка',85,10,'#0e9aa7','rinse');
 push('Финальная промывка',40,12,'#0e9aa7','rinse');
 return{segs,total:x};}
function svg(){
 const{segs,total}=model();
 const W=880,H=340,L=52,R=18,T=26,B=46,M=110;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-B);
 let g='';
 if(st.grid){
  for(let y=0;y<=100;y+=20)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff12"/><text x="'+(L-8)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">'+y+'</text>';
  for(let m=0;m<=total;m+=60)g+='<line x1="'+sx(m)+'" y1="'+T+'" x2="'+sx(m)+'" y2="'+(H-B)+'" stroke="#ffffff0d"/><text x="'+sx(m)+'" y="'+(H-22)+'" font-size="10" fill="#8f97c9" text-anchor="middle" font-family="monospace">'+m+'</text>';
 }
 let area='M'+sx(0)+' '+sy(20),line='',marks='';
 segs.forEach(s=>{
  area+=' L'+sx(s.x1)+' '+sy(s.t1);
  line+='<line x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="'+s.color+'" stroke-width="'+(s.kind==='ramp'?2.4:3.4)+'" stroke-linecap="round"/>';
  if(s.kind!=='ramp'&&s.x1-s.x0>total*0.045){
   const cx=sx((s.x0+s.x1)/2);
   marks+='<text x="'+cx+'" y="'+(sy(s.t0)-9)+'" font-size="10.5" fill="#eef0ff" text-anchor="middle" font-family="monospace">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text>';
   marks+='<circle cx="'+cx+'" cy="'+sy(s.t0)+'" r="3" fill="'+s.color+'"/>';
  }});
 area+=' L'+sx(total)+' '+sy(0)+' L'+sx(0)+' '+sy(0)+' Z';
 const flow=segs.filter(s=>s.kind!=='ramp').map(s=>'<line class="cx-flow" x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="#ffffff88" stroke-width="1.6"/>').join('');
 return '<svg class="cx-svg" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="Температурный профиль крашения, '+Math.round(total)+' минут">'
 +'<defs><linearGradient id="cxg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0e9aa744"/><stop offset="1" stop-color="#0e9aa700"/></linearGradient></defs>'
 +'<path d="'+area+'" fill="url(#cxg)"/>'+g+line+flow+marks
 +'<text x="'+L+'" y="16" font-size="10" fill="#8f97c9" font-family="monospace">°C</text>'
 +'<text x="'+(W-R)+'" y="'+(H-6)+'" font-size="10" fill="#8f97c9" text-anchor="end" font-family="monospace">минуты от начала · всего '+Math.round(total)+' мин</text></svg>';}
function metrics(){
 const{total}=model(),t=TONE[st.tone];
 const lr=st.vol/st.load,dyeKg=st.dye/100*st.load;
 const water=+(st.vol/1000*7).toFixed(1),steam=Math.round(st.load*1.35+st.vol*0.06);
 const cost=Math.round(dyeKg*96+st.load*5.4+(st.tone==='black'?st.load*1.8:0));
 const h=Math.floor(total/60),m=Math.round(total%60);
 return{time:h+' ч '+String(m).padStart(2,'0'),lr:'1 : '+lr.toFixed(1),dye:dyeKg.toFixed(2)+' кг',
  salt:(t.salt*st.vol/1000).toFixed(0)+' кг',water:water+' м³',steam:steam+' кг',cost:cost+' BYN',dose:t.dose+' мин'};}
function notes(){
 const t=TONE[st.tone],out=[];
 const add=(c,txt)=>out.push('<span class="cx-note '+c+'">'+txt+'</span>');
 if(st.fix<t.fix)add('bad','Фиксация '+st.fix+' мин < нормы '+t.fix+' мин для тона');else add('ok','Фиксация соответствует тону');
 if(st.grad>3)add('warn','Градиент '+st.grad+' °C/мин выше рекомендуемых 3');else add('ok','Градиент в норме');
 if(st.pump>85)add('warn','Насос '+st.pump+' % — риск деформации бобин');else if(st.pump<60)add('warn','Насос '+st.pump+' % — слабая циркуляция, риск полос');else add('ok','Циркуляция '+st.pump+' % · реверс '+st.rev+'/'+(10-st.rev));
 const lr=st.vol/st.load;
 if(lr>10)add('warn','Модуль 1:'+lr.toFixed(1)+' — перерасход воды и пара');else add('ok','Модуль ванны 1:'+lr.toFixed(1));
 if(st.tone==='black'&&st.ftemp<60)add('bad','Для >6 % температура фиксации не ниже 60 °C');
 if(Math.abs(st.dye-t.dye)>t.dye*0.6)add('warn','Доза красителя '+st.dye+' % отличается от типичной для тона');
 return out.join('');}
function paint(){
 const stage=$('#cxstage');
 stage.innerHTML=svg()
 +'<div class="cx-out">'+[['Длительность',metrics().time,''],['Модуль ванны',metrics().lr,''],['Краситель',metrics().dye,''],
  ['Соль NaCl',metrics().salt,''],['Вода',metrics().water,'оценка'],['Пар',metrics().steam,'оценка'],
  ['Себестоимость',metrics().cost,'оценка'],['Дозирование',metrics().dose,'по тону']]
  .map(c=>'<div class="cx-cell"><span>'+c[0]+'</span><b>'+c[1]+'</b>'+(c[2]?'<i>'+c[2]+'</i>':'')+'</div>').join('')+'</div>'
 +'<div class="cx-notes">'+notes()+'</div>'
 +'<div class="cx-legend">'+[['#e8a020','подготовка'],['#1f6fb2','электролит'],['#c22f4c','крашение'],['#7fb069','фиксация'],['#0e9aa7','промывки'],['#b0348c','мыловка']]
  .map(l=>'<span><i data-bg="'+l[0]+'"></i>'+l[1]+'</span>').join('')+'</div>';
 stage.querySelectorAll('[data-bg]').forEach(e=>{e.style.background=e.dataset.bg;});
 root.classList.toggle('cx-noflow',!st.flow);
 const set=(id,v)=>{const o=$('#o-'+id);if(o)o.textContent=v;};
 set('load',st.load+' кг');set('vol',st.vol+' л');set('grad',st.grad.toFixed(1)+' °C/мин');
 set('fix',st.fix+' мин');set('pump',st.pump+' %');set('rev',st.rev+' / '+(10-st.rev)+' мин');
 set('dye',st.dye.toFixed(1)+' %');set('ftemp',st.ftemp+' °C');
 try{localStorage.setItem('chroma.hero',JSON.stringify(st));}catch{}
}
function sync(){
 ['load','vol','grad','fix','pump','rev','dye','ftemp'].forEach(k=>{const i=$('#c-'+k);if(i)i.value=st[k];});
 const t=$('#c-tone');if(t)t.value=st.tone;
 const g=$('#c-grid'),f=$('#c-flow');if(g)g.checked=st.grid;if(f)f.checked=st.flow;
}
root.addEventListener('input',e=>{
 const c=e.target.closest('[data-c]');if(!c)return;const k=c.dataset.c;
 if(c.type==='checkbox')st[k]=c.checked;
 else if(k==='tone'){st.tone=c.value;const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;sync();}
 else st[k]=parseFloat(c.value)||0;
 paint();
});
root.addEventListener('change',e=>{const c=e.target.closest('[data-c]');if(c&&c.dataset.c==='tone'){paint();}});
root.addEventListener('click',e=>{
 const b=e.target.closest('[data-a]');if(!b)return;
 const a=b.dataset.a;
 if(a==='reset'){st=Object.assign({},DEF);sync();paint();}
 if(a==='preset'){const t=TONE[st.tone];st.dye=t.dye;st.fix=t.fix;st.ftemp=60;st.grad=2;st.pump=75;st.rev=4;sync();paint();}
 if(a==='random'){
  const keys=Object.keys(TONE);st.tone=keys[Math.floor(Math.random()*keys.length)];
  st.load=Math.round(120+Math.random()*240);st.vol=Math.round(900+Math.random()*1900);
  st.grad=Math.round((0.5+Math.random()*3.5)*2)/2;st.fix=Math.round(15+Math.random()*70);
  st.pump=Math.round(50+Math.random()*45);st.rev=Math.round(2+Math.random()*6);
  st.dye=Math.round((0.2+Math.random()*9)*10)/10;st.ftemp=Math.round(50+Math.random()*40);
  sync();paint();}
 if(a==='svg'){
  const node=root.querySelector('svg');if(!node)return;
  const src=new XMLSerializer().serializeToString(node);
  const blob=new Blob(['<?xml version="1.0" encoding="UTF-8"?>\n'+src],{type:'image/svg+xml'});
  const link=document.createElement('a');link.href=URL.createObjectURL(blob);link.download='profil-krasheniya.svg';
  document.body.appendChild(link);link.click();setTimeout(()=>{URL.revokeObjectURL(link.href);link.remove();},400);}
});
sync();paint();
EOF

cat > tools/build-home.mjs <<'EOF'
import fs from 'node:fs/promises';
import {SITE,NAV,RULES,ARTICLES,MACHINES} from '../src/content.mjs';
import {RULES as VRULES} from '../public/assets/validate.js';
const esc=s=>String(s??'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
const I={
 spool:'<path d="M8 20h8l-1.4-13h-5.2z"/><path d="M9.2 10h5.6M8.9 13h6.2M8.6 16h6.8"/><path d="M12 7c0-3 3-4 5-3"/>',
 drop:'<path d="M12 3.5c3.4 4 5.5 6.6 5.5 9.3A5.5 5.5 0 0 1 12 18.3a5.5 5.5 0 0 1-5.5-5.5C6.5 10.1 8.6 7.5 12 3.5z"/><path d="M9.4 13.2a2.7 2.7 0 0 0 2.6 2.4"/>',
 steps:'<path d="M4 6h4v4H4zM4 14h4v4H4z"/><path d="M11 7h9M11 10h6M11 15h9M11 18h6"/>',
 flask:'<path d="M10 3h4M11 3v6.2L6.4 17a2 2 0 0 0 1.7 3h7.8a2 2 0 0 0 1.7-3L13 9.2V3"/><path d="M8.2 14h7.6"/>',
 book:'<path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H19v15H6.5A2.5 2.5 0 0 0 4 20.5z"/><path d="M8 7h7M8 10.5h7"/>',
 calc:'<rect x="4.5" y="3" width="15" height="18" rx="2"/><path d="M8 7h8M8 12h2M14 12h2M8 16h2M14 16h2"/>',
 terms:'<path d="M5 4h14v16l-7-3.6L5 20z"/><path d="M9 8h6M9 11.5h4"/>',
 studio:'<path d="M4 7h10M18 7h2M4 12h4M12 12h8M4 17h9M17 17h3"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="15" cy="17" r="2"/>'
};
const svg=k=>'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+I[k]+'</svg>';
const METRICS=[['Аппараты',MACHINES.length,'Thies · Bellini · STALAM','m1'],['Программы',4,'пр. 6 · 10 · 12 · 9','m2'],
 ['Шагов',182,'суммарно в листах','m3'],['Статей',ARTICLES.length,'база знаний технолога','m4'],['Правил',VRULES.length,'валидатор программ','m5']];
const TILES=[
 ['/machines','Оборудование','Паспорт парка: Thies eco-bloc 1350 (T858), TRD (Setex 737 XL), Bellini Leonardo / OBEM, сушилка STALAM.','4 аппарата','spool','t1'],
 ['/recipes','Рецептуры','Дозы по тонам, фиксация, мыловка и обязательные правила ввода химикатов.','4 тона','drop','t2'],
 ['/programs','Программы','Полные пошаговые листы пр. 6, 10, 12 и 9 с поиском по шагам и профилями.','182 шага','steps','t3'],
 ['/lab','Лаборатория','Методики, ISO-контроль устойчивости, справочник химикатов, охрана труда.','ISO · pH · ΔE','flask','t4'],
 ['/articles','Статьи','Химия фиксации, дефекты и их устранение, расчёты, качество, вода, энергия.','7 материалов','book','t5'],
 ['/calc','Калькулятор','Навески красителя и химикатов, модуль ванны, пересчёт при смене загрузки.','г/л → кг','calc','t6'],
 ['/glossary','Словарь','Термины крашения и колористики: owf, выборка, фиксация, ΔE, метамерия.','18 терминов','terms','t7'],
 ['/studio','Студия технолога','Журнал партий, брак, склад, KPI right-first-time, редактор и валидатор программ.','рабочее место','studio','t8']
];
const RANGES=[['load','Загрузка пряжи',60,400,10,'кг'],['vol','Объём ванны',800,3200,50,'л'],
 ['grad','Градиент нагрева',0.5,4,0.5,'°C/мин'],['fix','Время фиксации',10,90,5,'мин'],
 ['pump','Мощность насоса',40,100,5,'%'],['rev','Реверс I→ / I←',2,8,1,'мин'],
 ['dye','Краситель',0.1,10,0.1,'% owf'],['ftemp','Температура фиксации',40,98,2,'°C']];
const console_='<section class="console" id="console" aria-label="Пульт крашения">'
 +'<div class="console-head"><div><span class="kicker">Интерактивный пульт · Т858</span><h2>Соберите профиль крашения</h2></div>'
 +'<p class="muted">Меняйте параметры — профиль, время, расход воды и пара и подсказки пересчитываются мгновенно.</p></div>'
 +'<div class="console-body"><div class="cx-panel" role="group" aria-label="Параметры крашения">'
 +'<div class="cx-group"><span>Рецепт</span>'
 +'<div class="cx-row"><label for="c-tone">Тон</label><output id="o-tone"></output>'
 +'<select id="c-tone" data-c="tone"><option value="light">Светлый ≤1 %</option><option value="medium">Средний 1–3 %</option><option value="dark">Тёмный 3–6 %</option><option value="black">Чёрный &gt;6 %</option></select></div>'
 +RANGES.map(r=>'<div class="cx-row"><label for="c-'+r[0]+'">'+esc(r[1])+'</label><output id="o-'+r[0]+'"></output>'
  +'<input id="c-'+r[0]+'" data-c="'+r[0]+'" type="range" min="'+r[2]+'" max="'+r[3]+'" step="'+r[4]+'"></div>').join('')
 +'</div>'
 +'<div class="cx-group"><span>Отображение</span>'
 +'<label class="cx-sw"><input type="checkbox" data-c="grid" id="c-grid">сетка и шкалы</label>'
 +'<label class="cx-sw"><input type="checkbox" data-c="flow" id="c-flow">анимация циркуляции</label></div>'
 +'<div class="cx-actions"><button class="btn sm" type="button" data-a="preset">Нормы тона</button>'
 +'<button class="btn sm ghost" type="button" data-a="random">Случайно</button>'
 +'<button class="btn sm ghost" type="button" data-a="reset">Сброс</button>'
 +'<button class="btn sm ghost" type="button" data-a="svg">Скачать SVG</button></div>'
 +'</div><div class="cx-stage" id="cxstage"></div></div></section>';
const body='<div class="hero"><span class="kicker">'+esc(SITE.org)+' · Пинск · Брестская область</span>'
 +'<h1>Хроматека Полесья — цвет под контролем</h1>'
 +'<p class="lead">Единая цифровая среда химической лаборатории: рецептуры и пошаговые программы крашения, паспорт оборудования, методики контроля, расчёт доз и ИИ-ассистент технолога.</p>'
 +'<p class="cta"><a class="btn" href="/programs">Программы крашения</a><a class="btn ghost" href="/studio">Студия технолога</a><a class="btn ghost" href="/calc">Калькулятор доз</a></p></div>'
 +'<section class="metrics" aria-label="Показатели базы">'+METRICS.map(m=>'<div class="metric '+m[3]+'"><span class="metric-k">'+esc(m[0])+'</span><b>'+m[1]+'</b><span class="metric-s">'+esc(m[2])+'</span></div>').join('')+'</section>'
 +console_
 +'<h2>Разделы</h2><section class="tiles" aria-label="Разделы лаборатории">'+TILES.map((t,i)=>'<a class="tile '+t[5]+'" href="'+t[0]+'">'
  +'<span class="tile-top"><span class="tile-ic">'+svg(t[4])+'</span><span class="tile-ix">'+String(i+1).padStart(2,'0')+'</span></span>'
  +'<span class="tile-title">'+esc(t[1])+'</span><span class="tile-desc">'+esc(t[2])+'</span>'
  +'<span class="tile-foot"><span class="tile-meta">'+esc(t[3])+'</span><span class="tile-go">Открыть<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h13M13 6l6 6-6 6"/></svg></span></span></a>').join('')+'</section>'
 +'<h2>Правила цеха</h2><ol class="protocol">'+RULES.map(r=>'<li>'+esc(r)+'</li>').join('')+'</ol>'
 +'<p class="note">Дозы задаются рецептурной картой тона. Программы проверяются валидатором из '+VRULES.length+' правил; в студии доступно автоматическое и пошаговое ручное исправление.</p>'
 +'<p class="cta"><a class="btn" href="/studio">Открыть валидатор</a> <a class="btn ghost" href="/program9">Аудит программы 9</a></p>';
const nav=NAV.map(([h,t])=>'<a href="'+h+'"'+(h==='/'?' aria-current="page"':'')+'>'+esc(t)+'</a>').join('');
const html='<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="dark"><meta name="theme-color" content="#141a4d">'
 +'<title>Хроматека Полесья — цифровая химическая лаборатория ОАО «Полесье», Пинск</title>'
 +'<meta name="description" content="Интерактивный пульт крашения, рецептуры и пошаговые программы, паспорт оборудования Thies / Bellini / OBEM / STALAM, методики ISO-контроля, калькулятор доз, студия технолога и ИИ-ассистент.">'
 +'<link rel="canonical" href="'+SITE.url+'/"><link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">'
 +'<meta property="og:title" content="Хроматека Полесья"><meta property="og:description" content="Цифровая лаборатория крашения ОАО «Полесье», Пинск"><meta property="og:type" content="website"><meta property="og:url" content="'+SITE.url+'/">'
 +'<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css"><link rel="stylesheet" href="/assets/hero.css">'
 +'<script type="application/ld+json">'+JSON.stringify({"@context":"https://schema.org","@type":"Organization",name:SITE.org,email:SITE.email,address:{"@type":"PostalAddress",addressLocality:"Пинск",addressRegion:"Брестская область",addressCountry:"BY"}})+'</script>'
 +'</head><body><a class="skip" href="#main">К содержанию</a>'
 +'<header><span class="brand"><b>ХРОМАТЕКА</b></span><nav>'+nav+'</nav></header><main id="main">'+body+'</main>'
 +'<footer><p><b>'+SITE.org+'</b> · '+SITE.city+' · <a href="mailto:'+SITE.email+'">'+SITE.email+'</a></p><p>Хроматека Полесья · цифровая химическая лаборатория · © <span data-year></span></p></footer>'
 +'<script src="/assets/app.js"></script><script src="/assets/hero.js"></script><script src="/assets/agent.js"></script></body></html>';
await fs.writeFile('public/index.html',html,'utf8');
console.log('index.html: пульт + '+TILES.length+' плиток + '+METRICS.length+' метрик');
EOF

cat > tools/postbuild.mjs <<'EOF'
import fs from 'node:fs/promises';
const SITE='https://chromateka-polesia.vercel.app';
await fs.writeFile('public/robots.txt','User-agent: *\nAllow: /\nDisallow: /admin\nDisallow: /studio\nDisallow: /api/\nSitemap: '+SITE+'/sitemap.xml\n','utf8');
let hasFont=false;
try{hasFont=(await fs.stat('public/assets/fonts/oswald.ttf')).size>20000;}catch{}
const SPEC='<script type="speculationrules">{"prerender":[{"urls":["/programs","/machines","/recipes"]}],"prefetch":[{"where":{"href_matches":"/*"},"eagerness":"moderate"}]}</script>';
for(const f of (await fs.readdir('public')).filter(x=>x.endsWith('.html'))){
 let s=await fs.readFile('public/'+f,'utf8');
 s=s.replace(/<th(?![^>]*scope)/g,'<th scope="col"');
 if(!s.includes('name="color-scheme"'))s=s.replace('<meta name="theme-color"','<meta name="color-scheme" content="dark"><meta name="theme-color"');
 if(!s.includes('rel="apple-touch-icon"'))s=s.replace('<link rel="icon"','<link rel="apple-touch-icon" href="/assets/icon.svg"><link rel="icon"');
 if(!s.includes('/assets/fonts.css'))s=s.replace('<link rel="stylesheet" href="/assets/app.css">','<link rel="stylesheet" href="/assets/fonts.css"><link rel="stylesheet" href="/assets/app.css">');
 if(hasFont&&!s.includes('rel="preload" as="font"'))s=s.replace('<link rel="stylesheet" href="/assets/fonts.css">','<link rel="preload" as="font" type="font/ttf" href="/assets/fonts/oswald.ttf" crossorigin><link rel="stylesheet" href="/assets/fonts.css">');
 if(!s.includes('speculationrules')&&!/studio|admin/.test(f))s=s.replace('</head>',SPEC+'</head>');
 if(!s.includes('name="view-transition"'))s=s.replace('<meta name="theme-color"','<meta name="view-transition" content="same-origin"><meta name="theme-color"');
 await fs.writeFile('public/'+f,s,'utf8');
}
let sm=await fs.readFile('public/sitemap.xml','utf8');
if(!sm.includes('/program9'))sm=sm.replace('</urlset>','<url><loc>'+SITE+'/program9</loc><changefreq>weekly</changefreq><priority>0.9</priority></url>\n</urlset>');
await fs.writeFile('public/sitemap.xml',sm,'utf8');
console.log('postbuild: robots, scope, шрифты, speculation rules, view-transition, sitemap');
EOF

cat >> public/assets/app.css <<'EOF'
/* Типографика: собственные вариативные семейства с системным запасом */
:root{
 --font-display:'Chroma Display',"Roboto Condensed","Arial Narrow",system-ui,sans-serif;
 --font-body:'Chroma Text',system-ui,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;
 --font-mono:'Chroma Mono',ui-monospace,"Roboto Mono",Menlo,Consolas,monospace;
 --font-serif:"Noto Serif",Georgia,"Times New Roman",serif;
}
h1{font-weight:600;letter-spacing:.004em;line-height:1.06;text-wrap:balance}
h2{font-weight:600;letter-spacing:.012em;text-wrap:balance}
h3,.tile-title{font-weight:600;letter-spacing:.014em}
.brand b{font-weight:600;letter-spacing:.2em}
.kicker,.metric-k,.tile-meta,.tile-ix{font-weight:600}
.lead{font-family:var(--font-serif);text-wrap:pretty}
p,li{text-wrap:pretty}
.metric b,.stats b,.kpi b,.cx-cell b{font-weight:600;letter-spacing:.01em}
.btn{font-weight:600;letter-spacing:.06em}
code,kbd,samp,.code{font-family:var(--font-mono)}
@view-transition{navigation:auto}
::view-transition-old(root),::view-transition-new(root){animation-duration:.24s}
.prog-sec,.machine{content-visibility:auto;contain-intrinsic-size:auto 620px}
.reveal{opacity:0;transform:translateY(14px)}
.reveal.in{opacity:1;transform:none;transition:opacity .5s var(--ease),transform .5s var(--ease)}
@media(prefers-reduced-motion:reduce){.reveal{opacity:1;transform:none}.reveal.in{transition:none}}
@supports (animation-timeline:view()){
 @media(prefers-reduced-motion:no-preference){
  .protocol li{animation:prIn linear both;animation-timeline:view();animation-range:entry 8% cover 26%}
  @keyframes prIn{from{opacity:.25;transform:translateX(-10px)}to{opacity:1;transform:none}}
 }
}
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='public/assets/app.js';
let s=fs.readFileSync(f,'utf8');
if(!s.includes('reveal')){
 s+='\nif(\'IntersectionObserver\' in window && !matchMedia(\'(prefers-reduced-motion: reduce)\').matches){\n const io=new IntersectionObserver(en=>{en.forEach(x=>{if(x.isIntersecting){x.target.classList.add(\'in\');io.unobserve(x.target);}});},{rootMargin:\'0px 0px -8% 0px\',threshold:.08});\n document.querySelectorAll(\'.tile,.metric,.machine\').forEach((el,i)=>{el.classList.add(\'reveal\');el.style.transitionDelay=(Math.min(i,8)*40)+\'ms\';io.observe(el);});\n}\n';
 fs.writeFileSync(f,s);console.log('OK   app.js: поэтапное появление карточек');
}
const p='package.json';const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts.build='node tools/fonts.mjs && node build.mjs && node tools/build-home.mjs && node tools/build-programs.mjs && node tools/build9.mjs && node tools/postbuild.mjs';
j.scripts.fonts='node tools/fonts.mjs';
fs.writeFileSync(p,JSON.stringify(j,null,2)+'\n');
console.log('OK   build: шрифты → страницы → постобработка');
NODEEOF

node tools/fonts.mjs
node tools/check.mjs
node build.mjs
node tools/build-home.mjs
node tools/build-programs.mjs
node tools/build9.mjs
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
const h=await(await fetch(base+'/')).text();
ok(h.includes('id="console"'),'пульт крашения на главной');
const ranges=(h.match(/type="range" data-c=|data-c="[a-z]+" type="range"/g)||[]).length;
ok(ranges>=8,'ползунков пульта: '+ranges);
ok(h.includes('data-c="tone"'),'селектор тона');
ok((h.match(/type="checkbox" data-c=/g)||[]).length===2,'два переключателя отображения');
ok(['preset','random','reset','svg'].every(a=>h.includes('data-a="'+a+'"')),'кнопки: нормы, случайно, сброс, SVG');
ok(h.includes('/assets/fonts.css'),'подключён fonts.css');
ok(h.includes('/assets/hero.css'),'подключён hero.css');
ok(h.includes('/assets/hero.js'),'подключён hero.js');
ok(h.includes('speculationrules'),'speculation rules для мгновенной навигации');
ok(h.includes('name="view-transition"'),'view-transition meta');
ok(!/ style="/.test(h),'нет inline-стилей (CSP)');
const fc=await(await fetch(base+'/assets/fonts.css')).text();
const faces=(fc.match(/@font-face/g)||[]).length;
console.log('     self-hosted семейств: '+faces);
for(const f of ['oswald.ttf','manrope.ttf','jetbrains.ttf']){
 const r=await fetch(base+'/assets/fonts/'+f);
 console.log('     '+f+' → '+r.status+(r.ok?' ('+Math.round((await r.arrayBuffer()).byteLength/1024)+' КБ)':''));}
const ED=await import('./public/assets/editor.js');
const PD=await import('./public/assets/pdata.js');
const VA=await import('./public/assets/validate.js');
for(const p of PD.PROGRAMS){const f=VA.validate(p,VA.DEFAULTS);
 console.log('     '+p.id+': '+f.length+' замечаний ('+f.filter(x=>x.sev==='error').length+' критичных)');
 if(p.id==='p9'&&f.length)bad++;}
for(const p of ['/','/programs','/program9','/machines','/recipes','/lab','/articles','/calc','/glossary','/studio','/admin']){
 const r=await fetch(base+p);const t=await r.text();
 ok(r.status===200&&!/ style="/.test(t),p+' '+r.status);}
for(const a of ['/assets/app.css','/assets/app.js','/assets/hero.js','/assets/hero.css','/assets/agent.js','/assets/studio.js','/assets/editor.js','/assets/labdata.js']){
 const r=await fetch(base+a);ok(r.status===200,a+' '+r.status);}
console.log(bad?'\nОШИБОК: '+bad:'\nГОТОВО: типографика, пульт крашения, передовые веб-технологии');
process.exit(bad?1:0);
NODEEOF

kill $SRV 2>/dev/null || true
echo ""
echo "=== ОБНОВЛЕНО: собственные шрифты + интерактивный пульт крашения ==="
echo "Запуск: node dev-server.mjs → http://localhost:8080"
echo "Очистите кэш: ⓘ → Настройки сайта → Удалить данные"
