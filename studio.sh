set -e
cd ~/chromateka-polesia
mkdir -p public/assets

cat > public/assets/pdata.js <<'EOF'
// Кортежи шагов: S старт | E конец | C вызов | X перекачка | T регулятор | D дозирование | R слив
export const P6={id:'p6',name:'Программа 6 · светлый (исправленная)',tone:'light',
 meta:{volume:1600,unit:'dm3',load:200,maxTemp:140},
 steps:[['S',1],['C',2,'wetting','PB'],['X',3,70,85,1],['T',4,70,2,13,'смачивание'],['R',5,'level',0.5,'stop'],['C',6,'acid','PB'],['X',7,61,85,1],['T',8,60,3,13,'уксус'],['R',9,'level',0.5,'stop'],['C',10,'salt','PB'],['X',11,61,85,1],['T',12,60,3,13,'соль'],['C',13,'dye','BdD1'],['D',14,'BdD1',15,60,0,'fresh','water2'],['T',15,60,0,13,'миграция'],['C',16,'soda','BdD1'],['D',17,'BdD1',15,60,0,'fresh','water2'],['T',18,60,0,20,'фиксация'],['R',19,'full',2,'stop'],['X',20,20,85,1],['T',21,40,3,5,'промывка'],['R',22,'full',2,'stop'],['C',23,'acid','PB'],['X',24,61,85,1],['T',25,60,3,10,'нейтрализация'],['R',26,'full',2,'stop'],['C',27,'soap','PB'],['X',28,70,85,1],['T',29,98,3,15,'мыловка'],['T',30,70,3,0,'охлаждение'],['R',31,'full',2,'stop'],['X',32,50,85,1],['T',33,55,3,13,'промывка'],['R',34,'full',2,'stop'],['X',35,35,85,1],['T',36,40,3,13,'промывка'],['R',37,'full',2,'stop'],['E',38]],
 pb:{2:[70,75,0.1,'wetting','cold'],4:[61,70,0.1,'acid'],8:[61,68,0.1,'salt'],18:[35,68,0.1,'rinse','cold'],21:[61,68,0.1,'acid'],25:[70,68,0.1,'soap'],29:[50,68,0.1,'rinse'],33:[35,68,0.1,'rinse']},
 bdd:{13:[60,40,0.1,'fresh'],16:[60,40,0.5,'fresh']}};
export const P10={id:'p10',name:'Программа 10 · средний (исправленная)',tone:'medium',
 meta:{volume:1600,unit:'dm3',load:200,maxTemp:140},
 steps:[['S',1],['C',2,'wetting','PB'],['X',3,70,85,1],['T',4,70,2,14,'смачивание'],['R',5,'level',0.5,'stop'],['C',6,'acid','PB'],['X',7,60,85,1],['T',8,60,2,14,'уксус'],['R',9,'level',0.5,'stop'],['C',10,'salt','PB'],['X',11,60,85,1],['T',12,60,2,14,'соль'],['C',13,'dye','BdD1'],['D',14,'BdD1',24,60,0,'fresh','water2'],['T',15,60,0,14,'миграция'],['C',16,'soda','BdD1'],['D',17,'BdD1',15,60,0,'fresh','water2'],['T',18,60,0,5,'миграция'],['C',19,'caustic','BdD1'],['D',20,'BdD1',24,60,0,'fresh','water2'],['T',21,60,0,40,'фиксация'],['R',22,'full',2,'stop'],['X',23,35,85,1],['T',24,40,3,14,'промывка'],['R',25,'full',2,'stop'],['C',26,'acid','PB'],['X',27,50,85,1],['T',28,50,3,14,'нейтрализация'],['R',29,'full',2,'stop'],['C',30,'soap','PB'],['X',31,80,85,1],['T',32,98,2,14,'мыловка'],['T',33,75,3,0,'охлаждение'],['R',34,'full',2,'stop'],['X',35,80,85,1],['T',36,85,2,10,'промывка'],['T',37,75,3,0,'охлаждение'],['R',38,'full',2,'stop'],['C',39,'acid','PB'],['X',40,30,85,1],['T',41,40,3,14,'нейтрализация'],['R',42,'full',2,'stop'],['X',43,35,85,1],['T',44,40,3,14,'промывка'],['R',45,'full',2,'stop'],['E',46]],
 pb:{2:[70,75,0.1,'wetting','cold'],4:[60,70,0.1,'acid'],8:[60,64,0.1,'salt'],21:[35,70,0.1,'rinse','cold'],24:[50,68,0.1,'acid'],28:[80,68,0.1,'soap'],32:[80,68,0.1,'rinse'],36:[30,68,0.1,'acid'],41:[35,68,0.1,'rinse']},
 bdd:{13:[60,40,0.1,'fresh'],16:[60,40,0.5,'fresh'],19:[60,40,0.5,'fresh']}};
// Исходная пр.6 с реальными ошибками — для демонстрации линтера
export const P6ORIG=JSON.parse(JSON.stringify(P6));
P6ORIG.id='p6orig';P6ORIG.name='Программа 6 · ИСХОДНАЯ (с ошибками)';
P6ORIG.meta.unit='cm3';
P6ORIG.pb[1]=[70,75,0.1,'wetting','cold'];
P6ORIG.steps[13]=['D',14,'BdD1',15,60,1,'fresh','water2'];
P6ORIG.bdd[16]=[60,40,0.5,'bath'];
P6ORIG.steps[16]=['D',17,'BdD1',15,60,3,'bath','water2'];
P6ORIG.steps[18]=['R',19,'level',0.5,'run'];
P6ORIG.steps[20]=['T',21,40,3,null,'промывка'];
P6ORIG.steps[28]=['T',29,60,3,15,'мыловка'];
P6ORIG.steps[36]=['R',37,'level',0.5,'run'];
export const PROGRAMS=[P6ORIG,P6,P10];
export function norm(p){return p.steps.map(t=>{const k=t[0];
 if(k==='S')return{n:t[1],fn:'start'};
 if(k==='E')return{n:t[1],fn:'end'};
 if(k==='C')return{n:t[1],fn:'call',chem:t[2],target:t[3]};
 if(k==='X')return{n:t[1],fn:'transfer',temp:t[2],level:t[3],min:t[4]};
 if(k==='T')return{n:t[1],fn:'temp',temp:t[2],grad:t[3],hold:t[4],label:t[5]};
 if(k==='D')return{n:t[1],fn:'dose',tank:t[2],min:t[3],temp:t[4],grad:t[5],medium:t[6],rinse:t[7]};
 return{n:t[1],fn:'drain',mode:t[2],min:t[3],pump:t[4]};});}
export const CHEM={wetting:'смачиватель',acid:'уксус',salt:'соль',dye:'краситель',soda:'сода',caustic:'каустик',soap:'моющее',rinse:'вода'};
EOF

cat > public/assets/validate.js <<'EOF'
import {norm,CHEM} from './pdata.js';
export const DEFAULTS={maxTemp:140,maxGrad:3,minMigration:10,minFix:{light:20,medium:40,dark:60,black:60},minDose:{light:15,medium:24,dark:35,black:40},enforcePumpStop:true,soapMin:95,soapMax:98};
export function validate(p,cfg=DEFAULTS){
 const S=norm(p),F=[];
 const add=(code,sev,n,msg,fix)=>F.push({code,sev,n,msg,fix});
 const idx=f=>S.findIndex(f), last=f=>S.map(f).lastIndexOf(true);
 if(S[0]?.fn!=='start')add('R01','error',S[0]?.n,'Первый шаг должен быть «Старт программы»');
 if(S[S.length-1]?.fn!=='end')add('R02','error',S[S.length-1]?.n,'Последний шаг должен быть «Конец программы»');
 if(p.pb&&p.pb[1])add('R03','error',1,'К «Старту» привязано наполнение ПБ: системный шаг подтверждается автоматически и оборвёт параллельную функцию',pp=>{delete pp.pb[1];});
 S.forEach((s,i)=>{if(s.n!==i+1)add('R04','error',s.n,'Нарушена нумерация шагов (ожидается '+(i+1)+')');});
 S.filter(s=>s.fn==='dose').forEach(s=>{
  if(s.grad>0)add('R05','error',s.n,'Дозирование с градиентом '+s.grad+' °C/мин при изотерме: должно быть ЛИНЕЙНЫМ (градиент 0)',pp=>{const t=pp.steps.find(x=>x[0]==='D'&&x[1]===s.n);t[5]=0;});
  const min=cfg.minDose[p.tone]||15;
  if(s.min<min&&s.medium!=='bath')add('R21','warn',s.n,'Дозирование '+s.min+' мин короче нормы для тона ('+min+' мин)');
 });
 ['soda','caustic'].forEach(ch=>{
  S.filter(s=>s.fn==='call'&&s.chem===ch).forEach(s=>{
   const f=p.bdd&&p.bdd[s.n];
   if(f&&f[3]!=='fresh')add('R06','error',s.n,CHEM[ch]+' растворяется в красильной ванне — гидролиз красителя и осадок. Только свежая вода',pp=>{pp.bdd[s.n][3]='fresh';const d=pp.steps.find(x=>x[0]==='D'&&x[1]>s.n);if(d)d[6]='fresh';});
  });
 });
 const iSalt=idx(s=>s.fn==='call'&&s.chem==='salt'),iDye=idx(s=>s.fn==='call'&&s.chem==='dye'),iAlk=idx(s=>s.fn==='call'&&(s.chem==='soda'||s.chem==='caustic'));
 if(iSalt>=0&&iDye>=0&&iSalt>iDye)add('R07','error',S[iDye].n,'Соль вводится после красителя — нарушен порядок соль → краситель → щёлочь');
 if(iDye>=0&&iAlk>=0&&iDye>iAlk)add('R07','error',S[iAlk].n,'Щёлочь вводится до красителя — неисправимая неравномерность');
 if(iDye>=0&&iAlk>=0){let mig=0;for(let i=iDye;i<iAlk;i++)if(S[i].fn==='temp'&&S[i].label==='миграция')mig+=S[i].hold||0;
  if(mig<cfg.minMigration)add('R08','warn',S[iDye].n,'Миграция '+mig+' мин < нормы '+cfg.minMigration+' мин перед щёлочью');}
 const iNeu=idx(s=>s.fn==='temp'&&s.label==='нейтрализация');
 if(iNeu>0){const d=S.slice(0,iNeu).reverse().find(s=>s.fn==='drain');
  if(d&&d.mode!=='full')add('R09','error',d.n,'Перед нейтрализацией частичный слив: остаток гидролизата и щёлочи даст осадок',pp=>{const t=pp.steps.find(x=>x[0]==='R'&&x[1]===d.n);t[2]='full';t[3]=2;});}
 const drains=S.filter(s=>s.fn==='drain');
 const lastD=drains[drains.length-1];
 if(lastD&&lastD.mode!=='full')add('R10','error',lastD.n,'Финальный слив частичный — пряжа останется в ванне перед выгрузкой',pp=>{const t=pp.steps.find(x=>x[0]==='R'&&x[1]===lastD.n);t[2]='full';t[3]=2;});
 S.filter(s=>s.fn==='temp').forEach(s=>{
  if(s.hold===null||s.hold===undefined)add('R11','error',s.n,'Не задана выдержка (прочерк/пусто) — шаг подтвердится сразу по достижении температуры',pp=>{const t=pp.steps.find(x=>x[0]==='T'&&x[1]===s.n);t[4]=0;});
  if(s.grad>cfg.maxGrad)add('R15','warn',s.n,'Градиент '+s.grad+' °C/мин выше рекомендуемого '+cfg.maxGrad);
  if(s.temp>cfg.maxTemp)add('R16','error',s.n,'Температура '+s.temp+' °C выше паспортной '+cfg.maxTemp);
  if(s.label==='мыловка'&&(s.temp<cfg.soapMin||s.temp>cfg.soapMax))add('R13','error',s.n,'Мыловка при '+s.temp+' °C: гидролизат не удаляется, устойчивость провалится. Нужно 95–98 °C',pp=>{const t=pp.steps.find(x=>x[0]==='T'&&x[1]===s.n);t[2]=98;});
  if(s.label==='фиксация'&&(s.hold||0)<(cfg.minFix[p.tone]||20))add('R18','warn',s.n,'Фиксация '+s.hold+' мин короче нормы для тона ('+cfg.minFix[p.tone]+' мин)');
  const i=idx(x=>x.n===s.n);
  if(s.temp>80&&S[i+1]&&S[i+1].fn==='drain')add('R19','warn',s.n,'Слив сразу после '+s.temp+' °C без охлаждения — тепловой удар и пар');
 });
 if(cfg.enforcePumpStop)S.filter(s=>s.fn==='drain'&&s.pump!=='stop').forEach(s=>add('R12','error',s.n,'Насос не остановлен на сливе — кавитация',pp=>{const t=pp.steps.find(x=>x[0]==='R'&&x[1]===s.n);t[4]='stop';}));
 S.filter(s=>s.fn==='transfer').forEach(s=>{
  const i=idx(x=>x.n===s.n);let pb=null;
  for(let j=i;j>=0;j--){if(p.pb&&p.pb[S[j].n]){pb=p.pb[S[j].n];break;}}
  if(pb&&Math.abs(pb[0]-s.temp)>5)add('R17','warn',s.n,'Перекачка '+s.temp+' °C, а ПБ подготовлен на '+pb[0]+' °C — проверьте источник воды');
 });
 if(p.meta.unit!=='dm3')add('R20','error',0,'Единица объёма «'+p.meta.unit+'»: 1600 см³ = 1,6 л. Должно быть дм³ (литры)',pp=>{pp.meta.unit='dm3';});
 return F;
}
export function autofix(p,F,cfg){let n=0;F.forEach(f=>{if(f.fix){f.fix(p);n++;}});return n;}
export const RULES=[['R01','Старт первым шагом'],['R02','Конец последним шагом'],['R03','Нет параллелей у «Старта»'],['R04','Сквозная нумерация'],['R05','Линейное дозирование'],['R06','Щёлочь в свежей воде'],['R07','Порядок соль→краситель→щёлочь'],['R08','Миграция перед щёлочью'],['R09','Полный слив перед нейтрализацией'],['R10','Полный финальный слив'],['R11','Выдержка задана'],['R12','Насос СТОП на сливе'],['R13','Мыловка 95–98 °C'],['R15','Градиент в пределах'],['R16','Температура в паспорте'],['R17','Температура перекачки ↔ ПБ'],['R18','Фиксация по тону'],['R19','Охлаждение перед сливом'],['R20','Единицы объёма'],['R21','Время дозирования по тону']];
EOF

cat > public/assets/charts.js <<'EOF'
import {norm} from './pdata.js';
const COL={'смачивание':'#e8a020','уксус':'#e8a020','соль':'#1f6fb2','миграция':'#c22f4c','фиксация':'#7fb069','нейтрализация':'#0e9aa7','мыловка':'#b0348c','промывка':'#0e9aa7','охлаждение':'#5a6b9e','dose':'#c22f4c','ramp':'#8f97c9'};
export function timeline(p){let t=20,x=0;const segs=[];
 for(const s of norm(p)){
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3,r=Math.abs(s.temp-t)/g;
   segs.push({x0:x,x1:x+r,t0:t,t1:s.temp,k:'ramp'});x+=r;
   segs.push({x0:x,x1:x+(s.hold||0),t0:s.temp,t1:s.temp,k:s.label});x+=(s.hold||0);t=s.temp;}
  if(s.fn==='dose'){segs.push({x0:x,x1:x+s.min,t0:t,t1:t,k:'dose'});x+=s.min;}
  if(s.fn==='transfer'){t=s.temp;}
 }
 return{segs,total:x||1};}
export function profileSVG(p){const{segs,total}=timeline(p);const W=760,H=240,L=44,R=12,T=24,B=36,M=110;
 const sx=v=>L+v/total*(W-L-R),sy=v=>T+(1-v/M)*(H-T-B);
 let g='';for(let y=0;y<=100;y+=20)g+='<line x1="'+L+'" y1="'+sy(y)+'" x2="'+(W-R)+'" y2="'+sy(y)+'" stroke="#ffffff22"/><text x="'+(L-6)+'" y="'+(sy(y)+4)+'" font-size="10" fill="#b9bfe4" text-anchor="end">'+y+'</text>';
 for(let m=0;m<=total;m+=60)g+='<text x="'+sx(m)+'" y="'+(H-14)+'" font-size="10" fill="#b9bfe4" text-anchor="middle">'+m+'</text>';
 let path='';segs.forEach(s=>{path+='<line x1="'+sx(s.x0)+'" y1="'+sy(s.t0)+'" x2="'+sx(s.x1)+'" y2="'+sy(s.t1)+'" stroke="'+(COL[s.k]||'#8f97c9')+'" stroke-width="3"/>';
  if(s.x1-s.x0>8&&s.k!=='ramp')path+='<text x="'+sx((s.x0+s.x1)/2)+'" y="'+(sy(s.t0)-7)+'" font-size="9" fill="#eef0ff" text-anchor="middle">'+s.t0+'°/'+Math.round(s.x1-s.x0)+'′</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart"><text x="'+L+'" y="14" font-size="10" fill="#b9bfe4">°C</text><text x="'+(W-R)+'" y="'+(H-2)+'" font-size="10" fill="#b9bfe4" text-anchor="end">мин · всего ≈'+Math.round(total)+'</text>'+g+path+'</svg>';}
export function phases(p){const S=norm(p);const acc={};const add=(k,v)=>acc[k]=(acc[k]||0)+v;
 let t=20;
 S.forEach(s=>{
  if(s.fn==='temp'){const g=s.grad>0?s.grad:3,r=Math.abs(s.temp-t)/g;add(s.temp>t?'Нагрев':'Охлаждение',r);add('Выдержки',s.hold||0);t=s.temp;}
  if(s.fn==='dose')add('Дозирование',s.min);
  if(s.fn==='drain')add('Сливы',s.min);
  if(s.fn==='transfer'){add('Перекачки',s.min);t=s.temp;}
  if(s.fn==='call')add('Вызовы оператора',2);
 });
 return acc;}
export function barsSVG(acc){const e=Object.entries(acc).filter(([,v])=>v>0).sort((a,b)=>b[1]-a[1]);const max=Math.max(...e.map(x=>x[1]),1);
 const W=760,rowH=30,H=e.length*rowH+20;
 let g='';e.forEach(([k,v],i)=>{const w=(v/max)*(W-230);const y=i*rowH+14;
  g+='<text x="0" y="'+(y+13)+'" font-size="12" fill="#b9bfe4">'+k+'</text><rect x="180" y="'+y+'" width="'+w+'" height="18" rx="4" fill="'+(COL[k]||'#0e9aa7')+'"/><text x="'+(186+w)+'" y="'+(y+13)+'" font-size="12" fill="#eef0ff">'+Math.round(v)+' мин</text>';});
 return '<svg viewBox="0 0 '+W+' '+H+'" class="chart">'+g+'</svg>';}
export function resources(p){const S=norm(p);const V=p.meta.volume;let heat=0,t=20,fills=0;
 S.forEach(s=>{if(s.fn==='transfer'){fills++;t=s.temp;}
  if(s.fn==='temp'&&s.temp>t){heat+=V*4.186*(s.temp-t)/1000;t=s.temp;}});
 return{water:fills*V,steam:Math.round(heat/2.1),energy:Math.round(heat),fills};}
EOF

cat > public/assets/studio.css <<'EOF'
.stabs{display:flex;gap:6px;overflow-x:auto;padding:8px 0;scrollbar-width:none;position:sticky;top:96px;background:var(--bg);z-index:20}
.stabs::-webkit-scrollbar{display:none}
.stabs button{flex:0 0 auto;white-space:nowrap;background:var(--surface);color:var(--dim);border:1px solid var(--line);border-radius:20px;padding:8px 14px;font:inherit;font-size:13px;cursor:pointer}
.stabs button.on{background:linear-gradient(120deg,var(--indigo),var(--turq));color:#fff;border-color:transparent}
.spanel{display:none}.spanel.on{display:block}
.kpis{display:grid;gap:10px;grid-template-columns:repeat(auto-fit,minmax(130px,1fr));margin:12px 0}
.kpi{background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:12px}
.kpi b{display:block;font-size:22px;color:var(--amber)}
.kpi span{font-size:12px;color:var(--dim)}
.kpi.err b{color:var(--madder)}.kpi.warn b{color:var(--amber)}.kpi.ok b{color:#7fb069}
.chart{width:100%;height:auto;background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:6px;margin:10px 0}
.finding{border-left:4px solid var(--line);background:var(--surface);border-radius:8px;padding:10px 12px;margin:8px 0;font-size:14px}
.finding.error{border-color:var(--madder)}.finding.warn{border-color:var(--amber)}
.finding b{color:#fff}.finding .code{font-family:ui-monospace,monospace;color:var(--turq);font-size:12px}
.finding .step{float:right;color:var(--dim);font-size:12px}
tr.bad{background:#c22f4c22!important}tr.warnc{background:#e8a02022!important}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:10px 0}
.row select,.row input{width:auto;min-width:150px}
textarea{width:100%;min-height:140px;font-family:ui-monospace,monospace;font-size:12px}
.legend{display:flex;flex-wrap:wrap;gap:8px;font-size:11px;color:var(--dim);margin:6px 0}
.legend i{display:inline-block;width:10px;height:10px;border-radius:2px;margin-right:4px}
.hintbox{background:#0e9aa71a;border:1px solid #0e9aa755;border-radius:10px;padding:10px 12px;font-size:13px;margin:10px 0}
EOF

cat > public/studio.html <<'EOF'
<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#141a4d"><meta name="robots" content="noindex,nofollow">
<title>Студия технолога — Хроматека Полесья</title><link rel="icon" href="/assets/icon.svg"><link rel="manifest" href="/manifest.webmanifest">
<link rel="stylesheet" href="/assets/app.css"><link rel="stylesheet" href="/assets/studio.css"></head><body>
<header><span class="brand"><b>ХРОМАТЕКА · СТУДИЯ</b></span><nav><a href="/">На сайт</a><a href="/programs">Программы</a><a href="/admin">Рецептуры</a></nav></header>
<main id="main">
<section id="gate" class="panelbox"><h1>Вход в студию</h1><form id="lf"><label>Логин<input id="u" autocomplete="username"></label><label>Пароль<input id="p" type="password" autocomplete="current-password"></label><p class="cta"><button class="btn">Войти</button></p><p id="err" class="err"></p></form></section>
<div id="app" hidden>
<div class="stabs" id="tabs"></div>
<section class="spanel" data-p="dash"></section>
<section class="spanel" data-p="prog"></section>
<section class="spanel" data-p="valid"></section>
<section class="spanel" data-p="grad"></section>
<section class="spanel" data-p="charts"></section>
<section class="spanel" data-p="rec"></section>
<section class="spanel" data-p="log"></section>
<section class="spanel" data-p="set"></section>
</div></main>
<footer><p>ОАО «Полесье» · Пинск · Студия технолога</p></footer>
<script type="module" src="/assets/studio.js"></script></body></html>
EOF

cat > public/assets/studio.js <<'EOF'
import {PROGRAMS,norm,CHEM} from './pdata.js';
import {validate,autofix,DEFAULTS,RULES} from './validate.js';
import {profileSVG,barsSVG,phases,resources} from './charts.js';
const $=s=>document.querySelector(s),$$=s=>[...document.querySelectorAll(s)];
const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const LS={get:(k,d)=>{try{return JSON.parse(localStorage.getItem(k))??d}catch{return d}},set:(k,v)=>localStorage.setItem(k,JSON.stringify(v))};
let cfg=Object.assign({},DEFAULTS,LS.get('cfg',{}));
let store=LS.get('progs',null)||JSON.parse(JSON.stringify(PROGRAMS));
let cur=0,csrf='',tab='dash';
const P=()=>store[cur];
const F=()=>validate(P(),cfg);
const TABS=[['dash','Обзор'],['prog','Программы'],['valid','Валидатор'],['grad','Градиенты'],['charts','Графики'],['rec','Рецептуры'],['log','Журнал'],['set','Настройки']];
function tabs(){$('#tabs').innerHTML=TABS.map(([k,t])=>'<button data-t="'+k+'"'+(k===tab?' class="on"':'')+'>'+t+'</button>').join('');
 $$('.spanel').forEach(s=>s.classList.toggle('on',s.dataset.p===tab));render();}
$('#tabs').onclick=e=>{const b=e.target.closest('button');if(b){tab=b.dataset.t;tabs();}};
function sel(){return '<div class="row"><label>Программа</label><select id="psel">'+store.map((p,i)=>'<option value="'+i+'"'+(i===cur?' selected':'')+'>'+esc(p.name)+'</option>').join('')+'</select><button class="btn ghost" id="reval">Проверить</button></div>';}
function bindSel(){const s=$('#psel');if(s)s.onchange=()=>{cur=+s.value;render();};const r=$('#reval');if(r)r.onclick=()=>{logRun();render();};}
function logRun(){const f=F();const j=LS.get('journal',[]);j.unshift({t:new Date().toLocaleString('ru-RU'),p:P().name,e:f.filter(x=>x.sev==='error').length,w:f.filter(x=>x.sev==='warn').length});LS.set('journal',j.slice(0,50));}
function kpis(){const f=F(),S=norm(P()),r=resources(P());
 return '<div class="kpis"><div class="kpi"><b>'+S.length+'</b><span>шагов</span></div><div class="kpi err"><b>'+f.filter(x=>x.sev==='error').length+'</b><span>ошибок</span></div><div class="kpi warn"><b>'+f.filter(x=>x.sev==='warn').length+'</b><span>предупреждений</span></div><div class="kpi ok"><b>'+(r.water/1000).toFixed(1)+' м³</b><span>воды (оценка)</span></div><div class="kpi"><b>'+r.steam+' кг</b><span>пара (оценка)</span></div></div>';}
function stepTable(){const f=F(),bad=new Set(f.filter(x=>x.sev==='error').map(x=>x.n)),wr=new Set(f.filter(x=>x.sev==='warn').map(x=>x.n));
 const rows=norm(P()).map(s=>{let d='';
  if(s.fn==='start')d='системная';else if(s.fn==='end')d='системная';
  else if(s.fn==='call')d='вызов: '+(CHEM[s.chem]||s.chem)+' → '+s.target;
  else if(s.fn==='transfer')d=s.temp+' °C, '+s.level+' см, '+s.min+' мин';
  else if(s.fn==='temp')d=s.temp+' °C, градиент '+s.grad+', выдержка '+(s.hold===null?'—':s.hold)+' мин · '+s.label;
  else if(s.fn==='dose')d=s.tank+', '+(s.grad>0?'градиент '+s.grad:'ЛИНЕЙНО '+s.min+' мин')+', '+s.temp+' °C, '+(s.medium==='fresh'?'свежая вода':'КРАСИЛЬНАЯ ВАННА');
  else d=(s.mode==='full'?'ПОЛНЫЙ':'частичный')+', '+s.min+' мин, насос '+s.pump;
  const pb=P().pb&&P().pb[s.n]?'<br><small>ПБ: '+P().pb[s.n][0]+' °C / '+P().pb[s.n][1]+' см ('+(CHEM[P().pb[s.n][3]]||'')+')</small>':'';
  return '<tr class="'+(bad.has(s.n)?'bad':wr.has(s.n)?'warnc':'')+'"><td>'+String(s.n).padStart(3,'0')+'</td><td>'+s.fn+'</td><td>'+esc(d)+pb+'</td></tr>';}).join('');
 return '<div class="tablewrap"><table class="wide"><thead><tr><th>№</th><th>Тип</th><th>Параметры</th></tr></thead><tbody>'+rows+'</tbody></table></div>';}
function findings(){const f=F();if(!f.length)return '<div class="hintbox">✓ Замечаний нет — программа соответствует правилам.</div>';
 return f.map(x=>'<div class="finding '+x.sev+'"><span class="step">шаг '+x.n+'</span><span class="code">'+x.code+'</span> <b>'+(x.sev==='error'?'Ошибка':'Предупреждение')+'</b><br>'+esc(x.msg)+(x.fix?' <em>· автоисправимо</em>':'')+'</div>').join('');}
function render(){
 const p=P();
 if(tab==='dash'){$('[data-p=dash]').innerHTML='<h1>Обзор</h1>'+sel()+kpis()+'<h2>Температурный профиль</h2>'+profileSVG(p)+'<div class="hintbox">Откройте вкладку «Программы», чтобы увидеть ошибки по шагам и применить автоисправление.</div>';bindSel();}
 if(tab==='prog'){$('[data-p=prog]').innerHTML='<h1>Программы</h1>'+sel()+'<div class="row"><button class="btn" id="fix">Автоисправление</button><button class="btn ghost" id="exp">Экспорт JSON</button><button class="btn ghost" id="save">Сохранить</button></div>'+findings()+'<h2>Шаги</h2>'+stepTable()+'<h2>Импорт JSON</h2><textarea id="imp" placeholder="Вставьте JSON программы"></textarea><p class="cta"><button class="btn ghost" id="doimp">Импортировать</button></p>';
  bindSel();
  $('#fix').onclick=()=>{const n=autofix(P(),F(),cfg);LS.set('progs',store);logRun();render();alert('Применено исправлений: '+n);};
  $('#save').onclick=()=>{LS.set('progs',store);alert('Сохранено в браузере');};
  $('#exp').onclick=()=>{const b=new Blob([JSON.stringify(P(),null,2)],{type:'application/json'});const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download=P().id+'.json';a.click();};
  $('#doimp').onclick=()=>{try{const o=JSON.parse($('#imp').value);if(!o.steps)throw 0;store[cur]=o;LS.set('progs',store);render();}catch{alert('Некорректный JSON');}};}
 if(tab==='valid'){$('[data-p=valid]').innerHTML='<h1>Валидатор T858</h1>'+sel()+'<h2>Результат проверки</h2>'+findings()+'<h2>Свод правил</h2><div class="tablewrap"><table><thead><tr><th>Код</th><th>Правило</th></tr></thead><tbody>'+RULES.map(r=>'<tr><td>'+r[0]+'</td><td>'+r[1]+'</td></tr>').join('')+'</tbody></table></div>';bindSel();}
 if(tab==='grad'){$('[data-p=grad]').innerHTML='<h1>Калькулятор градиентов</h1><div class="grid2"><label>От, °C<input id="t1" type="number" value="20"></label><label>До, °C<input id="t2" type="number" value="60"></label><label>Градиент, °C/мин<input id="g1" type="number" value="2" step="0.5"></label><label>Тон<select id="tone"><option value="light">светлый</option><option value="medium" selected>средний</option><option value="dark">тёмный</option><option value="black">чёрный</option></select></label></div><p class="cta"><button class="btn" id="gc">Рассчитать</button></p><div id="gout"></div>';
  $('#gc').onclick=gcalc;gcalc();}
 if(tab==='charts'){$('[data-p=charts]').innerHTML='<h1>Графики</h1>'+sel()+'<h2>Температурный профиль</h2>'+profileSVG(p)+'<div class="legend"><span><i style="background:#e8a020"></i>нагрев</span><span><i style="background:#c22f4c"></i>крашение</span><span><i style="background:#7fb069"></i>фиксация</span><span><i style="background:#0e9aa7"></i>промывка</span><span><i style="background:#b0348c"></i>мыловка</span></div><h2>Время по фазам</h2>'+barsSVG(phases(p))+'<h2>Ресурсы (оценка)</h2>'+JSON.stringify(resources(p));bindSel();}
 if(tab==='rec'){recPanel();}
 if(tab==='log'){const j=LS.get('journal',[]);$('[data-p=log]').innerHTML='<h1>Журнал проверок</h1><div class="tablewrap"><table><thead><tr><th>Время</th><th>Программа</th><th>Ошибки</th><th>Предупр.</th></tr></thead><tbody>'+(j.map(x=>'<tr><td>'+esc(x.t)+'</td><td>'+esc(x.p)+'</td><td>'+x.e+'</td><td>'+x.w+'</td></tr>').join('')||'<tr><td colspan="4">Пусто</td></tr>')+'</tbody></table></div><p class="cta"><button class="btn ghost" id="clr">Очистить</button></p>';$('#clr').onclick=()=>{LS.set('journal',[]);render();};}
 if(tab==='set'){$('[data-p=set]').innerHTML='<h1>Настройки</h1><div class="grid2"><label>Макс. температура, °C<input id="s1" type="number" value="'+cfg.maxTemp+'"></label><label>Макс. градиент<input id="s2" type="number" step="0.5" value="'+cfg.maxGrad+'"></label><label>Мин. миграция, мин<input id="s3" type="number" value="'+cfg.minMigration+'"></label><label>Мыловка от, °C<input id="s4" type="number" value="'+cfg.soapMin+'"></label></div><p class="cta"><button class="btn" id="ssave">Сохранить</button> <button class="btn ghost" id="sreset">Сбросить программы</button></p>';
  $('#ssave').onclick=()=>{cfg.maxTemp=+$('#s1').value;cfg.maxGrad=+$('#s2').value;cfg.minMigration=+$('#s3').value;cfg.soapMin=+$('#s4').value;LS.set('cfg',cfg);render();alert('Сохранено');};
  $('#sreset').onclick=()=>{store=JSON.parse(JSON.stringify(PROGRAMS));LS.set('progs',store);render();};}
}
function gcalc(){const t1=+$('#t1').value,t2=+$('#t2').value,g=+$('#g1').value||1,tone=$('#tone').value;
 const dT=Math.abs(t2-t1),time=dT/g;
 const rows=[1,1.5,2,2.5,3,4].map(x=>'<tr><td>'+x+' °C/мин</td><td>'+(dT/x).toFixed(1)+' мин</td><td>'+(x>cfg.maxGrad?'выше нормы':'в норме')+'</td></tr>').join('');
 $('#gout').innerHTML='<div class="kpis"><div class="kpi"><b>'+dT+' °C</b><span>перепад</span></div><div class="kpi"><b>'+time.toFixed(1)+' мин</b><span>время выхода</span></div><div class="kpi"><b>'+(dT/time*1).toFixed(1)+'</b><span>факт. градиент</span></div></div>'
 +'<h2>Подбор градиента</h2><div class="tablewrap"><table><thead><tr><th>Градиент</th><th>Время</th><th>Оценка</th></tr></thead><tbody>'+rows+'</tbody></table></div>'
 +'<h2>Нормы для тона</h2><div class="tablewrap"><table><tbody><tr><th>Дозирование красителя</th><td>'+cfg.minDose[tone]+' мин</td></tr><tr><th>Фиксация</th><td>'+cfg.minFix[tone]+' мин</td></tr><tr><th>Миграция</th><td>'+cfg.minMigration+' мин</td></tr><tr><th>Мыловка</th><td>'+cfg.soapMin+'–'+cfg.soapMax+' °C</td></tr></tbody></table></div>'
 +'<div class="hintbox">Нагрев ограничен расходом пара, охлаждение — расходом и температурой охлаждающей воды. При изотерме дозирование ведётся по времени, градиент 0.</div>';}
async function recPanel(){const el=$('[data-p=rec]');el.innerHTML='<h1>Рецептуры</h1><div id="rlist">Загрузка…</div><form id="rf" class="panelbox"><label>Название<input id="rn"></label><label>Тон<input id="rt"></label><label>Фиксация<input id="rfx"></label><p class="cta"><button class="btn">Добавить</button></p></form>';
 try{const j=await(await fetch('/api/recipes')).json();
  $('#rlist').innerHTML='<div class="tablewrap"><table class="wide"><thead><tr><th>ID</th><th>Название</th><th>Тон</th><th>Фиксация</th><th></th></tr></thead><tbody>'+(j.items||[]).map(x=>'<tr><td>'+esc(x.id)+'</td><td>'+esc(x.name)+'</td><td>'+esc(x.tone)+'</td><td>'+esc(x.fix)+'</td><td><button class="btn ghost" data-del="'+esc(x.id)+'">×</button></td></tr>').join('')+'</tbody></table></div>';
  $('#rlist').onclick=async e=>{const id=e.target.dataset.del;if(!id)return;await fetch('/api/recipes?id='+encodeURIComponent(id),{method:'DELETE',headers:{'X-CSRF':csrf}});recPanel();};
 }catch{$('#rlist').textContent='Недоступно';}
 $('#rf').onsubmit=async e=>{e.preventDefault();await fetch('/api/recipes',{method:'POST',headers:{'Content-Type':'application/json','X-CSRF':csrf},body:JSON.stringify({name:$('#rn').value,tone:$('#rt').value,fix:$('#rfx').value})});recPanel();};}
async function gate(){try{const j=await(await fetch('/api/me')).json();csrf=j.csrf||'';$('#gate').hidden=!!j.auth;$('#app').hidden=!j.auth;if(j.auth)tabs();}catch{$('#err').textContent='Сервер недоступен';}}
$('#lf').onsubmit=async e=>{e.preventDefault();const r=await fetch('/api/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:$('#u').value,pass:$('#p').value})});if(r.ok)gate();else $('#err').textContent='Неверный вход';};
gate();
EOF

node - <<'NODEEOF'
import fs from 'node:fs';
const f='src/content.mjs';let s=fs.readFileSync(f,'utf8');
if(!s.includes('/studio')){s=s.replace('["/admin","Админ"]','["/admin","Админ"],["/studio","Студия"]');fs.writeFileSync(f,s);console.log('✓ ссылка «Студия» добавлена в меню');}
else console.log('• ссылка уже есть');
NODEEOF

node build.mjs
echo "=== СТУДИЯ УСТАНОВЛЕНА ==="
