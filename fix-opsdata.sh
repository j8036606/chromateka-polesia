set -e
cd ~/chromateka-polesia
rm -f studio-refine.sh

cat > public/assets/opsdata.js <<'EOF'
const KEY='chroma.ops.v4',DAY=864e5;
export let rev=0;
export const today=()=>{const d=new Date();d.setHours(12,0,0,0);return d;};
export const iso=d=>{const x=new Date(d);return x.getFullYear()+'-'+String(x.getMonth()+1).padStart(2,'0')+'-'+String(x.getDate()).padStart(2,'0');};
export const shift=n=>iso(today().getTime()+n*DAY);
export const days=s=>{const t=Date.parse(String(s)+'T12:00:00');return Number.isFinite(t)?Math.round((t-today())/DAY):9999;};
export const MACHINES=[{id:'EB-1350',name:'Эко-блок 1350',ctrl:'T858',vol:1600},{id:'TRD-3',name:'Thies TRD',ctrl:'Setex 737 XL',vol:4200},{id:'LB-680',name:'Bellini Leonardo 680',ctrl:'Leonardo',vol:2400}];
export const OPERATORS=['Мискевич И.П.','Гаврилюк С.Н.','Лукашевич Д.А.','Пинчук В.М.','Ярмолич А.С.','Демидович Н.Н.'];
export const TONES={light:'Светлый',medium:'Средний',dark:'Тёмный',black:'Чёрный'};
export const STATUS={ok:'Годна',rework:'Доработка',redye:'Перекрас',run:'В работе'};
export const DSTATUS={open:'Открыт',wip:'В работе',closed:'Закрыт'};
export const SEV={crit:'Критический',major:'Значительный',minor:'Малый'};
export const DTYPES=['Неравномерность','Пятна/осадок','Разнотон','Плохая устойчивость','Полосы','Жёсткость','Метамерия','Деформация бобин'];
export const CAUSES=['Быстрый ввод щёлочи','Щёлочь в красильной ванне','Частичный слив','Мыловка ниже 95 °C','Жёсткая вода','Короткая фиксация','Низкая циркуляция','Отклонение дозы','Плотность намотки','Несвежий раствор'];
export const CATS=['Электролиты','Щёлочи','Кислоты','ПАВ','Красители','Прочее'];
export const UNITS=['кг','л'];
export const COST={light:4.6,medium:6.2,dark:8.1,black:9.4};
const MIDS=MACHINES.map(m=>m.id);
const CTRL=new RegExp('[\\u0000-\\u001F\\u007F]','g');
const S=v=>String(v??'').replace(CTRL,'').slice(0,300);
const N=(v,min,max,d)=>{const n=Number(v);return Number.isFinite(n)?Math.min(max,Math.max(min,n)):d;};
const E=(v,arr,d)=>arr.includes(v)?v:d;
const EO=(v,map,d)=>Object.prototype.hasOwnProperty.call(map,v)?v:d;
const DATE=v=>/^\d{4}-\d{2}-\d{2}$/.test(String(v))&&Number.isFinite(Date.parse(String(v)+'T12:00:00'))?String(v):iso(today());
export function calcBatch(r){const m=MACHINES.find(x=>x.id===r.machine)||MACHINES[0];
 r.volume=m.vol;r.load=N(r.load,1,3000,200);r.reworks=N(r.reworks,0,9,0);
 r.water=+(r.load*8/1000*6).toFixed(2);r.steam=Math.round(r.load*1.35);
 r.cost=Math.round(r.load*(COST[r.tone]||6.2)+r.reworks*r.load*1.8);return r;}
const B=[
['2611-001',-34,0,6,'light','Пудра 021',180,0.42,6.9,4.5,4.5,'ok',0,0],
['2611-002',-33,0,10,'medium','Индиго 214',200,0.68,6.8,4.5,4.0,'ok',1,0],
['2611-003',-32,1,10,'medium','Бирюза 108',340,1.34,7.4,3.5,3.0,'rework',2,1],
['2611-004',-31,2,12,'dark','Графит 900',260,0.74,6.7,4.5,4.0,'ok',3,0],
['2611-005',-30,0,6,'light','Небо 117',175,0.51,7.0,4.5,4.5,'ok',4,0],
['2611-006',-28,0,12,'dark','Мадер 322',210,1.62,8.1,3.0,2.5,'redye',5,2],
['2611-007',-27,1,10,'medium','Олива 233',355,0.83,6.9,4.0,4.0,'ok',0,0],
['2611-008',-26,2,10,'medium','Терракота 355',245,0.59,6.8,4.5,4.0,'ok',1,0],
['2611-009',-24,0,14,'black','Чёрный 999',220,0.92,7.1,4.0,3.5,'ok',2,0],
['2611-010',-23,0,10,'medium','Индиго 214',198,1.18,7.6,3.5,3.0,'rework',3,1],
['2611-011',-21,1,6,'light','Пудра 021',330,0.38,6.9,5.0,4.5,'ok',4,0],
['2611-012',-20,2,12,'dark','Графит 900',255,0.66,6.8,4.5,4.0,'ok',5,0],
['2611-013',-18,0,12,'dark','Мадер 322',205,0.71,6.7,4.5,4.0,'ok',0,0],
['2611-014',-16,0,10,'medium','Бирюза 108',200,0.48,6.9,4.5,4.5,'ok',1,0],
['2611-015',-14,1,12,'dark','Олива 233',360,1.45,7.9,3.0,3.0,'redye',2,2],
['2611-016',-12,2,6,'light','Небо 117',240,0.44,7.0,4.5,4.5,'ok',3,0],
['2611-017',-10,0,14,'black','Чёрный 999',225,0.88,7.2,4.0,3.5,'ok',4,0],
['2611-018',-8,0,10,'medium','Терракота 355',195,0.57,6.8,4.5,4.0,'ok',5,0],
['2611-019',-6,1,10,'medium','Индиго 214',345,0.79,6.9,4.0,4.0,'ok',0,0],
['2611-020',-4,2,12,'dark','Графит 900',250,0.63,6.7,4.5,4.0,'ok',1,0],
['2612-021',-3,0,6,'light','Пудра 021',182,0.35,6.9,5.0,4.5,'ok',2,0],
['2612-022',-2,0,12,'dark','Мадер 322',208,0.94,7.3,4.0,3.5,'rework',3,1],
['2612-023',-1,1,10,'medium','Бирюза 108',350,0.61,6.8,4.5,4.0,'ok',4,0],
['2612-024',0,0,10,'medium','Олива 233',200,0,0,0,0,'run',5,0]];
const D=[
['Б-001','П-2611-003','Разнотон','major','Отклонение дозы','Пересчёт навесок, повторная вытяжка',0,'wip',42,260,-32],
['Б-002','П-2611-006','Плохая устойчивость','crit','Мыловка ниже 95 °C','Двойная мыловка 98 °C, повторный тест ISO 105-C06',5,'closed',210,1700,-28],
['Б-003','П-2611-006','Пятна/осадок','major','Щёлочь в красильной ванне','Перевод щёлочи на свежую воду',5,'closed',0,0,-28],
['Б-004','П-2611-010','Неравномерность','major','Быстрый ввод щёлочи','Линейное дозирование 24 мин',3,'closed',24,150,-23],
['Б-005','П-2611-015','Полосы','crit','Низкая циркуляция','Насос 80 %, проверка перепада, перемотка',2,'wip',96,780,-14],
['Б-006','П-2611-015','Плохая устойчивость','major','Короткая фиксация','Фиксация 60 мин, pH 12,0',2,'open',60,480,-13],
['Б-007','П-2612-022','Разнотон','minor','Жёсткая вода','Секвестрант 1,5 г/л, контроль воды',3,'open',18,110,-2],
['Б-008','П-2611-003','Жёсткость','minor','Частичный слив','Полные сливы перед нейтрализацией',2,'closed',0,0,-31],
['Б-009','П-2611-015','Деформация бобин','major','Плотность намотки','Плотность 0,40 г/см³, реверс 4/6',1,'closed',12,90,-12],
['Б-010','П-2611-010','Метамерия','minor','Несвежий раствор','Замена комбинации, проверка D65/TL84/A',4,'closed',0,0,-22]];
const ST=[
['Соль NaCl','Электролиты','кг',4200,1500,8000,'S-2611',210,'Солигорск-Хим',0.42,'А-1','—'],
['Глауберова соль','Электролиты','кг',900,300,2000,'G-2610',180,'Солигорск-Хим',0.38,'А-1','—'],
['Сода кальцинированная','Щёлочи','кг',860,400,1600,'К-2611',116,'Химпром-Гродно',1.15,'Б-2','Раздражающее'],
['Каустик 50 %','Щёлочи','кг',320,150,700,'Н-2611',85,'Химпром-Гродно',2.30,'Б-2','Едкое'],
['Уксус 80 %','Кислоты','кг',240,120,600,'У-2611',57,'Реахим-Минск',2.85,'Б-1','Едкое'],
['Перекись 35 %','Прочее','кг',180,100,400,'П-2610',15,'Реахим-Минск',1.90,'Б-1','Окислитель'],
['Смачиватель','ПАВ','кг',95,60,240,'СМ-2611',269,'OBEM SpA',6.40,'А-2','—'],
['Пеногаситель','ПАВ','кг',38,25,120,'ПГ-2610',146,'OBEM SpA',9.10,'А-2','—'],
['Мыловочный агент','ПАВ','кг',140,80,320,'МА-2611',238,'Bellini Chem',7.25,'А-2','—'],
['Секвестрант','Прочее','кг',62,40,180,'СК-2611',177,'Bellini Chem',8.60,'А-2','—'],
['Краситель Индиго 214','Красители','кг',18.4,10,60,'И-2411',422,'Bellini Chem',96.0,'В-климат','Пылит'],
['Краситель Мадер 322','Красители','кг',6.2,8,50,'М-2410',360,'Bellini Chem',104.0,'В-климат','Пылит'],
['Краситель Янтарь 041','Красители','кг',12.8,6,40,'Я-2411',391,'Bellini Chem',88.5,'В-климат','Пылит'],
['Краситель Чёрный 999','Красители','кг',44,20,120,'Ч-2411',450,'Bellini Chem',72.0,'В-климат','Пылит']];
const MV=[[-33,'X001','Приход',2000,'Накладная 118','',0],[-32,'X003','Приход',400,'Накладная 119','',1],[-30,'X012','Расход',4.2,'Партия П-2611-006','Мадер 322',2],[-27,'X001','Расход',128,'Партия П-2611-007','',3],[-23,'X004','Расход',12,'Партия П-2611-010','',4],[-20,'X011','Расход',3.6,'Партия П-2611-012','',5],[-15,'X009','Приход',60,'Накладная 124','',0],[-11,'X005','Расход',9.6,'Партия П-2611-017','',1],[-7,'X012','Расход',2.4,'Партия П-2611-019','',2],[-4,'X006','Списание',12,'Истёк срок годности','Перекись',3],[-2,'X002','Расход',96,'Партия П-2612-022','',4],[-1,'X010','Приход',40,'Накладная 131','',5]];
export function seed(){return{
 batches:B.map(t=>calcBatch({id:'П-'+t[0],date:shift(t[1]),machine:MACHINES[t[2]].id,program:t[3],tone:t[4],shade:t[5],load:t[6],dE:t[7],pH:t[8],wash:t[9],rub:t[10],status:t[11],operator:OPERATORS[t[12]],reworks:t[13],lot:'D-'+(2400+t[2]*7+t[3]),note:t[11]==='ok'?'':t[11]==='run'?'Партия в работе, контроль после сушки':'Требуется разбор причины'})),
 defects:D.map(t=>({id:t[0],batch:t[1],type:t[2],sev:t[3],cause:t[4],action:t[5],owner:OPERATORS[t[6]],status:t[7],lossKg:t[8],lossCost:t[9],date:shift(t[10])})),
 stock:ST.map((t,i)=>({id:'X'+String(i+1).padStart(3,'0'),name:t[0],cat:t[1],unit:t[2],qty:t[3],min:t[4],max:t[5],lot:t[6],expiry:shift(t[7]),supplier:t[8],price:t[9],loc:t[10],hazard:t[11]})),
 moves:MV.map((m,i)=>({id:'M'+(i+1),date:shift(m[0]),item:m[1],type:m[2],qty:m[3],doc:m[4],note:m[5],user:OPERATORS[m[6]]})),
 views:{batches:[],defects:[],stock:[]}};}
function uniq(arr,pref){const seen=new Set();arr.forEach((r,i)=>{let id=S(r.id)||pref+i;while(seen.has(id))id=id+'-';seen.add(id);r.id=id;});return arr;}
export function sanitize(raw){
 const src=raw&&typeof raw==='object'?raw:{};
 const batches=uniq((Array.isArray(src.batches)?src.batches:[]).slice(0,2000).map(r=>calcBatch({
  id:S(r.id),date:DATE(r.date),machine:E(r.machine,MIDS,MIDS[0]),program:[6,10,12,14].includes(Number(r.program))?Number(r.program):10,
  tone:EO(r.tone,TONES,'medium'),shade:S(r.shade)||'—',load:N(r.load,1,3000,200),dE:N(r.dE,0,10,0),pH:N(r.pH,0,14,0),
  wash:N(r.wash,0,5,0),rub:N(r.rub,0,5,0),status:EO(r.status,STATUS,'run'),operator:E(r.operator,OPERATORS,OPERATORS[0]),
  reworks:N(r.reworks,0,9,0),lot:S(r.lot),note:S(r.note)})),'П-');
 const defects=uniq((Array.isArray(src.defects)?src.defects:[]).slice(0,2000).map(r=>({
  id:S(r.id),batch:S(r.batch),type:E(r.type,DTYPES,DTYPES[0]),sev:EO(r.sev,SEV,'minor'),cause:E(r.cause,CAUSES,CAUSES[0]),
  action:S(r.action),owner:E(r.owner,OPERATORS,OPERATORS[0]),status:EO(r.status,DSTATUS,'open'),
  lossKg:N(r.lossKg,0,10000,0),lossCost:N(r.lossCost,0,1000000,0),date:DATE(r.date)})),'Б-');
 const stock=uniq((Array.isArray(src.stock)?src.stock:[]).slice(0,1000).map(r=>{const min=N(r.min,0,1000000,0),max=Math.max(min+1,N(r.max,1,1000000,100));
  return{id:S(r.id),name:S(r.name)||'—',cat:E(r.cat,CATS,CATS[0]),unit:E(r.unit,UNITS,'кг'),qty:N(r.qty,0,1000000,0),min,max,
   lot:S(r.lot),expiry:DATE(r.expiry),supplier:S(r.supplier),price:N(r.price,0,100000,0),loc:S(r.loc),hazard:S(r.hazard)||'—'};}),'X');
 const moves=(Array.isArray(src.moves)?src.moves:[]).slice(-800).map((m,i)=>({id:S(m.id)||'M'+i,date:DATE(m.date),item:S(m.item),
  type:E(m.type,['Приход','Расход','Списание'],'Расход'),qty:N(m.qty,0,1000000,0),doc:S(m.doc),note:S(m.note),user:E(m.user,OPERATORS,OPERATORS[0])}));
 const views={};['batches','defects','stock'].forEach(k=>{views[k]=(Array.isArray(src.views&&src.views[k])?src.views[k]:[]).slice(0,20).map(v=>({
  name:S(v.name).slice(0,24)||'Вид',q:S(v.q).slice(0,60),machine:E(v.machine,MIDS,''),status:S(v.status).slice(0,24),
  period:E(v.period,['7','30','90','all'],'90'),sort:S(v.sort).slice(0,20),problem:!!v.problem}));});
 return{batches,defects,stock,moves,views};}
function load(){let v=null;try{v=JSON.parse(localStorage.getItem(KEY)||localStorage.getItem('chroma.ops.v3'));}catch{}
 const s=sanitize(v&&v.batches?v:seed());try{localStorage.setItem(KEY,JSON.stringify(s))}catch{}return s;}
export const DB=load();
export function save(){rev++;try{localStorage.setItem(KEY,JSON.stringify(DB))}catch{}}
export function reseed(){Object.assign(DB,seed());save();}
export function randomize(){const s=seed(),R=(a,b)=>a+Math.random()*(b-a);
 s.batches.forEach(b=>{if(b.status==='run')return;b.load=Math.round(R(160,360));b.dE=+R(0.2,1.7).toFixed(2);b.pH=+R(6.5,8.2).toFixed(1);
  b.status=b.dE>1.4?'redye':b.dE>1.0?'rework':'ok';b.reworks=b.status==='redye'?2:b.status==='rework'?1:0;
  b.wash=b.status==='ok'?4.5:3.5;b.rub=b.status==='ok'?4:3;calcBatch(b);});
 s.stock.forEach(x=>{x.qty=+(x.qty*R(0.35,1.25)).toFixed(1);});
 Object.assign(DB,s);save();}
const stack=[];
export function snap(label){stack.push({label,json:JSON.stringify(DB)});if(stack.length>25)stack.shift();}
export function canUndo(){return stack.length>0;}
export function undo(){const s=stack.pop();if(!s)return null;Object.assign(DB,sanitize(JSON.parse(s.json)));save();return s.label;}
export const uid=p=>p+Date.now().toString(36).slice(-5).toUpperCase();
export function freeId(col,base){let id=S(base)||uid('X');const has=x=>DB[col].some(r=>r.id===x);let n=2,t=id;while(has(t)){t=id+'-'+n;n++;}return t;}
export const DOSES={6:{salt:15,soda:8,caustic:0,acid:1,soap:2,wetting:0.8,defoamer:0.3,sequest:1,dye:0.5},10:{salt:40,soda:12,caustic:1.5,acid:1,soap:2,wetting:0.8,defoamer:0.3,sequest:1,dye:2},12:{salt:70,soda:18,caustic:2.5,acid:1.2,soap:2.5,wetting:1,defoamer:0.4,sequest:1.5,dye:4},14:{salt:90,soda:22,caustic:3.5,acid:1.5,soap:3,wetting:1,defoamer:0.5,sequest:2,dye:8}};
export const NEEDMAP=[['salt','Соль NaCl',1],['soda','Сода кальцинированная',1],['caustic','Каустик 50 %',2],['acid','Уксус 80 %',1],['soap','Мыловочный агент',1],['wetting','Смачиватель',1],['defoamer','Пеногаситель',1],['sequest','Секвестрант',1]];
export function metrics(bs,target,defs){
 const done=bs.filter(b=>b.status!=='run'),n=done.length||1,ids=new Set(done.map(b=>b.id));
 const dl=(defs||DB.defects).filter(d=>ids.has(d.batch));
 const rft=done.filter(b=>b.reworks===0&&b.status==='ok').length;
 const times=done.map(b=>Date.parse(b.date+'T12:00:00')).filter(Number.isFinite);
 const min=times.length?Math.min.apply(null,times):today().getTime();
 const wk=new Map();
 done.forEach(b=>{const t=Date.parse(b.date+'T12:00:00');if(!Number.isFinite(t))return;
  const k=Math.floor((t-min)/(7*DAY));const v=wk.get(k)||{t:0,f:0,r:0};v.t++;
  if(b.reworks===0&&b.status==='ok')v.f++;else v.r++;wk.set(k,v);});
 const by=key=>{const m=new Map();done.forEach(b=>{const k=b[key];const v=m.get(k)||{t:0,f:0,cost:0,load:0};v.t++;if(b.reworks===0&&b.status==='ok')v.f++;v.cost+=b.cost;v.load+=b.load;m.set(k,v);});
  return Array.from(m.entries()).map(function(e){return Object.assign({k:e[0],pct:Math.round(e[1].f/e[1].t*100)},e[1]);}).sort((a,b)=>b.t-a.t);};
 const load=done.reduce((s,b)=>s+b.load,0)||1,pct=done.length?Math.round(rft/n*100):0;
 return{total:done.length,rft,rftPct:pct,target,gap:pct-target,
  rework:done.filter(b=>b.status==='rework').length,redye:done.filter(b=>b.status==='redye').length,running:bs.filter(b=>b.status==='run').length,
  dE:+(done.reduce((s,b)=>s+b.dE,0)/n).toFixed(2),wash:+(done.reduce((s,b)=>s+b.wash,0)/n).toFixed(1),
  costKg:+(done.reduce((s,b)=>s+b.cost,0)/load).toFixed(2),waterKg:+(done.reduce((s,b)=>s+b.water*1000,0)/load).toFixed(1),steamKg:+(done.reduce((s,b)=>s+b.steam,0)/load).toFixed(2),
  loss:dl.reduce((s,d)=>s+d.lossCost,0),lossKg:dl.reduce((s,d)=>s+d.lossKg,0),
  weeks:Array.from(wk.entries()).sort((a,b)=>a[0]-b[0]).map(function(e){return{k:'Н'+(e[0]+1),rft:Math.round(e[1].f/e[1].t*100),rework:Math.round(e[1].r/e[1].t*100),n:e[1].t};}),
  byMachine:by('machine'),byTone:by('tone'),byOperator:by('operator')};}
export function pareto(defs){const m=new Map();(defs||DB.defects).forEach(d=>m.set(d.type,(m.get(d.type)||0)+1));
 const a=Array.from(m.entries()).sort((x,y)=>y[1]-x[1]),tot=a.reduce((s,x)=>s+x[1],0)||1;let c=0;
 return a.map(function(e){c+=e[1];return{k:e[0],v:e[1],cum:Math.round(c/tot*100)};});}
EOF

node --check public/assets/opsdata.js && echo "OK opsdata.js"
node -e "import('./public/assets/opsdata.js').then(m=>{const s=m.seed();console.log('seed:',s.batches.length,'партий,',s.defects.length,'дефектов,',s.stock.length,'позиций');const x=m.sanitize({batches:[{id:'<img src=x onerror=alert(1)>',tone:'\" onmouseover=\"alert(1)',load:'abc',status:'hack'}]});console.log('sanitize:',JSON.stringify(x.batches[0].id),x.batches[0].tone,x.batches[0].load,x.batches[0].status);}).catch(e=>{console.log('ERR',e.message);process.exit(1)})"
echo "=== opsdata.js восстановлен: управляющие символы удалены, санитизация работает ==="
